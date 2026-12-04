# Feature Projection

*AI Engineer › Machine Learning Fundamentals › Dimensionality Reduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/feature-projection

This module covered PCA and SVD and LDA and t-SNE and UMAP one at a time. This last lesson of the module steps back and names the idea they share. Each one maps data from many dimensions to fewer dimensions. That mapping is called a feature projection. The methods differ only in what they try to keep. Seeing them this way makes it much easier to pick the right one. It also helps you recognise projections inside neural networks and embedding systems later in the course.

![Data in its original space projected onto a lower dimensional subspace](../images/feature-projection/1785841834339-591245252.png)

*This is exactly what feature projection means: mapping data into fewer dimensions while keeping its core structure.*

---

## 1. Introduction

### 1.1 What is it?

Feature projection means mapping each data point from a space with many features to a space with fewer features while keeping the structure you care about. In the linear case you choose k directions stored as the columns of a matrix W and compute Z = XW. Each new feature is a weighted sum of the old ones. In the non linear case the mapping can bend and stretch the space. You met the geometry of projecting a vector onto a line or a plane in the projection lesson of the Linear Algebra module.

### 1.2 Why does it exist?

Every method in this module answers the same question with a different goal. PCA keeps the most variance. SVD gives the best low rank approximation of the matrix. LDA keeps class separation. t-SNE and UMAP keep local neighbourhoods. Random projection only tries to keep distances roughly the same and needs no training at all. Choosing a method is really choosing what to keep.

### 1.3 Why should you learn it?

Projections appear everywhere in AI engineering. Attention layers project token vectors into query and key and value spaces. CLIP projects image and text features into one shared space. Vector databases compress embeddings before indexing them. If you understand projection as one idea you can reason about all of these with the same tools.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shadow is a projection of a three dimensional object onto a flat wall. Hold a cricket bat side on and its shadow shows the full length and the handle. Hold it end on and the shadow is just a small blob. The light direction decides what survives in the shadow. Feature projection works the same way. The directions you project onto decide which differences in the data survive and which are lost.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team at an Indian e-commerce company has 768 dimensional product embeddings and three different needs. They want a picture of the catalogue for the merchandising team and smaller vectors to cut vector database costs and features that help a category classifier. No single method is best for all three. UMAP or t-SNE suit the picture. PCA or the embedding model's own shortened vectors suit storage. LDA or the classifier's own learned layer suits category prediction.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this shared view each method feels like a separate trick to memorise and teams pick whatever they used last time. They might put t-SNE output into a model even though it cannot transform new data. Or they might use PCA for a classifier when the variance it keeps has nothing to do with the classes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Feature projection | Mapping data to fewer dimensions while keeping a chosen kind of structure |
| Linear projection | Z = XW. Each new feature is a weighted sum of the original features. PCA and LDA and random projection |
| Orthogonal projection | A linear projection onto orthonormal directions. Applying it twice gives the same result as once |
| Non linear projection | A mapping that can bend space such as t-SNE and UMAP and neural network encoders |
| Out of sample transform | The ability to project new points with a fitted model |
| Random projection | Projecting onto random directions which roughly keeps distances between points |

### 3.2 Fundamental principles

Each projection method optimises its own goal. PCA picks orthonormal directions that maximise variance. LDA picks directions that maximise between class scatter relative to within class scatter. Random projection does not optimise at all. The Johnson Lindenstrauss lemma guarantees that random directions keep all pairwise distances within a chosen error if you use enough of them. The number needed depends on the number of points and not on the original dimension. t-SNE and UMAP optimise the positions of the points themselves so that neighbours match.

![PCA LDA and t-SNE and UMAP all being forms of feature projection](../images/feature-projection/1785744964645-533320998.png)

*This shared identity is exactly the unifying insight this lesson is meant to reveal.*

### 3.3 Important components

- The goal decides what is kept. Variance or class separation or distances or neighbourhoods.
- Linear or non linear decides whether straight line combinations are enough.
- Supervised or unsupervised decides whether labels are used. LDA and supervised UMAP use them.
- Out of sample support decides whether the method can sit in a prediction pipeline. PCA and SVD and LDA and random projection and UMAP have transform. scikit-learn's t-SNE does not.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the goal. A picture for people or features for a model or smaller vectors for storage and search.
> - Decide whether you need to project new data later. If yes rule out methods without a transform.
> - Pick candidates that optimise that goal such as PCA for compression and LDA for class separation and UMAP or t-SNE for pictures.
> - Fit on training data only and project the test data with the fitted object.
> - Measure the goal directly with downstream accuracy or reconstruction error or trustworthiness or distance distortion.

