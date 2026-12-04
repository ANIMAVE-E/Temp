# Probability Distributions in Vector Search

*AI Engineer › Statistics & Probability › ANN Search Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/probability-distributions

Approximate nearest neighbour search is built on probabilistic reasoning about how vectors are spread out in high-dimensional space. Two facts matter most: typical embedding coordinates often look roughly Gaussian and pairwise distances concentrate in a surprising way as dimensionality grows. Understanding these properties explains why certain index structures work well. It also explains why recall behaves the way it does and why some tuning choices matter far more in high dimensions than they would in two or three.

![Overview of probability distributions in ANN search](../images/probability-distributions/1785439734117-200334649.png)

*The core ideas this lesson connects together*

---

## 1. Why Distributions Matter for Search

Every approximate nearest neighbour structure makes implicit assumptions about how the underlying vectors are distributed. A hashing scheme a tree partition and a quantization codebook all perform differently depending on whether the data is tightly clustered spread uniformly or shaped like a Gaussian cloud. This lesson takes the random variables expectation and variance from the Probability module and applies them specifically to embeddings and search.

> **The core payoff**
> 
> Once the distribution of a collection is understood questions like how large should a search radius be or how many clusters should a quantizer use stop being guesswork and become calculations.

A probability distribution here simply describes how likely each region of the embedding space is to contain a vector. Dense regions hold many vectors and sparse regions hold few. Everything in this lesson is a consequence of that one picture applied to hundreds of dimensions at once.

---

## 2. Embeddings as Random Vectors

It is often useful to treat a large collection of embeddings as samples drawn from some underlying usually unknown probability distribution over the embedding space this framing turns questions like how many vectors will fall near a query into questions that can be answered at least approximately using probability theory rather than by brute-force counting.

This is an idealization of course real embeddings are produced by a specific trained model not literally random but the random vector framing is still a highly useful approximation for reasoning about aggregate collection-wide behavior.

> **Where the randomness comes from**
> 
> The apparent randomness in an embedding collection actually comes from the diversity of the underlying training data and inputs not from any literal random number generator but the statistical tools still apply the same way.

---

## 3. The Gaussian Assumption

A Gaussian (normal) distribution is the bell curve: values cluster around a mean and become rarer the further they are from it with the spread set by the standard deviation. Many neural network embeddings have coordinate values that are roughly bell shaped. One common explanation is the central limit theorem. It says that a sum of many small roughly independent contributions tends towards a Gaussian shape whatever the shape of each piece and each embedding coordinate is built from many such weighted sums inside the network.

```python
import numpy as np

rng = np.random.default_rng(0)
embeddings = rng.normal(0, 1, size=(10000, 128))
print(round(float(embeddings.mean()), 2), round(float(embeddings.std()), 2))   # 0.0 1.0
```

This assumption is not always exactly true some embedding models produce noticeably non-Gaussian skewed or multi-modal coordinate distributions that is exactly why real systems verify the assumption empirically rather than accepting it blindly.

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(0)
gaussian_coord = rng.normal(0, 1, size=10000)
skewed_coord = rng.exponential(1.0, size=10000)
print(stats.normaltest(gaussian_coord).pvalue > 0.05)    # True: no evidence against a Gaussian
print(stats.normaltest(skewed_coord).pvalue < 0.001)     # True: clearly not Gaussian
```

With 10000 samples a normality test is very sensitive and even tiny departures give a small p-value. So treat the test as a quick warning sign and also look at a histogram of the coordinate before changing anything in the index.

---

## 4. Distance Concentration in High Dimensions

As dimensionality grows the distribution of pairwise distances between random vectors becomes increasingly concentrated around its mean meaning the difference between the nearest and farthest point from a given query shrinks relative to the average distance this concentration phenomenon is the mathematical root of the curse of dimensionality discussed in the random projections lesson and it is why naive distance-based pruning becomes far less effective at high dimension.

| Dimension | Relative spread of distances |
|---|---|
| 2 | Very high distances vary widely |
| 50 | Moderate |
| 1000 | Very low most distances are similar |

```python
import numpy as np
from scipy.spatial.distance import pdist

