# Eigenvectors

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/eigenvectors

The eigenvalues lesson introduced the equation `Mv = lambda v` without dwelling much on v itself. This lesson is all about that vector: the **eigenvector**. It is the special direction that a matrix only stretches or shrinks or flips and never turns onto a different line.

![A vector multiplied by a matrix with the result staying on the exact same line through the origin](../images/eigenvectors/1785178426505-254723562.png)

*This lesson is about exactly which vectors have this property and why it matters.*

---

## 1. What an Eigenvector Actually Is

An **eigenvector** of a square matrix M is any nonzero vector v for which `Mv` lands on the same line through the origin that v was already on. It may land further out or closer in or flipped to the other side but it stays on that line.

Say it the other way round too. For almost any matrix and almost any starting vector applying the matrix moves the vector onto a new line. Eigenvectors are the exception where that does not happen. There is only a stretch or a shrink or a flip along the vector's own line.

Eigenvectors are a property of a specific matrix and not of vectors in general. The same vector can be an ordinary vector for one matrix and an eigenvector for another. It depends entirely on how that particular matrix acts on it.

This lesson and the eigenvalues lesson are two halves of one idea. The eigenvalues lesson covered the scaling number. This lesson covers the direction that number applies to.

---

### 1.1 Finding Eigenvectors By Hand

To find eigenvectors by hand rearrange the eigenvalue equation into `(M minus lambda I)v = 0` where I is the identity matrix. Once you know an eigenvalue lambda you solve this system for v. Take M = [[4 1] [2 3]] from the eigenvalues lesson whose eigenvalues are 5 and 2.

- For lambda = 5: M minus 5I is [[-1 1] [2 -2]]. The first row says minus x plus y equals 0 so y equals x. Any vector like (1, 1) works.
- For lambda = 2: M minus 2I is [[2 1] [2 1]]. Both rows say 2x plus y equals 0 so y equals minus 2x. Any vector like (1, -2) works.
- Check: M times (1, 1) is (5, 5) which is 5 times (1, 1). M times (1, -2) is (2, -4) which is 2 times (1, -2).

```python
import numpy as np
M = np.array([[4, 1], [2, 3]])
print(M.dot(np.array([1, 1])))    # 5 times (1, 1)
# [5 5]
print(M.dot(np.array([1, -2])))   # 2 times (1, -2)
# [ 2 -4]
```

This also explains why eigenvalues come first. The system (M minus lambda I)v = 0 only has a nonzero solution when lambda is one of the eigenvalues of M. For any other number the only solution is v = 0 which does not count as an eigenvector. Real code skips the hand algebra and calls a library routine for anything bigger than a small example.

Notice the shape of the problem. In each case both rows gave the same condition so the system had infinitely many solutions on purpose. An eigenvector is only defined up to a scaling factor as section 3 explains.

---

## 2. Seeing It Geometrically

![A vector v shown before and after being multiplied by matrix M both lying on the exact same dashed line through the origin](../images/eigenvectors/inline-34.svg)

*The transformed vector is longer but it never left the original line.*

This is what makes eigenvectors special among all the vectors a matrix could be applied to. Nearly every other vector would swing onto a different line once multiplied by M. Eigenvectors are the small set that do not.

Return to this picture whenever the algebra feels abstract. Every equation in this lesson describes one visual idea: a vector stays on its own line while its length and possibly its direction along that line change.

---

### 2.1 A Non-Diagonal Example

The early examples used diagonal matrices because their eigenvectors are obvious by inspection. Most real matrices are not diagonal and their eigenvectors do not lie along the x or y axis. The matrix below is symmetric so the code uses `np.linalg.eigh` which always returns real values in ascending order:

![A vector v at an angle transformed by a non-diagonal matrix into a longer vector on the exact same line](../images/eigenvectors/inline-35.svg)

*The eigenvector direction here is not aligned with either axis but the same rule still applies exactly.*

