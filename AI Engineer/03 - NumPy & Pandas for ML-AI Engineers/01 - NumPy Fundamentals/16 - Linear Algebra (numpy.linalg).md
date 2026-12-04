# Linear Algebra (numpy.linalg)

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/linear-algebra-numpylinalg

Say you are fitting a line through a pile of house prices running a search engine that ranks pages by similarity or training a neural network that has millions of weights sitting in a handful of matrices. Underneath every one of those jobs is the same small set of operations: multiplying matrices together solving for an unknown vector finding the directions along which data stretches the most. NumPy bundles all of that into one submodule `numpy.linalg` and this lesson walks through exactly what lives in it and why each piece matters.

---

## 1. Introduction

You already know how to build arrays reshape them and run elementwise math on them from earlier lessons in this module. Linear algebra is a different animal. Instead of treating every number independently it treats whole rows and columns as single mathematical objects vectors and matrices and asks questions like: what happens when this matrix acts on that vector can this system of equations be solved and which directions in the data matter most. Those are exactly the questions `numpy.linalg` answers.

![Introduction](../images/linear-algebra-numpylinalg/1785441973903-155972898.png)

*The four families of tools this lesson covers all living inside numpy.linalg.*

A quick map of what is ahead. You will see proper matrix multiplication and how it differs from the elementwise star operator you already know. You will meet the dot product and its oddly split personality depending on whether you feed it vectors or matrices. You will learn why inverting a matrix by hand is usually the wrong move and what to do instead. You will see determinants eigenvalues eigenvectors singular value decomposition and matrix norms each tied back to something you will actually run into building machine learning systems.

| Function | What it gives you |
|---|---|
| np.matmul or the @ operator | True matrix multiplication between two matrices |
| np.dot | Dot product scalar for vectors matrix product for 2D arrays |
| np.linalg.inv | The inverse of a square matrix |
| np.linalg.solve | The exact solution to a linear system without forming an inverse |
| np.linalg.det | The determinant which is zero when a matrix cannot be inverted |
| np.linalg.cond | The condition number which tells you how much to trust a solve or inverse |
| np.linalg.eig and np.linalg.eigh | Eigenvalues and eigenvectors of a square matrix (eigh for symmetric ones) |
| np.linalg.svd | Singular value decomposition a sturdier generalization of eig |
| np.linalg.norm | The magnitude or length of a vector or matrix |

---

## 2. Matrix Multiplication Done Properly

Neural network layers attention scores in a transformer the forward pass of basically every model you will train all of it comes down to multiplying matrices together in the proper mathematical sense. NumPy gives you two equivalent ways to do this and getting comfortable with them is non negotiable if you plan to write any ML code.

---

### 2.1 The @ Operator and np.matmul

True matrix multiplication takes the rows of the first matrix and the columns of the second multiplies matching entries together and sums them up one sum per output cell. NumPy exposes this through `np.matmul` and more conveniently through the `@` operator which does exactly the same thing with far less typing.

```python
import numpy as np

A = np.array([[1, 2],
              [3, 4]])
B = np.array([[5, 6],
              [7, 8]])

C = A @ B            # same as np.matmul(A, B)
print(C)
# [[19 22]
#  [43 50]]
```

![The @ Operator and np.matmul](../images/linear-algebra-numpylinalg/1785441973904-361769275.png)

*Matrix multiplication combines a whole row with a whole column to produce each output cell.*

For this to even be defined the number of columns in the first matrix has to match the number of rows in the second. A 2 by 3 matrix can multiply a 3 by 4 matrix and the result is 2 by 4. Mismatch the inner sizes and NumPy raises a ValueError immediately rather than guessing what you meant. That is exactly the behavior you want from something this fundamental.

---

### 2.2 Why This Is Not Elementwise Multiplication

The mathematical operations lesson already walked through the contrast between elementwise multiplication and matrix multiplication in some depth so this is just a reminder of the headline fact because it is easy to forget under pressure. The plain `*` operator between two arrays always multiplies matching positions independently. It has nothing to do with rows meeting columns.

![Why This Is Not Elementwise Multiplication](../images/linear-algebra-numpylinalg/1785441973904-293998383.png)