rng = np.random.default_rng(0)
for d in [2, 100]:
    v = rng.normal(0, 1, size=(200, d))
    dd = pdist(v)
    print(d, round(dd.max() / dd.min(), 1))
# 2 584.0
# 100 1.7
```

---

## 5. The Chi Distribution and Vector Norms

If each coordinate of a random vector is an independent standard normal variable the length or norm of that vector follows a chi distribution and for a vector with many dimensions this length concentrates tightly around the square root of the number of dimensions this single fact explains why high-dimensional Gaussian random vectors tend to cluster near the surface of a sphere rather than filling the space near the origin.

```python
import numpy as np

rng = np.random.default_rng(0)
d = 128
vectors = rng.normal(0, 1, size=(10000, d))
norms = np.linalg.norm(vectors, axis=1)
print(round(norms.mean(), 2), round(np.sqrt(d), 2))   # 11.29 11.31
```

Normalized embeddings are unit vectors so they sit exactly on the surface of a high-dimensional sphere by construction. Raw Gaussian vectors end up near a sphere of radius √d anyway because of the concentration above. In both cases the length carries little information and the direction carries almost all of it. That is why cosine similarity which only cares about direction is such a natural measure for embeddings.

This clustering-near-a-sphere effect is sometimes called the soap bubble phenomenon in high-dimensional probability most of the probability mass sits in a thin shell far from the center rather than concentrated near the mean.

---

## 6. Modeling Query Difficulty

The probability that a given query has a clear well-separated nearest neighbor versus several nearly-tied candidates can itself be modeled probabilistically based on the local density of the embedding distribution around the query queries that land in a sparse region of the distribution tend to have unambiguous nearest neighbors while queries in a dense region often have many nearly-equidistant candidates making approximate search naturally harder in that region.

A related practical consequence is that not all queries are equally reliable a query landing in an unusually dense region of the embedding distribution should be treated with more caution since its true nearest neighbor may be only marginally closer than several runner-up candidates.

A search system can use the same idea to flag a result as low confidence whenever the top candidates are unusually close together in distance. A simple version compares the distance of the first result with the second and treats a ratio close to 1 as a tie.

---

## 7. Recall as a Probability

Recall at K the fraction of true nearest neighbors an approximate search actually returns is fundamentally a probability specifically the probability that a given true neighbor is not missed by the approximate structure this framing connects directly to the locality-sensitive hashing collision probabilities from the hashing lesson where a higher per-hyperplane collision probability directly translates into a higher expected recall.

| Per-table collision probability | Number of tables | Approximate recall |
|---|---|---|
| 0.5 | 1 | 0.5 |
| 0.5 | 4 | about 0.94 (1 minus 0.5 to the 4th) |
| 0.8 | 4 | about 0.998 |

These numbers assume the tables are independent which holds because each table draws its own random hyperplanes. The miss probability for one table is 1 − p so with L tables the miss probability is (1 − p)^L and recall is 1 − (1 − p)^L. For p = 0.5 and four tables that is 1 − 0.0625 = 0.9375.

This same reasoning is exactly why adding more locality-sensitive hashing tables reliably increases recall each additional table represents another independent chance for a true neighbor to be found and the missed probabilities multiply together as shown in the table above.

---

## 8. Distribution Shape and Index Structure Choice

A tree-based space partitioning structure tends to perform best when the data distribution is not uniform with genuine clusters the tree can exploit while a roughly uniform or perfectly spherical Gaussian distribution offers little structure for a tree to exploit and hashing-based or graph-based methods may perform comparatively better in that regime.

This is exactly why benchmark comparisons between index structures can be misleading if the benchmark dataset distribution does not resemble the actual production data an index tuned for tightly clustered data may perform very differently on a more uniform unstructured collection.

---

## 9. The Multivariate Gaussian Model

The multivariate Gaussian distribution extends the bell curve to many dimensions at once. It is described fully by a mean vector and a covariance matrix. The covariance matrix is the same matrix PCA is built on in the PCA intuition lesson. It captures how spread out each coordinate is and also how coordinates vary together which tells us which directions in the embedding space carry the most variation.

```python
import numpy as np

