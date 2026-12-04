# Learning Rate Scheduler

*AI Engineer › PyTorch › Training Pipeline* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/learning-rate-scheduler

The previous lesson covered early stopping halting training once progress stalls. This final lesson of the Training Pipeline module covers the learning rate scheduler automatically adjusting the optimizer's step size over the course of training instead of leaving it fixed.

![One fixed learning rate for the entire training run learning rate scheduler adjusting it automatically over time resulting in training converges faster and more reliably](../images/learning-rate-scheduler/1785935046382-102631573.png)

*This is exactly what a learning rate scheduler does: adjusting the training step size deliberately over time instead of leaving it fixed the whole run.*

---

## 1. Introduction

### 1.1 What is it?

A learning rate scheduler automatically adjusts an optimizer's learning rate over the course of training following a specific rule rather than keeping it fixed at one value the entire run.

In PyTorch a scheduler is a small object from torch.optim.lr_scheduler that wraps your optimizer. Every time you call scheduler.step() it computes the new learning rate from its rule and writes it into optimizer.param_groups. The optimizer itself does not change. Only the lr value it reads on its next step changes.

### 1.2 Why does it exist?

A learning rate scheduler exists because a single fixed learning rate is rarely ideal throughout training. Large early steps speed up initial progress while smaller later steps let the model fine-tune more precisely.

### 1.3 Why should you learn it?

This closes out the Training Pipeline module building on optimizers covered in the Neural Network Basics module adding a deliberate strategy for how the learning rate changes over time.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Driving fast on an open highway but slowing down carefully while parking in a tight spot uses different speeds for different parts of the journey. A learning rate scheduler gives training that same deliberate situation-appropriate pace.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's model trained with a single fixed learning rate either converged too slowly when the rate was small or bounced around without settling when the rate was large. A learning rate scheduler that started large and gradually decreased solved both problems at once converging both faster and to a better final result.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Optimizers covered in the Neural Network Basics module use a learning rate to control step size. A learning rate scheduler adds a deliberate strategy for how that rate should change over time useful for training that converges faster and more reliably than a fixed rate alone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Decay | Gradually reducing the learning rate as training progresses |
| Step schedule | Multiplying the learning rate by a fixed factor (gamma) every set number of epochs as StepLR does |
| Cosine annealing | Lowering the learning rate along a smooth cosine curve from the start value to a small minimum |
| Warmup | Starting with a small learning rate and raising it over the first steps before the main decay begins |
| Plateau schedule | Lowering the learning rate only when a watched metric such as validation loss stops improving as ReduceLROnPlateau does |
| param_groups | The list inside an optimizer that holds the current lr which the scheduler updates |

### 3.2 Fundamental principles

A fixed learning rate covered under optimizers uses the same step size the entire run. A learning rate scheduler instead adjusts step size deliberately over time.

![A fixed learning rate covered in optimizers using the same step size the entire run compared with learning rate scheduler adjusting step size deliberately over time](../images/learning-rate-scheduler/1785935048478-625280190.png)

*This comparison shows exactly what a scheduler adds: a deliberate strategy for step size instead of one fixed choice for the whole run.*

### 3.3 Important components

- The initial learning rate the starting step size before any scheduling adjustments.
- The decay rule defining exactly how and when the learning rate changes.
- The scheduler object attached to the optimizer automatically applying that rule during training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start training with an initial learning rate.
> - The scheduler follows a rule like decaying every few epochs.
> - The learning rate adjusts automatically as training progresses.
> - The optimizer takes larger early steps and smaller later refining steps.

### 4.2 Internal processing

