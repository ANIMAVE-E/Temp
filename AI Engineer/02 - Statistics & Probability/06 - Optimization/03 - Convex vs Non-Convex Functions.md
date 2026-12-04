# Convex vs Non-Convex Functions

*AI Engineer › Statistics & Probability › Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/convex-vs-non-convex-functions

Convexity is the property that tells you before running any optimization whether you can trust an algorithm to find the true best answer or whether you can only hope for a decent one. A convex function is shaped like a single bowl with no separate dips while a non-convex function can have many dips bumps and flat stretches. This difference is the reason optimization theory treats the two cases so differently.

![A function branching into convex single bowl shape or non-convex multiple dips and bumps](../images/convex-vs-non-convex-functions/1785439732276-659582719.png)

*Whether a function is convex or non-convex determines what optimization guarantees are available*

---

## 1. What Makes a Function Convex

A function is convex when its graph never rises above the straight line drawn between any two points on that graph. In other words every chord sits on or above the curve. Equivalently picture the region above the curve. For a convex function that entire region is one solid shape with no dents cut into it exactly like the inside of a bowl sitting right side up.

This geometric property has an enormous practical consequence. On a convex function every local minimum is also a global minimum. There is no separate disconnected dip hiding somewhere else that could trap a search algorithm. Two fine points are worth knowing. A strictly convex function such as x squared has at most one lowest point. Some convex functions have no lowest point at all such as e to the power x which keeps falling toward 0 as x goes left but never reaches it.

> **A useful mental picture**
> 
> Drop a marble anywhere onto a convex bowl and it always rolls down to the exact same bottom point no matter where it started. That single unavoidable destination is precisely the global minimum of the function.

Convexity is a property of a function over a whole interval or region not something that can be checked at a single point in isolation. We say a function is convex on an interval or convex everywhere. For example x cubed is convex on the interval of positive x but not convex across the whole number line.

---

## 2. The Bowl Shape Intuition

The simplest convex function is f of x equals x squared a plain parabola opening upward with its lowest point sitting at x equals zero. Every straight line connecting two points on this parabola sits entirely above or on the curve itself never dipping below it that is exactly the geometric signature of convexity.

```python
import numpy as np

def f(x):
    return x ** 2

xs = np.linspace(-5, 5, 11)
for x in xs:
    print(x, f(x))
# -5.0 25.0 down to 0.0 0.0 and back up to 5.0 25.0
# a single smooth bowl with its minimum at x = 0

```

Adding a constant shifting the bowl left or right or stretching it taller or shorter never changes this basic bowl shape and a sum of convex functions is itself always convex that is why so many practical loss functions built by adding simple pieces together end up convex.

---

## 3. The Formal Definition: The Line Segment Test

Formally a function f is convex if for any two points x1 and x2 in its domain and any weight t between 0 and 1 the following always holds f evaluated at t times x1 plus 1 minus t times x2 is less than or equal to t times f of x1 plus 1 minus t times f of x2. In plain language the function value at any point between x1 and x2 never exceeds the corresponding point on the straight line connecting f of x1 and f of x2.

```python
def is_convex_at_points(f, x1, x2, t=0.5):
    between = t * x1 + (1 - t) * x2
    lhs = f(between)
    rhs = t * f(x1) + (1 - t) * f(x2)
    return lhs <= rhs   # True is consistent with convexity at this pair

print(is_convex_at_points(lambda x: x**2, -3, 5))            # True
print(is_convex_at_points(lambda x: x**4 - 4*x**2, -1.4, 1.4))  # False, the chord passes below the bump at 0

```

Checking this inequality at just one pair of points can only ever disprove convexity never fully prove it true convexity requires the inequality to hold for every possible pair of points and every weight t that is why the second derivative test covered later in this lesson is usually the more practical tool.

---

## 4. What Non-Convex Means

A non-convex function is simply any function that is not convex meaning at least one pair of points exists where the line segment test above fails the straight line between them dips below the actual curve somewhere. Visually this shows up as one or more separate dips bumps or flat plateaus scattered across the domain rather than a single uninterrupted bowl.

Non-convexity is not a rare unusual edge case it is in fact the default state for most interesting real world functions especially anything built from a complex composition of nonlinear pieces that is exactly the situation a modern neural network sits in.

