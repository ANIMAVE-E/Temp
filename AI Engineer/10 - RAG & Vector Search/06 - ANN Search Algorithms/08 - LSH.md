# LSH

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/lsh

The previous lesson covered Product Quantization the compression technique IVF-PQ relies on. This lesson covers LSH short for Locality Sensitive Hashing that uses hash functions to group similar vectors together.

![Similar vectors hashed into the same bucket while dissimilar vectors land in different buckets](../images/lsh/1785844900930-126899917.png)

*This is exactly what locality sensitive hashing does: it hashes similar vectors together with high probability.*

---

## 1. Introduction

### 1.1 What is it?

LSH or Locality Sensitive Hashing uses special hash functions designed so that similar vectors are likely to end up in the same bucket.

Normal hash functions such as MD5 do the opposite. Change one character of the input and the hash changes completely. A locality sensitive hash family is built so that the chance of two inputs getting the same hash goes up as they get more similar. Different similarity measures need different families. Random hyperplanes suit cosine similarity. MinHash suits Jaccard similarity between sets such as the word shingles of two documents. Random projections with buckets of fixed width suit Euclidean distance.

### 1.2 Why does it exist?

LSH exists because grouping similar vectors into the same bucket lets search check only a small number of candidates instead of the whole dataset.

### 1.3 Why should you learn it?

LSH offers a fundamentally different hash-based approach to approximate search useful in situations where graph or cluster-based methods are less practical.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sorting mail by zip code puts nearby addresses into the same bin without needing to compare every single address to every other one. LSH sorts vectors into buckets in this same similarity-preserving way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs a simple fast way to group similar items without building a complex graph or cluster structure. LSH solves this using hash functions that naturally group similar vectors together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a hashing-based option like LSH teams would have fewer good alternatives when graph or cluster-based methods do not fit their specific system constraints.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| LSH | Locality Sensitive Hashing grouping similar vectors into the same hash bucket |
| Hash function | A function mapping vectors to buckets designed so similar vectors collide often |
| Bucket | A group of vectors that hashed to the same value |
| Hash bits | How many single bit hashes are joined into one key. More bits means smaller buckets |
| Hash tables | Independent sets of hash functions each with its own buckets. A query checks its bucket in every table |
| SimHash | The random hyperplane LSH family for cosine similarity described by Charikar in 2002 |

### 3.2 Fundamental principles

A hash function assigns vectors into buckets such as Bucket 1 Bucket 2 and Bucket 3 grouping similar vectors together as much as possible.

![A hash function assigning vectors into Bucket 1 Bucket 2 and Bucket 3](../images/lsh/1785790498101-193264489.png)

*This bucketing step is the foundation of LSH letting a query only check the bucket it hashes into instead of the whole dataset.*

### 3.3 Important components

- A locality sensitive hash function designed so similar inputs tend to produce the same output.
- Buckets holding groups of vectors that hashed to the same value.
- Multiple hash tables often used together to improve the chance of finding true neighbors.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a locality sensitive hash family suited to the similarity measure being used.
> - Build L hash tables. Each table joins k single bit hashes into one key.
> - Hash every vector into one bucket per table.
> - When a query arrives hash it with the same functions and collect the vectors from its bucket in every table.
> - Compute exact distances only for these candidates and return the top K.

### 4.2 Internal processing

Vector A and Vector B being very similar hash into the same bucket. Vector C being very different hashes into a different bucket. For random hyperplanes there is an exact rule. If two vectors are at angle theta then one random hyperplane puts them on the same side with probability 1 minus theta divided by pi. Two vectors 45 degrees apart agree on a bit 75 percent of the time.

![Vector A and Vector B being very similar and hashing into the same bucket and Vector C being very different and hashing into a different bucket](../images/lsh/1785790499903-738821121.png)

*This is exactly the property that makes LSH useful: similar vectors reliably end up together while different vectors do not.*

### 4.3 Data flow

A query vector gets hashed only the matching bucket gets checked and candidates from that bucket get returned as the final results.

