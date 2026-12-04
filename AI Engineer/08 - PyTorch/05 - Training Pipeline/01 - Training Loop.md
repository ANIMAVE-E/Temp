# Training Loop

*AI Engineer › PyTorch › Training Pipeline* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/training-loop

This module moves from the single training steps you ran in the Building a Neural Network lesson into the full training pipeline. This lesson covers the training loop which repeats that step across every batch from a DataLoader and across many epochs.

![A single manual training step covered earlier training loop repeating it across every batch and epoch resulting in model gradually improves over the whole dataset](../images/training-loop/1785934545107-911957285.png)

*This is exactly what a training loop does: taking one manual training step and repeating it automatically across an entire dataset many times over.*

---

## 1. Introduction

### 1.1 What is it?

A training loop repeats the forward pass loss computation backward pass and optimizer step across every batch in a dataset and across many epochs gradually improving a model's weights.

### 1.2 Why does it exist?

A training loop exists because a single manual training step covered at the end of the Neural Network Basics module only improves a model slightly. Real training needs that step repeated thousands of times across real data.

### 1.3 Why should you learn it?

This starts the Training Pipeline module and joins the two previous modules. Neural Network Basics gave you a model a loss and an optimizer. Data Loading gave you a DataLoader that yields batches. The training loop is where they meet. Every later lesson in this module adds to this loop with validation testing checkpoints and learning rate schedules.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Practicing a musical piece once barely improves your performance but repeating that same practice session daily over weeks builds real skill. A training loop gives a model that same repeated cumulative practice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team manually ran a single training step by hand to test their model setup and it barely changed the loss at all worrying them the model was broken. Wrapping that same step in a proper training loop across the full dataset for several epochs showed the loss steadily decreasing confirming the setup was correct all along.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Building a Neural Network lesson ran the training step on all the data at once. Real datasets are too big for that so the step has to run once per batch for many epochs. The training loop is that repetition written in a clean reusable way.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Epoch | One complete pass through the entire training dataset |
| Training step | zero_grad then forward then loss then backward then optimizer step for one batch |
| Steps per epoch | Number of batches in one epoch. len(loader) gives it |
| model.train() | Puts layers like Dropout and BatchNorm into training mode. Call it at the start of each training epoch |
| Device | Where tensors live such as cpu or cuda. The model and each batch must be on the same device |
| Gradient clipping | Scaling gradients down when their total norm is above a limit to avoid huge updates |
| Loss curve | The trend of loss values across steps or epochs showing whether the model is learning |

### 3.2 Fundamental principles

One step moves the weights a little in the direction that lowers the loss on one batch. Each batch is a different sample of the data so the steps point in slightly different directions. Over many steps and epochs these small moves add up and the loss on the whole dataset falls. Shuffling the data each epoch stops the model from seeing batches in the same order every time.

![One manual training step covered earlier improving the model a tiny amount compared with training loop repeating that step thousands of times across real data](../images/training-loop/1785934547309-717954821.png)

*This comparison shows exactly what a training loop adds: not a new concept but the automated repetition that turns one step into genuine learning.*

### 3.3 Important components

- The epoch loop controlling how many full passes through the dataset occur.
- The batch loop iterating over every batch a DataLoader provides within one epoch.
- The per step logic of zero_grad forward loss backward and step for each batch.
- Bookkeeping such as moving batches to the device and recording the average loss per epoch.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Loop over every epoch a chosen number of times.
> - Inside each epoch loop over every batch from the DataLoader.
> - Run forward pass compute loss backward pass and optimizer step.
> - Repeat until the model's loss converges to a good value.

### 4.2 Internal processing

At the start of each epoch model.train() switches on training behaviour and iterating the DataLoader reshuffles the data. For each batch the inputs and targets move to the device. zero_grad clears old gradients and the forward pass builds a fresh graph. backward fills new gradients and then frees that graph. optimizer.step() updates the weights. The loss is turned into a Python float with .item() for logging so no graph is kept alive between steps.

