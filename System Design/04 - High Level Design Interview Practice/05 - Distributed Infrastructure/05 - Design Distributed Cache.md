# Design Distributed Cache

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Hard** · Asked: **High** · Companies: Redis Labs, Memcached, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-distributed-cache

## 1. Problem Statement

Every database, no matter how well tuned, has a ceiling on how many reads per second it can absorb before latency starts creeping up and eventually the whole thing falls over. A distributed cache exists to keep the vast majority of read traffic from ever reaching that database at all, by holding a fast, in-memory copy of the data people actually ask for most often. This is a fundamentally different kind of system than the durable, quorum-replicated key-value store discussed elsewhere in this course: **a cache is allowed to lose data**. If a cache node crashes and its contents vanish, that is a performance problem, a wave of temporary cache misses, not a correctness problem, because the database underneath it still holds the real, durable truth.

That single framing, **speed and availability over durability**, shapes every decision in this design. We are going to build a distributed, horizontally-scalable caching layer that sits in front of a database, supports the classic get, set, and delete operations, evicts data intelligently when it runs low on memory, and stays fast and available even when individual cache nodes fail.

---

## 2. Functional Requirements

- **Get:** retrieve a cached value by key, returning a clear miss if it is not present.
- **Set:** store a value under a key, with an optional time-to-live.
- **Delete:** explicitly remove a key from the cache.
- **Automatic eviction:** when memory fills up, the cache automatically removes entries according to a configurable policy rather than simply rejecting new writes.
- **Horizontal scaling:** the cache cluster can grow by adding nodes without a full outage or a full cold restart.

---

## 3. Non-Functional Requirements

- **Extremely low latency:** a cache hit should take a small fraction of the time a database query would.
- **High availability:** losing a single cache node should degrade performance, not correctness or overall system availability.
- **High throughput per node:** a single cache node should handle a very large number of operations per second, since this is precisely the layer meant to absorb load the database cannot.
- **Predictable memory usage:** the cache should never grow unbounded and should evict gracefully under memory pressure.
- **Staleness tolerance:** the system explicitly accepts that cached data can be briefly out of date in exchange for speed.

| Requirement | Target |
|---|---|
| Get/set latency (p99) | Under 1ms |
| Availability | 99.9% |
| Throughput per node | ~100,000 ops/sec |
| Cache hit ratio (healthy state) | Above 90% |

---

## 4. Clarifying Questions

- Should the cache support only whole-value get and set, or also more complex data structures like lists, sets, or hashes?
- Is a single caching pattern (cache-aside, write-through, or write-back) mandated, or should different callers be able to choose per key or per workload?
- How large can individual values be, and does the cache need to support very large payloads efficiently?
- Should cached data ever be persisted to disk for faster cold starts, or is a fully in-memory, rebuild-from-database model acceptable?
- Is multi-region caching in scope, or is this design limited to a single region?

---

## 5. Assumptions & Constraints

- The cache supports simple key-value get, set, and delete, with values up to a few hundred kilobytes.
- Cache-aside is the default pattern used by application code, with write-through and write-back available as opt-in alternatives for callers with different durability-versus-latency needs.
- The cache is primarily in-memory with no strong persistence guarantee; a full cluster restart is expected to start cold and repopulate from the database over time.
- This design covers a single-region deployment, with multi-region caching noted as a future extension.
- Eviction defaults to LRU, with LFU and TTL-based expiration available as configurable alternatives.

---

## 6. Capacity Estimation

### 6.1 Traffic Estimates

Consider an application with a total read volume of **500,000 requests per second** against its primary data store, and suppose the caching layer achieves a healthy **92 percent hit ratio**. That means 500,000 times 0.92, or **about 460,000 requests per second are served entirely by the cache**, and only 500,000 minus 460,000, roughly **40,000 requests per second actually reach the database**. That difference, an order of magnitude reduction in database load, is the entire economic and performance justification for building this layer in the first place.

