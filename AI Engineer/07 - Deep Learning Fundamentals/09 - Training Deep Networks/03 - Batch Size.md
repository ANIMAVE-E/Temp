# Batch Size

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/batch-size

The previous lesson covered batches the chunks a dataset gets split into for processing. Batch size is the specific choice of exactly how many examples go into each of those chunks.

![One batch and the number of examples it contains defining the batch size](../images/batch-size/1785843248312-365712141.png)

*This is exactly what batch size is: the number of examples processed together in one batch.*

---

## 1. Introduction

### 1.1 What is it?

Batch size is the number of training examples the model processes together in one training step. The model runs a forward pass on all of them, averages their losses, computes one gradient and makes one weight update.

For example a dataset of 1,000 product reviews with a batch size of 32 is split into 31 full batches of 32 reviews and one last batch of 8 reviews. One epoch therefore makes 32 weight updates. With a batch size of 100 the same epoch makes only 10 updates.

### 1.2 Why does it exist?

Batch size exists as a tunable setting because it directly affects the trade-off between memory usage training speed and the smoothness of gradient estimates during optimization.

### 1.3 Why should you learn it?

Batch size is one of the most commonly tuned hyperparameters in deep learning directly affecting both training efficiency and final model performance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sampling opinions from a small group of people gives a noisier less reliable estimate of everyone's views than sampling from a much larger group though a smaller group is far faster and cheaper to survey. Batch size involves this same kind of trade-off between sample size and speed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training on limited hardware memory needs to choose a batch size that fits without running out of memory while still training efficiently. Batch size is exactly the setting that controls this balance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without carefully choosing batch size training can either run out of memory if too large or proceed unnecessarily slowly and noisily if too small.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch size | The number of training examples processed together in one step |
| Gradient noise | How much the gradient from one batch differs from the gradient on the full dataset. It shrinks as batch size grows |
| Memory footprint | The GPU or CPU memory needed to process one batch mostly the saved activations |
| Effective batch size | The total number of examples behind one weight update across all GPUs and accumulation steps |
| drop_last | A DataLoader option that skips the final incomplete batch |

### 3.2 Fundamental principles

A small batch size produces noisier weight updates but requires less memory. A large batch size produces smoother updates but requires more memory. Batch size directly controls this trade-off.

![A small batch size producing noisier updates with less memory needed versus a large batch size producing smoother updates with more memory needed both leading to different training behavior](../images/batch-size/1785763850004-936200783.png)

*This trade-off between noise and memory is the central consideration when choosing a batch size.*

### 3.3 Important components

- Gradient noise that relates directly to stochastic and mini-batch gradient descent covered in an earlier module.
- Memory footprint the hardware constraint that limits how large a batch size can practically be.
- Training speed that is affected by both batch size and the number of batches processed per epoch.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check available hardware memory to determine an upper limit for batch size.
> - Choose an initial batch size often a power of two like thirty two or sixty four.
> - Train the model and monitor both memory usage and training stability.
> - Adjust batch size up or down based on observed memory headroom and training behavior.

### 4.2 Internal processing

Internally a larger batch size means more examples pass through every layer at once. The activations saved for the backward pass grow in direct proportion to batch size. For example one hidden layer with 4,096 outputs in float32 stores 4,096 × 4 bytes = 16 KB per example. At batch size 256 that single layer needs about 4 MB and a deep network has many such layers.

The model weights and their gradients do not grow with batch size. There is one gradient per weight no matter how many examples were averaged to produce it. The same is true for optimizer state such as Adam's moving averages. This is why reducing batch size is the first fix for an out of memory error: it cuts activation memory while everything else stays the same.

### 4.3 Data flow

Batch size determines how many examples flow through the model together at each step. It becomes the first dimension of every tensor in that step. With batch size 32 and 10 input features the input tensor has shape (32, 10). After a hidden layer of 64 units it becomes (32, 64) and the output of a single unit regression head is (32, 1). The loss then averages these 32 values into one number before backpropagation.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A larger batch size means fewer batches per epoch more memory usage and smoother gradient estimates. A smaller batch size means more batches per epoch and less memory usage.

