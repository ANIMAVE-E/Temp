# Executor Service

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/executor-service

Creating Threads and Runnable Interface covered starting one thread at a time with **new Thread(task).start()**, and that approach works fine for a handful of threads. It breaks down completely once an application needs to run hundreds or thousands of short-lived tasks: a fresh OS thread per task is expensive to create, expensive to schedule, and there is no built-in limit stopping an application from exhausting memory trying to create too many at once.

**ExecutorService**, part of **java.util.concurrent**, is the fix: a higher-level abstraction that separates **submitting** a task from **how** it actually gets run, backed by a managed, reusable pool of worker threads instead of a new thread every time.

---

## 1. The Problem With Raw Threads at Scale

Each **new Thread()** call allocates a genuine OS-level thread: its own call stack, typically around 512KB to 1MB by default, plus real kernel bookkeeping for scheduling it alongside every other thread on the machine. Creating one thread for a quick task, then discarding it once that task finishes, wastes almost all of that setup cost on work that barely used it.

![Creating one raw OS thread per incoming task quickly exhausts memory and scheduling capacity](images/executor-service/1784306608337-11583921.png)

*This is the exact scenario ExecutorService exists to prevent, unbounded thread creation driven directly by unbounded task volume.*

Beyond memory, an application spawning thousands of raw threads also pays a real **context switching** cost: the CPU has to keep saving and restoring state to give each thread its turn, and past a certain thread count that overhead can dominate actual work. There is also no natural place to put lifecycle management, cancelling in-flight tasks, waiting for a batch to finish, limiting how many run at once, when threads are managed by hand.

> **This Is Not a Rare Edge Case**
>
> Any server handling concurrent requests, a web backend, a job processor, a bulk file uploader, faces exactly this problem: potentially thousands of short tasks arriving over time. Manually managing a Thread per request is a well known way to bring such a service down under real load.

---

## 2. ExecutorService as an Abstraction

**ExecutorService** is an interface that separates two concerns Thread mixes together: describing **what** work needs to run, still just a Runnable or, as the next topic covers, a Callable, and deciding **how** and **when** it actually executes. Application code submits tasks, the ExecutorService decides which worker thread picks each one up and when.

![Application code submits tasks to an ExecutorService, which queues them and hands them to a fixed pool of reusable worker threads](images/executor-service/1784306610113-616527294.png)

*Nothing about this diagram changes if task volume goes from ten to ten thousand, that stability is the entire point of the abstraction.*

Underneath, most ExecutorService implementations are backed by a **thread pool**, the next topic's subject in full detail, a set of worker threads created once and reused across many tasks rather than created and destroyed per task. Submitting a task no longer means creating a thread at all, it means handing work to threads that already exist.

---

## 3. Creating an ExecutorService: The Executors Factory

The **Executors** utility class, not to be confused with the ExecutorService interface itself, provides static factory methods that build correctly configured executor services for the most common shapes of workload, without hand-assembling a thread pool from scratch.

![Executors offers newFixedThreadPool, newSingleThreadExecutor, and newCachedThreadPool as the three most common factory methods](images/executor-service/1784306611596-716827650.png)

*Each solves a different concurrency shape, a fixed worker count, exactly one worker, or a pool that grows and shrinks with demand.*

```java
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

// Fixed number of worker threads, ideal for CPU-bound or steady, bounded load.
ExecutorService fixedPool = Executors.newFixedThreadPool(4);

// Exactly one worker thread, tasks run one at a time, in submission order.
ExecutorService singleWorker = Executors.newSingleThreadExecutor();

// Creates new threads as needed, reuses idle ones, no upper bound on count.
ExecutorService cachedPool = Executors.newCachedThreadPool();
```

| Factory Method | Worker Threads | Best For |
|---|---|---|
| newFixedThreadPool(n) | Exactly n, fixed for the pool's lifetime | Predictable, bounded concurrency, CPU-bound work |
| newSingleThreadExecutor() | Exactly one | Tasks that must run strictly in order, one at a time |
| newCachedThreadPool() | Grows on demand, reuses idle threads, no fixed cap | Many short-lived, bursty tasks, I/O-bound work |

> **newCachedThreadPool Has No Upper Bound**
>
> Because it creates new threads whenever every existing one is busy, a sudden flood of long-running tasks can still grow a cached pool without limit, the same problem raw thread creation had. It fits short, bursty tasks, not a workload that might spike into thousands of simultaneously long-running ones.

---

## 4. Submitting Work: submit() vs execute()

ExecutorService offers two ways to hand it a task. **execute(Runnable)**, inherited from the simpler **Executor** interface, fires a task off with no way to track it afterward, no return value and no handle to check if it finished or failed. **submit()**, added by ExecutorService itself, accepts a Runnable or a Callable and always returns a **Future**, a handle to that task's eventual outcome, covered in full in the next topic but introduced here.

![execute takes a Runnable and returns nothing, submit takes a Runnable or Callable and returns a Future](images/executor-service/1784306613130-81131368.png)

*submit is strictly more capable, it is the method almost all real code reaches for.*

```java
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

ExecutorService executor = Executors.newFixedThreadPool(2);

// execute: fire and forget, no return value, no way to check completion.
executor.execute(() -> System.out.println("Task running on: " + Thread.currentThread().getName()));

// submit: returns a Future immediately, even though the task runs later.
Future<?> handle = executor.submit(() -> System.out.println("Tracked task running"));

System.out.println("Task submitted, handle: " + handle);
```

