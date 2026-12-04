# Spectral Clustering

*AI Engineer › Machine Learning Fundamentals › Clustering Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/spectral-clustering

The previous lesson covered Gaussian Mixture Models which assume every cluster looks like a bell curve. This lesson covers Spectral Clustering. It finds clusters of curved and interlocking shapes by treating the data as a connected graph instead of a cloud of points.

![A similarity graph whose eigenvectors reveal cluster structure grouping points by graph connectivity](../images/spectral-clustering/1785842042173-64907804.png)

*This is what spectral clustering does: it uses the structure of a similarity graph not just raw distances to find clusters.*

---

## 1. Introduction

### 1.1 What is it?

Spectral Clustering treats every data point as a node in a graph. Similar points are joined by weighted edges. The algorithm then looks for a way to cut the graph into groups so that many strong edges stay inside each group and only a few weak edges cross between groups.

The word spectral comes from the spectrum of a matrix which means its set of eigenvalues. The algorithm uses eigenvectors of a matrix built from the graph to place each point at a new position where the clusters become easy to separate. A plain K-Means run on those new positions gives the final labels.

### 1.2 Why does it exist?

K-Means assigns each point to the nearest centre and GMM fits bell shaped blobs. Both draw boundaries that are straight or oval. Two crescent moons or one ring inside another break that assumption because the points of one cluster can be closer to the other cluster's centre than to their own.

Spectral Clustering does not care where the centre of a cluster is. It only asks whether you can walk from one point to another through a chain of close neighbours. Points on the same ring are linked by such a chain even when they sit on opposite sides of the ring.

### 1.3 Why should you learn it?

Spectral Clustering is the standard tool when cluster shapes are curved or nested and the dataset fits in memory. It also teaches a pattern that keeps coming back in AI engineering: turn data into a similarity graph and then use linear algebra on that graph. The same pattern appears in community detection on social networks and in graph based embedding methods.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a WhatsApp contact list. Two people may live in the same building yet never talk. Two others may live in different cities yet message every day. If you want to find friend circles you look at who talks to whom and not at home addresses. Spectral Clustering groups points by their links in the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery team plots delivery points along two curved arterial roads in a city. The points along each road form a long bent strip. K-Means cuts each strip in the middle and mixes the two roads. Spectral Clustering follows each strip end to end and returns one cluster per road.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> DBSCAN can also follow curved shapes but it needs a density radius that works for every cluster and it marks some points as noise. Spectral Clustering gives every point a label and lets you fix the number of clusters. That makes it the right choice when you know how many groups you want and the shapes are not round.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Similarity graph | A graph where each point is a node and edges join similar points |
| Affinity matrix W | An n by n matrix where W[i][j] is the edge weight between points i and j |
| Degree | The sum of all edge weights touching one node |
| Graph Laplacian | The matrix L = D minus W where D is the diagonal matrix of degrees |
| Eigenvector | A direction that a matrix only stretches and does not rotate |
| Graph cut | The total weight of edges removed when the graph is split into groups |
| Normalized cut | A cut score divided by group size so that tiny groups are not favoured |

### 3.2 Fundamental principles

If a graph has k groups with no edges between them then the Laplacian has exactly k eigenvalues equal to zero. Their eigenvectors act like indicator columns that say which group each node belongs to. Real data is never perfectly split so the eigenvalues are only close to zero. The matching eigenvectors are still close to indicators so the points of one cluster land near each other in the new space.

Finding the best normalized cut directly is NP hard. Spectral Clustering solves a relaxed version of the problem with eigenvectors which is fast and works well in practice.

![Treating every point as a graph node connecting similar points with graph edges and cutting the graph into well-connected groups](../images/spectral-clustering/1785747936727-399684597.png)

*This graph-based view is what allows Spectral Clustering to handle shapes that distance-based methods struggle with.*

### 3.3 Important components

- The affinity choice. An RBF kernel exp(minus gamma times squared distance) gives a dense weighted graph. A k nearest neighbour graph keeps only the closest links and gives a sparse graph.
- The normalized Laplacian whose smallest eigenvectors carry the cluster structure.
- The label assignment step. scikit-learn offers kmeans (the default) and discretize and cluster_qr to turn the eigenvector rows into labels.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale the features because similarity is computed from distances.
> - Build the affinity matrix W with an RBF kernel or a k nearest neighbour graph.
> - Compute the degree matrix D and the normalized Laplacian.
> - Take the k eigenvectors with the smallest eigenvalues and stack them as columns of a new n by k matrix.
> - Normalize each row and run K-Means on the rows.
> - Give each original point the label of its row.

