# Hashing for Similarity Search

*AI Engineer › Statistics & Probability › ANN Search Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/hashing

Hashing maps a vector to a compact code. This is usually a short sequence of bits that can be used to group similar vectors into the same bucket for fast approximate lookup. Locality-sensitive hashing (LSH) is the specific family of hash functions designed so that nearby vectors are far more likely to land in the same bucket than distant ones. Ordinary hashing does the opposite and deliberately scatters similar inputs apart.

![Overview of hashing](../images/hashing/1785439733790-278660075.png)

*The core ideas this lesson connects together*

---

## 1. Ordinary Hashing vs Locality-Sensitive Hashing

An ordinary hash function like the ones used in hash tables and Python dictionaries is designed to spread even nearly identical inputs into completely different outputs. That avoidance of collisions is exactly the opposite of what similarity search needs. In similarity search the goal is for similar vectors to collide and land in the same bucket far more often than dissimilar ones.

> **An analogy**
> 
> Ordinary hashing is like a shredder deliberately turning similar-looking inputs into unrelated outputs while locality-sensitive hashing is more like a rough sorting bin deliberately keeping similar-looking inputs together.

This means the two families are not interchangeable using an ordinary hash function where a locality-sensitive one is needed will silently break similarity search since no meaningful bucket structure emerges.

---

## 2. What Locality-Sensitive Hashing Guarantees

A locality-sensitive hash family guarantees that the probability two vectors collide land in the same bucket is high when the vectors are close together and low when they are far apart this probabilistic guarantee is what allows an approximate nearest neighbor search to skip comparing against most of the collection and check only the handful of vectors sharing a bucket with the query.

This collision probability can be tuned by adjusting the number of hyperplanes or hash functions used per table more hyperplanes per code create a stricter more selective bucket fewer create a looser more inclusive one.

This tunability is exactly what lets a single locality-sensitive hashing framework serve very different applications from near-duplicate detection to approximate nearest neighbor retrieval just by adjusting the strictness of the bucket criteria.

---

## 3. Random Hyperplane Hashing

The random hyperplane method directly built on the random projection idea from the previous lesson picks a random direction and assigns a vector one bit 1 or 0 based on which side of that random hyperplane the vector falls on using several independent random hyperplanes produces a multi-bit hash code and vectors that point in similar directions tend to fall on the same side of most hyperplanes producing matching or nearly matching codes.

```python
import numpy as np

def random_hyperplane_hash(vector, hyperplanes):
    projections = vector @ hyperplanes.T
    return (projections > 0).astype(int)

np.random.seed(0)
vector = np.random.normal(0, 1, size=16)
hyperplanes = np.random.normal(0, 1, size=(8, len(vector)))
code_bits = random_hyperplane_hash(vector, hyperplanes)
print(code_bits)   # [0 0 0 0 1 1 1 0]
```

This method is called random projection based hashing precisely because it reuses the exact same random projection machinery covered in the previous lesson just keeping only the sign of the projection rather than its full numeric value.

> **Storage tip**
> 
> A hash code made of 64 bits can be packed into a single 64-bit integer making bucket lookups and Hamming distance calculations extremely cheap compared to working with the original floating-point vector.

---

## 4. Why Random Hyperplanes Preserve Angle Similarity

The probability that a random hyperplane separates two vectors is directly proportional to the angle between them. A small angle gives a small chance of separation and a large angle gives a large chance. So the fraction of mismatching bits across many random hyperplanes estimates the angle θ between the two vectors. Taking cos(θ) of that estimate then gives a usable estimate of their cosine similarity.

> **The core relationship**
> 
> Probability of a hash bit mismatch equals θ/π where θ is the angle between the two vectors in radians (the same as the angle in degrees divided by 180). So the probability of a match is 1 − θ/π. Vectors with a small angle between them mismatch on very few of the random hyperplane bits.

```python
import numpy as np

rng = np.random.default_rng(0)
theta = np.radians(30)
a = np.array([1.0, 0.0])
b = np.array([np.cos(theta), np.sin(theta)])

planes = rng.normal(0, 1, size=(100_000, 2))
mismatch = ((a @ planes.T > 0) != (b @ planes.T > 0)).mean()
print(round(theta / np.pi, 4))   # 0.1667 theoretical mismatch probability
print(round(mismatch, 4))        # 0.1681 measured over 100000 random hyperplanes
```

> **Intuition check**
> 
> Two vectors pointing in nearly the same direction have almost no chance of being separated by a random hyperplane while two vectors pointing in opposite directions are separated by nearly every random hyperplane.

