# Rank of Matrix

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/rank-of-matrix

Rank answers a question that sounds abstract but matters constantly: how much independent and non redundant information does a matrix really contain? Two matrices can have exactly the same shape while holding very different amounts of real information. Rank is the number that captures that difference. You met it briefly in the matrix inverse lesson as the reason a singular matrix cannot be inverted.

![A matrix branching into rank that is either full rank or rank deficient](../images/rank-of-matrix/1785178416174-987098592.png)

*This lesson covers exactly what separates these two cases.*

---

## 1. What Rank Actually Counts

The **rank** of a matrix is the number of independent rows it contains. A row is independent if it cannot be built by scaling the other rows and adding them together. Such a combination is called a linear combination.

You can count columns instead of rows and the rank always comes out the same. This is not obvious at first but it holds for every matrix. So the number of independent rows always equals the number of independent columns.

Rank is always a whole number. It can never be larger than the smaller of the row count and the column count. Section 3 returns to this limit.

---

## 2. A Row That Adds Nothing New

Consider a matrix where one row is simply a scaled copy of another. That second row carries no new information at all it is entirely predictable once the first row is known.

![A 2 by 2 matrix where the second row is exactly twice the first row](../images/rank-of-matrix/inline-33.svg)

*Even though this matrix has 2 rows it only really contains 1 independent direction of information.*

```python
import numpy as np
M = np.array([[1, 2], [2, 4]])
print(np.linalg.matrix_rank(M))   # 1 and not 2
# 1
```

---

## 3. Full Rank vs Rank Deficient

A matrix has **full rank** when its rank equals the smaller of its row count and column count. Every row (or column) then contributes independent information. A matrix with a lower rank than that is called **rank deficient**.

The smaller of the two counts matters because rank can never exceed either one. A 2 by 5 matrix for example can have rank at most 2. There are only 2 rows that could be independent however many columns exist.

---

### 3.1 Checking Three Matrices Side by Side

| Matrix | Shape | Rank | Full rank? |
|---|---|---|---|
| [[1 0] [0 1]] | 2 by 2 | 2 | Yes because it matches min(2 2) = 2 |
| [[1 2] [2 4]] | 2 by 2 | 1 | No so it is rank deficient |
| [[1 0 0] [0 1 0]] | 2 by 3 | 2 | Yes because it matches min(2 3) = 2 |

The third row confirms the rule from earlier in this section. A 2 by 3 matrix can never exceed rank 2 however its 3 columns are chosen. So reaching rank 2 already means it is full rank.

---

## 4. Computing Rank in Code

```python
A = np.array([[1, 0, 2], [0, 1, 3], [1, 1, 5]])
print(np.linalg.matrix_rank(A))   # 2 even though A is 3 by 3
# 2
```

Notice this result: a 3 by 3 matrix does not automatically have rank 3. Here the third row equals the first row plus the second row. It adds no new independent information so the rank stops at 2.

> **A concrete example**
> 
> The matrix [[1 0 2] [0 1 3] [1 1 5]] looks full size at first glance. Its dependency is harder to see than in section 2 because the third row is a combination of two other rows and not just a scaled copy of one. Checks like this are why real code relies on `matrix_rank` instead of inspection.

---

## 5. Rank and Invertibility

This connects directly to the matrix inverse lesson: a square matrix is invertible exactly when it has full rank. The singular matrix from that lesson had one row that was a multiple of another. Its rank was lower than its size and that is precisely why no inverse existed.

```python
singular = np.array([[1, 2], [2, 4]])
print(np.linalg.matrix_rank(singular))   # less than 2 so it cannot be inverted
# 1
```

This gives a useful diagnostic habit. When a matrix inversion fails unexpectedly compare its rank with its size. That tells you whether the problem is a true mathematical impossibility (a rank deficient matrix) or something else such as the nearly singular case from the matrix inverse lesson.

---

## 6. Rank as True Dimensionality

A useful way to think about rank: it tells you how many independent directions the data in a matrix really spans whatever number of rows or columns it is stored with. A dataset stored as 100 columns but with rank 5 is really 5 dimensional information using 100 columns of storage.

This reading of rank as dimension is the bridge to the basis and dimension lesson later in this module. There dimension and basis and independent direction all describe the same structure from slightly different angles.

---

### 6.1 A Concrete Example

> **Worked scenario**
> 
> A spreadsheet that records the length of the same objects in centimetres and in inches has 2 columns but rank 1. One column is always 2.54 times the other. A new column raises the rank only when it is not simply derived from the existing columns.

---

## 7. Where Rank Matters in AI

