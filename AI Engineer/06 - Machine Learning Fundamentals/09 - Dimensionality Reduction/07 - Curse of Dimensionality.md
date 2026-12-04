# Curse of Dimensionality

*AI Engineer › Machine Learning Fundamentals › Dimensionality Reduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/curse-of-dimensionality

The previous lesson on high dimensional space showed three strange effects. Volume moves to the surface. Random vectors turn nearly orthogonal. Distances bunch together. This final lesson of the Geometry module puts a name on the practical trouble those effects cause for real data and real models. It is called the curse of dimensionality. The phrase was coined by the mathematician Richard Bellman while he worked on dynamic programming and it is now used across statistics and machine learning.

![Data feeling dense in few dimensions compared with becoming sparse as dimensions grow](../images/curse-of-dimensionality/1785841836963-561363622.png)

*This is exactly the curse of dimensionality: as dimensions increase data spreads out and becomes sparse making distances less meaningful.*

---

## 1. Introduction

### 1.1 What is it?

The curse of dimensionality is the group of problems that appear when the number of features grows while the number of data points stays the same. A feature is one column of your data such as age or income or one entry of an embedding. With every extra feature the space the data lives in grows much faster than the data does. Points end up isolated. Distances between them stop telling near from far. Models need far more examples to learn anything reliable.

### 1.2 Why does it exist?

It exists because volume grows exponentially with dimension. Split each feature into 10 ranges. One feature gives 10 cells. Two features give 100 cells. Ten features give 10 billion cells. A dataset of one lakh rows can fill the 2 feature grid many times over but it leaves almost every cell of the 10 feature grid empty. Most points then have no close neighbour at all.

### 1.3 Why should you learn it?

Almost every tool in this course that compares vectors runs into this curse. Nearest neighbour search over embeddings and clustering both rely on distances. The same goes for k nearest neighbour classifiers and outlier detection. Knowing the curse tells you why PCA from the Linear Algebra module is useful and why embedding models stop at a few hundred or a few thousand dimensions. It also explains why the ANN Search Mathematics module later leans on tricks like random projection and quantization.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine looking for a friend somewhere along a 100 metre corridor. You will find them quickly. Now look for them anywhere in a 100 by 100 metre field. Then anywhere inside a 100 metre tall building that is 100 metres wide and deep. Each new direction multiplies the space to search by 100. Ten friends scattered in that building are almost never near each other. Adding features to data has the same spreading out effect.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending startup has 800 past loan applications. The team adds 2,000 new features from phone usage data hoping the default prediction model will improve. Instead the model gets worse. Each applicant is now a point in a 2,000 dimensional space where every other applicant looks roughly equally far away. The few features that actually predict default are drowned by noise features.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding this curse a team keeps adding features on the belief that more information always helps. Past a certain point relative to the number of rows each new weak feature adds more noise than signal. The model then fits accidental patterns in the training data. This is called overfitting and it shows up as good training scores and poor scores on new data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Curse of dimensionality | The group of problems that appear when features grow faster than data |
| Feature | One input column or one entry of a vector |
| Sparsity | Data points spread thin with large empty regions between them |
| Distance concentration | Nearest and farthest distances becoming almost equal so near and far lose meaning |
| Sample complexity | How much data is needed to learn a pattern reliably at a given number of dimensions |
| Overfitting | A model learning noise in the training data instead of the real pattern |

### 3.2 Fundamental principles

As the number of dimensions grows the data needed to cover the space at the same density grows exponentially. Keeping 10 points per unit length along one feature needs 10 points. Keeping that same density across 5 features needs 100,000 points. Real datasets never keep up with this so high dimensional data is almost always sparse.

![Few dimensions making data points feel close but adding more dimensions making data points feel far apart in many dimensions](../images/curse-of-dimensionality/1785745053952-871391621.png)

*This growing sparseness is the mathematical heart of the curse of dimensionality.*

### 3.3 Important components

- Sparsity is the spreading out effect that worsens as dimensions increase.
- Distance concentration is where the usual idea of nearby breaks down because every point is about the same distance away.
- Sample complexity describes how much more data becomes necessary as dimensions grow.
- Irrelevant features add noise to every distance and make it easier for a model to overfit.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Count the features and the rows. Fewer than about 10 rows per feature is a warning sign.
> - Watch for symptoms such as nearest neighbour results that look random or a large gap between training and test scores.
> - Remove features that carry no signal using feature selection or compress them with PCA from the Linear Algebra module.
> - Use cross validation to confirm that the reduced feature set really improves results on held out data.

