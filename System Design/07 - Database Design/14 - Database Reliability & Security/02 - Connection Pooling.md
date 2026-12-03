# Connection Pooling

*Database Design › Database Reliability & Security*

Source: https://algorithmxlr8.io/database-design/connection-pooling

Every app pool connection is a real process on the database server. Scale the app out and the server runs out of connections long before CPU.

![Two hundred app instances share twenty server links through PgBouncer in transaction mode](../images/connection-pooling/overview.png)

*A pooler sits between many clients and a few server links.*

This lesson covers connection cost and PgBouncer modes on the server side. Then sizing and monitoring. The API Design course covers the app side pool.

---

## 1. Understanding the Words

Four terms carry this lesson.

- **Backend process:** The PostgreSQL process forked for every client connection.
- **max_connections:** The server limit on open connections. The default is 100.
- **Server side pooler:** A proxy like PgBouncer that holds a few real connections and lends them to many clients.
- **Pool mode:** When the pooler takes a server link back. After the session or the transaction or the statement.

> 💡 **Think of It Like This**
> 
> A small town STD booth has 20 phones and 200 people want to call. Nobody owns a phone for the day. You take one only while you talk and hand it back when you hang up.
> 
> **The phones are server connections and the callers are app clients. The booth keeper is PgBouncer. Holding a phone only for one call is transaction mode.**

---

## 2. Why Each Connection Costs So Much

PostgreSQL forks one backend process per connection.

Each process takes several megabytes and thousands of them fight over memory and locks. MySQL uses one thread per connection which is lighter but still limited.

![Two hundred connect attempts meet a limit of 100 and half are turned away](../images/connection-pooling/refused.png)

*App pools multiply until the server says no.*

App instances times pool size must stay under max_connections with room for admin links.

---

## 3. PgBouncer Pool Modes

The mode decides how long a client keeps a server link.

| Mode | Server link returns | Use it when |
|---|---|---|
| Session | When the client disconnects | You need every session feature |
| Transaction | After COMMIT or ROLLBACK | Most web apps and the usual choice |
| Statement | After each statement | Rare and no multi statement transactions |

![In transaction mode a link is lent per transaction and session state does not survive](../images/connection-pooling/modes.png)

*Transaction mode reuses links between transactions.*

Transaction mode breaks session state. A plain SET leaks to the next client. Session advisory locks and temp tables stay on a shared link. SQL PREPARE breaks too. PgBouncer 1.21 and newer can track protocol level prepared statements once max_prepared_statements is configured.

```sql
SET LOCAL statement_timeout = '5s';
SELECT pg_advisory_xact_lock(42);
CREATE TEMP TABLE batch_ids (id bigint) ON COMMIT DROP;
```

These forms end with the transaction so they are safe.

> **Golden Rule**
> 
> Golden Rule: in transaction mode keep all state inside the transaction.

---

## 4. Sizing and Other Poolers

A pooler lets thousands of client connections share a small number of server connections.

```plaintext
[pgbouncer]
pool_mode = transaction
max_client_conn = 5000
default_pool_size = 20
max_prepared_statements = 100
```

- **RDS Proxy**: Managed pooling for Amazon RDS and Aurora with IAM auth and failover help.
- **pgcat**: A newer PostgreSQL pooler with sharding and load balancing across replicas.

Serverless functions need a pooler because each cold copy opens its own connection.

---

## 5. Watching Connections

pg_stat_activity shows every backend and what it is doing.

```sql
SELECT state, count(*) FROM pg_stat_activity GROUP BY state;
ALTER SYSTEM SET idle_in_transaction_session_timeout = '30s';
SELECT pg_reload_conf();
```

Many idle rows mean pools are too big. Rows in idle in transaction hold locks and block vacuum until the timeout ends them.

---

## 6. A Real Story: The Festival Rush

A music festival ticket site in Ziro opened sales at 10:00.

> 💡 **Step by Step**
> 
> - Owner Hibu Tama scaled the app from 8 to 20 instances with a pool of 10 each.
> - Half the new instances failed with too many clients already.
> - Developer Kago Yami added PgBouncer in transaction mode with 20 server links and sales went through.