- Detecting redundant features in a dataset: columns that add storage but no new independent information.
- Low rank approximation: deliberately replacing a large matrix with a lower rank version that keeps most of its important structure in far less storage. The SVD lesson explores this fully.
- Diagnosing why a matrix inversion or a linear system solve failed: a rank check is one of the first things to try.

This is also why checking for highly correlated features is a standard early step in preparing data for a machine learning model. Two features that are nearly exact multiples of each other make the feature matrix close to rank deficient. They add storage and compute cost without adding much new information.

Compression and redundancy detection and cheap fine tuning (section 11) all make the same move. Find the small number of independent directions a large matrix really relies on. Then work with that small number instead of the full size.

---

## 8. Row Space Column Space and Null Space

Rank connects to three related ideas used throughout linear algebra. The row space is the set of every combination the rows can produce. The column space is the same idea for columns. The null space is the set of every vector that the matrix sends to the zero vector. Rank is the dimension of the row space and that always equals the dimension of the column space however lopsided the matrix looks.

> **A concrete example**
> 
> For the matrix [[1 2] [2 4]] used earlier the null space contains every vector of the form (x, negative half x). The matrix maps every such vector to (0, 0). This matches the rank of 1: one input direction is preserved and the other direction is collapsed into the null space.

---

### 8.1 The Rank Nullity Theorem

For a matrix with n columns the rank plus the dimension of the null space always adds up to exactly n. A 3 column matrix with rank 2 must have a 1 dimensional null space. A 3 column matrix with rank 3 has a null space containing only the zero vector. This one equation ties together how much information a matrix keeps and how much it throws away.

---

## 9. Rank and Systems of Linear Equations

Rank decides whether a system of linear equations has exactly one solution or no solution or infinitely many. Compare the rank of the coefficient matrix A with the rank of the augmented matrix (A with the answer column b attached on the right). That tells you which case you are in before you do any solving.

| Comparison | What it means | Solutions |
|---|---|---|
| rank(A) = rank(A\|b) = number of unknowns | every unknown is pinned down | exactly one solution |
| rank(A) = rank(A\|b) < number of unknowns | some freedom remains | infinitely many solutions |
| rank(A) < rank(A\|b) | the equations contradict each other | no solution |

This is the rank deficiency from section 3 showing up in practice. If the coefficient matrix has fewer independent rows than there are unknowns it cannot pin down every unknown on its own. The system then has either no solution or infinitely many and never exactly one.

---

## 10. Low Rank Approximation

Many real matrices are technically full rank but only barely. Most of their information lives in a few dominant directions and the rest is small noise. Replacing such a matrix with the closest matrix of a smaller chosen rank is called low rank approximation. It is one of the most widely used compression tricks in applied machine learning.

```python
import numpy as np
A = np.array([[1, 0, 2], [0, 1, 3], [1, 1, 5]])   # the rank 2 matrix from section 4
U, S, Vt = np.linalg.svd(A)
print(S.round(4))          # one value is zero because the rank is 2
# [6.4012 1.0124 0.    ]
k = 2
A_approx = U[:, :k] @ np.diag(S[:k]) @ Vt[:k, :]   # closest rank 2 matrix to A
print(np.allclose(A, A_approx))
# True
```

Because A already has rank 2 its best rank 2 approximation reproduces it exactly. Two directions are enough. Choosing k = 1 would keep only the strongest direction and give an approximation with some error. Do not worry about U and S and Vt yet. The SVD lesson explains them.

This is the mechanism behind image compression and recommendation systems and topic modelling. Keep the few directions that carry most of the signal and discard the rest as an acceptable approximation. The singular value decomposition lesson later in this module covers exactly how that closest lower rank matrix is computed.

---

## 11. Rank in Neural Network Weight Matrices

Rank shows up directly in how large language models get fine tuned cheaply today. A technique called LoRA (low rank adaptation) freezes a pretrained weight matrix and learns a small correction on top of it. The correction is the product of two much smaller matrices which forces it to have low rank.

> **A concrete example**
> 
> A weight matrix of size 4096 by 4096 has over 16 million entries. A rank 8 correction built from a 4096 by 8 matrix times an 8 by 4096 matrix has only 65536 learnable entries. That is 256 times fewer. Yet it can still capture the main directions that matter for adapting the model to a new task.

The bet behind LoRA is the low rank idea from section 10. The useful adjustment a model needs for a new task rarely needs full rank freedom. A handful of directions captures most of the benefit at a small fraction of the storage and compute cost.

---

## 12. Rank and the Determinant

A square matrix has full rank exactly when its determinant is nonzero. It is rank deficient exactly when its determinant is zero. This gives a second way to check the link between rank and invertibility from section 5.

