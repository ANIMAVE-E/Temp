# Hierarchical Clustering

*AI Engineer › Machine Learning Fundamentals › Clustering Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/hierarchical-clustering

The previous lesson covered K-Means which groups points around K centres. This lesson covers Hierarchical Clustering which builds a full tree of nested groupings instead.

![Points starting separate closest pairs merging step by step into a dendrogram tree](../images/hierarchical-clustering/1785842035247-555902008.png)

*This is exactly what hierarchical clustering builds: a tree of merges showing how points group together at every level.*

---

## 1. Introduction

### 1.1 What is it?

Hierarchical Clustering builds a tree of nested clusters. The common bottom up version is called agglomerative clustering. It starts with every point as its own cluster and repeatedly merges the two closest clusters until only one cluster containing everything remains. A less common top down version called divisive clustering starts with one cluster and keeps splitting it.

### 1.2 Why does it exist?

K-Means needs the number of clusters before it starts and gives one flat answer. Hierarchical Clustering records every merge so you can see the groupings at every level of detail and choose the number of clusters afterwards by looking at the tree.

### 1.3 Why should you learn it?

It gives a picture of how data naturally groups at different levels which is very useful for exploring a new dataset. The tree diagram it produces is called a dendrogram and it is one of the most common plots in data analysis and biology. Learning it also prepares you for the Agglomerative Clustering lesson later in this module which looks at the scikit-learn implementation in depth.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A family tree shows individuals grouping into families families into extended families and extended families into whole lineages. Hierarchical Clustering builds this exact same kind of nested structure for data points.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A kirana chain with 45 stores is not sure how many kinds of customers it has. Three segments or five? Hierarchical Clustering shows how small groups of similar customers join into bigger ones. The team can see that three groups are clearly separated while further splits are small and then commit to three segments.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> With K-Means a team unsure of K has to rerun the algorithm for each K and compare. A single hierarchical run gives every possible number of clusters at once and the merge distances show where natural gaps are.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agglomerative | Bottom up clustering that starts with single points and keeps merging |
| Divisive | Top down clustering that starts with one cluster and keeps splitting |
| Dendrogram | A tree diagram showing every merge and the distance at which it happened |
| Linkage | The rule used to measure distance between two clusters |
| Merge height | The distance at which two clusters were merged. It is the height of the join in the dendrogram |
| Cutting the tree | Drawing a horizontal line across the dendrogram to get a flat set of clusters |

### 3.2 Fundamental principles

Distance between two single points is simple. Distance between two clusters needs a rule. This rule is the linkage and it changes the result a lot.

| Linkage | Distance between two clusters | Behaviour |
|---|---|---|
| Single | Distance between their two closest points | Can follow long curved shapes but tends to chain clusters together through noise |
| Complete | Distance between their two farthest points | Gives compact clusters of similar diameter |
| Average | Average distance over all pairs of points | A middle ground between single and complete |
| Ward | Increase in total within cluster variance caused by the merge | Gives round clusters of similar size much like K-Means. Works with Euclidean distance only |

![Starting with every point as its own cluster merging the two closest clusters together and continuing to merge until one big cluster remains](../images/hierarchical-clustering/1785747566507-410218458.png)

*This bottom-up merging process is exactly how Hierarchical Clustering builds its full dendrogram tree.*

### 3.3 Important components

- A distance metric between points such as Euclidean distance.
- A linkage rule that turns point distances into cluster distances.
- The merge history which records which clusters merged and at what height.
- The dendrogram which draws that history.
- The cut (a height or a number of clusters) that produces the final labels.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale your features because the method relies on distances.
> - Choose a distance metric and a linkage rule.
> - Start with every point as its own cluster and repeatedly merge the two closest clusters until one remains.
> - Draw the dendrogram and look for long vertical gaps between merges.
> - Cut the tree inside the largest gap to get the final clusters.

### 4.2 Internal processing

Here is a small run with single linkage on six points on a line: 1 2 4 10 11 15.

- Merge 1 at distance 1: points 1 and 2 join.
- Merge 2 at distance 1: points 10 and 11 join.
- Merge 3 at distance 2: point 4 joins the group {1 2} because its closest member 2 is 2 away.
- Merge 4 at distance 4: point 15 joins {10 11} because 11 is 4 away.
- Merge 5 at distance 6: the two groups join. The closest pair across them is 4 and 10.

