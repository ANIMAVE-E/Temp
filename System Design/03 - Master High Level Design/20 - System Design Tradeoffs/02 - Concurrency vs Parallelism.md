# Concurrency vs Parallelism

*Master High Level Design › System Design Tradeoffs*

Source: https://algorithmxlr8.io/hld/concurrency-vs-parallelism

Concurrency and parallelism get used interchangeably in casual conversation, but they answer two genuinely different questions, and mixing them up leads to picking the wrong tool for a performance problem. Concurrency is about structuring a program to deal with more than one thing at once. Parallelism is about actually doing more than one thing at the exact same instant. A system can have one without the other, and knowing which one a given performance problem actually needs is the whole point of this topic.

![Concurrency interleaves multiple tasks on a single core; parallelism runs multiple tasks at the same physical instant across cores](../images/concurrency-vs-parallelism/1785396030196-124783422.png)

---

## 1. What Concurrency Actually Means

Concurrency is a property of how a program is structured: it can have multiple tasks in progress at overlapping times, making progress on each by switching between them, without necessarily ever executing more than one at the exact same instant. A single CPU core running two tasks concurrently is rapidly switching its attention between them, giving the appearance, and for most practical purposes the benefit, of both happening together.

This matters most for tasks that spend a lot of their time waiting rather than computing, waiting on a network response, a disk read, or a database query. A concurrent program can start task B while task A is waiting on something slow, rather than sitting idle until task A finishes, which is a real, meaningful speedup even on a single core with nothing running in true parallel.

A useful test for whether something is truly concurrent is asking whether its tasks could, in principle, be reordered or interleaved differently and still produce a correct result. If reordering breaks correctness, the tasks were never independent enough to be safely concurrent in the first place, and that dependency needs to be handled explicitly.

---

## 2. What Parallelism Actually Means

Parallelism is a property of execution: multiple tasks physically running at the same literal instant, which requires multiple actual execution units, multiple CPU cores, multiple machines, or both. Where concurrency is about dealing with many things at once, parallelism is about doing many things at once.

Parallelism is what actually speeds up computation-heavy work. Splitting a large computation into pieces that run on different cores simultaneously finishes the total work faster in real wall-clock time, in a way that simply interleaving those same pieces on one core never could, since interleaving does not reduce the total amount of CPU time needed, it only changes the order things happen in.

It is worth noting that parallel hardware does not automatically make a program parallel. A program has to be written, or a runtime has to be smart enough, to actually split work across the available cores. Simply running a single-threaded program on a thirty-two core machine leaves thirty-one of those cores completely idle.

---

## 3. The Classic Distinction: One Cook Versus Many Cooks

![One cook switching between two dishes is concurrency; two cooks each working a separate dish at the same time is parallelism](../images/concurrency-vs-parallelism/1785396030019-500709958.png)

One cook working on two dishes at once, chopping vegetables for one while water boils for the other, stirring one pot and then checking the oven for the other, is concurrency. Progress happens on both dishes, but the cook is still only physically doing one action at any given instant, just switching attention efficiently between the two.

Two cooks, each assigned one dish, working at the exact same time in the same kitchen, is parallelism. Both dishes are genuinely progressing simultaneously because there are two separate people, two separate sets of hands, doing the actual work at once. The distinction is not about how organized or fast either kitchen looks from the outside, it is about whether there is truly more than one actor doing work at the same instant.

This analogy also explains why concurrency alone can still feel fast to an outside observer even without any true parallelism. A skilled single cook juggling several dishes efficiently can genuinely outperform a disorganized kitchen with multiple cooks stepping on each other, which mirrors how a well-built single-threaded event loop can comfortably outperform a poorly coordinated multi-threaded design.

---

## 4. Concurrency Without Parallelism

A single-threaded event loop, the model behind Node.js and a great deal of modern async programming, is the clearest example of concurrency without parallelism. It runs on one thread, meaning only one line of application code executes at any given instant, yet it can have thousands of network requests in flight at once, because whenever a request is waiting on a slow operation like a database call, the event loop moves on to make progress on other requests rather than blocking.

