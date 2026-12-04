# Epochs

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/epochs

The previous module covered normalization techniques for keeping signals stable as they flow through a network. This module covers the practical mechanics of running training itself starting with epochs the basic unit of measuring training progress.

![One complete pass through the entire training dataset defining one epoch](../images/epochs/1785843245060-610750066.png)

*This is exactly what an epoch is: one full pass through the entire training dataset.*

---

## 1. Introduction

### 1.1 What is it?

An epoch is one complete pass through the entire training dataset during model training.

### 1.2 Why does it exist?

One pass is rarely enough. Each weight update uses only a small step of gradient descent so a model usually needs to see the training data several times before the loss settles. Counting passes gives a simple unit for how much training happened that does not depend on how the data was split into chunks.

### 1.3 Why should you learn it?

Epochs are one of the most basic and frequently used units in describing and configuring training appearing in nearly every training script and experiment.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading through an entire textbook once rarely leads to full understanding. Reading through it several times each pass reinforcing and refining understanding works much better. Training a model works the same way with each epoch being one complete read-through of the training data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs a consistent comparable way to describe how long a model was trained regardless of dataset size. Counting epochs gives a standard unit that works across different datasets and tasks.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the concept of an epoch it would be much harder to communicate and compare how much training a model has actually undergone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Epoch | One complete pass through the entire training dataset |
| Step or update | One weight update from one chunk of data. An epoch contains many steps |
| Steps per epoch | Dataset size divided by batch size rounded up. 50,000 images with batch size 128 gives 391 steps |
| Training duration | Often measured in epochs for small datasets and in steps or tokens for very large ones |
| Convergence | The point where additional epochs stop meaningfully improving the model |

### 3.2 Fundamental principles

During one epoch every example in the training dataset is used exactly once to update the model's weights. Multiple epochs mean the model sees the same data multiple times refining its weights further each time.

![The entire training dataset going through one full pass through every example and this full pass being called one epoch](../images/epochs/1785763691471-941070748.png)

*This simple definition one full pass through the data is the foundation for describing training length throughout this module.*

### 3.3 Important components

- The training dataset that defines what one epoch consists of passing through.
- The number of epochs a key hyperparameter controlling total training length.
- Weight updates covered in earlier modules that happen repeatedly within and across epochs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start an epoch by taking the full training dataset.
> - Process the data in smaller chunks covered in the next lesson updating weights along the way.
> - Continue until every example in the dataset has been used once.
> - Mark this as one completed epoch then optionally begin the next epoch with the same data.

### 4.2 Internal processing

Internally a training loop covered later in this module runs two nested loops. The outer loop counts epochs. The inner loop walks through the dataset in chunks and makes one weight update per chunk. At the start of every epoch the data is usually reshuffled so the chunks differ and the model does not learn a fixed order.

Very large models change this picture. Large language models are pretrained on so much text that they often see most of it only once or even less. The GPT-3 paper reports that its Common Crawl data was used for less than half an epoch while the smaller high quality Wikipedia set was repeated more than 3 times. For these models people talk about tokens and steps rather than epochs.

### 4.3 Data flow

The full training dataset flows through the model once per epoch with weight updates happening continuously throughout not just once per epoch.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In epoch one the model learns some initial patterns. In epoch two it refines those patterns further. With each additional epoch the model continues improving at least up to a point.

![Epoch one where the model learns some patterns epoch two where it refines those patterns further and epoch N where the model continues improving each pass](../images/epochs/1785763692865-473580439.png)

*This gradual refinement across multiple epochs is why models are rarely trained for just a single epoch.*

### 5.2 Component interaction

- Epochs are made up of smaller units called batches covered in the next lesson.
- The number of epochs interacts closely with early stopping covered earlier in this course that decides when to stop training.
- Learning rate scheduling covered in an earlier module is often defined in terms of epoch progress.

### 5.3 Scalability considerations

The time each epoch takes scales with dataset size and model complexity making epoch count alone an imperfect measure of actual training time.

### 5.4 Where it fits in production

Production training pipelines track epoch count as a standard metric often alongside validation performance to monitor training progress.

---

## 6. Examples

### 6.1 Beginner example

Work out how many weight updates an epoch contains for a dataset of 50,000 images with batch size 128 trained for 10 epochs.

