# Sharding

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/sharding

The previous lesson covered partitioning splitting a collection by a meaningful attribute. This lesson covers sharding a related but distinct technique that splits data across multiple physical machines specifically to scale capacity.

![Partitions distributed across multiple machines](../images/sharding/1785844833893-395090726.png)

*This is exactly what sharding does: it spreads partitions across multiple machines to scale beyond one server.*

---

## 1. Introduction

### 1.1 What is it?

Sharding splits one large collection of vectors into smaller pieces called shards and places those shards on different machines called nodes. Each node stores and indexes only its own shard. A search is sent to every shard and the partial answers are merged into one ranked list.

### 1.2 Why does it exist?

A single machine has a fixed amount of RAM and CPU. One million 768 dimension float32 vectors already need about 3 GB before any index overhead. At 100 million vectors the raw data alone is about 300 GB which is more memory than most single servers can give to one index. Sharding lets the collection keep growing by adding nodes instead of buying an ever bigger machine.

### 1.3 Why should you learn it?

As an AI engineer you will choose a shard count when you create a collection in Milvus Qdrant Weaviate or Elasticsearch. That choice affects how fast search is how evenly load is spread and how painful it is to grow later. Knowing how sharding works helps you pick sensible numbers and debug slow or uneven clusters.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a big wedding in Jaipur where one caterer cannot cook for 3000 guests. The organiser splits the menu across four kitchens. Each kitchen cooks only its share and the serving team collects plates from all four. Sharding works the same way. Each node handles only its share of vectors and a coordinator collects the answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech startup in Bengaluru indexes 80 million paragraphs from court judgments. The index no longer fits in the RAM of one node and search latency has climbed to seconds because the node keeps swapping to disk. Splitting the collection into eight shards on eight nodes lets each node keep its 10 million vectors in memory and all eight search in parallel.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without sharding the size of your knowledge base is capped by the largest machine you can rent and every query has to be served by that one machine. Sharding removes both limits. It also lets you place shards for different tenants or regions on different hardware.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shard | One piece of a collection that is stored and indexed on one node |
| Node | One machine or container in the database cluster |
| Shard key | The value used to decide which shard a vector goes to such as the document id or a tenant id |
| Hash routing | Choosing a shard by hashing the shard key so vectors spread evenly |
| Scatter-gather search | Sending a query to every shard and merging the partial top k results |
| Coordinator | The node or service that routes writes and merges search results |
| Hot shard | A shard that gets far more data or traffic than the others |
| Rebalancing | Moving shards or vectors between nodes when nodes are added or removed |

### 3.2 Fundamental principles

A massive collection gets split across machines producing shard 1 on machine A shard 2 on machine B and shard 3 on machine C. Three principles make this work. Every vector belongs to exactly one shard. The routing rule is deterministic so the same id always lands on the same shard. Each shard builds its own index so no node ever needs the full dataset in memory.

![A massive collection being split across machines producing shard 1 on machine A shard 2 on machine B and shard 3 on machine C](../images/sharding/1785789147218-151356789.png)

*This distribution across physical machines is exactly what defines sharding as a scaling technique.*

### 3.3 Important components

- The full collection that is too large or too busy for one node.
- A routing rule such as hash of the id modulo the shard count that maps each vector to a shard.
- Several nodes that each hold one or more shards with their own index.
- A coordinator that sends writes to the right shard and merges search results from all shards.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a shard key and a shard count when the collection is created.
> - On every insert hash the shard key and send the vector to the shard that owns that hash.
> - When a query arrives the coordinator sends it to every shard in parallel.
> - Each shard searches its own index and returns its local top k results with scores.
> - The coordinator merges these lists and keeps the global top k.

### 4.2 Internal processing

A query arrives and gets sent to all shards in parallel. Each machine searches its own shard and returns its best k matches. The merge is safe because any vector in the global top k must also be in the top k of its own shard. So with 4 shards and k equal to 5 the coordinator sorts at most 20 candidates. The total latency is the time of the slowest shard plus the merge so one slow node slows every query.

![A query arriving being sent to all shards in parallel each machine searching its own shard and combining results from all shards](../images/sharding/1785789148687-697555209.png)

*This parallel search and combine process is exactly how sharding maintains fast search even across a massive distributed dataset.*

### 4.3 Data flow

On ingestion data flows from the client to the coordinator which hashes the id and forwards the vector to one shard. On search the query fans out to all shards and only small result lists of ids and scores flow back. The raw vectors never move between nodes during a search which keeps network traffic low.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A single machine has limited memory and compute capacity meaning it cannot hold an unlimited number of vectors. The diagram below shows that ceiling. A sharded cluster puts a coordinator in front of several nodes and each node holds a slice of the data well under its own memory limit.

