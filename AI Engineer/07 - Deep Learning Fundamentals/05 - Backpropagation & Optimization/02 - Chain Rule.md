# Chain Rule

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/chain-rule

The previous lesson covered partial derivatives which measure how a function changes with one input at a time. This lesson covers the Chain Rule. It is the rule for differentiating a function that is built from other functions and it is the mathematical engine behind how every neural network learns.

![The derivative of an outer function and the derivative of an inner function multiplied together](../images/chain-rule/1785843026243-619424456.png)

*This is exactly what the chain rule does: it lets you compute the derivative of a composed function by multiplying simpler derivatives together.*

---

## 1. Introduction

### 1.1 What is it?

The Chain Rule tells you how to differentiate a composite function which is a function inside another function. If y = f(u) and u = g(x) then y = f(g(x)) and the chain rule says dy/dx = dy/du × du/dx. In Lagrange notation that is f′(g(x)) × g′(x). In words you take the derivative of the outer function evaluated at the inner function and multiply it by the derivative of the inner function.

### 1.2 Why does it exist?

The power rule and the sum rule from the derivatives lesson cannot handle something like (3x + 1)⁵ or sin(x²) without expanding everything first. A neural network is exactly this kind of function. The input goes through layer 1 and then layer 2 and so on until it reaches the loss. The Chain Rule lets us find how an early weight affects that final loss by combining simple derivatives one layer at a time.

### 1.3 Why should you learn it?

The Chain Rule is the single mathematical principle underlying backpropagation making it essential to understanding how any neural network actually learns.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Say each extra minute you sleep past your alarm makes you leave home 1 minute later. In Bengaluru morning traffic each minute of late departure makes you reach office 1.5 minutes later. So each extra minute of sleep costs 1 × 1.5 = 1.5 minutes at the office. The rates along the chain multiply. That is exactly what the Chain Rule calculates.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A training algorithm needs to know exactly how a weight in an early layer affects the final loss several layers away. The Chain Rule provides the precise mathematical method for calculating this distant effect.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the Chain Rule there would be no systematic mathematical way to calculate how early layers in a deep network affect the final output several steps away.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Composite function | A function built by feeding the output of one function into another such as f(g(x)) |
| Inner function | The function applied first such as g(x) = 3x + 1 inside (3x + 1)⁵ |
| Outer function | The function applied last such as u⁵ applied to u = 3x + 1 |
| Local derivative | The derivative of one single step with respect to its own direct input |
| Intermediate variable | A value that sits between an input and the final output in a chain of calculations |

### 3.2 Fundamental principles

The derivative of a chained calculation along one path equals the product of the local derivatives of each step along that path. Take y = (3x + 1)⁵. The inner function is u = 3x + 1 with du/dx = 3. The outer function is y = u⁵ with dy/du = 5u⁴. Multiplying gives dy/dx = 5(3x + 1)⁴ × 3 = 15(3x + 1)⁴.

```python
import sympy as sp

x = sp.symbols("x")
f = (3*x + 1)**5
derivative = sp.diff(f, x)
print(derivative)
print(derivative.subs(x, 1))

# Output:
# 15*(3*x + 1)**4
# 3840
```

At x = 1 the inner value is 4 so the derivative is 15 × 4⁴ = 15 × 256 = 3840. Note that the outer derivative 5u⁴ is evaluated at the inner value u = 4 and not at x = 1. Forgetting this is the most common chain rule mistake.

![How much layer 2 affects the final output multiplied by how much layer 1 affects layer 2 giving how much layer 1 affects the final output](../images/chain-rule/1785759298474-12194156.png)

*This multiplication along the chain is the entire mathematical essence of the Chain Rule.*

### 3.3 Important components

- Each individual step's local derivative describing its own small local effect.
- The chain of intermediate variables connecting an early input to the final output.
- The multiplied product combining every local effect into the total distant effect.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the chain of calculations connecting an early variable to the final output.
> - Calculate the local derivative for each individual step in that chain.
> - Multiply all these local derivatives together.
> - The resulting product gives the total effect of the early variable on the final output.

### 4.2 Internal processing

