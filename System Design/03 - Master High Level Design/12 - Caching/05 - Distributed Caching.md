# Distributed Caching

*Master High Level Design › Caching*

Source: https://algorithmxlr8.io/hld/distributed-caching

One cache server is wonderful until it is not. Eventually your data set grows bigger than a single machine memory, or the request rate grows beyond what one node can serve, or that one node becomes a single point of failure whose crash empties the whole cache at once.

The answer to all three problems is the same: spread the cache across many machines. That is distributed caching, and it turns caching from a single fast box into a scalable, resilient layer that can hold enormous data and serve huge traffic.

But splitting a cache across nodes raises new questions. Which node holds a given key? What happens when a node is added or removed? How do you survive a node failure? This page works through those questions, and the elegant techniques, like consistent hashing, that answer them.

Consistent hashing, the star of this page, is not just a caching trick. It is the same technique that lets databases like DynamoDB and Cassandra spread data across nodes, so learning it here pays off far beyond caches.

The recurring theme is that once data outgrows one machine, you must answer where each piece lives and how that answer survives change, and distributed caching is a clean place to learn those answers.

![When one node runs out of memory or throughput, spread the cache across many nodes](../images/distributed-caching/1785279721713-89875323.png)

---

## 1. What Distributed Caching Is

Distributed caching is caching data across multiple machines that work together as a single logical cache. Instead of one server holding everything, the cached data is spread across a cluster of nodes, and clients treat the cluster as if it were one big cache.

Each node holds a slice of the data. Together the nodes provide far more total memory than any single machine, and they share the request load, so the cluster can serve far more traffic than one node ever could.

The core challenge that defines distributed caching is placement: given a key, which node stores it? Every client needs to agree on the answer, so that a write and a later read for the same key land on the same node. Getting that mapping right, and stable, is the heart of the topic.

- Cached data is spread across many nodes acting as one cache
- Total memory and throughput scale with the number of nodes
- Clients must agree on which node holds each key
- The key design problem is stable, balanced key placement

> **The one line version**
> 
> Distributed caching spreads cached data across many machines so it can hold more and serve more, and the central question is which node owns each key.

Notice the word logical. To the application there is still just one cache with a get and a put, and the machinery of picking a node is hidden inside the client or the cluster.

That illusion of a single cache over many machines is exactly what good distributed caching provides, and everything on this page is about making that illusion hold up as nodes fail and the cluster grows.

---

## 2. Why a Single Node Is Not Enough

It is worth being precise about why a single cache node eventually fails you, because each limit points to something distribution fixes.

- Memory: one machine can only hold so much, and your cached data set can outgrow it
- Throughput: one node can handle only so many requests per second before it saturates
- Availability: if the single node dies, the entire cache is gone and every request slams the database
- Blast radius: that sudden loss of the whole cache can overwhelm and take down the backend

The availability point is especially dangerous. When a single cache node dies, every request that used to be a fast cache hit becomes a slow database query, all at once. That flood can overwhelm the database and cause a cascading failure far worse than a slow cache.

Distribution addresses all of these. More nodes mean more total memory and throughput, and because each node holds only a slice of the data, losing one node loses only that slice, not the entire cache. The pain of a failure is divided rather than total.

> **One node is a single point of failure**
> 
> Beyond its memory and throughput limits, a single cache node is a dangerous single point of failure. Its loss can flood the database. Distribution both scales the cache and contains the damage of any one failure.

It helps to put numbers on it. If one node holds sixty four gigabytes and your hot data set is a terabyte, no tuning fits it on a single machine, and only spreading it across many nodes will do.

Throughput scales the same way. If one node tops out at a hundred thousand requests a second and you need a million, you need roughly ten nodes sharing the load.

So distribution is driven by three independent pressures, memory, throughput, and availability, and often by all three at once.

You rarely hit all three limits at the same moment, but hitting any one of them is a signal that a single node has run its course.

---

## 3. Partitioning: Sharding the Cache

The first job in a distributed cache is partitioning, also called sharding: dividing the keys across the nodes so each node owns a portion of the data.

![Sharding hashes each key to decide which node stores it](../images/distributed-caching/1785396028795-924016978.png)

The standard approach is to hash the key and use the result to pick a node. Because hashing spreads keys evenly, each node ends up with a roughly equal share of the data and the load. Crucially, the same key always hashes to the same node, so any client can find where a key lives without asking a central directory.

That property, any client computing the same owner locally, is what lets the cluster behave as one cache with no coordinator.

