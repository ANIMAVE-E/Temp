# SGD

*AI Engineer › Fine-Tuning › Optimizers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/sgd

The previous module covered loss functions. A loss function gives one number that says how wrong the model is. Backpropagation then gives a gradient for every weight. This module is about the next question: given those gradients how exactly should the weights change? We start with SGD. It is the oldest and simplest optimizer and every other optimizer in this module is a modification of it.

![A gradient from a mini-batch multiplied by learning rate and subtracted directly from weights](../images/sgd/1785864603361-765966791.png)

*This is exactly what SGD does: it takes a gradient multiplies it by the learning rate and subtracts the result directly from the current weights.*

---

## 1. Introduction

### 1.1 What is it?

SGD or stochastic gradient descent updates every weight with one rule: new weight = old weight minus learning rate times gradient. Written as a formula it is w = w − η·g where η (eta) is the learning rate and g is the gradient of the loss with respect to w. The word stochastic means the gradient is not computed on the whole dataset. It is computed on a small random mini-batch of examples so it is a noisy but cheap estimate of the true gradient.

### 1.2 Why does it exist?

Computing the exact gradient over a full dataset of millions of examples for every single step would be far too slow. SGD accepts a noisy gradient from a mini-batch of 32 or 256 examples instead. Each step is cheap so the model can take thousands of steps in the time one exact step would take. The noise averages out over many steps and it even helps the model avoid settling into sharp poor minima.

### 1.3 Why should you learn it?

Adam and AdamW and Adafactor and Lion are all SGD plus extra state: a running average of gradients or of squared gradients. When you know what plain SGD does you can see exactly what each extra piece adds and what it costs in memory. SGD with momentum is also still the standard optimizer for many computer vision models so you will meet it in real code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine walking down a hill in thick Shimla fog. You cannot see the valley. You can only feel the slope under your feet. So you take one step in the steepest downhill direction and then feel the slope again. Plain SGD is exactly this walk. The slope you feel is the gradient. The step length is the learning rate. Because you feel the ground only where you stand (one mini-batch) each reading is a little noisy. Momentum is like a ball rolling down the same hill. It keeps some speed from previous steps so small bumps do not stop it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup trains an image classifier for crop disease on a single 24 GB GPU. With Adam the optimizer keeps two extra copies of every weight. With plain SGD it keeps none and with momentum it keeps one. That saved memory lets the team use a bigger batch or a bigger model on the same card. For convolutional vision models SGD with momentum often reaches equal or better test accuracy than Adam so the saving costs nothing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every training loop has the same three steps: forward pass then loss then backward pass. After backward each weight has a gradient but nothing has changed yet. The optimizer is the part that actually moves the weights. SGD is the simplest possible choice for that part and it is the baseline every other optimizer is compared against.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Gradient (g) | The direction in which the loss increases fastest for a weight. Moving against it lowers the loss |
| Learning rate (η) | The step size. It multiplies the gradient before the update |
| Mini-batch | A small random subset of training examples used to estimate the gradient for one step |
| Stochastic gradient descent | Gradient descent where each step uses a mini-batch gradient instead of the full dataset gradient |
| Vanilla SGD | Plain SGD with no momentum and no weight decay: w = w − η·g |
| Momentum (μ) | A buffer v that keeps a decaying sum of past gradients: v = μ·v + g then w = w − η·v. Typical μ is 0.9 |
| Nesterov momentum | A variant that looks ahead along the momentum direction before applying the gradient. Often slightly faster |
| Weight decay | A small pull of every weight towards zero added to the gradient: g = g + λ·w |

### 3.2 Fundamental principles

SGD treats the gradient as the only signal. Plain SGD keeps no memory at all between steps. Every weight gets the same learning rate no matter how large or small its gradients are. This is the key difference from adaptive optimizers like Adam which give each weight its own effective step size based on gradient history. It is also why SGD struggles when the loss surface is much steeper in some directions than in others: a learning rate small enough for the steep direction is far too small for the flat direction.

![SGD using only the current gradient with no memory compared with the Adam family tracking gradient history for smarter updates](../images/sgd/1785864605403-902326474.png)

*This comparison is exactly why more advanced optimizers were developed to improve on SGD's simplicity.*

### 3.3 Important components

