# Eigenvalues

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/eigenvalues

Multiplying a vector by a matrix usually changes both its length and its direction. Eigenvalues are about the special exception. Certain vectors are only stretched or shrunk or flipped by a given matrix and never turned to a new direction. The eigenvalue is the number that says how much that stretching or shrinking is.

![A matrix acting on vectors where most vectors change direction but special vectors only get scaled by the eigenvalue](../images/eigenvalues/1785178419446-650315026.png)

*This lesson is entirely about that scaling number.*

---

## 1. The Eigenvalue Equation

The defining relationship is written `Mv = lambda * v`. M is a square matrix. v is a special nonzero vector called an **eigenvector** which has its own lesson next. Lambda is the Greek letter usually used for the **eigenvalue** which is a single number.

In plain language the equation says this: multiplying v by the whole matrix M gives exactly the same result as multiplying v by the single number lambda. The entire matrix acts like a plain scalar but only along this special direction.

Only square matrices have eigenvalues. That fits a pattern you saw with inverses and determinants earlier in this module: several deeper properties of a matrix only make sense when it has as many rows as columns. It also has to be square for Mv to have the same shape as v.

Lambda is pronounced lam-duh. In machine learning it means an eigenvalue in linear algebra and a regularisation strength in other places. So always check the context for which meaning is intended.

---

## 2. What Makes This Special

Multiply almost any ordinary vector by a matrix and the result usually points in a new direction. Eigenvectors are the exception. M applied to an eigenvector gives a result pointing in exactly the same direction or exactly the opposite direction. Only its length changes.

```python
import numpy as np
M = np.array([[2, 0], [0, 3]])
v = np.array([1, 0])
print(M.dot(v))   # same direction as v and just scaled by 2
# [2 0]
```

This special direction is called an eigenvector and it always comes paired with its own eigenvalue. The eigenvector names the direction. The eigenvalue says how much that direction is stretched or shrunk.

---

### 2.1 A Non-Example for Contrast

A vector that is not an eigenvector of the same matrix shows the contrast clearly. Multiplying (1, 1) by the diagonal matrix above gives (2, 3). That points in a different direction from (1, 1) so (1, 1) is not one of this matrix's special directions.

```python
v = np.array([1, 1])
print(M.dot(v))   # a different direction from (1, 1)
# [2 3]
```

---

## 3. Computing Eigenvalues in Code

```python
M = np.array([[2, 0], [0, 3]])
eigenvalues, eigenvectors = np.linalg.eig(M)
print(eigenvalues)
# [2.+0.j 3.+0.j]
print(eigenvalues.real)
# [2. 3.]
```

> **Why the +0.j?**
> 
> Recent NumPy versions return the result of `np.linalg.eig` as complex numbers. `2.+0.j` simply means 2 with an imaginary part of zero. Older NumPy versions print `[2. 3.]` directly. When you know the eigenvalues are real taking `.real` gives the same plain numbers on every version. Section 5 shows a matrix whose eigenvalues really are complex.

This matrix is diagonal and its eigenvalues are exactly its diagonal entries 2 and 3. That is true for every diagonal matrix which makes them a good first example for building intuition.

The function `eig` returns the eigenvalues and eigenvectors together. If you only need the eigenvalues `np.linalg.eigvals` skips the eigenvectors and does a little less work.

---

## 4. A Worked Example By Hand

Diagonal matrices make eigenvalues easy to verify without any real calculation. Multiplying `(1 0)` by the matrix above scales it by exactly 2 and multiplying `(0 1)` scales it by exactly 3 matching the two eigenvalues found above.

```python
v1 = np.array([1, 0])
v2 = np.array([0, 1])
print(M.dot(v1))   # equals 2 * v1
# [2 0]
print(M.dot(v2))   # equals 3 * v2
# [0 3]
```

---

## 5. A Matrix Can Have Multiple Eigenvalues

An n by n matrix has exactly n eigenvalues if you count repeats and allow complex numbers. The 2 by 2 example above had 2 and a 3 by 3 matrix has 3.

