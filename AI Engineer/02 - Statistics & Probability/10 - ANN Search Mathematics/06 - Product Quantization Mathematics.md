# Product Quantization Mathematics

*AI Engineer › Statistics & Probability › ANN Search Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/product-quantization-mathematics

Product quantization (PQ) splits each vector into several smaller subvectors and quantizes each subvector independently with its own small codebook. The resulting codes are stored together. This simple decomposition creates an effective codebook of astronomically large size while keeping both memory and computation tiny. That is why PQ and its variants such as IVF-PQ in the Faiss library are the standard way to compress vectors in billion-scale vector search.

![Overview of product quantization](../images/product-quantization-mathematics/1785439734123-345583253.png)

*The core ideas this lesson connects together*

---

## 1. Why Plain Quantization Is Not Enough

Plain vector quantization replaces each whole vector with the id of its nearest centroid from a single k-means codebook. The previous lesson rounded each number separately to one of 256 levels. Vector quantization instead rounds the whole vector at once to one of k representative vectors. To be accurate the codebook must be large enough to represent the true diversity of high-dimensional data but building and searching a codebook of say a billion centroids directly is computationally infeasible because k-means becomes far too slow and memory hungry at that scale. Product quantization sidesteps this problem through decomposition.

> **The scaling problem in one line**
> 
> Doubling the codebook size in plain vector quantization roughly doubles the k-means training cost while product quantization can grow its effective codebook exponentially just by adding a few more subvectors at nearly constant training cost per subvector.

Here is the idea in numbers. One k-means codebook with 2^64 centroids is impossible. Eight codebooks with 256 centroids each are easy to train and together they describe 256^8 = 2^64 combinations. The rest of this lesson shows how to build those small codebooks and how to search with them.

---

## 2. Splitting a Vector into Subvectors

The first step of product quantization divides each full vector into a fixed number of equal-sized non-overlapping chunks called subvectors a 128-dimensional vector split into 8 subvectors for instance produces 8 chunks of 16 dimensions each this splitting is purely mechanical just slicing the vector at fixed positions.

```python
import numpy as np
vector = np.random.normal(0, 1, size=128)
num_subvectors = 8
subvector_dim = 128 // num_subvectors
subvectors = vector.reshape(num_subvectors, subvector_dim)
print(subvectors.shape)   # (8, 16)
```

The subvector boundaries are fixed once and reused consistently for every vector in the collection and for the query at search time this consistency is essential since distances are only meaningful when every vector was split at exactly the same positions.

> **A subtle requirement**
> 
> The original dimensionality must be evenly divisible by the chosen number of subvectors or the last subvector ends up a different size than the rest complicating both codebook training and distance computation.

---

## 3. A Separate Codebook per Subvector

Product quantization builds a completely independent small codebook for each subvector position using k-means restricted to just that slice of the data. With 8 subvector positions and 256 centroids per position this produces 8 separate codebooks each covering only its own 16 dimensional slice of the original space. The code blocks in sections 3 4 and 6 form one script: run them in order.

```python
import numpy as np
from sklearn.cluster import KMeans

rng = np.random.default_rng(0)
all_vectors = rng.normal(0, 1, size=(5000, 128)).astype(np.float32)
num_subvectors = 8
subvector_dim = 128 // num_subvectors

codebooks = []
for i in range(num_subvectors):
    slice_data = all_vectors[:, i*subvector_dim:(i+1)*subvector_dim]
    km = KMeans(n_clusters=256, n_init=1, random_state=0).fit(slice_data)
    codebooks.append(km)
```

```python
print(codebooks[0].cluster_centers_.shape)   # (256, 16)
print(codebooks[7].cluster_centers_.shape)   # (256, 16)
```

Training these codebooks independently also parallelizes trivially each subvector codebook can be trained on a separate CPU core or machine entirely independently of the others since they never interact during training.

---

## 4. Encoding a Vector as a Tuple of Codes

Once all subvector codebooks are built encoding a full vector means quantizing each of its subvectors independently against its own codebook producing a tuple of small integer codes one per subvector an 8-subvector vector with a 256-entry codebook per position needs only 8 bytes total to store the entire compressed representation regardless of how many original dimensions it had.

```python
def pq_encode(vector, codebooks, subvector_dim):
    codes = []
    for i, km in enumerate(codebooks):
        chunk = vector[i*subvector_dim:(i+1)*subvector_dim].reshape(1, -1)
        codes.append(int(km.predict(chunk)[0]))
    return codes

print(pq_encode(all_vectors[0], codebooks, subvector_dim))   # [201, 130, 56, 70, 152, 40, 161, 103]
```