- The gradient for the current mini-batch which comes from loss.backward().
- The learning rate which sets the step size and is usually changed over training by a schedule such as warmup then cosine decay.
- The optional momentum buffer which is the only extra memory SGD with momentum needs: one value per weight.
- Optional weight decay which adds λ·w to the gradient and keeps weights from growing too large.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the forward pass on a mini-batch and compute the loss.
> - Run loss.backward() so every weight gets a gradient g.
> - If weight decay is on add λ·w to g.
> - If momentum is on update the buffer: v = μ·v + g. Otherwise v = g.
> - Update the weight: w = w − η·v.
> - Clear the gradients with zero_grad() and move to the next mini-batch.

### 4.2 Internal processing

Inside PyTorch torch.optim.SGD loops over every parameter tensor. For each one it reads p.grad then applies weight decay and momentum and finally does p = p − lr·v in place. With momentum=0 nothing is stored. With momentum above zero it stores one tensor called momentum_buffer per parameter with the same shape as that parameter. On the very first step the buffer is simply set to the gradient.

![A gradient computed multiplied by learning rate subtracted from current weight no memory kept for future steps](../images/sgd/1785864607153-254340814.png)

*This flow is exactly the simplest possible weight update rule forming the basis every more advanced optimizer builds upon.*

### 4.3 Data flow

With plain SGD each step depends only on the current gradient. With momentum each step is a weighted sum of all past gradients where a gradient from k steps ago has weight μ to the power k. With μ = 0.9 the effective memory is about 1 / (1 − 0.9) = 10 steps. In directions where gradients keep pointing the same way the steps grow up to 10 times larger. In directions where gradients flip sign from step to step they cancel out. That is why momentum speeds up progress along long narrow valleys.

![Plain SGD treating each step independently compared with SGD with momentum smoothing updates using past gradients](../images/sgd/1785864608783-274210439.png)

*This is exactly the most common enhancement made to basic SGD bridging it toward the more advanced optimizers covered later in this course.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The training loop owns the model and the data loader. Each iteration it computes a loss and calls backward to fill the gradients. It then calls optimizer.step() which hands every parameter and its gradient to SGD. SGD updates the weights in place and the scheduler then adjusts the learning rate for the next step.

![A training loop with SGD chosen as the optimizer each step using only the current gradient simple predictable updates over time](../images/sgd/1785864610359-990046141.png)

*This end-to-end view is exactly how SGD fits as the simplest possible choice within a training loop's optimizer slot.*

### 5.2 Component interaction

- The next lesson covers Adam which adds a momentum term and a per weight step size from squared gradients. AdamW then fixes how Adam applies weight decay.
- The learning rate schedule from the earlier training module matters more for SGD than for Adam because SGD has no per weight adaptation to fall back on.
- Adafactor and Lion later in this module cut the memory of Adam style state. Adafactor factors it and Lion keeps only momentum and uses the sign of the update.

### 5.3 Scalability considerations

Memory is where SGD shines. Take a 7 billion parameter model with fp32 optimizer state. The weights alone need 7B × 4 bytes = 28 GB. Plain SGD adds nothing. SGD with momentum adds one buffer: another 28 GB. Adam adds two buffers: 56 GB. In distributed training SGD also scales cleanly because each GPU computes gradients on its own mini-batch and the averaged gradient is exactly what SGD needs.

### 5.4 Where it fits in production

SGD with momentum is still the default in many computer vision recipes such as ResNet image classification in torchvision. For transformer and LLM fine-tuning AdamW is the usual default because transformer layers have very different gradient scales and SGD needs much more learning rate tuning there. SGD appears in LLM work mainly in memory saving research such as the LOMO method.

---

## 6. Examples

### 6.1 Beginner example

Minimise the loss (w − 3)² with plain SGD. The gradient is 2(w − 3). Starting at w = 0 with learning rate 0.1 each step closes 20 percent of the gap to 3.

```python
def loss(w):
    return (w - 3.0) ** 2


def grad(w):
    return 2 * (w - 3.0)


w = 0.0
lr = 0.1
for step in range(1, 6):
    g = grad(w)
    w = w - lr * g
    print(f"step {step}: grad={g:+.3f} w={w:.4f} loss={loss(w):.4f}")
```

Output:

```text
step 1: grad=-6.000 w=0.6000 loss=5.7600
step 2: grad=-4.800 w=1.0800 loss=3.6864
step 3: grad=-3.840 w=1.4640 loss=2.3593
step 4: grad=-3.072 w=1.7712 loss=1.5099
step 5: grad=-2.458 w=2.0170 loss=0.9664
```

