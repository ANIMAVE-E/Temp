# Brute Force Search

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/brute-force-search

The previous module covered vector databases storing and managing embeddings at scale. This lesson starts a new module on ANN search algorithms beginning with brute force search the simplest way to find similar vectors.

![A query compared against every single vector exact but slow](../images/brute-force-search/1785844889787-339616588.png)

*This is exactly what brute force search does: it checks every vector one by one guaranteeing correctness but at real cost.*

---

## 1. Introduction

### 1.1 What is it?

Brute force search also called exhaustive or flat search compares the query vector with every stored vector computes a similarity or distance for each and returns the best k. Nothing is skipped and nothing is approximated so the answer is always the exact nearest neighbours under the chosen metric.

### 1.2 Why does it exist?

It is the simplest correct way to search vectors. It needs no training no graph and no clusters so you can add or delete vectors at any time and the next search is still exact. Every faster algorithm in this module is judged by how close it gets to the brute force answer.

### 1.3 Why should you learn it?

You will use brute force more often than you think. It is the right choice for small collections for searches inside a small filtered subset and as the ground truth when you measure the recall of HNSW IVF or product quantization. Knowing its cost tells you exactly when you need something faster.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine finding the cheapest flight from Delhi to Goa by checking every single airline and every single flight on the day. You will surely find the cheapest one but it takes a long time. A travel site that only checks the most popular routes is faster but might miss a deal. Brute force search is the check every flight approach.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A college placement cell builds a resume matcher on 20000 student profiles. A brute force search over 20000 vectors of 384 dimensions takes a few milliseconds so no index is needed. Two years later the same tool is used for 5 million job seeker profiles across the state and each query has to read about 7.7 GB of vectors. That is when an approximate index becomes necessary.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> You cannot judge an approximate search without knowing the exact answer and brute force is how you get it. It also shows the real cost of exact search so you can decide with numbers rather than guesses whether an ANN index is worth its complexity.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Brute force search | Comparing a query vector against every stored vector to find the closest matches |
| Exhaustive or flat search | Other names for brute force search. Flat means there is no index structure |
| Exact nearest neighbour | A result that is guaranteed to be truly closest under the chosen metric |
| Similarity metric | Cosine similarity dot product or Euclidean distance used to score each pair |
| Top k selection | Picking the k best scores without fully sorting all of them |
| Ground truth | The exact results from brute force used to measure the recall of approximate methods |
| Time complexity | The work per query grows as N times d where N is the number of vectors and d the dimensions |

### 3.2 Fundamental principles

A query vector gets compared against every stored vector checking Vector 1 Vector 2 Vector 3 all the way through Vector N. For N vectors of d dimensions each query needs N times d multiply and add steps and must read N times d times 4 bytes of float32 data from memory. Double the collection and the work doubles.

![A query vector being compared against every stored vector including Vector 1 Vector 2 Vector 3 and Vector N](../images/brute-force-search/1785789931885-526524056.png)

*This exhaustive comparison against every single vector is exactly what makes brute force search both simple and guaranteed accurate.*

### 3.3 Important components

- The query vector produced by the same embedding model as the stored vectors.
- The stored vectors kept as one contiguous matrix so they can be scanned quickly.
- A similarity function such as cosine similarity or dot product applied to every row.
- A top k selection step that keeps only the k best scores.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Normalise the query and stored vectors if you use cosine similarity so a dot product gives the cosine.
> - Multiply the matrix of stored vectors by the query vector to get one score per vector.
> - Select the k highest scores with a partial sort such as numpy argpartition.
> - Sort just those k and return their ids and scores.

### 4.2 Internal processing

All scores are computed in one matrix operation and then only the top k are picked. A full sort of N scores costs N log N but a partial selection such as argpartition costs about N which matters when N is in the millions. For many queries at once the scan becomes a matrix times matrix product that BLAS libraries and GPUs run very efficiently.

![All similarity scores being sorted and the top K matches being returned](../images/brute-force-search/1785789933420-32657479.png)

*This sort-and-select step is exactly how brute force search turns raw similarity scores into a clean set of final results.*

### 4.3 Data flow

