# Batch Processing

*AI Engineer › PyTorch › Data Loading* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/batch-processing

The previous lesson covered DataLoader producing shuffled batched groups of data. This lesson covers batch processing understanding exactly how a whole batch of examples flows through a model together all at once rather than one example at a time.

![A DataLoader yielding one batch tensor batch processing running that whole group through the model at once resulting in one prediction and one loss value per batch efficiently](../images/batch-processing/1785934440072-684731607.png)

*This is exactly what batch processing does: running a whole group of examples through a model together producing predictions and loss efficiently in one pass.*

---

## 1. Introduction

### 1.1 What is it?

Batch processing is running an entire group of examples a batch through a model's forward pass together producing one prediction per example simultaneously rather than one example at a time.

### 1.2 Why does it exist?

Batch processing exists because a GPU is built for massive parallelism and processing examples one at a time wastes almost all of that parallel computing power that batching takes full advantage of.

### 1.3 Why should you learn it?

This builds directly on the DataLoader lesson and closes the Data Loading module. DataLoader hands you tensors with a batch dimension. This lesson explains what that dimension means inside the model how the loss and gradients are averaged over it and how to pick a batch size. Every training loop in the next module works one batch at a time.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A washing machine cleaning a full load of laundry at once rather than washing each item separately one by one is dramatically more efficient. Batch processing gives a model that same efficient all-at-once approach to a group of examples.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early prototype processed training examples one at a time through the model and training took days to complete despite having a powerful GPU sitting mostly idle. Switching to proper batch processing with a reasonable batch size cut training time down to hours using the same GPU far more fully.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> DataLoader from the previous lesson produces batches. Batch processing is what happens next as the batch flows through the model's layers the loss averages over it and one optimizer step is taken for the whole batch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch dimension | The first dimension of a tensor. Shape (32, 3) means 32 examples with 3 features each |
| Batch size | How many examples are processed together in one forward and backward pass |
| Mini batch | A batch that is a small part of the dataset. Training with mini batches is called mini batch gradient descent |
| Step or iteration | One optimizer update made from one batch |
| Epoch | One pass over the whole dataset. With 100 examples and batch size 32 an epoch has 4 steps |
| Vectorized computation | Running the same operation across every example in a batch in one call instead of a Python loop |
| Gradient accumulation | Adding gradients from several small batches before one optimizer step to act like a bigger batch |

### 3.2 Fundamental principles

Processing one example at a time means one small matrix multiply per example and a lot of Python overhead. A batch turns many small multiplies into one large one that the GPU or CPU vector units run in parallel. The results are the same for each example. The loss is averaged over the batch so the gradient is an average over the examples which is less noisy than a gradient from a single example.

![Processing one example at a time being slow and underusing GPU parallelism compared with batch processing computing many examples together in parallel](../images/batch-processing/1785934442141-729145782.png)

*This comparison shows exactly why batch processing matters: the same GPU used dramatically more fully just by grouping work together.*

### 3.3 Important components

- The batch dimension the first dimension of a tensor representing how many examples it holds.
- Vectorized layer computation applying the same operation to every example in the batch at once.
- Batch-level loss typically averaged across every example in the batch into one number.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - DataLoader yields one batch of several examples.
> - The batch tensor passes through the model's forward pass once.
> - The model produces one prediction per example in the batch simultaneously.
> - Loss is computed across the whole batch as a single number.

### 4.2 Internal processing

An nn.Linear layer computes x @ W.T + b. With x of shape (32, 3) and W of shape (8, 3) the result is (32, 8) in one matrix multiply. The bias is broadcast to every row. Activations work element by element so they keep the shape. With the default reduction='mean' the loss divides the sum of per example losses by the batch size so the gradient size does not depend on the batch size.

