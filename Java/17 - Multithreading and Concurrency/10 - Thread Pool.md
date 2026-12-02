# Thread Pool

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/thread-pool

Executor Service introduced ExecutorService as the modern way to run concurrent tasks, and mentioned that most implementations are backed by a **thread pool** underneath. This topic opens that pool up: what it actually contains, how it decides when to create a new worker versus reuse an existing one, and why reusing threads is the entire reason it exists.

Everything here is the mechanism, **Executors.newFixedThreadPool()** and its relatives from the previous topic are simply pre-configured ways to get one of these pools without assembling it by hand.

---

## 1. The Cost a Thread Pool Avoids

Creating a real OS thread is not free. The JVM has to allocate a stack, register the thread with the operating system's scheduler, and the OS itself has to do real bookkeeping to make that thread eligible to run. Destroying a thread once its one task finishes throws all of that setup work away, only to potentially pay it again for the very next task.

A **thread pool** avoids this by creating a set of worker threads **once**, then having each one run task after task after task, never exiting between them. The creation and teardown cost is paid a small, fixed number of times at pool startup and shutdown, not once per task, no matter how many thousands of tasks the pool ends up running.

![Without a pool a new OS thread is created and destroyed per task, with a pool a fixed set of workers is reused across many tasks](images/thread-pool/1784306701838-823085738.png)

*This reuse is the single mechanical idea a thread pool is built around, everything else is bookkeeping in service of it.*

---

## 2. Anatomy of a Thread Pool

A thread pool has two working parts. A set of **worker threads**, real Thread objects created up front, each one running a loop: pick up a task, run it, then go back for the next one. And a **task queue**, holding tasks that have been submitted but have no free worker to run them yet.

![Incoming tasks go into a task queue, worker threads pull from the queue and run tasks, then return to pull the next one](images/thread-pool/1784306704082-190382041.png)

*A submitted task does not necessarily start immediately, it may sit in the queue until a worker becomes free.*

```java
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

// Internally: 4 worker threads are created once here, and a task queue
// is set up to hold work submitted faster than 4 workers can process it.
ExecutorService pool = Executors.newFixedThreadPool(4);
```

> **The Worker Threads Never "Finish" Until Shutdown**
>
> A pool's worker threads run for the entire lifetime of the pool, looping continuously between pulling a task, running it, and pulling the next. A worker thread only actually terminates once the pool is shut down, from the JVM's point of view it looks like a small number of very long-lived threads, not many short ones.

---

## 3. Core Pool Size vs Maximum Pool Size

Under the hood, **ThreadPoolExecutor**, the class Executors' factory methods configure for you, tracks two separate sizes. **corePoolSize** is the number of worker threads the pool keeps alive at all times, even while idle with nothing to do. **maximumPoolSize** is a hard ceiling: the most worker threads the pool will ever create, no matter how much work piles up.

![Core threads handle tasks first, once the queue also fills up the pool can grow past core size, up to the maximum](images/thread-pool/1784306705872-464980552.png)

*Growing past corePoolSize is the exception, not the default path, most tasks are handled by core threads and the queue alone.*

When a task is submitted and every core thread is busy, the pool does not immediately spin up a new thread. It first tries to place the task on the **queue**. Only if the queue itself is full does the pool create an additional worker thread beyond corePoolSize, up to maximumPoolSize. This ordering, core threads first, then the queue, then growth up to the max, is deliberate: creating threads is the expensive operation the pool exists to minimize.

| Setting | Meaning | newFixedThreadPool(n) sets it to |
|---|---|---|
| corePoolSize | Threads kept alive even when idle | n |
| maximumPoolSize | Hard ceiling on total worker threads | n, same as core, it never grows beyond n |
| Task queue | Holds tasks waiting for a free worker | Unbounded LinkedBlockingQueue |

> **newFixedThreadPool Sets core and maximum to the Same Value**
>
> This is why a fixed thread pool never actually grows past its configured size, corePoolSize and maximumPoolSize are identical. newCachedThreadPool takes the opposite approach, a corePoolSize of 0 and an effectively unbounded maximumPoolSize, which is exactly why it can keep creating new threads under sustained load.

---

## 4. The Task Queue: Absorbing Bursts

The queue is what lets a pool with, say, 4 worker threads safely accept far more than 4 tasks at once. Tasks beyond what the current workers can immediately handle do not get rejected or force new thread creation, they simply wait in the queue until a worker finishes its current task and comes back for more.

