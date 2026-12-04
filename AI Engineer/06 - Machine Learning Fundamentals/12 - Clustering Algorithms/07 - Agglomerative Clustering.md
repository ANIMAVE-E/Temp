# Agglomerative Clustering

*AI Engineer › Machine Learning Fundamentals › Clustering Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/agglomerative-clustering

The previous lesson covered Spectral Clustering which cuts a similarity graph into groups. This lesson covers Agglomerative Clustering which is the concrete bottom up algorithm behind the Hierarchical Clustering idea from earlier in this module. The focus here is on linkage rules and on how to run it well in code.

![Individual points with the closest pair merged first continuing bottom up](../images/agglomerative-clustering/1785842043756-879458751.png)

*This is what agglomerative clustering does: it starts with individual points and merges the closest ones step by step.*

---

## 1. Introduction

### 1.1 What is it?

Agglomerative Clustering starts with every point as its own cluster. At each step it finds the two closest clusters and merges them. After n minus 1 merges everything is one cluster. The full list of merges is a tree called a dendrogram and you get k clusters by cutting that tree at the right height.

The only real design choice is how to measure the distance between two clusters that contain many points. That rule is called the linkage.

### 1.2 Why does it exist?

Hierarchical Clustering is the general idea of building a tree of nested groups. Agglomerative Clustering is the bottom up way to build it. The top down way is called divisive clustering and is rarely used because there are far too many ways to split a big cluster. Merging is easy to define and easy to compute so almost every library implements the agglomerative version.

### 1.3 Why should you learn it?

The linkage rule changes the answer a lot. Ward linkage gives compact round groups like K-Means. Single linkage follows long chains and can trace curved shapes. Knowing which rule to pick turns this from a black box into a tool you control. It is also the method behind the clustered heatmaps you see in genomics papers and in seaborn's clustermap.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of college friend groups forming in the first week. Two roommates pair up first. Then that pair joins the pair from the next room. Slowly the whole floor becomes one big group. The question of when two groups should join is the linkage rule. One rule says join if any one member of each group knows the other. A stricter rule says join only if every member knows every member of the other group.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retail chain with 400 stores wants regional groupings for planning. Managers want to see both a coarse view with 5 groups and a fine view with 25 groups and they want the fine groups to sit inside the coarse ones. One dendrogram gives every level at once so the team cuts it at two heights instead of running K-Means twice with unrelated results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> K-Means needs k before it starts and gives no link between the answer for k=5 and the answer for k=6. Agglomerative Clustering gives a nested answer for every k in one run. That makes it useful when the right number of groups is not known in advance.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ward linkage | Merge the pair that causes the smallest increase in total within cluster variance. This is the scikit-learn default |
| Single linkage | Cluster distance is the distance between the closest pair of points one from each cluster |
| Complete linkage | Cluster distance is the distance between the farthest pair of points one from each cluster |
| Average linkage | Cluster distance is the mean of all pairwise distances between the two clusters |
| Dendrogram | A tree diagram where the height of each join shows the distance at which two clusters merged |
| Connectivity constraint | A neighbour graph that only allows merges between nearby clusters |

### 3.2 Fundamental principles

Each linkage has a known personality. Single linkage suffers from chaining. One bridge of points can join two separate groups into one long snake. Complete linkage avoids that but can split a large cluster because of a few far points. Average linkage sits between the two. Ward linkage prefers clusters of similar size and round shape and only works with Euclidean distance.

![Single linkage using closest points complete linkage using farthest points and average linkage using mean distance as different ways to measure cluster distance](../images/agglomerative-clustering/1785748020451-288060204.png)

*These three linkage methods are the primary practical choices you make when configuring Agglomerative Clustering.*

### 3.3 Important components

- The linkage rule which decides which pair merges next.
- The distance metric such as euclidean or manhattan or cosine. Ward allows only euclidean.
- The stopping rule which is either n_clusters or a distance_threshold that cuts the dendrogram at a fixed height.
- An optional connectivity matrix that limits merges to neighbours and makes the algorithm much faster on large data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale the features because every linkage uses distances.
> - Compute the distance between every pair of points.
> - Merge the two closest clusters according to the linkage rule.
> - Update the distances from the new cluster to every other cluster.
> - Repeat until one cluster remains and record the height of each merge.
> - Cut the tree at a chosen number of clusters or at a chosen height.

