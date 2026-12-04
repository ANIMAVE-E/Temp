# Adafactor

*AI Engineer › Fine-Tuning › Optimizers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/adafactor

The previous lessons covered Adam and AdamW. They adapt the step size of every weight but keep two extra values per weight and that state becomes huge for large models. This lesson covers Adafactor. It keeps Adam's idea of a per weight step size but stores it in a tiny compressed form.

![Adam-style optimizer state factorized to use far less memory enabling training of truly huge models](../images/adafactor/1785864689023-641047448.png)

*This is exactly what Adafactor does: it factorizes the optimizer state Adam normally stores using far less memory while still enabling effective training.*

---

## 1. Introduction

### 1.1 What is it?

Adafactor is an adaptive optimizer from Google (Shazeer and Stern 2018 "Adafactor: Adaptive Learning Rates with Sublinear Memory Cost"). Like Adam it divides each gradient by a running estimate of the gradient's size so every weight gets its own effective step. Unlike Adam it does not store that estimate for every weight. For a weight matrix with n rows and m columns it stores only n row statistics and m column statistics. It rebuilds the full n × m estimate from them when needed.

### 1.2 Why does it exist?

Adam stores a first moment (momentum) and a second moment (squared gradient average) for every parameter. In fp32 that is 8 extra bytes per parameter. A 7B model therefore needs 56 GB just for Adam state on top of 28 GB for fp32 weights. Adafactor was built to train large Transformers such as T5 on TPUs where this state did not fit. With its default settings it drops the momentum completely and factors the second moment so the optimizer state shrinks to almost nothing.

### 1.3 Why should you learn it?

You will meet Adafactor in T5 and Flan-T5 fine-tuning code and in Hugging Face TrainingArguments as optim="adafactor". You need to know its extra settings such as relative step size and update clipping because using it with Adam style defaults is a common source of bad runs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A kirana shop in Jaipur sells 200 items across 30 days. The owner could keep a full 200 × 30 table of daily sales: 6000 numbers. Instead she keeps the total sales of each item (200 numbers) and the total sales of each day (30 numbers). From these 230 numbers she can estimate any item on any day as item total × day total ÷ grand total. The estimate is not perfect for every cell but it captures which items sell a lot and which days are busy. Adafactor does exactly this with the squared gradients of a weight matrix.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a 3B parameter Flan-T5 model on Hindi customer support data using one 40 GB A100. Weights in bf16 take about 6 GB but full fp32 Adam state would add about 24 GB more. Switching to Adafactor cuts that optimizer state to a few megabytes for the weight matrices. The freed memory goes to longer input sequences and a larger batch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> SGD from the start of this module is light on memory but uses one learning rate for all weights. AdamW from the previous lesson adapts per weight but costs two full copies of the model in state. Adafactor sits in between: it keeps per weight adaptation through the factored second moment while keeping memory close to that of SGD.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Optimizer state | Extra tensors an optimizer keeps between steps such as Adam's first and second moments |
| Second moment (v) | A running average of squared gradients. Dividing by its square root gives each weight its own step size |
| Factored second moment | Storing only row sums R and column sums C of v for a matrix and rebuilding v ≈ R·Cᵀ / sum(R) |
| beta1 | Momentum coefficient. Adafactor's default is None meaning no first moment is stored |
| Decay rate | Adafactor's second moment decay grows with the step t as β2 = 1 − t^(−0.8) instead of a fixed 0.999 |
| Relative step size | Optional mode where the step is scaled by the RMS of the parameter itself so no learning rate needs to be given |
| Update clipping | The update is divided by max(1, RMS(update) / d) with d = 1 so one bad step cannot be huge |

### 3.2 Fundamental principles

Adam keeps a full tensor v of the same shape as each weight. Adafactor notices that for a weight matrix the squared gradients usually have strong row and column patterns: some output units and some input features always get bigger gradients. A rank one product of row and column totals captures most of that pattern. Vectors such as biases and LayerNorm weights are small so Adafactor keeps their full second moment.