rng = np.random.default_rng(0)
embeddings = rng.normal(0, 1, size=(10000, 128)) * np.linspace(3.0, 0.5, 128)
mean = embeddings.mean(axis=0)
cov = np.cov(embeddings.T)
sample = rng.multivariate_normal(mean, cov, size=1000)
print(sample.shape)                             # (1000, 128)
print(round(cov[0, 0], 2), round(cov[-1, -1], 2))   # 9.0 0.26
```

The two variances printed at the end show that the first coordinate varies about 35 times more than the last one (9.0 against 0.26). That uneven spread across directions is exactly the anisotropy discussed in section 10.

The covariance matrix of a multivariate Gaussian is symmetric and positive semi-definite. Those are the properties from the eigenvalues and eigenvectors lessons of the Linear Algebra module that let its principal directions of variance be found by eigendecomposition.

---

## 10. Anisotropy and Its Effect on Search

An anisotropic distribution has different spread in different directions some directions of the embedding space carry much more variance than others this is extremely common in real embeddings and it means treating every dimension as equally informative for distance calculations as plain Euclidean distance does can be suboptimal some ANN systems apply a whitening transform closely related to the eigendecomposition covered in the Linear Algebra module to equalize variance across dimensions before indexing.

| Property | Isotropic distribution | Anisotropic distribution |
|---|---|---|
| Variance across directions | Equal | Unequal |
| Effect of plain Euclidean distance | Naturally balanced | Can overweight high-variance directions |
| Common fix | None needed | Whitening transform before indexing |

---

## 11. Mixture Distributions and Clustering

Real embedding collections are rarely a single clean Gaussian they are usually better modeled as a mixture of several distributions one per underlying semantic cluster a product review embedding collection for instance might form separate clusters for electronics clothing and groceries and quantization methods discussed in the next lesson exploit exactly this mixture structure by fitting cluster centers directly to the data.

```python
import numpy as np
from sklearn.mixture import GaussianMixture

rng = np.random.default_rng(0)
centers = rng.normal(0, 5, size=(3, 16))
embeddings = np.vstack([c + rng.normal(0, 1, size=(500, 16)) for c in centers])
gm = GaussianMixture(n_components=3, random_state=0).fit(embeddings)
cluster_assignments = gm.predict(embeddings)
print(np.bincount(cluster_assignments))   # [500 500 500]
```

Fitting a mixture model to an embedding collection is itself computationally related to running k-means clustering both algorithms iteratively refine a set of cluster centers to best explain the observed data a connection made explicit in the quantization lesson next.

---

## 12. Estimating a Distribution from Sample Data

In practice the true distribution generating a set of embeddings is never known exactly so it must be estimated from the sample itself computing the sample mean covariance and marginal histograms of a large batch of vectors exactly the estimation techniques covered in the Statistics module gives a practical working approximation good enough to inform index tuning decisions.

```python
import numpy as np

rng = np.random.default_rng(0)
embeddings = rng.normal(0, 1, size=(10000, 128))
sample_mean = embeddings.mean(axis=0)
sample_cov = np.cov(embeddings.T)
print(sample_mean.shape, sample_cov.shape)   # (128,) (128, 128)
```

> **Sample size matters**
> 
> A full covariance matrix in d dimensions has d(d+1)/2 free numbers. You need more than d points just for it to be invertible and many times d points for a stable estimate. For 768 dimensional embeddings that is tens of thousands of vectors which is why very high-dimensional covariance estimation often needs regularization or dimensionality reduction first.

When the available sample is too small relative to the dimensionality a common practical fix is to estimate only the diagonal of the covariance matrix treating each dimension as independent trading some accuracy for a far more stable reliable estimate.

---

## 13. Uniform vs Clustered Distributions

A uniform distribution over a high-dimensional cube behaves very differently from a clustered distribution of the same dimensionality uniform data has no natural groupings to exploit forcing search structures to fall back on generic space-partitioning while clustered data allows a much smaller number of well-placed reference points cluster centers or hash regions to capture the bulk of the structure efficiently.

Synthetic benchmark datasets are sometimes generated as uniform random vectors purely for convenience but this can understate how much a clustering-aware method like product quantization actually helps on real naturally clustered embedding collections.

Popular public benchmarks such as ann-benchmarks use real datasets like SIFT image descriptors and GloVe word vectors precisely to avoid this mismatch between uniform synthetic data and realistic clustered production data.

---

## 14. A Worked Example

Simulate 5000 random Gaussian vectors in 2 and 512 dimensions. Compare the mean norm with its standard deviation and look at the ratio of the two.

```python
import numpy as np

