# synchronized vs. ReentrantLock

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/java-synchronized-vs-reentrantlock

*Picture a support ticket that comes in at two in the morning saying a background job has been frozen for six hours straight and nothing in the logs explains why. Digging through a thread dump eventually reveals the culprit. A worker thread is sitting inside a synchronized block waiting forever for a lock that will genuinely never become free because whatever thread was holding it has already crashed. Had that same code used an explicit lock with a timeout instead the worker could have simply given up after a few seconds and reported a clear failure instead of hanging silently until someone noticed. This exact tradeoff between the simplicity of synchronized and the extra control offered by an explicit lock class is what this entire topic is really about.*

---

## 1. Two Ways To Lock In Java

Java gives you two main tools for protecting a critical section from more than one thread at a time. The synchronized keyword is built directly into the language while the ReentrantLock class is an ordinary object provided by the standard library.

Both tools ultimately solve the exact same mutual exclusion problem covered in earlier topics. The real difference between them shows up in exactly how much control you get over the process of acquiring and releasing that protection.

---

## 2. The Synchronized Keyword

Marking a block or an entire method as synchronized tells the JVM that only one thread may execute that protected region at a time using an object that already exists as the lock.

![One thread entering a synchronized block and holding the intrinsic lock while a second thread waits for that exact same lock to become free](../images/java-synchronized-vs-reentrantlock/1788696660080-670285682.png)

**java**

```java
synchronized (accountLock) {
    balance = balance + amount;
}
```

*A synchronized block using accountLock as the intrinsic lock that only one thread may hold at a time*

---

## 3. What Synchronized Actually Locks

Every single object in Java already carries a hidden intrinsic lock built into it whether or not you ever use it. Synchronized simply asks the JVM to acquire and release that particular object's own built in lock automatically around the protected code.

Because the lock release happens automatically the moment the synchronized block exits there is no separate step to remember and no way to accidentally leave the lock held forever through ordinary control flow.

---

## 4. Intrinsic Locks Are Reentrant By Default

A thread that already holds an intrinsic lock is allowed to enter another synchronized block guarded by that exact same lock without deadlocking against itself. The JVM simply tracks how many times that same thread has entered and requires a matching number of exits.

> 💡 **Definition**
> 
> Reentrancy means a thread that already holds a lock can safely acquire that same lock again without blocking on itself.

---

## 5. Walking Through Reentrancy Step By Step

![A thread acquiring a lock and then calling a second method guarded by that same lock where the reentrant lock simply increments a hold count instead of deadlocking against itself](../images/java-synchronized-vs-reentrantlock/1788696664976-685184940.png)

Every time the same thread enters a synchronized block guarded by a lock it already holds the JVM increments an internal hold count on that lock rather than blocking. Every exit decrements that same count by one.

Only once the hold count drops back down to zero does the lock actually become available to a different thread which is exactly why a synchronized method calling another synchronized method on the same object never deadlocks.

**java**

```java
public synchronized void outer() {
    inner(); // same thread reenters the same lock safely
}

public synchronized void inner() {
    // hold count is now two here
}
```

*The hold count rises to two while inner runs and falls back to zero once both methods have returned*

---

## 6. Synchronized Methods Versus Synchronized Blocks

Marking an entire instance method as synchronized is shorthand for wrapping its whole body in a synchronized block that locks on the object the method was called on which is convenient but locks far more code than a targeted block might need.

A synchronized block that locks on a small dedicated object instead lets you protect only the exact statements that touch shared state while leaving the rest of a longer method completely free of any locking overhead.

---

## 7. Static Synchronized Locks The Class Object

A static synchronized method does not lock on any particular instance at all. It locks on the Class object representing the class itself which means every instance of that class shares the exact same lock for that method.

**java**

```java
public static synchronized void updateSharedCounter() {
    sharedCounter++;
}
```

*Every call to this static method across every instance of the class competes for the exact same class level lock*

---

## 8. The ReentrantLock Class

ReentrantLock is a plain object from java dot util dot concurrent dot locks that provides the exact same mutual exclusion guarantee as synchronized but through explicit method calls instead of a language keyword.

