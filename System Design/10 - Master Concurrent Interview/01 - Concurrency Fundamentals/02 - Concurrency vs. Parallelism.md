# Concurrency vs. Parallelism

*Master Concurrent Interview › Concurrency Fundamentals*

Source: https://algorithmxlr8.io/concurrency/concurrency-vs-parallelism

*Imagine you are the engineer responsible for the export button in a video editing application. A user clicks export on a ten minute 4K video and expects two things at once. The export should finish quickly and the application should never freeze while it works. Making the export fast is a parallelism problem. Making the application stay responsive while that export runs is a concurrency problem. Most engineers can recite the textbook definitions of both words but very few can explain why a single feature like this export button actually depends on both ideas working together at the same time. By the end of this topic you will be able to point at any real system and say precisely which of these two properties is responsible for which piece of its behavior.*

![One chef juggling three dishes representing concurrency compared with two chefs each cooking their own dish at the same time representing parallelism](../images/concurrency-vs-parallelism/1788086685265-498498181.png)

---

## 1. What Is Concurrency

Concurrency is a property of how a program is structured. A concurrent program is written so that multiple tasks can each make progress without any one task needing to fully finish before another one starts.

Nothing here says anything about hardware. A program can be concurrent on a machine with only one single CPU core because concurrency is a statement about program structure and not about physical execution.

Every operating system you have ever used relies on this idea constantly. Dozens of applications appear to run together on your laptop right now even though most consumer laptops only have a handful of physical cores available to share between all of them.

> 💡 **Definition**
> 
> Concurrency is the property of a program being structured to handle multiple tasks whose execution can overlap in time regardless of whether they ever run at the exact same instant.

---

## 2. What Is Parallelism

Parallelism is a property of execution rather than structure. Parallel execution means two or more pieces of work are physically running at the exact same instant on separate hardware such as separate CPU cores.

A program can only actually be parallel if the hardware underneath it has more than one execution unit available. Parallelism is fundamentally a hardware capability being put to use.

This is precisely why parallelism is often chosen specifically to solve one narrow problem which is finishing a large amount of independent work faster by physically dividing it across more processing power.

> 💡 **Definition**
> 
> Parallelism means two or more computations are physically executing during the exact same instant on separate processing units such as separate CPU cores.

---

## 3. The Core Difference In One Sentence

Concurrency is about dealing with many things at once in how code is written. Parallelism is about doing many things at once in how code actually runs on hardware.

Keep this one sentence close by while reading the rest of this topic. Almost every confusing example in this entire subject resolves itself the moment you ask which of these two ideas is actually being described.

| Question | Concurrency | Parallelism |
|---|---|---|
| What does it describe | Program structure | Physical execution |
| Needs multiple cores | No | Yes |
| Can exist alone | Yes on a single core | Rarely without some concurrency above it |

---

## 4. A Single Core Machine Can Still Be Concurrent

A machine with exactly one CPU core can run a fully concurrent operating system managing hundreds of processes. The core rapidly switches between them so quickly that a human user perceives them as running together.

Not one single instruction from two different programs is ever executing during the same physical instant on that one core. The concurrency exists entirely in how the operating system structures and schedules the work rather than in the hardware doing two things simultaneously.

This was in fact the only kind of concurrency that existed for decades. Long before multi core processors became affordable operating systems were already juggling many programs on a single core through nothing more than fast scheduling.

---

## 5. Parallelism Requires Multiple Execution Units

True parallelism cannot exist without more than one place for instructions to actually execute. This could be multiple CPU cores inside one processor or multiple separate processors entirely or even multiple machines working together across a network.

A modern laptop with eight cores can genuinely have eight different pieces of work executing during the exact same instant which is a real capability that a single core machine physically cannot offer no matter how cleverly its scheduler is written.

This is also why parallelism scales with hardware in a way concurrency alone never can. Doubling the number of available cores can genuinely double how much real parallel work happens while doubling the cleverness of a scheduler on a single core cannot create any new physical execution capacity.

---

## 6. Concurrency Without Parallelism

