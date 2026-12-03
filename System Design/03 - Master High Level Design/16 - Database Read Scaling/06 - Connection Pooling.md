# Connection Pooling

*Master High Level Design › Database Read Scaling*

Source: https://algorithmxlr8.io/hld/connection-pooling

Opening a database connection is a surprisingly heavy operation. It means a network handshake, authentication, and the database allocating memory and process resources on its side, all before a single query has run. Doing that fresh for every request is wasteful when the same application talks to the same database thousands of times a second. A connection pool solves this by opening a batch of connections once, keeping them open, and handing them out to requests as needed, returning each one to the pool when the request is done instead of closing it.

![Without a pool, every request pays the full cost of opening and closing a connection; with a pool, requests borrow and return an already-open connection](../images/connection-pooling/1785284545562-316826654.png)

---

## 1. Why Opening A Database Connection Is Expensive

A new connection is not just a socket. The database has to complete a network handshake, verify credentials, allocate the memory structures it uses to track that session, and in some databases fork or spin up an entire backend process dedicated to that one connection. Depending on the database this can take anywhere from several milliseconds to tens of milliseconds, which sounds small until it is repeated on every single request under real traffic.

At low request volume this cost barely registers. At high volume, spending several milliseconds opening a connection before a query that itself takes one millisecond to run means the connection setup is the actual bottleneck, not the query. A pool removes that setup cost from the request path entirely by doing it ahead of time and reusing the result.

---

### 1.1 A Number Worth Knowing

Say opening a fresh connection costs five milliseconds and the query itself only takes one millisecond to actually run. Without a pool, every single request pays six milliseconds total, and the connection setup is eighty percent of that time, not the query. With a pool reusing an already-open connection, the same request costs close to one millisecond, since the five millisecond setup cost was already paid once when the pool was created rather than being paid again on every request.

> **This ratio is what makes pooling an easy decision**
> 
> Whenever connection setup cost is a meaningful fraction of total request time, which is almost always true for small, fast queries under real concurrency, pooling is not a marginal optimization, it is removing the single largest cost in the request.

The exact numbers vary by database and network setup, but the shape of the trade never really changes: whenever setup cost rivals or exceeds actual work time, reusing the expensive part is the highest-leverage change available before touching anything about the query itself.

---

## 2. What A Connection Pool Actually Does

A pool maintains a fixed set of already-open connections. When a request needs to talk to the database, it borrows one of those connections from the pool instead of opening a new one, uses it to run its query or transaction, and returns it to the pool the moment it is done, ready for the next request to borrow.

The pool also handles the housekeeping around that: checking a connection is still alive before handing it out, replacing one that has gone bad, and closing connections that have been idle or open too long so the pool does not accumulate stale state over time.

From the application code point of view this is almost invisible. Requesting a connection from a pool looks identical to opening one directly; the difference is entirely in what happens underneath that call, which is exactly why adding pooling to an existing application is usually a configuration change rather than a rewrite.

---

### 2.1 Validating A Connection Before Handing It Out

A connection sitting idle in a pool can go bad without the pool immediately knowing: the network link might drop, the database might have restarted, or the connection might have simply timed out on the server side. Handing out a dead connection wastes an entire request cycle on a query that was doomed before it started.

![A pool typically runs a cheap validation check before handing out an idle connection, discarding and replacing it if the check fails](../images/connection-pooling/1785396523083-964032287.png)

> **The cost of validating**
> 
> Most pools run a very cheap query, sometimes just a network-level check with no query at all, specifically so this validation adds negligible overhead compared to the cost of handing out a connection that turns out to be dead.

Some pools skip a live check on every borrow and instead rely on catching the failure at query time, retrying against a different connection if the first one turns out to be dead. Either approach works; what matters is that the pool has some strategy for this rather than assuming every idle connection is automatically still healthy.

---

## 3. Sizing A Pool

A pool that is too small under-uses the database and forces requests to queue for a connection even when the database itself has spare capacity. A pool that is too large does the opposite: it lets the application send more concurrent work at the database than the database can actually process well, and past a certain point more connections make everything slower, not faster, because the database is now context switching between more concurrent transactions than it has CPU cores or disk parallelism to genuinely serve at once.

A widely used starting formula for the database side of this is roughly twice the number of CPU cores available to the database, plus a small allowance for disk wait time, then adjusted based on real measured behavior under load rather than trusted blindly as a final answer. The right number depends on the actual query mix, and it is meant as a starting point for load testing, not a formula to skip load testing entirely.

**java**

```java
HikariConfig config = new HikariConfig();
config.setJdbcUrl(dbUrl);
config.setMaximumPoolSize(20);
config.setMinimumIdle(5);
config.setConnectionTimeout(3000);
config.setIdleTimeout(600000);
config.setMaxLifetime(1800000);
HikariDataSource dataSource = new HikariDataSource(config);
```

