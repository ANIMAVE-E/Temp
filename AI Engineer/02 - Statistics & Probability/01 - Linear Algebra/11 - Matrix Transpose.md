# Matrix Transpose

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/matrix-transpose

Transpose was previewed briefly in the scalars vectors and matrices lesson: flip every row into a column and every column into a row. You also saw it in the matrix multiplication lesson as `W.T`. This lesson goes deeper into the properties that make transpose so useful and the places it shows up in real AI code.

![A matrix being transposed with its rows and columns swapped](../images/matrix-transpose/1785178402803-917746116.png)

*The core operation this lesson explores in depth.*

---

## 1. What Transpose Does

The transpose of a matrix written `A^T` swaps rows and columns: the number that lived at row i column j moves to row j column i.

```python
import numpy as np
A = np.array([[1, 2, 3], [4, 5, 6]])
print(A.shape)     # (2, 3)
print(A.T.shape)   # (3, 2)
print(A.T)
# [[1 4]
#  [2 5]
#  [3 6]]
```

Transposing a matrix that is not square works fine. It simply swaps the two dimensions. A 5 by 2 matrix transposes into a 2 by 5 matrix so the shape is mirrored just as much as the content.

It helps to picture the grid flipping over its main diagonal: the line of entries from the top left corner to the bottom right. Everything above that line moves below it and everything below moves above. The diagonal entries never move.

Try this on a square matrix too. Transposing usually changes a square matrix. Only a symmetric matrix stays the same and section 4 covers those.

---

## 2. Transpose of a Vector

Transposing a row vector produces a column vector and transposing a column vector produces a row vector exactly the row-versus-column distinction covered in the scalars vectors and matrices lesson.

```python
row = np.array([[4, 3]])       # shape (1, 2)
col = row.T
print(col.shape)                # (2, 1)
```

This matters for the dot product written in matrix notation in section 5. The expression `a^T b` only works as ordinary matrix multiplication once a has been turned into a row.

There is one NumPy surprise here. A plain 1D array of shape (n,) has no row or column orientation. So `.T` returns it unchanged. To get a real column use `reshape(-1, 1)` or `x[:, None]`:

```python
x = np.array([4, 3])            # shape (2,)
print(x.T.shape)                 # .T does nothing to a 1D array
# (2,)
print(x.reshape(-1, 1).shape)    # an explicit column
# (2, 1)
```

A quick habit worth building: when a shape error shows dimensions that look swapped compared to what you expected then transposing one of the operands is very often the fix. For example you see (3, 1) when you meant (1, 3).

This orientation question is also why scikit-learn asks for input data as a 2D array even when you have a single feature. A shape like (n, 1) clearly means n examples with one feature each while a plain (n,) shape is ambiguous. That is where the familiar `reshape(-1, 1)` fix comes from.

Take these orientation differences seriously because they are easy to overlook. The numbers in a (2,) vector and its (1, 2) and (2, 1) versions are identical. Only the surrounding structure differs. Yet that difference can produce a confusing error far from where the actual mistake happened.

---

## 3. Key Properties

A handful of rules about transpose come up constantly and are worth knowing by name:

- Transposing twice returns the original matrix: (A^T)^T equals A.
- The transpose of a sum is the sum of the transposes: (A + B)^T equals A^T + B^T.
- The transpose of a product reverses the order: (AB)^T equals B^T A^T not A^T B^T.

Verify each rule with a tiny snippet the first time you use it. Real derivations in papers and textbooks often chain several of these rules in a single line of algebra so trusting them blindly is how small mistakes creep in.

---

### 3.1 Why Product Transpose Reverses Order

This is easiest to see by checking shapes. If A is (m, n) and B is (n, p) then AB is (m, p) and its transpose is (p, m). Now try B^T A^T: B^T is (p, n) and A^T is (n, m). Multiplying them in that order gives (p, m) which matches. Trying A^T B^T instead would be (n, m) times (p, n). That does not even line up unless m happens to equal p.

```python
A = np.array([[1, 2], [3, 4], [5, 6]])   # (3, 2)
B = np.array([[2, 1], [0, 3]])            # (2, 2)
AB = A.dot(B)                             # (3, 2)
print(np.array_equal(AB.T, B.T.dot(A.T)))
# True
try:
    A.T.dot(B.T)                          # (2, 3) times (2, 2)
except ValueError:
    print("A.T times B.T does not line up")
# A.T times B.T does not line up
```