![Fifty tasks are submitted to a pool of four worker threads, forty six of them wait in the queue until a worker frees up](images/thread-pool/1784306707735-730865358.png)

*The pool handles this gracefully: no thread explosion, no rejected tasks, just an orderly queue draining as workers become free.*

```java
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

public class BurstDemo {
    public static void main(String[] args) throws InterruptedException {
        ExecutorService pool = Executors.newFixedThreadPool(4);

        // Submit far more tasks than there are worker threads.
        for (int i = 1; i <= 50; i++) {
            int taskId = i;
            pool.execute(() -> {
                System.out.println("Task " + taskId
                        + " running on " + Thread.currentThread().getName());
                try {
                    Thread.sleep(50); // simulate a little work
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
        }

        pool.shutdown();
        pool.awaitTermination(1, TimeUnit.MINUTES);
        System.out.println("All 50 tasks completed using only 4 threads.");
    }
}
```

Running this prints exactly 4 distinct thread names, repeated across all 50 tasks, direct, visible proof of reuse: 50 units of work, only 4 real OS threads ever created to do them. Bumping the loop to 5,000 tasks changes nothing about the pool's thread count, only how long the queue takes to drain.

![A worker thread idles, picks up a queued task, runs it to completion, then returns to idle and polls the queue again](images/thread-pool/1784306709497-798496127.png)

*This loop, running continuously for the pool's entire lifetime, is what each one of those 4 threads is actually doing underneath.*

---

## 5. What Happens When the Queue Fills Up Too

newFixedThreadPool uses an effectively unbounded queue, so in practice it never fills. But a pool built with a bounded queue can genuinely run out of room, workers all busy and the queue also full, at which point a newly submitted task has nowhere to go. What happens next is decided by a **RejectedExecutionHandler**.

![A task arrives while every worker is busy and the queue is also full, a RejectedExecutionHandler decides its fate](images/thread-pool/1784306711282-404418476.png)

*The default policy throws RejectedExecutionException immediately, other built-in policies exist for different needs, such as running the task on the caller's own thread instead.*

> **This Rarely Bites With Executors Factory Methods**
>
> Because newFixedThreadPool and newCachedThreadPool both use effectively unbounded queues or unbounded thread growth, rejection is mostly a concern when someone hand-builds a ThreadPoolExecutor with an explicit bounded queue for backpressure. It is worth knowing this exists, even though the common factory methods mostly avoid it by design.

---

## 6. Sizing a Pool: A Practical Starting Point

There is no single correct pool size, it depends on what the tasks actually do. **CPU-bound** tasks, doing heavy computation with little waiting, tend to benefit from a pool size close to the number of available CPU cores, since more threads than cores just adds context-switching overhead without more real parallel work to do. **I/O-bound** tasks, spending most of their time waiting on a database, network call, or disk, can often benefit from a noticeably larger pool, since those threads spend most of their time blocked rather than actively competing for CPU time.

```java
// A reasonable CPU-bound starting point: match available cores.
int cores = Runtime.getRuntime().availableProcessors();
ExecutorService cpuBoundPool = Executors.newFixedThreadPool(cores);

// I/O-bound work can often support noticeably more threads than cores,
// since most of them are blocked waiting, not competing for CPU time.
ExecutorService ioBoundPool = Executors.newFixedThreadPool(cores * 4);
```

> **Measure, Do Not Guess, for Anything That Matters**
>
> These are reasonable starting points, not guaranteed formulas. Real pool sizing decisions in production systems come from load testing and monitoring actual throughput and latency under realistic traffic, since the right number depends heavily on what the tasks actually spend their time doing.

---

## 7. Key Takeaways

- A **thread pool** reuses a fixed set of worker threads across many tasks instead of creating a new OS thread per task, avoiding that creation and teardown cost on every single unit of work.
- A pool has two parts: **worker threads** that loop, picking up and running tasks, and a **task queue** that holds submitted work waiting for a free worker.
- **corePoolSize** is how many threads stay alive even when idle, **maximumPoolSize** is the hard ceiling the pool will ever grow to, tasks generally fill the queue before the pool grows past its core size.
- Submitting far more tasks than a pool has workers is handled gracefully, extra tasks simply wait in the queue until a worker becomes free, with the thread count itself never changing.
- CPU-bound work tends to want a pool size close to the number of available cores, I/O-bound work can often support a larger pool since its threads spend most of their time blocked, not competing for CPU.
- Everything Executor Service's factory methods configure, fixed, single, and cached pools, is really just different pre-set corePoolSize, maximumPoolSize, and queue combinations on top of this same underlying machinery.
