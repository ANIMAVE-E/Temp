# Threading vs. Multiprocessing

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/python-threading-vs-multiprocessing

*Picture two engineers debugging the exact same slow batch job independently. One engineer adds threads and sees almost no improvement at all because the job spends its time crunching numbers in pure Python. The other engineer adds processes instead and watches the same job finish in a quarter of the time on a four core machine. Both engineers technically added concurrency to the exact same program yet only one of them actually got a real speedup. This topic explains precisely why threading and multiprocessing behave so differently in Python and gives you a clear decision process for choosing the right one before you write a single line of code.*

---

## 1. Two Very Different Tools

Threading runs multiple threads inside one single process sharing the exact same memory space while multiprocessing runs multiple completely separate processes each with its own independent memory and its own independent Python interpreter.

The previous topic explained why the global interpreter lock limits threading's benefit for CPU bound work. Multiprocessing exists specifically to sidestep that exact limitation by giving every worker its own interpreter and therefore its own GIL.

Both tools ultimately let a Python program make progress on more than one thing at once. The right one to reach for depends entirely on whether that progress needs true parallel computation or simply needs to overlap waiting time.

---

## 2. How Threading Shares Memory

Every thread inside a Python process reads and writes the exact same objects in the exact same memory space which is what makes sharing data between threads cheap but also what makes protecting that shared data from races necessary.

![Three threads all reading and writing the exact same shared memory inside one single process which makes data sharing cheap but requires careful synchronization](../images/python-threading-vs-multiprocessing/1788698097707-550868274.png)

---

## 3. How Multiprocessing Separates Memory

Each process spawned by the multiprocessing module gets its own completely independent memory space and its own independent Python interpreter with its own independent global interpreter lock.

![Two separate processes each with their own independent memory running on two different CPU cores and communicating only through explicit inter process communication rather than shared memory](../images/python-threading-vs-multiprocessing/1788698098603-637374094.png)

This separation is exactly what allows multiprocessing to achieve genuine parallel execution of pure Python code across multiple cores since there is no single shared GIL limiting more than one process at a time.

---

## 4. Creating A Process

The multiprocessing module deliberately mirrors the threading module's own API closely enough that switching from one to the other often means changing very little beyond the import statement and the class name itself.

**python**

```python
import multiprocessing as mp

def cpu_heavy(n):
    return sum(i * i for i in range(n))

if __name__ == "__main__":
    p = mp.Process(target=cpu_heavy, args=(10_000_000,))
    p.start()
    p.join()
```

*Creating and starting a process using almost the exact same API shape as creating and starting a thread*

---

## 5. Start Methods Fork Spawn And Forkserver

Multiprocessing supports several different start methods for creating a new process. Fork duplicates the parent process directly on platforms that support it while spawn starts a completely fresh interpreter from scratch.

**python**

```python
mp.set_start_method("spawn")
```

*Explicitly choosing the spawn start method which behaves consistently across every supported platform*

Fork is fast since it copies the parent's existing memory but it can behave unexpectedly if the parent process already holds open file handles or locks at the moment of forking. Spawn is slower to start but behaves far more predictably which is why it is the default on some platforms.

---

## 6. Daemon Processes

A process can be marked as a daemon the same way a thread can which means it will be terminated automatically when the main process exits rather than being allowed to keep running independently.

**python**

```python
p = mp.Process(target=background_task, daemon=True)
p.start()
```

*Marking a process as a daemon so it never outlives the main process that created it*

---

## 7. Terminating A Process

Unlike a thread a process can genuinely be forced to stop from the outside through terminate which sends a kill signal to it directly rather than relying on the cooperative stop flag pattern threads require.

**python**

```python
p = mp.Process(target=long_running_task)
p.start()
p.terminate()
p.join()
```

*Forcibly stopping a process that a thread has no equivalent safe way to stop from the outside*

> **Practical Note**
> 
> Terminating a process abruptly can leave shared resources such as a lock in an inconsistent state so it should be reserved for situations where a cleaner shutdown genuinely is not possible.

