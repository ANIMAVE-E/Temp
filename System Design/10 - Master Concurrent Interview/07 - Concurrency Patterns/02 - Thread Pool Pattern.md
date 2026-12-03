# Thread Pool Pattern

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/thread-pool-pattern

*Picture a busy restaurant kitchen where a brand new chef gets hired and then fired for every single order that comes in rather than keeping a fixed team of chefs who simply pick up the next order the moment they finish their current one. The hiring and firing approach wastes enormous effort compared to a small stable team working through a shared queue of tickets across an entire night shift. The thread pool pattern brings this exact stable team approach to concurrent programming.*

---

## 1. The Problem With Creating A Thread Per Task

Creating a brand new operating system thread for every single incoming task carries real overhead in memory and scheduling cost as covered in the earlier thread leakage topic. Under any meaningful load this approach quickly becomes both slow and dangerous to overall system stability.

![Three separate tasks each triggering the creation of a brand new thread. This repeats an expensive setup cost for every single task rather than reusing any existing worker at all](../images/thread-pool-pattern/1788724086318-181138527.png)

> 💡 **Definition**
> 
> The thread pool pattern reuses a fixed set of worker threads to execute submitted tasks instead of creating a new thread per task. Tasks wait in a shared queue until an available worker picks them up.

---

## 2. How The Thread Pool Pattern Actually Works

A thread pool maintains a fixed group of worker threads alongside a shared task queue. Submitting a task simply adds it to that queue and any currently idle worker thread picks up the next queued task the moment it finishes its current one.

![A shared task queue feeding three worker threads that each pull the next available task once they finish their current one. This lets a small fixed team of workers handle an arbitrary stream of incoming tasks](../images/thread-pool-pattern/1788724087202-530845172.png)

**java**

```java
ExecutorService pool = Executors.newFixedThreadPool(4);
for (int i = 0; i < 100; i++) {
    pool.submit(() -> processTask());
}
pool.shutdown();
```

*Submitting one hundred tasks to a pool of only four worker threads. This lets those four threads work through the shared queue rather than spawning one hundred separate threads*

---

## 3. Why Pool Size Matters So Much

A pool sized too small leaves tasks piling up in the queue waiting far longer than necessary even while system resources sit idle. A pool sized too large introduces excess context switching and memory overhead that can actually reduce overall throughput compared against a smaller well tuned pool.

![Too few worker threads causing tasks to pile up in the queue waiting. Too many worker threads introduce excess context switching and memory overhead while a well sized pool maximizes real throughput for the actual workload](../images/thread-pool-pattern/1788724087835-271599045.png)

> **Interview Tip**
> 
> A common rule of thumb sizes a CPU bound pool close to the number of available processor cores while an I O bound pool can reasonably use a larger multiple since those threads spend most of their time waiting rather than computing.

---

## 4. CPU Bound Versus I O Bound Sizing

A CPU bound workload where every task keeps a core continuously busy benefits little from more worker threads than available cores since extra threads simply compete for the same limited computation. An I O bound workload where tasks spend most of their time waiting on a network call or a disk read can support a much larger pool since those waiting threads are not actually consuming CPU.

---

## 5. What Happens When The Pool Is Completely Saturated

Every thread pool implementation needs a defined policy for what happens when both the queue and the worker threads are already at full capacity. Common choices include rejecting the new task outright running it directly on the submitting thread as a form of natural backpressure or silently discarding it.

![A queue and pool both at full capacity forcing a choice among several rejection policies including aborting with an exception running the task on the submitting caller thread itself or silently discarding the new task](../images/thread-pool-pattern/1788724088536-936534664.png)

**java**

```java
ThreadPoolExecutor pool = new ThreadPoolExecutor(
    4, 4, 0L, TimeUnit.MILLISECONDS,
    new LinkedBlockingQueue<>(100),
    new ThreadPoolExecutor.CallerRunsPolicy()
);
```

