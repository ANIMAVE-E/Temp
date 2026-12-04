# Data Parallelism

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/data-parallelism

The previous module covered training infrastructure including GPUs and memory. This module turns to distributed training techniques starting with data parallelism the simplest and most common way to spread a training job across multiple GPUs.

![A full model copied to each GPU each GPU training on a different slice of data gradients averaged across GPUs](../images/data-parallelism/1785865702364-919365462.png)

*Data parallelism copies the full model to every GPU splits the data between them and averages the resulting gradients.*

---

## 1. Introduction

### 1.1 What is it?

Data parallelism puts a full copy of the model on every GPU. Each GPU gets a different slice of every batch. Each copy runs its own forward and backward pass. Then the GPUs average their gradients with a collective operation called all-reduce. Every copy applies the same averaged gradient so all copies stay identical after every step.

In PyTorch the standard tool is DistributedDataParallel or DDP. It runs one process per GPU. The older nn.DataParallel class runs one process with threads. It is slower and PyTorch recommends DDP instead.

### 1.2 Why does it exist?

Once a model fits on one GPU the next limit is time. A fine-tune that takes 40 hours on one GPU can take a bit over 10 hours on 4 GPUs because each GPU processes a quarter of the data per step. Data parallelism is the simplest way to get this speedup. It changes almost nothing in the training maths.

### 1.3 Why should you learn it?

Almost every multi GPU training job uses data parallelism in some form. FSDP and DeepSpeed ZeRO later in this module are data parallelism with the model state split up to save memory. Tensor and pipeline parallelism are usually combined with it. Understanding DDP first makes all of them easier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Four teachers check the same board exam using the same answer key. Each takes a different bundle of answer sheets. At the end of the day they meet and agree on any change to the answer key so all four keep using the same one tomorrow. The answer key is the model. The bundles are the data. The meeting is the all-reduce.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Hyderabad team fine-tunes a 1B model for customer support. The model fits on one A100 but one epoch over 2 million chats takes 30 hours. With DDP on a node with 8 GPUs each step processes 8 times more data and an epoch takes about 4 hours. The team can now test a new idea every day instead of every few days.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous module covered what one GPU can do and how to fit a model into its memory. This module is about using many GPUs together. Data parallelism is the first step because it needs no change to the model itself.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rank | The ID of one process in the job. With 8 GPUs ranks go from 0 to 7 |
| World size | The total number of processes. Usually one per GPU |
| All-reduce | A collective operation that sums or averages a tensor across all ranks and gives every rank the result |
| DDP | torch.nn.parallel.DistributedDataParallel. PyTorch's data parallel wrapper |
| DistributedSampler | A sampler that gives each rank a different non overlapping part of the dataset |
| NCCL | NVIDIA's library for fast GPU to GPU communication. It is the default backend for DDP on GPUs |
| Global batch size | Per GPU batch size × number of GPUs × gradient accumulation steps |

### 3.2 Fundamental principles

The gradient of the average loss over a batch equals the average of the gradients over equal sized pieces of that batch. So if 4 GPUs each compute the gradient on 8 examples and then average those 4 gradients the result is exactly the gradient for a 32 example batch on one GPU. Data parallelism is the same maths as single GPU training with a bigger batch.

This means you must think in terms of global batch size. Moving from 1 GPU with batch 8 to 4 GPUs with batch 8 each makes your global batch 32. You may need to adjust the learning rate or the number of steps.

![Single GPU processing all data sequentially compared with data parallelism using multiple GPUs to process different data at once](../images/data-parallelism/1785865704264-210239442.png)

*This comparison is why data parallelism can dramatically cut down total training time.*

### 3.3 Important components

- Model replicas are identical copies created on every rank. DDP broadcasts rank 0's weights at the start so they begin the same.
- The DistributedSampler gives each rank a different shard of the data and reshuffles each epoch when you call set_epoch.
- All-reduce of gradients runs during the backward pass. DDP groups gradients into buckets and starts sending a bucket as soon as it is ready so communication overlaps with compute.
- The optimizer runs on every rank with the same averaged gradients so every replica takes the same step.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Launch one process per GPU for example with torchrun.
> - Each process builds the model and DDP copies rank 0's weights to all ranks.
> - Each rank loads a different shard of the batch through DistributedSampler.
> - Each rank runs forward and backward. DDP all-reduces gradient buckets while backward is still running.
> - Every rank calls optimizer.step() with the same averaged gradients so the replicas stay identical.

### 4.2 Internal processing

