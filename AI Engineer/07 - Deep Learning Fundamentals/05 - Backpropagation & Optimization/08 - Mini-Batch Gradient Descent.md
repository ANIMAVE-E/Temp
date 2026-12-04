# Mini-Batch Gradient Descent

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/mini-batch-gradient-descent

The previous lesson covered Stochastic Gradient Descent one extreme using just a single example. Mini-Batch Gradient Descent provides the practical middle ground that virtually all modern deep learning training actually uses.

![A small batch of examples used to compute the gradient balancing speed and stability](../images/mini-batch-gradient-descent/1785843035489-830751368.png)

*This is exactly what mini batch gradient descent does: it strikes a balance between full batch and single example updates.*

---

## 1. Introduction

### 1.1 What is it?

Mini-Batch Gradient Descent updates the weights using a small group of B training examples at a time. B is the batch size and is typically between 16 and a few hundred for normal models. Each step computes the average gradient over the mini-batch and applies w ← w − η × g_B. One epoch with N examples gives about N / B updates.

The mini-batch gradient g_B is an unbiased estimate of the full batch gradient. On average it points the same way. Its noise shrinks roughly with 1 / √B so four times the batch size halves the noise (section 6.1 measures this). When people say SGD in deep learning they almost always mean this mini-batch version and PyTorch's torch.optim.SGD is used this way.

### 1.2 Why does it exist?

Full batch descent wastes compute because it reads the whole dataset to take one step. Single example SGD takes many steps but each is very noisy and cannot use a GPU well because one example is too little work to run in parallel. A mini-batch gives a gradient that is good enough to trust and is also big enough to fill the GPU's parallel cores.

### 1.3 Why should you learn it?

Every training loop you will write in this course from image classifiers to fine tuning an LLM loops over mini-batches. Choosing the batch size and matching the learning rate to it is one of the first practical decisions in any project and it decides GPU memory use and training speed.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Surveying a reasonably sized focus group of 30 customers rather than either one single customer or the company's entire customer base strikes a practical balance between speed and reliability. Mini-batch training applies this exact same practical balance to gradient calculation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a large model wants updates frequent enough to make good progress quickly but stable enough that training does not become erratic. Mini-batch training is specifically designed to hit this practical sweet spot.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without mini-batches you would have to choose between slow full batch steps and noisy single example steps that cannot use a GPU. Mini-batches give frequent updates and efficient hardware use at the same time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Mini-batch | A small subset of the training data used for one gradient update |
| Batch size | The specific number of examples included in each mini-batch |
| Iteration | One weight update corresponding to processing one mini-batch |

### 3.2 Fundamental principles

Mini-Batch Gradient Descent takes a small group of examples calculates their average gradient together updates the weights and then moves on to the next small group.

![Taking a small group of examples like 32 averaging their gradients together and updating weights then moving to the next group](../images/mini-batch-gradient-descent/1785759829351-897498948.png)

*This small-group repeated-update cycle is the entire practical mechanism behind mini-batch training.*

### 3.3 Important components

- The batch size the specific number of examples grouped together per update.
- Gradient averaging within the batch combining a small group's contributions.
- Iterating through the full dataset in successive mini-batches completing one epoch.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Shuffle the training dataset and divide it into small fixed-size mini-batches.
> - Run a forward pass on one mini-batch and calculate its average gradient.
> - Update every weight using this mini-batch gradient.
> - Repeat for every remaining mini-batch completing one full epoch.

> 💡 **Worked numbers**
> 
> Take N = 50,000 training images and B = 64.- Updates per epoch = 50,000 / 64 ≈ 782 (the last batch has only 16 images unless you drop it).
> - Full batch descent gives 1 update per epoch. Mini-batch gives 782 for the same amount of computation.
> - The gradient noise is about √64 = 8 times smaller than with single example SGD.

### 4.2 Internal processing

A mini-batch is stacked into one tensor of shape (B, features). The forward pass then becomes large matrix multiplications that a GPU runs in parallel. Doubling B up to the point where the GPU is busy costs little extra time per step. Past that point time per step grows roughly linearly and memory for activations grows with B too.

### 4.3 Data flow

