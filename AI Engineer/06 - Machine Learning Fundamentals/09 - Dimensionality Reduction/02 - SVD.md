# SVD

*AI Engineer › Machine Learning Fundamentals › Dimensionality Reduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/svd

The previous lesson described PCA as the eigenvectors of a covariance matrix. Real PCA code rarely builds that matrix. It runs Singular Value Decomposition on the centred data instead. You met SVD as pure maths in the Linear Algebra module. This lesson shows how it is used as a machine learning tool for dimensionality reduction and text and recommendations.

![An original matrix decomposed into U sigma and V transpose](../images/svd/1785841821130-327276013.png)

*This is exactly what singular value decomposition does: it breaks a matrix down into three simpler matrices.*

---

## 1. Introduction

### 1.1 What is it?

Singular Value Decomposition writes any matrix X with n rows and p columns as U times Sigma times V transpose. V transpose holds orthonormal directions in feature space. Sigma is a diagonal matrix of non negative singular values sorted from largest to smallest. U holds the coordinates of each row along those directions scaled to unit length. Multiplying the three back together rebuilds X exactly. Keeping only the top k singular values and their columns gives the best possible rank k approximation of X.

### 1.2 Why does it exist?

Many data matrices have hidden structure. A ratings table where users who like one action film tend to like other action films is close to low rank. So is a document by word table where words about cricket appear together. SVD finds this structure for any matrix of any shape. It needs no square matrix and no covariance matrix and it is numerically stable.

### 1.3 Why should you learn it?

SVD is behind PCA and latent semantic analysis for text and classic matrix factorisation for recommendations. It is also behind low rank compression of neural network weights. The LoRA lessons in the Fine Tuning course build on the same low rank idea. Knowing what the singular values tell you helps in all of these places.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a big Spotify style table of listeners and songs. It looks like millions of separate numbers. In truth most of it can be explained by a few hidden tastes such as Bollywood or indie or Punjabi pop. Each listener has some amount of each taste and each song carries some amount of each. SVD discovers these hidden tastes from the table alone and ranks them by how much of the table each one explains.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A streaming platform has a huge matrix of users and shows filled with ratings or watch time. It wants to recommend shows without anyone labelling genres by hand. A low rank factorisation of this matrix gives every user and every show a short vector of hidden factors. Users are recommended shows whose factor vector matches theirs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a factorisation like SVD every user would have to be compared with every show using raw rows of thousands of numbers. That is slow and noisy. Compressing the matrix into a few strong factors keeps the main pattern and drops much of the noise.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Singular values | The diagonal entries of Sigma. Each one measures how much of the matrix its pattern explains |
| Left singular vectors U | Coordinates of each row along the patterns |
| Right singular vectors V | The patterns themselves as directions in feature space |
| Rank k approximation | The matrix rebuilt from only the top k singular values and vectors |
| Truncated SVD | Computing only the top k singular values and vectors instead of all of them |
| Latent semantic analysis | Truncated SVD applied to a document by term matrix |

### 3.2 Fundamental principles

The key result is the Eckart Young theorem. If you keep the top k singular values the rebuilt matrix is the closest rank k matrix to the original. The size of the error is the square root of the sum of the squared singular values you dropped. So the singular values tell you exactly how much you lose by truncating. If you centre the columns first the squared singular values divided by n minus 1 are the PCA variances. That is how PCA is computed.

![An original data matrix being broken into three simpler matrices then multiplied back to reconstruct the original](../images/svd/1785744598117-143634142.png)

*This decompose-and-reconstruct process is exactly what makes SVD such a powerful flexible mathematical tool.*

### 3.3 Important components

- U and Sigma and V transpose are the three factors of the decomposition.
- Singular values rank the patterns. A fast drop after the first few means the data is close to low rank.
- Truncation keeps the top k patterns and gives a compressed version of the data.
- Centring or not centring decides whether the result matches PCA.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Arrange the data as a matrix with one row per item such as a user or a document.
> - Decide whether to centre it. Centre for PCA. Do not centre large sparse matrices because centring makes them dense.
> - Compute the top k singular values and vectors with TruncatedSVD or randomized_svd.
> - Look at how fast the singular values fall to choose k.
> - Use the reduced coordinates as features or the rebuilt matrix as a smoothed approximation.

### 4.2 Internal processing

![SVD powering PCA SVD powering recommendation systems and SVD powering image compression together showing SVD is more general purpose](../images/svd/1785744599683-874671569.png)

*This wide range of applications is exactly why SVD is considered such a foundational general-purpose technique.*

