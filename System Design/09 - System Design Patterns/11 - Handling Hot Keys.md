# Handling Hot Keys

Difficulty: **Easy** · Plan: algorithmxlr8+ · By Himanshu Singour

> Prevent cache and DB hotspots from becoming bottlenecks under celebrity-scale traffic.

Source: https://algorithmxlr8.io/system-design/interview-pattern/handling-hot-keys

## 1. What is a Hot Key?

**A hot key is a single key that receives so much traffic it overwhelms the one node responsible for it**, while every other node in the cluster sits comfortably idle.

![Diagram: a single hot key overwhelms one node while every other node in the cluster sits idle with spare capacity](images/handling-hot-keys/1785235109700-197690389.png)

This is the opposite of a normal capacity problem. You cannot fix it by adding more servers, because **the extra servers never receive any of that key traffic.** One node is drowning while the cluster average looks perfectly healthy.

> **One line definition:** detect and spread the load of a single overloaded key using replication, local caching, key splitting, and write batching.

That ratio is what makes this problem distinct from general capacity planning. You are not scaling for 2x or 10x more traffic overall, **you are scaling for one single key receiving orders of magnitude more traffic than its neighbors**, while the average load across the whole cluster looks completely unremarkable.

A hot key is a capacity problem in disguise: the cluster as a whole may have plenty of spare throughput, but if one key cannot be split across nodes, all of that key traffic is bottlenecked by whatever a single node or shard can handle alone.

---

## 2. Why Hot Keys Happen

![Diagram: celebrity effect, viral content, flash sales, and skewed hashing all converge to make one key a single-node bottleneck](images/handling-hot-keys/1785235113241-990303184.png)

- **Celebrity effect:** one user profile or post read by millions (Twitter calls this the celebrity problem).
- **Viral content:** a post, video, or product suddenly spikes.
- **Flash sales:** everyone hits the exact same product key at 12:00:00.
- **Skewed sharding:** a hash function that happens to route many popular keys to one shard.

#### 2.1 Why consistent hashing does not save you here

Consistent hashing (used by most distributed caches to decide which node owns which key) is designed to deterministically map the same key to the same node every time, this is a feature for normal keys, ensuring cache hits land where you expect. **For a hot key, this exact determinism is the problem**: it guarantees all that traffic piles onto one specific node, forever, until you explicitly intervene.

#### 2.2 Real-world examples

- **Instagram/Twitter:** a celebrity profile or viral post read millions of times per minute is the textbook example, well documented in both companies engineering blogs.
- **Ticketing platforms:** a single wildly popular event (a stadium concert) creates a hot key on that event inventory record during the on-sale window.
- **Gaming leaderboards:** the #1 rank entry gets read far more often than rank #4,392.

#### 2.3 The cascading effect on neighbors

The damage is not always contained to the hot key alone. **If a hot key overwhelms a shared node, every other, otherwise-normal key living on that same node suffers too**, since they compete for the same CPU, memory bandwidth, and network capacity. This is why hot key mitigation is urgent even when the hot key itself is not "critical" data, its neighbors are collateral damage.

#### 2.4 Flash sale keys are a special case

A flash sale product deserves its own mental model: unlike a celebrity profile (constant hot read), a flash sale key is hot for writes too, since every buyer is racing to decrement the same inventory count at 12:00:00 sharp. This combines the hot-read problem (everyone loading the product page) with a hot-write problem (everyone trying to buy), and typically needs both replication/local caching for the page AND a queue-based, serialized inventory decrement to avoid overselling.

- **Celebrity effect:** one entity (a viral post, a popular product) gets disproportionate traffic relative to everything else.
- **Skewed sharding:** a hash function or partition key happens to send far more load to one shard than others.
- **Synchronized access:** many clients read or write the same key at the same moment, like a config flag checked on every request.

---

## 3. Fix 1: Replicate the Hot Key