Notice that the gradient gets smaller as w gets closer to 3 so the steps shrink on their own. That is gradient descent working with a fixed learning rate.

### 6.2 Intermediate example

Now take a loss surface that is 50 times steeper in one direction than the other. This is the classic case where plain SGD is slow. Its learning rate must stay below 2 / 50 = 0.04 or the steep direction blows up. With such a small learning rate the flat direction crawls. Momentum fixes this.

```python
import numpy as np

curvature = np.array([1.0, 50.0])


def loss(w):
    return 0.5 * np.sum(curvature * w * w)


def run(lr, momentum, steps=1000):
    w = np.array([1.0, 1.0])
    v = np.zeros(2)
    for step in range(1, steps + 1):
        g = curvature * w
        v = momentum * v + g
        w = w - lr * v
        if loss(w) < 1e-6:
            return f"converged in {step} steps"
    return f"no convergence, loss after {steps} steps = {loss(w):.3g}"


print("plain SGD lr=0.02         :", run(lr=0.02, momentum=0.0))
print("SGD momentum=0.9 lr=0.02  :", run(lr=0.02, momentum=0.9))
print("plain SGD lr=0.041        :", run(lr=0.041, momentum=0.0, steps=50))
```

Output:

```text
plain SGD lr=0.02         : converged in 325 steps
SGD momentum=0.9 lr=0.02  : converged in 109 steps
plain SGD lr=0.041        : no convergence, loss after 50 steps = 3.29e+03
```

Momentum needs about three times fewer steps at the same learning rate. Raising the learning rate of plain SGD just past 0.04 makes the steep direction diverge which shows why you cannot simply turn up the step size instead.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The LOMO paper (Lv et al. 2023 "Full Parameter Fine-tuning for Large Language Models with Limited Resources") fine-tuned a 65B parameter model on a single machine with 8 RTX 3090 GPUs. A key choice was plain SGD with no optimizer state. They also fused the gradient computation and the update so each layer's gradient is applied and freed right away. Adam style state for a 65B model would not have fit. This is the clearest modern case where SGD's zero state memory decides what is possible.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below trains a small linear regression with PyTorch's real torch.optim.SGD using mini-batches of 32 with momentum and weight decay. The data has known true weights 2 and −1 and 0.5 so you can check that SGD finds them.

```python
import torch
from torch import nn

torch.manual_seed(0)
X = torch.randn(256, 3)
true_w = torch.tensor([[2.0], [-1.0], [0.5]])
y = X @ true_w + 0.1 * torch.randn(256, 1)

model = nn.Linear(3, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.05, momentum=0.9, weight_decay=1e-4)
loss_fn = nn.MSELoss()

for epoch in range(1, 31):
    perm = torch.randperm(256)
    for i in range(0, 256, 32):
        idx = perm[i:i + 32]
        optimizer.zero_grad()
        loss = loss_fn(model(X[idx]), y[idx])
        loss.backward()
        optimizer.step()
    if epoch % 10 == 0:
        with torch.no_grad():
            full = loss_fn(model(X), y).item()
        print(f"epoch {epoch}: full-data loss {full:.4f}")

print("learned weights:", [round(v, 2) for v in model.weight.data.flatten().tolist()])
print("state per parameter:", list(optimizer.state[model.weight].keys()))
```

Output:

```text
epoch 10: full-data loss 0.0115
epoch 20: full-data loss 0.0106
epoch 30: full-data loss 0.0105
learned weights: [1.98, -1.01, 0.49]
state per parameter: ['momentum_buffer']
```

### 7.2 Code explanation

- torch.manual_seed(0) makes the data and the shuffling repeatable so you get the same output every run.
- torch.randperm shuffles the 256 rows every epoch and the inner loop takes 32 rows at a time. That random mini-batch is what makes it stochastic.
- optimizer.zero_grad() clears old gradients because PyTorch adds new gradients to existing ones by default.
- optimizer.step() applies weight decay then momentum then w = w − lr·v to every parameter.
- The loss settles near 0.0105 rather than zero because the data has noise with variance 0.01 that no model can remove.
- The last line shows the only state SGD with momentum keeps: one momentum_buffer per parameter.

