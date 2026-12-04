# Lion Optimizer

*AI Engineer › Fine-Tuning › Optimizers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/lion-optimizer

The previous lesson covered Adafactor which saves memory by factoring Adam's second moment. This lesson covers Lion. It saves memory in a different way: it drops the second moment completely and moves every weight by the same fixed amount in the direction given by the sign of its momentum.

![A gradient sign only feeding a simple sign-based update rule using less memory than Adam and often training faster](../images/lion-optimizer/1785864778366-900551033.png)

*This is exactly what Lion does: it uses only the sign of a momentum term for each update a simple rule that often trains faster while using less memory than Adam.*

---

## 1. Introduction

### 1.1 What is it?

Lion (EvoLved Sign Momentum) is an optimizer published by Google and UCLA researchers in 2023 in the paper "Symbolic Discovery of Optimization Algorithms" (Chen et al.). Its update has three lines. First it blends the old momentum m with the new gradient g: c = β1·m + (1 − β1)·g. Then it moves the weight by the sign of c: w = w − η·(sign(c) + λ·w). Finally it updates the momentum with a different blend: m = β2·m + (1 − β2)·g. The defaults are β1 = 0.9 and β2 = 0.99.

### 1.2 Why does it exist?

The researchers did not design Lion by hand. They ran an automated search over small programs built from basic math operations. The search kept programs that trained small models well and then simplified the winners. Lion was the clearest result. It came out simpler than Adam and it needs one state buffer instead of two.

### 1.3 Why should you learn it?

Lion is a real option in Hugging Face TrainingArguments (optim="lion_32bit" or "lion_8bit" through bitsandbytes) and in JAX's Optax. Its hyperparameters work very differently from AdamW's so you need to understand the sign update to tune it. It also shows a useful idea: the size of each step does not have to come from the gradient's size.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of an auto driver in Pune traffic. He does not compute exactly how far to move. Every few seconds he only decides go left or go right and moves one fixed nudge. To avoid reacting to every honk he goes by the general flow he has seen over the last few seconds which is his momentum. Lion works the same way. Each weight moves by exactly the learning rate each step. Only the direction changes and that direction comes from smoothed gradients.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a 1B parameter vision transformer for an Indian e-commerce catalogue. AdamW's two fp32 state buffers take 8 GB. Lion's single momentum buffer takes 4 GB. The saved memory fits a larger batch which is where Lion tends to do best. The team still runs a short AdamW versus Lion comparison because Lion's advantage depends on the task.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adafactor keeps Adam's adaptive scaling but compresses it. Lion removes the scaling and replaces it with the sign. Both ask the same question: how much of Adam's state is really needed?

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sign function | sign(x) returns +1 for positive x and −1 for negative x and 0 for zero. It keeps direction and throws away size |
| Momentum (m) | A running average of past gradients. Lion stores only this one buffer per parameter |
| β1 | Blend used to build the update direction c from m and g. Default 0.9 |
| β2 | Blend used to update the stored momentum. Default 0.99 so the memory is longer than the update blend |
| Decoupled weight decay (λ) | A pull towards zero applied as η·λ·w and kept separate from the gradient as in AdamW |
| Program search | An automated search over candidate update programs that keeps the ones that train models best |

### 3.2 Fundamental principles

Adam divides each gradient by its own running size so the update is roughly normalised. Lion goes further: after the sign every coordinate of the update is exactly +1 or −1. So every weight moves by exactly η each step. This has two effects. The update has a larger norm than Adam's for the same learning rate so Lion needs a smaller learning rate. Weight decay is multiplied by η so Lion needs a larger λ to get the same pull towards zero.

![Adam tracking detailed magnitude of past gradients compared with Lion using only the sign of a momentum term](../images/lion-optimizer/1785864780296-440423532.png)

*This comparison is exactly why Lion needs less memory than Adam since it discards magnitude information Adam would normally track.*

