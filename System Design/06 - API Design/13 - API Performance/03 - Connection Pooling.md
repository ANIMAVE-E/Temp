# Connection Pooling

*API Design › API Performance*

Source: https://algorithmxlr8.io/api-design/connection-pooling

A cache miss still has to reach the database. If every request opens a fresh connection first then setup becomes the slow part.

![A request asks the pool for an idle connection and runs its query. Below the maximum the pool opens a new one and at the maximum the request waits until it times out](../images/connection-pooling/glance.png)

*The pool hands out connections and makes extra requests wait.*

This lesson covers why connecting is slow and how an app side pool works. Then outgoing HTTP pools and how pools run dry.

---

## 1. Understanding the Words

Four terms carry this topic.

- **Connection pool:** A set of open connections the app reuses across requests.
- **Acquire and release:** Borrow a connection from the pool and hand it back.
- **Acquire timeout:** How long a request waits for a free connection before it fails.
- **Leak:** A connection that is borrowed and never released.

> 💡 **Think of It Like This**
> 
> A trek base in Ladakh keeps five saddled ponies. Saddling a fresh pony takes twenty minutes and a ride takes five. When all five are out the next rider waits and leaves after ten minutes. A rider who never returns his pony shrinks the stable for good.
> 
> **The ponies are connections and saddling is the handshake. Five is the pool max and ten minutes is the acquire timeout. The rider who keeps the pony is a leak.**

---

## 2. Why a New Connection Is Slow

A fresh database connection pays several round trips of setup before your query runs.

![Connecting per request repeats the TCP handshake and TLS handshake and database login before every query while a pooled connection pays them once](../images/connection-pooling/cost.png)

*Setup work repeats on every request without a pool.*

Postgres also starts a server process per connection. Setup often costs more than the query.

---

## 3. The App Side Pool

Most drivers ship a pool. Here is node postgres with the settings that matter.

```js
import pg from "pg";

const pool = new pg.Pool({
  min: 2,
  max: 10,
  connectionTimeoutMillis: 2000,
  idleTimeoutMillis: 30000,
});

const { rows } = await pool.query("SELECT id, name FROM product WHERE id = $1", [42]);
```

| Setting | Meaning |
|---|---|
| min | Connections kept open even when traffic is quiet. |
| max | The hard ceiling for this process. |
| Acquire timeout | How long a request waits for a free slot. Here 2 seconds. |
| Idle timeout | Close a connection unused for this long. Here 30 seconds. |

Small pools often beat big ones. A database runs only a few queries at once per CPU core and extra connections just queue inside it.

![Four instances with a pool of twenty use eighty of the hundred database connections. Scaling to six instances asks for one hundred twenty and some are refused](../images/connection-pooling/budget.png)

*The sum across all instances has to fit the server.*

> **Golden Rule**
> 
> Total connections equal instances multiplied by pool size. Keep that sum below what the database allows with room for admin tools.

When that math breaks a server side pooler like PgBouncer helps. The Database Design course covers it.

---

## 4. Pools for Outgoing HTTP

Calls to other services pay TCP and TLS setup too. An agent keeps sockets open.

```js
import https from "node:https";

const agent = new https.Agent({ keepAlive: true, maxSockets: 50 });

const req = https.get("https://payments.internal/status", { agent }, (res) => res.resume());
```

Since Node.js 19 the global agent keeps connections alive out of the box. Built in fetch reuses connections too.

---

## 5. When the Pool Runs Dry

Exhaustion looks like a slow database but the database is often idle.

- **Symptoms**
- **Causes**

Release in a finally block and keep transactions short. Serverless functions should keep the pool tiny or use a pooler because each copy opens its own connections.

---

## 6. A Real Story: The Apricot Rush

A dried apricot seller in Kargil takes orders through a small API.

> 💡 **Step by Step**
> 
> - Founder Kaneez Fatima saw checkout fail every evening at 7 PM.
> - Developer Mohammad Baqir found the database at 15 percent CPU and the pool at 10 of 10.
> - A coupon check returned early without releasing its connection.
> - A finally block fixed the leak and errors dropped to zero.

---

## 7. Simulating a Pool

