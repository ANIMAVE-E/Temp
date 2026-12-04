# PCA

*AI Engineer › Machine Learning Fundamentals › Dimensionality Reduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/pca

The Feature Selection module kept some original columns and dropped the rest. This module takes a different route called dimensionality reduction. Instead of choosing columns it builds a small number of new columns that mix all the original ones. PCA is the first and most widely used of these methods. You met the idea in the PCA intuition lesson of the Linear Algebra module. This lesson turns it into a practical machine learning tool.

![High dimensional data compressed into fewer principal components capturing maximum variance](../images/pca/1785841818848-803895839.png)

*This is exactly what PCA does: it finds the directions of greatest variance and compresses data down to just those.*

---

## 1. Introduction

### 1.1 What is it?

Principal Component Analysis or PCA finds new axes for your data. The first axis called the first principal component points in the direction where the data spreads out the most. The second points in the direction of most remaining spread and is at a right angle to the first. And so on. Each component is a weighted mix of the original features. Keeping only the first few components gives a smaller dataset that still holds most of the variation. The new components are uncorrelated with each other.

### 1.2 Why does it exist?

Real datasets often contain features that move together. Height and arm span or monthly income and monthly spend. Such correlated columns carry much of the same information. PCA rotates the data so that this shared information lands in a few components and the leftover small components can be dropped with little loss.

### 1.3 Why should you learn it?

PCA is used to compress features before training and to plot high dimensional data in two dimensions and to remove noise. It is also the usual first step before t-SNE and UMAP later in this module. It underpins ideas you will meet again such as low rank approximation in LoRA fine tuning and dimension reduction for embedding search.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A school report card has marks in maths and physics and chemistry and computer science. A student strong in one of these is usually strong in the others. One number such as a science average captures most of what the four marks tell you. A second number such as maths minus chemistry can capture the smaller pattern that remains. PCA finds such summary numbers automatically and tells you how much of the total variation each one explains.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank has fifty monthly financial features per customer such as average balance and total credit and total debit and many ratios built from them. Many are strongly correlated. Training and storing all fifty is slow and the correlated columns make linear model weights unstable. PCA finds that about ten components keep 95 percent of the variation so the team trains on those ten.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a way to compress correlated features teams either keep every column and pay in training time and unstable models or drop columns by hand and lose information. The curse of dimensionality lesson in the Geometry module showed why too many dimensions also make distances less meaningful.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Principal component | A new axis that is a weighted mix of the original features |
| Loadings | The weights of the original features inside a component. In scikit-learn these are the rows of components_ |
| Explained variance | The variance of the data along a component. It equals an eigenvalue of the covariance matrix |
| Explained variance ratio | The share of the total variance that one component holds |
| Centring | Subtracting the mean of each feature so the data sits around the origin |
| Reconstruction | Mapping the reduced data back to the original space with inverse_transform |

### 3.2 Fundamental principles

Mathematically PCA centres the data and computes its covariance matrix. You met this matrix in the covariance analysis lesson of Module 3. The eigenvectors of that matrix are the principal components and the eigenvalues are their variances. Sorting by eigenvalue gives the order of importance. In practice libraries get the same answer more stably with SVD of the centred data which is the topic of the next lesson.

![Ten original overlapping features being combined mathematically by PCA into a few new independent components](../images/pca/1785744506343-938283840.png)

*This is exactly the transformation PCA performs condensing many overlapping features into fewer cleaner dimensions.*

### 3.3 Important components

- Principal components are the new axes. Each one is a unit length direction in the original feature space.
- The explained variance ratio tells you how much information each component keeps.
- The number of components you keep is the main choice. A common rule is to keep enough to explain 90 to 95 percent of the variance.
- The mean learned during fit is subtracted from every new row before projecting it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Standardise the features when they are in different units. If all features share one unit such as pixel brightness centring alone may be enough.
> - Fit PCA on the training data only.
> - Look at explained_variance_ratio_ and its running total.
> - Choose the number of components or pass a fraction such as 0.95 to keep that share of variance.
> - Transform the training and test data with the same fitted PCA.

