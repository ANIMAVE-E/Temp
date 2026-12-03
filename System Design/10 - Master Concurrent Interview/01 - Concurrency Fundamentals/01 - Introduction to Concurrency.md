# Introduction to Concurrency

*Master Concurrent Interview › Concurrency Fundamentals*

Source: https://algorithmxlr8.io/concurrency/introduction-to-concurrency

*Imagine you are building the backend for a food delivery app. Two riders open the app at the exact same second and both accept the exact same order. Your server has to decide who actually gets it. If your code was written without concurrency in mind both riders can end up seeing a success message on their screen while the restaurant only ever cooks one meal. This kind of situation is not rare at all. It happens every single day inside real systems that millions of people use. This one small moment is the entire reason concurrency exists as a topic worth studying seriously and it is exactly the kind of question that shows up in interviews at every level of experience.*

![Two riders both accepting the same order at once, both reaching the server, which forwards only one to the restaurant kitchen](../images/introduction-to-concurrency/1788070180866-726683930.png)

---

## 1. What Is Concurrency

Concurrency is the ability of a program to deal with more than one task during the same period of time. It does not always mean two things are happening at the exact same instant. It means your program is structured so that multiple tasks can make progress without each one having to wait for the last one to fully finish before it can even begin.

A single cashier at a small shop can still serve many customers by switching attention between them. Take an order from one person. Start preparing it. Turn to greet the next person while the first order is being packed. The cashier is never doing two physical actions at the exact same moment but multiple customers are being served during overlapping time. That is concurrency in its simplest possible form.

Software behaves the exact same way. A web server handling thousands of visitors does not open a brand new dedicated employee for every single visitor forever. It juggles many requests by making progress on each one a little at a time. Understanding this juggling is the entire foundation this course is built on.

> 💡 **Definition**
> 
> Concurrency means structuring a system so it can make progress on multiple tasks during overlapping time periods rather than finishing one task completely before starting the next.

---

## 2. Concurrency Versus Parallelism

People treat these two words as if they mean the same thing. They do not. Concurrency describes how a program is structured. Parallelism describes how that structure is actually executed on real hardware.

A single core processor can absolutely be concurrent by rapidly switching between tasks even though only one single instruction from any program can ever execute at any single instant. A multi core processor can be parallel because two completely separate cores can execute two separate instructions during the exact same instant.

![Sequential execution finishing one task fully before the next begins compared with concurrent execution where a scheduler interleaves multiple tasks](../images/introduction-to-concurrency/1788070181995-25141522.png)

The diagram above shows the difference plainly. Sequential execution finishes Task A completely before Task B is even allowed to start. Concurrent execution introduces a scheduler that gives every task a fair turn even when only a single core is available.

![Single core concurrency sharing one core between two threads through a scheduler compared with multi core parallelism where each thread gets its own dedicated core](../images/introduction-to-concurrency/1788070183111-243706525.png)

On the left side of this second diagram a single core is shared between two threads through a scheduler and only one of them is ever truly running at any single moment. On the right side two separate cores let two threads run at the exact same instant with no scheduler needed to share anything between them.

| Term | What It Actually Means |
|---|---|
| Concurrency | Structuring work so multiple tasks can be in progress during the same overall period of time |
| Parallelism | Physically running multiple tasks at the same literal instant on separate processor cores |

> 💡 **Analogy**
> 
> Concurrency is like one person juggling many small chores across a single busy day. Parallelism is like many different people each handling one chore at the exact same time.

---

## 3. Why Start Here

Every other topic in this course sits directly on top of the ideas introduced here. Threads locks semaphores deadlocks and even lock free programming all exist purely because concurrency creates problems that a program running one thing at a time never has to worry about.

If you skip this foundation and jump straight into memorizing how to declare a lock in your favorite language you will only ever be copying syntax without understanding why that syntax needed to be invented in the first place.

> **Before You Continue**
> 
> Every advanced tool covered later in this course was built to solve one of the problems introduced right here in this single topic. Understanding this topic properly will make every later topic dramatically easier.

---

## 4. A Single Threaded Program

Picture the simplest possible program you can imagine. It reads a file. It transforms the data inside that file. It writes a final result back out. Every step patiently waits for the one before it to finish completely.

This kind of program is very easy to reason about because there is only one single possible order in which events can happen. Nothing else is ever touching your data while you work on it. There is no question of who runs first because there is genuinely only ever one thing running at all.

**java**