![A larger batch size leading to fewer batches per epoch more memory and smoother gradient estimates versus a smaller batch size leading to more batches per epoch and less memory](../images/batch-size/1785763851475-975260779.png)

*This trade-off directly shapes decisions about hardware requirements and training configuration.*

### 5.2 Component interaction

- Batch size together with dataset size decides the number of iterations per epoch covered in the next lesson.
- It interacts closely with the learning rate covered in an earlier module. A common heuristic called the linear scaling rule multiplies the learning rate by k when the batch size is multiplied by k usually with a short warmup period. It works well up to a point and then breaks down for very large batches.
- Batch normalization covered in the previous module computes its statistics from the current batch. Very small batches make those statistics noisy and batch size 1 fails in training mode which is why layer or group normalization is preferred when batches must be tiny.

### 5.3 Scalability considerations

Larger batch sizes can better utilize powerful hardware like GPUs but only up to the point where memory becomes a limiting factor.

### 5.4 Where it fits in production

Production training pipelines choose batch size based on available hardware often maximizing it within memory limits for training efficiency.

---

## 6. Examples

### 6.1 Beginner example

This example shows the core trade-off directly. It measures the gradient of a simple model on many random batches of different sizes and compares how much those gradients jump around compared with the gradient on the full dataset.

```python
import torch

torch.manual_seed(0)
X = torch.randn(10000, 1)
y = 3 * X + 0.5 * torch.randn(10000, 1)
w = torch.zeros(1, requires_grad=True)

def gradient_on(idx):
    loss = ((X[idx] * w - y[idx]) ** 2).mean()
    grad, = torch.autograd.grad(loss, w)
    return grad.item()

full = gradient_on(torch.arange(len(X)))
print(f"Full dataset gradient: {full:.3f}")

for batch_size in [8, 64, 512]:
    grads = torch.tensor([gradient_on(torch.randint(0, len(X), (batch_size,))) for _ in range(300)])
    print(f"Batch size {batch_size:>3}: mean {grads.mean():.3f}  spread (std) {grads.std():.3f}")

```

Output:

```text
Full dataset gradient: -6.042
Batch size   8: mean -6.171  spread (std) 3.095
Batch size  64: mean -6.025  spread (std) 1.100
Batch size 512: mean -6.031  spread (std) 0.381
```

Every batch size points in the right direction on average. What changes is the spread. Multiplying batch size by 8 cuts the spread by roughly the square root of 8 which is about 2.8. This square root rule is why going from 8 to 64 helps a lot but going from 4,096 to 32,768 helps far less.

### 6.2 Intermediate example

Now train the same linear model with batch size 8 and batch size 256 for the same three epochs and the same learning rate.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.randn(2048, 5)
true_w = torch.tensor([[1.0], [-2.0], [0.5], [3.0], [0.0]])
y = X @ true_w + 0.1 * torch.randn(2048, 1)
dataset = TensorDataset(X, y)

for batch_size in [8, 256]:
    torch.manual_seed(1)
    model = nn.Linear(5, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.05)
    loader = DataLoader(dataset, batch_size=batch_size, shuffle=True)
    steps = 0
    for epoch in range(3):
        for xb, yb in loader:
            loss = nn.functional.mse_loss(model(xb), yb)
            optimizer.zero_grad()
            loss.backward()
            optimizer.step()
            steps += 1
    with torch.no_grad():
        full_loss = nn.functional.mse_loss(model(X), y).item()
    print(f"Batch size {batch_size:>3}: {steps:>3} updates in 3 epochs, final loss {full_loss:.4f}")

