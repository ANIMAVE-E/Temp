# Design Concurrent HashMap

*Master Concurrent Interview › Concurrent Data Structures*

Source: https://algorithmxlr8.io/concurrency/design-concurrent-hashmap

*Building your own thread safe hash map from scratch forces you to confront every tradeoff Java's ConcurrentHashMap already made internally. Those tradeoffs include fine grained locking instead of one global lock careful handling of a resize happening while other threads keep reading and writing and choosing exactly what consistency guarantee a read actually gets during a concurrent write. This design problem asks you to build that structure yourself using the fine grained locking and atomic techniques covered across this course.*

---

## 1. Why A Single Global Lock Is The Wrong Starting Point

Guarding every single get and put call with one shared lock is exactly the coarse grained locking anti pattern covered earlier in this course. It serializes every operation regardless of which specific key each thread is actually touching which throws away nearly all potential concurrency.

---

## 2. Segmenting The Map Into Independently Locked Buckets

Dividing the underlying bucket array into several independently locked segments follows the fine grained locking technique covered earlier in this course. It lets threads operating on keys that hash into different segments proceed fully in parallel with zero contention between them.

![The overall hash map divided into three separate bucket groups each guarded by its own independent lock. This lets operations on keys hashing into different groups run fully in parallel without any contention between them](../images/design-concurrent-hashmap/1788728341671-116178138.png)

**java**

```java
class SegmentedMap<K, V> {
    private final Object[] locks;
    private final Node<K, V>[] buckets;

    void put(K key, V value) {
        int idx = hash(key) % buckets.length;
        synchronized (locks[idx % locks.length]) {
            insertOrReplace(buckets, idx, key, value);
        }
    }
}
```

*A single lock per group of buckets rather than one global lock. This lets keys that hash into different groups be inserted concurrently with zero contention between unrelated groups*

---

## 3. Handling A Bucket Chain Under Concurrency

Multiple keys hashing to the exact same bucket form a chain of nodes at that single slot. Inserting into or searching through that chain must happen entirely while holding the specific lock guarding that bucket since two threads touching the same chain without that lock could corrupt its internal pointers.

![A single bucket slot holding a chain of three separate entry nodes that all hashed to the exact same position. This requires the lock guarding that specific bucket to be held for any insertion or search through that chain](../images/design-concurrent-hashmap/1788728343169-896351891.png)

---

## 4. The Real Challenge Resizing While Threads Are Active

Once the map grows past a certain load factor the underlying array needs to grow and every existing entry needs to be rehashed into the new larger array. Doing this while other threads are actively reading and writing is the single hardest part of this entire design.

![An underlying array too small for the current load requiring a resize that allocates a larger array and rehashes every entry while other threads keep reading and writing concurrently. The resize must not lose or corrupt anything they touch](../images/design-concurrent-hashmap/1788728342536-355880768.png)

> **Interview Tip**
> 
> Explicitly naming resize as the hardest part of this design and describing at least one concrete strategy for handling it rather than glossing over it is exactly what distinguishes a strong answer on this specific problem.

---

## 5. A Strategy For Safe Concurrent Resizing

One common strategy has a resizing thread progressively move entries from the old array into the new one bucket by bucket still under each bucket's own lock. Every read or write during that transition checks both the old and new arrays until the transfer for that specific bucket has actually completed.

**java**

```java
// during a resize, a lookup checks both tables for the specific bucket in transition
V get(K key) {
    int idx = hash(key) % newBuckets.length;
    if (isTransferred(idx)) {
        return search(newBuckets, idx, key);
    }
    return search(oldBuckets, hash(key) % oldBuckets.length, key);
}
```

*A lookup during an active resize checking whether its specific bucket has already been transferred to the new array. It falls back to the old array for any bucket not yet moved*

---

## 6. Choosing What Consistency A Read Actually Gets

A read that happens concurrently with a write to a different key should never need to wait at all under a properly segmented design. A read on the exact same key currently being written needs an explicit decision. Does it block until the write finishes or does it return a possibly stale value read without any lock at all.

| Aspect | Blocking Read | Weakly Consistent Read |
|---|---|---|
| Guarantee | Always reflects the latest completed write | May reflect a slightly stale value |
| Throughput under contention | Lower since reads wait on writes | Higher since reads never block |
| Real world example | A strict lock based map | Java's actual ConcurrentHashMap iteration behavior |

---

## 7. Why Real ConcurrentHashMap Chooses Weak Consistency

Java's actual ConcurrentHashMap deliberately allows iteration to reflect a map state that existed at some point during the iteration rather than guaranteeing a perfectly frozen snapshot. This trades strict consistency for dramatically better throughput under heavy concurrent access.

---

## 8. Common Mistakes Engineers Make On This Problem

- Using one single global lock instead of segmenting the bucket array into independently locked groups
- Forgetting that a resize happening concurrently with active reads and writes needs an explicit transition strategy
- Modifying a bucket's chain without holding that bucket's specific lock
- Assuming every read must always block on a concurrent write rather than deciding on a deliberate consistency tradeoff

---

## 9. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate understands the internal mechanics behind a structure they likely already use daily and whether they can reason through the genuinely hard resize under concurrency challenge rather than only handling the simple get and put scenario.

---

## 10. How To Explain Your Design Cleanly In An Interview

1. Describe segmenting the bucket array into independently locked groups as the core fine grained locking strategy
2. Explain why a global lock would throw away nearly all potential concurrency
3. Walk through a concrete strategy for handling a resize while reads and writes remain active
4. State explicitly whether your design chooses blocking reads or a weaker eventually consistent read

---

## 11. Common Misconceptions

- A concurrent hash map is not simply a regular hash map wrapped in one synchronized block
- Segmenting the bucket array does not eliminate the need for careful handling of a concurrent resize
- Weak read consistency is not a bug in real implementations since it is a deliberate throughput tradeoff
- A bucket chain still needs its own lock protection even inside an otherwise well segmented design

---

## 12. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does segmenting the bucket array into independent locks outperform a single global lock
2. What makes resizing while reads and writes remain active the hardest part of this design
3. How does checking both the old and new arrays during a transfer keep lookups correct mid resize
4. Why does real ConcurrentHashMap choose weak read consistency over strict blocking reads

> 💡 **Self Check**
> 
> If you can explain exactly why resize is the hardest part of this design and describe one concrete strategy for it you have genuinely internalized this design problem.

---

## 13. Key Takeaway

1. Segmenting the bucket array into independently locked groups is the core fine grained locking strategy here
2. Resizing while reads and writes remain active is the genuinely hard part requiring an explicit transition strategy
3. Real world concurrent maps deliberately trade strict consistency for higher throughput under heavy access
4. The next topic covers a thread safe blocking queue which applies similar bounded capacity ideas from earlier in this course
