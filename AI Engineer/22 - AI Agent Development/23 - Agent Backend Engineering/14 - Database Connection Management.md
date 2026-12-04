# Database Connection Management

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-database-connection-management

A database accepts only a limited number of connections and each one uses memory on the server. Opening a fresh connection for every request is slow and quickly hits that limit when traffic grows. Agents make it worse in a quiet way. A request that takes a connection at the start and keeps it while the model thinks for several seconds holds a scarce resource while doing nothing with it. **Database connection management** means sharing a small pool of open connections among many requests. A request borrows a connection only for the moment it runs a query and returns it at once. Borrowing has a wait limit so overload fails fast with a clear error. Connections are always released even when the code fails.

![A request that needs the database borrows a connection from the pool. It runs the query and gives the connection back at once. Then it calls the model with no connection held](../images/aad-database-connection-management/overview.png)

*Borrow briefly and return quickly.*

This lesson covers connection pools and why agents must not hold connections during model calls. It also covers sizing pools and stopping leaks. A Python example then sends forty scholarship checks at a database that allows ten connections.

---

## 1. Understanding Connections

These words describe how programs share database connections.

- **Connection:** An open link between the app and the database.
- **Max connections:** The most the database server will accept at once.
- **Connection pool:** A set of open connections that requests borrow and hand back.
- **Acquire timeout:** How long a request waits for a free connection before giving up.
- **Connection leak:** A connection that is borrowed and never returned.
- **Pooler:** A separate service like PgBouncer that shares connections across many app servers.

> 💡 **Think of It Like This**
> 
> Think of a block office in Banswara with ten counters for scholarship records. A student who sits at a counter while waiting an hour for a phone call blocks it for everyone in line.
> 
> A better office lets students use a counter only to look up or update a record. They wait for their call on the benches and come back to a free counter after.
> 
> **The ten counters are the pool. Using a counter only for the record is a short borrow. Sitting through the phone call is holding a connection during a model call.**

---

## 2. A Real Story: Too Many Clients

Banswara is a district in southern Rajasthan known as the city of a hundred islands because of the Mahi river backwaters. Many of its families are from tribal communities.

### 2.1 The Setup

A district welfare office in Banswara ran an agent that checked scholarship eligibility for tribal students. It read the student record and asked a model to check the documents and then saved the decision. Officer Kalulal Damor wanted results before the admission deadline. Developer Swati Bhatt opened one database connection at the start of each request and closed it at the end.

### 2.2 What Went Wrong

On the last day hundreds of students applied in a few hours. Each request held its connection through the model check which took several seconds. The database reached its connection limit and new requests failed with too many clients. Some error paths never closed their connections so even after the rush the database stayed full until it was restarted.

Students lost a full day and the deadline had to be extended.

![Each request held a connection. The model call kept it for seconds. The database hit its limit. Students saw too many clients errors](../images/aad-database-connection-management/full.png)

*Idle holders starved busy ones.*

### 2.3 A Managed Pool

Swati changed how connections were used.

> 💡 **Step by Step**
> 
> - A pool kept a fixed number of open connections.
> - Each query borrowed a connection and returned it right away.
> - No connection stayed open while the model worked.
> - Borrowing waited at most five seconds and then returned a busy error.
> - Every borrow used a context manager so release was certain.
> - A pooler sat in front of the database for all servers.

---

## 3. Life of a Pooled Connection

A pool handles the details of opening and reusing connections.

![A pool of open connections supports acquire with a wait limit and use for one short query and release in finally and health checks with recycling](../images/aad-database-connection-management/life.png)

*Four habits of a healthy pool.*

| Setting | Typical Value | Why |
|---|---|---|
| Pool size per server | 5 to 20 | Total must stay under the database limit |
| Acquire timeout | 1 to 5 seconds | Fail fast instead of piling up |
| Max lifetime | 30 to 60 minutes | Recycle connections after network changes |
| Health check | On borrow or idle | Drop broken connections |

Real libraries use the same ideas under their own names. In SQLAlchemy the engine takes `pool_size` and `max_overflow` and `pool_timeout` and `pool_recycle` and `pool_pre_ping`. The pool can open up to pool_size plus max_overflow connections. In asyncpg you call `create_pool` with `min_size` and `max_size` and borrow with `async with pool.acquire() as conn` so the connection always goes back.

> **Golden Rule**
> 
> Never hold a database connection while waiting for a model or an outside API. Borrow it for the query and give it back before the slow call.

---

## 4. Sizing the Pool

The right size comes from the whole system.

- **Add up servers:** Pool size times servers and workers must stay below the database limit. If the pool can grow past its size under load count that extra too.
- **Leave room:** Keep spare connections for admin tools and migrations.
- **Bigger is not faster:** Too many active queries slow the database itself.
- **Use a pooler at scale:** PgBouncer lets many app processes share few real connections. In its transaction mode a real connection is shared between transactions so session settings made with SET and session advisory locks do not carry over. Keep each transaction self contained.
- **Watch wait time:** Long waits for a connection mean the pool or the queries need work.

---

## 5. Stopping Leaks

A leaked connection is gone until the process restarts.

- **Use context managers:** Release in a finally block every time.
- **Short transactions:** Commit or roll back before returning.
- **Timeouts on queries:** A stuck query should not hold a connection forever.
- **Track borrowed count:** Alert when in use stays at the maximum.
- **Test error paths:** Make sure failures return connections too.

---

## 6. A Connection Pool in Python

