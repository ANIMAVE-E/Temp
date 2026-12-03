# Readers-Writers Problem

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/synchronization-problems-readers-writers-problem

*This problem returns to the exact reader writer asymmetry covered earlier in the concurrency patterns section but frames it as a classic hands on interview exercise where you implement the counting logic yourself rather than simply reaching for a language's built in read write lock. Multiple reader threads and writer threads must access shared data such that readers can share access freely among themselves while writers require complete exclusivity from every other thread.*

---

## 1. Understanding The Problem

Any number of reader threads may safely access the shared data at the same time since reading never conflicts with other reading. A writer thread needs exclusive access with no readers and no other writer active at all while it modifies that shared data.

> 💡 **Definition**
> 
> This problem requires multiple reader and writer threads to access shared data such that readers can share access concurrently while writers require exclusivity. It is the manual implementation version of the reader writer pattern covered earlier in this course.

---

## 2. The Classic First Reader Last Reader Approach

A shared reader count tracks how many readers currently hold access. The very first reader to arrive acquires the underlying write lock on behalf of every reader that follows it. Every later reader simply increments that shared count without touching the write lock at all. The last reader to leave decrements the count back down and only then releases the write lock.

![The first reader acquiring the underlying write lock on its way in while later readers simply increment a shared reader count. The last reader leaving decrements that count back to zero before finally releasing the write lock](../images/synchronization-problems-readers-writers-problem/1788725834064-496886074.png)

**java**

```java
class ReadWriteLockManual {
    private int readerCount = 0;
    private final Object countLock = new Object();
    private final Lock writeLock = new ReentrantLock();

    public void acquireRead() {
        synchronized (countLock) {
            readerCount++;
            if (readerCount == 1) writeLock.lock();
        }
    }

    public void releaseRead() {
        synchronized (countLock) {
            readerCount--;
            if (readerCount == 0) writeLock.unlock();
        }
    }

    public void acquireWrite() { writeLock.lock(); }
    public void releaseWrite() { writeLock.unlock(); }
}
```

*The first reader acquiring the shared write lock on behalf of every reader that follows and the last reader releasing it. This lets any number of readers overlap freely while a writer still gets full exclusivity*

---

## 3. Why This Exact Structure Prevents Writer Interference

Since the underlying write lock stays held for the entire span between the first reader arriving and the last reader leaving a writer attempting to acquire that same lock during that span correctly blocks until every current reader has actually finished.

---

## 4. The Writer Starvation Risk This Naive Version Introduces

A continuous stream of new readers arriving one after another can keep the shared reader count from ever actually reaching zero. A writer waiting on the underlying lock in this naive version can therefore starve indefinitely exactly like the naive read write lock covered earlier in this course.

![A continuous stream of new readers keeping the reader count from ever actually reaching zero. This leaves a waiting writer stuck starving indefinitely under this naive implementation](../images/synchronization-problems-readers-writers-problem/1788725835033-528580986.png)

> **Interview Tip**
> 
> Proactively raising the writer starvation risk without being asked and then proposing the fair ordering fix below is one of the strongest signals you can give in this specific interview question.

---

## 5. The Standard Fix Fair Ordering

Introducing an additional flag or counter tracking whether a writer is currently waiting lets new readers check that flag and wait their own turn once a writer is already in line. This guarantees that writer eventually gets its turn rather than being starved indefinitely.

![A writer beginning to wait causing new readers that arrive afterward to also wait their turn. This guarantees that writer eventually gets its guaranteed turn rather than being starved by a continuous stream of readers](../images/synchronization-problems-readers-writers-problem/1788725835681-76708427.png)

---

## 6. Why This Problem Is Asked Despite A Built In Solution Existing

Nearly every mainstream language provides a ready made read write lock as covered earlier in this course. This problem specifically asks candidates to implement the underlying counting mechanism by hand to verify they actually understand what that built in construct does internally rather than treating it as an opaque black box.

---

## 7. Common Mistakes Engineers Make On This Problem

