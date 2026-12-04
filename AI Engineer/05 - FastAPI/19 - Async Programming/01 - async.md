# async

*AI Engineer › FastAPI › Async Programming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/async

Most code examples so far used plain `def` functions and they worked well. This module explains `async`. It covers what the keyword really changes and how FastAPI treats async and normal endpoints differently and when async actually helps.

Writing `async def` turns a function into a coroutine function. Calling it gives you a coroutine which is a piece of work that can pause while it waits for something such as a network reply. While it is paused the event loop runs other coroutines so one process can serve many waiting requests at the same time.

![An async def function becoming a coroutine able to genuinely pause and resume](../images/async/1786057860230-992764183.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A fintech team in Mumbai changed a slow endpoint from `def` to `async def` because they heard async is faster. Inside it they kept using the `requests` library to call a bank API that took about two seconds. Under load the whole service froze. Even the health check stopped answering. The reason was that `requests.get` blocks and inside an async function it blocked the single event loop that served every request. Switching to `httpx.AsyncClient` with `await` fixed it. The lesson was that async only helps when the waiting itself is async.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Web APIs spend most of their time waiting for databases and other APIs and files. If each waiting request holds up a worker the server needs many threads or processes to stay responsive which costs memory and money.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> async lets a function pause at a waiting point and hand control back to the event loop. Thousands of requests can wait at the same time in one process. Using it wrongly can also freeze the whole server so you need to understand it before using it.

---

## 2. Core Concepts

### 2.1 What async def actually creates

Calling a normal function runs its body straight away. Calling an `async def` function does not run the body. It returns a coroutine object that describes the work. Nothing happens until something runs that coroutine.

### 2.2 Coroutines need awaiting

A coroutine runs when you `await` it inside another coroutine or when you pass it to `asyncio.run()` at the top level of a script. FastAPI awaits your async endpoints for you. The next topic covers `await` in depth.

### 2.3 The event loop

The event loop is a scheduler that runs on one thread. It runs one coroutine until that coroutine reaches an `await` on something that is not ready yet such as a network reply. Then it switches to another coroutine that is ready. This is called cooperative multitasking because each coroutine must give up control at an await. A coroutine that never awaits or that calls blocking code holds the loop and every other request waits.

### 2.4 How FastAPI runs def and async def endpoints

FastAPI treats the two kinds differently. An `async def` endpoint runs directly on the event loop. A plain `def` endpoint runs in a thread pool so blocking code inside it does not freeze the loop. So a plain `def` endpoint that calls `requests` is safe. An `async def` endpoint that calls `requests` or `time.sleep` is the dangerous case.

### 2.5 async is not automatically faster

async only helps while waiting for I/O such as network calls and database queries and file reads. It does nothing for CPU heavy work like resizing images or running a model on the CPU. That work never awaits so it simply holds the event loop until it finishes.

| Function Style | Behaviour While Waiting |
|---|---|
| def endpoint in FastAPI | Runs in a worker thread. Blocking waits are fine but each one holds a thread |
| async def with await on async I/O | Pauses and lets the event loop serve other requests |
| async def with blocking calls | Blocks the whole event loop and every other request waits |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing def or async def**
> 
> - Look at what the endpoint waits on.
> - If it uses async libraries such as httpx.AsyncClient or an async database driver use `async def` and `await` them.
> - If it uses blocking libraries such as requests or a sync database driver use plain `def`.
> - If it does heavy CPU work keep it out of async code and move it to a worker process.
> - Never call blocking functions inside `async def`.

![A regular function running start to finish blocking an async function able to pause at await points](../images/async/1786057862572-957696549.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The right choice depends on what an endpoint does. Waiting on async I/O fits `async def` while pure computation or blocking libraries fit plain `def`.

![An endpoint doing I/O waiting fitting async def well an endpoint doing pure CPU work being fine with plain def too](../images/async/1786057864117-435206818.png)

Uvicorn runs one event loop per worker process. With four workers you have four event loops. Inside each one async endpoints share the loop and plain def endpoints share a thread pool that holds 40 threads by default. Choosing the right style for each endpoint keeps both the loop and the pool free.

---

## 5. Examples

### 5.1 A simple example

Calling an async function gives a coroutine object. `asyncio.run` actually runs it and returns the value.

```python
import asyncio
import inspect


def sync_greet(name: str) -> str:
    return f"Hello, {name}"


async def async_greet(name: str) -> str:
    await asyncio.sleep(0)
    return f"Hello, {name}"


print(sync_greet("Priya"))

coro = async_greet("Priya")
print(type(coro).__name__, inspect.iscoroutine(coro))

print(asyncio.run(coro))

```

Output:

```text
Hello, Priya
coroutine True
Hello, Priya
```

### 5.2 A slightly bigger example

Three fake API calls that each wait one second. The first version waits with blocking `time.sleep` and the second with `asyncio.sleep`. `asyncio.gather` starts all three together and a later topic in this module covers it properly.

```python
import asyncio
import time


async def fetch_with_blocking_sleep(name: str) -> str:
    time.sleep(1)
    return name


async def fetch_with_async_sleep(name: str) -> str:
    await asyncio.sleep(1)
    return name


async def main():
    start = time.perf_counter()
    await asyncio.gather(*(fetch_with_blocking_sleep(n) for n in ["a", "b", "c"]))
    print(f"blocking sleep: {time.perf_counter() - start:.1f}s")

    start = time.perf_counter()
    await asyncio.gather(*(fetch_with_async_sleep(n) for n in ["a", "b", "c"]))
    print(f"async sleep:    {time.perf_counter() - start:.1f}s")


asyncio.run(main())

```

Output:

```text
blocking sleep: 3.0s
async sleep:    1.0s
```

The blocking version never gives control back so the three calls run one after another. The async version pauses at each await so all three waits overlap.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An endpoint that builds a travel quote calls three partner APIs for flights and hotels and cabs. Each call takes around 800 ms mostly spent waiting on the network. Written with async HTTP calls the three waits overlap and the endpoint answers in about 800 ms instead of about 2.4 seconds. The servers do no extra work. They simply stop waiting in a line.

---

## 6. Code Implementation

An app with one endpoint of each kind. The price endpoint waits on another API so it uses `async def` with `httpx.AsyncClient`. The GST endpoint only does quick math so plain `def` is fine.

```python
import httpx
from fastapi import FastAPI

app = FastAPI()


@app.get("/price/{symbol}")
async def get_price(symbol: str):
    async with httpx.AsyncClient(timeout=5) as client:
        response = await client.get(f"https://api.example.com/prices/{symbol}")
    return {"symbol": symbol, "price": response.json()["price"]}


@app.get("/gst")
def calculate_gst(amount: float):
    return {"amount": amount, "gst": round(amount * 0.18, 2)}

```

The URL here is a placeholder. Point it at a real API to try it.

---

## 7. Libraries & Ecosystem

- asyncio is the standard library module that provides the event loop and `asyncio.run` and `asyncio.sleep`.
- Uvicorn is the ASGI server that runs FastAPI and its event loop. uvloop can replace the default loop for extra speed.
- httpx.AsyncClient and aiohttp are async HTTP clients. requests is blocking.
- Async database drivers include asyncpg for PostgreSQL and Motor or PyMongo async for MongoDB and SQLAlchemy has an async mode.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- One process can keep thousands of slow I/O requests waiting at once without a thread for each.
- Several independent waits in one request can overlap which cuts response time.
- Fits modern async database drivers and HTTP clients and LLM SDKs that offer async clients.

### 8.2 Limitations

- No benefit for CPU bound work which needs worker processes instead.
- Forgetting an await gives you a coroutine object instead of a value and a RuntimeWarning.
- One blocking call inside async def stalls every request on that worker.
- Every library in the waiting path must support async to get the benefit.

### 8.3 Alternatives to consider

For blocking libraries keep plain `def` endpoints and let FastAPI use its thread pool. Inside async code you can push a blocking call to a thread with `await asyncio.to_thread(func)`. For CPU heavy work use a process pool or a task queue such as Celery.

---

## 9. Best Practices

- Use async def when the endpoint awaits async libraries for network or database work.
- Use plain def when the endpoint calls blocking libraries.
- Never call time.sleep or requests or other blocking functions inside async def.
- Do not mark every function async out of habit. Plain def is not slower for quick logic.

---

## 10. Real Company Usage

FastAPI itself is built on Starlette and Uvicorn which are async from the ground up and its documentation explains the def versus async def choice in detail.

Popular SDKs such as the OpenAI and Anthropic Python SDKs ship both a sync client and an async client so async web servers can call LLMs without blocking.

Database libraries such as SQLAlchemy and asyncpg provide async APIs because most web API time is spent waiting on the database.

---

## 11. Hands-on Project

Measure the difference yourself. The app has three endpoints that each wait one second in a different way. The test sends five requests at the same time to each endpoint through `httpx.ASGITransport` which calls the app directly without starting a server.

```python
import asyncio
import time

import httpx
from fastapi import FastAPI

app = FastAPI()


@app.get("/async-good")
async def async_good():
    await asyncio.sleep(1)
    return {"ok": True}


@app.get("/async-bad")
async def async_bad():
    time.sleep(1)
    return {"ok": True}


@app.get("/sync-def")
def sync_def():
    time.sleep(1)
    return {"ok": True}


async def time_five_requests(path: str) -> float:
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        start = time.perf_counter()
        await asyncio.gather(*(client.get(path) for _ in range(5)))
        return time.perf_counter() - start


async def main():
    for path in ["/async-good", "/async-bad", "/sync-def"]:
        seconds = await time_five_requests(path)
        print(f"{path:12} 5 requests took {seconds:.1f}s")


asyncio.run(main())

```

Output:

```text
/async-good  5 requests took 1.0s
/async-bad   5 requests took 5.0s
/sync-def    5 requests took 1.0s
```

The async endpoint with `await asyncio.sleep` overlaps all five waits. The async endpoint with `time.sleep` blocks the event loop so the requests run one by one. The plain def endpoint is fine because FastAPI runs it in the thread pool. Try changing the count to 60 and see the def endpoint slow down once the 40 threads are all busy.

---

## 12. Production Tips & Debugging

- If you see a coroutine object where a value was expected or the warning `coroutine ... was never awaited` an await is missing.
- If the whole service freezes when one slow endpoint is busy look for blocking calls inside async def.
- Run asyncio in debug mode with `PYTHONASYNCIODEBUG=1` to get warnings about slow callbacks that block the loop.
- Use async only where the waiting is async. Plain def is a valid choice.

> **Common mistake**
> 
> Changing def to async def and keeping a blocking library such as requests or a sync database driver inside. The endpoint now blocks the event loop and the whole worker becomes slower than before.

---

## 13. Summary

async def creates coroutines that can pause at await points so one event loop can serve many waiting requests. It helps I/O bound work and does nothing for CPU bound work.

- A coroutine runs only when it is awaited or passed to asyncio.run.
- FastAPI runs async def endpoints on the event loop and def endpoints in a thread pool.
- Blocking calls inside async def stall every request on that worker.
- The next topic covers await which is how a coroutine actually runs and pauses.

