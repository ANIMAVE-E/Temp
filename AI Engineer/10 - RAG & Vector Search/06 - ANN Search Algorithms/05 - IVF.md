# IVF

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/ivf

The previous lesson covered HNSW a graph-based approximate nearest neighbor algorithm. This lesson covers IVF short for Inverted File Index that instead partitions vectors into clusters to speed up search.

![All vectors clustered into buckets with search only checking the relevant buckets](../images/ivf/1785844896226-944326165.png)

*This is exactly what IVF does: it clusters vectors into buckets first so search only has to check a relevant few.*

---

## 1. Introduction

### 1.1 What is it?

IVF or Inverted File Index groups vectors into clusters then searches only the clusters most likely to contain the closest matches to a query.

The name comes from text search. A classic inverted index maps each word to the list of documents that contain it. IVF maps each cluster to the list of vectors assigned to it. These per cluster lists are called inverted lists and a query reads only a few of them.

### 1.2 Why does it exist?

IVF exists because searching only a few relevant clusters instead of every single vector dramatically reduces the amount of work needed per query.

### 1.3 Why should you learn it?

IVF is a widely used memory-efficient alternative to graph-based methods like HNSW making it important to understand when memory constraints matter.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Looking for a book in a library by first going to the right section instead of checking every shelf in the building saves a lot of time. IVF works the same way narrowing down to the right cluster before searching in detail.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs fast approximate search but has limited memory available ruling out a large graph-based index. IVF solves this by using a much more memory-efficient clustering approach instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without clustering approaches like IVF teams with tighter memory budgets would have fewer good options for fast approximate search at scale.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| IVF | Inverted File Index an ANN method that partitions vectors into clusters |
| Centroid | The centre point representing a cluster of vectors learned by k-means |
| Coarse quantizer | The small index over the centroids that decides which cluster a vector or query belongs to |
| Inverted list | The list of vectors stored under one centroid |
| nlist | How many clusters the index has. Fixed at build time |
| nprobe | How many of the nearest clusters are searched for a query. Chosen at query time |

### 3.2 Fundamental principles

All vectors get grouped into clusters such as Cluster 1 Cluster 2 Cluster 3 and Cluster 4 based on their similarity to each other.

![All vectors being grouped into Cluster 1 Cluster 2 Cluster 3 and Cluster 4](../images/ivf/1785790251157-655646228.png)

*This clustering step is the foundation of IVF letting search skip entire groups of clearly irrelevant vectors.*

### 3.3 Important components

- A clustering algorithm typically k-means used to group vectors during index building.
- Cluster centroids representing the center of each group.
- The nprobe parameter controlling how many clusters get searched per query.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train the index by running k-means on a sample of vectors to learn nlist centroids.
> - Add vectors. Each vector goes into the inverted list of its nearest centroid.
> - When a query arrives compare it with all centroids and pick the nprobe closest ones.
> - Compare the query exactly with every vector in those nprobe lists and skip all other lists.
> - Return the top K matches found.

### 4.2 Internal processing

A query vector finds its nearest cluster centroids searches only those clusters and returns the top K matches found.

![A query vector finding nearest cluster centroids searching only those clusters and returning top K matches](../images/ivf/1785790252882-69719037.png)

*This exact flow is what makes IVF so much faster than brute force search since most clusters get skipped entirely.*

### 4.3 Data flow

A low nprobe searches fewer clusters making search faster but less accurate. A high nprobe searches more clusters making search slower but more accurate. Misses happen because a true neighbour can sit just across the border of a cluster that was not probed. Raising nprobe catches those border cases.

![Low nprobe searching fewer clusters and being faster but less accurate and high nprobe searching more clusters and being slower but more accurate](../images/ivf/1785790254375-487118458.png)

*This nprobe setting is the main knob for tuning the speed and accuracy trade-off in an IVF index.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

IVF uses less memory and is faster to build than HNSW covered in the previous lesson. IndexIVFFlat stores the full vectors plus an 8 byte id each and only a small table of centroids on top so its size stays close to the raw data. HNSW adds a list of graph links for every vector and runs a search for every insertion. Note that IVFFlat still stores full precision vectors which is the gap the next lesson closes.

![IVF using lower memory and being faster to build and HNSW using higher memory and being slower to build](../images/ivf/1785790255885-383042223.png)

*This memory and build time difference is often the deciding factor when choosing between IVF and HNSW for a given system.*

### 5.2 Component interaction

- IVF is an alternative to HNSW covered in the previous lesson offering a different set of trade-offs.
- It gets used inside vector databases covered in an earlier module as a memory-efficient index option.
- IVF-PQ covered in the next lesson combines this clustering approach with vector compression for even greater efficiency.

### 5.3 Scalability considerations

