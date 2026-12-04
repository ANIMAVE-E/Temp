# Local Minima

*AI Engineer › Statistics & Probability › Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/local-minima

A local minimum is a point where a function value is lower than every point immediately nearby without necessarily being the lowest point the function can reach anywhere. Gradient descent can settle into one and stop even when a better minimum exists somewhere else entirely on the same surface.

![Overview of local minima](../images/local-minima/1785439733787-714969312.png)

*The core ideas this lesson connects together*

---

## 1. What a Local Minimum Is

A local minimum is a point where the function value is lower than at every point in its immediate neighborhood. Moving a small distance in any direction from a local minimum only increases the function value at least locally.

```python
import numpy as np

def f(x):
    return x**4 - 4*x**2 + x

xs = np.linspace(-3, 3, 500)
ys = f(xs)
print(round(xs[np.argmin(ys)], 3))

# Output:
# -1.473
```

The grid search finds the lowest point near x = −1.473. This function also has a second dip near x = 1.347 that is a local minimum but not the lowest one. Section 9 finds both of them exactly.

This local-only view is exactly the limitation every gradient based method shares they optimize by feel following the immediate slope with no global map of the entire surface.

> **A concrete example**
> 
> For the function x squared the only point where the curve stops going down is x equals 0. Every other point has a neighbour closer to 0 with a smaller value. So x equals 0 is the only local minimum and it also happens to be the global one.

The term local is doing precise mathematical work here it means the comparison is only made against nearby points never against the function value everywhere else in its domain.

Recognizing that a point is only a local minimum not necessarily the best one available is the first step toward understanding why so many optimization techniques exist beyond plain gradient descent.

---

## 2. Local Versus Global Minima

A function can have many local minima but among all of them at most one or a tied set qualifies as the global minimum the single lowest value the function reaches anywhere in its domain. Every global minimum is automatically a local minimum but not every local minimum is global.

Identifying every local minimum of a complicated function analytically is often infeasible. That is why practical optimization relies on techniques like random restarts and momentum rather than an exhaustive search.

When multiple local minima happen to share the exact same lowest value they are all simultaneously considered global minima a tie rather than a single unique point.

This tie situation is more common than it might seem many functions built from repeating or symmetric patterns naturally produce several equally good minima.

---

## 3. Why Gradient Descent Can Get Stuck

Gradient descent only ever looks at the local slope at the current position it has no way of knowing whether a better minimum exists further away. Once it reaches a point where the gradient is zero and the surface curves upward in every direction it stops regardless of whether that point is the best possible minimum.

```python
def gradient_descent_1d(start, learning_rate, steps, grad_fn):
    x = start
    for _ in range(steps):
        x = x - learning_rate * grad_fn(x)
    return x

def grad(x):
    return 4*x**3 - 8*x + 1

print(round(gradient_descent_1d(-2.5, 0.01, 200, grad), 4))

# Output:
# -1.473
```

Started at −2.5 the search slides into the dip at −1.473 because that is the nearest valley downhill. This is a direct consequence of how gradient descent is defined. It has no mechanism for looking beyond the immediate neighbourhood of its current position.

This blindness to the broader shape of the function is the price paid for gradient descent efficiency it never needs to examine the entire surface only the small region immediately around its current position.

This blindness is not a flaw specific to gradient descent. It is a basic limitation of any method that only follows the local slope on a non-convex surface. The limitation cannot be removed only worked around which is what section 7 covers.

---

## 4. Starting Point Matters

Because gradient descent only follows the local slope where it starts strongly influences which local minimum it ends up in. Two different starting points on the same function can converge to two entirely different local minima.

```python
def gradient_descent_1d(start, learning_rate, steps, grad_fn):
    x = start
    for _ in range(steps):
        x = x - learning_rate * grad_fn(x)
    return x

def grad(x):
    return 4*x**3 - 8*x + 1

print(round(gradient_descent_1d(-2.5, 0.01, 200, grad), 4))
print(round(gradient_descent_1d(2.5, 0.01, 200, grad), 4))

# Output:
# -1.473
# 1.347
```

Starting at −2.5 ends in the deeper valley at −1.473 while starting at 2.5 ends in the shallower valley at 1.347. Neural network weights are initialised randomly mainly so that different neurons start out different from each other. If every weight started at the same value every neuron in a layer would learn the same thing. A side effect is that each training run starts from a different point on the loss surface and can end in a different minimum.

Training the same neural network architecture multiple times from different random initializations then keeping the best resulting model is a direct practical application of this starting-point sensitivity.

Some training setups deliberately try several different random seeds and keep the model that performs best on a validation set directly accounting for this starting point sensitivity.

---

## 5. Saddle Points