| Property | Convex function | Non-convex function |
|---|---|---|
| Number of separate dips | At most one connected valley | Can be zero one or many |
| Local minimum is global minimum | Always true | Not guaranteed |
| Line segment test | Always holds | Fails for at least one pair |
| Typical example | x squared or the absolute value of x | Neural network training loss |

```python
def f(x):
    return x**4 - 4*x**2   # a classic double-well non-convex function

xs = [-3, -2, -1.4, 0, 1.4, 2, 3]
for x in xs:
    print(x, round(f(x), 4))
# -3 45
# -2 0
# -1.4 -3.9984
# 0 0
# 1.4 -3.9984
# 2 0
# 3 45
# two separate dips near x = -1.41 and x = 1.41 (the exact minima sit at plus and minus the square root of 2 where f is -4) with a small bump at x = 0

```

---

## 5. Local Minima Local Maxima and Saddle Points in Non-Convex Landscapes

A non-convex landscape can contain three distinct kinds of flat looking points. A local minimum is lower than every nearby point but not necessarily the lowest point overall covered fully in a later lesson of this module. A local maximum is higher than every nearby point a small hilltop. A saddle point curves upward in one direction and downward in another simultaneously neither a minimum nor a maximum but still a point where the slope momentarily flattens out.

- Local minimum lower than every immediate neighbor but possibly not the global lowest point.
- Local maximum higher than every immediate neighbor a small peak.
- Saddle point flat in the sense that the slope is momentarily zero but rising in some directions and falling in others.

> **Why this distinction matters later**
> 
> A search algorithm that only ever checks whether the slope is momentarily flat cannot by that check alone tell a genuine minimum apart from a saddle point an important subtlety picked up again in the local minima lesson later in this module.

---

## 6. Why Convexity Matters for Optimization Guarantees

For a convex objective function an algorithm that reliably walks downhill such as gradient descent with a small enough step size is guaranteed to approach the global minimum whenever one exists since there is nowhere else lower for it to get stuck. This guarantee is one of the most valuable properties an optimization problem can have. It turns finding the best possible answer into a dependable procedure rather than a matter of luck.

For a non-convex objective function no such guarantee exists. Gradient descent can walk downhill faithfully and still end up stopping at a local minimum a local dip that is not the lowest point across the whole domain simply because there was no further downhill direction visible from where it happened to stand.

| Function type | Optimization guarantee |
|---|---|
| Convex | Any local minimum found is guaranteed to be the global minimum |
| Non-convex | No guarantee the point found could be a local minimum only |

This is precisely why a research paper reporting a new optimizer will often first demonstrate it on convex benchmark problems where the correct answer is known in advance and can be checked exactly before ever testing it on genuinely non-convex problems like real neural network training where no such ground truth answer is available to check against.

---

## 7. A Visual Comparison: Convex Bowl Versus Non-Convex Landscape

Placing the two shapes side by side makes the practical difference immediate. On the convex bowl dropping a marble from any starting position sends it rolling to the exact same single lowest point every time. On the non-convex landscape the same marble can settle into different dips entirely depending on exactly where it was dropped and some of those dips are noticeably shallower than others.

![Side by side comparison of a convex bowl shaped curve and a non-convex bumpy curve with multiple local minima and a local maximum](../images/convex-vs-non-convex-functions/inline-57.svg)

*A convex bowl always sends a marble to the same bottom; a non-convex landscape can trap it in different dips*

This picture is exactly why the phrase loss landscape is used so often when discussing neural network training the shape of that landscape convex or not directly determines how much a training run outcome depends on where it happened to start.

Notice also that the non-convex panel includes a genuine local maximum sitting between the two dips a point where the slope is momentarily flat but the surrounding landscape rises on both sides a small hilltop rather than a valley.

---

## 8. Testing Convexity with the Second Derivative

For a smooth function of one variable the most practical convexity test uses the second derivative. The first derivative is the slope of the curve at a point and the second derivative measures how that slope is changing which is the curvature. You will learn to compute both properly in the Calculus (Basic) module later in this course. For now the rule is simple. If the second derivative is greater than or equal to zero everywhere the curve always bends upward like a bowl and the function is convex. If the second derivative is negative anywhere the curve bends downward there and the function is not convex.

