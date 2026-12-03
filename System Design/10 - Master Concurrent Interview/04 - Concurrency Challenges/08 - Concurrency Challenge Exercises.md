# Concurrency Challenge Exercises

*Master Concurrent Interview › Concurrency Challenges*

Source: https://algorithmxlr8.io/concurrency/concurrency-challenge-exercises

*A working mechanic does not memorize every possible car problem in isolation. They learn to listen to an engine notice a specific rattle or smell or warning light and match it against a mental catalog of known failure patterns before ever touching a wrench. This final topic in the concurrency challenges section works the same way. Rather than introducing one more new failure mode it hands you realistic buggy code snippets and observed symptoms and asks you to diagnose exactly which challenge from deadlock through priority inversion is responsible and then fix it correctly.*

---

## 1. Why Diagnosis Comes Before The Fix

Every challenge covered in this section produces a different observable symptom even though several of them can look similar at first glance. Learning to diagnose the exact challenge correctly before attempting a fix prevents wasted effort spent solving the wrong problem entirely.

![Observing a symptom such as a hang or a wrong result or resource growth then forming a hypothesis about which challenge it matches then verifying that hypothesis with a thread dump or targeted stress test and only then applying the specific fix for that exact challenge](../images/concurrency-challenge-exercises/1788722555386-448428038.png)

---

## 2. A Decision Tree For Diagnosing The Right Challenge

A frozen application with threads permanently blocked on each others locks points toward a deadlock. A frozen application where threads are technically still running but making no real progress points toward a livelock instead. A steadily climbing resource count points toward thread leakage and a single thread that never gets a fair turn points toward starvation or priority inversion.

![A decision tree distinguishing a frozen application caused by a deadlock cycle from one caused by a livelock where threads keep running without progress. It also separates a slowly climbing resource count pointing to thread leakage from a thread that never gets its turn pointing to starvation or priority inversion](../images/concurrency-challenge-exercises/1788722556444-742694887.png)

---

## 3. Exercise One Diagnosing A Classic Deadlock

**java**

```java
// thread one
synchronized (accountA) {
    synchronized (accountB) {
        transfer(accountA, accountB);
    }
}
// thread two running concurrently
synchronized (accountB) {
    synchronized (accountA) {
        transfer(accountB, accountA);
    }
}
```

*Two threads locking two shared accounts in opposite order which is the exact circular wait pattern responsible for a classic deadlock*

This snippet demonstrates a deadlock caused by two threads acquiring the same two locks in opposite order. The fix requires establishing one single global lock ordering that every caller follows consistently regardless of which direction the transfer is happening.

![Two threads originally locking account A then account B and account B then account A being changed so both threads always lock account A then account B in the same order. This eliminates the circular wait condition entirely](../images/concurrency-challenge-exercises/1788722557141-340761853.png)

**java**

```java
// fixed, both threads always lock in the same consistent order
Account first = accountA.id < accountB.id ? accountA : accountB;
Account second = accountA.id < accountB.id ? accountB : accountA;
synchronized (first) {
    synchronized (second) {
        transfer(accountA, accountB);
    }
}
```

*Establishing one single consistent lock ordering based on a stable identifier so no two threads can ever acquire the same two locks in opposite directions*

---

## 4. Exercise Two Diagnosing A Livelock

Two threads that each politely back off and retry the moment they detect the other one is also trying to proceed can end up perfectly synchronized in their retries forever. Neither one ever actually makes progress despite both being fully active the entire time.

- Symptom. Both threads show high CPU usage yet total throughput stays at zero
- Root cause. An identical retry and backoff strategy on both sides keeps them perfectly out of sync with each other
- Fix. Introduce a small random jitter to the backoff delay so the two threads eventually fall out of lockstep

---

## 5. Exercise Three Diagnosing Starvation

A low priority background cleanup thread that never runs because higher priority request handling threads always have work queued ahead of it demonstrates classic starvation. The fix typically involves a fairness mechanism such as a fair lock or a periodic guaranteed time slice reserved specifically for lower priority work.

---

## 6. Exercise Four Diagnosing A Lost Wakeup

**java**

```java
if (!ready) {
    lock.wait(); // gap here, another thread could set ready and notify right now
}
```

*A condition checked outside a continuously held lock. This leaves a gap where a signal sent during that gap is permanently lost*

This snippet is vulnerable to a lost wakeup since the condition check and the wait call are not protected as one atomic sequence under the same lock. The fix requires holding that lock continuously through both the check and the wait call.

