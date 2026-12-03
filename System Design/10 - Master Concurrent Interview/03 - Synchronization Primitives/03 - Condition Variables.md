# Condition Variables

*Master Concurrent Interview › Synchronization Primitives*

Source: https://algorithmxlr8.io/concurrency/condition-variables

*Picture a consumer thread that needs to wait until a shared queue actually has something in it before it can process anything. The simplest approach checks the queue in a tight loop over and over burning CPU cycles the entire time nothing is there. A far better approach lets that thread genuinely go to sleep and be woken up the exact instant something actually arrives while costing nothing during the wait itself. A condition variable is precisely the tool that makes this efficient sleep and wake pattern possible and this topic covers exactly how it works including the two subtle bugs called spurious wakeups and lost wakeups that catch nearly every engineer the first time they use one.*

---

## 1. The Problem With Busy Waiting

Checking a condition repeatedly in a tight loop works correctly but wastes an enormous amount of CPU time spinning on a check that is false the overwhelming majority of the time it runs.

![A thread repeatedly checking a condition in a tight loop and burning CPU cycles the entire time it waits for that condition to become true](../images/condition-variables/1788718262733-381521757.png)

**java**

```java
while (!conditionMet) {
    // burns CPU the entire time, never actually sleeps
}
```

*A naive busy wait loop that technically works but wastes CPU cycles the entire time it waits*

---

## 2. What A Condition Variable Actually Is

A condition variable lets a thread release a lock and go to sleep atomically as one single step waiting until another thread signals it. At that point it wakes up and automatically reacquires that exact same lock before continuing.

![A thread holding a lock calling wait on a condition variable which releases the lock while the thread sleeps and automatically reacquires it once another thread signals and the thread wakes back up](../images/condition-variables/1788718263613-742025042.png)

> 💡 **Definition**
> 
> A condition variable lets a thread wait efficiently while holding no lock at all until another thread signals it. At that point the lock is automatically reacquired before the wait call returns.

---

## 3. Why Releasing The Lock Atomically Matters

If releasing the lock and beginning to wait were two separate steps a signal sent in the tiny gap between them could be missed entirely. This is exactly the lost wakeup bug covered later in this topic. The atomic combination of these two steps is what makes a condition variable safe.

---

## 4. A Basic Wait And Signal Example

**java**

```java
synchronized (lock) {
    while (!conditionMet) {
        lock.wait();
    }
    proceedWithWork();
}

// signaling thread
synchronized (lock) {
    conditionMet = true;
    lock.notify();
}
```

*A waiting thread sleeping efficiently until a signaling thread flips the condition and calls notify*

---

## 5. Why Wait Must Always Sit Inside A While Loop

A thread waking up from wait must always recheck the actual condition rather than assume it is now true since the specific reason it woke up might not guarantee the condition genuinely holds.

---

## 6. Spurious Wakeups

A spurious wakeup occurs when a waiting thread wakes up without any real signal ever having happened at all. This is a documented possibility on most platforms for subtle low level implementation reasons rather than a bug in any particular program.

![A thread waking up from wait and rechecking its actual condition in a loop rather than assuming the wakeup itself proves the condition is now true, since a spurious wakeup can occur with no real signal behind it](../images/condition-variables/1788718264315-947104118.png)

> **Practical Note**
> 
> Every mainstream condition variable implementation covered throughout this course explicitly documents that spurious wakeups are possible which is exactly why the while loop pattern is universally required rather than merely a defensive habit.

---

## 7. Lost Wakeups

A lost wakeup happens when a signal is sent before any thread has actually started waiting for it. Since a condition variable itself carries no memory of past signals that signal simply vanishes and any thread that starts waiting afterward waits forever.

![A signal sent before anyone is waiting being lost entirely with no memory of it ever happening, so a thread that starts waiting afterward waits forever with nothing left to wake it](../images/condition-variables/1788718264964-756237335.png)

---

## 8. How Holding The Lock Prevents A Lost Wakeup

Checking the condition and calling wait must both happen while still holding the exact same lock the signaling thread also holds while it updates the condition and signals. That shared lock is exactly what prevents a signal from slipping through the gap between checking and waiting.

**java**

```java
// correct pattern preventing a lost wakeup
synchronized (lock) {
    while (!conditionMet) {
        lock.wait(); // lock is held continuously until wait releases it atomically
    }
}
```