---

## 5. MinHash for Set Similarity

MinHash is a different locality-sensitive hashing scheme designed for sets rather than continuous vectors it estimates Jaccard similarity the size of the intersection of two sets divided by the size of their union by applying a random permutation to the universe of possible elements and keeping only the minimum element of each set under that permutation two sets with high overlap are likely to share the same minimum element under a given random permutation.

```python
import random

def minhash_signature(set_a, universe, num_hashes=4):
    signature = []
    for i in range(num_hashes):
        rng = random.Random(i)
        perm = universe.copy()
        rng.shuffle(perm)
        position = {x: p for p, x in enumerate(perm)}
        signature.append(min(position[x] for x in set_a))
    return signature

universe = list(range(20))
doc_a = {1, 2, 3, 4, 5, 6, 7, 8}
doc_b = {3, 4, 5, 6, 7, 8, 9, 10}
sig_a = minhash_signature(doc_a, universe, num_hashes=200)
sig_b = minhash_signature(doc_b, universe, num_hashes=200)
estimate = sum(x == y for x, y in zip(sig_a, sig_b)) / len(sig_a)
print(estimate)   # 0.66 which is close to the true Jaccard similarity of 0.6
```

The key fact behind MinHash is that the probability two sets share the same minimum under a random permutation equals their Jaccard similarity. So the fraction of matching positions across many signatures is an estimate of Jaccard similarity. More hash functions give a tighter estimate. Real systems use cheap hash functions such as (a·x + b) mod p instead of shuffling the whole universe because shuffling is far too slow for millions of shingles.

MinHash is especially useful for deduplicating large text corpora where each document is represented as a set of overlapping word shingles and near-duplicate documents differing by only a sentence or two still produce highly similar MinHash signatures.

```python
def jaccard(a, b):
    return len(a & b) / len(a | b)

print(jaccard({1, 2, 3}, {2, 3, 4}))   # 0.5
print(jaccard({1, 2, 3, 4, 5, 6, 7, 8}, {3, 4, 5, 6, 7, 8, 9, 10}))   # 0.6
```

---

## 6. SimHash for Document Similarity

SimHash closely related to the random hyperplane method is widely used for near-duplicate document detection each document is first converted to a weighted feature vector often based on word frequencies and then hashed down to a compact bit string using random hyperplanes documents differing by only a small amount of text produce SimHash codes that differ in only a handful of bits measurable directly with Hamming distance.

> **Real-world use**
> 
> Moses Charikar described the SimHash family in 2002. In 2007 Google engineers published a paper on using 64 bit SimHash fingerprints to detect near-duplicate pages among billions of crawled documents where comparing every pair directly would be computationally impossible.

Because SimHash operates on a weighted feature vector rather than a raw set it naturally captures how much two documents overlap in emphasis not just which words are merely present.

---

## 7. Hamming Distance Between Hash Codes

Hamming distance counts the number of bit positions at which two equal-length binary codes differ it is extremely cheap to compute a bitwise XOR followed by a population count that is exactly why comparing hash codes with Hamming distance is so much faster than comparing full original high-dimensional vectors directly.

```python
def hamming_distance(code_a, code_b):
    return bin(code_a ^ code_b).count("1")

print(hamming_distance(0b1011, 0b1001))   # 1, differ in one bit position
```

| Code A | Code B | XOR | Hamming distance |
|---|---|---|---|
| 1011 | 1001 | 0010 | 1 |
| 1111 | 0000 | 1111 | 4 |
| 1010 | 1010 | 0000 | 0 |

Modern CPUs provide a dedicated population count instruction that computes Hamming distance between two integers in a single extremely fast operation that is part of why bit-packed hash codes are so efficient at query time.

---

## 8. Multi-Table Hashing for Better Recall

A single hash table built from a fixed set of random hyperplanes will inevitably miss some true near neighbors that happen to land in a different bucket purely by chance using several independent hash tables each with its own separately drawn random hyperplanes and taking the union of candidates across all tables substantially improves recall at the cost of extra memory and slightly more comparison work.

| Hash tables | Recall | Memory cost | Query cost |
|---|---|---|---|
| 1 | Lower | Lowest | Lowest |
| 4 | Higher | Moderate | Moderate |
| 16 | Highest | Highest | Highest |

The number of tables is itself a tunable parameter more tables raise recall but linearly increase both memory usage since each table stores its own bucket structure and query cost since the query must be hashed and looked up separately in every table.

