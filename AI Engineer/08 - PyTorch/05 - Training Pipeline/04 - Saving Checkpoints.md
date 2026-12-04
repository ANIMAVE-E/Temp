# Saving Checkpoints

*AI Engineer › PyTorch › Training Pipeline* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/saving-checkpoints

The previous lesson covered the testing loop that gives the final honest evaluation. This lesson covers saving checkpoints. A checkpoint preserves a model's progress at regular points during a long training run. It protects hours or days of work against a crash or an interruption.

![Hours or days into a long training run saving a checkpoint preserving the model's progress safely resulting in training recoverable even if interrupted unexpectedly](../images/saving-checkpoints/1785934845568-521660813.png)

*This is exactly what saving a checkpoint does: preserving real hard-won training progress so it can survive an unexpected interruption.*

---

## 1. Introduction

### 1.1 What is it?

Saving a checkpoint means bundling everything needed to continue training into one file on disk. That is the model weights and the optimizer state. It usually also includes the learning rate scheduler state and the current epoch or step. Many teams add the best validation score so far and the random number generator state.

### 1.2 Why does it exist?

Checkpoints exist because long training runs sometimes lasting hours or days are vulnerable to crashes power loss or other interruptions. Saving regularly means losing at most a small amount of progress not everything.

### 1.3 Why should you learn it?

This builds directly on the training validation and testing loops covered earlier in this module adding the essential safety net every real long-running training process depends on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Saving a long document regularly while writing it rather than only at the very end protects your work against a sudden crash. Checkpoints give a training run that same regular protective saving habit.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's three-day training run crashed on day two due to an unrelated infrastructure issue and without any checkpoints saved all that progress was completely lost forcing a full restart. Adding checkpoint saving after that incident meant future interruptions only cost a few minutes of lost progress instead of days.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The training loop covered earlier in this module can run for a very long time. Saving checkpoints protects that investment useful whenever training takes long enough that losing all progress to a crash would be genuinely costly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Checkpoint | A saved snapshot of a model and optimizer's state at a specific point in training |
| State dict | A dictionary holding a model or optimizer's current parameters and settings |
| Checkpoint interval | How often like every epoch a new checkpoint gets saved |

### 3.2 Fundamental principles

No checkpoints means any crash loses every hour of training progress. Saving checkpoints instead preserves progress at regular recoverable points.

The optimizer state is the part beginners most often forget. SGD with momentum keeps a momentum buffer for every parameter. Adam keeps two running averages (exp_avg and exp_avg_sq) and a step count for every parameter. That is twice the size of the model itself. If you resume with fresh optimizer state these averages restart from zero. Training then takes a visible jump in loss and does not follow the same path it would have taken without the interruption.

| Item | How to get it | Why it is needed to resume |
|---|---|---|
| Model weights | model.state_dict() | The learned parameters themselves |
| Optimizer state | optimizer.state_dict() | Momentum and Adam moment buffers plus the current learning rate |
| Scheduler state | scheduler.state_dict() | Where the learning rate schedule is so it does not restart from the beginning |
| Epoch or global step | A plain int | Which epoch to continue from and how to name logs |
| Best validation metric | A plain float | So best-model tracking and early stopping continue correctly |
| Mixed precision scaler | scaler.state_dict() | Only when using a GradScaler with float16 training |
| RNG state | torch.get_rng_state() | Only when you need exactly reproducible shuffling and dropout after resuming |

Keep everything in the checkpoint as tensors or plain Python values such as dict list int float and str. Since PyTorch 2.6 torch.load uses weights_only=True by default. That safe loader refuses arbitrary pickled objects. A checkpoint holding a custom class or a NumPy array would then fail to load unless you turn the safety check off.

![No checkpoints meaning any crash loses every hour of training progress compared with saving checkpoints preserving progress at regular recoverable points](../images/saving-checkpoints/1785934847691-823648912.png)

*This comparison shows exactly why checkpoints matter: protecting real valuable training time against a genuinely common risk.*

### 3.3 Important components

- The model state dict holding the model's current learned weights.
- The optimizer state dict holding the optimizer's current internal state needed to resume training correctly.
- Metadata like the current epoch number useful for correctly resuming a training run.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Reach a meaningful point in training like the end of an epoch.
> - Gather the model optimizer and epoch state into one bundle.
> - Save that bundle to disk as a checkpoint file.
> - Training can resume from this exact point later.

### 4.2 Internal processing

You reach a meaningful training point gather model optimizer and epoch state together save that bundle to disk and training can then resume from this exact point later.

![Reaching a meaningful point in training like the end of an epoch gathering the model optimizer and epoch state into one bundle saving that bundle to disk as a checkpoint file training can resume from this exact point later](../images/saving-checkpoints/1785934849357-169143139.png)

*This flow is exactly the practical process behind saving a proper resumable checkpoint.*

### 4.3 Data flow

The data flow during saving is simple. Calling state_dict() returns references to the live tensors without copying them. torch.save serialises that dictionary into a zip based file. If the process dies halfway through writing you get a corrupt file. So careful code writes to a temporary file first and then renames it over the real name with os.replace. A rename is atomic on the same file system. So the checkpoint on disk is always either the old complete one or the new complete one. In distributed training only one process (rank 0) writes the file.

![Why save checkpoints during a long training run including protecting against losing progress to a crash or interruption letting you compare and recover the best epoch later and supporting pausing and resuming training across sessions](../images/saving-checkpoints/1785934851123-451461022.png)

*Recognizing these benefits together is exactly what a developer needs to see why checkpoint saving is a standard essential practice not an optional extra.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A long training run needing protection against interruption has a checkpoint saved regularly bundling model and optimizer state. Checkpoint files store safely on disk or remote storage keeping training resumable from the latest saved checkpoint at any time.

![A long training run needing protection against interruption checkpoint saved regularly bundling model and optimizer state checkpoint files stored safely on disk or remote storage training resumable from the latest saved checkpoint at any time](../images/saving-checkpoints/1785934852801-420484805.png)

*This end-to-end view is exactly how checkpoint saving fits into a real long-running production training process.*

### 5.2 Component interaction

- The next lesson covers loading checkpoints resuming training or restoring a saved model later.
- This builds directly on the training validation and testing loops covered earlier in this module.
- It also connects to early stopping covered later in this module that relies on saved checkpoints to recover the best-performing epoch.

### 5.3 Scalability considerations

A checkpoint with Adam state is roughly three times the size of the model weights since Adam stores two extra numbers per parameter. For a 7 billion parameter model stored in 32 bit floats the weights alone are about 28 GB. With the two Adam buffers the checkpoint is about 84 GB. Very large runs therefore use sharded checkpoints where each GPU writes its own piece in parallel (for example torch.distributed.checkpoint). They also save to fast shared or object storage instead of one local disk.

### 5.4 Where it fits in production

Every production training pipeline saves checkpoints regularly treating them as essential insurance against the real everyday risk of an unexpected interruption.

---

## 6. Examples

### 6.1 Beginner example

The first example takes one Adam step and saves the model and optimizer together. It then prints what is actually inside each state dict.

```python
import os
import torch
import torch.nn as nn

model = nn.Sequential(nn.Linear(10, 32), nn.ReLU(), nn.Linear(32, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)

loss = model(torch.randn(8, 10)).pow(2).mean()
loss.backward()
optimizer.step()

torch.save({"model": model.state_dict(), "optimizer": optimizer.state_dict(), "epoch": 1}, "simple_ckpt.pt")

print("model keys:", list(model.state_dict().keys()))
print("optimizer keys:", list(optimizer.state_dict().keys()))
print("Adam buffers for first weight:", list(optimizer.state_dict()["state"][0].keys()))
print("checkpoint file created:", os.path.exists("simple_ckpt.pt"))
```

Output:

```text
model keys: ['0.weight', '0.bias', '2.weight', '2.bias']
optimizer keys: ['state', 'param_groups']
Adam buffers for first weight: ['step', 'exp_avg', 'exp_avg_sq']
checkpoint file created: True
```

The model state dict is keyed by layer name. Index 1 is missing since ReLU has no parameters. The optimizer state dict has a state section with exp_avg and exp_avg_sq for every parameter and a param_groups section with the learning rate and other settings. Leaving out the optimizer would throw all of this away.

### 6.2 Intermediate example

The second example saves a checkpoint after every epoch. It writes atomically. It keeps only the latest two epoch files and keeps a separate best.pt for the lowest loss seen so far.

```python
import os
from pathlib import Path
import torch
import torch.nn as nn

ckpt_dir = Path("checkpoints")
ckpt_dir.mkdir(exist_ok=True)
for old in ckpt_dir.glob("*.pt"):
    old.unlink()


def save_atomic(state, path):
    tmp = path.with_suffix(".tmp")
    torch.save(state, tmp)
    os.replace(tmp, path)


torch.manual_seed(0)
x, y = torch.randn(256, 4), torch.randn(256, 1)
model = nn.Linear(4, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.05, momentum=0.9)
loss_fn = nn.MSELoss()
keep_last = 2
best_loss = float("inf")

for epoch in range(1, 6):
    optimizer.zero_grad()
    loss = loss_fn(model(x), y)
    loss.backward()
    optimizer.step()
    state = {"epoch": epoch, "model": model.state_dict(), "optimizer": optimizer.state_dict(), "loss": loss.item()}
    save_atomic(state, ckpt_dir / f"epoch_{epoch:03d}.pt")
    if loss.item() < best_loss:
        best_loss = loss.item()
        save_atomic(state, ckpt_dir / "best.pt")
    for stale in sorted(ckpt_dir.glob("epoch_*.pt"))[:-keep_last]:
        stale.unlink()

print("files kept:", sorted(p.name for p in ckpt_dir.glob("*.pt")))
best = torch.load(ckpt_dir / "best.pt", weights_only=True)
print("best checkpoint is from epoch", best["epoch"])
```

Output:

```text
files kept: ['best.pt', 'epoch_004.pt', 'epoch_005.pt']
best checkpoint is from epoch 5
```

Older epoch files are deleted as new ones arrive. So disk use stays bounded while best.pt survives. Here the loss falls every epoch and so the best file is also the latest one. In a real run you would track validation loss and best.pt would usually come from an earlier epoch than the last.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team training a large model for several days saves a checkpoint every epoch and when a hardware failure interrupts training on day two they resume from the most recent checkpoint losing only a few minutes of progress instead of restarting entirely.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a reusable save_checkpoint function. It stores everything needed to resume and writes the file atomically. The last lines read the file back with the safe default loader to prove it loads.

```python
import os
import torch
import torch.nn as nn
import torch.optim as optim


def save_checkpoint(path, model, optimizer, scheduler, epoch, best_val_loss):
    checkpoint = {
        "epoch": epoch,
        "model_state_dict": model.state_dict(),
        "optimizer_state_dict": optimizer.state_dict(),
        "scheduler_state_dict": scheduler.state_dict(),
        "best_val_loss": best_val_loss,
        "torch_rng_state": torch.get_rng_state(),
    }
    tmp_path = path + ".tmp"
    torch.save(checkpoint, tmp_path)
    os.replace(tmp_path, path)


if __name__ == "__main__":
    model = nn.Linear(3, 1)
    optimizer = optim.SGD(model.parameters(), lr=0.01, momentum=0.9)
    scheduler = optim.lr_scheduler.StepLR(optimizer, step_size=10, gamma=0.5)

    save_checkpoint("checkpoint.pt", model, optimizer, scheduler, epoch=5, best_val_loss=0.42)

    restored = torch.load("checkpoint.pt", weights_only=True)
    print("Saved keys:", sorted(restored.keys()))
    print("Checkpoint is from epoch", restored["epoch"])
```

Output:

```text
Saved keys: ['best_val_loss', 'epoch', 'model_state_dict', 'optimizer_state_dict', 'scheduler_state_dict', 'torch_rng_state']
Checkpoint is from epoch 5
```

### 7.2 Code explanation

- state_dict on the model optimizer and scheduler captures each one's complete internal state as tensors and plain values.
- Bundling everything into one dictionary keeps the checkpoint self-contained. The epoch and best_val_loss tell the resume code where to carry on.
- torch.save writes to a .tmp file first and os.replace swaps it in. A crash during the write can never leave a half-written checkpoint.pt behind.
- torch.load with weights_only=True succeeds because the checkpoint holds only tensors and plain Python types. Loading and resuming are covered fully in the next lesson.

### 7.3 Best coding practices

- Save model optimizer and scheduler state together since resuming training correctly needs all three.
- Include the epoch or global step so training resumes from the right point.
- Write checkpoints atomically and keep only the last few plus the best one.
- In distributed training save only from rank 0 and save model.module.state_dict() so the keys do not carry the module. prefix.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing torch.save and state_dict as the standard tools for checkpointing.
- PyTorch Lightning covered later in this category automates checkpoint saving as a built-in feature.

### 8.2 Frameworks

Cloud training platforms commonly integrate automatic checkpoint saving to remote storage protecting against infrastructure failures.

### 8.3 Tools

Experiment tracking tools commonly link logged metrics directly to the corresponding checkpoint file for that epoch.

### 8.4 When to use each

Save a checkpoint regularly like every epoch for any training run long enough that losing progress would be genuinely costly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Checkpoints protect against losing progress to a crash or unexpected interruption.
- They let you recover and compare the best-performing epoch after training completes.

### 9.2 Drawbacks

- Checkpoint files can consume significant disk space especially for a large model saved frequently.
- Saving a checkpoint takes some time adding a small overhead to each training epoch.

### 9.3 Trade-offs

Checkpoint saving trades some disk space and minor time overhead for meaningful protection against losing significant training progress.

### 9.4 Common mistakes

- Saving only the model weights and forgetting the optimizer and scheduler state needed to resume correctly.
- Never cleaning up old checkpoints so disk usage grows without limit during a long run.
- Overwriting the only checkpoint in place so a crash during the write destroys it.
- Putting custom objects or NumPy arrays in the checkpoint which then fail to load with the default weights_only=True loader.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice saves checkpoints at a regular interval like every epoch and keeps the most recent few along with the best-performing one.

### 10.2 Optimization techniques

Save checkpoints to remote or redundant storage for very long or important training runs protecting against local disk or hardware failure.

### 10.3 Performance recommendations

Clean up older less useful checkpoints periodically keeping disk usage manageable without losing meaningful recovery points.

---

## 11. Real Company Usage

### 11.1 Hugging Face Trainer

The Hugging Face Trainer saves checkpoints at the interval set by save_strategy. Each checkpoint folder holds the model and the optimizer scheduler and RNG states. save_total_limit deletes old ones. resume_from_checkpoint continues a run from the latest folder.

### 11.2 PyTorch Lightning

PyTorch Lightning's ModelCheckpoint callback saves a checkpoint after each epoch by default. With monitor and save_top_k it keeps only the best few by a validation metric. save_last=True also keeps the most recent one for resuming.

### 11.3 Meta OPT-175B

Meta published a logbook with its OPT-175B language model. The paper reports that hardware failures caused at least 35 manual restarts during about two months of training. Each restart resumed from the latest checkpoint instead of from zero.

### 11.4 Meta Llama 3

The Llama 3 paper reports 466 job interruptions in a 54 day period of pretraining on 16384 GPUs. Most of them were unexpected hardware problems. At that scale frequent and fast checkpointing is what keeps a run moving at all.

### 11.5 Spot instance training

Cloud providers sell spare GPUs cheaply as spot or preemptible instances that can be taken back with little notice. Services such as Amazon SageMaker managed spot training sync your checkpoint folder to cloud storage and restart the job from it after an interruption.

### 11.6 Sharded checkpoints

For models too large to gather on one GPU PyTorch provides torch.distributed.checkpoint. Every rank writes its own shard in parallel and the checkpoint can later be loaded on a different number of GPUs.

### 11.7 Production architecture

A typical production architecture automatically saves checkpoints to durable remote storage at every epoch protecting long expensive training runs against infrastructure failures.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add checkpoint saving to a simple training loop saving after every epoch.

### 12.2 Step-by-step implementation

1. Write a small training loop for a simple model over a few epochs.
2. Add checkpoint saving at the end of each epoch including model optimizer and epoch number.
3. Confirm a checkpoint file was created for each epoch.
4. Discuss what information would be lost if only the model's weights were saved not the optimizer state.

### 12.3 Production-ready approach

A production-ready approach saves checkpoints regularly includes both model and optimizer state and manages disk usage by cleaning up older checkpoints.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is saving only the model's state dict then finding training does not resume correctly because the optimizer's internal state was never saved.

### 13.2 Debugging techniques

When resumed training behaves oddly check whether the checkpoint included both model and optimizer state not just the model alone.

### 13.3 Monitoring

Monitor disk usage from accumulating checkpoints during a long training run cleaning up as needed.

### 13.4 Logging

Log every checkpoint saved including its epoch number and associated validation metric supporting easy recovery of the best one later.

### 13.5 Security

Ensure checkpoint files containing weights trained on sensitive data are stored with appropriate access controls.

### 13.6 Cost optimization

Checkpoint saving avoids the far larger cost of completely restarting an expensive long-running training job after an interruption.

---

## 14. Summary

### 14.1 Key takeaways

- Saving a checkpoint bundles a model's and optimizer's state into a file preserving training progress.
- It protects against losing significant progress to a crash or unexpected interruption.
- A checkpoint should include both model and optimizer state to resume training correctly.

### 14.2 Important points to remember

- Save both model and optimizer state along with the current epoch in every checkpoint.
- Save checkpoints at a regular interval like every epoch for long training runs.
- The next lesson covers loading checkpoints resuming training or restoring a saved model later.

### 14.3 Quick revision

Saving a checkpoint preserves a model's progress at a meaningful point during training protecting hours or days of work against an unexpected interruption. The next lesson covers loading checkpoints resuming training or restoring a saved model later.

