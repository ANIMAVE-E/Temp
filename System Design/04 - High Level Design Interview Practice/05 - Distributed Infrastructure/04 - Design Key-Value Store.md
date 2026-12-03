# Design Key-Value Store

*High Level Design Interview Practice › Distributed Infrastructure*

Difficulty: **Hard** · Asked: **High** · Companies: Amazon, Google, Redis Labs · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-key-value-store

## 1. Problem Statement

Ask any large engineering organization what sits underneath their session store, their shopping cart, or their user-preferences service, and there is a decent chance the answer is a distributed key-value store: something built in the spirit of Amazon's Dynamo or Apache Cassandra. It has a deceptively small API, usually just **get** and **put** keyed by a single identifier, but underneath that simplicity is one of the richest problems in all of distributed systems: how do you keep data available and fast across a fleet of machines, any of which can fail at any moment, without ever losing a write or serving obviously wrong data?

This is not a question about clever query languages or complex joins. There are no joins here at all. It is a question about **partitioning** (which machine owns which piece of the keyspace), **replication** (how many copies of each piece of data exist, and where), and **failure handling** (what happens the instant one of those machines goes quiet). Get those three things right and the rest of the system nearly falls into place.We are going to design a distributed, horizontally-scalable key-value store that supports simple get and put operations, tolerates individual node failures without losing data, and lets the operator tune how strongly consistent versus how available the system behaves, because as we will see, you genuinely cannot have maximum amounts of both at the same time.

---

## 2. Functional Requirements

- **Put:** store a value under a given key, replicated across multiple nodes for durability.
- **Get:** retrieve the value stored under a given key.
- **Delete:** remove a key and its value.
- **Automatic partitioning:** keys are automatically distributed across all nodes in the cluster without manual sharding by the client.
- **Elastic membership:** nodes can join or leave the cluster, and the system rebalances data without a full outage.

Notice how short this list is. That brevity is the whole point of a key-value store: **the API surface is intentionally tiny so that the underlying engine can focus entirely on being fast, available, and resilient**, rather than on expressive query capability.

---

## 3. Non-Functional Requirements

- **High availability:** the cluster should keep serving both reads and writes even while some nodes are down.
- **Horizontal scalability:** adding nodes should linearly increase capacity and throughput, without a central bottleneck.
- **Tunable consistency:** different applications built on top of this store have different needs, so consistency strength should be a per-operation dial, not a fixed global setting.
- **Low latency:** single-digit-millisecond reads and writes for the common case.
- **Durability:** an acknowledged write should not be lost, even if the node that first received it crashes moments later.

| Requirement | Target |
|---|---|
| Read/write latency (p99) | Under 10ms |
| Availability | 99.99% (about 52 minutes of downtime a year) |
| Replication factor | 3 (configurable) |
| Write throughput per node | ~10,000/sec |
| Cluster size | Tens to hundreds of nodes |

---

## 4. Clarifying Questions

- Does the system need to support range queries (scanning keys in order), or is it strictly single-key lookups?
- What consistency model should the default configuration favor: strong or eventual?
- How large can a single value be, and does the system need to support values in the megabyte range?
- Should the system support multi-datacenter replication, or is a single-region cluster sufficient?
- Is there a need for transactions across multiple keys, or is every operation scoped to exactly one key?

---

## 5. Assumptions & Constraints

- Operations are single-key only; there are no multi-key transactions.
- Values are relatively small, under a few hundred kilobytes, which is the sweet spot this kind of store is built for.
- The replication factor N is 3 by default, with W (write quorum) and R (read quorum) independently configurable per keyspace.
- The system runs within a single region for this design, with multi-region replication noted as a future extension.
- Conflict resolution defaults to last-write-wins for simplicity, with vector clocks available as an opt-in for applications that need to detect and resolve concurrent writes themselves.

---

## 6. Capacity Estimation

### 6.1 Traffic Estimates