Deep learning frameworks record every operation of the forward pass in a structure called a computational graph. Each node knows its own local derivative. During the backward pass the framework walks this graph from the loss back to every weight and multiplies local derivatives along the way. That backward walk is backpropagation which gets its own lessons in the Deep Learning Fundamentals course.

### 4.3 Data flow

Local derivative values flow backward through the computational graph being multiplied together at each step according to the Chain Rule to produce the total gradient.

### 4.4 Many paths: add them up

Sometimes one variable reaches the output through more than one path. Take z = u × v where u = x² and v = sin(x). The input x affects z through u and through v. The multivariable chain rule says you multiply along each path and then add the paths together. So dz/dx = ∂z/∂u × du/dx + ∂z/∂v × dv/dx = v × 2x + u × cos(x). The partial derivatives from the previous lesson are what you use for each path.

```python
import math
import torch

x = torch.tensor(1.0, requires_grad=True)
u = x ** 2
v = torch.sin(x)
z = u * v
z.backward()

x_val = 1.0
path_through_u = math.sin(x_val) * (2 * x_val)
path_through_v = (x_val ** 2) * math.cos(x_val)
print(f"path through u: {path_through_u:.6f}")
print(f"path through v: {path_through_v:.6f}")
print(f"sum of paths:   {path_through_u + path_through_v:.6f}")
print(f"autograd:       {x.grad.item():.6f}")

# Output:
# path through u: 1.682942
# path through v: 0.540302
# sum of paths:   2.223244
# autograd:       2.223244
```

This is why a weight that feeds many neurons gets one gradient that sums the contributions from every neuron it touches.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a deep network the effect passes through every layer with each layer multiplying in its own local effect. The full chain of multiplications reaches all the way back to the very first layer.

![The effect passing through every layer each layer multiplying in its own local effect and the full chain reaching all the way back to the first layer](../images/chain-rule/1785759300105-921355842.png)

*This extended chain of multiplications is exactly how the Chain Rule scales to networks with many many layers.*

### 5.2 Component interaction

- The Chain Rule builds on partial derivatives from the previous lesson. With many variables each step of the chain uses a partial derivative.
- The next lesson on the gradient collects the partial derivatives of a loss with respect to every weight into one vector and the chain rule is how each entry of that vector is found in a network.
- Backpropagation in the Deep Learning Fundamentals course is the chain rule applied systematically through every layer of a network.

### 5.3 Scalability considerations

The Chain Rule scales to networks of any depth but long chains of multiplication can cause numerical trouble. The largest slope of the sigmoid function is 0.25. Multiplying 0.25 by itself across many layers shrinks the result very fast.

```python
local_derivative = 0.25
for layers in [1, 5, 10, 20]:
    print(layers, local_derivative ** layers)

# Output:
# 1 0.25
# 5 0.0009765625
# 10 9.5367431640625e-07
# 20 9.094947017729282e-13
```

After 10 sigmoid layers the signal reaching the first layer is under one millionth of its original size. This is the vanishing gradient problem. When local derivatives are larger than 1 the product grows instead which is the exploding gradient problem. Both are covered in detail in the Deep Learning Fundamentals course.

### 5.4 Where it fits in production

The Chain Rule is applied automatically behind the scenes every single time a production deep learning model is trained.

---

## 6. Examples

### 6.1 Beginner example

Differentiate y = (3x + 1)⁵ at x = 1 by hand and check it with PyTorch.

```python
import torch

x = torch.tensor(1.0, requires_grad=True)
y = (3 * x + 1) ** 5
y.backward()

inner = 3 * 1.0 + 1
manual = 5 * inner ** 4 * 3
print("autograd:", x.grad.item())
print("by hand: ", manual)

# Output:
# autograd: 3840.0
# by hand:  3840.0
```

### 6.2 Intermediate example

Tracing the Chain Rule through a three-step calculation that looks like a tiny neural network. The input x is scaled with a = 2x and then squashed with b = sigmoid(a). The loss is L = (b − 1)².

