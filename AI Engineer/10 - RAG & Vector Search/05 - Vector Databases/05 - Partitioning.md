# Partitioning

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/partitioning

The previous lesson covered metadata filtering and how filters narrow a search inside a collection. This lesson covers partitioning. It physically splits a large collection into smaller parts by a key such as region or tenant so a query that names that key searches only one part.

![A large collection split into smaller partitions each easier to manage and search](../images/partitioning/1785844832254-86901759.png)

*This is exactly what partitioning does: it breaks a large collection into smaller more manageable pieces.*

---

## 1. Introduction

### 1.1 What is it?

Partitioning splits the data of one collection into separate parts called partitions using a partition key such as region or tenant id or year. Each partition keeps its own segment of data and often its own index. A query that knows the key value searches only the matching partition. This is called partition pruning.

Partitioning differs from a metadata filter. A filter checks a condition while searching one big index. A partition is a separate physical piece so the other pieces are never touched at all. It also differs from a separate collection: partitions share one schema and one name and can still be searched together.

### 1.2 Why does it exist?

Partitioning exists because a search over the whole collection wastes work when the query only cares about one slice. It also makes some operations cheap. Deleting one tenant or one old year becomes dropping a partition instead of deleting millions of records one by one.

### 1.3 Why should you learn it?

Large RAG systems with many tenants or regions or time ranges rely on partitioning to keep latency steady as data grows. Knowing how to pick a partition key and how to avoid lopsided partitions helps you design storage that scales.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A large warehouse organized into clearly labeled sections lets workers go directly to the right section instead of searching the entire building for one item. Partitioning gives a vector database this same efficient targeted organization.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's global product catalog has grown huge but most searches only care about one specific region's products. Partitioning solves this by splitting the catalog by region so searches only scan the relevant partition.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without partitioning every search would need to consider the entire collection even when the query only actually cares about one small specific slice of it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Partition | A physically separate part of a collection holding records with certain key values |
| Partition key | The field used to decide which partition a record goes to such as tenant_id or region |
| Partition pruning | Skipping partitions that cannot contain matching records |
| Skew | Partitions of very uneven size so one partition holds most of the data |
| Hash partitioning | Assigning records by a hash of the key so partitions stay roughly equal |

### 3.2 Fundamental principles

A huge collection gets split by an attribute producing separate partitions like region A region B and region C.

![A huge collection being split by an attribute producing separate partitions for region A region B and region C](../images/partitioning/1785789056186-693641605.png)

*This splitting by a meaningful attribute is exactly what defines partitioning as a technique.*

### 3.3 Important components

- A large collection from the earlier lessons that is worth splitting.
- A partition key that matches how queries are scoped such as tenant or region.
- A routing rule: one partition per key value or a hash of the key into a fixed number of buckets.
- The resulting partitions each with their own data segment and index.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a meaningful attribute to partition by like region or category.
> - Split the collection into separate partitions based on this attribute.
> - When a query specifies or implies a particular partition search only within that partition.
> - Skip scanning irrelevant partitions entirely saving time and compute.

### 4.2 Internal processing

When a query only needs region A the database searches only that partition. It never loads or scores the vectors in regions B and C. When a query needs several partitions the database searches each one and merges the top results by score.

![A query only needing region A searching just that partition and skipping regions B and C entirely](../images/partitioning/1785789057678-995939690.png)

*This targeted selective searching is exactly the efficiency benefit partitioning provides.*

### 4.3 Data flow

Data flows into its appropriate partition during ingestion based on the chosen partition key and queries flow into just the relevant partition at search time.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An unpartitioned collection scans everything becoming slower as the collection grows. A partitioned collection scans only the relevant partition staying fast even at scale.

![An unpartitioned collection scanning everything and becoming slower as it grows and a partitioned collection scanning only the relevant partition staying fast at scale](../images/partitioning/1785789059131-361377010.png)

*This sustained speed at scale is exactly the core benefit partitioning provides for growing collections.*

### 5.2 Component interaction

- Partitioning works inside a collection from the earlier collections lesson.
- It complements metadata filtering from the previous lesson. A filter on the partition key can be answered by pruning and other filters still run inside the chosen partition.
- Sharding covered in the next lesson spreads data across machines. Partitions are often placed on different shards but the two ideas are separate.

### 5.3 Scalability considerations

A good partition key matches how queries naturally scope their searches and spreads data evenly. If most queries span all partitions there is no gain. If one partition holds most of the data it stays slow. Very many tiny partitions add overhead too so systems with thousands of tenants often hash them into a fixed number of buckets.

### 5.4 Where it fits in production

Milvus supports partitions inside a collection and a partition key field that routes records automatically. Weaviate's multi tenancy keeps each tenant in its own shard. Pinecone uses namespaces to split an index. With pgvector you can use ordinary PostgreSQL table partitioning such as PARTITION BY LIST on tenant.

---

## 6. Examples

### 6.1 Beginner example

Compare a full scan plus filter with a scan of one partition on 4 lakh vectors split across four regions.