```

Output:

```text
Batch size   8: 768 updates in 3 epochs, final loss 0.0107
Batch size 256:  24 updates in 3 epochs, final loss 0.0976
```

With a fixed number of epochs and a fixed learning rate the large batch makes 32 times fewer updates and ends far behind. Each large batch step is better informed but there are simply not enough of them. This is why a bigger batch usually needs a higher learning rate or more epochs to reach the same loss.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Large model training uses the term **effective batch size**. It equals the batch size per GPU × the number of GPUs × the number of gradient accumulation steps. For example 8 examples per GPU on 8 GPUs with 4 accumulation steps gives an effective batch size of 256. Gradient accumulation is covered in the Fine-Tuning course.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that shows how batch size changes the number of batches per epoch and what happens to the leftover examples.

```python
import torch
from torch.utils.data import TensorDataset, DataLoader

X = torch.rand(200, 10)
y = torch.rand(200, 1)
dataset = TensorDataset(X, y)

for batch_size in [8, 64]:
    loader = DataLoader(dataset, batch_size=batch_size, shuffle=True)
    sizes = [xb.shape[0] for xb, yb in loader]
    print(f"Batch size {batch_size}: {len(loader)} batches per epoch, last batch has {sizes[-1]} examples")

loader = DataLoader(dataset, batch_size=64, shuffle=True, drop_last=True)
print(f"Batch size 64 with drop_last=True: {len(loader)} batches per epoch")