---

## 7. Simulating the Pooler

The demo counts refusals without a pooler and then runs 200 clients through 20 server links.

The code needs Node.js 18 or newer and uses no packages.

```js
const MAX_CONNECTIONS = 100;
const INSTANCES = 20;
const POOL_SIZE = 10;

let open = 0;
let refused = 0;
for (let i = 0; i < INSTANCES * POOL_SIZE; i++) {
  if (open < MAX_CONNECTIONS) open++;
  else refused++;
}
console.log("Without a pooler");
console.log(`  clients asking: ${INSTANCES * POOL_SIZE}`);
console.log(`  server connections: ${open} of ${MAX_CONNECTIONS}`);
console.log(`  refused: ${refused}`);

const SERVER_POOL = 20;
const CLIENTS = 200;
const TX_EACH = 5;
const TX_TICKS = 2;
const THINK_TICKS = 18;
const clients = Array.from({ length: CLIENTS }, (_, i) => ({ readyAt: i % 20, doneTx: 0, busyUntil: -1 }));
let tick = 0;
let peakServer = 0;
let peakWaiting = 0;
let finished = 0;
while (finished < CLIENTS) {
  let busy = clients.filter((c) => c.busyUntil > tick).length;
  let waiting = 0;
  for (const c of clients) {
    if (c.doneTx === TX_EACH || c.busyUntil > tick || c.readyAt > tick) continue;
    if (busy < SERVER_POOL) {
      busy++;
      c.busyUntil = tick + TX_TICKS;
      c.readyAt = c.busyUntil + THINK_TICKS;
      c.doneTx++;
      if (c.doneTx === TX_EACH) finished++;
    } else waiting++;
  }
  peakServer = Math.max(peakServer, busy);
  peakWaiting = Math.max(peakWaiting, waiting);
  tick++;
}
console.log("Transaction mode pooler");
console.log(`  clients connected: ${CLIENTS}`);
console.log(`  refused: 0`);
console.log(`  peak server connections: ${peakServer} of ${SERVER_POOL}`);
console.log(`  peak clients waiting: ${peakWaiting}`);
console.log(`  ticks to finish: ${tick}`);
```

Save the file as connection-pooling.mjs and run `node connection-pooling.mjs` in a terminal.

```plaintext
Without a pooler
  clients asking: 200
  server connections: 100 of 100
  refused: 100
Transaction mode pooler
  clients connected: 200
  refused: 0
  peak server connections: 20 of 20
  peak clients waiting: 0
  ticks to finish: 100
```

Here is what each part of the code does.

1. The first loop opens 200 connections against a limit of 100.
2. Each client runs 5 transactions of 2 ticks with 18 idle ticks between.
3. A client holds a server link only while its transaction runs.
4. The loop records peak busy links and waiting clients.

Notice that 20 links served 1000 transactions because clients spend most of their time thinking.

Try these changes yourself.

1. Set THINK_TICKS to 8 and watch clients start to wait.
2. Drop SERVER_POOL to 10 and see how many ticks the work takes.
3. Let one client hold its link for 50 ticks.

---

## 8. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Why not raise max_connections to 5000? | Each PostgreSQL connection is a process and thousands thrash memory and locks. |
| What breaks in transaction mode? | Session SET and SQL PREPARE along with advisory locks and temp tables. |
| How do you find leaked transactions? | Look for idle in transaction rows in pg_stat_activity and set a timeout. |

---

## 9. Quick Revision

The lesson in five lines.

- PostgreSQL runs one process per connection and MySQL one thread.
- Instances times pool size must stay under max_connections.
- PgBouncer transaction mode is the usual choice and session mode keeps every feature.
- Keep state inside the transaction with SET LOCAL and transaction level locks.
- Watch idle and idle in transaction rows and set idle_in_transaction_session_timeout.

This completes Module 14. The next lesson **Zero Downtime Migrations** shows how to change a live schema without stopping the app.