![A split showing roughly 92 percent of traffic being cache hits and 8 percent being cache misses](../images/design-distributed-cache/1785229319056-213088130.png)

### 6.2 Memory and Cluster Sizing

If the working set, the data that actually gets accessed frequently enough to be worth caching, is around 200GB, and each cache node comfortably holds 20GB of usable memory after accounting for overhead, then 200GB divided by 20GB per node is **10 nodes needed for a single copy of the working set**, or 20 nodes if running with one replica per shard for fault tolerance.

| Metric | Estimate |
|---|---|
| Total read requests/sec | 500,000 |
| Cache hit ratio | 92% |
| Requests served by cache | ~460,000/sec |
| Requests reaching database | ~40,000/sec |
| Working set size | ~200GB |
| Cluster size (with replication) | ~20 nodes |

---

## 7. High-Level Architecture

A request for cached data first checks a small, local **L1 cache** living in the application process itself, then falls back to the larger, shared **L2 distributed cache cluster**, and only falls all the way through to the database on a genuine full miss. The cluster itself is not one giant cache, it is many smaller shard nodes, each owning a slice of the keyspace via consistent hashing.

![A comprehensive architecture diagram showing an application checking a local L1 cache, falling back to a distributed cache cluster routed through a consistent hash ring across three shards, and falling back further to the source of truth database](../images/design-distributed-cache/1785229321133-442922752.png)

Breaking the client-side and cluster-side responsibilities apart shows how a get or set actually travels from application code to the correct shard, with replication and invalidation happening alongside it.

![A microservices-style zoom showing an application using a cache client library that routes by hash to a shard router, which fans out to three shard nodes, with asynchronous replication to a standby and pub sub invalidation broadcasting to every shard](../images/design-distributed-cache/1785229323519-250906233.png)

Zooming into the cluster itself, it is worth being explicit that this is a real, multi-node cluster with its own replication, not a single cache box.

![A zoomed-in cache cluster topology diagram showing three shards placed around a consistent hash ring, each backed by its own replica](../images/design-distributed-cache/1785229325429-358897497.png)

The two-tier local-plus-shared caching structure deserves its own close look, since it is specifically what defends against the hot-key problem discussed later in this doc.

![A zoomed-in tier diagram showing a small local L1 cache in the application process, falling back to the larger shared L2 distributed cache cluster, falling back further to the source of truth](../images/design-distributed-cache/1785396013930-102369658.png)

---

## 8. Core Components

### 8.1 Cache Client Library

Embedded in every application server, responsible for hashing keys to determine which shard owns them, maintaining connections to the cluster, and implementing the local L1 cache layer.

### 8.2 Cache Shard Node

Holds an in-memory hashmap of keys to values for its portion of the keyspace, plus the bookkeeping structure (discussed in section 10) needed to implement its configured eviction policy efficiently.

### 8.3 Shard Router

Uses consistent hashing to map a key to the shard node responsible for it, the same mechanism used by the distributed key-value store elsewhere in this course, applied here for load distribution rather than durability.

### 8.4 Pub-Sub Invalidator

Broadcasts explicit invalidation messages to every cache layer (including local L1 caches across many application instances) when a piece of cached data needs to be proactively removed rather than waiting for its TTL to expire naturally.

---

## 9. API Design

- get(key) returns the cached value, or a clear miss indicator if not present.
- set(key, value, ttlSeconds) stores a value, with an optional expiration.
- delete(key) explicitly removes a key.
- invalidate(key) broadcasts an explicit invalidation to every layer of the cache, used by the write-through and pub-sub invalidation patterns.

> **Why the API returns an explicit miss rather than null**
> 
> A stored value that happens to be null or empty needs to be distinguishable from "this key was never cached at all," otherwise application code cannot correctly tell the difference between "the cache says this value is genuinely absent" and "the cache simply does not have an opinion, go check the database." An explicit miss indicator, separate from the value itself, avoids that entire class of subtle bug.

