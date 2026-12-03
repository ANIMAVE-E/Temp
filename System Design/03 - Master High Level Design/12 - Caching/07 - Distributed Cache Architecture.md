# Distributed Cache Architecture

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/distributed-cache-architecture

The concepts, sharding, consistent hashing, replication, are the theory of distributing a cache. This page is about the other half: what you actually deploy, configure, and operate when you run a real distributed cache cluster in production, and how that differs meaningfully depending on which technology you pick.

![The ideas behind distributed caching are the same everywhere; the actual architecture you run looks different depending on the technology](../images/distributed-cache-architecture/1785281413205-134053014.png)

---

## 1. From Concept to a Real Cluster

Knowing that consistent hashing spreads keys evenly across nodes is one thing. Deciding how many nodes to run, how much memory each one needs, how they discover each other, and what happens automatically when one dies at 3am, is the architecture layer this page focuses on.

The two most common technology choices, Redis and Memcached, are worth comparing directly before going further, since the rest of this page draws a real architectural distinction between them rather than treating "distributed cache" as one single thing.

![Redis brings richer features and persistence; Memcached stays deliberately simple and fast for pure key-value caching](../images/distributed-cache-architecture/1785281415693-396612302.png)

**Redis** supports richer data structures (lists, sets, sorted sets) beyond plain key-value pairs, and can optionally persist to disk, which is why it tends to be the default choice today even for straightforward caching needs. **Memcached** stays deliberately minimal, pure in-memory key-value storage with no persistence at all, which keeps it extremely fast and simple for workloads that genuinely need nothing more than that.

Every choice covered on this page, which technology, how many nodes, how tiered the caching is, ultimately traces back to the same two questions asked throughout this entire course: how much traffic does this actually need to handle, and what happens the moment one piece of it fails.

---

## 2. A Common Pattern: Tiered Caching

![A small local cache on each app server absorbs the hottest keys before a request ever reaches the shared cluster](../images/distributed-cache-architecture/1785396029030-277208910.png)

Production systems rarely rely on a single layer of caching. A common architecture adds a small, per-instance **local cache** directly inside each app server, in front of the larger shared cache cluster. The local cache is tiny and holds only the very hottest keys, but because it lives in the same process as the application, a hit there is faster than even the quickest network round trip to a shared cache node. This tiered approach is exactly what protects a shared cache cluster from the hot-key problem covered in the Handling Hot Keys pattern.

The trade-off with a local tier is staleness: two different app server instances can briefly disagree about a value if one has a fresher local copy than the other. Most systems accept this, keeping local cache TTLs deliberately short, seconds rather than minutes, so any disagreement resolves itself quickly without needing active coordination between instances.

A second, less obvious benefit of the local tier is reducing network chatter itself. Every request served locally is one less round trip crossing the network to the shared cluster, which matters at high enough request volume purely from a network capacity standpoint, independent of the latency benefit.

---

## 3. Redis Cluster: Hash Slots, Not Generic Consistent Hashing

![Every key maps to one of a fixed 16,384 hash slots, and each node in the cluster owns a range of those slots](../images/distributed-cache-architecture/1785281419187-230725395.png)

It is worth knowing that Redis Cluster does not actually use classic consistent hashing under the hood. Instead, the entire keyspace is divided into a fixed **16,384 hash slots**. Every key gets deterministically mapped to one of those slots, and each node in the cluster is assigned ownership of a range of slots. Adding or removing a node means reassigning slot ranges, not recomputing a hash ring, a meaningfully simpler operation to reason about, and one Redis Cluster automates through its own gossip protocol, where nodes continuously exchange cluster state directly with each other, no separate coordination service required.

![Every node talks to every other node over a dedicated cluster bus port, separate from the port clients actually connect to](../images/distributed-cache-architecture/1785396029032-679452852.png)

Each Redis Cluster node runs two ports side by side: the normal client-facing port applications connect to, and a separate **cluster bus port** used purely for node-to-node gossip, exchanging cluster state, slot ownership, and failure detection. Keeping these separate means a flood of client traffic can never drown out the internal coordination traffic the cluster depends on to stay healthy.

A production Redis Cluster needs a minimum of three master nodes to function at all, since its failure detection relies on a majority quorum of nodes agreeing that another node is actually down, exactly the same quorum reasoning covered in the Failure Detection pattern, applied here to deciding when to fail over a shard.

