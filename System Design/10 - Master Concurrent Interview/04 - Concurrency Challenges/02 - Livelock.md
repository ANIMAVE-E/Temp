# Livelock

*Master Concurrent Interview › Concurrency Challenges*

Source: https://algorithmxlr8.io/concurrency/livelock

*Picture two people walking toward each other in a narrow hallway each one politely stepping to their right to let the other pass. Except they both stepped the exact same direction so they are still blocking each other. Both apologize and each steps to their own left this time and they are still blocking each other again. This can repeat forever with both people constantly moving and constantly being polite yet never actually getting anywhere. This exact frustrating pattern has a name in concurrent programming called livelock. Unlike deadlock where threads simply freeze completely livelock threads stay fully active the entire time while making zero real progress. That is exactly what makes it this topic's own distinct challenge to recognize and fix.*

---

## 1. What Livelock Is

Livelock occurs when two or more threads keep changing their state in direct response to each other without any of them ever actually making real progress toward finishing their work.

![Two people each politely stepping to the same side of a hallway in response to the other, remaining blocked despite both actively moving repeatedly](../images/livelock/1788720912394-326357758.png)

> 💡 **Definition**
> 
> Livelock occurs when threads remain fully active and keep changing state in response to each other yet none of them ever makes real progress toward completing their actual work.

---

## 2. The Key Difference From Deadlock

A deadlocked thread is completely blocked and its state never changes at all. A livelocked thread is the opposite. It stays fully active and its state keeps changing constantly yet none of that activity ever translates into genuine forward progress.

![Deadlocked threads sitting completely blocked with no state change at all compared with livelocked threads remaining actively running and constantly changing state while still making no real progress](../images/livelock/1788720913378-845514039.png)

> **Interview Tip**
> 
> If asked to distinguish livelock from deadlock the sharpest answer centers on this exact activity difference since both fail to progress but only livelock keeps the CPU and thread state genuinely busy the entire time.

---

## 3. A Concrete Retry Backoff Livelock

A classic livelock happens when two threads each detect a conflict back off and retry at exactly the same interval every single time so they keep colliding with each other on every single retry attempt indefinitely.

![Two threads each backing off after detecting a conflict and retrying at the exact same interval, causing them to collide again on every single retry attempt indefinitely](../images/livelock/1788720913990-252568578.png)

**java**

```java
// a livelock prone retry pattern
while (!tryAcquireBothLocks()) {
    releaseAnyHeldLock();
    sleep(100); // both threads retry at the exact same fixed interval
}
```

*Both threads backing off for the exact same fixed duration which causes them to collide again on every retry attempt*

---

## 4. Fixing Livelock With Random Backoff

Introducing a small amount of random jitter into each thread's retry delay breaks the synchronized collision pattern since the threads no longer retry at the exact same moment every single time and one of them eventually gets through cleanly.

![Two threads each backing off a different random amount rather than the exact same fixed interval, which breaks the synchronized collision pattern so one of them eventually succeeds](../images/livelock/1788720914592-427958364.png)

**java**

```java
while (!tryAcquireBothLocks()) {
    releaseAnyHeldLock();
    sleep(50 + random.nextInt(100)); // randomized backoff breaks the synchronized collision
}
```

*Randomizing the backoff interval so the two threads no longer collide on every single retry attempt*

---

## 5. Fixing Livelock With A Polite Retreat Rule

An alternative fix assigns a fixed priority or identifier to each thread and has only the lower priority thread back off whenever a conflict is detected. This guarantees the higher priority thread always eventually gets through without contest.

![The thread with the lower priority or identifier consistently yielding whenever a conflict is detected while the thread with the higher priority or identifier proceeds without contest](../images/livelock/1788720915175-413258346.png)

**java**

```java
if (myId < otherThreadId) {
    releaseAnyHeldLock();
    retryLater();
} else {
    proceedWithWork();
}
```

*Only the thread with the lower identifier ever backs off which guarantees the other thread always eventually gets through*

---

