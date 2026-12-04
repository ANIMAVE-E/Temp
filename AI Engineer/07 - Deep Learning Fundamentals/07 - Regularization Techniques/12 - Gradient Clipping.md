# Gradient Clipping

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/gradient-clipping

The previous lesson covered weight decay that controls weight magnitude during training. Gradient clipping controls a different quantity gradient magnitude preventing occasional huge gradients from destabilizing training.

![A very large gradient capped at a maximum magnitude preventing exploding unstable updates](../images/gradient-clipping/1785843151501-733406742.png)

*This is exactly what gradient clipping does: it caps gradients before they can cause a wildly unstable update.*

---

## 1. Introduction

### 1.1 What is it?

Gradient clipping limits how large a gradient is allowed to be during training scaling it down whenever it exceeds a set threshold.

### 1.2 Why does it exist?

Gradient clipping exists because occasional unusually large gradients sometimes called exploding gradients can cause a single training step to badly destabilize a model.

### 1.3 Why should you learn it?

Gradient clipping is a simple safeguard used in almost every large language model training run and in recurrent networks. Module 17 on recurrent neural networks explains the exploding gradient problem in depth and this lesson gives you the tool to control it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car with a speed limiter prevents a single moment of heavy acceleration from sending it dangerously fast even if the driver presses hard on the pedal. Gradient clipping acts as this same kind of limiter preventing a single unusually large gradient from causing a dangerously large weight update.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a deep or recurrent network notices training occasionally diverges suddenly with loss spiking to a huge value. Gradient clipping is designed to prevent exactly this kind of sudden instability.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without gradient clipping a single batch of unusual data can produce a gradient large enough to push weights to extreme unrecoverable values.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Gradient clipping | Limiting how large a gradient is allowed to be during training |
| Exploding gradients | Gradients that grow unusually large destabilizing training |
| Clipping threshold | The maximum allowed gradient value or norm before scaling is applied |

### 3.2 Fundamental principles

Gradient clipping checks the size of the calculated gradient at each step. If it exceeds a set threshold the gradient is scaled down to fit within that threshold before the weight update is applied.

There are two flavours. Clipping by norm treats all gradients of the model as one long vector g. If its length ||g|| is larger than max_norm every gradient is multiplied by max_norm / ||g||. The direction stays the same and only the step size shrinks. Clipping by value clamps each gradient entry into a range such as −5 to 5 on its own. That can change the direction of the update so norm clipping is the usual default.

![A few batches producing unusually large gradients causing an extremely large weight update and training becoming unstable or diverging](../images/gradient-clipping/1785763005756-678347535.png)

*This exact chain of events is what gradient clipping is specifically designed to interrupt.*

### 3.3 Important components

- The clipping threshold a hyperparameter controlling the maximum allowed gradient size.
- Exploding gradients the specific problem gradient clipping addresses.
- The scaling operation that reduces an oversized gradient while keeping its direction the same.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the gradient for the current training step as usual.
> - Measure the size often the overall norm of this gradient.
> - If it exceeds the clipping threshold scale the entire gradient down to fit within that threshold.
> - Apply the weight update using this clipped gradient instead of the original.

### 4.2 Internal processing

Internally clip_grad_norm_ computes the total norm as the square root of the sum of squares of every parameter's gradient. If that total is above max_norm it multiplies every gradient tensor in place by max_norm / total. Dry run: gradients 30 and −40 have norm √(900 + 1600) = 50. With max_norm 5 the scale is 5 / 50 = 0.1 so the gradients become 3 and −4.

### 4.3 Data flow

Gradients calculated during backpropagation covered earlier in this course flow through the clipping check before reaching the optimizer's update step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The gradient is calculated as usual. If it exceeds a set threshold it is scaled down to fit that threshold and the update is then applied as normal.

![The gradient being calculated as usual checked against a set threshold scaled down if it exceeds that threshold and the update then applied as normal](../images/gradient-clipping/1785763007206-627678393.png)

*This simple check-and-scale mechanism is the entire implementation of gradient clipping.*

### 5.2 Component interaction

- Gradient clipping works alongside any optimizer from Module 5 Backpropagation & Optimization from plain gradient descent to Adam and AdamW.
- It is especially important for recurrent networks in Module 17 which are prone to exploding gradients.
- It controls gradient size while weight decay from the previous lesson controls weight size. Large model training uses both.
- With mixed precision training the gradients are scaled up for numerical safety so they must be unscaled (scaler.unscale_(optimizer)) before clipping.

### 5.3 Scalability considerations

Gradient clipping adds minimal computational cost since it only requires measuring and possibly scaling the gradient at each step.

### 5.4 Where it fits in production

