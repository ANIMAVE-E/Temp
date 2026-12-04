# Checkpointing

*AI Engineer › Orchestration Frameworks › State & Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/checkpointing

The previous lesson covered validation loops checking how well training is going. Checkpointing saves that progress periodically so hours or days of training are never lost to an unexpected interruption.

![Training in progress with model state saved periodically allowing resuming from a saved checkpoint](../images/checkpointing/1785843257910-435636803.png)

*This is exactly what checkpointing does: it saves training progress periodically so it can be resumed later if needed.*

---

## 1. Introduction

### 1.1 What is it?

Checkpointing saves a snapshot of training to disk at regular points. A full checkpoint holds the model weights the optimizer state the learning rate scheduler state the current epoch or step and the best validation score so far. With all of that a crashed or stopped job can continue as if nothing happened.

Do not confuse this with gradient checkpointing also called activation checkpointing. That is a memory saving trick that recomputes activations during the backward pass and it is covered in the Fine-Tuning course. This lesson is about saving training state to disk.

### 1.2 Why does it exist?

Checkpointing exists because training can take hours days or even weeks and unexpected interruptions like crashes or power loss should not mean starting completely over.

### 1.3 Why should you learn it?

Checkpointing is an essential practical safeguard for any serious training run and it is also how the best-performing version of a model based on validation results gets preserved.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Saving a long document periodically while writing it protects against losing hours of work if the computer suddenly crashes. Checkpointing protects a long training run in this exact same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team running a multi-day training job on expensive hardware cannot afford to lose all progress if the job is interrupted. Checkpointing directly protects against this costly scenario.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without checkpointing any interruption during a long training run would mean losing all progress and having to restart from the very beginning.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Checkpoint | A saved snapshot of model weights and related training state |
| state_dict | A PyTorch dictionary mapping each parameter or buffer name to its tensor. Optimizers and schedulers have one too |
| Resume training | Continuing training from a saved checkpoint rather than starting over |
| Latest checkpoint | The most recent save used to resume after a crash |
| Best checkpoint | The checkpoint with the best validation performance seen so far |

### 3.2 Fundamental principles

Without regular saving training that runs for many hours risks losing all progress if a crash or interruption happens partway through. Checkpointing directly prevents this loss.

![Training running for many hours without saving a crash or interruption happening and all progress since the last save being lost](../images/checkpointing/1785764331065-332883399.png)

*This exact scenario is what checkpointing is specifically designed to prevent.*

### 3.3 Important components

- Model weights the core information needed to resume or reuse a trained model.
- Optimizer state such as momentum buffers in SGD or the two moving averages Adam keeps for every weight. Without it the optimizer restarts cold and the resumed run no longer matches the original.
- Scheduler state so the learning rate continues from the right point in its schedule.
- Current epoch best metric and random number generator state so data order logging and best model tracking also continue correctly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide how often to save a checkpoint such as at the end of every epoch.
> - At each save point gather the model weights optimizer state and current metrics.
> - Write this information to disk as a checkpoint file.
> - If needed later load a checkpoint to resume training or to reuse the saved model.

### 4.2 Internal processing

Internally torch.save uses Python's pickle format inside a zip file to store the dictionaries of tensors. model.state_dict() only holds tensors keyed by layer name such as 0.weight so the code that builds the model must be available when loading. Saving the state_dict rather than the whole model object is the recommended practice because it does not tie the file to your exact class definitions and folder layout.

### 4.3 Data flow

Model and optimizer state flow out to a checkpoint file during saving and flow back in from that file when resuming training or loading the model elsewhere.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complete checkpoint typically includes the model weights the optimizer state and the current epoch and metrics all saved together.

![Model weights optimizer state and current epoch and metrics all combining into a complete checkpoint](../images/checkpointing/1785764332623-542271466.png)

*Saving all three together is what allows training to resume exactly where it left off rather than just reusing the final weights.*

### 5.2 Component interaction

- Checkpointing often relies on validation results covered in the previous lesson to decide which checkpoint is the best.
- It saves optimizer state from optimizers covered in an earlier module needed to resume training correctly.
- Early stopping covered next often works closely with checkpointing saving the best model before stopping.

### 5.3 Scalability considerations

Checkpoint size grows with model size and the optimizer state can be bigger than the model. A 7 billion parameter model in float32 takes 7 × 4 = 28 GB for weights. Adam adds two more float32 values per weight which is another 56 GB so a full resumable checkpoint is about 84 GB. Large runs therefore keep only the last few checkpoints and save in sharded form across many files.

