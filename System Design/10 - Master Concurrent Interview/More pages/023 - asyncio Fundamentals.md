# asyncio Fundamentals

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/python-asyncio-fundamentals

*Picture a program that needs to fetch data from twenty different web services and combine the results. Threading could handle this by launching twenty threads but each thread carries real memory overhead and the global interpreter lock still applies to whatever pure Python glue code runs around each request. Asyncio solves this exact same waiting heavy problem in a completely different way by running everything on a single thread and cooperatively switching between thousands of lightweight coroutines the instant any one of them starts waiting on something slow. This topic covers the event loop coroutines and the async and await syntax that together make this cooperative model work.*

---

## 1. What Asyncio Actually Is

Asyncio is a standard library module built around a single threaded event loop that runs many coroutines cooperatively rather than relying on the operating system to schedule separate threads or processes.

Nothing here uses real parallelism at all. Every coroutine still runs on the exact same single thread and the entire model depends on each coroutine voluntarily giving up control whenever it has to wait for something slow.

> 💡 **Definition**
> 
> Asyncio provides a single threaded event loop that runs many coroutines cooperatively and switches between them whenever one voluntarily suspends while waiting on a slow operation.

---

## 2. The Event Loop

The event loop is the central engine that keeps a queue of coroutines ready to run and repeatedly picks the next one to execute until that coroutine either finishes or voluntarily suspends itself.

![A single event loop pulling coroutines from a ready queue and running each one until it suspends at an await point before moving on to the next one](../images/python-asyncio-fundamentals/1788698287452-748402186.png)

---

## 3. Defining A Coroutine

A coroutine is defined with the async def syntax and calling it does not run its body immediately. It instead returns a coroutine object that must be awaited or scheduled before any of its code actually executes.

**python**

```python
async def fetch_page(url):
    print(f"fetching {url}")
    await asyncio.sleep(1)
    return f"content of {url}"
```

*A coroutine function whose body only runs once it is awaited or scheduled on the event loop rather than the moment it is called*

---

## 4. Running A Coroutine

Asyncio dot run is the standard entry point that creates a fresh event loop runs a single top level coroutine to completion and then cleans up the loop afterward.

**python**

```python
async def main():
    result = await fetch_page("https://example.com")
    print(result)

asyncio.run(main())
```

*The standard pattern for starting an asyncio program from ordinary synchronous code*

---

## 5. What Await Actually Does

Await suspends the current coroutine at that exact point and hands control back to the event loop which is then free to run a different coroutine until whatever was awaited actually finishes.

![A coroutine hitting an await on a slow operation and suspending itself so the event loop can run a different coroutine and later resuming the original one exactly where it left off](../images/python-asyncio-fundamentals/1788698288585-259164495.png)

This suspension and resumption happens without ever creating a new thread. The coroutine's local state is preserved automatically and execution simply picks back up from that exact line once the awaited operation completes.

---

## 6. Only Coroutines Can Be Awaited

You can only await something that is itself awaitable such as another coroutine a Task or a Future. Awaiting an ordinary blocking function does nothing useful since a plain function has no concept of suspending itself.

---

## 7. Creating Tasks For Real Concurrency

Simply awaiting one coroutine after another runs them sequentially. Wrapping each coroutine in a Task through asyncio dot create_task schedules it to start running immediately and concurrently with whatever else is happening.

![Three independent tasks scheduled on the event loop at the same time with gather waiting for all three of them to finish before continuing](../images/python-asyncio-fundamentals/1788698289266-935885200.png)

**python**

```python
async def main():
    task1 = asyncio.create_task(fetch_page("url1"))
    task2 = asyncio.create_task(fetch_page("url2"))
    result1 = await task1
    result2 = await task2
```

*Scheduling two coroutines to start running concurrently before awaiting either one of their individual results*

---

## 8. Gather For Running Many Coroutines At Once

