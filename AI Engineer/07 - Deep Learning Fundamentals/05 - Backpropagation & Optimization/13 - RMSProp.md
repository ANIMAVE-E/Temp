# RMSProp

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/rmsprop

The previous lesson covered Adadelta which fixes Adagrad's shrinking learning rate with two decaying averages. RMSProp keeps just one of them. It replaces Adagrad's growing sum with a decaying average of squared gradients and keeps a normal learning rate. This small and simple change made it one of the most used optimizers of the 2010s.

![A moving average of squared gradients used to adapt each parameter's learning rate giving more stable updates](../images/rmsprop/1785843042941-499270521.png)

*This is exactly what RMSProp does: it adapts each parameter's learning rate based on recent gradient magnitude.*

---

## 1. Introduction

### 1.1 What is it?

RMSProp short for Root Mean Square Propagation divides each weight's learning rate by the root mean square of its recent gradients. The recent mean square is a decaying average so old gradients fade away. The effective rate therefore adapts to the current scale of the gradient instead of shrinking forever.

### 1.2 Why does it exist?

Adagrad's sum only grows so its steps keep shrinking. Geoffrey Hinton proposed RMSProp in 2012 in Lecture 6e of his Coursera course Neural Networks for Machine Learning. It was never published as a paper. Adadelta was developed independently at about the same time. RMSProp is the simpler of the two because it keeps a hand set learning rate and only one average.

### 1.3 Why should you learn it?

RMSProp is still used in reinforcement learning and in some vision and audio models. Its decaying average of squared gradients is also the second half of Adam covered next. Understanding RMSProp means you already understand half of Adam.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a monthly household budget that tracks average spending over the last few months instead of every rupee ever spent. When spending goes up the average rises quickly and you cut back. When it calms down the average falls and you relax. RMSProp does this for each weight. When recent gradients are large it takes smaller steps and when they are small it takes larger ones.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a recurrent model finds that some layers get huge gradients and others tiny ones. One learning rate is either too large for the first group or too small for the second. Adagrad helps at first but stalls after a few thousand steps. RMSProp gives each weight a step size based on its recent gradient scale and keeps working on long runs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a decaying average teams would have to choose between Adagrad's rate that collapses on long runs and plain SGD that treats every weight the same. RMSProp gives per-weight adaptivity that keeps working for as long as training runs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Decaying average | A running average that keeps a fraction α of the old value and adds (1 − α) of the new one |
| Squared gradient g² | The gradient multiplied by itself. Its average measures how large recent gradients are |
| Root mean square √v | The square root of the decaying average. It is the divisor in the update |
| Decay rate α | Called alpha in PyTorch and rho in Keras. Higher means a longer memory |
| Effective learning rate | η / (√v + ε). The actual step size a weight gets at the current step |

### 3.2 Fundamental principles

RMSProp maintains a simple decaying average of squared gradients for every weight dividing the base learning rate by the square root of this average to produce a stable adaptive effective rate.

Write g for the gradient of one weight α for the decay rate and η for the learning rate. Each step RMSProp does v ← α·v + (1 − α)·g² and then w ← w − η·g / (√v + ε). The only change from Adagrad is α·v in place of a plain sum. Hinton suggested α = 0.9. PyTorch defaults to alpha=0.99 lr=0.01 and eps=1e-8. Keras defaults to rho=0.9 and learning_rate=0.001.

![Tracking a simple decaying average of squared gradients dividing the learning rate by its square root and one clean easy-to-understand formula](../images/rmsprop/1785760268104-601512802.png)

*This clean simple formula is exactly why RMSProp became so trusted and widely adopted.*

### 3.3 Important components

- The decaying average of squared gradients tracked separately for every weight.
- The square root operation converting this average into an appropriate scaling factor.
- The base learning rate still manually set but now automatically adjusted per weight.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the gradient for every weight as usual.
> - Update a simple decaying average of squared gradients for that weight.
> - Divide the base learning rate by the square root of this decaying average.
> - Use this resulting weight-specific rate to update that weight.

### 4.2 Internal processing

Internally RMSProp keeps one average per weight. PyTorch stores it as optimizer.state[param]["square_avg"]. The average starts at zero and there is no bias correction. So in the first few steps √v is too small and the steps are larger than intended. Adam adds bias correction to fix exactly this. PyTorch also accepts a momentum value to add a velocity buffer and centered=True to divide by an estimate of the gradient variance instead.

### 4.3 Data flow

Each weight's gradient flows into its own decaying average that directly scales that weight's learning rate for the resulting update.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

RMSProp is simpler than Adadelta but still fixes the shrinking issue though it still needs a manually chosen base learning rate. This combination of simplicity and effectiveness made it a genuinely popular widely trusted default.

![Being simpler than Adadelta while still fixing the shrinking issue still needing a manually chosen base learning rate and becoming a genuinely popular widely trusted default](../images/rmsprop/1785760269595-168698221.png)

*This balance of simplicity and effectiveness is exactly why RMSProp earned such wide lasting adoption.*

### 5.2 Component interaction

- RMSProp achieves nearly the same result as Adadelta covered in the previous lesson through a simpler formula.
- Its core adaptive learning rate idea directly combines with Momentum covered earlier to form Adam covered next.
- It remains a strong commonly used alternative to Adam in many practical situations today.

### 5.3 Scalability considerations

RMSProp stores one extra value per weight. That is half of what Adam stores so it is a good choice when optimizer memory is tight.

### 5.4 Where it fits in production

RMSProp was the standard optimizer in deep reinforcement learning for several years. It is also used in some image and speech models. For new projects Adam or AdamW is now the more common default.

---

## 6. Examples

### 6.1 Beginner example

First we write RMSProp by hand on the one weight problem (w − 3)² and check it against torch.optim.RMSprop with the same settings.

```python
import math
import torch

lr, alpha, eps = 0.01, 0.99, 1e-8

def grad(w):
    return 2 * (w - 3)

w, v = 0.0, 0.0
for step in range(1, 301):
    g = grad(w)
    v = alpha * v + (1 - alpha) * g * g
    w -= lr * g / (math.sqrt(v) + eps)

p = torch.tensor([0.0], requires_grad=True)
opt = torch.optim.RMSprop([p], lr=lr, alpha=alpha, eps=eps)
for _ in range(300):
    opt.zero_grad()
    ((p - 3) ** 2).backward()
    opt.step()

print(f"By hand: w = {w:.4f}")
print(f"PyTorch: w = {p.item():.4f}")
```

```text
By hand: w = 2.8131
PyTorch: w = 2.8131
```

Both give 2.8131 after 300 steps. The formula in section 3.2 is exactly what PyTorch runs. Notice that w is still a little short of 3. With a fixed learning rate RMSProp moves about η per step near the minimum because g / √v is close to 1 in size.

### 6.2 Intermediate example

Now compare the effective learning rate of Adagrad and RMSProp when a weight receives a gradient of 1 at every step. Both use η = 0.1 and RMSProp uses α = 0.9.

```python
import math

lr = 0.1
G = 0.0
v = 0.0
alpha = 0.9

for step in range(1, 1001):
    g = 1.0
    G += g * g
    v = alpha * v + (1 - alpha) * g * g
    if step in (1, 10, 100, 1000):
        adagrad_rate = lr / math.sqrt(G)
        rmsprop_rate = lr / math.sqrt(v)
        print(f"step {step:4d}  Adagrad rate = {adagrad_rate:.4f}   RMSProp rate = {rmsprop_rate:.4f}")
```

```text
step    1  Adagrad rate = 0.1000   RMSProp rate = 0.3162
step   10  Adagrad rate = 0.0316   RMSProp rate = 0.1239
step  100  Adagrad rate = 0.0100   RMSProp rate = 0.1000
step 1000  Adagrad rate = 0.0032   RMSProp rate = 0.1000
```

Adagrad's rate falls as 1/√t and keeps falling. RMSProp's rate settles at 0.1 because its average settles at the true mean square of the gradients. Notice RMSProp's first step is larger than η. That is the missing bias correction mentioned in section 4.2.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepMind's DQN agent that learned to play Atari games from pixels (Mnih et al. Nature 2015) was trained with RMSProp at a learning rate of 0.00025. The later A3C method (Mnih et al. 2016) used a shared RMSProp across many parallel workers. Alex Graves also used an RMSProp variant to train the handwriting generation LSTM in Generating Sequences With Recurrent Neural Networks (2013).

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch example on a seeded dataset with known true weights. It prints the loss at a few epochs and the final average of squared gradients for each weight.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.RMSprop(model.parameters(), lr=0.01, alpha=0.99)
loss_fn = nn.MSELoss()

for epoch in range(1, 301):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    if epoch in (1, 100, 300):
        print(f"epoch {epoch:3d}  loss = {loss.item():.4f}")

v = optimizer.state[model.weight]["square_avg"]
print("Running average of squared gradients:", [round(x, 5) for x in v.squeeze().tolist()])
```

```text
epoch   1  loss = 11.7491
epoch 100  loss = 1.4007
epoch 300  loss = 0.0292
Running average of squared gradients: [0.05372, 0.01567, 0.00902, 1.82503]
```

### 7.2 Code explanation

- torch.optim.RMSprop keeps square_avg for every weight automatically.
- lr=0.01 is PyTorch's default. Unlike Adadelta a learning rate must still be chosen.
- The fourth weight has the largest true value so its gradients and its square_avg are the largest. Its steps are scaled down the most.
- The loss ends at 0.0292 and not at the noise level of about 0.01. A fixed rate keeps the weights moving around the minimum. A smaller rate or a schedule would settle it further.

### 7.3 Best coding practices

- Start with lr=0.001 to 0.01 and tune it. It matters more than alpha.
- Remember that PyTorch alpha=0.99 and Keras rho=0.9 are different defaults.
- Try momentum=0.9 or centered=True if plain RMSProp is unstable.
- Compare against Adam covered next on the same seed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.RMSprop(params lr=0.01 alpha=0.99 eps=1e-8 momentum=0 centered=False).
- Keras: keras.optimizers.RMSprop(learning_rate=0.001 rho=0.9 momentum=0.0 epsilon=1e-7 centered=False).
- JAX: optax.rmsprop.

### 8.2 Frameworks

Every major framework includes RMSProp with optional momentum and a centered variant. Check the defaults when moving code between frameworks because the decay rate and ε differ.

### 8.3 Tools

Plot the training loss together with the learning rate in TensorBoard. With RMSProp a noisy flat loss near the end usually means the learning rate is too high for the final phase.

### 8.4 When to use each

Use RMSProp for reinforcement learning baselines that were tuned with it and when you need lower optimizer memory than Adam. Use Adam or AdamW as the general default.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple to implement and fixes Adagrad's shrinking learning rate.
- Stores only one extra value per weight.
- Well proven in deep reinforcement learning and recurrent networks.

### 9.2 Drawbacks

- Still needs a manually tuned learning rate.
- No bias correction so the first steps can be too large.
- Plain RMSProp has no momentum. You must turn on the momentum option to get it.

### 9.3 Trade-offs

RMSProp gives simple per-weight adaptive steps with little memory. It trades away the bias correction and built-in momentum that Adam adds for the cost of one more value per weight.

### 9.4 Common mistakes

- Using the same learning rate as SGD such as 0.1 which is usually far too large for RMSProp.
- Assuming PyTorch and Keras defaults are the same.
- Not comparing RMSProp against Adam that often gives comparable or better results with similar simplicity.

---

## 10. Best Practices

### 10.1 Industry standards

Use RMSProp as a strong reliable default optimizer especially for recurrent network architectures.

### 10.2 Optimization techniques

Tune the base learning rate carefully since RMSProp still requires this manual choice.

### 10.3 Performance recommendations

Compare RMSProp against Adam covered next since Adam often builds directly on RMSProp's core idea with additional benefits.

---

## 11. Real Company Usage

### 11.1 Hinton's Coursera lecture 2012

RMSProp was introduced in Lecture 6e of Geoffrey Hinton's Coursera course in 2012. It is still cited by that lecture slide because no paper was ever written.

### 11.2 DeepMind DQN

The DQN paper Human-level control through deep reinforcement learning (Nature 2015) trained its Atari playing network with RMSProp.

### 11.3 DeepMind A3C

Asynchronous Methods for Deep Reinforcement Learning (Mnih et al. 2016) shared RMSProp statistics across parallel actor learners.

### 11.4 Graves handwriting LSTM

Alex Graves used a centered RMSProp with momentum to train the LSTM in Generating Sequences With Recurrent Neural Networks (2013). This is where the centered option comes from.

### 11.5 Production architecture

RMSProp is common in reinforcement learning stacks and older recurrent models. Most new supervised models use Adam or AdamW. Switching is easy because all of them share the same optimizer interface.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare RMSProp against Adagrad and plain SGD with Momentum on the same training problem.

### 12.2 Step-by-step implementation

1. Train a small network on a seeded dataset with SGD and momentum 0.9.
2. Train the same network with Adagrad.
3. Train it again with RMSProp at lr=0.001 and alpha=0.9.
4. Compare the loss curves and the effective learning rates and explain why Adagrad slows down while RMSProp does not.

### 12.3 Production-ready approach

A production-ready approach uses RMSProp as a strong reliable default or compares it against Adam for the final production choice.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is copying an SGD learning rate such as 0.1 into RMSProp. Each step then moves every weight by about 0.1 and training diverges or bounces.

### 13.2 Debugging techniques

If RMSProp is unstable lower the learning rate first. Then try a higher alpha for a smoother average or turn on centered=True.

### 13.3 Monitoring

Monitor the loss and the size of the updates. Updates that stay close to the learning rate near the end mean the weights are bouncing around the minimum.

### 13.4 Logging

Log lr alpha eps momentum and centered with every run. They change behaviour a lot and differ between frameworks.

### 13.5 Security

The optimizer has no special security risk. Its state is stored in checkpoints so protect checkpoints like any other model file.

### 13.6 Cost optimization

RMSProp adds one value per weight. That is half of Adam's optimizer memory which can matter for large models on small GPUs.

---

## 14. Summary

### 14.1 Key takeaways

- RMSProp divides the learning rate by the root of a decaying average of squared gradients.
- It fixes Adagrad's shrinking rate with one simple change.
- It needs a learning rate and has no bias correction.

### 14.2 Important points to remember

- PyTorch defaults: lr=0.01 alpha=0.99. Keras defaults: learning_rate=0.001 rho=0.9.
- It forms the second moment half of Adam covered next.
- It was a standard choice in deep reinforcement learning.

### 14.3 Quick revision

RMSProp keeps a decaying average of squared gradients for each weight and divides the learning rate by its square root. This keeps the step size adaptive and stable over long runs. The next lesson covers Adam. It combines this RMSProp average with Momentum and adds bias correction for the early steps.