```python
import math

dataset_size = 50_000
batch_size = 128
num_epochs = 10

steps_per_epoch = math.ceil(dataset_size / batch_size)
print("Weight updates per epoch:", steps_per_epoch)
print("Weight updates in total:", steps_per_epoch * num_epochs)
print("Times each image is seen:", num_epochs)
```

Output:

```python
Weight updates per epoch: 391
Weight updates in total: 3910
Times each image is seen: 10
```

390 full batches cover 49,920 images and one last smaller batch of 80 images finishes the epoch. That is why we round up.

### 6.2 Intermediate example

Train a large network on only 20 noisy points for 500 epochs while tracking validation loss after every epoch. This shows why the best epoch count must be found from validation data.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.linspace(-3, 3, 60).unsqueeze(1)
y = torch.sin(X) + 0.3 * torch.randn_like(X)
perm = torch.randperm(60)
train_idx, val_idx = perm[:20], perm[20:]

model = nn.Sequential(nn.Linear(1, 128), nn.Tanh(), nn.Linear(128, 128), nn.Tanh(), nn.Linear(128, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()

best_val, best_epoch = float("inf"), 0
for epoch in range(1, 501):
    model.train()
    optimizer.zero_grad()
    train_loss = loss_fn(model(X[train_idx]), y[train_idx])
    train_loss.backward()
    optimizer.step()

    model.eval()
    with torch.no_grad():
        val_loss = loss_fn(model(X[val_idx]), y[val_idx]).item()
    if val_loss < best_val:
        best_val, best_epoch = val_loss, epoch
    if epoch in (1, 50, 100, 200, 500):
        print(f"epoch {epoch:3d}  train {train_loss.item():.3f}  val {val_loss:.3f}")

print(f"best validation loss {best_val:.3f} at epoch {best_epoch}")
```

Output:

```python
epoch   1  train 0.986  val 3.994
epoch  50  train 0.077  val 0.110
epoch 100  train 0.051  val 0.102
epoch 200  train 0.035  val 0.152
epoch 500  train 0.006  val 0.218
best validation loss 0.096 at epoch 76
```

Training loss keeps falling for all 500 epochs. Validation loss is best at epoch 76 and then more than doubles. Every epoch after that point is spent memorising noise which is the overfitting covered in an earlier module.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The PyTorch reference recipe for ResNet-50 on ImageNet trains for 90 epochs. Facebook's 2017 paper on training ImageNet in one hour kept the same 90 epochs and changed only the batch size and learning rate. In contrast the Hugging Face Trainer defaults to 3 epochs because fine tuning a pretrained model needs far fewer passes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working epoch loop with PyTorch. A DataLoader splits the 100 examples into chunks of 20 and reshuffles them at every epoch. Batches are explained properly in the next lesson.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.rand(100, 10)
true_w = torch.randn(10, 1)
y = X @ true_w + 0.05 * torch.randn(100, 1)

loader = DataLoader(TensorDataset(X, y), batch_size=20, shuffle=True)
model = nn.Linear(10, 1)
optimizer = torch.optim.Adam(model.parameters(), lr=0.05)
loss_fn = nn.MSELoss()

num_epochs = 20
for epoch in range(num_epochs):
    total, updates = 0.0, 0
    for xb, yb in loader:
        optimizer.zero_grad()
        loss = loss_fn(model(xb), yb)
        loss.backward()
        optimizer.step()
        total += loss.item() * len(xb)
        updates += 1
    if epoch % 5 == 0 or epoch == num_epochs - 1:
        print(f"Epoch {epoch + 1}/{num_epochs}, updates: {updates}, mean loss: {total / len(X):.4f}")
```

Output:

```python
Epoch 1/20, updates: 5, mean loss: 1.4194
Epoch 6/20, updates: 5, mean loss: 0.3635
Epoch 11/20, updates: 5, mean loss: 0.0670
Epoch 16/20, updates: 5, mean loss: 0.0127
Epoch 20/20, updates: 5, mean loss: 0.0050
```

### 7.2 Code explanation

- The outer for loop runs once per epoch and the inner loop runs once per chunk so each epoch makes 5 weight updates.
- shuffle=True gives a new order of examples at the start of every epoch.
- The printed loss is the average over all 100 examples in that epoch which is smoother than the loss of a single chunk.
- num_epochs controls the total number of complete passes through the training data.

### 7.3 Best coding practices

- Track both training and validation loss per epoch to monitor progress and detect overfitting covered in an earlier module.
- Shuffle the training data at the start of each epoch to avoid the model learning a fixed example order.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Keras taking epochs directly in model.fit(x, y, epochs=20).
- Hugging Face Transformers taking num_train_epochs in TrainingArguments with a default of 3. Setting max_steps overrides it.
- PyTorch Lightning taking max_epochs in its Trainer while plain PyTorch leaves the epoch loop to you.
- Experiment tracking tools like TensorBoard commonly plotting metrics against epoch number.

### 8.2 Frameworks

Most training frameworks accept a number of epochs as a standard configuration parameter for how long to train.

### 8.3 Tools

Training dashboards commonly display metrics like loss and accuracy plotted against epoch number.

### 8.4 When to use each

Set the number of epochs based on when validation performance stops improving often combined with early stopping covered earlier in this course.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a simple standard way to measure and communicate training progress.
- Makes it easy to compare training length across different experiments.

### 9.2 Drawbacks

- Does not account for actual clock time that varies with dataset size and hardware.
- Too many epochs without other safeguards can lead to overfitting covered in an earlier module.

### 9.3 Trade-offs

More epochs generally allow more learning but risk overfitting past a certain point making epoch count a setting that needs monitoring rather than a fixed target.

### 9.4 Common mistakes

- Choosing a fixed number of epochs without monitoring validation performance to check if it is appropriate.
- Assuming more epochs always means a better model without accounting for overfitting.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice monitors validation performance across epochs rather than fixing an arbitrary epoch count in advance.

### 10.2 Optimization techniques

Combine epoch count with early stopping covered earlier in this course to automatically stop training at a good point.

### 10.3 Performance recommendations

Log training and validation metrics every epoch to make it easy to review progress after training completes.

---

## 11. Real Company Usage

### 11.1 Meta

Facebook AI Research's 2017 paper Accurate Large Minibatch SGD trained ResNet-50 on ImageNet in one hour using 256 GPUs. It kept the standard 90 epochs and showed that the epoch count stays the same when the batch size grows.

### 11.2 OpenAI

The GPT-3 paper lists how many epochs each data source was seen during pretraining. These range from 0.43 for Books2 to 3.4 for Wikipedia. OpenAI's fine tuning API also exposes an n_epochs hyperparameter.

### 11.3 Hugging Face

The Transformers Trainer defaults to 3 epochs for fine tuning which matches common practice for adapting a pretrained model to a new dataset.

### 11.4 Production architecture

Production pipelines log metrics and save a checkpoint at the end of every epoch or every fixed number of steps. The best checkpoint by validation score is the one that gets deployed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model for an increasing number of epochs and plot how training and validation loss change over time.

### 12.2 Step-by-step implementation

1. Train a small model for a large number of epochs recording training and validation loss at each one.
2. Plot both loss curves against epoch number.
3. Identify the epoch where validation loss stops improving.
4. Discuss what a good number of epochs would have been for this task.

### 12.3 Production-ready approach

A production-ready approach monitors validation performance across epochs and uses early stopping covered earlier in this course rather than a fixed epoch count.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting shuffle=True on the training DataLoader so every epoch sees the data in the same order. When data is sorted by label the model then swings towards each class in turn. Another bug is changing the batch size and keeping the same epoch count and learning rate schedule written in steps. The schedule then ends too early or too late.

### 13.2 Debugging techniques

If a model underperforms check whether it was trained for enough epochs by reviewing the training loss curve for signs it had not yet converged.

### 13.3 Monitoring

Monitor training and validation metrics every epoch to catch problems like overfitting or underfitting as early as possible.

### 13.4 Logging

Log the total number of epochs trained alongside final metrics for every experiment.

### 13.5 Security

Many epochs over a small dataset increase memorisation of individual training examples. If the data contains personal information such as customer chats more epochs raise the risk that the model can repeat that text.

### 13.6 Cost optimization

Training for exactly the right number of epochs rather than too many directly reduces wasted compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- An epoch is one complete pass through the entire training dataset.
- Multiple epochs let a model refine its learning across repeated passes through the data.
- Epoch count should be guided by validation performance not fixed arbitrarily.

### 14.2 Important points to remember

- Too many epochs without safeguards can lead to overfitting covered in an earlier module.
- Epoch count does not directly measure clock time.
- The next lesson covers batches the smaller chunks that make up one epoch.

### 14.3 Quick revision

An epoch is one complete pass through the training dataset with models typically needing several epochs to learn well. The next lesson covers batches the smaller chunks of data that an epoch is actually divided into during training.