### 4.3 Data flow

The data matrix goes into the SVD solver. Out comes a small set of directions and strengths. Each row is then represented by its k coordinates along those directions. For new rows TruncatedSVD multiplies them by the stored directions which gives the same kind of coordinates without recomputing the decomposition.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

SVD and PCA reduce dimensions without looking at the target label. The next lesson covers LDA which uses the class labels to find directions that separate the classes.

![This lesson covering general-purpose unsupervised reduction with the next lesson covering reduction that uses the target labels](../images/svd/1785744601209-190687751.png)

*SVD and PCA work without ever looking at the target. The next lesson introduces a technique that deliberately does use it.*

### 5.2 Component interaction

- SVD of centred data is how PCA from the previous lesson is computed.
- The singular value decomposition lesson in the Linear Algebra module covers the theory used here.
- Low rank factorisation is the base of classic recommendation methods and of LoRA in the Fine Tuning course.
- LDA in the next lesson is a supervised alternative that uses labels.

### 5.3 Scalability considerations

A full SVD of an n by p matrix costs roughly n times p times the smaller of n and p operations. That is too slow for big data. Randomized SVD and the ARPACK solver compute only the top k components and are much faster. scikit-learn's TruncatedSVD uses the randomized method by default.

### 5.4 Where it fits in production

Save the fitted TruncatedSVD and its preprocessing such as the TF IDF vectoriser. New documents or users are transformed with the stored components. Refit on a schedule when the vocabulary or catalogue changes a lot.

---

## 6. Examples

### 6.1 Beginner example

Here is a tiny ratings matrix. Three users like the first three films and two users like the last two. SVD should find two main patterns.

```python
import numpy as np

ratings = np.array([
    [5, 5, 4, 1, 1],
    [4, 5, 5, 1, 2],
    [5, 4, 5, 2, 1],
    [1, 1, 2, 5, 4],
    [2, 1, 1, 4, 5],
], dtype=float)

U, s, Vt = np.linalg.svd(ratings, full_matrices=False)
print("Shapes:", U.shape, s.shape, Vt.shape)
print("Singular values:", s.round(2))
print("Exact rebuild:", np.allclose(U @ np.diag(s) @ Vt, ratings))

for k in [1, 2]:
    approx = U[:, :k] @ np.diag(s[:k]) @ Vt[:k, :]
    error = np.linalg.norm(ratings - approx)
    print(f"rank {k}: error {error:.2f}  dropped singular values give {np.sqrt((s[k:] ** 2).sum()):.2f}")
print("Rank 2 copy:\n", (U[:, :2] @ np.diag(s[:2]) @ Vt[:2, :]).round(1))
# Shapes: (5, 5) (5,) (5, 5)
# Singular values: [15.62  7.43  1.65  1.34  0.65]
# Exact rebuild: True
# rank 1: error 7.75  dropped singular values give 7.75
# rank 2: error 2.22  dropped singular values give 2.22
# Rank 2 copy:
#  [[4.7 4.7 4.6 1.  1. ]
#  [4.7 4.7 4.7 1.5 1.5]
#  [4.7 4.6 4.7 1.5 1.5]
#  [1.5 1.  1.5 4.5 4.5]
#  [1.5 1.  1.5 4.5 4.5]]
```

The first two singular values are much larger than the rest so a rank 2 matrix captures nearly everything. The rebuilt matrix keeps the two taste groups and smooths out small differences. The error of each approximation matches the Eckart Young formula exactly.

### 6.2 Intermediate example

SVD on a document by word matrix is called latent semantic analysis. It groups words that appear together into concepts. TruncatedSVD works directly on the sparse matrix from TfidfVectorizer.

```python
from sklearn.decomposition import TruncatedSVD
from sklearn.feature_extraction.text import TfidfVectorizer

docs = [
    "virat kohli scored a century in the test match",
    "the bowler took five wickets in the match",
    "rohit sharma hit a six to win the match",
    "add turmeric and garam masala to the dal",
    "the paneer curry needs garam masala",
    "fry the onions with masala for the dal",
]

tfidf = TfidfVectorizer(stop_words="english")
X = tfidf.fit_transform(docs)
print("Sparse matrix:", X.shape, "with", X.nnz, "non zero values")

svd = TruncatedSVD(n_components=2, random_state=0)
topics = svd.fit_transform(X).round(2) + 0.0
terms = tfidf.get_feature_names_out()
for i, row in enumerate(svd.components_):
    top = row.argsort()[::-1][:3]
    print(f"Concept {i}:", [terms[j] for j in top])
for doc, (a, b) in zip(docs, topics):
    print(f"{a:5.2f} {b:5.2f}  {doc}")
# Sparse matrix: (6, 23) with 29 non zero values
# Concept 0: ['masala', 'dal', 'garam']
# Concept 1: ['match', 'took', 'wickets']
#  0.00  0.61  virat kohli scored a century in the test match
#  0.00  0.66  the bowler took five wickets in the match
#  0.00  0.64  rohit sharma hit a six to win the match
#  0.80  0.00  add turmeric and garam masala to the dal
#  0.63  0.00  the paneer curry needs garam masala
#  0.68  0.00  fry the onions with masala for the dal
```