IVF scales well because the work per query is about nlist centroid comparisons plus nprobe x (N / nlist) vector comparisons. A common starting point is nlist between sqrt(N) and 4 x sqrt(N). For one million vectors that means about 1,000 to 4,000 clusters. k-means needs enough training points per centroid and FAISS warns when there are fewer than 39 per centroid.

### 5.4 Where it fits in production

IVF fits well in production systems where memory efficiency matters as much as or more than raw search speed.

---

## 6. Examples

### 6.1 Beginner example

Build a tiny IVF index with 8 clusters and look at how the vectors spread across them.

```python
import faiss
import numpy as np

rng = np.random.default_rng(5)
dimension = 32
centres = rng.normal(size=(8, dimension)).astype("float32")
data = centres[rng.integers(0, 8, 4000)] + 0.2 * rng.normal(size=(4000, dimension)).astype("float32")

quantizer = faiss.IndexFlatL2(dimension)
index = faiss.IndexIVFFlat(quantizer, dimension, 8)
index.train(data)
index.add(data)

sizes = [index.invlists.list_size(i) for i in range(index.nlist)]
print("vectors per cluster:", sorted(sizes))

_, nearest_lists = quantizer.search(data[:1], 2)
print("closest clusters to the query:", nearest_lists[0])

index.nprobe = 1
_, ids = index.search(data[:1], 3)
print("results with nprobe=1:", ids[0])

```

It prints cluster sizes of 192 226 283 291 488 504 519 and 1497. k-means does not produce equal clusters and one large list here will be slow to scan whenever it is probed. The query vector 0 sits in cluster 4 and with nprobe set to 1 only that cluster is scanned yet vector 0 still comes back first.

### 6.2 Intermediate example

Sweep nprobe on an index with 1,024 clusters and measure recall@10 against brute force search.

```python
import time
import faiss
import numpy as np

rng = np.random.default_rng(11)
dimension = 64
centres = rng.normal(size=(300, dimension)).astype("float32")
data = centres[rng.integers(0, 300, 100000)] + 0.4 * rng.normal(size=(100000, dimension)).astype("float32")
queries = data[rng.choice(len(data), 500, replace=False)] + 0.05
k = 10

flat = faiss.IndexFlatL2(dimension)
flat.add(data)
_, true_ids = flat.search(queries, k)

nlist = 1024
index = faiss.IndexIVFFlat(faiss.IndexFlatL2(dimension), dimension, nlist)
index.train(data)
index.add(data)

for nprobe in [1, 4, 16, 64]:
    index.nprobe = nprobe
    start = time.perf_counter()
    _, ids = index.search(queries, k)
    ms = (time.perf_counter() - start) * 1000 / len(queries)
    recall = sum(len(set(a) & set(t)) for a, t in zip(ids, true_ids)) / true_ids.size
    print(f"nprobe={nprobe:<3} scans about {100 * nprobe / nlist:5.1f}% of lists  recall@10={recall:.3f}  {ms:.4f} ms per query")

```

Recall is about 0.62 when only 1 cluster is probed and about 0.98 at 4 clusters. At 16 clusters it reaches 1.0 while scanning under 2 percent of the lists. Real embeddings are less neatly clustered than this test data so expect to need a larger nprobe in practice.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> pgvector offers an ivfflat index whose lists setting is nlist and whose ivfflat.probes setting is nprobe. Its documentation suggests rows divided by 1000 lists for up to a million rows and sqrt of rows above that. It also advises creating the index after the table has data so the centroids are learned from real rows.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that trains and queries an IVF index over fifty thousand vectors and checks that a query placed next to vector 7 finds it first.

```python
import faiss
import numpy as np

rng = np.random.default_rng(0)
dimension = 128
vectors = rng.random((50000, dimension), dtype=np.float32)

nlist = 256
quantizer = faiss.IndexFlatL2(dimension)
index = faiss.IndexIVFFlat(quantizer, dimension, nlist)

index.train(vectors)
index.add(vectors)

index.nprobe = 16
query = vectors[7:8] + 0.01
distances, indices = index.search(query, 5)
print("trained:", index.is_trained, "| stored vectors:", index.ntotal)
print("nearest ids:", indices[0])
print("found vector 7 first:", indices[0][0] == 7)

```

### 7.2 Code explanation

- nlist set to 256 divides the data into 256 clusters which is a little above sqrt(50000) of about 224.
- train runs k-means to learn the centroids. Calling add before train raises an error and is_trained tells you whether training has happened.
- nprobe set to 16 searches the 16 nearest clusters. FAISS uses 1 by default which is usually far too low.
- The first printed id is 7 and the other four depend on the random data.

### 7.3 Best coding practices

