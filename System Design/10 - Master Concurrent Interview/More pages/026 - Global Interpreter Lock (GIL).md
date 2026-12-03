# Global Interpreter Lock (GIL)

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/python-global-interpreter-lock-gil

*Picture a developer new to Python who adds four extra threads to a heavy number crunching function expecting it to run four times faster on a four core machine. Instead it runs at almost exactly the same speed as before and sometimes even a little slower once the overhead of managing those threads is factored in. This surprising result confuses countless engineers coming from languages where threads map cleanly onto real parallel execution across cores. The explanation lives inside a single design decision baked deep into the standard Python interpreter called the global interpreter lock and understanding exactly what it does and does not restrict is one of the most important things to get right about Python concurrency.*

---

## 1. What The Global Interpreter Lock Is

The global interpreter lock commonly shortened to the GIL is a single mutex inside the standard CPython interpreter that only allows one thread to execute Python bytecode at any given instant even on a machine with many CPU cores.

![Three separate Python threads all wanting to run but the global interpreter lock only allowing exactly one of them to actually execute Python bytecode at any single instant](../images/python-global-interpreter-lock-gil/1788697869109-978902870.png)

> 💡 **Definition**
> 
> The global interpreter lock is a single lock inside CPython that permits only one thread to execute Python bytecode at a time regardless of how many CPU cores the machine has.

---

## 2. Why CPython Has A GIL At All

CPython manages memory partly through reference counting where every object tracks how many references point to it. Without a single lock protecting that counting logic two threads could corrupt an object's reference count at the exact same instant.

The GIL was chosen decades ago as a simple way to make the interpreter's internals safe for threads without requiring fine grained locking around every single object which would have been far more complex to implement correctly.

This design decision predates multi core consumer hardware becoming the norm which is part of why a tradeoff that looked entirely reasonable at the time now draws so much attention on modern many core machines.

---

## 3. Only One Thread At A Time

Regardless of how many threads a Python program creates only one of them ever actually executes Python bytecode at any given moment. The interpreter periodically switches which thread holds the GIL to give every thread a fair turn.

![A timeline showing the interpreter switching which thread holds the global interpreter lock over time so multiple threads still make interleaved progress even though only one runs at once](../images/python-global-interpreter-lock-gil/1788697870490-277194879.png)

---

## 4. How The Interpreter Decides When To Switch

Older versions of CPython switched which thread held the GIL after a fixed number of bytecode instructions while modern versions switch based on an elapsed time interval which tends to produce fairer results under mixed workloads.

**python**

```python
import sys
sys.setswitchinterval(0.005)
```

*Adjusting how often the interpreter considers switching which thread holds the GIL though the default rarely needs changing*

---

## 5. A Concrete Benchmark

Timing the exact same CPU heavy loop running on one thread versus four threads makes the GIL's effect on pure computation impossible to miss rather than merely theoretical.

**python**

```python
import time, threading

def cpu_heavy():
    total = 0
    for i in range(20_000_000):
        total += i

start = time.time()
cpu_heavy()
cpu_heavy()
cpu_heavy()
cpu_heavy()
print("sequential:", time.time() - start)

start = time.time()
threads = [threading.Thread(target=cpu_heavy) for _ in range(4)]
for t in threads: t.start()
for t in threads: t.join()
print("threaded:", time.time() - start)
```

*Running the same total amount of work sequentially and then across four threads and observing almost no improvement in the threaded case*

Running this exact benchmark on a typical multi core machine shows the threaded version finishing in roughly the same time as the sequential version or occasionally even slightly slower once thread scheduling overhead is included.

---

## 6. The Historical Convoy Effect Problem

Older versions of CPython suffered from a well documented issue where a single CPU bound thread could repeatedly reacquire the GIL faster than an IO bound thread could get a fair turn which effectively starved threads waiting on input output.

This behavior was nicknamed the convoy effect and it directly motivated the switch from a fixed instruction count to a time based interval for deciding when to release the GIL to another waiting thread.

