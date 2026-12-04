# Distributed Training (DDP)

*AI Engineer › PyTorch › Model Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/distributed-training-ddp

The previous lesson covered mixed precision training which speeds up computation on each GPU. This lesson covers distributed training with Distributed Data Parallel or DDP. DDP runs one training process per GPU and keeps all of the model copies in sync. That lets you spread a training run across several GPUs and even several machines.

![A model too slow to train on a single GPU distributed data parallel splitting training across several GPUs at once resulting in training completes dramatically faster in parallel](../images/distributed-training-ddp/1785936036430-145624056.png)

*This is exactly what distributed training does: splitting a training run across multiple GPUs all working together in parallel toward the same trained model.*

---

## 1. Introduction

### 1.1 What is it?

Distributed Data Parallel starts one process per GPU. Each process holds a full copy of the model. When DDP wraps the model it copies rank 0's weights to every other process so all copies start identical. Each process then reads a different part of the dataset and runs forward and backward on its own mini-batch. During backward DDP averages the gradients across all processes with an operation called all-reduce. Every copy then applies the same averaged gradient and stays identical.

### 1.2 Why does it exist?

Distributed training exists because one GPU has limited speed. Big datasets or models would take weeks on a single device. With DDP and N GPUs each optimizer step processes N times as many examples. So an epoch takes roughly N times less wall-clock time minus the cost of communication.

### 1.3 Why should you learn it?

This builds on mixed precision training covered in the previous lesson and combines well with it. The next lesson covers multi-GPU training more broadly. DDP is the standard PyTorch way to use several GPUs for data parallel training.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A large moving job finishes far faster with several movers working in parallel each carrying their own load than with just one person doing everything alone. Distributed training gives model training that same parallel coordinated speedup.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's large language model would have taken weeks to train on a single GPU an impractical timeline for their project. Using Distributed Data Parallel across eight GPUs cut that same training time down to a few days making the project genuinely feasible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Mixed precision training covered in the previous lesson makes each GPU faster. It cannot go beyond the speed of one device. DDP is what lets several GPUs work on the same training run together while keeping the model identical on all of them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Distributed Data Parallel (DDP) | PyTorch's standard technique for training the same model across multiple GPUs |
| Process group | The set of coordinated processes one per GPU participating in distributed training |
| Gradient synchronization | Averaging gradients across all GPUs so every model copy updates identically |

### 3.2 Fundamental principles

Single-GPU training covered earlier has one device processing the whole dataset. Distributed Data Parallel instead has several GPUs each processing a different slice.

A few terms come up in every DDP script. World size is the total number of processes and usually equals the total number of GPUs. Rank is a process's id from 0 to world size minus 1 across all machines. Local rank is the GPU index on the current machine. The backend is the communication library. NCCL is used for NVIDIA GPUs and Gloo for CPUs. The launcher torchrun starts the processes and sets RANK LOCAL_RANK and WORLD_SIZE as environment variables for each one.

| Idea | What it means in DDP |
|---|---|
| Per-GPU batch size | The batch_size passed to each process's DataLoader |
| Global batch size | Per-GPU batch size x world size. This is what the optimizer effectively sees per step |
| DistributedSampler | Gives each rank a different non-overlapping slice of the dataset indices |
| All-reduce | Sums gradients across ranks. DDP divides by world size to get the average |
| Gradient buckets | DDP groups gradients and starts communicating early buckets while backward is still running |
| DataParallel (older) | A single process with threads. Slower and no longer recommended. Use DDP even on one machine |

![Single-GPU training covered earlier having one device processing the whole dataset compared with Distributed Data Parallel having several GPUs each processing a different slice](../images/distributed-training-ddp/1785936039686-787257778.png)

*This comparison shows exactly what distributed training adds: real parallel compute splitting the same overall work across multiple devices.*

### 3.3 Important components

