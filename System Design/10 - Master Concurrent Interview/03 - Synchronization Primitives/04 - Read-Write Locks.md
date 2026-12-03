# Read-Write Locks

*Master Concurrent Interview › Synchronization Primitives*

Source: https://algorithmxlr8.io/concurrency/read-write-locks

*Picture a popular reference book sitting on a library table where a dozen people can flip through their own copy and read it at the exact same time with zero conflict between them yet the moment someone needs to actually rewrite a page every single reader has to close their copy and step back first. A plain mutex would treat every single person touching that book identically whether they only wanted to read it or actually needed to change it and would force readers to wait behind other readers for no real reason at all. A read write lock exists precisely to recognize that reading and writing are fundamentally different operations with different safety requirements. This topic covers exactly how that distinction is implemented and where it genuinely helps.*

---

## 1. The Problem A Plain Mutex Cannot Solve Efficiently

A plain mutex covered in an earlier topic allows exactly one thread inside its protected region at any time regardless of whether that thread only intends to read shared data or actually intends to change it.

For a workload where reads vastly outnumber writes this is needlessly restrictive since two threads simply reading the same unchanged data at the same time can never actually conflict with each other at all.

---

## 2. What A Read Write Lock Is

A read write lock exposes two separate locking modes. Many threads may hold the read lock simultaneously as long as no thread holds the write lock. Exactly one thread may hold the write lock and only once every reader has released the read lock first.

![Multiple readers reading the exact same reference book simultaneously with no conflict at all while a writer needing to actually change the book must wait for every reader to finish first](../images/read-write-locks/1788718580918-663576460.png)

> 💡 **Definition**
> 
> A read write lock allows any number of readers to hold shared access simultaneously while guaranteeing a writer always obtains fully exclusive access with no readers or other writers present at all.

---

## 3. The Two Lock States

At any given moment a read write lock sits in exactly one of two states. Either some number of readers hold the read lock together or exactly one writer holds the write lock completely alone with nobody else present.

![A read write lock allowing many readers to hold the read lock together at once while only ever allowing exactly one writer to hold the write lock completely alone](../images/read-write-locks/1788718582148-596511778.png)

---

## 4. A Basic Usage Example

**java**

```java
ReadWriteLock rwLock = new ReentrantReadWriteLock();

void read() {
    rwLock.readLock().lock();
    try {
        useSharedData();
    } finally {
        rwLock.readLock().unlock();
    }
}

void write() {
    rwLock.writeLock().lock();
    try {
        modifySharedData();
    } finally {
        rwLock.writeLock().unlock();
    }
}
```

*Reader threads sharing concurrent access through the read lock while a writer thread requires the fully exclusive write lock*

---

## 5. Why This Actually Improves Throughput

Under a workload dominated by reads with only occasional writes many reader threads can now make progress at the exact same time instead of queuing up behind each other the way a plain mutex would force them to. This can produce a dramatic real world throughput improvement.

---

## 6. The Writer Starvation Risk

A naive read write lock implementation that always lets a newly arriving reader join existing readers can starve a waiting writer indefinitely if new readers keep arriving fast enough to always overlap with each other.

![A writer waiting for the lock while new readers keep arriving and overlapping with each other so the writer never actually finds a gap free of readers to acquire the lock](../images/read-write-locks/1788718582786-59493452.png)

---

## 7. Writer Preference As The Standard Fix

Most production read write lock implementations adopt a writer preference policy where any newly arriving reader must wait behind an already waiting writer rather than being allowed to jump ahead of it. This guarantees the writer eventually gets its turn.

![A writer already waiting for the lock causing any newly arriving reader to wait behind that writer rather than joining existing readers, which guarantees the writer eventually gets a turn](../images/read-write-locks/1788718583515-102061457.png)

> **Interview Tip**
> 
> If asked how a read write lock avoids starving writers the correct answer centers on this writer preference policy rather than assuming fairness happens automatically.

---

## 8. Read Write Locks Are Not Reentrant The Same Way A Mutex Is

A thread already holding the write lock can typically reacquire the read lock without deadlocking itself since a writer already has exclusive access. A thread holding only the read lock generally cannot upgrade directly to the write lock without releasing the read lock first.

---

## 9. Why Upgrading Directly Is Dangerous

If two reader threads both tried to upgrade to the write lock at the same time while still holding their own read locks neither one could ever proceed since each would be waiting on the other to release a read lock first. That produces an immediate deadlock.

