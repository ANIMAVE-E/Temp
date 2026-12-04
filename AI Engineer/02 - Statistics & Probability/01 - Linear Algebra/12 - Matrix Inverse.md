# Matrix Inverse

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/matrix-inverse

Division does not exist as its own operation for matrices. There is no way to write A divided by B directly. The **inverse** is how matrices get the same effect: multiplying by the inverse of a matrix undoes multiplying by that matrix. It is the matrix version of dividing.

![A matrix multiplied by its inverse producing the identity matrix](../images/matrix-inverse/1785178407417-336580065.png)

*The defining property of an inverse covered fully in this lesson.*

This lesson ties together several earlier ones. Later in it you will see the normal equation for linear regression. That formula uses X transpose X which is the always symmetric matrix from the transpose lesson.

---

## 1. What an Inverse Undoes

The inverse of a matrix A is written `A^-1`. It is defined by one property: multiplying A by its inverse gives the identity matrix I. The identity is a square matrix with 1 on every diagonal entry and 0 everywhere else. It plays the role of the number 1 for matrices and the next lesson covers it fully. In symbols `A times A^-1 equals I` and also `A^-1 times A equals I`.

```python
import numpy as np
A = np.array([[2, 0], [0, 4]])
A_inv = np.linalg.inv(A)
print(A_inv)
# [[0.5  0.  ]
#  [0.   0.25]]
print(A.dot(A_inv))
# [[1. 0.]
#  [0. 1.]]
```

The condition holds in both multiplication orders. That is worth noting because matrix multiplication is not commutative in general. An inverse works from either side. For a square matrix there is also only ever one inverse so it makes sense to talk about the inverse of A.

Connect this to ordinary numbers for intuition. The inverse of 5 is 1/5 because 5 times 1/5 equals 1. The matrix inverse is the same idea. A whole matrix plays the undoing role and the identity matrix plays the role that 1 plays for numbers.

One number has no inverse: zero. Nothing multiplied by zero can ever give 1. Singular matrices are the matrix version of this situation. So a matrix with no inverse is not a strange edge case. It mirrors something you already know from arithmetic.

---

## 2. Only Square Matrices Can Have an Inverse

An inverse only exists for square matrices: matrices with the same number of rows as columns. A non-square matrix like a 3 by 5 matrix has no inverse. No matrix can multiply with it in both orders and give an identity matrix both times.

The shapes alone do not rule it out. A (3, 5) matrix times a (5, 3) matrix gives a (3, 3) result and the reverse order gives a (5, 5) result. Both multiplications are allowed. The problem is that both results would have to be identity matrices. The (5, 5) product passes through a 3 dimensional middle step so it can carry at most 3 independent directions. The 5 by 5 identity needs 5. So it can never be reached. The rank lesson later in this module makes this idea precise.

This surprises some newcomers. A perfectly reasonable rectangular matrix such as a dataset with more rows than columns has no inverse. It is not flawed. The definition of an inverse only makes sense for square matrices.

So the shape is a quick first check. If a matrix is not square there is no need to compute a determinant or check for singularity because the answer is already settled.

---

## 3. Not Every Square Matrix Has One

Being square is necessary but not enough. A square matrix with no inverse is called **singular**. This happens when its rows or columns are not fully independent of each other. The rank of a matrix lesson covers this in more depth.

```python
singular = np.array([[1, 2], [2, 4]])   # second row is exactly 2 times the first
try:
    np.linalg.inv(singular)
except np.linalg.LinAlgError as e:
    print(e)
# Singular matrix
```

An intuitive way to picture a singular matrix: it squashes space into a lower dimension. For example it can flatten the whole 2D plane onto a single line. Many different input points land on the same output point. Once that happens there is no way to tell which input you started from. That is why no inverse can exist.

Try building one more singular matrix yourself. Make one row an exact multiple of another. Then confirm that its determinant is zero and that inverting it raises the error.

---

---

### 3.1 A Quick Determinant Check

A fast way to check invertibility without computing the full inverse is the **determinant**. It is a single number computed from a square matrix. A determinant of zero means the matrix is singular and has no inverse. Any other value means an inverse exists.

```python
print(np.linalg.det(singular))   # zero so it is singular
# 0.0
print(np.linalg.det(A))          # nonzero so A is invertible
# 7.999999999999998
```

Notice the second result is 7.999999999999998 and not exactly 8. NumPy computes determinants with floating point arithmetic so tiny rounding errors appear. This is also why real code compares a determinant against a small tolerance instead of testing for exactly zero. For a 2 by 2 matrix [[a b] [c d]] you can compute it by hand as a times d minus b times c. For A that is 2 times 4 minus 0 times 0 which is 8.

Determinants extend to larger matrices too but the hand calculation grows quickly past 3 by 3. Real code always uses `np.linalg.det` for anything beyond a small example.

### 3.2 Connecting This to Rank