![Adam storing a full state value per parameter compared with Adafactor storing a much smaller factored approximation](../images/adafactor/1785864691314-15872862.png)

*This comparison is exactly why Adafactor becomes especially valuable as model size grows into the billions of parameters.*

### 3.3 Important components

- Row statistics R: one value per row holding the running average of the sum of squared gradients in that row.
- Column statistics C: one value per column holding the same for that column.
- The rebuilt estimate v̂ = R·Cᵀ / sum(R) which is used exactly like Adam's v to scale the gradient.
- Update clipping and the increasing decay schedule which keep training stable without momentum.
- Optional relative step size and optional beta1 momentum which trade memory for stability.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute the gradient G of a weight matrix and square it element wise with a tiny ε1 = 1e-30 added.
> - Update the row statistic R with the row sums of G² and the column statistic C with the column sums using decay β2 = 1 − t^(−0.8).
> - Rebuild v̂ = R·Cᵀ / sum(R).
> - Compute the raw update U = G / √v̂.
> - Clip it: U = U / max(1, RMS(U) / d).
> - Choose the step size: either a given learning rate or the relative step max(ε2, RMS(W)) × min(1e-2, 1/√t).
> - Update the weight: W = W − step × U. If beta1 is set a momentum average of U is used instead.

### 4.2 Internal processing

For each parameter the optimizer checks its shape. If it has two or more dimensions it keeps factored row and column statistics. Otherwise it keeps a full second moment vector. The rebuilt v̂ has the right row totals and the right column totals but individual cells are only estimates. That is good enough because the second moment only sets the scale of each step. The direction still comes from the gradient itself.

![A gradient approximated using row and column statistics used to update weights needing far less memory than full Adam state](../images/adafactor/1785864693127-429749346.png)

*This flow is exactly how Adafactor achieves major memory savings while still providing useful optimizer behavior.*

### 4.3 Data flow

State size is the clearest way to see the gain. Adam on an n × m matrix stores 2·n·m values. Adafactor with beta1 = None stores n + m. For a 4096 × 4096 attention projection that is 33.5 million values against 8192. Adam's state grows with the number of parameters while Adafactor's grows only with the sum of the matrix sides which is why the paper calls it sublinear memory.

![Full state growing with total parameter count compared with factored state growing much slower with model size](../images/adafactor/1785864695078-420749307.png)

*This is exactly why Adafactor's memory advantage becomes more valuable as models grow larger.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The training loop calls loss.backward() and then optimizer.step() as usual. Inside the step Adafactor reads each gradient and updates its small row and column buffers. It rebuilds the scale and applies a clipped update in place. Nothing else in the loop changes so switching from AdamW is a one line change plus new hyperparameters.

![A very large model with Adafactor chosen to reduce optimizer memory training fitting within available hardware model trained successfully](../images/adafactor/1785864696732-666428886.png)

*This end-to-end view is exactly how Adafactor fits into the broader memory optimization strategy needed for very large models.*

### 5.2 Component interaction

- The next lesson covers Lion an optimizer found by automated program search at Google that keeps only a momentum buffer and uses the sign of the update.
- SGD from the start of this module is the other low memory choice. Adafactor keeps per weight adaptation that SGD lacks.
- VRAM management in the next module shows where optimizer state fits in the full GPU memory budget alongside weights and gradients and activations.
- 8-bit optimizers such as bitsandbytes AdamW 8bit are another way to shrink optimizer state. They quantise Adam's state instead of factoring it.

### 5.3 Scalability considerations

The saving grows with model size. For a 7B model full Adam state in fp32 is about 56 GB. Adafactor without momentum needs only a few megabytes for all the matrices plus full state for the small vectors. If you enable beta1 you add back one full momentum buffer of about 28 GB which is still half of Adam.

### 5.4 Where it fits in production

Google trained T5 with Adafactor and it is still the common choice for fine-tuning T5 and Flan-T5 models. Most open decoder LLMs such as Llama are trained and fine-tuned with AdamW. Teams reach for Adafactor when AdamW state does not fit or when following a T5 style recipe.

---

## 6. Examples

### 6.1 Beginner example

