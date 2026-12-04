# Derivatives

*AI Engineer › Statistics & Probability › Calculus (Basic)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/derivatives

The derivative measures the instantaneous rate of change of a function how fast its output is changing at a single exact input value rather than over some wider interval. It is built directly on the limits lesson just before this one and it is arguably the single most important idea for anything gradient based anywhere on this platform.

![A tangent line touching a curve at one point its slope equal to the derivative there](../images/derivatives/1785439731266-257877957.png)

*The derivative at a point is the slope of the straight line that just touches the curve at that exact point.*

Everything from gradient descent to backpropagation to the entire training loop of a neural network ultimately reduces to computing derivatives so the goal of this lesson is to build a solid reusable intuition rather than to memorize a long list of rules.

---

## 1. The Instantaneous Rate of Change

An average rate of change over an interval is easy take the change in output and divide by the change in input exactly the slope between two points on a graph. The derivative asks a harder question what is that rate of change at one single instant with no interval width left at all.

This is exactly why limits covered in the previous lesson are unavoidable here. Shrinking the width of an interval down toward zero while still dividing by that shrinking width is precisely a limit and it produces a single well defined number describing the instantaneous rate of change right at that point.

---

### 1.1 A Physical Intuition: Speed

If a function describes position over time its average rate of change over an interval is average speed. Its derivative at a single instant is exactly what a speedometer reads at that instant the instantaneous speed not averaged over any stretch of time at all.

---

## 2. The Formal Limit-Based Definition

The derivative of a function f at a point x is defined as the limit as a small step size h shrinks toward zero of the difference quotient introduced at the end of the limits lesson f of x plus h minus f of x all divided by h.

```python
# Formal definition:
#   f'(x) = lim_{h -> 0} [ f(x + h) - f(x) ] / h

import sympy as sp
x, h = sp.symbols("x h")
f = x**2
quotient = (f.subs(x, x + h) - f) / h
derivative = sp.limit(quotient, h, 0)
print(derivative)   # 2*x
```

This is exactly why the previous lesson spent so much time on limits that involve a zero over zero form plugging h equals 0 directly into the difference quotient always produces zero divided by zero since f of x plus 0 minus f of x is always zero. The limit is doing genuine necessary work here not just formal decoration.

> **The step size h not the point x is what shrinks**
> 
> It is easy to mix up which quantity is heading to zero. The point x itself stays fixed it is the step size h the tiny nudge away from x that shrinks toward zero tracing out smaller and smaller intervals until only the instantaneous rate of change remains.

---

## 3. Notation for Derivatives

A few interchangeable notations are used across textbooks papers and code for the derivative of f. Lagrange notation writes it as f prime of x. Leibniz notation writes it as d f over d x emphasizing it as a ratio of two tiny changes. Both describe exactly the same single number computed by the limit definition above.

| Notation | Read as | Common context |
|---|---|---|
| f prime of x | f prime of x | general purpose single-variable functions |
| d f over d x | d f d x | physics and whenever the ratio-of-changes picture is emphasized |
| d over d x of f of x | d d x of f of x | operator form useful when differentiating a whole expression at once |

Later lessons in this module introduce partial derivative notation a small variation on this same symbol set so it is worth being comfortable with all three of these forms before moving on.

---

## 4. The Slope-of-the-Tangent-Line Picture

Geometrically the derivative at a point is the slope of the tangent line. That is the straight line that touches the curve at that one point and runs in exactly the same direction as the curve there. A steep tangent line means a large derivative and a flat tangent line means a derivative of zero. A tangent line sloping downward means a negative derivative.

This picture is the geometric twin of the difference quotient. As the step size h shrinks toward zero in the formal definition the straight line connecting two nearby points on the curve rotates and settles exactly onto the tangent line at the target point.

---

### 4.1 Reading a Graph by Its Slope

A genuinely useful skill is being able to glance at a curve and estimate the sign and rough size of its derivative at a point purely from the steepness and direction of the tangent line there well before computing anything symbolically. This same skill transfers directly to reading loss curves during model training.

---

## 5. The Power Rule

The power rule is the single most used differentiation rule in this entire lesson. For any function of the form x raised to the power n the derivative is n times x raised to the power n minus 1 bring the exponent down as a multiplying factor then reduce the exponent itself by one.

```python
import sympy as sp
x = sp.symbols("x")
for n in [1, 2, 3, 4]:
    f = x**n
    print(f, "->", sp.diff(f, x))
# x -> 1
# x**2 -> 2*x
# x**3 -> 3*x**2
# x**4 -> 4*x**3
```

It is worth verifying the n equals 2 case against the formal limit definition from earlier in this lesson both routes land on exactly 2 times x confirming the power rule is not a separate fact it is a shortcut derived directly from the same limit definition just precomputed once for this common pattern so it never needs to be rederived from scratch.

---

## 6. The Sum Rule

The sum rule says the derivative of a sum of two functions is simply the sum of their individual derivatives differentiate each piece separately then add the results back together. Addition and differentiation do not interfere with each other at all.

