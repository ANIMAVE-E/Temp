# Async Optimization

*AI Engineer › FastAPI › Performance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/async-optimization

This module is about measuring and improving the speed of a FastAPI app. It starts with async because that is where the most common performance mistakes hide. It builds on the Async Programming module where you met async def and await and asyncio.gather.

The most damaging mistake is calling a blocking function inside an async def endpoint. One such call freezes the event loop so every other request on that worker waits too.

![Async code done wrong blocking the event loop no real benefit sometimes worse](../images/async-optimization/1786061305666-216223403.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A Gurugram team switched all their endpoints to async def expecting a big speedup. Under load nothing improved and some endpoints got slower. The cause was a sync database driver and the requests library called directly inside the async functions. Each call froze the event loop so requests were handled one at a time. Moving to an async driver from the Database module and httpx.AsyncClient gave them the gain they expected.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Writing async def does not make code fast. It only helps when every slow operation inside is awaited and non blocking. One hidden blocking call quietly turns a concurrent server into a serial one.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Async optimization means three things. Make sure nothing blocks the event loop. Run independent waits concurrently. Measure before and after so you know the change helped.

---

## 2. Core Concepts

### 2.1 The blocking call trap

FastAPI runs async def endpoints directly on the event loop. A blocking call such as time.sleep or requests.get or a sync database query stops the loop until it returns so no other request can make progress. FastAPI runs plain def endpoints in a thread pool instead so a blocking call there only ties up one thread.

### 2.2 Choosing async compatible libraries

Inside async def every I/O call needs an async version that you await. Use httpx.AsyncClient instead of requests and SQLAlchemy AsyncSession with asyncpg or aiosqlite instead of a sync session and aiofiles or a thread for file access. If you must use a blocking library either declare the endpoint with plain def or wrap the call in await asyncio.to_thread(func).

### 2.3 Using gather for independent operations

When calls do not depend on each other asyncio.gather starts them together and waits for all. Total time drops from the sum of the waits to roughly the longest single wait. If one call needs the result of another they must stay sequential.

### 2.4 Profiling before optimizing

Find the slow part before changing code. Log timings per step with time.perf_counter or use a profiler such as py-spy or pyinstrument. Then run a small load test before and after the change and compare.

| Mistake | Fix |
|---|---|
| Blocking call inside async def | Use an async library or await asyncio.to_thread or make the endpoint plain def |
| Awaiting independent calls one after another | Run them together with asyncio.gather |
| Optimizing without numbers | Measure with timings or a profiler first |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow optimizing async code**
> 
> - List every async def endpoint and the calls inside it.
> - Mark any call that is not awaited but does I/O. Those are blocking.
> - Replace them with async versions or move them to a thread.
> - Group independent awaits into asyncio.gather.
> - Load test before and after and keep the change only if the numbers improve.

![time.sleep inside async def blocking everything asyncio.sleep yielding control correctly](../images/async-optimization/1786061308254-760572912.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Sequential awaits add up every wait. asyncio.gather overlaps them so the total is close to the slowest single wait. A blocking call breaks both because nothing else can run while it holds the event loop.

![Sequential awaits summing every wait time asyncio.gather cutting it down to roughly the slowest single wait](../images/async-optimization/1786061309929-867525121.png)

---

## 5. Examples

### 5.1 A simple example

An exchange rate lookup. The bad version calls the blocking httpx.get inside async def. The good version awaits httpx.AsyncClient so the event loop keeps serving other requests during the network wait.

```python
import httpx
from fastapi import FastAPI

app = FastAPI()
RATES_URL = "https://api.example.com/rates/INR"

@app.get("/price-bad/{amount}")
async def price_bad(amount: float):
    rates = httpx.get(RATES_URL, timeout=5).json()
    return {"usd": round(amount * rates["USD"], 2)}

@app.get("/price-good/{amount}")
async def price_good(amount: float):
    async with httpx.AsyncClient(timeout=5) as client:
        response = await client.get(RATES_URL)
    rates = response.json()
    return {"usd": round(amount * rates["USD"], 2)}
```

The two endpoints return the same answer. The difference only appears under load. With 100 users at once the bad version handles one lookup at a time while the good version keeps them all in flight.

### 5.2 A slightly bigger example

Three independent lookups for a dashboard each taking 0.3 seconds. Run first in sequence and then with gather.

```python
import asyncio
import time

async def fetch_profile():
    await asyncio.sleep(0.3)
    return {"name": "Meera"}

async def fetch_orders():
    await asyncio.sleep(0.3)
    return [101, 102]

async def fetch_wallet():
    await asyncio.sleep(0.3)
    return {"balance": 540}

async def sequential():
    return await fetch_profile(), await fetch_orders(), await fetch_wallet()

async def concurrent():
    return await asyncio.gather(fetch_profile(), fetch_orders(), fetch_wallet())

for runner in (sequential, concurrent):
    start = time.perf_counter()
    asyncio.run(runner())
    print(f"{runner.__name__}: {time.perf_counter() - start:.1f}s")
```

The output is sequential: 0.9s then concurrent: 0.3s. Three waits overlap into one.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The FastAPI documentation page on concurrency and async await gives the same rule used in this lesson. Use async def only when the libraries you call support await. Otherwise use plain def and FastAPI will run the function in a thread pool. Following that rule is the first step in any FastAPI performance review.

---

## 6. Code Implementation

Four ways to call the same slow legacy function plus a gather example. Only /bad blocks the event loop.

```python
import asyncio
import time
from fastapi import FastAPI

app = FastAPI()

def legacy_report() -> dict:
    time.sleep(1)
    return {"rows": 42}

@app.get("/bad")
async def bad_endpoint():
    return legacy_report()

@app.get("/sync-def")
def sync_endpoint():
    return legacy_report()

@app.get("/to-thread")
async def to_thread_endpoint():
    return await asyncio.to_thread(legacy_report)

async def fetch_a():
    await asyncio.sleep(1)
    return "a"

async def fetch_b():
    await asyncio.sleep(1)
    return "b"

@app.get("/combined")
async def combined_endpoint():
    a, b = await asyncio.gather(fetch_a(), fetch_b())
    return {"a": a, "b": b}
```

/sync-def and /to-thread both move legacy_report off the event loop. /combined finishes in about 1 second instead of 2 because both waits overlap.

---

## 7. Libraries & Ecosystem

- asyncio with gather and to_thread and sleep.
- httpx.AsyncClient for outbound HTTP and SQLAlchemy AsyncSession with asyncpg for PostgreSQL.
- starlette.concurrency.run_in_threadpool which FastAPI uses for plain def endpoints.
- py-spy and pyinstrument for profiling and Locust or hey or k6 for load testing.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removing one blocking call can multiply throughput under concurrent load.
- gather cuts total wait time for independent calls to about the slowest one.
- Profiling first means effort goes to the real bottleneck.

### 8.2 Limitations

- Blocking calls are easy to miss in code review because they look like normal function calls.
- gather only helps independent operations. Dependent calls stay sequential.
- Async does not speed up CPU heavy work such as image resizing. That needs more processes or a task queue.
- The thread pool behind plain def and to_thread is limited to 40 threads by default in AnyIO so it is not unlimited either.

### 8.3 Alternatives to consider

For CPU heavy work move it out of the request using background workers such as Celery or a process pool. For a library with no async version run it in a thread with asyncio.to_thread or write the endpoint as plain def.

---

## 9. Best Practices

- Use async def only when every I/O call inside is awaited.
- Use plain def for endpoints that must call blocking libraries.
- Use asyncio.gather for independent calls and set timeouts on every external call.
- Measure before and after every optimization.

---

## 10. Real Company Usage

The FastAPI concurrency guide explains when to choose async def and when to choose def. It is the official reference for the rules above.

httpx was built with both a sync and an async client so the same library works in both kinds of endpoints. It is the client FastAPI's own TestClient is built on.

SQLAlchemy 2 added a full asyncio extension with AsyncEngine and AsyncSession so projects can move database work onto the event loop without changing ORMs.

---

## 11. Hands-on Project

A small benchmark you can run on your laptop with no server. It sends five concurrent requests to four endpoints that each wait 0.5 seconds in a different way. httpx.ASGITransport sends the requests straight into the app.

```python
import asyncio
import time
import httpx
from fastapi import FastAPI

app = FastAPI()
DELAY = 0.5

@app.get("/blocking-async")
async def blocking_async():
    time.sleep(DELAY)
    return {"ok": True}

@app.get("/plain-def")
def plain_def():
    time.sleep(DELAY)
    return {"ok": True}

@app.get("/to-thread")
async def to_thread():
    await asyncio.to_thread(time.sleep, DELAY)
    return {"ok": True}

@app.get("/non-blocking")
async def non_blocking():
    await asyncio.sleep(DELAY)
    return {"ok": True}

async def load_test(path: str, requests: int = 5) -> float:
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        start = time.perf_counter()
        responses = await asyncio.gather(*(client.get(path) for _ in range(requests)))
        assert all(r.status_code == 200 for r in responses)
        return time.perf_counter() - start

async def main():
    for path in ["/blocking-async", "/plain-def", "/to-thread", "/non-blocking"]:
        print(f"{path:16} 5 requests in {await load_test(path):.1f}s")

asyncio.run(main())
```

Run it with python and you should see output like this. Only the blocking call inside async def is five times slower because the five requests were forced to run one after another.

```text
/blocking-async  5 requests in 2.5s
/plain-def       5 requests in 0.5s
/to-thread       5 requests in 0.5s
/non-blocking    5 requests in 0.5s
```

---

## 12. Production Tips & Debugging

- If async code shows no speedup under load search for blocking calls first.
- Turn on asyncio debug mode with PYTHONASYNCIODEBUG=1 to log callbacks that hold the loop longer than 100 ms.
- Use gather only for independent calls and add a timeout to each external call.

> **Common mistake**
> 
> Changing def to async def everywhere without changing the libraries. The code looks async but every blocking call now freezes the whole event loop. That is often slower than the plain def version it replaced.

---

## 13. Summary

Async optimization means keeping the event loop free of blocking calls and running independent waits together and proving the gain with measurements.

- A blocking call inside async def stalls every request on that worker.
- Use async libraries or plain def or asyncio.to_thread for blocking code and asyncio.gather for independent calls.
- The next topic covers Connection Pooling which reuses database connections across requests.