![A single machine having limited memory and compute capacity meaning it cannot hold an unlimited number of vectors](../images/sharding/1785789150119-240854223.png)

*This hardware limit is exactly the practical constraint that makes sharding a necessary technique for truly large-scale vector databases.*

### 5.2 Component interaction

- Partitioning from the previous lesson splits a collection logically such as by tenant or date. Sharding splits it physically across nodes for capacity. A collection can use both.
- Each shard keeps its own vector index built with the indexing ideas from earlier in this module.
- A metadata filter is applied inside each shard before or during its local search so filtering still works.
- Replication covered in the next lesson keeps copies of every shard on other nodes so a failed node does not lose part of the data.

### 5.3 Scalability considerations

Capacity grows roughly linearly when you add nodes but query cost does not shrink to zero. Every query still touches every shard so more shards mean more parallel work and more chances that one node is slow. Changing the shard count later is expensive in many systems. Elasticsearch fixes the number of primary shards at index creation and you must split or reindex to change it. Plan for two or three years of growth when you pick the number.

![Sharding adding more machines as data grows resulting in no practical limit on total capacity](../images/sharding/1785789151636-600193153.png)

*This scalable capacity is exactly the core benefit sharding provides for truly massive vector collections.*

### 5.4 Where it fits in production

Teams usually start with one shard on one node. They move to several shards when the index stops fitting in RAM or when one node cannot keep up with write traffic. Managed services such as Pinecone serverless and Zilliz Cloud decide data placement for you while self hosted Milvus Qdrant and Weaviate expose the shard count as a setting.

---

## 6. Examples

### 6.1 Beginner example

A toy example with six 2D vectors split across two shards. Each shard returns its local top 2 and the coordinator merges them.

```python
import numpy as np

shard_a = {"refund-policy": [0.9, 0.1], "shipping-time": [0.1, 0.9], "return-window": [0.8, 0.3]}
shard_b = {"cancel-order": [0.7, 0.2], "gst-invoice": [0.2, 0.8], "upi-refund": [0.95, 0.05]}
query = np.array([1.0, 0.0])

def local_top(shard, k=2):
    scored = [(doc, float(np.dot(vec, query))) for doc, vec in shard.items()]
    return sorted(scored, key=lambda p: p[1], reverse=True)[:k]

a, b = local_top(shard_a), local_top(shard_b)
print("Shard A top 2:", a)
print("Shard B top 2:", b)
print("Merged top 2:", sorted(a + b, key=lambda p: p[1], reverse=True)[:2])

```

Output:

```text
Shard A top 2: [('refund-policy', 0.9), ('return-window', 0.8)]
Shard B top 2: [('upi-refund', 0.95), ('cancel-order', 0.7)]
Merged top 2: [('upi-refund', 0.95), ('refund-policy', 0.9)]
```

The final answer mixes one result from each shard. Neither shard alone knew the global top 2 but together they always contain it.

### 6.2 Intermediate example

Why the routing rule matters when you add a node. Plain hash modulo N moves most documents when N changes. Consistent hashing places shards on a ring so only about 1 in N documents move.

```python
import hashlib
from bisect import bisect

def h(key):
    return int(hashlib.md5(key.encode()).hexdigest(), 16)

keys = [f"doc-{i}" for i in range(10_000)]

moved = sum(h(k) % 4 != h(k) % 5 for k in keys)
print(f"Modulo routing 4 -> 5 shards: {moved / len(keys):.0%} of documents move")

def build_ring(n, points_per_shard=100):
    ring = sorted((h(f"shard-{s}-{p}"), s) for s in range(n) for p in range(points_per_shard))
    return [pos for pos, _ in ring], [s for _, s in ring]

def ring_shard(key, ring):
    positions, owners = ring
    return owners[bisect(positions, h(key)) % len(positions)]

ring4, ring5 = build_ring(4), build_ring(5)
moved = sum(ring_shard(k, ring4) != ring_shard(k, ring5) for k in keys)
print(f"Consistent hashing 4 -> 5 shards: {moved / len(keys):.0%} of documents move")

```

Output:

```text
Modulo routing 4 -> 5 shards: 79% of documents move
Consistent hashing 4 -> 5 shards: 20% of documents move
```

With modulo routing about four in five documents change shard which means copying most of the data. With consistent hashing only the share the new node takes over moves. Some databases avoid the problem differently by creating many small shards up front and moving whole shards between nodes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Elasticsearch and OpenSearch run vector search on every shard of an index. In Elasticsearch kNN search the num_candidates setting controls how many candidates each shard considers and the coordinating node merges the per shard results into the final k. This is the same scatter-gather pattern shown in this lesson running in many production search clusters.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of scatter-gather search over 10000 random vectors split into 4 shards. It checks that the sharded answer matches a single machine search.

