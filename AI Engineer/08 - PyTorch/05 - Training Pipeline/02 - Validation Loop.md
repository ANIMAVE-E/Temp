# Validation Loop

*AI Engineer › PyTorch › Training Pipeline* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/validation-loop

The previous lesson covered the training loop that repeats training steps across epochs. This lesson covers the validation loop. It checks the model on data it never trains on. That gives an honest read on whether the model is really learning or just memorising.

![Model trained only on training data validation loop checking it against unseen data resulting in honest read on whether the model actually generalizes](../images/validation-loop/1785934649472-566539678.png)

*This is exactly what a validation loop does: giving a model an honest check against data it has never seen during training.*

---

## 1. Introduction

### 1.1 What is it?

A validation loop runs the model over a separate held-out validation set after each training epoch (or every few hundred steps). It runs in evaluation mode with gradient tracking turned off. It only measures loss and metrics. It never updates any weight.

### 1.2 Why does it exist?

Training loss only tells you how well the model fits the examples it is being trained on. A big enough network can drive that number close to zero simply by memorising the training set. Validation loss is measured on examples the model has never trained on. So it is the first number that tells you whether the model will work on new data.

### 1.3 Why should you learn it?

This builds directly on the training loop covered in the previous lesson adding the essential honest check that a training loop alone cannot provide.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who only ever practices the exact same test questions might score perfectly on those but fail a genuinely new exam covering the same material. A validation loop checks a model against that same kind of genuinely new unseen material.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's training loss looked excellent throughout training but the model performed poorly once deployed on real new customer data. Adding a validation loop would have revealed that the model was overfitting long before deployment saving the wasted effort of shipping a broken model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The training loop covered in the previous lesson only ever shows performance on data the model has already seen. A validation loop instead checks performance on data the model has never seen the honest test that actually matters for real-world use.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Validation set | A portion of data held out from training used only to check the model's progress |
| Overfitting | When a model performs well on training data but poorly on new unseen data |
| eval mode | A model setting that changes certain layer behaviors appropriately for evaluation |

### 3.2 Fundamental principles

Training loss alone can look great while a model is actually overfitting to training data. Validation loss instead gives an honest signal on genuinely unseen data.

Two separate switches are involved and beginners often mix them up. model.eval() changes how some layers behave. Dropout stops dropping units and passes every value through. BatchNorm stops using the statistics of the current batch and uses the running mean and variance it collected during training. model.eval() does not turn off gradients. torch.no_grad() is the switch that stops PyTorch from recording operations for backpropagation. That saves memory and time. A correct validation loop needs both.

| Switch | What it changes | What it does not change |
|---|---|---|
| model.eval() | Dropout is turned off and BatchNorm uses its running statistics | Gradients are still tracked if you call backward |
| torch.no_grad() | No computation graph is built so memory use drops and the forward pass is faster | Dropout and BatchNorm still behave as in training mode |
| torch.inference_mode() | Like no_grad but stricter and slightly faster since tensors created inside cannot be used in autograd later | Layer behaviour so you still need model.eval() |
| model.train() | Switches Dropout and BatchNorm back to training behaviour | Nothing about gradients |

![Training loss alone able to look great while overfitting to training data compared with validation loss giving an honest signal on genuinely unseen data](../images/validation-loop/1785934651688-402671201.png)

*This comparison shows exactly why a validation loop matters: training loss alone can be a genuinely misleading signal on its own.*

### 3.3 Important components

- The validation set data held out from training specifically for this honest check.
- Evaluation mode a model setting ensuring certain layers behave correctly during checking.
- Disabled gradient tracking since validation only checks performance it never updates weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - After each training epoch switch the model to evaluation mode.
> - Loop over a separate validation DataLoader with no gradient tracking.
> - Compute loss on validation data without updating weights.
> - Validation loss is compared against training loss each epoch.

### 4.2 Internal processing

After each epoch you switch to evaluation mode loop over validation data with no gradient tracking compute loss without updating weights and compare that validation loss against training loss.

![After each training epoch switching the model to evaluation mode looping over a separate validation DataLoader with no gradient tracking computing loss on validation data without updating weights validation loss compared against training loss each epoch](../images/validation-loop/1785934653755-447978082.png)

*This flow is exactly the practical process behind running a validation loop alongside training.*

### 4.3 Data flow

Data flows through the validation loop like this. The validation DataLoader yields batches in a fixed order with no shuffling. Each batch goes through a forward pass only. The loss of each batch is multiplied by the batch size and added to a running total. Correct predictions are counted the same way. At the end both totals are divided by the number of validation examples. That gives one validation loss and one accuracy figure for the epoch. These numbers then drive three decisions. They reveal overfitting that training loss hides. They estimate real-world performance. They tell you when to stop and which hyperparameters to keep.