- Choose nlist from dataset size. Too few clusters means each list is long and the speed benefit shrinks. Too many clusters means each list is tiny so neighbours spread across more lists and you need a larger nprobe for the same recall.
- Tune nprobe against a recall target on real queries.
- Train on a sample that looks like the data you will store and give k-means at least about 39 points per centroid.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS providing a well-optimized IVF implementation.
- Milvus and Qdrant both offering IVF as a configurable index option.

### 8.2 Frameworks

Many vector database frameworks offer IVF as a lower-memory alternative to graph-based indexes like HNSW.

### 8.3 Tools

Benchmarking tools help compare IVF against HNSW and other ANN algorithms across recall speed and memory usage.

### 8.4 When to use each

Use IVF when memory efficiency is a priority. Use HNSW covered in the previous lesson when maximum recall and speed matter more than memory.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Uses less memory than HNSW since it stores no graph links only centroids and one id per vector.
- Builds fast. Training k-means and assigning vectors is much quicker than inserting into a graph.
- Scales to very large datasets by raising nlist and it works well on GPUs.

### 9.2 Drawbacks

- Recall can suffer if relevant vectors end up split across multiple clusters not searched.
- Requires a training step to learn good cluster centroids before use.

### 9.3 Trade-offs

Increasing nprobe improves recall but slows down search. Decreasing nprobe speeds up search but can reduce recall.

### 9.4 Common mistakes

- Choosing too few clusters reducing the speed benefit IVF is supposed to provide.
- Setting nprobe too low without checking the resulting impact on recall.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tunes both nlist and nprobe based on actual dataset size and recall requirements.

### 10.2 Optimization techniques

Combine IVF with compression techniques covered in the next lesson as IVF-PQ for even greater memory savings.

### 10.3 Performance recommendations

Retrain cluster centroids periodically as the dataset grows keeping clusters well balanced and accurate.

---

## 11. Real Company Usage

### 11.1 Google

Google's ScaNN covered later in this module starts with the same idea. It partitions the dataset with a k-means tree and searches only the most promising partitions.

### 11.2 PostgreSQL with pgvector

The pgvector extension offers an ivfflat index for PostgreSQL. Managed databases such as Amazon RDS and Cloud SQL ship pgvector so many teams first meet IVF through it.

### 11.3 Meta

Meta's FAISS made IVF indexes popular. IndexIVFFlat and its GPU version GpuIndexIVFFlat are standard choices when building large indexes quickly.

### 11.4 Milvus

Milvus offers IVF_FLAT IVF_SQ8 and IVF_PQ index types with nlist set at build time and nprobe at search time.

### 11.5 Amazon

Amazon OpenSearch Service supports the IVF method through the Faiss engine of its k-NN plugin and it needs a training step before vectors are indexed.

### 11.6 Microsoft

Azure Cosmos DB for MongoDB vCore offers an IVF vector index with a numLists setting next to its HNSW option.

### 11.7 Production architecture

A typical production system uses IVF when memory constraints are significant tuning nlist and nprobe to meet its recall targets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an IVF index and tune nprobe to find a good balance between search speed and recall.

### 12.2 Step-by-step implementation

1. Generate a dataset of fifty thousand random vectors.
2. Build an IVF index with a chosen number of clusters.
3. Run a batch of queries at several different nprobe values.
4. Measure recall against brute force search and record latency at each setting.

### 12.3 Production-ready approach

A production-ready approach retrains cluster centroids periodically and monitors recall as the dataset continues to grow.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting to retrain the index after significant data growth leaving clusters poorly balanced.

### 13.2 Debugging techniques

If recall looks low try increasing nprobe and check whether accuracy improves as expected.

### 13.3 Monitoring

Monitor cluster balance over time since uneven clusters can hurt both speed and recall.

### 13.4 Logging

Log nlist and nprobe values used making it easier to trace performance issues back to specific settings.

### 13.5 Security

Ensure IVF search results still respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

IVF significantly reduces memory cost compared to graph-based methods making it attractive for large cost-sensitive deployments.

---

## 14. Summary

### 14.1 Key takeaways

- IVF partitions vectors into clusters searching only the most relevant clusters for a given query.
- nprobe controls the trade-off between search speed and recall.
- IVF uses less memory than graph-based approaches like HNSW.

### 14.2 Important points to remember

- Choose nlist and nprobe based on actual dataset size and recall requirements.
- IVF is a strong choice when memory efficiency matters more than raw speed.
- The next lesson covers IVF-PQ combining cluster partitioning with vector compression.

### 14.3 Quick revision

IVF partitions vectors into clusters and searches only the most relevant ones offering a memory-efficient alternative to graph-based methods like HNSW. The next lesson covers IVF-PQ exploring how combining cluster partitioning with vector compression pushes memory efficiency even further.