---

## 8. Exception Propagation Across Processes

An exception raised inside a worker process does not automatically appear in the parent process the way it might seem to. A Pool's map method does reraise a worker's exception in the caller but a plain Process requires explicitly passing the error back yourself.

**python**

```python
def worker(q):
    try:
        q.put(("ok", compute()))
    except Exception as e:
        q.put(("error", e))
```

*Explicitly capturing and forwarding an exception from a worker process back to the parent through a queue*

---

## 9. Why The Name Guard Matters

The if __name__ == main guard is required when using multiprocessing on some platforms since starting a new process can involve reimporting the main module and without that guard the child process would try to spawn its own children endlessly.

> **Practical Note**
> 
> Forgetting this guard is one of the most common early mistakes when first switching from threading to multiprocessing and it can cause an entire system to hang or crash under a flood of runaway child processes.

---

## 10. The Cost Of Communication Between Processes

Since processes do not share memory any data passed between a parent and a child process must be serialized through pickle copied across the boundary and deserialized on the other side.

![An object in the parent process being serialized through pickle copied across the process boundary and deserialized into an independent copy inside the child process](../images/python-threading-vs-multiprocessing/1788698099303-555646732.png)

This copying cost is exactly why multiprocessing works best when each worker needs relatively little input and produces relatively little output compared with the amount of actual computation performed in between.

---

## 11. What Cannot Be Pickled

Not every Python object can be pickled which means certain objects such as open file handles or database connections generally cannot be passed directly as arguments to a process and instead need to be created fresh inside each worker process.

**python**

```python
def worker(connection_string):
    conn = connect(connection_string)  # create fresh inside the worker
    ...
```

*Passing lightweight configuration into a worker process and creating anything unpicklable fresh inside that worker instead*

---

## 12. Sharing State Between Processes

Multiprocessing provides its own Queue and Pipe classes specifically designed to safely pass data between processes since ordinary in memory data structures cannot be shared directly the way they can between threads.

![A parent process and a child process exchanging data safely through a multiprocessing queue in both directions rather than sharing memory directly](../images/python-threading-vs-multiprocessing/1788698100688-54955197.png)

**python**

```python
queue = mp.Queue()

def worker(q):
    q.put(compute_result())

p = mp.Process(target=worker, args=(queue,))
p.start()
result = queue.get()
p.join()
```

*Sending a result back from a child process to the parent through a multiprocessing queue*

---

## 13. Shared Memory For Simple Values

For simple cases the multiprocessing module also provides Value and Array objects backed by real shared memory which avoids the pickling cost entirely for small numeric data specifically.

**python**

```python
counter = mp.Value("i", 0)

def increment(counter):
    with counter.get_lock():
        counter.value += 1
```

*A shared integer value with its own built in lock for safely incrementing it from multiple processes*

---

## 14. A Faster Shared Memory Alternative

For genuinely large data such as a big array the newer multiprocessing dot shared_memory module lets multiple processes map the exact same block of raw memory directly which avoids the pickling cost entirely rather than merely reducing it.

**python**

```python
from multiprocessing import shared_memory
shm = shared_memory.SharedMemory(create=True, size=1024)
# other processes attach with shared_memory.SharedMemory(name=shm.name)
```

*Creating a raw shared memory block that other processes can attach to directly without pickling any data at all*

This tool trades away some of the safety and convenience of automatic serialization in exchange for avoiding its cost entirely which only pays off once the data involved is large enough for that copying cost to actually matter.

---

## 15. A Concrete Timing Comparison

Running the same CPU heavy summation from the previous topic through a four worker process pool typically finishes in roughly a quarter of the single threaded time on a four core machine which is the real speedup threading alone could never achieve.

**python**

```python
import time, multiprocessing as mp

def cpu_heavy(n):
    return sum(i * i for i in range(n))

if __name__ == "__main__":
    start = time.time()
    with mp.Pool(4) as pool:
        pool.map(cpu_heavy, [10_000_000] * 4)
    print("multiprocessing:", time.time() - start)
```

