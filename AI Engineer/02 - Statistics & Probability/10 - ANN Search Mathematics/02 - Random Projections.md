# Random Projections

*AI Engineer › Statistics & Probability › ANN Search Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/random-projections

Random projection takes high-dimensional vectors often hundreds or thousands of dimensions and maps them down to a much smaller number of dimensions using a random matrix while approximately preserving the pairwise distances between points a surprising guarantee that makes it a fast simple tool for speeding up nearest neighbor search over large embedding collections.

![Overview of random projections](../images/random-projections/1785439733789-635934146.png)

*The core ideas this lesson connects together*

---

## 1. The Curse of Dimensionality

As the number of dimensions grows distance calculations become more expensive memory usage grows and many nearest neighbor search structures lose their effectiveness a set of problems collectively known as the curse of dimensionality. Reducing dimensionality before search is a common practical way to fight back against these costs.

Search structures like the space partitioning trees from earlier in this module tend to degrade toward scanning almost every point as dimensionality grows since in very high dimensions distances between all pairs of points start to look similar and pruning branches becomes far less effective.

> **A concrete symptom**
> 
> In two or three dimensions nearest neighbor search is fast and intuitive but at a thousand dimensions nearly every pair of points can end up almost equally distant making it hard for any index structure to prune away irrelevant candidates.

---

## 2. What a Random Projection Is

A random projection multiplies a high-dimensional vector by a random matrix whose entries are drawn from a simple distribution typically standard Gaussian producing a new lower-dimensional vector no learning or data-dependent fitting is involved the matrix is generated once randomly and reused for every vector.

```python
import numpy as np
original_dim, target_dim = 768, 64
random_matrix = np.random.normal(0, 1, size=(original_dim, target_dim)) / np.sqrt(target_dim)
vector = np.random.normal(0, 1, size=original_dim)
projected = vector @ random_matrix
print(projected.shape)   # (64,)
```

> **No training needed**
> 
> Unlike PCA or a learned embedding model a random projection matrix requires zero training data and zero fitting time it can be generated in a single line before any vectors even exist.

---

## 3. The Johnson-Lindenstrauss Lemma

The Johnson-Lindenstrauss lemma is the mathematical guarantee behind random projection it states that a set of points in high-dimensional space can be projected into a much lower-dimensional space such that pairwise distances are preserved up to a small controllable distortion and remarkably the required target dimension depends only on the number of points and the allowed distortion not on the original dimensionality at all.

> **The surprising part**
> 
> The bound does not care about the original dimension. For a million points and 10 percent distortion it asks for about 11800 dimensions whether the vectors started with 20000 or 1 million dimensions. The flip side is that for typical 768 or 1536 dimension embeddings the worst case bound is larger than the original size so the guarantee alone does not justify shrinking them. In practice teams project to fewer dimensions anyway and measure the accuracy they actually get.

The lemma was proved by William Johnson and Joram Lindenstrauss in 1984 as a step in a paper about extending Lipschitz maps into Hilbert space. Simpler proofs using plain Gaussian random matrices came later and it has since become one of the most widely used tools in randomized algorithms machine learning and large-scale search systems.

The lemma is a distortion guarantee not an exact preservation guarantee distances after projection are only guaranteed to fall within a factor of one plus or minus epsilon of their original values never exactly equal.

---

## 4. How Much Distortion to Expect

The Johnson-Lindenstrauss lemma gives a formula relating the target dimension the number of points and an allowed distortion factor epsilon smaller epsilon tighter distance preservation requires a larger target dimension while a looser epsilon allows a smaller target dimension at the cost of more approximate distances.

```python
from sklearn.random_projection import johnson_lindenstrauss_min_dim

for n_points, eps in [(10_000, 0.1), (1_000_000, 0.1), (1_000_000, 0.2), (1_000_000, 0.3)]:
    print(n_points, eps, johnson_lindenstrauss_min_dim(n_points, eps=eps))

# 10000 0.1 7894
# 1000000 0.1 11841
# 1000000 0.2 3188
# 1000000 0.3 1535
```

| Points | Epsilon | Target dimension (JL bound) |
|---|---|---|
| 10000 | 0.1 | about 7900 |
| 1000000 | 0.1 | about 11800 |
| 1000000 | 0.2 | about 3200 |
| 1000000 | 0.3 | about 1500 |