The shapes check is a quick memory aid and the code confirms the values match too. The reversal is easy to state but easy to forget under pressure. This is especially true when a derivation multiplies and transposes several matrices in sequence. Think of putting on socks and then shoes: to undo it you take off the shoes first.

---

### 3.2 A Fourth Property: Transpose and Scalars

One more property worth knowing: transposing a matrix that has been scaled by a number gives the same result as scaling the transpose `(k times A)^T` equals `k times A^T`. Scalars simply pass through the transpose operation untouched.

```python
A = np.array([[1, 2], [3, 4]])
k = 5
print((k * A).T)
print(k * A.T)   # identical result either way
# [[ 5 15]
#  [10 20]]
# [[ 5 15]
#  [10 20]]
```

Treat these four properties as one small toolkit rather than four unrelated facts.

---

## 4. Symmetric Matrices

A matrix that is exactly equal to its own transpose `A equals A^T` is called **symmetric**. Every value mirrors perfectly across the diagonal running from the top-left corner to the bottom-right.

![A 3 by 3 matrix where matching colored cells across the diagonal hold identical values](../images/matrix-transpose/inline-30.svg)

*The diagonal itself in grey never needs to match anything but itself; every other pair mirrors.*

```python
A = np.array([[1, 2, 3], [2, 5, 4], [3, 4, 9]])
print(np.array_equal(A, A.T))   # True, this matrix is symmetric
```

> **Where symmetric matrices come from**
> 
> Covariance matrices which the PCA lesson at the end of this module relies on are always symmetric by construction. That is one of the properties that makes them so convenient to work with.

Check symmetry with code rather than by eye for anything bigger than a tiny matrix. A single mismatched pair off the diagonal is enough to break symmetry and it is easy to miss. For floating point results use `np.allclose(A, A.T)` instead of exact equality.

A useful contrast: a matrix that equals the negative of its own transpose (`A equals negative A^T`) is called skew-symmetric. Every entry on its diagonal must be zero because a number can only equal its own negative if it is zero.

```python
A = np.array([[0, 2, -1], [-2, 0, 3], [1, -3, 0]])
print(np.array_equal(A, -A.T))   # True, this matrix is skew-symmetric
print(np.diagonal(A))            # [0 0 0], confirming the diagonal is all zeros
```

Watch for one pattern in particular. Any matrix built by multiplying a matrix by its own transpose is guaranteed to be symmetric. Covariance matrices are built exactly this way: centre the data matrix X by subtracting each column's mean and then compute X^T X divided by (n minus 1).

Symmetric matrices are common in AI work. Whenever you measure a symmetric relationship between every pair of items the resulting matrix is symmetric. Covariance and dot product or cosine similarity are examples because the score for item i with item j equals the score for j with i.

---

## 5. Transpose and the Dot Product

The dot product covered earlier in this module is often written in transpose notation as `a^T b`. This treats a as a row vector multiplying b as a column vector. It is matrix multiplication of a (1, n) matrix by an (n, 1) matrix and the result is a (1, 1) matrix holding a single number.

```python
a = np.array([[4, 3]])        # row vector, shape (1, 2)
b = np.array([[1], [5]])      # column vector, shape (2, 1)
print(a.dot(b))               # the dot product wrapped in a 1 by 1 matrix
# [[19]]
print(np.array([4, 3]) @ np.array([1, 5]))   # plain 1D arrays give a number
# 19
```

Recognise this notation on sight. Research papers and formal derivations write a^T b far more often than the `a.dot(b)` style used in everyday code. Multiply matching components and add them up: the whole of the dot product lesson collapses into three characters.

---

## 6. Where Transpose Shows Up in AI

- Attention in transformer models multiplies a query matrix by the transpose of a key matrix as one of its core steps.
- A covariance matrix is computed from a centred data matrix X as X transpose times X divided by (n minus 1).
- Converting between row vector and column vector conventions whenever two pieces of code or two libraries expect vectors oriented differently.

Every one of these examples uses transpose for the same reason: making two pieces of data line up for a matrix multiplication that would otherwise not fit. That is the core practical purpose of transpose.

One pattern deserves its own name: X transpose times X where X is a data matrix with one row per example. It shows up across statistics and machine learning. It appears in covariance matrices and in the closed form linear regression solution in the matrix inverse lesson coming next. It always produces a symmetric result.

---

### 6.1 Proving X Transpose X Is Always Symmetric

