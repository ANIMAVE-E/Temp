# Mini-Batches

*AI Engineer › Fine-Tuning › Training Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/mini-batches

The previous lesson covered batch size the number that says how many examples are processed together. This lesson looks at the mini-batch itself. It covers how a dataset is cut into mini-batches and why one mini-batch gives a useful but noisy gradient. It also shows how a data loader builds them in every real training loop.

![A full dataset split into small mini-batches with the model updated after each mini-batch](../images/mini-batches/1785863630223-584798469.png)

*This is exactly what mini-batches are: small chunks of a dataset processed one at a time with the model updated after each one.*

---

## 1. Introduction

### 1.1 What is it?

A mini-batch is a small random subset of the training data used for one training step. The model runs a forward pass on it and computes the average loss. Backpropagation gives a gradient and the optimizer updates the weights once. The next step uses the next mini-batch. One pass over all mini-batches is one epoch.

### 1.2 Why does it exist?

There are two extremes. Full batch training computes the exact gradient over the whole dataset before every update. That is slow and impossible in memory for large data. Updating after every single example is cheap but very noisy and uses the GPU poorly. Mini-batches sit in between. They give a good enough gradient estimate and use the GPU's parallelism well. You also get many updates per epoch.

### 1.3 Why should you learn it?

Every training loop you write or read is built around mini-batches. That includes LLM fine-tuning with the Hugging Face Trainer. Understanding them explains steps per epoch the noise in your loss curve and why shuffling matters. It also prepares you for the next lesson on gradient accumulation which joins several mini-batches into one update.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher checking 600 answer sheets does not wait to read all of them before deciding what the class finds hard. She reads a random bundle of 30 and notes the common mistakes. She adjusts her next lesson and then picks the next bundle. Each bundle gives a slightly different picture but together they guide her well. Each bundle is a mini-batch.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a model on 2 lakh support tickets. The whole dataset cannot sit on the GPU at once. Even if it could one update per pass would make training painfully slow. Mini-batches of 16 give 12500 updates per epoch and keep GPU memory within limits.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The batch size lesson covered how to choose the number. This lesson covers what happens inside each step and how mini-batches are built and ordered. It also explains why the gradient from a mini-batch is a fair estimate of the full gradient.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Mini-batch | A small random subset of the training data used for one update |
| Training step | One forward pass backward pass and optimizer update on one mini-batch |
| Epoch | One full pass over every mini-batch in the dataset |
| Steps per epoch | The dataset size divided by the batch size rounded up or rounded down if the last partial batch is dropped |
| Full batch | Using the entire dataset for every update which is also called batch gradient descent |
| Mini-batch SGD | Stochastic gradient descent that updates on mini-batches instead of single examples or the full dataset |
| Collate function | The function that stacks or pads individual examples into one batch tensor |

### 3.2 Fundamental principles

The loss on a mini-batch is the average loss over its examples. So its gradient is the average of the per example gradients. If the mini-batch is drawn at random this average is an unbiased estimate of the full dataset gradient. It is right on average but each single estimate is noisy. The noise shrinks roughly with 1 over the square root of the batch size. Going from 16 to 64 examples halves the noise but costs four times the compute per step.

![Full batch processing the entire dataset at once compared with mini-batch processing a small chunk at a time](../images/mini-batches/1785863632213-304421330.png)

*This comparison is exactly why mini-batches became the standard approach balancing efficiency against practicality.*

### 3.3 Important components

- The dataset which holds individual examples.
- The sampler which decides the order of examples and reshuffles them every epoch.
- The data loader and collate function which group examples into mini-batches and stack or pad them into tensors.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Shuffle the order of the training examples at the start of each epoch.
> - Take the next batch_size examples and collate them into tensors.
> - Run the forward pass compute the mean loss backpropagate and take one optimizer step.
> - Repeat until every example has been used once. That ends the epoch and the next epoch reshuffles.

### 4.2 Internal processing

With N examples and batch size B there are N divided by B steps per epoch rounded up. The last mini-batch may be smaller unless drop_last is set. Each step sees different examples so the loss you log jumps around from step to step. The trend over many steps is what matters.

![A training dataset split into fixed-size mini-batches each processed with a weight update repeated until all are done](../images/mini-batches/1785863634292-808730136.png)

*This flow is exactly the basic training loop used throughout deep learning built entirely around mini-batches.*

### 4.3 Data flow

Small mini-batches use less memory and give more updates per epoch but each gradient is noisier. Large mini-batches give smoother gradients and better GPU use but fewer updates. Past a point they stop helping per unit of compute. Some noise is useful because it helps the optimizer move past flat regions. That is one reason mini-batch training often generalises well.

