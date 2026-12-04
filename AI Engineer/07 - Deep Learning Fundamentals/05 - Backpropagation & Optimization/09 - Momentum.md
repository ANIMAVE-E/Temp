# Momentum

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/momentum

The previous lesson covered mini-batch training which decides how much data each step sees. Momentum improves something different: how each step uses the gradients so that progress is smoother and faster.

![Past gradient directions accumulated into a running velocity producing smoother faster updates](../images/momentum/1785843037054-739780241.png)

*This is exactly what momentum does: it builds up velocity from past gradients to smooth out and speed up training.*

---

## 1. Introduction

### 1.1 What is it?

Momentum is an addition to gradient descent that keeps a running velocity of past gradients and moves the weights along that velocity instead of the latest gradient alone. Directions that stay consistent build up speed like a ball rolling downhill. Directions that keep flipping cancel out. The idea is Polyak's heavy ball method from 1964.

PyTorch's SGD uses this form. With gradient g at step t and momentum coefficient μ (usually 0.9): v ← μ × v + g then w ← w − η × v. The velocity v starts at zero. If the gradient stays the same for many steps v approaches g / (1 − μ). So with μ = 0.9 the effective step becomes up to 10 times larger along steady directions.

### 1.2 Why does it exist?

Many loss surfaces are long narrow valleys: steep across and gently sloped along the bottom. Plain gradient descent bounces from wall to wall across the valley and makes slow progress along it. Its learning rate must stay small enough for the steep direction which makes the flat direction painfully slow. Momentum averages out the bouncing and keeps accelerating along the valley floor. It also smooths the noise of mini-batch gradients.

### 1.3 Why should you learn it?

SGD with momentum 0.9 is still a standard optimiser for training CNNs such as ResNets. Adam later in this module keeps a momentum style average of gradients as its first moment. Nesterov Momentum which comes next is a small change to the same formula.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A ball rolling down a hill naturally builds up speed as it continues rolling in a consistent direction rather than stopping and restarting from scratch at every single point. Momentum gives Gradient Descent this same natural speed-building behavior.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team frustrated by slow zigzagging training progress wants their optimizer to keep moving efficiently in directions that have consistently helped in recent steps. Momentum is specifically designed to provide exactly this improvement.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without momentum you have to pick a learning rate small enough for the steepest direction. Every flatter direction then crawls. Momentum lets the slow directions speed up without raising the learning rate that the steep direction can tolerate.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Velocity | A running accumulated sense of recent gradient direction and speed |
| Momentum coefficient | A number controlling how much past velocity carries forward into new steps |
| Exponential moving average | The mathematical technique momentum uses to smoothly average recent gradients |

### 3.2 Fundamental principles

The velocity is an exponentially weighted sum of all past gradients: v = g_t + μ g_(t−1) + μ² g_(t−2) + and so on. A gradient from 10 steps ago still counts with weight 0.9¹⁰ ≈ 0.35. Components that keep the same sign add up. Components that alternate sign cancel.

![Plain Gradient Descent stopping and restarting direction every step Momentum carrying speed forward like a rolling ball and Momentum keeping building speed in a consistent direction](../images/momentum/1785759918109-873947916.png)

*This rolling-ball-like behavior is exactly the intuition Momentum was named after.*

### 3.3 Important components

- Velocity the accumulated running sense of recent movement direction and speed.
- The momentum coefficient controlling how strongly past velocity influences new steps.
- The current gradient still contributing fresh information at every step.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the current gradient as usual.
> - Combine this gradient with a portion of the previous step's velocity.
> - Use this combined velocity to update the weights.
> - Carry this updated velocity forward into the next training step.

> 💡 **Worked numbers with μ = 0.9 and η = 0.1**
> 
> Suppose the gradient of one weight is a constant 1.- Step 1: v = 0.9 × 0 + 1 = 1 and the weight moves by 0.1.
> - Step 2: v = 0.9 × 1 + 1 = 1.9 and it moves by 0.19.
> - Step 3: v = 0.9 × 1.9 + 1 = 2.71 and it moves by 0.271.
> - The velocity keeps growing towards 1 / (1 − 0.9) = 10 so the step approaches 1.0.
> 
> Now suppose the gradient alternates +1 and −1. The velocity goes 1 then −0.1 then 0.91 then −0.18 and settles into swings of about ±0.53. A steady gradient builds a velocity of 10 while an alternating one stays near 0.5. That is how momentum damps zigzags.

