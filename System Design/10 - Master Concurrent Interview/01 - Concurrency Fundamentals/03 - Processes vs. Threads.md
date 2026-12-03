# Processes vs. Threads

*Master Concurrent Interview › Concurrency Fundamentals*

Source: https://algorithmxlr8.io/concurrency/processes-vs-threads

*Imagine you are building a web browser from scratch. You have two choices for how a single tab plays a video while another tab runs a heavy web application written in JavaScript. You could run every tab inside one shared process or you could give each tab its own separate process. Real browsers learned this lesson the hard way. Give every tab its own process and one tab crashing never takes down the other nine tabs a user has open. Inside each tab though you still want several threads working together sharing the same memory so the page can render pixels handle network responses and run JavaScript without three separate processes needing to copy data back and forth constantly. This single design decision is exactly why understanding processes and threads matters far beyond trivia. It shapes how every serious piece of software you will ever build actually survives failure and shares work.*

![Three browser tabs each running as a separate process where the third tab crashing does not affect the other two](../images/processes-vs-threads/1788101154273-133097199.png)

---

## 1. What Is A Process

A process is an independent running instance of a program. Every process the operating system creates gets its own private memory space that no other process can read or write directly.

A process also owns its own set of operating system resources such as open file handles network sockets and security permissions. When you open a text editor and a browser at the same time your operating system is running each of them as a completely separate process.

This independence is not an accident. It is the exact mechanism that stops one misbehaving program from corrupting the memory of an entirely different program running right next to it.

> 💡 **Definition**
> 
> A process is an independently executing program with its own private memory space and its own set of operating system resources that other processes cannot directly access.

---

## 2. What Is A Thread

A thread is a unit of execution that lives inside a process. Every process starts with at least one thread and can create additional threads that all run inside that same process.

All threads inside one process share the same memory space including the same heap and the same global variables. Each thread does keep one thing private to itself which is its own stack used for local variables and function call tracking.

This shared memory is exactly what makes threads useful. Two threads inside the same browser tab can hand data back and forth instantly through shared memory instead of needing to serialize and send that data across a boundary the way two separate processes would.

> 💡 **Definition**
> 
> A thread is a lightweight unit of execution inside a process that shares the process heap and global memory with every other thread in that same process while keeping its own private stack.

---

## 3. The Core Difference In One Sentence

A process is an isolated container with its own memory. A thread is a worker inside that container sharing memory with every other worker in the same container.

| Question | Process | Thread |
|---|---|---|
| Owns its own memory space | Yes | No shares with sibling threads |
| Crash affects siblings | No isolated | Yes can crash the whole process |
| Creation cost | Higher | Lower |
| Communication method | Inter process communication | Direct shared memory |

---

## 4. Memory Layout Of A Process

A single process is typically laid out into a few distinct regions. The code segment holds the compiled instructions being executed. The heap holds dynamically allocated memory that lives until it is explicitly freed or garbage collected.

![One process containing a shared code segment and shared heap along with two threads each keeping its own private stack](../images/processes-vs-threads/1788101152391-788476413.png)

Every thread inside that process gets its own stack for storing local variables and tracking function calls but the code segment and the heap shown above are shared by every thread inside that same process without exception.

This is why a bug in one thread that corrupts heap memory can quietly break a completely different thread that never touched the broken code path directly. Shared memory is powerful and it is also exactly where most concurrency bugs come from.

---

## 5. How Threads Share The Same Memory

Because every thread in a process reads and writes the same heap and the same global variables passing data between threads can be as simple as one thread writing to a variable and another thread reading it moments later.

This convenience comes at a real cost. Two threads writing to the same variable at the same time without any coordination is precisely what a race condition is and the next topic in this course covers exactly that problem in depth.

Processes never have this particular problem by default because two separate processes simply cannot see each others memory at all unless they explicitly set up a shared memory region through the operating system.

---

## 6. Process Isolation And Why It Exists

Operating systems enforce process isolation using hardware level memory protection. Every process is given its own virtual address space and any attempt to read or write memory outside that space is blocked by the processor itself.

![Two separate processes each with their own private memory space and no direct access into the other process memory](../images/processes-vs-threads/1788101153507-814669871.png)

This isolation is a deliberate security and stability boundary. Without it a single buggy or malicious program could read passwords out of another running program or overwrite its memory directly.

This is also exactly why a crashed process rarely takes the rest of your operating system down with it. The crash is contained inside the boundary the operating system built around that one process from the moment it started.

---

## 7. Cost Of Creating A Process

Creating a new process is comparatively expensive. The operating system must set up a brand new virtual address space copy or map memory tables and allocate a full set of operating system resources such as file descriptor tables.

![Creating a process requiring a copied memory map and file tables compared with creating a thread requiring only one new stack allocation](../images/processes-vs-threads/1788101156422-645965749.png)

On most operating systems this cost is measured in a noticeably larger number of microseconds compared with creating a thread. Spawning thousands of processes per second the way some servers spawn thousands of threads per second is simply not practical.

---

## 8. Cost Of Creating A Thread

