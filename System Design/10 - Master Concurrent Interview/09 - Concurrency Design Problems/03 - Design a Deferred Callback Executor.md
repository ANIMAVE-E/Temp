# Design a Deferred Callback Executor

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/design-a-deferred-callback-executor

*A deferred callback executor is the machinery underneath every setTimeout style delayed function call every scheduled retry and every reminder that needs to fire at some specific future moment. Building one correctly requires efficiently waiting for the soonest scheduled callback waking up early whenever an even sooner callback gets scheduled afterward and safely canceling a callback before it fires.*

---

## 1. The Core Data Structure A Priority Queue

Every scheduled callback carries its own target fire time. A priority queue ordered by soonest fire time first lets a dedicated scheduling thread always know exactly which callback needs to run next without scanning the entire list of pending callbacks.

![Scheduled callbacks each carrying their own fire time stored in a priority queue ordered by soonest fire time first while a dedicated scheduling thread peeks the soonest callback and waits exactly that long before it needs to act](../images/design-a-deferred-callback-executor/1788727301071-775306210.png)

> 💡 **Definition**
> 
> This design problem asks for a component that schedules callbacks to run after a delay while safely handling cancellation and concurrent scheduling. A priority queue ordered by fire time is the standard foundation for this kind of scheduler.

---

## 2. The Basic Scheduling Loop

**java**

```java
class DeferredExecutor {
    private final PriorityBlockingQueue<ScheduledCallback> queue = new PriorityBlockingQueue<>();
    private final ExecutorService workerPool = Executors.newFixedThreadPool(4);

    void schedulingLoop() throws InterruptedException {
        while (true) {
            ScheduledCallback next = queue.take(); // blocks efficiently if the queue is empty
            long waitTime = next.fireTime - System.currentTimeMillis();
            if (waitTime > 0) {
                Thread.sleep(waitTime);
            }
            workerPool.submit(next.runnable);
        }
    }
}
```

*A basic scheduling loop that blocks efficiently on an empty queue and sleeps only as long as needed before dispatching the soonest callback to a worker pool for actual execution*

---

## 3. Why A Newly Scheduled Earlier Callback Breaks This Basic Loop

The basic loop above has a real flaw. If the scheduling thread is already sleeping until callback A's fire time and a new callback B scheduled to fire even sooner gets added the sleeping thread has no way to notice B until its sleep for A finishes. This delays B incorrectly.

![A scheduling thread sleeping until the previously soonest callback fires while a new callback scheduled even sooner gets added afterward. This requires the scheduling thread to wake up early and reconsider rather than sleeping through it](../images/design-a-deferred-callback-executor/1788727301998-572212499.png)

---

## 4. Fixing This With A Timed Wait On A Condition

Replacing the plain sleep with a timed wait on a condition variable follows the exact timed locking technique covered earlier in this course and lets the scheduling thread be woken early whenever a new callback is added. Waking early causes it to simply recheck the queue and recompute how long it should actually wait.

**java**

```java
synchronized (lock) {
    while (true) {
        ScheduledCallback next = queue.peek();
        long waitTime = (next == null) ? Long.MAX_VALUE : next.fireTime - System.currentTimeMillis();
        if (waitTime <= 0) {
            queue.poll();
            workerPool.submit(next.runnable);
        } else {
            lock.wait(waitTime); // wakes early if schedule() calls notify
        }
    }
}

void schedule(ScheduledCallback cb) {
    synchronized (lock) {
        queue.add(cb);
        lock.notifyAll(); // wakes the scheduling thread to reconsider
    }
}
```

*A timed wait that wakes either when its timeout expires or when a newly scheduled callback calls notifyAll. This correctly handles a new callback that needs to fire sooner than whatever the thread was previously waiting for*

---

## 5. Handling Cancellation Safely

A callback marked cancelled before its fire time should simply be skipped rather than executed. Rather than searching the priority queue to remove it directly which is expensive a common approach marks the callback as cancelled and has the scheduling thread check that flag right before dispatching it.

![A callback sitting scheduled in the priority queue getting checked against its cancellation flag right before its fire time. It is skipped silently by the scheduling thread if cancelled or actually fires on a worker thread if not](../images/design-a-deferred-callback-executor/1788727302664-524614670.png)

> **Interview Tip**
> 
> Explaining why marking a callback cancelled is cheaper than removing it from the middle of a priority queue while mentioning the tradeoff of cancelled entries sitting briefly in the queue until their turn comes up shows a deeper grasp of the actual data structure involved.

---

## 6. Why Actual Execution Happens On A Separate Worker Pool

The scheduling thread itself should never run a callback's actual logic directly since a slow or blocking callback would delay every other callback waiting behind it. Dispatching each fired callback to a separate worker pool following the thread pool pattern covered earlier in this course keeps the scheduling thread free to keep managing the timing of every other pending entry.

---

## 7. Common Mistakes Engineers Make On This Problem

- Using a plain sleep instead of a timed wait which cannot react to a newly scheduled earlier callback
- Running a callback's actual logic directly on the scheduling thread instead of dispatching it to a worker pool
- Removing a cancelled callback from the middle of the priority queue with an expensive linear scan
- Forgetting to call notify or notifyAll when a new callback is scheduled while the thread is already waiting

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can correctly combine a priority queue with a timed wait to build an efficient scheduler and whether they consider the subtle edge case of a newly scheduled callback arriving with an earlier fire time than whatever the thread was already waiting on.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe the priority queue ordered by fire time as the core scheduling data structure
2. Explain why a plain sleep breaks when a newly scheduled callback needs to fire sooner
3. Propose the timed wait plus notify fix and walk through exactly how it handles that case
4. Mention dispatching actual callback execution to a separate worker pool rather than the scheduling thread itself

