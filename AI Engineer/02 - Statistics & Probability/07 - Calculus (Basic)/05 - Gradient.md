# Gradient

*AI Engineer › Statistics & Probability › Calculus (Basic)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/gradient

The gradient of a multivariable function is the vector formed by stacking together every one of its partial derivatives one entry per input variable into a single ordered list. It directly builds on the partial derivatives lesson just before this one and it is the exact object that makes gradient descent the most widely used training algorithm in machine learning possible.

![Every partial derivative of a function gets stacked into one vector called the gradient](../images/gradient/1785439732277-140508876.png)

*The gradient collects every partial derivative of a function into a single vector.*

This lesson covers how the gradient is built what it is called and written and most importantly what it means geometrically it points in the exact direction a function increases fastest a fact with enormous consequences for optimization. You already used this idea in the gradient descent lesson of the Optimization module and this lesson explains where it comes from.

---

## 1. The Gradient: A Vector of All Partial Derivatives

For a function of several variables the partial derivatives lesson showed how to compute the rate of change with respect to each variable separately one number per variable. The gradient simply gathers all of those individual numbers together into a single vector rather than leaving them as separate disconnected values.

For a function f of x and y the gradient is the two-entry vector containing the partial derivative with respect to x followed by the partial derivative with respect to y. For a function of many more variables the gradient simply has many more entries one for every single input variable.

---

### 1.1 The Gradient Is a Vector Not a Number

This is worth stating explicitly since it is easy to blur after working with single-variable derivatives that are always plain numbers. The gradient of a multivariable function is always a vector with as many entries as the function has input variables never collapsed down to a single number.

---

## 2. Notation: The Nabla Symbol

The gradient of a function f is written using an upside-down triangle symbol called nabla placed directly in front of f. Nabla f is read aloud as simply the gradient of f and it stands for the entire vector of partial derivatives at once not any single one of them individually.

```python
# Notation:
#   grad(f)  or  nabla f
# stands for the vector of every partial derivative of f, one entry per variable

import sympy as sp
x, y = sp.symbols("x y")
f = x**2 + y**2
grad = [sp.diff(f, v) for v in (x, y)]
print(grad)   # [2*x, 2*y]
```

---

### 2.1 Subscript Notation for the Gradient

Some texts write the gradient with a small subscript naming the variables it is taken with respect to nabla subscript x comma y of f useful mainly when a function has other symbols present like fixed constants that should not be confused with the variables the gradient is actually built from.

---

## 3. Building the Gradient from Partial Derivatives

Constructing a gradient is entirely mechanical once every individual partial derivative has been computed using exactly the techniques from the previous lesson freeze every variable except one differentiate with respect to that one then repeat for every other variable in turn.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = x**2 * y + 3*y
grad_f = sp.Matrix([sp.diff(f, x), sp.diff(f, y)])
print(grad_f.T)   # Matrix([[2*x*y, x**2 + 3]])
```

The order of the entries matters and it must stay consistent the entry for x always comes first the entry for y always comes second matching whatever ordering convention was chosen for the input variables of the function in the first place.

It is worth double checking a hand-built gradient against a symbolic tool like sympy whenever possible since a single dropped term in one partial derivative silently produces a gradient vector pointing in a slightly wrong direction an easy mistake to miss without a numeric check.

---

## 4. A Worked Example Computing the Gradient of a Simple Function

Take f of x and y equals x squared plus y squared one of the simplest possible bowl-shaped functions and compute its gradient at the point x equals 1 y equals 2.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = x**2 + y**2
fx = sp.diff(f, x)
fy = sp.diff(f, y)
print(fx, fy)                                          # 2*x 2*y
print(fx.subs({x: 1, y: 2}), fy.subs({x: 1, y: 2}))   # 2 4
```

| Entry | Expression | Value at (1 2) |
|---|---|---|
| With respect to x | 2x | 2 |
| With respect to y | 2y | 4 |