This foreshadows the rank of a matrix lesson. A singular matrix always has a rank lower than its size. At least one of its rows or columns is redundant because it is built from the others.

```python
singular = np.array([[1, 2], [2, 4]])
print(np.linalg.matrix_rank(singular))   # 1 and not 2 so one row is redundant
# 1
```

Checking rank and checking invertibility ask the same question in two ways: is every row or column contributing independent information? A square matrix is invertible exactly when its rank equals its size.

---

## 4. Computing an Inverse in Code

Real code almost never derives an inverse by hand beyond the smallest examples. It calls a library function. For a 2 by 2 matrix [[a b] [c d]] the inverse is 1 divided by the determinant times [[d -b] [-c a]]. For B below the determinant is 4 times 6 minus 7 times 2 which is 10.

```python
B = np.array([[4, 7], [2, 6]])
B_inv = np.linalg.inv(B)
print(B_inv)
# [[ 0.6 -0.7]
#  [-0.2  0.4]]
```

Verify any computed inverse the same way every time. Multiply it back against the original matrix and confirm you get the identity. `np.eye(2)` builds the 2 by 2 identity and `np.allclose` allows for tiny floating point errors:

```python
print(np.allclose(B.dot(B_inv), np.eye(2)))
# True
```

Run this check whenever an inverse feeds into something important. Catching a mistake right after computing an inverse is far cheaper than finding it several steps later.

Inverting an n by n matrix takes roughly n cubed operations. Doubling the size makes it about eight times slower while adding two matrices only gets four times slower. That is why production systems avoid recomputing an inverse inside a hot code path.

---

## 5. Why Inverses Matter: Solving Linear Systems

Given an equation `Ax = b` where A and b are known and x is unknown multiplying both sides by `A^-1` isolates x directly: `x = A^-1 b`. This is the matrix version of dividing both sides of an ordinary equation to solve for an unknown.

```python
A = np.array([[2, 0], [0, 4]])
b = np.array([6, 8])
x = np.linalg.inv(A).dot(b)
print(x)
# [3. 2.]
```

Check this by hand. The equation says some vector x transformed by A gives b. Here A doubles the first entry and multiplies the second by 4. So x must be [3 2] because 2 times 3 is 6 and 4 times 2 is 8. Multiplying by A inverse undoes what A did and leaves x on its own.

This kind of equation shows up constantly across engineering and science: an unknown vector transformed by a known matrix gives a known result. That is why the inverse belongs in this module. In practice real code usually reaches for a specialised solver instead of the inverse itself as the next section shows.

Try a 3 by 3 system on paper once. You will quickly see why every real system beyond textbook examples relies on computational tools.

---

### 5.1 Why Not Always Use This Approach

> **A practical caveat**
> 
> Computing a full inverse costs more and is often less numerically stable than a dedicated solver for the Ax = b problem. That is why most production code calls a solver such as `np.linalg.solve` instead of computing A inverse. The inverse based formula is still the clearest way to understand what is happening.

```python
x = np.linalg.solve(A, b)   # solves Ax = b without forming the inverse
print(x)
# [3. 2.]
```

---

### 5.2 A Preview: The Normal Equation

This pattern lets linear regression be solved in one direct step instead of through iterative training. The best fit weights for a dataset come from a formula called the normal equation: `weights = (X^T X)^-1 X^T y`. It combines transpose and matrix multiplication and inverse into one closed form answer. Here X has a column of ones for the intercept and the data lies exactly on the line y = 1 + 2x:

```python
X = np.array([[1, 1], [1, 2], [1, 3], [1, 4]], dtype=float)
y = np.array([3, 5, 7, 9], dtype=float)
weights = np.linalg.inv(X.T @ X) @ X.T @ y
print(weights)                                # intercept then slope
# [1. 2.]
print(np.linalg.solve(X.T @ X, X.T @ y))      # same answer with a solver
# [1. 2.]
```

This formula gives an exact answer in one step. But it has real costs at scale. X^T X is a features by features matrix so inverting it grows roughly with the cube of the number of features. That is one reason iterative approaches like gradient descent are used for large models even though this direct formula exists.

---

### 5.3 Why Regression Needs This Specific Formula

Linear regression looks for one set of weights that best fits the whole dataset. That means one equation per data point and often thousands of them. Usually no single weight vector satisfies all of them exactly. The normal equation gives the weights with the smallest total squared error. It needs the matrix inverse because isolating the weight vector means undoing a matrix multiplication.

It is worth appreciating that this closed form solution exists at all. Many optimization problems later in the course have no direct formula and need iterative methods like gradient descent. Linear regression is a special and unusually clean case.

---

## 6. Numerical Caution: Nearly Singular Matrices

A matrix that is invertible in theory but very close to singular can produce an inverse with huge unstable numbers. Small rounding errors in the input can then lead to wildly different results. This sensitivity is measured by the condition number. Libraries offer safer tools for these cases such as solvers and the pseudo-inverse.