scikit-learn computes the bound as 4 times log(n) divided by (epsilon squared over 2 minus epsilon cubed over 3). Two things stand out. Going from 10000 points to a million points only raises the bound from about 7900 to 11800 because it grows with log(n). Loosening epsilon from 0.1 to 0.3 cuts it by almost 8 times because epsilon is squared in the denominator.

---

## 5. Why Random Works

Take one fixed vector v and project it with k random Gaussian directions scaled by one over the square root of k. Each projected coordinate is a Gaussian number whose variance is the squared length of v divided by k. The squared length of the projected vector is the sum of k such squares so its average is exactly the squared length of v. Because it is a sum of many independent pieces it stays close to that average and its relative spread shrinks like one over the square root of k. Applying this to the difference vector between every pair of points is what preserves pairwise distances.

This concentration effect is closely related to the concentration of measure phenomenon a broader idea in high-dimensional probability stating that many quantities computed from many independent random pieces tend to cluster tightly around their average value rather than spreading out widely.

The union bound then finishes the proof. Each pair fails to stay within the 1 plus or minus epsilon band only with a tiny probability so even across all n times (n minus 1) divided by 2 pairs the chance that any pair fails stays small. That is why the bound grows with log(n) and not with n.

---

## 6. Building a Random Projection Matrix

A basic random projection matrix draws each entry independently from a Gaussian distribution with mean zero then scales the whole matrix by one over the square root of the target dimension this scaling keeps the expected length of a projected vector close to the expected length of the original vector.

```python
import numpy as np
from sklearn.random_projection import GaussianRandomProjection

rng = np.random.default_rng(0)
high_dim_vectors = rng.normal(size=(1000, 768))

transformer = GaussianRandomProjection(n_components=128, random_state=42)
reduced = transformer.fit_transform(high_dim_vectors)
print(reduced.shape)                  # (1000, 128)
print(transformer.components_.shape)  # (128, 768), the random matrix it generated
```

```python
# verifying the scaling keeps expected vector length stable
import numpy as np

rng = np.random.default_rng(0)
R = rng.normal(0, 1, size=(768, 64)) / np.sqrt(64)
v = rng.normal(0, 1, size=768)
print(round(float(np.linalg.norm(v)), 2), round(float(np.linalg.norm(v @ R)), 2))   # 27.72 31.82
```

With only 64 output dimensions a single vector can easily come out 10 or 15 percent longer or shorter as it did here. The average over many vectors is correct and the spread narrows as the target dimension grows. Most machine learning libraries including scikit-learn provide a ready-made random projection transformer so in practice a team rarely needs to hand-generate and manage the random matrix directly.

---

## 7. Sparse Random Projections

A sparse random projection matrix replaces most entries with exact zeros keeping only a small fraction non-zero this variant is much faster to apply and store while still satisfying a version of the Johnson-Lindenstrauss guarantee making it especially attractive when the original dimensionality is extremely large.

| Variant | Matrix density | Speed | Typical use |
|---|---|---|---|
| Gaussian | Fully dense | Slower | Smaller original dimension |
| Sparse (Achlioptas) | Roughly one third non-zero | Faster | Large original dimension |
| Very sparse | A tiny fraction non-zero | Fastest | Extremely large original dimension |

The very sparse variant from Li Hastie and Church in 2006 keeps only about one over the square root of the original dimension of the entries. For 10000 input features that is 1 percent. It suits very high dimensional sparse data such as bag of words text features. scikit-learn's `SparseRandomProjection` uses this density by default and stores the matrix in sparse form.

---

## 8. Random Projection vs PCA

Principal component analysis from the PCA Intuition lesson in the Linear Algebra module learns a data-dependent projection that maximizes preserved variance while random projection uses no data at all just randomness. Random projection is far cheaper to compute since it requires no eigendecomposition or SVD and works well when only approximate distance preservation is needed while PCA gives a tighter data-optimized reduction at a higher computational cost.

- Random projection: no data needed extremely fast slightly looser distance preservation guarantee.
- PCA: requires the full dataset upfront more expensive to compute but gives the tightest possible variance-preserving reduction for that specific dataset.
- A hybrid approach some systems use: random projection first to shrink dimensionality cheaply then PCA on the smaller result for a final refined reduction.

---

## 9. Preserving Angles and Cosine Similarity