So the gradient of f at the point (1 2) is the vector (2 4). This vector taken as a direction on the flat x y plane points away from the origin exactly toward increasing values of x squared plus y squared the steepest uphill direction at that point a fact developed fully next.

---

## 5. Geometric Meaning: Direction of Steepest Ascent

The single most important fact about the gradient is geometric at any given point the gradient vector points in the exact direction the function increases fastest out of every possible direction you could step in from that point. No other direction produces a faster rate of increase than the one the gradient points in.

This is a real result not just a definition. It comes from the directional derivative. If u is any unit vector the rate at which f changes when you step in direction u is the dot product of the gradient with u. By the dot product formula this equals the gradient magnitude times the cosine of the angle between them. Cosine is largest at an angle of zero so the rate is largest exactly when u points the same way as the gradient and that largest rate equals the gradient magnitude.

```python
import numpy as np

grad = np.array([2.0, 4.0])
best_angle, best_rate = None, -np.inf
for deg in range(0, 360, 15):
    u = np.array([np.cos(np.radians(deg)), np.sin(np.radians(deg))])
    rate = grad @ u
    if rate > best_rate:
        best_angle, best_rate = deg, rate

print(best_angle, round(best_rate, 3))                                      # 60 4.464
print(round(np.degrees(np.arctan2(4, 2)), 1), round(np.linalg.norm(grad), 3))   # 63.4 4.472
```

The code tries 24 directions around the point (1 2) using the gradient (2 4) from the worked example. The best direction it finds is 60 degrees which is the tried angle closest to the true gradient direction of about 63.4 degrees. Its rate of 4.464 is just under the gradient magnitude of 4.472 which is the highest rate any direction can reach.

> **Not just any uphill direction the steepest one**
> 
> Many directions from a given point might lead uphill to some degree but only one specific direction the one the gradient points in leads uphill at the fastest possible rate. Every other uphill direction increases the function more slowly than that one.

---

## 6. The Negative Gradient: Direction of Steepest Descent

Since the gradient points in the direction of fastest increase simply flipping every entry of the gradient to its negative gives the direction of fastest decrease the steepest downhill direction available at that point. This single flipped-sign fact is the entire mathematical seed behind gradient descent.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = x**2 + y**2
grad_at_point = sp.Matrix([sp.diff(f, x), sp.diff(f, y)]).subs({x: 1, y: 2})
print(grad_at_point.T)        # Matrix([[2, 4]]), steepest ascent
print((-grad_at_point).T)     # Matrix([[-2, -4]]), steepest descent
```

Repeatedly stepping a small amount in the direction of the negative gradient recomputing the gradient at each new point and stepping again is exactly gradient descent the optimization procedure you met earlier in the gradient descent lesson of the Optimization module. That lesson did not need a new mathematical object it reused precisely the gradient explained here.

---

## 7. Geometric Visualization: Contour Plots and Gradient Vectors

![Concentric contour rings around a minimum with blue gradient arrows at several points all pointing outward uphill away from the minimum](../images/gradient/inline-59.svg)

*Each ring marks a fixed function value; the gradient at any point always points straight uphill away from the minimum.*

A contour plot draws curves connecting every point that shares the same function value much like elevation lines on a hiking map. For the bowl-shaped function used throughout this lesson those contour lines are simple circles or ellipses centered on the minimum with outer rings marking higher function values than inner rings.

At any point on the diagram the gradient vector points directly away from the minimum perpendicular to the contour ring passing through that point exactly the steepest uphill direction available there matching the arithmetic result computed in the earlier worked example.

---

## 8. Why the Gradient Is Perpendicular to Contour Lines

Moving along a contour line by definition keeps the function value completely unchanged since every point on that line shares the same value. Any direction that changes the function value fastest must therefore point away from the contour line entirely not along it and this fastest-changing direction is always exactly perpendicular to the contour at that point. The directional derivative explains why. Along the contour the rate of change is zero so the gradient dotted with the contour direction is zero and a zero dot product means the two vectors are perpendicular.

---

### 8.1 A Useful Mental Check

This perpendicularity fact is a genuinely useful sanity check when sketching a gradient vector on a contour diagram by hand if the arrow you have drawn is not roughly perpendicular to the contour ring it starts on something has gone wrong in the sketch.

---

## 9. The Magnitude of the Gradient

Beyond direction the gradient also has a size its magnitude computed exactly like the magnitude of any other vector from the Linear Algebra module: the square root of the sum of the squared entries. A large gradient magnitude means the function is changing very steeply at that point a small magnitude means the surface is comparatively flat there.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = x**2 + y**2
grad_at_point = sp.Matrix([sp.diff(f, x), sp.diff(f, y)]).subs({x: 1, y: 2})
magnitude = sp.sqrt(sum(v**2 for v in grad_at_point))
print(magnitude, float(magnitude))   # 2*sqrt(5) 4.47213595499958
```

