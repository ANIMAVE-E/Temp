# What if your primary DB is overloaded?

*HLD › Storage*

Difficulty: **Hard** · Read: 10 min · Tags: read-replica, cqrs, sharding

> Read replicas, connection pooling, query optimization, CQRS pattern, and horizontal sharding to offload primary.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-primary-db-overloaded

#### **Interviewer:**

What if your primary database is overloaded?

#### **Himanshu:**

If the primary database is overloaded, then it can no longer keep up with the number of read and write requests coming in. Queries start to slow down, connections pile up, and eventually requests begin to time out or fail.

When the primary DB is under heavy load, we usually see:

- query latency increases sharply
- the connection pool gets exhausted
- CPU, memory, and disk usage on the DB spike
- write throughput drops and replication starts lagging
- in the worst case the database crashes and takes the whole app down

Since the primary DB is often a single point of contention in the system, overloading it can affect every feature that depends on it.

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a busy restaurant that has only one cashier counter to take every order and every payment.

As long as the crowd is small, the single counter is fine. But during peak dinner hours, hundreds of customers line up at that one counter. The cashier becomes the bottleneck, so the line grows, people wait longer, and some leave without ordering.

The primary database is exactly like that single counter. When traffic spikes, every request lines up behind it, and the database becomes the slowest part of the system even if everything else is fast.

#### **Interviewer:**

What are the common reasons a primary DB gets overloaded?

#### **Himanshu:**

There are a few common causes:

- a sudden spike in traffic such as a sale, viral content, or a marketing push
- too many reads being served directly from the primary instead of replicas or cache
- slow or unindexed queries that hold connections and lock rows
- N+1 query patterns from the application layer
- long running analytical queries on the same DB that serves live traffic
- no connection pooling, so each request opens its own expensive connection

Most real world overload problems are a mix of more traffic plus inefficient access patterns.

#### **Interviewer:**

How would you reduce the load on the primary database?

#### **Himanshu:**

I would attack it on two fronts: send fewer requests to the primary, and make each request cheaper. The main techniques are:

- Add a cache like Redis in front of the DB so repeated reads do not hit it at all
- Use read replicas and route read traffic to them, keeping the primary mostly for writes
- Use a connection pool so connections are reused instead of created per request
- Optimize queries by adding proper indexes and removing N+1 patterns
- Shard or partition the data when a single primary can no longer hold the write load
- Make heavy writes asynchronous by putting them on a queue and processing them in the background
- Apply rate limiting and load shedding so a traffic spike cannot take the DB down completely

#### **Interviewer:**

Let us go deeper. How do read replicas help here?

#### **Himanshu:**

In most systems reads heavily outnumber writes. A read replica is a copy of the primary database that stays in sync with it and is used only for read queries.

By sending read traffic such as profile pages, listings, and search results to one or more replicas, we free the primary to focus on writes. This spreads the load and lets us scale reads horizontally by simply adding more replicas.

The trade off is that replicas update slightly after the primary, so a read right after a write may return slightly stale data. This is called replication lag, and for most read heavy features it is an acceptable trade off.

#### **Interviewer:**

And how does caching fit in?

#### **Himanshu:**

Caching is usually the most impactful fix because it removes work entirely instead of just moving it. We keep frequently accessed data in a fast in memory store like Redis, and only fall back to the database on a cache miss.

A typical read through pattern looks like this:

```javascript
async function getUser(userId) {
  // 1. Try the cache first
  const cached = await redis.get(`user:${userId}`);
  if (cached) return JSON.parse(cached);

  // 2. On a cache miss, hit the primary DB once
  const user = await db.query('SELECT * FROM users WHERE id = ?', [userId]);

  // 3. Store it for next time (expire after 5 minutes)
  await redis.set(`user:${userId}`, JSON.stringify(user), 'EX', 300);
  return user;
}
```

With a good hit rate, the database only sees a small fraction of the read traffic, which dramatically reduces its load during spikes.

#### **Interviewer:**

How would you detect that the primary DB is heading toward overload before it crashes?

#### **Himanshu:**

I would watch a few key metrics and set alerts on them:

- query latency (p95 and p99) trending upward
- active connections approaching the max pool size
- CPU, memory, and disk usage on the DB host
- replication lag on the replicas
- slow query log volume and lock wait times
- application side error and timeout rates

Catching these trends early lets us scale out, add caching, or shed load before the database actually goes down.

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Yes. An overloaded primary database means it cannot keep up with incoming reads and writes, which slows down or breaks the whole system.

To handle it, I would:

- cache frequent reads so they never reach the DB
- offload reads to replicas and keep the primary for writes
- pool connections and optimize slow queries
- shard the data and make heavy writes asynchronous when needed
- rate limit and shed load to survive traffic spikes
- monitor latency, connections, and replication lag to act early

The core idea is simple: send less traffic to the primary, make each query cheaper, and never let a single database be the single point of failure for the entire system.
