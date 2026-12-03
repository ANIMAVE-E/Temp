# Task Parallel Library (TPL)

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/csharp-task-parallel-library-tpl

*Picture a dot NET service that needs to fetch a user profile then fetch that user's recent orders then combine everything with pricing data pulled from a completely independent service. Writing this with raw ThreadPool calls and manual callbacks would produce a tangle of nested code that is painful to read and even more painful to maintain. The Task Parallel Library exists precisely to make composing exactly this kind of multi step concurrent work feel natural. It gives C sharp a Task type that behaves remarkably close to Java's CompletableFuture and C plus plus's std future covered earlier in this course despite each language building it on very different underlying pieces.*

---

## 1. What A Task Represents

A Task represents a unit of work that will eventually complete either successfully with a result or with a fault carrying an exception or in a cancelled state and it is scheduled onto the managed thread pool covered in the very first C sharp topic of this section.

![A delegate passed to Task dot Run being scheduled onto the thread pool where a worker thread executes it while the returned task represents its eventual result](../images/csharp-task-parallel-library-tpl/1788705425298-362729716.png)

**csharp**

```csharp
Task<int> task = Task.Run(() => ComputeExpensiveValue());
int result = await task;
```

*Running a computation on the thread pool and awaiting its eventual result*

---

## 2. Task Versus Thread

Creating a Task is far cheaper than creating a raw Thread since a task is simply scheduled onto the already existing thread pool rather than requiring a brand new dedicated operating system thread of its own.

---

## 3. Task Versus Task Of T

A plain Task represents work that produces no result while Task of T represents work that eventually produces a value of type T. This mirrors the distinction between Java's Runnable and Callable covered earlier in this course.

**csharp**

```csharp
Task noResult = Task.Run(() => LogEvent());
Task<int> withResult = Task.Run(() => ComputeValue());
```

*A task producing no value compared with a task producing an integer result*

---

## 4. Awaiting A Task

The await keyword covered in full detail in the next topic asynchronously waits for a task to complete without blocking the calling thread which is the modern idiomatic way to consume a task's result.

---

## 5. Blocking On A Task With Result Or Wait

Calling the Result property or the Wait method blocks the calling thread synchronously until the task finishes which should generally be avoided in favor of await except in the rare cases where truly synchronous code has no other option.

> **Interview Tip**
> 
> If asked about the danger of calling Result directly the correct answer centers on the risk of deadlock in certain synchronization contexts which the async await topic explains in full.

---

## 6. Chaining Work With ContinueWith

ContinueWith attaches a follow up task that runs automatically once the first task finishes. This forms the lower level chaining mechanism that async await itself is built on top of underneath the compiler generated state machine.

![A first task running and a continuation attached through ContinueWith that automatically starts running once that first task finishes](../images/csharp-task-parallel-library-tpl/1788705426164-686475460.png)

**csharp**

```csharp
Task.Run(() => FetchUser(userId))
    .ContinueWith(t => ProcessUser(t.Result));
```

*Chaining a follow up task that processes the result of the first task once it completes*

---

## 7. Why Async Await Is Usually Preferred Over ContinueWith

ContinueWith requires manually accessing the previous task's Result property and manually handling its exceptions while async await covered in the next topic expresses the exact same chain in a form that reads like ordinary sequential code.

---

## 8. Waiting For Several Tasks With WhenAll

Task dot WhenAll returns a single task that completes once every task passed to it has completed which is the direct equivalent of Java's CompletableFuture dot allOf covered earlier in this course.

![Three independent tasks all being passed to Task dot WhenAll which continues only once every single one of those tasks has finished](../images/csharp-task-parallel-library-tpl/1788705426782-660882515.png)

**csharp**

```csharp
Task<User> userTask = FetchUserAsync(userId);
Task<List<Order>> ordersTask = FetchOrdersAsync(userId);
await Task.WhenAll(userTask, ordersTask);
Combine(userTask.Result, ordersTask.Result);
```

*Running two independent asynchronous calls concurrently and combining their results once both finish*

---

## 9. Reacting To The First Finished Task With WhenAny

Task dot WhenAny returns a task that completes the instant any single one of the tasks passed to it finishes first which is the direct equivalent of Java's CompletableFuture dot anyOf covered earlier in this course.

![Two independent tasks both being passed to Task dot WhenAny which continues the instant either one of them finishes first](../images/csharp-task-parallel-library-tpl/1788705427414-128813046.png)

