# Replication

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/replication

The previous lesson covered sharding splitting data across machines for capacity. This lesson covers replication a related technique that copies the same data across multiple machines specifically for reliability.

![A primary copy replicated to additional nodes staying reliable even if one node fails](../images/replication/1785844835422-665674788.png)

*This is exactly what replication does: it keeps copies of data across nodes so a single failure does not cause data loss.*

---

## 1. Introduction

### 1.1 What is it?

Replication keeps two or more identical copies of the same data on different nodes. Each copy is called a replica. The number of copies is the replication factor. With a replication factor of 3 every vector and its metadata exist on three machines so losing one machine loses nothing.

### 1.2 Why does it exist?

Disks fail. Cloud VMs get restarted for maintenance. Whole availability zones occasionally go down. If each shard lives on only one node then any of these events makes part of the collection disappear from search. Replication keeps the data available and also lets several nodes share the read traffic.

### 1.3 Why should you learn it?

When you create a collection in Qdrant Weaviate Milvus or Elasticsearch you set a replication factor and often a consistency level. These settings decide how many failures you survive how fresh reads are and how much storage you pay for. Understanding them helps you avoid both data loss and needless cost.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bank keeps your account record in its main data centre and a live copy in a disaster recovery site in another city. If the Mumbai site goes down the Chennai site keeps serving. Replication gives a vector database the same protection by keeping live copies of every shard on separate machines.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery app in India runs dish search on a single vector database node. During a Friday night rush the node is replaced by the cloud provider and dish search returns errors for twenty minutes. With a replication factor of 2 the second replica would have kept serving while the replacement node caught up.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Sharding from the previous lesson spreads data across nodes but each shard still has a single point of failure. Replication removes that single point. It also lets a busy collection serve more queries per second because reads can go to any replica.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Replica | A full copy of a shard stored on a different node |
| Replication factor | How many copies of each shard exist in total including the original |
| Primary or leader | In leader based systems the replica that accepts writes first and forwards them |
| Leaderless replication | Any replica can accept a write and replicas exchange changes with each other |
| Synchronous replication | A write is confirmed only after the required replicas have stored it |
| Asynchronous replication | A write is confirmed first and copied to replicas a little later |
| Replication lag | How far behind a replica is compared to the newest write |
| Consistency level | How many replicas must answer a read or confirm a write such as ONE QUORUM or ALL |
| Failover | Switching reads and writes to a healthy replica when a node fails |

### 3.2 Fundamental principles

A primary copy of shard 1 gets a replica copy stored on a different machine ensuring the same data exists in two separate places. Two rules matter. Replicas of the same shard must never sit on the same node or the same rack or zone where possible. Every write must reach enough replicas before it is confirmed or a failure right after the write can lose it.

![A primary copy of shard 1 having a replica copy on a different machine with the same data existing in two places](../images/replication/1785789237000-963608826.png)

*This duplication across machines is exactly what defines replication as a reliability technique.*

### 3.3 Important components

- Shards holding the data with one or more replicas each on separate nodes.
- A replication path such as a leader forwarding writes or replicas exchanging changes.
- A consistency setting that says how many replicas must confirm a write or answer a read.
- Health checks and a failover mechanism that stop sending traffic to a dead node.
- A repair process that brings a replica back up to date after it was offline.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends an insert or upsert for a vector.
> - The node that receives it forwards the write to every replica of the target shard.
> - The write is confirmed once the required number of replicas have stored it such as 2 out of 3.
> - Reads go to one or more healthy replicas depending on the read consistency level.
> - If a node fails health checks traffic moves to the other replicas and the failed node is repaired or replaced and then caught up.

### 4.2 Internal processing

Without replication a primary machine failure means data is lost or unavailable. With replication another copy takes over. Failover is not instant in every system. Health checks need a few seconds to notice a dead node and in leader based systems a new leader must be elected. Writes that were confirmed before the failure are safe only if they had already reached enough replicas.

![A primary machine failing with data being lost or unavailable without replication but a replica taking over seamlessly with replication](../images/replication/1785789238515-469405462.png)

*This seamless recovery is exactly the reliability benefit replication is designed to provide.*

### 4.3 Data flow

Writes flow from the client to the replicas of one shard. With synchronous replication the client waits for the required acknowledgements. With asynchronous replication the client gets an answer straight away and replicas catch up in the background which is faster but means a read from a lagging replica can miss the newest vector for a short time.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Read requests can be spread across all replicas so a collection with 3 replicas can serve roughly three times the queries of one copy as long as each node has enough CPU. Writes do not get this boost because every write must reach every replica.