> **A practical habit**
> 
> When an inverse based calculation produces suspiciously large or unstable numbers check the condition number first. Use `np.linalg.cond` before assuming the rest of the pipeline is broken.

```python
A = np.array([[1, 1], [1, 1.0001]])
print(np.linalg.det(A))     # very close to zero
# 9.99999999999889e-05
print(np.linalg.cond(A))    # a large condition number is a warning sign
# 40002.000074949116
```

A rough rule of thumb: you can lose about log10 of the condition number in digits of accuracy. A condition number of 40000 costs around 4 to 5 of the roughly 16 digits a float64 holds. A condition number close to 1 means a well behaved matrix whose inverse you can trust.

Take this seriously in any pipeline that processes real world noisy data. Measurement error or highly correlated features can quietly push a reasonable looking matrix close to singular. Two features that are almost copies of each other make X^T X nearly singular in exactly this way.

---

### 6.1 The Pseudo-Inverse: A Safer Alternative

For matrices that are singular or non-square or numerically unstable there is a related tool called the pseudo-inverse. NumPy computes it with the singular value decomposition which has its own lesson later in this module. Instead of failing it gives the best possible answer in the least squares sense.

```python
M = np.array([[1, 2], [2, 4], [3, 6]])   # not even square
M_pinv = np.linalg.pinv(M)
print(M_pinv.shape)   # works where a true inverse cannot be defined
# (2, 3)
```

The pseudo-inverse does not make every problem disappear. It gives the closest possible answer in a precise mathematical sense. A nearly singular matrix can still give a pseudo-inverse that needs careful interpretation.

Non-square matrices are the normal case in real data: a dataset usually has many more examples than features. For a data matrix X the product `np.linalg.pinv(X) @ y` gives the same least squares weights as the normal equation. For the X and y from section 5.2 it returns [1. 2.] again. It still works when X^T X is singular such as when two features are exact copies.

---

## 7. A Worked Example

```python
M = np.array([[3, 1], [2, 2]])
M_inv = np.linalg.inv(M)
print(M_inv)
# [[ 0.5  -0.25]
#  [-0.5   0.75]]
print(M.dot(M_inv))
# [[1.00000000e+00 1.11022302e-16]
#  [2.22044605e-16 1.00000000e+00]]
print(np.allclose(M.dot(M_inv), np.eye(2)))
# True
```

Notice the inverse has negative and fractional numbers even though M has only positive whole numbers. An inverse rarely looks like the matrix it came from. Also notice the product is not printed as a clean identity. Values like 1.1e-16 are floating point rounding errors that are effectively zero. That is exactly why the check uses `np.allclose`.

This example uses less obvious numbers on purpose. Diagonal matrices make the inverse easy to guess so it is worth confirming the same property holds for a general matrix.

---

## 8. Practice: Verify This Inverse

Given M = [[2 0] [0 5]] verify that [[0.5 0] [0 0.2]] is genuinely its inverse before checking below.

> **Answer**
> 
> Multiplying M by the proposed inverse gives [[2 times 0.5 0] [0 5 times 0.2]] that is [[1 0] [0 1]] exactly the identity matrix confirming the proposed inverse is correct.

Use this verification habit whenever an inverse is given to you rather than computed by you. It applies to a textbook answer or a colleague's code or an unfamiliar library alike.

Diagonal matrices make a good first practice case. Their inverse is found by replacing each diagonal entry with its reciprocal. This shortcut only works for diagonal matrices with no zero on the diagonal.

---

## 9. Common Mistakes

- Trying to invert a non-square matrix only square matrices can have an inverse at all.
- Assuming every square matrix has an inverse a singular matrix determinant exactly zero never does.
- Computing an inverse just to solve Ax = b when a direct linear system solver is both faster and numerically more stable for that specific purpose.
- Trusting an inverse computed from a nearly singular matrix without checking the determinant or condition number first.

Review this list before relying on any inverse based calculation in a real pipeline. Do it especially when a new dataset or matrix source is introduced because assumptions that held for earlier matrices may not hold for new ones.

When a calculation fails with a message about a singular matrix do not assume the code is broken. Check the data feeding into that matrix first. A duplicated column or a constant feature is a common cause.

---

## Key Takeaway

The inverse of a square matrix A is written A^-1. It multiplies with A in either order to give the identity matrix and works as the matrix version of division. Only square matrices can have one. Even among square matrices a singular matrix with determinant zero has none.

Inverses let a linear equation Ax = b be solved directly as x equals A inverse times b. The same idea gives the closed form normal equation for linear regression. Real numerical code prefers solvers and stays alert to matrices that are invertible in theory but dangerously close to singular.

The identity matrix lesson comes next. It covers the target every inverse is built to reach. After that the rank lesson explains exactly when that target can be reached.