**Make several copies of the same key on different nodes, and spread reads across them.** The simplest and most common fix for read heavy hot keys.

![Diagram: Fix 1, replicate a hot key across multiple nodes, writes update every replica, reads pick one replica at random or round robin](images/handling-hot-keys/1785235116280-588584226.png)

- Store the value under key, key:replica1, key:replica2, key:replica3.
- On read, pick a replica at random (or round robin) and read from it.
- On write, update all replicas (hot keys are usually read heavy, so this is cheap).

#### 3.1 Request coalescing: avoiding redundant fetches

A related and very effective technique: when a hot key expires from cache and thousands of requests arrive in the same instant, **do not let each one independently query the database.** Instead, the first request acquires a lock and does the actual fetch, while every other concurrent request for that same key waits for and reuses that one result. This is sometimes called request coalescing or single-flight, and it turns a potential "thundering herd" of thousands of duplicate database queries into exactly one.

```javascript
// request coalescing, conceptually (using a promise cache)
const inFlight = new Map();

async function getWithCoalescing(key) {
  if (inFlight.has(key)) return inFlight.get(key); // join the existing fetch
  const promise = fetchFromDatabase(key).finally(() => inFlight.delete(key));
  inFlight.set(key, promise);
  return promise;
}
```

Replication only works cleanly for reads. Writes to a replicated hot key need a way to reconcile updates across every replica, which is why this fix is most often paired with data that changes rarely or tolerates eventual consistency.

---

## 4. Fix 2: Local (In-Process) Caching

**The fastest fix: cache the hot value inside the application server memory itself**, so most reads never even reach the shared cache or database.

![Sequence diagram: Fix 2, local in-process caching, the first request fetches and caches the value with a short TTL, a second request within the TTL window is served from local memory without hitting the shared cache or database](images/handling-hot-keys/1785235118333-885823910.png)

```python
// pseudocode: local cache with a short TTL in front of Redis
value = localCache.get(key)
if value is None:
    value = redis.get(key)
    localCache.set(key, value, ttl=2)   // 1-5 seconds is typical
return value
```

- **Why it works:** even a 1 to 2 second local TTL absorbs the vast majority of requests for an ultra hot key.
- **Tradeoff:** reads can be a couple seconds stale, which is almost always acceptable for hot content.

#### 4.1 The full caching hierarchy

Production systems facing hot keys often run a full hierarchy rather than a single local cache: **L1 (local, in-process, sub-millisecond), L2 (shared Redis, single-digit milliseconds), L3 (the database, tens of milliseconds).** A hot key gets absorbed almost entirely by L1, so L2 and L3 barely notice it even during a genuine traffic spike.

> **A subtlety with local caching**
> 
> Local, in-process caches mean different app servers can briefly show slightly different values for the same key, since each has its own short-lived local copy. This is a form of eventual consistency, and it is almost always an acceptable tradeoff for hot key mitigation, but it is worth stating explicitly rather than glossing over in an interview.

> **The staleness tradeoff**
> 
> A local cache trades a small amount of staleness (the TTL window) for a dramatic reduction in load on the backing store, which is almost always worth it for read-heavy hot keys where slightly stale data is acceptable.

---

## 5. Fix 3: Split the Key (Sharding a Single Key)

When one key value is itself huge or the write rate is too high for even one replicated node, **split the key into sub-keys** distributed across many nodes.

![Diagram: Fix 3, splitting a hot key into N sub-key shards, writes go to a random shard and reads sum across all shards to get the total](images/handling-hot-keys/1785235120223-218434008.png)

- A view counter becomes counter#0 through counter#9, incremented round robin.
- Reading the total means summing across all sub-keys, done occasionally, not per request.
- This trades read complexity for write scalability, which is the right trade for write hot keys.

#### 5.1 A concrete example: view counters

