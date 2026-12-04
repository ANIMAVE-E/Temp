# Adam

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/adam

The previous lesson covered RMSProp which gives each weight a step size based on its recent squared gradients. Adam keeps that idea and adds Momentum on top. It also adds a small correction for the first few steps. The result is the optimizer most deep learning projects start with.

![Momentum and RMSProp style adaptive rate combined together into the Adam update](../images/adam/1785843044490-234996605.png)

*This is exactly what Adam does: it combines the benefits of momentum and adaptive learning rates in one optimizer.*

---

## 1. Introduction

### 1.1 What is it?

Adam short for Adaptive Moment Estimation was introduced by Diederik Kingma and Jimmy Ba in 2014. For every weight it keeps a decaying average of gradients called the first moment. This works like Momentum. It also keeps a decaying average of squared gradients called the second moment. This works like RMSProp. The update moves in the direction of the first moment and is scaled down by the square root of the second.

### 1.2 Why does it exist?

Momentum smooths the direction of the steps. RMSProp adapts the size of the steps per weight. Each solves a different problem. Adam exists to get both in one optimizer with defaults that work on many problems. It also fixes RMSProp's early steps with bias correction.

### 1.3 Why should you learn it?

Adam and its variant AdamW are the default optimizers for most deep learning work today. This includes CNNs and transformers and the large language models behind tools you use daily. You will meet lr betas and eps in almost every training script so you need to know what each one does.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of an auto driver in Mumbai traffic. He keeps his general direction steady instead of reacting to every pothole. That is the first moment. On a rough stretch he slows down and on a smooth stretch he speeds up. That is the second moment. Adam does both for every weight at every step.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team starting a new deep learning project wants an optimizer that works well immediately without extensive manual tuning. Adam is specifically designed to be exactly this reliable low-effort default choice.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Adam teams would need to separately choose and carefully tune Momentum and an adaptive learning rate method rather than getting both benefits from one well-tested unified optimizer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| First moment m | Decaying average of gradients with rate β1 (default 0.9). It gives Momentum-like direction |
| Second moment v | Decaying average of squared gradients with rate β2 (default 0.999). It gives RMSProp-like scaling |
| Bias correction | Dividing m by (1 − β1^t) and v by (1 − β2^t) because both start at zero and are too small early on |
| eps (ε) | A tiny constant (default 1e-8) added to the denominator for numerical safety |
| Learning rate η | The overall step size. 0.001 is the common default and the step per weight is roughly at most η |

### 3.2 Fundamental principles

Adam tracks two separate decaying averages for every weight one capturing Momentum-like behavior and one capturing RMSProp-like adaptive scaling combining both into a single refined update.

Write g for the gradient of one weight at step t. Adam does m ← β1·m + (1 − β1)·g and v ← β2·v + (1 − β2)·g². Then m̂ = m / (1 − β1^t) and v̂ = v / (1 − β2^t). Finally w ← w − η·m̂ / (√v̂ + ε). At step 1 m is only 0.1·g but m̂ is exactly g. Without the correction m would be ten times too small and v a thousand times too small. The ratio m / √v would be about 3.16 instead of 1 so the first steps would be too large.

![Momentum building speed in consistent directions RMSProp adapting the learning rate per weight and Adam combining both ingredients into one optimizer](../images/adam/1785760361166-866117650.png)

*This combination of two proven ideas is exactly what gives Adam its remarkable broadly applicable effectiveness.*

### 3.3 Important components

- The first moment a decaying average of gradients similar to Momentum.
- The second moment a decaying average of squared gradients similar to RMSProp.
- Bias correction adjusting these averages appropriately during the earliest training steps.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the gradient for every weight as usual.
> - Update both the first moment momentum-like and second moment RMSProp-like decaying averages.
> - Apply bias correction to these averages especially important in early training steps.
> - Combine both corrected averages to produce the final adaptive weight update.

### 4.2 Internal processing