Creating a new thread inside an existing process is far cheaper. The operating system only needs to allocate a new stack and register the new thread with the scheduler since everything else including the heap and code segment is already there waiting to be shared.

**java**

```java
Thread worker = new Thread(() -> processRequest(request));
worker.start();
```

*Creating one lightweight thread inside an already running process*

This lower cost is exactly why high concurrency servers prefer creating threads or even lighter constructs over spawning entirely new processes for every incoming unit of work.

---

## 9. Fork And Exec On Unix Like Systems

Unix like operating systems traditionally create a new process through a system call named fork which duplicates the calling process into a near identical copy including a copy of its memory.

That freshly forked copy very often immediately calls a second system call named exec to replace its own memory entirely with a different program which is exactly how a shell creates a brand new process to run a command you type at a terminal.

Threads never go through anything resembling this two step dance since a new thread is simply attached onto memory that already exists rather than being handed a duplicate of it.

---

## 10. Context Switching Between Processes

Switching the CPU from running one process to running a different process is expensive because the operating system must swap out the entire virtual memory mapping and often flush hardware caches that assumed the old mapping was still valid.

![A process context switch requiring a full memory map swap and cache flush compared with a lighter thread context switch that keeps the same memory map](../images/processes-vs-threads/1788101157573-55093690.png)

Every one of these steps takes real time away from actually running application code which is one of the reasons operating systems try to avoid switching between processes more often than necessary.

---

## 11. Context Switching Between Threads

Switching between two threads that belong to the same process is noticeably cheaper because the memory mapping does not need to change at all. Both threads already share the exact same virtual address space.

The operating system still has to save and restore registers and stack pointers for each thread so a thread context switch is not free but it consistently avoids the heaviest cost that a full process switch pays every single time.

> **Practical Note**
> 
> This cost difference is a major reason thread pools are so common in server design. Reusing a small set of already created threads avoids paying process creation and process switching costs repeatedly.

---

## 12. Inter Process Communication

Since two processes cannot see each others memory directly they need an explicit mechanism to exchange data whenever they do need to cooperate. This mechanism is called inter process communication.

![Two separate processes exchanging data through an explicit channel such as a pipe a socket or a shared memory region set up by the operating system](../images/processes-vs-threads/1788101155006-959842447.png)

- Pipes let one process stream bytes directly into another related process
- Sockets let two processes exchange data even across separate machines entirely
- Shared memory regions let the operating system explicitly map the same physical memory into two otherwise isolated processes
- Message queues let processes exchange discrete structured messages through the kernel

Every one of these mechanisms exists precisely because process isolation is enforced so strictly from the start. Threads inside one process never need any of this machinery because they already share memory from the moment they are created.

---

## 13. Why Threads Need Synchronization Instead

Threads solve the communication problem for free by sharing memory but that same shared memory introduces a different problem that processes never have to deal with in the first place.

Two threads reading and writing the same shared variable without any coordination can produce results that depend entirely on the unpredictable order the operating system happens to schedule them in. Locks and other synchronization tools exist specifically to prevent that outcome.

This tradeoff is worth remembering clearly. Processes pay a communication tax through inter process communication. Threads pay a coordination tax through synchronization. Neither option is free of cost since they simply place the cost in a different part of the design.

---

## 14. Real World Example Browser Tabs As Processes

Modern browsers such as Chrome deliberately run most tabs as separate operating system processes specifically so a crash caused by one poorly written website cannot bring down every other tab a user has open.

This design choice trades away some memory efficiency since shared libraries and duplicated resources cost more across many separate processes than they would inside one shared process in exchange for real crash isolation that users actually feel and appreciate.

---

## 15. Real World Example Worker Threads Inside One App

Inside a single browser tab the same browser typically runs several cooperating threads that all share memory rather than separate processes. One thread might handle rendering pixels to the screen another might handle running JavaScript and another might handle network responses.

**java**

```java
ExecutorService renderPool = Executors.newFixedThreadPool(3);
renderPool.submit(() -> paintFrame());
renderPool.submit(() -> runScript());
renderPool.submit(() -> handleNetworkResponse());
```

*Three cooperating threads sharing memory inside one process instead of three isolated processes*

These three tasks genuinely benefit from sharing memory directly since a rendered frame often needs data that JavaScript just produced a moment earlier and paying process isolation and inter process communication costs for that exchange would only slow things down.

---

## 16. Multi Threaded Vs Multi Process Servers

Server architects face this exact same choice at a much larger scale. A multi process server such as older versions of the Apache web server spawns a separate process per connection or per worker trading higher memory usage for very strong isolation between requests.

A multi threaded server instead spawns many threads inside one shared process trading some of that isolation away in exchange for lower memory overhead and cheaper communication between requests that need to share cached data.

| Property | Multi Process Server | Multi Threaded Server |
|---|---|---|
| Memory overhead | Higher | Lower |
| Crash containment | Very strong | Weaker one bad thread can crash all |
| Shared cache between requests | Hard needs inter process communication | Easy direct shared memory |

---

## 17. Crash Isolation Process Vs Thread

This is the single most consequential practical difference between the two. If one thread inside a process crashes the entire process due to an unrecoverable error every other thread sharing that same process typically goes down with it.

