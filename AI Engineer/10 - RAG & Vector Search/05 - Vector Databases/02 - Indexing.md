# Indexing

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/indexing

The previous lesson covered what a vector database is and showed that an exact scan gets slow as data grows. This lesson covers indexing. An index is the data structure that lets a vector database find close matches without comparing the query with every stored vector.

![Raw vectors organized into a structure built for fast approximate search avoiding scanning every vector](../images/indexing/1785844827571-655683569.png)

*This is exactly what indexing does: it builds a structure that makes searching vastly faster than scanning everything.*

---

## 1. Introduction

### 1.1 What is it?

A vector index organises stored vectors so that a search only needs to look at a small part of them. It returns approximate nearest neighbours: almost always the true best matches but without a guarantee.

Three index families cover most real systems. A flat index stores vectors as they are and scans all of them. It is exact but slow at scale. An IVF index (inverted file) groups vectors into clusters called cells and searches only the cells closest to the query. An HNSW index (hierarchical navigable small world) links each vector to its nearby vectors in a graph and walks the graph towards the query. Many databases also compress vectors inside the index to save memory as covered in the compression lesson later in this module.

### 1.2 Why does it exist?

Indexing exists because the cost of brute force search grows linearly with data. One query against one crore vectors of 768 dimensions needs about 770 crore multiply and add steps. Do that for hundreds of queries per second and no server keeps up. An index cuts the work to a few thousand comparisons per query.

### 1.3 Why should you learn it?

Every vector database asks you to pick and tune an index. Settings such as nlist and nprobe for IVF or M and ef for HNSW decide your latency and your recall and your RAM bill. Understanding them lets you fix a slow or inaccurate retriever instead of guessing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Finding a book using a library's organized catalog system is far faster than checking every single book on every shelf one by one. Indexing gives a vector database this same organized shortcut for finding relevant matches quickly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's knowledge base has grown to millions of documents and searching by comparing against every single one has become far too slow for real-time use. Indexing solves this by organizing vectors so search only needs to check a small smart subset.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without indexing a vector database would be forced into slow brute-force search making real-time retrieval at scale essentially impossible.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Index | A structure that organises vectors for fast search |
| Brute force (flat) search | Comparing the query with every stored vector. Exact but slow at scale |
| Approximate nearest neighbour (ANN) | Finding almost the true best matches while skipping most vectors |
| Recall@k | The share of the true top k results that the index actually returned |
| IVF | Inverted file index: vectors grouped into cells. nprobe sets how many cells are searched |
| HNSW | A layered graph of neighbours. efSearch sets how widely the graph is explored per query |
| Build time | The one time cost of creating the index before it can be searched |

### 3.2 Fundamental principles

Brute force checks every vector. It is slow but always finds the true best match. Indexed search checks only a smart subset. It is fast but can sometimes miss the best match. You measure that miss rate as recall: a recall@10 of 0.95 means 95 percent of the true top 10 were returned.

![Brute force checking every vector being slow but always finding the true best match and indexed search checking a smart subset being fast with a tiny chance of missing the best](../images/indexing/1785788782050-745651811.png)

*This trade-off between guaranteed accuracy and speed is exactly what indexing navigates.*

### 3.3 Important components

- The stored vectors from the previous lesson.
- An index structure such as IVF cells or an HNSW graph built over those vectors.
- Build parameters fixed when the index is created such as nlist for IVF or M and efConstruction for HNSW.
- Search parameters that can change per query such as nprobe for IVF or efSearch for HNSW. Raising them improves recall and costs speed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take all vectors stored in the vector database.
> - Build a specialized index structure that organizes them for fast lookup.
> - At query time use this index to quickly narrow down to a small set of likely matches.
> - Return these matches ranked by similarity without ever comparing against every single stored vector.

### 4.2 Internal processing

For IVF the database first runs k means clustering to find nlist centre points. Each vector is stored in the list of its nearest centre. A query is compared with the centres and only the nprobe closest lists are scanned.

For HNSW each new vector is linked to about M close neighbours. Upper layers hold few vectors with long links and the bottom layer holds all of them. A query starts at the top and greedily moves to closer neighbours layer by layer while keeping a candidate list of size efSearch. The ANN Search Algorithms module covers these algorithms in depth.

![All stored vectors going through building an index structure resulting in vectors organized for fast approximate search](../images/indexing/1785788783548-595443042.png)

*This organisation step is what IVF and HNSW do. The ANN Search Algorithms module covers them in depth.*