Random projection preserves not just Euclidean distances but also approximately the angles between vectors. That means cosine similarity from the Geometry module survives the projection nearly intact which makes random projection a reasonable preprocessing step even for cosine-based nearest neighbor search.

```python
import numpy as np

def cosine_sim(u, v):
    return u @ v / (np.linalg.norm(u) * np.linalg.norm(v))

rng = np.random.default_rng(0)
a = rng.normal(size=768)
b = a + 0.8 * rng.normal(size=768)

R = rng.normal(size=(768, 256)) / np.sqrt(256)
print(round(float(cosine_sim(a, b)), 3), round(float(cosine_sim(a @ R, b @ R)), 3))   # 0.798 0.794
```

This angle-preservation property follows from the same underlying inner-product concentration argument that preserves Euclidean distance since cosine similarity is itself just a normalized inner product.

---

## 10. Computational Cost

Applying a dense random projection to a single vector costs time proportional to the original dimension times the target dimension a single matrix multiply that is typically far cheaper than the cost of building and querying an exact nearest neighbor structure directly in the original high-dimensional space especially once the collection has millions of vectors.

| Step | Cost |
|---|---|
| Build random matrix once | original dimension times target dimension |
| Project one vector | original dimension times target dimension |
| Project a batch of n vectors | n times original dimension times target dimension |

> **Amortized cost**
> 
> The one-time cost of generating the random matrix is paid once while every subsequent vector projected through that same matrix pays only the much smaller per-vector multiplication cost.

---

## 11. Locality-Sensitive Hashing Connection

Random projections are also the mathematical basis of one major family of locality-sensitive hashing where the sign of the projection onto several random directions is used to assign a compact hash code to each vector this connects random projection directly to the hashing lesson later in this module both rely on the same random-direction-preserves-similarity idea.

Specifically this connects to the random hyperplane family of locality-sensitive hash functions where each random direction contributes one bit to a hash code and vectors with a small angle between them are likely to land on the same side of most random hyperplanes producing the same hash bit.

---

## 12. Use in Approximate Nearest Neighbor Search

Random projection is sometimes applied as a cheap preprocessing step before an approximate nearest neighbor index. Reducing an embedding collection from 1536 dimensions to a few hundred cuts memory and speeds up both index building and queries. The cost is extra distortion. At 256 dimensions a single distance typically moves by a few percent which is enough to reorder close neighbours so recall must be measured on real queries before relying on it.

```python
import numpy as np
from sklearn.random_projection import GaussianRandomProjection

rng = np.random.default_rng(0)
corpus = rng.normal(size=(5000, 1536))
transformer = GaussianRandomProjection(n_components=256, random_state=0).fit(corpus)
reduced_corpus = transformer.transform(corpus)

query_vector = corpus[7] + 0.5 * rng.normal(size=1536)
reduced_query = transformer.transform(query_vector.reshape(1, -1))

distances = np.linalg.norm(reduced_corpus - reduced_query, axis=1)
print(reduced_query.shape, int(np.argmin(distances)))   # (1, 256) 7
```

> **An example pipeline**
> 
> Embed documents at 1536 dimensions random-project down to 256 build an approximate nearest neighbor index on the 256-dimensional vectors then re-rank the top candidates using the original full-precision embeddings for a final accuracy boost.

Libraries such as FAISS let you chain a dimensionality reduction step in front of an index. `faiss.PCAMatrix` learns a PCA projection and `faiss.RandomRotationMatrix` applies a random orthogonal rotation. In practice learned reductions such as PCA or product quantization covered later in this module are used more often than pure random projection because they lose less accuracy for the same size.

---

## 13. Choosing the Target Dimension in Practice

While the Johnson-Lindenstrauss formula gives a theoretical bound real systems usually pick the target dimension empirically by measuring how much retrieval accuracy degrades at a few candidate dimensions and choosing the smallest one that keeps accuracy within an acceptable tolerance.

A common empirical protocol is to hold out a small validation set of queries with known true nearest neighbors then sweep candidate target dimensions and measure recall at each one picking the smallest dimension whose recall loss stays within an acceptable predetermined tolerance.

---

## 14. A Worked Example

Project two 4-dimensional vectors down to 2 dimensions using a small random matrix and compare the distance before and after.