![Why run a validation loop alongside training including revealing overfitting a training loss alone would hide giving an honest estimate of real-world performance and guiding decisions like early stopping and hyperparameter tuning](../images/validation-loop/1785934656521-563478771.png)

*Recognizing these benefits together is exactly what a developer needs to see why a validation loop is a standard essential part of every real training pipeline.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training run needing an honest check on real progress has a validation loop run on held-out data after each training epoch. Validation loss is tracked alongside training loss over time catching overfitting early before it wastes further training time.

![A training run needing an honest check on real progress validation loop running on held-out data after each training epoch validation loss tracked alongside training loss over time overfitting detected early before it wastes further training time](../images/validation-loop/1785934658483-48028938.png)

*This end-to-end view is exactly how a validation loop fits into a real training pipeline catching problems before they get worse.*

### 5.2 Component interaction

- The next lesson covers testing loop the final one-time evaluation on completely held-out data.
- This builds directly on the training loop covered in the previous lesson.
- It also connects to early stopping covered later in this module that uses the validation loop's results to decide when to stop training.

### 5.3 Scalability considerations

A validation pass costs much less than a training pass over the same amount of data. It runs only the forward pass and stores no activations for backward. A training step does a forward pass plus a backward pass that costs roughly twice as much again. With very large datasets teams validate every N steps on a fixed subset instead of once per full epoch. Large language model pretraining usually sees most data only once. So it reports held-out loss every few thousand steps rather than per epoch.

### 5.4 Where it fits in production

Almost every serious training pipeline runs some form of validation at a regular interval. The results feed dashboards and early stopping. They also decide which checkpoint is kept as the best model.

---

## 6. Examples

### 6.1 Beginner example

The first example shows why model.eval() matters. The same input goes through a small network with Dropout three times in training mode and three times in evaluation mode.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Dropout(p=0.5), nn.Linear(8, 1))
x = torch.ones(1, 4)

model.train()
print("train mode:", [round(model(x).item(), 4) for _ in range(3)])

model.eval()
with torch.no_grad():
    print("eval mode: ", [round(model(x).item(), 4) for _ in range(3)])

print("requires_grad after eval():", next(model.parameters()).requires_grad)
```

Output:

```text
train mode: [-0.141, -0.141, -0.5674]
eval mode:  [-0.3621, -0.3621, -0.3621]
requires_grad after eval(): True
```

In training mode Dropout zeroes each hidden unit with probability 0.5 and scales the survivors up. So the same input can give a different output on every call. In evaluation mode the output is the same every time. Validation numbers computed in training mode would be noisy and too pessimistic. The last line shows that eval() does not touch requires_grad. Turning off gradients is the job of torch.no_grad().

### 6.2 Intermediate example

The second example trains a deliberately oversized network on 120 noisy examples and validates on 80 held-out examples after every epoch. It tracks loss and accuracy for both sets and remembers the epoch with the lowest validation loss.

```python
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader

torch.manual_seed(42)
x = torch.randn(200, 10)
y = (x[:, 0] + 0.5 * x[:, 1] > 0).long()
flip = torch.rand(200) < 0.2
y[flip] = 1 - y[flip]

train_loader = DataLoader(TensorDataset(x[:120], y[:120]), batch_size=16, shuffle=True)
val_loader = DataLoader(TensorDataset(x[120:], y[120:]), batch_size=64)

model = nn.Sequential(nn.Linear(10, 128), nn.ReLU(), nn.Linear(128, 128), nn.ReLU(), nn.Linear(128, 2))
loss_fn = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)


def run_epoch(loader, train):
    model.train(train)
    total_loss, correct, count = 0.0, 0, 0
    with torch.set_grad_enabled(train):
        for xb, yb in loader:
            logits = model(xb)
            loss = loss_fn(logits, yb)
            if train:
                optimizer.zero_grad()
                loss.backward()
                optimizer.step()
            total_loss += loss.item() * len(xb)
            correct += (logits.argmax(dim=1) == yb).sum().item()
            count += len(xb)
    return total_loss / count, correct / count


best_val, best_epoch = float("inf"), 0
for epoch in range(1, 31):
    train_loss, train_acc = run_epoch(train_loader, train=True)
    val_loss, val_acc = run_epoch(val_loader, train=False)
    if val_loss < best_val:
        best_val, best_epoch = val_loss, epoch
    if epoch % 5 == 0:
        print(f"epoch {epoch:2d}  train_loss {train_loss:.3f}  val_loss {val_loss:.3f}  train_acc {train_acc:.2f}  val_acc {val_acc:.2f}")
