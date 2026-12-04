# Nadam

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/nadam

The previous lesson covered AdamW which fixed how Adam applies weight decay. Nadam changes a different part of Adam. It replaces Adam's plain momentum with the Nesterov look-ahead you met earlier in this module.

![Adam with a Nesterov style look ahead added in forming the Nadam update](../images/nadam/1785843047533-315234366.png)

*This is exactly what Nadam does: it adds Nesterov style lookahead into the Adam optimizer.*

---

## 1. Introduction

### 1.1 What is it?

Nadam short for Nesterov-accelerated Adaptive Moment Estimation was proposed by Timothy Dozat in 2016. It keeps Adam's second moment and bias correction exactly as they are. It changes only how the first moment is used in the update. Nadam mixes in the momentum value of the next step so the update already leans the way momentum is about to carry the weights.

### 1.2 Why does it exist?

In the Nesterov Momentum lesson the look-ahead gradient helped momentum brake before overshooting. Adam's first moment is also a momentum term so it can overshoot in the same way. Nadam exists to give Adam that same early braking at almost no extra cost.

### 1.3 Why should you learn it?

Nadam shows how the ideas of this module fit together: momentum then Nesterov look-ahead then adaptive learning rates then bias correction. It is also a built-in option in PyTorch and Keras that you can try with a one word change. Knowing how its defaults behave tells you when the swap is worth it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a driver on a ghat road who glances at the next bend before deciding how much to steer. Adam steers based on where the car has been heading. Nadam also looks at where the car will be one moment later and adjusts a little earlier. On a twisty road that means fewer sharp corrections.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team using Adam sees the loss overshoot and wobble after each improvement. Lowering the learning rate fixes the wobble but slows training. Swapping Adam for Nadam keeps the same learning rate while damping some of the overshoot. It is worth testing because the change costs nothing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Nadam there is no built-in way to combine Adam's per-weight step sizes with Nesterov's early braking. Teams would have to write a custom optimizer to test the idea.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Nadam | Nesterov-accelerated Adam. Adam with a look-ahead first moment |
| First moment m | Adam's decaying average of gradients. The momentum part |
| Look-ahead momentum | Using next step's momentum value in the current update instead of the current one |
| Momentum schedule μt | A momentum coefficient that changes over steps. PyTorch's NAdam warms it up slowly through momentum_decay |
| Second moment v | Decaying average of squared gradients inherited unchanged from Adam |

### 3.2 Fundamental principles

Nadam keeps Adam's adaptive learning rate calculation. It replaces the regular momentum term with a Nesterov-style look-ahead momentum term instead.

Adam updates with w ← w − η·m̂ / (√v̂ + ε) where m̂ = m / (1 − β1^t). Nadam replaces m̂ with a look-ahead version β1·m / (1 − β1^(t+1)) + (1 − β1)·g / (1 − β1^t). The first part is the momentum the next step would apply. The second part is the fresh gradient with its own bias correction. Everything else is Adam.

![Plain momentum checking gradient at the current position Nesterov momentum checking gradient at the predicted next position and Nadam bringing this look-ahead idea into Adam](../images/nadam/1785760621541-765142749.png)

*This same look-ahead idea was introduced earlier in this module and now gets combined with Adam.*

### 3.3 Important components

- The adaptive learning rate mechanism inherited directly from Adam.
- The look-ahead momentum mechanism inherited from Nesterov momentum.
- The combination of both into a single unified update rule.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate a look-ahead estimate of the momentum similar to Nesterov momentum.
> - Calculate the adaptive learning rate scaling exactly as Adam does.
> - Combine the look-ahead momentum with the adaptive learning rate scaling.
> - Update the weights using this combined value.

### 4.2 Internal processing

PyTorch's torch.optim.NAdam follows Dozat's paper more closely and uses a momentum schedule. At step t it uses μt = β1·(1 − 0.5·0.96^(t·ψ)) where ψ is momentum_decay with default 0.004. So the momentum starts near 0.45 and grows slowly. It is about 0.52 after 1000 steps and 0.70 after 5000. On short runs this makes NAdam behave like Adam with weak momentum. PyTorch's default lr for NAdam is also 0.002 instead of Adam's 0.001.

### 4.3 Data flow

The gradient flows into m and v exactly as in Adam. The look-ahead step then combines the next step's momentum with the current gradient. That combined value is divided by √v̂ + ε to produce the update.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Nadam combines adaptive learning rates from Adam with look-ahead momentum from Nesterov momentum producing a single more refined optimizer.

![Adaptive learning rates from Adam and look-ahead momentum from Nesterov combining into Nadam](../images/nadam/1785760623114-617614883.png)

*This combination brings together two ideas covered separately earlier in this module.*

### 5.2 Component interaction

- Nadam builds on Nesterov momentum covered earlier in this module.
- It also builds on Adam covered in the previous lessons.
- Learning rate scheduling covered next adjusts the learning rate over time on top of any of these optimizers.

### 5.3 Scalability considerations