You can prove this with the product rule from section 3. The transpose of X^T X reverses the order and transposes each factor: (X^T X)^T equals X^T (X^T)^T. Transposing twice gives back the original so (X^T)^T is just X. The result is X^T X again. So X^T X always equals its own transpose whatever X contains.

```python
rng = np.random.default_rng(0)
X = rng.random((5, 3))
result = X.T.dot(X)
print(result.shape)
# (3, 3)
print(np.allclose(result, result.T))   # True for any X
# True
```

This guaranteed symmetry leads to further guarantees later in this module. The eigenvectors lesson uses the fact that a symmetric matrix always has real eigenvalues and orthogonal eigenvectors. Covariance matrices are built as X^T X so they inherit that guarantee.

Notice the style of this proof. It uses the rules from earlier in the lesson to derive a new fact for every X instead of checking one numeric example. You will see this style of reasoning throughout more advanced linear algebra.

---

## 7. A Worked Example With Attention in Mind

You do not need the full attention mechanism yet to see why transpose matters there. A query matrix Q has shape (sequence length, dimension). The key matrix K has the same shape. Q times K does not fit because the inner numbers do not match. Transposing K to (dimension, sequence length) makes the inner dimensions match.

```python
rng = np.random.default_rng(0)
Q = rng.random((10, 64))   # 10 tokens, 64-dimensional queries
K = rng.random((10, 64))   # 10 tokens, 64-dimensional keys
scores = Q.dot(K.T)        # (10, 64) times (64, 10) gives (10, 10)
print(scores.shape)        # one score per pair of tokens
# (10, 10)
```

Each entry of scores is the dot product of one token's query with another token's key. Real attention then divides these scores by the square root of the dimension (8 here) and applies softmax to each row. Those steps come later in the course. The shape fixing step with K transposed is the part that belongs to this lesson.

---

## 8. Practice: Transpose This by Hand

Try transposing the matrix [[1 2] [3 4] [5 6]] shape (3 2) by hand before checking below.

> **Answer**
> 
> The transpose is [[1 3 5] [2 4 6]] shape (2 3). The first column of the original 1 3 5 became the first row of the result and the second column 2 4 6 became the second row.

Check at least one non-square example by hand. A square matrix with symmetric looking numbers can look almost the same after transposing so the non-square case is the more convincing test.

Then try one more shape such as 4 rows and 2 columns to confirm the pattern holds beyond the small examples in this lesson.

---

## 9. A Worked Example in Code

```python
M = np.array([[2, 0, 1], [1, 3, 5]])
print(M.shape)     # (2, 3)
print(M.T)
# [[2 1]
#  [0 3]
#  [1 5]]
print(M.T.shape)   # (3, 2)
```

If this felt confusing it can help to physically write the original matrix on paper then read down each column and write it out as a row one column at a time rather than trying to transpose the whole matrix in a single mental step.

This practice feels mechanical but it builds a useful reflex. You start to notice at a glance when a shape looks transposed relative to what a formula or function expects before you run any code.

Notice this example turns a wide (2, 3) matrix into a tall (3, 2) one. Transpose changes the overall shape of a non-square matrix and not just the arrangement inside it.

---

## 10. Common Mistakes

- Assuming a square matrix is automatically symmetric. Being square only says the shape matches itself. It says nothing about the values.
- Forgetting that transposing a product reverses the order of the two matrices.
- Expecting `.T` to turn a plain 1D array of shape (n,) into a column. NumPy returns it unchanged. Use `reshape(-1, 1)` or an explicit 2D array instead.

Review this list before writing code that mixes row and column vectors. Orientation mistakes tend to produce a confusing shape error several steps later instead of at the line where the mistake was made.

Return to this list after implementing attention or covariance or embedding comparisons. Transpose mistakes there can run without any error and still give silently wrong results. A square (d, d) matrix used the wrong way round is the classic case because the shapes fit either way.

---

## Key Takeaway

Transpose flips rows into columns and columns into rows. It undoes itself when applied twice. It distributes over addition. It reverses the order of the two matrices when applied to a product. A matrix equal to its own transpose is called symmetric and covariance matrices always have this property.

Transpose does quiet essential work throughout AI systems. It turns the dot product into matrix notation and it lines up queries with keys inside every transformer attention layer.

Of the four properties the order reversal for products deserves the most practice. It is the one most often needed and most often misremembered in derivations for neural network layers and attention.

Matrix multiplication and transpose together cover most everyday matrix manipulation in AI code. The next lesson covers the matrix inverse which undoes a matrix multiplication and uses X^T X directly in the linear regression formula.

