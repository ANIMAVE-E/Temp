# Starvation

*Master Concurrent Interview › Concurrency Challenges*

Source: https://algorithmxlr8.io/concurrency/starvation

*Picture a single checkout line at a busy store where the cashier always serves whoever has the fewest items in their cart first. A customer with a completely full cart keeps getting passed over again and again by a steady stream of people buying just one or two items. Even though the line keeps moving and everyone else checks out fine that one customer with the full cart could realistically stand there forever. Nothing about this scenario is broken in the way a deadlock is broken. Every other thread in the system is making perfectly healthy progress. One specific thread is simply being perpetually denied its turn and this exact selective unfairness is what this topic calls starvation.*

---

## 1. What Starvation Is

Starvation occurs when a specific thread is perpetually denied access to a resource it needs because other threads keep being given priority over it even though the system as a whole continues making progress normally.

![A low priority thread waiting for a shared resource while a steady stream of higher priority threads keeps arriving and getting served first, leaving the original waiting thread perpetually passed over](../images/starvation/1788721511775-835156216.png)

> 💡 **Definition**
> 
> Starvation occurs when a thread is perpetually denied a resource it needs because other threads repeatedly receive priority over it even while the overall system continues making healthy progress.

---

## 2. Why This Is Not Deadlock

In a deadlock every thread involved in the cycle is completely blocked and the entire group makes zero progress together. In starvation the rest of the system continues functioning perfectly normally while exactly one specific thread never gets its turn.

![Every thread involved in a deadlock being completely blocked together compared with starvation where other threads make progress normally while exactly one specific thread never gets its turn](../images/starvation/1788721514385-213874578.png)

---

## 3. Why This Is Not Livelock Either

A livelocked thread stays active but makes no progress because it is actively interfering with another thread that is also stuck. A starved thread is not interfering with anyone. It is simply and repeatedly being skipped over by an otherwise perfectly functioning scheduling or priority mechanism.

---

## 4. A Concrete Priority Based Example

**java**

```java
// a naive priority based scheduler
while (true) {
    Task next = pickHighestPriorityAvailableTask();
    execute(next);
}
// a continuous stream of high priority tasks can starve any low priority task indefinitely
```

*A naive priority scheduler where a continuous stream of higher priority tasks can starve a lower priority task indefinitely since it is never the highest priority option available*

---

## 5. Unfair Locks As A Source Of Starvation

An unfair lock implementation lets any newly arriving thread grab a freed lock immediately rather than requiring it to wait behind threads that arrived earlier. This can theoretically let a specific thread wait indefinitely if new arrivals keep winning the race against it.

![An unfair implementation letting new arrivals keep grabbing a resource ahead of an original waiter which never gets a turn compared with a fair implementation where every arrival joins the back of the queue](../images/starvation/1788721513003-82293809.png)

---

## 6. Fair Locks As The Standard Fix

A fair lock implementation covered in the ReentrantLock topic of the Java section grants access strictly in arrival order which guarantees that no thread can ever be skipped over indefinitely by later arrivals regardless of how the timing happens to work out.

**java**

```java
ReentrantLock fairLock = new ReentrantLock(true);
```

*Requesting strict first come first served ordering which directly prevents the starvation risk an unfair lock could otherwise introduce*

---

## 7. The Real Cost Of Fairness

Fair locking prevents starvation but typically reduces overall throughput since it prevents the runtime from simply handing a lock to whichever thread happens to already be running. This is exactly why fairness is an opt in choice rather than what most implementations enable automatically.

---

## 8. Aging As An Alternative Fix

Aging gradually increases a waiting thread's effective priority the longer it waits which guarantees that even the lowest priority thread will eventually outrank every newer arrival and finally get its turn.