```java
void processOrder() {
    readFile();
    transformData();
    writeResult();
}
```

*A perfectly safe single threaded function*

Nothing about this function needs any special protection from anything else because absolutely nothing else exists while it is running.

> **Worth Remembering**
> 
> The moment you start reasoning about more than one caller of a function at the same time is exactly the moment concurrency stops being optional to think about.

---

## 5. Adding A Second Task

Now imagine two customers hitting the exact same endpoint of your service at almost the exact same moment. Two separate calls to processOrder can now be running while overlapping in time. Suddenly every assumption from the last section quietly breaks down.

Both calls might try to read the same file. Both might try to write a result at nearly the same time. The order in which their individual steps interleave with each other is no longer something you can guarantee and that unpredictability is where almost every concurrency bug you will ever meet is actually born.

![Two threads both writing to the exact same shared counter at the same time causing a race condition](../images/introduction-to-concurrency/1788070185892-812170694.png)

> 💡 **A Simple Example**
> 
> Two threads both read a shared counter as forty. Both add one inside their own head. Both write forty one back to the counter. The final value should have been forty two but one of the two updates was silently lost forever.

Notice that nothing about either individual thread was broken on its own. The bug only exists because of how their two separate timelines happened to overlap with each other.

---

## 6. Processes And Threads

A process is a running instance of a program with its own completely private memory that nothing outside of it can normally touch. A thread is a smaller unit of execution that lives inside a process and shares that same process memory with every other thread that lives in the same process.

This sharing is exactly why threads are both extremely powerful and genuinely dangerous at the same time. Sharing memory lets threads cooperate on the same data without needing expensive copying between them. It also means one careless thread can quietly corrupt data that another thread is currently depending on.

![One process containing three separate threads all reading from and writing to the same shared memory region](../images/introduction-to-concurrency/1788070184193-641599370.png)

- A process owns its own private memory space and does not share it with other processes by default
- A thread lives inside a process and shares memory with every other thread in that exact same process
- Creating a new thread is far cheaper for the operating system than creating a whole new process
- Sharing memory between threads is the direct root cause behind most concurrency bugs you will ever debug

A later topic in this course walks through the exact lifecycle and states a thread moves through from creation to termination. For now the one idea worth holding onto is simply that threads share memory while processes usually do not.

---

## 7. How The OS Runs Threads

Your computer very likely has far fewer physical CPU cores than the total number of threads currently running across every application you have open right now. The operating system solves this mismatch using a scheduler that decides exactly which thread gets to run on which core at any given moment.

When a thread is not currently running it simply waits inside a ready queue for its next turn. The scheduler repeatedly picks a thread from that queue gives it a small slice of time on a real core and eventually pauses it again so another waiting thread can also get a turn.