Consider a cluster backing a mid-size application with **50 million keys** and a combined read-plus-write rate of **100,000 operations per second** at peak, split roughly 70 percent reads and 30 percent writes. That works out to about 70,000 reads per second and 30,000 writes per second. Spread across a cluster of, say, **20 nodes**, each node needs to sustain roughly 100,000 divided by 20, which is **5,000 operations per second**, well within reach of a single well-tuned node handling in-memory-plus-SSTable storage.

![A split showing roughly 70 percent of traffic being reads and 30 percent being writes](../images/design-key-value-store/1785228255996-204052245.png)

### 6.2 Storage Estimates

If the average key-value pair is 1KB, 50 million keys is **50GB of logical data**. With a replication factor of 3, the actual physical storage requirement triples to **150GB total across the cluster**, or about 150GB divided by 20 nodes, which is **7.5GB per node**, comfortably fitting on a single machine's disk with plenty of headroom for growth.

| Metric | Estimate |
|---|---|
| Total keys | 50 million |
| Peak operations/sec | 100,000 (70k reads, 30k writes) |
| Cluster size | 20 nodes |
| Per-node throughput | ~5,000 ops/sec |
| Logical storage | 50GB |
| Physical storage (3x replication) | 150GB total, ~7.5GB/node |

---

## 7. High-Level Architecture

Every request, whether a get or a put, starts at a **coordinator**, which in this design is not a special, separate machine but simply whichever storage node the client happens to talk to first (any node can act as coordinator for any key, which is important for avoiding a single point of failure). The coordinator hashes the key to figure out which nodes on the ring own that key's data, forwards the request to the appropriate replicas, and waits for enough of them to respond before answering the client.

![A comprehensive architecture diagram showing a client talking to a coordinator, hashing the key onto a consistent hash ring, routing to three replica storage nodes that gossip with each other and run anti-entropy repair](../images/design-key-value-store/1785228247544-232199546.png)

Zooming into what happens during a single write, the request coordinator fans the write out to all N replicas simultaneously and only needs W of them to acknowledge before telling the client the write succeeded, which is the core mechanism behind the quorum model discussed in depth in section 18.

![A microservices-style zoom showing the client driver talking to a request coordinator, which writes to three replica nodes and waits for a write quorum of two acknowledgements, with a gossip membership service tracking node health in the background](../images/design-key-value-store/1785228249986-751089897.png)

Underlying the whole routing story is the consistent hash ring itself, which deserves its own close look.

![A zoomed-in view of the hash ring showing several virtual nodes placed around it, with a key hashing to a position and being assigned to the next virtual node found walking clockwise](../images/design-key-value-store/1785228252147-728127033.png)

---

## 8. Core Components

### 8.1 Coordinator

Not a dedicated service, but a role any storage node can play for any given request. It looks up which nodes own a key via the hash ring, forwards the operation, and aggregates responses. Making every node capable of coordinating avoids concentrating load or risk onto a small set of gateway machines.

### 8.2 Storage Node

Owns a contiguous range of the hash ring and holds the actual data for the keys that map into that range, using an internal storage engine (discussed in section 10) optimized for fast writes and reasonably fast point lookups.

### 8.3 Gossip Membership Service

Each node periodically exchanges a small amount of state (who is alive, who is suspected down, current ring layout) with a few random peers, and that state spreads through the cluster exponentially fast without ever needing a single central membership authority.

### 8.4 Anti-Entropy Repair Process

Runs continuously in the background, comparing what different replicas of the same data actually hold and reconciling any drift, catching the cases that hinted handoff alone does not cover.

---

## 9. API Design

- put(key, value, consistencyLevel) writes a value under a key, waiting for the requested write quorum before returning.
- get(key, consistencyLevel) reads the value under a key, waiting for the requested read quorum and resolving any version conflicts among the replicas that responded.
- delete(key) removes a key, implemented internally as a special tombstone write rather than an immediate physical delete, so the deletion itself can replicate correctly.

> **Why deletes are tombstones, not immediate removals**
> 
> If a node deletes a key locally and immediately forgets it ever existed, a later anti-entropy repair comparing it against a replica that still has the old value could mistake that old value for "missing data" and resurrect it. Writing a tombstone, a special marker meaning "this key was deleted at time T", and only physically removing it after enough time has passed for the deletion to have replicated everywhere, avoids that resurrection bug entirely.