---

## 7. Exercise Five Diagnosing A Spurious Wakeup

**java**

```java
synchronized (lock) {
    if (!conditionMet) {
        lock.wait();
    }
}
```

*An if statement guarding a wait call which is unsafe since a spurious wakeup can return control here with conditionMet still not true*

This snippet uses an if statement instead of a while loop around the wait call which leaves it vulnerable to a spurious wakeup. The fix is simply replacing that if statement with a while loop that rechecks the condition after every wakeup.

---

## 8. Exercise Six Diagnosing Thread Leakage

A request handler that spawns a brand new raw thread for every single incoming request with nothing tracking or bounding how many exist at once will accumulate threads without limit under sustained load. The fix requires routing that work through a bounded managed thread pool instead.

---

## 9. Exercise Seven Diagnosing Priority Inversion

A high priority thread that reports occasional unexplained multi second delays while an unrelated medium priority thread appears to be running heavily during those exact windows points toward priority inversion. The fix requires enabling priority inheritance on the specific lock involved.

---

## 10. A General Process For Working Through Any New Snippet

![Reading a buggy snippet carefully line by line then naming the exact concurrency challenge it demonstrates then tracing the specific interleaving that triggers it and finally writing the minimal correct fix for that exact challenge](../images/concurrency-challenge-exercises/1788722558373-131761764.png)

- Identify every shared resource the snippet touches including locks flags counters and queues
- Identify every thread involved and what each one is trying to do with those shared resources
- Look for a pattern matching one of the challenges covered in this section rather than guessing blindly
- Write the smallest possible fix that addresses the actual root cause rather than papering over the symptom

---

## 11. Why Real Interviews Use Exactly This Format

Presenting a short buggy snippet and asking a candidate to diagnose and fix it is one of the most common ways this entire topic area gets tested in real interviews. Practicing this exact diagnose then fix workflow repeatedly is far more valuable than memorizing each challenges definition in isolation.

---

## 12. Common Mistakes When Working Through These Exercises

- Jumping straight to a fix before correctly naming which specific challenge the snippet demonstrates
- Confusing a deadlock with a livelock despite their very different underlying causes
- Assuming every hang is automatically a deadlock without checking whether the threads are actually still running
- Applying a generic synchronized block everywhere as a fix without addressing the actual specific root cause

---

## 13. How To Present Your Diagnosis Cleanly In An Interview

1. State the observed symptom first in plain language before naming the underlying challenge
2. Name the exact challenge you believe is responsible and explain why the symptom matches it specifically
3. Trace through the exact interleaving of threads that produces the failure
4. Present the smallest correct fix and explain why it eliminates the root cause rather than just the symptom

---

## 14. A Comparison Table Across All Seven Challenges

| Challenge | Core Symptom | Standard Fix |
|---|---|---|
| Deadlock | Threads permanently blocked in a lock cycle | Consistent global lock ordering |
| Livelock | Threads active but making no progress | Randomized backoff jitter |
| Starvation | One thread never gets its turn | Fairness mechanism or guaranteed time slice |
| Lost Wakeup | A signal sent before anyone was waiting | Hold the same lock through check and wait |
| Spurious Wakeup | A wait returns with no real signal | While loop instead of an if statement |
| Thread Leakage | Resource usage climbs steadily over time | Bounded managed thread pool |
| Priority Inversion | A high priority thread delayed by a medium priority one | Priority inheritance |

---

## 15. Quick Practice Questions

Try diagnosing each of these before checking the answer against the exercises above.

1. Two threads deadlock over two shared accounts locked in opposite order. What single change fixes this permanently
2. A cleanup thread never runs despite being scheduled repeatedly. Which challenge does this describe
3. An application shows high CPU usage across two threads yet total throughput never moves. Which challenge does this describe
4. A high priority thread occasionally stalls for seconds while a medium priority thread runs heavily. Which challenge does this describe

> 💡 **Self Check**
> 
> If you can correctly name the exact challenge behind a short buggy snippet within a few seconds of reading it you have genuinely internalized this entire section.

---

## 16. Key Takeaway

1. Correctly diagnosing which specific challenge a symptom matches must always come before attempting a fix
2. Deadlock livelock starvation lost wakeups spurious wakeups thread leakage and priority inversion each have a distinct signature
3. A consistent lock ordering random backoff jitter fairness mechanisms while loops bounded pools and priority inheritance are the seven standard fixes
4. The next section moves from these challenges toward locking strategies that help prevent several of them from occurring in the first place
