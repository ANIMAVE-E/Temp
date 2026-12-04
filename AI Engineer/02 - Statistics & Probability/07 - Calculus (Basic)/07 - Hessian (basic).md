# Hessian (basic)

*AI Engineer › Statistics & Probability › Calculus (Basic)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/hessian-basic

The Hessian collects every second order partial derivative of a multivariable function into a single matrix generalizing the ordinary second derivative that tells you whether a curve bends upward or downward into a tool that describes curvature in every direction at once for functions of many variables.

![Overview of the Hessian](../images/hessian-basic/1785439733788-371504064.png)

*The core ideas this lesson connects together*

---

## 1. What the Hessian Is

For a function of several variables the Hessian is a square matrix where each entry is a second order partial derivative the derivative of one partial derivative with respect to another variable. For a function of 2 variables the Hessian is a 2 by 2 matrix.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = x**2 + 3*x*y + y**2
hessian = sp.hessian(f, (x, y))
print(hessian)   # Matrix([[2, 3], [3, 2]])
```

For a function with n variables the Hessian is always an n by n matrix growing quadratically in size as more variables are added exactly the scaling issue covered later in section 9.

> **A concrete example**
> 
> For the function x squared plus 3xy plus y squared the entry in row 1 column 2 of the Hessian is the derivative of the x-partial-derivative with respect to y that works out to 3 matching the entry in row 2 column 1 exactly confirming the symmetry covered in the next section.

Reading the Hessian entries directly off a symbolic computation as sympy provides here is far less error prone than computing each second partial derivative by hand for anything beyond the simplest functions.

---

## 2. How the Hessian Generalizes the Second Derivative

For a single variable function the ordinary second derivative tells you whether the curve is bending upward concave up or downward concave down at a point. The Hessian extends this idea to a function of many variables describing how the function curves in every possible combination of directions simultaneously.

This generalization is a natural direct extension exactly the same way the gradient generalizes the single variable first derivative to a vector of many partial derivatives.

Just as a single positive second derivative confirmed a bowl shape in one dimension a Hessian with entirely positive eigenvalues confirms a bowl shape extended across every available dimension simultaneously.

---

## 3. The Hessian Is Symmetric

For smooth functions the order of taking partial derivatives does not matter meaning the Hessian is always a symmetric matrix equal to its own transpose exactly the property covered in the matrix transpose lesson.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = x**2 + 3*x*y + y**2
hessian = sp.hessian(f, (x, y))
print(hessian == hessian.T)   # True
```

This symmetry guarantee is what allows the Hessian eigenvalues used throughout this lesson to classify critical points to always be real numbers rather than complex ones following directly from the eigenvalues lesson result for symmetric matrices.

This symmetry is a direct mathematical consequence of a result called Clairaut's theorem (also called Schwarz's theorem) that guarantees mixed partial derivatives are equal for sufficiently smooth functions a detail worth knowing exists even without needing to prove it from scratch.

---

## 4. Positive Definite: A Local Minimum

If the Hessian at a point where the gradient is zero is positive definite meaning all its eigenvalues covered in the eigenvalues lesson are positive that point is a local minimum. This is the multivariable generalization of the single variable second derivative test.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = x**2 + 3*x*y + y**2
hessian = sp.hessian(f, (x, y))
print(hessian.eigenvals())   # {5: 1, -1: 1}
```

The output maps each eigenvalue to how many times it repeats. For the function from section 1 the eigenvalues are 5 and negative 1. One is positive and one is negative so the origin is not a minimum of x squared plus 3xy plus y squared at all. It is a saddle point as section 6 explains. This is a good warning that a function whose diagonal Hessian entries are both positive can still fail the test once the off-diagonal entries are large.

Positive definiteness is a stronger condition than simply having a positive determinant. For a 2 by 2 Hessian a quick equivalent test is that the top left entry is positive and the determinant is positive. Here the top left entry 2 is positive but the determinant 2 times 2 minus 3 times 3 equals negative 5 so the test fails which agrees with the eigenvalues.

This test generalizes the familiar single variable rule that a positive second derivative at a zero-slope point confirms a minimum extended cleanly to functions of any number of variables.

---

## 5. Negative Definite: A Local Maximum

If every eigenvalue of the Hessian at a zero-gradient point is negative that point is a local maximum instead the curvature bends downward in every direction.

A negative definite Hessian at a critical point is comparatively rare to encounter directly in machine learning since most loss functions are designed to be minimized rather than maximized.

---

## 6. Indefinite: A Saddle Point

If the Hessian has a mix of positive and negative eigenvalues the point is a saddle point curving upward in some directions and downward in others exactly the kind of point the local minima lesson identified as a common obstacle in high dimensional optimization.

Encountering a saddle point via this Hessian based test gives a precise mathematically justified label rather than relying on visual inspection of a plot that may not even be possible to draw for a high dimensional function.

Visualizing a saddle point directly is only possible in 2 or 3 dimensions in higher dimensions the eigenvalue based test from this section becomes the only practical way to confirm one exists.

---

### 6.1 When the Test Says Nothing

If any eigenvalue is exactly zero and the rest share one sign the Hessian test is inconclusive. The function x to the power 4 plus y to the power 4 has a Hessian full of zeros at the origin yet the origin is a minimum. The function x to the power 4 minus y to the power 4 has the same zero Hessian there and the origin is a saddle. In such cases you need higher order terms or a direct look at the function near the point.

```python
import sympy as sp
x, y = sp.symbols("x y")
for f in (x**4 + y**4, x**4 - y**4):
    print(sp.hessian(f, (x, y)).subs({x: 0, y: 0}))   # Matrix([[0, 0], [0, 0]]) both times