Gradient clipping is standard practice in production training pipelines for recurrent networks and very deep architectures where exploding gradients are a known risk.

---

## 6. Examples

### 6.1 Beginner example

The dry run from section 4 in code plus clipping by value for comparison.

```python
import torch

grad = torch.tensor([30.0, -40.0])
max_norm = 5.0
norm = grad.norm()
clipped = grad * min(1.0, max_norm / norm.item())
print("Original gradient:", grad.tolist(), " norm:", norm.item())
print("Clipped by norm  :", clipped.tolist(), " norm:", clipped.norm().item())
print("Clipped by value :", grad.clamp(-5.0, 5.0).tolist())
```

```text
Original gradient: [30.0, -40.0]  norm: 50.0
Clipped by norm  : [3.0, -4.0]  norm: 5.0
Clipped by value : [5.0, -5.0]
```

Norm clipping keeps the 3 to −4 ratio of the original gradient so the update points the same way. Value clipping gives 5 and −5 which points in a different direction.

### 6.2 Intermediate example

A linear model is trained on clean data except for one batch of 20 rows whose targets were corrupted to 5000 (think of a bad CSV export where a price column got multiplied). The same run is done without clipping and with max_norm = 10.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(1000, 5)
y = X @ torch.tensor([[1.0], [-2.0], [0.5], [3.0], [0.0]])
y_corrupt = y.clone()
y_corrupt[400:420] = 5000.0

def train(max_norm):
    torch.manual_seed(1)
    model = nn.Linear(5, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.05)
    loss_fn = nn.MSELoss()
    worst = 0.0
    for start in range(0, 1000, 20):
        xb, yb = X[start:start + 20], y_corrupt[start:start + 20]
        optimizer.zero_grad()
        loss_fn(model(xb), yb).backward()
        norm = torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm)
        worst = max(worst, norm.item())
        optimizer.step()
        if start == 400:
            with torch.no_grad():
                after_bad = loss_fn(model(X), y).item()
    with torch.no_grad():
        final = loss_fn(model(X), y).item()
    return worst, after_bad, final

for max_norm in [float("inf"), 10.0]:
    worst, after_bad, final = train(max_norm)
    print(f"max_norm={max_norm}: largest grad norm {worst:.0f}  clean loss after bad batch {after_bad:.1f}  final clean loss {final:.4f}")
```

```text
max_norm=inf: largest grad norm 10441  clean loss after bad batch 275028.2  final clean loss 698.6464
max_norm=10.0: largest grad norm 10441  clean loss after bad batch 0.5  final clean loss 0.0012
```

The bad batch produces a gradient norm of about 10441 in both runs. clip_grad_norm_ returns the norm before clipping so you can see the spike. Without clipping that one step throws the weights so far that the clean loss jumps to 275028 and the model never fully recovers within the run. With clipping the bad step is limited to a normal sized move and the model finishes with a clean loss of 0.0012.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GPT-3 and LLaMA were trained with the global gradient norm clipped at 1.0. Training dashboards plot the gradient norm next to the loss so engineers can spot a bad data shard or a learning rate that is too high.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training loop with clipping at 1.0 as used in most transformer training. It also records the norm before clipping and counts how often clipping triggered.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(512, 10)
y = torch.sin(X[:, :1]) + 0.5 * X[:, 1:2]

model = nn.Sequential(nn.Linear(10, 64), nn.ReLU(), nn.Linear(64, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()
max_norm = 1.0
clipped_steps = 0

for step in range(200):
    batch = torch.randint(0, 512, (32,))
    optimizer.zero_grad()
    loss = loss_fn(model(X[batch]), y[batch])
    loss.backward()
    grad_norm = torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm=max_norm)
    if grad_norm > max_norm:
        clipped_steps += 1
    optimizer.step()
    if step in (0, 50, 199):
        print(f"step {step:3d}  loss {loss.item():.4f}  grad norm before clip {grad_norm.item():.3f}")

print(f"Clipped on {clipped_steps} of 200 steps")
```

```text
step   0  loss 0.5334  grad norm before clip 0.986
step  50  loss 0.0187  grad norm before clip 0.135
step 199  loss 0.0371  grad norm before clip 0.232
Clipped on 8 of 200 steps
```

### 7.2 Code explanation

- clip_grad_norm_ measures the overall gradient norm and scales it down if it exceeds max_norm. It returns the norm before clipping.
- The call sits after loss.backward() and before optimizer.step() so the clipped gradient is the one used for the update.
- In this healthy run clipping triggered on only 8 of 200 steps. A good threshold catches spikes without clipping every step.
- If clipping triggers on almost every step the threshold is too low or the learning rate is too high.

### 7.3 Best coding practices