Internally Adam stores two values per weight. PyTorch keeps them in optimizer.state[param] as exp_avg and exp_avg_sq plus a step counter. Because m̂ / √v̂ is close to ±1 when gradients are consistent each weight moves by about η per step whatever the scale of its gradient. This is why one learning rate works across layers with very different gradient sizes.

### 4.3 Data flow

Each weight's gradient flows into both the first and second moment averages with bias-corrected versions of both combining to produce that weight's final update.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Adam works well out of the box across many different problems requiring very little manual tuning. This reliability is exactly why it became the default starting point for most deep learning projects.

![Working well out of the box across many problems requiring very little manual tuning and becoming the default starting point for most projects](../images/adam/1785760362784-305684172.png)

*This out-of-the-box reliability is one of Adam's most valuable widely appreciated practical qualities.*

### 5.2 Component interaction

- Adam directly combines Momentum covered earlier in this module with RMSProp covered in the previous lesson.
- AdamW covered next provides a small but important fix to how Adam handles a specific regularization technique.
- Nadam covered later in this module further combines Adam with the Nesterov look-ahead idea covered earlier.

### 5.3 Scalability considerations

Adam's two values per weight add up quickly for big models. In mixed precision training the ZeRO paper from Microsoft counts about 16 bytes per parameter. That is 2 for fp16 weights and 2 for fp16 gradients and 12 for the fp32 master copy plus m and v. A 7 billion parameter model therefore needs about 112 GB before activations. Techniques like ZeRO and FSDP split this state across GPUs.

### 5.4 Where it fits in production

Adam or AdamW is the default optimizer in most production training pipelines today. Well tuned SGD with momentum is still common for some image models.

---

## 6. Examples

### 6.1 Beginner example

First we implement Adam by hand on (w − 3)² and compare it with torch.optim.Adam. We also print the first step to see bias correction at work.

```python
import math
import torch

lr, b1, b2, eps = 0.1, 0.9, 0.999, 1e-8

def grad(w):
    return 2 * (w - 3)

w, m, v = 0.0, 0.0, 0.0
for t in range(1, 201):
    g = grad(w)
    m = b1 * m + (1 - b1) * g
    v = b2 * v + (1 - b2) * g * g
    m_hat = m / (1 - b1 ** t)
    v_hat = v / (1 - b2 ** t)
    w -= lr * m_hat / (math.sqrt(v_hat) + eps)
    if t == 1:
        print(f"step 1: g = {g:.1f}  m = {m:.2f}  m_hat = {m_hat:.2f}  update = {lr * m_hat / (math.sqrt(v_hat) + eps):.4f}")

p = torch.tensor([0.0], requires_grad=True)
opt = torch.optim.Adam([p], lr=lr, betas=(b1, b2), eps=eps)
for _ in range(200):
    opt.zero_grad()
    ((p - 3) ** 2).backward()
    opt.step()

print(f"By hand after 200 steps: w = {w:.4f}")
print(f"PyTorch after 200 steps: w = {p.item():.4f}")
```

```text
step 1: g = -6.0  m = -0.60  m_hat = -6.00  update = -0.1000
By hand after 200 steps: w = 3.0001
PyTorch after 200 steps: w = 3.0001
```

At step 1 the raw m is only −0.6 but bias correction restores it to −6.0. The first update is exactly η = 0.1 in size. After 200 steps the hand written version and PyTorch agree.

### 6.2 Intermediate example

Now a harder problem. A small network learns a sine curve. We train it with SGD then SGD with momentum then RMSprop then Adam. Each uses a reasonable learning rate and the same seed.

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
    for _ in range(steps):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
    return loss.item()

optimizers = {
    "SGD": lambda p: torch.optim.SGD(p, lr=0.05),
    "SGD + momentum": lambda p: torch.optim.SGD(p, lr=0.05, momentum=0.9),
    "RMSprop": lambda p: torch.optim.RMSprop(p, lr=0.001),
    "Adam": lambda p: torch.optim.Adam(p, lr=0.01),
}
for name, make in optimizers.items():
    print(f"{name:15s} loss after 500 steps = {train(make):.4f}")