**java**

```java
// unsafe attempt to upgrade directly
rwLock.readLock().lock();
// ... still holding the read lock here
rwLock.writeLock().lock(); // can deadlock against another reader doing the exact same thing
```

*Attempting to upgrade from a read lock straight to a write lock while still holding the read lock, which risks deadlocking against another reader doing the same thing*

---

## 10. The Safe Way To Upgrade

The safe pattern releases the read lock completely before acquiring the write lock. It accepts that another thread might modify the data in the brief gap between the two and rechecks any assumptions afterward if that matters for correctness.

**java**

```java
rwLock.readLock().lock();
rwLock.readLock().unlock();
rwLock.writeLock().lock();
try {
    modifySharedData();
} finally {
    rwLock.writeLock().unlock();
}
```

*Releasing the read lock completely before acquiring the write lock rather than attempting an unsafe direct upgrade*

---

## 11. Optimistic Reads For Even Better Throughput

Some implementations such as Java's StampedLock offer an optimistic read mode that reads shared data with no actual lock held at all and afterward validates that no write happened in the meantime. It falls back to a real read lock only if that validation fails.

![Reading a version stamp then reading data with no actual lock held at all and afterward validating the stamp has not changed, falling back to a real read lock and retrying only if that validation fails](../images/read-write-locks/1788718584349-701822716.png)

**java**

```java
StampedLock lock = new StampedLock();
long stamp = lock.tryOptimisticRead();
int value = sharedValue;
if (!lock.validate(stamp)) {
    stamp = lock.readLock();
    try {
        value = sharedValue;
    } finally {
        lock.unlockRead(stamp);
    }
}
```

*An optimistic read that avoids any actual locking overhead in the common case where no concurrent write happens to interfere*

---

## 12. Read Write Locks Across The Languages Covered In This Course

| Language | Read Write Lock Tool | Notable Detail |
|---|---|---|
| Java | ReentrantReadWriteLock and StampedLock | StampedLock additionally offers an optimistic read mode |
| C++ | std::shared_mutex | Readers use shared_lock while writers use unique_lock |
| C# | ReaderWriterLockSlim | Supports upgradeable read locks through a dedicated mode |
| Go | sync.RWMutex | RLock and RUnlock for readers alongside Lock and Unlock for writers |

---

## 13. Upgradeable Read Locks

Some implementations such as C sharp's ReaderWriterLockSlim offer a dedicated upgradeable read lock mode specifically designed to be safely promoted to a write lock later without the deadlock risk a plain read lock upgrade attempt carries.

**csharp**

```csharp
rwLock.EnterUpgradeableReadLock();
try {
    if (needsUpdate) {
        rwLock.EnterWriteLock();
        try { performUpdate(); } finally { rwLock.ExitWriteLock(); }
    }
} finally {
    rwLock.ExitUpgradeableReadLock();
}
```

*An upgradeable read lock specifically designed to be safely promoted to a write lock without the deadlock risk a plain read lock carries*

> **Practical Note**
> 
> Only one thread may hold the upgradeable read lock at a time even though ordinary read locks can still be held by many other threads simultaneously alongside it.

---

## 14. Recursive Read Locking Pitfalls

A thread that acquires the read lock recursively while a writer is already waiting can deadlock itself under a writer preference policy since the inner acquisition attempt waits behind the writer while the writer in turn waits for the outer read lock this same thread already holds to release.

> **Interview Tip**
> 
> This exact recursive read locking deadlock is a favorite follow up question once a candidate has already correctly explained writer preference.

---

## 15. Read Write Locks And Cache Line Contention

Even read only access to a read write lock still requires updating an internal reader count. This means a read write lock under extremely heavy read contention can itself become a source of cache line bouncing across cores exactly like the false sharing problem covered in the C plus plus atomic topic.

This is precisely why some high performance systems reach for read copy update style techniques instead of a traditional read write lock once contention on the lock itself becomes the actual bottleneck.

---

## 16. A Brief Introduction To Read Copy Update

Read copy update commonly abbreviated RCU is a specialized technique used heavily inside operating system kernels that lets readers proceed with absolutely no locking overhead at all by having writers publish an entirely new version of a data structure rather than modifying the existing one in place.

> **Coming Later**
> 
> Read copy update is a genuinely advanced technique whose full mechanics go well beyond this course but is worth recognizing by name for interview purposes.

---

