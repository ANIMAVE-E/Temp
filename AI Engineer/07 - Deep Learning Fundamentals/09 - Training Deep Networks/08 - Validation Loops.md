# Validation Loops

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/validation-loops

The previous lesson covered training loops that update weights from training data. A validation loop runs after each training epoch and checks progress on held out data without ever updating the weights.

![Training paused and the model evaluated on a validation set without updating weights](../images/validation-loops/1785843256377-678305455.png)

*This is exactly what a validation loop does: it checks progress on unseen data without letting that data influence the weights.*

---

## 1. Introduction

### 1.1 What is it?

A validation loop runs the validation set through the model to measure loss and other metrics. It does a forward pass only. There is no backward pass no optimizer step and no change to the weights.

The validation set is a slice of labelled data kept aside from training for example 10 to 20 percent of the examples. Because the model never learns from it the validation score is an honest estimate of how the model will do on new data.

### 1.2 Why does it exist?

Validation loops exist to measure how well a model performs on data it was not trained on that is essential for detecting overfitting covered in an earlier module.

### 1.3 Why should you learn it?

Validation loops appear alongside training loops in nearly every real training script making them essential for correctly measuring a model's true performance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student taking a practice test under exam-like conditions without being allowed to study the answers afterward gets an honest measure of their actual understanding. A validation loop gives a model this same honest no-learning-allowed check.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to measure a model's real-world performance during training not just how well it fits the data it has already memorized. A validation loop provides exactly this honest measurement.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a validation loop a team would have no reliable way to detect overfitting covered in an earlier module while training is still in progress.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Validation loop | Code that measures model performance on validation data without updating weights |
| Evaluation mode | model.eval() which turns off dropout and makes batch normalisation use its stored running statistics |
| No gradient context | torch.no_grad() which skips building the computation graph to save memory and time |
| Inference mode | torch.inference_mode() a stricter and slightly faster version of no_grad for pure evaluation |

### 3.2 Fundamental principles

A validation batch runs a forward pass and calculates loss exactly like a training batch. The key difference is that no backpropagation or weight update ever happens.

![A validation batch running a forward pass loss being calculated as usual and no backpropagation or weight update happening](../images/validation-loops/1785764254131-142776320.png)

*This absence of weight updates is the single defining difference between a validation loop and a training loop covered in the previous lesson.*

### 3.3 Important components

- Evaluation mode that disables dropout and switches batch normalization behavior both covered in earlier modules.
- A no-gradient context that skips unnecessary gradient calculation during validation for efficiency.
- Validation data kept separate from training data specifically for this honest performance check.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Switch the model to evaluation mode disabling dropout and other training-only behavior.
> - Disable gradient calculation to save memory and computation.
> - Run each validation batch through a forward pass and calculate loss.
> - Average the loss across all validation batches and log the result.

### 4.2 Internal processing

Internally model.eval() and torch.no_grad() do two separate jobs and you need both. model.eval() changes how layers behave: dropout stops dropping units and batch normalisation uses the running mean and variance it saved during training instead of the current batch statistics. torch.no_grad() changes nothing about the layers but stops PyTorch from recording operations for backpropagation which saves memory and time.

Using only one of them is a common mistake. no_grad() alone still leaves dropout switched on. eval() alone still builds a computation graph that is never used.

### 4.3 Data flow

Validation data flows through the model exactly like training data during the forward pass but the resulting loss is only measured never used to update weights.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The training loop runs for the whole epoch and the validation loop runs once at the end of that epoch with both losses logged together.

![The training loop running for the whole epoch the validation loop running once at the end of that epoch and both losses logged together](../images/validation-loops/1785764255640-245858633.png)

*This placement at the end of each epoch is exactly how the paired training and validation curves from two lessons ago get produced.*

### 5.2 Component interaction

- The validation loop runs after the training loop covered in the previous lesson typically once per epoch.
- It produces the validation curve half of the learning curves covered two lessons ago.
- Checkpointing covered next often uses validation performance to decide which model version is worth saving.

### 5.3 Scalability considerations

Validation loops add relatively little overhead compared to training since they skip backpropagation and gradient calculation entirely.

### 5.4 Where it fits in production

Every production training pipeline includes a validation loop typically run at the end of every epoch to track model progress.

---

## 6. Examples

### 6.1 Beginner example

This example shows what model.eval() and torch.no_grad() actually change. The same input goes through a small network with dropout three times in each mode.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Dropout(p=0.5), nn.Linear(8, 1))
x = torch.ones(1, 4)

model.train()
print("train mode:", [round(model(x).item(), 3) for _ in range(3)])

model.eval()
with torch.no_grad():
    print("eval mode: ", [round(model(x).item(), 3) for _ in range(3)])
    out = model(x)
print("requires_grad inside no_grad:", out.requires_grad)