```python
import math
import torch

x = torch.tensor(0.5, requires_grad=True)
a = 2 * x
b = torch.sigmoid(a)
loss = (b - 1) ** 2
loss.backward()

a_val = 2 * 0.5
b_val = 1 / (1 + math.exp(-a_val))
dloss_db = 2 * (b_val - 1)
db_da = b_val * (1 - b_val)
da_dx = 2
manual = dloss_db * db_da * da_dx

print(f"local derivatives: {dloss_db:.4f} x {db_da:.4f} x {da_dx}")
print(f"by hand:  {manual:.6f}")
print(f"autograd: {x.grad.item():.6f}")

# Output:
# local derivatives: -0.5379 x 0.1966 x 2
# by hand:  -0.211508
# autograd: -0.211508
```

The three local derivatives are dL/db = 2(b − 1) and db/da = b(1 − b) and da/dx = 2. Their product matches autograd exactly. A real network does the same thing with matrices of weights instead of single numbers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every single gradient calculated during the training of any modern deep learning model no matter how many layers relies fundamentally on repeated application of the Chain Rule.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example demonstrating the Chain Rule using PyTorch's automatic differentiation.

```python
import torch

x = torch.tensor(2.0, requires_grad=True)
y = x ** 2       # step 1
z = torch.sin(y)  # step 2

z.backward()

print("dz/dx via chain rule:", x.grad.item())

# Manual verification: dz/dy * dy/dx
dz_dy = torch.cos(y).item()
dy_dx = 2 * x.item()
print("Manual chain rule result:", dz_dy * dy_dx)

# Output:
# dz/dx via chain rule: -2.614574432373047
# Manual chain rule result: -2.614574432373047
```

### 7.2 Code explanation

- y = x ** 2 is the inner step and z = torch.sin(y) is the outer step.
- z.backward() applies the Chain Rule through both steps and stores dz/dx in x.grad.
- The manual line computes cos(y) × 2x which is the outer derivative evaluated at the inner value times the inner derivative. At x = 2 that is cos(4) × 4 ≈ −2.6146 and it matches autograd exactly.

### 7.3 Best coding practices

- Trust the framework's automatic Chain Rule application rather than calculating gradients by hand in real projects.
- Use small manual verification examples like this one to build genuine intuition for how the Chain Rule works.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow both applying the Chain Rule automatically through their autograd systems.
- SymPy useful for symbolically verifying Chain Rule calculations by hand.

### 8.2 Frameworks

Every modern deep learning framework's automatic differentiation system is fundamentally an automated repeated application of the Chain Rule.

### 8.3 Tools

Graphing tools such as Desmos or GeoGebra let you plot an inner function and the composite side by side and watch how their slopes combine.

### 8.4 When to use each

You never manually apply the Chain Rule in practice but understanding it deeply is essential to understanding how backpropagation actually works.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides an exact systematic way to calculate gradients through any chain of calculations.
- Scales naturally to networks of any depth.

### 9.2 Drawbacks

- Very long chains of multiplication can lead to vanishing or exploding gradients in deep networks.
- Every operation needs a derivative. Functions like ReLU have a corner at 0 where no derivative exists so frameworks simply pick a value there (PyTorch uses 0) and training works fine in practice.

### 9.3 Trade-offs

The Chain Rule provides an exact universal method for gradient calculation. But it trades away numerical robustness in very long chains a challenge addressed by later topics in this course.

### 9.4 Common mistakes

- Evaluating the outer derivative at x instead of at the inner value g(x). For (3x + 1)⁵ the outer derivative must use u = 3x + 1.
- Forgetting the inner derivative entirely. The derivative of sin(x²) is cos(x²) × 2x and not just cos(x²).
- Multiplying along one path but forgetting to add the contributions when a variable reaches the output through several paths.

---

## 10. Best Practices

### 10.1 Industry standards

Rely entirely on framework-provided automatic differentiation rather than manually applying the Chain Rule in real projects.

### 10.2 Optimization techniques

Understand the Chain Rule conceptually to better diagnose issues like vanishing or exploding gradients in very deep networks.

### 10.3 Performance recommendations

Use small hand-verified examples periodically to build and maintain solid intuition for how gradients actually propagate.

---

## 11. Real Company Usage

### 11.1 Google