```python
import numpy as np
M = np.array([[2, 1], [1, 2]])
eigenvalues, eigenvectors = np.linalg.eigh(M)
print(eigenvalues)
# [1. 3.]
print(eigenvectors.round(3))
# [[-0.707  0.707]
#  [ 0.707  0.707]]
```

Neither eigenvector points purely along x or y. The first column (-0.707, 0.707) lies along the line y = minus x and the second column (0.707, 0.707) lies along y = x. Both still satisfy the same defining equation as the diagonal examples.

Each eigenvector sits at 45 degrees to the axes and the two of them meet at exactly 90 degrees. That is not a coincidence. This matrix is symmetric and symmetric matrices always have perpendicular eigenvectors as section 6 explains. Compare the non-symmetric matrix from section 1.1 whose eigenvectors (1, 1) and (1, -2) are not perpendicular.

Both eigenvalues here are positive so neither direction is flipped. Vectors along y = x are stretched 3 times. Vectors along y = minus x are multiplied by 1 which means they do not change at all.

---

## 3. Eigenvectors Are Not Unique in Length

Any nonzero multiple of an eigenvector is also an eigenvector for the same eigenvalue because scaling a vector never moves it off its own line. So libraries have to pick one length to report. The usual convention is to return unit vectors with length exactly 1 as in the unit vector lesson.

```python
import numpy as np
M = np.array([[2, 0], [0, 3]])
eigenvalues, eigenvectors = np.linalg.eig(M)
print(np.linalg.norm(eigenvectors[:, 0]))   # already a unit vector
# 1.0
```

So a question like how many eigenvectors does a matrix have is better asked as how many independent eigenvector directions it has. Each direction contains infinitely many vectors: one for every possible length. This count is not always the same as the number of distinct eigenvalues. The 2 by 2 identity has only one distinct eigenvalue but every direction is an eigenvector.

This freedom in length is not a flaw in the definition. An eigenvector really describes a whole line through the origin and not one point on it.

---

### 3.1 Negative Multiples Count Too

Multiplying an eigenvector by -1 still gives a valid eigenvector for the same eigenvalue. The vector -v sits on the same line as v and just points the other way. This is why different libraries or textbooks sometimes report an eigenvector with the opposite sign. Both are equally correct. You saw this in section 2.1 where eigh returned (-0.707, 0.707) for the line y = minus x.

When two reported eigenvectors look different first check whether one is a negative or scaled copy of the other. Do not assume a mismatch means an error.

---

## 4. Computing Eigenvectors in Code

```python
M = np.array([[2, 0], [0, 3]])
eigenvalues, eigenvectors = np.linalg.eig(M)
print(eigenvalues.real)
# [2. 3.]
print(eigenvectors.real)
# [[1. 0.]
#  [0. 1.]]
```

As in the eigenvalues lesson recent NumPy versions return `eig` results as complex numbers with zero imaginary parts so the code takes `.real`. For symmetric matrices `eigh` returns real arrays directly.

Each column of the returned eigenvectors matrix pairs with the eigenvalue at the same position. Here the first column (1, 0) pairs with eigenvalue 2 and the second column (0, 1) pairs with eigenvalue 3. A very common bug is reading rows instead of columns. `eigenvectors[:, 0]` is the first eigenvector while `eigenvectors[0]` is just the first row.

Check that returned eigenvectors are unit length when you use an unfamiliar library. The length convention can differ between tools even though the directions they describe never do.

```python
v = eigenvectors[:, 0]
lam = eigenvalues[0]
print(np.allclose(M.dot(v), lam * v))   # the defining equation holds
# True
```

Run this one line check on any new matrix. It confirms that the returned eigenvectors really satisfy the definition instead of trusting them only because a library produced them.

---

## 5. A Worked Example By Hand

Verifying the pairing by hand confirms the equation from the eigenvalues lesson holds exactly.

```python
v = np.array([1, 0])
lam = 2
print(M.dot(v))
# [2 0]
print(lam * v)          # matches exactly
# [2 0]
```

