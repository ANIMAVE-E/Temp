# Space Partitioning

*AI Engineer › Statistics & Probability › ANN Search Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/space-partitioning

Finding the nearest neighbor of a query point in a huge dataset does not have to mean comparing that query against every single stored point one by one. Space partitioning is the general strategy of dividing the space a dataset lives in into smaller regions ahead of time so that at query time entire regions that clearly cannot contain the answer can be skipped without ever inspecting the points inside them.

![Overview of space partitioning](../images/space-partitioning/1785439733077-605330323.png)

*Recursively splitting a dataset into smaller regions to speed up search*

---

## 1. The Problem: Why Brute-Force Nearest Neighbor Search Does Not Scale

The most direct way to find the nearest neighbor of a query point is to compute the distance from the query to every single point in the dataset then take the minimum. This brute-force approach is simple and always correct but its cost grows linearly with the number of stored points: doubling the dataset doubles the work for every single query.

For a dataset with a few thousand points brute-force search is often fast enough. For a dataset with hundreds of millions of embeddings as is common in modern search and recommendation systems scanning every point for every query becomes far too slow to serve in real time that is exactly the gap space partitioning methods were designed to close.

> **Space partitioning is exact not approximate**
> 
> Classic space partitioning structures like KD-trees and ball trees covered in this lesson are designed to find the exact nearest neighbor just faster than brute force. This distinguishes them from the approximate methods such as random projections and locality sensitive hashing covered later in this module.

---

### 1.1 A Quick Cost Comparison

| Dataset size | Brute-force comparisons per query |
|---|---|
| 10000 points | 10000 |
| 1000000 points | 1000000 |
| 1000000000 points | 1000000000 |

---

## 2. The General Idea of Space Partitioning

Space partitioning works by recursively dividing the space that a dataset occupies into smaller and smaller regions organizing those regions into a tree structure before any query ever arrives. Each region of the tree stores only the points that fall inside it so a query only needs to explore the small number of regions that could plausibly contain its nearest neighbor.

The key insight that makes this useful is pruning: once a search has found a reasonably close candidate point entire regions of space that are provably farther away than that candidate based only on the region's boundary can be skipped entirely without inspecting a single point inside them. This is what turns a search that would otherwise touch every point into one that touches only a small fraction of them.

---

## 3. A Visual Picture: Partitioning 2D Space

It helps to see this concretely in two dimensions before generalizing. Imagine a scatter of points on a flat plane. A space partitioning structure repeatedly draws a dividing line through the data splitting the plane into regions and keeps subdividing each region further until every region holds only a small handful of points.

![A 2D space divided into partitions](../images/space-partitioning/inline-64.svg)

*Recursive splits carve the plane into small regions; a query point only needs nearby regions searched*

In the diagram the first split shown in blue divides the whole space into a left half and a right half. Each half is then split again shown in red into upper and lower regions. A query point landing in region C only needs points from region C and possibly its immediate dashed-line neighbor checked directly; regions A and B can be ruled out immediately once a close enough candidate is found since the blue dividing line guarantees every point in A or B is at least as far as that line from the query.

---

## 4. KD-Trees: Partitioning by Alternating Axes

A KD-tree short for k-dimensional tree builds its partitions by picking one coordinate axis at a time and splitting the data at the median point along that axis then recursing into the two halves cycling through the available axes as it goes deeper. In two dimensions this means splitting first by x-coordinate then within each half splitting by y-coordinate alternating axis by depth level.

Each internal node of the resulting tree corresponds to one axis-aligned split and each leaf node holds a small number of actual data points. Searching a KD-tree for a query's nearest neighbor walks down the tree following the splits that are consistent with the query's coordinates then backtracks and checks nearby branches only if their boundary is closer than the best candidate found so far.

---

### 4.1 Why the Median Split Matters

Splitting at the median rather than at an arbitrary point keeps the resulting tree balanced meaning both halves get roughly equal numbers of points at every level. A balanced tree keeps the search path from the root to a leaf short proportional to the logarithm of the number of points that is exactly what gives KD-trees their speed advantage over brute-force scanning.

---

## 5. Ball Trees: Partitioning by Distance from a Center

A ball tree takes a different approach to carving up space: instead of axis-aligned splits it groups points into nested hyperspheres called balls each defined by a center point and a radius large enough to contain every point assigned to it. The root ball contains the whole dataset; it is split into two child balls each covering roughly half the points and this splitting continues recursively.