Data flows from a shuffled dataset through a data loader that yields one mini-batch at a time. Each batch goes through forward then backward then an optimiser step. After the last batch the epoch ends and the data is shuffled again.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Batch Gradient Descent is stable but takes one step per epoch. Stochastic Gradient Descent takes N steps per epoch but each is noisy and slow on a GPU. Mini-batch training sits in between and its noise can even help by letting the model escape sharp minima.

![Batch Gradient Descent being stable but extremely slow Stochastic Gradient Descent being fast but very noisy and Mini-Batch combining reasonable stability with practical speed](../images/mini-batch-gradient-descent/1785759830891-102125167.png)

*This practical middle ground is exactly why mini-batch training became the universal default for modern deep learning.*

### 5.2 Component interaction

- Mini-Batch Gradient Descent sits between Batch and Stochastic Gradient Descent from the previous lessons. Batch size 1 gives SGD and batch size N gives full batch descent.
- Every optimiser later in this module such as Momentum and Adam still consumes mini-batch gradients. They only change how the update uses them.
- Momentum which comes next averages gradients across steps to smooth out mini-batch noise.

### 5.3 Scalability considerations

Batch size is limited by GPU memory. Larger effective batches are built with gradient accumulation and with data parallel training where each GPU processes its own mini-batch and the gradients are averaged. When the batch size grows a common rule is to scale the learning rate with it (the linear scaling rule) together with a short warm up.

### 5.4 Where it fits in production

Production training uses mini-batches everywhere. For LLMs the batch is counted in tokens. GPT-3 used a batch of about 3.2 million tokens for its largest model and Llama 2 used about 4 million tokens per step. These are built from many GPUs and accumulation steps.

---

## 6. Examples

### 6.1 Beginner example

Measure how far mini-batch gradients land from the true full batch gradient for different batch sizes.

```python
import torch

torch.manual_seed(0)
N = 10_000
X = torch.randn(N, 5)
y = X @ torch.tensor([1.0, -2.0, 0.5, 0.0, 3.0]) + torch.randn(N)
w = torch.zeros(5)

def grad(idx):
    Xb, yb = X[idx], y[idx]
    return 2 / len(idx) * Xb.T @ (Xb @ w - yb)

full = grad(torch.arange(N))
for B in (1, 8, 32, 128, 512):
    estimates = torch.stack([grad(torch.randint(0, N, (B,))) for _ in range(500)])
    error = (estimates - full).norm(dim=1).mean()
    print(f"batch size {B:4d}: average distance from full gradient = {error:.3f}")
```

Output:

```text
batch size    1: average distance from full gradient = 15.248
batch size    8: average distance from full gradient = 6.195
batch size   32: average distance from full gradient = 3.122
batch size  128: average distance from full gradient = 1.579
batch size  512: average distance from full gradient = 0.804
```

Each four times increase in batch size roughly halves the error which is the 1 / √B rule.

### 6.2 Intermediate example

Train the same network for 5 epochs with batch sizes 8 and 32 and 128 at a fixed learning rate.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.rand(2048, 8) * 2 - 1
y = torch.sin(3 * X[:, :1]) + X[:, 1:2] * X[:, 2:3]

for batch_size in (8, 32, 128):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(8, 64), nn.ReLU(), nn.Linear(64, 1))
    opt = torch.optim.SGD(model.parameters(), lr=0.05)
    loader = DataLoader(TensorDataset(X, y), batch_size=batch_size, shuffle=True)
    for epoch in range(5):
        for xb, yb in loader:
            opt.zero_grad()
            nn.functional.mse_loss(model(xb), yb).backward()
            opt.step()
    with torch.no_grad():
        final = nn.functional.mse_loss(model(X), y).item()
    print(f"batch {batch_size:3d}: {len(loader) * 5:4d} updates in 5 epochs, loss {final:.4f}")