Every query triggers a full scan of the entire dataset. The query flows in the scores flow out for every stored vector and only the k best ids and scores leave the search. Because nothing is precomputed new vectors can be appended and searched immediately.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Brute force search is perfectly accurate but its cost grows linearly with the data. Approximate search covered throughout the rest of this module gives up a little accuracy so that each query only looks at a small fraction of the vectors.

![Brute force search being perfectly accurate but slow at scale and approximate search being slightly less accurate but much faster](../images/brute-force-search/1785789934885-918213772.png)

*This exact trade-off is the reason approximate nearest neighbor algorithms exist at all.*

### 5.2 Component interaction

- Brute force runs directly on the vectors stored with the methods from the previous module.
- It is the ground truth for recall@k when you evaluate any approximate index.
- KNN covered in the next lesson formalises finding the k closest points and brute force is the exact way to compute it.
- Compression from the previous module still helps because int8 or float16 vectors make the scan read fewer bytes.

### 5.3 Scalability considerations

On a small dataset brute force search is fast enough for most purposes but on a massive dataset it becomes too slow for real-time use. One query over 1 million 768 dimension vectors reads about 3 GB which takes tens to a few hundred milliseconds on a CPU depending on hardware. At 100 million vectors it is hundreds of GB per query which is far too slow without an index.

![A small dataset where brute force is fast enough and a massive dataset where brute force becomes too slow](../images/brute-force-search/1785789936467-530190515.png)

*This exact scaling problem is what motivates every approximate search algorithm covered later in this module.*

### 5.4 Where it fits in production

Brute force fits small collections up to roughly a few hundred thousand vectors searches restricted by a selective metadata filter to a small subset offline batch jobs and evaluation. Several vector databases switch to brute force automatically when a filter leaves only a few candidates.

---

## 6. Examples

### 6.1 Beginner example

Brute force over five tiny FAQ vectors. The function normalises the vectors so the dot product is cosine similarity and uses argpartition to pick the top k.

```python
import numpy as np

def brute_force_search(query, vectors, k=5):
    vectors = vectors / np.linalg.norm(vectors, axis=1, keepdims=True)
    query = query / np.linalg.norm(query)
    scores = vectors @ query
    k = min(k, len(scores))
    top = np.argpartition(-scores, k - 1)[:k]
    top = top[np.argsort(-scores[top])]
    return top, scores[top]

docs = [
    "How do I get a refund",
    "Refund status for my UPI payment",
    "Track my order",
    "Change delivery address",
    "Cancel my order and get money back",
]
vectors = np.array([
    [0.9, 0.1, 0.0, 0.2],
    [0.8, 0.0, 0.1, 0.4],
    [0.1, 0.9, 0.2, 0.0],
    [0.0, 0.7, 0.6, 0.1],
    [0.7, 0.3, 0.0, 0.3],
])
query = np.array([1.0, 0.1, 0.0, 0.3])

ids, scores = brute_force_search(query, vectors, k=3)
for i, s in zip(ids, scores):
    print(f"{s:.3f}  {docs[i]}")

```

Output:

```text
0.997  How do I get a refund
0.975  Refund status for my UPI payment
0.955  Cancel my order and get money back
```

The two refund questions and the cancel and money back question score highest because their vectors point in the same direction as the query.

### 6.2 Intermediate example

How the work per query grows with collection size for 768 dimension float32 vectors.

```python
dim = 768
for n in [10_000, 100_000, 1_000_000, 10_000_000, 100_000_000]:
    gb_scanned = n * dim * 4 / 1e9
    multiply_adds = n * dim
    print(f"{n:>11,} vectors  {gb_scanned:>7.2f} GB read per query  {multiply_adds / 1e9:>6.2f} billion multiply-adds")

```

Output:

```text
     10,000 vectors     0.03 GB read per query    0.01 billion multiply-adds
    100,000 vectors     0.31 GB read per query    0.08 billion multiply-adds
  1,000,000 vectors     3.07 GB read per query    0.77 billion multiply-adds
 10,000,000 vectors    30.72 GB read per query    7.68 billion multiply-adds
100,000,000 vectors   307.20 GB read per query   76.80 billion multiply-adds
```

