# Training Loops

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/training-loops

The previous lesson covered learning curves that read what happened during training. A training loop is the actual code that makes training happen in the first place producing the metrics behind those curves.

![A forward pass computing loss a backward pass and updating weights repeating each step](../images/training-loops/1785843254896-609380288.png)

*This is exactly what a training loop is: the repeated cycle of forward pass loss backward pass and update.*

---

## 1. Introduction

### 1.1 What is it?

A training loop is the code that repeatedly takes a batch of data runs it through the model measures the loss and updates the weights. It is usually two nested loops: an outer loop over epochs and an inner loop over the batches of one epoch.

In PyTorch you write this loop yourself in about ten lines. Higher level tools such as Keras model.fit or the Hugging Face Trainer run the same loop for you behind one function call. Knowing what happens inside it is what lets you debug a model that refuses to learn.

### 1.2 Why does it exist?

A training loop exists because training a model requires repeating the same core steps forward pass loss calculation backpropagation and weight update many times over.

### 1.3 Why should you learn it?

The training loop is where nearly every concept covered throughout this course from forward propagation to optimizers to batch size actually comes together in working code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A factory assembly line repeats the exact same sequence of steps for every single item that passes through it. A training loop repeats this same kind of consistent sequence of steps for every batch of data that passes through during training.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs reliable repeatable code that correctly implements every step of training from data loading through weight updates without missing any step. A well-structured training loop ensures this consistency.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear correct training loop even perfectly good hyperparameters and architecture choices covered throughout this course would fail to actually train a working model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Training loop | The code structure that repeatedly trains a model over batches and epochs |
| Forward pass | Computing predictions from input data covered in an earlier module |
| Backward pass | Computing gradients through backpropagation covered in an earlier module |
| optimizer.zero_grad() | Clears the gradients left from the previous batch |
| optimizer.step() | Applies the current gradients to update the weights |
| model.train() | Puts layers such as dropout and batch normalisation into training behaviour |

### 3.2 Fundamental principles

Every training step follows the same core actions: get a batch of data run it forward through the model calculate the loss clear old gradients backpropagate and update the weights. In PyTorch that is model(x) then loss_fn then optimizer.zero_grad() then loss.backward() then optimizer.step(). Clearing the gradients matters because PyTorch adds new gradients to whatever is already stored instead of replacing them.

![Getting a batch of data running a forward pass through the model calculating the loss and backpropagating to update weights](../images/training-loops/1785764178699-189653435.png)

*These four steps repeated for every batch are the entire core logic behind every training loop.*

### 3.3 Important components

- The batch loop iterating over batches covered in an earlier lesson of this module.
- The epoch loop iterating over the batch loop multiple times covered two lessons ago.
- The optimizer step covered in an earlier module that actually applies the calculated gradients to update weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start an outer loop that runs once per epoch covered two lessons ago.
> - Inside it start an inner loop that runs once per batch covered in an earlier lesson.
> - For each batch run a forward pass calculate loss backpropagate and update weights.
> - After the inner loop finishes optionally log metrics and move to the next epoch.

### 4.2 Internal processing

Internally the loop coordinates four objects: the DataLoader that yields batches the model the loss function and the optimizer. loss.backward() fills the .grad field of every parameter. optimizer.step() reads those .grad fields and updates the weights using its rule such as SGD or Adam. model.train() at the start of each epoch makes dropout and batch normalisation behave in training mode.

### 4.3 Data flow

Data flows from a data loader into the model producing predictions that flow into the loss function whose gradients then flow back through backpropagation to update the weights.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The outer loop runs once per epoch while the inner loop runs once per batch. Every batch inside that inner loop runs the same four core steps.

![An outer loop with one iteration per epoch an inner loop with one iteration per batch and every batch running the same four core steps](../images/training-loops/1785764180114-251412804.png)

*This nested loop structure is the skeleton underlying nearly every deep learning training script.*

### 5.2 Component interaction

- The training loop uses batches and epochs both covered earlier in this module as its two levels of iteration.
- It relies on forward propagation and backpropagation covered in earlier modules for its core computation.
- The validation loop covered next runs between training epochs and measures progress on held out data without updating weights.

### 5.3 Scalability considerations

A well-structured training loop scales cleanly from small experiments to large multi-day training runs since the core logic remains the same regardless of scale.

### 5.4 Where it fits in production

Every production deep learning system is built around some form of training loop often wrapped in additional logging checkpointing and monitoring code.

---

## 6. Examples

### 6.1 Beginner example

A minimal training loop for a two class problem. The model should get better every epoch.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X = torch.randn(400, 2)
y = (X[:, 0] + X[:, 1] > 0).long()
loader = DataLoader(TensorDataset(X, y), batch_size=32, shuffle=True)

model = nn.Linear(2, 2)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
loss_fn = nn.CrossEntropyLoss()