Because balls are not tied to the coordinate axes ball trees tend to handle data that clusters unevenly or that does not align naturally with the coordinate grid better than KD-trees. Searching a ball tree still relies on the same pruning idea: if the distance from a query to the boundary of a ball already exceeds the best candidate distance found so far everything inside that ball can be skipped.

---

## 6. KD-Trees Versus Ball Trees

KD-trees and ball trees solve the same problem with different shaped regions: axis-aligned rectangular regions for KD-trees versus spherical regions for ball trees. The right choice depends on the shape and dimensionality of the data and both are commonly available as interchangeable options in nearest neighbor libraries.

| Aspect | KD-tree | Ball tree |
|---|---|---|
| Region shape | Axis-aligned rectangular boxes | Hyperspheres (balls) |
| Split rule | Median split along one alternating axis per level | Clustered into a bounding ball then split into sub-balls |
| Works well when | Moderate dimensionality roughly axis-aligned structure | Higher dimensionality or unevenly clustered data |
| Typical library support | scikit-learn KDTree scipy.spatial.KDTree | scikit-learn BallTree |

---

### 6.1 Neither Structure Is Universally Better

There is no single rule that always picks the winner between a KD-tree and a ball tree; the right choice depends on the specific geometry of the dataset at hand. In practice many teams simply try both on a representative sample of their actual data and measure query time directly rather than reasoning about it purely in the abstract.

---

## 7. Building and Querying a KD-Tree in Code

Building a KD-tree once and reusing it for many queries is the standard pattern since the one-time cost of building the tree is quickly repaid by faster repeated queries. Scikit-learn exposes both KDTree and BallTree with the same query interface making it easy to swap one for the other.

```python
import numpy as np
from sklearn.neighbors import KDTree

# 1000 random points in 8-dimensional space
rng = np.random.default_rng(0)
data = rng.normal(size=(1000, 8))

# Build the KD-tree once
tree = KDTree(data, leaf_size=30)

# Query the single nearest neighbor of a new point
query_point = rng.normal(size=(1, 8))
distances, indices = tree.query(query_point, k=1)

print("nearest neighbor index:", indices[0][0])
print("distance:", distances[0][0])

# nearest neighbor index: 738
# distance: 1.5936969860360175
```

---

### 7.1 Querying for the K Nearest Neighbors

The same tree structure generalizes cleanly from finding a single nearest neighbor to finding the k nearest neighbors by maintaining a small max-heap of the k best candidates seen so far during the search instead of tracking only one and pruning any region whose boundary distance already exceeds the current worst of those k candidates.

---

## 8. How Pruning Speeds Up Search

The speed advantage of a space partitioning tree comes entirely from pruning: at each node visited during a search the algorithm checks whether it is even possible for the unexplored sibling region to contain a point closer than the best candidate already found. If the region's nearest boundary is already farther away than the current best candidate the entire region along with every point inside it is skipped without a single additional distance computation.

This pruning step is what separates the tree from a disguised brute-force scan. In low dimensions pruning is extremely effective since region boundaries are tight and most branches get ruled out quickly but the effectiveness of pruning degrades as dimensionality grows that is the central limitation covered next.

---

### 8.1 Best-First Versus Depth-First Traversal

Some implementations traverse the tree depth-first always following the branch that looks most promising first and backtracking afterward while others use a best-first strategy that always expands whichever unexplored region currently has the smallest possible boundary distance to the query. Best-first traversal tends to find a good candidate and therefore start pruning effectively sooner.

---

## 9. Why Space Partitioning Struggles in High Dimensions

As the number of dimensions grows space partitioning trees lose most of their advantage over brute-force search. The core reason connects directly to the curse of dimensionality a concept covered in the Geometry module where in high dimensional spaces distances between points tend to become strangely similar to one another and the volume of space grows so explosively with each added dimension that any fixed-size region ends up containing only a tiny thinly spread fraction of the data.

The practical consequence is that in high dimensions a KD-tree or ball tree search often ends up needing to visit nearly every region anyway since almost no region can be confidently ruled out by its boundary distance alone. Once dimensionality reaches somewhere around 20 to 50 dimensions depending on the data these exact tree-based methods frequently perform no better and sometimes worse than simply scanning every point directly.

> **This is exactly why approximate methods exist**
> 
> The high dimensional weakness of exact space partitioning trees is the main motivation for the approximate nearest neighbor techniques covered later in this module including random projections and locality sensitive hashing that trade a small amount of accuracy for search speed that does not collapse as dimensionality grows.

---

## 10. When Space Partitioning Still Works Well