### 4.2 Internal processing

![Hierarchical Clustering as the general concept and Agglomerative Clustering as the concrete algorithm](../images/agglomerative-clustering/1785748021924-429590615.png)

*This is the relationship between the general idea covered earlier and the specific practical algorithm covered in this lesson.*

The pairwise distance matrix for n points has n times n minus 1 over 2 entries. For 20,000 points that is about 200 million distances or roughly 1.6 GB in float64. SciPy and scikit-learn use smart merge orders such as the nearest neighbour chain so the time is close to n squared and not n cubed. Memory still grows with n squared and that is the real limit.

### 4.3 Data flow

Scaled features become a distance matrix. The linkage rule turns that matrix into a sequence of merges with heights. The cut rule turns the sequence of merges into labels.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers precise thorough bottom-up merging. The next lesson covers BIRCH a version of hierarchical-style clustering specifically built for much larger data.

![This lesson covering precise thorough bottom-up merging with the next lesson covering a version built for much larger data](../images/agglomerative-clustering/1785748023348-413184202.png)

*Agglomerative Clustering is thorough but can be slow at scale. The next lesson addresses this scalability limitation.*

### 5.2 Component interaction

- This lesson is the hands on version of the Hierarchical Clustering lesson earlier in this module.
- Single linkage behaves like DBSCAN in one way. Both follow chains of close points so both can find curved clusters.
- Ward linkage behaves like K-Means because both minimise within cluster variance.
- BIRCH covered next keeps the hierarchical idea but summarises the data first so it can scale to millions of rows.

### 5.3 Scalability considerations

Without constraints Agglomerative Clustering is practical up to roughly ten to twenty thousand points on a laptop. Passing a sparse connectivity matrix from kneighbors_graph lets it handle much more data because only neighbours are compared. Beyond that use BIRCH or MiniBatch K-Means.

### 5.4 Where it fits in production

It is mostly used for analysis and reporting. Typical uses are grouping a few thousand stores or products or documents and showing the dendrogram to the business team. Like Spectral Clustering it has no predict method so new items are labelled with a nearest centroid or k nearest neighbour classifier trained on the clustered data.

---

## 6. Examples

### 6.1 Beginner example

Run all four linkages on the same two half moons and compare them with the true labels using the adjusted Rand index (ARI).

```python
from sklearn.cluster import AgglomerativeClustering
from sklearn.datasets import make_moons
from sklearn.metrics import adjusted_rand_score
from sklearn.preprocessing import StandardScaler

X, y_true = make_moons(n_samples=300, noise=0.05, random_state=0)
X = StandardScaler().fit_transform(X)

for linkage in ["ward", "complete", "average", "single"]:
    model = AgglomerativeClustering(n_clusters=2, linkage=linkage)
    labels = model.fit_predict(X)
    print(f"{linkage:<8} ARI = {adjusted_rand_score(y_true, labels):.3f}")

# Output:
# ward     ARI = 0.650
# complete ARI = 0.546
# average  ARI = 0.546
# single   ARI = 1.000
```

Single linkage follows each moon as one chain and gets a perfect score. Ward and complete and average prefer compact groups so they cut across the moons. On round well separated blobs the order flips and Ward usually wins. That is why you should try more than one linkage.

### 6.2 Intermediate example

SciPy exposes the full merge history as the linkage matrix Z. Each row is one merge with the two cluster ids and the merge height and the size of the new cluster. Ids 0 to 4 are the original points and ids 5 and up are clusters created by earlier merges.

