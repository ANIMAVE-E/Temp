# Weight Decay

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/weight-decay

The previous lesson covered label smoothing that softens target labels to reduce overconfidence. Weight decay returns to controlling weight magnitude but applies the idea directly inside the optimizer update rather than through the loss function.

![Model weights shrunk slightly on every update preventing them from growing too large](../images/weight-decay/1785843149656-445260239.png)

*This is exactly what weight decay does: it gently shrinks weights every step keeping the model from relying on excessively large values.*

---

## 1. Introduction

### 1.1 What is it?

Weight decay shrinks a model's weights by a small amount at every optimizer update step applied directly during optimization rather than through an added loss term.

### 1.2 Why does it exist?

Weight decay exists as a cleaner more direct way to achieve the same shrinking effect as L2 regularization covered earlier in this module especially when combined with adaptive optimizers.

### 1.3 Why should you learn it?

Weight decay is the setting behind AdamW from Module 5 Backpropagation & Optimization. Understanding it explains exactly why AdamW behaves differently from plain Adam with an L2 penalty and why almost every modern transformer is trained with AdamW.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Trimming a plant's branches a little at every watering keeps it a manageable size continuously rather than letting it grow unchecked and cutting it back drastically later. Weight decay applies this same small continuous trim to a model's weights at every single update.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team using Adam with an added L2 penalty term notices the regularization does not behave quite as expected. Weight decay applied directly in the optimizer fixes exactly this kind of mismatch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding weight decay specifically it is easy to assume L2 regularization and weight decay always behave identically that is not true for adaptive optimizers like Adam.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Weight decay | Shrinking weights directly during the optimizer update step |
| L2 regularization | Adding a squared-weight penalty to the loss function covered earlier in this module |
| Decoupled weight decay | Applying weight decay separately from the gradient-based update as AdamW does |

### 3.2 Fundamental principles

Weight decay multiplies each weight by a value slightly less than one at every update step directly shrinking it. In PyTorch AdamW the rule is w ← w − lr × λ × w and then the normal Adam step is applied. With lr = 0.001 and λ = 0.1 every weight is multiplied by 0.9999 at every step.

For plain SGD this is exactly the same as L2 regularization with strength λ/2 as the previous L2 lesson showed. The difference appears with adaptive optimizers such as Adam which divide every gradient by a running size estimate. An L2 term added to the gradient gets divided too so weights with large noisy gradients are barely decayed. Decoupled weight decay skips that division and shrinks every weight by the same fraction.

![An L2 penalty added to the loss before backpropagation weight decay applied directly during the optimizer update both reaching the same end result applied differently](../images/weight-decay/1785762932882-330018961.png)

*For plain gradient descent these two approaches are mathematically equivalent but they can differ for adaptive optimizers.*

### 3.3 Important components

- The decay rate a hyperparameter controlling how much weights shrink at each step.
- The optimizer update step from Module 5 Backpropagation & Optimization where weight decay is applied.
- The distinction between coupled and decoupled weight decay central to the difference between Adam and AdamW.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute the gradient of the data loss with backpropagation as usual.
> - Shrink every decayed weight: w ← w − lr × λ × w.
> - Apply the normal optimizer step (for AdamW the Adam update with its moment estimates) using only the data gradient.
> - Repeat at every training step. Biases and normalization parameters are usually left out of the decay.

### 4.2 Internal processing

Internally weight decay is implemented as a direct multiplication or subtraction applied to the weights separate from the main gradient calculation.

### 4.3 Data flow

The current weight values flow directly into the decay calculation that then combines with the gradient-based update at the final weight update step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Plain Adam mixes weight decay into its adaptive averages that can weaken the intended regularization effect. AdamW keeps weight decay completely separate restoring correct direct weight decay behavior.

![Plain Adam mixing weight decay into adaptive averages AdamW keeping weight decay completely separate resulting in correct direct weight decay behavior](../images/weight-decay/1785762934283-633435744.png)

*This distinction is the motivation behind AdamW from Module 5 Backpropagation & Optimization.*

### 5.2 Component interaction

- Weight decay is mathematically the same as L2 regularization for plain SGD but the two differ with adaptive optimizers.
- It is the exact mechanism that AdamW from Module 5 Backpropagation & Optimization fixed compared to plain Adam.
- Gradient clipping covered next controls a different quantity: gradient size rather than weight size.

### 5.3 Scalability considerations

Weight decay adds negligible computational cost since it only requires a simple multiplication applied to each weight at every step.

### 5.4 Where it fits in production

Weight decay especially through AdamW is a standard setting in most production deep learning training pipelines.

---

## 6. Examples

### 6.1 Beginner example

Weight decay on its own with no data gradient at all. Each step multiplies the weights by 1 − lr × λ.

