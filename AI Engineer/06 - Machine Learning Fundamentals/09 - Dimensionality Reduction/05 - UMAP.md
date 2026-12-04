# UMAP

*AI Engineer › Machine Learning Fundamentals › Dimensionality Reduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/umap

The previous lesson covered t-SNE which draws neighbour preserving pictures of high dimensional data. It has two practical limits. It slows down on very large datasets and scikit-learn's version cannot place new points into an existing map. This lesson covers UMAP. It produces similar pictures and is usually faster on large data. It also learns a transform that can map new points.

![High dimensional data reduced to a low dimensional embedding preserving local and global structure quickly](../images/umap/1785841831937-275988892.png)

*This is exactly what UMAP does: it produces a fast low dimensional embedding that preserves both local and some global structure.*

---

## 1. Introduction

### 1.1 What is it?

UMAP stands for Uniform Manifold Approximation and Projection. Leland McInnes and John Healy and James Melville published it in 2018. It builds a weighted graph that connects each point to its nearest neighbours in the original space. It then lays that graph out in two or more dimensions so that connected points stay close and unconnected points are pushed apart. In Python it comes from the umap-learn package which you install with pip install umap-learn and import as umap.

### 1.2 Why does it exist?

UMAP keeps the neighbour preserving idea of t-SNE and fixes two practical problems. It scales well to hundreds of thousands or millions of points. It also offers a transform method so a fitted model can embed new data. Because of the transform it can be used for more than pictures. It can reduce embeddings before clustering for example.

### 1.3 Why should you learn it?

UMAP is now the default visualisation in many single cell biology tools. It is a standard step in embedding based topic modelling libraries such as BERTopic. Many AI engineering teams use it to look at embedding spaces. You need to know how to tune it and when its pictures and features can be trusted.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine making a map of Mumbai's local train network from a list of which stations are directly connected. You do not know the real distances. You only know who is next to whom. You then lay out the stations on paper so connected stations sit close together and unconnected ones sit apart. That is close to what UMAP does with data. It builds a neighbour graph and then draws it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team has 400,000 customer messages turned into 768 dimensional embeddings. They want to see the main themes and later cluster them automatically. A t-SNE run in scikit-learn on this many points is slow and gives no way to add next week's messages to the same map. UMAP lays out all messages in far less time. The fitted reducer can then transform each new week's messages into the same space.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a fast and reusable neighbour preserving method the team would have to sample down to a few thousand messages or rerun everything from scratch every week. The old and new maps would also not line up.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| UMAP | Uniform Manifold Approximation and Projection. A graph based non linear reduction method |
| Manifold | A lower dimensional surface that high dimensional data lies on or near |
| n_neighbors | How many nearest neighbours each point connects to. Small values show local detail and large values show broader structure |
| min_dist | The minimum distance between points in the output. Small values give tight clumps and large values spread points out |
| Local structure | Which points are close neighbours |
| Global structure | How the larger groups sit relative to each other |

### 3.2 Fundamental principles

UMAP first finds the n_neighbors nearest neighbours of every point using a fast approximate search called nearest neighbour descent. It turns these into a graph with edge weights that fall off with distance and then makes the graph symmetric. Next it starts the low dimensional layout from a spectral embedding of the graph and moves points with stochastic gradient descent. Edges pull connected points together and randomly sampled non edges push points apart. The cost it minimises is a cross entropy between the edge weights in the two spaces.

![A t-SNE run on a large dataset being slow versus a UMAP run on the same dataset being much faster together comparing speed](../images/umap/1785744874922-748440043.png)

*This speed advantage is one of the most immediately noticeable practical benefits of choosing UMAP.*

### 3.3 Important components

- n_neighbors trades local detail against global structure. The default is 15.
- min_dist controls how tightly points may pack. The default is 0.1.
- metric sets the distance used for the neighbour graph. Cosine is common for text embeddings.
- n_components can be 2 for plots or 5 to 50 when the output feeds clustering or a model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale numeric features or use cosine distance for embeddings.
> - Start with n_neighbors 15 and min_dist 0.1.
> - Fit UMAP on the training data and keep the fitted reducer.
> - Plot the two dimensional result coloured by a known label.
> - Use transform for new data and validate any downstream use with held out data.