### 4.2 Internal processing

![Distance-based models stopping working well models needing far more data and overfitting becoming more likely together as practical effects of the curse](../images/curse-of-dimensionality/1785745055437-162399575.png)

*These three practical effects are exactly what makes the curse of dimensionality a genuinely important real-world concern.*

### 4.3 Data flow

When features are added without adding rows the density of the data drops. Every distance is now a sum over more coordinates so random noise from the extra features grows and the signal from the useful features becomes a smaller share of the total. Distance based models then pick neighbours that are close only by accident.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The Geometry module built up the tools for measuring vectors. Euclidean Manhattan and cosine distance came first. Then the idea of a vector space and the odd behaviour of high dimensional space. This lesson closes the module by showing where those measurements stop being trustworthy. The next module moves to Probability starting with the basic probability rules which give the language for the random behaviour seen in this module.

### 5.2 Component interaction

- The curse of dimensionality is the problem that dimensionality reduction tools such as PCA from the Linear Algebra module and feature selection exist to address.
- It explains why the distance measures from this Geometry module become less informative as the number of dimensions grows.
- The ANN Search Mathematics module later in this course uses space partitioning and random projections and quantization partly to keep vector search fast and accurate despite high dimensions.

### 5.3 Scalability considerations

The curse of dimensionality becomes a more serious practical concern as feature counts grow into the hundreds or thousands relative to a limited number of data rows.

### 5.4 Where it fits in production

Production teams commonly track the number of rows per feature and treat a falling value as a signal that feature selection or dimensionality reduction may be needed. Vector search systems also track recall against an exact search because high dimensional effects quietly reduce the quality of approximate results.

---

## 6. Examples

### 6.1 Beginner example

Start by seeing the exponential growth directly. Split each feature into 10 ranges and count the cells a dataset would need to fill.

```python
bins_per_axis = 10
for dim in [1, 2, 3, 5, 10]:
    cells = bins_per_axis ** dim
    print(f"{dim:>2} features -> {cells:,} cells to fill")
#  1 features -> 10 cells to fill
#  2 features -> 100 cells to fill
#  3 features -> 1,000 cells to fill
#  5 features -> 100,000 cells to fill
# 10 features -> 10,000,000,000 cells to fill
```

Each extra feature multiplies the count by 10. This is why data that feels plentiful in a few features becomes sparse once you add more.

### 6.2 Intermediate example

Next measure distance concentration. Place 1,000 random points in the unit cube and compare the nearest and farthest distance from one random query point as the dimension grows.

```python
import numpy as np

rng = np.random.default_rng(0)
for dim in [2, 10, 100, 1000]:
    points = rng.random((1000, dim))
    query = rng.random(dim)
    dists = np.linalg.norm(points - query, axis=1)
    contrast = (dists.max() - dists.min()) / dists.min()
    print(f"{dim:>4} dims  nearest {dists.min():.2f}  farthest {dists.max():.2f}  contrast {contrast:.2f}")
#    2 dims  nearest 0.01  farthest 1.33  contrast 134.62
#   10 dims  nearest 0.47  farthest 2.11  contrast 3.48
#  100 dims  nearest 3.35  farthest 4.65  contrast 0.39
# 1000 dims  nearest 12.17  farthest 13.55  contrast 0.11
```

In 2 dimensions the farthest point is more than 100 times farther than the nearest one. In 1000 dimensions it is only about 11 percent farther. That shrinking contrast is distance concentration in numbers. Finally compare two ways of reducing dimensions before a k nearest neighbour classifier which labels a point by looking at its closest training points. The data has 2 useful features and 1,000 pure noise features.

```python
import numpy as np
from sklearn.neighbors import KNeighborsClassifier
from sklearn.feature_selection import SelectKBest, f_classif
from sklearn.decomposition import PCA
from sklearn.pipeline import make_pipeline
from sklearn.model_selection import cross_val_score

rng = np.random.default_rng(42)
n_samples = 200
y = rng.integers(0, 2, n_samples)
signal = rng.normal(loc=y[:, None] * 2.0, scale=1.0, size=(n_samples, 2))
noise = rng.normal(size=(n_samples, 1000))
X = np.hstack([signal, noise])

models = {
    "raw 1002 features": KNeighborsClassifier(n_neighbors=5),
    "PCA to 10": make_pipeline(PCA(n_components=10), KNeighborsClassifier(n_neighbors=5)),
    "best 2 features": make_pipeline(SelectKBest(f_classif, k=2), KNeighborsClassifier(n_neighbors=5)),
}
for name, model in models.items():
    scores = cross_val_score(model, X, y, cv=5)
    print(f"{name:<18} mean accuracy = {scores.mean():.3f}")
# raw 1002 features  mean accuracy = 0.615
# PCA to 10          mean accuracy = 0.560
# best 2 features    mean accuracy = 0.915
```

