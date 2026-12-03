# Virtual Threads

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/java-virtual-threads

*Picture a checkout service that needs to handle fifty thousand shoppers at once during a flash sale. Each request mostly just waits on a database call or a payment gateway response and barely touches the CPU at all. A traditional design assigning one dedicated operating system thread per request would need fifty thousand of those threads simultaneously alive which is enough to exhaust memory on most servers long before the sale even gets busy. Virtual threads were built specifically to make this exact scenario boring again by letting you write the same simple one thread per request style code while the JVM quietly runs millions of these lightweight threads on top of a small handful of real operating system threads underneath.*

---

## 1. The Problem With Platform Threads At Scale

Every regular Java thread created so far in this course maps directly to one real operating system thread which carries real memory overhead and real scheduling cost imposed by the operating system itself.

![Two requests each getting their own dedicated platform thread while thousands more incoming requests exhaust the operating system's ability to create additional threads](../images/java-virtual-threads/1788697225781-101832277.png)

Because of this overhead a server can realistically only keep a few thousand platform threads alive at once no matter how much idle waiting those threads are actually doing on network calls.

---

## 2. Why Not Just Increase The Platform Thread Count

Every platform thread reserves its own stack memory which typically defaults to somewhere around one megabyte. Fifty thousand platform threads at that default size alone would need roughly fifty gigabytes of memory purely for stacks before any actual application data is even considered.

Beyond memory the operating system scheduler itself starts to struggle once thread counts climb into the tens of thousands since context switching between that many threads carries real overhead of its own regardless of available memory.

---

## 3. The Old Workaround Reactive Programming

Before virtual threads existed teams facing this exact scaling wall often rewrote their services using reactive or callback based frameworks that never block a thread at all and instead chain callbacks together explicitly.

This approach genuinely solves the scaling problem but at a steep readability cost since ordinary sequential logic has to be rewritten as a chain of callbacks which is exactly the kind of code CompletableFuture was built to make more manageable and which virtual threads make largely unnecessary.

---

## 4. What A Virtual Thread Actually Is

A virtual thread is a lightweight thread implemented and scheduled entirely by the JVM itself rather than by the operating system. Millions of virtual threads can exist at once because each one costs only a small amount of heap memory rather than a full operating system thread.

From the perspective of application code a virtual thread looks and behaves exactly like the platform threads covered throughout the rest of this section including support for join interruption and every familiar method inherited from Thread itself.

> 💡 **Definition**
> 
> A virtual thread is a JVM managed thread that can be created in enormous numbers because it does not require a dedicated operating system thread for its entire lifetime.

---

## 5. Carrier Threads

Virtual threads still need to run on real operating system threads at some point which the JVM calls carrier threads. A small pool of carrier threads is shared across a much larger number of virtual threads.

![Several virtual threads sharing just two underlying carrier platform threads rather than each virtual thread requiring its own dedicated operating system thread](../images/java-virtual-threads/1788697226743-531457116.png)

---

## 6. The Default Scheduler Behind Carrier Threads

By default the JVM schedules virtual threads onto carriers using a work stealing ForkJoinPool sized roughly to the number of available processor cores which is the exact same scheduling engine that powers the fork join framework covered in the previous topic.

**java**

```java
-Djdk.virtualThreadScheduler.parallelism=8
```

*Overriding the number of carrier threads the default scheduler uses which is rarely necessary outside of specialized tuning*

---

## 7. Memory Cost Comparison

| Aspect | Platform Thread | Virtual Thread |
|---|---|---|
| Typical Stack Memory | Roughly one megabyte reserved upfront | A small stack chunk that grows and shrinks as needed |
| Creation Cost | Expensive enough to require pooling | Cheap enough to create millions |
| Backing Resource | A dedicated operating system thread | A shared carrier thread borrowed only while running |

---

## 8. The Mounting And Unmounting Trick

The real innovation is what happens the moment a virtual thread performs a blocking operation such as reading from a network socket. Instead of blocking the underlying carrier thread the JVM unmounts the virtual thread off that carrier entirely.

![A virtual thread unmounting from its carrier the moment it calls a blocking operation so that carrier becomes free to run a completely different virtual thread while the original one waits](../images/java-virtual-threads/1788697227458-635533355.png)

Once the blocking operation actually completes the virtual thread simply remounts onto any available carrier thread and continues running exactly where it left off from the program's own point of view.

---

## 9. Why This Solves The Original Scaling Problem

![Thousands of requests needing thousands of scarce platform threads compared with the same thousands of requests running as virtual threads sharing only a handful of carrier threads underneath](../images/java-virtual-threads/1788697228156-757435551.png)

Because a blocked virtual thread never occupies a carrier thread the same small handful of carrier threads can service an enormous number of virtual threads that spend most of their time waiting rather than computing.

Returning to the flash sale scenario that opened this topic those fifty thousand shoppers can now be represented as fifty thousand virtual threads running comfortably on top of perhaps only a dozen real carrier threads underneath.

---

## 10. Creating A Virtual Thread

Virtual threads are created through the exact same Thread class covered earlier in this course using a dedicated factory method rather than a completely new and unfamiliar programming model.

**java**

```java
Thread.startVirtualThread(() -> handleRequest());
```

*Starting a single virtual thread which behaves like an ordinary thread from the caller's point of view*

**java**

```java
ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor();
executor.submit(() -> handleRequest());
```

*Running each submitted task on its own fresh virtual thread instead of sharing a small fixed pool*

---

## 11. The Thread Dot Builder API

A dedicated builder API lets you configure a virtual thread's name and uncaught exception handler before starting it in a single fluent chain rather than setting each property afterward one call at a time.

**java**

```java
Thread.ofVirtual()
    .name("request-handler")
    .start(() -> handleRequest());
```

*Configuring and starting a named virtual thread through the fluent builder API introduced alongside this feature*

The same builder also exposes a matching ofPlatform variant so code that needs to explicitly choose between the two kinds of threads can do so through one consistent fluent API rather than two entirely different code paths.

---

## 12. Writing Ordinary Blocking Style Code

The entire point of virtual threads is that existing simple blocking style code such as a plain database call or a plain network read continues to work exactly as written and still scales dramatically better underneath.

This stands in sharp contrast to the callback and reactive style programming models many teams adopted specifically to work around the old scaling limits of platform threads.

---

## 13. Virtual Threads Are Always Daemon Threads

Every virtual thread is created as a daemon thread from the JVM's point of view which matches how they are meant to be used since a fresh virtual thread per task should never be the sole reason a JVM stays alive.

This detail rarely matters in practice since a well designed application already coordinates shutdown through its executor rather than by relying on a specific thread's daemon status.

---

## 14. ThreadLocal With Virtual Threads

ThreadLocal still works correctly on a virtual thread but storing large or expensive objects in a ThreadLocal becomes far more costly once threads number in the millions rather than the hundreds.

Scoped values were introduced alongside virtual threads specifically to offer a lighter weight alternative for sharing immutable context down a call stack without paying the same per thread memory cost as a heavy ThreadLocal.

---

## 15. A Preview Of Structured Concurrency

Structured concurrency builds directly on top of virtual threads by treating a group of related subtasks as a single unit that starts together and either completes together or fails together rather than as independent fire and forget threads.

**java**

```java
try (var scope = new StructuredTaskScope.ShutdownOnFailure()) {
    var userTask = scope.fork(() -> fetchUser(userId));
    var orderTask = scope.fork(() -> fetchOrders(userId));
    scope.join();
    combine(userTask.get(), orderTask.get());
}
```

*Two subtasks running on their own virtual threads treated as one structured unit that fails together if either one fails*

> **Coming Later**
> 
> Structured concurrency is powerful enough to deserve its own deeper treatment and is only introduced briefly here as a natural next step once virtual threads are understood.

---

## 16. Thread Pinning

A virtual thread executing inside a synchronized block or calling certain native methods becomes pinned to its carrier and cannot unmount even while blocked which temporarily removes one of your limited carrier threads from the shared pool.

![A virtual thread entering a synchronized block and becoming pinned to its carrier thread so that carrier cannot serve any other virtual thread until the pinned one unpins](../images/java-virtual-threads/1788697228760-635871024.png)

> **Practical Note**
> 
> Widespread use of synchronized around blocking operations is one of the few real caveats to be aware of when adopting virtual threads at scale.

---

## 17. Migrating Existing Code

![Existing code written against the ordinary Thread and Runnable interfaces continuing to run unchanged after simply swapping in a virtual thread factory](../images/java-virtual-threads/1788697229341-29254483.png)

Because virtual threads implement the same familiar Thread interface most existing thread per task style code can move to virtual threads by changing only the factory that creates threads rather than rewriting application logic.

---

## 18. Virtual Threads And Downstream Connection Pools

Adopting virtual threads for request handling does not automatically remove the need to size a database connection pool or an external API client's own connection limit correctly since those downstream resources remain just as finite as before.

A service that suddenly allows fifty thousand concurrent virtual threads while its database connection pool still caps out at twenty connections simply moves the bottleneck rather than removing it which is a frequent source of confusion during early adoption.

---

## 19. Observability With Millions Of Threads

Traditional thread dumps and profiling tools were designed assuming thread counts in the hundreds or low thousands and can become unwieldy once an application legitimately has hundreds of thousands of virtual threads alive at once.

Newer tooling built specifically for virtual threads groups them by their carrier or by which code path they are blocked in rather than listing every single one individually which keeps this kind of observability practical at scale.

---

## 20. Virtual Threads Versus Thread Pools

A traditional thread pool reuses a small fixed number of threads specifically because creating a platform thread is expensive. Virtual threads flip this assumption entirely since creating one is cheap enough that a fresh virtual thread per task is now the recommended approach.

| Aspect | Platform Thread Pool | Virtual Thread Per Task |
|---|---|---|
| Thread Creation Cost | Expensive enough to require pooling and reuse | Cheap enough to create a fresh one per task |
| Maximum Practical Count | Limited to roughly thousands | Comfortably scales into the millions |
| Blocking Behavior | A blocked thread wastes a scarce pooled thread | A blocked virtual thread frees its carrier immediately |

---

## 21. What Virtual Threads Do Not Change

Virtual threads do not add any new form of parallelism beyond what the underlying carrier threads and CPU cores already provide. They solve the cost of waiting rather than the cost of raw computation.

Every race condition deadlock and synchronization concept covered earlier in this course still applies exactly the same way to virtual threads since they remain ordinary threads from the memory model's point of view.

Locks the happens before relationship and every atomic class covered earlier all continue to behave identically whether the thread using them happens to be a platform thread or a virtual one.

---

## 22. Why This Feature Took Years To Ship

Getting blocking input output operations throughout the entire standard library to cooperate correctly with unmounting required rewriting a large amount of internal JDK code so that common blocking calls would recognize a virtual thread and unmount it rather than blocking its carrier.

This is exactly why calling into certain older native libraries or poorly behaved third party code can still pin a virtual thread today even outside of an explicit synchronized block since not every blocking call in the ecosystem has been updated yet.

---

## 23. Real World Example High Concurrency Web Services

A backend service handling tens of thousands of simultaneous connections where each request mostly waits on downstream calls is precisely the workload virtual threads were designed to make dramatically simpler and cheaper to scale.

---

## 24. Real World Example Why CPU Bound Work Sees No Benefit

A service that spends nearly all of its time on heavy computation rather than waiting sees little benefit from virtual threads since the actual bottleneck is available CPU cores rather than the cost of idle waiting threads.

---

## 25. Real World Example Migrating A Legacy Servlet Application

An older servlet container already assigns one platform thread per request through a fixed size pool sized to whatever the server could realistically handle. Switching that same server to a virtual thread executor often removes the pool size ceiling entirely with no other code changes required.

Teams making exactly this migration frequently discover their true remaining bottleneck was never the web tier's own thread pool at all but a downstream database connection pool that needs its own separate sizing conversation.

---

## 26. Real World Example A Batch Job Fanning Out Thousands Of Calls

A nightly batch job that needs to call an external API once for each of two hundred thousand customer records can launch one virtual thread per record instead of hand tuning a fixed size thread pool to balance throughput against memory.

---

## 27. When Not To Use Virtual Threads

A workload that is genuinely CPU bound with little or no waiting gains nothing from virtual threads since the true limit in that case is the number of physical cores available rather than the number of threads that can exist at once.

Code that relies heavily on ThreadLocal for large cached objects or that synchronizes around blocking calls also deserves a careful look before migrating since both patterns can quietly erase most of the expected benefit.

---

## 28. Common Mistakes Engineers Make

- Wrapping blocking calls inside synchronized blocks and accidentally pinning virtual threads to their carriers
- Assuming virtual threads add real parallelism to CPU heavy workloads that were never actually blocked on input output
- Reusing an old fixed size thread pool pattern instead of simply creating a fresh virtual thread per task
- Forgetting that every classic concurrency bug covered earlier in this course still fully applies to virtual threads
- Migrating to virtual threads without also revisiting the size of a downstream database connection pool
- Storing large expensive objects in a ThreadLocal without accounting for the much higher thread counts involved

---

## 29. A Short Checklist Before Adopting Virtual Threads

1. Confirm the workload actually spends meaningful time waiting rather than computing
2. Search the codebase for synchronized blocks wrapping blocking calls that would cause pinning
3. Check downstream connection pools and rate limits that virtual threads could now overwhelm
4. Replace any fixed size thread pool built purely to limit platform thread count with a virtual thread executor

---

## 30. Virtual Threads And Existing Frameworks

Popular web frameworks have added explicit support for running request handling on virtual threads rather than their traditional platform thread pools which typically requires little more than a configuration flag in a modern version of the framework.

Older frameworks still built entirely around a fixed platform thread pool can often benefit anyway simply by swapping that pool's executor for a virtual thread per task executor without touching the framework's own internals.

---

## 31. Why Interviewers Test This

This is one of the newest widely adopted Java concurrency features which makes it a strong signal for whether a candidate keeps up with meaningful changes to the platform rather than only knowing older material.

A strong candidate can explain the mounting and unmounting mechanism precisely rather than only repeating that virtual threads are lightweight without understanding why.

---

## 32. How To Explain This Cleanly In An Interview

1. Define a virtual thread as a JVM managed thread that does not require a dedicated operating system thread
2. Explain that a blocking call causes a virtual thread to unmount from its carrier rather than blocking it
3. State that this lets a small pool of carrier threads support an enormous number of concurrent virtual threads
4. Mention pinning inside synchronized blocks as the main practical caveat to be aware of

---

## 33. Common Misconceptions

- Virtual threads do not make CPU bound computation run any faster and only help with workloads that spend time waiting
- Virtual threads are not a completely new programming model and use the exact same Thread and Runnable interfaces
- A virtual thread pinned inside a synchronized block does not crash and simply blocks its carrier temporarily
- Virtual threads do not remove the need to understand race conditions and other classic concurrency concepts
- Virtual threads do not automatically resize a downstream connection pool or external rate limit for you

Keeping these limits in mind is what separates a genuinely successful migration from one that merely moves the same bottleneck one layer deeper into the system.

---

## 34. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why can a server support far more virtual threads than platform threads at the same time
2. What exactly happens to a carrier thread when a virtual thread running on it makes a blocking call
3. Why does thread pinning inside a synchronized block reduce the benefit of virtual threads
4. Why do CPU bound workloads see little benefit from switching to virtual threads
5. Why might a downstream database connection pool need attention after adopting virtual threads

Compare your own answers against the mounting and unmounting explanation earlier in this topic rather than against a memorized definition.

> 💡 **Self Check**
> 
> If you can explain the mounting and unmounting mechanism in your own words without simply repeating that virtual threads are lightweight you have genuinely internalized this topic.

---

## 35. Key Terminology Recap

- A virtual thread is a JVM managed thread that does not require its own dedicated operating system thread
- A carrier thread is the real platform thread a virtual thread temporarily runs on
- Unmounting happens when a blocking virtual thread frees its carrier for another virtual thread to use
- Pinning happens when a virtual thread cannot unmount such as while inside a synchronized block

---

## 36. Key Takeaway

1. Virtual threads let simple blocking style code scale to enormous numbers of concurrent tasks
2. The mounting and unmounting mechanism is what lets a small pool of carriers support millions of virtual threads
3. Virtual threads help workloads dominated by waiting and add no benefit to purely CPU bound computation
4. Every classic concurrency concept from earlier in this course still fully applies to virtual threads
5. Downstream resources like connection pools still need their own sizing conversation after adopting virtual threads

The next topic builds directly on everything covered here by showing how CompletableFuture lets you describe an entire asynchronous pipeline as one readable chain.
