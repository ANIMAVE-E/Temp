# Deadlock

*Master Concurrent Interview › Concurrency Challenges*

Source: https://algorithmxlr8.io/concurrency/deadlock

*Picture two trucks meeting on a single lane bridge from opposite directions each one having already driven halfway across before noticing the other. Neither truck can go forward since the other one blocks the way and neither can back up without the other backing up first since the bridge is too narrow for either to pass. Both trucks simply sit there forever waiting for a way out that will never come on its own. This exact scenario happens constantly inside concurrent programs whenever two or more threads each hold a resource the other needs and refuse to let go. This topic covers precisely why deadlock happens the four conditions that must all hold together for it to occur and the practical techniques that prevent it.*

---

## 1. What A Deadlock Is

A deadlock occurs when two or more threads are each waiting for a resource held by another thread in the same group forming a cycle where none of them can ever make progress again without outside intervention.

![Thread A holding lock X while waiting for lock Y and Thread B holding lock Y while waiting for lock X, forming a circular wait where neither thread can ever proceed](../images/deadlock/1788720451706-227989837.png)

> 💡 **Definition**
> 
> A deadlock occurs when a group of threads are each waiting for a resource held by another thread in that same group and this forms a cycle that permanently blocks every thread involved.

---

## 2. A Concrete Code Example

**java**

```java
// thread one
synchronized (lockX) {
    synchronized (lockY) {
        doWork();
    }
}

// thread two
synchronized (lockY) {
    synchronized (lockX) {
        doWork();
    }
}
```

*Two threads acquiring the exact same two locks in opposite order, which can deadlock the moment their timing interleaves unfortunately*

---

## 3. The Four Necessary Conditions

A deadlock can only occur when all four of the following conditions hold at the exact same time. Mutual exclusion. Hold and wait. No preemption. Circular wait. Breaking even a single one of these four conditions makes deadlock impossible.

![The four necessary conditions for deadlock, mutual exclusion, hold and wait, no preemption, and circular wait, all of which must hold together for a deadlock to actually occur](../images/deadlock/1788720452618-174836577.png)

---

## 4. Mutual Exclusion Explained

At least one resource involved must be held exclusively by only one thread at a time since a freely shareable resource such as a read only value could never cause a deadlock on its own no matter how many threads touch it simultaneously.

---

## 5. Hold And Wait Explained

A thread must be holding at least one resource while simultaneously waiting to acquire another. This is exactly the shape seen in the code example earlier in this topic where each thread already holds one lock while blocked waiting for the second.

---

## 6. No Preemption Explained

A resource cannot be forcibly taken away from the thread currently holding it. If the operating system or runtime could simply strip a lock away from a thread that has been waiting too long deadlock could never persist in the first place.

---

## 7. Circular Wait Explained

There must exist a cycle of two or more threads where each one is waiting for a resource held by the next thread in that same cycle. This is precisely the circular dependency that traps every thread in the group permanently.

---

## 8. Why Breaking Any One Condition Prevents Deadlock

Since all four conditions must hold simultaneously for deadlock to occur a system only needs to reliably break exactly one of them to make deadlock structurally impossible. This is exactly the strategy every practical prevention technique in this topic relies on.

---

## 9. Prevention Strategy One Resource Ordering

Establishing one single consistent order in which every thread must acquire multiple locks breaks the circular wait condition directly since no cycle can ever form if every thread always requests resources in the exact same relative order.

![Two threads acquiring the same two locks in opposite order producing a deadlock compared with both threads always acquiring those same two locks in one consistent order which makes deadlock impossible](../images/deadlock/1788720453282-190413612.png)

**java**

```java
// always lock in a consistent global order, e.g. by an id
void transfer(Account from, Account to) {
    Account first = from.getId() < to.getId() ? from : to;
    Account second = from.getId() < to.getId() ? to : from;
    synchronized (first) {
        synchronized (second) {
            performTransfer(from, to);
        }
    }
}
```

*Establishing one consistent lock ordering based on account id so two threads can never acquire the same two locks in opposite order*

---

## 10. Prevention Strategy Two Try Lock With Timeout

Attempting to acquire a second lock with a bounded timeout rather than waiting indefinitely breaks the no preemption condition in effect since a thread that cannot obtain every lock it needs within a reasonable time simply gives up and releases whatever it already holds instead of waiting forever.

![A thread attempting to acquire a second lock with a timeout, releasing the first lock and retrying later if that attempt times out rather than waiting on it indefinitely](../images/deadlock/1788720454565-14298194.png)

**java**