![A thread explicitly calling lock to acquire a ReentrantLock and having to explicitly call unlock afterward rather than relying on the language to release it automatically](../images/java-synchronized-vs-reentrantlock/1788696661514-858239802.png)

**java**

```java
private final ReentrantLock lock = new ReentrantLock();

lock.lock();
try {
    balance = balance + amount;
} finally {
    lock.unlock();
}
```

*The standard pattern where unlock sits inside a finally block so the lock always releases even if an exception is thrown*

---

## 9. Why Explicit Locking Exists At All

Synchronized is simple and safe by default but it offers no way to give up waiting after a certain amount of time and no way to check whether a lock is currently free before committing to wait for it.

ReentrantLock exists specifically to add exactly those missing capabilities for the situations where blocking forever on a single lock is not an acceptable outcome for the surrounding system.

---

## 10. Try Lock Without Blocking Forever

Calling tryLock attempts to acquire the lock immediately and returns a boolean right away instead of blocking. A thread can use that result to fall back to some other plan whenever the lock happens to already be taken.

![A thread calling try lock and either acquiring it immediately when free or receiving false immediately instead of blocking when the lock is already held](../images/java-synchronized-vs-reentrantlock/1788696668745-61236439.png)

**java**

```java
if (lock.tryLock()) {
    try {
        doWork();
    } finally {
        lock.unlock();
    }
} else {
    handleLockUnavailable();
}
```

*Falling back to an alternative path instead of waiting when the lock is not immediately available*

---

## 11. Timed Lock Attempts

A variant of tryLock accepts a timeout so a thread waits for the lock only up to a bounded amount of time before giving up rather than either blocking forever or refusing to wait at all.

**java**

```java
if (lock.tryLock(2, TimeUnit.SECONDS)) {
    try {
        doWork();
    } finally {
        lock.unlock();
    }
}
```

*Waiting up to two seconds for the lock before giving up entirely which is exactly the missing capability from the opening support ticket scenario*

---

## 12. Interruptible Lock Acquisition

A thread blocked inside a plain synchronized block cannot be interrupted out of that wait. ReentrantLock offers lockInterruptibly specifically so a waiting thread can respond to an interrupt instead of waiting indefinitely no matter what.

![A thread blocked waiting for a lock either ignoring an interrupt signal completely under plain synchronized or waking up with an exception under lockInterruptibly](../images/java-synchronized-vs-reentrantlock/1788696678276-494988676.png)

> **Practical Note**
> 
> This interruptible waiting capability matters most in systems that need to support cleanly canceling a long running operation on demand.

---

## 13. Fair Versus Unfair Locking

ReentrantLock can optionally be constructed as fair which grants the lock to whichever waiting thread has been queued the longest rather than letting any newly arriving thread grab it first.

![An unfair lock letting a newly arriving thread grab it ahead of threads that were already queued compared with a fair lock granting access strictly in arrival order](../images/java-synchronized-vs-reentrantlock/1788696672327-525584120.png)

**java**

```java
ReentrantLock fairLock = new ReentrantLock(true);
```

*Passing true to the constructor requests strict first come first served ordering among waiting threads*

Fair locking avoids starving any single thread indefinitely but it typically reduces overall throughput since it prevents the JVM from simply handing the lock to whichever thread happens to already be running.

---

## 14. Condition Objects Beyond Wait And Notify

Synchronized pairs with the built in wait and notify methods that every object already carries. ReentrantLock instead creates separate Condition objects through newCondition which allows a single lock to manage several independent waiting groups at once.

**java**

```java
Condition notEmpty = lock.newCondition();
while (queue.isEmpty()) {
    notEmpty.await();
}
```

*A condition tied to a specific lock providing the same waiting mechanism as wait but with the ability to create multiple independent conditions per lock*

---

## 15. The Danger Of Forgetting To Unlock

Every call to lock absolutely must be paired with a matching call to unlock inside a finally block. Skipping that finally block even once means an exception thrown mid method can leave the lock held forever with no automatic recovery at all.

> **Interview Tip**
> 
> If asked about the biggest practical risk of ReentrantLock compared with synchronized the missing automatic release inside a finally block is the strongest answer.

---

## 16. Why Synchronized Can Never Leak A Lock