### 3.3 Important components

- The momentum buffer m which is Lion's only state and has the same shape as the parameter.
- The two blends β1 for the update and β2 for the stored momentum. Using two different values is one of the things the search discovered.
- The sign operation which makes every step the same size.
- Decoupled weight decay which works as in AdamW but usually needs a larger value.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute the gradient g for the mini-batch.
> - Blend it with the stored momentum: c = β1·m + (1 − β1)·g.
> - Take the sign of c so each coordinate becomes +1 or −1 or 0.
> - Update the weight: w = w − η·(sign(c) + λ·w).
> - Update the stored momentum: m = β2·m + (1 − β2)·g.

### 4.2 Internal processing

Notice the order. The update direction uses β1 = 0.9 which gives more weight to the current gradient. The stored momentum uses β2 = 0.99 which keeps a longer history. The current gradient therefore affects this step strongly while the history stays smooth. Because the momentum is used only through its sign the optimizer is also robust to occasional gradient spikes: a spike can flip a sign but cannot cause a huge step.

![A gradient updating momentum taking only the sign multiplying by learning rate applying a simple uniform-sized update](../images/lion-optimizer/1785864782085-610619192.png)

*This flow is exactly the surprisingly simple mechanism behind Lion discovered to work well despite its simplicity.*

### 4.3 Data flow

The search began from simple programs and mutated them over many generations. It measured how well each one trained small proxy models. Complex winners were then simplified by removing statements that did not help. The final Lion program was then checked on much larger models such as ViT and diffusion and language models to see whether it still worked.

![Lion found through automated program search not manually designed like earlier optimizers](../images/lion-optimizer/1785864783783-584438023.png)

*This is exactly what makes Lion notable: it was discovered by a search process rather than reasoned out by researchers directly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The training loop is unchanged: forward then loss then backward then optimizer.step(). Inside step Lion reads the gradient and the single momentum buffer and writes a sign based update. The learning rate scheduler and gradient clipping work as usual. Note that gradient clipping by norm has little effect on the step size because the sign already removes the gradient's size.

![A training loop with Lion chosen for simplicity and memory sign-based updates applied every step faster convergence with less memory](../images/lion-optimizer/1785864785985-333764000.png)

*This end-to-end view is exactly how Lion fits as a modern efficient alternative within a training loop's optimizer slot.*

### 5.2 Component interaction

- The next lesson covers optimizer states: the momentum and second moment buffers that make up a large part of training memory.
- Adafactor from the previous lesson is the other memory saving choice. It factors the second moment while Lion removes it.
- AdamW is the usual baseline. Lion's learning rate is typically 3 to 10 times smaller than AdamW's and its weight decay 3 to 10 times larger.

### 5.3 Scalability considerations

Lion stores one buffer per parameter while AdamW stores two. For a 7B model with fp32 state that is 28 GB for Lion against 56 GB for AdamW. bitsandbytes also offers an 8-bit Lion that shrinks the buffer to about 7 GB. The sign operation is also cheap so each step costs a little less compute.

### 5.4 Where it fits in production

Lion is used in some vision and diffusion training and in memory tight fine-tuning. The paper reports that it worked best with larger batch sizes. For language models the published comparisons show it roughly matching AdamW rather than clearly beating it. AdamW remains the default for most LLM fine-tuning and Lion is something to benchmark.

---

## 6. Examples

### 6.1 Beginner example

This NumPy version of one Lion step shows that the step size does not depend on the gradient size. The first weight gets tiny gradients and the second gets huge ones yet both move by exactly 0.1.