It is worth resisting the urge to raise the pool size as a reflex the first time a timeout appears. Confirming the database itself has spare CPU and disk capacity to serve more concurrent work first prevents the common mistake of enlarging a pool until the database, not the pool, becomes the actual point of failure.

---

### 3.1 The Full Lifecycle Of A Pooled Connection

A connection in a pool moves through a small set of states worth naming explicitly, since most pool configuration options exist specifically to control transitions between them. It starts as newly created, sits idle waiting to be borrowed, moves to in-use once a request borrows it, returns to idle once that request finishes, and is eventually closed either because it sat idle too long or because it has simply existed for too long regardless of use.

![A pooled connection cycles between idle and in-use, and eventually gets closed once it exceeds an idle timeout or a maximum lifetime](../images/connection-pooling/1785396523084-942699685.png)

The maximum lifetime setting matters more than it first appears: closing and replacing connections periodically, even healthy ones, protects against slow, hard-to-notice problems like a database-side memory leak tied to long-lived sessions, or a load balancer in front of the database that never gets a chance to rebalance connections that never close on their own.

Idle timeout matters for a different reason: a connection sitting unused for a long stretch is a connection the database is still tracking and reserving resources for, even though nothing is using it. Closing genuinely idle connections after a reasonable timeout frees that capacity for the connections actually doing work.

---

## 4. Pool Exhaustion

Every pool has a maximum size, and once every connection in it is busy, the next request that needs one has to wait. Most pools queue that request for a configurable timeout, and if a connection frees up before the timeout expires the request proceeds normally. If nothing frees up in time, the request fails outright, typically with a timeout error that has nothing to do with the query itself being slow.

![Once every pool connection is busy, new requests queue for a free one and either proceed once one frees up or fail on timeout](../images/connection-pooling/1785396523085-957758063.png)

> **A confusing symptom worth recognizing**
> 
> A spike in timeout errors under load does not always mean the database got slow. It often means the pool is simply too small for the current concurrency, and requests are queueing for a connection that never becomes free in time. Checking pool utilization is one of the first things worth doing when this shows up.

---

### 4.1 Watching Pool Health Directly

Most pool libraries expose metrics for active connections, idle connections, and how many requests are currently waiting for one, and these numbers are worth graphing continuously rather than inspected only after something has already gone wrong. A pool that is regularly running at its maximum with a nonzero wait queue is telling you it is undersized well before it starts producing outright timeout errors.

**sql**

```sql
-- PostgreSQL: current connections and what state they are in
SELECT state, count(*)
FROM pg_stat_activity
GROUP BY state;
```

> **Watch the database side too**
> 
> Pool metrics show what the application thinks is happening. Checking actual connection counts on the database side confirms the pool configuration and the database view of reality agree, which is especially worth doing after any change to pool size or after adding new application instances.

A sudden jump in the wait queue length is usually the earliest warning sign available, appearing before request latency itself visibly degrades, which makes it a better alerting signal than latency alone for catching a pool sizing problem while there is still time to react calmly instead of during an active incident.

---

## 5. Connection Leaks

A leaked connection is one that gets borrowed from the pool and never returned, usually because an exception on some code path skips the line that would have released it back. Enough leaked connections over time and the pool slowly shrinks toward zero available connections even though the database itself is healthy and the actual query load has not changed.

**java**

```java
// Leak: if getSomething() throws, this connection is never returned
public Widget getSomethingBroken() throws SQLException {
    Connection conn = dataSource.getConnection();
    ResultSet rs = conn.createStatement().executeQuery("SELECT ...");
    return mapWidget(rs);
    // conn.close() never runs on the exception path
}

// Fixed: try-with-resources always returns the connection
public Widget getSomethingFixed() throws SQLException {
    try (Connection conn = dataSource.getConnection();
         Statement stmt = conn.createStatement();
         ResultSet rs = stmt.executeQuery("SELECT ...")) {
        return mapWidget(rs);
    }
}
```

This is exactly why try-with-resources, or the equivalent guaranteed-cleanup construct in whatever language is in use, matters so much around database code specifically. A connection acquired without a guarantee that it will be released on every possible exit path, including exceptions, is a leak waiting for the right failure to trigger it.

Leaks are also more likely to surface under load rather than in everyday testing, since low traffic rarely exhausts a pool no matter how many connections are quietly leaking, which is exactly why leak detection needs to run continuously in production rather than being treated as something only checked once during development.

---

### 5.1 Detecting Leaks In Practice