*The same workload from the GIL topic's threading benchmark now finishing dramatically faster across four separate processes*

---

## 16. Process Pools For Many Tasks

Creating and tearing down a fresh process for every single task carries real overhead which is exactly why a Pool that reuses a fixed set of worker processes across many tasks is the standard tool for real workloads.

![Many independent tasks being distributed across a fixed pool of reused worker processes rather than creating and destroying a fresh process for every single task](../images/python-threading-vs-multiprocessing/1788698101338-542323902.png)

**python**

```python
with mp.Pool(processes=4) as pool:
    results = pool.map(cpu_heavy, [10_000_000] * 8)
```

*Distributing eight tasks across a pool of four reused worker processes and collecting their results*

---

## 17. Making The Decision

The right tool depends almost entirely on what kind of work actually dominates the workload rather than on which tool happens to feel more familiar.

![A decision process starting from the kind of work involved and routing to threading for waiting heavy work multiprocessing for pure computation and either one for computation already handled by a GIL releasing native library](../images/python-threading-vs-multiprocessing/1788698099989-108898188.png)

| Aspect | Threading | Multiprocessing |
|---|---|---|
| Memory Model | Shared memory within one process | Separate memory per independent process |
| Best Fit | Input output bound workloads | CPU bound pure Python computation |
| Communication Cost | Cheap since memory is already shared | Costs a pickle and copy across the process boundary |
| Startup Overhead | Lightweight compared with a full process | Heavier since each worker starts its own interpreter |

---

## 18. A Combined Approach

Some workloads genuinely benefit from combining both tools where a small number of worker processes each internally run several threads to overlap network waiting within that same process's own share of CPU bound work.

This layered approach adds real complexity and is usually only worth reaching for once a simpler single tool approach has already been measured and found insufficient for the workload's actual demands.

**python**

```python
def worker_process(urls):
    with mp.pool.ThreadPool(8) as thread_pool:
        return thread_pool.map(fetch_and_process, urls)

with mp.Pool(4) as process_pool:
    process_pool.map(worker_process, url_batches)
```

*Four worker processes each internally running eight threads to overlap network waiting within their own share of the total work*

---

## 19. Memory Overhead Of Many Processes

Every additional process carries the memory cost of its own separate Python interpreter and its own copy of any imported modules which can add up meaningfully once dozens of worker processes are running at once.

Threads by comparison share that same interpreter and module memory across all of them which is one more reason threading remains the lighter weight option whenever it is actually suitable for the workload.

---

## 20. Multiprocessing Versus Concurrent Dot Futures

The concurrent dot futures module covered in the next topic wraps both threading and multiprocessing behind one consistent higher level interface that feels closer to a modern executor than the lower level Process and Pool classes covered here.

Learning the lower level multiprocessing API first makes that higher level interface far easier to understand later since every concept it wraps such as pooling and pickling has already been covered directly in this topic.

---

## 21. Choosing A Number Of Worker Processes

A common default picks a worker count equal to the number of available CPU cores through os dot cpu_count since adding more workers than physical cores rarely helps a purely CPU bound workload and can even hurt it through added scheduling overhead.

**python**

```python
import os
worker_count = os.cpu_count()
with mp.Pool(worker_count) as pool:
    pool.map(cpu_heavy, tasks)
```

*Sizing a process pool to the machine's actual core count for a purely CPU bound workload*

---

## 22. Real World Example Parallel Data Processing

A script that needs to apply a heavy transformation to every row of a large dataset is a textbook multiprocessing use case since the work is pure computation with relatively small input and output per row.

---

## 23. Real World Example A Web Scraper Revisited

The web scraper from the previous topic remains a threading use case even in this topic's context since its bottleneck is network waiting rather than computation and multiprocessing would add unnecessary overhead without any real benefit.

---