```python
import numpy as np
from scipy.cluster.hierarchy import fcluster, linkage

points = np.array([
    [1.0, 1.0],
    [1.5, 1.2],
    [5.0, 5.0],
    [5.2, 5.5],
    [9.0, 1.0],
])

Z = linkage(points, method="ward")
print(np.round(Z, 2))

labels = fcluster(Z, t=3, criterion="maxclust")
print("Labels for 3 clusters:", labels)

labels = fcluster(Z, t=2.0, criterion="distance")
print("Labels when cut at height 2.0:", labels)

# Output:
# [[0.   1.   0.54 2.  ]
#  [2.   3.   0.54 2.  ]
#  [4.   6.   6.66 3.  ]
#  [5.   7.   9.03 5.  ]]
# Labels for 3 clusters: [1 1 2 2 3]
# Labels when cut at height 2.0: [1 1 2 2 3]
```

The first two merges happen at height 0.54 because those pairs are close. The jump to 6.66 is large so cutting anywhere between 0.54 and 6.66 gives three clusters. A big gap between merge heights is the usual way to read the right number of clusters from a dendrogram.

scikit-learn can do the same cut with distance_threshold. You must set n_clusters to None when you use it.

```python
from sklearn.cluster import AgglomerativeClustering
import numpy as np

points = np.array([[1.0, 1.0], [1.5, 1.2], [5.0, 5.0], [5.2, 5.5], [9.0, 1.0]])
model = AgglomerativeClustering(n_clusters=None, distance_threshold=2.0, linkage="ward")
labels = model.fit_predict(points)
print("Clusters found:", model.n_clusters_)
print("Labels:", labels)
print("Merge heights:", np.round(model.distances_, 2))

# Output:
# Clusters found: 3
# Labels: [1 1 0 0 2]
# Merge heights: [0.54 0.54 6.66 9.03]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Gene expression studies have used hierarchical clustering since Eisen and colleagues published their clustered heatmaps in PNAS in 1998. Genes with similar activity patterns are merged into a tree and the heatmap rows are ordered by that tree. seaborn's clustermap does the same thing for any table using SciPy's linkage.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example with average linkage on a small customer table.

```python
import pandas as pd
from sklearn.cluster import AgglomerativeClustering
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "annual_spend": [200, 220, 800, 850, 210, 830],
    "visit_frequency": [2, 3, 20, 22, 2, 19]
})

scaler = StandardScaler()
scaled_data = scaler.fit_transform(data)

model = AgglomerativeClustering(n_clusters=2, linkage="average")
clusters = model.fit_predict(scaled_data)

print("Cluster assignments:", clusters)