*Elementwise multiply never lets one position touch another. Matrix multiply is built entirely on that mixing.*

```python
print(A * B)
# [[ 5 12]
#  [21 32]]   elementwise, position by position

print(A @ B)
# [[19 22]
#  [43 50]]   real matrix multiplication
```

> **The single most common NumPy bug**
> 
> Writing A * B when you meant A @ B will not throw an error if the shapes happen to line up it will just silently give you the wrong numbers. This is one of the sneakiest bugs in machine learning code because the script keeps running the loss just never quite makes sense. Whenever two matrices are being combined and you mean real matrix multiplication reach for @ or np.matmul never the plain star.

---

### 2.3 Batched Matrix Multiplication

Real training code almost never multiplies just one pair of matrices at a time. You usually have a whole batch of examples stored as a 3D array shaped like batch size rows columns. The good news is that `@` and `np.matmul` understand this automatically. When you feed them 3D arrays they treat the first axis as a batch dimension and run ordinary matrix multiplication independently on each pair of 2D slices.

```python
rng = np.random.default_rng(0)
batch_X = rng.normal(size=(32, 4, 6))   # 32 matrices, each 4 by 6
batch_W = rng.normal(size=(32, 6, 3))   # 32 matrices, each 6 by 3

out = batch_X @ batch_W
print(out.shape)   # (32, 4, 3), one 4 by 3 result per item in the batch
```

This is exactly the mechanism transformer attention leans on: every sequence in a batch gets its own query key and value matrices multiplied together all in one vectorized call instead of a Python loop over the batch. The last two axes are multiplied as matrices while the leading axes follow the broadcasting rules you already know. So a single weight matrix of shape (6, 3) can also multiply the whole (32, 4, 6) batch at once.

---

## 3. The Dot Products Double Life

np.dot is the function that trips people up the most in this entire module because it quietly does two completely different things depending on what you hand it. Understanding this overload cold will save you real debugging time later.

---

### 3.1 Two Vectors In One Scalar Out

When both inputs are plain 1D vectors `np.dot` multiplies matching positions together and adds up the results into a single number. This is the classic dot product from geometry class and it shows up constantly in machine learning for example computing the raw score of one neuron before an activation function is applied.

```python
u = np.array([1, 2, 3])
v = np.array([4, 5, 6])

score = np.dot(u, v)
print(score)   # 32, a single scalar
# 1*4 + 2*5 + 3*6 = 4 + 10 + 18 = 32
```

![Two Vectors In One Scalar Out](../images/linear-algebra-numpylinalg/1785441973905-686884131.png)

*Feed np.dot two 1D vectors and you always get back exactly one number.*

---

### 3.2 Two Matrices In One Matrix Out

Hand `np.dot` two 2D arrays instead and it stops behaving like the vector dot product entirely. It switches over to ordinary matrix multiplication the same operation you just saw with `@` and hands you back a full matrix not a single number.

```python
X = np.array([[1, 2],
              [3, 4]])
Y = np.array([[5, 6],
              [7, 8]])

result = np.dot(X, Y)
print(result)
# [[19 22]
#  [43 50]]   a matrix, not a scalar
```

![Two Matrices In One Matrix Out](../images/linear-algebra-numpylinalg/1785441974102-253246384.png)

*The exact same function name np.dot now returns a full matrix once both inputs are 2D.*

| Inputs | np.dot behavior | np.matmul or @ behavior |
|---|---|---|
| Two 1D vectors | Scalar the classic dot product | Also the same scalar (32 for the vectors above) |
| Two 2D matrices | Matrix product identical to matmul | Matrix product identical to dot |
| 3D batched arrays | Sums over the last axis of the first and the second to last axis of the second so (2, 3, 4) dot (2, 4, 5) gives a (2, 3, 2, 5) result | Broadcasts over the leading batch dimension so (2, 3, 4) @ (2, 4, 5) gives (2, 3, 5) |
| A scalar and an array | Allowed and acts like plain multiplication | Raises an error since matmul does not accept scalars |