```python
import sympy as sp
x = sp.symbols("x")
f = x**3 + x**2
print(sp.diff(f, x))   # 3*x**2 + 2*x, exactly the sum of the two individual derivatives
```

---

### 6.1 A Constant Term Always Differentiates to Zero

A plain constant added to a function one that never changes as x changes always has a derivative of exactly zero since its rate of change is by definition nothing at all. This shows up constantly once bias terms enter neural network layers later on this platform.

```python
import sympy as sp
x = sp.symbols("x")
f = x**2 + 7
print(sp.diff(f, x))   # 2*x, the constant 7 contributes nothing
```

---

## 7. Combining the Power Rule and Sum Rule

Most everyday polynomial functions are differentiated by applying the power rule to every term separately then combining the results with the sum rule. This two-step combination handles the overwhelming majority of derivative computations that show up in introductory machine learning derivations.

```python
import sympy as sp
x = sp.symbols("x")
f = 3*x**4 - 5*x**2 + 2*x - 9
print(sp.diff(f, x))   # 12*x**3 - 10*x + 2
```

Notice the constant term negative 9 contributes nothing exactly as covered above and every remaining term is handled completely independently of the others term by term with no interaction between them at all.

---

## 8. What the Sign of the Derivative Means

A positive derivative at a point means the function is increasing there a small step to the right produces a larger output. A negative derivative means the function is decreasing and a derivative of exactly zero means the function is momentarily flat neither rising nor falling at that instant.

- Positive derivative: the function is increasing at that point.
- Negative derivative: the function is decreasing at that point.
- Zero derivative: the function is momentarily flat a candidate for a peak a valley or a plateau.

This sign reading is exactly what makes the derivative so useful for optimization. A zero derivative flags a point worth investigating further and the sign on either side of it tells you whether it is a peak a valley or neither a theme developed much further once the gradient and Hessian lessons are reached later in this module.

---

## 9. Why the Derivative Tells You Which Direction to Adjust a Parameter

Picture a loss function that measures how wrong a model currently is plotted against a single adjustable parameter. The derivative of that loss with respect to the parameter tells you at the current parameter value whether increasing the parameter would make the loss go up or down.

If the derivative is positive the loss increases as the parameter increases so nudging the parameter downward reduces the loss. If the derivative is negative the opposite holds nudging the parameter upward reduces the loss. Either way the derivative is directly handing you the direction to move in.

```python
# A tiny illustrative example: loss = (w - 3)**2, minimized at w = 3
import sympy as sp
w = sp.symbols("w")
loss = (w - 3)**2
slope = sp.diff(loss, w)
print(slope)                 # 2*w - 6
print(slope.subs(w, 1))      # -4, negative -> increasing w reduces the loss
print(slope.subs(w, 5))      # 4,  positive -> decreasing w reduces the loss
```

> **This is the entire idea behind gradient descent**
> 
> Repeatedly nudging a parameter a small step in the direction opposite its derivative is precisely gradient descent. You already used it in the Optimization module earlier in this course. This lesson shows where the numbers it relies on come from.

---

## 10. AI Relevance: The Foundation of Gradient-Based Learning

If a single idea in this entire calculus module deserves to be called the most foundational one for modern AI it is the derivative. Every weight inside every neural network layer gets updated using a derivative of the loss with respect to that specific weight computed automatically millions of times throughout training.

Frameworks like PyTorch and TensorFlow are underneath their friendly interfaces enormous machines for computing exactly this kind of derivative automatically and efficiently using a technique built on the chain rule covered later in this module applied layer by layer through an entire network.

### 10.1 Three Ways to Get the Same Derivative

In practice there are three ways to compute a derivative. A numerical estimate plugs a small h into the difference quotient. A symbolic tool like SymPy applies the rules exactly. Automatic differentiation in PyTorch records the operations and applies the chain rule for you. For f(x) = x³ at x = 2 the power rule gives 3 × 2² = 12 and all three methods agree.

```python
import sympy as sp
import torch

def f(x):
    return x ** 3

h = 1e-5
numeric = (f(2 + h) - f(2 - h)) / (2 * h)

x_sym = sp.symbols("x")
symbolic = sp.diff(x_sym ** 3, x_sym).subs(x_sym, 2)

x_t = torch.tensor(2.0, requires_grad=True)
f(x_t).backward()

print(f"numerical estimate: {numeric:.6f}")
print(f"sympy exact:        {symbolic}")
print(f"torch autograd:     {x_t.grad.item()}")

# Output:
# numerical estimate: 12.000000
# sympy exact:        12
# torch autograd:     12.0
```

The numerical version uses the central difference (f(x + h) − f(x − h)) / 2h which is more accurate than the one-sided quotient. Engineers use it as a gradient check to test that a hand written backward pass is correct. Training itself always uses autograd because it is exact and much faster.

---

### 10.2 One Parameter Today Millions Tomorrow

This lesson deliberately works with a single adjustable parameter at a time to keep the arithmetic simple but real models have millions or billions of parameters each needing its own derivative of the loss with respect to it. The partial derivatives lesson right after this one extends exactly this idea to functions of many variables at once.

---

## 11. Derivatives of a Few Other Common Functions