![Many read requests being distributed across multiple replicas resulting in a faster overall response for everyone](../images/replication/1785789239954-124169537.png)

*This read performance boost is a valuable secondary benefit that comes alongside replication's primary reliability purpose.*

### 5.2 Component interaction

- Sharding from the previous lesson and replication are combined. A collection with 4 shards and a replication factor of 3 has 12 shard copies spread across the cluster.
- Persistence covered later in this module protects one node's data across restarts. Replication protects against losing the whole node.
- Compression covered in the next lesson reduces the storage cost that each extra replica adds.
- Backups are still needed because replication copies mistakes too. A bad delete reaches every replica.

### 5.3 Scalability considerations

Each extra replica multiplies storage and memory. A 300 GB index with a replication factor of 3 needs about 900 GB across the cluster. Writes also get slower because more nodes must confirm them. Most production clusters use a replication factor of 2 or 3 and spread the copies across availability zones.

### 5.4 Where it fits in production

Any customer facing RAG assistant or semantic search service should run with at least two replicas so a node restart during a deploy or a cloud maintenance event does not cause errors. Internal batch jobs and prototypes can often live with one copy plus backups.

---

## 6. Examples

### 6.1 Beginner example

A simulation of asynchronous replication. The replica applies writes from a log a little later so a read sent to it right after a write sees old data.

```python
primary, replica, pending = {}, {}, []

def write(doc_id, text):
    primary[doc_id] = text
    pending.append((doc_id, text))

def sync_replica():
    while pending:
        doc_id, text = pending.pop(0)
        replica[doc_id] = text

write("refund-policy", "Refunds take 7 days")
sync_replica()
write("refund-policy", "Refunds take 3 days")

print("Primary:", primary["refund-policy"])
print("Replica before sync:", replica["refund-policy"])
sync_replica()
print("Replica after sync:", replica["refund-policy"])

```

Output:

```text
Primary: Refunds take 3 days
Replica before sync: Refunds take 7 days
Replica after sync: Refunds take 3 days
```

The stale read is replication lag. Systems that need read your own writes either read from the leader or use a stronger consistency level.

### 6.2 Intermediate example

Why QUORUM works. With N replicas a write confirmed by W replicas and a read that asks R replicas always overlap when W plus R is greater than N. This code checks every possible set of nodes for N equal to 3.

```python
from itertools import combinations

nodes = ["n1", "n2", "n3"]
N = len(nodes)

for W, R in [(1, 1), (2, 1), (2, 2), (3, 1)]:
    always_overlap = all(
        set(w) & set(r)
        for w in combinations(nodes, W)
        for r in combinations(nodes, R)
    )
    print(f"W={W} R={R} W+R>N={W + R > N} read always sees latest write={always_overlap}")

```

Output:

```text
W=1 R=1 W+R>N=False read always sees latest write=False
W=2 R=1 W+R>N=False read always sees latest write=False
W=2 R=2 W+R>N=True read always sees latest write=True
W=3 R=1 W+R>N=True read always sees latest write=True
```

With W equal to 2 and R equal to 2 any read touches at least one replica that has the latest write and the cluster still works with one node down. This is the idea behind QUORUM consistency in leaderless databases such as Weaviate.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Elasticsearch and OpenSearch keep replica shards on different nodes from their primaries. The number_of_replicas setting can be changed on a live index so a team can raise replicas before a big sale day to handle more search traffic and lower them afterwards. The number of primary shards in contrast is fixed at index creation.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a replicated collection with a replication factor of 3 and a write quorum of 2. It shows failover on reads and a write being rejected when too few replicas are healthy.

