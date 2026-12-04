# IVF-PQ

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/ivf-pq

The previous lesson covered IVF partitioning vectors into clusters for faster search. This lesson covers IVF-PQ that combines that same clustering approach with vector compression for even greater efficiency.

![IVF buckets combined with product quantization for compressed even faster search](../images/ivf-pq/1785844897715-799794259.png)

*This is exactly what IVF-PQ does: it combines bucket-based search with compression for both speed and smaller storage.*

---

## 1. Introduction

### 1.1 What is it?

IVF-PQ combines IVF cluster partitioning with product quantization a compression technique to search large vector datasets using dramatically less memory.

Product quantization gets its own lesson next so here is the short version. Split a 128 dimension vector into m pieces such as 16 pieces of 8 numbers each. For each piece learn 256 typical values with k-means. Store each piece as the 1 byte number of its closest typical value. The vector shrinks from 512 bytes to 16 bytes.

### 1.2 Why does it exist?

IVF-PQ exists because plain IVF still stores full-precision vectors within each cluster and compressing those vectors further reduces memory needs at massive scale.

### 1.3 Why should you learn it?

IVF-PQ is one of the most memory-efficient ANN approaches available making it essential for extremely large-scale vector search deployments.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Organizing a warehouse into labeled sections then storing items in that warehouse in compact stackable boxes saves space in two different ways at once. IVF-PQ combines clustering and compression in this same complementary way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to search billions of vectors but cannot afford the memory that plain IVF or HNSW would require. IVF-PQ solves this by compressing vectors within each cluster cutting memory needs dramatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without combining clustering and compression searching truly massive vector datasets in the billions would require an impractical amount of memory.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| IVF-PQ | An ANN method combining IVF clustering with product quantization compression |
| Product quantization | A technique that splits a vector into m sub-vectors and stores each as the id of its nearest learned centroid |
| Code book | The learned centroids for each sub-vector. With 8 bits there are 256 per sub-vector |
| m | How many sub-vectors each vector is split into. It must divide the dimension and equals the bytes per vector when bits is 8 |
| Residual | The vector minus its IVF centroid. IVF-PQ compresses this difference instead of the raw vector |
| Lookup table | A small table of distances between the query pieces and every code book entry built once per query and list |

### 3.2 Fundamental principles

IVF-PQ combines two ideas. IVF handles cluster partitioning and product quantization handles vector compression working together in the same index.

![IVF-PQ combining IVF cluster partitioning and product quantization vector compression](../images/ivf-pq/1785790339517-488160325.png)

*This combination of two complementary techniques is exactly what makes IVF-PQ so memory efficient at large scale.*

### 3.3 Important components

- The IVF clustering layer covered in the previous lesson narrowing down which vectors to compare against.
- The product quantization layer covered in more depth in the next lesson compressing each vector into m small codes.
- Code books learned during training one per sub-vector that turn codes back into approximate values and distances.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train the IVF centroids with k-means exactly as for plain IVF.
> - For each vector subtract its nearest centroid to get a residual. Residuals are small and similar across clusters so they compress well.
> - Train the PQ code books on residuals and store each vector as m one byte codes in its cluster list.
> - When a query arrives find the nprobe nearest centroids. For each probed list build a lookup table of distances between the query residual pieces and every code book entry.
> - Score each stored vector by adding m numbers from that table. No vector is decompressed. Return the top K and optionally rerank them with full vectors.

### 4.2 Internal processing

A query vector finds its nearest clusters then searches the compressed vectors stored within those clusters returning the top K matches found.

![A query vector finding nearest clusters searching compressed vectors in those clusters and returning top K matches](../images/ivf-pq/1785790340953-732228269.png)

*This is the same overall search flow as plain IVF with compressed vectors making each comparison within a cluster much cheaper.*

### 4.3 Data flow

Plain IVF uses moderate memory since it still stores full precision vectors. A 128 dimension float vector takes 512 bytes in an IVFFlat list. With IVF-PQ and m set to 16 the same vector takes 16 bytes of codes plus its 8 byte id so memory drops by roughly 20 times.

![Plain IVF using moderate memory and IVF-PQ using dramatically lower memory](../images/ivf-pq/1785790342388-503886256.png)

*This memory savings is the primary reason teams choose IVF-PQ over plain IVF at truly massive scale.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Light compression within IVF-PQ preserves higher accuracy while heavy compression reduces memory further but at the cost of lower accuracy.

![Compression level within IVF-PQ with light compression giving higher accuracy and heavy compression giving lower accuracy](../images/ivf-pq/1785790343842-18727451.png)

*This accuracy trade-off needs to be tuned carefully since IVF-PQ is already combining two separate sources of approximation.*

### 5.2 Component interaction

- IVF-PQ combines the IVF clustering covered in the previous lesson with the compression covered in the next lesson.
- It gets used inside vector databases covered in an earlier module when extreme memory efficiency is required.
- Product quantization covered in more depth in the next lesson is the compression technique that makes IVF-PQ possible.

### 5.3 Scalability considerations