```

---

## 7. A Worked 2x2 Hessian Example

Compute the Hessian of f(x y) = x squared plus y squared at the origin and classify the critical point.

```python
import sympy as sp
x, y = sp.symbols("x y")
f2 = x**2 + y**2
h2 = sp.hessian(f2, (x, y))
print(h2)                # Matrix([[2, 0], [0, 2]])
print(h2.eigenvals())    # {2: 2}
```

The output {2: 2} means the eigenvalue 2 appears twice. Both are positive so the origin is a local minimum. Since the off-diagonal entries are 0 in this example the eigenvalues can be read directly off the diagonal without any additional computation.

This simple diagonal Hessian case is the easiest possible one to classify by hand most real functions produce Hessians with nonzero off-diagonal entries requiring a full eigenvalue computation.

---

## 8. The Hessian and Newton's Method

Newton's method uses the Hessian directly in its update rule incorporating curvature information to take smarter often faster converging steps than plain gradient descent that only uses first order gradient information.

```python
import numpy as np

def grad(p):
    x, y = p
    return np.array([2*x + 3*y - 1, 3*x + 10*y + 2])

H = np.array([[2.0, 3.0], [3.0, 10.0]])

p = np.array([5.0, 5.0])
step = np.linalg.solve(H, grad(p))
p_new = p - step
print(p_new.round(4))           # [ 1.4545 -0.6364]
print(grad(p_new).round(10))    # [0. 0.]
```

This code minimizes f equals x squared plus 3xy plus 5y squared minus x plus 2y. Its Hessian is the constant matrix H and its determinant 20 minus 9 equals 11 is positive with a positive top left entry so it is positive definite. One Newton step from (5 5) lands exactly on the minimum where the gradient is zero because for a quadratic function the Newton step is exact. Notice the code solves the linear system H times step equals gradient instead of inverting H which is cheaper and numerically safer.

Because Newton's method uses curvature information it can converge in far fewer steps than gradient descent on well behaved functions at the cost of needing to compute and invert the Hessian at every single step.

Despite this faster convergence in ideal conditions Newton's method can behave poorly or even move toward a maximum instead of a minimum if the Hessian is not positive definite at the current point an important caveat.

This tradeoff faster convergence per step against a much higher cost per step is the same fundamental tension that shows up throughout optimization whenever more information is used to guide the search.

---

## 9. Why the Hessian Is Rarely Used Directly in Deep Learning

For a model with millions of parameters the Hessian would be a matrix with trillions of entries far too large to compute store or invert in practice. This is exactly why deep learning almost always relies on first order methods like gradient descent and its variants rather than second order methods that need the full Hessian.

This scaling problem is precisely why approximate cheaper alternatives to the full Hessian covered in the next section were developed for practical large scale optimization.

Deep learning does still use the Hessian indirectly. A Hessian-vector product gives the Hessian multiplied by one chosen vector without ever building the matrix and it costs about as much as two gradient computations. Researchers use it to measure the sharpness of a loss surface and some optimizers use it internally.

```python
import torch
from torch.func import grad, jvp

def f(w):
    return w[0]**2 + 3*w[0]*w[1] + w[1]**2

w = torch.tensor([1.0, 2.0])
v = torch.tensor([1.0, 0.0])

_, hvp = jvp(grad(f), (w,), (v,))
print(hvp)   # tensor([2., 3.])
```

With v equal to (1 0) the product picks out the first column of the Hessian Matrix([[2 3] [3 2]]) which is (2 3) exactly as printed. The same call works unchanged for a model with millions of parameters because only vectors are ever stored.

---

## 10. Approximating the Hessian

Since computing the exact Hessian is often too expensive quasi-Newton's methods like BFGS and its memory-efficient variant L-BFGS build up an approximation of the Hessian gradually from successive gradient measurements capturing much of the useful curvature information without ever forming the full matrix explicitly.

```python
import numpy as np
from scipy.optimize import minimize