### 4.2 Internal processing

![Local neighbor relationships and some overall global structure too both being preserved by UMAP](../images/umap/1785744876314-435191628.png)

*This dual preservation of both local and global structure is exactly what distinguishes UMAP from t-SNE.*

### 4.3 Data flow

Data goes into a neighbour search. The neighbour graph goes into the layout optimiser. The final coordinates are stored in reducer.embedding_. For new points transform finds their neighbours among the training points and places them near those neighbours in the existing layout without moving the old points.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson closes the run of named dimensionality reduction methods in this module. The next lesson steps back to feature projection which is the common idea behind PCA and SVD and LDA and t-SNE and UMAP.

![This lesson covering specific named techniques covered with the next lesson covering the general idea behind all of them](../images/umap/1785744878018-153725859.png)

*Having covered PCA SVD LDA t-SNE and UMAP individually the next lesson ties them all together conceptually.*

### 5.2 Component interaction

- UMAP serves the same visual purpose as t-SNE from the previous lesson and adds a transform for new data.
- PCA to 50 dimensions before UMAP speeds it up on very wide data.
- UMAP output with 5 to 10 dimensions is often fed to density based clustering such as DBSCAN from the Clustering Algorithms module.
- Feature projection in the next lesson ties together every method in this module.

### 5.3 Scalability considerations

Approximate neighbour search and sampled negative edges let UMAP scale roughly linearly with the number of points. Setting random_state makes results repeatable but forces UMAP to run on one thread. Drop it when speed matters more than exact repeatability. umap-learn compiles its code with Numba the first time it runs so the first call in a session is slower. On small datasets like the digits example below t-SNE and UMAP take similar time. The speed gap shows up at hundreds of thousands of points.

### 5.4 Where it fits in production

UMAP can live in production pipelines because it has a transform. The usual pattern is to fit offline on a large sample and save the reducer. New data is then transformed on a schedule for dashboards or clustering. Refit when the data changes enough that new points no longer fit the old map.

---

## 6. Examples

### 6.1 Beginner example

Start with UMAP on the digits dataset and measure how well it keeps neighbours.

```python
import umap
from sklearn.datasets import load_digits
from sklearn.manifold import trustworthiness

X, y = load_digits(return_X_y=True)

reducer = umap.UMAP(n_neighbors=15, min_dist=0.1, n_components=2, random_state=42)
embedding = reducer.fit_transform(X)

print("Input shape:", X.shape, "-> output shape:", embedding.shape)
print(f"Trustworthiness: {trustworthiness(X, embedding, n_neighbors=10):.3f}")
# Input shape: (1797, 64) -> output shape: (1797, 2)
# Trustworthiness: 0.989
```

Trustworthiness of 0.989 means UMAP keeps local neighbourhoods almost as well as t-SNE did in the previous lesson. You will also see a warning that n_jobs was set to 1 because random_state was given.

### 6.2 Intermediate example

Now use the transform. Fit UMAP on a training split and transform held out digits. Then check how well a nearest neighbour classifier works in the two dimensional space for three values of n_neighbors.

```python
import umap
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier

X, y = load_digits(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=42)

for n_neighbors in [5, 15, 50]:
    reducer = umap.UMAP(n_neighbors=n_neighbors, min_dist=0.1, random_state=42)
    train_2d = reducer.fit_transform(X_train)
    test_2d = reducer.transform(X_test)
    knn = KNeighborsClassifier(n_neighbors=5).fit(train_2d, y_train)
    print(f"n_neighbors {n_neighbors:>2}: KNN accuracy on new points {knn.score(test_2d, y_test):.3f}")
# n_neighbors  5: KNN accuracy on new points 0.982
# n_neighbors 15: KNN accuracy on new points 0.976
# n_neighbors 50: KNN accuracy on new points 0.962
```