### 4.2 Internal processing

Internally the optimiser keeps one velocity tensor per parameter with the same shape as the weights. PyTorch stores it in optimizer.state[param]['momentum_buffer']. This is why you must save the optimiser state_dict along with the model when you checkpoint and resume training.

### 4.3 Data flow

The new gradient and the previous velocity both flow into the velocity update. The new velocity alone decides the weight update and is then stored for the next step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Across the valley the gradient flips sign every step so the velocity stays small and the bouncing calms down. Along the valley the gradient keeps the same sign so the velocity grows and the weights travel faster towards the minimum.

![Noisy zigzagging individual gradients Momentum averaging them over recent steps and producing a smoother more direct path overall](../images/momentum/1785759919559-177326646.png)

*This smoothing effect is exactly what lets Momentum navigate difficult loss surfaces more efficiently than plain Gradient Descent.*

### 5.2 Component interaction

- Momentum adds a velocity to the gradient descent update used with full batch and mini-batch training earlier in this module.
- Nesterov Momentum which comes next computes the gradient at the look ahead point w − η × μ × v and often converges a little faster.
- Adam later in this module keeps a similar moving average of gradients as its first moment and combines it with per weight scaling.

### 5.3 Scalability considerations

Momentum stores one extra tensor the size of the model. For a 7 billion parameter model in 32 bit floats that is about 28 GB extra. That matters at LLM scale and is one reason teams shard optimiser state across GPUs.

### 5.4 Where it fits in production

SGD with momentum is common for vision models while AdamW (which includes a momentum style term) is the default for transformers and LLMs. Either way some form of momentum is in almost every production optimiser.

---

## 6. Examples

### 6.1 Beginner example

Use an elongated bowl f(x, y) = ½(x² + 100y²) which is a narrow valley. Count steps until the point is within 0.001 of the minimum.

```python
import numpy as np

def grad(p):
    x, y = p
    return np.array([1.0 * x, 100.0 * y])

def run(lr, beta, steps=2000):
    p, v = np.array([10.0, 1.0]), np.zeros(2)
    for t in range(1, steps + 1):
        v = beta * v + grad(p)
        p = p - lr * v
        if np.linalg.norm(p) < 1e-3:
            return t
        if np.linalg.norm(p) > 1e6:
            return "diverged"
    return "not converged"

print("plain GD     lr=0.021 :", run(0.021, 0.0))
print("plain GD     lr=0.0198:", run(0.0198, 0.0))
print("momentum 0.9 lr=0.01  :", run(0.01, 0.9))
```

Output:

```text
plain GD     lr=0.021 : diverged
plain GD     lr=0.0198: 461
momentum 0.9 lr=0.01  : 130
```

Plain gradient descent cannot use a learning rate above 2 / 100 = 0.02 because the steep y direction would blow up. At its best setting it still needs 461 steps. Momentum gets there in 130 steps with a smaller learning rate.

### 6.2 Intermediate example

Count how often the y coordinate changes sign (a zigzag) and how far x has travelled in the first 30 steps.

```python
import numpy as np

grad = lambda p: np.array([p[0], 100.0 * p[1]])

for name, lr, beta in [("plain GD", 0.0198, 0.0), ("momentum", 0.01, 0.9)]:
    p, v = np.array([10.0, 1.0]), np.zeros(2)
    ys = []
    for _ in range(30):
        v = beta * v + grad(p)
        p = p - lr * v
        ys.append(p[1])
    flips = sum(1 for a, b in zip(ys, ys[1:]) if a * b < 0)
    print(f"{name:9s} y sign flips in 30 steps: {flips:2d}   x after 30 steps: {p[0]:.2f}")
```

Output:

```text
plain GD  y sign flips in 30 steps: 29   x after 30 steps: 5.49
momentum  y sign flips in 30 steps:  9   x after 30 steps: -1.28
```