```python
# instead of one hot counter key
INCR video:12345:views

# split into N shards, pick one at random per increment
shard = random.randint(0, 9)
INCR video:12345:views:{shard}

# reading the total sums across all shards (done rarely, e.g. once per page load)
total = sum(GET video:12345:views:{i} for i in range(10))
```

This is the exact technique used by high-traffic view counters and like counters: **writes spread across N shards, so no single key absorbs the full write rate**, and reads sum across the small, fixed number of shards, which is cheap since N is small (typically 10 to 100).

#### 5.2 When NOT to split

Key splitting adds real complexity: every read now needs to know how many shards exist and query all of them. Do not reach for it until simpler fixes (replication, local caching, batching) have been tried and shown insufficient, it is the most powerful tool in this topic but also the most invasive to your existing code and queries.

Splitting a key trades a simple read (one key, one value) for a slightly more complex one (read N sub-keys, then aggregate), a cost worth paying once a single key would otherwise exceed what one node can serve.

---

## 6. Write Hot Keys: Batch and Flush

Read hot keys and write hot keys need different medicine. **For write heavy hot keys (like a live view counter), batch increments in memory and flush periodically.**

![Sequence diagram: write hot keys are batched in an in-memory buffer and flushed to the database as a single summed write per time window, turning 10,000 writes per second into 1](images/handling-hot-keys/1785235121894-573171053.png)

- Accumulate the delta in memory (or in a local counter) for a short window, such as one second.
- Flush the summed delta to the database or cache once per window instead of once per event.
- This turns 10,000 writes/sec into 1 write/sec, at the cost of up to one window of staleness.

#### 6.1 Handling the durability tradeoff

Batching writes trades some durability for throughput: if the server crashes before a batch flushes, the accumulated increments in that window are lost. For counters where an occasional undercount is tolerable (view counts, like counts), this is an easy trade. For anything financial or otherwise exact, batching in memory is the wrong tool, use key splitting instead, which writes durably on every increment, just to a different shard.

Batching trades write latency for write throughput: an individual update is no longer applied instantly, but the backing store sees a fraction of the raw request volume, which is exactly the trade a hot key under heavy write load needs.

---

## 7. Detecting Hot Keys Before They Hurt

- **Instrument per-key access counts** (sampling is fine at scale) to catch keys trending hot.
- Set a threshold: above N requests per second per key, trigger automatic replication or local caching.
- Large scale caches (Redis Cluster, Memcached deployments) expose hot key detection built in; use it rather than reinventing it.

#### 7.1 A practical sampling approach

You do not need to log every single request to detect hot keys, **sampling even 1% of reads** is statistically enough to reliably surface which keys are trending hot, at a tiny fraction of the logging overhead of full tracking. This sampled data feeds a simple top-N ranking, refreshed every few seconds, which is what triggers automatic mitigation.

```python
# conceptual sampling-based hot key detection
if random.random() < 0.01:  # sample 1% of reads
    increment_counter(key, window='10s')

# separately, a background job checks:
if counter[key] > THRESHOLD_PER_SECOND:
    trigger_replication(key)
```

#### 7.2 What production systems actually use

- Redis Cluster exposes hot key detection via redis-cli --hotkeys, sampling existing traffic
- Memcached deployments often pair with an external tool like a sidecar proxy that tracks per-key request rates
- Envoy and other service mesh proxies can detect and report unusually hot upstream keys/routes as part of their built-in telemetry

#### 7.1 What to actually monitor

- Per-key or per-shard request rate, not just aggregate cluster throughput, which can hide a single overloaded shard behind a healthy-looking average.
- CPU and network utilization skew across nodes, a hot key usually shows up as one node running hot while its peers sit idle.
- Client-side timeout and error rates scoped to specific key ranges, which often surface a hot key before server-side metrics do.

---

## 8. Choosing Your Fix

![Decision tree diagram: choosing a hot key fix based on whether the key is read-heavy or write-heavy and its tolerance for staleness, undercounting, or whether the content is static enough for a CDN](images/handling-hot-keys/1785235123598-305774202.png)