IVF-PQ scales to billions of vectors because memory per vector is tiny. One billion vectors at 16 bytes each need about 16 GB of codes against about 512 GB for raw 128 dimension floats. The FAISS team used IVF-PQ style indexes on GPUs in their 2017 paper on billion scale similarity search.

### 5.4 Where it fits in production

IVF-PQ fits best in truly massive-scale production systems where memory cost at scale becomes the dominant constraint.

---

## 6. Examples

### 6.1 Beginner example

Build a plain IVF index and an IVF-PQ index on the same data and compare size and recall@10.

```python
import faiss
import numpy as np

rng = np.random.default_rng(21)
dimension = 128
centres = rng.normal(size=(300, dimension)).astype("float32")
data = centres[rng.integers(0, 300, 100000)] + 0.4 * rng.normal(size=(100000, dimension)).astype("float32")
queries = data[rng.choice(len(data), 300, replace=False)] + 0.05
k = 10

flat = faiss.IndexFlatL2(dimension)
flat.add(data)
_, true_ids = flat.search(queries, k)

def report(name, index):
    index.train(data)
    index.add(data)
    index.nprobe = 16
    _, ids = index.search(queries, k)
    recall = sum(len(set(a) & set(t)) for a, t in zip(ids, true_ids)) / true_ids.size
    size_mb = faiss.serialize_index(index).nbytes / 1e6
    print(f"{name:<9} size={size_mb:6.1f} MB  recall@10={recall:.3f}")

nlist = 256
report("IVFFlat", faiss.IndexIVFFlat(faiss.IndexFlatL2(dimension), dimension, nlist))
report("IVFPQ m16", faiss.IndexIVFPQ(faiss.IndexFlatL2(dimension), dimension, nlist, 16, 8))

```

IVFFlat takes about 52.1 MB with recall@10 of 1.000. IVF-PQ with m set to 16 takes about 2.7 MB but recall@10 drops to about 0.33. The compression is real and so is the accuracy cost. The next example shows how to win most of the recall back.

### 6.2 Intermediate example

Sweep m and add a rerank step that rescores the top candidates with full vectors using IndexRefineFlat.

```python
import faiss
import numpy as np

rng = np.random.default_rng(21)
dimension = 128
centres = rng.normal(size=(300, dimension)).astype("float32")
data = centres[rng.integers(0, 300, 100000)] + 0.4 * rng.normal(size=(100000, dimension)).astype("float32")
queries = data[rng.choice(len(data), 300, replace=False)] + 0.05
k = 10

flat = faiss.IndexFlatL2(dimension)
flat.add(data)
_, true_ids = flat.search(queries, k)

def recall_of(ids):
    return sum(len(set(a) & set(t)) for a, t in zip(ids, true_ids)) / true_ids.size

for m in [8, 16, 32, 64]:
    ivfpq = faiss.IndexIVFPQ(faiss.IndexFlatL2(dimension), dimension, 256, m, 8)
    index = faiss.IndexRefineFlat(ivfpq)
    index.train(data)
    index.add(data)
    ivfpq.nprobe = 16

    _, ids_pq = ivfpq.search(queries, k)
    index.k_factor = 10
    _, ids_rerank = index.search(queries, k)
    print(f"m={m:<3} codes={m:>2} bytes per vector  recall@10={recall_of(ids_pq):.3f}  with rerank={recall_of(ids_rerank):.3f}")

```

Recall without rerank grows from about 0.20 at m 8 to about 0.84 at m 64. With rerank over 10 x K candidates it rises to about 0.64 at m 8, about 0.99 at m 32 and 1.000 at m 64. IndexRefineFlat keeps the full vectors in memory so the memory saving is lost here. Production systems keep the full vectors on SSD or in a cheaper store and fetch only the few hundred they rerank.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Billion scale benchmarks such as Deep1B and SIFT1B are commonly served with IVF-PQ in FAISS often on GPUs. The pattern is always the same. Codes stay in RAM or GPU memory and only a short candidate list is reranked with exact distances.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that builds an IVF-PQ index over one hundred thousand vectors and queries next to vector 99.

```python
import faiss
import numpy as np

rng = np.random.default_rng(0)
dimension = 128
nlist = 256
m = 16
bits = 8

vectors = rng.random((100000, dimension), dtype=np.float32)

quantizer = faiss.IndexFlatL2(dimension)
index = faiss.IndexIVFPQ(quantizer, dimension, nlist, m, bits)
index.train(vectors)
index.add(vectors)

index.nprobe = 16
query = vectors[99:100] + 0.01
distances, indices = index.search(query, 5)
print("nearest ids:", indices[0])
print("approximate squared distances:", distances[0].round(2))
print("bytes per vector in the lists:", index.code_size, "instead of", dimension * 4)

```

### 7.2 Code explanation

- m set to 16 splits each 128 dimension vector into 16 sub-vectors of 8 numbers. m must divide the dimension.
- bits set to 8 gives each sub-vector code book 256 entries so each code fits in one byte and code_size prints 16.
- Training learns the IVF centroids and the PQ code books. It needs at least about 39 x 256 points which is close to 10,000 or FAISS warns.
- Vector 99 comes back first but its squared distance prints as 2.89 although the true value is 0.0128. Distances from codes are estimates which is why a rerank step helps when exact order matters.