```python
import numpy as np

rng = np.random.default_rng(42)
num_vectors, dim, num_shards, k = 10_000, 64, 4, 5

vectors = rng.normal(size=(num_vectors, dim)).astype("float32")
vectors /= np.linalg.norm(vectors, axis=1, keepdims=True)
ids = np.arange(num_vectors)

shard_of = ids % num_shards
shards = [(ids[shard_of == s], vectors[shard_of == s]) for s in range(num_shards)]

def search_shard(shard, query, k):
    shard_ids, shard_vectors = shard
    scores = shard_vectors @ query
    top = np.argsort(-scores)[:k]
    return list(zip(shard_ids[top].tolist(), scores[top].tolist()))

def scatter_gather(query, k):
    candidates = []
    for shard in shards:
        candidates.extend(search_shard(shard, query, k))
    candidates.sort(key=lambda pair: pair[1], reverse=True)
    return candidates[:k]

query = vectors[123] + 0.1 * rng.normal(size=dim).astype("float32")
query /= np.linalg.norm(query)

sharded = [doc_id for doc_id, _ in scatter_gather(query, k)]
single = np.argsort(-(vectors @ query))[:k].tolist()
print("Shard sizes:", [len(s[0]) for s in shards])
print("Sharded top 5:", sharded)
print("Single machine top 5:", single)
print("Same result:", sharded == single)

```

Output:

```text
Shard sizes: [2500, 2500, 2500, 2500]
Sharded top 5: [123, 2506, 1294, 5695, 7181]
Single machine top 5: [123, 2506, 1294, 5695, 7181]
Same result: True
```

### 7.2 Code explanation

- Vectors are normalised so the dot product equals cosine similarity.
- shard_of uses id modulo 4 as a simple routing rule. Real systems hash the id first so ids that follow a pattern still spread evenly.
- search_shard is what each node does. It scores only its own 2500 vectors and returns its local top k.
- scatter_gather collects 4 times k candidates and keeps the best k. The last line proves the result equals a search over all vectors on one machine.
- In a real cluster the loop over shards runs in parallel over the network and each shard would use an ANN index instead of a full scan.

### 7.3 Best coding practices

- Ask every shard for the same k you need globally. Asking for fewer can silently drop true top results.
- Hash the shard key so that sequential ids or one large customer do not pile onto one shard.
- Set a timeout per shard and decide whether to return partial results or fail when one shard is slow.
- Pass metadata filters down to each shard rather than filtering after the merge or you may end up with fewer than k results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Milvus sets the number of shards when a collection is created with the shards_num parameter. Its data is stored as segments that query nodes load and search in parallel.
- Qdrant takes a shard_number when you create a collection and in distributed mode spreads shards across nodes. It also supports user defined sharding with shard keys for example one shard per tenant.
- Weaviate shards each collection across the nodes of a cluster and every shard keeps its own HNSW index.
- Elasticsearch and OpenSearch use primary shards for both text and vector fields.
- FAISS has an IndexShards class that splits one index across several sub indexes such as several GPUs and merges their results.

### 8.2 Frameworks

In application code you rarely write the scatter-gather loop yourself. LangChain and LlamaIndex vector store wrappers call the database search API and the database handles routing and merging. What you do control is the shard count shard key and replication settings in the collection definition.

### 8.3 Tools

Each database exposes per shard statistics. Elasticsearch has the _cat/shards API. Milvus and Qdrant export Prometheus metrics that Grafana dashboards can show per node. Use them to compare vector counts and query latency across shards.

### 8.4 When to use each

Stay on one shard while the index fits comfortably in one node's RAM and latency is fine. Add shards when memory or write throughput runs out. Choose user defined or tenant based sharding when tenants must be isolated or when most queries only need one tenant's data so the query can go to one shard instead of all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Total capacity grows by adding nodes instead of buying a bigger machine.
- Each shard searches a smaller index so per shard latency drops and all shards work in parallel.
- Write load is spread across nodes so ingestion of large batches is faster.
- Tenant based shard keys can keep one customer's data on its own shard.

### 9.2 Drawbacks

- Every query fans out to every shard so overall latency follows the slowest shard.
- Changing the shard count later can mean moving most of the data.
- A badly chosen shard key creates hot shards that hold or serve far more than their share.
- More moving parts to deploy monitor and upgrade than a single node.

### 9.3 Trade-offs

Sharding trades the simplicity of one node for capacity and parallelism. More shards give more room to grow but add fan out overhead and tail latency. Fewer shards are simpler but may need a painful reshard later. Many teams pick a moderate number such as a small multiple of the node count so shards can move between nodes as the cluster grows.

### 9.4 Common mistakes

- Sharding a collection of a few hundred thousand vectors that would fit easily on one node.
- Using a shard key with few distinct values such as country so one shard gets most of the data.
- Requesting fewer than k results from each shard and losing true matches in the merge.
- Picking a shard count that cannot be changed later without a full reindex and then outgrowing it.