The result surprises many people. PCA made things worse here because it keeps the directions with the most variance and ignores the label. Each useful feature has only about twice the variance of a noise feature. With 1,000 noise features and only 200 rows some random mixtures of noise end up with even more variance than the useful features so PCA keeps those instead. SelectKBest scores each feature against the label so it finds the two useful ones and recovers the full accuracy. Reducing dimensions only helps when the method keeps the right information.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Genomics is one of the clearest real world cases of the curse of dimensionality. A typical gene expression study measures around 20,000 genes for only a few hundred patients so there are far more features than rows. Researchers routinely use feature selection and regularisation along with careful cross validation because a model given all 20,000 genes can find patterns that are pure chance.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. Two features genuinely separate two classes. We then add more and more pure noise features and watch a k nearest neighbour classifier get worse. A k nearest neighbour classifier predicts the label of a point from the labels of its closest training points so it depends completely on distances.

```python
import numpy as np
from sklearn.neighbors import KNeighborsClassifier
from sklearn.model_selection import cross_val_score

rng = np.random.default_rng(42)
n_samples = 200
y = rng.integers(0, 2, n_samples)
signal = rng.normal(loc=y[:, None] * 2.0, scale=1.0, size=(n_samples, 2))

for n_noise in [0, 10, 100, 1000]:
    noise = rng.normal(size=(n_samples, n_noise))
    X = np.hstack([signal, noise])
    scores = cross_val_score(KNeighborsClassifier(n_neighbors=5), X, y, cv=5)
    print(f"{X.shape[1]:>4} features: mean accuracy = {scores.mean():.3f}")
#    2 features: mean accuracy = 0.915
#   12 features: mean accuracy = 0.880
#  102 features: mean accuracy = 0.820
# 1002 features: mean accuracy = 0.630
```

### 7.2 Code explanation

- The label decides where the two signal features are centred so a real pattern exists and KNN reaches about 92 percent accuracy with just those two features.
- Each noise feature adds a random amount to every distance. With 1,000 noise features the noise swamps the signal and accuracy falls to about 63 percent which is close to guessing.
- Nothing about the useful features changed. Only the number of dimensions grew and that alone damaged the model.
- cross_val_score trains and tests on 5 different splits so the accuracy is measured on data the model did not see.

### 7.3 Best coding practices

- Watch the number of rows per feature as an early warning sign of dimensionality problems.
- Put feature selection or PCA inside a scikit-learn Pipeline so it is fitted only on the training part of each cross validation split.
- Remember that PCA keeps directions of high variance and not directions that predict the label. Check that it actually helps before relying on it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides both the distance based algorithms affected by this curse and the tools that address it such as SelectKBest and PCA.
- NumPy is useful for quickly experimenting with synthetic high dimensional data as in the examples above.
- FAISS and similar vector search libraries provide compression and approximate search for high dimensional embeddings.

### 8.2 Frameworks

scikit-learn Pipelines can combine dimensionality reduction and modeling steps to directly address the curse within a single consistent workflow.

### 8.3 Tools

Cross validation with `cross_val_score` as used in section 7 shows whether extra features really help on unseen data. It is the most direct way to catch the curse in your own project.

### 8.4 When to use each

Watch for signs of the curse whenever a dataset has many features compared with rows or whenever you rely on distances between high dimensional vectors. Use feature selection when you suspect many features are irrelevant. Use PCA when features are correlated and the useful signal has high variance. Use approximate vector search libraries when you must search millions of embeddings.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding this curse explains why careful feature selection and reduction genuinely matter.
- Awareness of it helps teams avoid the mistake of blindly adding more features.

### 9.2 Drawbacks

- It is a genuine mathematical limitation not something that can simply be engineered away entirely.
- Recognizing it in practice requires careful monitoring rather than a single obvious warning sign.

### 9.3 Trade-offs

More features can add real signal. But beyond a certain point relative to the available data each added weak feature hurts more than it helps. The section 7 example shows this clearly because 10 noise features cost only a few points of accuracy while 1,000 cost almost all of the gain.

### 9.4 Common mistakes