### 4.3 Data flow

Vectors flow into the index build once and new vectors are added as they arrive. Queries flow through the finished index many times. Each query touches a few cells or a few hundred graph nodes rather than every vector.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Index tuning is a dial between more accurate and faster. Turning nprobe or efSearch up gives higher recall and slower queries. Turning it down gives the opposite. Teams pick the lowest setting that still meets their recall target.

![An index tuning dial between more accurate and faster results](../images/indexing/1785788785049-717570849.png)

*This tunable balance is exactly what makes indexing flexible enough to fit many different application requirements.*

### 5.2 Component interaction

- Indexing is the core mechanism inside the vector databases from the previous lesson.
- The ANN Search Algorithms module explains IVF and HNSW and product quantisation in depth.
- Collections covered in the next lesson decide which vectors share one index.

### 5.3 Scalability considerations

A good index makes search time grow far more slowly than the number of vectors. HNSW search time grows roughly with the logarithm of the data size. The price is memory: HNSW stores neighbour links for every vector on top of the vectors themselves.

### 5.4 Where it fits in production

Most vector databases build an HNSW index by default. Qdrant and Weaviate and pgvector and Chroma and Elasticsearch all offer HNSW. pgvector also offers IVFFlat. Milvus and FAISS offer IVF and HNSW and compressed variants. For very small collections some databases simply do an exact scan.

---

## 6. Examples

### 6.1 Beginner example

Build an IVF index with FAISS on 1 lakh clustered vectors and see how nprobe trades work for accuracy.

```python
import numpy as np
import faiss

rng = np.random.default_rng(1)
dim, n = 64, 100_000
centres = rng.normal(size=(50, dim))
vectors = (centres[rng.integers(0, 50, n)] + 0.3 * rng.normal(size=(n, dim))).astype("float32")
queries = (centres[rng.integers(0, 50, 200)] + 0.3 * rng.normal(size=(200, dim))).astype("float32")

exact = faiss.IndexFlatL2(dim)
exact.add(vectors)
_, truth = exact.search(queries, 1)

quantizer = faiss.IndexFlatL2(dim)
ivf = faiss.IndexIVFFlat(quantizer, dim, 100)
ivf.train(vectors)
ivf.add(vectors)

for nprobe in [1, 5, 20]:
    ivf.nprobe = nprobe
    _, found = ivf.search(queries, 1)
    hit_rate = np.mean(found[:, 0] == truth[:, 0])
    print(f"nprobe={nprobe:>2}  scans about {nprobe * n // ivf.nlist:>6,} of {n:,} vectors  found true best match {hit_rate:.0%}")
```

Output:

```text
nprobe= 1  scans about  1,000 of 100,000 vectors  found true best match 74%
nprobe= 5  scans about  5,000 of 100,000 vectors  found true best match 100%
nprobe=20  scans about 20,000 of 100,000 vectors  found true best match 100%
```

Searching only one cell misses the best match a quarter of the time because a close vector can sit just across a cell border. Five cells already find it every time here while scanning only 5 percent of the data. Cell sizes vary so the scanned count is approximate.

### 6.2 Intermediate example

Sweep efSearch on an HNSW index and measure recall@10 against exact search.

```python
import time
import numpy as np
import faiss

faiss.omp_set_num_threads(1)
rng = np.random.default_rng(2)
dim, n = 96, 300_000
centres = rng.normal(size=(200, dim))
vectors = (centres[rng.integers(0, 200, n)] + 0.5 * rng.normal(size=(n, dim))).astype("float32")
queries = (centres[rng.integers(0, 200, 300)] + 0.5 * rng.normal(size=(300, dim))).astype("float32")

exact = faiss.IndexFlatL2(dim)
exact.add(vectors)
_, truth = exact.search(queries, 10)

hnsw = faiss.IndexHNSWFlat(dim, 32)
hnsw.add(vectors)

for ef in [16, 32, 64, 128, 256]:
    hnsw.hnsw.efSearch = ef
    start = time.perf_counter()
    _, found = hnsw.search(queries, 10)
    ms = (time.perf_counter() - start) * 1000 / len(queries)
    recall = np.mean([len(set(t) & set(f)) / 10 for t, f in zip(truth, found)])
    print(f"efSearch={ef:>3}  recall@10={recall:.3f}  {ms:.3f} ms per query")
```

Output on one laptop (timings will differ on your machine):

