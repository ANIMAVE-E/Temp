# Compression

*AI Engineer › RAG & Vector Search › Vector Databases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/compression

The previous lesson covered replication copying data across machines for reliability. This lesson covers compression reducing the storage size of embeddings so a vector database can hold more data more efficiently.

![Full precision vectors compressed to take less space with search quality mostly preserved](../images/compression/1785844837016-532659921.png)

*This is exactly what compression does: it shrinks vector storage while keeping search results largely intact.*

---

## 1. Introduction

### 1.1 What is it?

Compression stores each embedding in fewer bytes. A normal embedding keeps every dimension as a 32 bit float which is 4 bytes. Compression replaces those floats with smaller numbers such as 16 bit floats 8 bit integers single bits or short codes so the same collection needs a fraction of the memory.

### 1.2 Why does it exist?

Vector search is fastest when the index sits in RAM and RAM is the most expensive part of a vector database. Ten million 768 dimension float32 embeddings need about 30.7 GB for the raw vectors alone. Stored as 8 bit integers they need about 7.7 GB and as binary codes under 1 GB. With replicas from the previous lesson these savings are multiplied.

### 1.3 Why should you learn it?

Every major vector database now offers quantization settings and embedding APIs offer smaller output formats. You need to know what each option saves and how much search quality it costs so you can cut the hosting bill without quietly hurting your RAG answers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shop owner in Surat keeps a register with the full details of every sale. For a quick daily check she keeps a short notebook with just the item code and the rounded amount. The notebook is tiny and answers most questions and when she needs exact figures she opens the full register. Vector compression works the same way. Small codes answer the search quickly and the full vectors can be checked for the final ranking.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech company in Hyderabad embeds 40 million question and answer chunks with a 1024 dimension model. The float32 index needs about 164 GB of RAM per replica and the cloud bill keeps rising. Switching to 8 bit scalar quantization brings the vectors to about 41 GB per replica and recall on their test set drops by only a point or two.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without compression memory cost grows by 4 bytes for every dimension of every vector of every replica. Compression is often the cheapest way to keep a growing collection on the same hardware and it also speeds up search because less data moves through memory.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Compression | Storing an embedding in fewer bytes than its original float32 form |
| Quantization | Mapping each value to a smaller set of levels such as 256 levels for 8 bit integers |
| Scalar quantization | Quantizing every dimension on its own usually float32 to int8 for 4 times smaller vectors |
| Binary quantization | Keeping only the sign of each dimension as one bit for 32 times smaller vectors |
| Product quantization | Splitting a vector into sub vectors and replacing each with the id of its nearest learned centroid |
| Compression ratio | Original size divided by compressed size such as 4x or 32x |
| Rescoring | Searching with compressed vectors to get candidates and then reranking them with the full vectors |
| Recall@k | The share of the true top k results that the compressed search also returns |

### 3.2 Fundamental principles

A full-precision vector gets compressed into a compact vector that is much smaller while still preserving most of its useful information. This works because search only needs the order of similarity scores to stay roughly the same. Small rounding errors rarely swap the top results but very aggressive compression does. Rescoring with the original vectors repairs most of those swaps.

![A full-precision vector being large and getting compressed into a much smaller compact vector](../images/compression/1785789571345-46403146.png)

*This size reduction is exactly what compression accomplishes for embedding vectors.*

### 3.3 Important components

- The original float32 embeddings from your embedding model.
- A quantizer that learns value ranges or centroids from a sample of the vectors.
- The compact codes kept in RAM for the fast first search.
- Optionally the original vectors kept on disk for rescoring the top candidates.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Embed your content as usual and store the float32 vectors.
> - Train the quantizer on a sample. Scalar quantization learns the minimum and maximum per dimension and product quantization learns centroids.
> - Encode every vector into its compact code and keep these codes in memory.
> - At query time search the compact codes and fetch more candidates than you need such as 4 times k.
> - Optionally rescore those candidates with the full vectors and return the top k.

### 4.2 Internal processing