The jump from height 4 to height 6 is the biggest gap. Cutting the tree anywhere between 4 and 6 gives two clusters {1 2 4} and {10 11 15}. Cutting between 2 and 4 gives three clusters because 15 is still on its own.

![A full merge tree called a dendrogram being cut at a chosen height producing the final clusters](../images/hierarchical-clustering/1785747568317-23418078.png)

*This cutting step is exactly how a single dendrogram can flexibly produce different numbers of clusters depending on what is needed.*

### 4.3 Data flow

Scaled features are turned into pairwise distances. The merge loop uses the linkage rule to build the full merge history. The history is drawn as a dendrogram and cut at a chosen height or cluster count to give flat labels. Note that a fitted tree has no predict step for new points. To label new data you either rerun the clustering or train a classifier on the cluster labels.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers an approach that does not need K in advance. The next lesson covers DBSCAN which defines clusters as dense regions of points separated by sparse regions. It can also mark isolated points as noise.

![This lesson covering no need to choose K in advance with the next lesson covering clusters based on density instead of distance](../images/hierarchical-clustering/1785747569891-547246084.png)

*Hierarchical Clustering avoids one limitation of K-Means. The next lesson introduces a technique that avoids a different one entirely.*

### 5.2 Component interaction

- Hierarchical Clustering needs the same feature scaling as K-Means from the previous lesson.
- Ward linkage minimises the same within cluster variance that K-Means minimises so the two often agree on round clusters.
- Agglomerative Clustering later in this module covers scikit-learn's AgglomerativeClustering class including connectivity constraints.
- DBSCAN covered next takes a density based approach and handles noise explicitly.

### 5.3 Scalability considerations

The standard algorithm stores all pairwise distances. That is n × (n - 1) / 2 numbers so 50000 points already need about 10 GB of memory as 64 bit floats. Time grows at least with n squared. In practice it is used on a few thousand to a few tens of thousands of points. For more data cluster a random sample or first reduce the data with K-Means or BIRCH (covered later in this module).

### 5.4 Where it fits in production

Hierarchical Clustering is more commonly used for exploratory analysis on moderately sized datasets than for very large-scale production clustering.

---

## 6. Examples

### 6.1 Beginner example

Look at the merge history that scipy's linkage function returns for the six points from section 4.2.

```python
import numpy as np
from scipy.cluster.hierarchy import linkage

points = np.array([[1.0], [2.0], [4.0], [10.0], [11.0], [15.0]])

merges = linkage(points, method="single")
print("cluster_a cluster_b distance size")
for a, b, dist, size in merges:
    print(f"{int(a):9d} {int(b):9d} {dist:8.1f} {int(size):4d}")
```

Output:

```text
cluster_a cluster_b distance size
        0         1      1.0    2
        3         4      1.0    2
        2         6      2.0    3
        5         7      4.0    3
        8         9      6.0    6
```

Each row is one merge. Indices 0 to 5 are the original points. Every merge creates a new cluster with the next index so the first merge creates cluster 6 and the second creates cluster 7. The third row shows point 2 (value 4) joining cluster 6 at distance 2. This matches the hand worked steps exactly.

### 6.2 Intermediate example

Compare linkage rules on two interleaved half moons. The adjusted Rand index is 1.0 for a perfect match with the true groups and close to 0 for random labels.

```python
from scipy.cluster.hierarchy import linkage, fcluster
from sklearn.datasets import make_moons
from sklearn.metrics import adjusted_rand_score

X, true_labels = make_moons(n_samples=300, noise=0.05, random_state=0)

for method in ["single", "complete", "average", "ward"]:
    merges = linkage(X, method=method)
    labels = fcluster(merges, t=2, criterion="maxclust")
    print(f"{method:8s} linkage: adjusted Rand index = {adjusted_rand_score(true_labels, labels):.2f}")
```

Output:

```text
single   linkage: adjusted Rand index = 1.00
complete linkage: adjusted Rand index = 0.30
average  linkage: adjusted Rand index = 0.43
ward     linkage: adjusted Rand index = 0.24
```