```python
M3 = np.array([[4, 0, 0], [0, 1, 0], [0, 0, 7]])
print(np.linalg.eigvals(M3).real)
# [4. 1. 7.]
R = np.array([[0, -1], [1, 0]])     # a 90 degree rotation
print(np.linalg.eigvals(R))         # no real direction survives a rotation
# [0.+1.j 0.-1.j]
```

The rotation matrix R turns every vector by 90 degrees so no real direction stays on its own line. Its eigenvalues are the complex numbers i and minus i. In this course the matrices that matter most are symmetric ones like covariance matrices and those always have real eigenvalues as section 10 explains.

Most matrices do not show their eigenvalues on the diagonal the way a diagonal matrix does. For those you need a real procedure. By hand that means solving a polynomial equation built from the matrix (section 9) which is only practical for 2 by 2 or 3 by 3 examples.

> **A concrete example**
> 
> The 3 by 3 identity matrix from the identity matrix lesson has the eigenvalue 1 repeated three times. Every vector is already an eigenvector of the identity with eigenvalue 1. Repeated eigenvalues like this are common and perfectly valid. They are not a sign of an error.

---

## 6. Negative and Zero Eigenvalues

An eigenvalue does not have to be positive. A negative eigenvalue means the matrix flips that special direction to point the opposite way while still only scaling it. An eigenvalue of exactly zero means the matrix squashes that whole direction to nothing. This connects to the rank of a matrix lesson: a square matrix with an eigenvalue of zero is not full rank and cannot be inverted.

```python
M = np.array([[-2, 0], [0, 5]])
print(np.linalg.eigvals(M).real)
# [-2.  5.]
```

Try this zero eigenvalue connection yourself. Any matrix that was singular in the matrix inverse lesson shows at least one eigenvalue of zero (or a tiny number like 1e-16 from rounding). The two ideas describe the same fact from two different angles. Section 12 shows an example.

| Eigenvalue sign or size | Effect along that direction |
|---|---|
| greater than 1 | stretches vectors further out |
| between 0 and 1 | shrinks vectors toward the origin |
| exactly 0 | collapses that direction entirely matrix is singular |
| negative | flips direction magnitude still scales by the absolute value |

Reading a matrix's eigenvalues against this table gives an instant picture of what the matrix does along its special directions without plotting a single point.

---

## 7. Why Eigenvalues Matter in AI

- Principal component analysis (covered later in this module) ranks directions in data by the size of their eigenvalues with the largest eigenvalue first.
- Stability analysis: whether a repeated process grows or shrinks or stays steady often comes down to whether the size of the relevant eigenvalues is above or below or equal to 1.
- Checking invertibility: a zero eigenvalue means the matrix is singular as in the matrix inverse lesson.

These uses share one thread. Eigenvalues are almost always used to rank or judge directions. The biggest eigenvalue usually means the most important or most dominant or fastest growing direction depending on the context.

---

## 8. Eigenvalues the Determinant and the Trace

Two quick sanity checks come from the determinant and the trace. The trace is the sum of the diagonal entries. The product of all the eigenvalues of a matrix always equals its determinant. The sum of all the eigenvalues always equals its trace.

```python
M = np.array([[4, 1], [2, 3]])
eigenvalues = np.linalg.eigvals(M).real
print(eigenvalues)
# [5. 2.]
print(np.prod(eigenvalues))     # matches det(M) = 4*3 - 1*2
# 10.0
print(np.sum(eigenvalues))      # matches trace(M) = 4 + 3
# 7.0
```

> **A concrete example**
> 
> This gives a fast way to sanity check a list of eigenvalues you found by hand or in code. Add up the diagonal and add up the eigenvalues and confirm the two totals match. If they do not then an eigenvalue was miscalculated or missed.

---

## 9. Where Eigenvalues Actually Come From

