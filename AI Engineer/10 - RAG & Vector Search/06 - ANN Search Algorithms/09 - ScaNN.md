# ScaNN

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/scann

The previous lesson covered LSH hashing similar vectors into the same buckets. This lesson covers ScaNN a highly optimized approximate nearest neighbor algorithm developed by Google.

![Large scale vector search optimized for accuracy and speed together efficient at Google scale](../images/scann/1785844902576-255542775.png)

*This is exactly what ScaNN does: it balances accuracy and speed for vector search at massive scale.*

---

## 1. Introduction

### 1.1 What is it?

ScaNN short for Scalable Nearest Neighbors is an approximate nearest neighbor algorithm developed by Google that combines partitioning quantization and reranking for highly efficient search.

ScaNN was open sourced by Google Research in 2020 along with the ICML 2020 paper Accelerating Large-Scale Inference with Anisotropic Vector Quantization by Guo and others. It is built mainly for maximum inner product search which is the dot product scoring used by most embedding models.

### 1.2 Why does it exist?

ScaNN exists because Google needed an ANN algorithm carefully tuned for a strong balance of speed accuracy and memory at massive scale.

### 1.3 Why should you learn it?

ScaNN represents a highly refined production-proven approach to ANN search useful to understand alongside HNSW and IVF-PQ covered in earlier lessons.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-organized assembly line where each station is finely tuned for its specific task produces results faster and more reliably than a rough ad-hoc process. ScaNN is built the same way with each stage carefully optimized for its role in search.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company running search across billions of items needs an algorithm tuned specifically for that scale not just a general-purpose approach. ScaNN solves this by combining several optimized techniques into one carefully engineered pipeline.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without algorithms like ScaNN achieving the very best balance of speed accuracy and memory at massive scale would require significant custom engineering from scratch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ScaNN | Scalable Nearest Neighbors Google's optimized ANN library |
| Partitioning tree | A k-means based split of the data into leaves like IVF clusters. num_leaves_to_search plays the role of nprobe |
| Asymmetric hashing (AH) | ScaNN's name for PQ style scoring of compressed vectors against an exact query with lookup tables |
| Anisotropic quantization | A training loss for the code books that punishes error along the direction of a data point more than error across it |
| Reordering | ScaNN's name for reranking. The top candidates from compressed scores are rescored with exact vectors |

### 3.2 Fundamental principles

At build time ScaNN splits the data into leaves with a k-means tree and compresses every vector with anisotropic quantization. At query time it picks the most promising leaves, scores their compressed vectors quickly with lookup tables and then reranks the best few hundred candidates with exact dot products.

![A query vector going through partitioning and scoring candidates anisotropic quantization and reranking top candidates](../images/scann/1785790586433-461332549.png)

*This multi-stage pipeline is exactly what allows ScaNN to combine speed and accuracy so effectively.*

### 3.3 Important components

- A partitioning step similar to the clustering covered for IVF in an earlier lesson.
- Anisotropic quantization a specialized compression technique tuned for ranking accuracy.
- A reranking stage refining results using more precise comparisons on a small candidate set.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build time: train a k-means tree that splits the dataset into many leaves.
> - Build time: compress each vector into short codes using code books trained with the anisotropic loss.
> - Query time: score the leaf centroids and keep the num_leaves_to_search best leaves.
> - Query time: score every compressed vector in those leaves with SIMD friendly lookup tables and keep the top candidates.
> - Query time: reorder those candidates with exact dot products and return the final top K.

### 4.2 Internal processing

Standard quantization treats all directions equally and simply minimises the size of the error. Anisotropic quantization notices that for inner product search the data point matters most for queries that point the same way as it does. For those queries an error parallel to the data point changes the score a lot while an error at right angles barely changes it. So the loss gives parallel error a larger weight and the ranking of the top results stays more accurate.

![Standard quantization treating all directions equally and anisotropic quantization focusing accuracy on directions that matter most for ranking](../images/scann/1785790587916-825609077.png)

*This targeted focus is exactly what sets ScaNN apart from simpler compression approaches like plain product quantization covered in an earlier lesson.*

### 4.3 Data flow

HNSW offers strong recall with higher memory use. IVF-PQ offers lower memory with moderate recall. ScaNN aims for a highly tuned balance of speed recall and memory.

![HNSW offering strong recall and higher memory IVF-PQ offering lower memory and moderate recall and ScaNN offering a highly tuned balance of speed recall and memory](../images/scann/1785790589503-425566648.png)

*This positioning shows exactly why ScaNN is often chosen when a carefully balanced trade-off matters more than optimizing for just one dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

At the scale of billions of vectors ScaNN's optimized pipeline produces fast accurate search results exactly the scale it was originally designed for.

![Billions of vectors going through the ScaNN optimized pipeline to produce fast accurate search results](../images/scann/1785790590897-133201077.png)

*This is the exact scale and use case ScaNN was built for at Google motivating many of its specific design choices.*

### 5.2 Component interaction