Google's TensorFlow records operations inside tf.GradientTape and applies the chain rule in reverse to get gradients. Google's JAX library does the same with jax.grad which turns a Python function into a function that returns its derivative.

### 11.2 OpenAI

Custom GPU kernels written in OpenAI's open source Triton language do not get gradients for free. When such a kernel is used in PyTorch the engineer writes its backward pass inside a torch.autograd.Function which is the chain rule applied by hand.

### 11.3 Meta

Meta's PyTorch implements reverse mode automatic differentiation in its autograd engine. Every loss.backward() call in every PyTorch training script is the chain rule run through the recorded computational graph.

### 11.4 Andrej Karpathy's micrograd

micrograd is a tiny open source autograd engine of about a hundred lines. Each value object stores its local derivative rule and backward() applies the chain rule node by node. It is one of the clearest ways to see the chain rule working in real code.

### 11.5 Amazon

AWS backed Apache MXNet as its deep learning framework of choice in 2016. Its autograd package recorded operations and applied the chain rule backward just like PyTorch. MXNet has since been retired to the Apache Attic in 2023.

### 11.6 Microsoft

Microsoft's DeepSpeed library offers activation checkpointing. The chain rule needs each layer's intermediate values during the backward pass. Checkpointing throws some of them away after the forward pass and recomputes them when needed which saves GPU memory at the cost of extra compute.

### 11.7 Production architecture

Every production deep learning training pipeline relies fundamentally on the Chain Rule to calculate gradients correctly and efficiently.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Manually calculate the Chain Rule for a small multi-step calculation and verify it against PyTorch's automatic result.

### 12.2 Step-by-step implementation

1. Write down a three-step chained calculation like squaring then adding then taking a sine.
2. Manually calculate the derivative of the final result with respect to the first variable using the Chain Rule.
3. Implement the same calculation in PyTorch and call backward.
4. Confirm your manual result matches PyTorch's automatically calculated gradient.

### 12.3 Production-ready approach

Production work relies on framework autograd. You write the forward pass and call backward(). Only when you write a custom operation do you implement its backward rule yourself and then a test against torch.autograd.gradcheck confirms your chain rule is correct.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common issue in very deep networks is the Chain Rule's repeated multiplication causing gradients to shrink toward zero or grow extremely large.

### 13.2 Debugging techniques

If gradients seem to vanish or explode remember this traces back to the repeated multiplication inherent in the Chain Rule across many layers.

### 13.3 Monitoring

Monitor gradient magnitudes across layers during training since the Chain Rule's multiplicative nature can cause them to shrink or grow dramatically in deep networks.

### 13.4 Logging

Log per-layer gradient statistics to catch Chain-Rule-related numerical issues early in deep network training.

### 13.5 Security

The chain rule also powers attacks. The Fast Gradient Sign Method from Goodfellow and others in 2014 uses the chain rule to get the gradient of the loss with respect to the input pixels instead of the weights. Nudging each pixel a tiny bit in the sign of that gradient can make an image classifier confidently wrong. Adversarial training uses the same gradients to make models robust.

### 13.6 Cost optimization

Applying the chain rule backward is not free. For a typical neural network the backward pass costs roughly twice as much compute as the forward pass. It also needs the intermediate values from the forward pass kept in memory. That is why training needs far more GPU memory than inference and why tricks like activation checkpointing exist.

---

## 14. Summary

### 14.1 Key takeaways

- The Chain Rule calculates a distant effect by multiplying together every intermediate step's local effect.
- It is the core mathematical principle underlying gradient calculation and backpropagation.
- It scales to networks of any depth though very long chains can cause numerical challenges.

### 14.2 Important points to remember

- Frameworks apply the Chain Rule automatically through autograd.
- Repeated multiplication across many layers can cause vanishing or exploding gradients.
- Understanding it conceptually helps diagnose deep network training issues.

### 14.3 Quick revision

The Chain Rule differentiates a function inside a function by multiplying the outer derivative evaluated at the inner value with the inner derivative. When there are several paths the path products are added. It is the mathematical backbone of backpropagation. The next lesson covers the gradient which collects the partial derivatives of a function into one vector that points uphill.