Asyncio dot gather takes several coroutines or tasks and runs them all concurrently returning their results together once every single one of them has finished.

**python**

```python
urls = ["url1", "url2", "url3"]
results = await asyncio.gather(*(fetch_page(u) for u in urls))
```

*Running three fetches concurrently and collecting all three results together in one call*

---

## 9. Why Sequential Awaiting Defeats The Purpose

Awaiting each coroutine immediately one after another inside a loop runs them one at a time exactly like ordinary synchronous code since each await blocks that specific line until its own result is ready before the next one even starts.

**python**

```python
# accidentally sequential
for url in urls:
    result = await fetch_page(url)

# actually concurrent
results = await asyncio.gather(*(fetch_page(u) for u in urls))
```

*The same mistake seen with CompletableFuture in the Java section applies here in a slightly different shape*

---

## 10. Asyncio Versus Threading

Both tools help a waiting heavy workload but they achieve it through very different mechanisms. Threading uses many real operating system threads while asyncio uses exactly one thread running many cooperative coroutines.

![Threading using several separate real operating system threads compared with asyncio running many coroutines cooperatively on top of a single thread](../images/python-asyncio-fundamentals/1788698289884-289399493.png)

| Aspect | Threading | Asyncio |
|---|---|---|
| Underlying Mechanism | Multiple real operating system threads | One single thread with cooperative coroutines |
| Switching Trigger | The interpreter periodically switches threads | A coroutine voluntarily suspends at an await point |
| Shared State Risk | Requires locks to avoid classic race conditions | Much lower risk since only one coroutine runs at a time |

---

## 11. The Danger Of Blocking Code Inside A Coroutine

A coroutine that calls an ordinary blocking function instead of an async aware equivalent freezes the entire event loop completely since nothing else can run until that blocking call finally returns.

![A single coroutine calling a blocking function by mistake and freezing the entire event loop so every other coroutine sits stuck even though none of them are actually doing anything](../images/python-asyncio-fundamentals/1788698290500-181122964.png)

**python**

```python
async def bad():
    time.sleep(5)  # blocks the entire event loop for five seconds

async def good():
    await asyncio.sleep(5)  # yields control back to the loop instead
```

*The single most common asyncio mistake and the async aware fix that actually yields control back to the loop*

---

## 12. Running Blocking Code Safely

Code that genuinely must call a blocking function can run it in a separate thread through run_in_executor so the event loop itself stays free to run other coroutines while that blocking call proceeds elsewhere.

**python**

```python
loop = asyncio.get_running_loop()
result = await loop.run_in_executor(None, blocking_function, arg)
```

*Offloading a genuinely blocking call to a background thread so it does not freeze the event loop*

---

## 13. Async Context Managers

Some resources need asynchronous setup or teardown such as an async database connection which is exactly what the async with syntax supports through a class implementing aenter and aexit.

**python**

```python
async with open_connection() as conn:
    await conn.execute(query)
```

*An async context manager handling asynchronous setup and teardown around a database connection*

---

## 14. Async Iteration

Async for supports iterating over a source that produces its items asynchronously such as messages streaming in from a network connection one at a time.

**python**

```python
async for message in websocket:
    await process(message)
```

*Iterating over messages that arrive asynchronously rather than all being available immediately*

---

## 15. Coordinating Coroutines With An Async Queue

Asyncio provides its own Queue class specifically designed for coroutines to safely hand off work between a producer and a consumer running concurrently on the same event loop.

![A producer coroutine placing items onto an async queue while a consumer coroutine independently takes items off that same queue](../images/python-asyncio-fundamentals/1788698291187-37987164.png)

**python**

```python
queue = asyncio.Queue()

async def producer():
    await queue.put(item)

async def consumer():
    item = await queue.get()
```

*A producer and a consumer coroutine coordinating safely through an async queue built specifically for this cooperative model*

---

## 16. Futures Underneath Tasks