- ScaNN combines ideas related to the clustering covered for IVF and the compression covered for product quantization both in earlier lessons.
- It gets used inside vector search systems needing a carefully tuned balance across speed recall and memory.
- DiskANN covered in the next lesson takes a different approach focusing on searching vectors stored on disk.

### 5.3 Scalability considerations

ScaNN scales by combining three reductions. The tree removes most of the data from each query. Compressed scoring makes each remaining candidate cheap. Reordering spends exact work only on a few hundred vectors. Google has kept improving it. SOAR added in 2023 assigns each vector to extra partitions in a careful way so fewer leaves need to be searched.

### 5.4 Where it fits in production

ScaNN fits well in large-scale production systems that need a carefully tuned production-proven balance of speed accuracy and memory.

---

## 6. Examples

### 6.1 Beginner example

See why anisotropic quantization works. The code takes a unit vector x and queries that point roughly the same way. It then adds an error of the same size to x once along x and once at right angles and measures how much the query scores move.

```python
import numpy as np

rng = np.random.default_rng(0)
dimension = 64
x = rng.normal(size=dimension)
x /= np.linalg.norm(x)

queries = x + 0.6 * rng.normal(size=(5000, dimension)) / np.sqrt(dimension)
queries /= np.linalg.norm(queries, axis=1, keepdims=True)

error_size = 0.1
parallel = error_size * x
orthogonal = rng.normal(size=dimension)
orthogonal -= (orthogonal @ x) * x
orthogonal = error_size * orthogonal / np.linalg.norm(orthogonal)

print("mean query score for x:", round(float((queries @ x).mean()), 3))
print("score change from parallel error  :", round(float(np.abs(queries @ parallel).mean()), 4))
print("score change from orthogonal error:", round(float(np.abs(queries @ orthogonal).mean()), 4))

```

The parallel error moves the scores by about 0.086 on average while the orthogonal error moves them by only about 0.005 which is about 16 times less. Both errors have the same length so a loss that treats them equally wastes accuracy. This is the whole idea behind anisotropic quantization. The code runs with numpy alone.

### 6.2 Intermediate example

Tune the two main search time knobs and measure recall@10 against brute force. The ScaNN package installs with pip install scann and ships prebuilt wheels mainly for Linux so run this on a Linux machine or in a container.

```python
import numpy as np
import scann

rng = np.random.default_rng(0)
data = rng.normal(size=(100000, 128)).astype("float32")
data /= np.linalg.norm(data, axis=1, keepdims=True)
queries = data[:200] + 0.01
queries /= np.linalg.norm(queries, axis=1, keepdims=True)
k = 10

true_ids = np.argsort(-(queries @ data.T), axis=1)[:, :k]

searcher = scann.scann_ops_pybind.builder(data, k, "dot_product").tree(
    num_leaves=400, num_leaves_to_search=20, training_sample_size=100000
).score_ah(2, anisotropic_quantization_threshold=0.2).reorder(100).build()

for leaves, reorder in [(5, 20), (20, 50), (20, 100), (60, 200)]:
    ids, _ = searcher.search_batched(queries, leaves_to_search=leaves, pre_reorder_num_neighbors=reorder)
    recall = sum(len(set(a) & set(t)) for a, t in zip(ids, true_ids)) / true_ids.size
    print(f"leaves_to_search={leaves:<3} reorder={reorder:<4} recall@10={recall:.3f}")

```

Expect recall to rise as leaves_to_search and the reorder count grow and query time to rise with them. Normalising the vectors first turns dot product search into cosine similarity search which is how the ScaNN examples prepare their data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Vertex AI Vector Search on Google Cloud is built on ScaNN and AlloyDB for PostgreSQL offers a ScaNN index type for vector columns. Teams using either service get ScaNN without running the library themselves.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example building and querying a ScaNN index over one hundred thousand normalised vectors. Like the previous example it needs the scann package on Linux.

```python
import numpy as np
import scann

rng = np.random.default_rng(0)
vectors = rng.normal(size=(100000, 128)).astype("float32")
vectors /= np.linalg.norm(vectors, axis=1, keepdims=True)

searcher = scann.scann_ops_pybind.builder(vectors, 10, "dot_product").tree(
    num_leaves=400, num_leaves_to_search=20, training_sample_size=100000
).score_ah(2, anisotropic_quantization_threshold=0.2).reorder(100).build()

query = vectors[5] + 0.01
query /= np.linalg.norm(query)
neighbors, distances = searcher.search(query)
print(neighbors[:5])
print("vector 5 found first:", neighbors[0] == 5)

```

### 7.2 Code explanation

- builder takes the data, the default number of neighbours to return and the scoring function which is dot_product here.
- tree splits the data into 400 leaves and searches 20 of them per query which is like IVF with nlist 400 and nprobe 20.
- score_ah(2, anisotropic_quantization_threshold=0.2) compresses every 2 dimensions into one code. The threshold is what switches on the anisotropic loss. Leaving it out gives plain asymmetric hashing.
- reorder(100) rescores the top 100 compressed candidates with exact dot products before returning the final 10.
- The query sits next to vector 5 so vector 5 should come back first.