![A query vector being hashed only the matching bucket being checked and candidates from that bucket being returned](../images/lsh/1785790501388-333717447.png)

*This narrow bucket-only search is exactly what makes LSH so much faster than comparing against every vector in the dataset.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The ANN algorithm family includes several distinct approaches: HNSW using graphs IVF using clusters and LSH using hashing.

![The ANN algorithm family including HNSW graph-based IVF cluster-based and LSH hash-based approaches](../images/lsh/1785790502866-621636089.png)

*Seeing all three approaches together makes clear that ANN is a broad family of techniques each fitting different needs.*

### 5.2 Component interaction

- LSH offers an alternative to HNSW and IVF both covered in earlier lessons using a fundamentally different hashing approach.
- It gets used inside some vector databases as a lightweight simple-to-implement index option.
- ScaNN covered in the next lesson builds on ideas from several of these approaches for highly optimized search.

### 5.3 Scalability considerations

LSH scales out easily because hashing needs no training and every table is independent so tables and buckets can be spread across machines. The catch is the k and L balance. Joining k bits makes the chance of a near neighbour sharing a key about p to the power k so it drops fast. Many tables L are then needed to win recall back and each table costs memory. Bucket sizes can also become very uneven on real data.

### 5.4 Where it fits in production

LSH fits well in systems needing a simple easy-to-implement approximate search method particularly when graph or cluster structures are harder to maintain.

---

## 6. Examples

### 6.1 Beginner example

Check the collision rule with numbers. The code makes pairs of vectors at different angles and counts how often one random hyperplane and a full 16 bit key agree.

```python
import numpy as np

rng = np.random.default_rng(0)
dimension, num_bits, trials = 64, 16, 2000

def angle_after_noise(noise):
    a = rng.normal(size=dimension)
    b = a + noise * rng.normal(size=dimension)
    cos = a @ b / (np.linalg.norm(a) * np.linalg.norm(b))
    return a, b, np.arccos(np.clip(cos, -1, 1))

for noise in [0.1, 0.5, 1.0, 3.0]:
    same_bit, same_key, angles = 0, 0, []
    for _ in range(trials):
        a, b, angle = angle_after_noise(noise)
        planes = rng.normal(size=(num_bits, dimension))
        bits_a, bits_b = planes @ a > 0, planes @ b > 0
        same_bit += (bits_a == bits_b).mean()
        same_key += (bits_a == bits_b).all()
        angles.append(angle)
    theory = 1 - np.mean(angles) / np.pi
    print(f"noise={noise:<4} mean angle={np.degrees(np.mean(angles)):5.1f} deg  "
          f"same bit={same_bit / trials:.3f} (theory {theory:.3f})  same {num_bits}-bit key={same_key / trials:.3f}")

```

The measured same bit rate matches 1 minus theta divided by pi almost exactly. At a 5.7 degree angle the pair shares the full 16 bit key 60 percent of the time while at 45 degrees it shares it only about 1 percent of the time. One table with many bits is very strict which is why real systems use several tables.

### 6.2 Intermediate example

Use more hash tables and measure how recall improves along with the share of data each query has to scan.

```python
import numpy as np

rng = np.random.default_rng(1)
dimension, num_bits = 64, 12
centres = rng.normal(size=(100, dimension))
data = centres[rng.integers(0, 100, 20000)] + 0.5 * rng.normal(size=(20000, dimension))
data /= np.linalg.norm(data, axis=1, keepdims=True)
queries = data[rng.choice(len(data), 200, replace=False)] + 0.02 * rng.normal(size=(200, dimension))
queries /= np.linalg.norm(queries, axis=1, keepdims=True)
k = 10
true_ids = np.argsort(-(queries @ data.T), axis=1)[:, :k]

def build_table(seed):
    planes = np.random.default_rng(seed).normal(size=(num_bits, dimension))
    keys = (data @ planes.T > 0) @ (1 << np.arange(num_bits))
    table = {}
    for i, key in enumerate(keys):
        table.setdefault(int(key), []).append(i)
    return planes, table

tables = [build_table(seed) for seed in range(16)]

for num_tables in [1, 2, 4, 8, 16]:
    hits, scanned = 0, 0
    for q, truth in zip(queries, true_ids):
        candidates = set()
        for planes, table in tables[:num_tables]:
            key = int((planes @ q > 0) @ (1 << np.arange(num_bits)))
            candidates.update(table.get(key, []))
        scanned += len(candidates)
        cand = np.array(sorted(candidates), dtype=int)
        top = cand[np.argsort(-(data[cand] @ q))[:k]] if len(cand) else []
        hits += len(set(top) & set(truth))
    print(f"tables={num_tables:<3} recall@10={hits / true_ids.size:.3f}  "
          f"candidates scanned={scanned / len(queries) / len(data):.1%} of data")

```