![Small mini-batch using less memory with noisier updates compared with large mini-batch using more memory with smoother updates](../images/mini-batches/1785863635942-512080909.png)

*This is exactly the trade-off explored further in the dedicated batch size lesson elsewhere in this course.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

During training the data loader keeps producing shuffled mini-batches. For text each mini-batch is tokenized and padded to the longest sequence in that batch with an attention mask. The batch goes through the forward and backward pass and the weights move a little after every step.

![A large training dataset split into mini-batches each flowing through forward and backward pass weights updated incrementally](../images/mini-batches/1785863637613-409245866.png)

*This end-to-end view is exactly how mini-batches structure the entire training process from raw data to updated model weights.*

### 5.2 Component interaction

- The next lesson covers gradient accumulation which adds the gradients of several mini-batches before one optimizer step when a large batch does not fit in memory.
- Batch size from the previous lesson sets how many examples go in each mini-batch.
- Epochs from the first lesson of this module count full passes over all the mini-batches.

### 5.3 Scalability considerations

Mini-batches let training scale to any dataset size because only one batch needs to be on the GPU at a time. Data can be streamed from disk. With several GPUs each GPU processes its own mini-batch. A DistributedSampler makes sure they see different examples.

### 5.4 Where it fits in production

In LLM fine-tuning the per device mini-batch is often only 1 to 8 sequences because sequences are long. Teams then use gradient accumulation to reach a larger effective batch. The data loader also packs or buckets sequences by length to reduce padding.

---

## 6. Examples

### 6.1 Beginner example

Use PyTorch's DataLoader to cut 10 examples into mini-batches of 4. A fixed generator seed makes the shuffle repeatable. The loader reshuffles at the start of every epoch.

```python
import torch
from torch.utils.data import DataLoader, TensorDataset

features = torch.arange(10).float().unsqueeze(1)
labels = features * 2
dataset = TensorDataset(features, labels)

loader = DataLoader(dataset, batch_size=4, shuffle=True,
                    generator=torch.Generator().manual_seed(0))

print("steps per epoch:", len(loader))
for epoch in range(2):
    batches = [x.squeeze(1).int().tolist() for x, _ in loader]
    print(f"epoch {epoch + 1}:", batches)

strict = DataLoader(dataset, batch_size=4, shuffle=True, drop_last=True)
print("steps per epoch with drop_last:", len(strict))
```

```text
steps per epoch: 3
epoch 1: [[3, 7, 5, 2], [0, 8, 1, 6], [9, 4]]
epoch 2: [[1, 3, 2, 7], [5, 9, 0, 6], [4, 8]]
steps per epoch with drop_last: 2
```

Ten examples with batch size 4 give 3 steps per epoch and the last mini-batch has only 2 examples. Each epoch has a different order. With drop_last the partial batch is skipped so there are 2 steps.

### 6.2 Intermediate example

Now check the claim that a mini-batch gradient is a noisy but fair estimate of the full gradient. The script fits a linear model with mean squared error. It draws 500 random mini-batches at each size and compares their gradients with the full batch gradient.

```python
import torch

torch.manual_seed(0)
n = 10000
X = torch.randn(n, 5)
y = X @ torch.tensor([1.0, -2.0, 0.5, 3.0, 0.0]) + torch.randn(n) * 0.5
w = torch.zeros(5)


def gradient(idx):
    xb, yb = X[idx], y[idx]
    return 2 * xb.T @ (xb @ w - yb) / len(idx)


full = gradient(torch.arange(n))
print("full batch gradient:", [round(v, 3) for v in full.tolist()])

for batch in (1, 8, 64, 512):
    estimates = torch.stack([gradient(torch.randint(0, n, (batch,))) for _ in range(500)])
    mean_error = (estimates.mean(0) - full).norm().item()
    spread = (estimates - full).norm(dim=1).mean().item()
    print(f"batch {batch:4d}: average estimate off by {mean_error:.3f}, "
          f"single step off by {spread:.3f}")
```

```text
full batch gradient: [-2.065, 3.967, -1.111, -6.066, 0.134]
batch    1: average estimate off by 1.078, single step off by 14.252
batch    8: average estimate off by 0.530, single step off by 6.027
batch   64: average estimate off by 0.082, single step off by 2.186
batch  512: average estimate off by 0.026, single step off by 0.796
```

A single step's gradient gets closer to the full gradient as the batch grows. The gap drops from about 14 at batch 1 to under 1 at batch 512 which roughly follows 1 over the square root of the batch size. The average of many estimates is always close to the true gradient. Mini-batches are noisy but not biased.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a 1B model on 50000 instruction examples with per device mini-batches of 8 on one GPU. That gives 6250 steps per epoch. The loss curve looks jagged step by step so they log a moving average. They set shuffle on for training and off for evaluation. They also use a collator that pads each mini-batch only to its own longest sequence.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script trains the same small network three ways for 3 epochs on 20000 examples: full batch then mini-batches of 512 then mini-batches of 32. It uses the same learning rate so the effect of update count is easy to see.