Compare how many state values Adam and Adafactor store for real weight shapes. 768 × 768 is a BERT base projection and 4096 × 11008 is a Llama 2 7B MLP projection.

```python
def adam_state_values(rows, cols):
    return 2 * rows * cols


def adafactor_state_values(rows, cols):
    return rows + cols


for rows, cols in [(768, 768), (4096, 4096), (4096, 11008)]:
    adam = adam_state_values(rows, cols)
    ada = adafactor_state_values(rows, cols)
    print(f"{rows}x{cols}: Adam {adam:,} values  Adafactor {ada:,} values  ratio {adam // ada:,}x")
```

Output:

```text
768x768: Adam 1,179,648 values  Adafactor 1,536 values  ratio 768x
4096x4096: Adam 33,554,432 values  Adafactor 8,192 values  ratio 4,096x
4096x11008: Adam 90,177,536 values  Adafactor 15,104 values  ratio 5,970x
```

### 6.2 Intermediate example

Now see the factoring itself. When the squared gradient pattern is a pure row scale times column scale the rebuild is exact. When it is noisy the rebuild still keeps every row total and column total but single cells are only approximate.

```python
import numpy as np


def factor(V):
    R = V.sum(axis=1)
    C = V.sum(axis=0)
    return R, C, np.outer(R, C) / R.sum()


rng = np.random.default_rng(0)
row_scale = rng.uniform(0.5, 2.0, size=4)
col_scale = rng.uniform(0.5, 2.0, size=6)

V_smooth = np.outer(row_scale ** 2, col_scale ** 2)
R, C, V_hat = factor(V_smooth)
print("full V stores", V_smooth.size, "values, R and C store", R.size + C.size)
print("smooth V rebuilt exactly:", np.allclose(V_hat, V_smooth))

grad = rng.normal(size=(4, 6)) * np.outer(row_scale, col_scale)
V_noisy = grad ** 2
R, C, V_hat = factor(V_noisy)
print("noisy V row sums kept:", np.allclose(V_hat.sum(axis=1), R))
print("noisy V column sums kept:", np.allclose(V_hat.sum(axis=0), C))
print(f"noisy V mean relative error: {np.abs(V_hat - V_noisy).mean() / V_noisy.mean():.2f}")
```

Output:

```text
full V stores 24 values, R and C store 10
smooth V rebuilt exactly: True
noisy V row sums kept: True
noisy V column sums kept: True
noisy V mean relative error: 0.53
```

In real training v is a running average over many steps so the noise is smoothed out and the true pattern is close to the smooth case.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The PaLM paper from Google (2022) trained a 540B model with Adafactor run without factorization. The authors note that this is effectively Adam with parameter scaling. It shows that Adafactor's other features such as update clipping and the step dependent decay are also used on their own. T5 pre-training used Adafactor with factorization and an inverse square root learning rate schedule.

---

## 7. Code Implementation

### 7.1 Complete implementation

This uses PyTorch's built-in torch.optim.Adafactor on a small two layer network and then prints the state stored for every parameter.

```python
import torch
from torch import nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(64, 256), nn.ReLU(), nn.Linear(256, 10))
X = torch.randn(512, 64)
y = torch.randint(0, 10, (512,))

optimizer = torch.optim.Adafactor(model.parameters(), lr=1e-2)
loss_fn = nn.CrossEntropyLoss()

for step in range(1, 101):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    if step in (1, 50, 100):
        print(f"step {step}: loss {loss.item():.4f}")

for name, p in model.named_parameters():
    state = optimizer.state[p]
    shapes = {k: tuple(v.shape) for k, v in state.items() if k != "step"}
    print(f"{name:10s} param {tuple(p.shape)} state {shapes}")
```

Output:

```text
step 1: loss 2.3370
step 50: loss 1.5732
step 100: loss 0.6795
0.weight   param (256, 64) state {'row_var': (256, 1), 'col_var': (1, 64)}
0.bias     param (256,) state {'variance': (256,)}
2.weight   param (10, 256) state {'row_var': (10, 1), 'col_var': (1, 256)}
2.bias     param (10,) state {'variance': (10,)}
```