*The lock being held continuously right up until wait releases it atomically is exactly what closes the gap a lost wakeup would otherwise slip through*

---

## 9. Notify Versus Notify All

Notify wakes exactly one arbitrary waiting thread while notifyAll wakes every single thread currently waiting on that condition variable so each one can recheck its own specific condition independently.

![Notify waking exactly one arbitrary waiting thread compared with notifyAll waking every single waiting thread so each one can recheck its own specific condition independently](../images/condition-variables/1788718265647-998869633.png)

---

## 10. When Notify Is Not Enough

If several threads are waiting on the same condition variable for genuinely different conditions calling notify might wake a thread whose specific condition still is not true while leaving the thread that actually needed waking still asleep. NotifyAll avoids this ambiguity entirely at the cost of waking more threads than strictly necessary.

> **Interview Tip**
> 
> If asked when to prefer notifyAll over notify the safest general answer is whenever more than one distinct condition or more than one waiting purpose shares the same condition variable.

---

## 11. The Classic Producer Consumer With A Condition Variable

A bounded buffer implementation using a condition variable directly rather than the two semaphore pattern from the previous topic has the producer signal after adding an item and the consumer wait until that signal arrives before removing one.

![A producer adding an item to a shared buffer and signaling a condition variable which wakes a waiting consumer that rechecks the buffer and removes the item](../images/condition-variables/1788718266428-51855588.png)

**java**

```java
synchronized (lock) {
    while (queue.isEmpty()) {
        lock.wait();
    }
    Item item = queue.remove();
}

// producer
synchronized (lock) {
    queue.add(item);
    lock.notify();
}
```

*A consumer waiting on an empty queue and a producer signaling once it adds an item, with the while loop protecting against both a spurious wakeup and a stolen item from another consumer*

---

## 12. Condition Variables Across The Languages Covered In This Course

| Language | Condition Variable Tool | Notable Detail |
|---|---|---|
| Java | Object.wait plus notify and notifyAll | Every object already carries a built in condition variable |
| C++ | std::condition_variable | Requires pairing with std::unique_lock specifically |
| C# | Monitor.Wait and Monitor.Pulse | Wrapped conveniently by the lock statement's underlying Monitor class |
| Go | sync.Cond | Used far less often since channels usually express the same idea more idiomatically |

---

## 13. Hoare Versus Mesa Semantics

Tony Hoare's original monitor design guaranteed a signaled thread runs immediately before the signaling thread continues at all. Almost every mainstream implementation covered in this course instead uses Mesa semantics where a signaled thread merely becomes eligible to run later. This is exactly why the while loop recheck pattern is required rather than optional.

> **Coming Later**
> 
> This historical Hoare versus Mesa distinction is a favorite deep interview question for candidates who already know the basic wait and signal pattern well.

---

## 14. Timed Waits

Most condition variable implementations accept an optional timeout which lets a waiting thread give up and continue on its own after a bounded duration rather than waiting indefinitely for a signal that might never come.

**java**

```java
synchronized (lock) {
    long deadline = System.currentTimeMillis() + 5000;
    while (!conditionMet) {
        long remaining = deadline - System.currentTimeMillis();
        if (remaining <= 0) break;
        lock.wait(remaining);
    }
}
```

*A timed wait that gives up after five seconds rather than waiting indefinitely for a signal*

---

## 15. Broadcast In Go's Sync Dot Cond

Go's sync dot Cond specifically separates Signal which wakes exactly one waiter from Broadcast which wakes every single waiter. This mirrors the exact same notify versus notifyAll distinction covered earlier in this topic under different names.

**go**

```go
cond.L.Lock()
for !ready {
    cond.Wait()
}
cond.L.Unlock()

// signaling goroutine
cond.L.Lock()
ready = true
cond.L.Unlock()
cond.Broadcast()
```

*Go's Cond following the exact same locked wait and broadcast pattern covered throughout this topic under Go specific naming*

---

## 16. Starvation Risk With Plain Notify

Repeatedly calling notify in a system with many waiting threads can theoretically starve a specific thread indefinitely if the underlying implementation happens to keep waking other threads instead. This is one more reason notifyAll is often the safer default despite its extra overhead.

---

## 17. Condition Variables And The Monitor Pattern

A monitor in the classic sense bundles a lock together with one or more condition variables and the shared data they protect into a single cohesive unit. This is exactly the shape every synchronized method combined with wait and notify forms in Java even though Java never uses the word monitor explicitly in its own syntax.