> **submit() Also Catches Task Exceptions Silently**
>
> A task submitted with submit() that throws an unchecked exception does not crash the calling thread or print a stack trace by itself, the exception is stored inside the returned Future instead, and only surfaces when code later calls Future.get(). A task run with execute() that throws goes to the pool's default uncaught exception handler instead. This distinction matters when debugging a task that silently seems to do nothing.

---

## 5. Shutting Down: shutdown() vs shutdownNow()

An ExecutorService does not stop on its own, its worker threads keep running, ready for more tasks, until explicitly told to stop. Forgetting to shut one down is a genuine, common bug, since a JVM with live non-daemon threads will never exit. **shutdown()** and **shutdownNow()** are the two ways to wind a pool down, and they behave quite differently.

![shutdown lets queued and running tasks finish before stopping, shutdownNow attempts to stop everything immediately](images/executor-service/1784306614863-809068969.png)

*shutdown is the graceful option, shutdownNow is the forceful one, reached for when tasks genuinely need to stop right away.*

```java
ExecutorService executor = Executors.newFixedThreadPool(4);
// ... submit tasks ...

// Graceful: stop accepting new tasks, let submitted ones finish naturally.
executor.shutdown();

// Forceful: attempt to interrupt running tasks, return the tasks that
// were queued but never started, as a List<Runnable>.
// List<Runnable> abandoned = executor.shutdownNow();
```

| Aspect | shutdown() | shutdownNow() |
|---|---|---|
| New tasks after the call | Rejected | Rejected |
| Already running tasks | Allowed to finish normally | Interrupted, best effort attempt to stop them |
| Queued but not yet started tasks | Still get to run | Never run, returned as a list instead |
| Typical use | Normal, planned shutdown | Emergency stop, e.g. application is exiting immediately |

![An ExecutorService moves from RUNNING to SHUTDOWN once shutdown is called, then to TERMINATED once every task finishes](images/executor-service/1784306616379-690455367.png)

*awaitTermination blocks the calling thread until this final TERMINATED state is reached, or until a given timeout elapses.*

```java
import java.util.concurrent.TimeUnit;

executor.shutdown();
try {
    if (!executor.awaitTermination(5, TimeUnit.SECONDS)) {
        executor.shutdownNow(); // tasks did not finish in time, force it
    }
} catch (InterruptedException e) {
    executor.shutdownNow();
    Thread.currentThread().interrupt();
}
```

> **A Leaked ExecutorService Keeps the JVM Alive**
>
> Worker threads created by Executors are non-daemon by default, exactly like a manually created Thread. An application that creates an ExecutorService and never calls shutdown() on it will hang on exit, the JVM waits for those idle worker threads that no one ever told to stop.

---

## 6. A Complete, Realistic Example

A concrete case: an application needs to process 20 independent jobs, but running all 20 as raw threads at once would be wasteful, a fixed pool of 4 workers processes them steadily instead, each worker picking up the next queued job as soon as it finishes the last.

```java
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

public class JobProcessor {
    public static void main(String[] args) throws InterruptedException {
        ExecutorService executor = Executors.newFixedThreadPool(4);

        for (int i = 1; i <= 20; i++) {
            int jobId = i;
            executor.execute(() -> {
                System.out.println("Processing job " + jobId
                        + " on " + Thread.currentThread().getName());
            });
        }

        executor.shutdown();
        executor.awaitTermination(1, TimeUnit.MINUTES);
        System.out.println("All 20 jobs processed.");
    }
}
```

Only 4 worker threads ever exist here, no matter how many jobs are submitted. Each thread's name repeats across multiple jobs in the output, direct proof that threads are being **reused**, not recreated per job, exactly the mechanics the next topic examines in depth.

---

## 7. Why This Is the Modern Preferred Way

Creating threads directly with **new Thread()** is still valid Java and still shows up in the JDK itself, but for running concurrent application tasks it has been the less preferred option for years, in favor of ExecutorService. The reasons stack up directly on top of everything above: bounded, reusable thread pools instead of unbounded thread creation, a Future for tracking results instead of manual coordination, and a clean, explicit shutdown lifecycle instead of threads that simply run to completion with no oversight.

This does not make raw Thread objects obsolete, they are still exactly what ExecutorService uses internally to build its worker pool, and understanding them, as the earlier topics in Module 17 did, is what makes ExecutorService's behavior make sense rather than feel like magic. The practical rule is simple: reach for ExecutorService by default, drop down to a raw Thread only for the rare case that genuinely needs one specific, individually managed thread.

---

## 8. Key Takeaways

- Creating a raw **Thread** per task does not scale, each one is an expensive OS-level resource, and there is no natural limit stopping unbounded thread creation under real load.
- **ExecutorService** separates submitting a task from running it, backed by a managed, reusable pool of worker threads instead of a new thread per task.
- **Executors** factory methods cover the common cases: **newFixedThreadPool** for a fixed worker count, **newSingleThreadExecutor** for strict one-at-a-time ordering, **newCachedThreadPool** for bursty, short-lived work.
- **submit()** accepts Runnable or Callable and returns a trackable **Future**, **execute()** only accepts Runnable and returns nothing, submit is the more capable and more commonly used option.
- **shutdown()** lets already submitted tasks finish before stopping, **shutdownNow()** attempts to stop running tasks immediately and returns the ones that never started.
- ExecutorService is the modern preferred way to run concurrent tasks in Java, raw threads still matter as the mechanism underneath it, but application code should reach for ExecutorService first.
