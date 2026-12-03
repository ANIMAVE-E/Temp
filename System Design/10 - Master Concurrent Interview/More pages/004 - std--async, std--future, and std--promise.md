# std::async, std::future, and std::promise

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/cpp-std-async-std-future-and-std-promise

*Picture needing to run an expensive calculation on a background thread and simply get its answer back later without manually creating a std thread a shared variable and a mutex just to move one single value across the thread boundary safely. Std async std future and std promise exist precisely for this everyday need. They give C plus plus a higher level way to launch work and retrieve its eventual result that feels remarkably close to the Future and CompletableFuture tools covered earlier in the Java section of this course despite being built from completely different underlying pieces.*

---

## 1. The Problem These Tools Solve

Passing a computed value back from a std thread the way covered in the very first C plus plus topic of this section requires a shared variable protected by a mutex or a condition variable purely to communicate one single result safely.

Std async std future and std promise remove that manual plumbing entirely by giving the language a dedicated built in channel specifically for shipping one result from a producer to a consumer.

This same shared state idea underneath a future and a promise closely parallels the future returned by Java's ExecutorService covered earlier in this course despite the very different surrounding syntax.

---

## 2. Std Async Launches Work And Returns A Future

Std async takes a callable and its arguments exactly like std thread does but instead of returning a thread object it returns a std future that will eventually hold whatever value that callable returns.

![Calling std async with a function which the runtime may run immediately on a new thread or defer to run later on the calling thread depending on the launch policy chosen](../images/cpp-std-async-std-future-and-std-promise/1788701566181-184493238.png)

**cpp**

```cpp
std::future<int> result = std::async(computeExpensiveValue, 42);
int value = result.get();
```

*Launching a computation asynchronously and later blocking to retrieve its eventual result*

---

## 3. Retrieving A Result With Get

Calling get on a std future blocks the calling thread until the underlying computation actually finishes and then returns its value exactly once since a plain future can only be consumed a single time.

![Calling get on a future blocking the caller until the underlying computation finishes and then returning the result or rethrowing whatever exception it raised](../images/cpp-std-async-std-future-and-std-promise/1788701567078-322878835.png)

---

## 4. Launch Policies

Std async accepts an optional launch policy controlling whether the work must run asynchronously on a new thread or may instead run lazily on the calling thread only once get is actually called.

![The async launch policy guaranteeing execution on a new thread compared with the deferred launch policy which runs the work lazily on the calling thread only when get is called](../images/cpp-std-async-std-future-and-std-promise/1788701568360-446222722.png)

**cpp**

```cpp
auto f1 = std::async(std::launch::async, work);      // guaranteed new thread
auto f2 = std::async(std::launch::deferred, work);   // runs lazily at get time
```

*Explicitly choosing between guaranteed asynchronous execution and lazy deferred execution*

---

## 5. Why The Default Policy Surprises People

Leaving the launch policy unspecified allows the implementation to freely choose either async or deferred which means code that assumes a new thread always starts immediately can be surprised when it actually runs lazily inside a later get call instead.

> **Practical Note**
> 
> Explicitly passing std launch async is the safest choice whenever code genuinely depends on the work starting immediately on a separate thread.

---

## 6. Exceptions Cross The Thread Boundary Too

An exception thrown inside the callable passed to std async is captured rather than lost and is rethrown in the calling thread the exact moment get is called on the corresponding future.

![An exception thrown inside a worker thread being stored inside the shared state between the future and its source and rethrown in the calling thread the moment get is called](../images/cpp-std-async-std-future-and-std-promise/1788701568945-481456677.png)

**cpp**

```cpp
std::future<int> f = std::async(riskyComputation);
try {
    int value = f.get();
} catch (const std::exception& e) {
    handleFailure(e.what());
}
```

*An exception raised inside the asynchronous computation reappearing cleanly in the calling thread's own try catch block*

---

## 7. Std Promise For Manual Control

Std promise gives you direct manual control over exactly when a future's result becomes available rather than relying on std async to manage that timing automatically for you.

![A producer thread holding a promise and calling set value which links through shared state to a consumer thread calling get on the matching future](../images/cpp-std-async-std-future-and-std-promise/1788701567713-372876541.png)

**cpp**

```cpp
std::promise<int> promise;
std::future<int> future = promise.get_future();

std::thread worker([&promise]() {
    promise.set_value(computeResult());
});

int value = future.get();
worker.join();
```

*A promise and its matching future manually wired together across an explicitly created thread*

---

## 8. When Promise Is Necessary Instead Of Async

A promise becomes necessary whenever the code that eventually produces a result does not fit neatly into a single callable passed to async such as a value that arrives through a callback from an external library.

**cpp**

```cpp
std::promise<Response> promise;
auto future = promise.get_future();

legacyClient.sendAsync(request, [&promise](Response r) {
    promise.set_value(r);
});
```