for epoch in range(5):
    correct = 0
    for xb, yb in loader:
        logits = model(xb)
        loss = loss_fn(logits, yb)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        correct += (logits.argmax(dim=1) == yb).sum().item()
    print(f"Epoch {epoch + 1}: last batch loss {loss.item():.3f}, training accuracy {correct / len(X):.3f}")

```

Output:

```text
Epoch 1: last batch loss 0.348, training accuracy 0.635
Epoch 2: last batch loss 0.330, training accuracy 0.843
Epoch 3: last batch loss 0.340, training accuracy 0.915
Epoch 4: last batch loss 0.251, training accuracy 0.940
Epoch 5: last batch loss 0.189, training accuracy 0.963
```

Training accuracy climbs from 0.635 to 0.963 so the loop is doing its job. The loss shown is only the last batch of each epoch so it jumps around a little. The complete implementation in 7.1 averages over the whole epoch instead.

### 6.2 Intermediate example

This example shows the most famous training loop bug. Without zero_grad() the gradient from each batch is added to the gradients of all earlier batches. optimizer.step() is left out here so that the true gradient stays at 2.0 in every batch.

```python
import torch
import torch.nn as nn

w = nn.Parameter(torch.tensor([1.0]))
optimizer = torch.optim.SGD([w], lr=0.1)
x = torch.tensor([2.0])

for step in range(3):
    loss = (w * x).sum()
    loss.backward()
    print(f"Without zero_grad, batch {step + 1}: w.grad = {w.grad.item()}")

optimizer.zero_grad()
for step in range(3):
    optimizer.zero_grad()
    loss = (w * x).sum()
    loss.backward()
    print(f"With zero_grad,    batch {step + 1}: w.grad = {w.grad.item()}")

```

Output:

```text
Without zero_grad, batch 1: w.grad = 2.0
Without zero_grad, batch 2: w.grad = 4.0
Without zero_grad, batch 3: w.grad = 6.0
With zero_grad,    batch 1: w.grad = 2.0
With zero_grad,    batch 2: w.grad = 2.0
With zero_grad,    batch 3: w.grad = 2.0
```

Without clearing the gradient keeps growing 2 then 4 then 6 so the weight update gets bigger every batch even though the data has not changed. With zero_grad() each batch gets its own correct gradient. This accumulation is not always a bug. Gradient accumulation covered in the Fine-Tuning course uses it on purpose by calling zero_grad() only every few batches.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft's DeepSpeed library keeps the same loop shape but hands each step to an engine object. Instead of loss.backward() and optimizer.step() the loop calls model_engine.backward(loss) and model_engine.step(). The engine then adds mixed precision gradient accumulation and sharding across many GPUs without changing the structure you learned here.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training loop with PyTorch written the way real projects write it: a train_one_epoch function device handling model.train() and a correct epoch average.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
device = "cuda" if torch.cuda.is_available() else "cpu"

X = torch.randn(1000, 10)
y = X @ torch.randn(10, 1) + 0.1 * torch.randn(1000, 1)
dataset = TensorDataset(X, y)
loader = DataLoader(dataset, batch_size=32, shuffle=True)

model = nn.Sequential(nn.Linear(10, 32), nn.ReLU(), nn.Linear(32, 1)).to(device)
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()

def train_one_epoch(model, loader, optimizer, loss_fn):
    model.train()
    total_loss = 0.0
    for batch_X, batch_y in loader:
        batch_X, batch_y = batch_X.to(device), batch_y.to(device)
        predictions = model(batch_X)
        loss = loss_fn(predictions, batch_y)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        total_loss += loss.item() * batch_X.size(0)
    return total_loss / len(loader.dataset)

for epoch in range(10):
    avg_loss = train_one_epoch(model, loader, optimizer, loss_fn)
    if epoch % 3 == 0 or epoch == 9:
        print(f"Epoch {epoch + 1}, average loss: {avg_loss:.4f}")

```

Output on a CPU:

```text
Epoch 1, average loss: 8.8495
Epoch 4, average loss: 0.0852
Epoch 7, average loss: 0.0346
Epoch 10, average loss: 0.0187
```

### 7.2 Code explanation

- train_one_epoch keeps the inner batch loop in one function so the outer epoch loop stays short and the validation loop in the next lesson can sit beside it.
- model.train() is called at the start of every epoch so dropout and batch normalisation are in training mode even if an evaluation step switched them off.
- Each batch is moved to the same device as the model. Skipping this raises an error saying tensors are on different devices.
- optimizer.zero_grad() loss.backward() and optimizer.step() implement the backpropagation and update step covered in an earlier module.
- loss.item() turns the loss into a plain Python number. Multiplying by the batch size and dividing by the dataset size gives a true average even though the last batch has only 8 examples.

### 7.3 Best coding practices

- Call optimizer.zero_grad() once per batch before backward() unless you are deliberately accumulating gradients.
- Use loss.item() when logging. Adding the loss tensor itself keeps the whole computation graph alive and memory grows every batch.
- Put the batch loop in a function and call model.train() inside it.
- Track and log average loss per epoch to make it easy to review training progress afterward.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch where you write the training loop yourself for full control.
- PyTorch Lightning where you write training_step and the Trainer runs the loop.
- Keras where model.fit runs the whole loop including validation and callbacks.
- Hugging Face Trainer for transformer models and Hugging Face Accelerate which keeps your own loop but handles devices mixed precision and multi GPU with accelerator.backward(loss).