```python
import torch

w = torch.tensor([4.0, -2.0, 0.5])
lr, weight_decay = 0.1, 0.01
for step in range(1, 4):
    w = w - lr * weight_decay * w
    print(f"step {step}:", [round(v, 4) for v in w.tolist()])
print("shrink factor per step:", 1 - lr * weight_decay)
```

```text
step 1: [3.996, -1.998, 0.4995]
step 2: [3.992, -1.996, 0.499]
step 3: [3.988, -1.994, 0.4985]
shrink factor per step: 0.999
```

Every weight loses the same 0.1 percent per step whatever its sign or size. Over thousands of steps this adds up and keeps weights from drifting to large values unless the data keeps pushing them there.

### 6.2 Intermediate example

Two weights start at 10. Weight one gets a large gradient that flips sign every step (pure noise). Weight two gets no gradient. Both optimizers use lr = 0.01 and weight_decay = 0.1 for 100 steps. torch.optim.Adam adds λ × w to the gradient (coupled L2) while torch.optim.AdamW decays the weight directly.

```python
import torch

def train(optimizer_cls, steps=100):
    w = torch.nn.Parameter(torch.tensor([10.0, 10.0]))
    opt = optimizer_cls([w], lr=0.01, weight_decay=0.1)
    for step in range(steps):
        noisy = 100.0 if step % 2 == 0 else -100.0
        w.grad = torch.tensor([noisy, 0.0])
        opt.step()
    return [round(v, 3) for v in w.detach().tolist()]

print("Start                 : [10.0, 10.0]")
print("Adam with weight_decay:", train(torch.optim.Adam))
print("AdamW                 :", train(torch.optim.AdamW))
```

```text
Start                 : [10.0, 10.0]
Adam with weight_decay: [9.973, 9.017]
AdamW                 : [9.032, 9.048]
```

With Adam the noisy weight barely shrinks (10 to 9.973) because Adam divides its tiny decay term by the large running gradient size. The quiet weight shrinks a lot. So the regularization strength depends on gradient noise which is not what we asked for. With AdamW both weights shrink to about 9.04 which matches 10 × 0.999 to the power 100 = 9.048. This is the finding of Loshchilov and Hutter's Decoupled Weight Decay Regularization paper.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GPT-3 and the LLaMA models were trained with AdamW and a weight decay of 0.1. BERT used 0.01. Fine tuning scripts usually start between 0.01 and 0.1 and skip biases and LayerNorm weights.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example in the style used for real models. Weight matrices get decay while biases and LayerNorm parameters (all one dimensional) do not. The model is trained with three decay values.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 10)
y = 3 * X[:, :1] - 2 * X[:, 1:2] + 0.1 * torch.randn(200, 1)

def build_optimizer(model, weight_decay):
    decay, no_decay = [], []
    for name, param in model.named_parameters():
        if param.ndim < 2:
            no_decay.append(param)
        else:
            decay.append(param)
    return torch.optim.AdamW([
        {"params": decay, "weight_decay": weight_decay},
        {"params": no_decay, "weight_decay": 0.0},
    ], lr=0.01)

def train(weight_decay):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(10, 64), nn.LayerNorm(64), nn.ReLU(), nn.Linear(64, 1))
    optimizer = build_optimizer(model, weight_decay)
    loss_fn = nn.MSELoss()
    for epoch in range(300):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
    weight_norm = sum(p.norm() ** 2 for p in model.parameters() if p.ndim >= 2) ** 0.5
    return loss.item(), weight_norm.item()

for wd in [0.0, 0.1, 1.0]:
    loss, norm = train(wd)
    print(f"weight_decay={wd}: train loss {loss:.4f}  weight norm {norm:.2f}")
