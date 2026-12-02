# The multiprocessing Module

*Python › Concurrency*

Source: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-the-multiprocessing-module

The previous topic's GIL genuinely explained why threading cannot speed up CPU-heavy work, one single shared approval stamp, no matter how many staff members exist. A Coimbatore textile mill genuinely solves an equivalent real problem by opening a genuinely separate branch office entirely, with its own real staff and its own real stamp, rather than fighting over one shared resource. multiprocessing.Process genuinely does the same thing in code, each process gets its own real, separate Python interpreter and its own real GIL, allowing genuinely true, simultaneous computation.

This topic covers multiprocessing, the genuine, real solution for CPU-heavy work the previous topic's GIL explanation pointed toward directly.

![multiprocessing, genuinely separate processes each with its own GIL, real true parallelism for CPU-heavy work](images/python-the-multiprocessing-module/1786107113968-801760659.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill genuinely solves its single-stamp bottleneck from the previous topic by opening a genuinely separate branch office entirely, with its own real staff and its own real approval stamp, rather than every worker fighting over one shared resource. multiprocessing.Process(target=heavy_calculation) genuinely creates that same real effect, each process is genuinely its own separate Python interpreter with its own GIL, allowing true, simultaneous computation across genuinely multiple real processor cores.

### 1.2 The business problem

> **The business problem**
>
> The previous topic's GIL genuinely means threading cannot speed up CPU-heavy work, exactly a real, heavy calculation, no matter how many threads a program creates.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> multiprocessing genuinely gives each task its own separate real process and its own GIL, exactly the textile mill's separate branch office, achieving true, simultaneous computation the previous topic's threading genuinely could not.

---

## 2. Core Concepts

### 2.1 multiprocessing.Process, genuinely a separate real process

multiprocessing.Process(target=func) genuinely creates an entirely separate Python interpreter, with its own real memory and its own GIL, unlike the previous topic's threads which genuinely share both.

### 2.2 .start() and .join(), genuinely the same real interface

process.start() and process.join() genuinely work exactly like the previous topic's threading, a deliberately familiar real interface for a genuinely different underlying mechanism.

### 2.3 multiprocessing.Pool, genuinely managing many workers at once

multiprocessing.Pool(processes=4) genuinely creates a real pool of worker processes, pool.map(function, items) genuinely distributes work across them automatically, exactly Module 21's map() but genuinely running in real parallel.

### 2.4 Processes genuinely do not share memory directly

Unlike the previous topic's threads, separate processes genuinely cannot directly access each other's variables, data must genuinely be passed explicitly, exactly through Pool's real return values.

| Threading | Multiprocessing |
|---|---|
| Genuinely shares one real GIL | Each process genuinely has its own real GIL |
| Genuinely shares memory directly | Genuinely separate memory, data passed explicitly |
| Best for waiting-bound work | Best for CPU-heavy work |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, the textile mill's separate branch offices**
>
> multiprocessing.Pool(processes=4) genuinely creates 4 separate real worker processes.pool.map(heavy_calculation, items) genuinely distributes items across all 4 workers.Each worker genuinely computes its own real share simultaneously, on a genuinely separate processor core.Results are genuinely collected back together once every real worker has finished.

![Pool of 4 genuine workers, each process genuinely runs its own real Python interpreter, true simultaneous computation no shared GIL at all](images/python-the-multiprocessing-module/1786107116204-132624046.png)

---

## 4. Architecture & System Design

### 4.1 True parallelism, genuinely across real processor cores

multiprocessing genuinely uses a machine's real, multiple processor cores directly, exactly the textile mill's separate branch offices, achieving genuine, true parallelism the previous topic's GIL-bound threading structurally cannot.

---

## 5. Examples

### 5.1 A simple example

The previous topic's CPU-heavy counting function, now genuinely run with multiprocessing.Process instead of threading, showing a genuine, real speedup.

### 5.2 A slightly bigger example

multiprocessing.Pool.map() genuinely used to process several genuinely heavy calculations in real parallel at once.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile mill's route-optimization script from the previous topic, genuinely CPU-heavy computation, is rewritten here with multiprocessing.Pool, achieving a genuine, real speedup across multiple real processor cores, exactly this topic's solution to that earlier, unresolved limitation.

---

## 6. Code Implementation

Here is the previous topic's CPU-heavy work, now genuinely run with multiprocessing, worked out fully in code.

```python
import multiprocessing
import time

def cpu_heavy_work(n):
    total = 0
    for i in range(n):
        total += i * i
    return total

if __name__ == "__main__":
    numbers = [10_000_000, 10_000_000, 10_000_000, 10_000_000]

    start_time = time.time()
    results_sequential = [cpu_heavy_work(n) for n in numbers]
    sequential_time = round(time.time() - start_time, 2)

    start_time = time.time()
    with multiprocessing.Pool(processes=4) as pool:
        results_parallel = pool.map(cpu_heavy_work, numbers)
    parallel_time = round(time.time() - start_time, 2)

    print(f"Sequential: {sequential_time}s")
    print(f"Multiprocessing: {parallel_time}s")
    print(f"Results match: {results_sequential == results_parallel}")
```

---

## 7. Libraries & Ecosystem

- multiprocessing, genuinely part of Python's own standard library, no separate installation needed at all.
- The previous topic's GIL, the exact real limitation multiprocessing genuinely exists to work around.
- Module 21's map(), Pool.map() genuinely applies that same real idea across multiple parallel processes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Achieves genuine, true parallelism for CPU-heavy work, exactly this topic's measured speedup.
- Each process genuinely has its own separate memory, avoiding the previous topic's shared-memory bugs entirely.
- Pool.map() genuinely offers a familiar, Module 21-style interface for distributing real work.

### 8.2 Limitations

- Genuinely more overhead than threading to start a new process, not worth it for a genuinely quick, small task.
- Data passed between processes genuinely must be picklable, a real serialization requirement threads never needed.

### 8.3 Alternatives to consider

For genuinely waiting-bound work, exactly the previous two topics' network or file examples, threading remains simpler and entirely sufficient, multiprocessing's extra real overhead is unnecessary there.

---

## 9. Best Practices

- Reach for multiprocessing genuinely for CPU-heavy work, exactly this topic's core lesson, not waiting-bound tasks.
- Always guard multiprocessing code with if __name__ == "__main__":, exactly Module 17's topic, required for it to work correctly.
- Use Pool.map() for genuinely distributing the same function across many real items at once, exactly this topic's example.

---

## 10. Real Company Usage

Data processing and scientific computing at genuinely real companies commonly use multiprocessing to genuinely parallelize CPU-heavy work across a real machine's multiple processor cores.

Image and video processing pipelines at genuinely real companies frequently rely on multiprocessing.Pool to distribute genuinely heavy, per-item computation across real, available cores.

---

## 11. Hands-on Project

Let us build a small program using multiprocessing to genuinely check whether several large numbers are prime, in real parallel.

```python
import multiprocessing
import time

def is_prime(n):
    if n < 2:
        return (n, False)
    for i in range(2, int(n ** 0.5) + 1):
        if n % i == 0:
            return (n, False)
    return (n, True)

if __name__ == "__main__":
    numbers = [15485863, 15485867, 15485917, 15485927, 15485933, 15485941]

    start_time = time.time()
    with multiprocessing.Pool(processes=4) as pool:
        results = pool.map(is_prime, numbers)
    elapsed = round(time.time() - start_time, 2)

    for number, prime in results:
        status = "prime" if prime else "not prime"
        print(f"{number}: {status}")
    print(f"Checked {len(numbers)} numbers in {elapsed}s using multiprocessing")
```

Run this program and see all six genuinely large prime checks complete in real parallel, exactly this topic's core idea, each running on its own separate real process, achieving true, simultaneous computation the GIL would otherwise have prevented.

---

## 12. Production Tips & Debugging

- A multiprocessing script genuinely failing silently on Windows almost always means the if __name__ == "__main__": guard was genuinely left off.
- A "cannot pickle" error genuinely means the data being passed between processes is not serializable, simplify it first.
- Reach for multiprocessing genuinely only once CPU-heavy work has actually been confirmed as the real bottleneck.

> **Common mistake**
>
> Genuinely using multiprocessing for a task that is actually waiting-bound rather than CPU-heavy, exactly the previous topic's network example, the real overhead of starting separate processes genuinely outweighs any benefit, threading remains the better real choice there.

---

## 13. Summary

multiprocessing genuinely gives each task its own separate real process and its own GIL, exactly the Coimbatore textile mill opening a genuinely separate branch office, achieving true, simultaneous computation for CPU-heavy work the previous topic's threading structurally could not.

- Process and Pool.map() genuinely distribute real work across multiple, separate processes.
- Each process genuinely has its own memory, data must be passed explicitly rather than shared directly.
- The next topic, async and await basics, covers a genuinely third, distinct approach to concurrency in Python.
