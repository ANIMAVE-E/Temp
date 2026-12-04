# await

*AI Engineer › FastAPI › Async Programming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/await

The previous topic showed that calling an async def function does not run its body. It only creates a coroutine object. This topic looks at await itself and at the very common mistake of forgetting it.

await runs a coroutine to completion and hands back its result. While that coroutine waits on I/O the current function pauses and the event loop is free to run other requests in the meantime.

![A coroutine created await making it actually run pausing if it genuinely needs to wait](../images/await/1786057917182-554819351.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team chasing a confusing bug saw one endpoint return a 500 Internal Server Error while the logs said the response could not be serialised. A little higher in the logs sat a RuntimeWarning: coroutine was never awaited. The call to an async database query had no await in front of it so the endpoint tried to return a coroutine object instead of user data. Adding the await fixed it at once.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Calling an async function without await does not run it at all. Python just creates a coroutine object and the real error appears somewhere else. That makes the bug slow and confusing to trace.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> await is what actually runs a coroutine and retrieves its real result. It pauses only the current function and not the whole application.

---

## 2. Core Concepts

### 2.1 await actually runs the coroutine

Calling an async function without await only creates a coroutine object. Not a single line of the function body runs. The database query is never sent and the HTTP call is never made. await is what hands the coroutine to the event loop and drives it until it returns a value.

### 2.2 Pausing only the current function

When the awaited coroutine reaches a point where it must wait such as a network reply or asyncio.sleep the current function is suspended at that await. The event loop uses that gap to run other coroutines. When the reply arrives the function resumes on the next line with the result. Only real waiting frees the loop. A long CPU loop inside an async function never reaches an await so it blocks everything.

### 2.3 await only works inside async functions

await is only valid inside an async def function. Writing it inside a plain def function is a SyntaxError raised before the program even starts. The exceptions you may meet are interactive shells such as Jupyter or python -m asyncio which allow await at the top level for convenience.

### 2.4 The most common async mistake

Forgetting await is one of the most common async bugs because Python does not raise an error at the call site. It only prints a RuntimeWarning saying the coroutine was never awaited. The coroutine object then flows onward and breaks somewhere else. In FastAPI the usual symptom is a 500 error when the response cannot be converted to JSON. In plain logic a check like if user is always true because a coroutine object is truthy.

| Code | Result |
|---|---|
| some_async_function() | Returns an unrun coroutine object |
| await some_async_function() | Actually runs it returns the real result |

### 2.5 What you can await

await works on awaitable objects. The three you will meet are coroutines from async def functions and Task objects from asyncio.create_task and Future objects used inside libraries. A normal value is not awaitable. Writing await time.sleep(1) fails with TypeError because time.sleep returns None and blocks the whole loop while doing it. The async version is await asyncio.sleep(1).

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using await correctly**
> 
> - Call an async function from inside another async def function.
> - Place await directly in front of that call.
> - The coroutine runs. If it has to wait on I/O the current function pauses and the event loop runs other work.
> - When it finishes the real result is returned and execution continues on the next line.

![await being valid syntax only inside an async function](../images/await/1786057921669-698445783.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram compares the two paths. A missing await sends an unrun coroutine object into the rest of the code where it fails later. Correct usage runs the query and returns the real result.

![A missing await returning an unrun coroutine object await used correctly returning the real result](../images/await/1786057919619-870467403.png)

---

## 5. Examples

### 5.1 A simple example

The same async function is called twice. The first call has no await and gives back a coroutine object. The second call uses await and gives back the actual integer.

```python
import asyncio

async def get_price(item: str) -> int:
    await asyncio.sleep(0.1)
    return 499

async def main():
    without_await = get_price("book")
    print(type(without_await).__name__)

    with_await = await get_price("book")
    print(type(with_await).__name__, with_await)

asyncio.run(main())
```

```text
coroutine
int 499
```

The first line also triggers RuntimeWarning: coroutine 'get_price' was never awaited on stderr. That warning is the clue to look for in real logs.

### 5.2 A slightly bigger example

When one call needs the result of another the awaits must run one after another. Here the orders lookup needs the user first so the total time is the sum of both waits.

```python
import asyncio
import time

async def get_user(user_id: int) -> dict:
    await asyncio.sleep(0.2)
    return {"id": user_id, "name": "Priya", "city": "Pune"}

async def get_orders(user: dict) -> list:
    await asyncio.sleep(0.3)
    return [{"order_id": 101, "user": user["name"]}]

async def get_profile(user_id: int) -> dict:
    user = await get_user(user_id)
    orders = await get_orders(user)
    return {"user": user["name"], "orders": len(orders)}

start = time.perf_counter()
profile = asyncio.run(get_profile(7))
print(profile)
print(f"took about {time.perf_counter() - start:.1f} seconds")
```

```text
{'user': 'Priya', 'orders': 1}
took about 0.5 seconds
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team found that user data sometimes came back as a 500 error from their API after a refactor. The cause was a missing await in front of an async ORM query. They enabled the unused-coroutine check in mypy in their CI pipeline and the same class of bug was caught at review time from then on.

---

## 6. Code Implementation

An async endpoint correctly awaiting a simulated async database call. asyncio.sleep stands in for the time a real database round trip takes.

```python
import asyncio
from fastapi import FastAPI

app = FastAPI()

async def fetch_user_from_db(user_id: int):
    await asyncio.sleep(0.1)
    return {"id": user_id, "name": "Priya"}

@app.get("/users/{user_id}")
async def get_user(user_id: int):
    user = await fetch_user_from_db(user_id)
    return user
```

---

## 7. Libraries & Ecosystem

- Python asyncio is the standard library that provides the event loop await relies on.
- Async database drivers and ORMs such as asyncpg and SQLAlchemy AsyncSession expose methods that must be awaited.
- httpx.AsyncClient and aiofiles give awaitable HTTP calls and file reads.
- mypy with the unused-coroutine code and Pyright with reportUnusedCoroutine flag a missing await before the code runs.
- asyncio debug mode turned on with asyncio.run(main(), debug=True) or PYTHONASYNCIODEBUG=1 shows where a never awaited coroutine was created.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Runs a coroutine and returns its real result in clean readable syntax.
- Pauses only the current function so other requests keep moving in the meantime.
- Reads top to bottom like normal code even when several async calls are chained.

### 8.2 Limitations

- A forgotten await does not fail at the call site. Python only prints a warning and the error appears later.
- await is only valid inside async functions so the async style spreads up through every caller.
- Awaiting independent calls one after another wastes the time async could save.

### 8.3 Alternatives to consider

For independent async calls that do not depend on each other running them concurrently is faster than awaiting them one after another. Async Tasks and Concurrent Requests later in this module cover asyncio.gather and create_task for exactly this.

---

## 9. Best Practices

- Put await in front of every call to an async function unless you deliberately turn it into a task.
- Turn on mypy unused-coroutine or Pyright reportUnusedCoroutine in CI.
- Never call blocking functions such as time.sleep or requests.get inside async def. Use their async versions and await them.
- Look for independent awaits in a row that could run concurrently instead.

---

## 10. Real Company Usage

Async database layers such as SQLAlchemy 2.x with AsyncSession need await on every execute and commit call. A single missing await there is the classic source of a 500 error.

Async HTTP clients such as httpx.AsyncClient return coroutines from get and post. Code that skips await gets no response object at all.

Type checkers catch this mistake before it ships. mypy reports an unused coroutine with the error code unused-coroutine and Pyright has the reportUnusedCoroutine rule. Many teams turn these on in CI.

---

## 11. Hands-on Project

This project runs a correct endpoint and a broken copy side by side with FastAPI TestClient so you can see both outcomes without starting a server.

```python
import asyncio
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

async def fetch_user_from_db(user_id: int):
    await asyncio.sleep(0.1)
    return {"id": user_id, "name": "Priya"}

@app.get("/users/{user_id}")
async def get_user(user_id: int):
    user = await fetch_user_from_db(user_id)
    return user

@app.get("/broken/{user_id}")
async def get_user_broken(user_id: int):
    user = fetch_user_from_db(user_id)
    return user

client = TestClient(app, raise_server_exceptions=False)
good = client.get("/users/7")
print(good.status_code, good.json())
bad = client.get("/broken/7")
print(bad.status_code, bad.text)
```

```text
200 {'id': 7, 'name': 'Priya'}
500 Internal Server Error
```

The working route returns the user. The broken route returns a 500 error because FastAPI tries to turn a coroutine object into JSON and fails. Your terminal also shows RuntimeWarning: coroutine 'fetch_user_from_db' was never awaited. Try adding the missing await to the broken route and run the file again to see both lines return 200.

---

## 12. Production Tips & Debugging

- If a response fails with a serialisation error or a 500 check for a missing await first.
- Search the logs for RuntimeWarning: coroutine was never awaited. It names the exact function.
- Run locally with asyncio debug mode to see where the unawaited coroutine was created.
- Seeing TypeError object NoneType can't be used in 'await' expression means you awaited a normal function. Remove that await or use the async version.

> **Common mistake**
> 
> Calling an async function without await and getting back a coroutine object instead of the actual result. Python only prints a RuntimeWarning so the bug surfaces later as a 500 error or a strange if check that is always true.

---

## 13. Summary

await actually runs a coroutine and returns its real result. It pauses only the current function while the event loop keeps other work moving.

- A forgotten await is a common silent mistake worth guarding against with type checkers.
- await is only valid inside an async def function.
- Dependent calls must be awaited in order while independent calls can run concurrently.
- The next topic covers Async Endpoints applying these ideas to real FastAPI routes.

