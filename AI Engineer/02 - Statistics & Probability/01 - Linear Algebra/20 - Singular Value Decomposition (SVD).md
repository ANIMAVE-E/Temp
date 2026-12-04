# Singular Value Decomposition (SVD)

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/singular-value-decomposition-svd

Singular value decomposition almost always shortened to SVD breaks any matrix at all square or rectangular invertible or not into three simpler pieces: a rotation a stretch along fixed axes and another rotation. It is one of the most broadly useful tools in all of linear algebra sitting underneath compression recommendation systems and PCA alike.

![Overview of the SVD decomposition](../images/singular-value-decomposition-svd/1785178446539-635869875.png)

*The three pieces SVD splits a matrix into and where they lead*

---

## 1. What SVD Decomposes a Matrix Into

SVD writes any matrix A as the product of three matrices `A = U Sigma V^T`. U and V are both orthogonal matrices as covered in the orthogonality lesson made of orthonormal columns and Sigma is a diagonal matrix similar in shape to the identity matrix but with non negative numbers called singular values along its diagonal instead of all 1s.

```python
import numpy as np
A = np.array([[3, 0], [4, 5]])
U, S, Vt = np.linalg.svd(A)
print(U.shape, S.shape, Vt.shape)   # (2, 2) (2,) (2, 2)
print(S)                            # [6.70820393 2.23606798]
```

Every matrix has an SVD without exception. That already sets it apart from eigenvalue decomposition which only applies to square matrices and even then not to all of them. Notice also that numpy returns the singular values S as a flat array rather than a full Sigma matrix and returns V already transposed which is why the variable is called Vt.

A helpful way to read the name is that these numbers reveal how close to singular meaning non-invertible a matrix is. A square matrix is singular exactly when one of its singular values is 0 and a singular value near zero signals a direction the matrix nearly collapses entirely echoing the singular matrix terminology from the matrix inverse lesson.

---

## 2. What Each Piece Means Geometrically

Reading the formula right to left tells the geometric story. V transposed rotates the input space into a convenient orientation. Sigma then stretches or shrinks along each of those new axes by its corresponding singular value. U rotates the result once more into its final orientation. Strictly U and V are orthogonal matrices so each one may also include a mirror flip. For the example matrix in section 1 numpy returns a U and a V with determinant negative 1 which means each contains a reflection. Lengths and angles are still preserved so the picture of rotate stretch rotate holds with that small caveat.

![SVD turns a circle into an ellipse](../images/singular-value-decomposition-svd/inline-40.svg)

*Sigma stretches unevenly along two perpendicular axes U and V orient that ellipse*

This picture a circle turning into a rotated stretched ellipse is the standard way to visualize what any matrix does to space and it is exactly what the three SVD pieces capture individually.

Rotations never change lengths or angles only Sigma is responsible for any actual stretching or shrinking that is exactly why the singular values sitting on its diagonal fully capture how much a matrix distorts space independent of orientation.

---

## 3. Singular Values and Eigenvalues

Singular values are closely related to but not identical to eigenvalues. Specifically the singular values of A are the square roots of the eigenvalues of A transposed A. That matrix is always symmetric so the eigenvalues lesson guarantee of real eigenvalues applies. It is also positive semidefinite because x transposed A transposed A x equals the squared length of A x which can never be negative. So its eigenvalues are real and never negative and taking a square root is always safe.

```python
import numpy as np
A = np.array([[3, 0], [4, 5]])
ATA = A.T.dot(A)
eigenvalues = np.linalg.eigvalsh(ATA)   # eigvalsh is for symmetric matrices, returns ascending order
print(np.sqrt(eigenvalues[::-1]))          # [6.70820393 2.23606798]
print(np.linalg.svd(A, compute_uv=False))  # [6.70820393 2.23606798], the same numbers
```

For a symmetric matrix specifically the singular values and the absolute values of the eigenvalues turn out to be exactly the same numbers but for a general non-symmetric or non-square matrix only singular values are guaranteed to exist and behave well.

Taking the square root is safe for the reason given at the start of this section. A transposed A is positive semidefinite so it never has a negative eigenvalue. In code tiny round off can make an eigenvalue that should be 0 come out as negative 1e-17 so libraries compute singular values directly from A rather than through A transposed A.

---

## 4. SVD in Code

Numpy singular values come back already sorted from largest to smallest and reconstructing the original matrix from the three pieces confirms the decomposition is exact aside from tiny floating point rounding.