![Resharding moves ownership of specific slot ranges between nodes, migrating only the keys inside those slots, not the entire dataset](../images/distributed-cache-architecture/1785281422583-830706866.png)

Adding a node to a running cluster triggers **resharding**: a controlled, gradual migration of specific slot ranges from existing nodes to the new one. Because ownership is tracked at the slot level rather than per individual key, this migration is a well-defined, resumable operation rather than an all-or-nothing rehash of the entire keyspace.

---

### 3.1 The gossip protocol in a bit more detail

![Nodes periodically exchange state directly with each other, so every node eventually learns about every other node](../images/distributed-cache-architecture/1785396029033-624468140.png)

Concretely, every node in a Redis Cluster periodically sends a small gossip message to a handful of other nodes it knows about, sharing what it currently believes about cluster state, who owns which slots, who looks unhealthy. Over a few rounds, this information naturally propagates to every node in the cluster, the same peer-to-peer spread mechanism covered in more depth under Failure Detection, just carrying cluster topology instead of failure suspicion.

![With three nodes sharing 16,384 slots, each one owns a little over five thousand](../images/distributed-cache-architecture/1785281426991-190374717.png)

For a concrete sense of scale, a 3-node cluster splits those 16,384 slots roughly evenly, each node ends up responsible for a little over 5,000 slots. Adding a fourth node means migrating roughly a quarter of the total slots away from the existing three, not recalculating anything for the entire keyspace from scratch.

---

## 4. Memcached: A Dumb Server, A Smart Client

![Memcached servers know nothing about each other; the client library alone decides which server owns which key](../images/distributed-cache-architecture/1785396029480-749430327.png)

Memcached takes a completely different architectural stance. Memcached servers **do not talk to each other at all**, there is no cluster protocol, no gossip, no shared cluster state whatsoever. All of the sharding intelligence lives entirely in the client library: it hashes each key and decides which server to talk to, and different client libraries can even make different choices about how many servers exist or how keys map to them. This makes Memcached servers themselves extremely simple and fast, at the cost of pushing real architectural complexity, and the risk of different clients disagreeing about where a key lives, onto application code.

![Every client library implementing the same standard hash function agrees on which server owns which key, without ever talking to each other](../images/distributed-cache-architecture/1785281431121-638570028.png)

Since Memcached servers have no shared state at all, the only thing keeping multiple application instances from disagreeing about where a key lives is using the **exact same hashing algorithm** in every client. The de facto standard is **ketama**, a specific consistent hashing implementation that most major Memcached client libraries share, precisely so that a Python service and a Java service hitting the same Memcached cluster agree on key placement without ever coordinating directly.

> **Why this matters operationally**
> 
> Upgrading or swapping a client library to one using a different hashing scheme, even subtly, can silently scatter keys across different servers than before, which looks exactly like a mysterious, sudden collapse in cache hit ratio rather than an obvious error.

This simplicity is also why Memcached remains a popular choice specifically for the local, per-instance tier described earlier on this page, a role where its lack of persistence and clustering logic is not a downside at all, since a local cache is expected to be small, disposable, and rebuilt constantly anyway.

---

## 5. Proxy-Based Architectures

![A proxy layer centralizes the sharding logic so application code never has to implement it directly](../images/distributed-cache-architecture/1785281432698-678025153.png)

A middle ground places a lightweight **caching proxy**, Twemproxy is a well-known example, between the application and the cache nodes. The application just talks to the proxy as if it were a single cache, and the proxy handles sharding keys across the real backend nodes. This centralizes sharding logic in one place instead of duplicating it across every application client, at the cost of the proxy itself becoming a new component that needs its own redundancy.

The proxy itself needs to be treated as seriously as any other piece of shared infrastructure, running it as a single instance simply relocates the single-point-of-failure problem from the cache layer to the proxy layer instead of solving it. A production proxy deployment runs multiple proxy instances behind a load balancer, exactly the redundancy pattern covered in the Removing Single Points of Failure material.

---

## 6. Capacity Planning for a Cache Cluster