*Bridging a legacy callback based client into a std future through a manually managed promise, mirroring the exact same bridging pattern covered for CompletableFuture in the Java section*

---

## 9. Setting An Exception On A Promise

A promise can also fail its associated future directly through set_exception which propagates that exact exception to whichever thread later calls get on the matching future.

**cpp**

```cpp
try {
    promise.set_value(riskyWork());
} catch (...) {
    promise.set_exception(std::current_exception());
}
```

*Capturing whatever exception occurred and forwarding it to the future through set_exception rather than losing it*

---

## 10. A Future Can Only Be Consumed Once

Calling get a second time on the same std future throws an exception since the standard specifically models a plain future as a single use channel for exactly one result.

---

## 11. Std Shared Future For Multiple Consumers

Calling share on a std future converts it into a std shared_future which can be copied and whose get method can safely be called from multiple different places unlike a plain future's strict single use rule.

![A plain future that can only be consumed once being converted into a shared future which multiple independent consumers can each safely call get on](../images/cpp-std-async-std-future-and-std-promise/1788701569591-18565542.png)

**cpp**

```cpp
std::future<int> f = std::async(compute);
std::shared_future<int> sf = f.share();

// both of these are now safe
int a = sf.get();
int b = sf.get();
```

*Converting a single use future into a shared future so its result can be read safely more than once*

---

## 12. Checking Readiness Without Blocking

Wait_for accepts a duration and returns a status indicating whether the future's result is ready still running or was launched with a deferred policy that has not started yet all without blocking indefinitely the way get does.

**cpp**

```cpp
auto status = future.wait_for(std::chrono::milliseconds(100));
if (status == std::future_status::ready) {
    process(future.get());
} else {
    checkBackLater();
}
```

*Polling a future's readiness without committing to a full blocking wait*

---

## 13. Comparing To Java's Future And CompletableFuture

| Aspect | C++ std::future | Java CompletableFuture |
|---|---|---|
| Chaining Callbacks | Not supported directly on a plain future | Rich chaining through thenApply thenCompose and more |
| Manual Completion | Std promise sets the value manually | CompletableFuture dot complete sets the value manually |
| Multiple Consumers | Requires converting to shared_future first | Supported natively without any conversion step |

C plus plus deliberately keeps this toolkit smaller and lower level which is consistent with the language's general philosophy of paying only for what you explicitly use rather than bundling in a rich chaining API automatically.

---

## 14. Packaged Task For Deferred Invocation

Std packaged_task wraps a callable together with its own future letting the actual invocation happen somewhere else entirely such as being handed off to a thread pool's task queue rather than being called immediately.

**cpp**

```cpp
std::packaged_task<int()> task(computeExpensiveValue);
std::future<int> future = task.get_future();

std::thread worker(std::move(task));
int value = future.get();
worker.join();
```

*Wrapping a task with its own future and running it on a manually created thread while still retrieving its result normally*

This separation between defining a task and deciding when and where it actually runs is exactly what a hand rolled thread pool implementation would build on top of internally.

---

## 15. Building A Minimal Thread Pool Around These Tools

Packaged_task futures and a shared queue together are the standard building blocks for implementing a custom thread pool in C plus plus since the language's standard library does not ship an executor framework the way Java does.

**cpp**

```cpp
std::queue<std::packaged_task<void()>> tasks;
std::mutex queueMutex;

void submit(std::packaged_task<void()> task) {
    std::lock_guard<std::mutex> lock(queueMutex);
    tasks.push(std::move(task));
}
```

*A sketch of the queue a hand rolled thread pool would use internally to hold pending packaged tasks*

> **Coming Later**
> 
> A complete thread pool implementation built from exactly these pieces appears as a full worked example in the concurrency patterns section later in this course.

---

## 16. Std Async Compared To A Manual Thread And Promise

The promise based example shown earlier in this topic manually recreates almost exactly what std async already does internally. This is precisely why async should be the default choice whenever a simple callable already expresses the entire task.

| Aspect | std::async | Manual thread plus promise |
|---|---|---|
| Boilerplate | Minimal since it is a single function call | Requires explicitly wiring a promise and a thread together |
| Best Fit | A task fully expressed as one callable | A result that originates from a callback or external event |
| Thread Management | Handled automatically by the runtime | Managed explicitly including join |

---

## 17. Futures And Move Semantics

Std future and std promise are both move only types exactly like std thread covered earlier in this section since copying either one would leave two objects representing the same single underlying shared state.

**cpp**

```cpp
std::future<int> f1 = std::async(compute);
std::future<int> f2 = std::move(f1); // f1 no longer holds a valid future
```

*Moving ownership of a future rather than attempting to copy it, which the compiler would reject*

---

## 18. Void Futures For Fire And Forget Style Work

A future can also wrap void for asynchronous work that performs a side effect rather than producing a value where get simply blocks until that work finishes and rethrows any exception without returning anything.