> **Pick matmul for matrices on purpose**
> 
> Because np.dot changes behavior based on input shape and does not broadcast batches the sensible way most experienced NumPy users reserve np.dot for genuine 1D vector dot products and use @ or np.matmul for anything 2D or higher. It removes an entire category of shape surprises from your code.

---

## 4. Transpose Briefly Revisited

The reshaping lesson already covered `.T` in full detail including exactly why it is a relabeling of strides rather than a real copy. In the linear algebra world the transpose shows up constantly for a much simpler reason: a huge number of formulas are written in terms of a matrix and its own transpose. You will see this everywhere from computing a covariance matrix to solving the normal equation later in this lesson so it is worth having `.T` fresh in your mind as you read on.

```python
X = np.array([[1, 2],
              [3, 4],
              [5, 6]])

XtX = X.T @ X
print(XtX.shape)   # (2, 2), a square matrix built entirely from X and its transpose
```

---

## 5. Solving Linear Systems the Right Way

A huge amount of classical machine learning boils down to solving an equation of the form A x equals b for the unknown vector x. Linear regression some optimization steps plenty of engineering simulations they all reduce to this exact shape of problem. NumPy gives you two ways to approach it and only one of them is usually the right call.

---

### 5.1 What np.linalg.inv Actually Computes

`np.linalg.inv` computes the inverse of a square matrix the matrix that when multiplied by the original gives you back the identity matrix. Once you have that inverse solving A x equals b looks tempting: just multiply both sides by the inverse of A and x falls out.

```python
A = np.array([[2.0, 1.0],
              [1.0, 3.0]])
b = np.array([3.0, 5.0])

A_inv = np.linalg.inv(A)
x = A_inv @ b
print(x)   # [0.8 1.4]
```

![What np.linalg.inv Actually Computes](../images/linear-algebra-numpylinalg/1785441974104-754126928.png)

*The tempting but roundabout path: compute a full inverse first then use it to reach x.*

---

### 5.2 Prefer np.linalg.solve Over Explicit Inversion

Here is the part that surprises people coming from a pure math background. Explicitly computing a matrix inverse is slower than it needs to be and worse it is numerically less stable meaning small rounding errors already present in your data can get amplified into much bigger errors in the answer. NumPy has a dedicated function `np.linalg.solve` that finds x directly without ever forming the inverse as an intermediate step and it is both faster and more accurate.

```python
x = np.linalg.solve(A, b)
print(x)   # [0.8 1.4], same answer, computed more directly and more safely
```

![Prefer np.linalg.solve Over Explicit Inversion](../images/linear-algebra-numpylinalg/1785441974104-823116461.png)

*The direct path: solve reaches x in one stable step without ever forming a full inverse.*

| Aspect | np.linalg.inv then multiply | np.linalg.solve |
|---|---|---|
| Speed on larger matrices | Slower does strictly more work | Faster skips the unnecessary inverse |
| Numerical stability | Can amplify rounding error | Generally more stable |
| What you actually need most of the time | A full inverse rarely needed on its own | Just the solution vector x that is usually the actual goal |
| Recommendation | Use only when you truly need the inverse itself | Prefer this whenever the goal is solving A x equals b |

> **Reach for solve by default**
> 
> If your end goal is a vector x that satisfies A x equals b whether that is a linear regression coefficient or a physics simulation call np.linalg.solve directly. Only reach for np.linalg.inv when you genuinely need the inverse matrix itself for some other calculation not just as a stepping stone.

---

## 6. Determinants and Singular Matrices

The determinant is a single number computed from a square matrix and `np.linalg.det` hands it to you directly. What matters most for practical work is not the formula behind it but what the value tells you: a matrix whose determinant is exactly zero has no inverse at all. Mathematicians call this a singular matrix meaning at least one row can be written as a combination of the others so the matrix throws away information rather than preserving it.

```python
singular = np.array([[1, 2],
                      [2, 4]])   # second row is just the first row doubled

print(np.linalg.det(singular))   # 0.0
```

![Determinants and Singular Matrices](../images/linear-algebra-numpylinalg/1785441974105-671166863.png)

*A zero determinant is not an edge case to shrug off it means the matrix genuinely cannot be inverted.*