```

Output:

```text
train mode: [-0.141, -0.141, -0.567]
eval mode:  [-0.362, -0.362, -0.362]
requires_grad inside no_grad: False
```

In train mode dropout switches off different units each time so the same input gives different outputs. In eval mode the output is the same every time. The last line shows no_grad() at work: the output does not track gradients so no graph is kept in memory.

### 6.2 Intermediate example

A subtle validation bug is averaging the loss of each batch instead of each example. When the last batch is smaller its examples get far too much weight. Here the 50 validation examples split into batches of 16 16 16 and 2 and only the last 2 examples have a large error.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(0)
X_val = torch.randn(50, 3)
y_val = X_val.sum(dim=1, keepdim=True)
y_val[48:] += 10
val_loader = DataLoader(TensorDataset(X_val, y_val), batch_size=16)

model = nn.Linear(3, 1)
with torch.no_grad():
    model.weight.fill_(1.0)
    model.bias.zero_()
loss_fn = nn.MSELoss()

model.eval()
batch_means, total, count = [], 0.0, 0
with torch.no_grad():
    for xb, yb in val_loader:
        loss = loss_fn(model(xb), yb)
        batch_means.append(loss.item())
        total += loss.item() * xb.size(0)
        count += xb.size(0)

print("batch sizes:", [len(xb) for xb, _ in val_loader])
print(f"mean of batch means:  {sum(batch_means) / len(batch_means):.3f}")
print(f"true per example mean: {total / count:.3f}")

```

Output:

```text
batch sizes: [16, 16, 16, 2]
mean of batch means:  25.000
true per example mean: 4.000
```

Each of the last 2 examples has a squared error of 100 and every other example has 0. The true average is 200 / 50 = 4. Averaging the four batch means gives (0 + 0 + 0 + 100) / 4 = 25 which is six times too high. Multiplying each batch loss by its batch size and dividing by the total count fixes it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Production scripts run the validation loop at the end of every epoch or every N steps for long runs. The result decides two things: whether to save the current weights as the best checkpoint and whether to stop early when validation loss has not improved for several evaluations. Keras EarlyStopping and ModelCheckpoint callbacks and the Hugging Face Trainer option load_best_model_at_end are built on exactly this.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example with a training loop and a validation loop working together. The validation loop reports both loss and accuracy and marks the best epoch.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader
from sklearn.datasets import make_moons

X, y = make_moons(n_samples=1000, noise=0.3, random_state=0)
X = torch.tensor(X, dtype=torch.float32)
y = torch.tensor(y)
train_loader = DataLoader(TensorDataset(X[:800], y[:800]), batch_size=32, shuffle=True)
val_loader = DataLoader(TensorDataset(X[800:], y[800:]), batch_size=64)

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(2, 64), nn.ReLU(), nn.Dropout(0.2), nn.Linear(64, 2))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.CrossEntropyLoss()

def train_one_epoch():
    model.train()
    total = 0.0
    for xb, yb in train_loader:
        loss = loss_fn(model(xb), yb)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        total += loss.item() * xb.size(0)
    return total / len(train_loader.dataset)

@torch.no_grad()
def evaluate():
    model.eval()
    total_loss, correct = 0.0, 0
    for xb, yb in val_loader:
        logits = model(xb)
        total_loss += loss_fn(logits, yb).item() * xb.size(0)
        correct += (logits.argmax(dim=1) == yb).sum().item()
    n = len(val_loader.dataset)
    return total_loss / n, correct / n

best_val = float("inf")
for epoch in range(1, 11):
    train_loss = train_one_epoch()
    val_loss, val_acc = evaluate()
    marker = ""
    if val_loss < best_val:
        best_val = val_loss
        marker = "  <- best so far"
    print(f"epoch {epoch:>2}: train {train_loss:.3f}  val {val_loss:.3f}  val acc {val_acc:.3f}{marker}")