Because the JVM itself releases an intrinsic lock the instant a synchronized block exits for any reason including an uncaught exception there is no equivalent forgotten unlock failure mode possible with synchronized at all.

---

## 17. Nested Locking And Deadlock Risk

Both synchronized and ReentrantLock can still deadlock two different threads against each other whenever those threads acquire two or more different locks in inconsistent order relative to one another.

**java**

```java
// Thread A
synchronized (lockOne) {
    synchronized (lockTwo) { /* work */ }
}

// Thread B acquiring in the opposite order
synchronized (lockTwo) {
    synchronized (lockOne) { /* work */ }
}
```

*Two threads acquiring the same pair of locks in opposite order which can deadlock either type of lock equally*

This particular risk has nothing to do with which locking tool you choose and everything to do with establishing a single consistent lock ordering everywhere multiple locks are acquired together which is explored in full in the dedicated deadlock topic later in this course.

---

## 18. Inspecting Lock State With ReentrantLock

Unlike a synchronized block a ReentrantLock object exposes introspection methods that let code check whether the lock is currently held and roughly how many threads are waiting on it.

**java**

```java
if (lock.isLocked()) {
    logContention(lock.getQueueLength());
}
```

*Checking whether the lock is currently held and how many threads are queued waiting for it, useful for monitoring contention in production*

Synchronized offers no equivalent way to inspect contention from application code which is one more reason monitoring heavy systems sometimes prefer ReentrantLock even when the raw mutual exclusion behavior needed is identical.

---

## 19. ReadWriteLock A Related Tool

ReentrantReadWriteLock splits a single lock into a read side that many threads can hold simultaneously and a write side that remains fully exclusive which is useful whenever reads vastly outnumber writes on the same shared data.

This tool gets its own full dedicated topic later in the synchronization primitives section of this course since it introduces enough new behavior of its own to deserve a complete explanation rather than a brief mention here.

---

## 20. Comparing Synchronized And ReentrantLock

| Aspect | Synchronized | ReentrantLock |
|---|---|---|
| Release Safety | Automatic even when an exception is thrown | Manual and must sit inside a finally block |
| Timeout Support | Not available at all | Available through the timed tryLock method |
| Interruptible Waiting | Not available at all | Available through lockInterruptibly |
| Fairness Option | Not configurable | Configurable through the constructor |

---

## 21. Performance Differences

Modern JVMs optimize uncontended synchronized blocks so heavily that the raw performance gap between the two approaches is usually negligible for typical application code under light contention.

Under heavy contention with many threads competing for the same lock the extra features ReentrantLock provides tend to matter far more than any small difference in raw throughput between the two.

Benchmarking either tool in isolation without a realistic contention pattern tends to produce misleading numbers since the two approaches behave almost identically until real contention actually appears.

---

## 22. Reentrancy In Both Approaches

Both synchronized and ReentrantLock are reentrant by default which means neither one will deadlock a thread against itself when a synchronized method calls another synchronized method guarded by the same lock.

---

## 23. Real World Example Bank Transfer With Explicit Lock

A funds transfer service that needs to give up and roll back cleanly if a lock cannot be obtained within a strict time budget is a natural fit for the timed tryLock capability covered earlier in this topic.

---

## 24. Real World Example Simple Counter With Synchronized

A basic shared counter inside a small class with no need for timeouts or fairness is exactly the kind of case where synchronized remains the simplest and most maintainable choice available.

---

## 25. Real World Example Cache Eviction With Try Lock

A cache background thread that periodically tries to run an eviction pass but should simply skip that pass entirely if another eviction is already in progress is a natural fit for a non blocking tryLock call rather than waiting.

**java**

```java
if (evictionLock.tryLock()) {
    try {
        evictExpiredEntries();
    } finally {
        evictionLock.unlock();
    }
}
```

*Skipping this eviction pass entirely rather than waiting whenever another eviction is already running*

---

## 26. When To Reach For ReentrantLock

- You need a bounded timeout instead of waiting indefinitely for a contested lock
- You need a waiting thread to respond to an interrupt rather than ignore it completely
- You need strict fair ordering among many threads competing for the same lock
- You need more than one independent waiting condition tied to a single shared lock

---

