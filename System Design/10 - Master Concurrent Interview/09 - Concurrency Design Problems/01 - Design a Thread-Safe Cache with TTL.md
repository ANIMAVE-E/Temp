# Design a Thread-Safe Cache with TTL

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/design-a-thread-safe-cache-with-ttl

*A thread safe cache with a time to live requirement is one of the most commonly asked system design style concurrency interview questions precisely because it forces you to combine nearly every technique covered across this entire course into one coherent design. It needs the fine grained locking covered earlier in this course careful reasoning about expiration timing and a decision about whether to clean up expired entries lazily or proactively.*

---

## 1. Clarifying The Requirements First

Before writing any code a strong candidate clarifies exactly what correctness means here. Multiple threads must be able to read and write the cache concurrently without corrupting it. Every entry carries its own time to live after which it must never be returned to a reader even if it still physically sits in memory.

![A thread safe cache with TTL needing to support concurrent reads and writes from many threads automatic expiration after a configured time to live and a guarantee that expired entries are never returned to readers even if they still exist in memory](../images/design-a-thread-safe-cache-with-ttl/1788726970659-192557307.png)

> 💡 **Definition**
> 
> This design problem asks for a cache that allows concurrent reads and writes while automatically expiring entries after a time to live period. The core tension is balancing high concurrency with correctly enforcing that expiration guarantee.

---

## 2. Choosing The Locking Strategy

A cache is overwhelmingly read heavy in most real applications which makes the reader writer pattern covered earlier in this course a natural fit. Splitting the cache into multiple independently locked segments as covered in the coarse versus fine grained locking topic further reduces contention under heavy concurrent access.

**java**

```java
class TtlCache<K, V> {
    private final Map<K, Entry<V>> store = new ConcurrentHashMap<>();
    private final long ttlMillis;

    void put(K key, V value) {
        store.put(key, new Entry<>(value, System.currentTimeMillis() + ttlMillis));
    }

    Optional<V> get(K key) {
        Entry<V> entry = store.get(key);
        if (entry == null || entry.expiresAt < System.currentTimeMillis()) {
            return Optional.empty();
        }
        return Optional.of(entry.value);
    }
}
```

*A ConcurrentHashMap already provides the fine grained locking this design needs internally. This lets the cache focus its own logic purely on correctly enforcing the TTL expiration check*

---

## 3. The Read Path Enforcing Expiration

Every read must check the entry's stored expiration timestamp against the current time before returning it. An entry found to be expired must be treated exactly like a cache miss regardless of whether it has been physically removed from the underlying storage yet.

![A get call acquiring the appropriate read access on the underlying segment and checking whether the entrys TTL has already passed. It treats the entry as a cache miss if expired or returns the still valid cached value if not](../images/design-a-thread-safe-cache-with-ttl/1788726971611-835756707.png)

---

## 4. Lazy Versus Active Expiration

Lazy expiration only checks an entry's timestamp when it is actually read. This keeps overhead low but lets expired entries linger in memory until someone happens to read them again. Active expiration runs a background thread that periodically sweeps the cache removing anything past its TTL. This reclaims memory more promptly at the cost of running an additional thread.

![Lazy expiration checking the timestamp only when an entry is read keeping overhead low but letting stale entries linger in memory compared against active expiration sweeping the cache on a background timer to reclaim memory more promptly at the cost of an additional thread](../images/design-a-thread-safe-cache-with-ttl/1788726972311-162610746.png)

| Aspect | Lazy Expiration | Active Expiration |
|---|---|---|
| Overhead per read | One timestamp check | Same one timestamp check |
| Memory reclamation | Only when an expired key is read again | Reclaimed promptly on a fixed schedule |
| Additional infrastructure | None required | A background sweeping thread |

---

## 5. Why Most Real Implementations Combine Both Strategies

A production cache commonly applies lazy expiration on every read as the primary correctness guarantee while also running a lightweight periodic background sweep purely to reclaim memory from entries that were never read again after expiring. This gets the low overhead of lazy checking with the bounded memory growth active expiration provides.

> **Interview Tip**
> 
> Proposing this hybrid approach unprompted and explaining exactly why each half exists namely correctness from lazy checking and memory bounding from the sweep is a strong signal in this specific design interview.

---

## 6. Handling Concurrent Writes To The Same Key

Two threads writing to the exact same key at nearly the same time should not corrupt the entry or leave it in some inconsistent partial state. Using an atomic map operation such as ConcurrentHashMap's put method rather than a manual read modify write sequence avoids this exact race.

---

## 7. Scaling Considerations Beyond A Single Process

A cache shared across multiple application instances rather than living inside a single process needs a distributed cache like Redis instead of an in memory data structure. At that point TTL enforcement shifts to that external system's own expiration mechanism rather than this design's local logic.

---

## 8. Common Mistakes Engineers Make On This Problem

- Forgetting to check TTL on every read and only removing expired entries during the background sweep
- Using a single global lock for the entire cache instead of relying on a concurrent map's internal fine grained locking
- Performing a non atomic read modify write sequence for updates instead of an atomic map operation
- Assuming an in memory design automatically scales to multiple application instances without further changes

---

## 9. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can combine locking strategy choices correctness reasoning about time based expiration and a memory management tradeoff into one coherent design rather than treating each concern in isolation.

---

## 10. How To Explain Your Design Cleanly In An Interview

1. Clarify the exact correctness requirement around never returning an expired entry
2. Justify choosing a concurrent map or a reader writer lock based on the expected read to write ratio
3. Propose the hybrid lazy plus active expiration strategy and explain what each half actually guarantees
4. Mention how the design would need to change for a distributed multi instance deployment

---

## 11. Common Misconceptions

- A cache without any expiration enforcement on read is not actually correct even if a background sweep exists
- ConcurrentHashMap alone does not automatically implement TTL since that logic must be layered on top explicitly
- Active expiration alone without a read time check can still return a technically expired entry between sweep cycles
- This design does not need a single global lock since a concurrent map already provides safe fine grained access

---

## 12. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why must every read check the entrys TTL rather than relying purely on the background sweep
2. What specific tradeoff does lazy expiration make compared against active expiration
3. Why does using a concurrent map avoid the need for a manual global lock in this design
4. How would this design need to change to work across multiple application instances

> 💡 **Self Check**
> 
> If you can explain exactly why a hybrid lazy plus active expiration strategy is often the right choice you have genuinely internalized this design problem.

---

## 13. Key Takeaway

1. A thread safe TTL cache combines fine grained locking with correct time based expiration enforcement
2. Lazy expiration on read guarantees correctness while an optional background sweep bounds memory growth
3. An atomic map operation avoids the race a manual read modify write update would introduce
4. The next topic covers a thread safe rate limiter which applies similar concurrency ideas to a different constraint