### 4.2 Internal processing

![Distance-based methods struggling with curved clusters like two nested rings of points but Spectral Clustering handling them well](../images/spectral-clustering/1785747939143-655930855.png)

*This is the kind of challenging non-round shape that makes Spectral Clustering valuable.*

The heavy step is the eigen decomposition. A dense n by n affinity matrix for 50,000 points has 2.5 billion entries which is about 20 GB in float64. That is why the nearest neighbour affinity is used for larger data. It keeps the matrix sparse and lets sparse solvers such as ARPACK or LOBPCG find only the few eigenvectors that are needed.

### 4.3 Data flow

Scaled features become an affinity matrix. The affinity matrix becomes a Laplacian. The Laplacian gives k eigenvectors which act as new coordinates. K-Means on those coordinates gives the final labels. Note that the model never learns centres in the original feature space so it cannot directly label a new point.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the general graph-based clustering idea. The next lesson covers Agglomerative Clustering the specific most common bottom-up merging algorithm behind Hierarchical Clustering.

![This lesson covering graph-based clustering with the next lesson covering the specific bottom-up merging algorithm](../images/spectral-clustering/1785747940794-617388412.png)

*Having covered a different graph-based approach the next lesson returns to formalize the hierarchical merging idea introduced earlier.*

### 5.2 Component interaction

- K-Means is still used inside Spectral Clustering. It simply runs on the eigenvector coordinates instead of the raw features.
- The eigenvector step uses the same linear algebra as PCA from Module 9. PCA takes eigenvectors of a covariance matrix while Spectral Clustering takes eigenvectors of a graph Laplacian.
- Agglomerative Clustering covered next is another way to handle non round shapes. With single linkage it also follows chains of close points.

### 5.3 Scalability considerations

Time and memory grow roughly with the square of the number of points for a dense affinity. Up to a few thousand points the default RBF affinity is fine. For tens of thousands use affinity set to nearest_neighbors so the graph is sparse. For millions of points teams usually switch to MiniBatch K-Means or HDBSCAN or run Spectral Clustering on a sample.

### 5.4 Where it fits in production

Spectral Clustering is mostly used offline. A team runs it on a fixed dataset such as one image or one snapshot of a user graph and stores the labels. Because scikit-learn's SpectralClustering has no predict method a new point is usually labelled by training a cheap classifier such as k nearest neighbours on the clustered data.

---

## 6. Examples

### 6.1 Beginner example

Two rings one inside the other are the classic case where K-Means fails. The adjusted Rand index (ARI) compares the found labels with the true ones. A score of 1 means a perfect match and a score near 0 means no better than random.

```python
from sklearn.cluster import KMeans, SpectralClustering
from sklearn.datasets import make_circles
from sklearn.metrics import adjusted_rand_score
from sklearn.preprocessing import StandardScaler

X, y_true = make_circles(n_samples=400, factor=0.4, noise=0.05, random_state=0)
X = StandardScaler().fit_transform(X)

kmeans_labels = KMeans(n_clusters=2, n_init=10, random_state=42).fit_predict(X)
spectral = SpectralClustering(
    n_clusters=2,
    affinity="nearest_neighbors",
    n_neighbors=10,
    assign_labels="cluster_qr",
    random_state=42,
)
spectral_labels = spectral.fit_predict(X)

print("K-Means ARI :", round(adjusted_rand_score(y_true, kmeans_labels), 3))
print("Spectral ARI:", round(adjusted_rand_score(y_true, spectral_labels), 3))

# Output:
# K-Means ARI : -0.002
# Spectral ARI: 1.0
```

K-Means draws a straight line through both rings so its ARI is about zero. Spectral Clustering keeps each ring together. You may also see a warning that the graph is not fully connected. Here that is expected because the two rings share no nearest neighbour links which is the easiest possible case.

### 6.2 Intermediate example

This example builds Spectral Clustering by hand on two half moons so you can see every step from the workflow above.