![DataLoader yielding one batch of several examples batch tensor passed through the model's forward pass once model producing one prediction per example in the batch simultaneously loss computed across the whole batch as a single number](../images/batch-processing/1785934443800-706018046.png)

*This flow is exactly the practical process behind how a batch moves through a model during training.*

### 4.3 Data flow

DataLoader yields a tuple such as (inputs of shape (32, features), targets of shape (32,)). Both go to the same device as the model. The model returns outputs of shape (32, outputs). The loss reduces these to one number and backward fills one gradient per weight that already averages the 32 examples. The optimizer then makes a single update. The last batch of an epoch may be smaller unless drop_last=True.

![Why process data in batches instead of one example at a time including using GPU parallelism far more efficiently producing smoother more stable gradient estimates and running training dramatically faster overall](../images/batch-processing/1785934445587-245574378.png)

*Recognizing these benefits together is exactly what a developer needs to see why batch processing is fundamental to efficient deep learning training.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training step needing to process many examples efficiently has a batch tensor flow through the model's forward pass together. Loss is computed and averaged across the entire batch with gradients and weight updates computed once per batch.

![A training step needing to process many examples efficiently batch tensor flowing through the model's forward pass together loss computed and averaged across the entire batch gradients and weight updates computed once per batch](../images/batch-processing/1785934447414-713271765.png)

*This end-to-end view is exactly how batch processing fits into a real efficient training step from start to finish.*

### 5.2 Component interaction

- The next lesson starts the Training Pipeline module with the training loop which processes one batch per step.
- This builds directly on DataLoader covered in the previous lesson.
- It connects to mixed precision training in the Model Optimization module which lets larger batches fit in the same GPU memory.

### 5.3 Scalability considerations

Memory during training grows roughly in line with batch size because every intermediate output is kept for backward. When the batch you want does not fit you can use gradient accumulation or mixed precision covered in the Model Optimization module. Across several GPUs each GPU processes its own part of the batch as in distributed training covered later.

### 5.4 Where it fits in production

Every production training run processes data in batches. At serving time servers also group incoming requests into batches which is called dynamic batching so one forward pass answers many users.

---

## 6. Examples

### 6.1 Beginner example

Pass a batch of 32 examples through a small model. The output has one row per example and gives exactly the same numbers as running the examples one by one. A single example needs unsqueeze(0) to add the batch dimension.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(3, 8), nn.ReLU(), nn.Linear(8, 1))
batch = torch.randn(32, 3)

batched = model(batch)
one_by_one = torch.cat([model(row.unsqueeze(0)) for row in batch])

print("batch shape:", tuple(batch.shape))
print("output shape:", tuple(batched.shape))
print("single example shape after unsqueeze:", tuple(batch[0].unsqueeze(0).shape))
print("same results:", torch.allclose(batched, one_by_one, atol=1e-6))
```

```text
batch shape: (32, 3)
output shape: (32, 1)
single example shape after unsqueeze: (1, 3)
same results: True
```

### 6.2 Intermediate example

Time 2000 forward passes of one example each against one forward pass of all 2000. The exact times depend on your machine but the batched version wins by a wide margin even on a CPU.

```python
import time
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(256, 512), nn.ReLU(), nn.Linear(512, 10))
data = torch.randn(2000, 256)

with torch.no_grad():
    start = time.perf_counter()
    for row in data:
        model(row.unsqueeze(0))
    loop_time = time.perf_counter() - start

    start = time.perf_counter()
    model(data)
    batch_time = time.perf_counter() - start

print("forward calls in the loop:", len(data))
print("forward calls batched: 1")
print("batched is faster:", batch_time < loop_time)
```

```text
forward calls in the loop: 2000
forward calls batched: 1
batched is faster: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ImageNet training recipes for ResNet in torchvision use a batch size of 32 per GPU across 8 GPUs which gives 256 images per step. The learning rate of 0.1 in those recipes is tuned for that total batch size.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that feeds a DataLoader of 100 examples into a model in batches of 32 for three epochs. It prints the batch shapes and the average loss per epoch.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
x = torch.randn(100, 4)
y = (x.sum(dim=1, keepdim=True) > 0).float()
loader = DataLoader(TensorDataset(x, y), batch_size=32, shuffle=True)

model = nn.Sequential(nn.Linear(4, 16), nn.ReLU(), nn.Linear(16, 1))
loss_fn = nn.BCEWithLogitsLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

for epoch in range(1, 4):
    total_loss = 0.0
    for batch_x, batch_y in loader:
        optimizer.zero_grad()
        loss = loss_fn(model(batch_x), batch_y)
        loss.backward()
        optimizer.step()
        total_loss += loss.item() * len(batch_x)
        if epoch == 1:
            print("batch shapes:", tuple(batch_x.shape), tuple(batch_y.shape))
    print(f"epoch {epoch} steps {len(loader)} mean loss {total_loss / len(loader.dataset):.4f}")
