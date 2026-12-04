# Batches

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/batches

The previous lesson covered epochs one full pass through all the training data. Batches divide that pass into smaller chunks since processing an entire dataset at once is often impractical.

![A full dataset divided into smaller chunks called batches processed one at a time](../images/batches/1785843246794-42343170.png)

*This is exactly what batches are: smaller chunks the full dataset gets divided into for processing.*

---

## 1. Introduction

### 1.1 What is it?

A batch is a small group of training examples stacked into one tensor and processed together in one forward and backward pass. The loss is averaged over the batch and the weights are updated once per batch. In everyday deep learning talk batch means mini-batch. Do not confuse it with batch gradient descent from an earlier module which uses the whole dataset in every step.

### 1.2 Why does it exist?

There are three reasons. GPU memory must hold the activations of every example in a step so a whole dataset cannot be processed at once. GPUs are fast only when they work on many examples in parallel so one example at a time wastes them. And the average gradient of a random batch is a good cheap estimate of the gradient over the full dataset so we can make many useful updates per epoch.

### 1.3 Why should you learn it?

Batches are the actual unit of computation in nearly every deep learning training loop making them essential to understanding how training really works in practice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Moving a large pile of boxes is usually done by carrying a manageable number at a time rather than attempting to carry the entire pile in one trip. Training a model on batches works the same way processing manageable chunks of data rather than everything at once.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training on a dataset far too large to fit into available memory needs a way to process it in smaller pieces. Batches solve exactly this problem letting training proceed on data that would otherwise not fit at all.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without batches you would have to choose between one example per step which is noisy and leaves the GPU mostly idle or the full dataset per step which needs huge memory and gives only one update per epoch. Batches sit in the useful middle.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch | A small group of training examples stacked into one tensor and processed together in one step |
| Batch dimension | The first dimension of the tensor. A batch of 16 examples with 10 features has shape (16, 10) |
| Mini-batch gradient descent | The optimization approach using batches covered in an earlier module |
| Collate | Combining individual examples into one batch tensor. Variable length data needs padding at this step |
| Last partial batch | The smaller final batch when the dataset size is not a multiple of the batch size |

### 3.2 Fundamental principles

With mean loss the gradient of a batch is exactly the average of the gradients of its examples. A random batch therefore gives an unbiased but noisy estimate of the full dataset gradient. Only one batch's activations need to be in GPU memory at a time while the rest of the data stays on disk or in RAM.

![The entire dataset at once often being too large to fit in memory versus the dataset split into batches with each batch processed one at a time](../images/batches/1785763772047-889679689.png)

*This memory constraint is the primary practical reason batches exist at all.*

### 3.3 Important components

- Batch size covered in the next lesson that determines how many examples are in each batch.
- Mini-batch gradient descent covered in an earlier module the optimization method that processes data in batches.
- Memory usage the key hardware constraint that batches are designed to manage.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Divide the training dataset into smaller chunks called batches.
> - Process one batch at a time through the model's forward pass.
> - Calculate the loss and gradients for that batch then update the weights.
> - Repeat with the next batch until every batch in the dataset has been processed completing one epoch covered in the previous lesson.

### 4.2 Internal processing

Internally a data loader picks indices in a shuffled order at the start of every epoch. It fetches those examples from the dataset and a collate function stacks them into tensors with the batch dimension first. Background worker processes can prepare the next batches while the GPU trains on the current one.

### 4.3 Data flow

Data flows from the full dataset into a data loader that yields one batch at a time to the training loop covered later in this module.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The first batch updates the weights using its chunk of data. The next batch updates the weights using the next chunk. This continues until the last batch completes the epoch.

![Batch one updating weights using its chunk batch two updating weights using the next chunk and batch N as the last chunk completing the epoch](../images/batches/1785763773436-823858756.png)

*This sequence of batches one after another is exactly what makes up a single epoch covered in the previous lesson.*

### 5.2 Component interaction

- Batches make up an epoch covered in the previous lesson one chunk at a time.
- Batch size covered in the next lesson determines how large each of these chunks is.
- Mini-batch gradient descent covered in an earlier module is the specific optimization approach built around processing data in batches.

### 5.3 Scalability considerations

Batches make training scalable to datasets of nearly any size since only one batch needs to fit in memory at a time rather than the entire dataset.

### 5.4 Where it fits in production