### 4.2 Internal processing

![A three dimensional object cast onto a flat surface producing a two dimensional shadow](../images/feature-projection/1785744966184-29279863.png)

*This shadow analogy captures the essence of what every feature projection technique is fundamentally doing.*

### 4.3 Data flow

For a linear projection a new row is centred if the method centres and then multiplied by W. The result can be mapped back to the original space by multiplying by W transpose. The difference between the original row and this reconstruction is exactly what the projection threw away. For non linear methods the mapping is learned or optimised and there is usually no exact way back.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson closes the Dimensionality Reduction module. The next module is Regression Algorithms. It starts with linear regression which you can view as projecting the target onto the space spanned by the feature columns. The curse of dimensionality lesson in the Geometry module explained why reducing dimensions helps in the first place.

### 5.2 Component interaction

- This lesson ties together PCA and SVD and LDA and t-SNE and UMAP from this module.
- The projection lesson and the random projections lesson in the Statistics and Probability course cover the underlying maths.
- Linear regression in the next module finds the projection of the target onto the feature space.
- Embeddings and attention in the Deep Learning Fundamentals course are learned projections.

### 5.3 Scalability considerations

Linear projections are cheap to apply because they are one matrix multiplication per row. Random projection is the cheapest to fit because it only draws random numbers. PCA needs an SVD. t-SNE and UMAP must build neighbour graphs and run an optimisation so they are the most expensive.

### 5.4 Where it fits in production

In production the projection used inside a model must have a transform and must be saved with the model. Linear methods and UMAP qualify. t-SNE is kept for offline pictures. Embedding providers increasingly offer shortened vectors directly which is a projection you get for free at query time.

---

## 6. Examples

### 6.1 Beginner example

Start with a linear projection by hand. We project 3 dimensional rows onto a single direction and then rebuild them.

```python
import numpy as np

X = np.array([[2.0, 1.0, 0.5], [4.0, 2.1, 0.4], [6.0, 2.9, 0.6], [8.0, 4.2, 0.5]])

w = np.array([2.0, 1.0, 0.0])
w = w / np.linalg.norm(w)
z = X @ w
X_back = np.outer(z, w)

P = np.outer(w, w)
print("1D coordinates:", z.round(2))
print("Rebuilt rows:\n", X_back.round(2))
print("Projection twice equals once:", np.allclose(P @ P, P))
print("Lost information per row:", np.linalg.norm(X - X_back, axis=1).round(2))
# 1D coordinates: [2.24 4.52 6.66 9.03]
# Rebuilt rows:
#  [[2.   1.   0.  ]
#  [4.04 2.02 0.  ]
#  [5.96 2.98 0.  ]
#  [8.08 4.04 0.  ]]
# Projection twice equals once: True
# Lost information per row: [0.5  0.41 0.61 0.53]
```

Each row becomes one number which is its coordinate along w. Rebuilding puts every row back on the line through w so the third feature is lost. Applying the projection matrix twice gives the same result as applying it once which is the defining property of a projection. PCA does exactly this with directions chosen to make the lost part as small as possible on average.

### 6.2 Intermediate example

Next try random projection. It needs no training and still keeps distances close when enough dimensions are used.

```python
import numpy as np
from scipy.spatial.distance import pdist
from sklearn.random_projection import GaussianRandomProjection, johnson_lindenstrauss_min_dim

print("Dims needed for 1,000 points at 20% error:", johnson_lindenstrauss_min_dim(1000, eps=0.2))

rng = np.random.default_rng(0)
X = rng.normal(size=(300, 10000))
for k in [50, 500, 2000]:
    Z = GaussianRandomProjection(n_components=k, random_state=0).fit_transform(X)
    ratio = pdist(Z) / pdist(X)
    print(f"10000 -> {k:>4} dims: distance ratio min {ratio.min():.2f} max {ratio.max():.2f}")
# Dims needed for 1,000 points at 20% error: 1594
# 10000 ->   50 dims: distance ratio min 0.56 max 1.45
# 10000 ->  500 dims: distance ratio min 0.88 max 1.13
# 10000 -> 2000 dims: distance ratio min 0.94 max 1.07
```