The work is exactly linear in N. Memory bandwidth is usually the limit so the GB read per query column is the best quick guide to latency. This is the number that tells you when to move to an ANN index.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many RAG prototypes and internal tools store a few thousand chunks in a NumPy array or a FAISS IndexFlatIP and search them by brute force. Search takes milliseconds there is no index to tune and results are exact. Teams move to HNSW or IVF only when the collection or traffic grows.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of batched brute force search over 50000 vectors. It searches 20 queries in one matrix product and checks the answer against FAISS IndexFlatIP which is also an exact brute force index.

```python
import faiss
import numpy as np

def normalise(x):
    return x / np.linalg.norm(x, axis=1, keepdims=True)

def brute_force_batch(queries, vectors, k):
    scores = queries @ vectors.T
    top = np.argpartition(-scores, k - 1, axis=1)[:, :k]
    order = np.argsort(-np.take_along_axis(scores, top, axis=1), axis=1)
    top = np.take_along_axis(top, order, axis=1)
    return np.take_along_axis(scores, top, axis=1), top

rng = np.random.default_rng(0)
vectors = normalise(rng.normal(size=(50_000, 128))).astype("float32")
queries = normalise(rng.normal(size=(20, 128))).astype("float32")

scores, ids = brute_force_batch(queries, vectors, k=5)
print("Query 0 top 5 ids:", ids[0].tolist())
print("Query 0 top 5 scores:", [round(float(s), 3) for s in scores[0]])

index = faiss.IndexFlatIP(128)
index.add(vectors)
faiss_scores, faiss_ids = index.search(queries, 5)
print("Same ids as FAISS IndexFlatIP for all 20 queries:", bool((faiss_ids == ids).all()))

```

Output:

```text
Query 0 top 5 ids: [15607, 44866, 46355, 26, 41708]
Query 0 top 5 scores: [0.347, 0.336, 0.336, 0.327, 0.326]
Same ids as FAISS IndexFlatIP for all 20 queries: True
```

### 7.2 Code explanation

- normalise makes every vector unit length so the dot product equals cosine similarity.
- queries @ vectors.T scores all 20 queries against all 50000 vectors in one matrix product.
- argpartition picks the top 5 per row without sorting all 50000 scores and argsort then orders only those 5.
- FAISS IndexFlatIP returns the same ids which confirms both are exact. Random vectors give low scores here. Real embeddings of similar texts score much higher.

### 7.3 Best coding practices

- Keep vectors in one contiguous float32 matrix rather than a Python dict of lists.
- Use matrix operations and argpartition instead of a Python loop and a full sort.
- Batch queries together when you can so the scan becomes a fast matrix product.
- Normalise once at insert time not on every query.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy for small collections and quick experiments.
- FAISS IndexFlatL2 and IndexFlatIP for fast exact search on CPU and GPU.
- scikit-learn NearestNeighbors with algorithm set to brute for exact neighbours with many metrics.
- PyTorch matrix products for brute force on a GPU.

### 8.2 Frameworks

Vector databases offer brute force too. Milvus has a FLAT index. pgvector does an exact scan when no vector index is used. Elasticsearch can run exact kNN with a script_score query. Weaviate has a flat index type for small collections.

### 8.3 Tools

ANN-Benchmarks and similar suites compute brute force ground truth and then plot recall against queries per second for each ANN library. You can do the same on your own data with a flat index and a few hundred queries.

### 8.4 When to use each

Use brute force when the collection is small when a filter narrows the search to a small subset or when you need exact results for evaluation. Use ANN indexes covered in the rest of this module when the scan no longer fits your latency budget.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Always returns the exact nearest neighbours.
- No index to build tune or rebuild so inserts and deletes are instant.
- Simple to implement and debug.
- Provides the ground truth for measuring every approximate method.

### 9.2 Drawbacks

- Work per query grows linearly with the number of vectors.
- Needs to read every vector so memory bandwidth limits speed.
- Too slow for low latency search over tens of millions of vectors.
- Cost per query grows with dimension as well.

### 9.3 Trade-offs

Brute force trades speed for perfect accuracy. Every algorithm covered later in this module makes the opposite trade. They look at only part of the data and accept that a few true neighbours may be missed in exchange for much faster queries.

### 9.4 Common mistakes

- Looping over vectors in Python and calling a similarity function per vector instead of one matrix product.
- Fully sorting millions of scores when only the top k are needed.
- Mixing unnormalised vectors with a dot product when cosine similarity was intended.
- Moving to a complex ANN index for a few thousand vectors where brute force was already fast.