This combination is extremely common and often surprises new engineers. A single core machine juggling many browser tabs is concurrent because it structures work as many overlapping tasks but it is never parallel because only one tab ever actually executes at any single instant.

![A scheduler assigning a UI thread and an export thread on possibly the same core so the progress bar keeps responding while encoding continues](../images/concurrency-vs-parallelism/1788086688048-10682960.png)

The diagram above shows exactly this situation. Whether or not the UI thread and the export thread ever land on separate cores the application still behaves concurrently because it was structured to let both tasks make progress without either one blocking the other.

This is also the exact combination virtual machines and cloud environments rely on constantly. Dozens of virtual servers can share one physical core through concurrent scheduling long before any real parallel hardware ever enters the picture.

---

## 7. Parallelism Without Concurrency

This combination is rarer but it does exist. Picture a single enormous calculation split into four independent chunks that are handed to four cores and none of those four chunks ever needs to coordinate with or wait on any of the others until all four are finished.

If none of those four pieces of work interact with each other while running there is genuinely no concurrency concern at all even though real parallel execution is happening. The four pieces simply do not need to be structured around overlapping or shared state because they never touch each other.

Some numerical computing workloads look exactly like this scenario. Multiplying every element of a huge array by two can be split across any number of cores with zero coordination needed between them because no core ever needs to read a value another core is writing.

Graphics rendering and large scale scientific simulations frequently fall into this same category where the workload is naturally divisible and every piece is fully independent of every other piece.

---

## 8. Both At The Same Time

The most common real situation in production software is both properties existing together. A web server is structured concurrently to handle thousands of overlapping requests and it is also frequently deployed across multiple cores or multiple machines so many of those requests are also being processed in true parallel.

![Multiple clients sending requests through a load balancer that distributes them across two cores each handling many requests concurrently at the same time](../images/concurrency-vs-parallelism/1788086689828-360046467.png)

This is exactly why interview questions on this topic can feel confusing. A single system can be concurrent in its structure and parallel in its execution at the exact same time and separating which property is responsible for which behavior takes real practice.

Notice that the load balancer in the diagram above is itself a concurrency decision while the presence of two separate cores underneath it is a parallelism decision. Untangling the two halves of a single design like this is a skill this entire course keeps building on.

---

## 9. Visualizing All Four Combinations

It helps to see all four possible combinations laid out together rather than only thinking about the two extremes.

Most engineers only ever consciously think about the top left and bottom right of this grid. The other two combinations are just as real and understanding them is exactly what separates a surface level answer from a genuinely strong one.

![Four combinations shown as concurrent and parallel together concurrent without parallel parallel without concurrent and neither property present at all](../images/concurrency-vs-parallelism/1788086686548-53657385.png)

- Concurrent and parallel together such as a multi core web server handling many simultaneous requests
- Concurrent without parallel such as a single core machine juggling many tasks through fast switching
- Parallel without concurrent such as four fully independent chunks of work that never interact
- Neither property such as the simplest possible single threaded program doing one task at a time

---

## 10. Why Interviewers Test This On Purpose

These two words get used interchangeably in casual conversation so often that many candidates have never been forced to separate them cleanly. An interviewer asking this question is checking whether a candidate actually understands the underlying mechanics or has only memorized surface level vocabulary.

A candidate who confidently uses both words as synonyms throughout an entire interview quietly signals that every later answer involving threads or locks should be double checked carefully.

The good news is that fixing this gap takes far less effort than most candidates expect. Internalizing the single sentence definition covered earlier in this topic is usually enough to answer every common follow up question correctly.

> **Interview Tip**
> 
> If an interviewer asks for the difference always mention that concurrency is about structure and parallelism is about execution before giving an example. Leading with the precise distinction signals real understanding immediately.

---

## 11. Real World Example Video Encoding

Video encoding is one of the clearest real examples of parallelism because a video is naturally divisible into independent chunks of frames that do not depend on each other to be processed.

![A 4K video file split by a splitter into four independent frame chunks each processed on its own core before being combined into the encoded output](../images/concurrency-vs-parallelism/1788086687264-146092098.png)