```python
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset


def make_data(n=20000):
    torch.manual_seed(0)
    X = torch.randn(n, 20)
    true_w = torch.randn(20)
    y = (X @ true_w + 0.3 * torch.randn(n) > 0).float()
    return TensorDataset(X, y)


def train(dataset, batch_size, epochs=3, lr=0.05):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(20, 32), nn.ReLU(), nn.Linear(32, 1))
    optimizer = torch.optim.SGD(model.parameters(), lr=lr)
    loss_fn = nn.BCEWithLogitsLoss()
    loader = DataLoader(dataset, batch_size=batch_size, shuffle=True,
                        generator=torch.Generator().manual_seed(2))
    steps = 0
    for _ in range(epochs):
        model.train()
        for xb, yb in loader:
            loss = loss_fn(model(xb).squeeze(1), yb)
            optimizer.zero_grad()
            loss.backward()
            optimizer.step()
            steps += 1
    model.eval()
    with torch.no_grad():
        X, y = dataset.tensors
        logits = model(X).squeeze(1)
        final_loss = loss_fn(logits, y).item()
        accuracy = ((logits > 0).float() == y).float().mean().item()
    return steps, final_loss, accuracy


if __name__ == "__main__":
    data = make_data()
    for batch_size in (len(data), 512, 32):
        steps, loss, acc = train(data, batch_size)
        label = "full batch" if batch_size == len(data) else f"mini-batch {batch_size}"
        print(f"{label:15s} updates {steps:5d}  loss {loss:.3f}  accuracy {acc:.1%}")
```

```text
full batch      updates     3  loss 0.681  accuracy 55.7%
mini-batch 512  updates   120  loss 0.406  accuracy 89.8%
mini-batch 32   updates  1875  loss 0.074  accuracy 96.9%
```

### 7.2 Code explanation

- make_data builds a simple binary classification problem with 20 features.
- train builds a DataLoader with shuffle set to true and runs a standard loop: forward loss zero_grad backward step.
- Full batch makes only 3 updates in 3 epochs and barely learns. Mini-batches of 32 make 1875 updates and reach about 97 percent accuracy with the same data and compute per epoch.
- With a fixed number of epochs smaller mini-batches win here because they update far more often. With large batches you usually raise the learning rate or train for more steps to make up for it.

### 7.3 Best coding practices

- Always shuffle training data and keep evaluation data in a fixed order.
- Use DataLoader and a collate function instead of slicing lists by hand.
- Log the loss averaged over many steps since single mini-batch losses are noisy.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch DataLoader: batch_size shuffle drop_last num_workers and collate_fn control how mini-batches are built.
- Hugging Face Datasets: map and set_format turn raw data into tensors that a DataLoader can batch.
- Hugging Face Transformers: per_device_train_batch_size in TrainingArguments and collators such as DataCollatorWithPadding and DataCollatorForLanguageModeling.

### 8.2 Frameworks

Keras fit takes a batch_size argument. JAX projects usually build mini-batches with tf.data or Grain. PyTorch Lightning and Hugging Face Accelerate wrap the PyTorch DataLoader and handle distributed sampling for you.

### 8.3 Tools

The PyTorch profiler shows whether the GPU waits for the data loader. If it does increase num_workers or enable pin_memory. Experiment trackers such as TensorBoard or Weights & Biases plot step loss and smoothed loss.

### 8.4 When to use each

Use mini-batch training for essentially all deep learning. Full batch gradient descent only makes sense for tiny datasets or classic optimisation problems. Pure single example updates are mostly a teaching tool.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Memory use is set by the batch size not the dataset size.
- Many updates per epoch give fast progress.
- Batches use the GPU's parallel hardware well.
- Gradient noise can help optimisation and generalisation.

### 9.2 Drawbacks

- Each update is based on a noisy gradient estimate so the loss curve is jagged.
- Results depend on the batch size and learning rate together.
- Small batches make BatchNorm statistics noisy although transformers use LayerNorm and are not affected.

### 9.3 Trade-offs

Smaller mini-batches give more frequent and noisier updates with less memory. Larger ones give fewer and smoother updates with more memory and better hardware use. The learning rate usually needs to change when the batch size changes.

### 9.4 Common mistakes