```

Output:

```text
batch   8: 1280 updates in 5 epochs, loss 0.1235
batch  32:  320 updates in 5 epochs, loss 0.1678
batch 128:   80 updates in 5 epochs, loss 0.2535
```

With the same epochs and the same learning rate smaller batches win because they make more updates. Larger batches run faster per epoch on a GPU and need a larger learning rate or more epochs to catch up. Batch size and learning rate must be tuned together.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> When a model is too large for the batch you want teams use gradient accumulation. Several micro-batches run forward and backward and their gradients add up in .grad. Only then does the optimiser step. Dividing each loss by the number of steps makes the result equal to one big batch.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(10, 1)
X, y = torch.randn(64, 10), torch.randn(64, 1)
loss_fn = nn.MSELoss()

model.zero_grad()
loss_fn(model(X), y).backward()
big_batch = model.weight.grad.clone()

accumulation_steps = 4
model.zero_grad()
for xb, yb in zip(X.chunk(accumulation_steps), y.chunk(accumulation_steps)):
    (loss_fn(model(xb), yb) / accumulation_steps).backward()
accumulated = model.weight.grad.clone()

print("micro-batch size:", len(X) // accumulation_steps, "x", accumulation_steps, "steps")
print("matches one batch of 64:", torch.allclose(big_batch, accumulated, atol=1e-6))
```

Output:

```text
micro-batch size: 16 x 4 steps
matches one batch of 64: True
```

The Hugging Face Trainer exposes this as gradient_accumulation_steps and the effective batch size is micro-batch size × accumulation steps × number of GPUs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of mini-batch training with PyTorch's DataLoader on data generated from known weights.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.rand(200, 4)
y = X @ torch.tensor([[2.0], [-1.0], [0.5], [3.0]]) + 1.0 + 0.1 * torch.randn(200, 1)

dataset = TensorDataset(X, y)
loader = DataLoader(dataset, batch_size=32, shuffle=True)