This works remarkably well specifically for I/O-bound workloads, where the actual CPU work per request is small and most of the wall-clock time is spent waiting on something external. It works poorly for CPU-bound work, since a single long computation on the one thread blocks everything else from making progress until it finishes, with no other core available to pick up the slack.

---

### 4.1 Python Threads And The Global Interpreter Lock

Python is a genuinely instructive real-world case here. It has real operating system threads, and they are useful for concurrency, letting one thread wait on a network call while another proceeds, but the standard implementation includes a global interpreter lock that only allows one thread to execute Python bytecode at any given instant, regardless of how many CPU cores the machine has.

![Python threads provide concurrency, but the global interpreter lock prevents more than one of them from running Python code at the same literal instant](../images/concurrency-vs-parallelism/1785285494952-855759714.png)

This means Python threads give real concurrency for I/O-bound work, since a thread waiting on a network call releases the lock and lets another thread run, but they give essentially no parallelism for CPU-bound work, since two threads both doing heavy computation still take turns rather than truly running simultaneously.

**python**

```python
# CPU-bound work: threads do not help because of the GIL
from threading import Thread
def cpu_heavy():
    total = 0
    for i in range(50_000_000):
        total += i

# Two threads here still run Python bytecode one at a time
Thread(target=cpu_heavy).start()
Thread(target=cpu_heavy).start()

# Fix: separate processes, each with its own interpreter and GIL
from multiprocessing import Process
Process(target=cpu_heavy).start()
Process(target=cpu_heavy).start()
```

> **Why processes instead of threads**
> 
> Each separate process gets its own Python interpreter and its own global interpreter lock, so running CPU-bound work in separate processes genuinely achieves parallelism where threads could not, at the cost of the heavier memory footprint and slower communication that comes with separate processes instead of shared-memory threads.

Other languages make different choices here deliberately. Go runtime, for instance, has no global interpreter lock equivalent, and its lightweight goroutines can genuinely run in parallel across cores whenever the workload allows it, which is a large part of why it is a common choice for services that need both easy concurrency and real parallelism without reaching for separate processes.

---

## 5. Parallelism Without Concurrency

The reverse case is less common but real: a single logical task, with no separate independent pieces to interleave, split across multiple cores purely to finish faster. A large numeric computation, like multiplying big matrices, can be divided into independent chunks that each run on a different core simultaneously, with no interleaving or task-switching logic involved at all, since there was only ever one task to begin with, just split spatially across hardware rather than divided into separate logical threads of control.

This is the domain of data-parallel and vectorized computation, common in scientific computing, graphics, and increasingly machine learning workloads, where the win comes purely from throwing more simultaneous execution units at one big, uniform piece of work.

---

### 5.1 Splitting One Job Into Independent Chunks

The clearest mental picture of parallelism without concurrency is a single large job that gets divided into independent chunks purely so multiple workers can each finish a piece at the same time.

![A single big job split into independent chunks, computed simultaneously, and combined back together, with no interleaving logic needed at all](../images/concurrency-vs-parallelism/1785285496617-997172245.png)

There is no scheduling decision to make about which chunk runs when relative to another logical task, because there is no other logical task, only the one job split spatially. This is why data-parallel frameworks look so different in design from concurrency-oriented tools like event loops: they are solving a fundamentally different problem, dividing one thing, rather than juggling many things.

The combining step at the end, taking all the independent results and merging them into one final answer, is often where the remaining sequential portion of an otherwise parallel job hides, and it is worth checking specifically, since a combine step that itself takes a long time can end up being the new bottleneck once the parallel portion has been sped up.

---

## 6. Why This Distinction Matters For System Design

The practical consequence of all this is that the fix for a slow system depends entirely on which one it is actually short of. A system spending most of its time waiting on network calls and database queries is starved for concurrency, and adding more CPU cores barely helps, since the cores would mostly sit idle waiting on the same slow external calls the original design was already waiting on.