---

## 7. CPU Bound Work And The GIL

A CPU bound workload spends nearly all of its time executing Python bytecode which means threads running that kind of work spend most of their time fighting over the GIL rather than genuinely running in parallel.

![CPU bound threads constantly contending for the GIL and seeing little real speedup compared with IO bound threads that release the GIL while waiting and see real overlap between them](../images/python-global-interpreter-lock-gil/1788697871159-858357597.png)

**python**

```python
def cpu_heavy():
    total = 0
    for i in range(50_000_000):
        total += i
    return total

# running this on four threads does not run four times faster
```

*A pure computation loop that gains little from additional threads since every thread still needs the GIL to execute its bytecode*

---

## 8. IO Bound Work And The GIL

A thread performing a blocking input output operation such as a network read or a file read releases the GIL for the duration of that wait which lets a completely different thread run Python bytecode during that same window.

![A thread holding the global interpreter lock releasing it the moment it calls a blocking input output operation so another thread can run Python bytecode during that wait](../images/python-global-interpreter-lock-gil/1788697871812-286758760.png)

This exact release is why the previous topic's file downloading scenario genuinely benefits from threading even though the GIL exists. Every download spends its time waiting on the network rather than executing Python bytecode.

---

## 9. A Practical Rule Of Thumb

| Workload Type | Benefit From Threading | Better Alternative If Any |
|---|---|---|
| Network Or Disk Bound | Genuinely helpful since the GIL releases during the wait | Threading is usually already the right tool |
| Pure CPU Bound Computation | Little to no benefit due to constant GIL contention | Multiprocessing or a native extension that releases the GIL |
| A Mix Of Both | Partial benefit depending on the exact ratio | Profile before choosing either tool |

---

## 10. Bypassing The GIL With Multiprocessing

Since the GIL lives inside a single interpreter process the straightforward way around it is running separate processes instead of threads. Each process gets its own interpreter and therefore its own independent GIL.

![Two separate processes each with their own independent global interpreter lock running on two different CPU cores which achieves genuine parallel execution unlike threads inside one process](../images/python-global-interpreter-lock-gil/1788697872476-801842496.png)

This tradeoff is explored in full detail in the very next topic which compares threading and multiprocessing directly and covers exactly when each one is the right choice.

---

## 11. How Native Extensions Release The GIL

Libraries written in C or another native language such as numpy can explicitly release the GIL around a heavy computation performed entirely in native code and reacquire it only once that computation finishes and control returns to Python.

![A Python thread calling into a native extension which explicitly releases the global interpreter lock for the duration of a heavy native computation and reacquires it before returning control to Python](../images/python-global-interpreter-lock-gil/1788697873129-95993234.png)

This is precisely why numerical libraries built this way can genuinely use multiple cores from Python threads despite the GIL since the actual heavy computation happens entirely outside of it.

---

## 12. Inspecting Bytecode With The Dis Module

Python's built in dis module can print the exact bytecode instructions a function compiles down to which makes it possible to see precisely how many discrete steps an apparently simple operation like incrementing a counter actually involves.

**python**

```python
import dis
dis.dis("counter += 1")
```

*Printing the individual bytecode instructions behind a single line of Python to see why the interpreter can switch threads in the middle of it*

---

## 13. The GIL And Async IO

Asyncio covered in the next topic sidesteps the GIL question entirely for a different reason. It runs everything on a single thread by design so there is only ever one thread contending for the GIL in the first place.

This is exactly why asyncio and threading solve a similar sounding problem through very different mechanisms and comparing them directly only makes sense once both have been covered on their own terms.

---

## 14. Free Threaded Python

A significant ongoing effort tracked under Python enhancement proposal seven zero three aims to make a GIL free build officially supported which would let CPU bound Python threads finally achieve true parallel execution.

Removing the GIL safely requires replacing its coarse protection with many smaller more targeted locks throughout the interpreter which introduces its own performance tradeoffs for single threaded code that this course does not need to cover in depth.