### 7.3 Best coding practices

- Use torch.optim.SGD rather than a hand written loop for real training. It handles momentum and weight decay and parameter groups correctly.
- Start with momentum=0.9. Plain SGD without momentum is rarely the best choice in practice.
- Always pair SGD with a learning rate schedule such as step decay or cosine decay plus a short warmup.
- If you raise the batch size by k times raise the learning rate by about k times as well (the linear scaling rule) and add warmup.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.SGD(params, lr, momentum, dampening, weight_decay, nesterov).
- Keras: keras.optimizers.SGD(learning_rate, momentum, nesterov, weight_decay).
- JAX: optax.sgd(learning_rate, momentum, nesterov).
- Hugging Face Transformers: the Trainer accepts optim="sgd" in TrainingArguments although its default is AdamW.

### 8.2 Frameworks

Every deep learning framework ships SGD and they all follow the same rule. Small details differ. PyTorch applies the learning rate after momentum (v = μ·v + g then w = w − lr·v) while some older papers put the learning rate inside the buffer. With a constant learning rate both give the same result. When the learning rate changes during training they differ slightly so copying hyperparameters across frameworks needs care.

### 8.3 Tools

TensorBoard and Weights & Biases let you plot loss curves of SGD and AdamW runs side by side. The PyTorch learning rate schedulers such as CosineAnnealingLR and OneCycleLR are the tools that matter most when you use SGD.

### 8.4 When to use each

Use SGD with momentum for convolutional vision models and for memory tight setups where optimizer state does not fit. Use AdamW as the default for transformers and LLM fine-tuning. Use plain SGD mainly for teaching or as a baseline to check that a fancier optimizer is really helping.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Plain SGD needs zero extra memory and SGD with momentum needs only one buffer per weight which is half of what Adam needs.
- It has few hyperparameters: learning rate and momentum and weight decay.
- For many vision models it generalises as well as or better than adaptive optimizers.
- Its behaviour is easy to reason about and debug because every step is a simple linear update.

### 9.2 Drawbacks

- One learning rate for all weights makes it slow on loss surfaces with very different curvature in different directions.
- It is sensitive to the learning rate and the schedule. A value that is slightly too high diverges and one that is too low crawls.
- On transformers it usually trains slower and less reliably than AdamW unless tuned with care.
- Without momentum it is very sensitive to noisy mini-batch gradients.

### 9.3 Trade-offs

SGD gives up per weight adaptivity in exchange for minimal memory and simplicity. You pay for that with more time spent tuning the learning rate and schedule.

### 9.4 Common mistakes

- Forgetting optimizer.zero_grad() so gradients from earlier steps keep adding up.
- Using plain SGD without momentum where momentum=0.9 would clearly help.
- Reusing an Adam learning rate such as 1e-4 with SGD. SGD usually needs a much larger learning rate such as 0.01 to 0.1.
- Raising the batch size without raising the learning rate or adding warmup.

---

## 10. Best Practices

### 10.1 Industry standards

The widely used ImageNet ResNet recipe is SGD with momentum 0.9 and weight decay 1e-4 with a starting learning rate of 0.1 for a batch of 256 that is divided by 10 at fixed epochs. This recipe from the ResNet paper is still a common starting point for vision models.

### 10.2 Optimization techniques

Use a short warmup at the start then cosine decay or step decay. Try Nesterov momentum which often gives a small speed up for free. For large batches follow the linear scaling rule from Goyal et al. 2017: multiply the learning rate by the same factor as the batch size.

### 10.3 Performance recommendations

Before you switch optimizers run a small learning rate sweep such as 0.3 then 0.1 then 0.03 then 0.01 for SGD. Then compare the best SGD run against AdamW on the validation set with the same number of steps.

---

## 11. Real Company Usage

### 11.1 Google

Google's DistBelief system (Dean et al. 2012 "Large Scale Distributed Deep Networks") trained very large networks with Downpour SGD. Many worker machines computed gradients asynchronously and sent them to shared parameter servers.

### 11.2 OpenAI

For contrast OpenAI's GPT-3 paper reports training with Adam using β1 = 0.9 and β2 = 0.95 rather than SGD. This shows the general pattern: large language models are trained with Adam style optimizers.

### 11.3 Meta