## 27. When Synchronized Is Still The Right Choice

Whenever none of the extra capabilities above are actually needed synchronized remains the safer default since its automatic release removes an entire category of bugs from consideration entirely.

---

## 28. Locking Granularity Best Practices

Regardless of which tool you choose the same underlying discipline applies from earlier topics in this course. Keep the protected region as small as correctness genuinely allows so unrelated work never waits behind a lock it never needed to touch.

A lock object dedicated purely to guarding one specific piece of state also tends to read more clearly in review than locking on a shared object that already serves several unrelated purposes elsewhere in the surrounding code.

---

## 29. Debugging A Stuck Lock In Production

A thread dump captured during an incident shows exactly which lock every blocked thread is waiting for and which thread currently holds it which is precisely how the opening support ticket scenario in this topic would actually get diagnosed.

**bash**

```bash
jstack <pid> | grep -A 5 "waiting to lock"
```

*Capturing a thread dump and filtering for threads currently blocked waiting on a lock*

> **Practical Note**
> 
> A ReentrantLock's introspection methods covered earlier can supplement a thread dump with live contention data without needing to pause the process at all.

---

## 30. Choosing Between The Two In Code Review

A reviewer seeing a plain critical section with no timeout or interruption requirement should generally push back on an unnecessary ReentrantLock and suggest the simpler synchronized block instead.

A reviewer seeing a synchronized block guarding a call that might legitimately hang forever such as a network operation should raise exactly the same concern that opened this entire topic and suggest a timed ReentrantLock instead.

---

## 31. Common Mistakes Engineers Make

- Forgetting to place lock dot unlock inside a finally block and leaking the lock on an exception
- Reaching for ReentrantLock purely out of habit when synchronized already covers every actual requirement
- Assuming fair locking is always the better default without accounting for its real throughput cost
- Forgetting that a plain synchronized wait cannot be interrupted the way lockInterruptibly can

---

## 32. Why Interviewers Test This

This comparison tests whether a candidate understands that mutual exclusion is only part of the story and that timeout behavior fairness and interruptibility are the real reasons a second locking tool exists at all.

A strong candidate can name a concrete situation where synchronized genuinely falls short rather than only listing ReentrantLock method names from memory.

---

## 33. How To Explain This Cleanly In An Interview

1. State that both tools solve the same mutual exclusion problem at their core
2. Explain that synchronized releases automatically while ReentrantLock requires a manual unlock in a finally block
3. Name timeouts interruptibility and fairness as the concrete capabilities ReentrantLock adds
4. Recommend synchronized as the default unless one of those specific capabilities is actually needed

---

## 34. Common Misconceptions

- ReentrantLock is not automatically faster than synchronized on modern JVMs under typical light contention
- Synchronized is not missing reentrancy support and fully supports a thread reacquiring its own lock
- A fair ReentrantLock is not free and trades away some throughput in exchange for its strict ordering guarantee
- Forgetting the finally block around unlock is a real production risk and not just a theoretical concern

---

## 35. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why must every call to lock be paired with unlock inside a finally block
2. What real capability does ReentrantLock offer that plain synchronized cannot provide at all
3. Why does a fair lock typically reduce overall throughput compared with an unfair one
4. Why can a thread safely reenter a lock it already holds without deadlocking itself

> 💡 **Self Check**
> 
> If you can name a real scenario where synchronized genuinely falls short rather than only listing ReentrantLock features you have genuinely internalized this topic.

---

## 36. Key Terminology Recap

- Synchronized uses an object's built in intrinsic lock and releases it automatically when the block exits
- ReentrantLock is an explicit lock object that must be manually unlocked inside a finally block
- Timed tryLock and lockInterruptibly are capabilities available only through ReentrantLock
- A fair lock grants access strictly in arrival order while an unfair lock allows a newly arriving thread to win

---

## 37. Key Takeaway

1. Synchronized and ReentrantLock solve the same mutual exclusion problem through different mechanisms
2. Synchronized stays simpler and safer by releasing its lock automatically on every exit path
3. ReentrantLock trades that automatic safety for timeouts interruptibility and configurable fairness
4. Default to synchronized and only reach for ReentrantLock when one of its specific extra capabilities is genuinely required