One table of 12 bits gives recall@10 of about 0.13 while scanning 0.1 percent of the data. Sixteen tables lift recall to about 0.77 while scanning 1.2 percent. On the same kind of data HNSW or IVF reach recall above 0.95 easily which shows why LSH is rarely the first choice for dense embedding search today.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Near duplicate detection on text is where LSH shines. MinHash LSH is widely used to remove near duplicate documents from large language model training corpora. Libraries such as datasketch and Hugging Face datatrove provide it for this job.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing a simple LSH scheme using random hyperplanes. It indexes one thousand vectors and looks up a slightly changed copy of document 10.

```python
import numpy as np

def create_hash_function(dimension, num_bits, seed=0):
    rng = np.random.default_rng(seed)
    return rng.normal(size=(num_bits, dimension))

def hash_vector(vector, planes):
    projections = np.dot(planes, vector)
    return tuple((projections > 0).astype(int).tolist())

planes = create_hash_function(dimension=128, num_bits=8)
buckets = {}

def add_vector(doc_id, vector):
    key = hash_vector(vector, planes)
    buckets.setdefault(key, []).append(doc_id)

def query(vector):
    key = hash_vector(vector, planes)
    return buckets.get(key, [])

rng = np.random.default_rng(42)
vectors = rng.normal(size=(1000, 128))
for doc_id, vector in enumerate(vectors):
    add_vector(doc_id, vector)

near_copy = vectors[10] + 0.05 * rng.normal(size=128)
print("bucket key of doc 10:", hash_vector(vectors[10], planes))
print("number of buckets:", len(buckets))
candidates = query(near_copy)
print("candidates to check:", len(candidates), "| doc 10 among them:", 10 in candidates)

```

### 7.2 Code explanation

- Random hyperplanes get used to project vectors and the sign of each projection forms one bit of the hash.
- Vectors that fall on the same side of all 8 hyperplanes end up with the same key and therefore the same bucket.
- With 8 bits there are at most 256 buckets. Here 247 are used so an average bucket holds about 4 documents.
- The near copy of document 10 lands in the same bucket and only 5 candidates need exact comparison instead of 1000.

### 7.3 Best coding practices

- Use multiple independent hash tables together to improve the chance of finding true nearest neighbors.
- Tune the number of hash bits carefully since too few creates overly large buckets and too many creates overly small ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FAISS offering IndexLSH a random projection index with binary codes alongside its other ANN algorithms.
- datasketch a Python library for MinHash LSH used for near duplicate detection.
- Apache Spark MLlib offering BucketedRandomProjectionLSH for Euclidean distance and MinHashLSH for Jaccard distance.
- Annoy from Spotify which uses a related idea of random projection trees.

### 8.2 Frameworks

Some specialized deduplication and similarity detection frameworks rely primarily on LSH for their core matching logic.

### 8.3 Tools

Benchmarking tools help compare LSH against HNSW and IVF covered in earlier lessons across recall and speed.

### 8.4 When to use each

Use LSH for simple easy-to-scale approximate search or near-duplicate detection. Use HNSW or IVF when higher recall is the priority.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple to implement and easy to scale across distributed systems.
- Works well for near-duplicate detection and similarity grouping tasks.

