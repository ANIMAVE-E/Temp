# LDA

*AI Engineer › Machine Learning Fundamentals › Dimensionality Reduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/lda

PCA and SVD from the previous two lessons reduce dimensions without ever looking at the labels. That is fine for compression but it can throw away exactly the direction that separates your classes. This lesson covers Linear Discriminant Analysis or LDA. It uses the class labels to find the directions that keep classes apart. Note that LDA here is not Latent Dirichlet Allocation which is a topic model for text that shares the same short name.

![High dimensional labeled data projected to maximize separation between classes](../images/lda/1785841826963-575382120.png)

*This is exactly what LDA does: it finds a projection that keeps different classes as separated as possible.*

---

## 1. Introduction

### 1.1 What is it?

Linear Discriminant Analysis is a supervised linear projection. It looks for directions where the class means are far apart compared with how spread out each class is. Ronald Fisher introduced the two class version in 1936. Projecting onto these directions gives a few new features that are built to separate the classes. The same model can also be used directly as a classifier.

### 1.2 Why does it exist?

The direction with the most variance is not always the useful one. Imagine two classes shaped like long parallel cigars lying side by side. PCA picks the long axis because that is where the data spreads the most. But both classes overlap completely along that axis. The gap between the classes lies along the short axis which PCA ranks last. LDA uses the labels so it finds that short axis.

### 1.3 Why should you learn it?

Whenever you reduce dimensions for a classification task LDA is a strong and cheap baseline. It is also a good classifier on small datasets. It is closely related to logistic regression which you will meet in the Classification Algorithms module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mango trader sorts Alphonso from Kesar mangoes. Both varieties vary a lot in size so size alone does not tell them apart. Skin colour and shape differ a little but consistently between the two. A good sorter learns to ignore the big but useless differences in size and to focus on the small but reliable ones. LDA does the same. It weights features by how well they separate the groups and not by how much they vary.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A payments company wants a compact set of features for a fraud model trained on dozens of transaction signals. PCA's top components mostly capture transaction size which varies hugely across all users and barely differs between fraud and normal payments. LDA finds the single combination of signals that best separates fraud from normal payments.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Unsupervised reduction can quietly discard the weak but consistent signal that a classifier needs. LDA keeps that signal by design because it uses the labels.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Linear Discriminant Analysis | A supervised method that projects data to separate known classes |
| Between class scatter | How far the class means are from the overall mean |
| Within class scatter | How spread out the points are inside each class |
| Fisher criterion | Between class scatter divided by within class scatter. LDA maximises it |
| Discriminant | One of the new directions LDA finds |
| Shrinkage | Regularising the within class covariance so LDA stays stable with few rows |

### 3.2 Fundamental principles

LDA maximises a ratio. The top of the ratio is the spread of the class means. The bottom is the spread inside the classes. A direction scores well only if the classes are far apart along it and each class is tight along it. With C classes the class means live in a space of at most C minus 1 dimensions. So LDA can give at most C minus 1 useful directions and never more than the number of features. A two class problem always gets exactly one direction.

![PCA maximizing overall variance only and LDA maximizing separation between classes both being options when choosing a reduction goal](../images/lda/1785744680212-63952319.png)

*This difference in goal is exactly what separates LDA from the unsupervised techniques covered earlier in this module.*

### 3.3 Important components

- Class labels are required to fit LDA.
- The within class covariance is assumed to be the same for every class. This is the assumption that makes the boundaries straight lines.
- The discriminant directions are ranked by how much class separation they carry.
- The number of components is limited to the smaller of C minus 1 and the number of features.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the data and fit only on the training rows and their labels.
> - Standardise features if you want to read the weights. LDA's projection itself is not affected by rescaling features.
> - Fit LinearDiscriminantAnalysis with n_components at most C minus 1.
> - Transform training and test data into the new discriminant space.
> - Train a classifier on the new features or use LDA's own predict method.

### 4.2 Internal processing