```python
import itertools

class Replica:
    def __init__(self, name):
        self.name = name
        self.healthy = True
        self.data = {}

class ReplicatedCollection:
    def __init__(self, replication_factor=3, write_quorum=2):
        self.replicas = [Replica(f"node-{i}") for i in range(replication_factor)]
        self.write_quorum = write_quorum
        self._turn = itertools.cycle(range(replication_factor))

    def upsert(self, doc_id, vector):
        healthy = [r for r in self.replicas if r.healthy]
        if len(healthy) < self.write_quorum:
            raise RuntimeError(f"{len(healthy)} healthy replicas but quorum is {self.write_quorum}")
        for r in healthy:
            r.data[doc_id] = vector
        return len(healthy)

    def read(self, doc_id):
        for _ in self.replicas:
            r = self.replicas[next(self._turn)]
            if r.healthy and doc_id in r.data:
                return r.name, r.data[doc_id]
        raise RuntimeError("no healthy replica has this id")

col = ReplicatedCollection()
print("acks:", col.upsert("refund-policy", [0.9, 0.1]))
print("read:", col.read("refund-policy"))
print("read:", col.read("refund-policy"))

col.replicas[0].healthy = False
print("read after node-0 fails:", col.read("refund-policy"))
print("acks with node-0 down:", col.upsert("gst-invoice", [0.2, 0.8]))

col.replicas[1].healthy = False
try:
    col.upsert("upi-refund", [0.95, 0.05])
except RuntimeError as err:
    print("write rejected:", err)
print("still readable:", col.read("refund-policy"))

col.replicas[0].healthy = True
print("node-0 has gst-invoice:", "gst-invoice" in col.replicas[0].data)

```

Output:

```text
acks: 3
read: ('node-0', [0.9, 0.1])
read: ('node-1', [0.9, 0.1])
read after node-0 fails: ('node-2', [0.9, 0.1])
acks with node-0 down: 2
write rejected: 1 healthy replicas but quorum is 2
still readable: ('node-2', [0.9, 0.1])
node-0 has gst-invoice: False
```

### 7.2 Code explanation

- Each Replica has its own data dictionary and a healthy flag that stands in for a health check.
- upsert writes to every healthy replica and refuses the write when fewer than write_quorum replicas are up. Rejecting is safer than confirming a write that only one node holds.
- read takes turns across replicas so read load is spread and it skips any unhealthy node which is failover in its simplest form.
- The last line shows the catch. node-0 missed gst-invoice while it was down. Real systems run a repair step such as replaying the log or repair on read before trusting a returning node.

### 7.3 Best coding practices

- Set the write consistency so a confirmed write survives the loss of any one node.
- Place replicas of the same shard in different availability zones when the database supports it.
- Make clients retry on a different replica when one times out.
- Test failover by actually stopping a node in staging and watching error rates.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Qdrant has replication_factor and write_consistency_factor settings on a collection and a read consistency option on each search.
- Weaviate uses leaderless replication with a replication factor per collection and consistency levels ONE QUORUM and ALL.
- Milvus keeps durable data in object storage and can load a collection into memory on several query nodes with the replica_number option to add read capacity and availability.
- Elasticsearch and OpenSearch keep replica shards set by number_of_replicas.
- FAISS has an IndexReplicas class that copies one index to several devices such as GPUs to answer more queries in parallel.

### 8.2 Frameworks

Application frameworks such as LangChain and LlamaIndex do not replicate data themselves. They talk to the database endpoint. Point them at a load balanced cluster address rather than a single node address so a node failure does not break the client.

### 8.3 Tools

Kubernetes operators and Helm charts for Milvus Qdrant and Weaviate set replica placement and pod anti affinity so copies land on different nodes. Prometheus metrics expose replica health and lag. Chaos testing tools that kill pods help prove that failover works.

### 8.4 When to use each

Use a replication factor of 1 for development and offline experiments. Use 2 for most production services. Use 3 with QUORUM writes when losing any confirmed write is unacceptable or when you must survive a zone outage.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The service keeps working when a node or disk fails.
- Read throughput grows with the number of replicas.
- Rolling upgrades are possible because nodes can be restarted one at a time.
- Copies in another zone protect against a zone outage.

### 9.2 Drawbacks

- Storage and memory grow with the replication factor.
- Writes are slower because more replicas must confirm them.
- Asynchronous replicas can return stale results for a short time.
- Replication copies bad writes and deletes too so it does not replace backups.

### 9.3 Trade-offs

Sharding splits different data across machines for capacity while replication copies the same data across machines for reliability. Within replication the main trade off is consistency against speed. Stronger settings such as ALL make every read fresh but one slow replica slows every request. Weaker settings such as ONE are fast but can return stale data.

![Sharding splitting different data across machines for capacity and replication copying the same data across machines for reliability as different goals often used together](../images/replication/1785789241384-538056842.png)

*This complementary relationship is exactly why production systems typically combine both techniques.*

### 9.4 Common mistakes

- Never testing failover and finding out during a real outage that clients pointed at a single node.
- Placing all replicas in the same zone so one zone outage takes every copy down.
- Treating replicas as backups and having no way to undo a bad bulk delete.
- Using consistency level ONE for writes and then being surprised when a just written document is missing from search.

---