- Model replicas an identical copy of the model living on each participating GPU.
- Data slicing splitting each batch so every GPU processes a different portion.
- Gradient synchronization averaging gradients across GPUs so every replica updates identically.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Copy the same model onto several GPUs.
> - Split each batch into slices one per GPU.
> - Each GPU runs forward and backward pass on its own slice.
> - Gradients synchronize and average across all GPUs.
> - Every GPU's model copy updates identically staying in sync.

### 4.2 Internal processing

In detail one training step works like this. Each process takes its own mini-batch from its DistributedSampler. It runs the forward pass and starts the backward pass. As soon as a bucket of gradients is ready DDP launches an all-reduce for that bucket in the background while backward continues with earlier layers. When backward finishes every process holds the same averaged gradients. Each process then calls optimizer.step() on its own. Since all copies started equal and got the same gradient they stay equal without ever sending weights again.

![Copying the same model onto several GPUs splitting each batch into slices one per GPU each GPU running forward and backward pass on its own slice gradients synchronized and averaged across all GPUs every GPU's model copy updated identically staying in sync](../images/distributed-training-ddp/1785936041468-198441966.png)

*This flow is exactly the practical process behind how Distributed Data Parallel coordinates training across multiple GPUs.*

### 4.3 Data flow

Reasons to use DDP instead of a single GPU are clear. It processes a much larger global batch in the same wall-clock time. It cuts total training time for big datasets. It works the same way on one machine with several GPUs and across many machines. A larger global batch usually needs a retuned learning rate. A common starting point is to scale the learning rate with the global batch size and add a warmup.

![Why use distributed training instead of a single GPU including processing a much larger effective batch in the same wall-clock time cutting total training time significantly for a large model and making training a very large model or dataset genuinely practical](../images/distributed-training-ddp/1785936043167-295826518.png)

*Recognizing these benefits together is exactly what a developer needs to see why distributed training is essential for genuinely large-scale deep learning.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A large-scale training job needing more compute than one GPU provides has a model replicated across several GPUs using Distributed Data Parallel. Each GPU trains on its own data slice with gradients synchronized every step completing training in a fraction of the single-GPU time.

![A large-scale training job needing more compute than one GPU provides model replicated across several GPUs using Distributed Data Parallel each GPU training on its own data slice gradients synchronized every step training completes in a fraction of the single-GPU time](../images/distributed-training-ddp/1785936044779-10243116.png)

*This end-to-end view is exactly how distributed training fits into a real large-scale training pipeline needing genuine parallel compute.*

### 5.2 Component interaction

- The next lesson covers multi-GPU training and how to use several GPUs together in practice.
- This builds on mixed precision training covered in the previous lesson which combines well with DDP.
- Saving checkpoints from the Training Pipeline module applies here with one rule. Only rank 0 writes the file.

### 5.3 Scalability considerations

DDP scales to hundreds of GPUs. The PyTorch team reported near-linear scaling up to 256 GPUs. At large scale the time spent in all-reduce grows and fast links (NVLink inside a machine and InfiniBand between machines) become important. DDP also needs the full model and optimizer state to fit on each GPU. When it does not teams move to sharded approaches such as FSDP.

### 5.4 Where it fits in production

Production teams training genuinely large models rely on distributed training as a standard necessary technique often running across dedicated multi-GPU clusters.

---

## 6. Examples

### 6.1 Beginner example

The first example runs real DDP on a CPU with two processes and the Gloo backend. It proves the central claim of DDP. Two ranks each see half a batch and still end up with exactly the gradient of the full batch.

```python
import os
import torch
import torch.distributed as dist
import torch.multiprocessing as mp
import torch.nn as nn
from torch.nn.parallel import DistributedDataParallel as DDP


def worker(rank, world_size, x, y):
    os.environ["MASTER_ADDR"] = "127.0.0.1"
    os.environ["MASTER_PORT"] = "29511"
    dist.init_process_group("gloo", rank=rank, world_size=world_size)

    torch.manual_seed(rank)
    model = DDP(nn.Linear(3, 1))
    shard = slice(rank * 4, (rank + 1) * 4)
    loss = nn.functional.mse_loss(model(x[shard]), y[shard])
    loss.backward()

    grad = model.module.weight.grad.clone()
    gathered = [torch.zeros_like(grad) for _ in range(world_size)]
    dist.all_gather(gathered, grad)
    if rank == 0:
        reference = nn.Linear(3, 1)
        reference.load_state_dict(model.module.state_dict())
        nn.functional.mse_loss(reference(x), y).backward()
        print("each rank saw a different 4 rows of the 8 row batch")
        print("gradients identical on both ranks:", torch.allclose(gathered[0], gathered[1]))
        print("DDP gradient equals full-batch gradient:", torch.allclose(grad, reference.weight.grad, atol=1e-6))
    dist.destroy_process_group()


if __name__ == "__main__":
    torch.manual_seed(0)
    x, y = torch.randn(8, 3), torch.randn(8, 1)
    mp.spawn(worker, args=(2, x, y), nprocs=2)
```

Output:

```text
each rank saw a different 4 rows of the 8 row batch
gradients identical on both ranks: True
DDP gradient equals full-batch gradient: True
```

mp.spawn starts two processes. The two ranks seed their models differently on purpose. DDP still makes them identical by broadcasting rank 0's weights when the model is wrapped. After backward both ranks hold the same gradient. That gradient equals the gradient of one model trained on all 8 rows. This is why DDP training behaves like single-GPU training with a bigger batch.

### 6.2 Intermediate example

The second example shows how DistributedSampler splits a dataset of 10 items between two ranks. It also shows why set_epoch matters.

```python
import torch
from torch.utils.data import TensorDataset
from torch.utils.data.distributed import DistributedSampler

dataset = TensorDataset(torch.arange(10))
world_size = 2

for epoch in range(2):
    for rank in range(world_size):
        sampler = DistributedSampler(dataset, num_replicas=world_size, rank=rank, shuffle=True, seed=0)
        sampler.set_epoch(epoch)
        print(f"epoch {epoch} rank {rank} gets indices {list(sampler)}")
```

Output:

```text
epoch 0 rank 0 gets indices [4, 7, 3, 0, 6]
epoch 0 rank 1 gets indices [1, 5, 9, 8, 2]
epoch 1 rank 0 gets indices [5, 1, 0, 9, 7]
epoch 1 rank 1 gets indices [6, 2, 8, 3, 4]
```

Each rank gets five different indices and together they cover the whole dataset once. Calling set_epoch with the epoch number changes the shuffle every epoch. If you forget it every epoch would use the same order on every rank.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research team trains a large language model across sixty-four GPUs using Distributed Data Parallel completing in days a training run that would have taken months on a single device.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete DDP training script. It uses NCCL on GPUs and falls back to Gloo on CPU so you can try it on a laptop. Save it as train_ddp.py and start it with torchrun --nproc_per_node=2 train_ddp.py. On a machine with 8 GPUs you would use --nproc_per_node=8.

```python
import os
import torch
import torch.distributed as dist
import torch.nn as nn
from torch.nn.parallel import DistributedDataParallel as DDP
from torch.utils.data import DataLoader, TensorDataset
from torch.utils.data.distributed import DistributedSampler


def main():
    use_cuda = torch.cuda.is_available()
    dist.init_process_group(backend="nccl" if use_cuda else "gloo")
    rank = dist.get_rank()
    world_size = dist.get_world_size()
    local_rank = int(os.environ["LOCAL_RANK"])
    device = torch.device(f"cuda:{local_rank}") if use_cuda else torch.device("cpu")
    if use_cuda:
        torch.cuda.set_device(device)

    torch.manual_seed(0)
    x = torch.randn(512, 10)
    y = x.sum(dim=1, keepdim=True)
    dataset = TensorDataset(x, y)
    sampler = DistributedSampler(dataset, num_replicas=world_size, rank=rank, shuffle=True)
    loader = DataLoader(dataset, batch_size=32, sampler=sampler)

    model = DDP(nn.Linear(10, 1).to(device), device_ids=[local_rank] if use_cuda else None)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.05)
    loss_fn = nn.MSELoss()

    for epoch in range(3):
        sampler.set_epoch(epoch)
        for xb, yb in loader:
            xb, yb = xb.to(device), yb.to(device)
            optimizer.zero_grad()
            loss = loss_fn(model(xb), yb)
            loss.backward()
            optimizer.step()
        loss_sum = loss.detach().clone()
        dist.all_reduce(loss_sum)
        if rank == 0:
            print(f"epoch {epoch}: mean last-batch loss across {world_size} ranks {loss_sum.item() / world_size:.4f}")

    if rank == 0:
        torch.save(model.module.state_dict(), "ddp_model.pt")
        print("saved from rank 0 only")
    dist.destroy_process_group()


if __name__ == "__main__":
    main()
```

Output with two processes:

```text
epoch 0: mean last-batch loss across 2 ranks 2.0204
epoch 1: mean last-batch loss across 2 ranks 0.7330
epoch 2: mean last-batch loss across 2 ranks 0.0944
saved from rank 0 only
```

### 7.2 Code explanation

- init_process_group reads RANK and WORLD_SIZE and the rendezvous address from the environment variables that torchrun sets.
- LOCAL_RANK picks the GPU on this machine. torch.cuda.set_device makes sure each process uses only its own GPU.
- DistributedSampler gives each rank its own slice of the data and set_epoch reshuffles it every epoch.
- Wrapping the model in DDP broadcasts the starting weights and averages gradients automatically during backward.
- all_reduce on the loss is only for logging. Only rank 0 prints and only rank 0 saves model.module.state_dict() so the saved keys have no module. prefix.
- destroy_process_group shuts communication down cleanly at the end.

### 7.3 Best coding practices

- Launch with torchrun so every GPU gets its own process and the environment variables are set for you.
- Save checkpoints and print logs only from rank 0.
- Call sampler.set_epoch(epoch) at the start of every epoch.
- Use SyncBatchNorm (nn.SyncBatchNorm.convert_sync_batchnorm) if the model has BatchNorm and the per-GPU batch is small.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing DistributedDataParallel and torch.distributed plus the torchrun launcher.
- PyTorch Lightning (covered in the PyTorch Ecosystem module) and Hugging Face Accelerate both run DDP for you with a setting or a launch command.

### 8.2 Frameworks

Cloud services such as Amazon SageMaker and Google Vertex AI and cluster schedulers such as Slurm and Kubernetes can start one process per GPU across many machines for a DDP job.

### 8.3 Tools

nvidia-smi and cluster dashboards show GPU utilisation on every node. Low utilisation usually means data loading or communication is the bottleneck.

### 8.4 When to use each

Use DDP whenever you have more than one GPU and the model fits in one GPU's memory. Move to FSDP or other sharded methods when the model and optimizer state no longer fit.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Distributed training processes a much larger effective batch in the same wall-clock time.
- It cuts total training time significantly making a very large model or dataset genuinely practical to train.

### 9.2 Drawbacks

- Setting up and debugging distributed training is meaningfully more complex than single-GPU training.
- Communication overhead between GPUs can limit how much speedup additional GPUs actually provide.

### 9.3 Trade-offs

Distributed training trades significant setup complexity for the ability to train models that would otherwise be completely impractical on a single device.

### 9.4 Common mistakes

- Saving checkpoints or printing logs from every rank which wastes disk and causes file conflicts.
- Forgetting sampler.set_epoch so every epoch sees the data in the same order.
- Keeping the single-GPU learning rate after the global batch grows by world size times.
- Expecting perfectly linear speedup. Communication and data loading always take some share.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses Distributed Data Parallel as the standard technique for scaling training across multiple GPUs saving checkpoints from only one designated process.

### 10.2 Optimization techniques

Combine DDP with mixed precision covered in the previous lesson. Half precision speeds up compute and DDP spreads the work across GPUs.

### 10.3 Performance recommendations

Monitor GPU utilization across every node in a distributed job confirming all GPUs are being used efficiently and not sitting idle.

---

## 11. Real Company Usage

### 11.1 PyTorch DDP paper

The PyTorch team described DDP's design in the VLDB 2020 paper PyTorch Distributed: Experiences on Accelerating Data Parallel Training. It explains gradient bucketing and overlapping communication with backward and reports near-linear scaling on up to 256 GPUs.

### 11.2 ImageNet in one hour

Facebook researchers (Goyal and colleagues 2017) trained ResNet-50 on ImageNet in about one hour with data parallel training on 256 GPUs and a global batch of 8192. They used a linear learning rate scaling rule and a warmup period. Both are now standard advice for large-batch DDP.

### 11.3 Uber Horovod

Uber open sourced Horovod in 2017. It is a data parallel training library based on ring all-reduce. It shaped the design of later tools and the same all-reduce idea sits at the heart of DDP.

### 11.4 Hugging Face Accelerate

Hugging Face Accelerate and the Trainer run ordinary PyTorch training loops under DDP when you start them with accelerate launch or torchrun. The library handles process groups and samplers for you.

### 11.5 PyTorch Lightning

PyTorch Lightning switches to DDP with strategy="ddp" and the number of devices. It moves the model and sets up samplers and rank 0 logging automatically.

### 11.6 FSDP for larger models

When a model plus its optimizer state is too large for one GPU teams move from DDP to Fully Sharded Data Parallel (FSDP) in PyTorch. FSDP splits parameters gradients and optimizer state across GPUs while keeping the data parallel idea.

### 11.7 Production architecture

A typical production architecture runs distributed training jobs across dedicated multi-GPU clusters orchestrated by cloud infrastructure specifically built for this scale.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run a real DDP job on CPU with two processes and observe how data is split and gradients are synchronised.

### 12.2 Step-by-step implementation

1. Run the first example on your laptop and confirm the DDP gradient matches the full-batch gradient.
2. Run the complete script with torchrun --nproc_per_node=2 and then with 1 process and compare the losses.
3. Remove sampler.set_epoch and print the indices each rank sees to observe the repeated order.
4. Discuss why only rank 0 should save checkpoints and print logs.

### 12.3 Production-ready approach

A production-ready approach saves checkpoints from one process only monitors GPU utilization across all nodes and combines distributed training with mixed precision for maximum efficiency.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is every GPU process independently saving a checkpoint causing wasted disk space or file conflicts.

### 13.2 Debugging techniques

When distributed training behaves unexpectedly check that gradient synchronization and checkpoint saving are both configured correctly across processes.

### 13.3 Monitoring

Monitor GPU utilization and communication overhead across a distributed training job confirming the added GPUs are genuinely providing a speedup.

### 13.4 Logging

Log training progress from only the designated main process avoiding duplicated confusing logs from every GPU.

### 13.5 Security

Ensure distributed training infrastructure especially across multiple machines is secured appropriately against unauthorized access.

### 13.6 Cost optimization

Distributed training reduces total wall-clock time for large training jobs directly reducing the cost of renting expensive multi-GPU infrastructure.

---

## 14. Summary

### 14.1 Key takeaways

- Distributed Data Parallel splits training across several GPUs each processing a different data slice.
- Gradients synchronize across all GPUs keeping every model replica identical throughout training.
- It makes training a very large model or dataset genuinely practical within a reasonable timeframe.

### 14.2 Important points to remember

- Save checkpoints and logs from rank 0 only.
- Combine DDP with mixed precision and call sampler.set_epoch every epoch.
- The next lesson covers multi-GPU training and how to use several GPUs together in practice.

### 14.3 Quick revision

Distributed Data Parallel runs one process per GPU and averages gradients with all-reduce so every model copy stays identical while the work is shared. The next lesson covers multi-GPU training and how to use several GPUs together in practice.