In practice you will rarely see an exact zero. Floating point arithmetic almost never lands precisely on zero. Be careful though: the size of the determinant is a poor guide to how safe a matrix is. Scaling a matrix changes its determinant without changing how well behaved it is. The 10 by 10 matrix `0.1 * np.eye(10)` has a determinant of about 1e-10 yet it is perfectly easy to invert. The right measure is the **condition number** from `np.linalg.cond`. A matrix with a huge condition number is called **ill conditioned** and computations on it including np.linalg.inv and np.linalg.solve can lose many digits of accuracy.

```python
tiny_det = 0.1 * np.eye(10)
print(np.linalg.det(tiny_det))    # 9.999999999999996e-11, tiny
print(np.linalg.cond(tiny_det))   # 1.0, the best possible condition number

nearly_singular = np.array([[1.0, 2.0],
                            [1.0, 2.0001]])
print(np.linalg.det(nearly_singular))    # 0.00010000000000021095
print(np.linalg.cond(nearly_singular))   # 100004.00008974942, ill conditioned
```

![Determinants and Singular Matrices](../images/linear-algebra-numpylinalg/1785441974106-837346516.png)

*How close a matrix sits to singular directly predicts how much you should trust computations built on it.*

> **Check before you invert**
> 
> If you are about to call np.linalg.inv or np.linalg.solve on a matrix you are unsure about check np.linalg.cond first. A rough rule: with a condition number around 10 to the power k you can lose about k digits of accuracy and float64 only has about 16 to begin with. An exactly singular matrix makes np.linalg.inv and np.linalg.solve raise `LinAlgError`.

---

## 7. Eigenvalues Eigenvectors and PCA

Most vectors when you multiply them by a matrix end up pointing in some new direction entirely. Eigenvectors are the special exceptions: multiply an eigenvector by its matrix and it comes out pointing the exact same direction it started in just stretched or shrunk by some factor. That stretching factor is the eigenvalue. `np.linalg.eig` finds both at once for a square matrix.

---

### 7.1 What np.linalg.eig Returns

```python
A = np.array([[2.0, 0.0],
              [0.0, 3.0]])

eigenvalues, eigenvectors = np.linalg.eig(A)
print(eigenvalues)    # [2.+0.j 3.+0.j]
print(eigenvectors)
# [[1.+0.j 0.+0.j]
#  [0.+0.j 1.+0.j]]   each column is one eigenvector

vals, vecs = np.linalg.eigh(A)   # for symmetric matrices: real output, sorted ascending
print(vals)           # [2. 3.]
```

![What np.linalg.eig Returns](../images/linear-algebra-numpylinalg/1785441974106-901982737.png)

*An eigenvector keeps its own direction after being multiplied by the matrix it just gets scaled by the eigenvalue.*

Notice the function returns two things at once a 1D array of eigenvalues and a 2D array whose columns are the matching eigenvectors. It is easy to accidentally index into the wrong axis here so always double check with `.shape` the first time you use it on a new matrix. Also notice the `+0.j`. Recent NumPy releases return complex arrays from `np.linalg.eig` because a general real matrix can have complex eigenvalues. When your matrix is symmetric (a covariance matrix always is) use `np.linalg.eigh` instead. It is faster returns real values and sorts them from smallest to largest.

---

### 7.2 PCA Is an Eigendecomposition

Principal component analysis one of the most widely used dimensionality reduction techniques in machine learning is fundamentally nothing more than an eigendecomposition applied to a covariance matrix. You compute the covariance matrix of your features find its eigenvectors and those eigenvectors are exactly the principal components the directions along which your data spreads out the most. The matching eigenvalues tell you how much variance each direction actually captures.

```python
rng = np.random.default_rng(0)
data = rng.normal(size=(200, 3)) * np.array([3.0, 1.0, 0.3])   # 3 features with different spreads
cov = np.cov(data, rowvar=False)            # 3 by 3 covariance matrix

eigenvalues, eigenvectors = np.linalg.eigh(cov)   # symmetric matrix, so eigh
order = np.argsort(eigenvalues)[::-1]       # largest variance first
principal_components = eigenvectors[:, order]
print(eigenvalues[order].round(4))          # [9.2964 1.0019 0.0851]
```

