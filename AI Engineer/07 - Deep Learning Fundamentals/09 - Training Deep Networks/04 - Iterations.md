# Iterations

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/iterations

The previous lesson covered batch size choosing how many examples go into each chunk. Iterations count how many of those chunks actually get processed and by extension how many individual weight updates happen.

![One batch and one full update step performed on it defining one iteration](../images/iterations/1785843249958-750521730.png)

*This is exactly what an iteration is: one complete update step using one batch of data.*

---

## 1. Introduction

### 1.1 What is it?

An iteration is one single update of the model's weights. In one iteration the training loop takes one batch runs the forward pass computes the loss runs the backward pass and calls the optimizer once. Most libraries call this a step so iteration step and training step usually mean the same thing.

For example 10,000 training images with a batch size of 100 give 100 iterations per epoch. Training for 5 epochs means 500 iterations which is 500 separate weight updates.

### 1.2 Why does it exist?

Iterations exist as the actual finest-grained unit of progress during training since every single weight update happens at the level of one iteration.

### 1.3 Why should you learn it?

Understanding iterations clarifies exactly how epochs and batch size covered in the previous two lessons connect to the actual number of weight updates performed during training.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading a book chapter by chapter involves many individual page turns each one a small step of progress that adds up to finishing the whole chapter. Training a model involves many individual iterations each one a small step of progress that adds up to completing an epoch.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to know exactly how many weight updates a training run performed not just how many epochs it ran for. Counting iterations gives this precise fine-grained answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the concept of an iteration it would be harder to precisely describe or compare training progress at the level of individual weight updates.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Iteration or step | One update of the model's weights from one processed batch |
| Iterations per epoch | How many batches it takes to see the whole training set once |
| Total training steps | The total number of iterations across all epochs of training |
| max_steps | A training budget given in iterations instead of epochs |

### 3.2 Fundamental principles

The number of iterations per epoch is the dataset size divided by the batch size rounded up. The rounding up is there because the leftover examples still form one smaller last batch. With 200 examples and batch size 32 that is 200 / 32 = 6.25 which becomes 7 iterations. If the DataLoader uses drop_last=True the leftover batch is skipped and the answer is rounded down to 6.

Total iterations = iterations per epoch × number of epochs.

![Total training examples and batch size both feeding into the calculation of the number of iterations per epoch](../images/iterations/1785763938514-400384337.png)

*This simple division connects the dataset size and batch size directly to the number of weight updates performed.*

### 3.3 Important components

- Dataset size the total number of training examples available.
- Batch size covered in the previous lesson that determines how many iterations fit into one epoch.
- Total iterations the sum across all epochs often used to define learning rate schedules covered in an earlier module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Divide the total number of training examples by the batch size to get iterations per epoch.
> - Process one batch performing one full forward and backward pass counting as one iteration.
> - Repeat until the number of iterations for this epoch is reached.
> - Multiply iterations per epoch by the total number of epochs to get the total training iterations.

### 4.2 Internal processing

Internally a training loop keeps an iteration counter. Every time it pulls one batch from the DataLoader and calls optimizer.step() the counter goes up by one. Schedulers that change the learning rate every step and loggers that record the loss every N steps both read this counter. Frameworks such as Hugging Face Trainer call it global_step and save it inside checkpoints so a resumed run continues from the right step.

### 4.3 Data flow

Each batch that flows through the model corresponds to exactly one iteration with the model's weights updated once per iteration.

One caveat comes up in large model training. With gradient accumulation the loop runs several forward and backward passes on small batches before one optimizer step. Libraries then count only the optimizer steps as training steps so the number of steps is smaller than the number of batches processed. Gradient accumulation is covered in the Fine-Tuning course.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

One epoch is one full pass through all the data. Many iterations happen within that one epoch and each iteration updates the weights once.

![One epoch as one full pass through all the data many iterations happening within that one epoch and each iteration updating weights once](../images/iterations/1785763939839-851590328.png)

*This relationship between epochs and iterations shows exactly how the two concepts covered across these lessons fit together.*

### 5.2 Component interaction

- Iterations are the building blocks of epochs covered two lessons ago and depend directly on batch size covered in the previous lesson.
- Learning rate schedules covered in an earlier module are sometimes defined in terms of total iterations rather than epochs.
- Hyperparameters covered in the next lesson control many aspects of what happens during each individual iteration.

### 5.3 Scalability considerations

Larger datasets or smaller batch sizes result in more iterations per epoch directly affecting total training time.

### 5.4 Where it fits in production

Production training pipelines often track total iterations completed as a precise measure of training progress especially for very long training runs.

