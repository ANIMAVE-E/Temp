# ANN

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/ann

The previous lesson covered KNN finding the K closest vectors to a query. This lesson covers ANN short for approximate nearest neighbor search that finds nearly the same results much faster.

![A query handled with approximate search not exhaustive trading a small accuracy loss for a big speed gain](../images/ann/1785844893101-312404046.png)

*This is exactly what ANN search does: it trades a small amount of accuracy for a dramatic gain in speed.*

---

## 1. Introduction

### 1.1 What is it?

ANN or approximate nearest neighbor search finds vectors that are very likely the closest matches to a query without checking every single vector in the dataset.

The word approximate is the key. Exact KNN from the previous lesson compares the query with every stored vector so it always returns the true top K. An ANN method compares the query with only a small part of the data that an index points it to. Most of the time it returns the same top K. Sometimes one or two of the true neighbours are missed and a slightly farther vector takes their place.

### 1.2 Why does it exist?

ANN exists because exact KNN computed through brute force search becomes too slow once a dataset grows into the millions or billions of vectors.

Some quick numbers show why. Ten million embeddings with 768 dimensions stored as 32 bit floats take 10,000,000 x 768 x 4 bytes which is about 30.7 GB. A brute force query must read all of that and do about 7.7 billion multiply and add operations. A good ANN index answers the same query after looking at only a few thousand vectors.

### 1.3 Why should you learn it?

ANN is the foundation of nearly every real-world large-scale vector search system making it essential to understand before learning specific algorithms like HNSW and IVF.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Finding a nearby restaurant by checking only nearby neighborhoods instead of every single restaurant in a city is much faster and still gives a good answer. ANN works the same way checking only likely relevant regions instead of everything.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A search system with millions of documents needs results in milliseconds but brute force search takes far too long. ANN solves this by finding nearly identical results much faster.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without ANN large-scale real-time vector search simply would not be practical since exact search cannot keep up with both dataset size and speed requirements at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ANN | Approximate nearest neighbour search that trades a small amount of accuracy for much greater speed |
| Recall@K | Of the true top K neighbours found by exact search how many the ANN result also contains. 9 out of 10 gives recall@10 of 0.9 |
| Index structure | A data structure built in advance such as a graph or a set of clusters that tells search where to look |
| Search effort parameter | A knob read at query time such as efSearch in HNSW or nprobe in IVF that decides how much of the index is explored |
| Build time | How long it takes to create the index before the first query can run |

### 3.2 Fundamental principles

Given a query vector ANN identifies which region is relevant searches that region only and skips distant regions entirely.

![A query vector identifying which region is relevant searching that region only and skipping distant regions entirely](../images/ann/1785790086652-604412012.png)

*This selective searching skipping obviously irrelevant regions is exactly what makes ANN so much faster than brute force search.*

### 3.3 Important components

- A pre-built index structure organizing vectors so irrelevant regions can be skipped quickly.
- A search algorithm such as HNSW or IVF both covered later in this module that navigates this index.
- A recall target defining how close to exact results the approximation needs to be.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build an index structure in advance that organizes vectors for fast approximate search.
> - When a query arrives use the index to identify likely relevant regions.
> - Search only within these relevant regions skipping the rest of the dataset.
> - Return the closest matches found that are very likely but not guaranteed to be the true nearest neighbors.

### 4.2 Internal processing

Exact KNN is 100 percent accurate but slow. ANN is slightly less accurate but dramatically faster a trade-off that makes large-scale search practical.

![Exact KNN being 100 percent accurate but slow and ANN being slightly less accurate but dramatically faster](../images/ann/1785790088122-459498211.png)

*This exact trade-off is the central idea behind every approximate nearest neighbor algorithm covered in this module.*

### 4.3 Data flow

Several well known algorithm families implement ANN. Graph based methods such as HNSW and DiskANN walk from neighbour to neighbour. Cluster based methods such as IVF search only the closest groups. Compression methods such as product quantization and IVF-PQ shrink vectors so more of them fit in memory. Hashing methods such as LSH put similar vectors in the same bucket. ScaNN mixes partitioning and quantization. Each one gets its own lesson later in this module.

![The ANN algorithm family including HNSW IVF LSH and ScaNN](../images/ann/1785790089611-110008353.png)

*Each of these approaches implements the same underlying idea of skipping irrelevant regions just using a different technique to decide what to skip.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Increasing search effort improves recall but slows down search. Decreasing search effort speeds up search but lowers recall a tunable trade-off in most ANN systems.

![Increasing search effort giving higher recall and slower search and decreasing search effort giving lower recall and faster search](../images/ann/1785790091098-917489351.png)

*This tunable trade-off is exactly what lets teams balance speed and accuracy based on their specific application needs.*

### 5.2 Component interaction

- ANN builds on the KNN concept covered in the previous lesson approximating rather than exactly computing the closest matches.
- It relies on the vector databases covered in an earlier module to store and organize the underlying data.
- HNSW covered in the next lesson is one of the most widely used ANN algorithms in production systems today.