### 7.2 Code explanation

- torch.optim.Adafactor takes lr=1e-2 by default. PyTorch uses it as the cap on the relative step size so it is not the same as an Adam learning rate.
- The training loop is identical to any other optimizer: zero_grad then backward then step.
- The loss falls on random labels because the network memorises them. The point here is that training works with tiny state.
- The weight 0.weight with 16384 values keeps only 256 + 64 = 320 state values in row_var and col_var.
- The biases are vectors so they keep a full variance tensor of the same size.

### 7.3 Best coding practices

- In Hugging Face use transformers.optimization.Adafactor. For T5 fine-tuning a common setting is Adafactor(params, lr=1e-3, scale_parameter=False, relative_step=False, warmup_init=False).
- If you keep relative_step=True you must pass lr=None because the optimizer computes its own step size.
- Do not copy Adam learning rates such as 2e-5 into Adafactor without testing. The effective scale is different.
- Keep gradient clipping in the Trainer at a sensible value even though Adafactor also clips its update.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.Adafactor(params, lr=0.01, beta2_decay=-0.8, eps=(None, 0.001), d=1.0, weight_decay=0.0).
- Hugging Face Transformers: transformers.optimization.Adafactor and TrainingArguments(optim="adafactor").
- JAX: optax.adafactor used in T5X and other JAX training stacks.
- The original implementation is in Google's Tensor2Tensor and Mesh TensorFlow libraries.

### 8.2 Frameworks

Google's T5X framework for JAX uses Adafactor as its standard optimizer for T5 models. In PyTorch you can use the built-in version or the Hugging Face version. The Hugging Face version exposes more of the paper's switches such as scale_parameter and relative_step and beta1.

### 8.3 Tools

torch.cuda.max_memory_allocated() and the PyTorch memory profiler let you confirm the saving. Run one step with AdamW and one with Adafactor and compare the peak memory.

### 8.4 When to use each

Use AdamW by default when its state fits. Use Adafactor for T5 family models and whenever AdamW state is the thing that does not fit. Compare it with 8-bit AdamW which saves memory in a different way and keeps Adam's exact behaviour more closely.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Optimizer state for weight matrices drops from 2·n·m to n + m values.
- Per weight adaptive step sizes are kept unlike SGD.
- Relative step size can remove the need to tune a learning rate.
- Update clipping and the increasing decay make it stable without momentum in many setups.

### 9.2 Drawbacks

- The factored second moment is an approximation so updates are less precise than Adam's.
- Without beta1 there is no momentum and some models train less smoothly. Adding beta1 adds back a full buffer.
- It has more switches than AdamW and wrong combinations such as relative_step=True with a fixed lr cause errors or poor runs.
- For decoder LLMs AdamW is better studied and most published recipes use it.

### 9.3 Trade-offs

Adafactor trades some precision in the second moment estimate and the comfort of well known AdamW recipes for a very large cut in optimizer memory.

### 9.4 Common mistakes

- Passing an Adam learning rate while relative_step=True is still on. The Hugging Face version raises an error when lr is set with relative_step=True.
- Using Adafactor on a small model that fits fine with AdamW and then spending time tuning it for no memory gain.
- Forgetting that the default beta1=None means no momentum and then wondering why training is noisier than with Adam.

---

## 10. Best Practices

### 10.1 Industry standards

The common T5 fine-tuning practice in the Hugging Face community is Adafactor with a constant learning rate of 1e-3 and relative_step=False and scale_parameter=False. For pre-training the paper's defaults with relative step size and warmup are used.

### 10.2 Optimization techniques

Run in bf16 for weights and activations while the small Adafactor statistics stay in fp32. Turn on beta1 = 0.9 only if training is unstable and you can afford the extra buffer.

### 10.3 Performance recommendations

Before a long run train for a few hundred steps with AdamW and with Adafactor on a smaller model of the same family and compare loss curves. If Adafactor's curve is close keep it for the big run.

---

## 11. Real Company Usage

### 11.1 Google