---

## 10. Best Practices

### 10.1 Industry standards

Start with brute force and measure. Move to an ANN index only when the measured p95 latency or cost at your expected collection size is too high. Keep a flat index around for recall checks.

### 10.2 Optimization techniques

Use float32 or smaller formats in one contiguous array use BLAS backed matrix products and argpartition and batch queries. On a GPU brute force over a few million vectors can still be very fast.

### 10.3 Performance recommendations

Measure latency at the collection size you expect in a year not only today. Linear growth means a tenfold bigger collection gives roughly tenfold slower queries.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 FAISS from Meta

FAISS provides IndexFlatL2 and IndexFlatIP for exact search on CPU and GPU and recommends them as the baseline and ground truth for its approximate indexes.

### 11.2 pgvector

Without an HNSW or IVFFlat index pgvector performs exact nearest neighbour search by scanning the table. Its documentation notes that adding an approximate index trades some recall for speed.

### 11.3 Qdrant and Weaviate

Both switch to a full scan when a filter leaves few candidates. Qdrant uses a full_scan_threshold setting and Weaviate uses flatSearchCutoff for this decision.

### 11.4 Milvus

Milvus offers a FLAT index type that performs exhaustive search with full recall and is suggested for small collections or when exact results are needed.

### 11.5 Elasticsearch and OpenSearch

Besides approximate kNN both support exact brute force scoring through script_score queries which is useful on small filtered subsets.

### 11.6 ANN-Benchmarks

The public ANN-Benchmarks project measures every algorithm against exact brute force neighbours and reports recall against queries per second.

A typical production system uses an ANN index for the main search path a brute force scan when a metadata filter leaves only a small set of candidates and a flat index offline to compute ground truth for regular recall checks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a brute force search benchmark and find the collection size where it stops meeting a 50 millisecond latency target on your machine.

### 12.2 Step-by-step implementation

1. Generate normalised random vectors of 384 dimensions at sizes of 10000 100000 and 1000000.
2. Implement a Python loop version and a vectorised NumPy version with argpartition.
3. Measure the median query time of each over 50 queries at each size.
4. Repeat with FAISS IndexFlatIP and with batches of 32 queries.
5. Plot time against size and mark where each version crosses 50 milliseconds.

### 12.3 Production-ready approach

In production keep brute force for small collections filtered subsets and evaluation and put an ANN index on the main path once measurements show the scan is too slow at your scale.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are Python loops that make brute force hundreds of times slower than it needs to be unnormalised vectors that make dot product rank long vectors first and comparing a query embedded with one model against vectors from another.

### 13.2 Debugging techniques

If results look wrong compare your scores for one query with a direct numpy calculation and with FAISS IndexFlatIP. If search is slow check the array dtype and memory layout and whether you are sorting all scores.

### 13.3 Monitoring

Monitor collection size and p95 query latency together. Plot them over time so you can see the linear trend and plan the move to an ANN index before users notice.

### 13.4 Logging

Log the collection size the number of candidates after filtering and the latency for each search. This shows whether slow queries come from large unfiltered scans.

### 13.5 Security

Apply tenant and access filters before the scan so a brute force search never scores or returns vectors a user is not allowed to see.

### 13.6 Cost optimization

Brute force has no index cost but every query pays for a full scan. When query volume is high an ANN index usually costs less overall even though it uses more memory.

---

## 14. Summary

### 14.1 Key takeaways

- Brute force search compares the query with every stored vector and returns the exact top k.
- Work per query is N times d so it grows linearly with the collection.
- Vectorised matrix products and argpartition make it fast at small and medium scale.
- It is the ground truth for measuring the recall of approximate methods.

### 14.2 Important points to remember

- Brute force is the right choice for small collections and small filtered subsets.
- Move to ANN only when measured latency or cost demands it.
- The next lesson covers KNN which formalises finding the k closest vectors to a query.

### 14.3 Quick revision

Brute force search scores every stored vector against the query and returns the exact k best. It is simple and always correct but its cost grows linearly with the data. Use it for small collections filtered subsets and ground truth. The next lesson covers KNN which formally defines finding the k closest vectors to a query.