```

```text
SGD             loss after 500 steps = 0.0512
SGD + momentum  loss after 500 steps = 0.0183
RMSprop         loss after 500 steps = 0.0213
Adam            loss after 500 steps = 0.0024
```

Adam reaches a loss about eight times lower than the next best optimizer in the same 500 steps. Results like this are why Adam is the usual starting point. On other problems the gap can be smaller and a tuned SGD can catch up.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The original Transformer paper from Google (Attention Is All You Need 2017) trained with Adam using β1 = 0.9 β2 = 0.98 and ε = 1e-9 plus a warmup schedule. OpenAI's GPT-3 paper (2020) used Adam with β1 = 0.9 β2 = 0.95 and ε = 1e-8. Lowering β2 from 0.999 makes v react faster to sudden large gradients which helps stability in very large models.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch example on a seeded dataset with known true weights. It prints the loss the learned weights and the names of Adam's state.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.Adam(model.parameters(), lr=0.05, betas=(0.9, 0.999), eps=1e-8)
loss_fn = nn.MSELoss()

for epoch in range(1, 301):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    if epoch in (1, 100, 300):
        print(f"epoch {epoch:3d}  loss = {loss.item():.4f}")

print("Learned weights:", [round(v, 2) for v in model.weight.squeeze().tolist()])
state = optimizer.state[model.weight]
print("State keys:", sorted(state.keys()))
```

```text
epoch   1  loss = 11.7491
epoch 100  loss = 0.0113
epoch 300  loss = 0.0109
Learned weights: [2.01, -1.0, 0.5, 2.99]
State keys: ['exp_avg', 'exp_avg_sq', 'step']
```

### 7.2 Code explanation

- betas=(0.9 0.999) and eps=1e-8 are PyTorch's defaults written out so you can see them.
- lr=0.05 is higher than the usual 0.001 because this tiny linear problem is easy. For deep networks start near 0.001.
- The learned weights match the true weights [2 −1 0.5 3] and the loss reaches the noise level of about 0.011.
- The state keys exp_avg and exp_avg_sq are m and v from section 3.2.

### 7.3 Best coding practices

- Start with lr=0.001 betas=(0.9 0.999) and change the learning rate first.
- For large transformers β2 = 0.95 or 0.98 is common for stability.
- Use AdamW covered next when you want weight decay.
- Pair Adam with a learning rate schedule for long runs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.Adam(params lr=0.001 betas=(0.9 0.999) eps=1e-8 weight_decay=0 amsgrad=False).
- Keras: keras.optimizers.Adam(learning_rate=0.001 beta_1=0.9 beta_2=0.999 epsilon=1e-7).
- JAX: optax.adam.
- DeepSpeed and PyTorch FSDP: shard Adam's state across GPUs for large models.

### 8.2 Frameworks

Every framework ships Adam. PyTorch also offers fused and foreach implementations that run faster on GPUs and an amsgrad option from Reddi et al. 2018 that keeps the maximum of v.

### 8.3 Tools

Track the loss together with the gradient norm. Sudden spikes with Adam often come from a few very large gradients. Gradient clipping or a lower β2 usually fixes them.

### 8.4 When to use each

Use Adam or AdamW as the default for new projects. Try SGD with momentum and a schedule when you have time to tune and care about the last bit of accuracy on image tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines Momentum and adaptive learning rates for strong reliable performance.
- Works well out of the box across a huge range of problems with minimal tuning.

### 9.2 Drawbacks

- Uses more memory than SGD or RMSProp because it stores two values per weight.
- Wilson et al. (2017) found that well tuned SGD with momentum can generalise better than Adam on some image tasks.
- Its built-in weight_decay is plain L2 which interacts badly with the adaptive scaling. AdamW fixes this.

### 9.3 Trade-offs

Adam gives fast and reliable training with little tuning. It costs two values of memory per weight and on some tasks slightly worse generalisation than carefully tuned SGD.

### 9.4 Common mistakes