Scalar quantization to int8 divides each dimension's range into 255 steps and stores the step number in one byte. Binary quantization keeps 1 if a value is positive and 0 otherwise then compares codes by counting differing bits which CPUs do very fast. Product quantization cuts a 768 dimension vector into for example 96 pieces of 8 dimensions and stores for each piece the id of the closest of 256 learned centroids so the whole vector becomes 96 bytes.

![Millions of full-precision vectors requiring massive storage and memory and compressed vectors resulting in dramatically reduced storage and memory](../images/compression/1785789573136-593005232.png)

*This dramatic reduction is exactly the practical benefit that makes compression so valuable at large scale.*

### 4.3 Data flow

Full-precision embeddings flow into the quantizer which turns them into codes. The codes go into the in memory index and the originals go to cheaper disk or object storage. A query is compared against codes first and only a short candidate list touches the originals.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Light compression such as float16 or int8 saves 2 to 4 times the memory with very little accuracy loss. Heavy compression such as binary or small product quantization codes saves 16 to 32 times or more but loses noticeable recall unless you rescore. The right point depends on your embedding model and data so it must be measured.

![Light compression giving small storage savings with minimal accuracy loss and heavy compression giving large storage savings with some accuracy loss](../images/compression/1785789574690-472955691.png)

*This trade-off between storage savings and accuracy is exactly what needs careful balancing when choosing a compression approach.*

### 5.2 Component interaction

- Model quantization in deep learning shrinks a model's weights. Here the same idea shrinks the stored vectors and the model itself is unchanged.
- Replication from the previous lesson multiplies storage so compression savings apply to every replica.
- Persistence covered in the next lesson stores both the codes and usually the original vectors on disk.
- Product quantization and IVF-PQ get full lessons later in the ANN search module. This lesson gives the big picture.

### 5.3 Scalability considerations

Savings scale directly with collection size. Going from float32 to int8 always saves 3 bytes per dimension per vector so the bigger the collection the more it saves. Compression also raises throughput because more vectors fit in CPU cache. The cost is extra CPU at ingestion to encode vectors and a training step that should be repeated if your data changes a lot.

### 5.4 Where it fits in production

Most teams turn on int8 scalar quantization first because it is safe for nearly every model. Binary quantization is used with models that are trained or known to work well with it and almost always with rescoring. Product quantization is common in very large FAISS or Milvus deployments where even int8 does not fit in RAM.

---

## 6. Examples

### 6.1 Beginner example

A quick calculator for the raw memory of 10 million 768 dimension vectors in different formats.

```python
n_vectors, dim = 10_000_000, 768

formats = {
    "float32": 4 * dim,
    "float16": 2 * dim,
    "int8 scalar": 1 * dim,
    "PQ 96 bytes": 96,
    "binary": dim // 8,
}

for name, bytes_per_vector in formats.items():
    total_gb = n_vectors * bytes_per_vector / 1e9
    ratio = formats["float32"] / bytes_per_vector
    print(f"{name:<12} {bytes_per_vector:>5} bytes  {total_gb:>6.2f} GB  {ratio:>4.0f}x smaller")

```

Output:

```text
float32       3072 bytes   30.72 GB     1x smaller
float16       1536 bytes   15.36 GB     2x smaller
int8 scalar    768 bytes    7.68 GB     4x smaller
PQ 96 bytes     96 bytes    0.96 GB    32x smaller
binary          96 bytes    0.96 GB    32x smaller
```

These numbers cover only the raw vectors. Graph indexes such as HNSW add their own links on top which compression does not shrink.

### 6.2 Intermediate example

Measuring the accuracy cost with FAISS. The flat index gives the exact answer and the scalar quantizer and product quantizer indexes are compared against it on the same 20000 vectors.