---

## 10. Database Design

Internally, each storage node organizes its data the way most modern key-value engines do: an in-memory **memtable** absorbs writes first, since writing to memory is essentially free, and periodically flushes to an immutable, sorted **SSTable** on disk once it fills up. A background compaction process periodically merges older SSTables together, discarding overwritten and tombstoned data along the way.

![A diagram showing writes landing in an in-memory memtable, flushing to on-disk SSTables when full, with a background compaction process merging them over time](../images/design-key-value-store/1785228257582-798580556.png)

![An entity relationship style diagram showing a keyspace divided into partitions, each partition replicated onto multiple nodes with a defined role](../images/design-key-value-store/1785228286318-181835627.png)

---

## 11. Data Modeling Decisions

The single most important structural decision in this entire system is **how data gets spread across nodes**, and the answer is consistent hashing. Imagine mapping every node, and every key, onto points on a circle using a hash function. A key belongs to whichever node is the first one encountered walking clockwise from the key's position. The elegant part is what happens when a node joins or leaves: only the keys between the new node and its immediate neighbor need to move, not the entire keyspace, which is a dramatic improvement over naive modulo-based hashing, where adding a single node would reshuffle almost everything.

In practice, each physical node is represented by many **virtual nodes** scattered around the ring rather than a single point, which smooths out load distribution (without virtual nodes, an unlucky hash placement could leave one physical node responsible for a much larger arc of the ring than its peers) and makes rebalancing after a node join or leave spread evenly across many existing nodes instead of dumping all the migrated load onto one unlucky neighbor.

---

## 12. High-Level Data Flow

### 12.1 Write Flow

![A sequence diagram showing a client sending a put to a coordinator, which writes to three replica nodes and returns success once a write quorum of two acknowledgements is met](../images/design-key-value-store/1785228261342-44925929.png)

### 12.2 Read Flow

![A sequence diagram showing a client sending a get to a coordinator, which reads from two replica nodes and returns the value once a read quorum is met](../images/design-key-value-store/1785228262938-751726633.png)

---

## 13. Detailed Workflows

The interesting workflows in this system are the ones where something goes slightly wrong, since the happy path (write to N nodes, read from N nodes, everyone agrees) is almost too simple to be worth walking through.