This tuple of small integer codes is the entire stored representation of the vector going forward the original full-precision vector can be discarded after encoding if only approximate search is needed or kept separately if exact re-ranking will be used later.

```python
codes_matrix = np.stack([
    km.predict(all_vectors[:, i*subvector_dim:(i+1)*subvector_dim])
    for i, km in enumerate(codebooks)
], axis=1).astype(np.uint8)
print(codes_matrix.shape, codes_matrix.dtype)   # (5000, 8) uint8
```

---

## 5. The Combinatorial Codebook Size Trick

The real power of product quantization comes from combinatorics with 8 subvector positions and 256 centroids each the number of distinct full-vector codes representable is 256 raised to the power of 8 over 18 quintillion an effective codebook of that size would be utterly impossible to build directly with ordinary k-means yet product quantization achieves it by building only 8 small independent 256-centroid codebooks.

> **The key insight**
> 
> A huge combined codebook is assembled implicitly from small cheap independently trained pieces this is the same divide-and-conquer principle that shows up throughout computer science applied directly to the geometry of vector compression.

This same trick of assembling an enormous effective search space from a small number of independent cheaply combined pieces echoes the multiplication principle covered in the Discrete Mathematics module where independent choices multiply together into a combined total.

---

## 6. Approximate Distance via Asymmetric Distance Computation

To compare a full-precision query with a product-quantized database vector the query is first split into the same subvector chunks. Then the squared distance from each query subvector to every centroid in the matching codebook is computed once. This gives one small lookup table per subvector position. The approximate squared distance to any stored vector is just the sum of the looked-up values for its codes. This is called asymmetric distance computation (ADC) because the query stays exact while the database side is compressed. Each comparison needs only a few table lookups and additions instead of a full 128 dimensional calculation.

```python
query = all_vectors[42] + rng.normal(0, 0.05, size=128).astype(np.float32)

distance_tables = []
for i, km in enumerate(codebooks):
    q_chunk = query[i*subvector_dim:(i+1)*subvector_dim]
    distance_tables.append(((km.cluster_centers_ - q_chunk) ** 2).sum(axis=1))
distance_tables = np.array(distance_tables)

def pq_distance(codes):
    return sum(distance_tables[i][code] for i, code in enumerate(codes))

approx = distance_tables[np.arange(num_subvectors), codes_matrix].sum(axis=1)
exact = ((all_vectors - query) ** 2).sum(axis=1)
print(int(np.argmin(approx)))   # 42 the right vector is ranked first
print(round(float(pq_distance(codes_matrix[42])), 2), round(float(exact[42]), 2))   # 68.34 0.31
```

The estimated distance (68.34) is far larger than the true one (0.31) because ADC measures the distance from the query to the compressed version of the vector not to the vector itself. Random Gaussian data is the hardest possible case for 256 centroids per slice. Even so the ranking is what matters and vector 42 still comes out on top. This is why real systems often re-rank the top PQ candidates with the original vectors.

| Step | Cost |
|---|---|
| Build distance table per subvector | Centroids times subvector dimension |
| Look up distance for one stored code | Constant time |
| Total for n stored vectors | n times number of subvectors simple additions |

This decomposition works because squared Euclidean distance is exactly the sum of the squared distances on each slice. The same is true of the dot product. So the only approximation in ADC comes from replacing each subvector with its centroid not from splitting the vector. For cosine similarity normalize the vectors first and then use either of these.

---

## 7. Choosing the Number of Subvectors

With 256 centroids per subvector each extra subvector adds one byte per vector and makes each slice smaller and easier to represent. So more subvectors give a more accurate approximation at the cost of more memory and bigger lookup tables. The extreme case of one dimension per subvector is simply 8 bit scalar quantization of every coordinate. In practice the number of subvectors is chosen to divide the dimensionality evenly and to fit a memory budget with 8 16 32 or 64 being common choices.

| Subvectors | Dimension per subvector | Total code size (256 centroids each) |
|---|---|---|
| 8 | 16 | 8 bytes |
| 16 | 8 | 16 bytes |
| 32 | 4 | 32 bytes |

The number of centroids per subvector is a second related tuning knob typically fixed at 256 so that each subvector code fits exactly in a single byte though some systems use larger per-subvector codebooks when extra accuracy is worth the additional storage.

| Subvectors | Training work per k-means pass | Effective codebook size (256 centroids each) |
|---|---|---|
| 4 | About n × 256 × D | 256 to the 4th about 4.3 billion |
| 8 | About n × 256 × D | 256 to the 8th about 1.8 × 10^19 |
| 16 | About n × 256 × D | 256 to the 16th about 3.4 × 10^38 |

