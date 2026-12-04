# Concurrent Requests

*AI Engineer › FastAPI › Async Programming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/concurrent-requests

This final topic of the module ties everything together. It explains how FastAPI handles many client requests at the same time and where async helps and where it does not.

Getting this right stops you from both overestimating and underestimating what async buys you in a real deployment.

![Many clients one FastAPI process requests genuinely handled concurrently](../images/concurrent-requests/1786058084136-740262938.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team assumed converting every endpoint to async def would improve performance under load. A CPU heavy image processing endpoint showed no improvement and actually got worse because the computation now blocked the event loop. Async concurrency helps I/O bound waiting and not CPU bound computation. Running several worker processes was the right fix.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Misunderstanding what async solves leads teams to apply it as a blanket fix. They miss the real bottleneck when the actual problem is CPU bound work.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Async concurrency shines for I/O bound requests. It lets one process handle many waiting requests at once while CPU bound work needs a different scaling approach.

---

## 2. Core Concepts

### 2.1 How one process handles many requests

A single async FastAPI process runs one event loop. While one request awaits a database reply the loop picks up another request. Hundreds of waiting requests share one thread this way and none of them needs its own thread. Plain def endpoints add a thread pool of 40 threads on top for sync code.

### 2.2 I/O-bound versus CPU-bound requests

An I/O bound request spends most of its time waiting on a network or a database or a disk. Async lets other requests use that waiting time. A CPU bound request spends its time computing such as resizing images or running a model on the CPU. There is no waiting to share so async does not help. In standard CPython the global interpreter lock (GIL) also lets only one thread run Python code at a time so extra threads do not help pure Python computation either.

### 2.3 Scaling with worker processes

Separate processes each have their own interpreter and their own GIL. Running several worker processes lets CPU bound requests use several cores at once. You start them with uvicorn main:app --workers 4 or fastapi run main.py --workers 4. A common starting point is one worker per CPU core.

### 2.4 Combining both approaches

A typical production deployment runs several worker processes. Each one runs its own event loop that handles many concurrent I/O bound requests. This gets the benefit of both approaches.

| Workload Type | What Actually Helps |
|---|---|
| I/O-bound (waiting on network database) | async concurrency within one process |
| CPU-bound (heavy computation) | Multiple worker processes for real parallelism |

One more row matters in practice. A CPU bound function written as async def is the worst case. It neither waits nor runs in the thread pool so it freezes the event loop and every other request in that process waits too.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow reasoning about concurrency**
> 
> - Find out whether the bottleneck is I/O waiting or CPU computation. Profile or time the endpoint.
> - For I/O bound work use async def and run independent calls concurrently.
> - For CPU bound work scale with multiple worker processes or a process pool.
> - Combine both in a real deployment and measure throughput under realistic load.

![I/O bound requests where async handles many well CPU bound requests where async alone does not help](../images/concurrent-requests/1786058086253-629431473.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A production deployment combines both. Several worker processes spread over CPU cores and each process handles many concurrent I/O bound requests through async.

![One async process handling many concurrent I/O bound requests multiple worker processes adding genuine parallel CPU work too](../images/concurrent-requests/1786058087959-918442603.png)

---

## 5. Examples

### 5.1 A simple example

One hundred concurrent requests hit an endpoint that awaits for one second. They all finish in about one second because the event loop overlaps the waiting.

```python
import asyncio
import time
import httpx
from fastapi import FastAPI

app = FastAPI()

@app.get("/io-bound")
async def io_bound_endpoint():
    await asyncio.sleep(1)
    return {"status": "done"}

async def main():
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        start = time.perf_counter()
        responses = await asyncio.gather(*(client.get("/io-bound") for _ in range(100)))
        print(len(responses), "requests in", f"{time.perf_counter() - start:.1f} s")

asyncio.run(main())
```

```text
100 requests in 1.0 s
```

### 5.2 A slightly bigger example

Now a CPU bound endpoint written as plain def. It runs in the thread pool but the GIL lets only one thread compute at a time. Four requests at once take roughly four times as long as one.

```python
import asyncio
import time
import httpx
from fastapi import FastAPI

app = FastAPI()

def count_up(n: int) -> int:
    total = 0
    for i in range(n):
        total += i
    return total

@app.get("/cpu-bound")
def cpu_bound_endpoint():
    return {"total": count_up(30_000_000)}

async def timed(client, count):
    start = time.perf_counter()
    await asyncio.gather(*(client.get("/cpu-bound") for _ in range(count)))
    return time.perf_counter() - start

async def main():
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        one = await timed(client, 1)
        four = await timed(client, 4)
    print(f"1 request: {one:.1f} s")
    print(f"4 requests at once: {four:.1f} s")
    print(f"ratio: {four / one:.1f}x")

asyncio.run(main())
```

```text
1 request: 0.5 s
4 requests at once: 1.8 s
ratio: 3.5x
```

Exact times depend on your machine. The ratio close to the request count is the point. The threads took turns instead of running in parallel.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team deployed their FastAPI app with several worker processes behind a load balancer so CPU heavy report generation could use several cores. Each worker still used async internally to handle many concurrent I/O bound API requests at the same time.

---

## 6. Code Implementation

An I/O bound endpoint and a CPU bound one side by side. The CPU loop is a stand in for real heavy work such as image resizing.

```python
import asyncio
from fastapi import FastAPI

app = FastAPI()

@app.get("/io-bound")
async def io_bound_endpoint():
    await asyncio.sleep(1)
    return {"status": "done"}

@app.get("/cpu-bound")
def cpu_bound_endpoint():
    total = 0
    for i in range(50_000_000):
        total += i
    return {"total": total}
```

---

## 7. Libraries & Ecosystem

- Uvicorn serves FastAPI and can start several worker processes with --workers.
- The fastapi run command wraps Uvicorn with production defaults and also accepts --workers.
- Gunicorn with a Uvicorn worker class is still common in older deployments.
- concurrent.futures.ProcessPoolExecutor runs CPU bound functions on other cores from inside async code.
- Load balancers and Kubernetes spread incoming requests across worker processes and containers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Async concurrency handles many I/O bound requests with little memory per request.
- Multiple worker processes give real parallelism for CPU bound work.
- Combining both suits a typical mixed production workload.

### 8.2 Limitations

- Async alone does nothing for CPU bound bottlenecks and a CPU loop in async def blocks the whole event loop.
- Each worker process holds its own copy of the app and any loaded model so memory grows with every worker.
- Workers do not share in-memory state. Caches and sessions need Redis or a database.
- Finding the right worker count takes measurement under realistic load.

### 8.3 Alternatives to consider

For heavy CPU work inside a request you can push it to a process pool with loop.run_in_executor and a ProcessPoolExecutor as the hands-on project shows. For sustained heavy jobs that take seconds or minutes a background job queue covered in the next module fits better than doing the work inside the request at all.

---

## 9. Best Practices

- Find out whether the bottleneck is I/O bound or CPU bound before choosing how to scale.
- Run multiple worker processes in production or multiple containers for parallelism and resilience.
- Never run heavy CPU work directly inside async def. Use a process pool or a job queue.
- Measure throughput under realistic load instead of assuming async solves every performance problem.

---

## 10. Real Company Usage

FastAPI's deployment documentation covers running several worker processes with fastapi run --workers or uvicorn --workers and recommends one container with a single process when Kubernetes already handles replication.

Load testing tools such as Locust and k6 are widely used to measure how I/O bound and CPU bound endpoints behave under concurrent load before launch.

Heavy CPU work such as video encoding or report generation is commonly moved to dedicated worker processes through task queues like Celery or RQ rather than handled inside API requests.

---

## 11. Hands-on Project

This project compares running a CPU bound function on threads versus a process pool. It fires four concurrent requests at each route using httpx.ASGITransport.

```python
import asyncio
import time
from concurrent.futures import ProcessPoolExecutor
from contextlib import asynccontextmanager
import httpx
from fastapi import FastAPI

def count_up(n: int) -> int:
    total = 0
    for i in range(n):
        total += i
    return total

pool = None

@asynccontextmanager
async def lifespan(app: FastAPI):
    global pool
    pool = ProcessPoolExecutor(max_workers=4)
    yield
    pool.shutdown()

app = FastAPI(lifespan=lifespan)

@app.get("/cpu-thread")
def cpu_in_thread():
    return {"total": count_up(30_000_000)}

@app.get("/cpu-process")
async def cpu_in_process():
    loop = asyncio.get_running_loop()
    total = await loop.run_in_executor(pool, count_up, 30_000_000)
    return {"total": total}

async def timed(client, path, count=4):
    start = time.perf_counter()
    await asyncio.gather(*(client.get(path) for _ in range(count)))
    return time.perf_counter() - start

async def main():
    async with lifespan(app):
        transport = httpx.ASGITransport(app=app)
        async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
            await timed(client, "/cpu-process")
            thread_time = await timed(client, "/cpu-thread")
            process_time = await timed(client, "/cpu-process")
    print(f"4 requests on threads: {thread_time:.1f} s")
    print(f"4 requests on processes: {process_time:.1f} s")
    print(f"speedup: {thread_time / process_time:.1f}x")

if __name__ == "__main__":
    asyncio.run(main())
```

```text
4 requests on threads: 1.8 s
4 requests on processes: 0.5 s
speedup: 3.5x
```

The thread route takes about four times one request because the GIL serialises the work. The process route runs the four calculations on separate cores. Your numbers will vary by machine and core count. The first timed call warms up the pool because worker processes start on demand. Keep the if __name__ guard since macOS and Windows start pool processes by re-importing the file.

---

## 12. Production Tips & Debugging

- If performance under load disappoints despite async check whether the slow endpoint is CPU bound.
- If every endpoint slows down when one is busy look for CPU work or blocking calls inside async def.
- Watch per worker memory when adding workers especially when each worker loads an ML model.
- Measure real throughput with a load testing tool instead of reasoning from theory alone.

> **Common mistake**
> 
> Converting a CPU bound endpoint to async def and expecting it to get faster. Async only helps I/O bound waiting and the CPU loop now also blocks every other request on that event loop.

---

## 13. Summary

Async concurrency helps I/O bound requests scale within one process. CPU bound work needs multiple processes for real parallelism.

- A real production deployment combines worker processes with async inside each worker.
- Identify the actual bottleneck before choosing a scaling strategy.
- This completes Module 19. The next module covers Background Tasks running work outside the request response cycle.