```python
import numpy as np

np.random.seed(0)
a = np.array([1.0, 2.0, 3.0, 4.0])
b = np.array([2.0, 1.0, 4.0, 3.0])
original_dist = np.linalg.norm(a - b)

R = np.random.normal(0, 1, size=(4, 2)) / np.sqrt(2)
a_proj, b_proj = a @ R, b @ R
projected_dist = np.linalg.norm(a_proj - b_proj)
print(original_dist, projected_dist)   # 2.0 2.237245056172436

rel_error = abs(float(projected_dist) - float(original_dist)) / float(original_dist)
print(rel_error)   # 0.1186225280862181, about 12 percent
```

This draw lands within about 12 percent of the true distance but with only 2 random directions the error is large in general. A different seed can easily give an error of 50 percent or more. The JL guarantee only becomes useful once the target dimension is in the hundreds which the practice below lets you see directly.

---

## 15. Common Mistakes

- Forgetting to scale the random matrix by one over the square root of the target dimension that leaves projected vectors with the wrong expected length.
- Using a target dimension far below the Johnson-Lindenstrauss recommendation and being surprised when nearest neighbor accuracy drops noticeably.
- Regenerating a new random matrix for every batch of vectors instead of fixing one matrix and reusing it that breaks distance preservation between vectors projected at different times.
- Assuming random projection improves accuracy its purpose is speed and memory savings at the cost of a small controlled amount of distortion not better distances.

A fifth common mistake is projecting the query vector and the stored vectors with two different random matrices distances are only meaningfully comparable when every vector query included passes through the exact same fixed projection matrix.

A sixth common mistake is confusing random projection with random sampling random projection keeps every vector but shrinks its dimensionality while random sampling keeps full vectors but throws away some of the data points entirely the two solve entirely different problems.

---

## 16. Practice: Measure Distortion

Project a set of 100 random 500-dimensional vectors down to 50 dimensions then compute the average relative difference between original and projected pairwise distances and observe how that average distortion shrinks as the target dimension increases.

```python
import numpy as np
from scipy.spatial.distance import pdist
from sklearn.random_projection import GaussianRandomProjection

X = np.random.default_rng(0).normal(0, 1, size=(100, 500))
original_dists = pdist(X)
reduced = GaussianRandomProjection(n_components=50, random_state=1).fit_transform(X)
reduced_dists = pdist(reduced)
distortion = np.abs(original_dists - reduced_dists) / original_dists
print(round(float(distortion.mean()), 3))   # 0.083
```

```python
# extend: sweep the target dimension
import numpy as np
from scipy.spatial.distance import pdist
from sklearn.random_projection import GaussianRandomProjection

X = np.random.default_rng(0).normal(0, 1, size=(100, 500))
original_dists = pdist(X)

for dim in [10, 50, 100, 200]:
    reduced = GaussianRandomProjection(n_components=dim, random_state=1).fit_transform(X)
    distortion = np.abs(original_dists - pdist(reduced)) / original_dists
    print(dim, round(float(distortion.mean()), 3))
# 10 0.185
# 50 0.083
# 100 0.057
# 200 0.04
```

Each time the target dimension goes up 4 times the average distortion roughly halves from about 18.5 percent at 10 dimensions to 4 percent at 200. That matches the one over the square root of k behaviour from section 5.

A further extension worth trying is repeating the whole experiment with several different random seeds confirming that the average distortion stays roughly consistent across different random matrices since the guarantee is probabilistic not a property of any single fixed random draw.

---

## Key Takeaway

Random projection maps high-dimensional vectors into a much smaller space using a fixed random matrix and the Johnson-Lindenstrauss lemma guarantees that pairwise distances survive this mapping up to a small controllable distortion with no data-dependent learning required at all.

This lesson follows Space Partitioning in the ANN Search Mathematics module. The same random direction idea comes back in the Hashing lesson next where the sign of a random projection becomes a compact hash bit and the Quantization and Product Quantization lessons later in the module complete the approximate nearest neighbor search toolkit.

The angle-preserving property from section 9 means random projection can be used ahead of cosine-similarity-based search as well as Euclidean-distance-based search which covers both major distance families used throughout approximate nearest neighbor systems.

Because random projection needs no training data at all it also works well as a first cheap step in a streaming system where new vectors arrive continuously and there is no fixed dataset available upfront to fit a data-dependent method like PCA against.