A saddle point has zero gradient just like a minimum. But the surface curves upward in some directions and downward in others. The classic example is f(x, y) = x² − y² at the point (0, 0). It looks like the middle of a horse saddle or a mountain pass. It is not a minimum at all but it can still slow gradient descent down a lot since the gradient becomes very small near it.

```python
def f(x, y):
    return x**2 - y**2

def gradient(x, y):
    return (2 * x, -2 * y)

print("gradient at (0, 0):", gradient(0, 0))
print("step along x:", round(f(0.1, 0.0), 4))
print("step along y:", round(f(0.0, 0.1), 4))

# Output:
# gradient at (0, 0): (0, 0)
# step along x: 0.01
# step along y: -0.01
```

The gradient at the origin is zero so a gradient check alone cannot tell it apart from a minimum. A small step along x raises the value while a small step along y lowers it. So (0, 0) is a saddle point and not a minimum.

Optimizers with momentum and per-parameter step sizes such as Adam tend to move through these flat saddle regions faster than plain gradient descent. Momentum keeps moving using speed from earlier steps and Adam enlarges steps along directions where gradients have been tiny.

Near a saddle point the gradient magnitude can shrink dramatically without actually being at a true minimum that can make training temporarily look like it has stalled even though it has not truly gotten stuck.

Distinguishing a true local minimum from a saddle point by eye on a training loss curve alone can be difficult the second derivative test from later in this lesson gives a more rigorous way to tell them apart.

---

## 6. Local Minima in High Dimensions

A key modern deep learning insight is that in very high dimensional parameter spaces bad local minima are far rarer than saddle points. For a point to be a true local minimum the surface must curve upward in every single direction at once. With millions of directions that becomes an increasingly unlikely coincidence. Dauphin and others made this argument in their 2014 paper Identifying and attacking the saddle point problem in high-dimensional non-convex optimization.

This insight reframed how researchers think about deep learning optimization shifting concern away from getting permanently stuck in a bad minimum and toward simply navigating past slow flat saddle regions efficiently.

Work such as Choromanska and others in 2015 The Loss Surfaces of Multilayer Networks found that for large networks most local minima have loss values close to each other. Training the same large network from many random starting points usually gives final losses that are remarkably close too.

---

## 7. Escaping Local Minima

Several practical techniques help an optimizer avoid getting stuck. Momentum keeps a running average of past gradients so accumulated speed can carry the search through a shallow dip. The noise in stochastic gradient descent covered earlier in this module can nudge a search out of a shallow basin. Random restarts from several starting points let the best result across many attempts be kept. Momentum gets its own lesson in the Deep Learning Fundamentals course.

None of these techniques guarantee finding the true global minimum they simply improve the odds of finding a good if not provably best minimum within a reasonable amount of training time.

Adaptive optimizers like Adam combine several of these ideas together blending a form of momentum with per-parameter learning rate adjustment specifically to navigate tricky regions of the loss surface more robustly.

Choosing among these escape techniques is rarely an either-or decision most modern training setups combine several of them together by default.

---

## 8. Visualizing Multiple Local Minima

![A function with two local minima](../images/local-minima/inline-58.svg)

*One is deeper than the other only the deeper one is the global minimum*

A real loss surface for a neural network exists in a space with millions of dimensions far beyond what any diagram could show directly this simplified 2D picture only illustrates the basic shape-based intuition.

Even so low dimensional visualizations like this remain a genuinely useful teaching tool for building the right intuition before working with the full unvisualizable complexity of a real model.

---

## 9. The Second Derivative Test

The second derivative is the derivative of the slope. It measures whether the curve is bending upward like a cup or downward like a cap. For a smooth function a point where the first derivative is zero is a local minimum if the second derivative there is positive and a local maximum if it is negative. Derivatives are taught properly in the Calculus (Basic) module that comes right after this one. Its Hessian (basic) lesson extends the same test to many variables where a positive definite Hessian at a zero gradient point confirms a local minimum.

```python
import sympy as sp

x = sp.symbols("x")
f_expr = x**4 - 4*x**2 + x
first_deriv = sp.diff(f_expr, x)
second_deriv = sp.diff(f_expr, x, 2)

for pt in sp.Poly(first_deriv, x).nroots():
    curvature = second_deriv.subs(x, pt)
    kind = "local minimum" if curvature > 0 else "local maximum" if curvature < 0 else "test fails"
    print(f"x = {float(pt):.4f}  second derivative = {float(curvature):.2f}  {kind}")

# Output:
# x = -1.4730  second derivative = 18.04  local minimum
# x = 0.1260  second derivative = -7.81  local maximum
# x = 1.3470  second derivative = 13.77  local minimum
```

This same curvature reasoning is what the convex vs non-convex functions lesson earlier in this module relies on. A convex bowl curves upward everywhere so it has no separate valleys to get trapped in.