### 5.3 Scalability considerations

ANN scales far better than exact search because the work per query grows much more slowly than the dataset. An HNSW search usually visits only a few thousand nodes even when the index holds millions of vectors. An IVF index with 4,096 clusters searched with nprobe set to 16 scans only about 0.4 percent of the data for each query. This is what makes real time search practical across hundreds of millions of vectors.

### 5.4 Where it fits in production

Nearly every large-scale production vector search system relies on some form of ANN to meet latency requirements at scale.

---

## 6. Examples

### 6.1 Beginner example

Compare brute force search and an HNSW index on the same data and measure recall@10 and time per query. The data is made of clusters with noise around them which behaves more like real embeddings than plain uniform random numbers.

```python
import time
import faiss
import numpy as np

rng = np.random.default_rng(42)
dimension = 64
centres = rng.normal(size=(200, dimension)).astype("float32")
labels = rng.integers(0, 200, size=100000)
data = centres[labels] + 0.3 * rng.normal(size=(100000, dimension)).astype("float32")
queries = data[rng.choice(len(data), 200, replace=False)] + 0.05
k = 10

exact = faiss.IndexFlatL2(dimension)
exact.add(data)
approx = faiss.IndexHNSWFlat(dimension, 32)
approx.add(data)
approx.hnsw.efSearch = 64

def timed_search(index):
    start = time.perf_counter()
    ids = [index.search(q.reshape(1, -1), k)[1][0] for q in queries]
    return np.array(ids), (time.perf_counter() - start) * 1000 / len(queries)

true_ids, exact_ms = timed_search(exact)
approx_ids, approx_ms = timed_search(approx)

recall = sum(len(set(a) & set(t)) for a, t in zip(approx_ids, true_ids)) / true_ids.size
print(f"exact search : {exact_ms:.3f} ms per query")
print(f"ANN search   : {approx_ms:.3f} ms per query")
print(f"recall@{k}    : {recall:.3f}")

```

On a laptop the exact index takes around 0.4 ms per query and the HNSW index around 0.05 ms with recall@10 close to 0.98. Your timings will differ but the pattern stays the same. The gap grows quickly as the number of vectors grows because exact search cost rises in a straight line with data size.

### 6.2 Intermediate example

Sweep the search effort parameter of the index and watch recall and latency move together. Here the parameter is efSearch which the next lesson explains in detail.

```python
import time
import faiss
import numpy as np

rng = np.random.default_rng(7)
dimension = 64
centres = rng.normal(size=(200, dimension)).astype("float32")
labels = rng.integers(0, 200, size=100000)
data = centres[labels] + 0.3 * rng.normal(size=(100000, dimension)).astype("float32")
queries = data[rng.choice(len(data), 500, replace=False)] + 0.05
k = 10

exact = faiss.IndexFlatL2(dimension)
exact.add(data)
_, true_ids = exact.search(queries, k)

index = faiss.IndexHNSWFlat(dimension, 32)
index.add(data)

for ef in [10, 20, 40, 80, 160]:
    index.hnsw.efSearch = ef
    start = time.perf_counter()
    _, ids = index.search(queries, k)
    ms = (time.perf_counter() - start) * 1000 / len(queries)
    recall = sum(len(set(a) & set(t)) for a, t in zip(ids, true_ids)) / true_ids.size
    print(f"efSearch={ef:<4} recall@{k}={recall:.3f}  latency={ms:.4f} ms per query")

```

Recall climbs from about 0.95 at efSearch 10 to about 0.99 at efSearch 160 while time per query grows several times. Plot these points and you get the recall versus latency curve that every ANN benchmark reports. In production you pick the smallest setting that meets your recall target.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Vertex AI Vector Search from Google is built on ScaNN and serves similarity search over very large collections in milliseconds. Exact search over collections of that size could never meet such latency targets on the same hardware.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using FAISS. It builds an HNSW based ANN index over ten thousand vectors and checks that a query placed next to vector 1234 finds it first.

```python
import faiss
import numpy as np

rng = np.random.default_rng(0)
dimension = 128
vectors = rng.random((10000, dimension), dtype=np.float32)

index = faiss.IndexHNSWFlat(dimension, 32)
index.add(vectors)
index.hnsw.efSearch = 64

query = vectors[1234:1235] + 0.01
distances, indices = index.search(query, 5)
print("nearest ids:", indices[0])
print("first hit is vector 1234:", indices[0][0] == 1234)

```

### 7.2 Code explanation

- IndexHNSWFlat builds an HNSW graph over the raw vectors. The number 32 is how many links each node keeps and the next lesson explains it in depth.
- efSearch sets how many candidates the search keeps while walking the graph. FAISS uses 16 by default which is often too low for good recall.
- search takes a 2D array of queries and returns two arrays of shape (number of queries, k) with distances and ids. The output shows id 1234 first followed by four other ids that depend on the random data.

