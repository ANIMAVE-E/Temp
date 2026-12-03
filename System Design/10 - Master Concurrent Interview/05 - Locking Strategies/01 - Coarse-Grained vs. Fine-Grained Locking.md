# Coarse-Grained vs. Fine-Grained Locking

*Master Concurrent Interview › Locking Strategies*

Source: https://algorithmxlr8.io/concurrency/coarse-grained-vs-fine-grained-locking

*Picture a single shared bathroom key for an entire office floor compared against giving every single room its own separate key. The one shared key is simple to manage since there is exactly one object to track but it means only one person on the entire floor can be inside any room at any moment even if fifty rooms sit completely empty. Separate keys for every room let unrelated people work independently at the same time but now the office has fifty keys to track and a much higher chance that two people fight over the exact same room by coincidence. Locking strategy in concurrent programming faces this exact tradeoff and it is called coarse grained versus fine grained locking.*

---

## 1. What Coarse Grained Locking Means

Coarse grained locking protects a large section of code or a large shared data structure with a single lock. Every thread touching any part of that structure must acquire that one same lock regardless of which specific part it actually needs.

![One single lock guarding an entire data structure where a thread wanting bucket one and a thread wanting bucket nine both must wait for the exact same whole lock even though they need completely unrelated parts of it](../images/coarse-grained-vs-fine-grained-locking/1788722679963-266053590.png)

> 💡 **Definition**
> 
> Coarse grained locking uses one single lock to protect an entire data structure or code section. Every thread touching any part of it must wait on that same lock regardless of which specific part it actually needs.

---

## 2. What Fine Grained Locking Means

Fine grained locking splits a large shared data structure into smaller independent pieces and gives each piece its own separate lock. Threads working on genuinely different pieces can then run fully in parallel without ever blocking each other at all.

![Bucket one having its own lock that thread one acquires and bucket nine having its own separate lock that thread two acquires. Both threads run fully in parallel since they never touch the same lock](../images/coarse-grained-vs-fine-grained-locking/1788722680880-642016555.png)

**java**

```java
// coarse grained, one lock for the entire map
synchronized (wholeMapLock) {
    map.put(key, value);
}

// fine grained, one lock per bucket
Lock bucketLock = locks[hash(key) % locks.length];
bucketLock.lock();
try {
    buckets[hash(key) % buckets.length].put(key, value);
} finally {
    bucketLock.unlock();
}
```

*The same put operation implemented with one shared lock for the whole map compared against a separate lock chosen based on which bucket the key actually falls into*

---

## 3. The Spectrum Between The Two Extremes

Coarse grained and fine grained locking are really two ends of a spectrum rather than a strict binary choice. Segmented locking where a structure is divided into a moderate number of independent regions is a common middle ground used heavily in real production systems.

![A spectrum running from coarse grained locking with one big lock through segmented locking as a middle ground toward fine grained locking with many small locks. These are degrees of the same underlying tradeoff rather than a strict binary choice](../images/coarse-grained-vs-fine-grained-locking/1788722681579-475485516.png)

---

## 4. The Real Tradeoff Behind This Decision

Coarse grained locking is simpler to reason about and far less likely to introduce a subtle bug since there is only one lock involved anywhere. Fine grained locking allows much higher throughput under contention since unrelated threads stop blocking each other but it multiplies the number of moving parts a developer must keep correct.

| Aspect | Coarse Grained Locking | Fine Grained Locking |
|---|---|---|
| Implementation complexity | Simple with one lock to reason about | Higher with many locks to coordinate |
| Throughput under contention | Lower since threads serialize heavily | Higher since unrelated work runs in parallel |
| Deadlock risk | Very low with a single lock | Higher as the number of locks grows |

---

## 5. Real World Example ConcurrentHashMap

Java's ConcurrentHashMap internally divides its storage into multiple independent segments or bucket groups each guarded by its own lock rather than locking the entire map for every single operation. This lets unrelated keys be read and written concurrently by different threads without contention.

![A concurrent hash map internally divided into multiple segments or bucket groups each with its own separate lock. This allows unrelated keys to be accessed concurrently by different threads without contention](../images/coarse-grained-vs-fine-grained-locking/1788722682196-690158656.png)

> **Interview Tip**
> 
> Mentioning ConcurrentHashMap's internal segmented locking by name is one of the strongest concrete examples available when explaining fine grained locking in an interview.

---

## 6. Why More Locks Increase Deadlock Risk