---

## 10. Database Design

Internally, each cache node organizes its data as a hashmap for O(1) key lookup, paired with a doubly linked list ordered by recency of access, the classic structure behind an efficient LRU implementation.

![A diagram showing a get operation doing a hashmap lookup and moving the accessed node to the front of the list, and a put operation evicting the tail of the list, the least recently used entry, when the cache is at capacity](../images/design-distributed-cache/1785229329179-391498660.png)

![An entity relationship style diagram showing a cache cluster divided into shards, each shard backed by a replica and hosted on a node](../images/design-distributed-cache/1785229331278-338564607.png)

---

## 11. Data Modeling Decisions

As with the distributed key-value store, **consistent hashing** governs how keys map to shard nodes, so that adding or removing a cache node only requires rebalancing a small fraction of the keyspace rather than a full reshuffle. The important difference in framing here: losing a shard in this system means a temporary wave of cache misses for the keys it owned, not lost data, since the database remains the durable source of truth underneath. That relaxed risk posture is exactly why a cache cluster can run leaner, with less replication overhead, than a database cluster serving the same key space would need.

---

## 12. High-Level Data Flow

### 12.1 Write Flow (Cache-Aside)

![A sequence diagram showing an application setting a key in the cache and the value later being flushed to the database asynchronously](../images/design-distributed-cache/1785229333149-818342673.png)

### 12.2 Read Flow (Cache-Aside)

![A sequence diagram showing an application checking the cache, missing, reading from the database, and populating the cache before returning](../images/design-distributed-cache/1785229334808-427780022.png)

---

## 13. Detailed Workflows

![A worked example sequence diagram: Alice requests a profile page causing a cache miss and database read that populates the cache, and Bob requesting the same profile moments later gets a fast cache hit](../images/design-distributed-cache/1785229336551-985605270.png)

**Alice** opens a profile page that has not been viewed by anyone recently. The application checks the cache, gets a miss, reads the profile from the database, populates the cache with that value, and returns it to Alice, the whole round trip dominated by that one database read. Thirty seconds later, **Bob** opens the exact same profile. This time the cache check is a hit, and the response comes back an order of magnitude faster, with the database never touched at all for Bob's request. That difference, repeated across millions of requests a day for popular content, is the entire value proposition of this layer made concrete.

---

## 14. Caching Strategy

This section is really the heart of the whole design, since caching strategy IS the product here. Three patterns cover the overwhelming majority of real use cases.

### 14.1 Cache-Aside

![A cache-aside pattern diagram showing a read checking the cache, falling back to the database on a miss, and populating the cache afterward](../images/design-distributed-cache/1785396013272-27850905.png)

The application code explicitly checks the cache first and manages populating it on a miss. This is the most common pattern because it is simple and resilient: if the cache is entirely down, reads still work, just slower, falling through to the database every time.

### 14.2 Write-Through

![A write through pattern diagram showing a write going to the cache and then synchronously to the database before acknowledging success](../images/design-distributed-cache/1785229339703-642295617.png)

Every write updates the cache and the database together, synchronously, before returning success. This guarantees the cache is never stale relative to what was just written, at the cost of every write paying the full latency of the database write, not just the cache write.

### 14.3 Write-Back (Write-Behind)

![A write back pattern diagram showing a write hitting the cache immediately and being acknowledged right away, with the database write happening asynchronously later](../images/design-distributed-cache/1785229341313-964708468.png)

A write lands in the cache and is acknowledged to the caller immediately, with the database update happening asynchronously afterward. This is the fastest write path by far, but it carries real durability risk: if the cache node crashes before that asynchronous flush happens, the write is lost entirely, which makes this pattern appropriate only for data where that risk is genuinely acceptable.

### 14.4 Eviction Policies