A crashed process on the other hand takes nothing else down with it beyond itself because the operating system already built a hard isolation wall around it from the very start.

> **Interview Tip**
> 
> If an interviewer asks why a system uses multiple processes instead of multiple threads crash isolation and fault containment are almost always part of the correct answer.

---

## 18. Visualizing A Process With Multiple Threads

It helps to picture one process as a single house and its threads as multiple people living inside that same house. Every person can walk into the shared kitchen and use whatever is already there which is convenient but it also means one person leaving the stove on can burn the entire house down for everyone else living there.

A separate process is a completely different house down the street. The people living there can still send messages to the first house through the mail which is slower than yelling across a shared kitchen but a fire in one house never touches the other house at all.

---

## 19. Thread Stack Vs Shared Heap

Every thread gets a private stack sized somewhere between roughly half a megabyte and a few megabytes depending on the platform and configuration used purely for local variables and tracking which function called which.

The heap on the other hand is one single shared pool that every thread in the process can allocate from and read from which is exactly why passing large amounts of data between threads is so cheap compared with passing it between processes.

- Local variables declared inside a function normally live on that specific thread private stack
- Objects allocated with new or malloc normally live on the one shared process heap
- A pointer or reference stored in the shared heap can be handed to any other thread in the same process instantly

---

## 20. How Operating Systems Schedule Processes And Threads

Modern operating systems generally schedule threads rather than whole processes meaning the actual unit the scheduler picks to run next on a CPU core is a thread and a process simply becomes the shared container multiple schedulable threads happen to live inside.

This is why a process with ten runnable threads can genuinely use up to ten CPU cores at once on hardware that has that many cores available while a process with only a single thread can never use more than one core no matter how many are physically present.

---

## 21. Common Mistakes Engineers Make

A number of recurring mistakes trace directly back to confusing how isolated processes are with how shared threads are.

- Assuming a global variable set in one process is visible to a completely separate process without any explicit inter process communication
- Assuming threads are automatically safe from each other simply because they belong to the same well written application
- Choosing many heavyweight processes for a workload that would run far more efficiently as lightweight threads sharing memory
- Choosing threads for a workload that actually needed the strong crash isolation only separate processes can provide

---

## 22. How Different Languages Expose Threads And Processes

Java C++ and C# all expose real operating system threads directly along with standard library support for creating separate processes when strong isolation is needed.

Python exposes both the threading module for lightweight shared memory concurrency and the multiprocessing module specifically for cases where true isolation or true parallel CPU bound work is required since a single Python process cannot run pure Python bytecode across multiple cores in parallel on its own.

Go leans heavily on goroutines which are extremely lightweight threads managed by the Go runtime itself rather than the operating system directly letting a single Go process comfortably run hundreds of thousands of concurrent goroutines.

> **Coming Later**
> 
> How Python's multiprocessing module works around its global interpreter lock by using separate processes instead of threads gets its own dedicated explanation in the Python section of this course.

---

## 23. How To Explain This Cleanly In An Interview

A strong answer leads with the memory ownership difference before mentioning anything about cost or crash behavior since almost everything else in this topic follows directly from that one fact.

1. State that a process owns its own private memory while threads inside one process share memory
2. Mention that thread creation and thread context switching are cheaper than the process equivalents
3. Mention that a crash in one thread can take down the whole process while a crashed process stays isolated
4. Give one real example such as browser tabs running as separate processes for crash isolation

---

## 24. Common Misconceptions

- Threads are not automatically faster than processes for every workload since the benefit depends entirely on how much true isolation the workload actually needs
- A multi threaded program is not automatically safe from memory corruption bugs just because it avoids process boundaries
- Creating more processes does not automatically improve fault tolerance if those processes still need to coordinate constantly through slow communication
- A single threaded process can still use multiple cores indirectly by spawning additional processes even without ever creating a second thread

---

## 25. Quick Practice Questions

Try answering each of these before continuing to the next topic in this course.

1. Why can a crash in one thread bring down an entire process while a crashed process leaves other processes untouched
2. Why is creating a thread generally cheaper than creating a process
3. What mechanism must two separate processes use to exchange data that two threads do not need
4. Why do browsers deliberately run tabs as separate processes instead of separate threads

> 💡 **Self Check**
> 
> If you can answer all four of these questions confidently in your own words you have genuinely internalized this topic rather than just memorized its definitions.

---

## 26. Key Terminology Recap

- A process is an isolated running program with its own private memory space
- A thread is a lightweight unit of execution inside a process that shares memory with sibling threads
- Inter process communication is the explicit mechanism two separate processes use to exchange data
- A context switch between processes is more expensive than a context switch between threads because the memory mapping itself must change

---

## 27. Key Takeaway

1. Processes are isolated and expensive to create while threads share memory and are cheap to create
2. Shared memory makes threads convenient for communication but responsible for most concurrency bugs
3. Process isolation gives strong crash containment that threads inside the same process cannot offer
4. Choosing between processes and threads is a tradeoff between isolation and communication cost rather than a universal right answer