This is what lets the cluster behave like one cache. A client that wants user 42 hashes the key, computes the owning node, and talks directly to it, whether it is reading or writing. Every client does the same computation and agrees on the answer.

- Sharding divides keys across nodes so each holds a portion
- A hash of the key decides which node owns it
- Even hashing gives each node a balanced share of data and load
- The same key always maps to the same node, so clients agree

> **Sharding is the foundation**
> 
> Everything in a distributed cache builds on sharding: hashing a key to decide its node. The interesting problems are all about making that mapping balanced and stable as nodes come and go.

Sharding is the cache version of horizontal partitioning, the same idea used to split a large database table across servers. The unit here is a key rather than a row, but the principle is identical.

A good shard key, or in this case a well distributed hash of the key, is what keeps the load even. A poorly chosen scheme concentrates keys on a few nodes and wastes the rest.

---

## 4. The Problem with Simple Hash Sharding

The obvious way to map a key to one of N nodes is hash the key, then take the result modulo N. With three nodes, a key goes to node hash mod 3. It is simple, fast, and balanced, and it works fine, until the number of nodes changes.

![With hash mod N, changing the node count remaps almost every key](../images/distributed-caching/1785396029029-82696656.png)

The moment you add or remove a node, N changes, and hash mod N gives a different answer for almost every key. Suddenly nearly all keys map to a different node than before. Since the data has not moved, virtually every lookup misses, and the whole cluster stampedes the database at once.

This is catastrophic in practice. Scaling up your cache by adding a node, which should help, instead empties the cache and can take down your database. A scheme that breaks precisely when you try to grow is not usable for a real distributed cache.

- Hash mod N is simple and balanced while N is fixed
- Adding or removing a node changes N and remaps almost every key
- The cache effectively empties, and misses flood the database
- So naive modulo sharding cannot handle changing cluster size

> **Modulo sharding breaks on resize**
> 
> The fatal flaw of hash mod N is that changing the node count reshuffles nearly all keys, emptying the cache exactly when you scale. This single problem is why consistent hashing was invented.

This is why teams sometimes discover the problem the hard way, adding a cache node during a traffic spike to help, only to watch the cache empty and the database fall over.

To make it concrete, with three nodes the key user 42 might hash to 7, and 7 mod 3 is 1, so it lives on node 1. Add a fourth node and 7 mod 4 is 3, so the same key now belongs on node 3, even though its data never moved.

Multiply that by every key in the cache and you see why a single node addition triggers a near total cache miss. The scheme is only stable while the node count never changes, which is never true in production.

---

## 5. Consistent Hashing

Consistent hashing is the elegant solution to the resizing problem, and it is one of the most important ideas in distributed systems. It makes adding or removing a node move only a small fraction of keys, instead of almost all of them.

![With consistent hashing, changing one node moves only a small slice of keys](../images/distributed-caching/1785279729442-130196850.png)

The idea is to hash both the nodes and the keys onto the same circular space, a ring. To find which node owns a key, you hash the key to a point on the ring and walk clockwise until you hit a node. That node owns the key.

The magic is what happens on a change. When you add a node, it takes over only the keys between it and the previous node on the ring, and everything else stays exactly where it was. When a node leaves, only its keys move, to the next node clockwise. Instead of remapping almost everything, you remap roughly one over N of the keys.

- Nodes and keys are hashed onto the same circular ring
- A key is owned by the first node clockwise from its position
- Adding or removing a node moves only the keys in one arc
- Roughly one over N of keys move on a change, not nearly all

> **Consistent hashing is the key idea**
> 
> Consistent hashing turns a resize from a cache emptying catastrophe into a minor reshuffle of a small slice of keys. It is the technique that makes elastic distributed caches, and much of distributed systems, possible.

The property to remember is that the fraction of keys that move on a change is about one over the number of nodes, so in a large cluster a single node change disturbs only a tiny slice.

That property is what makes a distributed cache elastic: you can grow or shrink the cluster to match demand without a painful cache wide reshuffle each time.

Consistent hashing came out of work at Akamai in the late 1990s for exactly this kind of problem, distributing web content across a changing set of caches, and it has been foundational ever since.

A close cousin worth knowing is rendezvous hashing, which reaches the same goal, minimal movement on change, by having each key pick the highest scoring node. Both solve the resize problem, and interviewers are happy to hear either.

---

## 6. Virtual Nodes

Plain consistent hashing has a subtle weakness: with only a few nodes placed randomly on the ring, the arcs between them can be very uneven, so some nodes get a much larger share of keys than others. This imbalance is called skew.

