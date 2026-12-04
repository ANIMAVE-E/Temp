# Product Quantization

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/product-quantization

The previous lesson covered IVF-PQ combining cluster partitioning with vector compression. This lesson looks closer at Product Quantization itself the specific compression technique that makes IVF-PQ so memory efficient.

![A full vector split into subvectors each compressed via a codebook giving a much smaller stored representation](../images/product-quantization/1785844899239-294604118.png)

*This is exactly what product quantization does: it compresses vectors by encoding pieces of them separately.*

---

## 1. Introduction

### 1.1 What is it?

Product quantization compresses a vector by splitting it into smaller sub-vectors then representing each sub-vector with a small code from a learned code book.

Quantization means replacing a precise value with the nearest of a small set of allowed values. Plain vector quantization would need one huge set of allowed vectors. Product quantization splits the vector into pieces and quantizes each piece on its own. With 8 pieces and 256 choices per piece the number of possible combined vectors is 256 to the power 8 which is about 1.8 x 10^19 yet only 8 x 256 small centroids are stored. That product of choices gives the method its name.

### 1.2 Why does it exist?

Product quantization exists because storing a small code for each sub-vector takes far less space than storing the full-precision values directly.

### 1.3 Why should you learn it?

Understanding product quantization explains exactly how IVF-PQ covered in the previous lesson achieves such dramatic memory savings.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Describing a person using a few short codes like height range hair color and general build is far more compact than a full detailed photograph while still being useful for a rough comparison. Product quantization compresses vectors in this same compact code-based way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to store billions of embeddings but full-precision storage would be far too expensive. Product quantization solves this by representing each vector with a handful of small codes instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a technique like product quantization achieving the memory savings needed for truly massive-scale vector search would not be practical.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Product quantization | A compression technique that splits vectors into sub-vectors and encodes each with a small code |
| Sub-vector | A smaller segment of the original full vector. With dimension d and m pieces each has d / m numbers |
| Code book | The k-means centroids learned for one sub-vector position. 8 bits gives 256 centroids |
| Code | The id of the nearest centroid for one sub-vector stored in 8 bits for 256 centroids |
| ADC | Asymmetric distance computation. The query stays exact and only the stored vectors are compressed |

### 3.2 Fundamental principles

A full vector gets split into sub-vectors such as Sub-Vector 1 Sub-Vector 2 Sub-Vector 3 and Sub-Vector 4 each handled separately during compression.

![A full vector being split into Sub-Vector 1 Sub-Vector 2 Sub-Vector 3 and Sub-Vector 4](../images/product-quantization/1785790419201-752760027.png)

*This splitting step is the foundation of product quantization letting each smaller piece be compressed independently.*

### 3.3 Important components

- The sub-vector split dividing a full vector into smaller independent segments.
- A code book learned in advance containing representative values for each segment.
- The final compressed representation made up of small codes instead of full-precision numbers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split each full vector into m sub-vectors of equal length.
> - For each of the m positions run k-means on training data to learn a code book of 2 to the power bits centroids.
> - For each sub-vector find the nearest centroid in its code book and store just that centroid id.
> - To search split the query the same way and build a lookup table of distances from each query piece to every centroid in its code book.
> - The approximate distance to any stored vector is the sum of m table lookups one per code. No vector needs to be decompressed.

### 4.2 Internal processing

Each sub-vector finds its nearest code in the code book and this small code gets assigned as its compressed representation.

![A sub-vector finding its nearest code in the code book and a small code being assigned](../images/product-quantization/1785790420965-881618710.png)

*This lookup step is what turns each full-precision sub-vector into a tiny storage-efficient code.*

### 4.3 Data flow

Stored codes can be looked up in the code book to rebuild an approximate version of the original vector. This decoding is useful for checking quality and for some reranking setups. Search itself usually skips it and works straight from the lookup tables built in step 4.

![Stored codes being looked up in the code book and an approximate vector being reconstructed](../images/product-quantization/1785790422376-725691151.png)

*This reconstruction step is exactly how product quantization allows approximate similarity comparisons using only compact stored codes.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A full precision vector requires large storage. A 128 dimension float32 vector takes 512 bytes. With m set to 8 and 8 bits per code the same vector takes 8 bytes which is 64 times smaller. The code books add a fixed 8 x 256 x 16 x 4 bytes which is about 128 KB no matter how many vectors are stored.

![A full-precision vector requiring large storage per vector and a product quantized vector requiring tiny storage per vector](../images/product-quantization/1785790423788-849193395.png)

*This storage difference is exactly why product quantization is the compression technique used inside IVF-PQ covered in the previous lesson.*

### 5.2 Component interaction

- Product quantization is the compression component inside IVF-PQ covered in the previous lesson.
- It relies on a clustering process similar to the one used for IVF centroids to build its code book.
- LSH covered in the next lesson offers a different compression and search approach based on hashing instead.

### 5.3 Scalability considerations