```python
import faiss
import numpy as np

rng = np.random.default_rng(0)
n, dim, k = 20_000, 256, 10
centers = rng.normal(size=(200, dim))
data = centers[rng.integers(0, 200, n)] + 0.5 * rng.normal(size=(n, dim))
data = (data / np.linalg.norm(data, axis=1, keepdims=True)).astype("float32")
queries = data[:100] + 0.05 * rng.normal(size=(100, dim)).astype("float32")
queries /= np.linalg.norm(queries, axis=1, keepdims=True)

flat = faiss.IndexFlatIP(dim)
flat.add(data)
_, truth = flat.search(queries, k)

sq8 = faiss.IndexScalarQuantizer(dim, faiss.ScalarQuantizer.QT_8bit, faiss.METRIC_INNER_PRODUCT)
pq = faiss.IndexPQ(dim, 32, 8, faiss.METRIC_INNER_PRODUCT)

for name, index in [("float32 flat", flat), ("scalar 8 bit", sq8), ("PQ 32 x 8 bit", pq)]:
    if not index.is_trained:
        index.train(data)
    if index.ntotal == 0:
        index.add(data)
    _, found = index.search(queries, k)
    rec = np.mean([len(set(f) & set(t)) / k for f, t in zip(found, truth)])
    print(f"{name:<14} {index.sa_code_size():>5} bytes/vector  recall@10 {rec:.2f}")

```

Output:

```text
float32 flat    1024 bytes/vector  recall@10 1.00
scalar 8 bit     256 bytes/vector  recall@10 0.98
PQ 32 x 8 bit     32 bytes/vector  recall@10 0.31
```

Scalar 8 bit quantization keeps almost all results at a quarter of the size. Product quantization with only 32 bytes per vector is 32 times smaller but on its own it misses most true neighbours here. That is why PQ is normally used with more bytes per vector or together with rescoring.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI text-embedding-3 models accept a dimensions parameter that returns shorter embeddings such as 256 instead of 1536 values and Cohere embed models can return int8 or binary embeddings directly. Qdrant Weaviate and Milvus can then quantize stored vectors further. Teams typically combine a smaller embedding with int8 or binary quantization plus rescoring and confirm the effect on their own evaluation set.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that compresses 20000 vectors four ways with NumPy and measures memory and recall@10 against exact float32 search. The binary result is also rescored with the original vectors.

```python
import numpy as np

rng = np.random.default_rng(0)
n, dim, k = 20_000, 256, 10
centers = rng.normal(size=(200, dim))
data = centers[rng.integers(0, 200, n)] + 0.5 * rng.normal(size=(n, dim))
data = (data / np.linalg.norm(data, axis=1, keepdims=True)).astype("float32")
queries = data[rng.choice(n, 100, replace=False)] + 0.05 * rng.normal(size=(100, dim)).astype("float32")
queries /= np.linalg.norm(queries, axis=1, keepdims=True)

def top_k(scores, k):
    return np.argsort(-scores, axis=1)[:, :k]

def recall(found, truth):
    return np.mean([len(set(f) & set(t)) / k for f, t in zip(found, truth)])

truth = top_k(queries @ data.T, k)

f16 = data.astype("float16")
r_f16 = recall(top_k(queries @ f16.astype("float32").T, k), truth)

lo, hi = data.min(axis=0), data.max(axis=0)
scale = (hi - lo) / 255
i8 = np.round((data - lo) / scale).astype("uint8")
restored = i8.astype("float32") * scale + lo
r_i8 = recall(top_k(queries @ restored.T, k), truth)

bits = np.packbits(data > 0, axis=1)
query_bits = np.packbits(queries > 0, axis=1)
hamming = np.array([np.unpackbits(qb ^ bits, axis=1).sum(axis=1) for qb in query_bits])
candidates = np.argsort(hamming, axis=1)
r_bin = recall(candidates[:, :k], truth)

shortlist = candidates[:, :100]
rescored = [c[np.argsort(-(data[c] @ q))[:k]] for c, q in zip(shortlist, queries)]
r_rescore = recall(rescored, truth)

print(f"{'format':<22}{'bytes/vector':>13}{'recall@10':>11}")
for name, size, r in [("float32", data[0].nbytes, 1.0), ("float16", f16[0].nbytes, r_f16),
                      ("int8 scalar", i8[0].nbytes, r_i8), ("binary", bits[0].nbytes, r_bin),
                      ("binary + rescore 100", bits[0].nbytes, r_rescore)]:
    print(f"{name:<22}{size:>13}{r:>11.2f}")

```