Each scheduler keeps a counter called last_epoch that goes up by one on every scheduler.step() call. From that counter it computes a new learning rate using its formula. StepLR uses lr = initial_lr × gamma raised to (last_epoch // step_size). CosineAnnealingLR follows a cosine curve between the initial lr and eta_min. The result is written into optimizer.param_groups[i]["lr"] and the optimizer reads it on its next step.

Order matters. Since PyTorch 1.1 the correct order is optimizer.step() first and scheduler.step() after it. Calling them the other way round skips the first value of the schedule and PyTorch prints a warning about it.

![Starting training with an initial learning rate scheduler following a rule like decaying every few epochs learning rate adjusting automatically as training progresses optimizer taking larger early steps and smaller later refining steps](../images/learning-rate-scheduler/1785935050175-991041813.png)

*This flow is exactly the practical process behind using a learning rate scheduler during training.*

### 4.3 Data flow

Reasons to use a learning rate scheduler instead of one fixed rate include taking large fast progress early when far from a good solution taking small careful steps later to fine-tune precisely and often converging faster and to a better final result.

![Why use a learning rate scheduler instead of one fixed rate including taking large fast progress early when far from a good solution taking small careful steps later to fine-tune precisely and often converging faster and to a better final result](../images/learning-rate-scheduler/1785935051937-739533887.png)

*Recognizing these benefits together is exactly what a developer needs to see why a scheduler is a standard widely used part of real training pipelines.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training run needing both fast early progress and precise later tuning has a learning rate scheduler attached to the optimizer. The learning rate adjusts automatically at each scheduled point letting the model converge faster and more reliably than with one fixed rate.

![A training run needing both fast early progress and precise later tuning learning rate scheduler attached to the optimizer learning rate adjusted automatically at each scheduled point model converges faster and more reliably than with one fixed rate](../images/learning-rate-scheduler/1785935053682-906725843.png)

*This end-to-end view is exactly how a learning rate scheduler fits into a real well-tuned training pipeline.*

### 5.2 Component interaction

- The next module covers Model Building constructing linear models MLPs CNNs RNNs LSTMs GRUs and transformers.
- This closes out the Training Pipeline module following the training loop validation loop testing loop saving checkpoints loading checkpoints and early stopping.
- A scheduler has its own state. Save scheduler.state_dict() in your checkpoint and load it back with scheduler.load_state_dict() when resuming or the schedule restarts from the beginning.
- ReduceLROnPlateau reads the validation loss from the validation loop and often works together with early stopping.

### 5.3 Scalability considerations

Learning rate scheduling scales to training runs of any length and longer runs often benefit even more from a well-tuned schedule than short ones.

### 5.4 Where it fits in production

Nearly every production training run uses some form of learning rate scheduling since a well-chosen schedule reliably improves both training speed and final model quality.

---

## 6. Examples

### 6.1 Beginner example

ReduceLROnPlateau does not follow a fixed timetable. It halves the learning rate only after the validation loss has failed to improve for more than patience epochs. Here the losses are typed in by hand so you can see exactly when it reacts. Note that this scheduler needs the metric passed to scheduler.step(val_loss).

```python
import torch
import torch.nn as nn
import torch.optim as optim

model = nn.Linear(3, 1)
optimizer = optim.SGD(model.parameters(), lr=0.1)
scheduler = optim.lr_scheduler.ReduceLROnPlateau(optimizer, mode="min", factor=0.5, patience=2)

val_losses = [0.90, 0.70, 0.65, 0.66, 0.67, 0.66, 0.64, 0.65, 0.66, 0.67]
for epoch, val_loss in enumerate(val_losses, start=1):
    scheduler.step(val_loss)
    print(f"Epoch {epoch}: val_loss = {val_loss:.2f} lr = {optimizer.param_groups[0]['lr']:.4f}")

```

```text
Epoch 1: val_loss = 0.90 lr = 0.1000
Epoch 2: val_loss = 0.70 lr = 0.1000
Epoch 3: val_loss = 0.65 lr = 0.1000
Epoch 4: val_loss = 0.66 lr = 0.1000
Epoch 5: val_loss = 0.67 lr = 0.1000
Epoch 6: val_loss = 0.66 lr = 0.0500
Epoch 7: val_loss = 0.64 lr = 0.0500
Epoch 8: val_loss = 0.65 lr = 0.0500
Epoch 9: val_loss = 0.66 lr = 0.0500
Epoch 10: val_loss = 0.67 lr = 0.0250
```

The best loss is 0.65 at epoch 3. Epochs 4 5 and 6 do not beat it so after the third bad epoch the rate drops to 0.05. Epoch 7 sets a new best of 0.64 and the count starts again.

### 6.2 Intermediate example

Large models are usually trained with a short linear warmup followed by cosine decay. PyTorch builds this by chaining two schedulers with SequentialLR. This schedule is usually stepped after every batch rather than every epoch.

```python
import torch
import torch.nn as nn
import torch.optim as optim
from torch.optim.lr_scheduler import LinearLR, CosineAnnealingLR, SequentialLR

model = nn.Linear(3, 1)
optimizer = optim.AdamW(model.parameters(), lr=1e-3)

warmup_steps = 3
total_steps = 10
warmup = LinearLR(optimizer, start_factor=0.1, end_factor=1.0, total_iters=warmup_steps)
cosine = CosineAnnealingLR(optimizer, T_max=total_steps - warmup_steps, eta_min=1e-5)
scheduler = SequentialLR(optimizer, schedulers=[warmup, cosine], milestones=[warmup_steps])

for step in range(total_steps):
    lr = optimizer.param_groups[0]["lr"]
    optimizer.step()
    scheduler.step()
    print(f"step {step}: lr = {lr:.6f}")

```

```text
step 0: lr = 0.000100
step 1: lr = 0.000400
step 2: lr = 0.000700
step 3: lr = 0.001000
step 4: lr = 0.000951
step 5: lr = 0.000814
step 6: lr = 0.000615
step 7: lr = 0.000395
step 8: lr = 0.000196
step 9: lr = 0.000059
```

The rate climbs from 0.0001 to 0.001 over three steps and then falls smoothly towards the minimum of 0.00001.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team training a large model uses a learning rate scheduler that starts with a brief warmup then gradually decays achieving both fast initial progress and a stable well-converged final model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but complete training loop on synthetic data that uses StepLR. It prints the learning rate used in each epoch and the loss.

```python
import torch
import torch.nn as nn
import torch.optim as optim

torch.manual_seed(0)
X = torch.randn(128, 3)
y = X @ torch.tensor([[2.0], [-1.0], [0.5]]) + 0.1 * torch.randn(128, 1)

model = nn.Linear(3, 1)
optimizer = optim.SGD(model.parameters(), lr=0.1)
scheduler = optim.lr_scheduler.StepLR(optimizer, step_size=2, gamma=0.5)
loss_fn = nn.MSELoss()

for epoch in range(6):
    current_lr = optimizer.param_groups[0]["lr"]
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    scheduler.step()
    print(f"Epoch {epoch + 1}: lr = {current_lr:.4f} loss = {loss.item():.4f}")

```

```text
Epoch 1: lr = 0.1000 loss = 4.4618
Epoch 2: lr = 0.1000 loss = 3.1161
Epoch 3: lr = 0.0500 loss = 2.1803
Epoch 4: lr = 0.0500 loss = 1.8397
Epoch 5: lr = 0.0250 loss = 1.5529
Epoch 6: lr = 0.0250 loss = 1.4296
```

### 7.2 Code explanation

- StepLR multiplies the learning rate by gamma 0.5 every two epochs (step_size 2) so it goes 0.1 0.1 0.05 0.05 0.025 0.025.
- optimizer.step() updates the weights with the current rate and only then scheduler.step() moves the schedule forward.
- The learning rate is read from optimizer.param_groups[0]["lr"] before the step so the printed value is the one actually used in that epoch.
- The loss keeps falling while the steps get smaller which is the behaviour a decay schedule aims for.

### 7.3 Best coding practices

- Call optimizer.step() first and scheduler.step() after it.
- Step epoch based schedulers like StepLR once per epoch and step based ones like OneCycleLR or warmup plus cosine once per batch with total steps set to epochs × batches per epoch.
- Pass the validation metric to ReduceLROnPlateau with scheduler.step(val_loss).
- Save and load scheduler.state_dict() along with the model and optimizer in checkpoints.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing scheduler classes in torch.optim.lr_scheduler such as StepLR MultiStepLR ExponentialLR CosineAnnealingLR OneCycleLR ReduceLROnPlateau LinearLR and SequentialLR.
- Hugging Face Transformers providing helpers such as get_linear_schedule_with_warmup and get_cosine_schedule_with_warmup for fine tuning.
- PyTorch Lightning covered later in this course which steps a scheduler for you when you return it from configure_optimizers.

### 8.2 Frameworks

Large language model training frameworks commonly use a warmup-then-decay schedule as a well-established default strategy.

### 8.3 Tools

Experiment tracking tools commonly plot the learning rate alongside the loss curve making it easy to see how scheduling affected training.

### 8.4 When to use each

Use a step or exponential decay schedule for straightforward cases and a warmup-based schedule for training a very large or sensitive model from scratch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A learning rate scheduler takes large fast progress early when the model is far from a good solution.
- It takes small careful steps later letting the model fine-tune precisely near the end of training.

### 9.2 Drawbacks

- Choosing the wrong scheduling strategy or parameters can hurt training rather than help it.
- Scheduling adds another set of hyperparameters like decay rate and timing that need tuning.

### 9.3 Trade-offs

A learning rate scheduler trades some added tuning complexity for meaningfully faster and more reliable convergence.

### 9.4 Common mistakes

- Forgetting to call scheduler.step() leaving the learning rate fixed despite a scheduler being defined.
- Choosing a decay schedule too aggressive for the training run's length leaving the learning rate far too small too early.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a learning rate scheduler as a standard part of training choosing a strategy matched to the model and training run's specific characteristics.

### 10.2 Optimization techniques

Plot the learning rate curve alongside the loss curve confirming the scheduler is behaving exactly as intended throughout training.

### 10.3 Performance recommendations

Experiment with a couple of different scheduling strategies on a small scale before committing to one for a full expensive training run.

---

## 11. Real Company Usage

### 11.1 Image classification on ImageNet

The original ResNet paper from Microsoft Research trained on ImageNet with SGD and divided the learning rate by 10 whenever the error stopped improving. This is a step schedule and it is still the textbook example of why decay helps.

### 11.2 Large language models

Published training recipes for large language models such as GPT 3 and Meta's Llama models use a linear warmup followed by cosine decay of the learning rate. That is the same shape as the intermediate example above.

### 11.3 Fine tuning with Hugging Face

The Hugging Face Trainer uses a linear decay schedule by default and lets you switch to cosine or add warmup through TrainingArguments. Most fine tuning scripts you will find online rely on this.

### 11.4 Production architecture

A typical production setup stores the schedule type warmup length and peak learning rate in the training config file. The scheduler state is saved in every checkpoint and the learning rate is logged every step to an experiment tracker.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add a learning rate scheduler to a training loop and observe how the learning rate changes over epochs.

### 12.2 Step-by-step implementation

1. Define a model and optimizer with a chosen initial learning rate.
2. Attach a StepLR scheduler that halves the learning rate every few epochs.
3. Run a training loop for several epochs printing the current learning rate each time.
4. Discuss how you would decide on the right decay timing for a longer real training run.

### 12.3 Production-ready approach

A production-ready approach chooses a scheduling strategy matched to the model and training length tests it on a small scale first and monitors the learning rate curve throughout.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is defining a scheduler but forgetting to call scheduler.step() leaving the learning rate fixed the entire run. Two others are calling a per batch scheduler like OneCycleLR only once per epoch so the warmup never finishes and resuming from a checkpoint without the scheduler state so the warmup runs a second time.

### 13.2 Debugging techniques

When a scheduler seems to have no effect print the optimizer's current learning rate at each epoch to confirm it is actually changing.

### 13.3 Monitoring

Monitor the learning rate curve throughout training confirming it follows the intended schedule and correlates sensibly with the loss curve.

### 13.4 Logging

Log the learning rate at every epoch alongside loss supporting later analysis of how scheduling affected training.

### 13.5 Security

A scheduler has no direct security risk. Treat its settings like any other hyperparameter and keep them in a version controlled config so a training run can be reproduced and audited later.

### 13.6 Cost optimization

A well-tuned learning rate schedule often reaches a good result in fewer epochs directly reducing total training compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- A learning rate scheduler adjusts the optimizer's step size automatically over the course of training.
- Large early steps speed up initial progress while smaller later steps allow precise fine-tuning.
- It is a standard widely used technique that often improves both training speed and final model quality.

### 14.2 Important points to remember

- Call optimizer.step() then scheduler.step() at the correct point to actually apply the schedule.
- Choose a scheduling strategy matched to your model and training run's length.
- The next module covers Model Building starting with linear models.

### 14.3 Quick revision

A learning rate scheduler automatically adjusts the optimizer's step size over training taking large early steps and small later ones for faster more reliable convergence. Common choices are StepLR ReduceLROnPlateau and warmup plus cosine. The next module covers Model Building starting with linear models.