The three features were built with spreads of 3 1 and 0.3 so their variances are close to 9 1 and 0.09. The sorted eigenvalues recover exactly that. The first principal component captures most of the variance and the last one captures almost none which is why PCA can drop it with little loss.

![PCA Is an Eigendecomposition](../images/linear-algebra-numpylinalg/1785441974107-852158060.png)

*PCA in one sentence: eigendecompose the covariance matrix and the eigenvectors are your new axes.*

> **Why this matters beyond the math class definition**
> 
> The next time someone describes PCA as mysterious dimensionality reduction magic you can point directly at this: it is sorting the eigenvalues of a covariance matrix from largest to smallest and keeping the eigenvectors attached to the biggest ones. Nothing more exotic than that.

---

## 8. Singular Value Decomposition a Sturdier Alternative

Eigendecomposition has a real limitation: it is only defined for square matrices and it can behave poorly numerically even then. Singular value decomposition computed with `np.linalg.svd` generalizes the same idea breaking down data by its dominant directions to any matrix shape at all and it does so with noticeably better numerical stability. This is exactly why production PCA implementations including the one inside scikit learn actually run SVD under the hood rather than calling eig directly on a covariance matrix.

```python
data_centered = data - data.mean(axis=0)
U, S, Vt = np.linalg.svd(data_centered, full_matrices=False)

print(S.shape)    # (3,), the singular values, largest first
print(Vt.shape)   # (3, 3), rows of Vt are the same principal directions PCA wants

print((S**2 / (len(data) - 1)).round(4))   # [9.2964 1.0019 0.0851], same as the eigenvalues
print(np.allclose(np.abs(Vt), np.abs(principal_components.T)))   # True, same directions up to sign
```

![Singular Value Decomposition a Sturdier Alternative](../images/linear-algebra-numpylinalg/1785441974107-351905155.png)

*SVD does everything eigendecomposition does for covariance matrices but works on any shape and holds up better numerically.*

You do not need to memorize the internals of U the singular values in S and Vt to use this productively. Two facts are enough. Squaring the singular values and dividing by n minus 1 gives exactly the covariance eigenvalues and the rows of Vt are the principal directions (an eigenvector and its negative point along the same axis so signs can flip). Whenever a library needs the dominant directions in a batch of data reliably at scale trust SVD over a raw eigendecomposition.

---

## 9. Matrix Norms and Vector Magnitude

Sometimes you do not care about the direction of a vector at all you just want one number describing how big it is. That is exactly what `np.linalg.norm` gives you and it shows up constantly in training loops loss functions and regularization terms.

---

### 9.1 Measuring How Big a Vector Is

```python
v = np.array([3.0, 4.0])
print(np.linalg.norm(v))   # 5.0, the familiar straight line length
```

![Measuring How Big a Vector Is](../images/linear-algebra-numpylinalg/1785441974108-273603293.png)

*The norm collapses an entire vector down into one number describing its overall size.*

| ord parameter | What it measures | Common name |
|---|---|---|
| 1 | Sum of absolute values of every entry | L1 norm also called Manhattan distance from the origin |
| 2 the default | Straight line distance from the origin | L2 norm also called Euclidean norm |
| np.inf | The single largest absolute value among the entries | Max norm or infinity norm |

Pass a 2D array and the default changes meaning. `np.linalg.norm(M)` on a matrix returns the **Frobenius norm** the square root of the sum of every squared entry. For `[[1, 2], [3, 4]]` that is the square root of 30 or about 5.477. Pass `axis=1` to get one L2 norm per row instead which is how you normalize a batch of embedding vectors.

---

### 9.2 Gradient Clipping and Regularization

During training gradients can occasionally explode into enormous values which send the model weights flying off into nonsense. Gradient clipping is the standard fix. It works by measuring the norm of the gradient vector and rescaling it down whenever that norm crosses some threshold you pick ahead of time.