**java**

```java
ExecutorService pool = Executors.newFixedThreadPool(4);
for (FrameChunk chunk : videoFrameChunks) {
    pool.submit(() -> encode(chunk));
}
```

*Encoding four independent frame chunks in true parallel across four real cores*

Each submitted chunk runs completely independently of the others which is exactly why this workload parallelizes so cleanly. There is no shared mutable state between chunks for the four cores to fight over.

Doubling the available cores on this exact workload comes very close to doubling the encoding speed because the work was already naturally independent. Workloads that parallelize this cleanly are sometimes called embarrassingly parallel for exactly this reason.

---

## 12. Real World Example A Responsive Export Button

The export button from the opening of this topic needs concurrency regardless of how many cores are available. The application must remain structured so the UI thread can keep responding to clicks and screen redraws while the export thread does its own separate work.

**java**

```java
ExecutorService single = Executors.newSingleThreadExecutor();
single.submit(() -> updateProgressBar());
single.submit(() -> checkForCancelRequest());
```

*Two tasks interleaving concurrently on a single thread with zero parallelism involved*

Even on a machine with only one available core this concurrent structure keeps the interface from freezing during a long export. This is the exact reason concurrency remains valuable even when parallelism is not possible.

Notice that this example needs zero extra cores to deliver real user value. The entire benefit comes purely from structuring the work concurrently rather than from any physical parallel execution at all.

---

## 13. A Simple Test You Can Run Yourself

You do not need special tools to see the difference between concurrency and parallelism play out on your own machine. Timing the same workload with one thread and then again with many threads on a multi core machine tells the real story.

**java**

```java
long start = System.nanoTime();
runSingleThreaded(data);
System.out.println(System.nanoTime() - start);

start = System.nanoTime();
runAcrossFourThreads(data);
System.out.println(System.nanoTime() - start);
```

*A quick side by side timing comparison anyone can run locally*

If the four thread version finishes close to four times faster on a four core machine real parallelism is happening. If it barely improves or gets slower the workload was either too small to benefit or was not actually independent enough to split cleanly.

Running this exact comparison on your own machine before and after reading this topic is one of the fastest ways to turn an abstract definition into something you have genuinely felt rather than only read about.

---

## 14. A Preview Of Amdahl's Law

Adding more cores never makes a program infinitely faster. Every real program contains some serial portion that cannot be split across cores no matter how much hardware is thrown at it.

![A serial portion of a program that cannot speed up next to a parallel portion that does speed up as more cores are added](../images/concurrency-vs-parallelism/1788086688783-948991875.png)

A later topic in this course covers this idea formally under the name Amdahl's Law. For now the important intuition is simply that parallelism has real limits set by whatever part of a program must run in strict sequence.

Even a program that is ninety percent parallelizable will never run faster than about ten times its original speed no matter how many extra cores get thrown at that remaining serial ten percent.

---

## 15. Measuring Whether Work Is Actually Parallel

It is surprisingly easy to write code that looks parallel while never actually running in parallel. A thread pool created with far more threads than available cores will still interleave work through scheduling rather than run every single thread at once.

**java**

```java
int cores = Runtime.getRuntime().availableProcessors();
ExecutorService pool = Executors.newFixedThreadPool(cores);
```

*Sizing a thread pool to the real number of available cores instead of guessing a number*

Sizing a pool to the actual number of available cores is a simple habit that keeps a design honest about how much real parallelism the underlying hardware can offer. Creating one hundred threads on a four core machine does not create one hundred parallel workers.

---

## 16. The Real Cost Of Coordination

Neither concurrency nor parallelism is free. Concurrency introduces coordination costs such as context switches even when no parallelism is involved at all. Parallelism introduces its own costs such as splitting work into chunks and later combining their results.

A task that is small enough to finish in a few microseconds can easily lose more time to the overhead of splitting and coordinating than it would have spent just running on a single core to begin with.

This tradeoff is exactly why experienced engineers always ask how large a unit of work actually is before deciding whether splitting it across threads or cores is even worth attempting in the first place.