**LRU (least recently used)** evicts whatever has not been accessed in the longest time, implemented efficiently with the hashmap-plus-linked-list structure from section 10. **LFU (least frequently used)** evicts based on access count rather than recency, which better protects consistently popular items from a temporary burst of unrelated traffic, at the cost of needing to track and maintain frequency counts, more bookkeeping than LRU requires. **TTL-based expiration** removes entries after a fixed time regardless of access pattern, simplest of all, and often layered on top of LRU or LFU rather than used entirely alone.

---

## 15. Message Queues & Async Processing

Write-back's asynchronous flush to the database, and pub-sub invalidation broadcasts across cache layers, are the two genuinely async workloads in this system. Both benefit from a durable queue in front of them so a temporary downstream slowdown (a busy database, a slow cache node) does not directly translate into dropped writes or missed invalidations.

---

## 16. Load Balancing Strategy

![Application servers routed by a shard router to the correct cache shard](../images/design-distributed-cache/1785229342875-18793385.png)

Because every key has exactly one correct shard owner via consistent hashing, "load balancing" here is really about even key distribution across shards (helped by virtual nodes, the same technique used in the distributed key-value store design) rather than arbitrary request routing.

---

## 17. Scaling Strategy

![A flowchart showing a shard being added to the ring once memory utilization crosses a target threshold](../images/design-distributed-cache/1785396013932-702132908.png)

Adding a shard to the ring redistributes a small, bounded slice of keys to the new node, the same consistent-hashing benefit seen elsewhere. Unlike a durable database, a newly added cache shard can start completely empty and simply warm up naturally as requests for its newly-owned keys come in and miss, populate, and get cached going forward.

---

## 18. Database Scaling

This section is worth addressing directly by contrast: the "database" being scaled here is the cache cluster itself, and it scales purely by adding shards, since there is no durability-driven replication factor to reason carefully about the way there would be for the actual source-of-truth database sitting behind this cache. Light replication (one replica per shard) exists purely to reduce how often a single node failure causes a burst of cache misses, not to guarantee data survival.

---

## 19. Consistency & Availability

![A diagram showing the choice of availability over strict consistency, justified by the fact that losing a cache node means slower reads, not wrong data, since the database remains the source of truth](../images/design-distributed-cache/1785229346058-148261425.png)

This is close to the easiest CAP-theorem call in the entire course. A cache almost always chooses **availability**, because the worst-case failure mode, a stale or missing cache entry, degrades gracefully into "slightly slower, but still correct" rather than "wrong." The database underneath remains the actual source of truth, and the cache is free to be wrong, briefly, exactly because something else is always there to fall back on.

---

## 20. Reliability & Fault Tolerance

![A cache shard with a read replica, and the database still holding the source of truth if the shard fails entirely](../images/design-distributed-cache/1785229347779-24313686.png)

When a shard fails, its keys simply become misses until the shard (or its replica) recovers, and every one of those misses falls through cleanly to the database, exactly as designed. This is a fundamentally simpler failure story than the durable key-value store's hinted-handoff-and-anti-entropy-repair machinery, precisely because correctness was never on the line here to begin with.

---

## 21. Security Considerations

Cache traffic should run over an encrypted internal network segment, and access should be restricted to the application servers that legitimately need it, since a cache frequently holds copies of sensitive data (user sessions, personal profile fields) even though it is not the durable system of record for that data. Standard authentication between application servers and the cache cluster prevents an unauthorized process from reading or poisoning cached values.

---

## 22. Monitoring & Observability

**Cache hit ratio is the single most important metric in this entire system**, full stop. A sustained drop in hit ratio is often the very first visible symptom of a much bigger problem elsewhere, a cache node that silently died, a deploy that changed key naming and broke lookups, a traffic pattern shift toward less cacheable content. Per-shard latency, eviction rate, and memory utilization round out the picture, and a sudden spike in eviction rate specifically flags that the working set has outgrown current cluster capacity.

---

## 23. Bottlenecks & Single Points of Failure