![A thread's effective priority being gradually increased the longer it waits until it eventually outranks every newer arrival and finally gets served](../images/starvation/1788721513720-859515204.png)

---

## 9. Aging In Real Operating System Schedulers

Most real operating system process schedulers use some form of aging internally specifically to prevent a low priority background process from starving forever behind a constant stream of higher priority foreground work.

---

## 10. Starvation From Coarse Grained Locking

A single coarse lock protecting far more code than necessary can starve threads that only need a small unrelated piece of that protected region since they must wait behind every other thread touching any part of that same overly broad lock regardless of actual relevance.

---

## 11. Starvation In Reader Writer Systems

The writer starvation problem covered in the read write locks topic earlier in this course is itself a specific and very common form of starvation where a continuous stream of overlapping readers can starve a waiting writer indefinitely without a writer preference policy in place.

> **Interview Tip**
> 
> If asked for a concrete real world example of starvation the reader writer starvation scenario is one of the strongest and most commonly referenced answers available.

---

## 12. Shortest Job First Scheduling And Starvation

A shortest job first CPU scheduler always picks the queued task with the smallest estimated runtime next which minimizes average waiting time overall but can starve a genuinely long running task indefinitely if shorter tasks keep arriving faster than it can ever be scheduled.

This is the exact same opening checkout line scenario from this topic expressed as a formal scheduling algorithm. It is a classic textbook example specifically because it demonstrates that an algorithm can be provably optimal on average while still starving a specific unlucky task completely.

---

## 13. How The Linux Completely Fair Scheduler Addresses This

Modern Linux uses a completely fair scheduler that tracks how much virtual runtime each process has actually accumulated and always favors whichever process has received the least CPU time so far. This structurally prevents the kind of indefinite starvation a naive shortest job first approach would risk.

---

## 14. Thread Priority Starvation Revisited

The thread priority topic covered in the Java creating threads section of this course already hinted at this exact risk. Relying on thread priority alone without any fairness mechanism underneath it can genuinely starve a low priority thread if higher priority threads never stop arriving.

**java**

```java
Thread lowPriority = new Thread(backgroundTask);
lowPriority.setPriority(Thread.MIN_PRIORITY);
lowPriority.start();
// a constant stream of MAX_PRIORITY threads can starve this thread indefinitely on some platforms
```

*A low priority thread that a constant stream of maximum priority threads could theoretically starve depending on how the underlying platform actually honors that priority hint*

---

## 15. Starvation Versus The Thundering Herd Problem

The thundering herd problem where releasing one resource wakes every single waiting thread only for all but one to immediately go back to waiting is a related but distinct inefficiency. It can actually make starvation worse in practice by adding extra overhead to every failed wakeup attempt.

---

## 16. A Comparison Of Starvation Fixes

| Fix | Mechanism | Tradeoff |
|---|---|---|
| Fair Locking | Grants access strictly in arrival order | Reduces throughput compared with an unfair default |
| Aging | Gradually raises a waiting thread's effective priority | Adds bookkeeping overhead to track wait duration |
| Fine Grained Locking | Shrinks the protected region so unrelated waiters are unaffected | Adds design and implementation complexity |

---

## 17. Detecting Starvation In Production

Starvation is notoriously difficult to spot from a single snapshot such as a thread dump since a starved thread simply appears to be waiting normally at that exact moment. Confirming genuine starvation requires observing that same specific thread waiting far longer than every comparable thread over an extended period.

---

## 18. Real World Example A Low Priority Background Job

A low priority background cleanup job sharing a thread pool with a constant stream of high priority user facing requests can starve indefinitely without some form of dedicated resource reservation or aging applied specifically to protect it.

---

## 19. Real World Example An Unfair Connection Pool

A connection pool that hands out freed connections to whichever thread happens to request one first rather than the thread that has been waiting longest can starve a specific caller indefinitely under sustained heavy load.

---

## 20. Real World Example A Long Running Analytics Query

A single long running analytics query sharing a database with a constant stream of quick lookups is a direct real world instance of the shortest job first starvation risk covered earlier in this topic.

---

## 21. Common Mistakes Engineers Make

- Assuming a system is healthy simply because most threads are making normal progress without checking every thread
- Using an unfair lock or scheduler in a scenario where one specific thread genuinely must never be skipped indefinitely
- Sizing a lock's protected region far more broadly than necessary and starving unrelated waiting threads
- Confusing starvation with deadlock or livelock despite each one having a genuinely distinct underlying mechanism
- Relying purely on thread priority as if it were a fairness guarantee rather than only a scheduling hint
- Assuming an average optimal scheduling algorithm such as shortest job first is automatically fair to every task

---

## 22. A Short Checklist Before Shipping Priority Or Queue Based Code

1. Confirm whether any specific thread or task genuinely must never be skipped indefinitely
2. Choose fair locking or aging specifically wherever that guarantee is actually required
3. Monitor individual wait times per thread rather than only aggregate system throughput
4. Avoid relying on raw thread priority alone as a substitute for an actual fairness mechanism

---

## 23. Why Interviewers Test This

This topic checks whether a candidate can distinguish starvation from deadlock and livelock precisely and can name at least one concrete practical fix such as fair locking or aging rather than treating every lack of progress identically.

A strong candidate can point to the reader writer starvation scenario as a concrete example they already understand deeply from earlier in this course.

---

## 24. How To Explain This Cleanly In An Interview

1. Define starvation as one specific thread being perpetually denied a resource while the rest of the system progresses normally
2. Distinguish starvation from deadlock by noting only one thread is affected rather than an entire blocked group
3. Recommend fair locking or aging as the two standard practical fixes
4. Reference reader writer starvation as a concrete real example already covered in this course

---

## 25. Common Misconceptions

- Starvation does not mean the whole system is broken and the rest of the system typically continues progressing normally
- Starvation is not the same problem as deadlock or livelock despite all three describing some kind of lack of progress
- Fair locking does not come free and typically trades away some raw throughput in exchange for its ordering guarantee
- A single thread dump snapshot cannot confirm starvation and requires observing the same thread over an extended period

---

## 26. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. How does starvation differ from deadlock in terms of which threads are actually affected
2. How does starvation differ from livelock in terms of what the affected thread is actually doing
3. How does a fair lock prevent the starvation an unfair lock could otherwise allow
4. How does aging guarantee a low priority thread eventually gets its turn

> 💡 **Self Check**
> 
> If you can explain why a single thread dump cannot confirm starvation on its own you have genuinely internalized this topic.

---

## 27. Key Terminology Recap

- Starvation occurs when one specific thread is perpetually denied a resource while the system otherwise progresses
- An unfair lock can theoretically starve a thread by always letting newer arrivals win instead
- A fair lock prevents starvation by granting access strictly in arrival order
- Aging gradually increases a waiting thread's effective priority until it eventually gets its turn

---

## 28. How Operating Systems Defend Against Starvation

Most production schedulers do not rely purely on priority order. A technique called aging gradually increases the effective priority of a thread the longer it waits eventually forcing even a low priority thread to the front of the queue regardless of how many higher priority threads keep arriving.

![An operating system scheduler choosing a fairness policy such as aging which gradually raises a waiting threads priority the longer it waits or round robin which gives every thread an equal time slice regardless of priority](../images/starvation/1788757523530-930768570.png)

**java**

```java
// conceptual aging boost applied periodically by a scheduler
void ageWaitingThreads() {
    for (Thread t : waitingQueue) {
        t.effectivePriority += AGING_INCREMENT;
    }
}
```

*A simplified aging mechanism periodically boosting every waiting threads effective priority so an indefinitely waiting thread eventually becomes the highest priority thread in the queue*

---

## 29. Real World Example A Customer Support Queue

A support queue that always serves premium customers first can leave a regular customer waiting indefinitely if premium customers keep arriving faster than the queue can drain. This is the exact same starvation shape expressed as a business process rather than a scheduler.

![A fast lane queue continuously receiving new priority customers while a regular customer waiting in the slow lane never actually gets served. This illustrates starvation outside a purely technical scheduling context](../images/starvation/1788757524483-650392046.png)

> **Interview Tip**
> 
> Connecting starvation to a real world queueing example like this one signals that you understand the concept beyond the narrow context of thread schedulers alone.

---

## 30. Starvation Versus An Ordinary Slow Response

An ordinary slow response eventually completes given enough time. Genuine starvation has no such guarantee at all since the waiting thread could remain stuck indefinitely under an unlucky but entirely plausible pattern of arrivals from higher priority threads.

---

## 31. Detecting Starvation In A Running System

- Watch for a specific low priority task or thread whose completion time grows without bound under load
- Check whether a fairness mechanism such as aging is actually enabled in the scheduler configuration
- Confirm the starved thread is genuinely still runnable rather than blocked on something else entirely

---

## 32. Key Takeaway

1. Starvation affects one specific thread rather than an entire group the way deadlock and livelock both do
2. Fair locking and aging are the two standard practical fixes with fair locking trading away some throughput
3. Reader writer starvation covered earlier in this course is a concrete and commonly referenced real example
4. The next topic covers lost signals and spurious wakeups which round out this section's classic failure modes
