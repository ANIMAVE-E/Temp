# Loading Checkpoints

*AI Engineer › PyTorch › Training Pipeline* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/loading-checkpoints

The previous lesson covered saving checkpoints protecting training progress. This lesson covers loading checkpoints restoring a model and optimizer to that exact saved state whether to resume interrupted training or to reuse a previously trained model.

![A saved checkpoint file on disk loading restoring the model and optimizer to that exact state resulting in training resumes exactly where it left off](../images/loading-checkpoints/1785934951651-69035040.png)

*This is exactly what loading a checkpoint does: taking a saved file and restoring a model and optimizer to precisely the state they were in when saved.*

---

## 1. Introduction

### 1.1 What is it?

Loading a checkpoint restores a model's and optimizer's state from a previously saved file. This lets training resume exactly where it left off or lets a saved model be reused later without retraining.

In PyTorch this is a two step job. torch.load reads the file back into a Python dictionary of tensors. Then load_state_dict copies those tensors into a model or optimizer that you have already created with the same structure. The file never builds the model for you. You always write the model class first and then pour the saved numbers into it.

### 1.2 Why does it exist?

Saving a checkpoint alone is not enough. A file on disk is useless until you can restore it correctly into a live model and optimizer.

Restoring correctly has a few traps of its own. The file may have been saved on a GPU and now has to load on a CPU laptop. The model code may have changed since the save. The optimizer keeps its own memory such as Adam's running averages and step count. Loading is where all of these are handled.

### 1.3 Why should you learn it?

This builds directly on saving checkpoints covered in the previous lesson completing the full cycle of protecting and later recovering a model's training progress.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Opening a saved document exactly where you left off rather than starting the whole thing over from a blank page is the entire point of saving in the first place. Loading a checkpoint gives training that same exact continuation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> After a cloud machine was taken away halfway through a long training run a team reloaded their saved model weights but forgot to restore the optimizer state. Adam restarted with empty running averages and a step count of zero. The loss jumped for several epochs before settling again. The next time they restored both model and optimizer state and training continued smoothly from the same loss it had before the interruption.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Saving checkpoints covered in the previous lesson protects progress by writing it to disk. Loading checkpoints is what actually turns that saved file back into a working resumable training state completing the protection saving alone only starts.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| torch.load | Reads a saved file back into the Python object that was saved, usually a dictionary |
| load_state_dict | The method that copies a saved state dict into a model or optimizer |
| map_location | An argument of torch.load that says which device the loaded tensors should land on |
| weights_only | An argument of torch.load that only allows tensors and simple Python types to be unpickled. It is True by default from PyTorch 2.6 |
| strict | An argument of load_state_dict. When True (the default) every key must match exactly or an error is raised |
| Resume epoch | The epoch number a training loop should continue from after loading |

### 3.2 Fundamental principles

Starting training from scratch loses every bit of prior progress. Loading a checkpoint instead resumes exactly from a previously saved point.

![Starting training from scratch losing every bit of prior progress compared with loading a checkpoint resuming exactly from a previously saved point](../images/loading-checkpoints/1785934954008-421667394.png)

*This comparison shows exactly why loading checkpoints correctly matters: the difference between losing everything and picking up exactly where you left off.*

### 3.3 Important components

- torch.load with map_location and weights_only to read the file safely onto the right device.
- load_state_dict to copy the saved tensors into the model and the optimizer.
- The resume epoch read from the checkpoint telling the training loop where to continue.
- Architecture compatibility ensuring the model loading a checkpoint has the same layer names and shapes as the one that saved it.
- The correct mode after loading: model.train() to resume training or model.eval() for inference.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build the model and optimizer with exactly the same architecture and settings used when saving.
> - Read the file with torch.load using map_location for the current device.
> - Restore the model's state dict.
> - Restore the optimizer's state dict (and the scheduler's if you saved one).
> - Set model.train() and resume the training loop from the saved epoch plus one.

### 4.2 Internal processing

torch.load unpickles the file into a dictionary whose values are tensors. load_state_dict then walks over the model's own parameter names such as 0.weight and 0.bias and copies each saved tensor into the matching parameter in place. The shapes must match exactly. The optimizer's state dict works the same way but holds per parameter buffers such as Adam's exp_avg exp_avg_sq and step plus the param_groups with the learning rate.