# Output:
# Cluster assignments: [1 1 0 0 1 0]
```

### 7.2 Code explanation

- linkage="average" measures cluster distance as the mean of all point pair distances.
- n_clusters=2 cuts the merge tree where two clusters remain.
- StandardScaler matters here because annual_spend is in hundreds while visit_frequency is in tens. Without scaling the spend column would decide everything.
- The label numbers 0 and 1 are arbitrary. Another run or another linkage may swap them.

### 7.3 Best coding practices

- Scale features first.
- Compare at least ward and average and single on your data.
- Use metric and not the old affinity parameter. affinity was removed from AgglomerativeClustering in scikit-learn 1.4.
- Use SciPy's linkage when you want the dendrogram and scikit-learn when you want a pipeline step.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides AgglomerativeClustering with n_clusters or distance_threshold and connectivity.
- SciPy provides scipy.cluster.hierarchy with linkage and fcluster and dendrogram.
- seaborn provides clustermap for clustered heatmaps.
- fastcluster is a drop in faster replacement for SciPy's linkage.

### 8.2 Frameworks

A scikit-learn Pipeline can hold StandardScaler and AgglomerativeClustering together. Use fit_predict on the pipeline because the clustering step has no predict method.

### 8.3 Tools

scipy.cluster.hierarchy.dendrogram draws the tree with Matplotlib. Pass truncate_mode set to lastp to show only the last merges when the data is large.

### 8.4 When to use each

Use ward for compact groups of similar size. Use average for a general purpose choice that works with any metric including cosine for text embeddings. Use single for chain shaped clusters but watch for chaining through noise. Use complete when you want tight groups with a small maximum diameter. The next lesson covers BIRCH for data that is too large for any of these.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a full nested hierarchy and labels for every k in one run.
- Works with many distance metrics and many cluster shapes depending on linkage.
- Results are deterministic so the same data always gives the same tree.

### 9.2 Drawbacks

- Memory grows with the square of the number of points.
- A merge can never be undone so one early bad merge stays in the tree.
- No predict method for new points.

### 9.3 Trade-offs

You gain an interpretable tree and freedom in cluster shape. You pay with quadratic memory and the need to pick a linkage that suits your data.

### 9.4 Common mistakes

- Keeping the default ward linkage with metric set to cosine which raises an error because ward only accepts euclidean.
- Setting both n_clusters and distance_threshold which scikit-learn rejects. Exactly one of them must be None.
- Reading single linkage results on noisy data without checking for one giant chained cluster.

---

## 10. Best Practices

### 10.1 Industry standards

Scale features and compare linkages and look at the dendrogram before choosing k. Save the linkage and metric and cut height with the results.

### 10.2 Optimization techniques

Pass a connectivity matrix built with kneighbors_graph to limit merges to neighbours. Set compute_full_tree to False when you only need a few clusters so scikit-learn can stop early.

### 10.3 Performance recommendations

Keep unconstrained runs below about 20,000 points. Sample or use BIRCH beyond that. fastcluster speeds up SciPy linkage without changing results.

---

## 11. Real Company Usage

### 11.1 Genomics

Eisen and colleagues (PNAS 1998) used average linkage hierarchical clustering to group genes by expression pattern. Clustered heatmaps are still standard in biology papers.

### 11.2 Phylogenetics

UPGMA which is average linkage on genetic distances is a classic method for drawing simple evolutionary trees.

### 11.3 Ward's original method

Joe Ward described minimum variance merging in the Journal of the American Statistical Association in 1963. That method is now the scikit-learn default.

### 11.4 Open source tooling

SciPy hierarchy and scikit-learn AgglomerativeClustering and seaborn clustermap are the tools most engineers use for this method.

### 11.5 Production architecture

A common setup runs Agglomerative Clustering as a periodic batch job on a few thousand items. It saves the labels and the dendrogram for analysts and uses a nearest centroid lookup to place new items until the next run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Cluster a small store or customer table with four linkages and choose the number of clusters from the dendrogram.

### 12.2 Step-by-step implementation

1. Load a table with several numeric columns such as sales and footfall and area.
2. Scale the features with StandardScaler.
3. Build the SciPy linkage matrix and draw the dendrogram.
4. Pick a cut height at the largest gap between merge heights.
5. Fit AgglomerativeClustering with ward and average and single and compare the groups with silhouette scores.

### 12.3 Production-ready approach

Store the scaler and linkage and metric and cut height together with the labels. Add a nearest centroid step so new rows can be placed into existing clusters without a full rerun.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical errors are a MemoryError on large data and a ValueError when ward is combined with a non euclidean metric or when n_clusters and distance_threshold are both set.

### 13.2 Debugging techniques

If one cluster holds almost all points you are probably seeing single linkage chaining. Switch to average or ward. If the run is too slow add a connectivity matrix or sample the data.

### 13.3 Monitoring

For periodic runs track cluster sizes and how many items change cluster between runs. Large swings mean the data has shifted or the cut height no longer fits.

### 13.4 Logging

Log the linkage and metric and n_clusters or distance_threshold and the number of rows for each run.

### 13.5 Security

Be careful that clusters based on sensitive personal attributes are not used in ways that could be discriminatory.

### 13.6 Cost optimization

Sampling a few thousand representative rows often gives the same structure at a tiny fraction of the memory.

---

## 14. Summary

### 14.1 Key takeaways

- Agglomerative Clustering merges the two closest clusters again and again and records a dendrogram.
- Ward and single and complete and average linkage give very different shapes.
- Memory grows with the square of the data size.

### 14.2 Important points to remember

- Scale features first.
- Ward is the default and only works with euclidean distance.
- Use either n_clusters or distance_threshold and set the other to None.

### 14.3 Quick revision

Agglomerative Clustering builds a merge tree from the bottom up and the linkage rule decides which clusters merge. Cut the tree to get labels. The next lesson covers BIRCH which brings hierarchical style clustering to much larger data.