```python
import time
import numpy as np

rng = np.random.default_rng(4)
n, dim = 400_000, 64
vectors = rng.normal(size=(n, dim)).astype("float32")
region = rng.choice(["north", "south", "east", "west"], size=n)
query = rng.normal(size=dim).astype("float32")

partitions = {r: (np.where(region == r)[0], vectors[region == r]) for r in ["north", "south", "east", "west"]}

def timed(fn, repeats=20):
    start = time.perf_counter()
    for _ in range(repeats):
        result = fn()
    return result, (time.perf_counter() - start) * 1000 / repeats

def full_scan_then_filter():
    scores = vectors @ query
    scores[region != "south"] = -np.inf
    return int(np.argmax(scores))

def partition_scan():
    ids, part = partitions["south"]
    return int(ids[np.argmax(part @ query)])

best_full, full_ms = timed(full_scan_then_filter)
best_part, part_ms = timed(partition_scan)
print(f"full scan + filter : {full_ms:.2f} ms  best id {best_full}")
print(f"south partition    : {part_ms:.2f} ms  best id {best_part}")
```

Output on one laptop (timings will differ on your machine):

```text
full scan + filter : 2.95 ms  best id 254585
south partition    : 0.36 ms  best id 254585
```

Both return the same best match. The partition scan only reads about a quarter of the vectors and skips the filter work so it is several times faster.

### 6.2 Intermediate example

Check how evenly three candidate keys would split 1 lakh chunks before choosing one.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(9)
n = 100_000
chunks = pd.DataFrame({
    "city": rng.choice(["Mumbai", "Delhi", "Pune", "Indore", "Mandla"], size=n, p=[0.55, 0.25, 0.1, 0.07, 0.03]),
    "language": rng.choice(["en", "hi", "mr"], size=n, p=[0.6, 0.3, 0.1]),
    "tenant_id": rng.integers(0, 64, size=n),
})
chunks["tenant_bucket"] = chunks["tenant_id"] % 8

for key in ["city", "language", "tenant_bucket"]:
    sizes = chunks[key].value_counts()
    print(f"{key:<14} partitions={len(sizes):<2} largest={sizes.max() / n:.0%}  smallest={sizes.min() / n:.0%}")
```

Output:

```text
city           partitions=5  largest=55%  smallest=3%
language       partitions=3  largest=60%  smallest=10%
tenant_bucket  partitions=8  largest=13%  smallest=12%
```

Partitioning by city puts 55 percent of the data in the Mumbai partition so Mumbai queries gain little. Hashing tenants into 8 buckets gives even partitions. A key only helps if queries also filter on it. So pick from keys your queries actually use.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A SaaS support assistant serving many companies partitions its vectors by tenant. Every query carries the tenant id so it searches only that company's partition. When a company leaves the product the whole partition is dropped in one step.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of a small partitioned index built with FAISS. It routes records by region and searches one or several partitions and merges the results.

```python
import numpy as np
import faiss

class PartitionedIndex:
    def __init__(self, dim):
        self.dim = dim
        self.partitions = {}

    def add(self, key, ids, vectors):
        if key not in self.partitions:
            self.partitions[key] = {"index": faiss.IndexFlatIP(self.dim), "ids": []}
        part = self.partitions[key]
        part["index"].add(vectors)
        part["ids"].extend(ids)

    def search(self, query, keys, k=3):
        hits = []
        for key in keys:
            part = self.partitions.get(key)
            if part is None or part["index"].ntotal == 0:
                continue
            scores, positions = part["index"].search(query.reshape(1, -1), min(k, part["index"].ntotal))
            hits += [(float(s), key, part["ids"][p]) for s, p in zip(scores[0], positions[0])]
        return sorted(hits, reverse=True)[:k]

    def sizes(self):
        return {key: part["index"].ntotal for key, part in self.partitions.items()}

rng = np.random.default_rng(5)
dim = 16
index = PartitionedIndex(dim)
for region, count in [("north", 3000), ("south", 2500), ("west", 1500)]:
    vectors = rng.normal(size=(count, dim)).astype("float32")
    faiss.normalize_L2(vectors)
    index.add(region, [f"{region}-{i}" for i in range(count)], vectors)

query = rng.normal(size=dim).astype("float32")
query /= np.linalg.norm(query)