- Assuming Adam always outperforms every alternative when well-tuned SGD with Momentum sometimes generalizes better.
- Not considering AdamW covered next when weight decay regularization is being used.

---

## 10. Best Practices

### 10.1 Industry standards

Use Adam as the default starting optimizer for most deep learning projects given its strong reliable out-of-the-box performance.

### 10.2 Optimization techniques

Consider AdamW instead of plain Adam whenever weight decay regularization is part of the training setup.

### 10.3 Performance recommendations

For the final model compare Adam with a tuned SGD with momentum run on validation data. Keep whichever generalises better.

---

## 11. Real Company Usage

### 11.1 Kingma and Ba 2014

Adam was introduced in the paper Adam: A Method for Stochastic Optimization by Diederik Kingma and Jimmy Ba published at ICLR 2015. It is one of the most cited papers in machine learning.

### 11.2 Google Transformer 2017

Attention Is All You Need trained the original Transformer with Adam (β2 = 0.98 and ε = 1e-9) and a learning rate warmup of 4000 steps.

### 11.3 Google BERT 2018

BERT was pre-trained with Adam at learning rate 1e-4 with β1 = 0.9 β2 = 0.999 and L2 weight decay 0.01 plus 10000 warmup steps and linear decay.

### 11.4 OpenAI GPT-3 2020

The GPT-3 paper Language Models are Few-Shot Learners used Adam with β1 = 0.9 β2 = 0.95 and ε = 1e-8 plus gradient clipping at 1.0 and cosine decay.

### 11.5 Microsoft ZeRO

Microsoft's ZeRO paper (2019) showed that Adam's optimizer state is the largest part of training memory. It split that state across GPUs which DeepSpeed made available to everyone.

### 11.6 Production architecture

Most production training jobs use Adam or AdamW with a warmup and decay schedule and gradient clipping. Very large jobs shard the optimizer state with ZeRO or FSDP.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare Adam against RMSProp and SGD with Momentum on a moderately complex training problem measuring convergence speed and stability.

### 12.2 Step-by-step implementation

1. Train a small network on a seeded dataset with SGD and momentum 0.9.
2. Train the same network with RMSProp.
3. Train it with Adam at lr=0.001 and then at lr=0.01.
4. Compare convergence speed and final validation loss and note how sensitive each optimizer is to its learning rate.

### 12.3 Production-ready approach

A production-ready approach uses Adam as the reliable default starting optimizer refining to alternatives only if specific issues arise during development.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is copying an SGD learning rate such as 0.1 into Adam. Adam moves each weight by about the learning rate per step so 0.1 is usually far too large for deep networks.

### 13.2 Debugging techniques

If the loss spikes or becomes nan lower the learning rate first. Then add gradient clipping or a warmup or lower β2 to 0.95. Increasing eps to 1e-6 can help in low precision training.

### 13.3 Monitoring

Monitor the loss gradient norm and learning rate together. A spike in the gradient norm just before a loss spike points to an unstable step.

### 13.4 Logging

Log lr betas eps weight_decay and the schedule for every run. These five values explain most differences between Adam runs.

### 13.5 Security

The optimizer has no special security risk. Its state is saved in checkpoints and resuming without it resets m and v so save it with the model.

### 13.6 Cost optimization

Adam's state doubles the memory of the weights in fp32. For large models shard it with ZeRO or FSDP or use an 8 bit optimizer to cut the cost.

---

## 14. Summary

### 14.1 Key takeaways

- Adam combines Momentum's first moment with RMSProp's second moment.
- Bias correction fixes the early steps when both averages start at zero.
- Each weight moves by roughly η per step whatever its gradient scale.

### 14.2 Important points to remember

- Defaults: lr=0.001 betas=(0.9 0.999) eps=1e-8.
- It uses two extra values per weight.
- Use AdamW for weight decay.

### 14.3 Quick revision

Adam combines Momentum's direction with RMSProp's per-weight scaling and corrects both averages for their zero start. It is the reliable default for modern deep learning. The next lesson covers AdamW which fixes how Adam applies weight decay.

