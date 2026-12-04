# Learning Rate Scheduling

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/learning-rate-scheduling

The previous lessons covered Adam AdamW and Nadam. They adapt the step size of each weight but they still multiply everything by one base learning rate η that you choose before training. Learning rate scheduling changes η itself as training goes on.

![A high learning rate early in training gradually reduced to a low learning rate late in training](../images/learning-rate-scheduling/1785843049041-127874089.png)

*This is exactly what learning rate scheduling does: it adjusts the learning rate over the course of training rather than keeping it fixed.*

---

## 1. Introduction

### 1.1 What is it?

A learning rate schedule is a rule that sets the base learning rate at every step or epoch. Common rules lower it in steps or smoothly along a curve. Many also start with a short warmup where the rate climbs from near zero. The optimizer then uses the scheduled value exactly as it would use a fixed one.

### 1.2 Why does it exist?

One fixed learning rate is a compromise. A large rate makes fast progress early but near the minimum it keeps the weights bouncing because each mini-batch gradient is noisy. A small rate settles nicely but wastes the early epochs. At the very start a large rate can also blow up training before Adam's averages have settled. Schedules give a high rate when it helps and a low one when it helps.

### 1.3 Why should you learn it?

Almost every serious training recipe uses a schedule. ResNets used step decay. Transformers and large language models use warmup followed by cosine or linear decay. Fine-tuning scripts in Hugging Face set one up for you. You need to read and debug these settings in any real project.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Parking a car uses large steering movements from a distance and small careful adjustments once close to the spot. Learning rate scheduling applies this same idea large steps early and small steps later to model training.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trains a model with a fixed learning rate. The loss drops fast and then flattens while still jumping up and down from batch to batch. Lowering the rate from the start makes the first epochs painfully slow. A schedule that keeps the high rate for the early epochs and then reduces it lets them have both.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without learning rate scheduling teams would have to compromise on one fixed value that is never quite right for every stage of training.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Learning rate schedule | A rule that changes the base learning rate during training |
| Step decay | Multiply the rate by a factor γ such as 0.1 or 0.5 every fixed number of epochs |
| Exponential decay | Multiply the rate by γ every epoch so it shrinks smoothly |
| Cosine annealing | Lower the rate along half a cosine curve from the peak to a minimum |
| Warmup | Start with a very small rate and increase it linearly to the peak over the first steps |
| Reduce on plateau | Lower the rate only when a validation metric stops improving |

### 3.2 Fundamental principles

A learning rate schedule adjusts the learning rate value at each step or epoch following a predefined rule rather than keeping it constant.

Write η0 for the base rate and t for the step or epoch. Step decay is ηt = η0·γ^floor(t / s) for a step size s. Exponential decay is ηt = η0·γ^t. Cosine annealing over T steps is ηt = ηmin + 0.5·(η0 − ηmin)·(1 + cos(π·t / T)). Linear warmup over W steps is ηt = η0·t / W for t below W. Real recipes usually join a warmup to one of the decay rules.

![Step decay dropping the learning rate at fixed points exponential decay shrinking it smoothly and warmup starting small then ramping up all forming a learning rate schedule](../images/learning-rate-scheduling/1785760703537-745633105.png)

*Different schedule types suit different training situations and many production setups combine more than one.*

### 3.3 Important components

- The base or peak learning rate. The schedule scales it up or down.
- The schedule rule and its settings such as γ step size warmup steps and total steps.
- The unit of time. Some schedulers are stepped once per epoch and others once per batch.
- The optimizer. Any optimizer from this module works with any scheduler.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a base learning rate and a schedule type such as step decay or exponential decay.
> - At each epoch or step calculate the current learning rate using the schedule rule.
> - Pass this current learning rate value into the optimizer for that step.
> - Continue adjusting the learning rate throughout training according to the schedule.

### 4.2 Internal processing

In PyTorch a scheduler wraps the optimizer. Every call to scheduler.step() computes the next rate and writes it into optimizer.param_groups[i]["lr"]. The optimizer reads that value at its next step. Since PyTorch 1.1 you must call optimizer.step() before scheduler.step() or the first value of the schedule is skipped and PyTorch prints a warning.