Single linkage follows each curved moon point by point and finds them perfectly. Ward and complete prefer compact round groups so they cut each moon in the wrong place. On round well separated groups the result flips. Ward is usually best and single linkage tends to chain groups together. Pick the linkage that matches the shape you expect.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Biologists use hierarchical clustering to build trees of related species and to group genes with similar expression patterns. The clustered heatmap where rows and columns are reordered by a dendrogram is a standard figure in gene expression papers.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on 45 synthetic customers. It builds a Ward tree with scipy and checks how well the tree preserves distances and cuts it into segments and saves the dendrogram plot.

```python
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from scipy.cluster.hierarchy import linkage, fcluster, dendrogram, cophenet
from scipy.spatial.distance import pdist
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(1)
groups = [(20, 3000, 1.5), (15, 18000, 6.0), (10, 60000, 3.0)]
customers = pd.concat([
    pd.DataFrame({
        "annual_spend": rng.normal(spend, spend * 0.15, size).round(),
        "visits_per_month": rng.normal(visits, 0.8, size).clip(0.5).round(1),
    })
    for size, spend, visits in groups
], ignore_index=True)

scaled = StandardScaler().fit_transform(customers)
merges = linkage(scaled, method="ward")

corr, _ = cophenet(merges, pdist(scaled))
print("Cophenetic correlation:", round(corr, 3))
print("Last 4 merge heights:", merges[-4:, 2].round(2))

customers["segment"] = fcluster(merges, t=3, criterion="maxclust")
print("Clusters when cut at height 5:", len(set(fcluster(merges, t=5, criterion="distance"))))
print(customers.groupby("segment").agg(
    customers=("annual_spend", "size"),
    avg_spend=("annual_spend", "mean"),
    avg_visits=("visits_per_month", "mean"),
).round(1))

plt.figure(figsize=(10, 4))
dendrogram(merges, no_labels=True, color_threshold=5)
plt.ylabel("Ward merge distance")
plt.title("Customer dendrogram")
plt.tight_layout()
plt.savefig("dendrogram.png")
```

Output:

```text
Cophenetic correlation: 0.913
Last 4 merge heights: [1.49 1.99 8.17 9.99]
Clusters when cut at height 5: 3
         customers  avg_spend  avg_visits
segment                                  
1               20     3016.9         1.6
2               10    59671.6         3.0
3               15    17765.2         5.8
```

The last merge heights jump from 1.99 to 8.17. That big gap says three clusters are natural so cutting at height 5 and asking for 3 clusters give the same answer. The three segments match the three groups that were generated.

### 7.2 Code explanation

- linkage(scaled, method='ward') builds the full merge history. Each row is cluster_a and cluster_b and distance and size.
- cophenet compares the tree's merge heights with the original pairwise distances. A value close to 1 means the dendrogram is a faithful summary of the data.
- fcluster with criterion='maxclust' asks for a number of clusters. With criterion='distance' it cuts at a height.
- dendrogram draws the tree. color_threshold=5 colours each branch below height 5 differently so the three clusters stand out.
- Cluster numbers from fcluster start at 1 and have no order.

### 7.3 Best coding practices

- Always scale features before building a dendrogram.
- Plot the dendrogram and look at the gaps in merge height before choosing where to cut.
- Try more than one linkage rule and check the cophenetic correlation.
- Use Ward only with Euclidean distance.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scipy.cluster.hierarchy provides linkage and fcluster and dendrogram and cophenet.
- scikit-learn provides AgglomerativeClustering which fits into pipelines and supports connectivity constraints.
- seaborn's clustermap draws a heatmap with dendrograms on its rows and columns.

### 8.2 Frameworks

Visualization libraries like matplotlib can render dendrograms directly for visual inspection.

### 8.3 Tools

Dendrogram plotting tools help teams visually explore the nested structure before choosing a final cut.

### 8.4 When to use each

