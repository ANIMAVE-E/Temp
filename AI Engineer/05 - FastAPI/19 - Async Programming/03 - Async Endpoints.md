# Async Endpoints

*AI Engineer › FastAPI › Async Programming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/async-endpoints

Every endpoint in this course so far could have been written as either def or async def and FastAPI handled both correctly. This topic explains how FastAPI runs each style and how to choose between them.

FastAPI does something clever behind the scenes for plain def endpoints. It runs them in a thread pool so a blocking call inside them does not freeze the event loop. async def endpoints get no such protection. They run directly on the event loop and must only await things.

![A path operation declared as def or async def FastAPI handling either correctly](../images/async-endpoints/1786057977644-107328221.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer new to FastAPI was confused that the tutorial examples mixed def and async def as if they were interchangeable. Learning that FastAPI runs plain def endpoints in a thread pool explained it. Both styles work correctly. The choice depends on what the endpoint body actually calls.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Not every library has an async version. Forcing async def everywhere creates friction with sync only dependencies and if a blocking call slips into async def it slows down every other request in the process.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI handles both def and async def endpoints correctly. It runs def in a thread pool automatically so the choice can match what the endpoint body really needs.

---

## 2. Core Concepts

### 2.1 async def endpoints run on the event loop

An async def endpoint runs directly on the event loop. Every await inside it is a point where the loop can switch to another request. This is cheap and lets one process juggle thousands of requests that are waiting on databases or other APIs.

### 2.2 def endpoints run in a thread pool

FastAPI runs a plain def endpoint in a worker thread from a thread pool managed by AnyIO. The pool has 40 threads by default. A blocking call such as time.sleep or a sync database query ties up only that one thread while the event loop keeps serving other requests. The same rule applies to def dependencies.

### 2.3 The wrong choice mixing badly

Calling a blocking function such as time.sleep or requests.get or a sync ORM query directly inside an async def endpoint stalls the whole event loop. No other request in that process can move until it returns. This is the single most damaging mistake in async FastAPI code and it fails quietly as slow responses rather than errors.

### 2.4 Choosing deliberately

Use async def when the endpoint awaits async libraries such as httpx.AsyncClient or an async database driver. Use plain def when the body calls sync only libraries. If an async def endpoint must call one blocking function then push that call to a thread with run_in_threadpool.

| Endpoint Style | How FastAPI Runs It |
|---|---|
| async def | Directly on the event loop |
| def | Automatically in a separate thread pool |

The table hides one important detail. The thread pool is a safety net only for def endpoints. An async def endpoint is trusted to never block so FastAPI does not move it to a thread.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing an endpoint style**
> 
> - Check what the endpoint calls. Is there an async version of the library such as an async database driver or httpx.AsyncClient?
> - If yes write the endpoint as async def and await those calls.
> - If it relies on sync only libraries write it as plain def and let FastAPI use the thread pool.
> - If an async def endpoint needs one blocking call wrap that call with run_in_threadpool.

![An async def endpoint running directly on the event loop a def endpoint running in a thread pool automatically](../images/async-endpoints/1786057979488-985512768.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The deciding question is what the endpoint body calls. Awaitable async libraries point to async def. Sync only libraries point to plain def.

![An endpoint awaiting async libraries fitting async def an endpoint using sync-only libraries being genuinely fine as plain def](../images/async-endpoints/1786057981138-48850527.png)

---

## 5. Examples

### 5.1 A simple example

An async def endpoint calling an external currency rate service with httpx.AsyncClient. The timeout stops a slow upstream service from holding the request forever. The URL is a placeholder so swap in a real service to run it.

```python
import httpx
from fastapi import FastAPI, HTTPException

app = FastAPI()

@app.get("/rates/{currency}")
async def get_rate(currency: str):
    async with httpx.AsyncClient(timeout=5.0) as client:
        response = await client.get(f"https://api.example.com/rates/{currency}")
    if response.status_code != 200:
        raise HTTPException(status_code=502, detail="Rate service failed")
    return response.json()
```

### 5.2 A slightly bigger example

A plain def endpoint using Python's built in sqlite3 module which is sync only. FastAPI runs it in the thread pool automatically so the blocking query does not stall the event loop.

```python
import sqlite3
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

def get_connection():
    conn = sqlite3.connect(":memory:")
    conn.execute("CREATE TABLE products (id INTEGER, name TEXT, price INTEGER)")
    conn.execute("INSERT INTO products VALUES (1, 'Pressure cooker', 1899)")
    return conn

@app.get("/products/{product_id}")
def get_product(product_id: int):
    conn = get_connection()
    row = conn.execute(
        "SELECT id, name, price FROM products WHERE id = ?", (product_id,)
    ).fetchone()
    conn.close()
    return {"id": row[0], "name": row[1], "price": row[2]}

client = TestClient(app)
print(client.get("/products/1").json())
```

```text
{'id': 1, 'name': 'Pressure cooker', 'price': 1899}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team migrated their database layer from a sync ORM to an async driver so they could convert their busiest endpoints from def to async def. Under the same hardware each process handled more concurrent requests because waiting requests no longer each needed a thread from the limited pool.

---

## 6. Code Implementation

Three patterns side by side. The first awaits an async HTTP client. The second is a plain def endpoint calling a sync function. The third is an async def endpoint that still needs one blocking call and hands it to the thread pool with run_in_threadpool.

```python
import hashlib
import httpx
from fastapi import FastAPI
from fastapi.concurrency import run_in_threadpool

app = FastAPI()

@app.get("/external-data")
async def get_external_data():
    async with httpx.AsyncClient(timeout=5.0) as client:
        response = await client.get("https://api.example.com/data")
    return response.json()

def make_thumbnail(data: bytes) -> dict:
    digest = hashlib.sha256(data).hexdigest()[:12]
    return {"processed": True, "size": len(data), "checksum": digest}

@app.post("/process-image")
def process_image():
    return make_thumbnail(b"fake image bytes")

@app.post("/process-image-async")
async def process_image_async():
    return await run_in_threadpool(make_thumbnail, b"fake image bytes")
```

---

## 7. Libraries & Ecosystem

- httpx is a widely used HTTP client with both a sync Client and an AsyncClient for async def endpoints.
- Async database drivers such as asyncpg and Motor and SQLAlchemy AsyncSession fit async def endpoints.
- fastapi.concurrency.run_in_threadpool and asyncio.to_thread run a blocking call in a thread from inside async code.
- AnyIO is the layer FastAPI and Starlette use to manage the thread pool for def endpoints.
- Uvicorn serves the app and runs the event loop that both styles share.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- FastAPI handles both endpoint styles correctly so there is no pressure to convert everything to async.
- async def endpoints use no extra thread per request so they scale well for I/O heavy work.
- Plain def stays a fully supported choice for endpoints built on sync only libraries.

### 8.2 Limitations

- A blocking call inside async def stalls the whole event loop and nothing warns you about it.
- The default thread pool holds 40 threads so many slow def endpoints at once can queue up.
- A mixed codebase needs a shared team rule on when to use which style.

### 8.3 Alternatives to consider

For a blocking call that must happen inside an async def endpoint use await run_in_threadpool(func, args) from fastapi.concurrency or the standard library await asyncio.to_thread(func, args). Both run the call in a worker thread so the event loop stays free. For heavy CPU work a separate worker process or a background job queue fits better.

---

## 9. Best Practices

- Pick the endpoint style from what the body calls and not as a blanket rule.
- Never call time.sleep or requests.get or a sync ORM query directly inside async def.
- Wrap an unavoidable blocking call in async code with run_in_threadpool or asyncio.to_thread.
- Write the team convention down so both styles are used deliberately.

---

## 10. Real Company Usage

FastAPI's own documentation describes this exact rule. Use async def when you await async libraries and plain def when you call libraries that block.

SQLAlchemy 2.x supports both styles. Session for sync code fits def endpoints and AsyncSession with an async driver such as asyncpg fits async def endpoints.

Codebases migrating to async usually convert endpoints one at a time as each underlying library gains an async version. Mixing both styles in one app is normal and fully supported.

---

## 11. Hands-on Project

This project proves the rules with timings. It fires five concurrent requests at three endpoints using httpx.ASGITransport so no server needs to run.

```python
import asyncio
import time
import httpx
from fastapi import FastAPI

app = FastAPI()

@app.get("/async-good")
async def async_good():
    await asyncio.sleep(1)
    return {"style": "async def with await"}

@app.get("/sync-ok")
def sync_ok():
    time.sleep(1)
    return {"style": "def in thread pool"}

@app.get("/async-bad")
async def async_bad():
    time.sleep(1)
    return {"style": "async def with blocking call"}

async def hit(path: str, times: int = 5) -> float:
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        start = time.perf_counter()
        await asyncio.gather(*(client.get(path) for _ in range(times)))
        return time.perf_counter() - start

async def main():
    for path in ["/async-good", "/sync-ok", "/async-bad"]:
        seconds = await hit(path)
        print(f"{path}: 5 requests in {seconds:.0f} s")

asyncio.run(main())
```

```text
/async-good: 5 requests in 1 s
/sync-ok: 5 requests in 1 s
/async-bad: 5 requests in 5 s
```

The async def endpoint with await and the plain def endpoint both finish five requests in about one second. The async def endpoint with a blocking time.sleep takes about five seconds because each request freezes the event loop for the others. Try raising the request count to 50 for /sync-ok and watch the 40 thread pool limit start to show.

---

## 12. Production Tips & Debugging

- If latency jumps for all endpoints when one slow endpoint is busy look for a blocking call inside an async def endpoint.
- Run locally with asyncio debug mode to log callbacks that block the loop for more than 100 ms.
- If def endpoints queue under load check whether the 40 thread pool is saturated by slow sync calls.
- Convert an endpoint to async def only once its libraries truly support async.

> **Common mistake**
> 
> Calling a blocking sync function such as time.sleep or requests.get directly inside an async def endpoint. The whole event loop stalls and every other concurrent request in that process waits.

---

## 13. Summary

FastAPI runs async def endpoints on the event loop and plain def endpoints in a thread pool. Choose the style from what the endpoint body actually calls.

- async def fits endpoints that await async libraries.
- Plain def stays fully legitimate for sync only dependencies and runs in a thread pool.
- Use run_in_threadpool when async code must make one blocking call.
- The next topic covers Async Tasks running several coroutines at the same time with create_task and gather.