Without any labels SVD separated cricket from cooking. The paneer curry sentence shares only the words garam and masala with the other cooking sentences yet SVD still places it in the cooking concept through them. With six documents this is a toy. On thousands of documents the same method finds many topics.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> During the Netflix Prize from 2006 to 2009 low rank matrix factorisation became one of the strongest methods for predicting ratings. A blog post by Simon Funk popularised an SVD style method that learns user and film factors with gradient descent on only the known ratings. In 2012 Netflix wrote that it had put a version of this factorisation into production.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that ties SVD to PCA on the digits dataset. It confirms that PCA directions equal the SVD of the centred data. It then shows what TruncatedSVD does when the data is not centred.

```python
import numpy as np
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA, TruncatedSVD

X, _ = load_digits(return_X_y=True)
Xc = X - X.mean(axis=0)

U, s, Vt = np.linalg.svd(Xc, full_matrices=False)
pca = PCA(n_components=5).fit(X)

same_directions = np.allclose(np.abs(Vt[:5]), np.abs(pca.components_), atol=1e-6)
print("PCA directions equal SVD of centred data:", same_directions)
print("Variance from singular values:", (s[:3] ** 2 / (len(X) - 1)).round(2))
print("PCA explained_variance_:      ", pca.explained_variance_[:3].round(2))

raw_svd = TruncatedSVD(n_components=5, random_state=0).fit(X)
mean_direction = X.mean(axis=0) / np.linalg.norm(X.mean(axis=0))
cosine = abs(raw_svd.components_[0] @ mean_direction)
print(f"Uncentred SVD first direction vs mean direction: {cosine:.3f}")
# PCA directions equal SVD of centred data: True
# Variance from singular values: [179.01 163.72 141.79]
# PCA explained_variance_:       [179.01 163.72 141.79]
# Uncentred SVD first direction vs mean direction: 1.000
```

### 7.2 Code explanation

- The right singular vectors of the centred data match pca.components_ up to sign. So PCA is SVD of centred data.
- Squared singular values divided by n minus 1 equal PCA's explained_variance_.
- TruncatedSVD does not centre the data. On non negative data such as pixels its first direction is almost exactly the mean direction of the data. That is why its first component mostly measures overall brightness and not a real pattern of variation.
- Use PCA for dense data you can centre and TruncatedSVD for sparse data such as text where centring would make the matrix dense.

### 7.3 Best coding practices

- Use TruncatedSVD for large sparse matrices like TF IDF or one hot features.
- Use PCA for dense numeric data.
- Choose k by looking at how fast the singular values fall or by the downstream score.
- Set random_state for reproducible results with the randomized solver.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy and SciPy provide numpy.linalg.svd and scipy.sparse.linalg.svds.
- scikit-learn provides TruncatedSVD and sklearn.utils.extmath.randomized_svd.
- PyTorch provides torch.linalg.svd and torch.svd_lowrank for GPU tensors.
- The Surprise library offers SVD style matrix factorisation for rating data.

### 8.2 Frameworks

A scikit-learn Pipeline can chain TfidfVectorizer and TruncatedSVD and a classifier. This is a classic text classification setup.

### 8.3 Tools

Plot the singular values on a log scale. This plot is often called a scree plot. A clear elbow suggests a good value of k.

### 8.4 When to use each

Use TruncatedSVD for sparse text and rating data. Use PCA for dense data. The next lesson covers LDA which uses class labels during reduction.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Works for any matrix of any shape and is numerically stable.
- Gives the best rank k approximation with a known error.
- TruncatedSVD works directly on sparse matrices.

### 9.2 Drawbacks

- A full SVD is expensive for large dense matrices.
- Components mix many features and are hard to name.
- Plain SVD needs a complete matrix. Ratings with missing values need matrix factorisation fitted on known entries only.
- Only captures linear structure.