The training work stays about the same because each of the m codebooks works on only D / m dimensions. m codebooks of D / m dimensions add up to the same n × 256 × D multiply-adds per pass. That is the real reason PQ can grow its effective codebook exponentially without paying for it in training.

---

## 8. Product Quantization vs Plain Vector Quantization

Plain vector quantization uses one codebook over the entire vector limited to however many centroids can feasibly be trained and stored. Product quantization instead gets a vastly larger effective codebook by combining many small per-subvector codebooks. The cost is a slightly less globally optimal approximation because each subvector is quantized independently of the others.

In practice most systems that reach billion-vector scale use product quantization rather than plain vector quantization specifically because of this combinatorial codebook advantage plain vector quantization remains more common only at smaller scales where its simpler single-codebook design is easier to reason about.

---

## 9. Storage Layout and Cache Efficiency

Because each product-quantized vector shrinks to just a handful of bytes entire large collections often fit comfortably in fast CPU cache or RAM avoiding slow disk or network access entirely during search this cache-friendliness is itself a major sometimes underappreciated part of why product quantization delivers such large real-world speedups not just the reduced storage footprint on its own.

A collection stored as compact byte codes can also be transferred across a network far more cheaply than full floating-point vectors an important consideration for distributed vector search systems that shard data across many machines.

---

## 10. Precomputing Distance Tables Efficiently

The lookup table approach from asymmetric distance computation means the expensive part of a query computing distances from the query to every centroid happens only once per query regardless of how many stored vectors are ultimately compared against after that each stored vector comparison costs only a handful of table lookups and additions.

The saving is easy to count. For one million 128 dimensional vectors an exact scan needs 128 million multiply-adds per query. With 8 subvectors and ADC it needs 8 × 256 × 16 = 32768 operations to build the tables and then 8 million lookups and additions for the scan. That is a 16 times reduction before counting the cache benefit.

---

## 11. Combining with Inverted File Indexes

In practice product quantization is frequently combined with an inverted file index a coarse quantization step that first assigns each vector to one of a moderate number of coarse clusters at query time only the vectors within the closest coarse clusters need to be scanned using product-quantized distances combining coarse pruning with fine-grained compressed comparison for both speed and memory efficiency.

```python
import numpy as np
import faiss

rng = np.random.default_rng(0)
centers = rng.normal(0, 4, size=(50, 64))
data = (centers[rng.integers(0, 50, size=20000)] + rng.normal(0, 1, size=(20000, 64))).astype("float32")
query = data[:5] + rng.normal(0, 0.1, size=(5, 64)).astype("float32")

nlist, m, nbits = 64, 8, 8
coarse = faiss.IndexFlatL2(64)
index = faiss.IndexIVFPQ(coarse, 64, nlist, m, nbits)
index.train(data)
index.add(data)
index.nprobe = 8
distances, ids = index.search(query, 3)
print(ids[:, 0])          # [0 1 2 3 4] each query finds its source vector
print(index.code_size)    # 8 bytes per stored vector
```

Here nlist is the number of coarse clusters m is the number of subvectors and nbits = 8 means 256 centroids per subvector. nprobe = 8 tells Faiss to scan the 8 closest coarse clusters out of 64 so only about an eighth of the collection is compared using PQ distances. Faiss also encodes the residual (the vector minus its coarse centroid) rather than the raw vector which makes the PQ codes more accurate.

This two-level combination coarse clustering for pruning plus product quantization for compact fast comparison within each cluster is the design used by many of the most widely cited billion-scale vector search benchmarks and libraries.

---

## 12. Training Considerations

Product quantization codebooks are typically trained once on a large representative sample drawn from the full collection and then reused to encode every vector including new ones added later retraining the codebooks periodically as the underlying data distribution shifts helps keep reconstruction accuracy from degrading over time.

The training sample needs enough points per centroid. A common guide is about 30 to 256 training vectors per centroid and Faiss prints a warning when it gets fewer than 39 per centroid. For 256 centroids per subvector that means roughly 10000 to 65000 training vectors. More rarely helps much and only slows training.

---

## 13. Optimized Product Quantization

A refinement called optimized product quantization first applies a learned rotation to the vectors before splitting them into subvectors chosen specifically to balance the variance more evenly across subvector positions since plain product quantization can perform poorly when the natural coordinate ordering happens to group highly correlated dimensions into the same subvector.

This learned rotation is closely related to principal component analysis from the PCA intuition lesson and to the eigenvectors lesson of the Linear Algebra module. Both look for directions that better separate and balance variance before further processing.

Applying this rotation before splitting into subvectors typically improves reconstruction accuracy noticeably compared to plain product quantization at the modest one-time cost of learning and storing the rotation matrix.

---

## 14. A Worked Example