With 50 random directions some pairwise distances shrink to 56 percent and others grow to 145 percent. With 500 they stay within about 12 percent and with 2,000 within about 7 percent. The Johnson Lindenstrauss formula asks for 1,594 dimensions for 1,000 points at 20 percent error. That is a worst case guarantee so in practice fewer dimensions often work.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's CLIP model from 2021 has an image encoder and a text encoder whose outputs have different sizes. Each output passes through a learned linear projection into one shared embedding space. Matching images and captions land close together there. This is what makes text to image search and zero shot image classification possible.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that puts four projection methods side by side on the digits dataset. Each projects 64 features to 2. We measure trustworthiness for neighbourhood keeping and the cross validated accuracy of a nearest neighbour classifier in the projected space. Only methods with a transform can be used in that classifier pipeline.

```python
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis
from sklearn.manifold import TSNE, trustworthiness
from sklearn.model_selection import cross_val_score
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.random_projection import GaussianRandomProjection
from sklearn.preprocessing import StandardScaler

X, y = load_digits(return_X_y=True)
X_scaled = StandardScaler().fit_transform(X)

projections = {
    "PCA": PCA(n_components=2, random_state=0),
    "LDA": LinearDiscriminantAnalysis(n_components=2),
    "Random": GaussianRandomProjection(n_components=2, random_state=0),
    "t-SNE": TSNE(n_components=2, random_state=0),
}

print(f"{'method':<8}{'trust':>7}{'KNN acc':>9}  new data")
for name, proj in projections.items():
    emb = proj.fit_transform(X_scaled, y)
    trust = trustworthiness(X_scaled, emb, n_neighbors=10)
    if hasattr(proj, "transform"):
        pipe = make_pipeline(StandardScaler(), proj, KNeighborsClassifier())
        acc = f"{cross_val_score(pipe, X, y, cv=5).mean():.3f}"
        new_data = "yes"
    else:
        acc, new_data = "n/a", "no"
    print(f"{name:<8}{trust:>7.3f}{acc:>9}  {new_data}")
# method    trust  KNN acc  new data
# PCA       0.816    0.512  yes
# LDA       0.765    0.624  yes
# Random    0.645    0.274  yes
# t-SNE     0.986      n/a  no
```

### 7.2 Code explanation

- t-SNE keeps neighbourhoods best with trustworthiness 0.986 but has no transform so it cannot be used for the classifier.
- LDA has the highest accuracy of the methods that do have a transform because it uses labels. Its neighbourhoods are less faithful than PCA because it was not trying to keep them.
- PCA keeps more neighbourhoods than LDA and random projection but its two directions were chosen for variance and not for classes.
- Two random directions lose most of the structure. Random projection needs many more dimensions to work as the previous example showed.
- No method wins on every measure. The best choice depends on the goal.

### 7.3 Best coding practices

- State the goal and measure it directly.
- Fit every projection inside a Pipeline on training data only.
- Check whether the method has transform before planning to use it on new data.
- Compare against using no projection at all.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides PCA and TruncatedSVD and LinearDiscriminantAnalysis and GaussianRandomProjection and SparseRandomProjection and TSNE under one interface.
- umap-learn provides UMAP with the same fit and transform interface.
- PyTorch nn.Linear layers are learned linear projections inside neural networks.

### 8.2 Frameworks

Any projection with transform can be a step in a scikit-learn Pipeline so it is fitted and applied consistently.

### 8.3 Tools

Plot two dimensional projections side by side with the same colouring to compare what each method keeps.

### 8.4 When to use each

Pick the method by goal. PCA or TruncatedSVD for compression. LDA for class separation. Random projection for fast distance keeping at high dimension. t-SNE or UMAP for pictures. The next lesson starts the Regression Algorithms module with linear regression.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One framework explains every method in this module.
- Makes method choice a clear question about what to keep.
- Carries over to attention layers and embedding compression and multimodal models.

### 9.2 Drawbacks