print(f"best validation loss {best_val:.3f} at epoch {best_epoch}")
```

Output:

```text
epoch  5  train_loss 0.463  val_loss 0.551  train_acc 0.82  val_acc 0.71
epoch 10  train_loss 0.352  val_loss 0.598  train_acc 0.89  val_acc 0.72
epoch 15  train_loss 0.276  val_loss 0.675  train_acc 0.91  val_acc 0.71
epoch 20  train_loss 0.205  val_loss 0.719  train_acc 0.94  val_acc 0.72
epoch 25  train_loss 0.145  val_loss 0.818  train_acc 0.96  val_acc 0.71
epoch 30  train_loss 0.097  val_loss 0.957  train_acc 0.99  val_acc 0.71
best validation loss 0.551 at epoch 5
```

Training loss keeps falling towards zero and training accuracy climbs to 0.99. Validation loss is lowest around epoch 5 and then rises steadily while validation accuracy stays near 0.71. That widening gap is the classic overfitting signal. Without the validation loop you would only see the training numbers and believe the model kept improving. The best epoch recorded here is exactly what early stopping (covered later in this module) uses.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team training a fraud detection model watches validation loss closely noticing it starts rising after epoch fifteen while training loss keeps falling telling them exactly when overfitting begins and informing their choice of the best model checkpoint.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training loop with a reusable validate function. It runs as shown on random data.

```python
import torch
import torch.nn as nn
import torch.optim as optim
from torch.utils.data import TensorDataset, DataLoader


def validate(model, dataloader, loss_fn):
    model.eval()
    total_loss, count = 0.0, 0
    with torch.no_grad():
        for x_batch, y_batch in dataloader:
            predictions = model(x_batch)
            loss = loss_fn(predictions, y_batch)
            total_loss += loss.item() * x_batch.size(0)
            count += x_batch.size(0)
    model.train()
    return total_loss / count


if __name__ == "__main__":
    torch.manual_seed(0)
    x = torch.rand(30, 3)
    y = x @ torch.tensor([[2.0], [-1.0], [0.5]]) + 0.1 * torch.randn(30, 1)
    train_data = TensorDataset(x[:20], y[:20])
    val_data = TensorDataset(x[20:], y[20:])
    train_loader = DataLoader(train_data, batch_size=4, shuffle=True)
    val_loader = DataLoader(val_data, batch_size=4)

    model = nn.Linear(3, 1)
    loss_fn = nn.MSELoss()
    optimizer = optim.SGD(model.parameters(), lr=0.1)

    for epoch in range(5):
        model.train()
        for x_batch, y_batch in train_loader:
            optimizer.zero_grad()
            loss = loss_fn(model(x_batch), y_batch)
            loss.backward()
            optimizer.step()

        val_loss = validate(model, val_loader, loss_fn)
        print(f"Epoch {epoch + 1}: validation loss = {val_loss:.4f}")