Plain gradient descent zigzags on every step and x has only moved from 10 to 5.49. With momentum the zigzag is much smaller and x has already reached the minimum at 0 and slightly overshot. Small overshoots like this are normal and the velocity pulls back.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Standard ImageNet recipes for ResNet use SGD with momentum 0.9 and weight decay. To debug or to port an optimiser you should know exactly what the framework does. This check confirms PyTorch's update equals the formula from section 1.1 and shows where the velocity lives.

```python
import torch

torch.manual_seed(0)
w_torch = torch.randn(3, requires_grad=True)
w_manual = w_torch.detach().clone()
velocity = torch.zeros(3)
opt = torch.optim.SGD([w_torch], lr=0.1, momentum=0.9)
target = torch.tensor([1.0, -2.0, 3.0])

for step in range(5):
    opt.zero_grad()
    ((w_torch - target) ** 2).sum().backward()
    opt.step()

    g = 2 * (w_manual - target)
    velocity = 0.9 * velocity + g
    w_manual = w_manual - 0.1 * velocity

print("torch SGD:  ", [round(v, 4) for v in w_torch.tolist()])
print("by hand:    ", [round(v, 4) for v in w_manual.tolist()])
print("state keys: ", list(opt.state[w_torch].keys()))
```

Output:

```text
torch SGD:   [0.686, -2.9905, 6.0059]
by hand:     [0.686, -2.9905, 6.0059]
state keys:  ['momentum_buffer']
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example comparing PyTorch SGD with and without momentum on the same data and the same starting weights.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.rand(100, 4)
y = X @ torch.tensor([[2.0], [-1.0], [0.5], [3.0]]) + 1.0 + 0.1 * torch.randn(100, 1)
loss_fn = nn.MSELoss()

for momentum in (0.0, 0.9):
    torch.manual_seed(1)
    model = nn.Linear(4, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.01, momentum=momentum)
    for epoch in range(100):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
    print(f"momentum={momentum}: loss after 100 steps = {loss.item():.4f}")
```

Output:

```text
momentum=0.0: loss after 100 steps = 0.4146
momentum=0.9: loss after 100 steps = 0.0357
```

### 7.2 Code explanation

- momentum=0.9 makes SGD keep 90 percent of the previous velocity and add the new gradient each step.
- Both runs reset the seed so they start from identical weights and only the optimiser differs.
- With the same learning rate momentum reaches a loss more than ten times lower in 100 steps because its effective step along steady directions is larger.
- When you switch momentum on with a learning rate tuned for plain SGD you may need to lower the learning rate because the effective step grows by up to 1 / (1 − μ).

### 7.3 Best coding practices

- Start with μ = 0.9 and tune the learning rate first.
- If you raise μ lower η so that η / (1 − μ) stays about the same.
- Save and restore the optimiser state_dict when resuming training so the velocity is not lost.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.SGD(params, lr, momentum=0.9) with optional nesterov=True and dampening.
- Keras: keras.optimizers.SGD(learning_rate, momentum=0.9, nesterov=False).
- scikit-learn: MLPClassifier and MLPRegressor with solver='sgd' take momentum and nesterovs_momentum.

### 8.2 Frameworks

Optax in JAX provides optax.sgd(learning_rate, momentum=0.9). All of these implement the same velocity idea though the exact placement of the learning rate differs slightly between libraries.

### 8.3 Tools

Plot the loss per step with and without momentum. Plotting the optimiser path on a 2D toy function like section 6.2 is the clearest way to see the effect.

### 8.4 When to use each

Turn momentum on whenever you use SGD. Use plain SGD with momentum for many vision models and AdamW for transformers. Nesterov is a cheap variant worth trying.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Damps zigzags in narrow valleys and smooths mini-batch noise.
- Speeds up progress along consistent directions by up to 1 / (1 − μ).
- Adds only one extra tensor per parameter and almost no compute.

### 9.2 Drawbacks

- Adds the hyperparameter μ which interacts with the learning rate.
- Can overshoot the minimum and oscillate if μ or η is too high.
- Needs extra memory for the velocity which matters for very large models.

### 9.3 Trade-offs

Momentum gives faster and smoother progress at almost no cost. The trade is a coupled pair of hyperparameters and a tendency to overshoot when they are set too high.

### 9.4 Common mistakes