![A map of two bottlenecks: a single extremely hot key overwhelming its shard, fixed by request coalescing plus a local L1 cache, and a cold cache after a full cluster restart, fixed by gradual warm up with the database absorbing temporary extra load](../images/design-distributed-cache/1785229349503-802723280.png)

The defining bottleneck in any distributed cache is the **hot key problem**: consistent hashing guarantees even distribution of the keyspace, but says nothing about even distribution of access frequency. A single viral item can generate enough traffic to overwhelm the one shard that happens to own it, even while every other shard sits comfortably idle.

![A diagram showing thousands of requests for one viral key being absorbed by request coalescing (one shared fetch for all concurrent waiters) and a local L1 cache reducing repeat traffic to the shared cluster](../images/design-distributed-cache/1785229351057-335617139.png)

**Request coalescing** ensures that if a thousand requests for the same missing key arrive within milliseconds of each other, only one of them actually goes and fetches the value, with the other 999 simply waiting on that first fetch's result, rather than triggering a thousand redundant database reads. The **local L1 cache** layer from section 7 compounds this protection further, since it absorbs a meaningful fraction of repeat reads for a hot key before they ever reach the shared cluster at all.

---

## 24. Trade-Offs

The three caching patterns from section 14 form a genuine spectrum: **cache-aside** is the simplest and most resilient to a fully down cache, at the cost of every miss paying full database latency; **write-through** keeps the cache always fresh at the cost of every write being as slow as the database; **write-back** is the fastest for writes by far, at the cost of a real durability risk if the cache fails before flushing. Most real systems use different patterns for different data, cache-aside for read-heavy, rarely-written data, write-back only for data where losing the last few seconds of writes on a crash is genuinely tolerable.

![A comparison of TTL expiration, the simplest invalidation approach, explicit invalidation on write, and pub sub broadcast invalidation across multiple cache layers](../images/design-distributed-cache/1785229352574-375732895.png)

**TTL expiration** requires no coordination at all and is trivially simple, at the cost of data staying stale for up to the full TTL window after a real update happens. **Explicit invalidation on write** keeps data fresher, at the cost of the write path now needing to know about and reach every cache layer holding a copy. **Pub-sub invalidation** broadcasts that same invalidation out to potentially many cache layers, including local L1 caches spread across an entire fleet of application instances, solving the multi-layer freshness problem at the cost of running an additional messaging system.

---

## 25. Cost Optimization

![A cost breakdown dominated by memory, which is expensive per gigabyte, with compute being a comparatively minor cost](../images/design-distributed-cache/1785229354189-500291313.png)

Memory is expensive, meaningfully more so per gigabyte than disk-based database storage, so right-sizing the cluster against the actual working set (not simply over-provisioning generously) is the primary cost lever here. Choosing a shorter default TTL for less-critical data, and being deliberate about which data actually earns a place in the cache at all rather than caching indiscriminately, both directly reduce the memory footprint needed.

---

## 26. Edge Cases

- A full cluster restart leaves every shard cold simultaneously, causing a temporary spike in database load as the cache rewarms from scratch, worth planning capacity headroom for.
- A write-back write is lost when a cache node crashes before its asynchronous flush completes, which the design accepts as a known, bounded risk for that specific pattern.
- A hot key so extreme that even request coalescing and a local L1 cache cannot fully absorb it, at which point the underlying data may genuinely need to be restructured (denormalized, precomputed) rather than solved purely at the caching layer.
- A shard rebalance after adding a node causes a brief wave of misses for the specific keys that moved, which is expected and self-resolving as they repopulate.

---

## 27. Production Considerations

![A canary deployment flowchart rolling new cache node software to one shard first before a full rolling upgrade](../images/design-distributed-cache/1785229355847-627856046.png)

Upgrading cache node software rolls out one shard at a time, watched for healthy hit-ratio and latency metrics before the next shard follows, since taking down too many shards simultaneously would cause a broader-than-intended wave of misses hitting the database all at once.

---

## 28. Future Improvements