```python
import numpy as np
A = np.array([[3, 0], [4, 5]])
U, S, Vt = np.linalg.svd(A)
Sigma = np.zeros_like(A, dtype=float)
np.fill_diagonal(Sigma, S)
reconstructed = U.dot(Sigma).dot(Vt)
print(np.allclose(A, reconstructed))   # True
```

> **A concrete example**
> 
> For a 2 by 2 matrix Sigma has only 2 diagonal entries to fill in but for a taller or wider rectangular matrix Sigma is only square along its shorter dimension with the remaining rows or columns padded with zeros exactly matching the shape needed to multiply U Sigma and V transposed back together correctly.

---

## 5. SVD Always Exists Even for Rectangular Matrices

Eigenvalue decomposition covered in the eigenvalues and eigenvectors lessons only applies to square matrices. SVD has no such restriction it works identically well on a 3 by 7 matrix a 500 by 2 matrix or anything else that is why SVD rather than eigen decomposition is the tool of choice whenever the matrix in question is not guaranteed to be square.

```python
import numpy as np
B = np.array([[1, 2, 3], [4, 5, 6]])   # a 2 by 3, non-square matrix
U, S, Vt = np.linalg.svd(B)
print(U.shape, S.shape, Vt.shape)   # (2, 2) (2,) (3, 3), still works fine
U, S, Vt = np.linalg.svd(B, full_matrices=False)
print(U.shape, S.shape, Vt.shape)   # (2, 2) (2,) (2, 3), the reduced form
```

This is a large part of why SVD rather than eigenvalue decomposition is the default choice whenever the shape of the matrix in question is not known in advance to be square such as a samples by features data matrix that rarely has equal rows and columns. For tall or wide matrices pass full_matrices=False. numpy then returns the reduced SVD which drops the extra columns that would only ever be multiplied by zeros and saves a lot of memory on a 100000 by 50 data matrix.

---

## 6. SVD and Rank

The number of nonzero singular values a matrix has is exactly its rank as covered in the rank of matrix lesson. A matrix with 2 nonzero singular values and 1 that is effectively zero has rank 2 regardless of its overall size.

```python
import numpy as np
M = np.array([[1, 2], [2, 4]])   # the familiar rank-1 example from earlier lessons
U, S, Vt = np.linalg.svd(M)
print(S)   # [5.00000000e+00 1.81443681e-16], the second value is 0 up to round off
print(np.linalg.matrix_rank(M))   # 1, matching the single nonzero singular value
```

> **A concrete example**
> 
> This gives yet another way to test for rank deficiency in addition to the determinant and eigenvalue based tests covered in the rank of matrix and eigenvalues lessons: count the singular values that are meaningfully above zero using the same numerical tolerance idea covered in the rank of matrix lesson.

This rank reading is one reason SVD is often the tool reached for when rank needs to be computed reliably on real floating point data since numpy matrix_rank itself is implemented internally using exactly this singular value threshold approach.

---

## 7. Low Rank Approximation via SVD

The rank of matrix lesson introduced low rank approximation as replacing a matrix with the closest matrix of a smaller chosen rank. SVD is exactly the tool that makes this possible and it is provably the best possible answer: keeping only the top k singular values and their matching U columns and V transposed rows gives the single closest rank-k matrix to the original a guarantee known as the Eckart-Young theorem.

```python
import numpy as np
A = np.array([[3, 0], [4, 5]])
U, S, Vt = np.linalg.svd(A)
k = 1
A_rank1 = U[:, :k] @ np.diag(S[:k]) @ Vt[:k, :]   # the best possible rank-1 approximation of A
print(A_rank1)
# [[1.5 1.5]
#  [4.5 4.5]]
print(np.linalg.norm(A - A_rank1))   # 2.23606797749979, exactly the dropped singular value
```

This guarantee holds in the two standard measures of matrix closeness: the Frobenius norm which is the square root of the sum of all squared entries and the spectral norm which is the largest stretch a matrix applies. In the Frobenius norm the error left over is exactly the square root of the sum of the squared dropped singular values. In the code above only 2.236 was dropped so the error is 2.236. That is enough for essentially every practical purpose image compression denoising or reducing a dataset where the goal is simply to preserve as much of the original signal as possible for a given storage budget.

---

### 7.1 Why Keeping the Largest Singular Values Is Optimal

Each singular value measures how much of the original matrix behavior that particular rotate-stretch-rotate direction accounts for. Dropping the smallest singular values first rather than any other subset throws away the least important behavior possible that is precisely why this greedy approach happens to also be mathematically optimal.

---

## 8. SVD and PCA