Nadam stores the same m and v as Adam plus one scalar for the momentum schedule. Its memory and compute are effectively the same as Adam.

### 5.4 Where it fits in production

Nadam is available everywhere but used far less often than Adam or AdamW. Teams usually try it as one candidate in a hyperparameter search.

---

## 6. Examples

### 6.1 Beginner example

First a one weight problem (w − 3)² with η = 0.3 where Adam overshoots. Both optimizers are written by hand using the formulas from section 3.2 with constant β1 = 0.9.

```python
import math

def grad(w):
    return 2 * (w - 3)

def run(nesterov, lr=0.3, b1=0.9, b2=0.999, eps=1e-8, steps=60):
    w, m, v = 0.0, 0.0, 0.0
    highest = w
    for t in range(1, steps + 1):
        g = grad(w)
        m = b1 * m + (1 - b1) * g
        v = b2 * v + (1 - b2) * g * g
        v_hat = v / (1 - b2 ** t)
        if nesterov:
            m_hat = b1 * m / (1 - b1 ** (t + 1)) + (1 - b1) * g / (1 - b1 ** t)
        else:
            m_hat = m / (1 - b1 ** t)
        w -= lr * m_hat / (math.sqrt(v_hat) + eps)
        highest = max(highest, w)
    return w, highest

for name, flag in [("Adam", False), ("Nadam", True)]:
    w, highest = run(flag)
    print(f"{name:6s} w after 60 steps = {w:.4f}   highest point reached = {highest:.3f}   target = 3")
```

```text
Adam   w after 60 steps = 3.1040   highest point reached = 3.819   target = 3
Nadam  w after 60 steps = 3.0375   highest point reached = 3.639   target = 3
```

Adam overshoots to 3.82 while Nadam only reaches 3.64 and ends closer to the target after 60 steps. This is the Nesterov braking effect carried into Adam.

### 6.2 Intermediate example

Now a small network that learns a sine curve. We compare Adam with PyTorch's NAdam at its default momentum schedule and with momentum_decay=1 which brings the momentum to 0.9 within a few steps.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.linspace(-3, 3, 256).unsqueeze(1)
y = torch.sin(2 * X) + 0.05 * torch.randn_like(X)

def train(make_optimizer, steps=500):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(1, 32), nn.Tanh(), nn.Linear(32, 32), nn.Tanh(), nn.Linear(32, 1))
    optimizer = make_optimizer(model.parameters())
    loss_fn = nn.MSELoss()
    history = []
    for step in range(1, steps + 1):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
        if step in (100, 250, 500):
            history.append(round(loss.item(), 4))
    return history

runs = {
    "Adam": lambda p: torch.optim.Adam(p, lr=0.01),
    "NAdam default": lambda p: torch.optim.NAdam(p, lr=0.01),
    "NAdam momentum_decay=1": lambda p: torch.optim.NAdam(p, lr=0.01, momentum_decay=1.0),
}
for name, make in runs.items():
    print(f"{name:24s} loss at steps 100/250/500: {train(make)}")
```

```text
Adam                     loss at steps 100/250/500: [0.0232, 0.0042, 0.0024]
NAdam default            loss at steps 100/250/500: [0.0453, 0.0235, 0.0174]
NAdam momentum_decay=1   loss at steps 100/250/500: [0.0272, 0.0079, 0.003]
```

With default settings NAdam is clearly slower here because its momentum is still near 0.45 for these 500 steps. With the fast schedule it almost matches Adam. The lesson is practical. Nadam is not automatically better and PyTorch's defaults are tuned for long runs. Always compare against an Adam baseline.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Choi et al. at Google Brain (On Empirical Comparisons of Optimizers for Deep Learning 2019) tuned SGD Momentum Nesterov RMSProp Adam and NAdam on image and language tasks. When every hyperparameter was tuned NAdam and Adam were never worse than the simpler methods they include as special cases. The catch is that the results depended on careful tuning.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch example on a seeded dataset with known true weights. momentum_decay is written out so you can see the setting.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.NAdam(model.parameters(), lr=0.05, betas=(0.9, 0.999), momentum_decay=4e-3)
loss_fn = nn.MSELoss()

for epoch in range(1, 301):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    if epoch in (1, 100, 300):
        print(f"epoch {epoch:3d}  loss = {loss.item():.4f}")

print("Learned weights:", [round(v, 2) for v in model.weight.squeeze().tolist()])
```

```text
epoch   1  loss = 11.7491
epoch 100  loss = 0.0323
epoch 300  loss = 0.0109
Learned weights: [2.01, -1.0, 0.5, 2.99]
```

### 7.2 Code explanation

- torch.optim.NAdam keeps exp_avg and exp_avg_sq like Adam and one extra mu_product value for the momentum schedule.
- momentum_decay=4e-3 is the default. A larger value reaches full momentum sooner.
- The learned weights match the true weights [2 −1 0.5 3] and the loss reaches the noise level of about 0.011.
- decoupled_weight_decay=True turns it into a NAdamW style optimizer with AdamW's decay.