*Configuring an explicit caller runs rejection policy so an overloaded pool applies natural backpressure by running excess work on the submitting thread itself rather than silently dropping it*

---

## 6. Why Always Calling Shutdown Matters

An ExecutorService keeps its worker threads alive indefinitely until explicitly told to stop exactly as covered in the earlier thread leakage topic. Forgetting to call shutdown once a pool is no longer needed leaves its threads running forever.

---

## 7. Thread Pools Across The Languages Covered In This Course

Java's Executors factory methods and the underlying ThreadPoolExecutor class are the standard implementation. C plus plus commonly reaches for a third party library or a hand rolled pool since the standard library offers no built in thread pool directly. C sharp's ThreadPool class and the higher level Task Parallel Library manage a shared pool automatically. Go's goroutines are cheap enough that a worker pool is usually built manually from a fixed number of goroutines reading from a shared channel.

---

## 8. Building A Worker Pool In Go With Channels

**go**

```go
jobs := make(chan Job, 100)
for i := 0; i < 4; i++ {
    go func() {
        for job := range jobs {
            job.Process()
        }
    }()
}
for _, j := range allJobs {
    jobs <- j
}
close(jobs)
```

*Four worker goroutines reading from a shared buffered channel until it closes. This reproduces the same fixed worker pool pattern using Go's own concurrency primitives*

---

## 9. Real World Example A Web Server Request Pool

A typical web server maintains a bounded pool of request handling threads or workers rather than spawning one per incoming connection. This keeps memory and scheduling overhead predictable even during sudden traffic spikes since the pool naturally bounds how much concurrent work the server attempts at once.

---

## 10. Common Mistakes Engineers Make

- Creating a new unbounded thread per task instead of reusing a properly sized pool
- Sizing a CPU bound pool far larger than the number of available processor cores
- Forgetting to configure a sensible rejection policy for a pool that can genuinely become saturated
- Never calling shutdown on a pool that is no longer needed which leaks its worker threads indefinitely

---

## 11. Why Interviewers Test This

This topic checks whether a candidate understands the real cost tradeoffs behind thread pool sizing rather than treating a pool as a black box. It also reveals whether a candidate can distinguish CPU bound from I O bound sizing considerations.

---

## 12. How To Explain This Cleanly In An Interview

1. Define the thread pool pattern as reusing a fixed set of worker threads across a shared task queue
2. Explain the difference between CPU bound and I O bound pool sizing considerations
3. Mention that a saturated pool needs an explicit rejection policy such as caller runs or abort
4. State that a pool must be explicitly shut down or its worker threads keep running forever

---

## 13. Common Misconceptions

- A larger thread pool is not automatically faster since excess threads can actually reduce throughput
- A thread pool does not eliminate the need to think about task queue capacity or rejection behavior
- Go's goroutines being cheap does not mean an unbounded number of them is free of any real cost
- Calling shutdownNow is not the same as an ordinary shutdown since it also attempts to interrupt running tasks

---

## 14. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does creating a new thread per task become a serious problem under real load
2. How should pool sizing differ between a CPU bound workload and an I O bound workload
3. What options exist for handling a task submitted to an already saturated pool
4. Why must a thread pool eventually be shut down explicitly

> 💡 **Self Check**
> 
> If you can explain why an I O bound pool can safely use far more threads than available CPU cores you have genuinely internalized this topic.

---

## 15. Key Terminology Recap

- The thread pool pattern reuses a fixed set of worker threads across a shared task queue
- CPU bound workloads benefit from a pool sized close to the number of available cores
- I O bound workloads can support a much larger pool since threads spend most of their time waiting
- A saturated pool requires an explicit rejection policy to handle overflow safely

---

## 16. Key Takeaway

1. The thread pool pattern avoids the overhead of creating a new thread for every single task
2. Correct pool sizing depends heavily on whether the workload is CPU bound or I O bound
3. A well defined rejection policy is essential for handling a pool that becomes fully saturated
4. The next topic covers the producer consumer pattern which often feeds work into a thread pool like this one