The fix is virtual nodes. Instead of placing each physical node at one point on the ring, you place it at many points, say a hundred, using a hundred hashed positions. Each physical node then owns many small arcs scattered around the ring rather than one large arc.

- Few nodes on the ring can create uneven arcs and unbalanced load
- Virtual nodes place each physical node at many points on the ring
- This averages out the arcs, giving each node a balanced share
- It also makes rebalancing smoother when a node joins or leaves

Virtual nodes also make failures graceful. When a physical node dies, its many small arcs are absorbed by many different neighbors, spreading the extra load evenly across the cluster rather than dumping it all on one unlucky node. Real systems almost always use virtual nodes for this reason.

> **Virtual nodes balance the ring**
> 
> A few real nodes on a ring get uneven shares. Giving each node many virtual positions smooths the distribution and spreads both load and failure recovery evenly, which is why production systems always use them.

The number of virtual nodes per physical node is a tuning knob. More virtual nodes give a smoother distribution but cost a little more memory and bookkeeping, and a hundred or so per node is a common sweet spot.

Virtual nodes also make it easy to run mixed hardware. A bigger machine can simply be given more virtual nodes, so it takes a proportionally larger share of the keys, which is called weighting.

In practice the client or cluster stores the ring of virtual nodes and does a fast lookup to find the owner, so all this structure costs is a little memory and a binary search.

---

## 7. Replication for Availability

Sharding spreads data out, but on its own it does not protect against a node dying. If each key lives on exactly one node and that node fails, the keys it held are simply gone. Replication fixes this by keeping copies of each shard on more than one node.

![Each shard keeps a primary and one or more replicas for availability](../images/distributed-caching/1785279731855-587937506.png)

The common pattern is a primary and replicas per shard. The primary handles writes and serves reads, and one or more replicas hold copies of the same data. If the primary fails, a replica is promoted to take its place, and the shard keeps serving with little interruption.

- Replication keeps copies of each shard on multiple nodes
- A primary handles writes, replicas hold synchronised copies
- If the primary fails, a replica is promoted to replace it
- Replicas can also serve reads, adding read throughput

Replication trades memory and consistency for availability. You spend extra memory holding copies, and you must decide how strictly the replicas track the primary, but in return a single node failure no longer loses data or takes a shard offline. For a cache that the whole system depends on, that resilience is usually worth the cost.

> **Sharding scales, replication survives**
> 
> Sharding gives you capacity, replication gives you availability. You need both: sharding so the cache can grow, replication so a single node failure does not lose a slice of it.

There is a consistency choice in how replicas are kept up to date. Synchronous replication waits for replicas to confirm each write, which is safe but slower, while asynchronous replication acknowledges immediately and lets replicas catch up, which is fast but can lose the last few writes on a failure.

For a cache, asynchronous replication is usually fine, because the source of truth is the database, so a lost cache write is at worst a cache miss, not lost data.

---

## 8. Handling Node Failures

Nodes will fail, so a distributed cache has to detect failures and recover from them without a human in the loop.

- Detection: the cluster uses heartbeats or health checks to notice a node is down
- Failover: if the failed node had replicas, one is promoted to primary for its shards
- Rebalancing: with consistent hashing, the failed node keys shift to their neighbors automatically
- Recovery: when the node returns or a replacement joins, it takes on a share of the keys again

The combination of consistent hashing and replication makes failure handling graceful. Consistent hashing means a failed node keys move to just a few neighbors rather than shuffling the whole cluster, and replication means those keys still exist as copies, so they are not lost, only relocated.

The moved keys do need to be repopulated from the database as they are first requested, so a failure causes a brief bump in misses, which is another reason replicas and gradual warming matter.

There is still a cost to a failure: the keys that move may briefly miss until they are repopulated, adding a little database load. But with virtual nodes spreading that load and replicas preserving the data, a single failure is a small ripple rather than an outage.

> **Design for nodes dying**
> 
> In a distributed cache, node failure is normal, not exceptional. Consistent hashing localises the disruption and replication preserves the data, so the cluster heals itself with only a small, temporary cost.

A subtle danger during failover is a partition, where nodes lose contact but are all still alive, risking a split brain with two primaries. Clusters guard against this with a quorum, requiring a majority to agree before promoting a replica.

Clusters track which nodes are alive using heartbeats or a gossip protocol, where nodes continuously share what they know about each other, so the whole cluster converges on an up to date view of membership.