- Multi-region cache replication for lower latency to geographically distant application servers.
- Adaptive eviction policies that automatically switch between LRU and LFU based on observed access patterns per key namespace.
- Optional lightweight persistence (periodic snapshotting) to speed up cold starts after a full cluster restart.
- Smarter, automatic hot-key detection that proactively promotes a key into local L1 caches across the fleet before it becomes a bottleneck, rather than reacting after the fact.

---

## 29. Follow-Up Questions

- How would you detect a hot key automatically, before it becomes a visible bottleneck, rather than relying on manual investigation after the fact?
- What changes if the cache needed to support more complex data structures, like sorted sets or lists, rather than simple key-value pairs?
- How would you design cross-region cache invalidation if this cluster needed to span multiple geographic regions?
- How would you decide, for a specific piece of data, which of the three caching patterns is the right fit?

---

## 30. Final Architecture Diagram

Pulling every piece together: an application fleet checks a local L1 cache first, falls back to a distributed cache cluster routed through a consistent hash ring across replicated shards, and falls back further to the source-of-truth database on a full miss, with pub-sub invalidation keeping every layer honest and monitoring watching the whole thing end to end.

![A final, complete architecture diagram showing an application fleet, a local L1 cache, a cache client library, a consistent hash ring routing to three replicated shards, a source of truth database, pub sub invalidation, and monitoring](../images/design-distributed-cache/1785229357493-299460223.png)

---

## Complete Code Implementation

The following classes illustrate the core mechanisms discussed above: an O(1) LRU cache, consistent hashing for shard placement, and request coalescing for hot keys.

**java**

```java
import java.util.HashMap;
import java.util.Map;

// A classic O(1) get and put LRU cache using a hashmap paired with a
// doubly linked list ordered by recency of access.
public class LRUCache<K, V> {
    private class Node {
        K key; V value; Node prev, next;
        Node(K key, V value) { this.key = key; this.value = value; }
    }

    private final int capacity;
    private final Map<K, Node> map = new HashMap<>();
    private final Node head = new Node(null, null);
    private final Node tail = new Node(null, null);

    public LRUCache(int capacity) {
        this.capacity = capacity;
        head.next = tail;
        tail.prev = head;
    }

    public V get(K key) {
        Node node = map.get(key);
        if (node == null) return null;
        moveToFront(node);
        return node.value;
    }

    public void put(K key, V value) {
        Node existing = map.get(key);
        if (existing != null) {
            existing.value = value;
            moveToFront(existing);
            return;
        }
        if (map.size() >= capacity) {
            Node lru = tail.prev;
            remove(lru);
            map.remove(lru.key);
        }
        Node fresh = new Node(key, value);
        addToFront(fresh);
        map.put(key, fresh);
    }

    private void moveToFront(Node node) {
        remove(node);
        addToFront(node);
    }

    private void remove(Node node) {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void addToFront(Node node) {
        node.next = head.next;
        node.prev = head;
        head.next.prev = node;
        head.next = node;
    }
}
```

**python**

```python
# A classic O(1) get and put LRU cache using Python's built in OrderedDict,
# which maintains insertion order and supports moving a key to the end.
from collections import OrderedDict

class LRUCache:
    def __init__(self, capacity):
        self.capacity = capacity
        self.cache = OrderedDict()

    def get(self, key):
        if key not in self.cache:
            return None
        self.cache.move_to_end(key)
        return self.cache[key]

    def put(self, key, value):
        if key in self.cache:
            self.cache.move_to_end(key)
        self.cache[key] = value
        if len(self.cache) > self.capacity:
            self.cache.popitem(last=False)  # evict least recently used
```

**cpp**