```

Output:

```text
Batch size 8: 25 batches per epoch, last batch has 8 examples
Batch size 64: 4 batches per epoch, last batch has 8 examples
Batch size 64 with drop_last=True: 3 batches per epoch
```

### 7.2 Code explanation

- 200 examples with batch size 8 divide exactly into 25 batches.
- With batch size 64 the loader makes 3 full batches of 64 and a fourth batch of only 8 examples. len(loader) is the ceiling of 200 / 64.
- drop_last=True throws away the incomplete last batch. This keeps every step the same size which helps batch normalization and some distributed setups at the cost of skipping a few examples each epoch.
- shuffle=True changes which examples land in which batch every epoch but not the batch sizes.

### 7.3 Best coding practices

- Start with a common batch size such as 32 or 64 and adjust based on memory and training behaviour.
- Make batch size a command line or config argument instead of a hard coded number so it can be logged and tuned.
- Use drop_last=True for training when a tiny last batch would upset batch normalization but never for validation where every example must be scored.
- Monitor GPU memory closely when increasing batch size to avoid running out of memory mid training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch exposes batch_size directly on DataLoader along with drop_last.
- TensorFlow and Keras set it with tf.data.Dataset.batch or the batch_size argument of model.fit.
- Hugging Face Transformers uses per_device_train_batch_size and gradient_accumulation_steps in TrainingArguments so the effective batch size can exceed what fits on one GPU.
- PyTorch Lightning has a batch size finder in its Tuner that searches for the largest batch that fits in memory.

### 8.2 Frameworks

Every major deep learning framework treats batch size as a standard easily configurable training parameter.

### 8.3 Tools

Memory profiling tools can help determine the maximum batch size that fits within available hardware memory.

### 8.4 When to use each

Use a larger batch size when memory allows and smoother faster training is desired. Use a smaller batch size when memory is limited or when the added gradient noise helps generalization.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Larger batch sizes provide smoother more stable gradient estimates.
- Smaller batch sizes require less memory and can sometimes generalize better due to added noise.

### 9.2 Drawbacks

- Larger batch sizes need more activation memory which is a hard limit on smaller GPUs.
- Beyond a certain size larger batches give diminishing returns because gradient noise falls only with the square root of batch size.
- Very large batches trained without retuning the learning rate often reach a worse final accuracy than smaller batches.
- Smaller batch sizes leave the GPU underused because each step does too little parallel work so an epoch takes longer in wall clock time.

### 9.3 Trade-offs

Batch size involves a direct trade-off between memory usage training speed and gradient noise with no single universally correct choice for every task.

### 9.4 Common mistakes

- Choosing a batch size purely by convention without considering the specific task and hardware.
- Increasing batch size without adjusting learning rate accordingly that can hurt training stability.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice chooses batch size based on available memory often starting from common values like thirty two sixty four or one hundred twenty eight.

### 10.2 Optimization techniques

When you change batch size by a large factor retune the learning rate. A common starting point is the linear scaling rule: double the batch size and double the learning rate with a few hundred warmup steps. Then confirm on a validation set because the rule stops holding for very large batches. If the batch you want does not fit in memory use gradient accumulation to reach the same effective batch size.

### 10.3 Performance recommendations

Use the largest batch size that comfortably fits in memory for the most efficient use of hardware unless smaller batches show a clear generalization benefit.

---

## 11. Real Company Usage

### 11.1 Facebook: ImageNet in one hour

In 2017 Facebook AI Research published Accurate Large Minibatch SGD: Training ImageNet in 1 Hour. They trained ResNet-50 with a batch size of 8,192 images across 256 GPUs using the linear scaling rule plus a gradual warmup and matched the accuracy of small batch training.

### 11.2 Google: LAMB for BERT

Researchers at Google introduced the LAMB optimizer in 2019 so that BERT could be pre trained with batch sizes as large as 32,768 and above. This cut BERT pre training time from days to about 76 minutes on TPU hardware.

### 11.3 OpenAI: batch size in tokens

The GPT-3 paper from OpenAI reports batch size in tokens rather than examples. Its largest 175 billion parameter model used a batch of about 3.2 million tokens and the paper notes that larger models can usually use larger batches. OpenAI also published An Empirical Model of Large-Batch Training which studies the point beyond which bigger batches stop helping.

### 11.4 Production architecture

Production training systems typically select batch size as one of the first hyperparameters tuned based directly on available hardware memory.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train the same model with several different batch sizes and compare training speed memory usage and final validation performance.

### 12.2 Step-by-step implementation

1. Choose three batch sizes small medium and large for the same dataset.
2. Train an identical model with each batch size keeping other settings the same.
3. Record training time per epoch and final validation performance for each.
4. Discuss the trade-offs observed between the three batch sizes.

### 12.3 Production-ready approach

A production-ready approach chooses batch size based on available memory then tunes learning rate and other hyperparameters to match.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is choosing a batch size so large that training crashes with CUDA out of memory partway through often on a longer than usual input. Another frequent one is ValueError: Expected more than 1 value per channel when training. It appears when a batch norm layer receives a batch of size 1 usually the leftover last batch. Setting drop_last=True or changing the batch size fixes it.

### 13.2 Debugging techniques

If training crashes with a memory error reduce batch size first before considering other more disruptive changes.

### 13.3 Monitoring

Monitor memory usage during training to ensure the chosen batch size leaves a safe margin below the hardware limit.

### 13.4 Logging

Log the batch size used for every training run alongside its performance results.

### 13.5 Security

Batch size has no security risk of its own during training. In a model serving API however a client controlled batch size can be abused to send huge batches that exhaust GPU memory and block other users. Always cap the maximum batch size accepted by an inference endpoint.

### 13.6 Cost optimization

Choosing an efficient batch size that maximizes hardware utilization without exceeding memory limits can meaningfully reduce total training cost.

---

## 14. Summary

### 14.1 Key takeaways

- Batch size is the number of examples processed together in one training step.
- It directly trades off memory usage training speed and gradient noise.
- Larger batches give smoother updates while smaller batches use less memory.

### 14.2 Important points to remember

- Batch size interacts closely with learning rate and batch normalization covered in earlier modules.
- Choose batch size based on available hardware memory as a starting point.
- The next lesson covers iterations counting how many batches get processed.

### 14.3 Quick revision

Batch size controls how many examples are processed together trading off memory usage training speed and gradient noise. The next lesson covers iterations that count how many of these batches get processed during training.