---

## 9. Building a Full LSH Index

A practical LSH index groups vectors by their hash code within each table using a dictionary keyed by the code tuple at query time the query vector is hashed with the same hyperplanes for each table and every vector sharing a bucket in any table becomes a candidate the candidates are then ranked by their true distance to the query to produce the final result.

```python
import numpy as np
from collections import defaultdict

rng = np.random.default_rng(42)
dataset = rng.normal(0, 1, size=(10_000, 64))
query = dataset[7] + rng.normal(0, 0.1, size=64)

num_tables, num_bits = 8, 12
tables = []
for _ in range(num_tables):
    hyperplanes = rng.normal(0, 1, size=(num_bits, 64))
    buckets = defaultdict(list)
    codes = (dataset @ hyperplanes.T > 0).astype(int)
    for idx, code in enumerate(codes):
        buckets[tuple(code)].append(idx)
    tables.append((hyperplanes, buckets))

candidates = set()
for hyperplanes, buckets in tables:
    query_key = tuple((query @ hyperplanes.T > 0).astype(int))
    candidates.update(buckets[query_key])

candidates = list(candidates)
distances = np.linalg.norm(dataset[candidates] - query, axis=1)
best = candidates[int(np.argmin(distances))]
print(len(candidates) < len(dataset))   # True: only a small slice is checked
print(best)                             # 7 the true nearest neighbour
```

Deleting or updating a vector in this structure just means removing its index from the relevant bucket lists and re-hashing it if its value changed a much lighter operation than rebalancing a tree-based index.

---

## 10. Amplification: AND and OR Constructions

Two standard constructions tune the collision probability curve an AND construction requires all bits within a table to match that sharpens the drop-off between similar and dissimilar vectors but risks missing true neighbors while an OR construction combines several tables so that a match in any single table counts as a candidate boosting recall at the cost of more candidates to check real systems typically combine both several tables each requiring multiple bits to match.

| Construction | Effect on precision | Effect on recall |
|---|---|---|
| AND (require all bits match) | Higher precision | Lower recall |
| OR (any table matches) | Lower precision | Higher recall |

The numbers behind this table are simple. If one bit matches with probability p then all k bits in a table match with probability p^k (the AND step). With L tables the chance that at least one table puts the pair in the same bucket is 1 − (1 − p^k)^L (the OR step). This curve is close to 1 for similar pairs and close to 0 for dissimilar ones which is exactly the sharp filter we want.

```python
def candidate_probability(p, bits, tables):
    return 1 - (1 - p ** bits) ** tables

for p in [0.95, 0.8, 0.5]:
    print(p, round(candidate_probability(p, bits=8, tables=10), 3))
# 0.95 1.0
# 0.8 0.841
# 0.5 0.038
```

---

## 11. Choosing the Number of Hash Bits

More hash bits per code create a finer-grained bucketing reducing false collisions between dissimilar vectors but also increasing the chance that truly similar vectors are split apart into different buckets purely due to a single unlucky bit choosing the right number of bits is a balance between bucket precision and recall usually tuned empirically against a validation set.

A useful rule of thumb comes from counting buckets. With k bits there are 2^k possible buckets so N vectors give about N / 2^k vectors per bucket if they spread evenly. For one million vectors 14 bits gives about 61 per bucket and 16 bits gives about 15. Start where buckets hold a few dozen vectors at most and then adjust based on measured recall against a validation set of known nearest neighbours.

Too many bits per table can also backfire since it shrinks the average bucket size so much that true neighbors are more easily split apart by a single unlucky hyperplane matching the same balance discussed for space partitioning depth in the earlier lesson.

---

## 12. Hashing vs Tree-Based Search Structures

Tree-based space partitioning structures covered in the space partitioning lesson earlier in this module organize the entire collection hierarchically and can adapt well to the actual data distribution while hash-based methods are simpler embarrassingly parallel to build and degrade more gracefully as dimensionality grows since hash bit assignment does not rely on any recursive splitting of the space.

Hash-based methods also parallelize trivially across machines since each hash table can be built and queried entirely independently whereas a single tree structure often requires more careful coordination to shard across multiple machines.

Both families are frequently used together in practice and the choice ultimately comes down to the specific tradeoffs a system cares about: raw query speed memory footprint ease of distributed scaling or maximum achievable recall.

---

## 13. Hashing in Production Vector Databases