---

## 6. Examples

### 6.1 Beginner example

This example works out iterations per epoch and total iterations for a 50,000 example dataset trained for 10 epochs at different batch sizes.

```python
import math

dataset_size = 50_000
epochs = 10

for batch_size in [16, 64, 128, 512]:
    per_epoch = math.ceil(dataset_size / batch_size)
    total = per_epoch * epochs
    print(f"batch {batch_size:>3}: {per_epoch:>4} iterations per epoch, {total:>5} total iterations")

```

Output:

```text
batch  16: 3125 iterations per epoch, 31250 total iterations
batch  64:  782 iterations per epoch,  7820 total iterations
batch 128:  391 iterations per epoch,  3910 total iterations
batch 512:   98 iterations per epoch,   980 total iterations
```

Moving from batch size 16 to 512 cuts the number of weight updates by about 32 times for the same 10 epochs. Note 50,000 / 64 = 781.25 which rounds up to 782.

### 6.2 Intermediate example

Large models are often trained for a fixed number of steps instead of epochs. This loop stops at max_steps even in the middle of an epoch and uses a cosine learning rate schedule whose length is set in steps.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.rand(1000, 4)
y = X.sum(dim=1, keepdim=True)
loader = DataLoader(TensorDataset(X, y), batch_size=64, shuffle=True)