```python
import numpy as np


def lion_step(w, m, g, lr=0.1, beta1=0.9, beta2=0.99, wd=0.0):
    c = beta1 * m + (1 - beta1) * g
    w = w - lr * (np.sign(c) + wd * w)
    m = beta2 * m + (1 - beta2) * g
    return w, m


w = np.array([1.0, 1.0])
m = np.zeros(2)
for step, g in enumerate([np.array([0.001, 50.0]), np.array([0.002, 30.0]), np.array([-0.001, 10.0])], 1):
    w_new, m = lion_step(w, m, g)
    print(f"step {step}: grad={g.tolist()} change={(w_new - w).round(4).tolist()}")
    w = w_new
```

Output:

```text
step 1: grad=[0.001, 50.0] change=[-0.1, -0.1]
step 2: grad=[0.002, 30.0] change=[-0.1, -0.1]
step 3: grad=[-0.001, 10.0] change=[0.1, -0.1]
```

At step 3 the first weight's gradient turned slightly negative. The blend c = 0.9·m + 0.1·g became negative so the sign flipped and the weight moved up by 0.1. Adam would have scaled each step by the gradient history. Lion only cares about direction.

### 6.2 Intermediate example

Section 7 trains the same small classifier with AdamW and with Lion. Lion's learning rate is set three times smaller and its weight decay three times larger as the paper advises. Use this pattern when you compare the two on your own model: retune both instead of copying values.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Lion paper reports that Lion matched or beat AdamW on image classification with ViT and on diffusion models and on language modelling while using less memory. It also states that Lion was deployed in production in Google's search ads click through rate model. These are reported results from the authors. Later independent studies found Lion roughly on par with Adam for language models so always benchmark on your own task.

---

## 7. Code Implementation

### 7.1 Complete implementation

Below is a complete Lion optimizer written as a torch.optim.Optimizer subclass. It follows the update from the paper and is compared against AdamW on a small classification task. Each optimizer gets its own learning rate and weight decay.

```python
import torch
from torch import nn


class Lion(torch.optim.Optimizer):
    def __init__(self, params, lr=1e-4, betas=(0.9, 0.99), weight_decay=0.0):
        super().__init__(params, dict(lr=lr, betas=betas, weight_decay=weight_decay))

    @torch.no_grad()
    def step(self):
        for group in self.param_groups:
            beta1, beta2 = group["betas"]
            for p in group["params"]:
                if p.grad is None:
                    continue
                state = self.state[p]
                if not state:
                    state["exp_avg"] = torch.zeros_like(p)
                m = state["exp_avg"]
                p.mul_(1 - group["lr"] * group["weight_decay"])
                update = (beta1 * m + (1 - beta1) * p.grad).sign()
                p.add_(update, alpha=-group["lr"])
                m.mul_(beta2).add_(p.grad, alpha=1 - beta2)


def train(make_opt):
    torch.manual_seed(0)
    X = torch.randn(1024, 20)
    y = (X[:, :5].sum(dim=1) > 0).long()
    model = nn.Sequential(nn.Linear(20, 64), nn.ReLU(), nn.Linear(64, 2))
    opt = make_opt(model.parameters())
    loss_fn = nn.CrossEntropyLoss()
    for epoch in range(20):
        for i in range(0, 1024, 128):
            opt.zero_grad()
            loss = loss_fn(model(X[i:i + 128]), y[i:i + 128])
            loss.backward()
            opt.step()
    with torch.no_grad():
        acc = (model(X).argmax(dim=1) == y).float().mean().item()
    first = next(iter(opt.state.values()))
    return loss.item(), acc, [k for k in first if k != "step"]


adamw = train(lambda p: torch.optim.AdamW(p, lr=3e-3, weight_decay=0.01))
lion = train(lambda p: Lion(p, lr=1e-3, weight_decay=0.03))
print(f"AdamW lr=3e-3 wd=0.01: last loss {adamw[0]:.4f} accuracy {adamw[1]:.3f} state {adamw[2]}")
print(f"Lion  lr=1e-3 wd=0.03: last loss {lion[0]:.4f} accuracy {lion[1]:.3f} state {lion[2]}")
```

Output:

```text
AdamW lr=3e-3 wd=0.01: last loss 0.0631 accuracy 0.999 state ['exp_avg', 'exp_avg_sq']
Lion  lr=1e-3 wd=0.03: last loss 0.1655 accuracy 0.979 state ['exp_avg']
```

### 7.2 Code explanation

- The Lion class stores one tensor exp_avg per parameter. AdamW stores exp_avg and exp_avg_sq as the last column of the output shows.
- p.mul_(1 − lr·wd) applies decoupled weight decay before the sign update.
- update = (β1·m + (1 − β1)·g).sign() builds the direction. p.add_(update, alpha=−lr) moves every weight by exactly lr.
- m.mul_(β2).add_(g, alpha=1 − β2) updates the stored momentum after the step with the longer β2 blend.
- On this tiny task with small batches AdamW still wins. That is a useful reminder: Lion's gains in the paper were largest on big models with big batches.

### 7.3 Best coding practices

- For real training use a tested implementation such as bitsandbytes Lion through Hugging Face optim="lion_32bit" or optax.lion in JAX.
- Start with a learning rate 3 to 10 times smaller than your AdamW learning rate and a weight decay 3 to 10 times larger so that lr × wd stays similar.
- Keep warmup and a decay schedule. Lion is sensitive to the learning rate because every step is full size.
- Prefer batch sizes of 64 or more where Lion tends to work best.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: Lion and Lion8bit and PagedLion with Hugging Face names lion_32bit and lion_8bit and paged_lion_32bit and paged_lion_8bit.
- Optax: optax.lion(learning_rate, b1=0.9, b2=0.99, weight_decay).
- The authors' reference code in the google/automl GitHub repository.
- The lion-pytorch package by Phil Wang which is a small standalone PyTorch implementation.

### 8.2 Frameworks

Lion is not in core PyTorch's torch.optim so in PyTorch you take it from bitsandbytes or a small package or write it yourself as in section 7. In Hugging Face you switch to it with one TrainingArguments setting.

### 8.3 Tools

Weights & Biases or TensorBoard make it easy to overlay AdamW and Lion loss curves. torch.cuda.max_memory_allocated() confirms the halved optimizer state.

### 8.4 When to use each

Try Lion when optimizer memory matters and you train with large batches especially for vision transformers and diffusion models. Stay with AdamW when you follow a published LLM recipe or train with small batches. Use Adafactor when even one full buffer is too much.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Half the optimizer state of AdamW: one momentum buffer instead of two.
- A simple and cheap update with no square roots or divisions.
- Robust to gradient spikes because each step has a fixed size.
- Matched or beat AdamW in the paper on several vision and diffusion tasks especially with large batches.

### 9.2 Drawbacks

- Needs its own learning rate and weight decay. AdamW values cannot be copied.
- Gains shrink with small batches and for language models it is often only on par with AdamW.
- Fewer published recipes than AdamW so more tuning is on you.
- Not part of core PyTorch so it adds a dependency.

### 9.3 Trade-offs

Lion trades Adam's size aware updates for fixed size sign updates. You gain memory and simplicity and you pay with a tighter dependence on the learning rate and weight decay.

### 9.4 Common mistakes

- Reusing an AdamW learning rate such as 3e-4. With Lion that is usually too large and training diverges.
- Keeping AdamW's weight decay. Since decay is multiplied by the smaller learning rate the effective regularisation drops.
- Assuming Lion always beats AdamW without running a comparison on your own task.

---

## 10. Best Practices

### 10.1 Industry standards

The paper's guidance is the common starting point: learning rate 3 to 10 times smaller than AdamW and weight decay 3 to 10 times larger with β1 = 0.9 and β2 = 0.99. Some teams use β2 = 0.98 for extra stability.

### 10.2 Optimization techniques

Tune the learning rate first with a short sweep around AdamW lr ÷ 3 and AdamW lr ÷ 10. Then tune weight decay so that lr × wd is close to your AdamW value.