```cpp
#include <unordered_map>
#include <list>
using namespace std;

// A classic O(1) get and put LRU cache using a hashmap paired with a
// doubly linked list ordered by recency of access.
template <typename K, typename V>
class LRUCache {
    int capacity;
    list<pair<K, V>> items; // front is most recently used
    unordered_map<K, typename list<pair<K, V>>::iterator> map;

public:
    LRUCache(int cap) : capacity(cap) {}

    bool get(const K& key, V& outValue) {
        auto it = map.find(key);
        if (it == map.end()) return false;
        items.splice(items.begin(), items, it->second);
        outValue = it->second->second;
        return true;
    }

    void put(const K& key, const V& value) {
        auto it = map.find(key);
        if (it != map.end()) {
            it->second->second = value;
            items.splice(items.begin(), items, it->second);
            return;
        }
        if ((int)items.size() >= capacity) {
            auto last = items.back();
            map.erase(last.first);
            items.pop_back();
        }
        items.push_front({key, value});
        map[key] = items.begin();
    }
};
```

A request coalescer that ensures a single in-flight fetch is shared by every concurrent waiter for the same hot key:

**java**

```java
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ConcurrentHashMap;

// Ensures that if many callers request the same missing key at nearly the
// same moment, only one of them actually performs the expensive fetch,
// while the rest share that single fetch's result.
public class HotKeyCoalescer<V> {
    private final Map<String, CompletableFuture<V>> inFlight = new ConcurrentHashMap<>();

    public CompletableFuture<V> fetch(String key, java.util.function.Supplier<V> loader) {
        return inFlight.computeIfAbsent(key, k -> {
            CompletableFuture<V> future = CompletableFuture.supplyAsync(loader);
            future.whenComplete((result, error) -> inFlight.remove(key));
            return future;
        });
    }
}
```

**cpp**

```cpp
#include <functional>
#include <future>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>

// Ensures that if many callers request the same missing key at nearly the
// same moment, only one of them actually performs the expensive fetch,
// while the rest share that single fetch's result.
template <typename V>
class HotKeyCoalescer {
public:
    std::shared_future<V> fetch(const std::string& key, std::function<V()> loader) {
        std::lock_guard<std::mutex> lock(mutex_);
        auto it = inFlight_.find(key);
        if (it != inFlight_.end()) return it->second;

        auto promise = std::make_shared<std::promise<V>>();
        std::shared_future<V> future = promise->get_future().share();
        inFlight_[key] = future;

        std::thread([this, key, loader, promise]() {
            V result = loader();
            promise->set_value(result);
            std::lock_guard<std::mutex> lock(mutex_);
            inFlight_.erase(key);
        }).detach();

        return future;
    }

private:
    std::map<std::string, std::shared_future<V>> inFlight_;
    std::mutex mutex_;
};

```

**python**

```python
import threading
from concurrent.futures import Future
from typing import Callable, Dict, Generic, TypeVar

V = TypeVar("V")


# Ensures that if many callers request the same missing key at nearly the
# same moment, only one of them actually performs the expensive fetch,
# while the rest share that single fetch's result.
class HotKeyCoalescer(Generic[V]):
    def __init__(self):
        self._in_flight: Dict[str, "Future[V]"] = {}
        self._lock = threading.Lock()

    def fetch(self, key: str, loader: Callable[[], V]) -> "Future[V]":
        with self._lock:
            if key in self._in_flight:
                return self._in_flight[key]
            future: "Future[V]" = Future()
            self._in_flight[key] = future

        def run() -> None:
            try:
                result = loader()
                future.set_result(result)
            finally:
                with self._lock:
                    self._in_flight.pop(key, None)

        threading.Thread(target=run, daemon=True).start()
        return future

```

---

## Deliverables Recap

This design covers a two-tier local-plus-shared caching architecture, consistent hashing for shard placement, the three classic caching patterns (cache-aside, write-through, write-back) with an honest trade-off between latency and durability risk for each, LRU and LFU eviction with a real O(1) implementation, request coalescing and local caching as the defense against the hot-key problem, and a clear framing throughout that this system deliberately trades durability for speed, since the database underneath it always remains the actual source of truth.