**csharp**

```csharp
Task<Response> fastest = await Task.WhenAny(serverOneCall, serverTwoCall);
Process(fastest.Result);
```

*Reacting to whichever of two redundant calls to different servers happens to finish first*

---

## 10. Parallel For And Parallel ForEach

The Parallel class provides For and ForEach methods that automatically partition a loop's iterations across the thread pool which gives an easy way to parallelize independent CPU bound work over a collection without manually managing individual tasks.

![Parallel dot For automatically partitioning a range of work across several worker threads on the thread pool rather than requiring manually created individual tasks](../images/csharp-task-parallel-library-tpl/1788705428064-574745548.png)

**csharp**

```csharp
Parallel.For(0, items.Count, i => {
    ProcessItem(items[i]);
});
```

*Processing every item in a collection in parallel across the thread pool with a single call*

---

## 11. When Parallel For Is And Is Not Appropriate

Parallel For and ForEach fit CPU bound work with independent iterations well but provide little benefit for input output bound work which should instead reach for Task based asynchronous code covered throughout this section.

---

## 12. Cancellation With CancellationToken

CancellationTokenSource and its associated CancellationToken provide the standard cooperative cancellation mechanism in dot NET and let a long running task check periodically whether cancellation has been requested and stop cleanly if so.

![A cancellation token source having its cancel method called which flips a linked cancellation token that a running task checks periodically to stop itself cooperatively](../images/csharp-task-parallel-library-tpl/1788705428732-337003576.png)

**csharp**

```csharp
CancellationTokenSource cts = new CancellationTokenSource();

Task.Run(() => {
    while (!cts.Token.IsCancellationRequested) {
        DoWork();
    }
}, cts.Token);

cts.Cancel();
```

*A running task checking a cancellation token cooperatively rather than being forcibly terminated from outside*

---

## 13. Handling Exceptions From A Task

An exception thrown inside a task is captured and wrapped in an AggregateException which is rethrown when Result or Wait is called. Awaiting the task directly instead unwraps that wrapper and rethrows the original exception cleanly.

**csharp**

```csharp
try {
    await Task.Run(() => RiskyWork());
} catch (Exception ex) {
    HandleFailure(ex);
}
```

*Awaiting a task unwraps the AggregateException automatically so the original exception type is caught directly*

---

## 14. Why WhenAll Can Hide Multiple Exceptions

If several tasks passed to WhenAll all fail only the first exception is rethrown by default when awaiting the combined task. The full AggregateException containing every failure still remains accessible through the Task's own Exception property.

---

## 15. Configuring Task Continuation Behavior

ContinueWith accepts options controlling exactly when and where a continuation runs such as only running on success only running on failure or running synchronously on the same thread that completed the antecedent task.

**csharp**

```csharp
task.ContinueWith(t => LogFailure(t.Exception), TaskContinuationOptions.OnlyOnFaulted);
```

*A continuation that only runs when the antecedent task actually faulted rather than running unconditionally*

---

## 16. Task Status And Inspecting State

Every task exposes a Status property reporting whether it is running completed faulted or cancelled which is useful for diagnostics without needing to block on the task at all.

**csharp**

```csharp
if (task.Status == TaskStatus.Faulted) {
    LogFailure(task.Exception);
}
```

*Checking a task's status directly without blocking on it through Result or Wait*

---

## 17. Nested And Child Tasks

A task created with TaskCreationOptions.AttachedToParent becomes a child task whose parent does not complete until every one of its children has also completed which gives a way to express hierarchical work relationships explicitly.

---

## 18. Long Running Tasks

Passing TaskCreationOptions.LongRunning hints to the scheduler that a task will run for an extended period so it should get a dedicated thread rather than potentially starving the pool of threads needed for other shorter tasks.

**csharp**

```csharp
Task.Factory.StartNew(() => RunForeverLoop(), TaskCreationOptions.LongRunning);
```

*Hinting to the scheduler that this task should not share the same pool as short lived everyday tasks*

---

## 19. The Task Scheduler

TaskScheduler controls exactly how and where queued tasks actually get executed. The default scheduler backed by the thread pool suffices for almost all everyday code while a custom scheduler can control execution order or target a specific thread such as a user interface thread.

---

## 20. Dataflow And TPL Dataflow Preview

The System.Threading.Tasks.Dataflow library builds a higher level pipeline abstraction directly on top of everything covered in this topic and lets blocks of work be connected together into a processing graph rather than manually chaining individual tasks.

