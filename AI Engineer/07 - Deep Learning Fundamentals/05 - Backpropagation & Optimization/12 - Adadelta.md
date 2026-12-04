# Adadelta

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/adadelta

The previous lesson covered Adagrad. Its learning rate shrinks forever because it adds up every squared gradient since step one. Adadelta fixes this by remembering mainly recent gradients so the effective step size can settle instead of collapsing.

![Adagrad's ever shrinking learning rate replaced by Adadelta's moving window approach](../images/adadelta/1785843041463-146545073.png)

*This is exactly what Adadelta fixes: it keeps the learning rate useful for longer than plain Adagrad does.*

---

## 1. Introduction

### 1.1 What is it?

Adadelta is an adaptive optimizer proposed by Matthew Zeiler in 2012. Like Adagrad it scales each weight's step using that weight's gradient history. Unlike Adagrad it uses an exponentially decaying average of squared gradients. Old gradients fade away. It also scales the step by a decaying average of its own past updates so the original method needs no base learning rate.

### 1.2 Why does it exist?

Adagrad's sum of squared gradients grows at every step so its effective rate keeps falling. On long runs the steps become so small that learning stops. Adadelta exists to keep the per-weight adaptivity of Adagrad without this decay to zero. A second goal was to remove the need to hand pick a learning rate.

### 1.3 Why should you learn it?

Adadelta shows two ideas that appear across modern optimizers. The first is replacing a total with a decaying average. RMSProp and Adam use the same trick. The second is making the update carry the same units as the weight. RMSProp covered next was proposed by Geoffrey Hinton in the same year and keeps only the first idea.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cricket selector judging a batter on recent form uses the last few series and not every match since school. Recent scores count most and old ones fade out. Adadelta treats gradient history the same way. Recent gradients decide the step size and very old ones hardly matter.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team running a very long training process finds that Adagrad's learning rate has shrunk so much that progress has essentially stopped. Adadelta is specifically designed to prevent exactly this stalling.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Adadelta teams running long training processes with Adagrad would eventually see training progress grind to a halt as the learning rate shrinks too far.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Decaying average | A running average where each step keeps a fraction ρ of the old value and adds (1 − ρ) of the new one |
| Decay rate ρ (rho) | How slowly old history fades. 0.9 or 0.95. Higher means a longer memory |
| E[g²] | The decaying average of squared gradients for a weight |
| E[Δw²] | The decaying average of squared past updates for the same weight |
| Unit-correct update | The ratio √E[Δw²] / √E[g²] makes the update carry the units of the weight so no base learning rate is needed |

### 3.2 Fundamental principles

Adadelta tracks a decaying average of squared gradients instead of an ever-growing total. The paper motivates this as looking at a window of recent gradients. In practice the window is soft: a gradient from k steps ago is weighted by ρ to the power k. So the effective learning rate can level off instead of shrinking to zero.

Write g for the gradient of one weight. Each step Adadelta does four things. First E[g²] ← ρ·E[g²] + (1 − ρ)·g². Second it computes the update Δw = −(√(E[Δw²] + ε) / √(E[g²] + ε))·g. Third E[Δw²] ← ρ·E[Δw²] + (1 − ρ)·Δw². Fourth w ← w + Δw. PyTorch multiplies Δw by an extra lr that defaults to 1.0 which gives the original method.

![Adagrad remembering every gradient since training began Adadelta remembering only a recent sliding window and Adadelta only caring about recent history](../images/adadelta/1785760184558-179574.png)

*This shift from permanent memory to a recent sliding window is the entire fix Adadelta provides over Adagrad.*

### 3.3 Important components

- The decaying average of squared gradients E[g²]. It replaces Adagrad's permanent sum.
- The decaying average of squared updates E[Δw²]. It acts as a learned step size.
- The decay rate ρ that controls how long the memory is.
- ε which avoids division by zero and also sets how big the very first steps are.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the gradient for every weight as usual.
> - Update a decaying recent-weighted average of squared gradients for that weight.
> - Also track a similar decaying average of recent squared updates.
> - Combine both averages to determine the actual weight update without needing a manually set base learning rate.