Most mature pool libraries have a built-in leak detector: if a borrowed connection is held longer than a configured threshold, the pool logs a warning, often including the stack trace of wherever the connection was originally borrowed from, which points almost directly at the offending code path.

**java**

```java
HikariConfig config = new HikariConfig();
// Logs a warning with a stack trace if a connection is held
// longer than this, usually pointing straight at the leak
config.setLeakDetectionThreshold(30000);
```

Turning this on in production, with a threshold set comfortably above the slowest legitimate query the application runs, is one of the higher-value, lowest-effort changes available for any service that talks to a database, since it turns a slow, mysterious pool-shrinkage bug into an actionable log line pointing at the exact line of code responsible.

It is worth testing this detector deliberately, once, by intentionally introducing a leak in a staging environment and confirming the warning fires with a useful stack trace. A leak detector nobody has ever seen actually trigger is a leak detector nobody can be fully sure is configured correctly.

---

## 6. Application-Side Versus External Poolers

The simplest place to put a pool is inside the application process itself, as a library the application talks to directly. This is fast, since there is no extra network hop, and it is the default choice for a single application talking to a database.

An external pooler is a separate proxy process sitting between the application and the database, and every application instance connects to it instead of to the database directly. This adds a small amount of latency from the extra hop, but it lets many application instances, or even many different applications, share one centrally managed pool of database connections rather than each maintaining its own.

Many real deployments end up using both at once: an in-process pool inside each application instance for fast local reuse, sitting in front of a shared external pooler that governs the true total connection count reaching the database, combining the low latency of the first with the coordination benefit of the second.

---

### 6.1 The Latency Trade-Off Of An Extra Hop

An external pooler sits on the network path between the application and the database, and every single query now makes two network hops instead of one: application to pooler, and pooler to database. In practice this adds a small, usually low single-digit millisecond cost when the pooler is deployed close to both sides, which is a trade worth naming explicitly rather than treating an external pooler as a strictly free upgrade.

> **When the trade is clearly worth it**
> 
> The moment the number of application instances grows large enough that uncoordinated per-instance pools risk overwhelming the database connection limit, a few milliseconds of added latency is a small price for avoiding an outage caused by connection exhaustion at the database itself.

Deploying the pooler on the same host or the same availability zone as the database, rather than across a longer network path, keeps this added hop close to negligible, which is worth treating as a hard requirement when placing one rather than an optional optimization.

---

## 7. Pooling Modes

![Pooling can hold a database connection for an entire client session, for just one transaction, or for just one statement](../images/connection-pooling/1785284553147-249303240.png)

Session pooling assigns a database connection to a client for as long as that client stays connected, which is the most compatible mode, since anything relying on session state, like a temporary table or session variables, keeps working exactly as it would without a pool, but it also gives the least sharing, since an idle client still holds its connection.

Transaction pooling only holds the underlying connection for the duration of a single transaction, releasing it back to the shared pool the instant that transaction commits or rolls back, which allows far more clients to share a small number of real database connections. The trade is that anything depending on state persisting across transactions on the same connection can break, since the next transaction from the same client might land on a completely different underlying connection.

---

### 7.1 Statement Pooling And The Full Spectrum

Statement pooling goes further than transaction pooling, releasing the underlying connection back to the shared pool after every individual statement rather than holding it for a whole transaction. This maximizes how many clients a small number of real connections can serve, but it is generally incompatible with multi-statement transactions, since there is no guarantee consecutive statements even land on the same underlying connection.

![The three pooling modes trade off connection sharing against compatibility with session and transaction state](../images/connection-pooling/1785284554777-805213559.png)

In practice, transaction pooling is the default most teams reach for, since it captures most of the sharing benefit while still supporting ordinary multi-statement transactions, reserving statement pooling for specialized, extremely high-concurrency read-only workloads where transactions are not needed at all.

Mixing modes within one system is also common: a primary application using transaction pooling for its everyday request traffic, alongside a small number of administrative or migration scripts that specifically request session pooling because they depend on session-level temporary state.

---

## 8. Pools Multiply Across Instances

A pool sized sensibly for one application instance stops being sensible the moment that application is scaled out to many instances, since each instance maintains its own separate pool against the same database. Ten instances each configured for a pool of twenty means the database is facing up to two hundred concurrent connections, whether or not that was ever the intention.

![Many application instances each keeping their own pool can add up to more total connections than the database can handle well; an external pooler gives them one shared pool instead](../images/connection-pooling/1785284556373-770571972.png)

This is the strongest practical argument for an external pooler in any system that scales horizontally. It turns an uncoordinated multiplication of per-instance pools into one centrally sized pool that the database connection limit is actually planned around, regardless of how many application instances happen to be running at any given moment.

---