The eigenvalues lesson previewed PCA as ranking directions in a dataset by variance using the eigenvalues of a covariance matrix. SVD applied directly to a centered data matrix rather than to its covariance matrix produces the exact same principal directions and is in fact the numerically preferred way most real PCA implementations actually compute their answer.

> **A concrete example**
> 
> Running SVD on a centered dataset matrix X gives singular values that are directly proportional to the standard deviations along each principal direction and the V matrix columns are exactly the principal component directions PCA reports. The PCA intuition lesson immediately ahead in this module walks through this relationship in full.

Computing PCA via SVD directly on the data rather than first building a separate covariance matrix avoids a numerical precision loss that can occur when squaring values to form the covariance matrix that is why most production grade PCA implementations default to the SVD route.

---

## 9. SVD for Compression

An image can be treated as a large matrix of pixel intensities and applying the low rank approximation from section 7 to that matrix compresses the image by keeping only its most significant singular values discarding fine detail that contributes little to the overall picture.

```python
import numpy as np

x = np.linspace(0, 1, 200)
img = np.outer(np.sin(3 * x), np.cos(2 * x)) + 0.5 * np.outer(x, x)   # a smooth 200 by 200 "image"
rng = np.random.default_rng(0)
img = img + 0.01 * rng.standard_normal(img.shape)                      # plus a little fine grain noise

U, S, Vt = np.linalg.svd(img, full_matrices=False)
print(np.round(S[:4], 2))   # [103.35  16.18   0.28   0.27]

k = 5
compressed = U[:, :k] @ np.diag(S[:k]) @ Vt[:k, :]
stored = k * (U.shape[0] + Vt.shape[1] + 1)           # k columns of U, k rows of Vt, k singular values
print(img.size, stored)     # 40000 2005
error = np.linalg.norm(img - compressed) / np.linalg.norm(img)
print(round(error, 4))      # 0.0184, under 2 percent error
```

The synthetic image above is smooth so its first two singular values are huge and the rest are tiny noise. Keeping k equal to 5 stores 2005 numbers instead of 40000 which is about 20 times smaller with under 2 percent error. This same compression logic keep the largest few singular values discard the rest applies identically to any large matrix not just images including recommendation matrices and the word co-occurrence matrices used in classical natural language processing methods such as latent semantic analysis.

The compression ratio achieved this way depends entirely on how quickly the singular values fall off images with large smooth regions compress dramatically well under SVD while images packed with fine random detail compress far less since many singular values are needed to capture that detail.

---

## 10. SVD and the Pseudo-Inverse

The matrix inverse lesson introduced the pseudo-inverse as a way to invert a matrix that has no ordinary inverse such as a non-square or singular matrix. SVD gives the cleanest possible way to compute it directly: invert each nonzero singular value transpose the pieces and multiply back together.

```python
import numpy as np
A = np.array([[1, 2], [2, 4], [3, 6]])   # 3 by 2 and rank 1, so no ordinary inverse
U, S, Vt = np.linalg.svd(A, full_matrices=False)
S_inv = np.diag([1/s if s > 1e-10 else 0 for s in S])   # invert only the meaningfully nonzero singular values
pseudo_inverse = Vt.T.dot(S_inv).dot(U.T)
print(np.allclose(pseudo_inverse, np.linalg.pinv(A)))   # True
```

Zeroing out the reciprocal of any near-zero singular value rather than dividing by it directly is precisely what keeps the pseudo-inverse numerically stable a direct callback to the numerical rank tolerance caveat covered in the rank of matrix lesson.

---

## 11. SVD in Recommendation Systems

A classic recommendation system approach represents users and items as a large mostly empty ratings matrix then applies a low rank SVD to discover a small number of hidden latent factors like genre preference or price sensitivity that explain most of the observed ratings. Multiplying the reduced U Sigma and V pieces back together fills in predicted ratings for items a user has not rated yet.

- The rank chosen for the approximation controls how many latent factors the model is allowed to use fewer factors generalize better on sparse data more factors capture finer grained preferences.
- This is the same low rank approximation idea from section 7 applied to a ratings matrix instead of an image.

Real production recommendation systems rarely run plain SVD directly on the raw ratings matrix since most entries are missing rather than zero. During the Netflix Prize competition Simon Funk popularised a variant often called Funk SVD that learns the user and item factor matrices by gradient descent using only the known ratings. Matrix factorization models of this kind were a major part of the winning solutions. The underlying intuition factor a large sparse matrix into a small number of latent directions traces directly back to the SVD idea covered in this lesson.

---

## 12. Explained Variance and Choosing k