```python
import numpy as np
from sklearn.cluster import KMeans
from sklearn.datasets import make_moons
from sklearn.metrics import adjusted_rand_score
from sklearn.neighbors import kneighbors_graph

X, y_true = make_moons(n_samples=300, noise=0.05, random_state=1)

A = kneighbors_graph(X, n_neighbors=10, include_self=False).toarray()
W = np.maximum(A, A.T)

d = W.sum(axis=1)
D_inv_sqrt = np.diag(1.0 / np.sqrt(d))
L_sym = np.eye(len(X)) - D_inv_sqrt @ W @ D_inv_sqrt

eigenvalues, eigenvectors = np.linalg.eigh(L_sym)
print("Smallest 4 eigenvalues:", np.round(np.abs(eigenvalues[:4]), 4))

U = eigenvectors[:, :2]
U = U / np.linalg.norm(U, axis=1, keepdims=True)

labels = KMeans(n_clusters=2, n_init=10, random_state=42).fit_predict(U)
print("ARI of hand made spectral clustering:", round(adjusted_rand_score(y_true, labels), 3))

raw = KMeans(n_clusters=2, n_init=10, random_state=42).fit_predict(X)
print("ARI of K-Means on raw points:", round(adjusted_rand_score(y_true, raw), 3))

# Output:
# Smallest 4 eigenvalues: [0.     0.0006 0.0028 0.0036]
# ARI of hand made spectral clustering: 1.0
# ARI of K-Means on raw points: 0.241
```

The first eigenvalue is always zero for a connected graph. The second one is also close to zero because only a few weak links join the two moons. K-Means on the two eigenvector columns separates the moons perfectly while K-Means on the raw points cuts across both moons.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Image segmentation was one of the first big uses. Each pixel is a node and edges join nearby pixels with similar colour. The normalized cut method of Shi and Malik (2000) splits the image into regions this way. scikit-learn ships a small demo that segments a photo of Greek coins using the same idea.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small working example. With only six points the default of 10 neighbours is more than the data has and scikit-learn raises a ValueError. Setting n_neighbors to 3 fixes it.

```python
import pandas as pd
from sklearn.cluster import SpectralClustering
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "feature_1": [1, 1.1, 1.2, 8, 8.1, 8.2],
    "feature_2": [1, 1.2, 0.9, 8, 8.2, 7.9]
})

scaler = StandardScaler()
scaled_data = scaler.fit_transform(data)

model = SpectralClustering(
    n_clusters=2,
    affinity="nearest_neighbors",
    n_neighbors=3,
    random_state=42,
)
clusters = model.fit_predict(scaled_data)

print("Cluster assignments:", clusters)

# Output:
# Cluster assignments: [0 0 0 1 1 1]
```

### 7.2 Code explanation

- affinity="nearest_neighbors" builds a sparse graph where each point links to its n_neighbors closest points.
- n_neighbors must be smaller than the number of samples. Three works for six points.
- random_state fixes the random parts of the eigen solver and of the K-Means step so the labels repeat across runs.
- fit_predict builds the graph and computes the eigenvectors and returns the labels in one call. There is no separate predict for new points.

### 7.3 Best coding practices

- Scale features before clustering because the RBF kernel and the neighbour search both use distances.
- Try nearest_neighbors with n_neighbors between 5 and 20 first. It is less sensitive than picking a good gamma for the RBF kernel.
- Check the eigenvalues. A clear jump after the k-th smallest eigenvalue suggests k is a sensible number of clusters.
- Compare results with an external score such as ARI when labels exist or with silhouette when they do not.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides SpectralClustering and the lower level spectral_embedding function.
- SciPy provides sparse eigen solvers such as scipy.sparse.linalg.eigsh which scikit-learn uses internally.
- NetworkX provides graph Laplacians and spectral layouts when your data is already a graph.

### 8.2 Frameworks

A scikit-learn Pipeline can hold StandardScaler and SpectralClustering together and you can call fit_predict on the pipeline. If you already have a similarity matrix from embeddings pass affinity set to precomputed and give that matrix directly.

### 8.3 Tools

Plot the first two or three eigenvector columns as a scatter plot. If the clusters look well separated there the final K-Means step will work. Matplotlib is enough for this check.

### 8.4 When to use each

Use K-Means for round clusters and large data. Use GMM when clusters are oval and you want soft probabilities. Use DBSCAN or HDBSCAN when you also need noise detection. Use Spectral Clustering when shapes are curved or nested and the number of clusters is known. The next lesson covers Agglomerative Clustering which builds a full merge tree from the bottom up.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds curved and nested clusters that K-Means and GMM cannot separate.
- Works with any similarity measure including a precomputed one from text or image embeddings.
- Grounded in graph theory so the result has a clear meaning as an approximate normalized cut.

### 9.2 Drawbacks

