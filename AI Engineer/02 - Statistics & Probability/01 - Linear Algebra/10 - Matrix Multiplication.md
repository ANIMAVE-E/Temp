# Matrix Multiplication

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/matrix-multiplication

Matrix multiplication is where scalars vectors matrices and the dot product from earlier in this module come together. It looks intimidating written out as a full grid of numbers. But every single cell of the result is just a dot product which you already know from the dot product lesson.

![Matrix A and matrix B combining through multiplication into a result matrix](../images/matrix-multiplication/1785178395881-13028825.png)

*This lesson covers exactly how this combination actually works.*

The shape rule below can feel arbitrary if you memorise it in isolation. It becomes obvious once you trace it back to one fact you already know: a dot product needs two vectors of the same length.

---

## 1. The Shape Rule

Two matrices can only be multiplied if the number of columns in the first matches the number of rows in the second. A matrix of shape `(m, n)` times a matrix of shape `(n, p)` gives a result of shape `(m, p)`. The shared `n` disappears from the final shape.

![Matrix A of shape m by n times matrix B of shape n by p equals a result of shape m by p with the two n values needing to match](../images/matrix-multiplication/inline-28.svg)

*The inner two numbers must agree; the outer two numbers survive into the shape of the result.*

```python
import numpy as np
A = np.array([[1, 2, 3], [4, 5, 6]])   # shape (2, 3)
B = np.array([[7, 8], [9, 10], [11, 12]])   # shape (3, 2)
result = A.dot(B)
print(result.shape)   # (2, 2)
```

In modern Python code you will usually see this written as `A @ B`. The `@` operator and `np.matmul` give the same result as `A.dot(B)` for 2D arrays. This lesson uses `.dot()` in most examples so the link to the dot product stays visible.

Compare this with the rule from the matrix addition lesson. Addition needed both matrices to have exactly the same shape. Multiplication only needs one pair of numbers to match: the inner dimensions. That is a different and at first less intuitive requirement.

Practise reading shapes quickly. Given (4, 7) and (7, 2) the result is (4, 2). Given (7, 4) and (7, 2) the multiplication is not valid in that order because the inner numbers 4 and 7 do not match.

---

### 1.1 Why the Inner Dimensions Must Match

Every entry of the result comes from a dot product between a row of the first matrix and a column of the second. A dot product is only defined between two vectors of the same length. So a row from A and a column from B can only be dotted together if they hold the same number of values. That is exactly what the shared n guarantees.

Put another way: a row from A has n numbers in it one per column of A. A column from B has n numbers in it one per row of B. The dot product between them only makes sense if those two counts agree.

---

### 1.2 Element-Wise Multiplication Is a Different Operation

NumPy's plain `*` operator does something entirely different from `.dot()`. It multiplies matching positions directly exactly as `+` adds matching positions. So it follows the same shape rules as addition: equal shapes or shapes that NumPy can broadcast. It does not use the inner dimension rule from this lesson.

```python
A = np.array([[1, 2], [3, 4]])
B = np.array([[5, 6], [7, 8]])
print(A * B)        # element-wise
# [[ 5 12]
#  [21 32]]
print(A.dot(B))     # matrix multiplication
# [[19 22]
#  [43 50]]
```

> **Two operations two different names**
> 
> Element-wise multiplication is sometimes called the Hadamard product to avoid confusion with matrix multiplication. Whenever code multiplies two matrices it is worth double checking which of the two operations was actually intended.

This gives a quick way to tell the two operations apart. Element-wise multiplication behaves like addition and needs equal or broadcastable shapes. Matrix multiplication needs only the inner dimensions to match and usually produces a result of a different shape.

---

## 2. Computing One Entry: A Row Times A Column

To get any single cell of the result take the matching row from the first matrix take the matching column from the second matrix and compute their dot product.

![A specific row of matrix A and a specific column of matrix B being combined into a single cell of the result matrix](../images/matrix-multiplication/inline-29.svg)

*Every cell of the result is produced this exact same way one row-column pair at a time.*

This also explains why the result has exactly m rows and p columns: there are m rows available in the first matrix and p columns available in the second and every possible pairing of one row with one column produces exactly one entry of the result.

Every one of these row and column dot products is independent of every other one. That is what lets modern hardware compute huge numbers of them at the same time instead of one after another. It is the deeper reason batching covered later in this lesson gives such a big speed improvement.

---

### 2.1 A Slower Fully Manual Version

```python
def matmul_by_hand(A, B):
    rows_A, cols_A = len(A), len(A[0])
    rows_B, cols_B = len(B), len(B[0])
    assert cols_A == rows_B, "inner dimensions must match"
    result = [[0] * cols_B for _ in range(rows_A)]
    for i in range(rows_A):
        for j in range(cols_B):
            total = 0
            for k in range(cols_A):
                total += A[i][k] * B[k][j]
            result[i][j] = total
    return result

print(matmul_by_hand([[1, 2], [3, 4]], [[5, 6], [7, 8]]))
# [[19, 22], [43, 50]]
```