```

Output:

```text
Epoch 1: validation loss = 0.3551
Epoch 2: validation loss = 0.2564
Epoch 3: validation loss = 0.2008
Epoch 4: validation loss = 0.1631
Epoch 5: validation loss = 0.1697
```

### 7.2 Code explanation

- model.eval() switches the model into evaluation mode before validation runs.
- torch.no_grad() disables gradient tracking since validation never needs to update weights.
- Each batch loss is multiplied by the batch size and the total is divided by the number of examples. A plain average of batch losses would give the wrong answer when the last batch is smaller.
- model.train() switches back to training mode afterwards so the next epoch trains normally.
- The validation loader is not shuffled since order does not change the result and a fixed order makes runs easier to compare.

### 7.3 Best coding practices

- Always call model.eval() before validation and model.train() afterwards so each layer behaves correctly in each phase.
- Always wrap validation in torch.no_grad() or torch.inference_mode() to save memory and computation.
- Report metrics that matter to the task such as accuracy or F1 next to the loss. Loss alone can hide a model that is confidently wrong on a few classes.
- Never call optimizer.step() or loss.backward() inside the validation loop.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing eval mode and no_grad as the core tools for a correct validation loop.
- PyTorch Lightning covered later in this category automates validation loop management within its structured training process.

### 8.2 Frameworks

Experiment tracking frameworks commonly log both training and validation loss side by side making overfitting easy to spot visually.

### 8.3 Tools

TensorBoard (covered in the PyTorch Ecosystem module) plots training and validation loss on the same chart. That makes the gap easy to see.

### 8.4 When to use each

Use the validation loop throughout training to monitor progress and make decisions. Use the testing loop (covered next) only once at the very end for a final honest evaluation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A validation loop reveals overfitting that a training loss alone would completely hide.
- It gives an honest estimate of how the model would likely perform on real unseen data.

### 9.2 Drawbacks

- A validation loop adds some extra computation to every epoch slightly slowing down overall training time.
- A validation set that is too small can give a noisy unreliable signal.

### 9.3 Trade-offs

A validation loop trades a small amount of extra computation per epoch for a genuinely honest essential signal on model progress.

### 9.4 Common mistakes

- Forgetting model.eval() before validation so Dropout and BatchNorm behave as in training and the numbers are wrong.
- Forgetting torch.no_grad() during validation which wastes memory and can cause out-of-memory errors on large models.
- Choosing hyperparameters on the validation set so many times that the validation score itself becomes optimistic. This is why a separate test set is still needed.
- Letting the same examples appear in both training and validation data (for example duplicate rows or the same customer in both) which hides overfitting.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always includes a validation loop watching for a widening gap between training and validation loss as the key overfitting signal.

### 10.2 Optimization techniques

Keep the validation set representative of real-world data since a poorly chosen validation set gives a misleading signal.

### 10.3 Performance recommendations

Log training and validation loss together at every epoch making it easy to visually track and compare both over time.

---

## 11. Real Company Usage

### 11.1 Hugging Face Trainer

The Hugging Face Trainer runs an evaluation loop over eval_dataset at the interval set by eval_strategy (for example "epoch" or "steps"). With load_best_model_at_end=True and metric_for_best_model it reloads the checkpoint that had the best validation score once training ends.

### 11.2 PyTorch Lightning

In PyTorch Lightning you write a validation_step method and the Trainer calls it on the validation DataLoader. The framework switches to eval mode and disables gradients for you. By default it also runs two validation batches before training starts (num_sanity_val_steps=2) so a bug in the validation code fails in seconds instead of after a full epoch.

### 11.3 Keras

Keras model.fit accepts validation_data or validation_split. It then reports val_loss and any validation metrics after every epoch. Its EarlyStopping callback watches those values.

### 11.4 scikit-learn

scikit-learn MLPClassifier with early_stopping=True sets aside validation_fraction of the training data (0.1 by default). It stops training when the validation score stops improving. It is the same idea as this lesson built into a classical library.

### 11.5 Kaggle competitions

Kaggle shows a public leaderboard computed on part of the hidden test data and keeps the rest for a private leaderboard. Teams that tune too hard against the public score often drop many places when the private scores are revealed. It is a public lesson in what happens when a validation signal is overused.

### 11.6 Large model training

Teams training large language models usually see each document only once. So they cannot validate per epoch. They report loss on a fixed held-out set every few thousand steps instead and use that curve to compare runs and catch problems early.

### 11.7 Production architecture

A typical production architecture runs a validation loop after every training epoch feeding those results into monitoring dashboards and early stopping decisions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add a validation loop to a training script and compare training and validation loss over several epochs.

### 12.2 Step-by-step implementation

1. Split a sample dataset into separate training and validation sets.
2. Write a training loop that also runs a validation step after each epoch.
3. Print both training and validation loss at the end of each epoch.
4. Discuss what a widening gap between the two would tell you about the model.

### 12.3 Production-ready approach

A production-ready approach always includes a validation loop correctly switches between train and eval modes and logs both loss values consistently.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to switch back to model.train() after validation accidentally leaving the model in evaluation mode for the next training epoch.

### 13.2 Debugging techniques

When training behaves unexpectedly after adding validation check that model.train() and model.eval() are both called at the correct points in the loop.

### 13.3 Monitoring

Monitor the gap between training and validation loss throughout training treating a widening gap as an early overfitting warning sign.

### 13.4 Logging

Log training and validation loss together at every epoch building a clear historical record for later comparison.

### 13.5 Security

Ensure a validation set built from sensitive data is stored and accessed with the same protections as the training data.

### 13.6 Cost optimization

Catching overfitting early through a validation loop avoids wasting further compute on a training run that is no longer genuinely improving.

---

## 14. Summary

### 14.1 Key takeaways

- A validation loop checks model performance on held-out data revealing overfitting a training loss alone would hide.
- It runs with the model in evaluation mode and gradient tracking disabled.
- Comparing training and validation loss over time is the standard way to monitor training health.

### 14.2 Important points to remember

- Always switch between train and eval mode correctly around a validation loop.
- Always disable gradient tracking during validation.
- The next lesson covers testing loop the final one-time evaluation on completely held-out data.

### 14.3 Quick revision

A validation loop checks a model against data it never trains on giving an honest signal on whether it is genuinely learning or just memorizing. The next lesson covers testing loop the final one-time evaluation on completely held-out data.

