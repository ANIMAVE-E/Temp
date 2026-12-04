# Identity Matrix

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/identity-matrix

The identity matrix was previewed briefly in the scalars vectors and matrices lesson. It appeared again in the previous lesson as the target every matrix inverse is built to reach. This lesson gives it the full treatment.

![A flow showing any matrix multiplied by the identity matrix stays exactly the same](../images/identity-matrix/1785178412126-554854655.png)

*The identity matrix is the do-nothing matrix this lesson covers exactly why.*

---

## 1. What the Identity Matrix Looks Like

The name comes from the number 1 in ordinary arithmetic. Multiplying any number by 1 leaves it unchanged. Multiplying any matrix by the identity leaves it unchanged in exactly the same way.

The identity matrix is usually written `I`. It is a square matrix with 1s running down its main diagonal (top left to bottom right) and 0s everywhere else. In NumPy `np.eye(n)` builds the n by n identity.

![A 3 by 3 identity matrix with 1s highlighted in blue along the diagonal and 0s everywhere else](../images/identity-matrix/inline-31.svg)

*The diagonal is the only place anything other than zero appears.*

```python
import numpy as np
print(np.eye(3))
# [[1. 0. 0.]
#  [0. 1. 0.]
#  [0. 0. 1.]]
```

---

## 2. Why It Is Called the Identity

Multiplying any matrix by the identity matrix in either order returns that same matrix unchanged. This is the matrix version of multiplying an ordinary number by 1 and that is why it shares the name.

```python
A = np.array([[3, 7], [2, 5]])
I = np.eye(2)
print(A.dot(I))   # unchanged
# [[3. 7.]
#  [2. 5.]]
print(I.dot(A))   # unchanged
# [[3. 7.]
#  [2. 5.]]
```

The values are unchanged. They print as 3. and 7. only because `np.eye` builds a float matrix so the result is float too. Pass `dtype=int` to `np.eye` if you want whole numbers back.

This holds for any size of A as long as the identity has the right size for the multiplication to be defined. For a (2, 3) matrix A you need the 3 by 3 identity on the right (A times I) and the 2 by 2 identity on the left (I times A).

---

## 3. The Identity Times a Vector

The same do-nothing behaviour applies to vectors because a vector is just a matrix with one column.

```python
v = np.array([4, 3])
print(np.eye(2).dot(v))   # unchanged
# [4. 3.]
```

---

## 4. Identity and the Inverse Connected Directly

The identity matrix is the target the inverse lesson defined an inverse around: `A times A^-1 equals I`. Without an agreed target the definition of an inverse would have nothing to check itself against.

```python
A = np.array([[2, 0], [0, 4]])
A_inv = np.linalg.inv(A)
print(A.dot(A_inv))   # exactly the identity
# [[1. 0.]
#  [0. 1.]]
```

---

### 4.1 Using It to Verify Your Own Work

> **A concrete check**
> 
> After computing any inverse by hand or in code multiply the original matrix by the result and confirm the identity comes back. It is a fast reliable way to catch a mistake. For example the inverse of [[2 0] [0 4]] is [[0.5 0] [0 0.25]] and multiplying them gives [[1 0] [0 1]]. If it does not then the inverse is wrong somewhere. In code use `np.allclose(A @ A_inv, np.eye(2))` because floating point results can be off by tiny amounts.

---

## 5. Identity as a Starting Point

Beyond being a target the identity matrix is also a common neutral starting point. It represents a transformation with no stretching and no rotation and no change at all. That makes it a safe place to begin adjusting from. The BFGS optimisation method used by `scipy.optimize.minimize` is one example: it starts its running estimate of the curvature matrix from the identity and refines it at every step.

> **A concrete example**
> 
> Some weight initialisation schemes start a layer from the identity matrix or something close to it. The best known example is the IRNN paper from 2015 which initialised the recurrent weights of a simple RNN to the identity. The layer then starts by passing its input through with minimal distortion and training gradually shapes it from there.

---

## 6. Identity Matrices of Different Sizes

An identity matrix exists for every square size a 2 by 2 identity a 3 by 3 identity and so on always with exactly the same pattern of 1s on the diagonal and 0s elsewhere.

```python
print(np.eye(4))
# [[1. 0. 0. 0.]
#  [0. 1. 0. 0.]
#  [0. 0. 1. 0.]
#  [0. 0. 0. 1.]]
```

Some texts write the size as a subscript such as I_3 for the 3 by 3 identity when the context does not make the size obvious. NumPy keeps the size in the argument to `eye()`. So when reading unfamiliar code check that argument instead of assuming a fixed size.