Read through this manual version once. It makes the row times column pattern completely explicit. The innermost loop over k is exactly the dot product from the earlier lesson. It runs once for every pair of a row from A and a column from B.

Try timing this triple loop against a single NumPy call on two 300 by 300 matrices. The pure Python version is often hundreds of times slower. NumPy hands the work to heavily optimised compiled libraries built for exactly this operation.

---

## 3. A Full Worked Example By Hand

Multiplying two small 2 by 2 matrices step by step makes the pattern completely concrete.

```python
A = [[1, 2],
     [3, 4]]
B = [[5, 6],
     [7, 8]]

# top-left of result: row 1 of A dot column 1 of B
# (1*5 + 2*7) = 19
# top-right: row 1 of A dot column 2 of B
# (1*6 + 2*8) = 22
# bottom-left: row 2 of A dot column 1 of B
# (3*5 + 4*7) = 43
# bottom-right: row 2 of A dot column 2 of B
# (3*6 + 4*8) = 50

result = np.array(A).dot(np.array(B))
print(result)
# [[19 22]
#  [43 50]]
```

Working through this once by hand even though real code always uses a library function is worth the few minutes it takes. It removes any mystery from what dot appears to be doing since every single entry in the output can be traced back to one specific row and one specific column being multiplied and summed.

The manual function from section 2.1 returns the same `[[19, 22], [43, 50]]` for these inputs. So three routes agree on the same answer: the hand calculation and the triple loop and NumPy.

Notice this hand calculation needed four dot products one per cell of the 2 by 2 result. A larger matrix multiplication does exactly the same thing many more times over. Multiplying an (m, n) matrix by an (n, p) matrix needs m times p dot products of length n.

---

## 4. Order Matters: AB Is Not BA

Matrix multiplication is not commutative. Swapping the order can change the result entirely and it can even make the multiplication undefined if the shapes no longer line up in the swapped order.

```python
A = np.array([[1, 2], [3, 4]])
B = np.array([[5, 6], [7, 8]])
print(A.dot(B))
# [[19 22]
#  [43 50]]
print(B.dot(A))
# [[23 34]
#  [31 46]]
```

Before comparing AB and BA check whether both are even defined. A (2, 3) matrix times a (3, 2) matrix works and gives a (2, 2) result. Multiplying them the other way round gives a (3, 3) result. That is not a different version of the same answer. It is a completely different object.

---

### 4.1 When Shapes Make Reversal Impossible

```python
A = np.array([[1, 2, 3], [4, 5, 6]])   # shape (2, 3)
D = np.ones((3, 4))                      # shape (3, 4)
print((A @ D).shape)
# (2, 4)
try:
    D @ A          # inner dimensions are 4 and 2
except ValueError:
    print("D @ A is not defined")
# D @ A is not defined
```

Here A times D is fine because the inner numbers are both 3. Reversing the order puts 4 next to 2 so D times A does not exist at all. Swapping two matrices can therefore give a different answer or a different shape or no answer at all.

The (2, 3) and (3, 2) case from above is the more dangerous one. Both orders work but give results of different sizes instead of an obvious error. That is why checking shapes before and after a multiplication is worth the small habit it costs. A silently wrong shape is often more dangerous than a loud crash.

---

## 5. Matrix Times Vector: A Special Case

A vector is just a matrix with one column. So multiplying a matrix by a vector is the same operation with p equal to 1. This is the `W.dot(x)` computation that sits inside every neural network layer: a weight matrix acting on an input vector.

```python
W = np.array([[1, 0], [0, 1]])   # shape (2, 2)
x = np.array([2, 1])              # shape (2,), treated as (2, 1)
print(W.dot(x))                   # [2 1]
```

Recognise this case on sight in real code. A matrix multiplied by something that looks like a plain list of numbers is this operation: one dot product per row of the matrix giving one number per row in the output.

Check it against the shape rule from section 1. A matrix of shape (m, n) times a column vector of shape (n, 1) gives a result of shape (m, 1). NumPy keeps a 1D vector of shape (n,) one dimensional so `W.dot(x)` above returns shape (2,) rather than (2, 1).

---

## 6. Batches: Multiplying Many Inputs at Once

Matrix multiplication matters so much for performance because it processes a whole batch of inputs in one operation. Instead of running one input vector through a layer at a time a matrix of inputs with one row per example is multiplied through in a single call.

```python
X = np.array([[2, 1], [0, 3], [1, 1]])   # 3 examples, 2 numbers each, shape (3, 2)
W = np.array([[1, 2], [0, 1]])            # shape (2, 2)
outputs = X.dot(W)
print(outputs.shape)   # one output row per input example
# (3, 2)
```

> **Why this matters for speed**
> 
> GPUs are built to perform large matrix multiplications extremely fast in parallel. That is why training and running neural networks in batches is dramatically faster than processing one example at a time.

---

### 6.1 What Happens Without Batching

```python
# One example at a time, in a loop
outputs = []
for row in X:
    outputs.append(row.dot(W))
outputs = np.array(outputs)

# The same result, computed in a single batched call instead
outputs_batched = X.dot(W)
print(np.array_equal(outputs, outputs_batched))
# True
```