---

## 18. Designing A Clean Wait Condition

A well designed condition variable usage keeps the actual boolean condition being checked as simple and explicit as possible since a condition tangled up with several unrelated pieces of state becomes very easy to get subtly wrong under real concurrent load.

---

## 19. Java's Condition Interface For Multiple Wait Sets

Java's ReentrantLock covered in an earlier topic pairs with a separate Condition interface created through newCondition which lets a single lock manage several independent waiting groups rather than sharing one built in condition per object.

---

## 20. Real World Example A Task Queue Worker

A worker thread pool implementation that needs its idle workers to sleep efficiently until new work arrives rather than polling a queue repeatedly is a textbook condition variable application built on exactly the pattern shown earlier in this topic.

---

## 21. Real World Example Waiting For A Resource Limit

A connection pool that needs a thread to wait until a connection becomes available rather than failing immediately can pair a condition variable with the pool's internal count and wake a waiter the moment a connection is returned.

---

## 22. Real World Example A Timed Wait For Graceful Shutdown

A service shutting down gracefully might wait on a condition variable for every in flight request to finish but only up to a bounded deadline. After that deadline it proceeds with shutdown anyway rather than risking hanging forever.

---

## 23. Common Mistakes Engineers Make

- Checking wait inside a single if statement instead of a while loop and missing a spurious wakeup
- Calling wait or signal without holding the lock the condition variable is paired with and risking a lost wakeup
- Using notify instead of notifyAll when several threads are waiting on genuinely different conditions
- Reaching for a busy wait loop instead of a condition variable and wasting CPU cycles needlessly
- Assuming Hoare style immediate handoff semantics on a runtime that actually implements Mesa semantics
- Tangling a wait condition together with several unrelated pieces of state instead of keeping it simple and explicit

---

## 24. A Short Checklist Before Shipping Condition Variable Code

1. Confirm every wait call sits inside a while loop that rechecks the actual condition
2. Confirm the same lock is held continuously through checking the condition and calling wait
3. Confirm notifyAll is used whenever more than one distinct condition shares the same condition variable
4. Consider a timed wait wherever waiting indefinitely for a signal would be unacceptable

---

## 25. Why Interviewers Test This

This topic checks whether a candidate deeply understands the while loop requirement rather than only knowing the syntax for calling wait and notify in whichever language they use daily.

A strong candidate can explain both spurious wakeups and lost wakeups precisely and can point to exactly which part of the correct pattern defends against each one.

---

## 26. How To Explain This Cleanly In An Interview

1. Define a condition variable as a way to sleep efficiently while atomically releasing a lock until signaled
2. Explain that wait must always sit inside a while loop to defend against a spurious wakeup
3. Explain that holding the lock continuously through the check and the wait call defends against a lost wakeup
4. Distinguish notify waking one thread from notifyAll waking every waiting thread

---

## 27. Common Misconceptions

- A spurious wakeup is not a bug in a specific program and is a documented possibility on most platforms
- A condition variable does not remember a signal sent before any thread was actually waiting for it
- Notify does not guarantee which specific waiting thread wakes up when more than one is waiting
- A busy wait loop is not an acceptable substitute for a condition variable outside of extremely rare cases

---

## 28. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why must a wait call always sit inside a while loop rather than a single if statement
2. What exactly is a spurious wakeup and why is it not considered a bug
3. What exactly is a lost wakeup and how does holding the lock continuously prevent it
4. When should notifyAll be used instead of notify

> 💡 **Self Check**
> 
> If you can explain both spurious wakeups and lost wakeups without looking either one up you have genuinely internalized this topic.

---

## 29. Key Terminology Recap

- A condition variable lets a thread sleep efficiently while atomically releasing a lock until signaled
- A spurious wakeup is a documented possibility where a thread wakes up with no real signal behind it
- A lost wakeup happens when a signal is sent before any thread has started waiting for it
- Notify wakes one arbitrary waiting thread while notifyAll wakes every single waiting thread

---

## 30. Key Takeaway

1. A condition variable replaces wasteful busy waiting with an efficient sleep and wake mechanism
2. The while loop pattern around wait is required to defend against both spurious and lost wakeups
3. Holding the same lock continuously through checking and waiting is what actually prevents a lost wakeup
4. NotifyAll is the safer default whenever more than one distinct condition shares the same condition variable