![Original features plus class labels finding directions that best separate the classes producing new class-aware components](../images/lda/1785744681955-605614709.png)

*This is exactly how LDA leverages the target information that PCA and SVD never use.*

### 4.3 Data flow

LDA computes each class mean and the pooled within class covariance from the training rows. It then solves for the directions that best separate the means relative to that covariance. New rows are multiplied by these directions to get their discriminant coordinates. For prediction LDA picks the class whose mean is closest in this space after accounting for class priors.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

LDA is linear and supervised. The next lesson covers t-SNE which is non linear and unsupervised and built mainly for drawing high dimensional data in two dimensions.

![This lesson covering linear supervised reduction with the next lesson covering non-linear reduction for visualization](../images/lda/1785744683698-212033360.png)

*LDA remains a linear technique. The next lesson introduces a genuinely non-linear approach built for a different purpose.*

### 5.2 Component interaction

- LDA is the supervised counterpart of PCA and SVD from earlier in this module.
- It connects to the Classification Algorithms module in Module 11 where logistic regression solves a similar problem.
- Gaussian naive Bayes in the same Classification Algorithms module also models each class with a Gaussian but treats features as independent.
- t-SNE in the next lesson is for visual exploration rather than for building model features.

### 5.3 Scalability considerations

Fitting LDA needs one pass to compute class means and a covariance matrix plus a small eigen problem so it is fast even with many rows. With many features and few rows the covariance estimate becomes unstable. Use solver lsqr or eigen with shrinkage set to auto in that case.

### 5.4 Where it fits in production

Save the fitted LDA and any scaler together and apply them to new rows. Retrain when the class balance or the meaning of classes changes because both the means and the priors are learned from training data.

---

## 6. Examples

### 6.1 Beginner example

Here is the parallel cigars case from section 1. Two classes are stretched along a diagonal but separated across it. We project each to one dimension and measure separation as the gap between class means divided by the spread inside each class.

```python
import numpy as np
from sklearn.decomposition import PCA
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis

rng = np.random.default_rng(0)
n = 200
y = np.repeat([0, 1], n)
spread = rng.normal(0, 5, size=2 * n)
gap = rng.normal(0, 0.5, size=2 * n) + np.where(y == 1, 1.5, -1.5)
X = np.column_stack([spread + gap, spread - gap])

def separation(z):
    a, b = z[y == 0], z[y == 1]
    return abs(a.mean() - b.mean()) / np.sqrt((a.var() + b.var()) / 2)

pca_1d = PCA(n_components=1).fit_transform(X).ravel()
lda_1d = LinearDiscriminantAnalysis(n_components=1).fit_transform(X, y).ravel()
print(f"PCA 1D separation: {separation(pca_1d):.2f}")
print(f"LDA 1D separation: {separation(lda_1d):.2f}")
# PCA 1D separation: 0.11
# LDA 1D separation: 5.96
```

PCA chose the long diagonal where the data varies most. Along it the two classes overlap almost completely and the separation score is 0.11. LDA chose the short direction across the gap and the classes sit about six standard deviations apart.

### 6.2 Intermediate example

Next compare PCA and LDA on the wine dataset which has 13 features and 3 classes. Both reduce to 2 dimensions and a nearest neighbour classifier is trained on the result. The last lines show the component limit.

```python
from sklearn.datasets import load_wine
from sklearn.decomposition import PCA
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis
from sklearn.model_selection import cross_val_score
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True)
print("Shape:", X.shape, " classes:", len(set(y)))

for name, reducer in [("PCA to 2", PCA(n_components=2)), ("LDA to 2", LinearDiscriminantAnalysis(n_components=2))]:
    pipe = make_pipeline(StandardScaler(), reducer, KNeighborsClassifier(n_neighbors=5))
    print(f"{name}  accuracy {cross_val_score(pipe, X, y, cv=5).mean():.3f}")

try:
    LinearDiscriminantAnalysis(n_components=3).fit(X, y)
except ValueError as err:
    print("Error:", err)
# Shape: (178, 13)  classes: 3
# PCA to 2  accuracy 0.966
# LDA to 2  accuracy 0.989
# Error: n_components cannot be larger than min(n_features, n_classes - 1).
```