Connect costs 30 units and a query 5. A fake clock drives the timeout.

The code needs Node.js 18 or newer and uses no packages.

```js
const CONNECT = 30;
const QUERY = 5;
let clock = 0;
let cost = 0;

class Pool {
  constructor({ max, acquireTimeout }) {
    this.max = max;
    this.timeout = acquireTimeout;
    this.idle = [];
    this.used = new Set();
    this.waiters = [];
    this.created = 0;
  }
  acquire() {
    if (this.idle.length) { const c = this.idle.pop(); this.used.add(c); return Promise.resolve(c); }
    if (this.used.size < this.max) { cost += CONNECT; const c = { id: ++this.created }; this.used.add(c); return Promise.resolve(c); }
    return new Promise((resolve, reject) => this.waiters.push({ resolve, reject, deadline: clock + this.timeout }));
  }
  release(c) {
    this.used.delete(c);
    const w = this.waiters.shift();
    if (w) { this.used.add(c); w.resolve(c); } else this.idle.push(c);
  }
  tick(units) {
    clock += units;
    for (const w of this.waiters.filter((x) => x.deadline <= clock)) {
      this.waiters.splice(this.waiters.indexOf(w), 1);
      w.reject(new Error(`acquire timeout after ${this.timeout} units with ${this.used.size} of ${this.max} in use`));
    }
  }
}

async function handle(pool) {
  const c = await pool.acquire();
  try { cost += QUERY; } finally { pool.release(c); }
}

async function leakyHandle(pool) {
  await pool.acquire();
  cost += QUERY;
}

for (let i = 0; i < 100; i++) cost += CONNECT + QUERY;
console.log(`no pool:   100 requests cost ${cost} units with 100 connects`);

cost = 0;
const pool = new Pool({ max: 5, acquireTimeout: 100 });
await Promise.all(Array.from({ length: 100 }, () => handle(pool)));
console.log(`with pool: 100 requests cost ${cost} units with ${pool.created} connects`);

const leaky = new Pool({ max: 5, acquireTimeout: 100 });
for (let i = 0; i < 5; i++) await leakyHandle(leaky);
console.log(`leak:      ${leaky.used.size} of ${leaky.max} connections never released`);
const result = handle(leaky).then(() => "served", (e) => `error: ${e.message}`);
leaky.tick(50);
console.log(`t=50:      ${leaky.waiters.length} request waiting for a connection`);
leaky.tick(50);
console.log(`t=100:     ${await result}`);
```

Save the file as connection_pooling.mjs and run `node connection_pooling.mjs` in a terminal.

```plaintext
no pool:   100 requests cost 3500 units with 100 connects
with pool: 100 requests cost 650 units with 5 connects
leak:      5 of 5 connections never released
t=50:      1 request waiting for a connection
t=100:     error: acquire timeout after 100 units with 5 of 5 in use
```

Here is what each part does.

1. **Pool** reuses idle connections and opens new ones up to max. Beyond that it queues waiters.
2. **handle** releases inside finally so every path returns the connection.
3. **leakyHandle** never releases and fills the pool.
4. **tick** moves the fake clock and rejects waiters past their deadline.

Notice the pool cuts 3500 units to 650 because only 5 connects happen.

Try these changes yourself.

1. Raise max to 20 and see that cost barely moves.
2. Release one leaked connection before the second tick.
3. Add an idle timeout that closes unused connections.

---

## 8. Interview Questions

These come up in backend rounds.

| Question | Short Answer |
|---|---|
| Why use a connection pool? | It skips the TCP and TLS handshake and database login on every request. |
| How do you size a pool? | Start small near 10 and measure. Instances times pool size must stay under the database limit. |
| Requests time out but the database is idle. Why? | The pool is exhausted by leaked connections or long transactions. |

---

## 9. Quick Revision

Here is the lesson in five lines.

- A new connection pays TCP and TLS setup and database auth.
- A pool has min and max with acquire and idle timeouts.
- Small pools often win and the total must fit the database limit.
- Use keepAlive agents for calls to other services.
- Release in finally and keep transactions short.

The next lesson **Latency Optimization** hunts down the remaining milliseconds in a request.