result = minimize(lambda v: v[0]**2 + v[1]**2, [3, 4], method="L-BFGS-B")
print(np.round(result.x, 4) + 0.0, result.success)   # [0. 0.] True
```

L-BFGS is a popular choice for problems with a moderate number of parameters too many for a full Hessian but smooth enough to benefit from curvature information. It never stores even the approximated Hessian. It keeps only a small window of recent gradient and position changes which is what makes it memory efficient. PyTorch also ships it as torch.optim.LBFGS.

---

## 11. The Hessian and Convexity

For a twice differentiable function on a convex domain the function is convex exactly when its Hessian is positive semi-definite at every point. This ties back to the convex versus non-convex functions lesson in the Optimization module and gives a formal test that does not depend on recognising a bowl shape by eye.

Positive semi-definite allows the eigenvalues to be zero as well as positive a slightly weaker condition than the strictly positive definite case used to confirm a genuine local minimum earlier in this lesson.

---

## 12. A Worked Example

Compute the Hessian of f(x y) = x squared minus y squared at the origin and classify the critical point using its eigenvalues.

```python
import sympy as sp
x, y = sp.symbols("x y")
f3 = x**2 - y**2
h3 = sp.hessian(f3, (x, y))
print(h3)                # Matrix([[2, 0], [0, -2]])
print(h3.eigenvals())    # {2: 1, -2: 1}
```

The negative eigenvalue along the y direction here reflects the fact that this particular function curves downward along y even though it curves upward along x precisely the mixed-curvature signature of a saddle point.

Contrast this saddle point result directly against the earlier all-positive-eigenvalue local minimum example the sign pattern of the eigenvalues is the entire difference between the two classifications.

---

## 13. Common Mistakes

- Assuming a zero gradient alone confirms a minimum without also checking the Hessian a zero gradient can just as easily indicate a saddle point or a maximum.
- Confusing the Hessian with the Jacobian the Hessian is specifically the matrix of second derivatives of a single scalar function while the Jacobian covers first derivatives of a vector valued function.
- Attempting to compute and invert a full Hessian for a large neural network an approach that is computationally infeasible at that scale.
- Forgetting that the Hessian classification only applies exactly at a point where the gradient is already zero applying it elsewhere gives no meaningful minimum or maximum conclusion.

It is also easy to forget that the Hessian must be evaluated at a specific point its entries generally change from one point to another for anything but the simplest quadratic functions.

---

## 14. Practice: Classify a Critical Point

Compute the Hessian of f(x y) = negative x squared minus y squared at the origin and classify the resulting critical point.

```python
import sympy as sp
x, y = sp.symbols("x y")
f4 = -x**2 - y**2
h4 = sp.hessian(f4, (x, y))
print(h4.eigenvals())
```

Compare the resulting eigenvalue signs here against the earlier local minimum and saddle point examples in this lesson confirming the classification rule holds consistently across all three cases.

Try one more variation f(x y) equals negative x squared plus y squared and confirm it also produces a mixed-sign eigenvalue pair another saddle point just oriented differently than the earlier example.

> **Answer**
> 
> For negative x squared minus y squared the Hessian is Matrix([[-2 0] [0 -2]]) and the output is {-2: 2}. Both eigenvalues are negative so the origin is a local maximum. For negative x squared plus y squared the eigenvalues are negative 2 and 2 so the origin is a saddle point that curves down along x and up along y.

---

## Key Takeaway

The Hessian collects every second order partial derivative into a matrix generalizing the single variable second derivative test to classify a critical point as a local minimum local maximum or saddle point based on its eigenvalues. It also powers second order optimization methods like Newton's method though its size makes it impractical for the enormous models used in deep learning.

This lesson closes out the Calculus Basic module by tying together every earlier idea limits define the derivative derivatives and partial derivatives measure rates of change the chain rule connects composed functions the gradient collects first order information the Jacobian generalizes it to vector valued functions and the Hessian adds the second order curvature information needed to fully classify a critical point.

The convexity connection from section 11 is worth remembering directly checking a function Hessian for positive semi-definiteness everywhere is the formal general purpose way convexity gets verified mathematically beyond just recognizing familiar bowl shapes by eye.

Recognizing when a full Hessian is feasible to compute small models and classical optimization problems versus when it is not large neural networks is a practical judgment call that shapes which optimization method is even an option.

