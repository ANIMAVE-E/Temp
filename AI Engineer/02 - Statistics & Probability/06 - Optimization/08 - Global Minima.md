# Global Minima

*AI Engineer › Statistics & Probability › Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/global-minima

The global minimum is the single lowest possible value a function can reach anywhere across its entire domain the ultimate target every optimization process is really hoping to find. Whether that target is actually reachable depends entirely on the shape of the function being optimized.

![Overview of the global minimum](../images/global-minima/1785439733787-119845880.png)

*The core ideas this lesson connects together*

---

## 1. What the Global Minimum Is

The global minimum is the point or points where a function reaches its absolute lowest value across its entire domain not just lower than its immediate neighbors the way a local minimum is. Every global minimum is automatically a local minimum too but the reverse is not guaranteed.

```python
import numpy as np

def f(x):
    return x**4 - 4*x**2 + x

xs = np.linspace(-3, 3, 10000)
global_min_x = xs[np.argmin(f(xs))]
print(round(global_min_x, 4), round(f(global_min_x), 4))

# Output:
# -1.4728 -5.4442
```

A fine grid search like this works for one variable on a small range. It is hopeless for a model with millions of weights. Locating the global minimum with certainty is only guaranteed for a narrow class of well behaved functions. For everything else it remains at best a well informed search.

> **A concrete example**
> 
> For a simple bowl shaped function like x squared the global minimum sits at x equals 0 and since there are no other local minima anywhere on the function that single point is both the local and the global minimum simultaneously.

This distinction between local and global becomes especially important to keep straight once a function has more than one dip or valley exactly the non-convex case the rest of this lesson focuses on.

---

## 2. Convex Functions Guarantee It

The convex vs non-convex functions lesson showed that a convex function has no separate valleys. Every local minimum of a convex function is also a global minimum and a strictly convex function has at most one minimum point. So gradient descent on a smooth convex function with a suitable learning rate is guaranteed to approach the global minimum value as long as one exists.

This guarantee is precisely why convex optimization is such a well studied heavily relied upon area of applied mathematics whenever a problem can be framed as convex the hardest part of optimization is already solved.

Many classical machine learning models including plain linear regression and logistic regression are specifically formulated with convex loss functions precisely to take advantage of this guarantee.

---

## 3. Non-Convex Functions Offer No Guarantee

On a non-convex function gradient descent can only be guaranteed to reach some local minimum possibly the global one possibly not. Neural network loss surfaces are famously non-convex meaning there is no mathematical guarantee that training ever reaches the absolute best possible set of weights.

This lack of guarantee is not a flaw in gradient descent itself it is an unavoidable mathematical consequence of the surface having more than one local minimum to potentially get stuck in.

Despite this lack of guarantee gradient based training still works remarkably well in practice on non-convex neural network loss surfaces a fact that is better explained empirically than by clean mathematical theory alone.

---

## 4. Random Restarts

Running the same optimization procedure multiple times from different random starting points then keeping whichever run reached the lowest final value is a simple brute-force way to improve the odds of finding a better minimum on a non-convex surface.

```python
import numpy as np

def f(x):
    return x**4 - 4*x**2 + x

def grad(x):
    return 4*x**3 - 8*x + 1

def gradient_descent_1d(start, learning_rate, steps, grad_fn):
    x = start
    for _ in range(steps):
        x = x - learning_rate * grad_fn(x)
    return x

rng = np.random.default_rng(42)
best_result = None
for _ in range(10):
    start = rng.uniform(-3, 3)
    result = gradient_descent_1d(start, 0.01, 500, grad)
    if best_result is None or f(result) < f(best_result):
        best_result = result
print(round(best_result, 4), round(f(best_result), 4))

# Output:
# -1.473 -5.4442
```

The number of restarts needed to reasonably cover a search space grows quickly as the number of dimensions increases making pure random restarts impractical for the enormous parameter spaces modern neural networks have.

For a small number of parameters however random restarts remain a cheap effective and commonly used technique especially for classical optimization problems outside of deep learning.

Combining random restarts with a slightly different learning rate on each attempt can further diversify the search sometimes surfacing a better minimum than varying the starting point alone would.

---

## 5. Momentum as a Practical Aid

Momentum keeps a running average of past gradients and keeps moving in that direction like a ball rolling downhill. It can carry an optimizer through a shallow dip and improve the odds of reaching a deeper minimum. It never guarantees the global one. Momentum gets its own lesson in the Deep Learning Fundamentals course.

This is one of several reasons momentum has become close to a default setting in most modern training configurations rather than an optional extra.

The ball rolling downhill picture explains the idea. Extra accumulated speed helps push through shallow dips that would trap a slower search. But if the dip is deep enough the ball still settles there as the code in the next section shows.

Momentum is essentially free to add computationally tracking one extra running average per parameter making it a low-risk high-reward addition to almost any gradient based training setup.