- Assuming more features always means more signal without considering the growing sparsity problem.
- Trusting PCA to fix the problem automatically. In the section 6 example PCA kept noise directions and did worse than raw features.
- Selecting features on the full dataset before cross validation which leaks information and makes results look better than they are.
- Ignoring poor nearest neighbour results that are actually caused by high dimensionality.

---

## 10. Best Practices

### 10.1 Industry standards

A common rule of thumb is to have at least 10 rows per feature for simple models and many more for flexible ones. Treat this as a warning threshold and not a law.

### 10.2 Optimization techniques

Apply feature selection or dimensionality reduction when the feature to row ratio is high. Normalise embeddings and use cosine or inner product search where the embedding model was trained for it.

### 10.3 Performance recommendations

Be especially careful with distance based algorithms such as k nearest neighbours and clustering and outlier detection in high dimensional settings because they depend entirely on distances being meaningful.

---

## 11. Real Company Usage

### 11.1 Google

Google Research released ScaNN in 2020. It is an open source library for searching high dimensional embedding vectors that compresses them with a quantization method designed to keep the inner product ranking accurate.

### 11.2 OpenAI

OpenAI's text-embedding-3 models accept a `dimensions` parameter. It lets you shorten an embedding from its full size to a smaller one such as 256 to save storage and search time with a modest loss of quality.

### 11.3 Meta

Meta released FAISS as an open source library for similarity search over high dimensional vectors. It includes product quantization and inverted file indexes that keep search practical for millions or billions of embeddings.

### 11.4 Netflix

In the Netflix Prize competition the strongest teams used matrix factorisation. It compresses a huge sparse table of users and movies into a small number of hidden factors per user and per movie.

### 11.5 Amazon

Amazon OpenSearch Service includes vector search with approximate nearest neighbour engines such as FAISS and supports vector quantization to reduce memory for high dimensional embeddings.

### 11.6 Microsoft

Microsoft Research developed DiskANN. It is a graph based approximate nearest neighbour method that searches billions of high dimensional vectors using fast SSD storage instead of keeping everything in memory.

### 11.7 Production architecture

Production systems commonly include automated checks for feature-to-row ratio flagging potential dimensionality issues before they silently hurt model performance.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take the section 7 example further. Show the curse on a real or synthetic dataset and fix it with a technique from this course.

### 12.2 Step-by-step implementation

1. Create or load a dataset with many more features than rows such as 200 rows and 1,000 features.
2. Train a k nearest neighbour model and record its cross validated accuracy.
3. Apply SelectKBest and PCA inside a Pipeline and record the accuracy again.
4. Plot accuracy against the number of features kept and explain where it peaks.

### 12.3 Production-ready approach

A production ready approach logs the number of rows and features for every training run and flags a review whenever rows per feature drop below an agreed threshold.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is adding many new features without checking whether the dataset has enough rows to support them. Another is fitting feature selection or PCA on all the data before splitting which hides the problem during evaluation.

### 13.2 Debugging techniques

If a model performs surprisingly poorly after adding features check the feature-to-row ratio for signs of the curse of dimensionality.

### 13.3 Monitoring

Track feature count relative to data volume over time especially as new features get added to a production pipeline.

### 13.4 Logging

Log the feature count and row count used for training each model version making dimensionality issues easier to trace.

### 13.5 Security

High dimensional data has a privacy side. With many features almost every person becomes unique so a record can often be re-identified even after names are removed. Researchers Arvind Narayanan and Vitaly Shmatikov showed this in 2008 by matching anonymised Netflix Prize ratings to public IMDb reviews.

### 13.6 Cost optimization

Addressing the curse of dimensionality early avoids wasted compute spent training models on unnecessarily sparse high-dimensional data.

---

## 14. Summary

### 14.1 Key takeaways

- The curse of dimensionality describes data becoming sparse and harder to model as features increase.
- Distances concentrate in high dimensions so nearest and farthest neighbours become hard to tell apart.
- Distance based algorithms are particularly sensitive to this effect.
- Feature selection and PCA and approximate vector search are the main ways to cope with it.

### 14.2 Important points to remember

- More features do not always mean more useful signal.
- Monitor rows per feature as an early warning sign.
- PCA keeps high variance directions which are not always the useful ones.
- Always measure the effect of reducing features with cross validation.

### 14.3 Quick revision

The curse of dimensionality describes how data becomes sparse and distances lose meaning as features grow. It explains why feature selection and PCA and approximate vector search matter. This closes the Geometry module. The next lesson starts the Probability module with probability rules.