```python
singular = np.array([[1, 2], [2, 4]])
print(np.linalg.det(singular))            # zero so the matrix is rank deficient
# 0.0
print(np.linalg.matrix_rank(singular))    # agrees: rank 1 and not 2
# 1
```

In practice the determinant is a poor substitute for a rank check on anything but small matrices. For large matrices it can come out as a tiny nonzero number purely from floating point rounding even when the matrix is rank deficient in theory. It can also be tiny for a perfectly healthy matrix: the 100 by 100 matrix with 0.1 on its diagonal has determinant 1e-100 yet full rank. Section 13 covers how rank is computed safely.

---

## 13. Numerical Rank and Floating Point Tolerance

Rank is an exact mathematical property but computers work in floating point. A value that should be exactly zero often comes out as something like 0.0000000003 after rounding. So rank functions do not test for exact zero. `np.linalg.matrix_rank` computes the singular values of the matrix (covered in the SVD lesson) and counts how many are larger than a small tolerance.

```python
A = np.array([[1, 2], [2, 4.0000001]])   # almost but not exactly rank deficient
print(np.linalg.svd(A, compute_uv=False))  # the second singular value is tiny
# [5.00000008e+00 2.00000004e-08]
print(np.linalg.matrix_rank(A))            # the default tolerance still counts it
# 2
print(np.linalg.matrix_rank(A, tol=1e-6))  # a looser tolerance treats it as zero
# 1
```

> **A concrete example**
> 
> NumPy's default tolerance is the largest singular value times the larger dimension times machine epsilon (about 2.2e-16). Here that is about 2e-15. It absorbs rounding noise from the computation itself but not a real difference of 1e-7 in the data. So the default reports rank 2. If your rows differ only by measurement noise then pass a `tol` that matches the noise level in your data. Then near duplicates are counted as one direction.

---

## 14. Rank in Data Matrices

Arrange a dataset as a matrix with one row per sample and one column per feature. The rank then tells you how many features contribute independent information as distinct from how many columns the spreadsheet has. A dataset with 50 columns but rank 12 is really a 12 dimensional dataset dressed up in 50 columns.

This is why rank checks are a standard early step in a machine learning pipeline next to the correlated feature check from section 7. A rank deficient feature matrix wastes compute on redundant columns. It can also break algorithms that need full column rank. Ordinary least squares linear regression is the classic case: without full column rank X^T X cannot be inverted and the weights have no single answer.

---

## 15. A Worked Example

```python
B = np.array([[2, 4, 6], [1, 2, 3], [0, 1, 1]])
print(np.linalg.matrix_rank(B))   # row 1 is exactly 2 times row 2
# 2
```

Spot the dependency by eye before trusting the code output. Here row 1 is exactly twice row 2 and you can see it directly in the numbers. Building this habit makes code results easier to sanity check.

---

## 16. Common Mistakes

- Assuming a matrix rank always equals its row count or column count it is only an upper bound not a guarantee.
- Confusing a rank-deficient matrix with an incorrectly sized one rank deficiency is about redundant content not a shape mismatch.
- Forgetting to check rank when a matrix inversion unexpectedly fails a low rank is one of the most common root causes.

---

## 17. Practice: Find the Rank by Eye

Before running any code look at the matrix [[1 2 3] [2 4 6] [0 1 1]] and try to spot a dependency among the rows the way section 2 and section 8 demonstrated. Once you have a guess confirm it with `np.linalg.matrix_rank()`.

```python
A = np.array([[1, 2, 3], [2, 4, 6], [0, 1, 1]])
print(np.linalg.matrix_rank(A))   # row 2 is exactly 2 times row 1
# 2
```

- Spotting the dependency by eye first builds the same intuition section 8 relies on for row space and null space.
- Confirming with code afterward builds trust that the eye-spotted answer generalizes to matrices too large to inspect by hand.

---

## Key Takeaway

Rank counts how many truly independent rows or columns a matrix actually has that can be less than its row or column count whenever some rows are just scaled combinations of others. A matrix is full rank when every row genuinely contributes new information and rank deficient otherwise.

This one number connects to invertibility because a square matrix can only be inverted if it has full rank. It also connects to true dimensionality which the singular value decomposition and PCA lessons later in this module build on to compress data that looks larger than the information it contains.

On real floating point data rank checks always use a tolerance instead of an exact zero test. Choose that tolerance to match the noise you want to ignore.

Whenever a matrix behaves unexpectedly check its rank early. Typical signs are an inversion that fails or regression weights that come out huge and unstable.

The next lesson covers eigenvalues which describe how a matrix stretches its special directions. A zero eigenvalue is one more sign that a square matrix is rank deficient. Rank also reappears in the projection and singular value decomposition and PCA lessons.