Despite their high dimensional weakness KD-trees and ball trees remain excellent choices for genuinely low to moderate dimensional data roughly under 20 dimensions where they reliably outperform brute-force search by a wide margin while still guaranteeing the exact correct nearest neighbor every time.

Common uses include spatial data such as geographic coordinates low dimensional sensor readings and any setting where the dimensionality is small and fixed by the nature of the problem rather than being a large learned embedding. Libraries also guard against the high dimensional case for you. In scikit-learn `NearestNeighbors(algorithm="auto")` switches to brute force when the data has more than 15 features or is sparse or when k is at least half the number of points.

---

### 10.1 A Practical Dimensionality Rule of Thumb

As a rough operational guideline many practitioners consider KD-trees and ball trees worth trying below about 20 dimensions worth benchmarking carefully between roughly 20 and 50 dimensions and generally not worth relying on above that range without empirical evidence that they still beat brute force on the actual data involved.

---

## 11. Space Partitioning Versus Approximate Nearest Neighbor Methods

KD-trees and ball trees are exact methods: given enough time they always return the true nearest neighbor. Approximate nearest neighbor methods covered across the rest of this module deliberately give up that guarantee in exchange for search speed that holds up even in high dimensional large scale settings returning a neighbor that is very likely close to correct rather than provably exact.

This tradeoff is central to how modern vector databases are built: for high dimensional embeddings at large scale exact space partitioning trees are usually abandoned in favor of approximate structures while the core intuition of space partitioning dividing space into regions to avoid scanning everything still echoes through many of those approximate methods in a modified form.

### 11.1 IVF: Partitioning That Gives Up Exactness

The inverted file index or IVF used in FAISS and many vector databases keeps the partitioning idea but drops the exactness guarantee. It runs k-means on the data to find a few hundred or thousand centroids. Each centroid owns the region of points closest to it which is called a Voronoi cell. At query time only the nprobe cells whose centroids are nearest to the query are scanned. A larger nprobe scans more cells which means higher recall and slower queries.

```python
import faiss
import numpy as np

rng = np.random.default_rng(0)
dim, n_points, n_lists = 64, 20_000, 100
centers = rng.normal(size=(200, dim))

def sample(n):
    return (centers[rng.integers(0, 200, size=n)] + 1.0 * rng.normal(size=(n, dim))).astype("float32")

data = sample(n_points)
queries = sample(200)

exact = faiss.IndexFlatL2(dim)
exact.add(data)
_, true_ids = exact.search(queries, 1)

quantizer = faiss.IndexFlatL2(dim)
ivf = faiss.IndexIVFFlat(quantizer, dim, n_lists)
ivf.train(data)
ivf.add(data)

for nprobe in [1, 4, 16]:
    ivf.nprobe = nprobe
    _, ids = ivf.search(queries, 1)
    recall = float(np.mean(ids[:, 0] == true_ids[:, 0]))
    print(f"nprobe={nprobe} recall@1={recall:.2f}")

# nprobe=1 recall@1=0.92
# nprobe=4 recall@1=0.97
# nprobe=16 recall@1=0.99
```

With 100 cells and nprobe set to 1 each query scans only about 1 percent of the 64 dimension vectors yet still finds the true nearest neighbour 92 percent of the time. Scanning 16 cells lifts that to 99 percent. This is space partitioning turned into an approximate method and it is a key building block that the Quantization and Product Quantization lessons later in this module combine with compressed vectors.

---

### 11.2 Graph-Based Alternatives

Beyond partitioning another family of approximate nearest neighbor methods builds a navigable graph over the dataset instead of a tree. Each point is connected to a small set of nearby neighbours and search greedily hops toward closer points. HNSW (Hierarchical Navigable Small World graphs) is the best known example and it is the default index in many vector databases. These methods rely on concepts from the Graph Theory Basics lesson in the Discrete Mathematics module and they usually scale to high dimensions far better than classic tree based space partitioning.

---

## 12. Worked Example: Searching a Small KD-Tree by Hand

Consider six 2D points: (2 3) (5 4) (9 6) (4 7) (8 1) and (7 2). Building a KD-tree splits first by x-coordinate at the median then by y-coordinate within each half.

---

### 12.1 Splitting the Data

Sorted by x-coordinate the x values are 2 4 5 7 8 and 9. With six points we take the upper middle point (7 2) as the root. It splits the remaining points into a left group with x less than 7 containing (2 3) (5 4) and (4 7) and a right group with x greater than 7 containing (9 6) and (8 1). On the left the y values are 3 4 and 7 so (5 4) becomes the node with (2 3) below it and (4 7) above it. On the right (9 6) becomes the node with (8 1) below it.