## 17. Benchmarking Read Write Locks Against A Plain Mutex

Measuring the exact same workload under a plain mutex and then under a read write lock at several different read to write ratios makes the actual crossover point concrete rather than theoretical since the benefit of a read write lock genuinely does depend on how read heavy the real workload actually is.

---

## 18. When A Read Write Lock Is Not Worth The Complexity

A workload with frequent writes relative to reads or an extremely short critical section often performs just as well or even better with a plain mutex since the extra bookkeeping a read write lock requires internally can outweigh its benefit when contention between readers is rare anyway.

---

## 19. Real World Example A Configuration Cache

A configuration object read constantly by many request handling threads but only occasionally reloaded by an administrative thread is the textbook read write lock use case covered in nearly every language section throughout this course.

---

## 20. Real World Example An In Memory Index

A search index queried far more often than it is rebuilt benefits significantly from letting many concurrent queries proceed together while a rare rebuild still gets fully exclusive access to swap in new data safely.

---

## 21. Real World Example A Feature Flag Service

A feature flag service read on nearly every single incoming request but updated only rarely by an operator is another textbook read write lock candidate matching the exact same access pattern covered throughout this topic.

---

## 22. Common Mistakes Engineers Make

- Reaching for a read write lock on a workload with frequent writes where a plain mutex would perform just as well
- Attempting to upgrade directly from a read lock to a write lock while still holding the read lock
- Assuming a naive implementation prevents writer starvation without confirming it actually applies a writer preference policy
- Forgetting that an optimistic read still requires validating the stamp before trusting the value it read
- Recursively reacquiring a read lock without realizing a waiting writer under writer preference can deadlock that pattern
- Adopting a read write lock under contention so heavy that the lock's own internal bookkeeping becomes the real bottleneck

---

## 23. A Short Checklist Before Choosing A Read Write Lock

1. Confirm the workload is genuinely read heavy rather than assuming it based on a rough guess
2. Confirm the chosen implementation actually applies a writer preference policy against starvation
3. Avoid any code path that attempts to upgrade a plain read lock directly to a write lock
4. Benchmark against a plain mutex at the actual expected read to write ratio before committing to the extra complexity

---

## 24. Why Interviewers Test This

This topic checks whether a candidate can recognize a read heavy workload as a candidate for a read write lock rather than defaulting to a plain mutex for every single scenario regardless of its actual access pattern.

A strong candidate can explain precisely why attempting to upgrade a read lock directly to a write lock risks deadlock and can describe the safe alternative.

---

## 25. How To Explain This Cleanly In An Interview

1. Define a read write lock as allowing many concurrent readers or exactly one exclusive writer
2. Explain that writer preference prevents a continuous stream of readers from starving a waiting writer
3. Explain why upgrading directly from a read lock to a write lock risks deadlocking against another reader
4. Recommend a read write lock specifically for workloads where reads vastly outnumber writes

---

## 26. Common Misconceptions

- A read write lock is not automatically faster than a plain mutex for every workload regardless of its read write ratio
- A thread holding only a read lock cannot safely upgrade directly to a write lock without releasing the read lock first
- Not every read write lock implementation prevents writer starvation without an explicit writer preference policy
- An optimistic read is not automatically correct and still requires validating its stamp before trusting the result

---

## 27. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why can many readers safely hold a read write lock at the same time while only one writer ever can
2. How does writer preference prevent a continuous stream of readers from starving a waiting writer
3. Why is directly upgrading from a read lock to a write lock dangerous
4. When would a plain mutex actually be a better choice than a read write lock

> 💡 **Self Check**
> 
> If you can explain the writer starvation problem and its fix without looking either one up you have genuinely internalized this topic.

---

## 28. Key Terminology Recap

- A read write lock allows many concurrent readers or exactly one fully exclusive writer
- Writer preference makes newly arriving readers wait behind an already waiting writer to prevent starvation
- Upgrading directly from a read lock to a write lock risks deadlock and should be done by releasing first
- An optimistic read avoids locking entirely in the common case and validates afterward that no write interfered

---

## 29. Key Takeaway

1. A read write lock improves throughput specifically for workloads where reads vastly outnumber writes
2. Writer preference is the standard mechanism that prevents a continuous stream of readers from starving a writer
3. Safely upgrading from a read lock to a write lock requires releasing the read lock completely first
4. A plain mutex often remains the simpler and equally effective choice for write heavy or short critical sections