Doing this verification by hand even briefly builds real confidence in what an eigenvector is. Then `np.linalg.eig` stops being a black box that returns two unrelated arrays.

Make this a habit whenever an eigenvector calculation feeds into something important. A subtle bug earlier in a pipeline such as accidentally transposing the eigenvector matrix often shows up first as this check failing rather than as an obvious crash.

---

## 6. Eigenvectors of Symmetric Matrices Are Orthogonal

Symmetric matrices from the matrix transpose lesson have a very convenient property. Their eigenvectors for different eigenvalues are always orthogonal to each other which means they meet at exactly 90 degrees. The orthogonality lesson next covers this idea fully. It is not true for matrices in general but it always holds for symmetric ones.

> **Why this specific fact matters so much**
> 
> Covariance matrices which are central to PCA later in this module are always symmetric. That guarantees their eigenvectors form a clean perpendicular set of directions. PCA relies on exactly this property to describe data along independent axes.

```python
A = np.array([[2, 1], [1, 2]])
print(np.array_equal(A, A.T))   # symmetric
# True
_, vecs = np.linalg.eigh(A)
print(vecs[:, 0].dot(vecs[:, 1]))   # a dot product of zero means orthogonal
# 0.0
```

Be precise about the word guarantee. For a non-symmetric matrix the eigenvectors can still happen to be orthogonal but no rule forces it. The matrix [[4 1] [2 3]] from section 1.1 has eigenvectors (1, 1) and (1, -2) whose dot product is minus 1 so they are not perpendicular. Symmetry turns orthogonality from a coincidence into something you can rely on every time.

When a matrix in a real project is symmetric take advantage of this guarantee. Perpendicular directions are much easier to reason about than directions that overlap with each other.

---

## 7. Eigenvectors as a New Coordinate System

A full set of eigenvectors can be used as a new set of reference directions: a coordinate system built around how the matrix stretches space. In these coordinates the matrix does the simplest thing possible. It just scales each axis on its own with no mixing between directions.

> **This is exactly what makes PCA work**
> 
> Rotating a dataset into the coordinate system given by the eigenvectors of its covariance matrix is the whole mechanism behind principal component analysis. It is covered fully later in this module. In that rotated system the data spreads out along independent axes ranked by how much variance (another word for spread) each one explains.

Picture turning a page until two perpendicular directions line up with its horizontal and vertical edges. Switching into eigenvector coordinates does exactly that. It helps because whatever the matrix does becomes far easier to describe once it lines up with the new axes.

---

### 7.1 A Worked Intuition

Imagine a matrix that stretches a photo to twice its size along the diagonal line y = x and leaves the other diagonal y = minus x alone. Written in ordinary x and y coordinates this matrix is [[1.5 0.5] [0.5 1.5]]. Every output coordinate mixes both input coordinates so it is hard to see what it does. Written in coordinates along the two diagonals it is the simplest description possible: multiply the first coordinate by 2 and leave the second alone. The eigenvectors find those diagonals for you:

```python
S = np.array([[1.5, 0.5], [0.5, 1.5]])
eigenvalues, eigenvectors = np.linalg.eigh(S)
print(eigenvalues)            # leave one direction alone and double the other
# [1. 2.]
print(eigenvectors.round(3))  # the lines y = -x and y = x
# [[-0.707  0.707]
#  [ 0.707  0.707]]
```

This is why eigenvector based techniques are often described as finding the natural axes of a problem. Those axes come from the matrix itself rather than being an arbitrary choice imposed on the data.

---

## 8. Why Eigenvectors Matter in AI

- Principal component analysis: the principal components are literally the eigenvectors of a dataset covariance matrix ranked by their eigenvalues.
- Dimensionality reduction: keeping only the eigenvectors with the largest eigenvalues captures most of the meaningful structure in far fewer dimensions.
- Understanding what a transformation does structurally its eigenvectors reveal the natural axes the transformation is built around.