- Forgetting to guard the shared reader count itself with its own separate lock which creates a race on the count
- Only having the first reader acquire the write lock but forgetting the last reader must release it
- Ignoring writer starvation entirely and treating the naive version as a complete solution
- Reaching immediately for a language's built in read write lock without being able to explain how it works underneath

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate genuinely understands the mechanics behind a read write lock rather than only knowing how to call one. It also naturally opens into a follow up discussion about writer starvation and fairness.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. Describe the first reader last reader approach for acquiring and releasing the underlying write lock
2. Explain why the shared reader count itself needs its own separate lock to update safely
3. Proactively raise the writer starvation risk in the naive version before being asked about it
4. Propose the fair ordering fix that makes new readers wait once a writer is already waiting

---

## 10. Common Misconceptions

- This problem is not solved correctly by simply wrapping every read and write in the exact same single lock
- The reader count itself is shared mutable state that still needs its own protection from concurrent access
- A correct solution for many readers does not automatically also solve writer starvation without an explicit fairness mechanism
- This problem is not purely academic since it mirrors the exact internal logic real read write lock implementations use

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does only the first reader need to acquire the underlying write lock
2. Why does the shared reader count itself need its own separate lock
3. What causes writer starvation in the naive version of this solution
4. How does a fair ordering flag prevent that writer starvation from happening

> 💡 **Self Check**
> 
> If you can explain exactly why only the first and last reader touch the underlying write lock you have genuinely internalized this problem.

---

## 12. Read Preferring Versus Write Preferring Solutions

The naive counting solution covered earlier is what is formally called a read preferring solution since it always lets a new reader join if the resource is not actively being written.

![A read preferring design where a new reader is always allowed to join as long as no writer currently holds the resource. This can leave a waiting writer starving under a continuous stream of readers](../images/synchronization-problems-readers-writers-problem/1788759757807-386585337.png)

---

## 13. A Write Preferring Alternative

A write preferring design flips the priority entirely by blocking new readers the moment any writer is waiting so writers are never starved.

![A write preferring design blocking new readers the moment any writer is waiting so writers are never starved though this can now leave readers waiting under a continuous stream of writers instead](../images/synchronization-problems-readers-writers-problem/1788759758696-24542540.png)

This tradeoff simply moves the starvation risk from one side to the other rather than eliminating it. This is exactly why a genuinely fair solution needs a strict arrival order rather than favoring either side outright.

---

## 14. A Fair Solution Using A Single Ticket Based Queue

A fully fair solution processes both readers and writers strictly in arrival order using one shared ticket counter similar to the ticket dispenser fairness problem covered earlier in this section.

**java**

```java
class FairReadWriteLock {
    private int ticketsIssued = 0;
    private int nowServing = 0;
    private final Object lock = new Object();

    int takeTicket() {
        synchronized (lock) { return ticketsIssued++; }
    }

    void waitForTurn(int myTicket) throws InterruptedException {
        synchronized (lock) {
            while (nowServing != myTicket) lock.wait();
        }
    }
}
```

*A ticket based fair ordering mechanism processing both readers and writers strictly in the order they actually arrived. This eliminates the starvation risk either read preferring or write preferring designs introduce*

---

## 15. Why Strict Fairness Comes At A Throughput Cost

A strictly fair solution forces readers to wait behind an earlier arriving writer even when several readers could otherwise run concurrently right away.

This tradeoff sacrifices some potential parallelism specifically to guarantee no participant of either kind ever starves indefinitely.

---

## 16. Comparing All Three Approaches Side By Side

| Approach | Starvation Risk | Throughput Under Heavy Reads |
|---|---|---|
| Read preferring | Writers can starve | Highest since readers rarely wait |
| Write preferring | Readers can starve | Lower since readers wait behind writers |
| Strictly fair | Neither starves | Moderate since strict arrival order limits some parallelism |

---

## 17. Which Approach Real Systems Actually Choose

Java's ReentrantReadWriteLock defaults to a form of write preferring behavior but offers an explicit fair mode that behaves closer to the strictly fair ticket based approach. This lets the caller choose the actual tradeoff explicitly.

---

## 18. Why This Choice Should Be Explicit Rather Than Accidental

A candidate who simply reaches for a read write lock without considering which fairness mode fits the actual workload is missing a genuinely important design decision this problem is meant to surface.

---

## 19. Common Mistakes Engineers Make On This Problem