You can check the core idea on one machine without GPUs. Split a batch into 4 shards and compute each shard's gradient separately. The average of the 4 gradients equals the full batch gradient.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(8, 1)
x = torch.randn(32, 8)
y = torch.randn(32, 1)

def gradient(xb, yb):
    model.zero_grad()
    nn.functional.mse_loss(model(xb), yb).backward()
    return model.weight.grad.clone()

full_batch_grad = gradient(x, y)

num_workers = 4
shards = zip(x.chunk(num_workers), y.chunk(num_workers))
worker_grads = [gradient(xs, ys) for xs, ys in shards]
all_reduced = torch.stack(worker_grads).mean(dim=0)

print("per worker batch size:", 32 // num_workers)
print("worker gradients differ:", not torch.allclose(worker_grads[0], worker_grads[1]))
print("average of worker gradients equals full batch gradient:", torch.allclose(all_reduced, full_batch_grad, atol=1e-6))

# Output:
# per worker batch size: 8
# worker gradients differ: True
# average of worker gradients equals full batch gradient: True
```

![A large dataset split across multiple GPUs each running forward and backward pass gradients averaged same update applied everywhere](../images/data-parallelism/1785865705804-778291953.png)

*This flow is how data parallelism keeps every GPU's model copy perfectly in sync despite processing different data.*

### 4.3 Data flow

The full model must fit on every GPU along with its gradients and optimizer states. Only the data is split. With Adam in mixed precision that is about 16 bytes per parameter on every GPU. So a 7B model needs around 112 GB per GPU before activations and plain DDP cannot train it on 80 GB cards. FSDP and ZeRO solve this later in the module.

Communication per step is roughly the size of the gradients. With ring all-reduce each GPU sends and receives about 2 × (N − 1) / N times the gradient size whatever the number of GPUs. Fast links such as NVLink inside a node keep this cheap. Slow links between nodes are where scaling starts to suffer.

![Key requirement for data parallelism being that the full model must fit on each GPU only data gets split not the model](../images/data-parallelism/1785865707513-634763994.png)

*This is the limitation that motivates model parallelism covered in the next lesson for models too large to fit on a single GPU.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A node with 8 GPUs runs 8 processes. Each holds the same model. The data loader gives each a different shard. NCCL all-reduce over NVLink keeps the gradients in sync. Across several nodes the same pattern runs over InfiniBand or fast Ethernet.

![A training job across multiple GPUs with the same model copy on each training on its own data slice gradients synced model staying identical](../images/data-parallelism/1785865709290-280554907.png)

*This end-to-end view is how data parallelism scales training speed across multiple GPUs while keeping results consistent.*

### 5.2 Component interaction

- It is closely related to gradient accumulation from the Training Fundamentals module. Both combine gradients from several micro batches. Accumulation does it over time on one GPU while data parallelism does it across GPUs at the same time.
- The next lesson covers model parallelism which splits the model itself when it does not fit on one GPU.
- FSDP and DeepSpeed ZeRO later in this module keep the data parallel idea but shard weights gradients and optimizer states across GPUs to save memory.

### 5.3 Scalability considerations

Scaling is near linear inside one node with NVLink. Across nodes the network decides how far it scales. Very large global batches can also hurt convergence. Teams then raise the learning rate with warmup following the linear scaling rule from Goyal et al. 2017 or use optimizers designed for large batches.

### 5.4 Where it fits in production

For models up to a few billion parameters plain DDP across one node is the usual setup. Beyond that teams use FSDP or ZeRO which are memory saving forms of data parallelism. Even the largest training runs keep a data parallel dimension on top of tensor and pipeline parallelism.

---

## 6. Examples

### 6.1 Beginner example

This script runs real DDP with 4 processes on a CPU using the gloo backend. Each worker sees a different shard of the data. At the end it gathers the weights from every worker to prove they are identical.

```python
import os
import torch
import torch.distributed as dist
import torch.multiprocessing as mp
import torch.nn as nn
from torch.nn.parallel import DistributedDataParallel as DDP
from torch.utils.data import DataLoader, TensorDataset
from torch.utils.data.distributed import DistributedSampler

def make_data():
    g = torch.Generator().manual_seed(0)
    x = torch.randn(64, 8, generator=g)
    y = x @ torch.arange(1.0, 9.0).unsqueeze(1)
    return TensorDataset(x, y)

def worker(rank, world_size):
    os.environ["MASTER_ADDR"] = "127.0.0.1"
    os.environ["MASTER_PORT"] = "29511"
    dist.init_process_group("gloo", rank=rank, world_size=world_size)

    torch.manual_seed(0)
    model = DDP(nn.Linear(8, 1))
    optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
    dataset = make_data()
    sampler = DistributedSampler(dataset, num_replicas=world_size, rank=rank, shuffle=True, seed=0)
    loader = DataLoader(dataset, batch_size=8, sampler=sampler)

    for epoch in range(50):
        sampler.set_epoch(epoch)
        for x, y in loader:
            loss = nn.functional.mse_loss(model(x), y)
            optimizer.zero_grad()
            loss.backward()
            optimizer.step()

    weights = model.module.weight.detach().clone()
    gathered = [torch.zeros_like(weights) for _ in range(world_size)]
    dist.all_gather(gathered, weights)
    if rank == 0:
        same = all(torch.equal(gathered[0], w) for w in gathered)
        print(f"world size {world_size}, batches per epoch per worker {len(loader)}")
        print("all replicas identical:", same)
        print("learned weights:", [round(v, 2) for v in weights.squeeze().tolist()])
    dist.destroy_process_group()

if __name__ == "__main__":
    world_size = 4
    mp.spawn(worker, args=(world_size,), nprocs=world_size)

# Output:
# world size 4, batches per epoch per worker 2
# all replicas identical: True
# learned weights: [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0]
```

The 64 examples are split into 16 per worker. With batch size 8 each worker does 2 steps per epoch. All four replicas end with exactly the same weights.

### 6.2 Intermediate example

On a real GPU machine you launch one process per GPU with torchrun. It sets RANK LOCAL_RANK and WORLD_SIZE for each process. Save checkpoints only from rank 0.

```python
import os
import torch
import torch.distributed as dist
import torch.nn as nn
from torch.nn.parallel import DistributedDataParallel as DDP

def main():
    dist.init_process_group("nccl")
    local_rank = int(os.environ["LOCAL_RANK"])
    torch.cuda.set_device(local_rank)

    model = nn.Linear(1024, 1024).cuda(local_rank)
    model = DDP(model, device_ids=[local_rank])
    optimizer = torch.optim.AdamW(model.parameters(), lr=1e-4)

    for step in range(100):
        x = torch.randn(32, 1024, device=local_rank)
        loss = model(x).pow(2).mean()
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()

    if dist.get_rank() == 0:
        torch.save(model.module.state_dict(), "model.pt")
    dist.destroy_process_group()

if __name__ == "__main__":
    main()
```

```bash
torchrun --nproc_per_node=8 train.py
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Most teams do not write DDP code by hand. With the Hugging Face Trainer or Accelerate the same training script runs on 1 GPU or 8 GPUs. Launching it with torchrun or accelerate launch is enough to switch on DDP. The Trainer handles the sampler gradient sync and rank 0 saving.

```bash
accelerate launch --num_processes 8 train.py
```

---

## 7. Code Implementation

### 7.1 Complete implementation

The old illustration treated the mean of numbers as a gradient and never used any distributed API. Here is a complete DDP training script built on what you saw in section 6. It uses gloo on a CPU so you can run it anywhere and switches to NCCL on GPUs.

```python
import os
import torch
import torch.distributed as dist
import torch.multiprocessing as mp
import torch.nn as nn
from torch.nn.parallel import DistributedDataParallel as DDP
from torch.utils.data import DataLoader, TensorDataset
from torch.utils.data.distributed import DistributedSampler

def run(rank, world_size):
    os.environ["MASTER_ADDR"] = "127.0.0.1"
    os.environ["MASTER_PORT"] = "29512"
    backend = "nccl" if torch.cuda.is_available() else "gloo"
    dist.init_process_group(backend, rank=rank, world_size=world_size)
    device = torch.device(f"cuda:{rank}") if backend == "nccl" else torch.device("cpu")

    torch.manual_seed(rank)
    model = nn.Sequential(nn.Linear(4, 16), nn.ReLU(), nn.Linear(16, 1)).to(device)
    model = DDP(model, device_ids=[rank] if backend == "nccl" else None)

    g = torch.Generator().manual_seed(0)
    x = torch.randn(512, 4, generator=g)
    y = (x[:, :1] * 2 - x[:, 1:2]).clone()
    data = TensorDataset(x, y)
    sampler = DistributedSampler(data, num_replicas=world_size, rank=rank, seed=0)
    loader = DataLoader(data, batch_size=32, sampler=sampler)
    optimizer = torch.optim.Adam(model.parameters(), lr=1e-2)

    for epoch in range(30):
        sampler.set_epoch(epoch)
        for xb, yb in loader:
            xb, yb = xb.to(device), yb.to(device)
            loss = nn.functional.mse_loss(model(xb), yb)
            optimizer.zero_grad()
            loss.backward()
            optimizer.step()

    total = loss.detach().clone()
    dist.all_reduce(total, op=dist.ReduceOp.SUM)
    if rank == 0:
        print(f"backend {backend}, global batch {32 * world_size}")
        print(f"average final loss across ranks: {total.item() / world_size:.4f}")
    dist.destroy_process_group()

if __name__ == "__main__":
    world_size = torch.cuda.device_count() or 2
    mp.spawn(run, args=(world_size,), nprocs=world_size)

# Output on a CPU only machine (2 processes):
# backend gloo, global batch 64
# average final loss across ranks: 0.0192
```

### 7.2 Code explanation

- init_process_group connects the processes. gloo works on CPUs and NCCL is used for GPUs.
- Each rank seeds differently on purpose. DDP broadcasts rank 0's weights when the model is wrapped so all replicas still start identical.
- DistributedSampler gives each rank a different half of the 512 examples and set_epoch reshuffles them every epoch.
- loss.backward() triggers the gradient all-reduce inside DDP. The final all_reduce on the loss is only for reporting the average across ranks.

### 7.3 Best coding practices

- Use DistributedDataParallel launched with torchrun. Avoid nn.DataParallel.
- Always use DistributedSampler and call sampler.set_epoch(epoch) each epoch. Without it every epoch sees the same order.
- Save checkpoints print logs and write files only on rank 0 to avoid 8 processes writing the same file.
- Access the original model through model.module when saving so the state dict keys do not start with module.
- Use SyncBatchNorm if the model has BatchNorm layers and the per GPU batch is small.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch DistributedDataParallel with the NCCL and gloo backends and the torchrun launcher.
- Hugging Face Accelerate which wraps DDP FSDP and DeepSpeed behind one API.
- Hugging Face Trainer and TRL which use DDP automatically when launched on several GPUs.
- Horovod an older framework independent library for ring all-reduce training.

### 8.2 Frameworks

PyTorch Lightning switches to DDP with strategy="ddp". JAX shards a batch across devices using its sharding APIs. TensorFlow offers MirroredStrategy for single node data parallelism.

### 8.3 Tools

nvidia-smi shows whether every GPU is busy. Setting NCCL_DEBUG=INFO prints which network links NCCL uses. The PyTorch profiler shows how much time goes to all-reduce compared with compute. nvidia-smi topo -m shows whether GPUs are linked by NVLink or only PCIe.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Model plus optimizer states fit on one GPU | DDP |
| Model fits for inference but not with optimizer states | FSDP or DeepSpeed ZeRO |
| One layer is too big for one GPU | Tensor parallelism combined with data parallelism |
| Only one GPU and you want a bigger batch | Gradient accumulation |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple to add. The model code does not change.
- Near linear speedup inside one node because gradient all-reduce overlaps with the backward pass.
- Results match single GPU training with the same global batch size.
- Supported by every major training framework.

### 9.2 Drawbacks

- Every GPU holds the full model gradients and optimizer states so it does not help when these do not fit.
- Communication grows with model size and slow links between nodes limit scaling.
- More GPUs means a bigger global batch which may need learning rate retuning.
- The slowest GPU sets the pace because all ranks wait for each other at every all-reduce.

### 9.3 Trade-offs

You trade extra GPUs and network traffic for wall clock speed. The total GPU hours stay about the same or rise slightly because of communication. It pays off when your time or iteration speed matters more than a small loss of efficiency.

### 9.4 Common mistakes

- Forgetting DistributedSampler so every GPU trains on the same data and the extra GPUs add nothing.
- Not calling set_epoch so the data order never changes between epochs.
- Keeping the per GPU batch size and learning rate from single GPU runs without noticing the global batch grew.
- Using DDP for a model that does not fit on one GPU when FSDP model parallelism or ZeRO is needed.
- Running different code paths on different ranks so some ranks skip a collective call and the job hangs.

---

## 10. Best Practices

### 10.1 Industry standards

DDP with NCCL launched by torchrun is the standard for multi GPU training of models that fit on one GPU. Larger models use FSDP or DeepSpeed which keep the same data parallel structure.

### 10.2 Optimization techniques

Use bf16 so gradients are half the size to send. Keep the per GPU batch large enough to keep each GPU busy. Combine with gradient accumulation to reach a target global batch. DDP's no_sync() context skips the all-reduce on accumulation steps so communication happens only once per optimizer step.

### 10.3 Performance recommendations

Measure throughput on 1 2 4 and 8 GPUs. Scaling efficiency is throughput on N GPUs divided by N times single GPU throughput. Above 90 percent inside a node is normal. If it is much lower check data loading speed and the GPU interconnect first.

---

## 11. Real Company Usage

### 11.1 Google

Google trains large models on TPU pods. With JAX and TensorFlow each global batch is sharded across many TPU chips which is data parallelism. Bigger models add model sharding on top.

### 11.2 NVIDIA

NVIDIA's NCCL library provides the all-reduce used by PyTorch DDP on GPUs. NVIDIA's Megatron-LM combines data parallelism with tensor and pipeline parallelism.

### 11.3 Meta

Meta's PyTorch team built DistributedDataParallel and published its design in the 2020 VLDB paper PyTorch Distributed: Experiences on Accelerating Data Parallel Training. That paper describes gradient bucketing and overlap. Facebook AI's 2017 paper Accurate Large Minibatch SGD introduced the linear learning rate scaling rule with warmup for large data parallel batches.

### 11.4 Hugging Face

Hugging Face Accelerate and the Trainer use DDP automatically when a script is launched on several GPUs with torchrun or accelerate launch.

### 11.5 Amazon

AWS SageMaker offers a distributed data parallel library and also supports native PyTorch DDP for multi GPU training jobs.

### 11.6 Microsoft

Microsoft's DeepSpeed builds on data parallelism. Its ZeRO optimizer removes the memory duplication of plain data parallel training.

### 11.7 Production architecture

A typical setup is a node with 8 GPUs connected by NVLink. torchrun launches one process per GPU. A DistributedSampler shards the data. Rank 0 handles logging and checkpoints. For more nodes the same script runs with torchrun's multi node options.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a scaling test. Train the model from section 7.1 with 1 2 and 4 processes and record time per epoch and final loss. Then add gradient accumulation and compare.

### 12.2 Step-by-step implementation

1. Start from the script in section 7.1.
2. Time each epoch with time.perf_counter() on rank 0.
3. Run with world sizes 1 2 and 4 and keep the per process batch size fixed.
4. Rerun with the global batch fixed by dividing the per process batch by the world size.
5. Compare speed and final loss and explain the difference using global batch size.

### 12.3 Production-ready approach

In production use torchrun or accelerate launch with the Hugging Face Trainer or your own DDP loop. Log scaling efficiency on the first run. Make rank 0 the only writer. Set timeouts on init_process_group so a dead GPU fails the job instead of hanging forever.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a hang. One rank crashes or takes a different branch and the others wait forever in all-reduce. Another is every rank training on the same data because DistributedSampler is missing. A third is a checkpoint saved with module. prefixes on every key because it was saved from the DDP wrapper instead of model.module.

### 13.2 Debugging techniques

Run with 2 processes on one machine first. Set TORCH_DISTRIBUTED_DEBUG=DETAIL and NCCL_DEBUG=INFO to see which collective each rank is stuck in. Print the rank and the first few sample indices from each loader to confirm the shards differ.

### 13.3 Monitoring

Watch GPU utilisation on every GPU and throughput per step. One GPU at lower utilisation often means a slow data loader or a straggler. Rising step time as you add nodes points to network limits.

### 13.4 Logging

Log world size per GPU batch size global batch size learning rate and backend for every run. Log only from rank 0 unless you are debugging a specific rank.

### 13.5 Security

The rendezvous port opened by torchrun accepts connections from any machine that can reach it. Keep training nodes in a private network or VPC and never expose MASTER_PORT to the internet.

### 13.6 Cost optimization

Cost per run is GPU hours times price. If 8 GPUs give only 5 times the speed of 1 GPU you pay 60 percent more for each run in exchange for finishing sooner. Measure scaling efficiency before renting a bigger cluster. Spot or preemptible GPUs work well with DDP if you checkpoint often.

---

## 14. Summary

### 14.1 Key takeaways

- Data parallelism copies the full model to every GPU and splits each batch across them.
- Gradients are averaged with all-reduce so every replica takes the same step and stays identical.
- It gives the same result as one GPU with the larger global batch size.
- Every GPU must hold the whole model gradients and optimizer states.

### 14.2 Important points to remember

- Use DDP with torchrun and DistributedSampler and call set_epoch every epoch.
- Global batch is per GPU batch × GPUs × accumulation steps.
- Save and log only on rank 0.
- The next lesson covers model parallelism which splits the model itself across GPUs.

### 14.3 Quick revision

Data parallelism keeps a full model copy on each GPU and gives each a different data shard. DDP all-reduces gradients during backward so all copies stay identical. It speeds up training when the model fits on one GPU but does not save memory. The next lesson covers model parallelism which splits the model itself across GPUs.