```

Output:

```text
epoch  1: train 0.442  val 0.345  val acc 0.835  <- best so far
epoch  2: train 0.317  val 0.325  val acc 0.845  <- best so far
epoch  3: train 0.292  val 0.313  val acc 0.840  <- best so far
epoch  4: train 0.273  val 0.282  val acc 0.870  <- best so far
epoch  5: train 0.254  val 0.284  val acc 0.875
epoch  6: train 0.255  val 0.269  val acc 0.890  <- best so far
epoch  7: train 0.236  val 0.283  val acc 0.905
epoch  8: train 0.253  val 0.262  val acc 0.895  <- best so far
epoch  9: train 0.246  val 0.267  val acc 0.895
epoch 10: train 0.228  val 0.277  val acc 0.905
```

### 7.2 Code explanation

- evaluate() is decorated with @torch.no_grad() so no gradients are tracked anywhere inside it.
- model.eval() at the start of evaluate() turns off dropout. train_one_epoch() calls model.train() at its start so dropout comes back for the next epoch.
- The validation loader does not shuffle because order does not matter for measuring and a fixed order is easier to debug.
- Loss is weighted by batch size and divided by the number of examples so the average is exact.
- Validation loss bounces a little between epochs. The best epoch here is 8 not the last one which is why checkpointing by validation loss matters.

### 7.3 Best coding practices

- Always switch back to model.train() after validation before continuing training in the next epoch. Putting model.train() at the top of the training function does this automatically.
- Use torch.no_grad() or torch.inference_mode() during validation since gradients are never needed there.
- Never shuffle or augment validation data so that scores are comparable between epochs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing model.eval() torch.no_grad() and torch.inference_mode() for hand written validation loops.
- Keras where model.fit(validation_data=...) runs validation after every epoch and validation_freq changes how often.
- Hugging Face Trainer where eval_strategy set to epoch or steps controls when evaluation runs. Older code calls this option evaluation_strategy.
- PyTorch Lightning where you write validation_step and the Trainer calls it with eval mode and no_grad already applied.

### 8.2 Frameworks

Most training frameworks provide direct support for running a validation loop alongside or after training often as a simple configuration option.

### 8.3 Tools

Experiment tracking tools log validation metrics alongside training metrics enabling the paired learning curves covered two lessons ago.

### 8.4 When to use each

Always include a validation loop when a separate validation set is available that should be the case for nearly every real training setup.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives an honest measure of model performance on unseen data.
- Enables detection of overfitting covered in an earlier module while training is still in progress.

### 9.2 Drawbacks

- Requires setting aside data that cannot be used for training.
- Adds some extra computation time to each epoch though generally much less than the training loop itself.

### 9.3 Trade-offs

Running a validation loop costs some extra time and held-out data in exchange for a reliable honest measure of how well the model is actually generalizing.

### 9.4 Common mistakes

- Forgetting to switch the model to evaluation mode before validation causing dropout or batch normalization to behave incorrectly.
- Forgetting to switch back to training mode after validation before continuing to the next training epoch.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice runs a validation loop at the end of every training epoch logging results alongside training metrics.

### 10.2 Optimization techniques

Use a no-gradient context during validation to reduce memory usage and speed up the validation step.

### 10.3 Performance recommendations

Keep validation batch size reasonably large since memory constraints matter less without gradient tracking.

---

## 11. Real Company Usage

### 11.1 Google: Keras

Keras developed at Google runs a validation loop inside model.fit whenever validation_data or validation_split is given. Its EarlyStopping and ModelCheckpoint callbacks then read the logged val_loss.

### 11.2 Hugging Face: Trainer

The Hugging Face Trainer runs evaluation on a schedule set by eval_strategy and can reload the best checkpoint at the end with load_best_model_at_end and metric_for_best_model.

### 11.3 Lightning AI: PyTorch Lightning

PyTorch Lightning runs a short sanity check of the validation loop before training starts so a bug in validation code fails in seconds rather than after the first long epoch.

### 11.4 Production architecture

Production training systems run a validation loop after every training epoch as a standard required step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend a training loop from the previous lesson to include a validation loop and log both training and validation loss each epoch.

### 12.2 Step-by-step implementation

1. Split a dataset into training and validation portions.
2. Write a training loop similar to the one covered in the previous lesson.
3. Add a validation loop that runs at the end of every epoch.
4. Confirm both training and validation loss are logged consistently across all epochs.

### 12.3 Production-ready approach

A production-ready approach always pairs a training loop with a validation loop using validation results to inform checkpointing and early stopping decisions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is leaving the model in evaluation mode after validation which disables dropout for the next training epoch. The opposite mistake is worse for batch normalisation. Running validation in train mode makes batch norm update its running statistics from validation data so information from the validation set leaks into the model and the score is no longer honest.

### 13.2 Debugging techniques

If validation loss looks unexpectedly different from training loss on the same data check whether the model was correctly switched to evaluation mode.

### 13.3 Monitoring

Monitor validation loss every epoch comparing it against training loss to watch for overfitting covered in an earlier module.

### 13.4 Logging

Log validation metrics at the same frequency as training metrics for consistent paired learning curves.

### 13.5 Security

Validation data deserves the same protection as training data because it often holds real customer records. Do not print or log raw validation examples to shared dashboards. Also keep the validation set free of examples that also appear in training data. Duplicates make the score look better than the model really is.

### 13.6 Cost optimization

A no-gradient context during validation reduces memory usage and computation keeping the added cost of validation small relative to training.

---

## 14. Summary

### 14.1 Key takeaways

- A validation loop measures model performance on held out data without updating weights.
- It needs model.eval() for layer behaviour and torch.no_grad() for memory and speed.
- It runs after the training loop typically once per epoch.

### 14.2 Important points to remember

- Always switch back to training mode after validation completes.
- Validation loops enable detecting overfitting while training is still in progress.
- The next lesson covers checkpointing saving training progress so it is not lost.

### 14.3 Quick revision

A validation loop checks model performance on held out data without ever updating weights and runs after each epoch of the training loop covered in the previous lesson. The next lesson covers checkpointing saving training progress so good results are not lost.