LDA's two components give higher accuracy than PCA's because they were chosen to separate the three cultivars. Asking for 3 components fails because 3 classes allow at most 2.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 1968 Edward Altman built the Z score for predicting company bankruptcy using multiple discriminant analysis on five financial ratios. It is a weighted sum of ratios such as working capital to total assets and it is still taught and used in credit analysis today.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on the wine dataset. It reduces the 13 features to 2 discriminants inside a pipeline and trains a logistic regression on them. It also uses LDA directly as a classifier.

```python
from sklearn.datasets import load_wine
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=42)

pipe = make_pipeline(
    StandardScaler(),
    LinearDiscriminantAnalysis(n_components=2),
    LogisticRegression(max_iter=1000),
)
pipe.fit(X_train, y_train)
lda = pipe[1]

print("Train shape:", X_train.shape, "-> projected", pipe[:2].transform(X_train).shape)
print("Explained variance ratio:", lda.explained_variance_ratio_.round(3))
print(f"Reduce then classify accuracy: {pipe.score(X_test, y_test):.3f}")

direct = make_pipeline(StandardScaler(), LinearDiscriminantAnalysis()).fit(X_train, y_train)
print(f"LDA as the classifier accuracy: {direct.score(X_test, y_test):.3f}")
# Train shape: (133, 13) -> projected (133, 2)
# Explained variance ratio: [0.686 0.314]
# Reduce then classify accuracy: 0.978
# LDA as the classifier accuracy: 0.956
```

### 7.2 Code explanation

- fit needs both X and y because LDA is supervised.
- n_components=2 is the maximum for 3 classes.
- explained_variance_ratio_ for LDA is the share of class separation each discriminant carries. The first holds about 69 percent.
- Reducing 13 features to 2 discriminants and then classifying reached 0.978 accuracy on the test set. LDA used directly as the classifier reached 0.956. On a test set of only 45 rows that gap is a single row so treat the two as similar.

### 7.3 Best coding practices

- Use LDA when you have labels and want a compact set of features that separate classes.
- Never ask for more than C minus 1 components.
- Use shrinkage when features are many compared with rows.
- Fit inside a Pipeline so the labels of test rows are never used.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides LinearDiscriminantAnalysis with svd and lsqr and eigen solvers.
- scikit-learn also provides QuadraticDiscriminantAnalysis which lets each class have its own covariance.
- NumPy and SciPy provide the linear algebra underneath.

### 8.2 Frameworks

A scikit-learn Pipeline can chain a scaler and LDA and a classifier. Because LDA needs labels the pipeline passes y to it automatically during fit.

### 8.3 Tools

A scatter plot of the first two discriminants coloured by class shows at a glance whether the classes are separable with straight lines.

### 8.4 When to use each

Use LDA for labelled problems when you want few features that separate classes. Use PCA when you have no labels. The next lesson covers t-SNE for visual exploration.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Uses the labels so it keeps the directions that matter for classification.
- Works both as dimensionality reduction and as a classifier.
- Fast and with few settings to tune.

### 9.2 Drawbacks

- Needs labelled data.
- Gives at most C minus 1 components which is just one for binary problems.
- Assumes Gaussian classes with a shared covariance and linear boundaries.
- Can overfit when features are many and rows are few unless shrinkage is used.

### 9.3 Trade-offs

LDA gains class separation by using labels. In return it needs labels and gives very few components and assumes classes are roughly Gaussian with the same shape. If the boundaries are curved or classes have very different shapes LDA will underperform.

### 9.4 Common mistakes

- Confusing Linear Discriminant Analysis with Latent Dirichlet Allocation when searching for documentation.
- Asking for more components than C minus 1.
- Fitting LDA on all data before cross validation which leaks labels and inflates scores.
- Using plain LDA with more features than rows instead of the shrinkage version.

