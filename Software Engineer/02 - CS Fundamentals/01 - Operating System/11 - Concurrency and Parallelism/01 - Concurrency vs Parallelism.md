# Concurrency vs Parallelism

*Operating System › Concurrency and Parallelism*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/concurrency-vs-parallelism

*This final module of the OS course closes with the concurrency versus parallelism distinction, two terms used so interchangeably in casual conversation that most people never realize they actually describe two genuinely different things. Getting this distinction precisely right retroactively clarifies a lot of material already covered earlier in this course, particularly CPU scheduling and threads.*

The short, precise version: concurrency is about managing multiple tasks that are all making progress over the same period of time, which is possible even on a single CPU core. Parallelism is about multiple tasks genuinely executing at the exact same physical instant, which strictly requires multiple CPU cores.

![concurrency-vs-parallelism](../images/concurrency-vs-parallelism/1785409610370-914786740.png)

---

## 1. Concurrency: Managing Multiple Tasks Over Time

Concurrency describes a system structured to handle multiple tasks that are all in progress over some period of time, without necessarily executing any of them at the exact same physical instant. A single CPU core, rapidly switching between several tasks, giving each a small time slice in turn, is genuinely concurrent, even though, at any single precise instant, only one of those tasks is actually executing.

This is exactly the CPU scheduling and context switching material covered earlier in this course. Round robin scheduling, giving each ready process a small time slice before switching to the next, is a real, concrete mechanism for achieving concurrency on hardware that may have only a single core available at all.

![Concurrency: Managing Multiple Tasks Over Time](../images/concurrency-vs-parallelism/1785409610370-689903113.png)

---

## 2. Parallelism: Multiple Tasks at the Same Instant

Parallelism is a strictly stronger, more specific claim: multiple tasks are genuinely executing at the exact same physical instant, not just making progress over the same broad period of time. This is not achievable through clever scheduling tricks on a single core, it requires genuinely separate hardware execution units, multiple CPU cores, each actually running a different instruction stream simultaneously.

![Parallelism: Multiple Tasks at the Same Instant](../images/concurrency-vs-parallelism/1785409610370-810569833.png)

> **In one sentence**
> 
> Concurrency is about structure, managing multiple tasks that are all in progress over time. Parallelism is about genuinely simultaneous execution, which strictly requires multiple physical cores.

---

## 3. Concurrent Without Being Parallel

A single core system running multiple threads is a clean, concrete example of concurrency existing entirely without parallelism. Multiple threads are genuinely making progress over the same stretch of time, interleaved by the scheduler, but at every precise instant, only one instruction stream is ever truly executing on that single core, no two threads are ever genuinely running at the exact same moment.

![Concurrent Without Being Parallel](../images/concurrency-vs-parallelism/1785409610370-691075779.png)

---

## 4. Parallelism Always Implies Concurrency

The relationship runs in only one direction, and this is worth stating precisely. Any system exhibiting true parallelism necessarily also exhibits concurrency, if multiple tasks are genuinely executing at the same instant, they are certainly also making progress over the same broad period of time, satisfying concurrency definition automatically. The reverse does not hold, plenty of genuinely concurrent systems, like the single core example above, are never actually parallel at all.

![Parallelism Always Implies Concurrency](../images/concurrency-vs-parallelism/1785419199368-863363780.png)

| Relationship | Holds |
|---|---|
| Parallel implies concurrent | Always |
| Concurrent implies parallel | No, a single core system can be concurrent without ever being parallel |

---

## 5. A Concrete Analogy

A kitchen analogy makes this distinction stick. Concurrency is one chef juggling several dishes at once, chopping vegetables for dish A, then stirring a pot for dish B, then checking the oven for dish C, working on each a little at a time, with all three dishes genuinely progressing over the course of the evening, but the chef only ever doing one specific action at any single instant.

Parallelism is instead several chefs, each fully dedicated to their own dish, all genuinely cooking at the exact same moment, no juggling or switching required at all, since each chef has their own independent hands and their own independent stove.

![A Concrete Analogy](../images/concurrency-vs-parallelism/1785419199370-278404585.png)

---

## 6. Why the Distinction Matters: Different Goals

These two ideas are not just different mechanically, they exist to solve genuinely different problems, and conflating them leads to real design mistakes. Concurrency exists primarily to structure a program so it handles many tasks well, staying responsive rather than blocking entirely while waiting on one slow operation, like disk or network I/O, tying directly back to why interrupt driven I/O, covered in the I/O systems module, matters so much.

Parallelism exists specifically to use extra available hardware to finish work genuinely faster, real speedup from splitting a large computation across multiple cores that each do a real share of the actual work simultaneously. A program can be made highly concurrent without gaining any speedup at all if it only ever runs on a single core, and conversely a genuinely parallel program specifically targets using more cores to reduce total wall clock time.

![Why the Distinction Matters: Different Goals](../images/concurrency-vs-parallelism/1785419199370-20920232.png)

| Property | Concurrency | Parallelism |
|---|---|---|
| Primary goal | Responsiveness, handling many tasks well | Speedup, finishing work faster using more hardware |
| Minimum hardware required | A single CPU core is sufficient | Genuinely multiple CPU cores |
| Achieved through | Scheduling and context switching | Genuinely simultaneous execution on separate cores |

---

## 7. Tying This Back to Earlier Modules

This distinction retroactively sharpens two modules already covered in full. The CPU scheduling module time slicing mechanisms, round robin especially, are specifically what makes concurrency achievable even on a single core, no parallelism required at all for a system to feel responsive and juggle many processes well.

The threads in Linux module multithreading becomes genuinely parallel, not merely concurrent, specifically when the underlying system has multiple cores AND the operating system scheduler actually places different threads on different cores to run at the same instant, which is precisely the topic the next chapter in this module examines directly by contrasting multithreading against multiprocessing.

![Tying This Back to Earlier Modules](../images/concurrency-vs-parallelism/1785419199370-827628204.png)

---

## 8. Common Mistakes and Interview Angle

- Using concurrency and parallelism as interchangeable synonyms, when concurrency is achievable on a single core through scheduling alone, while parallelism strictly requires genuinely multiple cores.
- Assuming a multithreaded program is automatically parallel, when it is only genuinely parallel if it is actually running on multiple cores at the same instant, not merely structured to handle multiple threads concurrently.
- Forgetting the relationship only runs one direction, parallelism always implies concurrency, but concurrency absolutely does not imply parallelism.

> **Interview angle**
> 
> Be ready to state the precise distinction cleanly, concurrency is about managing multiple tasks over time, parallelism is about genuinely simultaneous execution, and to give a concrete example, like a single core system running multiple threads, of something concurrent but not parallel.

With this foundational distinction established, the next chapter examines multithreading versus multiprocessing specifically, the two concrete implementation choices for actually achieving concurrency, and potentially parallelism, in a real program.