print("sizes:", index.sizes())
print("south only:", [(round(s, 3), i) for s, _, i in index.search(query, ["south"])])
print("south+west:", [(round(s, 3), i) for s, _, i in index.search(query, ["south", "west"])])
```

Output:

```text
sizes: {'north': 3000, 'south': 2500, 'west': 1500}
south only: [(0.711, 'south-514'), (0.711, 'south-570'), (0.702, 'south-795')]
south+west: [(0.779, 'west-651'), (0.713, 'west-282'), (0.711, 'south-514')]
```

### 7.2 Code explanation

- add routes each batch of vectors to the partition named by its key and creates the partition the first time.
- search looks only in the partitions listed in keys. The north partition is never touched.
- Results from several partitions are merged by score. This works because every partition uses the same model and metric.
- sizes lets you watch for skew as data grows.
- Real databases do the same routing for you. In Milvus you mark a field as the partition key and it routes records and prunes partitions when a query filters on that field.

### 7.3 Best coding practices

- Choose a partition key that almost every query filters on.
- Check partition sizes before and after choosing a key. Hash high cardinality keys into a fixed number of buckets.
- Keep the same embedding model and metric in every partition so results can be merged.
- Use partitions for data you may want to drop as a unit such as a tenant or an old year.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Milvus with partitions and a partition key field.
- Qdrant with payload based partitioning on a tenant field and user defined sharding.
- Weaviate with native multi tenancy.
- Pinecone with namespaces.
- PostgreSQL table partitioning with pgvector.

### 8.2 Frameworks

RAG frameworks rarely manage partitions themselves. You pass the partition or namespace or tenant name through the vector store options when you add and query data.

### 8.3 Tools

Database consoles and metrics such as the Milvus Attu console or Pinecone index stats show record counts per partition or namespace so skew is easy to spot.

### 8.4 When to use each

Use partitioning when a collection is large and queries are naturally scoped to one key value such as tenant or region. Use a metadata filter when the condition varies per query or when partitions would be tiny.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps scoped searches fast as the collection grows.
- Lets queries skip irrelevant data entirely.
- Makes deleting or archiving a whole tenant or year cheap.

### 9.2 Drawbacks

- The partition key must be chosen up front and is hard to change later.
- Queries across many partitions lose most of the benefit and need merging.
- A skewed key leaves one huge partition that stays slow.

### 9.3 Trade-offs

Partitioning splits data by a meaningful key inside one database. Sharding covered in the next lesson splits data across machines to handle more data and load. Many systems use both: partitions by tenant placed on shards spread over several servers.

![Partitioning splitting data by a meaningful attribute and sharding splitting data across machines for scale as related but distinct concepts](../images/partitioning/1785789060702-882925540.png)

*This distinction is exactly what the next lesson explores in more depth.*

### 9.4 Common mistakes

- Choosing a key that queries do not filter on.
- Choosing a skewed key such as city when one city dominates.
- Creating a partition per user for lakhs of users instead of hashing into buckets.
- Mixing embedding models across partitions and then merging scores.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to choose the partition key from real query logs and the data distribution. Tenant id is the most common key in multi tenant RAG systems.

### 10.2 Optimization techniques

Watch partition sizes and split or rehash when one grows far larger than the rest.

### 10.3 Performance recommendations

Benchmark scoped queries before and after partitioning on realistic data. Check that queries spanning many partitions still meet your latency target.

---

## 11. Real Company Usage

### 11.1 Milvus

Milvus documents partitions inside collections and a partition key feature that routes records by a field and prunes partitions at query time.

### 11.2 Weaviate

Weaviate's multi tenancy places each tenant in its own shard inside a collection so tenants can be added or removed or set inactive cheaply.

### 11.3 Pinecone

Pinecone splits an index into namespaces. A query targets one namespace and searches only its records.

### 11.4 Qdrant

Qdrant recommends payload based partitioning with an indexed tenant field for most multi tenant setups and supports user defined sharding for large tenants.

### 11.5 PostgreSQL

PostgreSQL declarative partitioning splits a table by list or range or hash. With pgvector each partition can carry its own vector index.

### 11.6 Production architecture

A typical production system partitions large collections by tenant or region. It routes every query with that key and monitors partition sizes for skew.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a partitioned search over synthetic data and measure the gain over a full scan with a filter.

### 12.2 Step-by-step implementation

- Generate 4 lakh vectors with a region field.
- Measure a full scan with a region filter.
- Split the data into one partition per region and measure a scan of one partition.
- Search two partitions and merge the results by score.
- Make the region distribution skewed and measure again.

### 12.3 Production-ready approach

A production ready approach chooses the key from query logs and checks skew on real data. It uses the database's native partition or tenant feature and monitors sizes over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a query that forgets the partition key. Some databases then search every partition and some return nothing. Another is a skewed key where one partition holds most of the data.

### 13.2 Debugging techniques

If partitioning brings no speed up log which partitions each query touched. Many queries touching all partitions means the key does not match how users search.

### 13.3 Monitoring

Monitor partition sizes and query distribution across partitions watching for imbalance.

### 13.4 Logging

Log which partition each query actually targeted supporting easier performance analysis.

### 13.5 Security

Partitions by tenant make isolation easier but are not access control on their own. The backend must still set the tenant from the logged in user for every query.

### 13.6 Cost optimization

Well-chosen partitioning reduces compute needed per query directly lowering the cost of serving large-scale search.

---

## 14. Summary

### 14.1 Key takeaways

- Partitioning splits a collection into separate parts by a key.
- Queries that name the key search only the matching partition.
- A good key matches query patterns and spreads data evenly.

### 14.2 Important points to remember

- Partitioning skips data physically while a metadata filter checks a condition during search.
- Tenant id is the most common partition key in multi tenant RAG.
- The next lesson covers sharding which spreads data across machines.

### 14.3 Quick revision

Partitioning splits a large collection into parts by a key such as tenant or region so scoped queries search only one part and whole parts can be dropped cheaply. Pick a key that queries use and that splits data evenly. The next lesson covers sharding.