Google Research introduced Adafactor in 2018 and used it to train T5 whose paper describes pre-training with Adafactor and an inverse square root schedule.

### 11.2 Google PaLM

The PaLM paper reports using Adafactor without factorization for its 540B model which the authors describe as effectively Adam with parameter scaling.

### 11.3 PyTorch

Recent PyTorch releases include torch.optim.Adafactor in the core library next to SGD and AdamW.

### 11.4 Hugging Face

Hugging Face Transformers ships an Adafactor class and lets you pick it with optim="adafactor" in TrainingArguments. Its documentation gives the T5 fine-tuning settings shown in section 7.3.

### 11.5 JAX ecosystem

Optax provides optax.adafactor and Google's T5X framework uses Adafactor as its standard optimizer.

### 11.6 Research comparisons

A 2024 study from Harvard (Zhao et al. "Deconstructing What Makes a Good Optimizer for Language Models") found that Adam and Adafactor and Lion reach similar results across a range of language model sizes while plain SGD falls behind.

### 11.7 Production architecture

A practical setup keeps the optimizer as a config value. The default is AdamW. A memory check before training estimates weights plus gradients plus optimizer state plus activations and switches to Adafactor or 8-bit AdamW if the total does not fit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an optimizer memory calculator. Given a model from Hugging Face it walks over every parameter and reports the state size for SGD with momentum and AdamW and Adafactor with and without beta1.

### 12.2 Step-by-step implementation

1. Load a small model such as t5-small with AutoModelForSeq2SeqLM and loop over model.named_parameters().
2. For each parameter compute numel for AdamW state (2 × numel) and for Adafactor (rows + columns for matrices and numel for vectors).
3. Sum the totals and convert to megabytes assuming fp32 state.
4. Create real torch.optim.AdamW and torch.optim.Adafactor optimizers and run one step on random input to check your counts against the real optimizer.state tensors.
5. Repeat for a larger model and plot how the ratio grows with size.

### 12.3 Production-ready approach

In production pick Adafactor through config, log its full settings and save optimizer.state_dict() in every checkpoint. Run a short comparison against AdamW before any long run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is setting lr together with relative_step=True in the Hugging Face class which raises a ValueError. Another is a loss that jumps early in training because warmup was dropped when switching from AdamW.

### 13.2 Debugging techniques

If training is unstable add warmup or set beta1 = 0.9 or lower the learning rate. Compare the RMS of updates per layer against an AdamW run. Very different values point to a learning rate scale problem.

### 13.3 Monitoring

Track training loss and peak GPU memory with torch.cuda.max_memory_allocated(). Both should be checked after the switch so you know the saving is real and the loss curve is healthy.

### 13.4 Logging

Log the optimizer class and lr and relative_step and scale_parameter and beta1 and clip_threshold and decay_rate for every run.

### 13.5 Security

Load optimizer checkpoints only from trusted storage and with torch.load(weights_only=True) so a tampered checkpoint cannot run code.

### 13.6 Cost optimization

Dropping Adam state for a 7B model saves about 56 GB of fp32 memory which can move a job from two GPUs to one or allow a much larger batch.

---

## 14. Summary

### 14.1 Key takeaways

- Adafactor keeps per weight adaptive steps like Adam but factors the second moment of each matrix into row and column statistics.
- State for an n × m matrix drops from 2·n·m values to n + m when beta1 is off.
- Update clipping and an increasing decay rate keep it stable without momentum.
- It is standard for T5 models while AdamW stays the default for most decoder LLMs.

### 14.2 Important points to remember

- With relative_step=True pass lr=None. For fixed learning rates turn relative_step and scale_parameter off.
- Default beta1=None means no momentum.
- The next lesson covers Lion an optimizer found by program search that keeps only momentum and uses the sign of the update.

### 14.3 Quick revision

Adafactor stores row and column statistics instead of a full second moment so its state is tiny compared with Adam's. It adds update clipping and optional relative step sizes for stability. It is the standard optimizer for T5 and a strong choice when AdamW state does not fit. The next lesson covers Lion an optimizer found by program search that keeps only momentum.