**cpp**

```cpp
std::future<void> f = std::async(std::launch::async, []() {
    flushLogsToDisk();
});
f.get(); // blocks until flushing finishes, rethrows on failure
```

*A void future used purely to wait for a side effecting background task to finish and to surface any exception it raised*

---

## 19. Real World Example Parallel Independent Computations

Launching several independent std async calls and collecting each of their futures afterward is the direct C plus plus equivalent of the fan out fan in pattern covered through gather in the Python asyncio topic.

**cpp**

```cpp
auto f1 = std::async(std::launch::async, computeA);
auto f2 = std::async(std::launch::async, computeB);
int result = f1.get() + f2.get();
```

*Running two independent computations concurrently and combining their results once both finish*

---

## 20. Real World Example Bridging A Legacy Callback API

The promise based bridging pattern shown earlier in this topic is exactly how modern C plus plus code wraps an older event driven library so the rest of the codebase can work with a clean future based interface instead.

---

## 21. The Surprising Destructor Behavior Of Async Futures

A future returned directly by std async that is never moved into a named variable blocks in its own destructor until the underlying task finishes which can silently turn what looks like fire and forget code into blocking code.

**cpp**

```cpp
std::async(std::launch::async, backgroundWork); // blocks right here until backgroundWork finishes
continueImmediately();
```

*The temporary future's destructor blocking the very next line despite appearances suggesting this call should not block at all*

> **Interview Tip**
> 
> This exact destructor behavior is a favorite C plus plus gotcha question since it looks like fire and forget code but is not.

---

## 22. Real World Example A Timeout Guarded Computation

Combining wait_for with a bounded duration lets a caller give up on a slow asynchronous computation cleanly rather than blocking on get indefinitely. This mirrors the timeout patterns covered throughout this entire course in other languages.

---

## 23. Common Mistakes Engineers Make

- Assuming std async without an explicit launch policy always starts a new thread immediately
- Calling get twice on the same plain future instead of converting it to a shared future first
- Forgetting to catch an exception on the calling side that the asynchronous work actually threw
- Reaching for std promise when std async alone would already express the exact same intent more simply
- Discarding the future returned by std async immediately which can block the calling thread in its destructor
- Hand rolling a full thread pool from scratch instead of reaching for packaged_task and a task queue as building blocks

---

## 24. A Short Checklist Before Choosing

1. Default to std async for any task fully expressed as one callable
2. Reach for std promise only when a result genuinely originates outside a simple callable such as a callback
3. Convert to shared_future the moment more than one consumer needs to read the same result
4. Pass an explicit launch policy whenever code depends on the work starting immediately on a new thread

---

## 25. Why Interviewers Test This

This topic checks whether a candidate knows the modern higher level alternative to manually wiring a thread with a shared variable and a mutex purely to retrieve one result.

A strong candidate can explain precisely when a promise is genuinely necessary instead of simply calling async directly.

---

## 26. How To Explain This Cleanly In An Interview

1. State that std async launches work and returns a future representing its eventual result
2. Explain that an unspecified launch policy may run the work lazily rather than immediately on a new thread
3. Mention std promise as the manual alternative for producing a future's result from outside a simple callable
4. Mention shared_future as the tool needed once more than one consumer must read the same result

---

## 27. Common Misconceptions

- Std async does not always guarantee a new thread unless std launch async is passed explicitly
- A plain std future is not safe to read more than once and requires conversion to a shared future first
- Std promise is not simply an alternative syntax for std async and solves a genuinely different problem
- An exception thrown inside asynchronous work is not lost and reappears when get is called on its future

---

## 28. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why can the default launch policy for std async surprise code that assumes immediate execution
2. When is std promise genuinely necessary instead of simply calling std async
3. Why does calling get twice on the same plain future throw an exception
4. How does an exception thrown inside asynchronous work actually reach the calling thread
5. Why can a discarded temporary future returned by std async silently block the very next line of code

Verify your answer on that last question against the destructor behavior explained earlier in this topic since it is a genuinely easy detail to miss.

> 💡 **Self Check**
> 
> If you can explain exactly when to reach for promise instead of async without hesitation you have genuinely internalized this topic.

---

## 29. Key Terminology Recap

- Std async launches a callable and returns a future representing its eventual result
- Std future's get blocks until the result is ready and can only be called once on a plain future
- Std promise manually controls when and what value or exception a future's result becomes
- Std shared_future allows the same result to be safely read by more than one consumer

---

## 30. Key Takeaway

1. Std async std future and std promise give C plus plus a higher level alternative to manual thread and mutex plumbing
2. An explicit launch policy avoids the surprise of code silently running lazily instead of immediately
3. Std promise fills the gap whenever a result originates outside a simple callable such as a legacy callback
4. This closes out the C plus plus section by rounding out its concurrency toolkit from raw threads up through this higher level layer