A system spending most of its time doing heavy computation is starved for parallelism, and improving concurrency alone, interleaving more tasks on the same single core, does nothing for it, since the total amount of CPU work needed has not changed, only the order it happens in. Correctly diagnosing which one a system actually needs, before reaching for a fix, is the entire value of understanding this distinction.

---

### 6.1 The Limit On How Much Parallelism Can Help

Even once a workload is genuinely parallelizable, there is a mathematical ceiling on how much adding more parallel workers actually helps, formalized as Amdahl law. Any part of the work that must happen sequentially, that cannot be split and run alongside the rest, puts a hard cap on the maximum possible speedup, no matter how many cores or machines get thrown at the parallel portion.

![A fixed sequential portion of the work caps the best possible speedup regardless of how much additional parallel capacity is added](../images/concurrency-vs-parallelism/1785285498137-484819811.png)

> **The practical lesson**
> 
> Before investing heavily in parallelizing a workload, it is worth identifying how much of it is genuinely sequential. A workload that is half sequential can never go faster than twice its original speed no matter how many parallel workers are added, which changes whether that investment is worthwhile at all.

This is also why embarrassingly parallel problems, ones with almost no sequential portion at all, like the map-reduce style workload covered later in this topic, are so prized in large-scale computing. They come closest to the ideal case where adding more parallel capacity keeps paying off nearly linearly instead of hitting diminishing returns quickly.

---

## 7. Concurrency Primitives

- Threads, which give the operating system multiple independent sequences of execution to schedule, even on a single core.
- Async and await style coroutines, which let a single thread suspend a task while it waits and pick up other work in the meantime.
- Event loops, a scheduler that repeatedly picks the next ready piece of work to run on a single thread.
- The actor model, where independent actors process messages one at a time but many actors can be in progress concurrently.

---

### 7.1 Cooperative Versus Preemptive Concurrency

An event loop is cooperative: a task keeps running until it deliberately yields control, typically by awaiting something slow, and a task that never yields blocks everything else indefinitely. This puts real responsibility on application code to avoid long-running synchronous work, since nothing external will interrupt it on the misbehaving task behalf.

Operating system threads are preemptive: the scheduler can interrupt a running thread at essentially any point to give another thread a turn, whether or not that thread was written to yield cooperatively. This is more forgiving of a poorly behaved task hogging the processor, at the cost of the scheduling overhead and synchronization concerns that come with threads.

This is exactly why frameworks built around cooperative concurrency, like a single-threaded event loop, are so strict about never running blocking, long synchronous calls directly on that loop, and instead push anything CPU-heavy off to a worker pool. It is a discipline the runtime cannot enforce on its own, so it falls on whoever writes the application code.

---

## 8. Parallelism Primitives

- Multiple CPU cores within one machine, the most direct form of parallel hardware.
- Multiple processes, which sidestep issues like single-threaded interpreter locks by running fully independent copies of a program.
- Distributed computing across many machines, the parallelism behind frameworks that split a huge job into pieces run on an entire cluster at once.
- Vectorized or SIMD instructions, where a single CPU instruction operates on multiple data values simultaneously.

---

### 8.1 MapReduce As Parallelism At Scale

The map-reduce pattern popularized by early big data systems is one of the cleanest large-scale examples of parallelism without concurrency concerns. A huge dataset gets split into pieces, a map task runs the exact same computation on each piece completely independently and in parallel across many machines, and a reduce step combines the independent results together.

![Map tasks process independent pieces of data in parallel across many machines, and a reduce step combines their results](../images/concurrency-vs-parallelism/1785285499740-808833277.png)

Because each map task is fully independent, with no shared mutable state between them, this pattern sidesteps the race condition concerns that come up whenever parallel or concurrent work touches something in common. The independence is not an accident, it is the entire design choice that makes this style of parallelism scale cleanly to thousands of machines.

Modern successors to this original model refine it further, keeping data in memory between stages rather than writing to disk after every step, but the core idea driving the parallelism, splitting independent data into pieces processed simultaneously across a cluster, remains exactly the same.