Output:

```text
format                 bytes/vector  recall@10
float32                        1024       1.00
float16                         512       1.00
int8 scalar                     256       0.98
binary                           32       0.34
binary + rescore 100             32       1.00
```

### 7.2 Code explanation

- The data is clustered and normalised so it behaves a little like real embeddings and the dot product is cosine similarity.
- float16 simply halves every number and gives the same top 10.
- int8 scalar quantization stores the per dimension minimum and step size and keeps one byte per dimension. Recall stays close to 1.
- Binary quantization keeps only signs and ranks by Hamming distance. It is 32 times smaller but finds only about a third of the true neighbours.
- Rescoring the top 100 binary candidates with the full vectors brings recall back to 1.00. The catch is that the original vectors must still be stored somewhere such as on disk.

### 7.3 Best coding practices

- Always measure recall@k against exact float32 search on your own data before and after compression.
- Fetch more candidates than you need when searching compressed codes and rescore them.
- Train quantizers on a representative sample and retrain if the data distribution changes.
- Keep the original vectors in cheaper storage so you can rescore or re-encode later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS from Meta offers IndexScalarQuantizer IndexPQ IndexIVFPQ and binary indexes.
- Qdrant supports scalar product and binary quantization with an option to rescore using original vectors.
- Milvus offers index types such as IVF_SQ8 and IVF_PQ that store quantized vectors.
- Weaviate supports product binary and scalar quantization for its vector indexes.
- pgvector supports halfvec for 16 bit floats and bit vectors for binary quantization.

### 8.2 Frameworks

LangChain and LlamaIndex do not compress vectors themselves. You enable quantization in the vector database configuration or in FAISS index creation and the framework keeps calling the same search API.

### 8.3 Tools

Use an exact flat index such as faiss.IndexFlatIP as ground truth and an evaluation set of real queries. Libraries like ann-benchmarks style scripts or your own recall@k script then show the accuracy cost of each setting.

### 8.4 When to use each

Use float16 or int8 when you want an easy safe saving. Use binary quantization with rescoring for high dimension models when memory is the main cost. Use product quantization for very large collections that must stay in RAM and accept that it needs training and tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cuts RAM and storage by 2 to 32 times or more.
- Speeds up search because smaller codes move through memory and caches faster.
- Lets larger collections stay on fewer or smaller nodes.
- Savings multiply across every replica.

### 9.2 Drawbacks

- Loses some recall and the loss grows with heavier compression.
- Product quantization needs a training step and retraining when data shifts.
- Rescoring needs the original vectors which still cost disk space.
- Some embedding models compress much worse than others so results do not transfer between models.

### 9.3 Trade-offs

Common compression techniques include scalar quantization binary quantization and product quantization each offering a different balance of storage savings and accuracy. Product quantization gets a full lesson in the ANN search module later in this category.

![Common compression techniques including product quantization covered in a later module and scalar quantization](../images/compression/1785789576220-478370020.png)

*These specific techniques are explored in much greater depth when covering ANN search algorithms later in this category.*

### 9.4 Common mistakes

- Turning on aggressive compression without measuring recall on real queries.
- Using binary quantization without rescoring and wondering why answers got worse.
- Throwing away the original vectors so you cannot rescore or switch methods later.
- Training a product quantizer on too few vectors so the centroids do not represent the data.

---

## 10. Best Practices

### 10.1 Industry standards

Start with int8 scalar quantization as a safe default. Keep the originals on disk. Move to binary or product quantization only after an evaluation on your own queries shows acceptable recall with rescoring.

### 10.2 Optimization techniques

Combine methods. A shorter embedding from a model that supports it plus int8 codes often beats a full length embedding with heavy quantization. Tune the rescoring shortlist size such as 2 to 10 times k against latency.

### 10.3 Performance recommendations

Report recall@k and p95 latency for each compression setting side by side. Choose the cheapest setting whose recall stays within your agreed margin such as one or two points below float32.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 FAISS from Meta