### 7.3 Best coding practices

- Normalise vectors when you want cosine similarity because ScaNN's dot_product scoring does not normalise for you.
- Tune num_leaves_to_search and the reorder count together to balance speed and recall for the specific application.
- Benchmark ScaNN against other ANN algorithms on real data before choosing it for production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official ScaNN library released and maintained by Google Research and installed with pip install scann.
- Vertex AI Vector Search offering ScaNN based vector search as a managed service.
- AlloyDB for PostgreSQL offering a ScaNN index through its alloydb_scann extension.

### 8.2 Frameworks

Milvus offers a SCANN index type and the ScaNN library can be used directly from Python next to any database that stores the source data.

### 8.3 Tools

Benchmarking suites like ANN-Benchmarks include ScaNN alongside HNSW and IVF-PQ for direct comparison.

### 8.4 When to use each

Consider ScaNN when a carefully tuned balance of speed recall and memory matters more than the simplicity of a single-technique approach like plain HNSW or IVF.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Achieves a strong carefully tuned balance of speed accuracy and memory.
- Proven at massive scale within Google's own production systems.

### 9.2 Drawbacks

- More complex to configure than simpler single-technique algorithms.
- Its multi-stage pipeline can be harder to reason about and debug.

### 9.3 Trade-offs

ScaNN trades some implementation simplicity for a highly refined balance of speed recall and memory across its combined pipeline stages.

### 9.4 Common mistakes

- Using default settings without tuning them for the specific dataset and application.
- Not benchmarking ScaNN against simpler alternatives before adopting its added complexity.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice benchmarks ScaNN against HNSW and IVF-PQ on real workloads before committing to it in production.

### 10.2 Optimization techniques

Tune each pipeline stage partitioning quantization and reranking incrementally measuring the effect on both speed and recall.

### 10.3 Performance recommendations

Match ScaNN's configuration to actual production traffic patterns and latency requirements before finalizing settings.

---

## 11. Real Company Usage

### 11.1 Google

Google Research developed ScaNN and released it as open source in 2020. It is the engine behind Vertex AI Vector Search.

### 11.2 AlloyDB

AlloyDB for PostgreSQL added a ScaNN index for vector search in 2024 as an alternative to the pgvector HNSW and IVF indexes.

### 11.3 Meta

Meta's FAISS uses a similar trick in its fast scan PQ indexes. Short 4 bit codes are scored with lookup tables held in SIMD registers which is also how ScaNN keeps compressed scoring fast.

### 11.4 Milvus

Milvus offers SCANN as one of its index types next to HNSW IVF and DiskANN.

### 11.5 ANN-Benchmarks

The public ANN-Benchmarks project includes ScaNN and it has been among the fastest libraries at high recall on datasets such as glove-100-angular.

### 11.6 Research

The core ideas are published. Anisotropic vector quantization appeared at ICML 2020 and SOAR spilling appeared at NeurIPS 2023 both from Google Research.

### 11.7 Production architecture

A typical production system adopting ScaNN carefully tunes its partitioning quantization and reranking stages together based on measured recall and latency targets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ScaNN index and compare its speed and recall against HNSW and IVF-PQ both covered in earlier lessons on the same dataset.

### 12.2 Step-by-step implementation

1. Generate a dataset of one hundred thousand random vectors.
2. Build a ScaNN index an HNSW index and an IVF-PQ index over this dataset.
3. Run the same set of queries against all three indexes.
4. Compare recall memory usage and query latency across all three approaches.

### 12.3 Production-ready approach

A production-ready approach continuously benchmarks ScaNN against alternatives as data grows confirming it remains the right choice over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is leaving reranking count too low missing accuracy gains that a slightly larger candidate set would provide.

### 13.2 Debugging techniques

If recall looks lower than expected try increasing num_leaves_to_search or the reranking count and measure the impact.

### 13.3 Monitoring

Monitor recall and latency together in production since ScaNN's multiple tunable stages interact closely.

### 13.4 Logging

Log the specific configuration used for each pipeline stage making it easier to trace quality issues to a specific setting.

### 13.5 Security

Ensure ScaNN search results still respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

ScaNN's carefully tuned balance can reduce both compute and memory cost compared to a less optimized approach at the same accuracy level.

---

## 14. Summary

### 14.1 Key takeaways

- ScaNN combines partitioning anisotropic quantization and reranking into one optimized pipeline.
- It was developed by Google specifically for a strong balance of speed recall and memory at massive scale.
- It trades some configuration simplicity for highly refined production performance.

### 14.2 Important points to remember

- Tune each pipeline stage carefully based on measured recall and latency.
- Benchmark ScaNN against HNSW and IVF-PQ before adopting it in production.
- The next lesson covers DiskANN searching vectors that live on disk instead of memory.

### 14.3 Quick revision

ScaNN combines partitioning anisotropic quantization and reranking into a single carefully tuned pipeline developed by Google for a strong balance of speed recall and memory at massive scale. The next lesson covers DiskANN exploring how to search vectors that live on disk instead of memory.