### 4.2 Internal processing

Both averages start at zero. So for the first steps the numerator √(E[Δw²] + ε) is about √ε. With ε = 1e-6 the first update is only about 0.003 in size. Adadelta therefore starts slowly and speeds up as E[Δw²] grows. Both averages are stored per weight so the optimizer keeps two extra values for every parameter.

### 4.3 Data flow

Each weight's gradient updates E[g²]. The ratio of the two root mean squares turns the gradient into an update. The update is applied to the weight and then fed back into E[Δw²] for the next step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Adadelta tracks recent squared gradients and recent squared updates together combining both to set the step size automatically without needing a manually tuned base learning rate at all.

![Tracking recent squared gradients tracking recent squared updates too and combining both to set the step size with no manual rate needed](../images/adadelta/1785760186157-396419298.png)

*This elimination of a manually tuned base learning rate is one of Adadelta's most distinctive convenient features.*

### 5.2 Component interaction

- Adadelta directly fixes the shrinking rate of Adagrad covered in the previous lesson.
- RMSProp covered next was developed independently at about the same time. It uses the same decaying average of squared gradients with a manual learning rate.
- Adam covered later in this module combines that decaying average with Momentum.

### 5.3 Scalability considerations

Adadelta stores two values per weight so optimizer memory is twice the model size. That is the same as Adam and twice that of RMSProp or Adagrad.

### 5.4 Where it fits in production

Adadelta is rarely the first choice for new production models. Adam and AdamW usually train faster. It still appears in older code bases tutorials and some research baselines.

---

## 6. Examples

### 6.1 Beginner example

The best way to understand Adadelta is to write it by hand. We minimise (w − 3)² from w = 0 with ρ = 0.9 and ε = 1e-6. Then we check that PyTorch's Adadelta gives the same number.

```python
import math
import torch

rho, eps = 0.9, 1e-6

def grad(w):
    return 2 * (w - 3)

w = 0.0
Eg2, Edx2 = 0.0, 0.0
for step in range(1, 501):
    g = grad(w)
    Eg2 = rho * Eg2 + (1 - rho) * g * g
    dx = -math.sqrt(Edx2 + eps) / math.sqrt(Eg2 + eps) * g
    Edx2 = rho * Edx2 + (1 - rho) * dx * dx
    w += dx
    if step in (1, 10, 100, 500):
        print(f"step {step:3d}  update = {dx:.5f}  w = {w:.4f}")

p = torch.tensor([0.0], requires_grad=True)
opt = torch.optim.Adadelta([p], lr=1.0, rho=rho, eps=eps)
for _ in range(500):
    opt.zero_grad()
    loss = (p - 3) ** 2
    loss.backward()
    opt.step()
print(f"PyTorch Adadelta after 500 steps: w = {p.item():.4f}")
```

```text
step   1  update = 0.00316  w = 0.0032
step  10  update = 0.00349  w = 0.0336
step 100  update = 0.00422  w = 0.3861
step 500  update = 0.00397  w = 2.1643
PyTorch Adadelta after 500 steps: w = 2.1643
```

The hand written version and PyTorch agree exactly. Notice how small the steps are. The first update is 0.00316 and after 500 steps w is still only 2.16. This slow start is Adadelta's main practical weakness.

### 6.2 Intermediate example

Now the problem Adadelta was built for. We run Adagrad with PyTorch's default lr of 0.01 and Adadelta with its default lr of 1.0 on the same one weight problem for longer and longer runs.

```python
import torch

def run(make, steps):
    p = torch.tensor([0.0], requires_grad=True)
    opt = make([p])
    for _ in range(steps):
        opt.zero_grad()
        loss = (p - 3) ** 2
        loss.backward()
        opt.step()
    return p.item()

for steps in (100, 1000, 5000):
    a = run(lambda ps: torch.optim.Adagrad(ps, lr=0.01), steps)
    d = run(lambda ps: torch.optim.Adadelta(ps, lr=1.0), steps)
    print(f"{steps:5d} steps   Adagrad w = {a:.4f}   Adadelta w = {d:.4f}   target = 3")
```