| Step | Splitting axis | Result |
|---|---|---|
| Root | x-coordinate median = 7 | Root point (7 2); left group x below 7 and right group x above 7 |
| Left subtree | y-coordinate median = 4 | Node (5 4) with (2 3) below and (4 7) above |
| Right subtree | y-coordinate split at 6 | Node (9 6) with (8 1) below |

Now search for the nearest neighbour of the query point (3 2). At the root (7 2) the distance is 4 and since 3 is less than 7 the search goes left. At (5 4) the distance is the square root of 8 that is about 2.83 which becomes the best so far. The query y value 2 is below 4 so the search goes down to (2 3) at distance the square root of 2 that is about 1.41 the new best.

Now the pruning happens. The other side of the y equals 4 line is 2 units away from the query which is more than 1.41 so (4 7) is skipped. Back at the root the x equals 7 line is 4 units away which is also more than 1.41 so the whole right subtree with (9 6) and (8 1) is skipped. The answer is (2 3) and only 3 of the 6 distances were ever computed.

```python
import numpy as np
from sklearn.neighbors import KDTree

points = np.array([[2, 3], [5, 4], [9, 6], [4, 7], [8, 1], [7, 2]])
tree = KDTree(points, leaf_size=1)

distances, indices = tree.query([[3, 2]], k=1)
print(points[indices[0][0]], round(float(distances[0][0]), 3))   # [2 3] 1.414
```

scikit-learn builds its tree a little differently internally but it returns the same exact answer as the hand search because KD-trees always give the true nearest neighbour.

---

## 13. Common Mistakes

- Reaching for a KD-tree or ball tree on very high dimensional embeddings expecting a large speedup when in that regime they often perform no better than brute-force search.
- Rebuilding the tree from scratch for every single query instead of building it once and reusing it across many queries.
- Forgetting that KD-trees and ball trees return exact nearest neighbors and mistakenly treating them as approximate methods with the same tuning knobs as locality sensitive hashing.
- Choosing an arbitrary unbalanced split point instead of the median that produces a lopsided tree with a longer worst-case search path.
- Ignoring the leaf size parameter entirely when tuning it can meaningfully trade off tree-traversal overhead against brute-force scanning within small leaves.

---

### 13.1 One More Subtle Pitfall

A subtler mistake is comparing a KD-tree against brute force using a dataset small enough or a leaf size large enough that the tree essentially degenerates into brute force within each leaf anyway then wrongly concluding that space partitioning "does not work" when the real issue was an unrepresentative benchmark setup.

---

## 14. Practice: Compare KD-Tree and Ball Tree Query Speed

Generate a synthetic dataset at two different dimensionalities one low such as 5 dimensions and one high such as 100 dimensions and compare the query time of a KDTree against plain brute-force nearest neighbor search at each dimensionality to observe firsthand how the tree's advantage shrinks as dimensionality grows.

```python
import numpy as np
import time
from sklearn.neighbors import KDTree

def brute_force_nearest(data, query):
    distances = np.linalg.norm(data - query, axis=1)
    return np.argmin(distances)

rng = np.random.default_rng(0)

for dims in [5, 100]:
    data = rng.normal(size=(20000, dims))
    query = rng.normal(size=(1, dims))

    tree = KDTree(data)
    # TODO: time tree.query(query, k=1) and time brute_force_nearest(data, query[0])
    # for this value of dims, print both timings, and compare how the
    # KD-tree's speedup over brute force changes between 5 and 100 dimensions
```

As a check on your expectations: at 5 dimensions the KD-tree should noticeably outperform brute-force search while at 100 dimensions the gap should shrink dramatically and the tree may even lose to brute force once its traversal overhead is accounted for.

---

## Key Takeaway

Space partitioning speeds up nearest neighbor search by dividing a dataset into a tree of regions ahead of time so a query can prune away entire regions that provably cannot contain the answer instead of scanning every point. KD-trees split axis by axis at the median while ball trees group points into nested hyperspheres and both remain exact always returning the true nearest neighbor.

The catch is dimensionality: as the number of dimensions grows the curse of dimensionality erodes how effectively regions can be pruned until these exact trees offer little or no advantage over brute force. That high dimensional breakdown is precisely the gap that the approximate methods covered next in this module random projections hashing and quantization are built to fill.

