# Connection Pooling

*AI Engineer › FastAPI › Performance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/connection-pooling

The Database module mentioned connection pooling briefly while setting up PostgreSQL. This topic covers it properly because pool settings decide how many requests can talk to the database at once and what happens when there are more.

Opening a database connection is expensive. PostgreSQL starts a new server process for each one and there is a TCP handshake and often TLS and a login. A pool opens connections once and lends them out again and again.

![A connection pool reusing connections no reconnect cost per request](../images/connection-pooling/1786061359160-570242207.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A Mumbai team ran four Gunicorn workers on each of three servers with the SQLAlchemy defaults. On sale days PostgreSQL started refusing logins with too many clients already. The maths explained it. Each worker could hold up to 15 connections so twelve workers could ask for 180 while the database allowed 100. They lowered max_overflow and moved to a shared pooler. The errors stopped and latency became steady.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a pool every request pays the full connection cost. With a badly sized pool requests either queue for a connection or the app opens more connections than the database can accept.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A connection pool keeps a set of open connections and hands one to each request for as long as it needs it. Sizing it correctly means knowing your traffic and the database limit.

---

## 2. Core Concepts

### 2.1 What a connection pool does

When code calls engine.connect() or opens a Session the pool hands out an idle connection or opens a new one if allowed. When the block ends the connection goes back to the pool instead of being closed. SQLAlchemy create_engine uses QueuePool for PostgreSQL and MySQL and file based SQLite by default.

### 2.2 pool_size and max_overflow

pool_size is how many connections the pool keeps open. max_overflow is how many extra connections it may open during a burst. These are closed again when returned. The SQLAlchemy defaults are pool_size=5 and max_overflow=10 so one engine can hold up to 15 connections. Remember this limit is per process. Every worker and every server has its own pool.

### 2.3 Sizing the pool correctly

Worst case connections equal pool_size plus max_overflow times workers times servers. That number must stay below the database max_connections which is 100 by default in PostgreSQL and lower on many small managed plans. Leave headroom for migrations and admin tools. A bigger pool is not always faster because the database itself slows down with too many active connections.

### 2.4 Pool exhaustion

When every connection is checked out the next request waits up to pool_timeout seconds which is 30 by default. Then SQLAlchemy raises TimeoutError. Exhaustion usually means the pool is too small or a slow query or a leaked session is holding connections.

| Setting | Controls | SQLAlchemy default |
|---|---|---|
| pool_size | Connections kept open in the pool | 5 |
| max_overflow | Extra connections allowed during a burst | 10 |
| pool_timeout | Seconds to wait for a free connection | 30 |
| pool_recycle | Replace connections older than this many seconds | -1 which means never |
| pool_pre_ping | Test a connection before handing it out | False |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow tuning connection pooling**
> 
> - Write down workers per server and servers and the database max_connections.
> - Pick pool_size and max_overflow so the worst case total stays under that limit with headroom.
> - Turn on pool_pre_ping and set pool_recycle below any idle timeout on the database or load balancer.
> - Expose or log pool stats and watch checked out connections under real load.
> - Adjust using those numbers and not guesses.

![A new connection opened every single request real overhead every time](../images/connection-pooling/1786061361139-388157722.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each request borrows a connection and returns it. If the pool is too small requests wait for a free one. If the total across all workers is too large the database refuses new connections or slows down for everyone.

![A pool_size too small causing requests to queue and wait too large wasting database resources](../images/connection-pooling/1786061362727-757012391.png)

---

## 5. Examples

### 5.1 A simple example

Check the worst case connection count before you deploy. The plans below assume 4 workers on each of 2 servers.

```python
def total_connections(pool_size: int, max_overflow: int, workers: int, instances: int) -> int:
    return (pool_size + max_overflow) * workers * instances

db_limit = 100
plans = {"default settings": (5, 10, 4, 2), "tuned settings": (5, 5, 4, 2), "oversized": (20, 10, 4, 2)}
for name, plan in plans.items():
    worst_case = total_connections(*plan)
    verdict = "fits" if worst_case <= db_limit else "exceeds"
    print(f"{name}: up to {worst_case} connections, {verdict} the limit of {db_limit}")
```

The output shows default settings: up to 120 connections exceeds the limit of 100 then tuned settings: up to 80 connections fits the limit of 100 then oversized: up to 240 connections exceeds the limit of 100. The defaults are already too many for this setup.

### 5.2 A slightly bigger example

An internal endpoint that reports pool stats so you can watch them under load. The script sends ten requests and then reads the stats.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text

engine = create_engine("sqlite:///./pool_demo.db", pool_size=3, max_overflow=2, pool_timeout=10)
app = FastAPI()

@app.get("/db-check")
def db_check():
    with engine.connect() as conn:
        return {"db": conn.execute(text("SELECT 1")).scalar_one()}

@app.get("/internal/pool")
def pool_stats():
    pool = engine.pool
    return {"size": pool.size(), "checked_out": pool.checkedout(), "idle": pool.checkedin(), "overflow": pool.overflow()}

client = TestClient(app)
for _ in range(10):
    client.get("/db-check")
print(client.get("/internal/pool").json())
```

It prints {'size': 3, 'checked_out': 0, 'idle': 1, 'overflow': -2}. Ten requests needed only one real connection because each returned it before the next one started. overflow is negative while the pool has opened fewer than pool_size connections. Protect such an endpoint or log these numbers instead of exposing them publicly.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Heroku and AWS RDS Proxy and Supabase all offer shared connection poolers in front of PostgreSQL because many app instances with their own pools can exhaust the database. PgBouncer is the open source tool most of these build on or resemble.

---

## 6. Code Implementation

Production style settings for a sync engine and an async engine. The URL names the driver explicitly so the code does not depend on which driver SQLAlchemy picks by default.

```python
from sqlalchemy import create_engine
from sqlalchemy.ext.asyncio import create_async_engine

engine = create_engine(
    "postgresql+psycopg://user:pass@localhost/mydb",
    pool_size=10,
    max_overflow=5,
    pool_timeout=30,
    pool_recycle=1800,
    pool_pre_ping=True,
)

async_engine = create_async_engine(
    "postgresql+asyncpg://user:pass@localhost/mydb",
    pool_size=10,
    max_overflow=5,
    pool_timeout=30,
    pool_recycle=1800,
    pool_pre_ping=True,
)
```

This needs psycopg and asyncpg installed and a running PostgreSQL. With 4 workers on 2 servers it allows at most 120 connections. Reduce the numbers if your database limit is lower.

---

## 7. Libraries & Ecosystem

- SQLAlchemy QueuePool for sync engines and AsyncAdaptedQueuePool for create_async_engine.
- NullPool for cases where something else such as PgBouncer already pools connections.
- PgBouncer and AWS RDS Proxy as shared poolers between many app instances and the database.
- PostgreSQL pg_stat_activity view for seeing open connections from the database side.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes the connection setup cost from almost every request.
- pool_pre_ping and pool_recycle replace dead connections before a request hits them.
- Caps the number of connections each process can open which protects the database.

### 8.2 Limitations

- Settings apply per process so it is easy to multiply past the database limit when you add workers.
- A pool hides leaks for a while. A session that is never closed holds its connection until the pool runs dry.
- Tuning needs real traffic numbers and has to be revisited when you scale.

### 8.3 Alternatives to consider

When many app instances share one database put a pooler such as PgBouncer in transaction mode between them and the database. Each app instance then uses a small pool or NullPool. Note that PgBouncer transaction mode does not support some session features such as session level prepared statements so check your driver settings.

---

## 9. Best Practices

- Compute the worst case total across all workers and servers before choosing pool_size and max_overflow.
- Always close sessions with a with block or a yield dependency so connections go back to the pool.
- Turn on pool_pre_ping and set pool_recycle below any idle timeout in front of the database.
- Watch checked out connections and pool timeouts in your metrics.

---

## 10. Real Company Usage

The SQLAlchemy documentation on connection pooling describes QueuePool and the pre ping and recycle options used in this lesson.

Managed PostgreSQL services publish connection limits per plan and recommend a pooler once you run many app instances.

PgBouncer is widely deployed in front of PostgreSQL for exactly this reason and Azure Database for PostgreSQL flexible server even ships it as a built in option.

---

## 11. Hands-on Project

A script that shows pooling in action using a local SQLite file. It counts how many real connections are opened for 100 queries with and without a pool and then exhausts a small pool on purpose.

```python
import time
from sqlalchemy import create_engine, event, text
from sqlalchemy.exc import TimeoutError as PoolTimeout
from sqlalchemy.pool import NullPool

def count_new_connections(engine, queries: int = 100) -> int:
    opened = 0

    @event.listens_for(engine, "connect")
    def on_connect(dbapi_connection, connection_record):
        nonlocal opened
        opened += 1

    for _ in range(queries):
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
    return opened

pooled = create_engine("sqlite:///./pool_test.db", pool_size=5, max_overflow=2)
unpooled = create_engine("sqlite:///./pool_test.db", poolclass=NullPool)
print("pooled engine opened", count_new_connections(pooled), "connections for 100 queries")
print("NullPool engine opened", count_new_connections(unpooled), "connections for 100 queries")

small = create_engine("sqlite:///./pool_test.db", pool_size=2, max_overflow=1, pool_timeout=1)
held = [small.connect() for _ in range(3)]
print(small.pool.status())
start = time.perf_counter()
try:
    small.connect()
except PoolTimeout:
    print(f"fourth checkout timed out after {time.perf_counter() - start:.1f}s")
for conn in held:
    conn.close()
print("after release checked out:", small.pool.checkedout())
```

Run it and you should see this output. Delete pool_test.db afterwards.

```text
pooled engine opened 1 connections for 100 queries
NullPool engine opened 100 connections for 100 queries
Pool size: 2  Connections in pool: 0 Current Overflow: 1 Current Checked out connections: 3
fourth checkout timed out after 1.0s
after release checked out: 0
```

---

## 12. Production Tips & Debugging

- TimeoutError QueuePool limit reached means the pool is exhausted. Look for slow queries or sessions that are never closed before making the pool bigger.
- too many clients already from PostgreSQL means the total across all processes is too high. Lower the per process pool or add a pooler.
- Errors such as server closed the connection unexpectedly after idle periods are fixed by pool_pre_ping and pool_recycle.

> **Common mistake**
> 
> Raising pool_size to fix slow requests without doing the per worker maths. Twelve workers with pool_size=20 and max_overflow=10 can ask for 360 connections and bring down a database that allows 100.

---

## 13. Summary

Connection pooling reuses open database connections across requests. Size it from the worst case total across every worker and server and keep that under the database limit.

- pool_size and max_overflow apply per process and default to 5 and 10.
- Use pool_pre_ping and pool_recycle to avoid stale connections and watch pool stats under load.
- The next topic covers Compression which shrinks response payloads for faster transfer.