---

## 6. Adaptive Optimizers

Optimizers like Adam combine momentum with per-parameter adaptive learning rates giving a more robust search across complex non-convex loss surfaces than plain gradient descent though still without any formal guarantee of reaching the true global minimum.

```python
import torch

def f(x):
    return x**4 - 4*x**2 + x

for name in ["SGD", "SGD with momentum", "Adam"]:
    x = torch.tensor(2.0, requires_grad=True)
    if name == "SGD":
        optimizer = torch.optim.SGD([x], lr=0.01)
    elif name == "SGD with momentum":
        optimizer = torch.optim.SGD([x], lr=0.01, momentum=0.9)
    else:
        optimizer = torch.optim.Adam([x], lr=0.1)
    for _ in range(500):
        optimizer.zero_grad()
        loss = f(x)
        loss.backward()
        optimizer.step()
    print(f"{name:<18} x = {x.item():.4f}  f(x) = {f(x).item():.4f}")

# Output:
# SGD                x = 1.3470  f(x) = -2.6186
# SGD with momentum  x = 1.3470  f(x) = -2.6186
# Adam               x = 1.3470  f(x) = -2.6186
```

All three optimizers start at x = 2.0 and all three end in the shallower valley at x = 1.347. None of them finds the global minimum at x = −1.473. This is the missing guarantee made visible. A smarter optimizer improves the odds on many real problems but it does not change the shape of the surface.

Choosing among Adam RMSprop and plain momentum-based SGD is often decided empirically for a specific model and dataset rather than derived from theory about which one is universally best.

None of these adaptive methods change the fundamental lack of a global minimum guarantee on non-convex problems they only improve the practical odds of finding a good result in a reasonable amount of time.

Choosing Adam as a safe broadly reliable default and only switching to a more specialized optimizer after establishing a working baseline is a common pragmatic strategy in real projects.

---

## 7. Why the Global Minimum May Not Even Be the Goal

In deep learning specifically reaching the exact global minimum of the training loss is not always desirable since a model that fits the training data perfectly can overfit and generalize poorly. A good reasonably low local minimum that also generalizes well is often preferred in practice over an extreme narrow global minimum that memorizes training data too closely.

This is a genuinely important somewhat counterintuitive point worth internalizing the practical goal of training is rarely the literal lowest possible training loss it is the best performance on new unseen data.

A model that reaches a slightly higher training loss but a meaningfully better validation loss is in every practical sense the better model regardless of which one is closer to the true global training minimum.

---

## 8. Simulated Annealing: Another Search Strategy

Simulated annealing occasionally accepts a worse move during the search with a probability that shrinks over time allowing the search to escape a local minimum early on while still settling down and converging normally later an alternative strategy to gradient based methods for searching for a global minimum.

```python
import math
import random

def f(x):
    return x**4 - 4*x**2 + x

random.seed(1)
x = 2.0
temperature = 2.0
for step in range(2000):
    candidate = x + random.uniform(-0.5, 0.5)
    change = f(candidate) - f(x)
    if change < 0 or random.random() < math.exp(-change / temperature):
        x = candidate
    temperature *= 0.997
print(round(x, 3), round(f(x), 4))

# Output:
# -1.491 -5.4411
```

The search starts in the shallow valley at x = 2.0 just like the optimizers above. Early on the temperature is high so it often accepts uphill moves and wanders over the hump. As the temperature cools it stops accepting bad moves and settles near the global minimum at about x = −1.49. Running it longer with a slower cooling schedule would get closer still.

The word annealing borrows its name directly from metallurgy where a metal is heated and then slowly cooled to help its internal structure settle into a more stable lower energy configuration exactly the pattern this algorithm mimics mathematically.

This willingness to occasionally accept a worse move is exactly the mechanism that lets simulated annealing escape a local minimum a purely greedy always-improve method like plain gradient descent could never climb out of.

---

## 9. Genetic Algorithms and Evolutionary Search

Genetic algorithms search for a global minimum by maintaining a whole population of candidate solutions combining and mutating the best performing ones across generations rather than following a single gradient based path. This approach can explore very different disconnected regions of a search space simultaneously at the cost of typically needing many more total evaluations than gradient based methods.

Evolutionary methods have been used successfully in neural architecture search. Google's AmoebaNet (Real and others 2019) found image classification architectures by evolving a population of network designs. There the objective is training and evaluating a whole network so no gradient with respect to the design exists.

Genetic algorithms trade the precision and speed of gradient based search for a broader more exploratory search across many candidate solutions at once a reasonable exchange when the objective landscape is poorly understood or gradient information does not exist.

---

## 10. Bayesian Optimization for Expensive Objectives

When evaluating the objective function itself is very expensive such as training an entire neural network just to check one hyperparameter setting Bayesian optimization builds a probabilistic model of the objective and uses it to intelligently choose which point to try next searching for a good minimum in far fewer total evaluations than a plain grid or random search would need.