While locality-sensitive hashing was historically one of the most popular approximate nearest neighbor techniques many modern production vector databases now favor graph-based structures for their typically higher recall at a given speed but hashing remains attractive for extremely large collections where memory efficiency and simple parallel index construction matter more than squeezing out the last percent of recall.

Some systems use a hybrid design applying locality-sensitive hashing as a coarse first filter to quickly narrow down billions of vectors to thousands of candidates then applying a more precise graph-based or exact re-ranking step on just those candidates.

Image and audio search are common examples. Those domains often have both massive collections and looser recall requirements than exact document retrieval. A few missed matches are acceptable there if every query stays fast.

---

## 14. A Worked Example

Hash two similar vectors and one dissimilar vector using the same three random hyperplanes and compare the resulting Hamming distances.

```python
import numpy as np
np.random.seed(1)
hyperplanes = np.random.normal(0, 1, size=(3, 2))

a = np.array([1.0, 1.0])
b = np.array([1.1, 0.9])
d = np.array([-1.0, -1.0])

def h(v): return tuple((v @ hyperplanes.T > 0).astype(int).tolist())
print(h(a), h(b), h(d))   # (1, 0, 0) (1, 0, 0) (0, 1, 1)
```

Here a and b get the same code so their Hamming distance is 0. The opposite vector d gets the exact complement so its Hamming distance from a is 3. That is what θ/π predicts: d points the opposite way so every hyperplane separates it from a.

Running this same experiment with many different random seeds for the hyperplanes would show that a and b consistently match on most bits while d consistently mismatches on most bits confirming the probabilistic guarantee holds on average even though any single hyperplane draw can occasionally behave unexpectedly.

---

## 15. Common Mistakes

- Using ordinary collision-avoiding hash functions like MD5 or SHA for similarity search they scatter similar inputs apart instead of grouping them.
- Using too few random hyperplanes producing hash codes too short to meaningfully distinguish between clusters of vectors.
- Relying on a single hash table and being surprised when some true near neighbors are missed multiple independent tables are usually required for acceptable recall.
- Forgetting that locality-sensitive hashing is inherently approximate some far-apart vectors will occasionally collide and some close vectors will occasionally miss each other.

A fifth common mistake is expecting locality-sensitive hashing to give exact nearest neighbor results it is an approximate method by design always trading some recall for a large speed and memory advantage over exact search.

A sixth common mistake is hashing the query with different hyperplanes from the ones used to build the index. The query must go through exactly the same hyperplanes for each table. Otherwise its code means nothing and the bucket lookup returns random vectors.

---

## 16. Practice: Estimate Cosine Similarity from Hash Bits

Generate 100 random hyperplanes and hash two vectors with a known cosine similarity. The fraction of matching bits estimates 1 − θ/π. Convert it back to an angle and take its cosine to estimate the cosine similarity then compare with the true value.

```python
import numpy as np
np.random.seed(2)
hyperplanes = np.random.normal(0, 1, size=(100, 3))
a = np.array([1.0, 0.0, 0.0])
b = np.array([0.9, 0.436, 0.0])

code_a = (a @ hyperplanes.T > 0)
code_b = (b @ hyperplanes.T > 0)
match_fraction = (code_a == code_b).mean()
estimated_cosine = np.cos(np.pi * (1 - match_fraction))
true_cosine = a @ b / (np.linalg.norm(a) * np.linalg.norm(b))
print(match_fraction)                                    # 0.9
print(round(estimated_cosine, 3), round(true_cosine, 3))   # 0.951 0.9
```

With only 100 bits the estimate of 0.951 is in the right area but not exact. More bits make it tighter. Repeating the experiment with a smaller angle pushes the match fraction closer to 1. At a right angle (cosine 0) it drops to about 0.5 and for opposite vectors it drops to about 0.

---

## Key Takeaway

Locality-sensitive hashing deliberately inverts the usual goal of hashing engineering collisions for similar inputs instead of avoiding them with random hyperplane hashing estimating cosine similarity and MinHash estimating Jaccard similarity both letting an approximate nearest neighbor search skip the vast majority of the collection by comparing only within a shared bucket.

This lesson builds directly on the random projections lesson just before it and the multi-table multi-bit ideas here connect forward to the quantization and product quantization lessons later in this module that compress vectors in a related but distinct way by encoding regions of space rather than hashing to buckets.

The AND and OR amplification constructions are the standard way production LSH systems tune the tradeoff between missing true neighbours and returning too many irrelevant candidates. The next lesson on probability distributions explains why these collision events behave the way they do.

