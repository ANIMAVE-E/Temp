# Reader-Writer Pattern

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/reader-writer-pattern

*Picture a public reference library where any number of visitors can sit and read the exact same encyclopedia at the same time without ever disturbing each other. The moment a librarian needs to actually update an entry in that encyclopedia everyone else must step away until that single edit is finished. Reading never conflicts with other reading. Writing conflicts with absolutely everything. The reader writer pattern captures this exact asymmetry directly in how it structures locking.*

---

## 1. The Waste A Single Exclusive Lock Creates

Guarding shared data with one ordinary exclusive lock forces every reader to wait its turn exactly like a writer would even though multiple readers could safely run at the exact same time without ever actually conflicting with each other.

![Three separate readers all forced to share one single exclusive lock which serializes them one at a time even though none of them would ever actually conflict with each other while only reading](../images/reader-writer-pattern/1788724357020-39489502.png)

> 💡 **Definition**
> 
> The reader writer pattern allows multiple readers to access shared data concurrently while ensuring writers get exclusive access. Reads never block other reads while a write blocks every reader and every other writer.

---

## 2. How A Read Write Lock Actually Works

A read write lock exposes two separate lock modes on the same underlying data. Any number of threads can hold the read lock simultaneously. Only one thread at a time can hold the write lock and it cannot be held alongside any active read lock either.

![Three readers all sharing one read lock and running fully in parallel contrasted against a writer needing the exclusive write lock which gives it the data entirely to itself with no readers active at the same time](../images/reader-writer-pattern/1788724357927-883802421.png)

**java**

```java
ReadWriteLock rwLock = new ReentrantReadWriteLock();

// any number of readers run this concurrently
rwLock.readLock().lock();
try {
    return sharedData.get(key);
} finally {
    rwLock.readLock().unlock();
}

// only one writer at a time, excludes all readers too
rwLock.writeLock().lock();
try {
    sharedData.put(key, value);
} finally {
    rwLock.writeLock().unlock();
}
```

*A read write lock letting many readers proceed concurrently through the read lock while a writer requires the exclusive write lock that blocks every reader and every other writer*

---

## 3. Why This Fits Read Heavy Workloads So Well

A workload where reads vastly outnumber writes benefits enormously from this pattern since the vast majority of access never actually blocks anything at all. A workload with roughly equal reads and writes sees far less benefit since writers still end up serializing against every other operation.

| Workload Shape | Single Exclusive Lock | Read Write Lock |
|---|---|---|
| Mostly reads | Readers needlessly serialize against each other | Readers run fully in parallel |
| Roughly equal reads and writes | Simple and reasonably effective | Modest benefit at best |
| Mostly writes | Simple and reasonably effective | Extra overhead with little real benefit |

---

## 4. The Writer Starvation Risk This Pattern Introduces

A constant stream of new readers arriving one after another can keep the active reader count above zero indefinitely. This means a waiting writer using a naive read write lock implementation could theoretically starve forever waiting for that count to reach zero.

![A constant stream of new readers keeping the active reader count from ever actually reaching zero. This leaves a waiting writer stuck starving indefinitely under a naive read write lock implementation](../images/reader-writer-pattern/1788724358557-508337786.png)

> **Interview Tip**
> 
> Mentioning writer starvation unprompted when discussing read write locks signals a genuinely deeper understanding beyond just knowing that readers can run in parallel.

---

## 5. The Standard Fix A Fair Ordering Policy

Most production grade read write lock implementations including Java's ReentrantReadWriteLock support an optional fair ordering mode. Once a writer starts waiting new readers arriving after it must also wait their turn. This guarantees the writer eventually gets its exclusive turn rather than starving indefinitely.

![A writer already waiting causing new readers that arrive afterward to also wait their turn. This guarantees that writer eventually gets its exclusive turn rather than being starved indefinitely by a continuous stream of readers](../images/reader-writer-pattern/1788724359157-27951527.png)

**java**

```java
ReadWriteLock fairLock = new ReentrantReadWriteLock(true); // fair mode enabled
```

*Enabling fair ordering on a read write lock so a waiting writer cannot be starved indefinitely by a continuous stream of new readers*

---

## 6. Reader Writer Locking Across The Languages Covered In This Course

Java's ReentrantReadWriteLock and the newer StampedLock both provide this capability directly. C plus plus offers std shared_mutex with lock_shared for readers and lock for writers. C sharp provides ReaderWriterLockSlim. Go's sync package offers RWMutex with RLock for readers and Lock for writers.

---

## 7. Real World Example A Shared Configuration Store

An application configuration object read constantly by request handling threads but updated only rarely by an administrative action is a textbook fit for this pattern. The overwhelming majority of access is reads that can all run fully in parallel with essentially no contention.

---

## 8. Real World Example An In Memory Cache With Occasional Refresh

A cache holding computed results that many threads read frequently while a background job periodically recomputes and refreshes it benefits from the exact same reader writer structure. This lets cache reads proceed without ever blocking on each other.

---

## 9. Common Mistakes Engineers Make

- Applying a read write lock to a workload with roughly equal reads and writes where it offers little real benefit
- Forgetting to enable fair ordering in a scenario where writer starvation would actually be a real problem
- Holding the read lock far longer than necessary which unnecessarily delays an eventually waiting writer
- Assuming a read write lock is always faster than a single exclusive lock regardless of the actual workload shape

---

## 10. Why Interviewers Test This

This topic checks whether a candidate can match a locking strategy to the actual shape of a workload rather than defaulting to one lock type universally. It also reveals whether a candidate is aware of the writer starvation risk and its standard fix.

---

## 11. How To Explain This Cleanly In An Interview

1. Define the reader writer pattern as allowing concurrent reads while writes remain fully exclusive
2. State that this pattern fits read heavy workloads far better than workloads with frequent writes
3. Explain the writer starvation risk that a naive implementation can introduce
4. Mention fair ordering as the standard fix that prevents that starvation from happening

---

## 12. Common Misconceptions

- A read write lock is not automatically faster than a single exclusive lock for every workload shape
- Multiple readers holding the read lock simultaneously does not mean the write lock can be held alongside them
- Fair ordering is not the default behavior in every read write lock implementation and often must be explicitly enabled
- This pattern does not eliminate contention entirely since writers still fully serialize against everything else

---

## 13. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does a single exclusive lock waste potential concurrency in a read heavy workload
2. What exactly can happen to a waiting writer under a naive read write lock implementation
3. How does fair ordering fix the writer starvation risk this pattern can introduce
4. For what kind of workload shape does a read write lock actually offer little real benefit

> 💡 **Self Check**
> 
> If you can explain exactly why a workload with frequent writes gains little from a read write lock you have genuinely internalized this topic.

---

## 14. Key Terminology Recap

- The reader writer pattern allows many concurrent readers while keeping writes fully exclusive
- A read heavy workload benefits far more from this pattern than a write heavy workload does
- A naive implementation can starve a waiting writer under a continuous stream of new readers
- Fair ordering is the standard fix that guarantees a waiting writer eventually gets its turn

---

## 15. Key Takeaway

1. The reader writer pattern trades a single exclusive lock for far higher concurrency under read heavy access
2. This benefit depends entirely on the actual ratio of reads to writes in the real workload
3. Writer starvation is a genuine risk that fair ordering directly addresses
4. The next topic covers the future promise pattern which structures how asynchronous results get requested and retrieved