### 8.1 A Worked Example With Real Numbers

Say a database is comfortably sized to handle around two hundred concurrent connections before performance degrades. A service running fifteen instances, each independently configured with a pool of twenty connections, adds up to three hundred connections at full utilization, already fifty percent over what the database handles well, even though no single instance individual pool size looks unreasonable on its own.

An external pooler sitting in front of the database can cap the real connection count at the two hundred the database actually handles well, while each of those fifteen application instances still believes it has its own pool of twenty to draw from, queueing internally only when the shared pool behind the proxy is genuinely saturated rather than blindly opening connections the database was never sized for.

This is the same shape of problem load balancing solves for application traffic, just one layer deeper in the stack: uncoordinated individual decisions, each reasonable in isolation, adding up to more total load than the shared resource underneath can actually take.

---

## 9. Common Anti-Patterns

- Sizing every application instance pool without accounting for how many instances will run concurrently against the same database.
- Acquiring a connection without a guaranteed release path, creating a slow leak that only shows up under sustained load.
- Setting a pool far larger than the database can actually serve well, assuming bigger always means faster.
- Using transaction pooling mode while relying on session-level features that only work correctly with session pooling.

---

### 9.1 A Practical Sizing Checklist

- Start from the database side: how many concurrent connections can it comfortably serve without degrading.
- Divide that budget across all application instances that will run concurrently, not just one.
- Load test at the resulting per-instance pool size and watch both application latency and database CPU.
- Turn on leak detection and pool utilization metrics before the first production incident, not after.
- Revisit the sizing whenever the number of application instances or the query mix changes meaningfully.

None of these steps require sophisticated tooling. A spreadsheet with the database connection budget, the expected instance count, and the resulting per-instance pool size is often the entire artifact needed to avoid the multiplication problem before it ever becomes a production incident.

---

## 10. Real-World Tools

| Tool | What it is |
|---|---|
| HikariCP | A widely used in-process connection pool for Java applications, known for low overhead |
| PgBouncer | A lightweight external pooler for PostgreSQL supporting session, transaction, and statement pooling modes |
| ProxySQL | An external proxy and pooler for MySQL with query routing features beyond plain pooling |
| Managed cloud proxies | A managed external pooling layer offered by cloud providers to sit in front of a managed database |

Choosing between these is rarely about raw feature comparison and more about what the rest of the stack already uses. A team already standardized on a managed database service usually reaches for that provider own pooling layer first, falling back to a self-managed option like PgBouncer specifically when they need pooling modes or control the managed offering does not expose.

---

## 11. HLD Interview: How to Talk About This

Connection pooling is easy to mention in passing and easy to get real credit for by going one level deeper: naming a concrete pool size and how you would arrive at it, describing what pool exhaustion actually looks like from the outside, and knowing the difference between an in-process pool and an external pooler shows the same operational awareness interviewers reward in caching and replication answers.

It is also a good place to demonstrate scaling awareness specifically. Bringing up the multiplication problem, many instances each holding their own pool against one database, and proposing an external pooler as the fix, connects this topic directly to horizontal scaling in a way that a surface-level "use a connection pool" answer does not.

> A connection pool does not remove the cost of a database connection. It just makes sure you only pay that cost once instead of on every single request.

---

### 11.1 A Common Follow-Up Question

A frequent follow-up asks how a connection pool interacts with the read replica routing covered elsewhere in this section. The answer worth giving is that a real deployment typically runs separate pools, or separate sections of one pool, for the primary and for each replica, since a request routed to a replica needs a connection to that specific replica, not an interchangeable connection to any database in the cluster.

> **Why this is not just a detail**
> 
> Treating all database connections as one undifferentiated pool breaks the moment reads and writes need to go to different physical servers, which is exactly the situation read replicas create. Pool design and read routing design have to agree with each other.

A second common follow-up asks what happens during a failover, covered in the read replicas topic, from the pool point of view. Every pooled connection to the old primary becomes invalid the moment it is no longer reachable as a primary, and the pool has to detect that, discard the stale connections, and establish new ones against whatever was promoted, which is exactly why the health validation covered earlier in this topic matters so much during exactly this kind of event.

---

## Key Takeaways

- Opening a database connection is expensive; a pool pays that cost once and reuses the result across many requests.
- A pool that is too small causes queueing; one that is too large can overload the database instead of speeding it up.
- Pool exhaustion shows up as request timeouts that have nothing to do with query speed.
- Connection leaks come from code paths that borrow a connection without a guaranteed release, and accumulate silently.
- External poolers let many application instances share one centrally sized pool instead of each multiplying the total connection count.
- Pooling mode, session, transaction, or statement, trades compatibility with session state for how much sharing is possible.