Facebook AI Research (now Meta) published "Accurate, Large Minibatch SGD: Training ImageNet in 1 Hour" (Goyal et al. 2017). It trained ResNet-50 with SGD and momentum on a batch of 8192 images by scaling the learning rate linearly with the batch size and adding a gradual warmup.

### 11.4 Academic research

The LOMO paper from Fudan University (2023) used plain SGD to fine-tune a 65B parameter LLM on 8 RTX 3090 GPUs because SGD needs no optimizer state.

### 11.5 Amazon

Amazon SageMaker's built-in Linear Learner algorithm exposes an optimizer hyperparameter that can be set to sgd or adam or auto.

### 11.6 Microsoft

Microsoft Research's ResNet paper (He et al. 2015) trained its ImageNet models with SGD with momentum 0.9 and weight decay 0.0001 and a mini-batch of 256.

### 11.7 Production architecture

A typical production setup picks the optimizer by model type. Vision backbones use SGD with momentum and a cosine schedule. Transformers and LLM fine-tuning use AdamW. The optimizer name and every hyperparameter are saved in the training config so a run can be repeated exactly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small optimizer race. Write plain SGD and SGD with momentum and Nesterov SGD from scratch in NumPy and run them on the stretched quadratic from example 6.2. Then check that your momentum version gives exactly the same weights as torch.optim.SGD.

### 12.2 Step-by-step implementation

1. Write a function that returns the gradient of 0.5 × (1·x² + 50·y²).
2. Implement plain SGD and SGD with momentum using v = μ·v + g and w = w − η·v.
3. Count the steps each version needs to reach a loss below 1e-6 for learning rates 0.01 and 0.02 and 0.03.
4. Run torch.optim.SGD with the same settings on a torch tensor and confirm the weights match yours to six decimal places.
5. Plot the path of (x, y) for each optimizer and see how momentum moves along the flat direction.

### 12.3 Production-ready approach

In real training use torch.optim.SGD with momentum=0.9 and a tuned weight decay. Add a learning rate scheduler with warmup and save the optimizer state_dict() in every checkpoint so training can resume with its momentum buffers intact.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using an Adam style learning rate such as 1e-4 with SGD so the loss barely moves. Another is forgetting zero_grad() so gradients pile up and the effective step keeps growing. A third is loading a checkpoint without the optimizer state which resets momentum to zero.

### 13.2 Debugging techniques

If the loss explodes lower the learning rate or add gradient clipping. If it falls very slowly try a higher learning rate or add momentum. Check gradient norms per layer: if a few layers have far larger gradients than others an adaptive optimizer such as AdamW may suit the model better.

### 13.3 Monitoring

Track training loss and validation loss and the current learning rate and the global gradient norm at every logging step. With SGD a flat loss curve right after a learning rate drop is a sign that the schedule needs changing.

### 13.4 Logging

Log the optimizer name and learning rate and momentum and Nesterov flag and weight decay and batch size for every run. Without these an SGD run cannot be reproduced.

### 13.5 Security

Load checkpoints with torch.load(weights_only=True) which is the default in recent PyTorch so a downloaded optimizer or model file cannot run arbitrary code. Keep the optimizer config in the training record of every deployed model.

### 13.6 Cost optimization

Because SGD with momentum stores half the state of Adam you can fit a larger batch or a larger model on the same GPU. For a 7B model with fp32 state that is a 28 GB saving.

---

## 14. Summary

### 14.1 Key takeaways

- SGD updates every weight with w = w − η·g using a mini-batch gradient.
- Momentum adds one buffer v = μ·v + g that speeds up progress along consistent directions.
- Plain SGD keeps no state. SGD with momentum keeps one tensor per parameter. Adam keeps two.
- SGD needs a larger learning rate and a good schedule and is the default for many vision models while AdamW leads for transformers.

### 14.2 Important points to remember

- Start with momentum 0.9 and a learning rate between 0.01 and 0.1.
- Scale the learning rate with the batch size and use warmup.
- Save the optimizer state in checkpoints to keep momentum buffers.
- The next lesson covers Adam the adaptive optimizer that gives each weight its own step size.

### 14.3 Quick revision

SGD moves each weight against its mini-batch gradient by a learning rate sized step. Momentum smooths and speeds up these steps with one extra buffer per weight. It is cheap in memory and strong for vision models but needs careful learning rate tuning. The next lesson covers Adam the adaptive optimizer that gives each weight its own step size.