## 6. The Classic Dining Philosophers Livelock Variant

A well known variant of the dining philosophers problem covered in full detail in the interview problems section of this course has every philosopher pick up their left fork simultaneously then notice their right fork is unavailable and put the left fork back down together. This exact same synchronized pattern repeats forever without a single philosopher ever actually eating.

This variant is a textbook livelock rather than a deadlock precisely because every philosopher remains fully active the entire time constantly picking up and putting down forks while genuinely making zero progress toward the actual goal of eating.

---

## 7. Combining Backoff With Lock Ordering

A robust solution to a multi lock scenario often layers consistent lock ordering covered in the deadlock topic underneath a timed try lock as a safety net and uses randomized backoff only for the rare case where the ordering itself was not fully enforceable across an entire codebase.

**java**

```java
if (lockA.tryLock(100 + random.nextInt(50), TimeUnit.MILLISECONDS)) {
    try {
        if (lockB.tryLock(100 + random.nextInt(50), TimeUnit.MILLISECONDS)) {
            try { doWork(); } finally { lockB.unlock(); }
        }
    } finally {
        lockA.unlock();
    }
}
```

*Combining a timed try lock with randomized jitter as a defense in depth measure alongside consistent lock ordering*

---

## 8. Active Waiting Versus Passive Waiting

A livelocked thread is engaged in what is sometimes called active waiting where it repeatedly performs real work such as checking a condition or retrying an operation. This contrasts with the passive waiting a blocked or sleeping thread performs while genuinely idle.

> **Coming Later**
> 
> This active versus passive waiting distinction is exactly why livelock consumes real CPU resources the entire time it persists while a deadlock once it occurs consumes almost none at all.

---

## 9. Logging State Transitions To Catch A Livelock

Since a thread dump alone cannot reveal a livelock logging every state transition a suspected thread makes along with a timestamp lets an engineer spot the exact repeating pattern directly such as the same three states cycling every few milliseconds indefinitely.

**java**

```java
log.debug("thread {} transitioning from {} to {} at {}", threadId, oldState, newState, System.nanoTime());
```

*Logging every state transition with a timestamp so a repeating livelock pattern becomes visible directly in the logs rather than remaining invisible in a simple thread dump*

---

## 10. Livelock In Deadlock Avoidance Code Itself

Ironically code specifically written to avoid deadlock by backing off and releasing locks whenever a conflict is detected is precisely the kind of code most prone to accidentally introducing livelock instead if that backoff logic is not designed carefully.

---

## 11. Livelock In Retry Heavy Distributed Systems

Two services each retrying a failed call to the other in perfect lockstep can form a livelock at the scale of an entire distributed system. This is exactly why exponential backoff combined with random jitter has become such a standard pattern in modern distributed system design.

---

## 12. Livelock Versus Starvation

Livelock and starvation both describe a lack of progress but through different mechanisms. Livelock involves active mutual interference between threads while starvation covered in the very next topic of this section involves one thread being perpetually denied a resource by other threads that need not even be aware of it.

---

## 13. Detecting A Suspected Livelock

Since livelocked threads remain fully active they will not appear blocked in a thread dump the way a deadlock would. This makes livelock considerably harder to spot through static diagnostics alone and usually requires observing the actual sequence of state changes over time instead.

---

## 14. Real World Example Optimistic Concurrency Retries

An optimistic concurrency control scheme where a transaction retries after detecting a conflicting concurrent update can livelock under heavy contention if every retrying transaction keeps colliding with every other retrying transaction at the same rate.

---

## 15. Real World Example Network Collision Handling

Classic Ethernet collision handling faced this exact problem decades ago which is precisely why the standard includes randomized exponential backoff after a detected collision rather than a fixed retry interval that would collide again immediately.

---

## 16. Real World Example Two Microservices Politely Retrying

Two microservices each configured to retry a failed call to the other after exactly the same fixed delay can form a livelock across an entire distributed system. This is exactly why production retry libraries build randomized jitter in by default rather than leaving it as an opt in extra.