### 4.2 Internal processing

![The first component capturing most variation and the second component capturing remaining variation together needing fewer components for most of the signal](../images/pca/1785744507786-886777249.png)

*This is exactly why PCA can dramatically reduce dimensions while still preserving most of the meaningful signal.*

### 4.3 Data flow

Each row is centred using the training mean. It is then multiplied by the matrix of kept components which gives its coordinates on the new axes. Going back with inverse_transform multiplies by the transposed matrix and adds the mean again. The gap between a row and its reconstruction is the information PCA threw away.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson uses PCA as covariance plus eigenvectors. The next lesson covers SVD which is the matrix factorisation that PCA implementations actually run. SVD also works on data that cannot be centred cheaply such as large sparse text matrices.

![This lesson covering PCA built on covariance directly with the next lesson covering SVD the deeper math PCA relies on](../images/pca/1785744509239-268950026.png)

*Understanding PCA first makes the more general mathematical technique covered in the next lesson much easier to follow.*

### 5.2 Component interaction

- PCA builds on the covariance analysis lesson in Module 3 and on eigenvalues and eigenvectors from the Linear Algebra module.
- It needs the feature scaling from Module 5 when features have different units.
- SVD in the next lesson is the computation used under the hood.
- t-SNE and UMAP later in this module are often run on the output of PCA.

### 5.3 Scalability considerations

Exact PCA costs grow with both rows and features. For large data scikit-learn offers svd_solver set to randomized which finds only the top components quickly. IncrementalPCA fits in mini batches when the data does not fit in memory.

### 5.4 Where it fits in production

Save the fitted scaler and PCA together and apply them to every new record. Never refit PCA on serving data because the components and their signs can change and the downstream model would receive different features.

---

## 6. Examples

### 6.1 Beginner example

Start with two strongly correlated features such as height and arm span. PCA should find one direction that holds almost all the variation. The code also checks that PCA gives the same variances as the eigenvalues of the covariance matrix.

```python
import numpy as np
from sklearn.decomposition import PCA

rng = np.random.default_rng(0)
height = rng.normal(170, 8, size=500)
arm_span = height + rng.normal(0, 3, size=500)
X = np.column_stack([height, arm_span])

pca = PCA(n_components=2).fit(X)
print("Directions:\n", pca.components_.round(3))
print("Explained variance ratio:", pca.explained_variance_ratio_.round(3))

Xc = X - X.mean(axis=0)
eigenvalues, eigenvectors = np.linalg.eigh(np.cov(Xc, rowvar=False))
print("Covariance eigenvalues:", eigenvalues[::-1].round(2))
print("PCA explained_variance_:", pca.explained_variance_.round(2))
# Directions:
#  [[ 0.685  0.729]
#  [ 0.729 -0.685]]
# Explained variance ratio: [0.973 0.027]
# Covariance eigenvalues: [136.1    3.84]
# PCA explained_variance_: [136.1    3.84]
```

The first component points along the line where height and arm span grow together and holds 97.3 percent of the variance. The covariance eigenvalues match explained_variance_ exactly. The signs of components are arbitrary so another library might print the first row as negative and that is still the same axis.

### 6.2 Intermediate example

Next see why scaling matters. The wine dataset has a proline feature measured in the hundreds and a hue feature below 2.

```python
from sklearn.datasets import load_wine
from sklearn.decomposition import PCA
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True, as_frame=True)
print("Proline std:", round(X["proline"].std(), 1), " Hue std:", round(X["hue"].std(), 2))

raw = PCA(n_components=2).fit(X)
scaled = PCA(n_components=2).fit(StandardScaler().fit_transform(X))
print("Unscaled PC1 and PC2:", raw.explained_variance_ratio_.round(3))
print("Scaled PC1 and PC2:  ", scaled.explained_variance_ratio_.round(3))
top = abs(raw.components_[0]).argmax()
print("Unscaled PC1 is mostly:", X.columns[top])
# Proline std: 314.9  Hue std: 0.23
# Unscaled PC1 and PC2: [0.998 0.002]
# Scaled PC1 and PC2:   [0.362 0.192]
# Unscaled PC1 is mostly: proline
```