New points land in the right regions of the existing map so a classifier on just two UMAP dimensions gets above 96 percent on unseen digits. Smaller n_neighbors gives tighter local groups which helps here. Larger values give a smoother and more global layout. t-SNE in scikit-learn could not do this at all because it has no transform.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Becht and colleagues compared UMAP with t-SNE on large single cell datasets in a 2019 Nature Biotechnology paper and reported that UMAP ran faster and kept cell groups well organised. UMAP is now the default visualisation in popular single cell tools such as Scanpy and Seurat.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that compares UMAP and t-SNE on the same data. It then uses supervised UMAP which also takes the labels during fit and reduces to 10 dimensions for a classifier. The output shown is from umap-learn 0.6 and small differences are possible across versions.

```python
import umap
from sklearn.datasets import load_digits
from sklearn.manifold import TSNE, trustworthiness
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier

X, y = load_digits(return_X_y=True)

tsne_2d = TSNE(n_components=2, random_state=42).fit_transform(X)
umap_2d = umap.UMAP(n_neighbors=15, min_dist=0.1, random_state=42).fit_transform(X)
print(f"t-SNE trustworthiness: {trustworthiness(X, tsne_2d, n_neighbors=10):.3f}")
print(f"UMAP trustworthiness:  {trustworthiness(X, umap_2d, n_neighbors=10):.3f}")

X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=42)
reducer = umap.UMAP(n_components=10, random_state=42).fit(X_train, y=y_train)
train_10d = reducer.embedding_
test_10d = reducer.transform(X_test)

knn = KNeighborsClassifier(n_neighbors=5).fit(train_10d, y_train)
print("Train", X_train.shape, "->", train_10d.shape, " test", X_test.shape, "->", test_10d.shape)
print(f"Supervised UMAP + KNN accuracy on new points: {knn.score(test_10d, y_test):.3f}")
# t-SNE trustworthiness: 0.993
# UMAP trustworthiness:  0.989
# Train (1347, 64) -> (1347, 10)  test (450, 64) -> (450, 10)
# Supervised UMAP + KNN accuracy on new points: 0.982
```

### 7.2 Code explanation

- Both methods keep local neighbourhoods well on this dataset with trustworthiness around 0.99.
- Passing y to fit makes UMAP supervised. It uses the labels to pull same class points together much as LDA does for linear projections.
- reducer.embedding_ holds the training coordinates and transform maps the 450 test digits into the same 10 dimensional space.
- A nearest neighbour classifier on these 10 features reaches 0.982 on unseen digits. As always check such use against a simpler baseline before relying on it.

### 7.3 Best coding practices

- Try n_neighbors values such as 5 and 15 and 50 and min_dist values such as 0.0 and 0.1 and 0.5.
- Use metric set to cosine for text and sentence embeddings.
- Keep the fitted reducer and use transform for new data instead of refitting.
- Compare with t-SNE and PCA on a new dataset before trusting a single picture.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- umap-learn is the reference Python implementation. Install it with pip install umap-learn.
- NVIDIA RAPIDS cuML provides a GPU implementation with a similar interface.
- Matplotlib and seaborn and Plotly for plots and datashader for millions of points.

### 8.2 Frameworks

umap.UMAP follows the scikit-learn estimator interface with fit and transform and fit_transform so it can sit inside a scikit-learn Pipeline.

### 8.3 Tools

Interactive plots with hover text are the best way to explore a UMAP map. Colour by label and by data source and by date to separate real structure from batch effects.

### 8.4 When to use each

Use UMAP for large datasets or when you need to map new points or want a few non linear features for clustering. Use t-SNE when you only need a picture of a moderate dataset. The next lesson covers feature projection.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Usually much faster than t-SNE on large datasets.
- Has a transform so new points can be added to a fitted map.
- Supports many distance metrics and a supervised mode.
- Can output more than three dimensions for clustering and other downstream use.

### 9.2 Drawbacks

- Results depend on n_neighbors and min_dist and the random seed.
- Like t-SNE it distorts distances. Cluster sizes and gaps should not be read literally.
- Global layout is better than t-SNE in many cases but still not reliable. Research by Kobak and Linderman showed much of the difference comes from initialisation.
- Needs an extra package with Numba and it compiles on first use.

### 9.3 Trade-offs

UMAP gives speed and a reusable transform in exchange for more settings to tune and the same distortions that all two dimensional maps suffer. It is a better default than t-SNE for large data but not a guarantee of truthful global structure.

### 9.4 Common mistakes