### 9.2 Drawbacks

- Generally offers lower recall compared to HNSW or well-tuned IVF.
- Bucket sizes can become uneven requiring careful tuning of hash parameters.

### 9.3 Trade-offs

More hash bits create smaller more precise buckets but risk missing true neighbors. Fewer hash bits create larger buckets with better recall but slower search.

### 9.4 Common mistakes

- Using only a single hash table missing neighbors that a slightly different hash would have caught.
- Not tuning the number of hash bits for the specific dataset size and distribution.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses multiple hash tables together balancing recall against the added memory and compute cost.

### 10.2 Optimization techniques

Tune the number of hash bits and hash tables based on measured recall on a validation dataset.

### 10.3 Performance recommendations

Monitor bucket size distribution since overly large buckets slow down search and overly small buckets hurt recall.

---

## 11. Real Company Usage

### 11.1 Google

Google engineers described using Charikar's SimHash to detect near duplicate web pages across a crawl of about 8 billion pages in a 2007 WWW paper by Manku Jain and Das Sarma.

### 11.2 LLM training data

MinHash LSH is a standard step for removing near duplicate documents from training data. The 2021 paper Deduplicating Training Data Makes Language Models Better used MinHash based matching for this.

### 11.3 Meta

Meta's FAISS includes IndexLSH which turns vectors into binary codes with random projections and compares them with Hamming distance.

### 11.4 Spotify

Spotify's Annoy library builds a forest of random projection trees. It is not classic bucket LSH but it rests on the same idea that random hyperplanes keep nearby points together.

### 11.5 Apache Spark

Apache Spark MLlib ships LSH classes for approximate similarity joins over large tables which lets data teams find similar rows across billions of records in a distributed job.

### 11.6 Research origins

LSH for nearest neighbour search was introduced by Indyk and Motwani in 1998. Charikar added the random hyperplane family in 2002 and Datar and others added the p-stable family for Euclidean distance in 2004.

### 11.7 Production architecture

A typical production system uses LSH specifically for lightweight similarity grouping or deduplication rather than as a primary high-recall search index.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small LSH-based near-duplicate detector and test it on a set of similar and dissimilar text embeddings.

### 12.2 Step-by-step implementation

1. Generate embeddings for a small set of texts including some near-duplicates.
2. Implement an LSH scheme using random hyperplane projections.
3. Hash all embeddings and group them into buckets.
4. Check whether near-duplicate texts consistently land in the same bucket.

### 12.3 Production-ready approach

A production-ready approach uses multiple hash tables and tunes bit count based on measured recall against a labeled validation set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using too few hash bits resulting in overly large buckets that slow down search significantly.

### 13.2 Debugging techniques

If recall looks low check whether using multiple hash tables together improves results compared to a single table.

### 13.3 Monitoring

Monitor bucket size distribution regularly watching for buckets that grow unexpectedly large or stay nearly empty.

### 13.4 Logging

Log hash function parameters and bucket statistics making it easier to diagnose recall or performance issues.

### 13.5 Security

Ensure LSH-based search results still respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

LSH is generally cheap to compute and store making it a cost-effective option for large-scale similarity grouping tasks.

---

## 14. Summary

### 14.1 Key takeaways

- LSH uses hash functions designed so similar vectors are likely to land in the same bucket.
- Search only needs to check the bucket a query hashes into rather than the whole dataset.
- It is simple to implement but generally offers lower recall than HNSW or well-tuned IVF.

### 14.2 Important points to remember

- Use multiple hash tables together to improve recall.
- Tune the number of hash bits based on dataset size and distribution.
- The next lesson covers ScaNN a highly optimized approximate nearest neighbor algorithm developed by Google.

### 14.3 Quick revision

LSH uses locality sensitive hash functions to group similar vectors into the same buckets allowing search to check only a small candidate set instead of the whole dataset. The next lesson covers ScaNN exploring Google's highly optimized approximate nearest neighbor algorithm.