Without scaling the first component is almost entirely proline because its variance is far larger than that of every other feature. PCA then reports 99.8 percent explained variance for a component that ignores twelve of the thirteen features. After standardising the variance is shared across many features and the components become meaningful.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In population genetics PCA is run on genotype data from thousands of people. Novembre and colleagues showed in 2008 that the first two principal components of genetic data from Europeans reproduce a rough map of Europe. Tools such as EIGENSOFT use the top components to correct for ancestry in genome wide association studies.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on the scikit-learn digits dataset. Each image is 8 by 8 pixels so every row has 64 features. We let PCA keep 95 percent of the variance and compare a classifier with and without it.

```python
import numpy as np
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_digits(return_X_y=True)
print("Original shape:", X.shape)

pca = PCA(n_components=0.95).fit(StandardScaler().fit_transform(X))
print("Components for 95% variance:", pca.n_components_)
print("First 5 ratios:", pca.explained_variance_ratio_[:5].round(3))

for name, pipe in [
    ("all 64 pixels", make_pipeline(StandardScaler(), LogisticRegression(max_iter=2000))),
    ("PCA 95%", make_pipeline(StandardScaler(), PCA(n_components=0.95), LogisticRegression(max_iter=2000))),
]:
    print(f"{name:<14} accuracy {cross_val_score(pipe, X, y, cv=5).mean():.3f}")
# Original shape: (1797, 64)
# Components for 95% variance: 40
# First 5 ratios: [0.12  0.096 0.084 0.065 0.049]
# all 64 pixels  accuracy 0.920
# PCA 95%        accuracy 0.912
```

### 7.2 Code explanation

- PCA(n_components=0.95) picks the smallest number of components that explains at least 95 percent of the variance. Here that is 40 of 64.
- The first component alone explains 12 percent. Variance is spread out in image data so many components are needed.
- Accuracy falls only slightly from 0.920 to 0.912 while the input shrinks by more than a third.
- PCA sits inside the pipeline so it is fitted only on the training folds of cross validation.

### 7.3 Best coding practices

- Standardise when features are in different units.
- Fit PCA inside a Pipeline so it never sees test data.
- Choose the number of components from the cumulative explained variance or by cross validating the downstream model.
- Use inverse_transform to check reconstruction error when PCA is used for compression or denoising.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides PCA and IncrementalPCA and KernelPCA for non linear variants.
- NumPy and SciPy provide eigh and svd for computing PCA by hand.
- Meta's FAISS library includes a PCAMatrix transform to shrink embedding vectors before indexing.

### 8.2 Frameworks

A scikit-learn Pipeline can chain StandardScaler and PCA and a model so the same steps run in training and in serving.

### 8.3 Tools

Plot the cumulative explained variance to choose the number of components. A scatter plot of the first two components is a fast first look at any dataset. The PCA visualisation lesson in the Data Cleaning and Data Visualization course covers both plots.

### 8.4 When to use each

Use PCA when you have many correlated numeric features or need a quick two dimensional view. Do not use it when you need to explain individual features or when the useful structure is strongly non linear. The next lesson covers SVD which is the computation behind PCA.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Compresses correlated features into a few uncorrelated components.
- Fast and deterministic apart from the sign of each component.
- Can remove noise by dropping small components and reconstructing.

### 9.2 Drawbacks

- Components are mixes of all features so they are hard to explain to business users.
- Only captures linear structure.
- Ignores the target. The direction with the most variance is not always the one that predicts best.
- Sensitive to feature scale and to outliers.

### 9.3 Trade-offs

PCA gives a compact and uncorrelated set of inputs in exchange for interpretability. It also ignores labels. The curse of dimensionality lesson showed a case where PCA kept noisy high variance directions and threw away the useful signal. LDA later in this module is the supervised alternative.

### 9.4 Common mistakes