![Looping over every epoch a chosen number of times inside each epoch looping over every batch from the DataLoader running forward pass compute loss backward pass and optimizer step repeat until the model's loss converges to a good value](../images/training-loop/1785934549252-28767032.png)

*This flow is exactly the practical process behind a real complete PyTorch training loop.*

### 4.3 Data flow

Batches flow from the DataLoader to the device into the model and then into the loss. Gradients flow back from the loss into each weight. The optimizer changes the weights in place so the next batch sees the updated model. Only small numbers such as the loss value leave the loop to be printed or logged.

![Why a structured training loop matters so much including automating thousands of repetitive training steps reliably giving a consistent place to track loss and progress and forming the backbone every real PyTorch project relies on](../images/training-loop/1785934550935-429332956.png)

*Recognizing these benefits together is exactly what a developer needs to see why the training loop is the true core of any deep learning project.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model and dataset ready for full-scale training has a training loop iterate over epochs and batches from the DataLoader. Each batch runs a full forward loss backward and optimizer step producing a trained model after enough epochs complete.

![A model and dataset ready for full-scale training training loop iterating over epochs and batches from the DataLoader each batch running a full forward loss backward and optimizer step trained model emerges after enough epochs complete](../images/training-loop/1785934552672-40634558.png)

*This end-to-end view is exactly how a training loop fits into a real project turning a model and dataset into a genuinely trained model.*

### 5.2 Component interaction

- The next lesson covers validation loop checking the model's performance on unseen data during training.
- This starts the Training Pipeline module building on building a neural network and DataLoader both covered in earlier modules.
- It also connects to the learning rate scheduler covered later in this module that adjusts training behavior across the epochs a training loop runs.

### 5.3 Scalability considerations

The structure stays the same from a toy dataset to training across many GPUs. What changes at scale is added inside the same loop such as mixed precision gradient accumulation and distributed data parallel training covered in the Model Optimization module.

### 5.4 Where it fits in production

Production training scripts wrap this loop with validation checkpoints and logging. Frameworks like PyTorch Lightning and the Hugging Face Trainer run the same loop for you but the steps inside are the ones in this lesson.

---

## 6. Examples

### 6.1 Beginner example

A minimal training loop over a DataLoader. The model learns y = 2x + 1 from 64 points in batches of 16 so each epoch has 4 steps. After 20 epochs the weight and bias are close to 2 and 1.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
x = torch.linspace(-1, 1, 64).unsqueeze(1)
y = 2 * x + 1
loader = DataLoader(TensorDataset(x, y), batch_size=16, shuffle=True)

model = nn.Linear(1, 1)
loss_fn = nn.MSELoss()
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)

for epoch in range(1, 21):
    for x_batch, y_batch in loader:
        optimizer.zero_grad()
        loss = loss_fn(model(x_batch), y_batch)
        loss.backward()
        optimizer.step()
    if epoch % 5 == 0:
        print(f"epoch {epoch} last batch loss {loss.item():.4f}")

print("learned weight and bias:", round(model.weight.item(), 3), round(model.bias.item(), 3))
```

```text
epoch 5 last batch loss 0.1055
epoch 10 last batch loss 0.0061
epoch 15 last batch loss 0.0003
epoch 20 last batch loss 0.0000
learned weight and bias: 1.993 1.0
```

### 6.2 Intermediate example

Move one epoch into a function and track the mean loss per epoch weighted by batch size. Keeping the returned values in a history list gives you the data for a loss curve.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

def train_one_epoch(model, loader, loss_fn, optimizer):
    model.train()
    total, count = 0.0, 0
    for x_batch, y_batch in loader:
        optimizer.zero_grad()
        loss = loss_fn(model(x_batch), y_batch)
        loss.backward()
        optimizer.step()
        total += loss.item() * len(x_batch)
        count += len(x_batch)
    return total / count

torch.manual_seed(0)
x = torch.randn(250, 3)
y = (x @ torch.tensor([[1.5], [-2.0], [0.5]])) + 0.1 * torch.randn(250, 1)
loader = DataLoader(TensorDataset(x, y), batch_size=32, shuffle=True)

model = nn.Sequential(nn.Linear(3, 16), nn.ReLU(), nn.Linear(16, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

history = []
for epoch in range(1, 9):
    history.append(train_one_epoch(model, loader, nn.MSELoss(), optimizer))
    print(f"epoch {epoch} mean loss {history[-1]:.4f}")
```

```text
epoch 1 mean loss 5.2585
epoch 2 mean loss 3.6028
epoch 3 mean loss 1.9881
epoch 4 mean loss 0.8128
epoch 5 mean loss 0.2318
epoch 6 mean loss 0.1283
epoch 7 mean loss 0.1344
epoch 8 mean loss 0.0997
```

The loss does not fall smoothly every epoch. Small bumps like epoch 7 are normal because each epoch sees the batches in a different shuffled order.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The torchvision reference script for ImageNet classification has a train_one_epoch function with this same shape. It sets model.train() loops over the DataLoader moves each batch to the GPU runs the step and logs the loss and learning rate while an outer loop runs it for 90 epochs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training loop with the pieces real projects add: model.train() device handling a check for nan loss gradient clipping and a history of epoch losses. The labels depend on whether two features have the same sign which needs a non linear model.