```

```text
batch shapes: (32, 4) (32, 1)
batch shapes: (32, 4) (32, 1)
batch shapes: (32, 4) (32, 1)
batch shapes: (4, 4) (4, 1)
epoch 1 steps 4 mean loss 0.7514
epoch 2 steps 4 mean loss 0.6896
epoch 3 steps 4 mean loss 0.6384
```

### 7.2 Code explanation

- TensorDataset and DataLoader from the previous lessons split 100 examples into batches of 32 32 32 and 4 so one epoch is 4 steps.
- Every batch goes through the model in one call and gives one loss value averaged over that batch.
- total_loss multiplies each batch loss by its size before dividing by 100 so the smaller last batch is weighted fairly.
- One optimizer step is taken per batch which is why there are 4 updates per epoch.

### 7.3 Best coding practices

- Write forward so it works on any batch size and never hard code the batch size inside the model.
- Add unsqueeze(0) when you predict for a single example.
- Weight batch losses by batch size when you report an epoch average.
- Use drop_last=True if a very small last batch causes problems for example with BatchNorm.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Every PyTorch layer expects the batch as the first dimension. Sequence layers such as nn.LSTM need batch_first=True for that.
- DataLoader covered in the previous lesson produces batches and collate_fn controls how examples are stacked.
- torch.func.vmap turns a function written for one example into one that runs on a batch.

### 8.2 Frameworks

Every training loop in the Training Pipeline module is built around one batch per step. PyTorch Lightning and the Hugging Face Trainer take the batch size as a setting and build the DataLoader for you.

### 8.3 Tools

nvidia-smi shows GPU memory and utilisation while training. torch.cuda.max_memory_allocated() reports the peak memory a batch needed which helps you choose the largest batch that fits.

### 8.4 When to use each

Start with a batch size such as 32 or 64. Increase it while memory allows and GPU utilisation is low. If you raise the batch size a lot raise the learning rate too or the model may train more slowly per epoch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Batch processing uses GPU parallelism far more efficiently than processing one example at a time.
- It produces smoother more stable gradient estimates by averaging over several examples at once.

### 9.2 Drawbacks

- A batch size too large for available memory causes an out of memory error.
- Very large batches give fewer updates per epoch and often need a retuned learning rate and warmup.
- Very small batches give noisy gradients and leave the GPU underused.

### 9.3 Trade-offs

Bigger batches mean faster epochs and smoother gradients but more memory and fewer updates. Smaller batches mean more updates and some helpful noise but slower epochs. Values between 16 and 512 are common for most models.

### 9.4 Common mistakes

- Choosing a batch size that exceeds GPU memory so training crashes partway through.
- Passing a single example without a batch dimension so shapes do not match.
- Averaging batch losses without weighting by batch size so the small last batch counts too much.
- Running BatchNorm in train mode on a batch of one.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice picks the largest batch that fits in memory with some headroom and scales the learning rate with the batch size following the recipe for that model.

### 10.2 Optimization techniques

When the batch you want does not fit use gradient accumulation. Split it into smaller chunks call backward on each with the loss divided by the number of chunks and step once. The gradient is the same as for the full batch. Mixed precision from the Model Optimization module also lets larger batches fit.

```python
import copy
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(4, 1)
twin = copy.deepcopy(model)
loss_fn = nn.MSELoss()
x = torch.randn(32, 4)
y = torch.randn(32, 1)

loss_fn(model(x), y).backward()

accumulation_steps = 4
for chunk_x, chunk_y in zip(x.chunk(accumulation_steps), y.chunk(accumulation_steps)):
    loss = loss_fn(twin(chunk_x), chunk_y) / accumulation_steps
    loss.backward()