Sizing a real cluster comes down to a few concrete numbers: total working-set size (how much hot data actually needs to be cached, from the 80/20 estimates covered elsewhere in this section), memory per node (leaving real headroom, a node that hits 100% memory starts evicting aggressively or, worse, falling over), and network bandwidth (a cache node serving tens of thousands of requests a second needs a network interface that can actually keep up).

| Factor | What to check |
|---|---|
| Working set size | How much hot data needs to fit in memory across the whole cluster |
| Memory per node | Leave 20 to 30 percent headroom, do not run at the edge of capacity |
| Network bandwidth | Peak requests per second times average payload size, per node |
| Node count | Working set divided by usable memory per node, rounded up with room to grow |

---

### 6.1 Planning for growth, not just today

A cluster sized exactly for today working set will need resharding again within months for almost any growing service. A common practice is sizing for roughly twice the current working set, giving real runway before the next resharding operation is needed, since resharding, while safe, is still an operation worth not doing more often than necessary.

---

### 6.2 A worked sizing example

![A concrete example: a 50 GB working set, with headroom, spread across five nodes](../images/distributed-cache-architecture/1785396029482-948349519.png)

Say a service estimates its hot working set, using the same 80/20 reasoning covered in the capacity estimation sections elsewhere in this course, at roughly 50 GB. Adding a healthy 30 percent headroom brings that to about 65 GB of usable cache capacity actually needed. Spreading that across nodes with 16 GB of usable memory each calls for 5 nodes, comfortably rounding up rather than running right at the edge of a node boundary.

---

## 7. Handling a Node Failure Automatically

![A health monitor notices a dead primary and promotes its replica automatically, without anyone being paged](../images/distributed-cache-architecture/1785281436032-783883241.png)

A production cache cluster needs to survive a node dying without a human intervening at 3am. Each shard is backed by at least one replica, and a monitoring process (built into Redis Cluster itself, or a separate tool like Redis Sentinel) continuously checks node health. The moment a primary stops responding, its replica is automatically promoted, and the rest of the cluster updates its view of who owns that shard, all without a person needing to do anything beyond getting an alert afterward.

---

### 7.1 What the client should do while this is happening

![A well-behaved client retries once with a short timeout, then falls back to the database rather than hanging indefinitely](../images/distributed-cache-architecture/1785281438381-184053508.png)

A well-written cache client does not simply hang waiting for a slow or failing node. It applies a short timeout, retries once at most, and if that also fails, falls straight through to the database rather than piling up blocked requests waiting on a cache that may be mid-failover. This client-side discipline matters just as much as the server-side failover mechanics, a perfectly resilient cluster is still only as good as a client that knows how to give up gracefully.

> **A common mistake**
> 
> Setting cache client timeouts too generously "to be safe" often backfires badly, a five-second timeout during a failover means five seconds of piled-up, blocked requests per affected key, which can cascade into an application-wide slowdown far worse than a fast, clean fallback to the database would have caused.

---

### 7.2 What happens to in-flight requests during failover

The brief window between a primary failing and its replica being promoted is not instantaneous, typically a handful of seconds. Requests arriving during that exact window either time out and retry (safe, if the client has sane retry logic) or briefly fail outright. This is precisely why application code should never assume a cache is perfectly always available, the fallback-to-database behavior covered in the caching strategy material exists exactly to absorb moments like this one gracefully.

---

## 8. Multi-Region Cache Architecture

![Each region runs its own cache cluster, kept loosely in sync with other regions through asynchronous replication](../images/distributed-cache-architecture/1785396029478-325922426.png)

For a globally distributed system, each region typically runs its own independent cache cluster, serving that region's users with local latency, rather than every region reaching across the globe to one shared cluster. Keeping those regional clusters loosely synchronized (for data that benefits from it) uses asynchronous replication, accepting the same eventual-consistency trade-off covered in the Cache Consistency topic, rather than paying a cross-region round trip on every cache read.

Choosing which data even belongs in a multi-region cache is itself a decision worth making deliberately. Data that is naturally global and slow-changing (product catalog details, configuration) replicates well across regions. Data that is inherently local and fast-changing (a user session, a shopping cart) is often better left uncached across regions entirely, served fresh from whichever region the user actually landed in.

---

### 8.1 The cross-region invalidation problem