---

## 15. Why The GIL Was Not Simply Removed Earlier

Early attempts to remove the GIL made single threaded Python code measurably slower since replacing one simple lock with many smaller locks throughout the interpreter adds real overhead to every single operation.

Because the overwhelming majority of Python programs are single threaded the interpreter's maintainers prioritized keeping that common case fast for decades before committing to an officially supported GIL free build.

---

## 16. Locks Still Matter Despite The GIL

Even in a GIL protected interpreter a lock is still required around any compound operation on shared state exactly as demonstrated earlier in this topic with the counter example.

**python**

```python
lock = threading.Lock()

def increment():
    with lock:
        global counter
        counter += 1
```

*Protecting the same compound increment with an explicit lock so it becomes safe regardless of how the interpreter happens to switch threads*

---

## 17. Common Confusion Threads Versus True Parallelism

Python threads absolutely provide real concurrency in the sense that multiple tasks make progress during overlapping time. What they do not provide for pure Python computation is true parallelism where two threads execute at the exact same physical instant.

> **Interview Tip**
> 
> If asked whether Python threads run in parallel the precise answer distinguishes concurrency from parallelism and explains that the GIL blocks the second one for pure Python bytecode specifically.

---

## 18. Does The GIL Affect Correctness Or Only Performance

A common misconception assumes the GIL makes Python threads immune to race conditions entirely. The GIL only guarantees that individual bytecode instructions run atomically and a compound operation built from several bytecode instructions can still race exactly as covered earlier in this course.

**python**

```python
counter = 0

def increment():
    global counter
    counter += 1  # still not atomic despite the GIL
```

*A compound read modify write operation that can still lose updates across threads even with the GIL in place*

---

## 19. Why This Compound Operation Still Races

Incrementing a counter actually compiles down to several separate bytecode instructions and the interpreter is free to switch which thread holds the GIL in between any of those instructions leaving the same lost update window covered in the race conditions topic earlier in this course.

---

## 20. Efforts To Remove The GIL

Newer experimental builds of CPython have introduced an optional mode that removes the GIL entirely to allow true multi threaded parallelism for pure Python code at the cost of some single threaded performance and ecosystem compatibility.

> **Practical Note**
> 
> As of this course a GIL free build remains an opt in experimental option rather than the default behavior of the standard Python interpreter most projects actually run.

---

## 21. Real World Example A Web Scraper

A scraper fetching hundreds of pages benefits enormously from threading since each fetch spends almost all of its time waiting on the network which releases the GIL and lets other fetches proceed during that same window.

---

## 22. Real World Example Image Processing

A batch job resizing thousands of images performs heavy CPU bound work in pure Python and sees little benefit from threading alone which is exactly the situation the next topic's multiprocessing comparison addresses directly.

---

## 23. Real World Example A Mixed Workload Service

A service that both parses incoming files with pure Python logic and waits on a downstream database call within the same request handler experiences the GIL differently for each half of its own work and often benefits from combining threading for the waiting portion with a separate process pool for the parsing portion.

---

## 24. Debugging Suspected GIL Contention

A CPU bound Python program that scales poorly across threads can be diagnosed by simply comparing single threaded and multi threaded run times directly rather than guessing based on CPU utilization graphs alone.

**python**

```python
import time
start = time.perf_counter()
# run workload here
print(time.perf_counter() - start)
```

*A minimal timing harness for comparing a workload's single threaded and multi threaded performance directly*

---

## 25. Common Mistakes Engineers Make

- Assuming Python threads provide the same true parallelism for CPU bound code that platform threads provide in other languages
- Believing the GIL makes every Python operation atomic and therefore free of every possible race condition
- Reaching for threading on a purely CPU bound workload instead of multiprocessing or a GIL releasing native library
- Forgetting that a compound operation like incrementing a counter can still race even with the GIL in place
- Assuming every third party native library automatically releases the GIL during its heavy operations

---

## 26. A Short Checklist Before Reaching For Threading