Choosing how many singular values to keep in a low rank approximation the k from section 7 is rarely arbitrary in practice. A common approach is to compute what fraction of the total squared singular value sum the top k values already account for and stop once that fraction crosses a chosen threshold such as 95 percent. This fraction is often called the energy kept. When the matrix is a mean centred data matrix it is exactly the explained variance that PCA reports.

```python
import numpy as np
A = np.array([[3, 0], [4, 5]])
U, S, Vt = np.linalg.svd(A)
total = np.sum(S ** 2)
explained = np.cumsum(S ** 2) / total
print(explained)   # [0.9 1. ]
k = np.searchsorted(explained, 0.95) + 1   # smallest k that explains at least 95 percent
print(k)           # 2
```

> **A concrete example**
> 
> If the first 2 singular values out of 10 already account for 96 percent of the total squared singular value sum keeping just those 2 gives a rank-2 approximation that captures nearly all of the original matrix behavior while discarding 8 dimensions worth of storage and compute.

---

## 13. A Worked Example

Decompose the matrix [[4 0] [3 5]] and confirm the singular values match the square roots of the eigenvalues of A transposed A following the connection from section 3.

```python
import numpy as np
A = np.array([[4, 0], [3, 5]])
U, S, Vt = np.linalg.svd(A)
print(S)                                          # [6.32455532 3.16227766]
print(np.sqrt(np.linalg.eigvalsh(A.T.dot(A)))[::-1])   # [6.32455532 3.16227766], the same
```

| Quantity | Result |
|---|---|
| singular values | approximately 6.32 and 3.16 |
| rank (nonzero singular values) | 2 full rank |
| check | 6.32 times 3.16 is about 20 which equals the absolute determinant 4 times 5 minus 0 times 3 |

Both singular values coming out clearly above zero confirms this particular matrix is full rank matching the same conclusion the determinant or eigenvalue based tests from the rank of matrix and eigenvalues lessons would also reach.

---

## 14. Common Mistakes

- Assuming SVD only works on square matrices it is precisely the tool that removes that restriction that is one of its main advantages over eigenvalue decomposition.
- Confusing singular values with eigenvalues directly. They match only for symmetric matrices with no negative eigenvalues. For any symmetric matrix the singular values are the absolute values of the eigenvalues and in general singular values are the square roots of the eigenvalues of A transposed A.
- Forgetting that numpy returns V transposed not V itself using it directly as V in the reconstruction formula silently produces wrong results.
- Choosing an arbitrarily large k when a low rank approximation was the entire point defeating the purpose of the compression or noise removal the truncation was meant to provide.

A related trap: assuming a larger k always means a strictly better approximation is guaranteed to be more useful downstream when in practice a smaller k that removes noisy low-signal directions can sometimes generalize better than keeping every singular value available.

---

## 15. Practice: Reconstruct from a Truncated SVD

Take a 3 by 3 matrix of your own choosing compute its full SVD then reconstruct it using only the top 1 singular value and compare visually or numerically how much information was lost.

```python
import numpy as np
A = np.array([[1, 2, 3], [4, 5, 6], [7, 8, 10]])
U, S, Vt = np.linalg.svd(A)
print(S)   # [17.41250517  0.87516135  0.19686652]
approx = U[:, :1] @ np.diag(S[:1]) @ Vt[:1, :]
print(np.linalg.norm(A - approx))   # 0.8970305545877466, how far the rank-1 approximation is from the original
```

- Comparing the full reconstruction against the rank-1 approximation directly demonstrates the tradeoff from section 7 and section 9 between compression and fidelity.

Try repeating this same exercise with a rank-2 approximation instead of rank-1. The error drops to 0.1969 which is exactly the one singular value left out. This is the explained variance idea from section 12 made directly visible in a small hand checkable example.

---

## Key Takeaway

SVD writes any matrix square or not as `A = U Sigma V^T` a rotation a stretch along fixed perpendicular axes and another rotation. Its singular values reveal rank its truncated form gives the mathematically best possible low rank approximation and it always exists unlike eigenvalue decomposition which is restricted to square matrices.

Choosing k from section 12 is the practical decision every real use of SVD eventually comes down to whether compressing an image factorizing a ratings matrix or reducing a dataset with PCA immediately ahead: keep enough singular values to preserve what matters and no more.

This single decomposition quietly powers the PCA intuition lesson immediately ahead image and data compression recommendation system factorization and the pseudo-inverse from the matrix inverse lesson making it one of the most broadly reused tools introduced anywhere in this module.

Because SVD works on any matrix without exception it is often the safer default reached for first with eigenvalue decomposition reserved for the specific cases square and often symmetric matrices where it applies cleanly and offers a more direct interpretation.