## 24. Real World Example A Machine Learning Preprocessing Pipeline

A pipeline that resizes and normalizes thousands of images before training a model typically reaches for a process pool since image transformation is CPU bound pure computation that benefits directly from true parallel execution across cores.

---

## 25. Real World Example A Report Generation Service

A service that generates a heavy PDF report from a large dataset while also needing to fetch supporting data from several external APIs might combine both tools by fetching data with threads and generating the report itself in a separate worker process.

---

## 26. Why Interviewers Like This Specific Comparison

Unlike a purely academic definition question this comparison lets an interviewer hand a candidate a short workload description and watch them reason through cost tradeoffs out loud in real time.

---

## 27. Common Mistakes Engineers Make

- Reaching for multiprocessing on an input output bound workload where its extra overhead outweighs any real benefit
- Forgetting the if __name__ guard and triggering a runaway flood of child processes
- Passing an unpicklable object such as an open connection directly into a worker process
- Assuming threads and processes share memory identically and being surprised when a child process cannot see a parent's variables
- Creating far more worker processes than available cores for a purely CPU bound workload
- Calling terminate as a routine shutdown mechanism instead of only as a last resort

---

## 28. A Short Checklist Before Choosing

1. Measure whether the workload spends most of its time waiting or most of its time computing
2. Estimate how much data actually needs to cross the process boundary if multiprocessing is chosen
3. Confirm the if __name__ guard is in place before testing any multiprocessing code
4. Size a process pool to the machine's actual core count rather than an arbitrary large number

---

## 29. Why Interviewers Test This

This comparison tests whether a candidate can reason about a workload's actual bottleneck rather than defaulting to whichever tool they happen to already be comfortable with.

A strong candidate names the global interpreter lock as the underlying reason multiprocessing exists at all and can identify which tool fits a described workload correctly.

---

## 30. How To Explain This Cleanly In An Interview

1. State that threading shares memory within one process while multiprocessing uses separate processes with separate memory
2. Explain that the GIL limits threading's benefit for CPU bound work but not for input output bound work
3. Explain that multiprocessing avoids the GIL entirely since each process runs its own independent interpreter
4. Recommend threading for waiting heavy work and multiprocessing for pure computation heavy work

---

## 31. Common Misconceptions

- Multiprocessing is not simply threading with a different name and involves real memory separation and serialization cost
- Threads inside one process are not automatically safer than processes and still require the same synchronization discipline
- A process pool is not free to create and reusing one across many tasks matters for real performance
- Multiprocessing does not eliminate the need to think about shared state and instead requires explicit tools like Queue or Value

---

## 32. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does multiprocessing achieve true parallelism for CPU bound work while threading does not
2. Why is the if __name__ guard required when using multiprocessing
3. Why can an open database connection not simply be passed as an argument to a new process
4. When would combining threading and multiprocessing together make sense
5. Why does multiprocessing carry a higher memory overhead than threading for the same number of workers

Compare your reasoning against the decision process covered earlier in this topic rather than against a memorized rule.

> 💡 **Self Check**
> 
> If you can correctly route several different described workloads to threading or multiprocessing without hesitation you have genuinely internalized this topic.

---

## 33. Key Terminology Recap

- Threading shares memory within one process while multiprocessing uses fully separate processes and memory
- Multiprocessing avoids the global interpreter lock entirely since each process has its own independent interpreter
- Data passed between processes must be pickled and copied since memory is never shared directly
- A process pool reuses a fixed set of worker processes across many tasks instead of creating a fresh one per task

---

## 34. Key Takeaway

1. Threading fits input output bound workloads that spend most of their time waiting rather than computing
2. Multiprocessing fits CPU bound pure Python computation since it achieves genuine parallel execution across cores
3. Communication between processes costs real serialization overhead that threading never has to pay
4. Choosing correctly between the two starts with honestly identifying what kind of work the workload actually does
5. The next topic introduces asyncio which solves the waiting heavy case through yet another distinct concurrency model