```python
import math
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

def train_one_epoch(model, loader, loss_fn, optimizer, device, max_grad_norm=1.0):
    model.train()
    total, count = 0.0, 0
    for x_batch, y_batch in loader:
        x_batch, y_batch = x_batch.to(device), y_batch.to(device)
        optimizer.zero_grad()
        loss = loss_fn(model(x_batch), y_batch)
        if not math.isfinite(loss.item()):
            raise RuntimeError("loss became nan or inf, stop and lower the learning rate")
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), max_grad_norm)
        optimizer.step()
        total += loss.item() * len(x_batch)
        count += len(x_batch)
    return total / count

def train(model, loader, loss_fn, optimizer, num_epochs, device):
    model.to(device)
    history = []
    for epoch in range(1, num_epochs + 1):
        epoch_loss = train_one_epoch(model, loader, loss_fn, optimizer, device)
        history.append(epoch_loss)
        print(f"Epoch {epoch}: mean loss = {epoch_loss:.4f}")
    return history

if __name__ == "__main__":
    torch.manual_seed(0)
    device = "cuda" if torch.cuda.is_available() else "cpu"

    features = torch.randn(400, 4)
    labels = (features[:, 0] * features[:, 1] > 0).long()
    loader = DataLoader(TensorDataset(features, labels), batch_size=32, shuffle=True)

    model = nn.Sequential(nn.Linear(4, 32), nn.ReLU(), nn.Linear(32, 2))
    loss_fn = nn.CrossEntropyLoss()
    optimizer = torch.optim.AdamW(model.parameters(), lr=0.01)

    history = train(model, loader, loss_fn, optimizer, num_epochs=6, device=device)
    print("loss went down:", history[-1] < history[0])
```

```text
Epoch 1: mean loss = 0.6838
Epoch 2: mean loss = 0.5791
Epoch 3: mean loss = 0.4630
Epoch 4: mean loss = 0.3521
Epoch 5: mean loss = 0.2718
Epoch 6: mean loss = 0.2209
loss went down: True
```

### 7.2 Code explanation

- train is the outer epoch loop and train_one_epoch is the inner batch loop.
- model.to(device) and x_batch.to(device) keep the model and data on the same device so the same code runs on CPU or GPU.
- The nan check stops training early instead of wasting hours on a broken run.
- clip_grad_norm_ limits the total gradient size to 1.0 before the optimizer step.
- The epoch loss is weighted by batch size so the smaller last batch is counted fairly.

### 7.3 Best coding practices

- Put one epoch in its own function and call it from an outer loop so validation can be added between epochs in the next lesson.
- Call model.train() at the start of every epoch because validation will switch the model to eval mode.
- Use loss.item() for logging never the loss tensor itself.
- Seed the random generators when you need repeatable runs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing DataLoader loss functions optimizers and torch.nn.utils.clip_grad_norm_ for the loop.
- PyTorch Lightning covered later in this course runs this loop for you from a training_step method.
- Hugging Face Accelerate lets the same hand written loop run on several GPUs or in mixed precision with few changes.

### 8.2 Frameworks

Experiment trackers such as Weights & Biases and MLflow are called inside the loop to log the loss and learning rate each step or epoch.

### 8.3 Tools

TensorBoard covered in the PyTorch Ecosystem module plots the loss curve from values written with SummaryWriter.add_scalar inside the loop. tqdm adds a progress bar around the DataLoader.

### 8.4 When to use each

Write a manual training loop when you need full control over training details and use a framework like PyTorch Lightning when reducing boilerplate matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A training loop automates thousands of repetitive training steps reliably and consistently.
- It gives a clear consistent place to track loss and other training metrics over time.

### 9.2 Drawbacks

- A hand-written training loop can accumulate a lot of boilerplate code as more features like checkpointing are added.
- A bug in the training loop like a missing zero_grad can silently corrupt an entire training run.

### 9.3 Trade-offs

A manual training loop trades some added boilerplate for complete transparent control over exactly how training proceeds.

### 9.4 Common mistakes

- Forgetting zero_grad inside the loop so gradients accumulate across batches.
- Adding the loss tensor to a running total instead of loss.item() which keeps every graph in memory.
- Forgetting model.train() after a validation pass so Dropout stays off for the rest of training.
- Leaving the batch on the CPU while the model is on the GPU which raises a device mismatch error.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice splits the loop into train_one_epoch and evaluate functions logs the loss and learning rate every N steps and saves a checkpoint at the end of each epoch.

### 10.2 Optimization techniques