All of these share one shape. A large complicated system is reduced to a small number of directions that summarise its most important structure. The next example shows the same idea in a setting that has nothing to do with geometry.

---

### 8.1 A Second Use: Google PageRank

A famous example outside PCA is the original PageRank algorithm behind early Google search. It ranked web pages using an eigenvector of a giant matrix describing how pages link to each other. The eigenvector for the largest eigenvalue (which is 1 for that matrix) gave the long run importance score of each page. It is a different application from PCA but it rests on the same idea.

This example is worth remembering because ranking web pages seems to have nothing to do with geometry or data spread. Yet it is one dominant eigenvector. The idea reaches far beyond the geometric pictures used to build intuition in this lesson.

---

## 9. A Worked Example

```python
A = np.array([[4, 0], [0, -1]])
eigenvalues, eigenvectors = np.linalg.eig(A)
print(eigenvalues.real)
# [ 4. -1.]
print(eigenvectors.real)
# [[1. 0.]
#  [0. 1.]]
```

| Eigenvector | Eigenvalue | What happens to it |
|---|---|---|
| (1 0) | 4 | Stretched to 4 times its original length same direction |
| (0 1) | -1 | Flipped to the opposite direction same length |

One more example with less obvious numbers confirms the pattern holds beyond the clean diagonal matrices. This matrix swaps the two coordinates of any vector:

```python
A = np.array([[0, 1], [1, 0]])
eigenvalues, eigenvectors = np.linalg.eig(A)
print(eigenvalues.real)
# [ 1. -1.]
print(eigenvectors.real.round(3))
# [[ 0.707 -0.707]
#  [ 0.707  0.707]]
```

Swapping the coordinates of (1, 1) changes nothing so that direction has eigenvalue 1. Swapping the coordinates of (-1, 1) gives (1, -1) which is the same vector flipped so that direction has eigenvalue -1. The matrix is symmetric so the two eigenvectors are perpendicular again.

---

## 10. Practice: Verify This Eigenvector

Given `M = [[5 0] [0 2]]` verify that `(1 0)` is an eigenvector and find its eigenvalue before checking below.

> **Answer**
> 
> M times (1 0) gives (5 0) that is exactly 5 times (1 0). The vector stayed on the same line only scaled confirming it is an eigenvector with eigenvalue 5.

Try one more on your own before moving on. For M = [[1 0] [0 6]] confirm that (0, 1) is an eigenvector and find its eigenvalue. Multiplying M by (0, 1) using the same steps as above makes the answer clear.

---

## 11. Common Mistakes

- Expecting a specific length from an eigenvector only its direction the line it sits on is actually meaningful.
- Assuming any two matrices share the same eigenvectors they generally do not each matrix has its own set.
- Forgetting that eigenvectors of non-symmetric matrices are not guaranteed to be orthogonal to each other.
- Assuming eigenvectors are unique in a strict sense any nonzero scalar multiple of a valid eigenvector is equally valid.
- Trying to find eigenvectors of a non-square matrix eigenvectors like eigenvalues are only defined for square matrices.
- Treating the eigenvector output of a library function as an arbitrary black box rather than verifying it satisfies the defining equation directly.

Most of these mistakes come from one root cause: treating eigenvectors as ordinary vectors with a meaningful fixed length. They are really directions that are reported at length 1 only by convention.

---

## Key Takeaway

An eigenvector is a nonzero vector that a matrix leaves on the same line through the origin only scaling or flipping it paired with an eigenvalue describing exactly how much. Any scalar multiple of an eigenvector is also one that is why libraries report them as unit vectors by convention.

Symmetric matrices including every covariance matrix have orthogonal eigenvectors. Those eigenvectors ranked by eigenvalue are exactly what PCA calls its principal components. That is why this lesson and the eigenvalues lesson are the direct foundation for the PCA lesson later in this module.

Carry the picture of a vector sliding along its own fixed line into the topics ahead. The next lesson on orthogonality builds directly on the perpendicular eigenvectors you met here.