This example builds a small asyncio pool with a wait limit. Forty scholarship checks arrive at once and the database allows ten connections. Each check runs a query and a three second model call and another query. The first handler holds a connection through the model call. The second borrows only for each query. A third handler forgets to release on an error path.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Queries and the model are short sleeps scaled by SCALE.

```python
import asyncio
import time
from contextlib import asynccontextmanager

SCALE = 0.02
DB_MAX = 10
REQUESTS = 40
MODEL_SECONDS = 3
QUERY_SECONDS = 0.1
ACQUIRE_TIMEOUT = 5


class PoolTimeout(Exception):
    pass


class Pool:
    def __init__(self, size):
        self.free = asyncio.Queue()
        for n in range(size):
            self.free.put_nowait(f"conn-{n + 1}")
        self.in_use = 0
        self.peak = 0

    async def acquire(self):
        try:
            conn = await asyncio.wait_for(self.free.get(), ACQUIRE_TIMEOUT * SCALE)
        except asyncio.TimeoutError:
            raise PoolTimeout("no free connection")
        self.in_use += 1
        self.peak = max(self.peak, self.in_use)
        return conn

    def release(self, conn):
        self.in_use -= 1
        self.free.put_nowait(conn)

    @asynccontextmanager
    async def connection(self):
        conn = await self.acquire()
        try:
            yield conn
        finally:
            self.release(conn)


async def query():
    await asyncio.sleep(QUERY_SECONDS * SCALE)


async def model():
    await asyncio.sleep(MODEL_SECONDS * SCALE)


async def hold_during_model(pool, n):
    async with pool.connection():
        await query()
        await model()
        await query()


async def short_borrows(pool, n):
    async with pool.connection():
        await query()
    await model()
    async with pool.connection():
        await query()


async def leaky(pool, n):
    conn = await pool.acquire()
    await query()
    if n % 4 == 0:
        return "error before release"
    pool.release(conn)


async def run(handler, label):
    pool = Pool(DB_MAX)
    start = time.perf_counter()
    results = await asyncio.gather(*(handler(pool, n) for n in range(REQUESTS)), return_exceptions=True)
    took = (time.perf_counter() - start) / SCALE
    timeouts = sum(isinstance(r, PoolTimeout) for r in results)
    print(f"{label}")
    print(f"  served {REQUESTS - timeouts} of {REQUESTS}  pool timeouts {timeouts}  peak connections {pool.peak}  took {took:.0f} s")
    return pool


async def main():
    print(f"{REQUESTS} scholarship checks arrive at once  database allows {DB_MAX} connections")
    print(f"each check does a query then a {MODEL_SECONDS} s model call then a query  pool wait limit {ACQUIRE_TIMEOUT} s")
    print()
    await run(hold_during_model, "Holding a connection through the model call")
    await run(short_borrows, "Borrowing a connection only for each query")
    pool = Pool(DB_MAX)
    await asyncio.gather(*(leaky(pool, n) for n in range(REQUESTS)), return_exceptions=True)
    print("Forgetting to release on an error path")
    print(f"  connections lost for good {DB_MAX - pool.free.qsize()} of {DB_MAX}")
    try:
        await pool.acquire()
        print("  next request got a connection")
    except PoolTimeout as err:
        print(f"  next request: {err}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as connection_pool.py and run `python connection_pool.py`.

```text
40 scholarship checks arrive at once  database allows 10 connections
each check does a query then a 3 s model call then a query  pool wait limit 5 s

Holding a connection through the model call
  served 20 of 40  pool timeouts 20  peak connections 10  took 7 s
Borrowing a connection only for each query
  served 40 of 40  pool timeouts 0  peak connections 10  took 4 s
Forgetting to release on an error path
  connections lost for good 10 of 10
  next request: no free connection
```

### 6.3 How the Code Works

1. **Pool.acquire.** Waits for a free connection up to the timeout and tracks the peak.
2. **Pool.connection.** A context manager that always hands the connection back.
3. **hold_during_model.** Keeps one connection for the whole request.
4. **short_borrows.** Borrows for each query and holds nothing during the model call.
5. **leaky.** Returns early on some requests without releasing.

Look at the first handler. Only twenty of forty checks were served and twenty hit the pool timeout. Short borrows served all forty in about four seconds with the same ten connections. The leaky handler lost all ten connections. After that no request could get one at all.

### 6.4 Try These Changes Yourself

1. Set the pool size to 20 and rerun the first handler.
2. Make the model call take 6 seconds and compare.
3. Fix the leaky handler with the context manager.

---

## 7. Common Mistakes

These mistakes turn a busy day into an outage.

### 7.1 Mistakes Teams Make

- A new connection for every request.
- Holding connections during model calls.
- Pool sizes that add up past the database limit.
- No acquire timeout so requests pile up.
- Release skipped on error paths.
- No alert on connections in use.

> **Golden Rule**
> 
> Always release connections in a finally block or a context manager. One forgotten error path can drain the whole pool.

---

## 8. Interview Questions

These questions check whether you understand connection management.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why use a connection pool? | Opening connections is slow and databases allow few. |
| Why not keep a connection while the model thinks? | It blocks a scarce resource while doing nothing. |
| What is an acquire timeout? | How long to wait for a free connection before failing. |
| What is a connection leak? | A borrowed connection that is never returned. |
| How do you size pools across servers? | Keep the total below the database limit with room to spare. |
| What does PgBouncer do? | Shares a few real connections among many app processes. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Share a pool of connections.
- Borrow only for queries.
- Never hold one during model calls.
- Set an acquire timeout.
- Release in finally every time.

### 9.2 What Comes Next

Some requests take longer than any gateway allows. The next lesson **Managing Long-Running Requests** covers keeping clients informed while work goes on.