- Always apply gradient clipping before the optimizer step never after.
- Use gradient clipping by default for recurrent networks or any architecture prone to unstable training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.nn.utils.clip_grad_norm_ and clip_grad_value_.
- Keras: the clipnorm and global_clipnorm and clipvalue arguments on any optimizer.
- Hugging Face Trainer: the max_grad_norm training argument which defaults to 1.0.

### 8.2 Frameworks

Most major frameworks provide gradient clipping as a simple built-in utility that can be added to any training loop.

### 8.3 Tools

Training monitoring tools can plot gradient norms over time making it easy to spot when clipping is being triggered frequently.

### 8.4 When to use each

Use gradient clipping whenever training recurrent networks very deep networks or any architecture showing signs of unstable spiking loss.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents occasional huge gradients from destabilizing training.
- Adds minimal computational overhead while providing meaningful stability.

### 9.2 Drawbacks

- Requires choosing an appropriate clipping threshold that can vary by task.
- Does not fix the underlying cause of exploding gradients only limits their immediate impact.

### 9.3 Trade-offs

Gradient clipping trades a small amount of threshold tuning for significantly more stable training especially valuable for architectures prone to exploding gradients.

### 9.4 Common mistakes

- Setting the clipping threshold too low that can slow down legitimate learning.
- Applying clipping after the optimizer step instead of before that has no effect.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice applies gradient clipping by default for recurrent networks and large-scale transformer training.

### 10.2 Optimization techniques

Log the gradient norm for a few hundred steps without clipping and set max_norm a little above the typical value. Values from 0.5 to 5 are common and 1.0 is the default in most transformer recipes.

### 10.3 Performance recommendations

Combine gradient clipping with learning rate warmup and a learning rate schedule from Module 5 Backpropagation & Optimization. Many early spikes come from a learning rate that is too high at the start.

---

## 11. Real Company Usage

### 11.1 OpenAI

The GPT-3 paper (2020) states that the global norm of the gradient was clipped at 1.0.

### 11.2 Meta

The LLaMA paper (2023) used gradient clipping of 1.0 together with AdamW and a weight decay of 0.1.

### 11.3 Google

Google's 2014 sequence to sequence translation paper by Sutskever and Vinyals and Le rescaled the LSTM gradient whenever its norm went above 5.

### 11.4 Research origin

Pascanu and Mikolov and Bengio's 2013 paper On the Difficulty of Training Recurrent Neural Networks proposed norm clipping as the fix for exploding gradients.

### 11.5 Production architecture

In production training the gradient norm is logged every step. Alerts fire when it spikes and many teams roll back to the last checkpoint and skip the offending data batch when the loss diverges.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a recurrent network with and without gradient clipping and compare their training stability.

### 12.2 Step-by-step implementation

1. Build a small recurrent network architecture prone to unstable gradients.
2. Train it without gradient clipping and record the loss curve.
3. Train an identical network with gradient clipping applied.
4. Compare the two loss curves for stability and any sudden spikes.

### 12.3 Production-ready approach

A production-ready approach applies gradient clipping by default for recurrent and very deep architectures monitoring gradient norms throughout training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs: clipping after optimizer.step() which has no effect on that update and clipping before scaler.unscale_() in mixed precision training which compares scaled gradients against the threshold. In distributed training use the clipping helper of your framework (for example FSDP's clip_grad_norm_) so the norm is computed over all shards.

### 13.2 Debugging techniques

If training loss spikes suddenly and then recovers check whether gradient clipping is applied and whether its threshold is appropriate.

### 13.3 Monitoring

Monitor gradient norms throughout training to see how often clipping is triggered and whether the threshold needs adjustment.

### 13.4 Logging

Log the clipping threshold and how frequently it was triggered for every training run.

### 13.5 Security

Gradient clipping also limits how much a single poisoned or corrupted batch can move the model. Differentially private training (DP SGD) builds on this idea by clipping each example's gradient before adding noise.

### 13.6 Cost optimization

Gradient clipping can prevent a wasted training run by avoiding sudden divergence saving significant compute cost in the process.

---

## 14. Summary

### 14.1 Key takeaways

- Gradient clipping limits how large a gradient is allowed to be during training.
- It prevents occasional huge gradients from destabilizing training.
- It is especially important for recurrent networks and very deep architectures.

### 14.2 Important points to remember

- Always apply clipping before the optimizer step never after.
- Monitor gradient norms to choose an appropriate clipping threshold.
- This closes out the regularization techniques covered in this module.

### 14.3 Quick revision

Gradient clipping scales down oversized gradients before they reach the optimizer update preventing a single bad batch or an exploding gradient from destabilizing training. This closes out the regularization module. The next module covers normalization techniques starting with feature scaling which puts input features on comparable ranges.