Because the copy happens in place the optimizer still points at the same parameter objects. That is why you create the optimizer from model.parameters() first and then load both states. You do not need to rebuild the optimizer after loading.

![Locating the checkpoint file saved earlier loading the bundle and restoring the model's state dict restoring the optimizer's state dict as well resume the training loop from the saved epoch onward](../images/loading-checkpoints/1785934955686-257428674.png)

*This flow is exactly the practical process behind correctly loading and resuming from a saved checkpoint.*

### 4.3 Data flow

Loading checkpoints correctly matters so much because it recovers a long training run after an interruption restores a specific known-good model for later use and enables fine-tuning a previously trained model further later.

![Why loading checkpoints correctly matters so much including recovering a long training run after an interruption restoring a specific known-good model for later use and enabling fine-tuning a previously trained model further later](../images/loading-checkpoints/1785934957382-373862321.png)

*Recognizing these benefits together is exactly what a developer needs to see why loading checkpoints correctly completes the essential safety net checkpointing provides.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training run interrupted needing to resume from saved progress has a checkpoint file loaded restoring model and optimizer state. The training loop resumes from the correct epoch onward continuing seamlessly as if never interrupted.

![A training run interrupted needing to resume from saved progress checkpoint file loaded restoring model and optimizer state training loop resumes from the correct epoch onward training continues seamlessly as if never interrupted](../images/loading-checkpoints/1785934959013-7347002.png)

*This end-to-end view is exactly how loading a checkpoint fits into recovering a real interrupted training run.*

### 5.2 Component interaction

- The next lesson covers early stopping automatically stopping training once further progress stalls.
- This builds directly on saving checkpoints covered in the previous lesson.
- It also connects to loading models covered in the Model Saving & Deployment module that uses this same core technique for a fully finished ready-to-deploy model.

### 5.3 Scalability considerations

Loading a checkpoint scales with model size. A file of several gigabytes takes noticeable time to read from disk and needs enough CPU or GPU memory to hold it. Passing mmap=True to torch.load maps the file instead of reading it fully into memory first which helps with very large state dicts. Very large models trained across many GPUs usually save sharded checkpoints with torch.distributed.checkpoint so each process loads only its own piece.

### 5.4 Where it fits in production

Production training pipelines automatically detect and load the latest available checkpoint whenever a training job restarts after an interruption.

---

## 6. Examples

### 6.1 Beginner example

Loading a saved model's weights for inference. Notice model.eval() which switches layers like dropout and batch norm to inference behaviour and torch.no_grad() which skips gradient tracking.

```python
import torch
import torch.nn as nn

model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 2))
torch.save({"model_state_dict": model.state_dict()}, "classifier.pt")

fresh = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 2))
checkpoint = torch.load("classifier.pt", map_location="cpu", weights_only=True)
fresh.load_state_dict(checkpoint["model_state_dict"])
fresh.eval()

with torch.no_grad():
    logits = fresh(torch.ones(1, 4))
print(logits.shape)
print(torch.equal(logits, model(torch.ones(1, 4))))

```

```text
torch.Size([1, 2])
True
```

The second line prints True because the reloaded model gives exactly the same output as the original model.

### 6.2 Intermediate example

Loading a checkpoint in the middle of a training run and restoring model optimizer and epoch number to resume exactly where training stopped. The complete code for this is in section 7.1.

A second intermediate case is a model whose code has changed. A strict load fails loudly with a clear message. strict=False loads the keys that match and returns the list of missing and unexpected keys so you can check them yourself.

```python
import torch
import torch.nn as nn

old = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 2))
torch.save(old.state_dict(), "old.pt")

new = nn.Sequential(nn.Linear(4, 16), nn.ReLU(), nn.Linear(16, 2))
state = torch.load("old.pt", map_location="cpu", weights_only=True)
try:
    new.load_state_dict(state)
except RuntimeError as err:
    print(str(err).splitlines()[0])
    print(str(err).splitlines()[1].strip())

bigger = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 2), nn.Softmax(dim=1), nn.Linear(2, 2))
result = bigger.load_state_dict(state, strict=False)
print("Missing:", result.missing_keys)
print("Unexpected:", result.unexpected_keys)

```