### 5.4 Where it fits in production

Checkpointing is a standard essential part of every production training pipeline especially for long-running or expensive training jobs.

---

## 6. Examples

### 6.1 Beginner example

This example proves why the optimizer state belongs in the checkpoint. Run A trains for 20 epochs straight. Run B stops at epoch 10 saves a full checkpoint and resumes. Run C resumes from the same point but loads only the weights.

```python
import torch
import torch.nn as nn

torch.manual_seed(42)
X = torch.randn(64, 3)
y = X @ torch.tensor([[1.0], [-2.0], [3.0]])

def new_run():
    torch.manual_seed(0)
    model = nn.Linear(3, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.01, momentum=0.9)
    return model, optimizer

def train(model, optimizer, epochs):
    for _ in range(epochs):
        loss = nn.functional.mse_loss(model(X), y)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
    return nn.functional.mse_loss(model(X), y).item()

model, optimizer = new_run()
print(f"A. 20 epochs straight:                 loss {train(model, optimizer, 20):.4f}")

model, optimizer = new_run()
train(model, optimizer, 10)
torch.save({"model": model.state_dict(), "optimizer": optimizer.state_dict()}, "ckpt.pt")
ckpt = torch.load("ckpt.pt", weights_only=True)

model, optimizer = new_run()
model.load_state_dict(ckpt["model"])
optimizer.load_state_dict(ckpt["optimizer"])
print(f"B. 10 + resume full checkpoint + 10:   loss {train(model, optimizer, 10):.4f}")

model, optimizer = new_run()
model.load_state_dict(ckpt["model"])
print(f"C. 10 + resume weights only + 10:      loss {train(model, optimizer, 10):.4f}")

```

Output:

```text
A. 20 epochs straight:                 loss 0.5371
B. 10 + resume full checkpoint + 10:   loss 0.5371
C. 10 + resume weights only + 10:      loss 0.5637
```

Run B matches run A exactly because the momentum buffer came back with the optimizer. Run C lost its momentum so its next ten updates were different and it ended at a different loss. On a big model that difference shows up as a sudden spike in the loss curve right after resuming.

### 6.2 Intermediate example

Saving only the best checkpoint by validation loss. This uses the small noisy dataset from the learning curves lesson where the model starts to overfit.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X_train = torch.rand(30, 1) * 4 - 2
y_train = torch.sin(3 * X_train) + 0.3 * torch.randn(30, 1)
X_val = torch.rand(200, 1) * 4 - 2
y_val = torch.sin(3 * X_val) + 0.3 * torch.randn(200, 1)