```python
import sympy as sym

x = sym.Symbol('x')
f1 = x**2
f2 = x**3 - 3*x

print(sym.diff(f1, x, 2))   # 2, always positive, convex everywhere
print(sym.diff(f2, x, 2))   # 6*x, negative for x < 0, not convex everywhere

```

For functions of several variables such as a neural network loss with thousands of parameters the equivalent tool is the Hessian matrix which is the table of all second derivatives and also appears in the Calculus (Basic) module. A function is convex on a region exactly when its Hessian is positive semidefinite at every point of that region. That is the many variable version of the same nonnegative second derivative idea.

---

## 9. Common Convex Functions in Machine Learning

Several widely used loss functions are convex by design that is a large part of why they were chosen in the first place. Mean squared error the loss function covered in the previous lesson is convex with respect to the model parameters in plain linear regression. Logistic regression loss a form of cross entropy is also convex with respect to its parameters.

| Model or loss | Convex with respect to its parameters |
|---|---|
| Linear regression MSE loss | Yes |
| Logistic regression cross entropy loss | Yes |
| Support vector machine hinge loss | Yes |
| Deep neural network any loss | No generally non-convex |

This is exactly why training classical linear regression and logistic regression is considered a solved problem. A good optimizer is guaranteed to reach a best set of parameters while training a deep network offers no such guarantee no matter how good the optimizer is.

> **Convex does not mean simple**
> 
> Some convex optimization problems particularly ones with thousands of constraints in operations research or finance are still computationally demanding to solve at scale convexity guarantees that a global minimum exists and is reachable in principle it does not automatically make finding it fast or cheap.

---

## 10. Why Neural Network Loss Landscapes Are Non-Convex

A neural network stacks many layers of weighted sums followed by nonlinear activation functions and composing several nonlinear pieces together plus the fact that swapping two hidden neurons and their weights produces an identical network both introduce many dips bumps and symmetric duplicate solutions into the loss landscape. The result is a training loss surface viewed across all the network weights that is famously and unavoidably non-convex.

This is a well documented widely studied fact in deep learning research and it means training a large neural network is fundamentally a best effort search rather than a guaranteed exact solve an important expectation to set correctly before ever starting a training run.

> **Symmetry creates duplicate minima**
> 
> In a neural network permuting the neurons within a hidden layer along with their weights produces a mathematically identical network with identical loss. So every good minimum comes with many equivalent copies scattered across the parameter space. If the loss were convex the average of two such copies would have to be at least as good but that averaged network usually performs much worse. This is one clear structural reason network losses are not convex.

---

## 11. Living With Non-Convexity in Deep Learning Practice

Despite the lack of a global guarantee deep learning practice has found that gradient based training reliably reaches good usable solutions on non-convex loss landscapes. Stochastic gradient descent and the learning rate are covered in the next few lessons of this module. Momentum adaptive optimizers such as Adam and careful weight initialization come up again when you train neural networks and they all help a search avoid getting stuck in a poor quality dip.

- Careful weight initialization avoids starting the search in an especially poor region of the landscape.
- Momentum helps a search carry enough speed to roll past small shallow dips rather than stopping in them.
- Many independent training runs from different starting points can be compared keeping whichever run reaches the lowest loss.

Empirically researchers have also found that in very high dimensional parameter spaces the kind neural networks live in most of the flat stuck feeling points a training run encounters turn out to be saddle points rather than genuine poor local minima a subtlety explored in more depth in the local minima lesson later in this module.

---

## 12. Convexity and Constraints: Convex Sets

Convexity also applies to sets of points not just functions. A set is convex if the straight line connecting any two points inside it stays entirely inside the set as well a full circle or a rectangle are convex sets while a crescent or star shape is not. When both the objective function and the feasible region the set defined by the constraints from the objective function lesson are convex the entire optimization problem is called a convex optimization problem the best behaved category of optimization problem there is.

This combined condition a convex function over a convex feasible region is precisely the formal definition used throughout convex optimization theory and it is what allows an entire mature branch of mathematics to offer guaranteed provably correct solutions for a wide range of practical engineering and business problems.

- A circle or a filled rectangle convex set.
- A star shape or a crescent moon shape not a convex set.
- The set of price values between 0 and 20 from the objective function lesson a convex set since it is a plain interval.