Both versions compute the identical result. The difference is only in how efficiently the hardware can run the computation. Notice that each row is multiplied as `row.dot(W)`. When examples are stored as rows the batched form is `X.dot(W)`. If you write a layer as `W.dot(x)` for a column vector x then the batched version is `X.dot(W.T)`. Mixing up these two conventions is a very common bug and it only stays hidden when W happens to be symmetric.

Two pieces of code can be mathematically equivalent while differing enormously in running time. Spotting when a Python loop can be replaced by one batched matrix operation is one of the most useful practical skills from this lesson.

---

### 6.2 Numbers Behind the Speedup

Running one thousand input vectors through a layer one at a time means one thousand separate matrix vector multiplications. Each has its own overhead of starting the computation. Stacking all one thousand inputs into one matrix does the same total arithmetic in a single matrix matrix multiplication. The overhead is paid once. The library can also reuse each weight it loads from memory across many inputs. Together these two effects explain most of the speedup on modern hardware.

---

## 7. Associativity But Not Commutativity

Grouping does not matter: `(AB)C` always equals `A(BC)` even though the order of A B and C cannot be swapped. So a chain of matrix multiplications can be computed in whichever grouping is cheapest without changing the answer. For example take A of shape (1000, 2) and B of shape (2, 1000) and C of shape (1000, 1). Here computing A(BC) is far cheaper than (AB)C because it never builds the 1000 by 1000 matrix AB.

The same freedom helps with neural network layers. Two linear layers with no activation function between them compute W2 times (W1 times x) which equals (W2 W1) times x. So they collapse into a single matrix. This is also why real networks put a non linear activation between layers: without it stacking layers adds no extra power.

Verify the rule with actual matrices at least once rather than trusting it by name:

```python
A = np.array([[1, 2], [3, 4]])
B = np.array([[2, 0], [1, 2]])
C = np.array([[1, 1], [0, 1]])
left = (A.dot(B)).dot(C)
right = A.dot(B.dot(C))
print(np.array_equal(left, right))
# True
```

---

## 8. A Worked Example

```python
P = np.array([[2, 0], [1, 3]])
Q = np.array([[1, 4], [2, 1]])
print(P.dot(Q))
# [[2 8]
#  [7 7]]
```

| Matrices | Shapes | Result shape |
|---|---|---|
| P and Q | (2, 2) and (2, 2) | (2, 2) |
| A and D from 4.1 | (2, 3) and (3, 4) | (2, 4) |
| D and A | (3, 4) and (2, 3) | Not defined |
| W and x from 5 | (2, 2) and (2,) | (2,) |
| X and W from 6 | (3, 2) and (2, 2) | (3, 2) |

---

## 9. Practice: Multiply These by Hand

Try multiplying `[[1 0] [0 1]]` by `[[3 4] [5 6]]` by hand before checking below.

> **Answer**
> 
> The first matrix is the identity matrix which has its own lesson a little later in this module. Multiplying by it always returns the other matrix unchanged. The result is exactly [[3 4] [5 6]].

---

## 10. A Second Practice Problem

Try multiplying [[2 0] [0 3]] by [[1 4] [2 1]] by hand before checking below.

> **Answer**
> 
> The first matrix is diagonal which makes this easier than the general case. Each row of the result is the matching row of the second matrix scaled by the diagonal entry. Row 1 is [1 4] scaled by 2 which gives [2 8]. Row 2 is [2 1] scaled by 3 which gives [6 3]. The answer is [[2 8] [6 3]].

Diagonal matrices are worth recognising on sight because they make multiplication this easy. Multiplying by a diagonal matrix on the left scales rows. Multiplying by one on the right scales columns.

---

## 11. Common Mistakes

- Multiplying two matrices whose inner dimensions do not match and expecting NumPy to figure it out anyway.
- Assuming AB equals BA matrix multiplication almost never commutes.
- Confusing matrix multiplication with element-wise multiplication that multiplies matching positions directly rather than computing dot products.
- Forgetting that a matrix times a vector is just the matrix-times-matrix case with one column and treating it as a separate rule to memorize.

Nearly every one of these mistakes is caught by one habit: print the shapes of both matrices before you multiply. It is the same habit recommended in the matrix addition lesson applied to a stricter rule.

---

## Key Takeaway

Matrix multiplication is only defined when the inner dimensions match and the result takes the two outer dimensions as its shape. Every cell of the result is a dot product between a row of the first matrix and a column of the second.

Matrix multiplication is not commutative so order matters. It is associative so grouping never changes the answer but can change the cost a lot. It is the computational core of every neural network layer especially once inputs are processed in batches. That is why GPUs built for fast large scale matrix multiplication are the hardware of choice for training and running these models.

Of every operation in this Linear Algebra module matrix multiplication deserves the most practice. A large share of what comes later in the course from covariance matrices to transformer attention is built directly on top of it. The next lesson covers the transpose which you have already met here as W.T.