1. Identify whether the workload spends most of its time waiting on input output or executing pure Python computation
2. Check whether any heavy native library involved actually documents releasing the GIL during its own work
3. Benchmark a small representative sample before assuming threading will or will not help
4. Consider multiprocessing or a native extension whenever the workload turns out to be genuinely CPU bound

---

## 27. Comparing Python To Other Languages

Ruby's original MRI interpreter carries a very similar global interpreter lock for many of the same reference counting reasons which means the tradeoffs covered in this topic apply almost identically to threaded Ruby code as well.

Java and Go by contrast were designed from the outset with fine grained internal locking that allows true multi core parallelism from ordinary threads which is exactly why the same four thread benchmark from earlier in this topic would show a real speedup in either of those languages.

---

## 28. Per Object Locks As An Alternative Design

An alternative to one single global lock is giving every individual object its own lock which is precisely the direction the free threaded Python effort ultimately takes to remove the GIL safely.

The tradeoff with this approach is that acquiring and releasing many small locks throughout ordinary execution adds overhead that a single simple GIL never had to pay in the common single threaded situation.

---

## 29. The GIL In Compiled Extensions You Did Not Write

Any third party library implemented partly in C decides for itself whether and when to release the GIL around its own native code which means two libraries that look similar from Python can behave very differently under threading.

Checking a library's own documentation for whether it releases the GIL during its heavy operations is the only reliable way to know whether threading will actually help a workload built around it.

---

## 30. Why Interviewers Test This

This is one of the most Python specific interview questions in the entire concurrency space and it quickly separates candidates who understand CPython's internals from those who only know general threading theory.

A strong candidate distinguishes clearly between CPU bound and IO bound workloads and explains precisely why the GIL treats each one so differently.

---

## 31. How To Explain This Cleanly In An Interview

1. Define the GIL as a single lock in CPython that lets only one thread run Python bytecode at a time
2. Explain that the GIL releases during blocking input output which is why threading still helps IO bound work
3. Explain that CPU bound work sees little benefit from threading because of constant GIL contention
4. Mention multiprocessing and GIL releasing native extensions as the two standard ways around this limitation

---

## 32. Common Misconceptions

- The GIL does not make Python single threaded and threads genuinely run concurrently for IO bound work
- The GIL does not make every operation atomic and compound operations can still race across threads
- The GIL is specific to CPython and other Python implementations handle this concern differently
- Multiprocessing does not inherit the GIL limitation since each process runs its own separate interpreter

---

## 33. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does adding threads to a CPU bound Python function often fail to speed it up
2. Why does threading still help a network bound Python program despite the GIL existing
3. Why can a simple counter increment still race across Python threads even with the GIL
4. What are the two standard ways to work around the GIL for CPU bound work
5. Why might one third party native library benefit from threading while another very similar one does not

Compare your answers against the concrete benchmark shown earlier in this topic rather than against intuition alone.

> 💡 **Self Check**
> 
> If you can explain to a beginner exactly why their four threaded computation did not run four times faster you have genuinely internalized this topic.

---

## 34. Key Terminology Recap

- The global interpreter lock lets only one thread execute Python bytecode at a time inside CPython
- The GIL releases during blocking input output which is why threading helps IO bound workloads
- CPU bound work sees little benefit from threading due to constant contention for the GIL
- Multiprocessing and GIL releasing native extensions are the two standard ways around this limitation

---

## 35. Key Takeaway

1. The GIL is a single CPython lock that permits only one thread to run Python bytecode at any instant
2. IO bound workloads genuinely benefit from threading since the GIL releases during a blocking wait
3. CPU bound workloads need multiprocessing or a GIL releasing native library rather than plain threading
4. The GIL affects true parallelism rather than correctness and compound operations can still race across threads
5. Free threaded Python is actively moving toward removing this limitation but remains an opt in build for now

The next topic builds directly on this one by comparing threading and multiprocessing head to head and giving concrete guidance on choosing between the two for a given workload.