Eigenvalues are not guessed. They are the solutions of the characteristic equation `det(M minus lambda times I) = 0` where I is the identity matrix. Rearranging Mv = lambda v into (M minus lambda I)v = 0 shows why. That equation only has a nonzero solution v when the matrix (M minus lambda I) is singular. By the rank and inverse lessons that means its determinant must be zero.

For M = [[4 1] [2 3]] the determinant of M minus lambda I is (4 minus lambda) times (3 minus lambda) minus 1 times 2. That expands to lambda squared minus 7 lambda plus 10 which factors as (lambda minus 5) times (lambda minus 2). So the eigenvalues are 5 and 2. The SymPy library can do this algebra symbolically:

```python
import sympy as sp
M = sp.Matrix([[4, 1], [2, 3]])
lam = sp.symbols("lambda")
char_eq = (M - lam * sp.eye(2)).det()
print(sp.factor(char_eq))
# (lambda - 5)*(lambda - 2)
print(sp.solve(char_eq, lam))
# [2, 5]
```

This is the definition you use by hand: solve the characteristic polynomial for lambda. Then for each root solve the singular system (M minus lambda I)v = 0 to find the matching eigenvector. The eigenvectors lesson next works through that second step on a small matrix.

Numerical libraries do not actually find roots of this polynomial. For large matrices that would be slow and very sensitive to rounding. NumPy calls LAPACK routines that use iterative methods such as the QR algorithm which converge on the eigenvalues directly. The characteristic polynomial is here to explain what those routines compute and not how they compute it.

---

## 10. Eigenvalues of Symmetric Matrices

A symmetric matrix (one that equals its own transpose as in the matrix transpose lesson) always has real eigenvalues and never complex ones. Its eigenvectors can always be chosen to be mutually perpendicular. This is not true of matrices in general as the rotation in section 5 showed. For symmetric matrices use `np.linalg.eigh`. It is faster and always returns real eigenvalues in ascending order.

```python
S = np.array([[2, 1], [1, 2]])          # symmetric: S == S.T
eigenvalues, eigenvectors = np.linalg.eigh(S)
print(eigenvalues)     # both real and in ascending order
# [1. 3.]
print(np.allclose(eigenvectors.T @ eigenvectors, np.eye(2)))   # the eigenvectors are orthogonal
# True
```

Covariance matrices (the matrices PCA works on) are always symmetric by construction. That is why PCA can always rely on clean real eigenvalues and mutually perpendicular eigenvectors to use as new axes.

---

## 11. Eigenvalues and Repeated Matrix Multiplication

Applying a matrix to its own eigenvector again and again is the same as raising its eigenvalue to that power. Since Mv = lambda v it follows that M squared v = lambda squared v and M cubed v = lambda cubed v and so on. Along an eigenvector direction repeated matrix multiplication turns into cheap ordinary exponentiation.

```python
M = np.array([[2, 0], [0, 0.5]])
v = np.array([1, 0])              # an eigenvector with eigenvalue 2
print(np.linalg.matrix_power(M, 10).dot(v))   # 2**10 times v
# [1024.    0.]
```

This one fact explains why some repeated processes blow up and others settle down. If every eigenvalue of a matrix has size below 1 then repeated application shrinks every vector toward zero. If any eigenvalue has size above 1 then repeated application eventually blows up any vector with a component along that direction. The exploding and vanishing gradient problem in recurrent neural networks comes from this same test applied to the recurrent weight matrix.

---

## 12. A Zero Eigenvalue Means Singular

This connects back to the rank and inverse lessons. A square matrix has at least one zero eigenvalue exactly when it is singular which means rank deficient and not invertible. A zero eigenvalue means there is a nonzero direction v with Mv = 0v = 0. The matrix collapses that vector entirely to zero and that is exactly the null space idea from the rank lesson.

```python
M = np.array([[1, 2], [2, 4]])     # the rank deficient matrix from the rank lesson
print(np.linalg.eigvals(M).real)    # one eigenvalue is zero
# [0. 5.]
print(np.linalg.matrix_rank(M))     # one direction collapses
# 1
```