Every additional independent lock introduced into a system creates another opportunity for two threads to acquire multiple locks in inconsistent order. A coarse grained design with only one lock structurally cannot deadlock against itself at all while a fine grained design must actively enforce a consistent lock ordering everywhere.

![More individual locks in a system creating a higher risk of a lock ordering mistake somewhere which can lead to a deadlock that would have been structurally impossible under a single coarse grained lock](../images/coarse-grained-vs-fine-grained-locking/1788722682845-140275230.png)

---

## 7. When Coarse Grained Locking Is Actually The Right Choice

A data structure that sees relatively light concurrent access or where correctness and simplicity matter far more than raw throughput is often better served by a single coarse grained lock. Introducing fine grained locking purely for its own sake adds real complexity cost without a matching real world benefit in that situation.

---

## 8. When Fine Grained Locking Earns Its Complexity

A data structure under heavy concurrent load from many independent threads working on genuinely unrelated parts of it is where fine grained locking pays for its added complexity. A cache or a hash map accessed by dozens of threads simultaneously is a textbook case where segmenting the locks meaningfully improves real throughput.

---

## 9. Locking Granularity Across The Languages Covered In This Course

Java exposes this choice directly through synchronized blocks versus structures like ConcurrentHashMap. C plus plus developers commonly build fine grained locking manually using an array of std mutex objects. C sharp offers ConcurrentDictionary with similar internal segmentation. Go developers often reach for sharded maps guarded by an array of sync.Mutex values for the same reason.

---

## 10. A Practical Migration Path

A common real world pattern starts a new system with simple coarse grained locking for correctness and only migrates specific hot spots to fine grained locking once profiling actually reveals that lock as a genuine bottleneck. Optimizing lock granularity before measuring real contention often wastes effort on a part of the system that was never actually a problem.

- Start with a single coarse grained lock for simplicity and correctness
- Measure real contention under realistic load using profiling tools
- Identify the specific lock actually causing measurable throughput loss
- Split only that specific lock into a finer grained scheme rather than redesigning the entire system

---

## 11. Common Mistakes Engineers Make

- Introducing fine grained locking prematurely before measuring whether contention is actually a real problem
- Failing to establish a consistent lock ordering once a design uses more than one independent lock
- Assuming finer grained locking always improves performance regardless of the actual access pattern
- Splitting a lock into pieces that do not correspond to how threads actually access the data in practice

---

## 12. Why Interviewers Test This

This topic checks whether a candidate can articulate a genuine tradeoff rather than assuming more granularity is automatically better. It also tests whether a candidate knows a concrete real world example such as ConcurrentHashMap.

---

## 13. How To Explain This Cleanly In An Interview

1. Define coarse grained locking as one lock protecting an entire structure and fine grained locking as many smaller locks protecting independent pieces of it
2. State that fine grained locking increases throughput under contention at the cost of added complexity and deadlock risk
3. Mention ConcurrentHashMap as a concrete real world example of fine grained segmented locking
4. Explain that the right choice depends on measured contention rather than a fixed rule

---

## 14. Common Misconceptions

- Fine grained locking is not automatically faster since the coordination overhead can outweigh the benefit under light load
- A single coarse grained lock is not automatically a design flaw since it is often the correct simple choice
- More locks does not mean more safety since it actually increases the surface area for a deadlock
- Segmenting a lock incorrectly along the wrong boundary can leave contention just as high as a single coarse lock

---

## 15. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What is the core tradeoff between coarse grained and fine grained locking
2. Why does ConcurrentHashMap use multiple internal locks instead of one single lock for the whole map
3. Why does introducing more independent locks increase the risk of a deadlock
4. When would a single coarse grained lock genuinely be the better engineering choice

> 💡 **Self Check**
> 
> If you can explain why fine grained locking should follow measured contention rather than precede it you have genuinely internalized this topic.

---

## 16. Key Terminology Recap

- Coarse grained locking protects an entire structure with a single lock
- Fine grained locking splits a structure into independent pieces each guarded by its own lock
- Segmented locking is a common middle ground between these two extremes
- Lock granularity decisions should be driven by measured contention rather than assumption

---

## 17. Key Takeaway

1. Coarse grained locking trades throughput for simplicity while fine grained locking trades simplicity for throughput
2. ConcurrentHashMap is the standard real world example of fine grained segmented locking done well
3. More independent locks raises deadlock risk which must be managed through consistent lock ordering
4. The next topic covers reentrant locks which solve a completely different problem around a thread reacquiring a lock it already holds