model = nn.Linear(4, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
max_steps = 40
scheduler = torch.optim.lr_scheduler.CosineAnnealingLR(optimizer, T_max=max_steps)

step = 0
epoch = 0
while step < max_steps:
    epoch += 1
    for xb, yb in loader:
        loss = nn.functional.mse_loss(model(xb), yb)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        scheduler.step()
        step += 1
        if step % 10 == 0:
            print(f"step {step:>2} (epoch {epoch}): loss {loss.item():.4f}, next lr {scheduler.get_last_lr()[0]:.4f}")
        if step == max_steps:
            break

print(f"Stopped after {step} steps = {step / len(loader):.2f} epochs")

```

Output:

```text
step 10 (epoch 1): loss 0.1373, next lr 0.0854
step 20 (epoch 2): loss 0.1268, next lr 0.0500
step 30 (epoch 2): loss 0.0983, next lr 0.0146
step 40 (epoch 3): loss 0.0939, next lr 0.0000
Stopped after 40 steps = 2.50 epochs
```

The DataLoader gives 16 iterations per epoch so 40 steps end halfway through the third epoch. The scheduler lowers the learning rate after every step and reaches zero exactly at step 40. If T_max had been set to the number of epochs instead the learning rate would have hit zero after only 3 steps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Large language model training is usually described in total training steps rather than epochs because the model may see most of its data only once. If a run uses batches of 4 million tokens and has a budget of 1.4 trillion tokens it runs 1.4 trillion / 4 million = 350,000 steps. Learning rate warmup and decay are then defined in steps as well.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that runs real weight updates and counts iterations with PyTorch.

```python
import math
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.rand(200, 10)
y = torch.rand(200, 1)
loader = DataLoader(TensorDataset(X, y), batch_size=32, shuffle=True)

model = nn.Linear(10, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)

num_epochs = 5
iteration = 0
for epoch in range(num_epochs):
    for batch_X, batch_y in loader:
        loss = nn.functional.mse_loss(model(batch_X), batch_y)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        iteration += 1
    print(f"Epoch {epoch + 1} ended at iteration {iteration}")

print("Iterations per epoch:", len(loader), "=", math.ceil(len(X) / 32))
print("Total iterations across all epochs:", iteration)

```

Output:

```text
Epoch 1 ended at iteration 7
Epoch 2 ended at iteration 14
Epoch 3 ended at iteration 21
Epoch 4 ended at iteration 28
Epoch 5 ended at iteration 35
Iterations per epoch: 7 = 7
Total iterations across all epochs: 35
```

### 7.2 Code explanation

- len(loader) gives the number of batches and therefore iterations in one epoch. Here it is the ceiling of 200 / 32 = 7.
- Each pass through the inner loop runs forward backward and optimizer.step() once so the counter matches the number of weight updates exactly.
- The last batch of each epoch has only 8 examples but it still counts as one full iteration.
- After 5 epochs the counter reaches 7 × 5 = 35.

### 7.3 Best coding practices

- Track total iterations not just epochs when comparing training progress across runs with different batch sizes.
- Use total iterations rather than epochs when defining learning rate schedules for datasets seen only partially.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch exposes the number of batches per epoch as len(DataLoader).
- Hugging Face TrainingArguments accepts max_steps which overrides num_train_epochs and uses logging_steps eval_steps and save_steps for actions every N steps.
- Keras model.fit accepts steps_per_epoch to define how many batches count as one epoch.
- PyTorch Lightning Trainer accepts max_steps and exposes the counter as trainer.global_step.

### 8.2 Frameworks

Most training frameworks track iteration or step counts internally often exposing them for logging and scheduling purposes.

### 8.3 Tools

Experiment tracking tools frequently plot metrics against iteration or step count in addition to epoch number.

### 8.4 When to use each

Use iteration counts when precise fine-grained tracking of training progress is needed especially for very large datasets or partial epochs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides the most precise fine-grained measure of training progress.
- Connects directly to the actual number of weight updates performed.

### 9.2 Drawbacks

- Less intuitive than epochs for communicating training length to a general audience.
- Depends on batch size making it harder to compare directly across runs with different batch sizes.

### 9.3 Trade-offs

Iterations offer more precision than epochs but require also knowing batch size to interpret meaningfully making epochs often more convenient for high-level communication.

### 9.4 Common mistakes

- Comparing iteration counts across runs with different batch sizes without accounting for the difference.
- Confusing an iteration with an epoch when they represent very different scales of progress.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tracks both epochs and iterations using whichever is more meaningful for the specific training setup and dataset size.

### 10.2 Optimization techniques

Define learning rate schedules covered in an earlier module in terms of iterations when a dataset is seen only partially during training.

### 10.3 Performance recommendations

Log iteration count alongside epoch count for a complete picture of training progress.

---

## 11. Real Company Usage

### 11.1 Microsoft Research: ResNet

The 2015 ResNet paper from Microsoft Research describes its ImageNet training as batch size 256 for up to 600,000 iterations with the learning rate divided by 10 when the error stops improving. Iterations not epochs are the unit used.

### 11.2 Google: BERT

The BERT paper from Google states that pre training ran for 1,000,000 steps with a batch of 256 sequences. It adds that this is roughly 40 epochs over the 3.3 billion word corpus which shows how steps and epochs translate.

### 11.3 Meta: LLaMA

Meta's LLaMA paper reports its training budget in tokens with a batch of about 4 million tokens. For the larger models trained on 1.4 trillion tokens this works out to about 350,000 steps with warmup and a cosine schedule defined in steps.

### 11.4 Production architecture

Production training systems especially for very large models often describe progress in terms of total iterations or steps rather than epochs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate and compare total training iterations across several combinations of dataset size batch size and epoch count.

### 12.2 Step-by-step implementation

1. Choose several combinations of dataset size batch size and number of epochs.
2. Calculate the total number of iterations for each combination.
3. Train a model using one of these combinations and confirm the actual iteration count matches the calculation.
4. Discuss how batch size choice affects total iterations for the same number of epochs.

### 12.3 Production-ready approach

A production-ready approach tracks and logs iteration counts precisely especially for training runs where dataset size and epoch boundaries are less meaningful.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is comparing training progress across runs using epoch count alone when their batch sizes differ. Another frequent bug is a scheduler sized in epochs but stepped every iteration. OneCycleLR for example raises ValueError: Tried to step X times. The specified number of total steps is Y when it is stepped more times than total_steps. Set total_steps to iterations per epoch × epochs.

### 13.2 Debugging techniques

If two training runs with the same epoch count perform differently check whether their batch sizes and therefore their iteration counts actually matched.

### 13.3 Monitoring

Monitor both epoch and iteration counts together for a complete view of training progress.

### 13.4 Logging

Log total iterations alongside epochs and batch size for every training run.

### 13.5 Security

Iterations have no security risk of their own. One practical point: the step counter is saved in checkpoints so a checkpoint from an untrusted source should be loaded with torch.load(weights_only=True) which is the default since PyTorch 2.6.

### 13.6 Cost optimization

Tracking iterations precisely helps estimate and control training cost since compute cost often scales directly with the number of iterations performed.

---

## 14. Summary

### 14.1 Key takeaways

- An iteration is one weight update corresponding to processing one batch.
- Iterations per epoch depend on both dataset size and batch size.
- Iterations give the most precise fine-grained measure of training progress.

### 14.2 Important points to remember

- Comparing iteration counts requires accounting for differences in batch size.
- Large-scale training is often described in terms of iterations or steps rather than epochs.
- The next lesson covers hyperparameters the settings that shape every one of these iterations.

### 14.3 Quick revision

An iteration is one weight update from processing one batch with iterations per epoch depending on dataset size and batch size together. The next lesson covers hyperparameters the broader set of settings that shape every one of these individual training steps.