![A ready queue feeding a scheduler that assigns threads onto a CPU core and performs a context switch when a thread's turn ends](../images/introduction-to-concurrency/1788070185062-970287488.png)

The act of pausing one thread and resuming a different one is called a context switch and it involves the operating system carefully saving the exact state of the paused thread so that thread can later resume from precisely where it left off as if nothing had ever interrupted it.

---

## 8. Context Switching Explained

A context switch is never free. The operating system has to save every register value the exact program counter position and every other piece of state for the thread being paused. It then has to load all of that same kind of information back in for the thread being resumed.

Doing this switching extremely quickly is exactly what creates the illusion that many things are happening at the same time even on a machine that only has a small handful of physical cores.

> **Performance Note**
> 
> Switching between far too many threads far too often can actually slow an entire system down rather than speed it up. This exact tradeoff becomes very relevant later when this course covers thread pools in detail.

---

## 9. Shared Mutable State

Every single concurrency bug you will ever debug in your career traces back to one single idea. Multiple threads accessing the same piece of shared data without any real coordination between them.

If two threads only ever read data and never change any of it there is no problem here at all. The moment even one single thread is able to modify data that another thread might also be touching you have entered territory that needs very careful and deliberate handling.

> 💡 **Definition**
> 
> Shared mutable state is any piece of data that more than one thread can read while at least one of those threads is also able to change it without any coordination.

This one sentence is arguably the single most important idea in this entire course. Every synchronization tool covered later exists purely to manage shared mutable state safely.

It is worth pausing on this idea for a moment longer because it will keep resurfacing under different names throughout this entire course. A lock a semaphore and a condition variable are all simply different tools built to manage this exact same underlying problem.

---

## 10. The Problem In Code

Below is a minimal working example of the exact bug already introduced earlier in this topic. Two separate threads both call increment on the exact same object at roughly the same moment.

**java**

```java
class Counter {
    private int value = 0;

    void increment() {
        value = value + 1;
    }
}
```

*A counter that looks safe but is not*

This code looks completely correct to a single person reading it while imagining only a single thread. It becomes unsafe the moment two threads call increment concurrently because the line value = value + 1 is not actually one single atomic step. It is a read followed by a calculation followed by a write and another thread is free to slip in between any one of those three separate actions.

1. Thread A reads the current value as forty
2. Thread B also reads the current value as forty before Thread A has written anything back yet
3. Thread A computes forty one and writes it back into value
4. Thread B computes forty one using its own earlier read and writes that same number back too
5. The final value ends up as forty one instead of the correct answer of forty two

Notice that neither thread did anything wrong on its own. Each one performed a perfectly correct read a perfectly correct calculation and a perfectly correct write. The bug only exists because of the unlucky timing between two otherwise correct threads.

---

## 11. Concurrency Models

There is more than one way to structure concurrent work and different languages tend to lean toward different models. Later sections of this course cover each of these in real depth but a short preview is worth seeing here.

| Model | Core Idea |
|---|---|
| Shared Memory Threading | Multiple threads directly read and write the exact same memory and rely on locks to stay safe |
| Message Passing | Independent workers communicate only by sending messages and never by sharing memory directly |
| Event Loop | A single thread handles many tasks by never blocking and reacting to events as they arrive one by one |
| Actor Model | Independent actors each own their own private state and only ever interact through messages |

Java and C++ have traditionally leaned heavily on shared memory threading. Go leans heavily on message passing through channels instead. JavaScript on the other hand relies almost entirely on a single event loop for its own concurrency model.

---

## 12. Concurrency In Everyday Software

A web browser downloading several images while still letting you freely scroll the page is concurrency in action. A messaging app receiving a brand new message while you are still typing your own reply is concurrency in action. A payment gateway processing thousands of separate transactions from different users during the exact same second is concurrency operating at a genuinely massive scale.

None of these everyday systems would work at all if every single task had to fully finish before the very next one was even allowed to begin.

Even the very device you are reading this on right now is running dozens of background processes while also rendering this page smoothly on your screen. Concurrency is not a rare specialized technique reserved for large companies. It is the quiet default behavior of almost every piece of modern software.

---

## 13. Ready Queue And Waiting Queue

Threads inside an operating system are not always simply running or simply waiting for a turn. A thread that is waiting for something specific such as a file to finish loading moves into a separate waiting queue instead of the regular ready queue.

Only once that specific event actually completes does the thread move back into the ready queue to compete for CPU time again. This distinction matters a great deal later in this course when synchronization primitives like condition variables are covered in full detail.

- Running means a thread currently has a core and is actively executing instructions
- Ready means a thread is fully able to run and is simply waiting for the scheduler to pick it
- Waiting means a thread cannot make any progress yet because it depends on something that has not happened

A thread can move between all three of these states many thousands of times over its own short lifetime and none of that constant movement is ever visible to the developer who wrote the original code.

---

## 14. Correct Code Can Still Fail

One of the hardest lessons for new engineers to accept is that a concurrency bug does not need broken logic to exist. Every single line of code involved can be entirely correct in isolation and the bug can still appear purely because of timing.

This is exactly why concurrency bugs are famous for being so hard to reproduce. A race condition might only appear once in every ten thousand runs of a program because it depends on two threads happening to interleave in one specific unlucky order.

> **Why This Matters**
> 
> A bug that only appears occasionally is far more dangerous in production than a bug that always crashes immediately because it can hide undetected for a very long time before anyone notices.

---

## 15. Common Concurrency Bugs

This course dedicates entire later topics to each of the following problems but it helps enormously to already know their names before you meet them properly.

- Race condition when the final result depends entirely on unlucky timing between threads
- Deadlock when two or more threads end up waiting forever for each other to release something
- Starvation when one particular thread never gets a fair turn to actually run
- Livelock when threads keep actively responding to each other but never truly make any real progress

> **Do Not Panic**
> 
> These names might sound intimidating right now. Each one gets its own dedicated topic later in this course complete with clear runnable examples.

---

## 16. Common Misconceptions

A surprising number of experienced developers still carry a few wrong assumptions with them into interviews. Clearing these up early will save you a great deal of confusion later in this course.

- Adding more threads does not automatically make your code run faster
- Concurrency is not the same thing as parallelism even though the two words get used interchangeably
- A machine with only a single core can still suffer from real concurrency bugs
- Sprinkling a lock everywhere in your code is not the same thing as writing correct concurrent code

---

## 17. Why Interviewers Ask This

Interviewers ask about concurrency because it quietly separates candidates who have only memorized syntax from candidates who genuinely understand what their code is actually doing underneath the surface.

A candidate who can clearly explain why value = value + 1 is unsafe across two threads has demonstrated real understanding in a way that simply reciting the textbook definition of a mutex never could.

This gap in understanding is also exactly why so many candidates freeze up the moment an interviewer asks a small follow up question that goes even one layer deeper than the definition they had memorized.

---

## 18. Key Terminology

Certain words show up again and again once you start reading about concurrency and it helps to meet them briefly here rather than being confused the first time each one appears later.

None of these terms are complicated once you already understand the shared mutable state problem introduced earlier in this topic. Each one is simply a short way of describing a property that code either has or does not have.

- Thread safe means code behaves correctly even when multiple threads call it at the same time
- Atomic means an operation appears to happen as a single indivisible step with nothing able to interleave inside it
- Blocking means a thread must pause and wait until some condition becomes true before it can continue
- Non blocking means a thread never has to pause and instead keeps making progress on something else

> 💡 **Quick Check**
> 
> If you can explain why the increment example earlier in this topic is not atomic you already understand the single most important term on this list.

---

## 19. About The Code Examples

Most code examples across this course are written in Java simply because its threading syntax is widely recognized even by developers coming from other languages. The actual concepts being taught never depend on any one specific language.

Later sections dedicated entirely to Python C++ C# and Go translate every one of these same ideas into that language's own specific syntax and tools. The underlying problem being solved never changes only the exact keywords used to solve it are ever different.

---

## 20. How This Course Is Structured

This topic gave you the why behind everything. The rest of this course builds the how one careful layer at a time starting from language specific tools all the way up to full interview level design problems.

Try to resist the urge to skip straight to whichever language you personally use at work. The synchronization primitives and challenges sections apply to every single language equally and skipping them tends to create exactly the kind of shaky foundation this opening topic is trying to prevent.

![The full course roadmap moving from fundamentals through language specific tools synchronization primitives challenges locking strategies lock free programming patterns and finally interview and design problems](../images/introduction-to-concurrency/1788070186710-889789561.png)

1. Language specific concurrency tools across Java Python C++ C# and Go
2. Synchronization primitives such as mutexes semaphores and condition variables
3. The exact concurrency bugs introduced above explained in complete depth
4. Locking strategies that balance safety against real performance
5. Lock free programming for demanding advanced use cases
6. Concurrency patterns that show up repeatedly in real production systems
7. Classic interview problems built directly on top of everything covered above

---

## 21. Warning Signs Of A Bug

You will not always have the luxury of a perfectly clear crash pointing you straight at a concurrency bug. Most of them show up as strange behavior that only appears sometimes and never leaves a clean trail behind.

| Symptom | Likely Concurrency Cause |
|---|---|
| A counter or total is occasionally wrong | A race condition on shared mutable state |
| The program freezes and never recovers | A deadlock between two or more threads |
| One request is always slow while others are fast | Starvation caused by an unfair scheduler or lock |
| A bug disappears when you add print statements | Timing sensitive race condition being masked by the delay |

> **Practical Advice**
> 
> If a bug seems to vanish or change shape every time you try to reproduce it that is one of the strongest signals you are dealing with a concurrency issue rather than a plain logic error.

---

## 22. Setting Expectations

Concurrency has a reputation for being one of the harder areas of software engineering and that reputation is not entirely undeserved. The ideas themselves are simple but reasoning about many moving pieces at once takes real practice to get comfortable with.

Every topic ahead builds carefully on the exact foundation laid down here. Take your time with this one topic before moving forward because everything else genuinely does get easier once shared mutable state stops feeling like a strange or scary idea.

---

## 23. Key Takeaway

1. Concurrency means structuring work so multiple tasks can progress during overlapping time
2. Parallelism means physically running tasks at the same literal instant on separate cores
3. Threads share memory inside a single process and that sharing is the source of most bugs
4. Shared mutable state without coordination is the single root cause behind almost every concurrency bug
5. Every tool covered later in this course exists purely to manage shared mutable state safely