Regions where the gradient magnitude shrinks toward zero are worth paying close attention to they mark places where the function is nearly flat either near a genuine minimum a maximum or a plateau a distinction sharpened considerably once the Hessian lesson later in this module is reached.

Training code commonly logs the gradient norm as a diagnostic signal and PyTorch users often cap it with torch.nn.utils.clip_grad_norm_ a magnitude that refuses to shrink can indicate the model has not yet settled anywhere near a minimum while a magnitude that explodes to enormous values is a classic symptom of the exploding gradient problem covered elsewhere on this platform.

---

## 10. The Gradient of a Loss Function in Machine Learning

In machine learning the function whose gradient matters most is almost always the loss function measuring how wrong a model currently is viewed as a function of every single one of its parameters at once. The gradient of the loss with respect to all of those parameters is exactly the vector needed to know how to adjust each one.

```python
# A toy loss over two parameters w1 and w2
import sympy as sp
w1, w2 = sp.symbols("w1 w2")
loss = (w1 - 3)**2 + (w2 + 2)**2
grad = sp.Matrix([sp.diff(loss, w1), sp.diff(loss, w2)])
print(grad.T.subs({w1: 0, w2: 0}))   # Matrix([[-6, 4]])
```

Real models replace these two toy parameters with millions or billions of them but the underlying object is exactly the same a single vector one entry per parameter pointing in the direction the loss increases fastest. Every training step nudges every parameter a small amount in the opposite direction of this vector.

---

## 11. Gradient at a Minimum: Why It Is Zero There

At a local minimum of a smooth function there is no direction left that decreases the function any further. If the gradient were not zero there then stepping a tiny amount along the negative gradient would lower the function which contradicts being at a minimum. So the gradient at a local minimum inside the domain is exactly the zero vector.

```python
import sympy as sp
w1, w2 = sp.symbols("w1 w2")
loss = (w1 - 3)**2 + (w2 + 2)**2
grad = sp.Matrix([sp.diff(loss, w1), sp.diff(loss, w2)])
print(grad.T.subs({w1: 3, w2: -2}))   # Matrix([[0, 0]]), exactly at the minimum
```

This is precisely why gradient descent is described as searching for a point where the gradient vanishes a zero gradient is the mathematical signature of having reached a point with no further downhill direction available at least locally.

---

## 12. Common Properties of the Gradient

- The gradient always has exactly as many entries as the function has input variables.
- It points in the direction of steepest ascent and its negative points in the direction of steepest descent.
- It is always perpendicular to the contour line passing through the same point.
- Its magnitude measures how steep the function is at that point larger magnitude meaning a steeper local slope.
- It equals the zero vector exactly at a local minimum a local maximum or a saddle point a distinction the Hessian lesson later in this module resolves.