Name the size explicitly in code and comments whenever more than one identity matrix could be meant in the same piece of work. A wrong size is caught by a shape error but only when that multiplication actually runs.

---

## 7. The Identity Matrix as a Transformation

Every matrix can be read as an instruction for moving points around a plane or a space: stretch this direction rotate that one squash another flat. The identity matrix is the one instruction that says do nothing at all. Feed it any point and the point comes back exactly where it started no stretch no rotation no shear.

![Applying the identity matrix](../images/identity-matrix/inline-32.svg)

*The point does not move at all it lands back on itself*

Compare that against a genuine transformation say one that scales every point by 2 along the x axis. Points spread outward distances change the picture visibly stretches. The identity matrix is the baseline every other transformation is measured against: how much does this matrix rotate scale or shear compared to doing nothing.

> **A concrete check**
> 
> Take the point (3 5) and multiply it by the 2 by 2 identity matrix. The result is (3 5) again. Now multiply it by a matrix that doubles the x coordinate and leaves y alone [[2 0] [0 1]]. The result is (6 5) a visible stretch. The identity is the only matrix for which the before and after points are always identical for every possible input point.

---

## 8. Diagonal Matrices vs the Identity Matrix

The identity matrix is a special case of a broader family called diagonal matrices matrices that have numbers only along the main diagonal and zeros everywhere else. A diagonal matrix scales each axis independently by whatever number sits in that diagonal slot while the identity matrix is the one diagonal matrix where every scale factor happens to be exactly 1.

```python
import numpy as np

D = np.diag([2, 3])        # scales x by 2 and y by 3
I = np.eye(2)              # scales x by 1 and y by 1 so no change

v = np.array([4, 5])
print(D.dot(v))   # stretched
# [ 8 15]
print(I.dot(v))   # unchanged
# [4. 5.]
```

This connection matters later in this module. When a matrix is diagonalised (rewritten in terms of its eigenvalues) those eigenvalues sit on a diagonal matrix with the same shape as the identity but with the eigenvalues in place of the 1s. Seeing the identity as one member of the diagonal family makes that later idea click faster.

---

## 9. Powers of the Identity Matrix

Multiplying a number by itself repeatedly usually changes it 2 squared is 4 2 cubed is 8. The identity matrix is immune to this. Multiplying the identity matrix by itself any number of times always gives back the identity matrix.

```python
I = np.eye(3)
print(np.array_equal(np.linalg.matrix_power(I, 5), I))     # still I
# True
print(np.array_equal(np.linalg.matrix_power(I, 100), I))   # still I
# True
S = np.array([[2, 0], [0, 2]])
print(np.linalg.matrix_power(S, 3))   # the stretch compounds: 2 cubed is 8
# [[8 0]
#  [0 8]]
```

This is another angle on the do-nothing property from section 7. If applying the identity once leaves every point unchanged then applying it a hundred times leaves it unchanged too. There is nothing to compound. Compare the scaling matrix S where every repeat compounds the stretch.

---

## 10. Identity Matrix and Solving Linear Systems

Solving a system of linear equations by hand using row operations is really a process of nudging a matrix step by step until it looks like the identity matrix. Once the coefficient matrix has been transformed into the identity whatever remains on the other side of the equation is the answer.

> **A concrete example**
> 
> To solve 2x = 6 you divide both sides by 2 to isolate x giving x = 3. The matrix version of a system does the same thing at a larger scale: row operations divide and combine rows until the coefficient matrix becomes the identity matrix at which point the right hand side directly reads off as the solution values one per variable.

This is also how an inverse can be computed by hand with a method called Gauss-Jordan elimination. Write the identity matrix next to the original matrix. Then apply row operations until the original matrix becomes the identity. The identity block on the right has absorbed the same operations and has become the inverse.

---

## 11. Identity and Orthogonal Matrices

A square matrix Q is called orthogonal when its columns all have length 1 and are all perpendicular to each other. The cleanest way to state that condition uses the identity: Q transposed times Q equals I. Orthogonal matrices represent pure rotations and reflections. They change direction but never stretch or shrink anything.

```python
Q = np.array([[0, -1], [1, 0]])   # a 90 degree rotation matrix
print(Q.T.dot(Q))                   # the identity
# [[1 0]
#  [0 1]]
```

The equation Q transposed Q equals I is the definition used in the later lessons on orthogonality and singular value decomposition. Whenever it holds the inverse of Q is simply its transpose. A transpose costs almost nothing compared with a general matrix inverse.

---

## 12. Identity Matrix and the Determinant