---

## 10. Best Practices

### 10.1 Industry standards

Start with one shard and scale out when memory or throughput demands it. Keep shards roughly equal in size. Pair every shard with at least one replica in production so a node failure does not remove part of the data.

### 10.2 Optimization techniques

Hash the shard key for an even spread. When queries are scoped to one tenant route them only to that tenant's shard instead of fanning out to all. Tune per shard candidate counts such as num_candidates in Elasticsearch or ef in HNSW together with k.

### 10.3 Performance recommendations

Watch the p99 latency of the slowest shard not just the average. Keep each shard's index in memory and leave headroom of about 30 percent RAM for growth and index rebuilds.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 Elasticsearch and OpenSearch

Vector fields live in normal shards. A kNN query runs on every shard and the coordinating node merges the per shard top results. The number of primary shards is fixed when the index is created.

### 11.2 Milvus

Milvus is an open source vector database from Zilliz. A collection has a shards_num setting and its data is split into segments that are spread across query nodes for parallel search.

### 11.3 Qdrant

Qdrant splits a collection into shard_number shards. In a cluster these shards are placed on different nodes and user defined sharding lets you route data by a shard key such as a tenant id.

### 11.4 Weaviate

Weaviate distributes each collection across the nodes in a cluster. Each shard holds its own vector index and object store and a query is answered by combining results from the shards.

### 11.5 FAISS from Meta

The FAISS library from Meta AI Research provides IndexShards which spreads vectors across several sub indexes such as one per GPU and merges their top k results in the same scatter-gather way.

### 11.6 Managed services

Managed services such as Pinecone and Zilliz Cloud handle data placement behind the API. You still pay for the capacity but you do not pick a shard count yourself.

A typical large-scale production system puts a stateless API layer in front of the vector database. The database coordinator hashes ids to shards on write and runs scatter-gather search on read. Each shard has replicas on other nodes and dashboards track per shard size and latency.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a sharded search simulator over 100000 random vectors and measure how results and latency behave as you change the number of shards.

### 12.2 Step-by-step implementation

1. Generate 100000 normalised vectors with NumPy and give each an id.
2. Write a hash router that maps an id to one of N shards and check that shard sizes are within a few percent of each other.
3. Implement search_shard and scatter_gather as in section 7 and confirm they match a single index search for 20 random queries.
4. Run the shard searches in a ThreadPoolExecutor and add a random delay to one shard to see how the slowest shard sets the total latency.
5. Repeat with 2 4 and 8 shards and record the merged result and latency for each.

### 12.3 Production-ready approach

In production use the built in sharding of your vector database. Choose the shard count with growth in mind. Keep a replica of every shard and alert when one shard's size or p99 latency drifts away from the rest.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bugs are hot shards from a skewed shard key and missing results because each shard was asked for too few candidates. Another is applying a metadata filter after the merge so the final list has fewer than k items.

### 13.2 Debugging techniques

When search is slow compare per shard latency. If one shard is much slower check its vector count memory use and whether its index has fully loaded. When a known document never appears query its shard directly to check whether it was routed and indexed there.

### 13.3 Monitoring

Track vectors per shard memory per node query latency per shard and the number of failed or timed out shard requests. Alert on imbalance rather than only on cluster totals.

### 13.4 Logging

Log a query id with the shards it reached each shard's latency and whether any shard timed out. This makes it easy to find the node behind a slow request.

### 13.5 Security

Encrypt traffic between the coordinator and the nodes with TLS and allow only cluster members to talk to each other. If you shard by tenant still enforce tenant filters in the query so a routing bug cannot leak another tenant's data.

### 13.6 Cost optimization

Each shard needs RAM for its index so over sharding wastes memory on many half empty nodes. Under sharding forces expensive large machines. Grow node count with real data volume and use compression covered later in this module to fit more vectors per node.

---

## 14. Summary

### 14.1 Key takeaways

- Sharding splits one collection across several nodes so capacity grows by adding machines.
- A routing rule such as hashing the id decides which shard each vector lives on.
- Search uses scatter-gather. Every shard returns its local top k and the coordinator merges them into the global top k.
- Latency follows the slowest shard and an uneven shard key creates hot shards.

### 14.2 Important points to remember

- Partitioning is a logical split and sharding is a physical split across machines.
- Pick the shard count with future growth in mind because changing it later is costly.
- The next lesson covers replication which keeps copies of each shard on other nodes for reliability.

### 14.3 Quick revision

Sharding splits a large vector collection across many nodes using a routing rule on a shard key. Each shard indexes its own slice and search fans out to all shards then merges their top k lists. It removes the single machine limit but adds fan out cost and the risk of hot shards. The next lesson covers replication which copies each shard to other nodes so a single failure does not lose data.