When the second derivative test gives exactly 0 the test is inconclusive and additional information such as higher order derivatives is needed to determine whether the point is a minimum maximum or something else.

Running this kind of symbolic check with a tool like sympy is far more reliable than eyeballing a plotted curve especially for functions with several closely spaced critical points.

---

## 10. Local Minima and Model Capacity

The number and depth of local minima in a loss surface depends on how complex the model is. A model with a few parameters often has a simpler surface. A model with millions of parameters has an extremely complex surface. Yet research suggests most of its local minima end up nearly as good as each other in practice.

This is one of several findings that helped explain why very large neural networks despite having an enormous number of theoretically possible local minima still train successfully in practice.

---

## 11. A Worked Example

Find both local minima of the function f(x) = x to the 4th power minus 4x squared plus x by starting gradient descent from two different points.

```python
def f(x):
    return x**4 - 4*x**2 + x

def grad(x):
    return 4*x**3 - 8*x + 1

def gradient_descent_1d(start, learning_rate, steps, grad_fn):
    x = start
    for _ in range(steps):
        x = x - learning_rate * grad_fn(x)
    return x

result_a = gradient_descent_1d(-2.0, 0.01, 500, grad)
result_b = gradient_descent_1d(2.0, 0.01, 500, grad)
print(f"start -2.0 -> x = {result_a:.4f}  f(x) = {f(result_a):.4f}")
print(f"start  2.0 -> x = {result_b:.4f}  f(x) = {f(result_b):.4f}")

# Output:
# start -2.0 -> x = -1.4730  f(x) = -5.4442
# start  2.0 -> x = 1.3470  f(x) = -2.6186
```

The search from −2.0 reaches f = −5.4442 while the search from 2.0 reaches f = −2.6186. So the valley at x = −1.473 is the better one and it is the global minimum of this function. The one at 1.347 is only a local minimum.

These match the second derivative test from section 9 exactly. It found only two points with positive curvature so there are no other local minima to find for this function.

---

## 12. Common Mistakes

- Assuming gradient descent always finds the best possible minimum it only guarantees finding some local minimum on a non-convex surface.
- Panicking when training loss plateaus assuming it always means a bad local minimum when it may simply be a slow but still improving region or a saddle point being slowly escaped.
- Forgetting that starting point and randomness in initialization can meaningfully change which local minimum a model training run converges to.
- Overestimating how big a problem local minima are in modern deep learning where saddle points are now understood to be the more common practical obstacle.

A related trap worth naming directly: tuning a model for a very long time chasing a lower loss when the remaining gap may reflect an essentially negligible difference between two comparably good local minima.

It is also easy to mistake a temporarily slow-moving training loss for being permanently stuck when patience and continued training sometimes reveal it was only navigating a difficult saddle region.

---

## 13. Practice: Find Local Minima

Run gradient descent on f(x) = sin(x) plus 0.1 times x squared from three different starting points and compare the resulting minima found.

```python
import math

def gradient_descent_1d(start, learning_rate, steps, grad_fn):
    x = start
    for _ in range(steps):
        x = x - learning_rate * grad_fn(x)
    return x

def grad2(x):
    return math.cos(x) + 0.2*x

for start in [-5, 0, 5]:
    x_min = gradient_descent_1d(start, 0.1, 500, grad2)
    print(f"start {start:>2} -> x = {x_min:.4f}  f(x) = {math.sin(x_min) + 0.1*x_min**2:.4f}")

# Output:
# start -5 -> x = -1.3064  f(x) = -0.7946
# start  0 -> x = -1.3064  f(x) = -0.7946
# start  5 -> x = 3.8375  f(x) = 0.8316
```

Starting at −5 and at 0 both reach the valley at x = −1.3064. Starting at 5 ends in a different valley at x = 3.8375 whose value is much higher. This is the starting point sensitivity from section 4 again.

Try adjusting the learning rate in this same experiment and observe whether a different rate leads any of the three starting points to a different final minimum than before.

---

## 14. Key Takeaway

A local minimum is lower than every nearby point but not necessarily the best point overall and gradient descent that only follows the local slope can settle into one and stop there. In high dimensional deep learning models saddle points not genuine bad local minima are now understood to be the more common practical obstacle.

The global minima lesson immediately ahead covers the single best possible minimum every optimization process is ultimately hoping to find and the practical techniques used to search for it despite these local minima and saddle point challenges.

The second derivative test from section 9 and its multivariable Hessian based generalization give a precise checkable way to confirm a candidate point is genuinely a local minimum rather than a saddle point or something else entirely.

Model capacity from section 10 interacts with this whole picture. Research suggests larger models often have many local minima that are nearly as good as each other.

Recognizing whether slow training progress reflects a genuine problem or simply a difficult saddle region being navigated is one of the most valuable diagnostic instincts to develop when training real models.