---

## 9. Race Conditions And Shared State

![Two threads reading the same value before either writes back can silently lose an update, a classic race condition](../images/concurrency-vs-parallelism/1785285501318-346003523.png)

The moment two things happen concurrently or in parallel and touch the same shared piece of data, a new class of bug becomes possible: a race condition, where the final result depends on the unpredictable timing of which operation happens to finish first. Two threads each reading a counter, incrementing it, and writing it back can silently lose an update if both read the same starting value before either writes back.

**java**

```java
// Not thread-safe: read-modify-write is not one atomic step
class Counter {
    private int count = 0;
    void increment() { count = count + 1; }
}

// Thread-safe: the increment is a single atomic operation
class SafeCounter {
    private final AtomicInteger count = new AtomicInteger(0);
    void increment() { count.incrementAndGet(); }
}
```

> **This risk exists for concurrency too, not just parallelism**
> 
> Even on a single core with no true parallelism, interleaving two tasks that share state at the wrong point can produce exactly this same kind of bug. Race conditions are a hazard of shared mutable state accessed by more than one logical flow, regardless of whether that flow is truly simultaneous or merely interleaved.

---

### 9.1 Locks: The Most Direct Fix

The most direct fix for the race condition shown earlier is a lock: a mechanism that only lets one thread at a time enter the section of code that reads, modifies, and writes the shared value, forcing every other thread wanting the same access to wait its turn.

![A lock ensures only one thread at a time can read, modify, and write the shared value, eliminating the interleaving that caused the lost update](../images/concurrency-vs-parallelism/1785285503550-159299820.png)

Locks solve the correctness problem directly but reintroduce a version of the exact trade-off this topic opened with: code protected by a lock can no longer truly run in parallel, since only one holder of the lock proceeds at a time. Reaching for a lock correctly means accepting that the protected section becomes serialized, and keeping that section as small as possible is what keeps the rest of the system genuinely parallel.

Lock-free and atomic-operation based techniques exist specifically to avoid this serialization cost for simple cases like counters, using hardware-level atomic instructions instead of a full lock, which is why the corrected counter example earlier reached for an atomic integer rather than a lock for something as small as an increment.

---

## 10. A Worked Example

Consider a web server handling ten thousand simultaneous connections, most of them waiting on a slow downstream API call. Handling this well is fundamentally a concurrency problem: the server needs to hold ten thousand things in flight and make progress on whichever ones are ready, and a single well-built event loop can do this efficiently on one core, since almost all of that time is spent waiting, not computing.

Now add a feature that resizes an uploaded image on the server before storing it, real CPU-bound work. Handling one resize does not block the ten thousand connections for long, but handling many resizes at once on the same single core they arrive on would, since CPU-bound work cannot be interleaved away the way waiting can. The fix is parallelism specifically for that piece: offloading image resizing to a separate pool of worker processes or threads that can run on other cores, while the event loop keeps handling the concurrency of everything else.

---

### 10.1 Putting Numbers On It

Say each of those ten thousand connections spends ninety-eight percent of its time waiting on the downstream API and two percent doing actual computation. A single event loop thread can genuinely serve all ten thousand well, because the CPU is barely ever the bottleneck, almost all of the wall-clock time across all those connections is spent waiting somewhere else entirely.

Now say the image resize work takes two hundred milliseconds of pure CPU time per image, and a hundred images arrive per second. That is twenty full seconds of CPU work needed every second, which is mathematically impossible on one core no matter how cleverly the event loop schedules it. This is the exact point where the problem stops being solvable with concurrency alone and becomes a genuine parallelism requirement instead.

These two numbers, the fraction of time spent waiting versus computing, are worth measuring directly rather than assumed, since a service can genuinely be a mix of both, with one endpoint dominated by waiting and another by computation, needing entirely different treatment even within the same codebase.

---

## 11. Common Anti-Patterns