> **Coming Later**
> 
> TPL Dataflow along with C sharp channels gets its own complete dedicated topic later in this section of the course.

---

## 21. Comparing Task To Raw ThreadPool Calls

Everything Task provides could technically be built manually on top of raw ThreadPool.QueueUserWorkItem calls and hand written callbacks but doing so recreates exactly the kind of tangled code the opening scenario of this topic described. This is precisely why Task exists as the preferred everyday approach today.

---

## 22. TaskCompletionSource For Manual Control

TaskCompletionSource gives you direct manual control over a task's completion. This mirrors std promise from the C plus plus section of this course for bridging a callback based API into the Task based world.

**csharp**

```csharp
var tcs = new TaskCompletionSource<Response>();
legacyClient.SendAsync(request, response => tcs.SetResult(response));
Task<Response> task = tcs.Task;
```

*Bridging a legacy callback based client into a Task based interface through TaskCompletionSource*

---

## 23. Comparing Task To Java's CompletableFuture And C Plus Plus Std Future

| Aspect | C# Task | Java CompletableFuture | C++ std::future |
|---|---|---|---|
| Chaining | ContinueWith or async await | thenApply and thenCompose | Not supported directly |
| Manual Completion | TaskCompletionSource | complete method | std::promise |
| Combining Many | Task.WhenAll and WhenAny | allOf and anyOf | Requires manual iteration |

---

## 24. Real World Example Aggregating Several Services

The opening scenario of this topic combining a user profile orders and pricing data is a direct real world application of WhenAll since it launches all three independent calls concurrently rather than one after another.

---

## 25. Real World Example A Cancellable Long Running Import

A bulk data import that a user might want to cancel midway through is a textbook CancellationToken use case since it lets the import loop check for cancellation between batches and stop cleanly rather than being forcibly killed.

---

## 26. Common Mistakes Engineers Make

- Calling Result or Wait directly instead of await and risking a deadlock in certain synchronization contexts
- Using Parallel For on an input output bound workload where it provides little to no real benefit
- Assuming WhenAll surfaces every failed task's exception automatically without checking the Exception property
- Forgetting to actually check IsCancellationRequested inside a long running loop passed a cancellation token

---

## 27. Why Interviewers Test This

This topic checks whether a candidate can compose multiple concurrent operations cleanly using Task rather than falling back to raw ThreadPool calls or deeply nested callbacks.

A strong candidate can explain precisely when WhenAll or WhenAny fits a described scenario and why blocking on Result directly carries real risk.

---

## 28. How To Explain This Cleanly In An Interview

1. Define Task as a unit of work scheduled on the thread pool that eventually completes with a result fault or cancellation
2. Explain WhenAll and WhenAny as the tools for combining or racing several independent tasks
3. Mention CancellationToken as the standard cooperative cancellation mechanism across the Task based ecosystem
4. Recommend await over Result or Wait to avoid the deadlock risk that direct blocking can introduce

---

## 29. Common Misconceptions

- A Task does not always represent a brand new thread and is instead scheduled onto the shared thread pool
- WhenAll does not automatically surface every failed task's exception without checking the Exception property directly
- Parallel For does not automatically help input output bound work the way it helps CPU bound work
- CancellationToken does not forcibly stop a task and only signals a cooperative request that the task must check itself

---

## 30. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why is creating a Task far cheaper than creating a raw Thread
2. What is the difference between Task dot WhenAll and Task dot WhenAny
3. Why can calling Result directly on a task risk a deadlock in certain contexts
4. Why does cancellation in dot NET require the running task to check a token cooperatively

> 💡 **Self Check**
> 
> If you can design a multi step concurrent pipeline using Task WhenAll and cancellation together you have genuinely internalized this topic.

---

## 31. Key Terminology Recap

- A Task represents a unit of work scheduled on the thread pool that eventually completes
- ContinueWith and async await both chain work to run after a task completes
- WhenAll and WhenAny combine or race several independent tasks together
- CancellationToken provides the standard cooperative cancellation mechanism across Task based code

---

## 32. Key Takeaway

1. Task gives C sharp a rich composable way to schedule and combine concurrent work on top of the thread pool
2. WhenAll and WhenAny cover the two most common patterns for coordinating multiple independent tasks
3. TaskCompletionSource bridges callback based code into the Task based world exactly like std promise in C plus plus
4. The next topic builds directly on Task by covering async await internals and the state machine underneath them