Use Hierarchical Clustering when the dataset is small to medium and you want to explore groupings at several levels before choosing a number of clusters. Use K-Means when the data is large and the clusters are roughly round. The next lesson covers DBSCAN a density based approach that also finds noise points.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Does not require choosing the number of clusters in advance.
- Reveals nested structure at every level of detail.
- Deterministic. The same data and linkage always give the same tree.
- Works with any distance metric (except Ward which needs Euclidean).

### 9.2 Drawbacks

- Memory and time grow with the square of the number of points so it does not scale to very large datasets.
- Merges are greedy and can never be undone. One bad early merge stays in the tree.
- Choosing where to cut the dendrogram still requires judgment.
- There is no built in way to assign new points to the clusters.

### 9.3 Trade-offs

Hierarchical Clustering offers rich flexible insight into nested structure. But it trades away the scalability that K-Means provides for very large datasets.

### 9.4 Common mistakes

- Applying it to hundreds of thousands of rows and running out of memory.
- Cutting the dendrogram at an arbitrary height without inspecting the gaps.
- Using Ward linkage with a non Euclidean distance such as cosine.
- Using single linkage on noisy data and getting one giant chained cluster.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features before building a dendrogram.

### 10.2 Optimization techniques

Visualize the dendrogram carefully before choosing a specific cutting height.

### 10.3 Performance recommendations

Reserve Hierarchical Clustering for small to moderately sized datasets given its scalability limitations.

---

## 11. Real Company Usage

### 11.1 Biology and genetics

Hierarchical clustering is a standard tool for gene expression analysis. The 1998 paper by Michael Eisen and colleagues on cluster analysis of genome wide expression patterns made the clustered heatmap with dendrograms a common figure in biology.

### 11.2 SciPy

SciPy's scipy.cluster.hierarchy module is the most widely used Python implementation. It supports single and complete and average and weighted and centroid and median and Ward linkage.

### 11.3 scikit-learn

scikit-learn's AgglomerativeClustering offers the same idea with a fit and predict style interface and connectivity constraints for spatial data such as images.

### 11.4 Production architecture

Hierarchical Clustering is more commonly used as an exploratory step during analysis than as a live service. Teams use it to decide how many segments exist and then train a faster model such as K-Means or a classifier to label new data in production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and visualize a dendrogram for a real dataset then choose a reasonable cutting height.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric features such as a mall customers dataset.
2. Scale the features with StandardScaler.
3. Build trees with ward and average and complete linkage and compare their cophenetic correlation.
4. Plot the dendrogram for the best one and choose a cut inside the largest gap.
5. Profile each cluster with groupby averages and compare the result with K-Means using the same number of clusters.

### 12.3 Production-ready approach

A production-ready approach documents the chosen cutting height and reasoning clearly since this decision often requires human judgment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying Hierarchical Clustering to a dataset far too large for it to handle efficiently.

### 13.2 Debugging techniques

If it runs too slowly or runs out of memory cluster a random sample of a few thousand rows first. If one huge cluster appears try Ward or complete linkage instead of single linkage. If the dendrogram is unreadable use truncate_mode='lastp' in scipy's dendrogram to show only the last merges.

### 13.3 Monitoring

A tree is usually built once during analysis so live monitoring is rarely needed. If you rebuild it on a schedule compare the number of clusters chosen and their sizes with the previous run.

### 13.4 Logging

Log the linkage method and cutting height used to reproduce a specific clustering result later.

### 13.5 Security

Be careful that clusters based on sensitive personal attributes are not used in ways that could be discriminatory.

### 13.6 Cost optimization

Reserve Hierarchical Clustering for smaller datasets to avoid excessive compute and memory costs.

---

## 14. Summary

### 14.1 Key takeaways

- Hierarchical Clustering builds a full tree of nested clusters through repeated merging.
- The linkage rule (single or complete or average or Ward) decides which clusters are closest and changes the result a lot.
- It does not need the number of clusters in advance but it does not scale to very large datasets.

### 14.2 Important points to remember

- Always scale features before building a dendrogram.
- Cut the tree inside the largest gap between merge heights.
- Reserve it for small to moderately sized datasets.

### 14.3 Quick revision

Hierarchical Clustering builds a full tree of nested clusters by repeatedly merging the closest groups revealing structure at every level of detail. The next lesson covers DBSCAN a density-based alternative approach.