- Dense affinity costs grow with the square of the number of points.
- Results depend strongly on gamma or n_neighbors.
- You must choose the number of clusters and there is no built in predict for new data.

### 9.3 Trade-offs

Spectral Clustering gives you flexible cluster shapes. In return you give up the speed of K-Means and the ability to label new points without retraining or an extra classifier.

### 9.4 Common mistakes

- Leaving n_neighbors at its default of 10 on a dataset with fewer than 10 points which raises a ValueError.
- Using the RBF affinity with gamma=1.0 on unscaled data so almost every weight becomes zero or one.
- Running it on hundreds of thousands of points with a dense affinity and running out of memory.

---

## 10. Best Practices

### 10.1 Industry standards

Scale features and start with a sparse nearest neighbour affinity. Record gamma or n_neighbors and the assign_labels method because all of them change the result.

### 10.2 Optimization techniques

Search over n_neighbors and the number of clusters and score each run with silhouette or a stability check across random seeds. Choose the setting that stays stable.

### 10.3 Performance recommendations

Keep the affinity sparse. Try the amg eigen solver when the pyamg package is installed because it can be much faster on large sparse graphs. Sample the data when it does not fit in memory.

---

## 11. Real Company Usage

### 11.1 Image segmentation

Shi and Malik published Normalized Cuts and Image Segmentation in IEEE TPAMI in 2000. It treats pixels as graph nodes and is the root of most graph based segmentation work.

### 11.2 The standard algorithm

Ng and Jordan and Weiss described the normalized eigenvector plus K-Means recipe at NIPS 2001. It is the version most libraries follow and the one built by hand in example 6.2.

### 11.3 Community detection in networks

Network scientists use eigenvectors of graph matrices to find communities in social and citation networks. Mark Newman's 2006 work on modularity eigenvectors is a well known example.

### 11.4 Open source tooling

scikit-learn's SpectralClustering and the long tutorial by Ulrike von Luxburg (2007) are the usual references for engineers who want to apply the method.

### 11.5 Production architecture

A typical setup runs Spectral Clustering as an offline batch job on a sample or a sparse graph. It stores the labels and then trains a light classifier to label new points between batch runs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Cluster two half moons and two nested rings with K-Means and Spectral Clustering and compare the ARI of both methods.

### 12.2 Step-by-step implementation

1. Create data with make_moons and make_circles from sklearn.datasets.
2. Scale the features with StandardScaler.
3. Fit KMeans and SpectralClustering with affinity set to nearest_neighbors.
4. Print the ARI of both and plot the labels side by side.
5. Repeat with n_neighbors set to 5 and 10 and 30 and note when the result breaks.

### 12.3 Production-ready approach

Wrap scaling and clustering in a Pipeline. Save the affinity settings with the labels. Add a k nearest neighbour classifier trained on the labelled data so new points can be assigned without rerunning the eigen decomposition.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is the ValueError Expected n_neighbors <= n_samples_fit on small data. The second is a MemoryError from a dense RBF affinity on large data.

### 13.2 Debugging techniques

Plot the eigenvector coordinates. If the clusters already overlap there no label assignment method can fix it. Change the affinity settings instead. A warning that the graph is not fully connected means some groups share no edges. That is fine when those groups are real clusters.

### 13.3 Monitoring

When the job is rerun on new snapshots track cluster sizes and the ARI between old and new labels on shared points. A sudden drop means the data or the settings have shifted.

### 13.4 Logging

Log the affinity type and gamma or n_neighbors and the number of clusters and assign_labels and random_state for every run.

### 13.5 Security

Be careful that clusters based on sensitive personal attributes are not used in ways that could be discriminatory.

### 13.6 Cost optimization

Use a sparse neighbour graph and compute only the few eigenvectors you need. A sample of a few thousand points is often enough to find the cluster structure.

---

## 14. Summary

### 14.1 Key takeaways

- Spectral Clustering builds a similarity graph and uses eigenvectors of its Laplacian as new coordinates.
- K-Means on those coordinates separates curved and nested clusters.
- Dense affinities cost memory that grows with the square of the data size.

### 14.2 Important points to remember

- Scale features first.
- Keep n_neighbors below the number of samples.
- There is no predict method so plan how new points will be labelled.

### 14.3 Quick revision

Spectral Clustering turns data into a graph and cuts it into well connected groups using Laplacian eigenvectors. It handles curved shapes but is costly on large data. The next lesson covers Agglomerative Clustering and its linkage choices.