![A worked-example sequence diagram: a coordinator writes to node 1 and node 3 successfully, but node 2 is temporarily down, so node 1 stores a hint on node 2's behalf, and delivers it once node 2 recovers](../images/design-key-value-store/1785228264593-392934166.png)

Picture a write with N equals 3 landing while **Node 2** is momentarily unreachable, perhaps mid-restart after a routine deploy. The coordinator successfully writes to Node 1 and Node 3, easily satisfying a write quorum of W equals 2, and returns success to the client immediately, since two out of three replicas is enough. Rather than simply giving up on Node 2 entirely, Node 1 stores a small **hint**, essentially a note saying "this write belongs to Node 2, please deliver it once it is back." A few minutes later, when Node 2 rejoins the cluster and its gossip heartbeat is seen again, Node 1 delivers the queued hint, and Node 2 catches up to full consistency without ever needing an expensive full repair.

If Node 2 stays down long enough that the hint itself expires before delivery, that is exactly what the background anti-entropy repair process (using Merkle trees, discussed in section 20) is there to catch, comparing replicas at a coarser granularity and reconciling anything that hinted handoff missed.

---

## 14. Caching Strategy

The memtable itself already functions as a natural, always-warm cache for the most recently written data, since any read for a key still sitting in the memtable is served straight from memory without touching disk at all. Beyond that, application teams building on top of this store are encouraged to add their own read-through cache layer in front of it for extremely hot, read-heavy keys, the same way one might in front of a traditional database, since a distributed key-value store optimized for durability and availability is not automatically the fastest possible read path for a single wildly popular key.

---

## 15. Message Queues & Async Processing

Gossip itself is a lightweight, continuous, asynchronous background process, not something any client request waits on. Anti-entropy repair likewise runs as a scheduled background job per node, comparing Merkle tree hashes of its data against a peer's and only transferring the specific key ranges that actually differ, rather than a full, expensive data dump between every pair of replicas.

---

## 16. Load Balancing Strategy

![A diagram showing client drivers spreading requests across a pool of coordinator-capable nodes](../images/design-key-value-store/1785228272612-138550162.png)

Because any node can coordinate any request, load balancing largely happens for free: a smart client driver can maintain its own view of the ring and either talk directly to a replica that actually owns the key (skipping an extra network hop entirely) or round-robin across the cluster if it prefers simplicity over that optimization.

---

## 17. Scaling Strategy

![A flowchart showing a decision to add a node to the ring once load per node crosses a target threshold](../images/design-key-value-store/1785396013269-671827754.png)

Scaling this system is, almost by design, just a matter of adding more nodes to the ring. Consistent hashing ensures that adding one new node only requires migrating roughly 1 divided by (number of nodes) of the total data, a small, bounded amount of rebalancing rather than a disruptive full reshuffle.

---

## 18. Database Scaling

![A diagram showing an N equals 3, W equals 2, R equals 2 configuration satisfying the W plus R greater than N rule, guaranteeing strongly consistent reads](../images/design-key-value-store/1785228259142-778174549.png)

Replication in this system is governed by three numbers: **N**, how many replicas of each piece of data exist; **W**, how many replicas must acknowledge a write before it is considered successful; and **R**, how many replicas must respond to a read before it is returned to the client. With N equals 3, W equals 2, and R equals 2, the classic rule **W plus R greater than N** holds (2 plus 2 equals 4, which is greater than 3), which mathematically guarantees that any read quorum and any write quorum share at least one overlapping replica, meaning a read is guaranteed to see the most recent successful write. Tune W and R lower (say W equals 1, R equals 1) and you get lower latency and higher availability at the cost of that overlap guarantee, which is the tunable consistency knob mentioned back in the non-functional requirements.

![A diagram showing the node that owns a key, with its replicas placed on the next nodes clockwise around the ring](../images/design-key-value-store/1785228276079-640290753.png)

---

## 19. Consistency & Availability

![A CAP theorem diagram showing this system choosing availability with partition tolerance, achieving tunable consistency rather than strict consistency](../images/design-key-value-store/1785228277666-367970630.png)

This is the textbook CAP theorem teaching example. **Partition tolerance is not optional**, a network will partition eventually no matter how good the infrastructure is, so the real choice is between consistency and availability during that partition. This design defaults to **AP (available, partition tolerant)** with tunable consistency layered on top through the W and R quorum knobs from the previous section, rather than forcing a single global CP or AP choice. An application that genuinely needs strong consistency can set W and R high enough to guarantee overlap; an application that prizes low latency above all else can set them low and accept a small, well-understood risk of reading slightly stale data.

---

## 20. Reliability & Fault Tolerance

![A Merkle tree diagram showing a root hash built from left and right subtree hashes, which are themselves built from leaf hashes over ranges of keys](../images/design-key-value-store/1785228270635-338247812.png)

![A node with data and two replicas, with traffic shifting to a replica if the primary node fails](../images/design-key-value-store/1785228279260-387821748.png)

Hinted handoff (section 13) handles brief outages gracefully. Longer outages or genuinely lost hints are caught by **anti-entropy repair**, which uses a Merkle tree, a hash tree where each parent node's hash is derived from its children's hashes, to compare two replicas efficiently: if two replicas' root hashes match, their data is identical and no further comparison is needed at all; if they differ, the mismatch can be narrowed down to the specific subtree, and eventually the specific key range, that actually differs, without ever needing to compare every single key directly.

---

## 21. Security Considerations

Client-to-node and node-to-node traffic should run over TLS, since gossip and replication traffic carries the actual data being stored. Authentication should be enforced at the client-driver level with per-keyspace credentials, and authorization should scope which keyspaces a given credential can read from or write to, since a multi-tenant deployment of this store might host unrelated teams' data on the same physical cluster.

---

## 22. Monitoring & Observability

The metrics that matter most here are **per-node latency percentiles** (a single slow node drags down every quorum operation that touches it), **hinted handoff queue depth** (a growing queue signals a node has been down longer than expected), **gossip convergence time** (how quickly the cluster agrees on membership changes), and **repair lag** (how far behind the anti-entropy process has fallen). A sudden divergence between two replicas' data, caught by monitoring the repair process's findings, is often the earliest signal that something is subtly wrong somewhere in the write path.

---

## 23. Bottlenecks & Single Points of Failure

![A map of two bottlenecks: a coordinator overwhelmed by fan-out writes, fixed by letting any node coordinate to spread the load, and a few extremely hot keys, fixed by client-side caching in front of the store](../images/design-key-value-store/1785228280995-622475580.png)

Because any node can coordinate, there is no single fixed gateway to become a bottleneck the way there would be in a system with dedicated coordinator machines. The more realistic pressure point is a small number of extremely hot keys landing on the same handful of physical nodes, since consistent hashing guarantees even distribution of the keyspace but says nothing about even distribution of access frequency.

---

## 24. Trade-Offs

![A comparison of last-write-wins conflict resolution using timestamps versus vector clocks tracking causal history](../images/design-key-value-store/1785228266566-566782619.png)

When two writes to the same key happen concurrently on different replicas (both unaware of each other, which is entirely possible in a distributed system with no single writer lock), something has to decide which one wins. **Last-write-wins**, simply comparing timestamps and keeping the newer one, is simple to implement and reason about, but it can silently discard a legitimate concurrent write if clocks are even slightly skewed. **Vector clocks** track the causal history of a value across replicas precisely enough to detect true concurrency (as opposed to one write happening-before another), but push the actual conflict-resolution decision up to the application, which now has to know how to merge two conflicting versions of its own data.

![A gossip protocol diagram showing nodes exchanging heartbeats with a few random peers, with state spreading indirectly to nodes not directly contacted](../images/design-key-value-store/1785228268266-541850865.png)

The choice of **gossip over a centralized membership service** is itself a trade-off: gossip has no single point of failure and scales gracefully as the cluster grows, at the cost of membership changes taking a small, bounded amount of time to fully propagate, rather than being instantly consistent everywhere the moment they happen.

---

## 25. Cost Optimization

![A cost breakdown dominated by disk storage multiplied by the replication factor, plus compute for the coordinator and node processes](../images/design-key-value-store/1785228282600-440437979.png)

Replication is the dominant cost driver, since a replication factor of 3 means paying for three times the raw storage of the logical data. Tiering older, cold key ranges onto cheaper storage classes, and compacting SSTables aggressively to reclaim space from tombstoned and overwritten data, are the two most effective levers for controlling that cost without touching the replication factor itself, which exists for durability reasons that should not be compromised lightly.

---

## 26. Edge Cases

- A network partition splits the cluster into two halves, each still able to talk to a quorum of its own local nodes but not the other half, requiring the operator to decide in advance how the system should behave during a true split-brain scenario.
- A node rejoins the cluster after being down long enough that its hinted handoff queue elsewhere has already expired, requiring a full anti-entropy repair to catch it back up rather than a quick hint replay.
- A client writes with a low consistency level (W equals 1) and then immediately reads with a low consistency level (R equals 1) from a different replica that has not yet received that write, legitimately reading stale data, which the client needs to be prepared for given the consistency level it chose.
- Clock skew between nodes causes last-write-wins conflict resolution to pick the "wrong" (chronologically earlier but timestamp-later) write.

---

## 27. Production Considerations

![A canary deployment flowchart rolling new node software to one canary node first, promoting to a full rolling upgrade if healthy or halting if unhealthy](../images/design-key-value-store/1785228284550-573676644.png)

Upgrading the storage engine itself needs a careful **rolling upgrade**: one node at a time, verified healthy via gossip and repair metrics before moving to the next, since taking down too many nodes simultaneously risks dropping below the write or read quorum for some slice of the keyspace. A canary node running the new version first, watched closely before the rest of the fleet follows, catches most regressions before they become cluster-wide.

---

## 28. Future Improvements

- Multi-datacenter replication, extending the same quorum ideas across regions with datacenter-aware quorum placement.
- Range queries and secondary indexes, layered carefully on top of the existing single-key model without compromising its simplicity.
- Automatic conflict resolution strategies beyond plain last-write-wins, such as CRDTs for specific well-understood data types like counters and sets.
- Tiered storage that automatically moves cold data to cheaper backends without any change to the client-facing API.

---

## 29. Follow-Up Questions

- How would you extend this design to support secondary indexes, given the base model only supports lookup by primary key?
- What changes if the system needs to support multi-key transactions with atomicity guarantees across keys that may live on different nodes?
- How would you detect and handle a true network split, where two halves of the cluster each believe they still have quorum?
- How would per-datacenter quorum work if this cluster spanned three geographic regions instead of one?

---

## 30. Final Architecture Diagram

Bringing every mechanism together: a client driver talks to a coordinator, which resolves the key through the consistent hash ring to its replica set, writes fan out with hinted handoff covering any temporarily unreachable replica, gossip keeps every node aware of cluster membership, anti-entropy repair reconciles any drift in the background, and monitoring watches the whole thing.

![A final, complete architecture diagram showing a client driver, coordinator, consistent hash ring, four storage nodes gossiping with each other, a hint store for hinted handoff, anti-entropy repair, and monitoring](../images/design-key-value-store/1785396013271-823004233.png)

---

## Complete Code Implementation

The following classes illustrate the core mechanisms discussed above: the consistent hash ring, the quorum-based write coordinator, and a simple vector clock.

**java**

```java
import java.security.MessageDigest;
import java.util.SortedMap;
import java.util.TreeMap;

// A consistent hash ring mapping keys to nodes, using virtual nodes to
// smooth out load distribution across physical machines.
public class ConsistentHashRing {
    private final SortedMap<Long, String> ring = new TreeMap<>();
    private final int virtualNodesPerPhysicalNode;

    public ConsistentHashRing(int virtualNodesPerPhysicalNode) {
        this.virtualNodesPerPhysicalNode = virtualNodesPerPhysicalNode;
    }

    public void addNode(String nodeId) {
        for (int i = 0; i < virtualNodesPerPhysicalNode; i++) {
            long position = hash(nodeId + "#" + i);
            ring.put(position, nodeId);
        }
    }

    public void removeNode(String nodeId) {
        for (int i = 0; i < virtualNodesPerPhysicalNode; i++) {
            ring.remove(hash(nodeId + "#" + i));
        }
    }

    public String getOwner(String key) {
        long position = hash(key);
        SortedMap<Long, String> tail = ring.tailMap(position);
        Long ownerKey = tail.isEmpty() ? ring.firstKey() : tail.firstKey();
        return ring.get(ownerKey);
    }

    private long hash(String input) {
        try {
            MessageDigest md5 = MessageDigest.getInstance("MD5");
            byte[] digest = md5.digest(input.getBytes());
            long value = 0;
            for (int i = 0; i < 8; i++) {
                value = (value << 8) | (digest[i] & 0xff);
            }
            return value;
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
```

**python**

```python
import hashlib
from sortedcontainers import SortedDict

# A consistent hash ring mapping keys to nodes, using virtual nodes to
# smooth out load distribution across physical machines.
class ConsistentHashRing:
    def __init__(self, virtual_nodes_per_physical_node):
        self.ring = SortedDict()
        self.virtual_nodes_per_physical_node = virtual_nodes_per_physical_node

    def add_node(self, node_id):
        for i in range(self.virtual_nodes_per_physical_node):
            position = self._hash(f"{node_id}#{i}")
            self.ring[position] = node_id

    def remove_node(self, node_id):
        for i in range(self.virtual_nodes_per_physical_node):
            position = self._hash(f"{node_id}#{i}")
            if position in self.ring:
                del self.ring[position]

    def get_owner(self, key):
        position = self._hash(key)
        keys = self.ring.keys()
        idx = self.ring.bisect_left(position)
        if idx == len(keys):
            idx = 0
        return self.ring[keys[idx]]

    def _hash(self, value):
        digest = hashlib.md5(value.encode()).digest()
        return int.from_bytes(digest[:8], byteorder="big")
```

**cpp**

```cpp
#include <map>
#include <string>
#include <openssl/md5.h>
using namespace std;

// A consistent hash ring mapping keys to nodes, using virtual nodes to
// smooth out load distribution across physical machines.
class ConsistentHashRing {
    map<unsigned long long, string> ring;
    int virtualNodesPerPhysicalNode;

    unsigned long long hashValue(const string& input) {
        unsigned char digest[MD5_DIGEST_LENGTH];
        MD5((const unsigned char*)input.c_str(), input.size(), digest);
        unsigned long long value = 0;
        for (int i = 0; i < 8; i++) {
            value = (value << 8) | digest[i];
        }
        return value;
    }

public:
    ConsistentHashRing(int virtualNodes) : virtualNodesPerPhysicalNode(virtualNodes) {}

    void addNode(string nodeId) {
        for (int i = 0; i < virtualNodesPerPhysicalNode; i++) {
            ring[hashValue(nodeId + "#" + to_string(i))] = nodeId;
        }
    }

    void removeNode(string nodeId) {
        for (int i = 0; i < virtualNodesPerPhysicalNode; i++) {
            ring.erase(hashValue(nodeId + "#" + to_string(i)));
        }
    }

    string getOwner(string key) {
        unsigned long long position = hashValue(key);
        auto it = ring.lower_bound(position);
        if (it == ring.end()) it = ring.begin();
        return it->second;
    }
};
```

The quorum coordinator implementing the write-quorum logic:

**java**

```java
import java.util.List;
import java.util.concurrent.*;

// Coordinates a write across N replicas, succeeding once W of them
// acknowledge, without waiting for the remaining, slower replicas.
public class QuorumCoordinator {
    private final int writeQuorum;

    public QuorumCoordinator(int writeQuorum) {
        this.writeQuorum = writeQuorum;
    }

    public boolean writeWithQuorum(List<StorageNode> replicas, String key, String value) throws InterruptedException {
        ExecutorService pool = Executors.newFixedThreadPool(replicas.size());
        CountDownLatch latch = new CountDownLatch(writeQuorum);
        for (StorageNode replica : replicas) {
            pool.submit(() -> {
                boolean ok = replica.write(key, value);
                if (ok) latch.countDown();
            });
        }
        boolean metQuorum = latch.await(500, TimeUnit.MILLISECONDS);
        pool.shutdown();
        return metQuorum;
    }

    public interface StorageNode {
        boolean write(String key, String value);
    }
}
```

**cpp**

```cpp
#include <chrono>
#include <condition_variable>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

struct StorageNode {
    virtual bool write(const std::string& key, const std::string& value) = 0;
    virtual ~StorageNode() = default;
};

// Coordinates a write across N replicas, succeeding once W of them
// acknowledge, without waiting for the remaining, slower replicas.
class QuorumCoordinator {
public:
    explicit QuorumCoordinator(int writeQuorum) : writeQuorum_(writeQuorum) {}

    bool writeWithQuorum(const std::vector<StorageNode*>& replicas, const std::string& key, const std::string& value) {
        std::mutex mu;
        std::condition_variable cv;
        int acked = 0;
        bool quorumMet = false;

        std::vector<std::thread> threads;
        for (StorageNode* replica : replicas) {
            threads.emplace_back([&, replica]() {
                bool ok = replica->write(key, value);
                if (ok) {
                    std::lock_guard<std::mutex> lock(mu);
                    acked++;
                    if (acked >= writeQuorum_) { quorumMet = true; cv.notify_all(); }
                }
            });
        }

        {
            std::unique_lock<std::mutex> lock(mu);
            cv.wait_for(lock, std::chrono::milliseconds(500), [&] { return quorumMet; });
        }
        for (auto& t : threads) t.join();
        return quorumMet;
    }

private:
    int writeQuorum_;
};

```

**python**

```python
import threading
from concurrent.futures import ThreadPoolExecutor
from typing import List, Protocol


class StorageNode(Protocol):
    def write(self, key: str, value: str) -> bool: ...


# Coordinates a write across N replicas, succeeding once W of them
# acknowledge, without waiting for the remaining, slower replicas.
class QuorumCoordinator:
    def __init__(self, write_quorum: int):
        self._write_quorum = write_quorum

    def write_with_quorum(self, replicas: List[StorageNode], key: str, value: str) -> bool:
        acked = threading.Event()
        count = 0
        lock = threading.Lock()

        def do_write(replica: StorageNode) -> None:
            nonlocal count
            ok = replica.write(key, value)
            if ok:
                with lock:
                    count += 1
                    if count >= self._write_quorum:
                        acked.set()

        with ThreadPoolExecutor(max_workers=len(replicas)) as pool:
            for replica in replicas:
                pool.submit(do_write, replica)
            met_quorum = acked.wait(timeout=0.5)
        return met_quorum

```

A simple vector clock for detecting concurrent, conflicting writes:

**java**

```java
import java.util.HashMap;
import java.util.Map;

// Tracks causal history per node so the system can distinguish "this write
// happened before that one" from "these two writes were truly concurrent."
public class VectorClock {
    private final Map<String, Integer> versions = new HashMap<>();

    public void increment(String nodeId) {
        versions.merge(nodeId, 1, Integer::sum);
    }

    public boolean isConcurrentWith(VectorClock other) {
        boolean thisHasGreater = false;
        boolean otherHasGreater = false;
        for (String nodeId : union(other)) {
            int a = versions.getOrDefault(nodeId, 0);
            int b = other.versions.getOrDefault(nodeId, 0);
            if (a > b) thisHasGreater = true;
            if (b > a) otherHasGreater = true;
        }
        return thisHasGreater && otherHasGreater;
    }

    private Iterable<String> union(VectorClock other) {
        Map<String, Integer> merged = new HashMap<>(versions);
        merged.putAll(other.versions);
        return merged.keySet();
    }
}
```

**cpp**

```cpp
#include <map>
#include <set>
#include <string>

// Tracks causal history per node so the system can distinguish "this write
// happened before that one" from "these two writes were truly concurrent."
class VectorClock {
public:
    void increment(const std::string& nodeId) { versions_[nodeId]++; }

    bool isConcurrentWith(const VectorClock& other) const {
        bool thisHasGreater = false;
        bool otherHasGreater = false;
        std::set<std::string> allNodes;
        for (auto& [k, v] : versions_) allNodes.insert(k);
        for (auto& [k, v] : other.versions_) allNodes.insert(k);
        for (auto& nodeId : allNodes) {
            int a = versions_.count(nodeId) ? versions_.at(nodeId) : 0;
            int b = other.versions_.count(nodeId) ? other.versions_.at(nodeId) : 0;
            if (a > b) thisHasGreater = true;
            if (b > a) otherHasGreater = true;
        }
        return thisHasGreater && otherHasGreater;
    }

private:
    std::map<std::string, int> versions_;
};

```

**python**

```python
from typing import Dict


# Tracks causal history per node so the system can distinguish "this write
# happened before that one" from "these two writes were truly concurrent."
class VectorClock:
    def __init__(self):
        self._versions: Dict[str, int] = {}

    def increment(self, node_id: str) -> None:
        self._versions[node_id] = self._versions.get(node_id, 0) + 1

    def is_concurrent_with(self, other: "VectorClock") -> bool:
        this_has_greater = False
        other_has_greater = False
        for node_id in set(self._versions) | set(other._versions):
            a = self._versions.get(node_id, 0)
            b = other._versions.get(node_id, 0)
            if a > b:
                this_has_greater = True
            if b > a:
                other_has_greater = True
        return this_has_greater and other_has_greater

```

---

## Deliverables Recap

This design covers consistent hashing for automatic, minimal-disruption partitioning, quorum-based replication with tunable W and R for a configurable consistency-versus-availability trade, gossip for decentralized membership tracking, hinted handoff for short outages and Merkle-tree-based anti-entropy repair for longer ones, and a clear-eyed discussion of the CAP theorem trade-offs this design deliberately makes, together forming a store that stays available and fast even as individual nodes come and go.