```text
  100 steps   Adagrad w = 0.1837   Adadelta w = 0.3861   target = 3
 1000 steps   Adagrad w = 0.5944   Adadelta w = 3.0000   target = 3
 5000 steps   Adagrad w = 1.2704   Adadelta w = 3.0000   target = 3
```

Adagrad keeps slowing down because its sum keeps growing. Even after 5000 steps it is only at 1.27. Adadelta starts slowly but its step size settles. It reaches the target well before step 1000 and stays there.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The official PyTorch MNIST example trains its CNN with optim.Adadelta at lr=1.0 together with a StepLR schedule that multiplies the rate by 0.7 every epoch. It reaches about 99 percent test accuracy in a few epochs. This shows Adadelta is a reasonable choice for small and medium image tasks even though Adam is more common today.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch example on a seeded dataset with known true weights. It prints the loss at a few epochs so you can see the slow start.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.Adadelta(model.parameters(), lr=1.0, rho=0.9)
loss_fn = nn.MSELoss()

for epoch in range(1, 1001):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    if epoch in (1, 200, 1000):
        print(f"epoch {epoch:4d}  loss = {loss.item():.4f}")
```

```text
epoch    1  loss = 11.7491
epoch  200  loss = 4.8926
epoch 1000  loss = 0.0111
```

### 7.2 Code explanation

- torch.optim.Adadelta keeps E[g²] and E[Δw²] for every weight. In PyTorch they are stored as square_avg and acc_delta.
- lr=1.0 is PyTorch's default and matches the original paper. It is a multiplier on the update and not a classic learning rate.
- After 200 epochs the loss is still 4.89 because of the slow start. By epoch 1000 it reaches 0.0111 which is the noise level of this data.
- The original lesson trained for only 200 epochs. That is not enough for Adadelta on this problem.

### 7.3 Best coding practices

- Keep lr at 1.0 in PyTorch unless you have a reason to change it.
- In Keras set learning_rate=1.0 yourself. Keras defaults to 0.001 which makes Adadelta extremely slow.
- Give it enough steps or pair it with a schedule. Do not judge it on a very short run.
- Compare against Adam or RMSProp on the same seed before choosing it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.Adadelta(params lr=1.0 rho=0.9 eps=1e-6).
- Keras: keras.optimizers.Adadelta(learning_rate=0.001 rho=0.95 epsilon=1e-7). Raise learning_rate to 1.0 to match the paper.
- JAX: optax.adadelta.

### 8.2 Frameworks

Adadelta is built into all major frameworks. The defaults differ between them so always check ρ ε and the learning rate multiplier when you move code from one framework to another.

### 8.3 Tools

Plot the loss on a log scale in TensorBoard. Adadelta curves often look flat at the start and then drop. A log scale makes the slow start and the later progress easier to read.

### 8.4 When to use each

Use Adadelta when you want an adaptive method with almost no learning rate tuning and can afford a slow start. Use RMSProp or Adam when speed in the early steps matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fixes Adagrad's ever-shrinking learning rate.
- The original form needs no base learning rate so there is little to tune.
- The update has the same units as the weight which makes it robust to rescaling of the loss.

### 9.2 Drawbacks

- Slow first steps because E[Δw²] starts at zero.
- Two extra values per weight in memory.
- Usually trains slower than Adam so it is now less popular.

### 9.3 Trade-offs

Adadelta fixes Adagrad's core weakness and removes most learning rate tuning. In return it starts slowly and stores two averages per weight. RMSProp keeps only the first average and a manual learning rate which turns out simpler and faster in practice.

### 9.4 Common mistakes

- Using Keras's default learning_rate of 0.001 and concluding that Adadelta does not learn.
- Judging Adadelta on a very short run when its slow start dominates.
- Thinking it remembers a hard window of recent gradients. It is a smooth decaying average.

---

## 10. Best Practices

### 10.1 Industry standards

Use Adadelta mainly when you maintain code that already uses it or when you want an adaptive optimizer with no learning rate search.

### 10.2 Optimization techniques

Pair Adadelta with a learning rate schedule as the PyTorch MNIST example does. The schedule scales the lr multiplier down over epochs.

### 10.3 Performance recommendations

Run a short comparison against Adam and RMSProp on the same seed and data. Pick Adadelta only if it matches them on validation loss.

---

## 11. Real Company Usage

### 11.1 Zeiler 2012

Matthew Zeiler introduced Adadelta in the 2012 paper ADADELTA: An Adaptive Learning Rate Method. The paper reported results on MNIST on one machine and on a large scale voice dataset trained on a distributed cluster.

### 11.2 PyTorch MNIST example

The official PyTorch examples repository trains its MNIST CNN with Adadelta at lr=1.0 and a StepLR schedule with gamma 0.7. Many beginners meet Adadelta here first.

### 11.3 Keras defaults

Keras ships Adadelta with learning_rate=0.001 and its documentation notes that Adadelta tends to need a higher initial value and that 1.0 matches the paper. This difference from PyTorch is a common source of confusion.

### 11.4 Optimizer comparisons

Benchmark studies such as Schmidt Schneider and Hennig (Descending through a Crowded Valley 2021) included Adadelta. They found no single optimizer wins everywhere and Adam-family methods are usually a strong default.

### 11.5 Production architecture

Most production systems have moved to Adam AdamW or SGD with momentum. Adadelta remains in older pipelines and is easy to swap out because it uses the same optimizer interface.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Reproduce the Adagrad versus Adadelta comparison on a small neural network and watch how their step sizes behave over a long run.

### 12.2 Step-by-step implementation

1. Train a small two layer network for 2000 steps with Adagrad lr=0.01.
2. Train the same network with the same seed using Adadelta lr=1.0.
3. Every 100 steps log the loss and the mean absolute update of the first layer.
4. Explain why Adagrad's updates keep shrinking while Adadelta's level off after a slow start.

### 12.3 Production-ready approach

A production-ready approach keeps Adadelta only where it is already working well. It records the exact ρ ε and lr values and compares against Adam on every major retrain.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is porting code between Keras and PyTorch without fixing the learning rate. Keras uses 0.001 and PyTorch uses 1.0 so the same code can train a thousand times slower.

### 13.2 Debugging techniques

If Adadelta seems stuck print the size of the updates for a few steps. Very small updates near √ε mean it is still in its slow start. Train longer raise lr or switch to Adam.

### 13.3 Monitoring

Monitor training progress over long runs to confirm Adadelta is avoiding the stalling behavior seen with Adagrad.

### 13.4 Logging

Log ρ ε and lr together with the framework name. The same names mean different defaults in different frameworks.

### 13.5 Security

The optimizer has no special security risk. Its state is saved inside checkpoints so protect checkpoints like any other model file.

### 13.6 Cost optimization

Adadelta stores two extra values per weight. Its slow start can also cost extra epochs so measure time to target loss and not only time per step.

---

## 14. Summary

### 14.1 Key takeaways

- Adadelta replaces Adagrad's growing sum with a decaying average of squared gradients so the step size does not collapse.
- It scales updates by the root mean square of past updates so the original method needs no learning rate.
- It starts slowly and stores two values per weight.

### 14.2 Important points to remember

- PyTorch's lr=1.0 matches the paper. Keras defaults to 0.001.
- The memory is a soft decaying average and not a hard window.
- RMSProp keeps only the first half of the idea and is usually faster.

### 14.3 Quick revision

Adadelta fixes Adagrad's ever-shrinking learning rate by using decaying averages of squared gradients and squared updates. The step size settles instead of collapsing but the first steps are slow. The next lesson covers RMSProp. It keeps the decaying average of squared gradients and adds a manual learning rate which makes it simpler and faster in practice.