A Task is actually a subclass of Future which represents a result that will become available at some point. This mirrors the same underlying concept covered in the Java section's own Future and CompletableFuture topics.

Understanding this shared lineage makes it easier to see why asyncio callbacks and exception handling patterns feel structurally similar to CompletableFuture despite the very different execution model underneath.

---

## 17. Adding A Callback To A Task

Add_done_callback attaches a function that runs automatically once a Task finishes which is occasionally useful for lower level code that cannot simply await the task directly.

**python**

```python
task = asyncio.create_task(fetch_page(url))
task.add_done_callback(lambda t: log_completion(t.result()))
```

*Running a callback automatically once the task finishes rather than awaiting it directly at that point in the code*

---

## 18. Structured Concurrency With Task Groups

Newer versions of Python introduce TaskGroup which manages a set of related tasks together and automatically cancels the remaining ones if any single task in the group raises an exception.

**python**

```python
async with asyncio.TaskGroup() as tg:
    tg.create_task(fetch_page(url1))
    tg.create_task(fetch_page(url2))
```

*A group of related tasks that fail together if any single one of them raises an exception rather than failing silently on their own*

This mirrors the structured concurrency idea introduced in the Java virtual threads topic and reflects a broader trend across languages toward treating related concurrent tasks as one unit rather than as independent fire and forget work.

---

## 19. Cancelling A Task

Calling cancel on a Task requests that it stop at its next await point by raising a CancelledError inside it which the coroutine can catch to perform any needed cleanup before actually stopping.

**python**

```python
task = asyncio.create_task(long_running())
task.cancel()
try:
    await task
except asyncio.CancelledError:
    print("task was cancelled")
```

*Requesting cancellation and handling the resulting exception cleanly*

---

## 20. Timeouts On A Coroutine

Asyncio dot wait_for wraps a coroutine with a timeout and raises a TimeoutError if it has not finished within that bounded amount of time rather than waiting on it indefinitely.

**python**

```python
try:
    result = await asyncio.wait_for(fetch_page(url), timeout=5)
except asyncio.TimeoutError:
    result = None
```

*Giving up on a slow fetch after five seconds instead of waiting on it forever*

---

## 21. Handling Exceptions In Gather

By default a single failing coroutine inside gather immediately raises that exception to the caller. Passing return_exceptions as true instead collects every exception alongside the successful results rather than stopping at the first failure.

**python**

```python
results = await asyncio.gather(*coros, return_exceptions=True)
for r in results:
    if isinstance(r, Exception):
        handle_failure(r)
```

*Collecting both successes and failures from a batch of concurrent coroutines instead of stopping at the first exception*

---

## 22. Sleeping Without Blocking

Asyncio dot sleep suspends only the calling coroutine and yields control back to the event loop for that duration which is the async aware equivalent of the ordinary blocking time dot sleep function.

Reaching for the blocking version by mistake instead of the async one is exactly the same freezing mistake covered earlier in this topic and is worth calling out again here since it is such a common typo level error.

---

## 23. Locks And Synchronization Inside Asyncio

Asyncio provides its own Lock Semaphore and Event classes that mirror the threading module's equivalents but are designed specifically to be awaited by coroutines rather than blocking an entire thread.

**python**

```python
lock = asyncio.Lock()
async with lock:
    await update_shared_state()
```

*An async lock used with async with so acquiring it suspends the coroutine rather than blocking a thread while waiting*

These primitives matter far less often than their threading equivalents since only one coroutine ever runs at a time in the first place but they remain useful whenever a coroutine itself performs a multi step operation that another coroutine could interleave with.

---

## 24. Why Asyncio Fits IO Bound Servers So Well

A web server handling thousands of simultaneous connections where each one spends most of its time waiting on a client or a downstream call is precisely the workload asyncio was designed to make cheap without needing thousands of real threads.

---

## 25. Real World Example A Concurrent Web Crawler