print("same gradient as one batch of 32:", torch.allclose(model.weight.grad, twin.weight.grad, atol=1e-6))
```

```text
same gradient as one batch of 32: True
```

This exact match holds for layers without batch statistics. With BatchNorm the statistics come from each small chunk so the results differ slightly.

### 10.3 Performance recommendations

Watch GPU utilisation. If it stays low the batch is too small or the DataLoader cannot keep up. Set num_workers and pin_memory=True in the DataLoader before raising the batch size further.

---

## 11. Real Company Usage

### 11.1 Facebook AI Research

The 2017 paper Accurate Large Minibatch SGD from Facebook trained ResNet-50 on ImageNet in one hour with a batch of 8192 images using a linear learning rate scaling rule and warmup.

### 11.2 Google

Google's LAMB optimizer paper scaled BERT pretraining to batches of about 32 thousand sequences and cut training time from about 3 days to 76 minutes on TPUs.

### 11.3 OpenAI

The GPT-3 paper reports batch sizes of millions of tokens per step and an increasing batch size during early training.

### 11.4 torchvision

The torchvision ResNet reference recipe uses a batch size of 32 per GPU on 8 GPUs with learning rate 0.1.

### 11.5 NVIDIA Triton

NVIDIA's Triton Inference Server supports dynamic batching which groups separate requests into one batch for a single forward pass.

### 11.6 Hugging Face

The Transformers Trainer exposes per_device_train_batch_size and gradient_accumulation_steps so the effective batch is their product times the number of GPUs.

### 11.7 Production architecture

A typical production setup records the per device batch size the number of devices and the accumulation steps so the effective batch size and learning rate can be reproduced.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a script that measures how batch size affects speed and memory for a small model.

### 12.2 Step-by-step implementation

1. Create a model with two linear layers and a dataset of 10000 random examples.
2. Time one epoch of forward passes for batch sizes 1 8 64 and 512 using a DataLoader.
3. If you have a GPU record torch.cuda.max_memory_allocated() for each batch size.
4. Plot time and memory against batch size and pick the size where speed stops improving.

### 12.3 Production-ready approach

A production-ready approach chooses the batch size from such a measurement leaves memory headroom and uses gradient accumulation when the recipe's batch size does not fit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a batch of one reaching a BatchNorm layer in train mode. This happens when the last batch of an epoch has a single example. PyTorch raises an error because it cannot compute a variance from one value. Use drop_last=True or check eval mode for single predictions.

```python
import torch
import torch.nn as nn

model = nn.Sequential(nn.Linear(4, 8), nn.BatchNorm1d(8), nn.ReLU(), nn.Linear(8, 1))
single = torch.randn(1, 4)

try:
    model(single)
except ValueError as e:
    print("ValueError:", e)

model.eval()
print("eval mode output shape:", tuple(model(single).shape))
```

```text
ValueError: Expected more than 1 value per channel when training, got input size torch.Size([1, 8])
eval mode output shape: (1, 1)
```

### 13.2 Debugging techniques

When training crashes with CUDA out of memory halve the batch size and try again. Print the shapes of every batch for one epoch to catch a smaller last batch or a missing batch dimension.

### 13.3 Monitoring

Monitor GPU memory utilisation and the time per step. A step time that grows over an epoch often means the DataLoader is the bottleneck not the batch size.

### 13.4 Logging

Log the batch size the number of steps per epoch and the accumulation steps for each run so training speed and results can be compared fairly.

### 13.5 Security

When serving with dynamic batching make sure outputs are returned to the right request. Requests from different users share one forward pass so a bug in the batching code could leak one user's prediction to another.

### 13.6 Cost optimization

A batch size that keeps the GPU busy reduces total training time and cost. Gradient accumulation lets you use a cheaper GPU with less memory while keeping the same effective batch size.

---

## 14. Summary

### 14.1 Key takeaways

- Batch processing runs a whole group of examples through a model in one forward pass with the batch as the first dimension.
- The loss averages over the batch and one optimizer step is taken per batch.
- Batch size trades speed and memory and gradient accumulation can simulate a larger batch.

### 14.2 Important points to remember

- Write models that work for any batch size and add unsqueeze(0) for single examples.
- Tune batch size for your hardware and scale the learning rate with it.
- The next lesson starts the Training Pipeline module with the training loop which runs one batch per step across many epochs.

### 14.3 Quick revision

Batch processing runs a whole group of examples through a model together using GPU parallelism far more efficiently than one example at a time. The next lesson starts the Training Pipeline module with the training loop which runs one batch per step across many epochs.