- Every projection to fewer dimensions loses some information.
- No single method is best for every goal.
- Non linear methods are harder to explain and some cannot project new data.

### 9.3 Trade-offs

Projecting gives smaller and often cleaner data in exchange for lost detail. The skill is to lose the detail you do not need. That means choosing the method by its goal and checking the goal with a real measurement.

### 9.4 Common mistakes

- Using t-SNE output as model features.
- Using PCA for a classification task without comparing with LDA or no reduction.
- Fitting a projection on all data before splitting.
- Judging a projection only by how nice its picture looks.

---

## 10. Best Practices

### 10.1 Industry standards

Decide what to keep before choosing a method. Validate with a number that measures that goal.

### 10.2 Optimization techniques

Try at least one linear and one non linear method on unfamiliar data. Try random projection when dimensions are in the thousands and speed matters most.

### 10.3 Performance recommendations

Use linear projections or UMAP inside production pipelines because they have transform. Keep t-SNE for offline analysis.

---

## 11. Real Company Usage

### 11.1 OpenAI CLIP

CLIP uses learned linear projection layers to map image features and text features into one shared embedding space.

### 11.2 OpenAI embeddings

OpenAI's text-embedding-3 models accept a dimensions parameter that returns shorter embeddings. OpenAI linked this to Matryoshka representation learning where training makes the first coordinates carry the most information. Keeping the first k coordinates is then a simple projection.

### 11.3 Google Transformer

The 2017 Google paper Attention Is All You Need defines attention using learned linear projections of each token vector into queries and keys and values. Every modern large language model uses these projections.

### 11.4 Meta FAISS

Meta's FAISS library offers PCA and rotation transforms such as OPQ that project vectors before compressing them for fast search.

### 11.5 Spotify Annoy

Spotify's open source Annoy library builds search trees by splitting the space with random hyperplanes. It relies on the same idea as random projection that random directions keep much of the neighbour structure.

### 11.6 scikit-learn

scikit-learn's random_projection module includes GaussianRandomProjection and SparseRandomProjection and the johnson_lindenstrauss_min_dim helper used in the example above.

### 11.7 Production architecture

A typical production system stores the fitted projection with the model. It records which method and how many dimensions were used and checks that new data is projected with the same object.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare projection methods on one dataset and choose one for a stated goal.

### 12.2 Step-by-step implementation

1. Load the digits or wine dataset and split it.
2. Apply PCA and LDA and random projection and UMAP and t-SNE.
3. Measure trustworthiness for each and classifier accuracy for those with transform.
4. Plot all two dimensional results side by side.
5. Write a short note on which method you would use for a dashboard and for a model and why.

### 12.3 Production-ready approach

A production ready version records the goal and the chosen method and its settings and the measured score next to the saved Pipeline so the choice can be reviewed later.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is refitting a projection on test or live data. The new axes differ so the model receives inputs it was not trained on.

### 13.2 Debugging techniques

If a projection disappoints check whether its goal matches yours. A method that keeps variance will not necessarily keep class separation.

### 13.3 Monitoring

Track reconstruction error for linear projections and distance to the nearest training point for UMAP on incoming data. Rising values mean the projection no longer fits the data.

### 13.4 Logging

Log the method and the number of dimensions and the random seed and the training data version for every fitted projection.

### 13.5 Security

A projection is not anonymisation. Linear projections can often be partly reversed and even embeddings can leak details of the original text. Protect projected data like the raw data.

### 13.6 Cost optimization

Smaller vectors cut storage and search cost in vector databases roughly in proportion to their length. Check retrieval quality after shortening so savings do not hurt results.

---

## 14. Summary

### 14.1 Key takeaways

- Feature projection maps data to fewer dimensions while keeping a chosen kind of structure.
- PCA keeps variance and LDA keeps class separation. Random projection keeps distances and t-SNE and UMAP keep neighbourhoods.
- Only methods with transform can be used on new data in a pipeline.

### 14.2 Important points to remember

- Choose the method by what you need to keep.
- Measure that goal directly.
- Keep t-SNE for pictures and use linear methods or UMAP in pipelines.

### 14.3 Quick revision

Every method in this module is a feature projection that keeps a different kind of structure. Choose by goal and check whether new data must be projected and measure the result. The next lesson starts the Regression Algorithms module with linear regression.