rng = np.random.default_rng(0)
for d in [2, 512]:
    v = rng.normal(0, 1, size=(5000, d))
    norms = np.linalg.norm(v, axis=1)
    print(d, round(norms.mean(), 2), round(norms.std(), 2), round(norms.std() / norms.mean(), 3))
# 2 1.26 0.65 0.515
# 512 22.61 0.7 0.031
```

The standard deviation of the norm stays close to 0.7 at every dimension while the mean grows like √d. So the relative spread shrinks roughly like 1 / √(2d). At 2 dimensions the spread is about half the mean and at 512 it is about 3 percent. Running the same experiment at 5000 dimensions would push it to about 1 percent.

> **Interpreting the numbers**
> 
> A standard deviation that is small relative to the mean confirms the concentration effect directly. At high dimension nearly every vector has almost the same length and the same thing happens to pairwise distances.

---

## 15. Common Mistakes

- Assuming embeddings are uniformly distributed when they are actually strongly clustered leading to a poorly tuned index that ignores exploitable structure.
- Ignoring distance concentration in high dimensions and expecting the same pruning effectiveness that works well in two or three dimensions.
- Estimating a distribution from too small a sample producing an unreliable mean and covariance that does not represent the true much larger collection.
- Treating recall as a fixed guarantee rather than a probability that depends on the specific data distribution and query difficulty.

A fifth common mistake is fitting a single Gaussian to what is actually a multi-cluster mixture distribution badly underestimating the true structure and producing a poor quantizer or index tuning decision as a result.

A sixth common mistake is confusing distance concentration a property of the data distribution and dimensionality with a bug in the distance calculation itself the shrinking spread of distances at high dimension is expected mathematically predictable behavior not an error.

---

## 16. Practice: Measure Distance Concentration

Generate random Gaussian vectors at dimensions 2 20 and 200 compute all pairwise distances at each dimension and compare the ratio of the standard deviation of distances to the mean distance watching that ratio shrink as dimension increases.

```python
import numpy as np
from scipy.spatial.distance import pdist

rng = np.random.default_rng(0)
for d in [2, 20, 200]:
    v = rng.normal(0, 1, size=(300, d))
    dists = pdist(v)
    print(d, round(dists.std() / dists.mean(), 3))
# 2 0.528
# 20 0.155
# 200 0.049
```

Repeating the same measurement on a real embedding dataset instead of purely synthetic Gaussian vectors is a valuable follow-up since real embeddings often show somewhat less extreme concentration due to their clustered non-uniform structure.

```python
import numpy as np
from scipy.spatial.distance import pdist

rng = np.random.default_rng(0)
for d in [2, 20, 200]:
    v = rng.normal(0, 1, size=(300, d))
    dd = pdist(v)
    print(d, round(dd.max() / dd.min(), 1))
# 2 584.0
# 20 3.6
# 200 1.5
```

---

## Key Takeaway

Treating embedding collections as samples from an underlying probability distribution explains core approximate nearest neighbor phenomena distance concentration at high dimension the Gaussian-like spread of typical embedding coordinates and recall itself as a collision probability connecting the general probability and statistics machinery from earlier modules directly to concrete search system behavior.

This lesson sits between the hashing lesson before it and the quantization lesson next both of which rely on assumptions about how vectors are distributed hashing on angle and distance concentration quantization on cluster structure within mixture distributions to make their approximations effective.

The anisotropy and whitening ideas explain why some production systems preprocess embeddings before indexing. Equalizing variance across dimensions makes Euclidean or cosine distance weight every direction in a more balanced way.