### 7.3 Best coding practices

- Train the index on a representative sample of the actual data distribution for best compression quality.
- Test different m values. Each doubling of m doubles memory and usually lifts recall a lot.
- Add a rerank step over a few times K candidates when recall from codes alone is not enough.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS providing a mature well-optimized IVF-PQ implementation.
- Milvus offering IVF-PQ as a configurable index option for large-scale deployments.

### 8.2 Frameworks

Large-scale vector database frameworks commonly offer IVF-PQ specifically for deployments operating at extreme scale.

### 8.3 Tools

Benchmarking tools help measure the exact memory savings and recall trade-off of IVF-PQ compared to plain IVF or HNSW.

### 8.4 When to use each

Use IVF-PQ when operating at truly massive scale where memory cost is the dominant concern. Use plain IVF or HNSW when memory is less constrained and accuracy matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically reduces memory usage compared to plain IVF or HNSW.
- Scales exceptionally well to billions of vectors.

### 9.2 Drawbacks

- Compression introduces an additional accuracy trade-off on top of the approximation from clustering.
- Requires careful tuning of both clustering and compression parameters together.

### 9.3 Trade-offs

IVF-PQ trades some accuracy from both clustering and compression combined for very large memory savings a trade-off well suited to massive-scale systems.

### 9.4 Common mistakes

- Applying overly aggressive compression settings without testing the impact on recall.
- Using IVF-PQ at small scale where its added complexity is not worth the memory savings.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reserves IVF-PQ for large-scale deployments where memory cost genuinely justifies the added accuracy trade-off.

### 10.2 Optimization techniques

Tune clustering and compression settings together and add reranking. FAISS IndexRefineFlat or an index factory string such as IVF4096,PQ32,RFlat rescores candidates with exact distances. OPQ which rotates vectors before PQ can also lift recall at the same code size.

### 10.3 Performance recommendations

Benchmark IVF-PQ against plain IVF and HNSW on real data before committing to it in production.

---

## 11. Real Company Usage

### 11.1 Google

Google's ScaNN covered later in this module also combines partitioning with quantized scoring and a rerank step. It uses its own anisotropic quantization instead of plain PQ.

### 11.2 Research benchmarks

The IVF-PQ design comes from the 2011 paper Product Quantization for Nearest Neighbor Search by Jégou Douze and Schmid which introduced the IVFADC index used in billion scale benchmarks.

### 11.3 Meta

Meta's FAISS ships IndexIVFPQ on CPU and GpuIndexIVFPQ on GPU along with refinements such as OPQ rotation and fast scan variants that use 4 bit codes.

### 11.4 Milvus

Milvus offers an IVF_PQ index type with nlist m and nbits parameters and nprobe at search time.

### 11.5 Amazon

Amazon OpenSearch Service supports product quantization through the Faiss engine of its k-NN plugin as a way to cut memory for IVF and HNSW indexes.

### 11.6 NVIDIA

NVIDIA's cuVS library which grew out of RAFT provides a GPU IVF-PQ index and it is used as a GPU backend by FAISS and Milvus.

### 11.7 Production architecture

A typical production system reserves IVF-PQ for its largest-scale deployments where memory cost at scale outweighs the modest accuracy trade-off.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an IVF-PQ index and compare its memory usage and recall against plain IVF on the same dataset.

### 12.2 Step-by-step implementation

1. Generate a dataset of one hundred thousand random vectors.
2. Build both a plain IVF index and an IVF-PQ index over this dataset.
3. Measure and compare memory usage between the two indexes.
4. Measure recall for both against brute force search on the same queries.

### 12.3 Production-ready approach

A production-ready approach continuously monitors recall in production retraining the code book if data distribution shifts significantly over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training the code book on unrepresentative data leading to poor compression quality on real queries.

### 13.2 Debugging techniques

If recall looks low check whether the code book was trained on data representative of the actual vectors being searched.

### 13.3 Monitoring

Monitor memory usage and recall together since IVF-PQ settings affect both at the same time.

### 13.4 Logging

Log clustering and compression parameters together since both affect final search quality jointly.

### 13.5 Security

Ensure IVF-PQ search results still respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

IVF-PQ can dramatically cut infrastructure cost at massive scale since memory is often the largest expense in a vector search system.

---

## 14. Summary

### 14.1 Key takeaways

- IVF-PQ combines IVF clustering with product quantization compression for extreme memory efficiency.
- It scales exceptionally well to billions of vectors.
- It trades some additional accuracy for very significant memory savings.

### 14.2 Important points to remember

- Reserve IVF-PQ for large-scale deployments where memory cost genuinely justifies its complexity.
- Tune clustering and compression parameters together for the best overall results.
- The next lesson covers Product Quantization the specific compression technique IVF-PQ relies on.

### 14.3 Quick revision

IVF-PQ combines IVF clustering with product quantization compression enabling search over billions of vectors with dramatically reduced memory usage. The next lesson covers Product Quantization in more depth the specific compression technique that makes this memory efficiency possible.