- Reading distances between clusters in a UMAP plot as real similarities.
- Refitting UMAP every time new data arrives so maps cannot be compared.
- Using UMAP features in a model without comparing against PCA or the raw features.
- Forgetting that setting random_state turns off parallelism.

---

## 10. Best Practices

### 10.1 Industry standards

Fix random_state for reports. Try a small grid of n_neighbors and min_dist. Validate any downstream use on held out data.

### 10.2 Optimization techniques

For very wide data reduce with PCA first. For millions of points use the GPU version in cuML or fit on a sample and transform the rest.

### 10.3 Performance recommendations

Before presenting a UMAP plot check it against t-SNE and PCA on the same data and keep only the conclusions that agree.

---

## 11. Real Company Usage

### 11.1 Original paper

McInnes and Healy and Melville released UMAP and the umap-learn library in 2018. The documentation includes guides on parameters and on what UMAP plots can and cannot show.

### 11.2 Single cell biology

Becht and colleagues showed in 2019 that UMAP handles large single cell datasets well. Scanpy and Seurat now make UMAP their standard plot of cell types.

### 11.3 BERTopic

The BERTopic library for topic modelling embeds documents with a sentence transformer and reduces them with UMAP. It then clusters them with HDBSCAN. This is a common pattern for finding themes in support tickets or reviews.

### 11.4 NVIDIA RAPIDS

NVIDIA's RAPIDS cuML library includes a GPU implementation of UMAP that can process millions of points much faster than the CPU version.

### 11.5 Google

Google's TensorFlow Embedding Projector offers UMAP next to PCA and t-SNE for exploring embeddings in the browser.

### 11.6 A word of caution

Chari and Pachter argued in a 2023 paper titled The specious art of single cell genomics that t-SNE and UMAP plots heavily distort distances. Read UMAP plots as a guide to neighbourhoods and not as a faithful map.

### 11.7 Production architecture

A common setup fits UMAP offline on a large sample of embeddings and saves the reducer. A scheduled job transforms new data and updates a dashboard or feeds a clustering step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Map a set of text embeddings or the digits dataset with UMAP and compare it with t-SNE.

### 12.2 Step-by-step implementation

1. Load a labelled dataset or embed a few thousand sentences with a sentence transformer.
2. Run t-SNE and UMAP and time both with time.perf_counter after one warm up UMAP call.
3. Plot both coloured by label and compute trustworthiness for each.
4. Fit UMAP on 80 percent of the data and transform the remaining 20 percent and check that new points land in the right regions.

### 12.3 Production-ready approach

A production ready version saves the fitted reducer with joblib. It logs n_neighbors and min_dist and metric and the seed and the data sample. It checks the transformed positions of a fixed set of reference points after each refit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing data with very different feature scales so a single large feature decides every neighbour. Scale numeric features or use cosine distance for embeddings.

### 13.2 Debugging techniques

If the map looks like one blob lower n_neighbors or check scaling. If it shows many tiny fragments raise n_neighbors. Colour by data source to rule out batch effects before trusting a split.

### 13.3 Monitoring

When UMAP is used in a scheduled job track how far transformed points sit from their nearest training points. A growing distance means new data no longer fits the fitted map and it is time to refit.

### 13.4 Logging

Log the UMAP version and parameters and seed and the data sample used for each fitted reducer.

### 13.5 Security

Maps of users or patients can expose small identifiable groups. Remove personal details from hover text and share plots only with people who may see the underlying data.

### 13.6 Cost optimization

Fit on a sample and transform the rest. Use PCA first on wide data and the GPU version for very large data.

---

## 14. Summary

### 14.1 Key takeaways

- UMAP builds a nearest neighbour graph and lays it out in fewer dimensions.
- It is usually faster than t-SNE on large data and can transform new points.
- n_neighbors and min_dist are the main settings to tune.

### 14.2 Important points to remember

- Install umap-learn and import umap.
- Do not read cluster sizes or gaps literally.
- Validate UMAP features against simpler baselines before using them in models.

### 14.3 Quick revision

UMAP lays out a nearest neighbour graph in a few dimensions. It keeps local structure like t-SNE but is usually faster on large data and can map new points. It still distorts distances so validate what you conclude from it. The next lesson covers feature projection which is the idea shared by every method in this module.