```

```text
weight_decay=0.0: train loss 0.0022  weight norm 4.99
weight_decay=0.1: train loss 0.0025  weight norm 3.89
weight_decay=1.0: train loss 0.0173  weight norm 1.32
```

### 7.2 Code explanation

- Parameters with fewer than two dimensions are biases and normalization scales. Decaying them only hurts so they go into a group with weight_decay 0.0.
- AdamW applies decoupled decay so the weight norm falls steadily as weight_decay grows from 0 to 0.1 to 1.0.
- Training loss rises a little at 1.0. Too much decay starts to fight the data which is the underfitting side of the trade off.
- PyTorch AdamW already defaults to weight_decay=0.01 so pass the value you want explicitly.

### 7.3 Best coding practices

- Prefer AdamW over Adam whenever weight decay is part of the training setup.
- Exclude biases and normalization parameters from decay.
- Tune weight decay together with the learning rate because the actual shrink per step is lr × λ.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.AdamW applies decoupled decay. torch.optim.Adam(weight_decay=...) adds an L2 term to the gradient instead. torch.optim.SGD(weight_decay=...) is L2 which equals decay for SGD.
- Keras: keras.optimizers.AdamW and a weight_decay argument on other optimizers.
- Hugging Face Transformers: the Trainer uses AdamW and its weight_decay setting skips bias and LayerNorm weights.

### 8.2 Frameworks

Most major frameworks provide weight decay as a standard optimizer parameter though its exact behavior depends on which optimizer it is paired with.

### 8.3 Tools

Hyperparameter tuning tools commonly treat weight decay as a tunable value alongside learning rate.

### 8.4 When to use each

Use AdamW with decoupled weight decay for Adam style optimizers. For plain SGD with momentum the built in weight_decay argument is fine because there L2 and decay are the same thing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a clean direct way to control weight magnitude during training.
- Behaves correctly and predictably when properly decoupled as in AdamW.

### 9.2 Drawbacks

- Can behave unexpectedly if mixed incorrectly with adaptive optimizers as plain Adam demonstrates.
- Still requires tuning the decay strength appropriately for the task.

### 9.3 Trade-offs

Weight decay trades a small amount of extra configuration awareness knowing which optimizer it pairs correctly with for reliable predictable regularization behavior.

### 9.4 Common mistakes

- Assuming weight decay behaves identically across all optimizers when adaptive optimizers like Adam require the decoupled version.
- Setting the decay value too high causing the model to underfit.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice pairs weight decay with AdamW rather than plain Adam. Common values are 0.1 for large language model pretraining and 0.01 to 0.1 for fine tuning.

### 10.2 Optimization techniques

Tune the weight decay value alongside learning rate since the two interact during training.

### 10.3 Performance recommendations

Default to AdamW with a modest weight decay value for most modern deep learning training setups.

---

## 11. Real Company Usage

### 11.1 OpenAI

The GPT-3 paper (2020) reports training with Adam style updates and a weight decay of 0.1 as a small amount of regularization.

### 11.2 Meta

The LLaMA paper (2023) trained with AdamW and a weight decay of 0.1 along with gradient clipping at 1.0.

### 11.3 Google

BERT (2018) used a weight decay of 0.01. Its released optimizer applied the decay outside the Adam update and the code comments warn that adding w² to the loss is not the correct way to do it with Adam.

### 11.4 Hugging Face

The Hugging Face Trainer exposes weight_decay as a training argument and excludes bias and LayerNorm parameters from decay by default.

### 11.5 University of Freiburg

Ilya Loshchilov and Frank Hutter published Decoupled Weight Decay Regularization (ICLR 2019) which introduced AdamW and showed why L2 and weight decay differ for Adam.

### 11.6 Production architecture

In production training configs weight decay sits next to the learning rate and its schedule. It is logged per run and tuned with the learning rate.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare plain Adam with an added L2 penalty against AdamW with equivalent weight decay on the same task.

### 12.2 Step-by-step implementation

1. Train a model using plain Adam with a manually added L2 penalty term.
2. Train an identical model using AdamW with the same effective weight decay value.
3. Compare the final weight magnitudes and validation performance between the two.
4. Discuss whether AdamW showed a stronger more correct regularization effect.

### 12.3 Production-ready approach

A production-ready approach uses AdamW with a tuned weight decay value as the standard default for most training setups.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is switching from SGD to Adam and keeping weight_decay with torch.optim.Adam expecting decoupled decay. Another is decaying LayerNorm and bias parameters which can hurt fine tuning results.

### 13.2 Debugging techniques

If regularization seems weaker than expected check whether the optimizer is plain Adam rather than AdamW.

### 13.3 Monitoring

Monitor weight magnitude over training to confirm weight decay is shrinking weights as expected.

### 13.4 Logging

Log the optimizer type and weight decay value used for every training run.

### 13.5 Security

Weight decay has no special security risk. Note that it slowly erases weights that get no gradient such as rarely seen token embeddings so rare inputs can behave less predictably after long training.

### 13.6 Cost optimization

Weight decay adds no meaningful extra computational cost while helping avoid the wasted cost of retraining an overfit model.

---

## 14. Summary

### 14.1 Key takeaways

- Weight decay shrinks weights directly during the optimizer update step.
- It is closely related to L2 regularization but can behave differently with adaptive optimizers.
- AdamW applies weight decay correctly unlike plain Adam.

### 14.2 Important points to remember

- Pair weight decay with AdamW rather than plain Adam for correct behavior.
- Tune the decay value alongside learning rate.
- The next lesson covers gradient clipping that controls gradient magnitude instead of weight magnitude.

### 14.3 Quick revision

Weight decay shrinks weights directly during optimization closely related to L2 regularization but requiring correct decoupled handling in adaptive optimizers like AdamW. The next lesson covers gradient clipping that controls gradient magnitude rather than weight magnitude during training.