```java
if (lockX.tryLock(1, TimeUnit.SECONDS)) {
    try {
        if (lockY.tryLock(1, TimeUnit.SECONDS)) {
            try {
                doWork();
            } finally {
                lockY.unlock();
            }
        }
    } finally {
        lockX.unlock();
    }
}
```

*Releasing lockX and retrying later if lockY cannot be obtained within one second rather than waiting on it indefinitely and risking deadlock*

---

## 11. Prevention Strategy Three Avoiding Hold And Wait

Acquiring every single lock a piece of work will ever need all at once at the very start rather than incrementally as the work progresses breaks the hold and wait condition entirely since a thread never holds one resource while separately waiting for another.

**java**

```java
// acquire both locks together rather than incrementally
synchronized (lockX) {
    synchronized (lockY) {
        doWorkThatNeedsBoth();
    }
}
```

*Acquiring every needed lock together at the start of the work rather than incrementally, which requires knowing every required resource upfront*

---

## 12. Deadlock Detection As An Alternative To Prevention

Rather than preventing deadlock outright some systems instead periodically build a wait for graph tracking which thread waits on which resource and check whether a cycle exists. Corrective action is only taken once an actual deadlock is confirmed.

![A wait for graph tracking which thread is waiting for which resource being checked periodically for a cycle, confirming a deadlock only once one genuinely exists](../images/deadlock/1788720453900-756146773.png)

> **Interview Tip**
> 
> If asked to compare prevention with detection the correct framing centers on prevention avoiding the problem structurally while detection accepts the risk and recovers after the fact and each carries its own different overhead tradeoffs.

---

## 13. Recovering From A Detected Deadlock

Once a deadlock is detected recovery typically means forcibly terminating or rolling back one of the deadlocked threads to break the cycle. This is exactly how many database systems handle a detected transaction deadlock by aborting one of the two conflicting transactions.

---

## 14. Detecting Deadlocks In Production With Thread Dumps

A thread dump captured during a suspected deadlock incident shows exactly which lock every blocked thread is waiting for and which thread currently holds it. This is precisely how the opening bridge scenario's software equivalent gets diagnosed in a real production incident.

**bash**

```bash
jstack <pid> | grep -B 2 -A 5 "BLOCKED"
```

*Capturing a thread dump and filtering for blocked threads to identify a suspected deadlock's exact lock ownership chain*

---

## 15. Deadlock Across The Languages Covered In This Course

Every language covered throughout this course from Java's synchronized blocks to C plus plus mutexes to Go's channels can deadlock through this exact same four condition pattern since deadlock is a fundamental property of resource contention rather than a bug specific to any single language or tool.

---

## 16. Deadlock Avoidance As A Third Strategy

Beyond prevention and detection a third strategy called avoidance grants a resource request only after confirming the system would remain in a state where every thread could still eventually finish. It rejects or delays any request that would risk an unsafe state.

---

## 17. The Banker's Algorithm

The classic Banker's algorithm proposed by Edsger Dijkstra simulates granting a requested resource ahead of time and checks whether every thread could still theoretically finish given the resources that would remain. It only actually grants the request once that simulation confirms a safe state.

> **Coming Later**
> 
> The Banker's algorithm is primarily of academic and operating system theory interest today since it requires knowing every thread's maximum future resource needs upfront which is rarely practical in ordinary application level code.

---

## 18. Wait Die And Wound Wait Schemes

Database systems commonly use timestamp based schemes to resolve potential deadlocks proactively. In a wait die scheme an older transaction is allowed to wait for a younger one while a younger transaction requesting a resource held by an older one is aborted immediately rather than allowed to wait.

The wound wait scheme flips this rule so an older transaction can forcibly abort a younger one holding a needed resource rather than waiting for it. Together these two schemes prevent deadlock without ever needing to build and check a wait for graph at all.

---

## 19. Distributed Deadlock Detection

Detecting a deadlock that spans multiple machines requires an algorithm such as edge chasing where a special probe message circulates the distributed wait for graph looking for a cycle since no single machine can see the full picture of who is waiting on whom across the entire system.

---

## 20. A Realistic Thread Dump Excerpt

**bash**

```bash
"Thread-A" waiting to lock <0x1> held by "Thread-B"
"Thread-B" waiting to lock <0x2> held by "Thread-A"

Found one Java-level deadlock:
=============================
"Thread-A":
  waiting to lock monitor 0x1 (object 0x2),
  which is held by "Thread-B"
"Thread-B":
  waiting to lock monitor 0x2 (object 0x1),
  which is held by "Thread-A"
```

