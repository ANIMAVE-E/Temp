# Threads in Linux

*Operating System › Linux & Interview Preparation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/threads-in-linux

*The synchronization module already covered what a thread is and why multithreading matters in general, conceptual terms. This chapter grounds that in the concrete reality of how Linux specifically implements threads, using the exact same underlying kernel mechanism it uses for processes, just configured to share more.*

Understanding this connects directly back to the fork chapter: creating a thread on Linux is, underneath, a close cousin of forking a new process, with one crucial difference in exactly what gets shared versus duplicated.

![threads-in-linux](../images/threads-in-linux/1785409298185-905297195.png)

---

## 1. How Linux Actually Implements Threads: the clone Call

Linux does not treat threads and processes as two entirely separate kernel level concepts implemented by completely different mechanisms. Both are created using a close relative of fork called clone, which takes a set of flags controlling exactly what the new execution context shares with its creator, rather than always making a fully independent copy.

A plain fork call, with no special flags, produces a new process with its own entirely separate address space, exactly as covered in the fork chapter. Creating a thread instead uses clone with flags that specifically request sharing the same address space, the same open file descriptors, and the same signal handlers with the parent, while still giving the new thread its own private stack and its own set of CPU registers.

![How Linux Actually Implements Threads: the clone Call](../images/threads-in-linux/1785409298185-921486599.png)

| Call | Address space | Typical use |
|---|---|---|
| fork, no special flags | Fully separate, independent copy | Creating a genuinely independent new process |
| clone, with sharing flags | Shared with the creator | Creating a new thread within the same process |

---

## 2. The task_struct: How the Kernel Actually Sees Threads

Internally, the Linux scheduler does not really have two separate data structures, one for processes and a different one for threads. Every schedulable unit of execution, whether it came from a plain fork or a thread creating call, is represented by the exact same kind of kernel structure, called a task_struct.

A single threaded process is represented by exactly one task_struct. A process with three threads is represented by three separate task_struct entries, each independently schedulable by the kernel, but all three pointing at the same shared address space, open files, and other resources configured to be shared via the clone flags used to create them.

![The task_struct: How the Kernel Actually Sees Threads](../images/threads-in-linux/1785409298186-399551084.png)

> **Why this design choice matters**
> 
> Because threads and processes both ultimately reduce to the same task_struct representation, the Linux scheduler can schedule threads exactly like it schedules processes, using the same scheduling algorithms covered in the CPU scheduling module, with no separate thread specific scheduling logic required at all.

---

## 3. Creating and Managing Threads: pthreads

The standard, portable way application code actually creates threads on Linux is the POSIX threads library, commonly called pthreads. pthread_create starts a new thread running a given function, which then runs concurrently alongside the thread that created it, while pthread_join lets a thread wait for another one to finish, closely mirroring what wait does for a child process in the zombie chapter, just applied to threads within the same process instead.

![Creating and Managing Threads: pthreads](../images/threads-in-linux/1785409298186-410215604.png)

**c**

```c
void *worker(void *arg) {
    printf("running in a new thread\n");
    return NULL;
}

pthread_t tid;
pthread_create(&tid, NULL, worker, NULL); // new thread starts running worker
pthread_join(tid, NULL);                   // main thread waits for it to finish
```

---

## 4. What Is Actually Shared vs Private

This is the single most important practical detail for writing correct multithreaded code on Linux. Threads within the same process share their code segment, their heap, and their open file descriptors, meaning one thread opening a file makes that same open file table entry immediately usable by every other thread in the process, tying directly back to the file operations chapter.

What stays private to each individual thread is its own stack, holding its local variables and function call history, and its own set of CPU register values, including its own program counter, which is exactly what lets each thread be at a different point in the program at any given moment despite sharing all of that other state.

![What Is Actually Shared vs Private](../images/threads-in-linux/1785409298372-964060304.png)

| Resource | Shared across threads | Private to each thread |
|---|---|---|
| Code segment | Yes | No |
| Heap memory | Yes | No |
| Open file descriptors | Yes | No |
| Stack | No | Yes |
| CPU registers, program counter | No | Yes |

---

## 5. Why This Sharing Makes Synchronization Essential

Because threads within one process share the heap directly, any data structure allocated there is immediately and simultaneously accessible to every thread in that process, with absolutely no copying or message passing required. This is exactly what makes threads so much lighter weight and faster to communicate through than separate processes using pipes or shared memory.

It is also exactly why the mutual exclusion tools covered in the synchronization module, mutexes, semaphores, condition variables, are not optional extras for multithreaded Linux code, they are essential. Two threads incrementing the same shared counter with no coordination at all produces precisely the classic race condition and lost update problem covered there in full depth.

![Why This Sharing Makes Synchronization Essential](../images/threads-in-linux/1785409298372-525940549.png)

---

## 6. Thread Pools in Practice

Creating a thread, while much cheaper than creating a whole new process, still is not entirely free, it involves real kernel work to allocate a new stack and a new task_struct entry. For workloads that need to handle a constant, high volume stream of small tasks, repeatedly creating and destroying a brand new thread per task adds up to real, avoidable overhead.

The standard practical fix is a thread pool: a fixed, pre created set of worker threads that pull tasks from a shared queue and process them one after another, reusing the same threads across many tasks instead of paying thread creation cost repeatedly. This pattern shows up constantly in real server and application code running on Linux.

![Thread Pools in Practice](../images/threads-in-linux/1785409298372-999814577.png)

---

## 7. A Practical Caveat: Not Every Language Gets True Parallelism

It is worth being honest about one common point of confusion. Native Linux threads created through pthreads, in C or C++, genuinely run in parallel across multiple CPU cores when the hardware allows it. Some higher level language runtimes add their own additional restrictions on top of this, most famously CPython, the standard Python implementation, whose Global Interpreter Lock only allows one thread to execute Python bytecode at any given instant, even on a multi core machine.

![A Practical Caveat: Not Every Language Gets True Parallelism](../images/threads-in-linux/1785409298372-523368357.png)

---

## 8. Common Mistakes and Interview Angle

- Assuming Linux implements threads and processes through two entirely separate kernel mechanisms, when both are created through the same underlying clone call, just with different sharing flags.
- Forgetting that threads share the heap and open file descriptors, and therefore assuming a variable is thread private just because it was not explicitly passed to a thread function, unless it genuinely lives on that thread own stack.
- Believing thread creation is essentially free, when repeatedly creating and destroying threads for every small task carries real overhead a thread pool is specifically designed to amortize.

> **Interview angle**
> 
> Be ready to explain exactly what a thread shares with its sibling threads versus what stays private to it, and to connect this back to why synchronization primitives from the synchronization module are essential rather than optional in multithreaded code, this is one of the most reliably asked systems interview follow ups once threads come up at all.

With processes, threads, signals, pipes, and shared memory all covered, the remaining chapters in this module turn to practical Linux command line tools and a consolidated review of the most frequently asked OS interview questions across this entire course.