### 4.3 Data flow

The step or epoch counter flows into the schedule rule. The rule writes a learning rate into the optimizer. The optimizer uses it for the next update. ReduceLROnPlateau is different. It reads a validation metric that you pass to scheduler.step(val_loss).

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Early training benefits from large steps for fast rough progress. Later training benefits from small steps for fine-tuned convergence. A learning rate schedule automates this transition.

![Early training using large steps for fast rough progress later training using small steps for fine-tuned convergence and the learning rate schedule automating this transition](../images/learning-rate-scheduling/1785760705108-753360893.png)

*This transition from large to small steps is the core idea behind most learning rate schedules.*

### 5.2 Component interaction

- Learning rate scheduling works on top of any optimizer covered in this module including gradient descent momentum and Adam.
- It interacts directly with the training loop updating the learning rate at each epoch or step.
- Weight initialization covered next sets the starting point that training then improves upon using these techniques.

### 5.3 Scalability considerations

Learning rate scheduling adds negligible computational cost since it only requires recalculating one number at each step.

### 5.4 Where it fits in production

Schedules are standard in production training. Vision models often use step or cosine decay over a fixed number of epochs. Language models use warmup with cosine or linear decay over a fixed number of tokens.

---

## 6. Examples

### 6.1 Beginner example

Train a linear model with mini-batch SGD at a fixed rate of 0.1. Then train it again with StepLR that multiplies the rate by 0.3 every 10 epochs. Both use the same seed and data. The noise in the targets gives a best possible loss of about 0.01.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(1000, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(1000, 1)

def train(use_schedule):
    torch.manual_seed(1)
    model = nn.Linear(4, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
    scheduler = torch.optim.lr_scheduler.StepLR(optimizer, step_size=10, gamma=0.3)
    loss_fn = nn.MSELoss()
    for epoch in range(40):
        perm = torch.randperm(1000)
        for i in range(0, 1000, 10):
            idx = perm[i:i + 10]
            optimizer.zero_grad()
            loss_fn(model(X[idx]), y[idx]).backward()
            optimizer.step()
        if use_schedule:
            scheduler.step()
    with torch.no_grad():
        full_loss = loss_fn(model(X), y).item()
    return full_loss, optimizer.param_groups[0]["lr"]

for name, flag in [("Fixed lr 0.1", False), ("StepLR", True)]:
    loss, lr = train(flag)
    print(f"{name:13s} full data loss = {loss:.5f}   final lr = {lr:.5f}")
```

```text
Fixed lr 0.1  full data loss = 0.01043   final lr = 0.10000
StepLR        full data loss = 0.00965   final lr = 0.00081
```

The fixed rate stays above the noise level because each small batch keeps pushing the weights around the minimum. The decayed rate of 0.0008 at the end lets the weights settle and the loss reaches the noise level. The gap looks small here because the problem is easy. On deep networks the drop after each decay is often clearly visible on the loss curve.

### 6.2 Intermediate example

Large models usually use a linear warmup followed by cosine decay to 10 percent of the peak. LambdaLR lets you write any such rule as a function of the step. Here the peak is 3e-4 with 100 warmup steps out of 1000.

```python
import math
import torch
import torch.nn as nn

model = nn.Linear(10, 1)
optimizer = torch.optim.AdamW(model.parameters(), lr=3e-4)

total_steps = 1000
warmup_steps = 100
min_ratio = 0.1

def lr_lambda(step):
    if step < warmup_steps:
        return (step + 1) / warmup_steps
    progress = (step - warmup_steps) / (total_steps - warmup_steps)
    cosine = 0.5 * (1 + math.cos(math.pi * progress))
    return min_ratio + (1 - min_ratio) * cosine

scheduler = torch.optim.lr_scheduler.LambdaLR(optimizer, lr_lambda)

for step in range(total_steps):
    optimizer.step()
    scheduler.step()
    if step in (0, 49, 99, 549, 999):
        print(f"after step {step + 1:4d}  lr = {scheduler.get_last_lr()[0]:.2e}")
```

```text
after step    1  lr = 6.00e-06
after step   50  lr = 1.53e-04
after step  100  lr = 3.00e-04
after step  550  lr = 1.65e-04
after step 1000  lr = 3.00e-05
```

The rate climbs to the peak 3e-4 at step 100. It is halfway down at about step 550 and ends at 3e-5 which is 10 percent of the peak. The Hugging Face function get_cosine_schedule_with_warmup gives the same shape without the floor at 10 percent.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 2 models were trained with AdamW using 2000 warmup steps and cosine decay down to 10 percent of the peak learning rate. The original Transformer paper used a warmup of 4000 steps followed by decay proportional to one over the square root of the step number.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. It uses Adam with StepLR that halves the rate every 30 epochs and prints the loss and the next learning rate at a few points.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.Adam(model.parameters(), lr=0.1)
scheduler = torch.optim.lr_scheduler.StepLR(optimizer, step_size=30, gamma=0.5)
loss_fn = nn.MSELoss()

for epoch in range(100):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    scheduler.step()
    if epoch in (0, 29, 59, 99):
        print(f"end of epoch {epoch + 1:3d}  loss = {loss.item():.4f}  next lr = {scheduler.get_last_lr()[0]:.4f}")
```

```text
end of epoch   1  loss = 11.7491  next lr = 0.1000
end of epoch  30  loss = 0.2002  next lr = 0.0500
end of epoch  60  loss = 0.0158  next lr = 0.0250
end of epoch 100  loss = 0.0117  next lr = 0.0125
```

### 7.2 Code explanation

- StepLR(step_size=30 gamma=0.5) halves the learning rate after every 30 calls to scheduler.step().
- scheduler.step() is called once per epoch after optimizer.step(). Calling it per batch would make the decay 100 times faster here.
- get_last_lr() returns the rate that the next optimizer step will use.
- The rate goes 0.1 then 0.05 then 0.025 then 0.0125 and the loss settles near the noise level of about 0.011.

### 7.3 Best coding practices

- Decide whether your scheduler steps per epoch or per batch and call it in the right place.
- Always call optimizer.step() before scheduler.step().
- Save scheduler.state_dict() in checkpoints so resumed runs continue the same schedule.
- Log the learning rate every step or epoch next to the loss.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch torch.optim.lr_scheduler: StepLR MultiStepLR ExponentialLR CosineAnnealingLR CosineAnnealingWarmRestarts OneCycleLR LinearLR SequentialLR LambdaLR and ReduceLROnPlateau.
- Hugging Face transformers: get_linear_schedule_with_warmup and get_cosine_schedule_with_warmup and the lr_scheduler_type option of TrainingArguments.
- Keras: keras.optimizers.schedules such as ExponentialDecay and CosineDecay with an optional warmup and the ReduceLROnPlateau callback.
- JAX: optax.warmup_cosine_decay_schedule and other schedule functions.

### 8.2 Frameworks

PyTorch Lightning and the Hugging Face Trainer create the scheduler for you and step it at the right time. In plain PyTorch you call it yourself.

### 8.3 Tools

Weights and Biases and TensorBoard can plot the learning rate next to the loss. Most loss jumps and plateaus line up with a point on the schedule.

### 8.4 When to use each

Use warmup plus cosine or linear decay for transformers and any training with Adam at a large batch size. Use step decay or cosine for classic CNN training with SGD. Use ReduceLROnPlateau when you do not know the training length in advance.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Faster early progress and a lower final loss than a single fixed rate.
- Warmup prevents early blow-ups in large models.
- Adds almost no computation.

### 9.2 Drawbacks

- Adds settings such as warmup length decay factor and total steps that need tuning.
- Many schedules need the total training length in advance.
- Wrong stepping such as per batch instead of per epoch silently changes the schedule.

### 9.3 Trade-offs

Learning rate scheduling trades a small amount of extra tuning effort for often meaningfully better training results. Most large-scale training setups consider this trade worthwhile.

### 9.4 Common mistakes

- Decaying the learning rate too aggressively so training stalls early.
- Forgetting to call scheduler.step() so the rate never changes.
- Calling scheduler.step() per batch for a scheduler sized in epochs.
- Not saving the scheduler state so a resumed run restarts the warmup.

---

## 10. Best Practices

### 10.1 Industry standards

Linear warmup followed by cosine decay is the common standard for training large models. Warmup is often 1 to 5 percent of the total steps.

### 10.2 Optimization techniques

Tune the schedule based on validation performance watching for signs of stalled progress or instability.

### 10.3 Performance recommendations

Combine learning rate scheduling with a well-chosen optimizer such as Adam or AdamW covered earlier in this module for the best overall results.

---

## 11. Real Company Usage

### 11.1 ResNet at Microsoft Research 2015

The ResNet paper by He et al. trained with SGD starting at learning rate 0.1. The rate was divided by 10 whenever the error plateaued. This classic step decay is still a common baseline.

### 11.2 Facebook large batch training 2017

Accurate Large Minibatch SGD by Goyal et al. trained ResNet-50 on ImageNet in one hour with batch size 8192. It scaled the learning rate with the batch size and used a 5 epoch gradual warmup to keep early training stable.

### 11.3 Google Transformer 2017

Attention Is All You Need increased the rate linearly for 4000 warmup steps and then decreased it in proportion to one over the square root of the step number.

### 11.4 SGDR and 1cycle

Loshchilov and Hutter introduced cosine annealing with warm restarts (SGDR 2016). Leslie Smith introduced the 1cycle policy (2018) that PyTorch provides as OneCycleLR.

### 11.5 Meta Llama 2 2023

Llama 2 used 2000 warmup steps then cosine decay to 10 percent of the peak rate. Some later models use warmup then a long constant phase and a short final decay so training can be extended.

### 11.6 Production architecture

A typical large model training job combines AdamW with warmup and cosine decay and gradient clipping. The scheduler state is saved in every checkpoint so a restarted job continues exactly where it stopped.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a fixed learning rate with step decay and with warmup plus cosine on the same small network.

### 12.2 Step-by-step implementation

1. Train a small network with a fixed learning rate and record the loss every epoch.
2. Train the same network with StepLR using the same peak rate and seed.
3. Train it again with a LambdaLR warmup plus cosine schedule as in example 6.2.
4. Plot all three loss curves with their learning rate curves and explain each drop.

### 12.3 Production-ready approach

A production-ready approach picks the schedule together with the optimizer and the total number of steps. It logs the rate at every step and saves the scheduler state with each checkpoint.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to call scheduler.step() so the rate silently stays fixed. Another is stepping an epoch-based scheduler inside the batch loop which finishes the whole schedule in the first epoch.

### 13.2 Debugging techniques

If training does not behave as expected print optimizer.param_groups[0]["lr"] every epoch and compare it with the curve you intended.

### 13.3 Monitoring

Monitor the learning rate curve alongside the loss curve to catch scheduling issues early.

### 13.4 Logging

Log the schedule type the peak rate the warmup steps and the current rate at every step for every run.

### 13.5 Security

The scheduler has no special security risk. Its state lives in checkpoints so protect checkpoints like any other model file.

### 13.6 Cost optimization

A good learning rate schedule can reduce the number of epochs needed to reach a target quality lowering overall training cost.

---

## 14. Summary

### 14.1 Key takeaways

- Learning rate scheduling changes the base learning rate during training instead of keeping it fixed.
- Common schedules are step decay exponential decay cosine annealing warmup and reduce on plateau.
- Any optimizer from this module can be combined with any schedule.

### 14.2 Important points to remember

- Large rates suit early training and small rates suit the end.
- Warmup stabilises the first steps of large models.
- Call optimizer.step() before scheduler.step() and check the rate in your logs.

### 14.3 Quick revision

Learning rate scheduling adjusts the base learning rate over training. It usually warms up briefly and then decays and it works on top of any optimizer covered in this module. This closes out backpropagation and optimization. The next module covers weight initialization starting with random initialization which sets the starting point that all of this training improves upon.