Product quantization scales well because each vector costs only m bytes and the code books are a small fixed cost. Total memory still grows in a straight line with the number of vectors but at 8 or 16 bytes per vector a billion vectors fit in 8 to 16 GB. Search cost per stored vector is m table lookups and additions which is far cheaper than a full d dimension distance.

### 5.4 Where it fits in production

Product quantization fits into any large-scale vector search system most commonly as part of IVF-PQ where memory efficiency is critical.

---

## 6. Examples

### 6.1 Beginner example

Build product quantization from scratch with scikit-learn on 8 dimension vectors so every step is visible. Each vector is split into 4 pieces of 2 numbers and each piece gets a code book of 16 centroids.

```python
import numpy as np
from sklearn.cluster import KMeans

rng = np.random.default_rng(0)
vectors = rng.random((2000, 8)).astype("float32")
m, ks = 4, 16
sub_dim = vectors.shape[1] // m

codebooks, codes = [], []
for j in range(m):
    piece = vectors[:, j * sub_dim:(j + 1) * sub_dim]
    km = KMeans(n_clusters=ks, n_init=4, random_state=0).fit(piece)
    codebooks.append(km.cluster_centers_)
    codes.append(km.predict(piece))
codes = np.stack(codes, axis=1).astype("uint8")

print("first vector:", vectors[0].round(2))
print("its codes   :", codes[0])

query = rng.random(8).astype("float32")
tables = [((codebooks[j] - query[j * sub_dim:(j + 1) * sub_dim]) ** 2).sum(axis=1) for j in range(m)]
approx = sum(tables[j][codes[:, j]] for j in range(m))
exact = ((vectors - query) ** 2).sum(axis=1)

print("lookup table shape:", (m, ks))
print("approx nearest:", np.argsort(approx)[:5])
print("exact nearest :", np.argsort(exact)[:5])

```

The first vector becomes the four codes 14 10 14 11. The approximate and exact top 5 share ids 1786 and 1717 but not the rest. With only 16 centroids per piece the distances are rough so the ranking moves. Real systems use 256 centroids and more pieces which brings the two lists much closer.

### 6.2 Intermediate example

Sweep m with FAISS and measure compression ratio against relative reconstruction error.

```python
import faiss
import numpy as np

rng = np.random.default_rng(1)
dimension = 128
vectors = rng.normal(size=(20000, dimension)).astype("float32")

for m in [4, 8, 16, 32, 64]:
    pq = faiss.ProductQuantizer(dimension, m, 8)
    pq.train(vectors)
    codes = pq.compute_codes(vectors)
    rebuilt = pq.decode(codes)
    error = ((vectors - rebuilt) ** 2).sum() / (vectors ** 2).sum()
    ratio = vectors.nbytes / codes.nbytes
    print(f"m={m:<3} bytes per vector={codes.shape[1]:<3} compression={ratio:5.0f}x  relative error={error:.3f}")

```

At m 4 the vectors shrink 128 times but lose about 73 percent of their energy as error. At m 32 they shrink 16 times with about 9 percent error and at m 64 the error falls below 1 percent at 8 times compression. Pick m from the recall you need not from the smallest size you can reach.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> FAISS and Milvus use product quantization inside IVF_PQ and HNSW plus PQ indexes and DiskANN keeps PQ codes of every vector in RAM while full vectors sit on SSD. In each case PQ codes give a fast first ranking and full vectors are read only for a short rerank.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying product quantization with FAISS. It measures the compression and the error and then searches a PQ index.

```python
import faiss
import numpy as np

rng = np.random.default_rng(0)
dimension = 128
m = 8
bits = 8

vectors = rng.random((10000, dimension), dtype=np.float32)

pq = faiss.ProductQuantizer(dimension, m, bits)
pq.train(vectors)

codes = pq.compute_codes(vectors)
reconstructed = pq.decode(codes)

print("Original size:", vectors.nbytes)
print("Compressed size:", codes.nbytes)
print("Codes shape and type:", codes.shape, codes.dtype)
error = ((vectors - reconstructed) ** 2).sum() / (vectors ** 2).sum()
print("Relative reconstruction error:", round(float(error), 3))

index = faiss.IndexPQ(dimension, m, bits)
index.train(vectors)
index.add(vectors)
distances, ids = index.search(vectors[:1], 3)
print("Nearest to vector 0:", ids[0])

```

### 7.2 Code explanation

- m set to 8 splits each 128 dimension vector into 8 sub-vectors of 16 numbers and bits set to 8 gives 256 centroids per sub-vector.
- train learns the 8 code books with k-means. compute_codes returns a uint8 array of shape (10000, 8) so the data shrinks from 5,120,000 bytes to 80,000 bytes.
- decode rebuilds approximate vectors. The relative error of 0.124 means the rebuilt vectors are off by about 12 percent of their squared length.
- IndexPQ stores only the codes and searches with lookup tables. Vector 0 is still returned first.

### 7.3 Best coding practices

