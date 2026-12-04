# Async Tasks

*AI Engineer › FastAPI › Async Programming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/async-tasks

await from the earlier topic runs one coroutine and waits for it right there. asyncio.create_task does something different. It schedules a coroutine to run on the event loop and returns at once so your code can keep going.

This is the core building block for running several independent async operations at the same time. The next topic on Concurrent Requests then looks at how FastAPI handles many client requests at once.

![asyncio.create_task starting a coroutine running independently scheduled right away](../images/async-tasks/1786058029596-135845854.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team called three separate external APIs one after another with an await on each. Their endpoint took the sum of all three response times even though the calls did not depend on each other. Starting all three with gather cut the total wait down to roughly the slowest single call.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Awaiting several independent async calls one after another wastes time. Run together they finish in roughly the time of the slowest one.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> asyncio.create_task schedules a coroutine to run in the background so your code can continue without waiting for it right away.

---

## 2. Core Concepts

### 2.1 create_task versus plain await

Plain await runs one coroutine and waits for it before moving to the next line. create_task wraps the coroutine in a Task and schedules it on the event loop. The task starts running at the next await in your code while your function continues.

### 2.2 A Task object

create_task returns a Task object. A Task is itself awaitable. Awaiting it later gives you its return value or raises the exception it hit. You can also call task.cancel() to stop it or task.done() to check whether it has finished.

### 2.3 asyncio.gather for running several together

asyncio.gather takes several coroutines or tasks and runs them concurrently. It returns their results as a list in the same order you passed them in regardless of which one finished first.

### 2.4 When tasks genuinely help

Tasks help when you have several operations that do not need each other's results. If call B needs the output of call A then B must wait for A and running them together gains nothing.

| Approach | Timing |
|---|---|
| await one then await another | Total time is the sum of both |
| create_task both then await both | Total time is roughly the slower of the two |

### 2.5 What happens when one task fails

With default settings gather raises the first exception it sees to the caller. It does not cancel the other tasks. They keep running in the background and their results are lost. The short script below proves it.

```python
import asyncio
import time

finished = []

async def slow_ok():
    await asyncio.sleep(1)
    finished.append("slow_ok")
    return "ok"

async def fails_fast():
    await asyncio.sleep(0.1)
    raise ValueError("boom")

async def main():
    try:
        await asyncio.gather(slow_ok(), fails_fast())
    except ValueError as e:
        print("gather raised", e)
    await asyncio.sleep(1.2)
    print("finished after gather raised:", finished)

asyncio.run(main())
```

```text
gather raised boom
finished after gather raised: ['slow_ok']
```

asyncio.TaskGroup behaves the other way. When one task inside the group fails the group cancels the remaining tasks and raises the error once all of them have stopped.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using async tasks**
> 
> - Identify several independent async operations needed together.
> - Start each one with create_task or pass them all to gather.
> - Continue other work or await them together straight away.
> - Collect the results once all tasks finish and decide what to do with any failures.

![Plain await running one coroutine and waiting create_task starting it running and continuing immediately](../images/async-tasks/1786058031587-711766268.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

asyncio.gather is the most common way to run several tasks together and collect all their results at once. On Python 3.11 and later asyncio.TaskGroup is a stricter alternative that cancels the remaining tasks when one fails.

![asyncio.gather running task one and task two together both awaited as one combined step](../images/async-tasks/1786058033290-198762733.png)

---

## 5. Examples

### 5.1 A simple example

Start a slow SMS send as a task then do other work while it runs. The total time is the longer of the two and not their sum.

```python
import asyncio
import time

async def send_sms(phone: str) -> str:
    await asyncio.sleep(1)
    return f"SMS sent to {phone}"

async def main():
    start = time.perf_counter()
    task = asyncio.create_task(send_sms("98xxxxxx10"))
    print("task started, doing other work")
    await asyncio.sleep(0.5)
    print(f"other work done at {time.perf_counter() - start:.1f} s")
    result = await task
    print(f"{result} at {time.perf_counter() - start:.1f} s")

asyncio.run(main())
```

```text
task started, doing other work
other work done at 0.5 s
SMS sent to 98xxxxxx10 at 1.0 s
```

### 5.2 A slightly bigger example

gather runs three independent lookups for one city. return_exceptions=True means a failing call comes back as an exception object in the results list instead of raising.

```python
import asyncio
import time

async def fetch_weather(city: str) -> str:
    await asyncio.sleep(1)
    return f"{city}: 31 C"

async def fetch_news(city: str) -> str:
    await asyncio.sleep(1.5)
    return f"{city}: 12 headlines"

async def fetch_traffic(city: str) -> str:
    await asyncio.sleep(0.5)
    raise TimeoutError("traffic service timed out")

async def main():
    start = time.perf_counter()
    results = await asyncio.gather(
        fetch_weather("Indore"),
        fetch_news("Indore"),
        fetch_traffic("Indore"),
        return_exceptions=True,
    )
    for item in results:
        print(repr(item))
    print(f"took about {time.perf_counter() - start:.1f} s")

asyncio.run(main())
```

```text
'Indore: 31 C'
'Indore: 12 headlines'
TimeoutError('traffic service timed out')
took about 1.5 s
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A dashboard endpoint aggregating data from three internal services used asyncio.gather to fetch from all three concurrently. Total response time dropped from the sum of three sequential calls to roughly the time of the slowest one.

---

## 6. Code Implementation

An endpoint fetching from three services concurrently using asyncio.gather.

```python
import asyncio
from fastapi import FastAPI

app = FastAPI()

async def fetch_service_a():
    await asyncio.sleep(1)
    return {"service": "a", "data": 1}

async def fetch_service_b():
    await asyncio.sleep(1)
    return {"service": "b", "data": 2}

async def fetch_service_c():
    await asyncio.sleep(1)
    return {"service": "c", "data": 3}

@app.get("/dashboard")
async def get_dashboard():
    results = await asyncio.gather(
        fetch_service_a(),
        fetch_service_b(),
        fetch_service_c(),
    )
    return {"results": results}

# Takes roughly 1 second total, not 3, since all three run concurrently.
```

---

## 7. Libraries & Ecosystem

- Python asyncio provides create_task and gather and TaskGroup and Semaphore as its core concurrency tools.
- Async HTTP clients like httpx.AsyncClient are commonly used with gather for concurrent external calls.
- Async database drivers such as asyncpg let independent queries run together when each uses its own connection from a pool.
- AnyIO offers task groups with the same idea for libraries that support several async backends.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Cuts total wait time down to roughly the slowest single operation instead of their sum.
- gather gives a clean syntax and returns results in the order you passed them.
- TaskGroup gives safe cancellation when one task fails.

### 8.2 Limitations

- Only helps for independent operations. Calls that depend on each other's results still run in order.
- With plain gather the first exception is raised to the caller but the other tasks keep running in the background. Use return_exceptions=True or a TaskGroup to handle failures deliberately.
- Too much concurrency against a rate limited service or a small database pool can overwhelm it.

### 8.3 Alternatives to consider

For tasks that can fail independently gather with return_exceptions=True collects both results and errors so one failure does not lose the rest. When any failure should abort the whole operation asyncio.TaskGroup from Python 3.11 cancels the other tasks and raises the error.

---

## 9. Best Practices

- Use create_task or gather only for independent async operations.
- Keep a reference to every Task you create. The event loop holds only a weak reference and an unreferenced task can be garbage collected before it finishes.
- Decide whether one failure should cancel the rest. Pick TaskGroup for all or nothing and gather with return_exceptions=True for partial results.
- Cap concurrency with asyncio.Semaphore when calling a rate limited service.

---

## 10. Real Company Usage

Backend for frontend and dashboard endpoints that combine several internal services commonly use gather to keep total latency close to the slowest call.

The Python documentation recommends TaskGroup for structured concurrency in new code on Python 3.11 and later.

Async HTTP clients such as httpx.AsyncClient are routinely paired with gather to call many external APIs at once often with an asyncio.Semaphore to cap how many run together.

---

## 11. Hands-on Project

This project builds a dashboard where one of three services fails. The first route uses gather with return_exceptions=True and still returns partial data. The second route uses TaskGroup for the strict case where every call must succeed.

```python
import asyncio
import time
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

async def fetch_orders(user_id: int):
    await asyncio.sleep(1)
    return {"orders": 4}

async def fetch_wallet(user_id: int):
    await asyncio.sleep(1)
    return {"wallet_balance": 250}

async def fetch_offers(user_id: int):
    await asyncio.sleep(1)
    raise ConnectionError("offers service is down")

@app.get("/dashboard/{user_id}")
async def get_dashboard(user_id: int):
    orders, wallet, offers = await asyncio.gather(
        fetch_orders(user_id),
        fetch_wallet(user_id),
        fetch_offers(user_id),
        return_exceptions=True,
    )
    return {
        "orders": orders,
        "wallet": wallet,
        "offers": None if isinstance(offers, Exception) else offers,
        "errors": [str(x) for x in (orders, wallet, offers) if isinstance(x, Exception)],
    }

@app.get("/dashboard-strict/{user_id}")
async def get_dashboard_strict(user_id: int):
    async with asyncio.TaskGroup() as tg:
        orders = tg.create_task(fetch_orders(user_id))
        wallet = tg.create_task(fetch_wallet(user_id))
    return {"orders": orders.result(), "wallet": wallet.result()}

client = TestClient(app)
start = time.perf_counter()
print(client.get("/dashboard/7").json())
print(f"dashboard took about {time.perf_counter() - start:.0f} s")
start = time.perf_counter()
print(client.get("/dashboard-strict/7").json())
print(f"strict dashboard took about {time.perf_counter() - start:.0f} s")
```

```text
{'orders': {'orders': 4}, 'wallet': {'wallet_balance': 250}, 'offers': None, 'errors': ['offers service is down']}
dashboard took about 1 s
{'orders': {'orders': 4}, 'wallet': {'wallet_balance': 250}}
strict dashboard took about 1 s
```

Both routes finish in about one second even though they make two or three calls that each take a second. The first route shows offers as None and lists the error instead of failing the whole response. Try adding fetch_offers to the TaskGroup route and see the request fail because one task raised.

---

## 12. Production Tips & Debugging

- If a slow endpoint makes several independent calls one after another check whether gather could run them together.
- If a background task seems to vanish check that something still holds a reference to it and that its exception is being retrieved.
- Log every exception object returned by gather with return_exceptions=True so failures are not silently dropped.
- Watch for 429 errors from external services when concurrency is too high.

> **Common mistake**
> 
> Awaiting several independent async calls one after another and missing the chance to run them concurrently with gather. A close second is calling create_task without keeping a reference to the returned Task.

---

## 13. Summary

asyncio.create_task and gather let several independent async operations run concurrently and cut total time down to roughly the slowest single one.

- This only helps for independent operations and not ones depending on each other.
- Handle exceptions in gathered tasks deliberately. gather does not cancel the other tasks while TaskGroup does.
- The next topic covers Concurrent Requests and how FastAPI handles many client requests at the same time.