- **Read heavy hot key:** replicate across nodes, add a short lived local cache.
- **Write heavy hot key:** batch and flush, or split into sub-keys.
- **Both, at extreme scale:** split the key AND replicate each sub-key AND add local caching. Real systems (view counters on viral videos) combine all three.

#### 8.1 CDN caching for read-heavy hot keys

If the hot key represents content that rarely changes (a product page, a celebrity profile), **pushing it to a CDN edge cache** can absorb the vast majority of traffic before it ever reaches your application at all, the same technique used broadly for static content, applied specifically to the single hottest items in your catalog.

#### 8.2 Choosing the right TTL

- **TTL too short:** the cache expires frequently under sustained hot traffic, causing repeated thundering herds against the database every time it does.
- **TTL too long:** users see outdated data for longer than acceptable (a changed price, a corrected typo).
- **The right answer:** set TTL based on how often the underlying data actually changes, not a single global default applied to every key regardless of its update frequency.

#### 8.3 A decision checklist

1. Is this a read hot key or a write hot key? This determines which half of the toolkit applies.
2. If read-heavy: can the content tolerate a few seconds of staleness? If yes, local caching alone may be enough.
3. If write-heavy: can occasional undercounting be tolerated? If yes, batch and flush. If not, split the key.
4. Is the hot key content essentially static? Push it to a CDN and remove most traffic from your systems entirely.

These fixes are not mutually exclusive. A common production pattern combines local caching (to absorb the bulk of read traffic cheaply) with key splitting (to handle the portion of traffic that still reaches the backing store), rather than relying on either alone.

---

## 9. How to Answer This in an Interview

1. Name the symptom precisely: one key overwhelms one node while the cluster average looks fine.
2. Give a concrete example: celebrity profile, flash sale product, viral post.
3. Present the fixes by traffic shape: replication and local caching for reads, batching and key splitting for writes.
4. Mention detection: per-key rate monitoring with an automatic threshold.
5. Note the tradeoff each fix makes: usually a few seconds of staleness in exchange for spreading load.

#### Common follow-up: "What if the hot key is a write, not a read?"

This is the signal to pivot straight to **key splitting and write batching (sections 5 and 6)**, since replication and local caching are read-side techniques and do nothing for write throughput. Naming this distinction immediately, read hot keys vs write hot keys need different medicine, is exactly the kind of precision interviewers are listening for.

Hot keys are ultimately a load distribution problem hiding inside a system that otherwise looks perfectly healthy on average. The skill being tested is recognizing that averages hide outliers, and building the instrumentation to actually see the outlier before it becomes an incident.

- Always distinguish read hot keys from write hot keys before picking a fix
- Request coalescing prevents redundant fetches during cache misses on a hot key
- CDN caching removes read-heavy, rarely-changing hot keys from your systems almost entirely
- Key splitting is powerful but adds real query complexity, use it only when simpler fixes fall short

Naming a concrete real-world example strengthens the answer: a viral tweet like counter, a flash-sale product inventory count, or a global feature flag checked on every request are all classic hot-key scenarios worth citing directly.

## 10. Key Takeaways

![Diagram: key takeaways for hot key management, radiating out to detection via sampling, replication, local caching, key splitting, write batching, and CDN caching](images/handling-hot-keys/1785235125897-751296057.png)

- A hot key overloads one node while the rest of the cluster is idle; more servers alone do not help.
- Celebrities, viral content, and flash sales are the classic causes.
- Replicate the key across nodes and read from a random replica to spread read load.
- A short lived local (in-process) cache absorbs most traffic for read hot keys.
- Split the key into sub-keys when one node cannot hold the write rate.
- Batch and flush writes to turn thousands of writes per second into one.
- Monitor per-key rate and auto-mitigate before the node melts.