---

## 17. Real World Example A Lock Free Retry Loop Under Contention

A lock free compare and swap retry loop covered in the atomics topics throughout this course can theoretically livelock under extremely heavy contention if every competing thread keeps invalidating every other thread's attempt. This is why some lock free algorithms include a backoff step of their own.

---

## 18. Common Mistakes Engineers Make

- Writing conflict backoff logic that retries at the exact same fixed interval on every attempt
- Assuming a system is healthy simply because every thread appears active with no thread reporting as blocked
- Fixing a suspected deadlock by adding a naive retry loop that accidentally introduces livelock instead
- Forgetting to add randomized jitter to a distributed retry strategy and risking a synchronized collision pattern
- Implementing a polite fork picking philosopher without ever considering the exact synchronized livelock variant covered in this topic
- Debugging a suspected livelock by only capturing one single thread dump instead of observing state transitions over time

---

## 19. A Short Checklist Before Shipping Retry Or Backoff Logic

1. Confirm every retry delay includes genuine randomness rather than a single fixed interval
2. Confirm a suspected hang is actually a deadlock rather than an active livelock before choosing a fix
3. Log state transitions with timestamps for any code path prone to repeated conflict driven retries
4. Test conflict heavy code under real contention rather than only under a single threaded happy path

---

## 20. Why Interviewers Test This

This topic checks whether a candidate can distinguish livelock from deadlock precisely rather than treating every lack of progress as the same underlying problem with the same underlying fix.

A strong candidate can explain why randomized backoff specifically fixes livelock and can point to a concrete real world example such as Ethernet collision handling.

---

## 21. How To Explain This Cleanly In An Interview

1. Define livelock as threads remaining active and changing state in response to each other with no real progress
2. Explain that livelock differs from deadlock since livelocked threads stay busy rather than freezing completely
3. Recommend randomized backoff or a fixed priority retreat rule as the two standard fixes
4. Mention that livelock is harder to detect through a thread dump since livelocked threads never appear blocked

---

## 22. Common Misconceptions

- Livelock does not mean threads are blocked and instead means they stay fully active without real progress
- A thread dump showing every thread as active does not prove the system is healthy and livelock could still be occurring
- Randomized backoff is not merely a performance optimization and is a genuine correctness fix for livelock
- Livelock and starvation are not the same problem despite both describing a lack of progress

---

## 23. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What is the key difference between livelock and deadlock
2. Why does adding random jitter to a retry backoff fix a livelock
3. Why is livelock harder to detect through a thread dump than deadlock
4. How does a fixed priority retreat rule prevent livelock without needing any randomness at all
5. Why is the synchronized fork picking dining philosophers variant a livelock rather than a deadlock
6. Why might a lock free compare and swap retry loop theoretically livelock under extremely heavy contention

Compare your reasoning against the active waiting versus passive waiting distinction covered earlier in this topic.

> 💡 **Self Check**
> 
> If you can explain why a thread dump alone cannot reveal a livelock the way it can reveal a deadlock you have genuinely internalized this topic.

---

## 24. Key Terminology Recap

- Livelock occurs when threads remain active and change state in response to each other without real progress
- Livelock differs from deadlock since livelocked threads stay busy rather than freezing completely
- Randomized backoff breaks a synchronized collision pattern that would otherwise repeat on every retry
- A fixed priority retreat rule guarantees one thread always eventually proceeds without contest
- Active waiting describes a livelocked thread's continued real work while passive waiting describes a blocked thread's genuine idleness

---

## 25. Key Takeaway

1. Livelock is an active failure to progress that looks nothing like a frozen deadlock in a thread dump
2. Randomized backoff and fixed priority retreat rules are the two standard practical fixes
3. Code written specifically to avoid deadlock is ironically one of the most common places livelock accidentally appears
4. Logging state transitions with timestamps is often the only reliable way to actually confirm a suspected livelock
5. The next topic covers starvation which shares livelock's lack of progress through a genuinely different mechanism
