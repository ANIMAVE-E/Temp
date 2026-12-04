# AdamW

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/adamw

The previous lesson covered Adam the default optimizer for most deep learning training. Adam has one weak spot. Its weight_decay setting does not do what most people expect. AdamW fixes this with a one line change and is now the standard for transformers and large language models.

![The Adam update with weight decay applied separately decoupled for better generalization](../images/adamw/1785843045990-917739947.png)

*This is exactly what AdamW does: it applies weight decay decoupled from the main update improving generalization over plain Adam.*

---

## 1. Introduction

### 1.1 What is it?

AdamW is Adam with decoupled weight decay. It was proposed by Ilya Loshchilov and Frank Hutter in the paper Decoupled Weight Decay Regularization (2017 and ICLR 2019). Instead of adding the decay term to the gradient it shrinks the weights directly in a separate step. Adam's adaptive scaling then never touches the decay.

### 1.2 Why does it exist?

Weight decay pulls weights toward zero to reduce overfitting. In plain SGD adding an L2 penalty to the loss and shrinking the weights directly are the same thing. In Adam they are not. Adam divides everything in the gradient by √v̂ including the L2 term. Weights with large gradients get almost no decay and weights with tiny gradients get a decay that no longer depends on λ. AdamW exists to make weight decay behave the same for every weight again.

### 1.3 Why should you learn it?

AdamW is the optimizer used to train most modern transformers including BERT style models and open large language models such as Llama. Hugging Face's Trainer uses AdamW by default. Every fine-tuning script you write will likely use it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a salary where 10 percent goes to savings every month before you spend anything. Your savings then grow at a steady known rate. Now imagine the savings are instead mixed into your spending budget and cut whenever spending is high. You would save far less than you planned in costly months. Plain Adam mixes weight decay into the gradient like this. AdamW takes the decay out first and keeps it separate.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team using weight decay to prevent overfitting notices that plain Adam does not seem to apply this regularization as strongly as expected. AdamW is specifically designed to fix exactly this weakened regularization effect.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without AdamW teams combining Adam with weight decay regularization would unknowingly get a weaker regularization effect than intended.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Weight decay λ | A regularisation strength that pulls every weight a little toward zero at each step |
| L2 regularisation | Adding λ·w to the gradient (from a λ/2·w² penalty in the loss). This is what Adam's weight_decay does |
| Coupled weight decay | Decay that passes through Adam's m and v so it gets divided by √v̂ |
| Decoupled weight decay | AdamW's approach. Shrink w by η·λ·w directly and keep it out of m and v |
| No-decay parameters | Biases and normalisation weights that are usually excluded from weight decay |

### 3.2 Fundamental principles

AdamW applies weight decay directly to the weights themselves completely separate from Adam's adaptive gradient calculations avoiding the unintended interaction that plain Adam suffers from.

In formulas Adam with L2 uses g ← g + λ·w and then the normal Adam update w ← w − η·m̂ / (√v̂ + ε). AdamW leaves g alone and does w ← w − η·λ·w followed by the normal Adam update. In the first case the λ·w term is divided by √v̂. In the second case every weight shrinks by the same fraction η·λ per step.

![Plain Adam mixing weight decay into the adaptive averages this accidentally weakening the regularization effect and AdamW keeping weight decay completely separate](../images/adamw/1785760549514-543435359.png)

*This subtle but important fix is the entire distinguishing feature of AdamW compared to plain Adam.*

### 3.3 Important components

- Weight decay the regularization technique being correctly applied.
- The adaptive gradient update still calculated using Adam's standard formula.
- The clean separation between these two avoiding unintended interaction.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the standard Adam gradient-based update as usual.
> - Separately calculate a small weight decay adjustment based directly on the current weight values.
> - Apply both the gradient-based update and the weight decay adjustment to the weights.
> - Keep these two adjustments entirely separate never mixing them together.

### 4.2 Internal processing

PyTorch's AdamW first multiplies every weight by (1 − η·λ) and then applies the usual Adam update with m and v computed from the loss gradient only. Because the decay is multiplied by η it also follows any learning rate schedule. torch.optim.Adam now also accepts decoupled_weight_decay=True which gives the same behaviour as AdamW.

### 4.3 Data flow

Gradients flow through the standard Adam update calculation while weight decay flows through a completely separate path directly onto the weight values with both combined only at the final update step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The gradient-based update is handled by Adam as usual while weight decay is applied directly and separately to the weights ensuring both are applied cleanly without interfering with each other.

![The gradient-based update being handled by Adam as usual weight decay being applied directly and separately to weights and both applied cleanly without interfering with each other](../images/adamw/1785760551296-157732554.png)

*This clean deliberate separation is exactly what makes AdamW's regularization behave as originally intended.*

### 5.2 Component interaction

- AdamW fixes how Adam from the previous lesson applies weight decay.
- Weight decay is a regularisation method like the L2 penalty you met in earlier regularisation lessons.
- Nadam covered next changes a different part of Adam by adding Nesterov's look-ahead to the first moment.

### 5.3 Scalability considerations