---

## 9. Hot Keys and Skew

Even with perfect sharding, one problem can wreck a distributed cache: a hot key. This is a single key so popular that the traffic to it alone overwhelms whichever node owns it.

![A single extremely popular key can overload the one node that owns it](../images/distributed-caching/1785279733725-873942662.png)

Sharding balances keys across nodes, but it cannot balance the load of one key, because that key lives on one node. If a celebrity profile or a viral post is being read a million times a second, all of that lands on a single node, which becomes a hot shard while the others sit idle.

Skew can also come from the key design itself. If keys are not hashed well, or many keys share a prefix that routes them together, load piles onto a few nodes even without a single viral key.

- A hot key is a single key with a disproportionate share of traffic
- Sharding cannot split one key across nodes, so its owner is overloaded
- The result is a hot shard: one node saturated while others are underused
- Skew, where some keys or nodes are far busier than others, is the general form of this problem

The fixes involve breaking the single point. You can replicate the hot key to several nodes and spread reads across them, cache it locally on each client so it does not hit the cluster at all, or split it into multiple sub keys. Detecting hot keys through monitoring is the first step, because you cannot fix a hot shard you cannot see.

> **Balanced keys, unbalanced load**
> 
> Sharding balances the number of keys, not the traffic. A single hot key can still overload one node, so real systems detect hot keys and replicate or locally cache them to spread that load.

A common and effective fix is a small local cache in front of the distributed one, sometimes called a near cache. The hottest keys are served from the application memory itself, so they never even reach the cluster, which neatly absorbs hot key traffic.

Detecting the hot key in the first place relies on per key metrics, so investing in monitoring that surfaces the busiest keys is what makes the fix possible at all.

---

## 10. Client-Side vs Server-Side Sharding

A practical question is who computes which node owns a key. There are two broad answers, and the difference shapes how the cluster is deployed.

- Client side sharding: the client library knows the nodes and hashes the key itself, then talks directly to the right node
- Server side or proxy sharding: the client talks to any node or a proxy, which routes the request to the correct node
- Client side is fast, with no extra hop, but every client must know the cluster layout
- Proxy based is simpler for clients and centralises routing, at the cost of an extra hop

Client side sharding is efficient because there is no middleman, but it couples every client to the cluster topology, so a change has to propagate to all of them. A proxy or a smart cluster hides the layout behind a single endpoint, which is simpler to operate but adds a network hop and a component to run.

Real systems land in different places. Some use smart clients that track the cluster, some use a proxy layer, and some, like Redis Cluster, have the nodes themselves redirect a client to the right node. All three are ways to answer the same question of who owns the routing logic.

A popular middle ground is the two tier or near cache setup: a fast local cache in each application instance backed by the shared distributed cache. Local hits are instant, misses fall through to the cluster, and the cluster falls through to the database.

This layering also softens the read your writes problem, where a client should see its own recent write, since the local tier can hold the fresh value the client just wrote.

The tradeoff of a near cache is a second place data can be stale, so its entries need short lifetimes or invalidation, which is a theme the cache consistency and invalidation pages pick up.

---

## 11. Popular Distributed Caches

The concepts show up in a handful of widely used systems, each with its own take.

| System | Style | Notable for |
|---|---|---|
| Redis Cluster | Sharded with replicas | Hash slots, primary and replica failover, rich data types |
| Memcached | Simple sharded cache | Client side sharding, very fast, no persistence |
| Amazon ElastiCache | Managed | Hosted Redis or Memcached, handles ops for you |
| Hazelcast | In memory data grid | Distributed cache plus compute, common in Java |

Redis Cluster is the common heavyweight. It splits the key space into sixteen thousand or so hash slots spread across the nodes, keeps replicas for failover, and has nodes redirect clients to the right place. Memcached is deliberately simpler, a plain sharded cache where the client picks the node and there is no replication or persistence.

Managed services like ElastiCache remove the operational burden entirely, running the cluster, handling failover, and scaling for you. For most teams that do not want to operate a cache fleet, a managed option is the pragmatic choice.

The general takeaway is to lean on proven systems and managed services for distributed caching, since the failure and resize handling is subtle and easy to get wrong by hand.

Redis Cluster is worth one concrete detail: it divides the key space into 16384 fixed hash slots and assigns ranges of slots to nodes, which is a form of consistent hashing that makes moving data between nodes a matter of moving slots.

Memcached, by contrast, pushes the sharding entirely to the client and keeps the server dead simple, which is part of why it is so fast and easy to reason about.