- Forgetting shuffle set to true so mini-batches follow the file order such as all positive examples first.
- Shuffling the evaluation set or dropping its last batch which changes the reported metric.
- Padding every sequence to the global maximum length instead of the longest in each mini-batch.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice uses a framework data loader with shuffling for training. It uses a collator that pads per mini-batch and a fixed random seed for reproducibility. For multi GPU runs it uses a distributed sampler with set_epoch called each epoch.

### 10.2 Optimization techniques

Pick the mini-batch size that fits comfortably in memory and keeps the GPU busy. Then tune the learning rate for it. If you need a larger effective batch use gradient accumulation from the next lesson.

### 10.3 Performance recommendations

Use num_workers greater than 0 and pin_memory on GPUs so the next mini-batch is ready when the current step ends. Group sequences of similar length together to cut padding.

---

## 11. Real Company Usage

### 11.1 PyTorch DataLoader

PyTorch's DataLoader is the standard way to build shuffled mini-batches in PyTorch training code. That includes the Hugging Face Trainer which uses it internally.

### 11.2 Hugging Face Trainer

The Hugging Face Trainer builds mini-batches from per_device_train_batch_size and the data collator. Setting train_sampling_strategy to group_by_length in Transformers 5 puts similar length sequences in the same mini-batch. Older versions used the group_by_length flag.

### 11.3 Large minibatch SGD at Facebook

The 2017 paper Accurate Large Minibatch SGD from Facebook AI Research trained ResNet-50 on ImageNet in one hour with mini-batches of 8192. They scaled the learning rate linearly with batch size and used a warmup.

### 11.4 An empirical model of large batch training

OpenAI's 2018 study An Empirical Model of Large-Batch Training introduced the gradient noise scale. It predicts the batch size beyond which larger mini-batches stop speeding up training.

### 11.5 Generalisation gap research

The 2017 paper On Large-Batch Training for Deep Learning by Keskar and colleagues found that very large mini-batches can converge to sharper minima that generalise worse. Small batch noise helps avoid that.

### 11.6 Distributed data loading

PyTorch DistributedSampler gives each GPU a different slice of every epoch. You call set_epoch so each epoch gets a fresh shuffle across all GPUs.

### 11.7 Production architecture

A typical training pipeline streams data from storage and tokenizes it. A data loader with several workers builds shuffled padded mini-batches. Each GPU trains on its own mini-batch and the losses are logged with smoothing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a mini-batch lab that trains the same small model with several batch sizes. Plot loss against update steps and against epochs and see how batch size changes both.

### 12.2 Step-by-step implementation

1. Start from mb3 and record the loss after every step for batch sizes 8 32 128 and full batch.
2. Plot loss against steps and against epochs for each batch size.
3. For the largest mini-batch try raising the learning rate and see how much of the gap it closes.
4. Repeat mb2 for your model to see how gradient noise changes with batch size.

### 12.3 Production-ready approach

A production approach uses a DataLoader or the Trainer with shuffling on and a padding collator. It uses a fixed seed and logs the batch size and steps per epoch for every run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting shuffle so the model sees examples in file order. If the file is sorted by label or date the loss swings wildly from batch to batch. Another is a collate error when examples have different lengths and no padding collator is used.

### 13.2 Debugging techniques

Print a few mini-batches before training. Check labels are mixed shapes are right and padding and attention masks look correct. If loss spikes at the same step every epoch shuffling is probably off.

### 13.3 Monitoring

Log step loss a smoothed loss and tokens per second. Throughput that drops over time often means the data loader is the bottleneck.

### 13.4 Logging

Log the batch size steps per epoch shuffle setting random seed and number of data loader workers for every run.

### 13.5 Security

Keep training and evaluation data separate before batching so no evaluation examples end up in training mini-batches. Do not log raw batch contents if the data is private.

### 13.6 Cost optimization

Use the largest mini-batch that fits and keeps training stable so the GPU stays busy. Make sure data loading never leaves the GPU idle. Idle GPU time is wasted money on rented hardware.

---

## 14. Summary

### 14.1 Key takeaways

- A mini-batch is a random subset of the data used for one gradient update.
- Its gradient is an unbiased but noisy estimate of the full gradient and the noise shrinks with the square root of the batch size.
- Steps per epoch equal the dataset size divided by the batch size.

### 14.2 Important points to remember

- Shuffle training data every epoch and pad per mini-batch.
- Smaller mini-batches mean more updates per epoch and larger ones mean smoother gradients.
- The next lesson covers gradient accumulation simulating a larger batch size on limited memory.

### 14.3 Quick revision

A mini-batch is a random group of examples used for one update and it is the basic unit of nearly all model training. Its gradient is a noisy but fair estimate of the full gradient. A data loader shuffles and builds mini-batches every epoch. The next lesson covers gradient accumulation simulating a larger batch size on limited memory.