A crawler that needs to fetch hundreds of pages can launch every fetch as its own task and gather them together finishing in roughly the time of the single slowest fetch rather than the sum of every fetch.

---

## 26. Real World Example A Chat Server

A chat server handling many simultaneous client connections is a natural fit for asyncio since each connection spends the overwhelming majority of its time simply waiting for the next message to arrive.

---

## 27. Real World Example Rate Limited API Calls

A client that must call an external API without exceeding a fixed number of concurrent requests can pair an asyncio Semaphore with gather so every coroutine still runs concurrently while never exceeding that limit.

---

## 28. Asyncio Versus Multiprocessing For CPU Work

Asyncio provides no help at all for CPU bound work since a coroutine performing heavy computation still occupies the single event loop thread exactly like a blocking call would. That kind of work still belongs to multiprocessing from the previous topic.

---

## 29. Common Mistakes Engineers Make

- Calling a blocking function directly inside a coroutine and freezing the entire event loop
- Awaiting each coroutine sequentially in a loop instead of scheduling them concurrently with gather or create_task
- Forgetting that asyncio never provides true parallelism since it still runs everything on one single thread
- Not handling CancelledError when a task genuinely needs cleanup before it stops
- Letting one failing coroutine inside gather silently stop the collection of every other result without return_exceptions

---

## 30. A Short Checklist Before Shipping Async Code

1. Search the codebase for any blocking call that should be an async aware equivalent or run in an executor
2. Confirm independent coroutines are scheduled with create_task or gather rather than awaited sequentially
3. Confirm a timeout exists anywhere the code depends on a call that could hang indefinitely
4. Confirm cancellation is handled cleanly wherever a task might legitimately need to stop early

---

## 31. Why Interviewers Test This

This topic tests whether a candidate understands cooperative concurrency as its own distinct model rather than confusing it with threading simply because both solve a similar sounding waiting heavy problem.

A strong candidate can explain exactly why a single blocking call anywhere in a coroutine can freeze an entire asyncio application including every other unrelated coroutine.

---

## 32. How To Explain This Cleanly In An Interview

1. Define asyncio as a single threaded event loop running many coroutines cooperatively
2. Explain that await suspends a coroutine and hands control back to the loop rather than blocking a thread
3. Explain that gather or create_task are required for coroutines to actually run concurrently rather than sequentially
4. Mention that a single blocking call inside a coroutine can freeze the entire event loop

---

## 33. Common Misconceptions

- Asyncio does not provide true parallelism and still runs every coroutine on one single thread
- Awaiting several coroutines in a plain loop does not run them concurrently and instead runs them one at a time
- Async code is not automatically safe from every race condition though the risk is far lower than with real threads
- A coroutine function does not run any of its own code the instant it is called and only runs once awaited or scheduled

---

## 34. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does calling a coroutine function not immediately run any of its code
2. What real difference exists between asyncio and threading even though both help waiting heavy workloads
3. Why does a single blocking call inside one coroutine freeze every other coroutine as well
4. What is the correct way to run several coroutines concurrently rather than sequentially

> 💡 **Self Check**
> 
> If you can explain why awaiting coroutines in a plain loop is a common mistake without looking it up you have genuinely internalized this topic.

---

## 35. Key Terminology Recap

- The event loop is the engine that runs many coroutines cooperatively on a single thread
- A coroutine defined with async def only runs once it is awaited or scheduled as a task
- Await suspends the current coroutine and hands control back to the loop until the awaited operation finishes
- Gather and create_task are the standard tools for running several coroutines concurrently rather than sequentially

---

## 36. Key Takeaway

1. Asyncio solves waiting heavy workloads through cooperative single threaded coroutines rather than real threads
2. A coroutine must voluntarily suspend at an await point for any other coroutine to get a turn to run
3. A single blocking call inside a coroutine can freeze the entire event loop including every unrelated coroutine
4. Gather and tasks are required to run several coroutines concurrently rather than one after another