> **Practical Advice**
> 
> Always measure before assuming that adding threads or splitting work across cores will make a real program faster. Coordination overhead can quietly erase every gain a design expected to see.

---

## 17. Common Mistakes Engineers Make

A surprising number of production bugs and performance regressions trace back to confusing these two ideas at design time.

- Assuming adding more threads always makes a program faster even when there are not enough cores to actually run them in parallel
- Assuming a program is safe from race conditions simply because it is running on a single core machine
- Writing code that is technically parallel but never actually needed to be because the work had no real independence between chunks
- Forgetting that concurrency introduces coordination costs even when no parallelism is involved at all

Every single one of these mistakes traces back to the exact same root cause covered at the very start of this topic. Structure and execution are two separate ideas and treating them as one leads directly to designs that either underperform or misbehave.

---

## 18. How Different Languages Lean On These Ideas

Every language covered later in this course leans on concurrency and parallelism differently. Java and C++ traditionally expose real operating system threads that can achieve genuine parallelism on multi core hardware.

Python's global interpreter lock famously prevents true parallel execution of Python bytecode across threads in the standard implementation even though Python threads are still fully concurrent. Go leans heavily on lightweight goroutines that the runtime itself schedules across available cores automatically.

C# follows a model close to Java with real operating system threads while also offering a task based abstraction that hides most of the scheduling details from application code. None of these languages change the underlying definitions covered in this topic. They only change which tools are handed to a developer to work with them.

> **Coming Later**
> 
> The exact reasons behind Python's global interpreter lock and how it still allows real parallelism for certain workloads gets its own dedicated explanation in the Python section of this course.

---

## 19. How To Explain This Cleanly In An Interview

A strong answer starts with the one sentence definition of each term then immediately grounds it with a concrete example instead of only reciting theory.

1. State that concurrency is about structure and parallelism is about execution
2. Give one example of concurrency without parallelism such as a single core machine
3. Give one example of parallelism without concurrency such as independent chunks with no shared state
4. Mention that most real production systems use both properties together

---

## 20. Common Misconceptions

A handful of specific wrong beliefs about this topic show up again and again across engineers at every experience level.

- More threads does not automatically mean more parallelism if there are not enough cores available
- A concurrent program is not automatically thread safe just because it is well structured
- Parallelism is not always faster once coordination overhead between cores is taken into account
- Concurrency existed as a computer science idea long before multi core processors became common

---

## 21. Quick Practice Questions

Try answering each of these before continuing to the next topic in this course.

1. Can a program be parallel without being concurrent
2. Can a single core machine ever be truly parallel
3. Why does adding more threads sometimes make a program slower rather than faster
4. What single sentence separates concurrency from parallelism

> 💡 **Self Check**
> 
> If you can answer all four of these questions confidently in your own words you have genuinely internalized this topic rather than just memorized its definitions.

---

## 22. Where Each Combination Shows Up In Real Systems

Seeing real named systems next to each combination makes the whole idea far less abstract than definitions alone.

| Combination | Real Example |
|---|---|
| Concurrent and parallel | A multi core web server handling thousands of simultaneous client requests |
| Concurrent without parallel | A single core embedded device juggling sensors through fast task switching |
| Parallel without concurrent | Independent matrix multiplication chunks with no shared state between cores |
| Neither property | A simple single threaded command line script that runs one step after another |

---

## 23. Key Terminology Recap

A short recap of every core term covered across this topic before moving on to the next one in this course.

- Concurrency describes program structure that allows overlapping progress on multiple tasks
- Parallelism describes physical execution happening during the exact same instant on separate hardware
- A single core machine can be concurrent but never truly parallel
- Independent work with no shared state can be parallel without needing any concurrency at all

---

## 24. Key Takeaway

1. Concurrency is a property of how code is structured and does not require multiple cores
2. Parallelism is a property of physical execution and requires multiple execution units
3. The four combinations of these two properties all show up in real production systems
4. Confusing these two ideas is one of the most common sources of both interview mistakes and real bugs