- Adding more threads or cores to fix a system that is actually waiting on a slow network call, not short on CPU.
- Running heavy CPU-bound work directly on a single event loop thread, blocking every other concurrent task behind it.
- Sharing mutable state across concurrent or parallel tasks with no synchronization at all, inviting race conditions.
- Assuming a language or runtime known for concurrency, like an async event loop, automatically gives parallelism too.

---

### 11.1 A Practical Diagnostic Checklist

- Profile first: is the slow path spending its time waiting on something external, or doing computation.
- If it is waiting, look at concurrency: can more of that waiting happen at once instead of one at a time.
- If it is computing, look at parallelism: can the computation be split across more cores or machines.
- Check for shared mutable state touched by more than one concurrent or parallel path before assuming a fix is safe.

> **Why profiling has to come first**
> 
> Guessing which one a system needs and building the wrong kind of fix is a common source of wasted engineering effort. A quick profiling pass showing where time actually goes is far cheaper than rewriting a system around the wrong assumption.

This checklist is deliberately short because the real skill here is not memorizing more techniques, it is resisting the urge to reach for a fix before confirming which of the two problems is actually present.

---

## 12. Real-World Examples

| System | What it demonstrates |
|---|---|
| Node.js event loop | Concurrency without parallelism: one thread, many tasks in flight, ideal for I/O-bound work |
| Python with the global interpreter lock | Concurrency through threads, but genuine parallel execution of Python code is restricted to one thread at a time |
| Go goroutines | Concurrency by default, and genuine parallelism too when the runtime is allowed to use multiple cores |
| Big data processing frameworks | Parallelism as the primary goal, splitting one large computation across many machines at once |

Looking at this table, notice that the same language or runtime can sit in different places depending on the specific workload. Go code doing mostly I/O-bound work is really leaning on concurrency the same way Node.js does, even though it also happens to offer genuine parallelism when the workload calls for it.

---

## 13. HLD Interview: How to Talk About This

This distinction comes up whenever an interview touches on why a system is slow, and the strongest answers diagnose the actual bottleneck, waiting versus computing, before proposing a fix. Proposing more threads for a network-bound problem, or proposing an async rewrite for a CPU-bound problem, are both common tells that the difference is not fully internalized.

It is also worth mentioning the Python global interpreter lock by name if it comes up, since it is a genuinely instructive real-world case of a language offering concurrency, through threads, without full parallelism for CPU-bound Python code, which is exactly why CPU-heavy Python workloads commonly reach for multiple processes instead of multiple threads.

> Concurrency is about structure. Parallelism is about hardware. A fast system usually needs the right amount of both, applied to the right parts of the problem.

---

### 13.1 A Common Follow-Up Question

A frequent follow-up asks how you would speed up a slow API endpoint, deliberately without specifying whether the slowness comes from waiting or computing. The strong response is to say that answer depends on where the time actually goes, and to name the diagnostic step, profiling or tracing the request, before committing to either an async concurrency fix or a parallel computation fix.

A second common follow-up asks whether adding caching would help either case. Caching can reduce how often the slow or heavy work needs to happen at all, which is a genuinely different lever from either concurrency or parallelism, worth naming explicitly as a complementary fix rather than a substitute for correctly diagnosing which of the two the remaining work actually needs.

Keep the cook analogy close at hand for interviews specifically. It compresses the entire distinction into one sentence an interviewer can immediately verify you understand, which is a surprisingly effective way to open an answer before going into the deeper mechanics covered throughout this topic.

---

## Key Takeaways

- Concurrency is dealing with multiple tasks in overlapping time; parallelism is executing multiple tasks at the same literal instant.
- Concurrency helps I/O-bound work by making progress elsewhere while one task waits; parallelism helps CPU-bound work by truly dividing the computation.
- A single core can be concurrent but never truly parallel; multiple cores or machines are required for real parallelism.
- Shared mutable state touched by concurrent or parallel tasks risks race conditions and needs explicit synchronization.
- Diagnosing whether a system is short on concurrency or short on parallelism should come before choosing a fix.