---

## 10. Best Practices

### 10.1 Industry standards

Fit LDA inside a Pipeline with cross validation and compare it with PCA and with no reduction on the same splits.

### 10.2 Optimization techniques

Try solver lsqr with shrinkage set to auto when data is wide. If classes clearly have different spreads try QuadraticDiscriminantAnalysis.

### 10.3 Performance recommendations

Plan for the component limit. A binary problem gets one discriminant so LDA is a very strong compression there but it cannot give you a two dimensional view of a two class problem.

---

## 11. Real Company Usage

### 11.1 Fisher's iris study

Ronald Fisher introduced the linear discriminant in his 1936 paper on the iris flower measurements. The same iris dataset ships with scikit-learn today.

### 11.2 Fisherfaces

Belhumeur and Hespanha and Kriegman at Yale published Fisherfaces in 1997. They applied PCA and then LDA to face images and showed better recognition under changing lighting than the PCA only Eigenfaces method.

### 11.3 Altman Z score

Edward Altman's 1968 bankruptcy model used multiple discriminant analysis on financial ratios. Versions of the Z score are still used by credit analysts.

### 11.4 Kaldi speech recognition

The open source Kaldi speech recognition toolkit has standard training recipes that apply an LDA transform to stacked acoustic feature frames to reduce their dimension before acoustic modelling.

### 11.5 Brain computer interfaces

LDA is one of the most common classifiers in EEG based brain computer interfaces such as P300 spellers. Shrinkage LDA is popular there because recordings give few trials and many channels.

### 11.6 scikit-learn

scikit-learn's LinearDiscriminantAnalysis supports Ledoit Wolf shrinkage through shrinkage set to auto. It makes LDA usable when features are many compared with rows.

### 11.7 Production architecture

When LDA is used in production it is usually a small transform inside a larger pipeline. The fitted object and its class priors are versioned with the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use the wine or digits dataset from scikit-learn and compare supervised and unsupervised reduction.

### 12.2 Step-by-step implementation

1. Load a labelled dataset and split it into training and test sets.
2. Reduce to 2 dimensions with PCA and with LDA and plot both coloured by class.
3. Train the same classifier on each reduced version and on the full features and compare cross validated accuracy.
4. Repeat with only 30 training rows using plain LDA and shrinkage LDA and compare.

### 12.3 Production-ready approach

A production ready version saves the Pipeline with joblib. It logs the number of components and the class priors and checks that every class seen in training still appears in new labelled data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common surprise is a ValueError about n_components. It means you asked for more than the smaller of C minus 1 and the number of features.

### 13.2 Debugging techniques

If LDA scores look too good check for leakage. LDA was perhaps fitted on all rows before splitting. If scores are poor check whether classes have very different spreads or curved boundaries and try QDA or a non linear model.

### 13.3 Monitoring

Monitor class balance in new data. LDA uses class priors learned from training so a big shift in balance changes its predictions.

### 13.4 Logging

Log the solver and the shrinkage value and the number of components and the class priors for every model version.

### 13.5 Security

Because LDA directions are built from labels they can encode sensitive attributes if those correlate with the classes. Review the weights for proxies of protected attributes before deployment.

### 13.6 Cost optimization

LDA is cheap to fit and to apply. It is often a good first model before trying heavier classifiers.

---

## 14. Summary

### 14.1 Key takeaways

- LDA finds directions that maximise between class scatter relative to within class scatter.
- It needs labels and gives at most C minus 1 components.
- It can beat PCA for classification because it keeps the directions that separate classes.

### 14.2 Important points to remember

- Linear Discriminant Analysis is not Latent Dirichlet Allocation.
- Use shrinkage when features are many and rows are few.
- Fit inside a Pipeline to avoid label leakage.

### 14.3 Quick revision

LDA uses class labels to project data onto the few directions that best separate the classes relative to their spread. It gives at most one fewer component than the number of classes. The next lesson covers t-SNE which is a non linear method for visualising high dimensional data.