- Assuming the naive read preferring solution is automatically fair without checking for writer starvation
- Reaching for a fair mode read write lock without understanding the throughput cost that fairness introduces
- Forgetting that the shared reader count itself still needs its own protection under any of these three approaches

---

## 20. Quick Practice Questions

1. What specific starvation risk does a read preferring solution introduce
2. What specific starvation risk does a write preferring solution introduce instead
3. How does a strictly fair ticket based solution address both starvation risks at once
4. What throughput cost does strict fairness pay in exchange for that guarantee

---

## 21. Implementing The Naive Counting Solution In Full

Seeing the complete first reader last reader implementation alongside the fairness discussion ties the two halves of this topic together clearly.

**java**

```java
class ReadWriteLockManual {
    private int readerCount = 0;
    private final Object countLock = new Object();
    private final Lock writeLock = new ReentrantLock();

    void acquireRead() {
        synchronized (countLock) {
            readerCount++;
            if (readerCount == 1) writeLock.lock();
        }
    }

    void releaseRead() {
        synchronized (countLock) {
            readerCount--;
            if (readerCount == 0) writeLock.unlock();
        }
    }
}
```

*The complete naive first reader last reader implementation from earlier in this topic shown here alongside the three fairness variants for direct comparison*

---

## 22. Where Read Preferring Behavior Actually Comes From In This Code

This exact implementation is naturally read preferring since nothing stops a new reader from incrementing the count and joining even while a writer is already waiting.

Adding write preferring or strictly fair behavior on top of this base requires an additional flag or ticket mechanism layered around this same core structure.

---

## 23. Adding Write Preferring Behavior To The Base Implementation

Introducing a waitingWriters counter that new readers check before joining converts this base implementation into a write preferring design with only a small addition.

**java**

```java
void acquireRead() throws InterruptedException {
    synchronized (countLock) {
        while (waitingWriters > 0) countLock.wait();
        readerCount++;
        if (readerCount == 1) writeLock.lock();
    }
}
```

*A small addition making new readers wait whenever a writer is already waiting which converts the base read preferring design into a write preferring one*

---

## 24. Why This Small Change Has A Large Behavioral Impact

A single additional wait condition checked at the very top of the reader entry path is enough to completely flip which side of this problem risks starvation.

This demonstrates how a seemingly minor implementation detail can carry a significant real world fairness consequence.

---

## 25. Real World Example A Configuration Reload Scenario

A service that reads a shared configuration constantly but occasionally needs to reload it from disk is a natural fit for a write preferring design since a pending reload should not be delayed indefinitely by a continuous stream of ordinary reads.

---

## 26. Real World Example A Logging Aggregation Scenario

A logging system where reads are rare administrative queries but writes happen constantly favors thinking about this problem entirely differently since here the writes are actually the dominant frequent operation rather than the rare one.

---

## 27. Why Matching The Fairness Mode To The Actual Workload Matters

- Identify realistically which side reads or writes is more time sensitive in the actual application
- Identify which side is more frequent under typical real world load
- Choose read preferring write preferring or strict fairness based on those two answers together rather than a default habit

---

## 28. Quick Practice Questions On The Full Implementation

1. Why is the base first reader last reader implementation naturally read preferring by default
2. What single addition converts it into a write preferring design
3. Why might a configuration reload scenario favor write preferring behavior specifically
4. Why might a logging aggregation scenario favor a completely different fairness choice

---

## 29. Final Note On This Problem

> **Interview Tip**
> 
> Being able to modify the base implementation live during an interview to demonstrate the write preferring variant rather than only describing it verbally is one of the strongest ways to prove genuine hands on understanding of this problem.

---

## 30. Key Takeaway Revisited

> **Interview Tip**
> 
> Naming all three variants read preferring write preferring and strictly fair by name and explaining the tradeoff each one makes demonstrates a considerably deeper grasp of this problem than describing only the naive counting solution.

---

## 31. Key Takeaway

1. This problem is the manual hand implemented version of the reader writer pattern covered earlier in this course
2. The first reader last reader approach lets any number of readers overlap while still giving writers full exclusivity
3. Writer starvation is a genuine risk in the naive version that a fair ordering flag directly addresses
4. The next topic covers the unisex bathroom problem which applies this exact same exclusivity idea in a different framing