Amazon ElastiCache and similar managed services wrap these engines with automated failover, scaling, and backups, which is why most teams reach for a managed cache rather than operating a cluster themselves.

---

## 12. Consistency and Tradeoffs

Distributing a cache introduces the same hard tradeoffs as any distributed system, and it is important to be honest about them.

With replication, there is a consistency question: after a write to the primary, replicas take a moment to catch up, so a read from a replica might briefly return stale data. Most caches accept this eventual consistency, because a cache is already a slightly stale copy of the database, so a little more staleness is usually fine.

- Replication brings eventual consistency, replicas can lag the primary briefly
- A cache is already a stale copy, so mild staleness is often acceptable
- Strong consistency across nodes is possible but slower and rarely needed for a cache
- Adding nodes helps capacity but also adds coordination and failure modes

The general lesson is that distribution is not free. It buys scale and resilience, but it adds moving parts, network hops, consistency questions, and operational complexity. You distribute a cache when a single node genuinely cannot cope, not by default, because a simple single node cache is far easier to run.

> **Distribution has a price**
> 
> A distributed cache scales and survives failures, but it adds consistency and operational complexity. Reach for it when one node cannot hold the data or the load, not before.

This is really the CAP theorem showing up for caches. Under a network partition you must choose between staying available with possibly stale data or staying consistent by refusing some reads, and for a cache, availability with mild staleness is almost always the right call.

The comforting part is that a cache is a performance optimisation, not the system of record, so choosing availability and eventual consistency rarely causes real harm.

The one exception is data where a stale read is genuinely dangerous, like a permission check, in which case you either skip the cache for it or invalidate very aggressively.

---

## 13. Common Mistakes

Distributed caches fail in a few predictable ways, almost all tied to the topics above.

- Using naive hash mod N, so scaling the cluster empties the cache and floods the database
- Skipping virtual nodes, leaving load unevenly spread across nodes
- Ignoring hot keys, so one popular key overloads a single node no matter how many you add
- No replication, so a single node failure loses a slice of the cache and hammers the backend
- Not planning for the failure flood, where losing cache capacity suddenly overwhelms the database
- Distributing prematurely, taking on cluster complexity a single node could have handled

The recurring theme is that the hard parts of a distributed cache are about change and failure, not the happy path. A cluster that works when everything is stable can still fall over when a node is added or lost, so the real design work is making resize and failure smooth, with consistent hashing, virtual nodes, replication, and hot key handling.

> **The happy path is easy**
> 
> Any distributed cache works when nodes are stable. The engineering is in surviving resize and failure gracefully, which is exactly what consistent hashing, replication, and hot key handling are for.

It is also easy to under provision monitoring. Without per node and per key metrics, a hot shard or an unbalanced ring is invisible until it causes an incident, so observability is part of a correct distributed cache, not an extra.

A pragmatic path is to start with a single node plus one replica, and only move to a full sharded cluster when you can measure that one node genuinely cannot hold the data or the load.

Growing this way, single node, then add a replica, then shard, means you only pay for each layer of complexity once you have proven you need it.

In the end, a distributed cache is a balance: it buys scale and resilience, and you take on partitioning, replication, and failure handling as the price, adding each piece only when the workload demands it.

---

## 14. HLD Interview: How to Talk About This

Distributed caching is a rich interview topic that quickly reveals whether you understand distributed systems, so hit the key ideas clearly.

**Shard, then fix the resize problem:** I shard by hashing keys across nodes, and I use consistent hashing so adding or removing a node moves only a small fraction of keys instead of emptying the cache.

**Balance with virtual nodes:** I use virtual nodes so each physical node owns many small arcs of the ring, which keeps load even and spreads failure recovery.

**Replicate for availability:** I keep a primary and replicas per shard so a node failure promotes a replica instead of losing data, and I mention that a lost cache can flood the database.

**Call out hot keys:** I note that sharding balances keys but not the traffic to one key, so I detect hot keys and replicate or locally cache them to avoid a hot shard.

**Reach for consistent hashing by name:** Saying I shard with consistent hashing and virtual nodes, replicate each shard, and handle hot keys with a near cache signals real distributed systems depth, not just cache buzzwords.

The whole topic really rests on two ideas working together: consistent hashing to place keys stably as the cluster changes, and replication to survive the loss of any single node.

Get those two right, add virtual nodes for balance and hot key handling for skew, and a distributed cache becomes a dependable, elastic layer rather than a fragile one.