### 7.3 Best coding practices

- Start from the same lr and betas you would use for Adam.
- On runs shorter than a few thousand steps try a larger momentum_decay or stay with Adam.
- Use decoupled_weight_decay=True if you need weight decay.
- Keep the seed and everything else fixed when comparing with Adam.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.NAdam(params lr=0.002 betas=(0.9 0.999) eps=1e-8 momentum_decay=0.004 decoupled_weight_decay=False).
- Keras: keras.optimizers.Nadam(learning_rate=0.001 beta_1=0.9 beta_2=0.999).
- JAX: optax.nadam and optax.nadamw.

### 8.2 Frameworks

Most major deep learning frameworks include Nadam as a standard optimizer choice alongside Adam and AdamW.

### 8.3 Tools

Hyperparameter tools such as Optuna or Ray Tune can treat the optimizer name as a search choice. That lets Nadam compete fairly with Adam under the same budget.

### 8.4 When to use each

Use Nadam when look-ahead momentum has shown benefit in similar tasks. Use plain Adam or AdamW as safer more common defaults otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can reduce overshoot compared with Adam thanks to the look-ahead first moment.
- Same memory and almost the same compute as Adam.

### 9.2 Drawbacks

- Less widely used than Adam or AdamW so fewer published recipes exist.
- PyTorch's default momentum schedule makes it slow on short runs.
- The benefit is small and task-dependent.

### 9.3 Trade-offs

Nadam offers possible faster convergence at the same cost as Adam. Its benefit varies by task and defaults differ between frameworks. It is best treated as a candidate to test rather than a default.

### 9.4 Common mistakes

- Assuming Nadam will always outperform Adam.
- Comparing a short NAdam run with PyTorch defaults against Adam and concluding the idea does not work.
- Not testing Nadam against a proper Adam baseline before adopting it.

---

## 10. Best Practices

### 10.1 Industry standards

Adam and AdamW remain the more common industry defaults. Nadam is typically tried as an alternative during experimentation.

### 10.2 Optimization techniques

Start with hyperparameters similar to Adam when trying Nadam then tune from there based on validation performance.

### 10.3 Performance recommendations

Compare Nadam against Adam or AdamW on a validation set before committing to it for a full training run.

---

## 11. Real Company Usage

### 11.1 Dozat 2016

Timothy Dozat at Stanford proposed Nadam in Incorporating Nesterov Momentum into Adam (ICLR 2016 workshop). The paper replaces Adam's momentum term with a Nesterov style term and uses a slowly warming momentum schedule.

### 11.2 Google Brain optimizer study

Choi et al. (2019) showed that with full tuning NAdam never underperformed Momentum or Nesterov on their image and language benchmarks and stayed competitive with Adam.

### 11.3 Keras and PyTorch

Keras has shipped Nadam for many years and PyTorch added torch.optim.NAdam in version 1.10 with a decoupled weight decay option added later.

### 11.4 Production architecture

Most production systems default to Adam or AdamW. Nadam appears as a tuned alternative in search spaces and in some Keras based pipelines.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare Adam and Nadam on the same model and dataset to observe any difference in convergence speed.

### 12.2 Step-by-step implementation

1. Train a small network with Adam and record the loss every 50 steps.
2. Train the same network with NAdam using default settings.
3. Train it again with momentum_decay=1.0.
4. Compare all three curves and explain the role of the momentum schedule.

### 12.3 Production-ready approach

A production-ready approach defaults to Adam or AdamW trying Nadam only when experiments show a clear benefit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common surprise is NAdam looking slow on a short run. That comes from PyTorch's momentum schedule and not from a bug.

### 13.2 Debugging techniques

If Nadam behaves unexpectedly compare against Adam with the same lr betas and seed. Then try a larger momentum_decay to see if the schedule explains the gap.

### 13.3 Monitoring

Monitor convergence speed and final validation performance when comparing Nadam against other optimizers.

### 13.4 Logging

Log the optimizer name lr betas momentum_decay and decoupled_weight_decay for every run.

### 13.5 Security

The optimizer has no special security risk. Its state is stored in checkpoints so protect checkpoints like any other model file.

### 13.6 Cost optimization

Nadam costs the same as Adam per step. The real cost is the extra runs needed to show that it helps.

---

## 14. Summary

### 14.1 Key takeaways

- Nadam is Adam with a Nesterov style look-ahead first moment.
- It keeps Adam's second moment and bias correction unchanged.
- It costs the same as Adam.

### 14.2 Important points to remember

- Treat it as an alternative to test and not a guaranteed improvement.
- PyTorch's momentum_decay warms the momentum up slowly so short runs may look worse.
- Use decoupled_weight_decay=True for AdamW style decay.

### 14.3 Quick revision

Nadam brings Nesterov's look-ahead momentum idea into Adam often converging slightly faster at a similar cost. The next lesson covers learning rate scheduling that adjusts the learning rate over the course of training on top of any of these optimizers.

