# Deadlock Basics

*Operating System › Synchronization & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/deadlock-basics

*Deadlock is one of the most important failure modes in concurrent systems. This chapter introduces the idea at a basic level, as a seed within Synchronization and Concurrency, so you can recognize the pattern the moment you see it.*

A dedicated Deadlocks module elsewhere in this course covers prevention, avoidance, the Bankers Algorithm, and detection and recovery in full depth. Here the goal is simpler: understand precisely what a deadlock is, see the classic two thread example, and know how it differs from a process that is merely slow.

![deadlock-basics](../images/deadlock-basics/1785408559202-347506379.png)

---

## 1. What Is a Deadlock

A set of two or more processes is deadlocked when each process in the set is waiting for a resource that is held by another process in the same set. Because every process is waiting on another, none of them can ever make progress. Without help from outside the set, such as an operating system or a database killing one of the processes, this standstill lasts forever.

> **In one sentence**
> 
> A deadlock is a permanent, unrecoverable standstill in which every process in a set is waiting for a resource held by another process in that same set.

![What Is a Deadlock](../images/deadlock-basics/1785408559203-691860201.png)

---

## 2. A Simple Concrete Example: Two Threads, Two Locks

The smallest and most common deadlock involves just two threads and two locks. Thread A acquires Lock 1 and then tries to acquire Lock 2. Thread B acquires Lock 2 and then tries to acquire Lock 1. If the timing works out so that each thread grabs its first lock before either grabs its second, both threads block forever.

**c**

```c
// Thread A
lock(lock1);
lock(lock2);   // blocks forever if Thread B is holding lock2
do_work();
unlock(lock2);
unlock(lock1);

// Thread B
lock(lock2);
lock(lock1);   // blocks forever if Thread A is holding lock1
do_work();
unlock(lock1);
unlock(lock2);
```

![A Simple Concrete Example: Two Threads, Two Locks](../images/deadlock-basics/1785408559204-367470827.png)

> **The classic textbook case**
> 
> This exact two thread, two lock pattern is the first deadlock most programmers ever meet, usually while writing multi threaded code that locks more than one resource.

---

## 3. Deadlock vs a Process That Is Merely Slow or Blocked

Being blocked is normal and temporary. A process waiting for disk input and output, a network reply, or a busy processor will eventually get what it needs and continue on its own. A deadlocked process is fundamentally different: it will never proceed by itself, no matter how long you wait, because the very thing it needs will never become free.

![Deadlock vs a Process That Is Merely Slow or Blocked](../images/deadlock-basics/1785408559204-12816301.png)

> **The key test**
> 
> Ask whether the wait will end on its own given enough time. If yes, it is ordinary blocking. If no, without outside intervention such as killing a process, it is a deadlock.

---

## 4. A Real World Analogy: The Narrow Bridge

Picture a narrow bridge that fits only one car at a time, with a car entering from each end at once. Each driver waits politely for the other to reverse first, but neither one ever does. Both cars sit there indefinitely, each one blocking the only path the other could use to escape.

> Two cars, one lane, and a silent standoff where reversing first feels like losing, so nobody moves at all.

![A Real World Analogy: The Narrow Bridge](../images/deadlock-basics/1785408559204-673514121.png)

---

## 5. The Four Necessary Conditions

Researchers identified four conditions that must all hold at the same time for a deadlock to occur. Removing any single one of them makes deadlock impossible, which is exactly the idea behind prevention.

- **Mutual exclusion**: at least one resource must be held in a non shareable way, so only one process can use it at a time.
- **Hold and wait**: a process is holding at least one resource while it waits to acquire another.
- **No preemption**: a resource cannot be forcibly taken away from the process holding it, it must be released voluntarily.
- **Circular wait**: a closed chain of processes exists, where each one is waiting for a resource held by the next process in the chain.

![The Four Necessary Conditions](../images/deadlock-basics/1785408559205-287417400.png)

> **Just a preview**
> 
> This is only a short introduction to each condition. Full depth on all four, including proofs and worked examples, is covered in the dedicated Deadlocks module, in the Four Necessary Conditions topic.

---

## 6. How Deadlocks Are Handled, at a High Level

Operating systems and databases can deal with deadlocks in a few broad ways. They can prevent deadlocks by ruling out one of the four conditions, avoid them by carefully checking each resource request before granting it, or let them happen and then detect and recover from them afterward.

Many general purpose operating systems choose a fourth option: they simply ignore the problem, on the reasoning that deadlocks are rare enough and the cost of always preventing them is too high. This deliberate choice is nicknamed the ostrich algorithm.

![How Deadlocks Are Handled, at a High Level](../images/deadlock-basics/1785408559205-987941992.png)

> **Covered in depth elsewhere**
> 
> Prevention, avoidance, the Bankers Algorithm, and detection and recovery each get a full topic of their own in the dedicated Deadlocks module.

---

## 7. Common Mistakes

- Confusing a deadlock with a process that is merely slow or running on a heavily loaded machine. A slow process is still making progress, a deadlocked one is not.
- Assuming deadlocks are rare enough in practice to ignore entirely. They are a genuinely important concern in database systems and any concurrent program that uses more than one lock.

![Common Mistakes](../images/deadlock-basics/1785408559206-764692004.png)

---

## 8. Where to Go Next

This chapter only scratches the surface of deadlocks on purpose, since it lives inside Synchronization and Concurrency as a light introduction. For the full picture, including the Bankers Algorithm and how systems actually detect and recover from a deadlock, head to the dedicated Deadlocks module.

![Where to Go Next](../images/deadlock-basics/1785408559437-847738135.png)

> **Continue your reading**
> 
> The dedicated Deadlocks module contains What Is a Deadlock, Four Necessary Conditions, Deadlock Prevention, Deadlock Avoidance, Bankers Algorithm, Detection and Recovery, and Resource Allocation Graph.