- Train the code book on data representative of the real distribution for accurate compression.
- Balance m and bits carefully since more sub-vectors and higher bit counts improve accuracy but reduce memory savings.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS providing a dedicated well-optimized product quantization implementation.
- Milvus using product quantization internally as part of its IVF-PQ index option.

### 8.2 Frameworks

Most large-scale vector database frameworks use product quantization internally when extreme memory efficiency is required.

### 8.3 Tools

Benchmarking tools help measure the exact compression ratio and accuracy trade-off achieved by different product quantization settings.

### 8.4 When to use each

Use product quantization whenever storing full-precision vectors at scale becomes too expensive in memory or storage.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides dramatic storage and memory savings compared to full-precision vectors.
- Scales well to extremely large datasets.

### 9.2 Drawbacks

- Introduces approximation error so distances and rankings are only estimates.
- Requires a training step to learn good code books before use.
- m must divide the dimension and the code books must be retrained if the data distribution changes a lot.

### 9.3 Trade-offs

More sub-vectors and larger code books improve accuracy but reduce memory savings. Fewer sub-vectors and smaller code books save more memory but reduce accuracy. Going from 8 to 4 bits per code halves memory and allows very fast SIMD lookups which is what FAISS fast scan indexes do but the error grows.

### 9.4 Common mistakes

- Training the code book on too small or unrepresentative a sample of data.
- Choosing compression settings without testing their actual impact on retrieval accuracy.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tests multiple product quantization settings against real evaluation data before finalizing a configuration.

### 10.2 Optimization techniques

Combine product quantization with clustering as in IVF-PQ covered in the previous lesson for the best overall memory and speed balance.

### 10.3 Performance recommendations

Retrain the code book periodically if the underlying data distribution shifts significantly over time.

---

## 11. Real Company Usage

### 11.1 Google

Google's ScaNN replaces the usual PQ loss with anisotropic vector quantization which is covered two lessons from now. It still splits vectors into small blocks and scores them with lookup tables just like PQ.

### 11.2 The original research

Product quantization for nearest neighbour search was introduced by Hervé Jégou Matthijs Douze and Cordelia Schmid in a 2011 IEEE TPAMI paper. Douze and Jégou later worked on FAISS at Meta.

### 11.3 Meta

Meta's FAISS provides ProductQuantizer IndexPQ IndexIVFPQ and fast scan versions with 4 bit codes along with OPQ which learns a rotation to make PQ more accurate.

### 11.4 Milvus and Qdrant

Milvus offers IVF_PQ as an index type and Qdrant offers product quantization as an optional compression setting for its collections.

### 11.5 Amazon

Amazon OpenSearch Service supports product quantization through the Faiss engine of its k-NN plugin to shrink memory for large vector indexes.

### 11.6 Microsoft

Microsoft's DiskANN keeps PQ compressed copies of every vector in RAM to guide its graph search on SSD. The last lesson of this module covers it.

### 11.7 Production architecture

A typical production system uses product quantization as the compression layer within a larger IVF-PQ or similar index balancing memory savings against accuracy.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply product quantization to a set of vectors and measure both storage savings and reconstruction accuracy.

### 12.2 Step-by-step implementation

1. Generate a dataset of ten thousand random vectors.
2. Train a product quantizer on this dataset with a chosen number of sub-vectors.
3. Compress the vectors into codes and measure the resulting storage size.
4. Reconstruct approximate vectors from the codes and measure the reconstruction error.

### 12.3 Production-ready approach

A production-ready approach combines product quantization with IVF clustering covered in an earlier lesson forming a complete IVF-PQ index for large-scale deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using a code book trained on data that no longer matches the current distribution of stored vectors.

### 13.2 Debugging techniques

If reconstruction accuracy looks poor check whether the code book was trained on a large enough representative sample of data.

### 13.3 Monitoring

Monitor reconstruction error over time since data distribution shifts can gradually degrade product quantization accuracy.

### 13.4 Logging

Log the compression settings used including the number of sub-vectors and bits per code for easier debugging later.

### 13.5 Security

Ensure compressed vectors maintain the same access control as their full-precision originals.

### 13.6 Cost optimization

Product quantization directly reduces storage and memory cost making it one of the most impactful optimizations at massive scale.

---

## 14. Summary

### 14.1 Key takeaways

- Product quantization compresses vectors by splitting them into sub-vectors and encoding each with a small code.
- It relies on a learned code book to compress and approximately reconstruct vectors.
- It is the specific compression technique that powers IVF-PQ covered in the previous lesson.

### 14.2 Important points to remember

- Balance the number of sub-vectors and code book size against accuracy requirements.
- Train the code book on data representative of the real distribution.
- The next lesson covers LSH hashing similar vectors into the same buckets.

### 14.3 Quick revision

Product quantization compresses vectors by splitting them into sub-vectors and encoding each with a small learned code achieving dramatic storage savings with a manageable accuracy trade-off. The next lesson covers LSH exploring a different approach that hashes similar vectors into the same buckets.