---

## 13. Worked Example: Testing Convexity of a Simple Function

Test whether f of x equals x to the fourth power minus 4 times x squared is convex across its entire domain by examining its second derivative.

```python
import sympy as sym

x = sym.Symbol('x')
f = x**4 - 4*x**2

first = sym.diff(f, x)
second = sym.diff(f, x, 2)
print("f'(x) =", first)     # f'(x) = 4*x**3 - 8*x
print("f''(x) =", second)   # f''(x) = 4*(3*x**2 - 2) which is 12x squared minus 8

for val in [-3, -1, 0, 1, 3]:
    print(val, second.subs(x, val))
# -3 100
# -1 4
# 0 -8
# 1 4
# 3 100

```

| x | Second derivative 12x squared minus 8 | Sign |
|---|---|---|
| -3 | 100 | Positive |
| -1 | 4 | Positive |
| 0 | -8 | Negative |
| 1 | 4 | Positive |
| 3 | 100 | Positive |

Because the second derivative is negative near x equals zero this function is not convex across its whole domain. That matches the fact that it has two separate local minima with one local maximum between them which is the classic w shaped double well curve used in this lesson as a simple hand checkable non-convex example.

This double well shape is a genuinely useful mental reference to keep for the rest of this module it is the smallest simplest example that still captures every key non-convex phenomenon at once two distinct local minima competing with each other and a local maximum sitting between them acting as the ridge separating their two basins.

---

## 14. Common Mistakes

- Assuming that because a function looks smooth and simple it must be convex many smooth simple looking functions such as x cubed are not convex everywhere.
- Checking the line segment test at only one pair of points and concluding convexity holds everywhere one passing pair proves nothing about the rest of the domain.
- Forgetting that a sum of a convex piece and a non-convex piece is not automatically convex overall.
- Assuming that because gradient descent converged to some point that point must be the global minimum this is only guaranteed for convex problems.
- Confusing a convex function with a convex set the two ideas are related but describe different objects functions versus regions of points.

A final subtle mistake assuming that adding regularization automatically makes a non-convex loss convex a regularization term like the one covered in the loss function lesson can smooth a landscape somewhat but it does not by itself remove the fundamental non-convexity coming from a deep network's layered nonlinear structure.

---

## 15. Practice: Classify Functions as Convex or Non-Convex

For each function below compute the second derivative and classify it as convex everywhere or not convex everywhere across the real number line.

```python
import sympy as sym
x = sym.Symbol('x')

candidates = {
    "f1": x**2 + 3*x + 5,
    "f2": sym.exp(x),
    "f3": x**3,
    "f4": -x**2,
}

# TODO: for each candidate, compute sym.diff(expr, x, 2)
# and decide whether the second derivative is always
# nonnegative (convex), always negative (concave, the
# mirror image of convex), or mixed in sign (neither)
```

As a hint while working through this f1 and f2 should both turn out convex everywhere f4 is concave everywhere the exact upside down mirror of a convex bowl and f3 is the interesting case convex for positive x but not convex once negative x is included.

As a final check turn each candidate into a normal Python function with `sym.lambdify(x, expr)` and pass it to the is_convex_at_points helper from section 3 at several different pairs of x values. Wherever the second derivative is negative you should be able to find a pair that fails the line segment test.

---

## Key Takeaway

A convex function has exactly one bowl shaped minimum and no other competing dips that is precisely why any reliable downhill search is guaranteed to find its single global minimum. A non-convex function offers no such guarantee it can contain multiple local minima local maxima and saddle points and a downhill search can get stuck in any one of them depending purely on where it started.

Neural network training losses are famously non-convex yet deep learning still works remarkably well in practice through careful initialization momentum and other training techniques. The next lesson turns to gradient descent itself the concrete algorithm that walks downhill across exactly these kinds of landscapes convex or not one step at a time.

Keep the marble and bowl picture from this lesson in mind going forward gradient descent is literally the mathematics of that rolling marble and every subsequent lesson in this module describes some detail of how that rolling actually proceeds step by step.

Whenever a training result seems oddly sensitive to a random seed or a starting point non-convexity not a bug is very often the honest underlying explanation a healthy default assumption to carry into the rest of this module.