The determinant of a matrix is a single number that tells you how much the matrix scales area or volume. The identity changes nothing so it changes no areas or volumes either. Its determinant is always exactly 1 whatever its size.

```python
print(np.linalg.det(np.eye(2)))
# 1.0
print(np.linalg.det(np.eye(5)))
# 1.0
```

This gives a quick sanity check whenever a computed matrix is supposed to be a pure rotation: its determinant should be 1. A reflection gives -1. A determinant far from 1 or -1 on something meant to be a rotation usually signals a bug upstream. Note that a determinant of 1 alone does not prove a matrix is a rotation. The Q transposed Q equals I test is the full check.

---

## 13. Identity Matrix in Neural Networks

The do-nothing property of the identity shows up directly in modern neural network design. A residual connection is the key idea behind ResNet and every standard transformer. It adds a layer's output back to its own input instead of replacing the input. Structurally this is the same as passing the input through an identity matrix in parallel with the learned layer. So a layer that has learned nothing useful yet can easily stay close to doing nothing at all.

> **A concrete example**
> 
> A transformer block computes output = x + Sublayer(x) instead of output = Sublayer(x). If the sublayer's output starts near zero then the block starts out approximately equal to x. That is exactly what multiplying x by the identity would give. Training then only has to learn a useful adjustment on top of that unchanged baseline. Gradients can also flow straight back through the identity path. This is a large part of why very deep networks with residual connections train far more reliably than plain deep stacks.

---

## 14. Identity vs Zero vs General Diagonal

It helps to place the identity matrix side by side with two other matrices that get confused with it early on: the zero matrix that has zeros everywhere including the diagonal and a general diagonal matrix that can have any numbers on the diagonal. All three share the same overall shape only zeros off the diagonal but they behave completely differently under multiplication.

| Matrix | Diagonal values | Effect on a vector v |
|---|---|---|
| Zero matrix | all 0 | sends every v to the zero vector |
| Identity matrix | all 1 | returns v completely unchanged |
| General diagonal matrix | any numbers | scales each coordinate of v independently |

Mixing up the zero matrix and the identity matrix is a common early error because both look simple. The quickest way to keep them apart is to remember what each one does to a vector. The zero matrix destroys all information and the identity matrix keeps all of it.

---

## 15. A Worked Example

```python
B = np.array([[9, 2, 1], [4, 6, 3], [7, 0, 5]])
I = np.eye(3)
print(np.array_equal(B.dot(I), B))   # values match even though B.dot(I) is float
# True
print(np.allclose(B.dot(np.linalg.inv(B)), I))
# True
```

| Operation | Result |
|---|---|
| Any matrix times the identity | The exact same matrix unchanged |
| A matrix times its own inverse | The identity matrix |

---

## 16. Common Mistakes

- Assuming any matrix with only 0s and 1s is an identity matrix only the specific diagonal pattern qualifies.
- Trying to use an identity matrix of the wrong size it has to match the shape needed for the multiplication to line up.
- Confusing the identity matrix that leaves a matrix unchanged with the zero matrix that erases everything down to all zeros.

---

## 17. Practice: Build It Yourself

Write out on paper or in code the 4 by 4 identity matrix from memory then verify it against `np.eye(4)`. Next pick any 4 by 4 matrix A of your own choosing and confirm that A times I equals A and I times A also equals A. Finally take a 2 by 2 rotation matrix such as the 90 degree rotation used in section 11 and confirm that its transpose times itself gives the identity.

- Building the matrix from memory checks that the diagonal-of-1s rest-zeros pattern is fully internalized.
- Confirming A times I equals A on your own matrix checks the do-nothing property from section 2 firsthand.
- Confirming the rotation matrix condition checks the orthogonal matrix definition from section 11.

---

## Key Takeaway

The identity matrix has 1s down its diagonal and 0s everywhere else and multiplying any matrix or vector by it in either order leaves that matrix or vector completely unchanged exactly mirroring what multiplying by 1 does for ordinary numbers.

It plays a quiet but essential role throughout this module. It is the target of every matrix inverse and a neutral starting point for iterative algorithms. It is also the reference that confirms a computed inverse is correct.

It also comes up constantly in code as a default or a sanity check. You initialise a transformation as the identity before learning anything. You check a computed inverse against it. You test a rotation matrix with Q transposed Q equals I.

The next lesson covers the rank of a matrix which explains exactly when an inverse can reach the identity. Later lessons on orthogonality and singular value decomposition use the identity as the fixed reference point for no change. So the do-nothing intuition built here carries forward directly.