```text
efSearch= 16  recall@10=0.840  0.032 ms per query
efSearch= 32  recall@10=0.931  0.045 ms per query
efSearch= 64  recall@10=0.957  0.072 ms per query
efSearch=128  recall@10=0.968  0.121 ms per query
efSearch=256  recall@10=0.975  0.210 ms per query
```

Each doubling of efSearch costs roughly double the time but adds less and less recall. This curve is how teams choose a setting: the knee here is around 32 to 64.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> pgvector lets you add an HNSW index with `CREATE INDEX ON items USING hnsw (embedding vector_cosine_ops)` and tune recall per session with `SET hnsw.ef_search = 100`. The same build once and tune at query time pattern appears in Qdrant and Weaviate and Milvus.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that times a NumPy brute force search against a FAISS HNSW index on 2 lakh vectors and measures recall.

```python
import time
import numpy as np
import faiss

faiss.omp_set_num_threads(1)
rng = np.random.default_rng(0)
dim, n = 128, 200_000
centres = rng.normal(size=(300, dim))
vectors = (centres[rng.integers(0, 300, n)] + 0.5 * rng.normal(size=(n, dim))).astype("float32")
queries = (centres[rng.integers(0, 300, 200)] + 0.5 * rng.normal(size=(200, dim))).astype("float32")

def brute_force(query, k=5):
    distances = np.linalg.norm(vectors - query, axis=1)
    return np.argsort(distances)[:k]

start = time.perf_counter()
truth = np.array([brute_force(q) for q in queries])
brute_ms = (time.perf_counter() - start) * 1000 / len(queries)

start = time.perf_counter()
index = faiss.IndexHNSWFlat(dim, 32)
index.hnsw.efConstruction = 80
index.add(vectors)
build_s = time.perf_counter() - start

index.hnsw.efSearch = 64
start = time.perf_counter()
_, found = index.search(queries, 5)
hnsw_ms = (time.perf_counter() - start) * 1000 / len(queries)

recall = np.mean([len(set(t) & set(f)) / 5 for t, f in zip(truth, found)])
print(f"brute force : {brute_ms:.2f} ms per query")
print(f"HNSW build  : {build_s:.1f} s once")
print(f"HNSW search : {hnsw_ms:.3f} ms per query")
print(f"recall@5    : {recall:.3f}")
```

Output on one laptop (timings will differ on your machine):

```text
brute force : 21.50 ms per query
HNSW build  : 12.2 s once
HNSW search : 0.070 ms per query
recall@5    : 0.994
```

### 7.2 Code explanation

- brute_force computes the distance to every vector and sorts them. This gives the exact answer and is used as the ground truth.
- IndexHNSWFlat(dim, 32) builds a graph where each vector links to about 32 neighbours. efConstruction sets how carefully the graph is built.
- Building takes seconds but happens once. Every later search is about 300 times faster than brute force here.
- recall@5 compares the HNSW results with the exact top 5. 0.994 means almost nothing was missed.

### 7.3 Best coding practices

- Always measure recall against an exact search on a sample of real queries before trusting an index.
- Tune search time parameters such as efSearch or nprobe first because they need no rebuild.
- Use a flat index when you have under about 10,000 to 50,000 vectors. It is exact and fast enough.
- Use the same distance metric for the index as the embedding model expects.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS from Meta with flat and IVF and HNSW and product quantisation indexes on CPU and GPU.
- hnswlib a small fast HNSW library.
- ScaNN from Google for fast inner product search.
- Vector databases such as Qdrant and Weaviate and Milvus and pgvector which build indexes for you.

### 8.2 Frameworks

Vector databases expose index settings in their collection or index config. pgvector uses CREATE INDEX with m and ef_construction. Qdrant uses an hnsw_config with m and ef_construct. Milvus takes an index_type and params.

### 8.3 Tools

ANN Benchmarks compares recall against queries per second for many index libraries on public datasets. VectorDBBench does the same for full databases.

### 8.4 When to use each

| Index | Use it when | Trade off |
|---|---|---|
| Flat (exact) | Small collections or ground truth checks | Slow at large scale |
| IVF | Large data and you want lower memory than HNSW | Needs a training step and recall depends on nprobe |
| HNSW | Most RAG workloads needing low latency and high recall | Uses more RAM and builds more slowly |
| IVF or HNSW with compression | Very large collections that do not fit in RAM | Lower recall unless results are re scored |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Search stays fast even across crores of vectors.
- Speed and recall can be tuned per query.
- Libraries and databases offer mature well tested indexes.