```text
Error(s) in loading state_dict for Sequential:
size mismatch for 0.weight: copying a param with shape torch.Size([8, 4]) from checkpoint, the shape in current model is torch.Size([16, 4]).
Missing: ['4.weight', '4.bias']
Unexpected: []
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team's automated training pipeline detects an interrupted run automatically loads the most recent checkpoint and resumes training from that exact epoch requiring no manual intervention from the team.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below trains a tiny model for three epochs saves a checkpoint then builds a fresh model and optimizer loads the checkpoint into them and continues training. It runs on its own because it writes the checkpoint file before reading it.

```python
import torch
import torch.nn as nn
import torch.optim as optim

torch.manual_seed(0)


def save_checkpoint(model, optimizer, epoch, path):
    torch.save({
        "epoch": epoch,
        "model_state_dict": model.state_dict(),
        "optimizer_state_dict": optimizer.state_dict(),
    }, path)


def load_checkpoint(model, optimizer, path, device="cpu"):
    checkpoint = torch.load(path, map_location=device, weights_only=True)
    model.load_state_dict(checkpoint["model_state_dict"])
    optimizer.load_state_dict(checkpoint["optimizer_state_dict"])
    return checkpoint["epoch"]


if __name__ == "__main__":
    X = torch.randn(64, 3)
    y = X @ torch.tensor([[2.0], [-1.0], [0.5]])
    loss_fn = nn.MSELoss()

    model = nn.Linear(3, 1)
    optimizer = optim.Adam(model.parameters(), lr=0.05)
    for epoch in range(3):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
    save_checkpoint(model, optimizer, epoch, "checkpoint.pt")
    print(f"Saved after epoch {epoch} with loss {loss.item():.4f}")

    new_model = nn.Linear(3, 1)
    new_optimizer = optim.Adam(new_model.parameters(), lr=0.05)
    last_epoch = load_checkpoint(new_model, new_optimizer, "checkpoint.pt")
    print("Weights match:", torch.equal(model.weight, new_model.weight))
    print("Adam steps restored:", int(new_optimizer.state_dict()["state"][0]["step"]))

    new_model.train()
    for epoch in range(last_epoch + 1, 6):
        new_optimizer.zero_grad()
        loss = loss_fn(new_model(X), y)
        loss.backward()
        new_optimizer.step()
        print(f"Epoch {epoch} loss {loss.item():.4f}")