Before a full run train for a few epochs on a small subset and check that the loss falls. Gradient clipping with a max norm around 1.0 is a cheap safety net for models that sometimes produce very large gradients.

### 10.3 Performance recommendations

Avoid calling .item() or printing on every step in large runs because each call waits for the GPU. Log every 50 or 100 steps instead. Use pin_memory=True and num_workers in the DataLoader so the GPU does not wait for data.

---

## 11. Real Company Usage

### 11.1 torchvision

The torchvision classification reference script defines train_one_epoch and evaluate functions and calls them from an epoch loop the same structure taught here.

### 11.2 Hugging Face

The Transformers Trainer runs this loop internally and its documentation also shows how to write the loop by hand with Accelerate for full control.

### 11.3 PyTorch Lightning

Lightning's Trainer runs the epoch and batch loops and calls zero_grad backward and step around your training_step method.

### 11.4 Meta

Meta's open source fairseq and torchtune libraries train models with explicit epoch and step loops that add checkpointing and logging around the same core step.

### 11.5 Karpathy's nanoGPT

The popular nanoGPT repository trains GPT-2 sized models with a single hand written training loop that adds gradient accumulation clipping and a learning rate schedule.

### 11.6 PyTorch tutorials

The official PyTorch Quickstart defines train and test functions and calls them once per epoch the same split this module follows.

### 11.7 Production architecture

A typical production setup wraps the training loop with validation checkpointing and logging covered later in this module and runs it as a job that can resume from the last checkpoint if a machine fails.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a reusable training loop and use it to train a small classifier on synthetic data.

### 12.2 Step-by-step implementation

1. Create 500 examples with a non linear label rule and wrap them in a DataLoader with shuffle=True.
2. Write train_one_epoch that returns the weighted mean loss and a train function that loops over epochs.
3. Train an MLP with CrossEntropyLoss and AdamW for 10 epochs and store the history.
4. Plot the history with matplotlib and then rerun with a learning rate 100 times larger to see what a bad loss curve looks like.

### 12.3 Production-ready approach

A production-ready approach moves every setting into a config adds device handling nan checks and gradient clipping and leaves a clear place for the validation loop and checkpoints that the next lessons add.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Besides forgetting zero_grad a common memory bug is summing loss tensors for logging. Each loss tensor holds on to its whole graph so memory grows every step. Use loss.item() which returns a plain float.

```python
import torch
import torch.nn as nn

model = nn.Linear(3, 1)
x, y = torch.randn(8, 3), torch.randn(8, 1)

total_loss = 0.0
for _ in range(3):
    loss = nn.MSELoss()(model(x), y)
    total_loss += loss
print("tensor total keeps the graph:", total_loss.requires_grad)

total_loss = 0.0
for _ in range(3):
    loss = nn.MSELoss()(model(x), y)
    total_loss += loss.item()
print("item() gives a plain float:", type(total_loss).__name__)
```

```text
tensor total keeps the graph: True
item() gives a plain float: float
```

### 13.2 Debugging techniques

When loss does not decrease first check the order zero_grad forward loss backward step. Then try to overfit a single batch. If that fails the bug is in the model loss or optimizer. If it works but full training does not try a smaller learning rate or check the data and labels.

### 13.3 Monitoring

Monitor the loss curve throughout training. A steady fall is healthy. A sudden spike can come from a bad batch or a too high learning rate. A flat line from the start usually means a bug or a learning rate that is far too low.

### 13.4 Logging

Log the loss every few steps and the mean loss per epoch together with the step number the learning rate and the time per epoch. These are the numbers you need to compare two runs.

### 13.5 Security

Training jobs often run on shared clusters. Do not print raw batches of personal data to logs and keep the loop's checkpoints and logs in storage only the team can read.

### 13.6 Cost optimization

Run a few epochs on a small subset before a long GPU run and add the nan check so a diverged run stops early instead of burning hours of compute.

---

## 14. Summary

### 14.1 Key takeaways

- A training loop repeats the training step across every batch and epoch gradually improving the model.
- Each step is zero_grad forward loss backward and step with the batch on the same device as the model.
- Track the mean epoch loss with loss.item() and keep the loop split into functions so validation can be added next.

### 14.2 Important points to remember

- Always call zero_grad before backward on each training step.
- Track and log loss consistently throughout training.
- The next lesson covers validation loop checking the model's performance on unseen data during training.

### 14.3 Quick revision

A training loop repeats the core forward loss backward and optimizer step across every batch and epoch gradually improving a model over real data. The next lesson covers validation loop checking the model's performance on unseen data during training.