### 9.2 Drawbacks

- Approximate search can miss some true best matches.
- Indexes take time and memory to build. HNSW adds neighbour links for every vector.
- IVF needs retraining when the data changes a lot.

### 9.3 Trade-offs

New vectors must be added to the index. HNSW accepts inserts one at a time. IVF assigns new vectors to existing cells but the cells were learned from old data so recall can drop after big changes until it is retrained. Deletes are often only marked and cleaned up later.

![New vectors being added requiring the index to be updated with some indexes updating easily and others needing rebuilding](../images/indexing/1785788786912-358989650.png)

*This update cost is exactly why the specific choice of indexing algorithm covered in a later module matters for applications with frequently changing data.*

### 9.4 Common mistakes

- Using brute force at a scale where it becomes too slow.
- Never measuring recall so a badly tuned index silently returns worse context.
- Setting efSearch or nprobe very low to win a benchmark and losing accuracy.
- Forgetting index rebuild or retrain cost when data changes often.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is HNSW for most RAG systems with search settings chosen from a measured recall versus latency curve. Teams keep a small exact flat search for ground truth checks.

### 10.2 Optimization techniques

Raise efSearch or nprobe until recall@10 reaches your target such as 0.95 and stop there. Rebuild with higher M or more cells only if search settings alone cannot reach the target.

### 10.3 Performance recommendations

Plan for how often data changes. Frequent inserts suit HNSW. Large batch reloads suit rebuilding an IVF index offline and swapping it in.

---

## 11. Real Company Usage

### 11.1 Meta

Meta released FAISS. It provides flat and IVF and HNSW and product quantisation indexes and is used inside several vector databases.

### 11.2 Google

Google released ScaNN which powers Vertex AI Vector Search and is also available in AlloyDB for PostgreSQL.

### 11.3 Microsoft

Microsoft Research published DiskANN which keeps most of a graph index on SSD so very large collections fit on one machine.

### 11.4 Spotify

Spotify open sourced Annoy for approximate search and later Voyager which is based on HNSW.

### 11.5 PostgreSQL pgvector

pgvector offers IVFFlat and HNSW index types with per session search settings such as ivfflat.probes and hnsw.ef_search.

### 11.6 Production architecture

A typical production vector database builds an HNSW index per collection. Search settings are chosen from a recall versus latency curve measured on real queries. A periodic job checks recall against an exact search on a sample.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare brute force and IVF and HNSW search on a synthetic collection and pick settings from a recall versus latency curve.

### 12.2 Step-by-step implementation

- Generate 2 lakh clustered vectors and 200 queries.
- Compute exact top 10 results with IndexFlatL2 as ground truth.
- Build an IVF index and sweep nprobe. Build an HNSW index and sweep efSearch.
- Plot recall@10 against milliseconds per query for both.
- Pick the cheapest setting that reaches recall@10 of 0.95.

### 12.3 Production-ready approach

A production ready approach chooses the index type from data size and update rate and memory budget. It tunes search settings on real queries and re checks recall after big data changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is not updating or retraining an index after large data changes. Results then miss new content or recall drops. Another is building the index with one metric and querying with another.

### 13.2 Debugging techniques

If results miss recently added content check that inserts reached the index. If results look slightly off compare them with an exact flat search for the same query. A low overlap means search settings are too low.

### 13.3 Monitoring

Monitor p95 query latency and memory use and a sampled recall against exact search as the collection grows.

### 13.4 Logging

Log index build and update times helping track the operational cost of maintaining the index over time.

### 13.5 Security

Ensure index updates properly respect access control changes like newly restricted or deleted content.

### 13.6 Cost optimization

Tune index parameters to balance search speed against the compute resources required avoiding unnecessary over-provisioning.

---

## 14. Summary

### 14.1 Key takeaways

- An index lets a vector database search a small part of the data instead of every vector.
- IVF searches the nearest clusters and HNSW walks a graph of neighbours.
- nprobe and efSearch trade speed for recall and can be tuned per query.

### 14.2 Important points to remember

- Approximate search can miss some true best matches so always measure recall.
- HNSW handles inserts well while IVF may need retraining after big changes.
- The next lesson covers collections which group vectors into separate named sets.

### 14.3 Quick revision

Indexing organises vectors so that search checks only a small subset. IVF uses clusters and HNSW uses a neighbour graph. Search settings such as nprobe and efSearch trade speed against recall. The next lesson covers collections.