```

```text
Saved after epoch 2 with loss 5.3038
Weights match: True
Adam steps restored: 3
Epoch 3 loss 4.9430
Epoch 4 loss 4.6047
Epoch 5 loss 4.2889
```

### 7.2 Code explanation

- torch.load reads the checkpoint file back into memory as the original saved dictionary. map_location=device lets a checkpoint saved on a GPU load on a CPU only machine.
- weights_only=True refuses to unpickle arbitrary Python objects so a tampered file cannot run code while loading.
- load_state_dict on both model and optimizer restores their exact previous internal state. The Adam step count of 3 proves the optimizer state came back too.
- Returning the saved epoch number lets the training loop resume from last_epoch + 1 so no epoch is repeated or skipped.

### 7.3 Best coding practices

- Always create the model and optimizer with the same architecture and settings before loading a checkpoint into them.
- Restore both model and optimizer state together (and the learning rate scheduler if you use one) so resumed training behaves like uninterrupted training.
- Pass map_location so the same code works on CPU and GPU machines.
- Call model.train() before resuming training and model.eval() before inference.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing torch.load and load_state_dict as the standard tools for restoring a checkpoint.
- PyTorch Lightning covered later in this category automates checkpoint loading and resuming as a built-in feature.

### 8.2 Frameworks

Cloud training platforms commonly detect an interrupted job automatically and reload the latest checkpoint without manual intervention.

### 8.3 Tools

Model registry tools commonly store and version checkpoints letting a team load and compare any specific previously saved model.

### 8.4 When to use each

Load a checkpoint to resume interrupted training to fine-tune a previously trained model further or simply to reload a finished model for inference.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Loading a checkpoint recovers a long training run after an interruption avoiding a costly restart.
- It restores a specific known-good model reliably for later reuse or further fine-tuning.

### 9.2 Drawbacks

- A checkpoint saved from a different model architecture fails to load with a key or size mismatch error. With strict=False it loads only part of the weights so you must check the returned missing and unexpected keys yourself.
- Loading a very large checkpoint file takes time and memory adding some overhead when resuming.

### 9.3 Trade-offs

Loading checkpoints trades a small amount of setup care matching architectures correctly for a completely reliable way to resume or reuse a trained model.

### 9.4 Common mistakes

- Loading a checkpoint into a model with a different architecture than the one that saved it causing a mismatch error.
- Loading only the model's state dict when resuming training forgetting the optimizer state entirely.
- Forgetting map_location and getting a CUDA error when a GPU checkpoint is opened on a CPU machine.
- Forgetting model.eval() before inference so dropout stays active and predictions change on every call.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always confirms model architecture matches before loading a checkpoint and restores both model and optimizer state together when resuming training.

### 10.2 Optimization techniques

Automate checkpoint detection and loading in a production training pipeline so an interruption recovers automatically without manual steps.

### 10.3 Performance recommendations

Store checkpoints on fast reliable storage since loading a very large checkpoint from slow storage can meaningfully delay resuming training.

---

## 11. Real Company Usage

### 11.1 Hugging Face Trainer

The Hugging Face Trainer saves checkpoint folders during training and trainer.train(resume_from_checkpoint=True) loads the latest one. It restores the model optimizer scheduler and random number state which is exactly the full resume this lesson describes.

### 11.2 PyTorch Lightning

PyTorch Lightning resumes with trainer.fit(model, ckpt_path="last") and restores the epoch and global step counters along with the weights and optimizer state.

### 11.3 Spot and preemptible machines

Teams that train on cheaper spot or preemptible cloud machines rely on this pattern. The machine can be taken back at short notice so the job saves often and a restarted job loads the newest checkpoint before doing anything else.

### 11.4 Production architecture

A typical production architecture automatically detects an interrupted job and loads the most recent checkpoint resuming training with no manual intervention required.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Save a checkpoint mid-training then load it and confirm training resumes correctly.

### 12.2 Step-by-step implementation

1. Train a small model for a couple of epochs and save a checkpoint.
2. Create a fresh model and optimizer with the same architecture as the original.
3. Load the saved checkpoint into that fresh model and optimizer.
4. Confirm the loaded model's weights exactly match the original before it was saved.

### 12.3 Production-ready approach

A production-ready approach automates checkpoint detection and loading confirms architecture compatibility and restores both model and optimizer state consistently.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is loading a checkpoint into a model whose layers were renamed or resized. PyTorch raises a key mismatch or size mismatch error. Another common bug is a state dict saved from a model wrapped in DataParallel or DistributedDataParallel whose keys start with module. which then fail to match an unwrapped model.

### 13.2 Debugging techniques

When loading fails print the saved keys with list(checkpoint["model_state_dict"].keys()) and compare them with model.state_dict().keys(). For a module. prefix strip it with a dictionary comprehension before loading. For a partial load use strict=False and read the returned missing_keys and unexpected_keys.

### 13.3 Monitoring

Monitor that resumed training behaves consistently with pre-interruption training confirming the checkpoint loaded correctly.

### 13.4 Logging

Log which checkpoint file was loaded and its associated epoch number supporting a clear audit trail of resumed training runs.

### 13.5 Security

Ensure only trusted checkpoint files are loaded. Checkpoints use Python pickle and an untrusted pickle can run code. Since PyTorch 2.6 torch.load uses weights_only=True by default which blocks this. Keep it on and never set weights_only=False for a file from an unknown source. The safetensors format is another safe choice for plain weights.

### 13.6 Cost optimization

Correctly loading a checkpoint avoids the far larger cost of restarting an expensive long-running training job from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- Loading a checkpoint restores a model and optimizer to a previously saved state.
- It completes the checkpoint cycle letting training resume or a model be reused reliably.
- Model architecture must match exactly between saving and loading for a checkpoint to load correctly.

### 14.2 Important points to remember

- Confirm model architecture matches before loading a checkpoint.
- Restore both model and optimizer state together when resuming training.
- The next lesson covers early stopping automatically stopping training once further progress stalls.

### 14.3 Quick revision

Loading a checkpoint restores a model and optimizer to a previously saved state letting training resume exactly where it left off. The next lesson covers early stopping automatically stopping training once further progress stalls.