![A write in one region does not automatically clear stale cache entries sitting in another region's cluster](../images/distributed-cache-architecture/1785281442420-720547216.png)

Running independent regional clusters creates a genuine problem: a write that happens in region A does not automatically know to invalidate a cached copy of that same data sitting in region B's cluster. Solving this well usually means propagating invalidation events (not full data, just "this key changed") across regions through the same kind of message queue used elsewhere in this course for asynchronous processing, accepting a short window of cross-region staleness in exchange for not paying a synchronous cross-region round trip on every single write.

---

## 9. What to Actually Monitor

- **Hit ratio per node:** a node with a noticeably lower hit ratio than its peers often signals uneven key distribution.
- **Memory usage and eviction rate:** climbing evictions is an early warning the cluster is undersized for its current working set.
- **Connection count:** a sudden spike often means a client is misbehaving, reconnecting in a loop instead of reusing connections.
- **Replication lag:** how far behind a replica is from its primary, directly affects how much data could be lost on a failover.

| Metric | Healthy range | What a bad value suggests |
|---|---|---|
| Hit ratio | Consistent across nodes | One low node suggests uneven key distribution |
| Eviction rate | Near zero, steady | Rising suggests the cluster is undersized |
| Replication lag | Under a few hundred ms | High lag risks real data loss on failover |

Beyond individual node metrics, it is worth tracking cluster-wide health as its own signal, the fraction of slots currently owned versus unassigned, and how many nodes are currently marked suspect by the gossip protocol. A cluster can look healthy node by node while still being one more failure away from losing quorum entirely.

---

## 10. Common Mistakes

- Treating client-side sharding (Memcached-style) as safe to change without redeploying every single client at once, a client library disagreement about key ownership silently causes cache misses that look like a mysteriously low hit rate.
- Under-provisioning memory headroom, then being surprised when eviction rates spike under a completely normal traffic increase.
- Running a single-region cache cluster for a genuinely global user base and wondering why cache reads feel slow for half the world.

- Forgetting that a proxy layer or client library needs redundancy just as much as the cache nodes themselves.
- Sizing a cluster once at launch and never revisiting it as the working set naturally grows over time.

- Setting cache client timeouts too generously, turning a brief node failure into a pile of blocked requests instead of a fast, clean fallback.
- Assuming a proxy or client library upgrade is safe without checking whether it changed the underlying hashing scheme.

---

## 11. HLD Interview: How to Talk About This

When this comes up, naming a real technology and its specific architecture, Redis Cluster hash slots and gossip, versus Memcached dumb-server client-side hashing, versus a proxy layer like Twemproxy, shows a level of concreteness that a purely conceptual answer about "consistent hashing" alone does not. Following up with how failure gets handled automatically, and how capacity is actually planned, rounds out an answer that sounds like it comes from someone who has actually operated one of these clusters.

> Two systems can both describe themselves as a distributed cache and be architected in almost opposite ways underneath.

It also helps to be ready for a natural follow up: what would you do differently for a cache serving mostly reads versus one serving a heavy mix of reads and writes. A read-heavy cache tolerates more replicas and looser consistency; a write-heavy one needs to think much harder about invalidation propagation speed, which is exactly what the Cache Invalidation topic covers next.

---

## Key Takeaways

- This topic covers how a distributed cache is actually deployed and operated, building on the sharding and consistent hashing concepts covered under Distributed Caching.
- Redis Cluster uses a fixed 16,384 hash slots and a gossip protocol between nodes; Memcached pushes all sharding logic into the client, with servers that never talk to each other.
- A proxy layer can centralize sharding logic outside of application code, at the cost of one more component to keep redundant.
- Capacity planning comes down to working set size, memory headroom, and network bandwidth per node.
- Automatic failover, promoting a replica the moment a primary is unreachable, is what keeps a cluster resilient without paging a human every time.
- A global system typically runs one cache cluster per region rather than one shared cluster reached across the world.

Treat this page as the practical companion to Distributed Caching: read that one first for the underlying ideas, then come back here for how those ideas turn into an actual cluster running in production.

---

## Related Topics

This page assumes familiarity with the sharding and consistent hashing concepts covered under Distributed Caching, and connects directly to Cache Consistency (for the cross-region staleness trade-off) and Cache Invalidation (for how a change actually gets removed from every node in a cluster like this one).