AdamW stores the same two values per weight as Adam. It has the same memory cost and the decay step adds almost no compute.

### 5.4 Where it fits in production

AdamW is the standard optimizer for transformer training and fine-tuning. Typical settings for large language models are β2 = 0.95 and weight decay 0.1 with a warmup and cosine schedule covered in the next two lessons.

---

## 6. Examples

### 6.1 Beginner example

The clearest way to see the bug is a weight whose loss gradient is zero. Only weight decay acts on it. We run 100 steps at lr=0.01 with two decay values for Adam and for AdamW.

```python
import torch

def decay_only(optimizer_cls, weight_decay, steps=100):
    w = torch.tensor([1.0], requires_grad=True)
    opt = optimizer_cls([w], lr=0.01, weight_decay=weight_decay)
    for _ in range(steps):
        opt.zero_grad()
        loss = 0 * w.sum()
        loss.backward()
        opt.step()
    return w.item()

for wd in (0.01, 0.1):
    adam_w = decay_only(torch.optim.Adam, wd)
    adamw_w = decay_only(torch.optim.AdamW, wd)
    print(f"weight_decay={wd:<5}  Adam + L2 -> {adam_w:.4f}   AdamW -> {adamw_w:.4f}")
```

```text
weight_decay=0.01   Adam + L2 -> 0.2244   AdamW -> 0.9900
weight_decay=0.1    Adam + L2 -> 0.2244   AdamW -> 0.9048
```

With Adam the weight ends at 0.2244 for both λ = 0.01 and λ = 0.1. Changing λ tenfold changed nothing because Adam normalised the λ·w gradient to a step of about η. With AdamW the weight shrinks by exactly (1 − η·λ) per step: 0.99 for λ = 0.01 and 0.9048 for λ = 0.1. The decay strength is now controlled by λ as intended.

### 6.2 Intermediate example

In real models we usually do not decay every parameter. Biases and LayerNorm weights are left out because shrinking them does not help generalisation. Here is the common minGPT style setup with two parameter groups.

```python
import torch
import torch.nn as nn

model = nn.Sequential(
    nn.Embedding(1000, 64),
    nn.LayerNorm(64),
    nn.Linear(64, 256),
    nn.GELU(),
    nn.Linear(256, 64),
)

decay, no_decay = [], []
for module in model.modules():
    if isinstance(module, nn.Linear):
        decay.append(module.weight)
        no_decay.append(module.bias)
    elif isinstance(module, (nn.LayerNorm, nn.Embedding)):
        no_decay.extend(module.parameters())

optimizer = torch.optim.AdamW(
    [
        {"params": decay, "weight_decay": 0.1},
        {"params": no_decay, "weight_decay": 0.0},
    ],
    lr=3e-4,
    betas=(0.9, 0.95),
)

for group in optimizer.param_groups:
    count = sum(p.numel() for p in group["params"])
    print(f"weight_decay={group['weight_decay']}  tensors={len(group['params'])}  values={count}")
```

```text
weight_decay=0.1  tensors=2  values=32768
weight_decay=0.0  tensors=5  values=64448
```

Only the two Linear weight matrices are decayed. The embedding LayerNorm and biases go into the group with weight_decay 0. Practice varies: some codebases such as nanoGPT also decay embedding matrices. Whatever you choose make it explicit with parameter groups.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 2 paper (2023) trained all models with AdamW using β1 = 0.9 β2 = 0.95 ε = 1e-5 and weight decay 0.1. It used 2000 warmup steps a cosine schedule down to 10 percent of the peak rate and gradient clipping at 1.0. Many open models since then use very similar settings.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch example on a seeded dataset with known true weights. It uses AdamW with a small weight decay.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.AdamW(model.parameters(), lr=0.05, weight_decay=0.01)
loss_fn = nn.MSELoss()

for epoch in range(300):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()