Beyond plain powers of x a handful of other derivative facts show up constantly across machine learning derivations and are worth having on hand even without deriving each one from the limit definition by hand every time.

| Function | Derivative | Where it shows up |
|---|---|---|
| e raised to the x | e raised to the x unchanged | exponential growth softmax and many activation functions |
| natural log of x | 1 over x | cross entropy loss and log likelihood expressions |
| a constant times f of x | that same constant times the derivative of f | scaling a loss term learning rate style constants |
| sigmoid σ(x) = 1 / (1 + e⁻ˣ) | σ(x) times (1 − σ(x)) | logistic regression and gates in LSTMs |

```python
import sympy as sp
x = sp.symbols("x")
print(sp.diff(sp.exp(x), x))   # exp(x)
print(sp.diff(sp.log(x), x))  # 1/x
```

---

## 12. Higher-Order Derivatives Briefly

Differentiating a function once gives its rate of change. Differentiating that result again gives the rate of change of the rate of change itself often called the second derivative and it captures whether the original function is curving upward or downward a concept developed fully in the Hessian lesson later in this module for functions of many variables.

```python
import sympy as sp
x = sp.symbols("x")
f = x**3
first = sp.diff(f, x)
second = sp.diff(first, x)
print(first, second)   # 3*x**2, 6*x
```

This lesson will not dwell on second derivatives they are covered properly in a multivariable setting once the Hessian lesson is reached. It is enough for now to know that differentiating twice is simply differentiating once then differentiating the result again.

---

## 13. A Worked Example

Find the derivative of f of x equals 2 x cubed minus 4 x squared plus 5 x minus 1 then evaluate it at x equals 2.

```python
import sympy as sp
x = sp.symbols("x")
f = 2*x**3 - 4*x**2 + 5*x - 1
fprime = sp.diff(f, x)
print(fprime)                # 6*x**2 - 8*x + 5
print(fprime.subs(x, 2))     # 6*4 - 8*2 + 5 = 24 - 16 + 5 = 13
```

| Term | Power rule applied | Result |
|---|---|---|
| 2 x cubed | 2 times 3 times x squared | 6 x squared |
| negative 4 x squared | negative 4 times 2 times x | negative 8 x |
| 5 x | 5 times 1 | 5 |
| negative 1 | a constant | 0 |

Adding the pieces gives 6 x squared minus 8 x plus 5 and substituting x equals 2 gives 24 minus 16 plus 5 that is 13. A positive result confirms the function is increasing at x equals 2 consistent with the sign reading covered earlier in this lesson.

---

## 14. Practice

Before checking the answer differentiate g of x equals x squared minus 6 x plus 9 by hand using the power rule and sum rule then determine the sign of the derivative at x equals 1 and at x equals 4.

```python
import sympy as sp
x = sp.symbols("x")
g = x**2 - 6*x + 9
gprime = sp.diff(g, x)
print(gprime, gprime.subs(x, 1), gprime.subs(x, 4))
```

> **Answer**
> 
> The derivative is 2 x minus 6. At x equals 1 this is 2 minus 6 that is negative 4 so the function is decreasing there. At x equals 4 this is 8 minus 6 that is 2 so the function is increasing there. Somewhere between 1 and 4 the derivative crosses zero exactly at x equals 3 marking the bottom of this parabola.

---

### 14.1 A Second Exercise: Connecting to a Loss Function

Treat the same function from the previous exercise as a toy loss loss of w equals w squared minus 6 w plus 9 and use the sign of its derivative at w equals 1 to decide whether increasing or decreasing w reduces the loss.

> **Answer**
> 
> The derivative at w equals 1 is negative 4 negative meaning the loss is decreasing as w increases at that point. So increasing w moves toward lower loss exactly the reasoning covered earlier in this lesson connecting derivative sign to parameter updates.

---

## 15. Common Mistakes

- Forgetting to reduce the exponent by one when applying the power rule only bringing the exponent down and stopping there.
- Writing the derivative of a constant term as the constant itself instead of 0.
- Confusing the derivative a rate of change with the function value itself. They answer completely different questions.
- Assuming a zero derivative always means a minimum. It can just as easily mark a maximum or a flat plateau a distinction covered properly once second derivatives return in the Hessian lesson.
- Forgetting the sign convention connecting derivative sign to parameter updates. Moving opposite the derivative reduces a loss.

Nearly every one of these mistakes disappears with practice reading the sign and size of a derivative directly off a graph rather than treating differentiation as a purely symbolic mechanical exercise disconnected from what the number actually means.

---

## 16. Key Takeaway

The derivative measures the instantaneous rate of change of a function at a single point defined formally as the limit of the difference quotient as the step size shrinks toward zero and pictured geometrically as the slope of the tangent line touching the curve at that point. The power rule and sum rule together handle the overwhelming majority of everyday differentiation needed in this module.

Its single most important use in AI is telling you through its sign which direction to nudge a parameter to reduce a loss function. That is the exact mechanism underneath gradient descent and the whole training process for neural networks. The next lesson Partial Derivatives extends this same idea to functions of many variables at once exactly what real models with many parameters require.