### 10.3 Performance recommendations

Run both optimizers for the same number of steps on a smaller model or a short slice of training and compare validation loss. Switch only if Lion is at least as good.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers with UCLA introduced Lion in 2023 and the paper states that it was deployed in Google's search ads click through rate model.

### 11.2 Hugging Face

Hugging Face Transformers lets you select Lion through TrainingArguments optim values such as lion_32bit and lion_8bit which use bitsandbytes.

### 11.3 bitsandbytes

The bitsandbytes library provides 32-bit and 8-bit and paged versions of Lion for GPU training.

### 11.4 JAX ecosystem

Google DeepMind's Optax library ships optax.lion for JAX training code.

### 11.5 Open source PyTorch

The lion-pytorch package and the authors' own reference code in the google/automl repository are widely used starting points.

### 11.6 Research comparisons

Independent work such as Zhao et al. 2024 "Deconstructing What Makes a Good Optimizer for Language Models" found Lion roughly on par with Adam for language models across scales. It did not find a clear win.

### 11.7 Production architecture

A typical production flow keeps AdamW as the baseline config and adds Lion as an alternative. A short comparison run decides which one goes into the long training job and both runs are logged.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an optimizer comparison bench. Train the same small model on a real dataset such as MNIST with SGD with momentum and AdamW and your own Lion and record loss and accuracy and optimizer memory for each.

### 12.2 Step-by-step implementation

1. Write the Lion class from section 7 and unit test it against a hand calculation on a two element tensor.
2. Train a small MLP or CNN on MNIST with SGD with momentum and AdamW and Lion for the same number of steps.
3. Run a small grid of learning rates for each optimizer and keep the best run per optimizer.
4. Record the number of state tensors and their total bytes from optimizer.state.
5. Repeat with batch sizes 32 and 256 and see whether Lion's relative result changes.

### 12.3 Production-ready approach

In production use a maintained implementation such as bitsandbytes Lion. Store learning rate and weight decay and betas in config and save the optimizer state in every checkpoint.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is copying AdamW's learning rate. The loss then spikes or becomes NaN in the first few hundred steps. Another is leaving weight decay at the AdamW value so the model overfits more than expected.

### 13.2 Debugging techniques

If the loss diverges cut the learning rate by 3. If training is stable but slow raise it a little. Watch the ratio of update size to weight size per layer: with Lion the update norm is fixed by lr so this ratio tells you if lr is too big for small weight layers.

### 13.3 Monitoring

Track training and validation loss and the learning rate and peak GPU memory. Compare against your AdamW baseline at the same step counts.

### 13.4 Logging

Log optimizer name and implementation version and lr and betas and weight decay and batch size for every run.

### 13.5 Security

Install optimizer packages such as bitsandbytes or lion-pytorch from trusted sources and pin their versions because they run code inside your training job.

### 13.6 Cost optimization

Halving optimizer state can let a run fit on fewer GPUs or use a larger batch. The cheaper update step also saves a small amount of compute per step.

---

## 14. Summary

### 14.1 Key takeaways

- Lion moves each weight by exactly η in the direction of sign(β1·m + (1 − β1)·g).
- It keeps one momentum buffer so it needs half of AdamW's optimizer memory.
- It was found by automated program search at Google.
- It needs a smaller learning rate and a larger weight decay than AdamW and works best with larger batches.

### 14.2 Important points to remember

- Start with lr 3 to 10 times smaller and weight decay 3 to 10 times larger than AdamW.
- Benchmark against AdamW before a long run since gains depend on the task.
- The next lesson covers optimizer states: the extra buffers optimizers keep and how much memory they use.

### 14.3 Quick revision

Lion uses the sign of a blended momentum so every weight moves by the same fixed step. It stores one buffer instead of AdamW's two and needs its own learning rate and weight decay. The next lesson covers optimizer states the extra memory optimizers track internally.