Meta AI Research released FAISS with scalar quantization product quantization and IVF-PQ indexes. The original FAISS paper describes searching a billion vectors with compressed codes on GPUs.

### 11.2 OpenAI embeddings

OpenAI text-embedding-3-small and text-embedding-3-large let callers request fewer dimensions through the dimensions parameter. OpenAI reported that a shortened text-embedding-3-large vector can still outperform the older ada-002 model.

### 11.3 Cohere embeddings

Cohere embed v3 and later models can return int8 uint8 binary or ubinary embeddings through the embedding_types option so vectors arrive already compressed.

### 11.4 Qdrant

Qdrant documents scalar product and binary quantization and can keep originals on disk and rescore with them while the quantized vectors stay in RAM.

### 11.5 Milvus and Weaviate

Milvus provides quantized index types such as IVF_SQ8 and IVF_PQ. Weaviate offers product binary and scalar quantization for its HNSW index to cut memory use.

### 11.6 pgvector

The pgvector extension for PostgreSQL adds a halfvec type for 16 bit floats and a bit type with Hamming distance so teams can store and index smaller vectors inside Postgres.

A typical large-scale setup keeps int8 or binary codes in an in memory HNSW or IVF index keeps the float32 originals on SSD or object storage and rescores a shortlist for each query. A nightly job measures recall against exact search on a sample.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a compression report for your own embeddings. Measure memory and recall@10 for float32 float16 int8 binary and binary with rescoring and recommend one setting.

### 12.2 Step-by-step implementation

1. Embed 5000 to 20000 real text chunks with a small sentence-transformers model and save them as float32.
2. Pick 100 queries and compute the exact top 10 with a flat index as ground truth.
3. Encode the vectors as float16 int8 and binary and run the same queries on each.
4. Add rescoring of the top 50 and top 100 binary candidates.
5. Print a table of bytes per vector recall@10 and query time and pick the cheapest setting within one point of float32 recall.

### 12.3 Production-ready approach

In production turn on the matching quantization option in your vector database keep originals for rescoring and add a recall check to your deployment pipeline so a model or setting change cannot silently reduce quality.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are quantizing vectors that were not normalised when the metric expects normalised vectors and training a quantizer on a tiny or unrepresentative sample. Another is comparing a compressed query against uncompressed vectors with mismatched scaling.

### 13.2 Debugging techniques

If quality drops after enabling compression compare the top 10 of compressed and exact search for a few failing queries. If the right document is in the top 100 but not the top 10 raise the rescoring shortlist. If it is not in the top 100 use a lighter method.

### 13.3 Monitoring

Track recall@k on a fixed evaluation set memory per node and query latency for each index. Re-run the recall check whenever you change the embedding model the quantizer settings or retrain the quantizer.

### 13.4 Logging

Store the quantization type its parameters the training sample date and the embedding model name with each index version so you can reproduce and roll back a setting.

### 13.5 Security

Compressed codes can still leak information about the original text so protect them with the same access controls and encryption as full vectors and delete both copies when a document is removed.

### 13.6 Cost optimization

RAM is usually the biggest cost of a vector database. Moving from float32 to int8 typically lets the same collection run on nodes with a quarter of the memory for vectors and binary with rescoring can cut it much further.

---

## 14. Summary

### 14.1 Key takeaways

- Compression stores embeddings in fewer bytes using float16 int8 binary or product quantization codes.
- int8 scalar quantization gives about 4x savings with very small recall loss.
- Binary and product quantization give 32x or more but need rescoring or tuning to keep recall high.
- Always measure recall@k against exact search on your own data.

### 14.2 Important points to remember

- Keep the original vectors so you can rescore and change methods later.
- Product quantization and IVF-PQ are covered in detail in the ANN search module.
- The next lesson covers persistence which makes sure vectors and indexes survive restarts and crashes.

### 14.3 Quick revision

Compression shrinks stored embeddings so more vectors fit in memory and search runs faster. Scalar quantization is a safe first step while binary and product quantization save far more and rely on rescoring with the original vectors. Measure recall before and after. The next lesson covers persistence which makes sure stored vector data survives restarts and failures.