## 10. Best Practices

### 10.1 Industry standards

Run production collections with at least two replicas in different zones. Use QUORUM or an equivalent majority setting for writes that must not be lost. Keep separate backups or snapshots for recovery from human error.

### 10.2 Optimization techniques

Spread reads across replicas with the client or a load balancer. Increase replicas for read heavy workloads instead of making single nodes larger. Lower the read consistency for latency sensitive search where a few seconds of staleness is fine.

### 10.3 Performance recommendations

Watch replica lag and the p99 latency of writes. A rising lag usually means one replica is short of CPU or disk throughput. Make sure each replica has the same hardware so the slowest copy does not hold back quorum writes.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 Elasticsearch and OpenSearch

Each primary shard can have replica shards set with number_of_replicas. The cluster never places a replica on the same node as its primary and promotes a replica when a primary's node fails.

### 11.2 Qdrant

Qdrant collections take a replication_factor. The write_consistency_factor says how many replicas must confirm a write and each search can ask for a read consistency such as majority.

### 11.3 Weaviate

Weaviate replicates data without a leader. The client picks a consistency level of ONE QUORUM or ALL per request and stale replicas are repaired when inconsistencies are found.

### 11.4 Milvus

Milvus stores persisted data in object storage such as S3 or MinIO. For queries it can load the same collection on several query nodes through replica_number which adds both availability and read throughput.

### 11.5 FAISS from Meta

The FAISS library provides IndexReplicas which holds the same index on several GPUs or sub indexes and spreads queries across them. It is replication for throughput inside one process.

### 11.6 Managed services

Managed vector services handle replica placement for you. Pinecone pod based indexes exposed a replicas setting to raise query throughput while its serverless indexes manage capacity automatically.

A typical production setup has 3 nodes across 3 availability zones with a replication factor of 2 or 3 per shard. Writes use a majority consistency level. Clients connect through a load balancer and nightly snapshots go to object storage for recovery from mistakes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the ReplicatedCollection from section 7 into a small replicated vector search service and use it to explore failover replication lag and repair.

### 12.2 Step-by-step implementation

1. Store 1000 random vectors in a collection with a replication factor of 3 and a write quorum of 2.
2. Add a search method that runs brute force cosine search on whichever healthy replica answers.
3. Mark one replica unhealthy and confirm that search results stay the same.
4. Write 50 new vectors while one node is down then bring it back and count how many it is missing.
5. Add a repair method that copies missing ids from a healthy replica and check that all replicas match again.

### 12.3 Production-ready approach

In production use the database's own replication with replicas in separate zones. Automate failover tests in staging and keep scheduled snapshots outside the cluster.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical bugs are clients hard coded to one node address so failover never happens and writes confirmed with consistency ONE that vanish when that node dies before replicating. Another is a recovered node serving stale data because it rejoined before catching up.

### 13.2 Debugging techniques

If two searches for the same query return different results check whether they hit different replicas with different lag. Query each replica directly for the missing id and compare vector counts per replica.

### 13.3 Monitoring

Track the number of healthy replicas per shard replication lag write acknowledgement latency and failover events. Alert when any shard drops below its target replica count.

### 13.4 Logging

Log which replica served each request and any retries to other replicas. During an incident this shows whether traffic really moved off the failed node.

### 13.5 Security

Encrypt replication traffic between nodes and zones with TLS. Apply the same access control and encryption at rest to every replica because a forgotten replica is still a full copy of the data.

### 13.6 Cost optimization

Storage cost scales with the replication factor. Use 2 rather than 3 where the risk allows and combine replication with compression from the next lesson. Do not add replicas only for durability when the database already stores data durably in object storage as Milvus does.

---

## 14. Summary

### 14.1 Key takeaways

- Replication keeps several copies of each shard on different nodes.
- The replication factor sets how many copies exist and how many failures you can survive.
- Consistency levels decide how many replicas must confirm a write or answer a read.
- Replicas also add read throughput but every extra copy costs storage and write time.

### 14.2 Important points to remember

- Sharding splits data for capacity and replication copies data for reliability. They are used together.
- Replication is not a backup because mistakes are copied too.
- The next lesson covers compression which shrinks embeddings and helps pay for the extra copies.

### 14.3 Quick revision

Replication stores the same shard on several nodes so a node failure does not lose data or stop search. You choose a replication factor and consistency levels that balance freshness speed and cost. Replicas also spread read traffic. The next lesson covers compression which reduces the storage size of embeddings and makes these extra copies cheaper.