This approach is widely used for tuning hyperparameters like learning rate and batch size exactly the kind of setting where each single evaluation is costly and gradient information is unavailable.

Popular tuning libraries build this in. Optuna's default TPE sampler is a Bayesian style method and KerasTuner offers a BayesianOptimization tuner. You only declare the search range for settings like learning rate and batch size.

---

## 11. A Worked Example

Use random restarts to search for the global minimum of f(x) = x to the 4th power minus 4x squared plus x comparing the results across several different starting points.

```python
def f(x):
    return x**4 - 4*x**2 + x

def gradient_descent_1d(start, learning_rate, steps, grad_fn):
    x = start
    for _ in range(steps):
        x = x - learning_rate * grad_fn(x)
    return x

results = []
for start in [-3, -1, 0, 1, 3]:
    r = gradient_descent_1d(start, 0.01, 1000, lambda x: 4*x**3 - 8*x + 1)
    results.append((start, round(r, 4), round(f(r), 4)))
    print(results[-1])
print("best:", min(results, key=lambda t: t[2]))

# Output:
# (-3, -1.473, -5.4442)
# (-1, -1.473, -5.4442)
# (0, -1.473, -5.4442)
# (1, 1.347, -2.6186)
# (3, 1.347, -2.6186)
# best: (-3, -1.473, -5.4442)
```

Three starting points reach x = −1.473 with f = −5.4442 and two reach x = 1.347 with f = −2.6186. Keeping the best gives the global minimum. A wider spread of starting points gives more confidence but never an absolute guarantee on a non-convex function.

Notice the split. Starts at 1 and 3 sit on the right side of the hump near x = 0.126 so they roll into the right valley. This is the starting point sensitivity from the local minima lesson.

---

## 12. Common Mistakes

- Assuming any optimizer no matter how sophisticated guarantees finding the global minimum on a non-convex problem only convex problems offer that guarantee.
- Chasing the absolute lowest possible training loss without checking validation performance risking overfitting rather than a genuinely better model.
- Running only a single training attempt on a difficult non-convex problem when random restarts or ensembling multiple runs often meaningfully improves results.
- Confusing a good local minimum with the global minimum simply because training loss looks low without verifying against the theoretical or empirically best achievable value.

A related trap worth naming directly: treating a lower training loss achieved through a longer or more exhaustive search as automatically a better model without checking that it still generalizes well to new data.

It is also easy to over-invest computational effort chasing a marginally lower training loss on a non-convex problem when that same effort might be better spent on more data better features or a different model architecture entirely.

---

## 13. Practice: Search for a Global Minimum

Use random restarts on the function f(x) = sin(x) plus 0.1 times x squared to search for its global minimum across a wide range of starting points.

```python
import math
import numpy as np

def g(x):
    return math.sin(x) + 0.1*x**2

def gradient_descent_1d(start, learning_rate, steps, grad_fn):
    x = start
    for _ in range(steps):
        x = x - learning_rate * grad_fn(x)
    return x

grad2 = lambda x: math.cos(x) + 0.2*x
results = [gradient_descent_1d(start, 0.05, 500, grad2) for start in np.linspace(-10, 10, 15)]
best = min(results, key=g)
print("random restarts:", round(best, 4), round(g(best), 4))

xs = np.linspace(-10, 10, 200001)
grid_best = xs[np.argmin(np.sin(xs) + 0.1*xs**2)]
print("grid search:    ", round(grid_best, 4), round(g(grid_best), 4))

# Output:
# random restarts: -1.3064 -0.7946
# grid search:     -1.3064 -0.7946
```

The random restart result matches a very fine grid search over the same range. On this function 15 restarts were enough to find the global minimum near x = −1.3064.

This same random-restart pattern scales directly to much harder higher dimensional problems only the number of restarts needed to gain confidence typically grows substantially as dimensionality increases.

---

## 14. Key Takeaway

The global minimum is the single best possible value a function can reach guaranteed to be found by gradient descent on convex functions but never guaranteed on non-convex ones exactly the surfaces neural network training operates on. Random restarts momentum and adaptive optimizers all improve the practical odds of finding a good minimum without offering a formal guarantee.

This lesson closes the Optimization module by tying together every earlier idea. The objective and loss functions define what to minimise. Convexity decides whether a guarantee exists. Gradient descent and its stochastic variant controlled by a learning rate are the practical tools used to search. The next module Calculus (Basic) starts with limits and builds up the derivatives and gradients that all of these methods rely on.

Genetic algorithms simulated annealing and Bayesian optimization all offer alternative search strategies for problems where gradient information is unavailable or unreliable complementing rather than replacing the gradient based methods covered throughout the rest of this module.

Whichever strategy is used gradient descent variants random restarts or population and probability based searches the underlying goal remains identical across all of them get as close as practically possible to the best value a function can achieve.