model = nn.Linear(4, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
loss_fn = nn.MSELoss()

print("updates per epoch:", len(loader))
for epoch in range(50):
    for batch_X, batch_y in loader:
        optimizer.zero_grad()
        predictions = model(batch_X)
        loss = loss_fn(predictions, batch_y)
        loss.backward()
        optimizer.step()

with torch.no_grad():
    print("loss on the full dataset:", round(loss_fn(model(X), y).item(), 4))
print("learned weights:", [round(v, 2) for v in model.weight.flatten().tolist()])
```

Output:

```text
updates per epoch: 7
loss on the full dataset: 0.0116
learned weights: [1.98, -1.02, 0.46, 2.99]
```

### 7.2 Code explanation

- DataLoader shuffles the dataset every epoch and yields batches of 32. With 200 rows that is 7 updates per epoch and the last batch has only 8 rows.
- Each mini-batch produces one optimizer.step() so 50 epochs give 350 updates.
- The final loss is measured on the whole dataset under torch.no_grad(). The loss of the last mini-batch alone would be noisy and misleading.
- Set drop_last=True if your model needs every batch to have the same size.

### 7.3 Best coding practices

- Choose the largest batch size that fits in GPU memory for speed and then tune the learning rate for it.
- Shuffle the training data every epoch so batches are random samples. Do not shuffle the validation set.
- Report the effective batch size including accumulation and GPU count when comparing runs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch DataLoader handles batching and shuffling and parallel loading with num_workers.
- TensorFlow tf.data uses dataset.shuffle(...).batch(...).prefetch(...).
- Hugging Face datasets and Trainer take per_device_train_batch_size and gradient_accumulation_steps.

### 8.2 Frameworks

Distributed training tools such as PyTorch DDP and FSDP and DeepSpeed split each global batch across GPUs and average gradients after backward.

### 8.3 Tools

TensorBoard and Weights and Biases plot loss per step. Smooth the curve with a moving average because per batch loss is noisy by nature.

### 8.4 When to use each

Use mini-batches for any neural network. Start with 32 to 256 for vision and tabular models. For LLM fine tuning start from the batch size in the model's published recipe and use accumulation to reach it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives many updates per epoch while each gradient is still a reasonable estimate.
- Turns the work into large matrix operations that GPUs run efficiently.
- The gradient noise can help escape sharp minima and often improves generalisation.

### 9.2 Drawbacks

- Batch size becomes another hyperparameter that interacts with the learning rate.
- Loss curves are noisy so single step values are hard to read.
- Very large batches need learning rate warm up and scaling or they can train worse.

### 9.3 Trade-offs

Mini-batch training balances update frequency and gradient quality and hardware efficiency. In return you must tune batch size and learning rate together.

### 9.4 Common mistakes

- Changing the batch size without adjusting the learning rate.
- Forgetting to shuffle so each batch holds one class and the gradient swings between classes.
- Reading the last mini-batch loss as the training loss.
- Forgetting to divide the loss by accumulation steps so the effective learning rate is multiplied.

---

## 10. Best Practices

### 10.1 Industry standards

Use mini-batch training as the default standard approach for essentially any deep learning project.

### 10.2 Optimization techniques

Common starting points are 32 or 64 or 128. If you double the batch size try roughly doubling the learning rate with a short warm up and confirm on a validation set.

### 10.3 Performance recommendations

Combine mini-batches with Momentum or Adam from later in this module and use num_workers and pin_memory in the DataLoader so the GPU never waits for data.

---

## 11. Real Company Usage

### 11.1 Meta large minibatch training

Goyal et al at Facebook (2017) trained ResNet-50 on ImageNet in one hour with mini-batches of 8192 by scaling the learning rate linearly with batch size and adding warm up.

### 11.2 OpenAI GPT-3

The GPT-3 paper lists batch sizes for each model size rising to about 3.2 million tokens for the largest 175B model with a batch size warm up early in training.

### 11.3 Meta Llama 2

The Llama 2 paper reports a global batch of about 4 million tokens per step during pretraining.

### 11.4 LARS and LAMB

LARS (You Gitman and Ginsburg 2017) and LAMB (You et al 2019 with Google) are optimisers that keep training stable at very large mini-batch sizes. LAMB cut BERT pretraining time to 76 minutes.

### 11.5 OpenAI gradient noise scale

OpenAI's 2018 paper An Empirical Model of Large-Batch Training introduced the gradient noise scale which predicts the largest useful batch size for a task.

### 11.6 Hugging Face Trainer

The Hugging Face Trainer builds mini-batches per device and supports gradient_accumulation_steps so modest GPUs can reach the batch sizes in published recipes.

### 11.7 Production architecture

Production training shuffles data into mini-batches per GPU and accumulates or averages gradients to reach a target global batch size. The learning rate schedule is tuned for that size.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train models using several different batch sizes and compare their training speed stability and final performance.

### 12.2 Step-by-step implementation

1. Build a small neural network and a synthetic regression dataset.
2. Train it with batch sizes 4 and 64 and 512 for the same number of epochs.
3. Train the 512 run again with the learning rate scaled up and a short warm up.
4. Compare wall clock time per epoch and loss curve smoothness and final validation loss.
5. Use gradient accumulation to reproduce the 512 run with micro-batches of 64.

### 12.3 Production-ready approach

A production-ready approach uses mini-batch training with a carefully tuned batch size as the default for essentially any deep learning project.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is a batch size too large for GPU memory which raises a CUDA out of memory error. Another is forgetting to divide the loss when accumulating gradients so updates become several times too large.

### 13.2 Debugging techniques

If you hit out of memory reduce the micro-batch size and add gradient accumulation to keep the same effective batch. If the loss is very noisy increase the batch size or lower the learning rate.

### 13.3 Monitoring

Monitor a smoothed per step loss and a full validation loss every epoch. Also track samples per second to see whether a larger batch actually speeds things up.

### 13.4 Logging

Log the micro-batch size and accumulation steps and GPU count and learning rate together so runs can be compared and reproduced.

### 13.5 Security

Batches mix records from many users. If you need differential privacy use per example gradient clipping with a library such as Opacus and treat batch size as part of the privacy budget calculation.

### 13.6 Cost optimization

Choose a batch size that maximizes GPU utilization without exceeding available memory directly improving training cost efficiency.

---

## 14. Summary

### 14.1 Key takeaways

- Mini-Batch Gradient Descent updates weights using small groups of examples.
- It combines reasonable stability with practical training speed.
- It is the universal default approach used in modern deep learning.

### 14.2 Important points to remember

- Tune batch size based on hardware and empirical performance.
- Always shuffle data before creating mini-batches.
- It forms the foundation every more advanced optimizer builds on.

### 14.3 Quick revision

Mini-Batch Gradient Descent updates weights using small groups of examples and gives the balance of stability and speed and GPU efficiency that makes it the standard in modern deep learning. The next lesson covers Momentum which smooths these noisy mini-batch steps and speeds them up.