### 7.3 Best coding practices

- Always measure recall against a small exact-search sample before deploying an ANN index in production.
- Tune index parameters based on the specific speed and accuracy needs of the application.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS offering multiple ANN algorithm implementations in one library.
- Annoy and ScaNN both providing efficient approximate nearest neighbor search.
- HNSWlib a dedicated implementation of the HNSW algorithm covered in the next lesson.

### 8.2 Frameworks

Most vector database frameworks use some ANN algorithm under the hood as their default search method.

### 8.3 Tools

Benchmarking tools like ANN-Benchmarks help compare recall and speed across different ANN algorithms and settings.

### 8.4 When to use each

Use ANN whenever dataset size or latency requirements make exact search impractical that covers nearly all large-scale production systems.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables real-time search over massive datasets that exact search cannot handle efficiently.
- Recall can be tuned to balance speed and accuracy for a specific application.

### 9.2 Drawbacks

- Results are not guaranteed to be the true nearest neighbors only very likely close matches.
- Building and tuning an ANN index adds complexity compared to brute force search.

### 9.3 Trade-offs

Different ANN algorithms such as HNSW IVF and LSH all covered later in this module make different trade-offs between speed memory use and accuracy.

### 9.4 Common mistakes

- Deploying an ANN index without ever measuring its recall against exact results.
- Choosing an algorithm without considering the specific memory and latency constraints of the application.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice benchmarks multiple ANN algorithms on real data before choosing one for production.

### 10.2 Optimization techniques

Tune index parameters incrementally measuring the effect on both recall and latency at each step.

### 10.3 Performance recommendations

Match the ANN algorithm and its settings to the actual scale and latency requirements of the specific application.

---

## 11. Real Company Usage

### 11.1 Google

Google Research open sourced ScaNN in 2020 and it is the engine behind Vertex AI Vector Search. AlloyDB for PostgreSQL also offers a ScaNN based vector index.

### 11.2 Spotify

Spotify built and open sourced Annoy an ANN library based on random projection trees for its music recommendations. In 2023 it released Voyager an HNSW based library as its successor.

### 11.3 Meta

Facebook AI Research released FAISS in 2017. It contains brute force IVF PQ HNSW and LSH indexes along with GPU versions of several of them which makes it a common reference for the algorithms in this module.

### 11.4 Open source vector databases

Qdrant and Weaviate use HNSW as their main index. Milvus offers HNSW IVF variants DiskANN and ScaNN as index types. The pgvector extension for PostgreSQL offers ivfflat and hnsw indexes.

### 11.5 Amazon

Amazon OpenSearch Service includes a k-NN plugin that builds HNSW and IVF indexes through the Faiss and Lucene engines so teams can run ANN search inside their existing search clusters.

### 11.6 Microsoft

Microsoft Research created DiskANN for indexes larger than RAM and it now powers the vector index in Azure Cosmos DB.

### 11.7 Production architecture

A typical production system builds an ANN index over its embeddings tuning it to meet specific recall and latency targets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an ANN search system and compare its speed and recall against exact brute force search.

### 12.2 Step-by-step implementation

1. Generate a dataset of ten thousand random vectors.
2. Build both a brute force index and an ANN index over this dataset.
3. Run the same set of queries against both indexes.
4. Compare result overlap for recall and measure the difference in query time.

### 12.3 Production-ready approach

A production-ready approach continuously monitors ANN recall in production retuning the index if accuracy drifts below an acceptable threshold.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming an ANN index will always return the exact same results as brute force search without verifying recall.

### 13.2 Debugging techniques

If search quality feels off compare a sample of ANN results against brute force results to check actual recall.

### 13.3 Monitoring

Monitor recall and latency together in production since tuning for one often affects the other.

### 13.4 Logging

Log index parameters and version alongside query results making it easier to trace quality issues back to specific configuration changes.

### 13.5 Security

Ensure ANN search results still respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

ANN dramatically reduces compute cost compared to brute force search especially as dataset size grows into the millions or billions.

---

## 14. Summary

### 14.1 Key takeaways

- ANN approximates the nearest neighbor results that exact KNN would compute trading a small accuracy loss for much greater speed.
- It relies on pre-built index structures to skip clearly irrelevant regions of the dataset.
- Recall can be tuned to balance speed and accuracy for a given application.

### 14.2 Important points to remember

- Always measure recall against exact results before deploying an ANN index.
- Different ANN algorithms make different trade-offs between speed memory and accuracy.
- The next lesson covers HNSW a widely used graph-based approximate nearest neighbor algorithm.

### 14.3 Quick revision

ANN approximates nearest neighbor search trading a small amount of accuracy for a dramatic gain in speed using pre-built index structures to skip irrelevant regions of a dataset. The next lesson covers HNSW a graph-based approximate nearest neighbor algorithm widely used in production systems.