```python
def clip_gradient(grad, max_norm=5.0):
    norm = np.linalg.norm(grad)
    if norm > max_norm:
        grad = grad * (max_norm / norm)
    return grad

exploded = np.array([40.0, 30.0])   # norm is 50
clipped = clip_gradient(exploded)
print(np.linalg.norm(clipped))      # 5.0, direction kept, size reined in
```

![Gradient Clipping and Regularization](../images/linear-algebra-numpylinalg/1785441974108-857433293.png)

*Gradient clipping never changes direction it only shrinks magnitude once the norm crosses a limit.*

> **Norms show up in regularization too**
> 
> L2 regularization the penalty term that discourages a model from leaning on any single weight too heavily adds the squared L2 norm of the weight vector multiplied by a small strength value lambda into the loss function. The same np.linalg.norm you just used for gradient clipping is doing double duty here.

---

## 10. Worked Example the Normal Equation

Time to put several pieces from this lesson together at once. Linear regression has a closed form solution called the normal equation that finds the best fit weights w directly without any gradient descent loop by solving w equals the inverse of X transpose X all multiplied by X transpose y. You already know enough now to see exactly why that inverse should never actually be computed explicitly.

```python
rng = np.random.default_rng(0)
X = rng.normal(size=(100, 3))              # 100 samples, 3 features
true_w = np.array([2.0, -1.0, 0.5])
y = X @ true_w + rng.normal(size=100) * 0.1   # noisy targets

X_design = np.hstack([X, np.ones((100, 1))])  # add a bias column
```

![Worked Example the Normal Equation](../images/linear-algebra-numpylinalg/1785441974667-187434280.png)

*The whole normal equation pipeline built entirely on transpose matrix multiply and solve.*

```python
XtX = X_design.T @ X_design
Xty = X_design.T @ y

w = np.linalg.solve(XtX, Xty)
print(w)   # [ 1.99848238 -1.01322008  0.48425635 -0.00414624], close to [2, -1, 0.5, 0]
```

> **Never write np.linalg.inv(XtX) @ Xty in real code**
> 
> It gives the same answer on well behaved data but it does strictly more work and is more fragile once your features are strongly correlated with each other which real world data often is. np.linalg.solve is the better of the two and now you know exactly why.

One step further: forming `X.T @ X` squares the condition number of X so even solve can struggle when features are nearly collinear. For least squares problems `np.linalg.lstsq` works on the design matrix directly using SVD and skips the normal equation altogether. This is the most robust choice and scikit-learn's LinearRegression relies on the same kind of least squares solver.

```python
w_lstsq, residuals, rank, singular_values = np.linalg.lstsq(X_design, y)
print(w_lstsq)                 # [ 1.99848238 -1.01322008  0.48425635 -0.00414624]
print(np.allclose(w, w_lstsq)) # True, same answer without forming X.T @ X
```

---

## 11. Wrapping Up

- Use @ or np.matmul for real matrix multiplication never the plain * operator that always stays elementwise.
- np.dot returns a scalar for two 1D vectors and a full matrix for two 2D arrays but behaves differently from @ on 3D batches so prefer @ for anything 2D or higher.
- Prefer np.linalg.solve over np.linalg.inv whenever your actual goal is solving A x equals b it is faster and more numerically stable.
- For least squares fitting np.linalg.lstsq on the design matrix is even more robust than solving the normal equation.
- A zero determinant means the matrix is singular but the size of a nonzero determinant says little; use np.linalg.cond to judge how trustworthy a solve or inverse will be.
- np.linalg.eig gives eigenvalues and eigenvectors (complex in recent NumPy) and np.linalg.eigh is the right choice for symmetric matrices like the covariance matrix PCA decomposes.
- np.linalg.svd generalizes the same idea to any matrix shape more stably and is what production PCA implementations actually run under the hood.
- np.linalg.norm measures vector magnitude and it powers both gradient clipping and L2 regularization in everyday training code.

> **The one habit worth keeping**
> 
> Whenever you catch yourself about to explicitly invert a matrix pause and ask whether you actually need the inverse itself or whether you just need to solve a system. Nine times out of ten in machine learning work it is the second one and np.linalg.solve is sitting right there waiting for you.