Every production deep learning training pipeline processes data in batches making this one of the most fundamental practical mechanics of training.

---

## 6. Examples

### 6.1 Beginner example

Check that the gradient of a batch of 4 examples equals the average of the 4 single example gradients when the loss is a mean.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(3, 1)
X = torch.randn(4, 3)
y = torch.randn(4, 1)
loss_fn = nn.MSELoss()

loss_fn(model(X), y).backward()
batch_grad = model.weight.grad.clone()

per_example = []
for i in range(4):
    model.zero_grad()
    loss_fn(model(X[i:i + 1]), y[i:i + 1]).backward()
    per_example.append(model.weight.grad.clone())

mean_grad = torch.stack(per_example).mean(dim=0)
print("batch gradient:      ", [round(v, 4) for v in batch_grad.flatten().tolist()])
print("mean of 4 gradients: ", [round(v, 4) for v in mean_grad.flatten().tolist()])
print("equal:", torch.allclose(batch_grad, mean_grad, atol=1e-6))
```

Output:

```python
batch gradient:       [-1.1512, 0.8372, -2.0357]
mean of 4 gradients:  [-1.1512, 0.8372, -2.0357]
equal: True
```

This is why a batch update is a sensible step. It follows the average direction of all examples in the batch.

### 6.2 Intermediate example

Text and audio examples have different lengths so they cannot be stacked directly. A custom collate_fn pads each batch to its longest sequence and keeps the true lengths so the model can ignore the padding.

```python
import torch
from torch.nn.utils.rnn import pad_sequence
from torch.utils.data import DataLoader

reviews = [
    [12, 7, 99],
    [5, 8],
    [41, 3, 17, 22, 6],
    [9],
]

def collate(batch):
    seqs = [torch.tensor(s) for s in batch]
    lengths = torch.tensor([len(s) for s in seqs])
    padded = pad_sequence(seqs, batch_first=True, padding_value=0)
    return padded, lengths

loader = DataLoader(reviews, batch_size=2, shuffle=False, collate_fn=collate)
for padded, lengths in loader:
    print(padded.tolist(), "lengths", lengths.tolist())
```

Output:

```python
[[12, 7, 99], [5, 8, 0]] lengths [3, 2]
[[41, 3, 17, 22, 6], [9, 0, 0, 0, 0]] lengths [5, 1]
```

Each batch is padded only to its own longest review. Grouping reviews of similar length into the same batch reduces wasted padding and is a common speed trick.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Batching also matters at inference. LLM serving engines such as vLLM use continuous batching. New user requests join the running batch as soon as earlier ones finish so the GPU stays busy and each user waits less.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using batches with PyTorch.

```python
import torch
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.rand(100, 10)
y = torch.rand(100, 1)

dataset = TensorDataset(X, y)
loader = DataLoader(dataset, batch_size=16, shuffle=True)

print("Batches per epoch:", len(loader))
for batch_X, batch_y in loader:
    print("Batch shape:", tuple(batch_X.shape), tuple(batch_y.shape))