These properties are worth treating as a checklist any time a gradient computation looks suspicious checking entry count against variable count checking the sign convention for ascent versus descent and checking whether the point in question might simply be a maximum or saddle rather than a minimum before assuming a bug exists in the surrounding code.

---

## 13. A Worked Example

Compute the gradient of f of x and y equals 3x squared minus 2xy plus y squared at the point x equals 1 y equals 1 then state which direction it points and its magnitude.

```python
import sympy as sp
x, y = sp.symbols("x y")
f = 3*x**2 - 2*x*y + y**2
grad = sp.Matrix([sp.diff(f, x), sp.diff(f, y)])
at_point = grad.subs({x: 1, y: 1})
print(at_point.T)                       # Matrix([[4, 0]])
print(sp.sqrt(sum(v**2 for v in at_point)))   # 4
```

| Entry | Expression | Value at (1 1) |
|---|---|---|
| With respect to x | 6x - 2y | 4 |
| With respect to y | -2x + 2y | 0 |

The gradient at (1 1) is the vector (4 0) pointing purely in the positive x direction with a magnitude of exactly 4. That means at this specific point the steepest way uphill is to increase x while leaving y completely alone and stepping any amount in the y direction alone would not increase the function at all in a first-order sense.

---

## 14. Practice

Before checking the answer compute the gradient of g of x and y equals x squared y plus y cubed at the point x equals 2 y equals 1 and state its magnitude.

```python
import sympy as sp
x, y = sp.symbols("x y")
g = x**2 * y + y**3
grad = sp.Matrix([sp.diff(g, x), sp.diff(g, y)])
at_point = grad.subs({x: 2, y: 1})
print(at_point.T, sp.sqrt(sum(v**2 for v in at_point)))
```

> **Answer**
> 
> The partial derivative with respect to x is 2xy that at (2 1) is 4. The partial derivative with respect to y is x squared plus 3y squared that at (2 1) is 4 plus 3 equal to 7. The gradient is (4 7) with a magnitude of the square root of 16 plus 49 the square root of 65 approximately 8.06.

---

### 14.1 A Second Exercise: Finding a Zero Gradient

Using the same function f of x and y equals 3x squared minus 2xy plus y squared from the earlier worked example find the single point where the gradient is exactly the zero vector.

> **Answer**
> 
> Setting both partial derivatives to zero 6x minus 2y equals 0 and negative 2x plus 2y equals 0 the second equation gives y equals x substituting into the first gives 6x minus 2x equals 0 so 4x equals 0 meaning x equals 0 and therefore y equals 0 as well. The gradient vanishes only at the origin the minimum of this particular bowl-shaped function.

---

## 15. Common Mistakes

- Treating the gradient as a single number rather than a vector with one entry per input variable.
- Mixing up the order of entries in the gradient vector that must stay consistent with the ordering of the function's input variables.
- Forgetting the negative sign when looking for the steepest descent direction rather than the steepest ascent direction.
- Assuming a zero gradient always marks a minimum it can also mark a maximum or a saddle point resolved properly in the Hessian lesson later in this module.
- Confusing the gradient's direction with its magnitude they answer two separate questions that way to go and how steep it currently is.

Keeping the geometric picture in mind an arrow on a contour diagram pointing straight uphill perpendicular to the contour line it starts on resolves most of these mistakes far faster than working purely from the symbolic formulas alone.

---

## Key Takeaway

The gradient collects every partial derivative of a multivariable function into a single vector written using the nabla symbol and it points in the exact direction that function increases fastest at a given point with its negative pointing in the direction of fastest decrease. Geometrically it is always perpendicular to the contour line passing through that point and its magnitude measures how steep the surface currently is there.

This single vector is the mathematical seed behind gradient descent from the Optimization module where repeatedly stepping opposite the gradient and recomputing it at every new point is exactly how the parameters of a machine learning model get trained toward lower loss. The next lesson on the Jacobian extends the same idea to functions that output several numbers instead of one.