Encode a small 8-dimensional vector using 2 subvectors of 4 dimensions each with 4 centroids per subvector and compare the reconstructed vector to the original.

```python
import numpy as np
from sklearn.cluster import KMeans
np.random.seed(0)
data = np.random.normal(0, 1, size=(500, 8))

codebooks, codes_per_sub = [], []
for i in range(2):
    chunk = data[:, i*4:(i+1)*4]
    km = KMeans(n_clusters=4, random_state=0).fit(chunk)
    codebooks.append(km)
    codes_per_sub.append(km.predict(chunk))

vector_0_code = [codes_per_sub[0][0], codes_per_sub[1][0]]
reconstructed = np.concatenate([codebooks[0].cluster_centers_[vector_0_code[0]],
                                  codebooks[1].cluster_centers_[vector_0_code[1]]])
print(round(float(np.linalg.norm(data[0] - reconstructed)), 3))   # 2.652
print(round(float(np.linalg.norm(data[0])), 3))                   # 3.824
```

> **Interpreting this result**
> 
> The error of 2.652 is large compared with the vector length of 3.824. With only 4 centroids per subvector there are just 4 × 4 = 16 possible codes for 500 random points so this toy codebook is very coarse. The next block shows how the error falls as the number of centroids grows.

```python
def mean_error(k):
    parts = []
    for i in range(2):
        chunk = data[:, i*4:(i+1)*4]
        km = KMeans(n_clusters=k, random_state=0).fit(chunk)
        parts.append(km.cluster_centers_[km.predict(chunk)])
    reconstructed = np.concatenate(parts, axis=1)
    return np.linalg.norm(data - reconstructed, axis=1).mean()

for k in [4, 16, 64]:
    print(k, round(float(mean_error(k)), 3))
# 4 2.111
# 16 1.479
# 64 0.945
print(round(float(np.linalg.norm(data, axis=1).mean()), 3))   # 2.704 average vector length
```

---

## 15. Common Mistakes

- Choosing a number of subvectors that does not evenly divide the original dimensionality requiring awkward padding or truncation.
- Training subvector codebooks on too small a sample leaving some codebooks poorly fit to the true data distribution in that slice.
- Ignoring strong correlations between dimensions that end up split across different subvectors hurting reconstruction accuracy a problem optimized product quantization directly addresses.
- Assuming product quantization gives exact search results like plain quantization it always introduces some approximation error in exchange for its large compression gains.

A fifth common mistake is choosing too few centroids per subvector for the true diversity of that slice of data causing many unrelated vectors to collapse onto the same subvector code and blurring together in the compressed representation.

A sixth common mistake is applying product quantization directly to raw unnormalized embeddings when the downstream search actually relies on cosine similarity normalizing vectors first is often necessary for the reconstructed distances to correspond meaningfully to the intended similarity measure.

---

## 16. Practice: Compare Compression Ratios

Compute the storage size of 1 million 768-dimensional float32 vectors both uncompressed and product-quantized with 8 16 and 32 subvectors at 256 centroids each and compare the resulting compression ratios.

```python
original_bytes = 768 * 4
for num_sub in [8, 16, 32]:
    pq_bytes = num_sub
    ratio = original_bytes / pq_bytes
    total_mb = 1_000_000 * pq_bytes / 1e6
    print(num_sub, ratio, total_mb)
print(1_000_000 * original_bytes / 1e9)
# 8 384.0 8.0
# 16 192.0 16.0
# 32 96.0 32.0
# 3.072
```

One million 768 dimensional float32 vectors take about 3.07 GB. With 16 subvectors the same collection takes 16 MB plus a codebook of 16 × 256 × 48 floats which is under 1 MB. That is the difference between needing a large server and fitting the whole index in a laptop's RAM.

Extending this comparison to also measure actual search recall not just compression ratio at each subvector count gives a fuller picture since a higher compression ratio sometimes comes with a small but measurable accuracy cost.

Comparing product quantization against plain vector quantization at a roughly matched total code size is a valuable final exercise showing directly why the combinatorial subvector approach tends to win at scale.

---

## Key Takeaway

Product quantization splits each vector into subvectors quantizes each slice independently with its own small codebook and stores the codes together. A handful of small cheaply trained codebooks then act like one astronomically large codebook. Combined with an inverted file index it is one of the most widely used compression schemes in large-scale vector search.

This lesson closes the ANN Search Mathematics module. It ties together random projections hashing probability distributions and quantization into one of the most widely deployed compression techniques in vector search. The next module on evaluation metrics starts with precision which you will use to measure how good these approximate searches really are.

The storage layout and cache benefits are often just as important as the raw compression ratio. Keeping an entire billion-vector collection in fast memory avoids slow disk or network access on every single query.