- Running PCA on unscaled features in different units.
- Fitting PCA on the full dataset before splitting which leaks test information.
- Keeping too few components without checking downstream accuracy.
- Assuming high explained variance means high predictive power.

---

## 10. Best Practices

### 10.1 Industry standards

Standardise inside a Pipeline and fit on training data only. Report the number of components and the explained variance kept.

### 10.2 Optimization techniques

Pass a fraction such as 0.95 to n_components or tune the number of components with grid search on the final model score. Use the randomized solver for large data.

### 10.3 Performance recommendations

Use PCA when features are many and correlated. Do not apply it blindly to every dataset. Tree models in particular often do better on the original features.

---

## 11. Real Company Usage

### 11.1 MIT Eigenfaces

Turk and Pentland at MIT published Eigenfaces in 1991. They used PCA on face images and recognised faces by comparing their coordinates on the top components. It was one of the first practical face recognition systems.

### 11.2 Population genetics

Novembre and colleagues showed in 2008 that the top two principal components of European genetic data mirror the map of Europe. PCA is now a standard step in genome wide studies.

### 11.3 Meta

Meta's open source FAISS library for vector search includes a PCAMatrix transform. It is used to reduce embedding dimensions before building an index so that search uses less memory.

### 11.4 Finance

Litterman and Scheinkman showed in 1991 that three principal components explain most of the movement in bond yields. They are known as level and slope and curvature and are still used in interest rate risk management.

### 11.5 EIGENSOFT

The EIGENSOFT software from Harvard researchers uses PCA to detect and correct for population structure in genetic association studies.

### 11.6 scikit-learn

scikit-learn's PCA centres the data and then uses SVD. For large inputs it can switch to a randomized SVD algorithm based on the work of Halko and Martinsson and Tropp.

### 11.7 Production architecture

A typical production pipeline stores the scaler and the PCA model and the final model as one artefact. It logs the number of components and the variance kept for every version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use the digits dataset or any dataset with many numeric features. Compress it and measure what you lose.

### 12.2 Step-by-step implementation

1. Load the data and split it into training and test sets.
2. Fit StandardScaler and PCA on the training data and plot the cumulative explained variance.
3. Plot the first two components coloured by label.
4. Train a classifier with 10 and 20 and 40 components and compare test accuracy with the full feature set.
5. Use inverse_transform to rebuild a few digit images from 10 components and look at them.

### 12.3 Production-ready approach

A production ready version saves the full Pipeline with joblib. It logs the number of components and the explained variance and checks that new data has the same columns in the same order before transforming it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fitting a new PCA on new data at prediction time. The new components differ from the training ones so the model receives features it has never seen. Always reuse the fitted object.

### 13.2 Debugging techniques

If PCA results look odd check scaling first. Then look at the loadings of the first component. If one feature dominates it is usually a scale or outlier problem.

### 13.3 Monitoring

Track the reconstruction error of incoming data. A rising error means new data no longer fits the components learned in training which is a simple drift signal.

### 13.4 Logging

Log the number of components and the explained variance ratio and the training data version for every PCA model.

### 13.5 Security

PCA components are not encryption. Original values can be approximately rebuilt from the components with inverse_transform so treat reduced data with the same privacy care as the raw data.

### 13.6 Cost optimization

Fewer input columns make training and prediction cheaper for downstream models. For large data the randomized solver and IncrementalPCA cut the cost of PCA itself.

---

## 14. Summary

### 14.1 Key takeaways

- PCA finds new uncorrelated axes ordered by how much variance they explain.
- Keeping the top components compresses the data while keeping most of the variation.
- Components are eigenvectors of the covariance matrix and are computed with SVD in practice.

### 14.2 Important points to remember

- Standardise when features have different units.
- Choose components from explained variance or downstream accuracy.
- PCA ignores the target and only sees linear structure.

### 14.3 Quick revision

PCA rotates centred data onto new uncorrelated axes ordered by variance and keeps the top few. It compresses correlated features well but ignores labels and needs sensible scaling. The next lesson covers SVD which is the factorisation PCA runs under the hood.