- Setting μ close to 1 such as 0.99 without lowering the learning rate so training overshoots and becomes unstable.
- Forgetting to turn momentum on when using SGD (PyTorch's default is momentum=0).
- Resuming from a checkpoint without the optimiser state so the velocity restarts from zero.

---

## 10. Best Practices

### 10.1 Industry standards

Use SGD with momentum 0.9 as the standard baseline and tune the learning rate with it switched on.

### 10.2 Optimization techniques

Values between 0.8 and 0.99 are common. Keep η / (1 − μ) roughly fixed when you change μ and use a learning rate warm up for very high momentum.

### 10.3 Performance recommendations

Try Nesterov Momentum and Adam from the next lessons when plain momentum is slow on your problem.

---

## 11. Real Company Usage

### 11.1 Polyak heavy ball

Boris Polyak introduced the heavy ball method in 1964. It is the momentum update taught in this lesson.

### 11.2 Backpropagation paper

Rumelhart Hinton and Williams already used a momentum term when training networks with backpropagation in 1986.

### 11.3 Microsoft ResNet

The ResNet paper from Microsoft Research (He et al 2015) trained on ImageNet with SGD using momentum 0.9 and weight decay 0.0001.

### 11.4 Sutskever et al 2013

On the importance of initialization and momentum in deep learning (Sutskever Martens Dahl and Hinton 2013) showed that well tuned momentum lets plain SGD train deep and recurrent networks that were thought to need more complex methods.

### 11.5 Adam

Adam (Kingma and Ba 2014) keeps an exponential moving average of gradients as its first moment which is a momentum term with β₁ = 0.9 by default.

### 11.6 torchvision recipes

PyTorch's torchvision reference training scripts for classification use SGD with momentum 0.9 as their default optimiser.

### 11.7 Production architecture

Production optimisers almost always include a momentum term: SGD with momentum for many vision models and AdamW for transformers. The velocity is part of the optimiser state that gets checkpointed with the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare training speed and loss curve smoothness for a model trained with and without Momentum.

### 12.2 Step-by-step implementation

1. Train a small network on a real dataset such as sklearn digits with plain SGD at a few learning rates.
2. Train the same network with momentum 0.9 using the same initial weights.
3. Plot both loss curves against steps.
4. Try μ = 0.5 and 0.9 and 0.99 while keeping η / (1 − μ) fixed.
5. Reproduce the zigzag plot from section 6.2 on a 2D toy function.

### 12.3 Production-ready approach

A production-ready approach enables Momentum or uses a more advanced optimizer that already incorporates it as a standard default for training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is turning momentum on with a learning rate tuned for plain SGD. The effective step becomes about ten times larger and the loss explodes.

### 13.2 Debugging techniques

If the loss oscillates or explodes lower the learning rate first and then μ. If it is slow and smooth try a larger learning rate or Nesterov.

### 13.3 Monitoring

Monitor the loss and the gradient norm. Regular swings in the loss that grow over time are a sign that the momentum and learning rate pair is too aggressive.

### 13.4 Logging

Log the momentum coefficient alongside training results for easier comparison across experiments.

### 13.5 Security

Optimiser state including the velocity is saved in checkpoints with torch.save. Load checkpoints only from trusted sources and use torch.load with weights_only=True.

### 13.6 Cost optimization

Momentum costs almost no compute but needs memory equal to the model's parameters. For very large models use sharded optimisers (FSDP or DeepSpeed ZeRO) or lower precision optimiser states.

---

## 14. Summary

### 14.1 Key takeaways

- Momentum keeps a velocity v ← μv + g and moves the weights along it.
- It damps zigzags and speeds up consistent directions by up to 1 / (1 − μ).
- Nesterov and Adam later in this module build on the same idea.

### 14.2 Important points to remember

- Turn momentum on when using SGD because PyTorch's default is 0.
- μ = 0.9 is the usual default and the learning rate must be tuned with it.
- Save optimiser state with the model so the velocity survives a restart.

### 14.3 Quick revision

Momentum builds up velocity along consistent gradient directions and cancels zigzags so training is smoother and usually faster at almost no extra compute. The next lesson covers Nesterov Momentum which looks ahead along the velocity before computing the gradient.