### 9.3 Trade-offs

SVD gives an optimal linear compression with a clear error measure. Like PCA it gives up interpretability and ignores labels. For data with missing entries it has to be adapted into matrix factorisation.

### 9.4 Common mistakes

- Calling PCA on a huge sparse text matrix when TruncatedSVD avoids densifying it.
- Filling missing ratings with zero and running plain SVD so that unrated means hated.
- Expecting TruncatedSVD on uncentred data to match PCA.
- Keeping too few components without checking the downstream task.

---

## 10. Best Practices

### 10.1 Industry standards

Use TruncatedSVD for sparse data and PCA for dense data. Record k and the random seed.

### 10.2 Optimization techniques

Pick k from the singular value plot or tune it with cross validation on the final model. Randomized SVD with a few extra power iterations is accurate enough for most uses.

### 10.3 Performance recommendations

For very large matrices use randomized or sparse solvers and compute only the components you need. On GPUs torch.svd_lowrank is fast for the same purpose.

---

## 11. Real Company Usage

### 11.1 Netflix

Netflix wrote in its 2012 tech blog post about the Netflix Prize that it adopted a matrix factorisation method commonly called SVD and a restricted Boltzmann machine from the prize work into its production system.

### 11.2 Bellcore latent semantic analysis

Deerwester and colleagues at Bellcore published latent semantic analysis in 1990. It applies truncated SVD to a document by term matrix so that search can match documents that use related words.

### 11.3 Meta

Facebook released fbpca as an open source library for fast randomized PCA and SVD on large matrices.

### 11.4 Microsoft

Microsoft researchers proposed LoRA in 2021. It fine tunes large language models by learning a low rank update to the weights written as the product of two thin matrices. This is the same low rank idea that truncated SVD makes precise.

### 11.5 Randomized SVD research

Halko and Martinsson and Tropp published a widely cited 2011 paper on randomized algorithms for matrix decompositions. Their method is what scikit-learn's TruncatedSVD and randomized PCA use.

### 11.6 Image compression demos

Rank k approximation of an image is a standard teaching demo. A greyscale image is a matrix and keeping 50 singular values often gives a recognisable picture with far fewer numbers.

### 11.7 Production architecture

A typical text pipeline stores the TF IDF vectoriser and the fitted TruncatedSVD together. New documents are mapped to the same low dimensional space and fed to a classifier or a similarity search.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small latent semantic analysis system on a public text dataset such as 20 Newsgroups.

### 12.2 Step-by-step implementation

1. Turn the documents into a sparse TF IDF matrix.
2. Fit TruncatedSVD with 100 components and plot the singular values.
3. Print the top words of the first few components to see the concepts.
4. Train a classifier on the reduced features and compare it with the full TF IDF features.

### 12.3 Production-ready approach

A production ready version saves the vectoriser and TruncatedSVD in one Pipeline. It logs k and the random seed and the explained variance and retrains when the vocabulary drifts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is converting a sparse matrix to dense to run PCA or numpy.linalg.svd. A matrix of 100,000 documents by 50,000 words would need about 40 GB as dense float64 values and the job runs out of memory.

### 13.2 Debugging techniques

If results change between runs fix random_state. If the components look like noise check whether the input was centred when it should be or the other way round.

### 13.3 Monitoring

Watch the share of variance explained on new data. A falling value means the learned components fit new data less well.

### 13.4 Logging

Log k and the solver and the random seed and the explained variance ratio for every fitted model.

### 13.5 Security

Low rank factors can still leak information. Researchers have shown that people can be re identified from anonymised rating data so treat user factor vectors as personal data.

### 13.6 Cost optimization

Truncated and randomized SVD compute only the top components and keep sparse input sparse which saves both memory and compute.

---

## 14. Summary

### 14.1 Key takeaways

- SVD writes any matrix as U times Sigma times V transpose with singular values sorted by importance.
- Keeping the top k gives the best rank k approximation and the error comes from the dropped singular values.
- PCA is SVD of centred data. TruncatedSVD skips centring and suits sparse data.

### 14.2 Important points to remember

- Use TruncatedSVD for sparse text and rating data.
- Do not fill missing ratings with zero and call it SVD.
- Choose k from the singular values or the downstream task.

### 14.3 Quick revision

SVD factors any matrix into ranked patterns and truncating it gives the best low rank approximation. It powers PCA and latent semantic analysis and matrix factorisation recommenders. The next lesson covers LDA which uses class labels during reduction.