---

## 13. Eigenvalues in Covariance and PCA

Section 7 flagged PCA as a major use case and this section makes the link concrete. Compute the covariance matrix of a dataset and find its eigenvalues. They rank every direction in the data by how much variance lies along it. The eigenvector attached to the largest eigenvalue is the direction along which the data varies the most. That is the first principal component.

```python
rng = np.random.default_rng(0)
X = rng.standard_normal((200, 3)) @ np.diag([3, 1, 0.2])   # spreads of 3 and 1 and 0.2
cov = np.cov(X.T)
eigenvalues, eigenvectors = np.linalg.eigh(cov)
print(eigenvalues[::-1])   # largest first: close to 9 and 1 and 0.04
# [9.29593305 1.00187834 0.03782129]
```

> **A concrete example**
> 
> The eigenvalues come out close to 9 and 1 and 0.04 which are the squares of the spreads 3 and 1 and 0.2 used to build the data. So the first direction alone carries about 90 percent of the total variance. The second carries a small remainder and the third is nearly flat and safe to drop. This is how PCA decides how many dimensions to keep. The PCA intuition lesson at the end of this module covers it in full.

The same ranking by eigenvalue idea extends beyond PCA to spectral clustering and graph based methods. Wherever a symmetric matrix of pairwise relationships needs to be reduced to its most informative few directions eigenvalues do the ranking.

---

## 14. A Second Worked Example

```python
A = np.array([[3, 0], [0, -1]])
print(np.linalg.eigvals(A).real)
# [ 3. -1.]
```

| Matrix | Eigenvalues | What they say |
|---|---|---|
| [[3 0] [0 -1]] | 3 and -1 | One direction stretches by 3 and the other flips and keeps its length |
| [[4 1] [2 3]] | 5 and 2 | Both special directions stretch so the matrix is invertible with determinant 10 |
| [[1 2] [2 4]] | 0 and 5 | One direction collapses so the matrix is singular |

---

## 15. Practice: Verify an Eigenvalue by Hand

Take the matrix [[5 4] [1 2]] and the claimed eigenvalue 6 with eigenvector (4, 1). Confirm the relationship by hand before checking with code. Multiply the matrix by the vector and check that the result equals 6 times the original vector. The first entry is 5 times 4 plus 4 times 1 which is 24. The second is 1 times 4 plus 2 times 1 which is 6.

```python
M = np.array([[5, 4], [1, 2]])
v = np.array([4, 1])
print(M.dot(v))
# [24  6]
print(6 * v)         # the same so 6 is an eigenvalue
# [24  6]
```

- Multiplying M by v by hand reinforces the mechanics behind the eigenvalue equation from section 1.
- Matching the result against 6 times v directly practices the definition of what makes a vector an eigenvector first shown in section 2.

---

## 16. Common Mistakes

- Assuming every vector has an eigenvalue relationship with a given matrix only the specific eigenvectors do.
- Forgetting that a zero eigenvalue signals a singular non-invertible matrix directly connecting to the matrix inverse and rank lessons.
- Confusing the eigenvalue a single scaling number with the eigenvector the actual special direction it applies to covered in the next lesson.

---

## Key Takeaway

An eigenvalue is the number lambda in `Mv = lambda v` describing exactly how much a matrix stretches shrinks or flips one of its special directions without changing that direction to something else entirely. An n by n matrix can have up to n such eigenvalues and a zero eigenvalue is a direct signal that the matrix is singular.

Eigenvalues also give fast diagnostics. They tell you whether a matrix is invertible and whether repeating a process explodes or settles down and how much variance a direction in a dataset carries.

This one number carries a lot of weight in AI. It ranks directions in data for PCA and shows whether a repeated process is stable and gives an instant invertibility check.

The eigenvectors lesson picks up from here with the direction vectors that pair with each eigenvalue. The orthogonality and singular value decomposition and PCA lessons ahead all build on these ideas.