print(f"Final loss with AdamW: {loss.item():.4f}")
print("Learned weights:", [round(v, 3) for v in model.weight.squeeze().tolist()])
```

```text
Final loss with AdamW: 0.0114
Learned weights: [2.004, -1.001, 0.501, 2.973]
```

### 7.2 Code explanation

- torch.optim.AdamW applies decay as w ← w − lr·weight_decay·w before the Adam step.
- PyTorch's AdamW default weight_decay is 0.01. Adam's default is 0 so passing the same number to both gives different results.
- The fourth weight ends at 2.973 instead of 3. That small pull toward zero is the weight decay at work.
- The loss is 0.0114 which is still very close to the noise level of about 0.011.

### 7.3 Best coding practices

- Use torch.optim.AdamW and not Adam with weight_decay when you want regularisation.
- Put biases and normalisation weights in a separate group with weight_decay=0.
- Tune λ again when switching from Adam. Good values for AdamW are usually much larger such as 0.01 to 0.1.
- Do not import AdamW from transformers. That old class has been removed. Use torch.optim.AdamW.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.AdamW(params lr=0.001 betas=(0.9 0.999) eps=1e-8 weight_decay=0.01).
- Keras: keras.optimizers.AdamW with its own weight_decay argument.
- JAX: optax.adamw with an optional mask to skip parameters.
- Hugging Face Trainer: the optim argument selects an AdamW implementation by default. In recent versions it is adamw_torch_fused.

### 8.2 Frameworks

All major frameworks have a dedicated AdamW. Fused GPU versions in PyTorch run the whole update in one kernel and are noticeably faster for large models.

### 8.3 Tools

Plot the norm of the weights during training next to the loss. With AdamW the weight norm should stay controlled as λ increases.

### 8.4 When to use each

Use AdamW whenever you want weight decay with an Adam-style optimizer. This covers almost all transformer training and fine-tuning. Use plain Adam only when you use no weight decay at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Correctly applies weight decay regularization unlike plain Adam.
- Adds essentially no extra computational or memory cost compared to plain Adam.

### 9.2 Drawbacks

- Shares Adam's memory cost of two extra values per weight.
- λ values from Adam or SGD do not carry over and must be retuned.
- Choosing which parameters to exclude from decay is left to you.

### 9.3 Trade-offs

AdamW gives weight decay that behaves as designed at no extra cost. The only price is retuning λ and deciding which parameters to exclude. It is a clear upgrade over Adam whenever weight decay is used.

### 9.4 Common mistakes

- Using Adam with weight_decay and thinking it is the same as AdamW.
- Copying a weight decay value tuned for Adam into AdamW without retuning.
- Applying decay to biases and LayerNorm weights by accident.
- Importing the removed transformers.AdamW class from old tutorials.

---

## 10. Best Practices

### 10.1 Industry standards

Use AdamW rather than plain Adam whenever weight decay regularization is part of the training setup that is the modern standard practice.

### 10.2 Optimization techniques

Tune weight decay on validation data. For transformers 0.01 to 0.1 is a common range. Decay interacts with the learning rate because PyTorch multiplies them.

### 10.3 Performance recommendations

Default to AdamW for transformer-based architectures following well-established widely adopted industry practice.

---

## 11. Real Company Usage

### 11.1 Loshchilov and Hutter 2017

The paper Decoupled Weight Decay Regularization showed that L2 and weight decay differ for Adam. It showed decoupling improved Adam's generalisation on image classification and made λ easier to tune.

### 11.2 Meta Llama 2

The Llama 2 paper (2023) lists AdamW with β2 = 0.95 and weight decay 0.1 for all model sizes.

### 11.3 Hugging Face Transformers

The Trainer class uses AdamW by default for fine-tuning. The library's own old AdamW class was deprecated and then removed in favour of torch.optim.AdamW.

### 11.4 minGPT and nanoGPT

Andrej Karpathy's minGPT and nanoGPT reference code both use AdamW with separate decay and no-decay parameter groups. They are a good place to read a real configure_optimizers function.

### 11.5 Production architecture

A typical transformer training job uses AdamW with weight decay 0.01 to 0.1 on weight matrices and none on biases and norms. It adds warmup and cosine decay and gradient clipping at 1.0.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Show the difference between coupled and decoupled weight decay on a model that overfits.

### 12.2 Step-by-step implementation

1. Create a small regression dataset with more features than training rows so the model overfits.
2. Train with torch.optim.Adam and weight_decay set to 0.001 0.01 and 0.1.
3. Train with torch.optim.AdamW using the same three values.
4. Compare how the final weight norm and validation loss change with λ for each optimizer.

### 12.3 Production-ready approach

A production-ready approach uses AdamW with explicit parameter groups and logs λ for each group. It tunes λ together with the learning rate.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing weight_decay to Adam and believing it is AdamW. Another is applying decay to every parameter including LayerNorm weights.

### 13.2 Debugging techniques

Print optimizer.param_groups and check the optimizer class and each group's weight_decay. If decay seems to have no effect check whether the class is Adam instead of AdamW.

### 13.3 Monitoring

Monitor the gap between training and validation loss to confirm weight decay regularization is functioning as expected under AdamW.

### 13.4 Logging

Log the optimizer class weight_decay per group and the learning rate schedule for every run.

### 13.5 Security

The optimizer has no special security risk. Its state is stored in checkpoints so protect checkpoints like any other model file.

### 13.6 Cost optimization

AdamW costs the same as Adam. Fused implementations such as adamw_torch_fused reduce the time of the optimizer step on GPUs.

---

## 14. Summary

### 14.1 Key takeaways

- Adam's weight_decay is L2 added to the gradient so it gets divided by √v̂ and loses its meaning.
- AdamW shrinks weights directly by η·λ·w outside Adam's moments.
- It is the default for transformers and large language models.

### 14.2 Important points to remember

- Use torch.optim.AdamW and retune λ.
- Exclude biases and norm weights from decay.
- AdamW has the same cost as Adam.

### 14.3 Quick revision

AdamW fixes plain Adam's subtle flaw in handling weight decay correctly separating regularization from the adaptive gradient update at no extra cost. The next lesson covers Nadam that fixes a different aspect of Adam by incorporating the Nesterov look-ahead idea.