---

## 10. Common Misconceptions

- A plain sleep based scheduler is not correct once cancellation or dynamic scheduling of earlier callbacks is required
- This design does not need to remove cancelled entries from the queue immediately to be considered correct
- The scheduling thread itself should not execute callback logic directly since that would delay every other pending callback
- A priority queue alone does not solve concurrency correctness since it still needs proper locking around access and updates

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does a plain sleep based scheduling loop break when an earlier callback gets scheduled afterward
2. How does a timed wait combined with notify correctly handle that exact scenario
3. Why is marking a callback cancelled generally cheaper than removing it from the priority queue directly
4. Why should actual callback execution happen on a separate worker pool rather than the scheduling thread

> 💡 **Self Check**
> 
> If you can explain exactly why a timed wait rather than a plain sleep is required here you have genuinely internalized this design problem.

---

## 12. Supporting Recurring Callbacks Rather Than One Time Callbacks

A recurring callback that should fire every fixed interval needs to reinsert itself into the priority queue immediately after firing by computing its own next fire time from the current time plus its interval.

![A recurring callback firing once and immediately computing its next fire time before reinserting itself into the same priority queue. This lets it continue firing on schedule indefinitely](../images/design-a-deferred-callback-executor/1788760358348-883718615.png)

**java**

```java
workerPool.submit(() -> {
    callback.runnable.run();
    if (callback.isRecurring) {
        callback.fireTime = System.currentTimeMillis() + callback.intervalMillis;
        synchronized (lock) {
            queue.add(callback);
            lock.notifyAll();
        }
    }
});
```

*A recurring callback rescheduling itself immediately after running by computing a new fire time and reinserting itself into the same shared priority queue*

---

## 13. Why Recurring Callbacks Must Reschedule After Running Rather Than Before

Rescheduling before running risks the callback firing again while its previous execution is still in progress if that execution happens to run longer than the configured interval.

Rescheduling only after the previous run genuinely completes naturally prevents overlapping executions of the exact same recurring callback.

---

## 14. Handling A Callback That Consistently Runs Longer Than Its Interval

A recurring callback whose own execution time regularly exceeds its configured interval will drift later and later over time under the reschedule after completion approach described above.

- Log a warning when a recurring callback's actual execution time approaches or exceeds its configured interval
- Consider whether that specific callback actually needs a shorter execution time or a longer interval
- Never silently allow overlapping executions purely to preserve the original schedule exactly

---

## 15. Sizing The Worker Pool Correctly For This System

![A worker pool sized too small causing fired callbacks to queue up waiting for a free worker compared against an appropriately sized pool letting fired callbacks run promptly close to their intended scheduled time](../images/design-a-deferred-callback-executor/1788760359220-65756455.png)

Since the scheduling thread's own timing accuracy depends on workers actually being available when a callback fires an undersized worker pool can make even a perfectly accurate scheduler appear unreliable from the outside.

---

## 16. Comparing This Design To A Real Standard Library Scheduler

| Aspect | This Custom Design | Java's ScheduledExecutorService |
|---|---|---|
| Core data structure | A manually built priority queue plus timed wait | An internal delay queue with similar timing logic |
| Recurring support | Manual reschedule after completion | Built in fixedRate and fixedDelay scheduling modes |
| Cancellation | A checked cancellation flag | A cancellable Future returned from every scheduling call |

---

## 17. Why Building This By Hand Still Has Real Value

Even though Java already provides ScheduledExecutorService understanding exactly how it works internally makes debugging a production scheduling issue considerably easier than treating it as an opaque black box.

---

## 18. A Note On Clock Changes And Time Zone Shifts

A scheduler relying purely on wall clock time can behave unexpectedly across a daylight saving time transition or a manual system clock adjustment. This is why many production schedulers prefer a monotonic clock source for computing intervals internally.

---

## 19. Common Mistakes Engineers Make On This Problem

- Rescheduling a recurring callback before it runs rather than after it completes
- Sizing the worker pool without considering how many callbacks might fire in a tight burst around the same time
- Using wall clock time for interval math instead of a monotonic clock source
- Forgetting to log or alert when a recurring callback consistently exceeds its own configured interval

---

## 20. Quick Practice Questions

1. Why must a recurring callback reschedule itself after completion rather than before running
2. What problem occurs when a recurring callback's execution time regularly exceeds its interval
3. Why can an undersized worker pool make an otherwise accurate scheduler appear unreliable
4. Why might a production scheduler prefer a monotonic clock source over wall clock time

---

## 21. Key Takeaway Revisited

> **Interview Tip**
> 
> Proactively raising recurring callback support and worker pool sizing as extensions beyond the basic one time callback design shows you are thinking about this system the way it would actually need to work in production.

---

## 22. Key Takeaway

1. A deferred callback executor needs a priority queue ordered by fire time as its core data structure
2. A timed wait rather than a plain sleep correctly handles a newly scheduled earlier callback
3. Marking a callback cancelled and checking that flag at dispatch time avoids an expensive queue removal
4. The next topic covers a ticket booking system which applies similar atomic and locking ideas to preventing overbooking