*A realistic excerpt of exactly what a genuine JVM deadlock report looks like, explicitly naming both threads and the exact circular lock ownership between them*

Modern JVMs can actually detect this exact circular pattern automatically and print it directly in a thread dump without requiring any manual wait for graph analysis at all. This is a convenience most other languages and runtimes covered in this course do not provide out of the box.

---

## 21. Deadlock In Distributed Message Passing Systems

Two services each synchronously waiting for a response from the other before proceeding with their own reply forms a distributed deadlock even though neither service holds a traditional lock at all. This illustrates that deadlock is fundamentally about circular dependency rather than about locks specifically.

---

## 22. Real World Example The Classic Bank Transfer

The bank transfer scenario covered in the lock and synchronization topics earlier in this course is precisely the canonical deadlock example most engineers first encounter. The consistent lock ordering fix shown in this topic is exactly how real financial systems avoid it in practice.

---

## 23. Real World Example A Distributed System Deadlock

Deadlock is not limited to threads within a single process at all. Two separate services each waiting on a response from the other before proceeding forms the exact same circular wait pattern at the scale of an entire distributed system.

---

## 24. Real World Example A Database Transaction Deadlock

Two database transactions updating the same two rows in opposite order is one of the most common real world deadlocks engineers encounter. Most production databases detect it automatically and abort one transaction rather than hanging indefinitely.

---

## 25. Common Mistakes Engineers Make

- Acquiring multiple locks in inconsistent order across different parts of a codebase without a documented convention
- Waiting indefinitely on a lock instead of using a timeout that at least allows recovery from a stuck situation
- Assuming deadlock only happens with obviously nested locks rather than also across separate services or processes
- Reaching for detection and recovery when a simple consistent lock ordering would have prevented the problem entirely
- Confusing deadlock avoidance with deadlock prevention despite the two being genuinely different strategies
- Overlooking a synchronous cross service call chain as a potential distributed deadlock simply because no traditional lock is involved

---

## 26. A Short Checklist Before Shipping Multi Lock Code

1. Document one consistent lock acquisition order and confirm every code path actually follows it
2. Add a timeout to any lock acquisition where waiting indefinitely would be unacceptable
3. Check whether a synchronous cross service call chain could form a distributed circular wait
4. Capture and review a thread dump whenever a suspected hang occurs rather than guessing at the cause

---

## 27. Why Interviewers Test This

This topic checks whether a candidate can both recognize a deadlock from a description or a thread dump and propose a concrete structural fix rather than only being able to define the term.

A strong candidate can name all four necessary conditions and explain precisely which one each specific prevention technique breaks.

---

## 28. How To Explain This Cleanly In An Interview

1. Define a deadlock as a cycle of threads each waiting on a resource held by another in the same cycle
2. Name mutual exclusion hold and wait no preemption and circular wait as the four necessary conditions
3. Explain that breaking any single one of these four conditions makes deadlock structurally impossible
4. Recommend consistent lock ordering as the standard practical fix for the classic multi lock scenario

---

## 29. Common Misconceptions

- Deadlock requires all four conditions together and breaking even one of them prevents it entirely
- Deadlock is not limited to threads within one process and can occur across separate services just as easily
- A timeout based try lock does not prevent deadlock outright and instead allows recovery from one that would otherwise occur
- Detection and prevention are two genuinely different strategies rather than two names for the same technique

---

## 30. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What are the four necessary conditions for a deadlock to occur
2. Why does establishing a consistent lock ordering prevent the classic two lock deadlock
3. How does a timeout based try lock help a system recover from a potential deadlock
4. How would you diagnose a suspected deadlock in a running production system

> 💡 **Self Check**
> 
> If you can name all four necessary conditions and match each prevention technique to the specific one it breaks you have genuinely internalized this topic.

---

## 31. Key Terminology Recap

- A deadlock is a cycle of threads each waiting on a resource held by another thread in that same cycle
- Mutual exclusion hold and wait no preemption and circular wait are the four necessary conditions
- Consistent lock ordering prevents deadlock by making a circular wait structurally impossible
- Deadlock detection builds a wait for graph and checks for a cycle rather than preventing deadlock upfront

---

## 32. Key Takeaway

1. Deadlock requires all four necessary conditions to hold simultaneously and breaking any one prevents it
2. Consistent lock ordering is the most common and most broadly applicable practical prevention technique
3. Timeout based locking offers a practical recovery path when strict ordering cannot be guaranteed everywhere
4. The next topic covers livelock which shares deadlock's total lack of progress but through a very different mechanism