strict = DataLoader(dataset, batch_size=16, shuffle=True, drop_last=True)
print("Batches with drop_last=True:", len(strict))
```

Output:

```python
Batches per epoch: 7
Batch shape: (16, 10) (16, 1)
Batch shape: (16, 10) (16, 1)
Batch shape: (16, 10) (16, 1)
Batch shape: (16, 10) (16, 1)
Batch shape: (16, 10) (16, 1)
Batch shape: (16, 10) (16, 1)
Batch shape: (4, 10) (4, 1)
Batches with drop_last=True: 6
```

### 7.2 Code explanation

- DataLoader automatically splits the dataset into batches of the specified batch_size and stacks each one with the batch dimension first.
- 100 examples with batch size 16 give 6 full batches and one last batch of 4 so len(loader) is 7.
- drop_last=True discards that last partial batch. This is useful when a layer such as batch normalization needs more than one example.
- shuffle=True draws a new random order at the start of every epoch so batches contain different examples each time.

### 7.3 Best coding practices

- Use a data loading utility rather than manually slicing the dataset since it handles batching shuffling and the last partial batch correctly.
- Shuffle the training data but not the validation data so validation results are easy to compare.
- Set num_workers above 0 and pin_memory=True on GPU machines so batches are ready before the model needs them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing Dataset DataLoader and collate_fn for batching shuffling and padding.
- TensorFlow providing tf.data pipelines with batch padded_batch and prefetch.
- Hugging Face Datasets providing map with batched=True and data collators such as DataCollatorWithPadding.

### 8.2 Frameworks

Every major deep learning framework provides built-in utilities for splitting a dataset into batches automatically.

### 8.3 Tools

Data pipeline profiling tools can measure how much time is spent loading and preparing each batch that is important for training efficiency.

### 8.4 When to use each

Always use batching for datasets that do not comfortably fit in memory that is the case for the vast majority of real-world training tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes training possible on datasets far larger than available memory.
- Often leads to more stable and efficient optimization than processing all data at once.

### 9.2 Drawbacks

- Introduces batch size as an extra hyperparameter to choose covered in the next lesson.
- Requires a data loading pipeline adding some implementation complexity.

### 9.3 Trade-offs

Batching adds a small amount of pipeline complexity in exchange for making training possible at all on realistically sized datasets.

### 9.4 Common mistakes

- Not shuffling data between epochs that can cause the model to learn spurious patterns from a fixed example order.
- Choosing a batch size without considering available memory causing out-of-memory errors during training.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses a data loading utility that automatically handles batching shuffling and memory management.

### 10.2 Optimization techniques

Profile data loading time to ensure batches are prepared quickly enough to keep the model training without unnecessary waiting.

### 10.3 Performance recommendations

Use parallel data loading where available so batches are prepared while the previous batch is still being processed by the model.

---

## 11. Real Company Usage

### 11.1 Google

Google described its tf.data input pipeline framework in a 2021 paper. It showed that slow input pipelines are a real bottleneck in many training jobs and that parallel batching and prefetching fix much of it.

### 11.2 Meta

PyTorch's DataLoader with worker processes and pinned memory came out of Meta's PyTorch team and is the standard way to feed batches in PyTorch training.

### 11.3 NVIDIA

NVIDIA DALI moves image decoding and augmentation onto the GPU so batches for vision training are prepared fast enough to keep many GPUs busy.

### 11.4 Production architecture

Production systems batch in two places. Training pipelines stream data from storage into shuffled batches and serving systems group incoming requests into batches to use the GPU efficiently.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Set up a data loading pipeline that splits a dataset into batches and confirm training processes the data correctly one batch at a time.

### 12.2 Step-by-step implementation

1. Create a moderately sized synthetic dataset.
2. Set up a data loader that splits it into batches with shuffling enabled.
3. Train a small model using this batched data loader for several epochs.
4. Confirm the total number of batches processed per epoch matches the expected count based on dataset size and batch size.

### 12.3 Production-ready approach

A production-ready approach uses an efficient parallel data loading pipeline that batches and shuffles data automatically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting to shuffle data between epochs. If the data is sorted by label the model sees all of one class and then all of another and its weights swing back and forth. Another bug is computing epoch loss as the plain mean of batch losses when the last batch is smaller. Weight each batch loss by its size to get the true average.

### 13.2 Debugging techniques

If training seems slower than expected check whether data loading itself rather than model computation is the actual bottleneck.

### 13.3 Monitoring

Monitor the time spent loading each batch compared to the time spent processing it to catch data pipeline bottlenecks.

### 13.4 Logging

Log batch size and total batches per epoch alongside other training configuration details.

### 13.5 Security

When batching data from many users at inference make sure outputs are mapped back to the right request. A bug in that mapping can send one user's result to another user.

### 13.6 Cost optimization

An efficient batching and data loading pipeline keeps expensive compute hardware fully utilized avoiding wasted idle time waiting on data.

---

## 14. Summary

### 14.1 Key takeaways

- A batch is a small chunk of the training dataset processed together in one step.
- Batches make training possible on datasets too large to fit in memory at once.
- An epoch covered in the previous lesson consists of processing every batch in the dataset once.

### 14.2 Important points to remember

- Shuffle data between epochs to avoid learning spurious order-based patterns.
- Batching is handled automatically by data loading utilities in most frameworks.
- The next lesson covers batch size choosing exactly how big each chunk should be.

### 14.3 Quick revision

A batch is a manageable chunk of the training dataset processed one at a time to make training possible on data too large to fit in memory at once. The next lesson covers batch size the specific choice of how many examples go into each chunk.