### 8.2 Frameworks

Some frameworks provide a fully built-in training loop like Keras's fit method while others like raw PyTorch expect the loop to be written explicitly.

### 8.3 Tools

Training loop templates and boilerplate generators can help teams start new projects with a solid well-structured training loop.

### 8.4 When to use each

Use a higher-level training loop abstraction for standard tasks and write a custom loop when fine-grained control over the training process is needed.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides full control and visibility into exactly how training happens.
- Makes it straightforward to add custom logic like logging or special handling for certain batches.

### 9.2 Drawbacks

- Writing a training loop manually involves some boilerplate code that must be gotten right.
- A bug in the training loop can silently produce incorrect training without an obvious error.

### 9.3 Trade-offs

Writing a custom training loop trades some initial setup effort for full flexibility and control while higher-level abstractions trade some control for convenience.

### 9.4 Common mistakes

- Forgetting to call optimizer.zero_grad() causing gradients to accumulate incorrectly across batches.
- Accidentally computing metrics or logging using training-mode behavior when evaluation mode should be used instead.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice structures the training loop clearly with explicit steps for forward pass loss calculation backpropagation and weight update.

### 10.2 Optimization techniques

Keep the core training loop simple and readable adding logging and other features around it rather than tangling them into the core logic.

### 10.3 Performance recommendations

Profile the training loop to identify whether time is spent mostly in data loading computation or logging and optimize the actual bottleneck.

---

## 11. Real Company Usage

### 11.1 Microsoft: DeepSpeed

Microsoft open sourced DeepSpeed in 2020. Its engine wraps the standard PyTorch loop and was used to train large models such as Megatron-Turing NLG 530B together with NVIDIA.

### 11.2 Google: MaxText

Google publishes MaxText an open source JAX training codebase for large language models on TPUs and GPUs. Its training step follows the same pattern of forward pass loss gradients and optimizer update written in JAX.

### 11.3 Meta: torchtune

Meta's PyTorch team maintains torchtune a library of fine tuning recipes for models such as Llama. Each recipe is a readable hand written PyTorch training loop rather than a hidden trainer class.

### 11.4 Hugging Face: Trainer

The Hugging Face Trainer class runs the training loop for a very large number of open source fine tuning projects. Its source code is public and shows the same zero_grad backward and step sequence plus logging evaluation and checkpointing hooks.

### 11.5 Production architecture

Production training systems build extensively around a core training loop adding logging checkpointing and distributed training support around it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a complete training loop from scratch for a small model including metric logging.

### 12.2 Step-by-step implementation

1. Set up a small dataset and model.
2. Write a training loop with nested epoch and batch iteration.
3. Add logging of average loss per epoch.
4. Verify the loss decreases consistently across epochs confirming the loop works correctly.

### 12.3 Production-ready approach

A production-ready approach wraps a clear correct core training loop with the validation loop covered in the next lesson checkpointing covered later in this module and logging of every epoch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting optimizer.zero_grad() which silently makes gradients accumulate across batches. Another is writing total_loss += loss instead of loss.item(). That keeps every batch's computation graph in memory and ends in an out of memory error after many batches. A third is calling model.eval() for validation and never calling model.train() again so dropout stays off for the rest of training.

### 13.2 Debugging techniques

If loss does not decrease at all carefully review the training loop for missing steps such as a missing backward call or optimizer step.

### 13.3 Monitoring

Monitor loss values printed during early training to catch training loop bugs quickly before wasting significant compute time.

### 13.4 Logging

Log loss and other metrics at a consistent point in the training loop such as the end of every epoch.

### 13.5 Security

The loop itself has no special risk but it often runs code you did not write. Loading a dataset or model with trust_remote_code=True in Hugging Face runs Python from the model repository on your machine and torch.load on an untrusted file can run code unless weights_only=True is used. Only enable these for sources you trust.

### 13.6 Cost optimization

An efficient training loop free of unnecessary overhead directly reduces wasted compute time and training cost.

---

## 14. Summary

### 14.1 Key takeaways

- A training loop repeatedly processes batches to update model weights across epochs.
- It follows four core steps: forward pass loss calculation backpropagation and weight update.
- It ties together concepts from nearly every earlier module of this course.

### 14.2 Important points to remember

- Always call optimizer.zero_grad() before backpropagation to avoid gradient accumulation bugs.
- Keep the core loop simple adding logging and other features around it.
- The next lesson covers validation loops that run after each training epoch without updating weights.

### 14.3 Quick revision

A training loop repeats the core steps of forward pass loss calculation zero_grad backpropagation and weight update across every batch and epoch. The next lesson covers validation loops which check progress on held out data after each epoch without updating weights.