torch.manual_seed(1)
model = nn.Sequential(nn.Linear(1, 128), nn.Tanh(), nn.Linear(128, 128), nn.Tanh(), nn.Linear(128, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()

best_val, best_epoch, saves = float("inf"), 0, 0
for epoch in range(1, 301):
    model.train()
    loss = loss_fn(model(X_train), y_train)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

    model.eval()
    with torch.no_grad():
        val_loss = loss_fn(model(X_val), y_val).item()
    if val_loss < best_val:
        best_val, best_epoch = val_loss, epoch
        torch.save(model.state_dict(), "best.pt")
        saves += 1

with torch.no_grad():
    final_val = loss_fn(model(X_val), y_val).item()
print(f"Checkpoint overwritten {saves} times, last at epoch {best_epoch}")
print(f"Final model (epoch 300) validation loss: {final_val:.3f}")

model.load_state_dict(torch.load("best.pt", weights_only=True))
with torch.no_grad():
    print(f"Best checkpoint validation loss:         {loss_fn(model(X_val), y_val).item():.3f}")

```

Output:

```text
Checkpoint overwritten 32 times, last at epoch 76
Final model (epoch 300) validation loss: 0.127
Best checkpoint validation loss:         0.118
```

The model at epoch 300 is worse on validation than the one saved at epoch 76. Without the best checkpoint you would have shipped the overfitted model. The next lesson early stopping uses the same signal to stop training instead of running all 300 epochs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 3 paper reports 466 job interruptions during a 54 day period of pre training its 405B model of which 419 were unexpected such as GPU and memory failures. Training continued only because the team checkpointed frequently and restarted automatically from the latest save.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete resumable training script with PyTorch. It saves everything needed after every epoch writes the file safely and resumes automatically. The first run is killed after epoch 3 and the second run picks up from epoch 4.

```python
import os
import torch
import torch.nn as nn

CKPT = "last.pt"
device = "cuda" if torch.cuda.is_available() else "cpu"

torch.manual_seed(0)
X = torch.randn(256, 4)
y = X.sum(dim=1, keepdim=True)

def build():
    torch.manual_seed(0)
    model = nn.Linear(4, 1).to(device)
    optimizer = torch.optim.Adam(model.parameters(), lr=0.05)
    scheduler = torch.optim.lr_scheduler.StepLR(optimizer, step_size=3, gamma=0.5)
    return model, optimizer, scheduler

def save_checkpoint(path, model, optimizer, scheduler, epoch, best_loss):
    state = {
        "epoch": epoch,
        "best_loss": best_loss,
        "model": model.state_dict(),
        "optimizer": optimizer.state_dict(),
        "scheduler": scheduler.state_dict(),
        "torch_rng": torch.get_rng_state(),
    }
    tmp = path + ".tmp"
    torch.save(state, tmp)
    os.replace(tmp, path)

def load_checkpoint(path, model, optimizer, scheduler):
    if not os.path.exists(path):
        return 0, float("inf")
    state = torch.load(path, map_location=device, weights_only=True)
    model.load_state_dict(state["model"])
    optimizer.load_state_dict(state["optimizer"])
    scheduler.load_state_dict(state["scheduler"])
    torch.set_rng_state(state["torch_rng"])
    return state["epoch"], state["best_loss"]

def run(total_epochs, stop_after=None):
    model, optimizer, scheduler = build()
    start_epoch, best_loss = load_checkpoint(CKPT, model, optimizer, scheduler)
    print(f"Starting at epoch {start_epoch + 1}")
    for epoch in range(start_epoch + 1, total_epochs + 1):
        model.train()
        loss = nn.functional.mse_loss(model(X.to(device)), y.to(device))
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        scheduler.step()
        best_loss = min(best_loss, loss.item())
        save_checkpoint(CKPT, model, optimizer, scheduler, epoch, best_loss)
        print(f"  epoch {epoch}: loss {loss.item():.4f}, lr {scheduler.get_last_lr()[0]:.4f}")
        if epoch == stop_after:
            print("  ...job killed")
            return

if os.path.exists(CKPT):
    os.remove(CKPT)
run(total_epochs=6, stop_after=3)
run(total_epochs=6)

```

Output:

```text
Starting at epoch 1
  epoch 1: loss 5.5729, lr 0.0500
  epoch 2: loss 5.0991, lr 0.0500
  epoch 3: loss 4.6527, lr 0.0250
  ...job killed
Starting at epoch 4
  epoch 4: loss 4.2339, lr 0.0250
  epoch 5: loss 4.0351, lr 0.0250
  epoch 6: loss 3.8434, lr 0.0125
```

### 7.2 Code explanation

- save_checkpoint stores model optimizer scheduler epoch best loss and the random number generator state in one dictionary.
- It writes to a .tmp file and then calls os.replace which swaps the file in one step. If the job dies while writing the previous checkpoint is still intact.
- load_checkpoint uses map_location so a checkpoint saved on a GPU can be loaded on a CPU machine and weights_only=True so the file cannot run arbitrary code.
- The learning rate after resuming is 0.025 and halves again after epoch 6 exactly as an uninterrupted run would. Without the scheduler state it would jump back to 0.05.
- Because training is resumed from a dictionary of plain tensors and numbers torch.load with weights_only=True accepts it.

### 7.3 Best coding practices

- Save the state_dict of the model optimizer and scheduler together rather than pickling the whole model object.
- Keep two files: last.pt for resuming and best.pt for the model you will actually use.
- Write to a temporary file and rename it so a crash during saving cannot corrupt your only checkpoint.
- Save checkpoints to reliable storage such as a cloud bucket for long expensive runs not only the local disk of a machine that may disappear.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing torch.save torch.load and state_dict for hand written checkpointing and torch.distributed.checkpoint for sharded checkpoints of large models.
- Keras providing the ModelCheckpoint callback with save_best_only and monitor options.
- PyTorch Lightning providing a ModelCheckpoint callback and trainer.fit(ckpt_path=...) to resume.
- Hugging Face Trainer providing save_strategy save_total_limit and resume_from_checkpoint and the safetensors format for weights.

### 8.2 Frameworks

Most training frameworks provide built-in checkpointing support often as a simple callback or configuration option.

### 8.3 Tools

Experiment tracking tools often integrate directly with checkpoint files linking saved models to the metrics recorded at that point in training.

### 8.4 When to use each

Save a checkpoint at least once per epoch for any training run expected to take more than a few minutes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Protects against losing significant training progress due to crashes or interruptions.
- Preserves the best-performing version of a model based on validation results covered in the previous lesson.

### 9.2 Drawbacks

- Checkpoint files can consume significant storage space especially for very large models.
- Saving checkpoints too frequently can add unnecessary overhead to training.

### 9.3 Trade-offs

Checkpointing trades some storage space and minor time overhead for meaningful protection against lost training progress.

### 9.4 Common mistakes

- Saving only model weights without optimizer state making it impossible to resume training exactly.
- Never cleaning up old checkpoints leading to excessive storage usage over time.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice saves checkpoints regularly keeping both the most recent checkpoint and the best-performing one based on validation results.

### 10.2 Optimization techniques

Balance checkpoint frequency against storage and time overhead saving often enough to limit lost progress without excessive cost.

### 10.3 Performance recommendations

Store checkpoints in reliable ideally redundant storage for critical or expensive long-running training jobs.

---

## 11. Real Company Usage

### 11.1 Meta: Llama 3

The Llama 3 paper describes 419 unexpected interruptions in a 54 day pre training window. Frequent checkpointing and automated restarts kept the effective training time above 90 percent.

### 11.2 Meta: OPT-175B logbook

Meta's public OPT-175B logbook records many restarts from earlier checkpoints after hardware failures and loss spikes. It is a rare public view of how checkpoints are used day to day in a large run.

### 11.3 Google: Orbax

Google maintains Orbax the checkpointing library used across the JAX ecosystem. It supports asynchronous saving so training continues while a checkpoint is written in the background.

### 11.4 Hugging Face: safetensors

Hugging Face created the safetensors format to store weights without pickle. Loading a safetensors file cannot execute code and it has become the default format for models on the Hugging Face Hub.

### 11.5 Production architecture

Production training systems for large models rely heavily on checkpointing to survive hardware failures during multi-day or multi-week training runs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add checkpointing to an existing training loop saving the best model based on validation performance and resuming from it.

### 12.2 Step-by-step implementation

1. Extend a training loop that includes validation covered in the previous lesson.
2. Save a checkpoint whenever validation performance improves over the previous best.
3. Simulate an interruption by stopping the script partway through training.
4. Load the saved checkpoint and confirm training or evaluation can resume correctly.

### 12.3 Production-ready approach

A production-ready approach saves checkpoints regularly retaining both the latest and best-performing versions stored in reliable storage.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is saving only model weights without optimizer and scheduler state so a resumed run behaves differently. Other frequent bugs are loading a GPU checkpoint on a CPU machine without map_location and the Missing key or Unexpected key error from load_state_dict. The second one often comes from a model that was wrapped in DataParallel or DistributedDataParallel when saved so every key starts with module. and must be stripped.

### 13.2 Debugging techniques

If resumed training behaves unexpectedly verify that both model and optimizer state were correctly saved and loaded.

### 13.3 Monitoring

Monitor checkpoint save success and storage usage especially for long-running training jobs.

### 13.4 Logging

Log which epoch and validation metric correspond to each saved checkpoint for easy tracking later.

### 13.5 Security

Checkpoints are both valuable and dangerous. They contain the trained model which may be valuable intellectual property so store them with access control. They are also pickle files and loading a pickle can run any code inside it. Since PyTorch 2.6 torch.load defaults to weights_only=True which blocks this. Never turn it off for a file from an unknown source and prefer the safetensors format when sharing weights.

### 13.6 Cost optimization

Reliable checkpointing avoids the significant wasted cost of having to restart an expensive training run from scratch after an interruption.

---

## 14. Summary

### 14.1 Key takeaways

- Checkpointing saves model weights and training state at regular points during training.
- It protects against losing progress due to crashes or interruptions.
- It also preserves the best-performing model based on validation results.

### 14.2 Important points to remember

- Save both model and optimizer state to allow training to resume correctly.
- Balance checkpoint frequency against storage and time overhead.
- The next lesson covers early stopping deciding exactly when to stop training.

### 14.3 Quick revision

Checkpointing saves model and optimizer state at regular points protecting against lost progress and preserving the best-performing model version. The next lesson covers early stopping that uses this same validation information to decide exactly when to stop training.

