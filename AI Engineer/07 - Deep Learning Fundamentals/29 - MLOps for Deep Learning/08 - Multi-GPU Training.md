# Multi-GPU Training

*AI Engineer › Deep Learning Fundamentals › MLOps for Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/multi-gpu-training

The previous lesson covered GPU training which is how to use one GPU well. This lesson covers multi-GPU training which uses several GPUs in one machine together on the same training run. It is the most common form of the distributed training covered earlier in this module.

![Training split across several GPUs at once](../images/multi-gpu-training/1785844359930-303298284.png)

*This is exactly what multi-GPU training does: it spreads the training workload across several GPUs simultaneously for even more speed.*

---

## 1. Introduction

### 1.1 What is it?

Multi-GPU training runs one training job on two four or eight GPUs inside a single server. In PyTorch each GPU gets its own process. The processes either keep a full copy of the model and split the data with DistributedDataParallel or split the model's parameters and optimizer states between them with Fully Sharded Data Parallel.

### 1.2 Why does it exist?

Multi-GPU training exists because one GPU is often too slow or too small. A run that takes four days on one GPU can finish in about half a day on eight. And a model whose weights gradients and Adam states need 112 GB cannot train on one 80 GB GPU but can when that memory is sharded across eight.

### 1.3 Why should you learn it?

Most cloud GPU servers come with 4 or 8 GPUs so this is where almost every engineer first scales up. Knowing why DDP beats the older DataParallel how to launch with torchrun and when to switch to FSDP saves both time and money.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Several chefs working together in one kitchen can prepare a large meal much faster than a single chef working alone. Multi-GPU training applies this same idea using several GPUs together to finish training faster than a single GPU could.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Noida speech startup fine-tunes a speech recognition model on a rented server with 8 GPUs. The first script uses nn.DataParallel and nvidia-smi shows GPU 0 nearly full while the other seven sit half idle. Switching to DistributedDataParallel launched with torchrun gives every GPU its own process and the same epoch finishes about three times faster on the same server.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without multi-GPU training teams would be limited to whatever speed a single GPU could provide even when multiple GPUs are readily available within the same machine.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-GPU training | Training one model on several GPUs in the same machine |
| DataParallel (DP) | An older PyTorch wrapper that runs one process with threads and copies the model to every GPU each step |
| DistributedDataParallel (DDP) | One process per GPU each with a full model copy. Gradients are averaged with all-reduce |
| FSDP | Fully Sharded Data Parallel. Each GPU stores only a shard of the parameters gradients and optimizer states |
| NVLink | A fast direct link between NVIDIA GPUs in one server that is much faster than PCIe |
| Gradient synchronization | Averaging gradients across GPUs so every copy takes the same optimizer step |
| Scaling efficiency | Measured speedup divided by the number of GPUs. 100 percent means perfect scaling |
| Effective batch size | Per GPU batch times number of GPUs times gradient accumulation steps |

### 3.2 Fundamental principles

Each GPU gets a different part of the global batch and runs forward and backward on it. The gradients are averaged across GPUs so that all copies apply the same update and stay identical.

![A large batch of training data splitting across several GPUs each GPU processing its portion in parallel and results combining into one update](../images/multi-gpu-training/1785783315016-607068409.png)

*This splitting and combining process is exactly how multi-GPU training achieves faster results than a single GPU working alone.*

### 3.3 Important components

- Several GPUs in one server ideally linked by NVLink or NVSwitch.
- One training process per GPU started by torchrun.
- NCCL which moves gradients and parameters between GPUs.
- A DistributedSampler so each GPU reads different examples.
- A strategy. DDP when the model fits on one GPU and FSDP when it does not.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Launch with torchrun --standalone --nproc_per_node=gpu train.py which starts one process per GPU.
> - Each process calls init_process_group with NCCL and picks its GPU from LOCAL_RANK.
> - Each process wraps the model in DDP or shards it with FSDP.
> - Each process trains on its own slice of every batch and gradients are synced during backward.
> - Rank 0 saves checkpoints and writes logs.

### 4.2 Internal processing

DataParallel runs a single Python process. Every step it copies the model from GPU 0 to the others splits the batch gathers all outputs back on GPU 0 and computes the loss there. GPU 0 does extra work and uses more memory and Python's global interpreter lock limits speed. DDP avoids all of this. Each GPU has its own process and its own model copy for the whole run. During backward DDP groups gradients into buckets and starts all-reduce on a bucket as soon as it is ready so communication overlaps with computation. FSDP goes further and gathers each layer's full weights only while that layer runs and then frees them.

### 4.3 Data flow

Each process reads its own data slice and keeps its activations on its own GPU. Gradient buckets flow between GPUs over NVLink through NCCL all-reduce. With FSDP parameter shards also flow between GPUs as each layer is gathered and released.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

One GPU gives baseline speed. Several GPUs give more speed with some communication overhead. Speedup grows with the number of GPUs but each extra GPU adds a little less than the one before.

![A single GPU providing baseline training speed and several GPUs providing faster training with some overhead with more GPUs generally meaning faster training](../images/multi-gpu-training/1785783316786-387569915.png)

*This scaling relationship is exactly what makes multi-GPU training a valuable option when a single GPU covered in the previous lesson is not fast enough.*

### 5.2 Component interaction

- Multi-GPU training runs the single GPU techniques from the previous lesson such as mixed precision on every GPU.
- It is the single machine case of the distributed training covered earlier in this module and the same code scales to many machines.
- Distributed inference in the next lesson uses related ideas such as splitting a large model across GPUs to serve it.

### 5.3 Scalability considerations

Inside one server GPUs connected by NVLink can exchange gradients very quickly so DDP often reaches 85 to 95 percent scaling efficiency on 8 GPUs for large models. On servers where GPUs talk only over PCIe efficiency is lower. Small models scale worse because each step has little computation to hide the communication. Run nvidia-smi topo -m to see how your GPUs are linked.

### 5.4 Where it fits in production

Multi-GPU servers with 4 or 8 GPUs are the standard unit for training and fine-tuning. Larger jobs combine many such servers using the distributed training ideas from earlier in this module.

---

## 6. Examples

### 6.1 Beginner example

Scaling efficiency tells you whether extra GPUs are worth paying for. Feed in your measured epoch times and compare speedup with the number of GPUs.

```python
def scaling_report(single_gpu_seconds, multi_gpu_seconds):
    for gpus, seconds in multi_gpu_seconds.items():
        speedup = single_gpu_seconds / seconds
        efficiency = speedup / gpus
        print(f"{gpus} GPUs: speedup {speedup:.2f}x  efficiency {efficiency:.0%}")

scaling_report(single_gpu_seconds=1200, multi_gpu_seconds={2: 640, 4: 340, 8: 205})
```

Output:

```text
2 GPUs: speedup 1.88x  efficiency 94%
4 GPUs: speedup 3.53x  efficiency 88%
8 GPUs: speedup 5.85x  efficiency 73%
```

These example timings show the usual pattern. Each extra GPU helps a bit less. At 73 percent efficiency the 8 GPU run costs about 37 percent more GPU hours than perfect scaling would so check if a larger batch or a bigger model improves it.

### 6.2 Intermediate example

When a model does not fit on one GPU even with mixed precision switch from DDP to FSDP. This FSDP2 example shards each block and then the whole model so every GPU stores only part of the weights and Adam states. Launch it with torchrun --standalone --nproc_per_node=gpu on a machine with NVIDIA GPUs.

```python
import os

import torch
import torch.distributed as dist
import torch.nn as nn
from torch.distributed.fsdp import fully_shard

dist.init_process_group(backend="nccl")
local_rank = int(os.environ["LOCAL_RANK"])
torch.cuda.set_device(local_rank)

model = nn.Sequential(*[nn.Sequential(nn.Linear(4096, 4096), nn.ReLU()) for _ in range(24)]).cuda()
for block in model:
    fully_shard(block)
fully_shard(model)

optimizer = torch.optim.AdamW(model.parameters(), lr=1e-4)
x = torch.randn(16, 4096, device="cuda")
loss = model(x).pow(2).mean()
loss.backward()
optimizer.step()

if dist.get_rank() == 0:
    print(f"peak memory on GPU 0: {torch.cuda.max_memory_allocated() / 1e9:.2f} GB")
dist.destroy_process_group()
```

Sharding each block separately lets FSDP gather one block's weights at a time during forward and backward. So peak memory stays close to one block plus each GPU's shard instead of the whole model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fine-tuning a 7B parameter language model on one cloud server with 8 A100 or H100 GPUs is a common job. Teams use FSDP or DeepSpeed ZeRO to shard the model with bf16 mixed precision and gradient accumulation to reach the batch size they want. Smaller models such as BERT or ResNet usually use plain DDP on the same kind of server.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete DDP script with gradient accumulation. It uses no_sync to skip gradient syncing on all but the last micro batch which cuts communication by four times. It uses NCCL on GPUs and Gloo on CPUs. Save it as train_multi_gpu.py and run torchrun --standalone --nproc_per_node=gpu train_multi_gpu.py on a GPU server or torchrun --standalone --nproc_per_node=2 train_multi_gpu.py on a laptop.

```python
import contextlib
import os

import torch
import torch.distributed as dist
import torch.nn as nn
from torch.nn.parallel import DistributedDataParallel as DDP


def main():
    use_cuda = torch.cuda.is_available()
    dist.init_process_group(backend="nccl" if use_cuda else "gloo")
    rank = dist.get_rank()
    local_rank = int(os.environ["LOCAL_RANK"])
    device = torch.device(f"cuda:{local_rank}") if use_cuda else torch.device("cpu")
    if use_cuda:
        torch.cuda.set_device(device)

    torch.manual_seed(0)
    model = DDP(nn.Linear(10, 1).to(device), device_ids=[local_rank] if use_cuda else None)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
    loss_fn = nn.MSELoss()

    accumulation_steps = 4
    torch.manual_seed(100 + rank)
    micro_batches = [torch.randn(8, 10, device=device) for _ in range(accumulation_steps)]

    optimizer.zero_grad()
    for step, x in enumerate(micro_batches):
        is_last = step == accumulation_steps - 1
        context = contextlib.nullcontext() if is_last else model.no_sync()
        with context:
            loss = loss_fn(model(x), x.sum(dim=1, keepdim=True)) / accumulation_steps
            loss.backward()
    optimizer.step()

    weight_sum = model.module.weight.detach().sum()
    gathered = [torch.zeros_like(weight_sum) for _ in range(dist.get_world_size())]
    dist.all_gather(gathered, weight_sum)
    if rank == 0:
        same = all(torch.allclose(gathered[0], w) for w in gathered)
        print("micro batches per GPU:", accumulation_steps)
        print("effective batch size:", 8 * accumulation_steps * dist.get_world_size())
        print("weights identical on every GPU:", same)
    dist.destroy_process_group()


if __name__ == "__main__":
    main()
```

Output with two processes:

```text
micro batches per GPU: 4
effective batch size: 64
weights identical on every GPU: True
```

### 7.2 Code explanation

- torchrun starts one process per GPU and sets LOCAL_RANK so each process picks its own GPU with torch.cuda.set_device.
- The earlier version used nn.DataParallel which PyTorch's documentation advises against. It is single process and slower even on one machine so this uses DDP.
- Each rank seeds its random data differently to mimic DistributedSampler giving each GPU different examples.
- model.no_sync() skips the all-reduce for the first three micro batches so gradients just add up locally. The last backward pass syncs the summed gradients once.
- Dividing the loss by accumulation_steps makes the accumulated gradient an average so the learning rate does not need to change.
- all_gather collects a weight checksum from every rank to prove that all model copies are identical after the step.

### 7.3 Best coding practices

- Use DDP instead of nn.DataParallel even on a single machine.
- Use FSDP or DeepSpeed ZeRO when the model and optimizer states do not fit on one GPU.
- Use no_sync with gradient accumulation to cut communication.
- Keep the effective batch size and learning rate in mind when you change the number of GPUs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch with DistributedDataParallel FSDP2 and torchrun built in.
- DeepSpeed with ZeRO stages 1 2 and 3 for sharding optimizer states gradients and parameters.
- Hugging Face Accelerate which runs the same script on 1 or 8 GPUs with accelerate launch.
- PyTorch Lightning which switches strategy with a single setting such as strategy="ddp" or strategy="fsdp".

### 8.2 Frameworks

The Hugging Face Trainer and PyTorch Lightning pick DDP automatically when they find several GPUs and support FSDP and DeepSpeed through configuration. That is the easiest path for most fine-tuning jobs.

### 8.3 Tools

nvidia-smi and nvtop show the utilisation and memory of every GPU. nvidia-smi topo -m shows whether GPUs are linked by NVLink or PCIe. Setting NCCL_DEBUG=INFO prints how NCCL connects the GPUs which helps when a job hangs at start.

### 8.4 When to use each

Use DDP when the model fits on one GPU and you want more speed. Use FSDP or ZeRO when it does not fit. Stay on one GPU if scaling efficiency is so low that extra GPUs mostly add cost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cuts training time by running several GPUs on the same job.
- FSDP lets you train models too large for one GPU's memory.
- The same code scales from one server to many servers.

### 9.2 Drawbacks

- Communication between GPUs limits the speedup especially without NVLink.
- Each extra GPU adds a little less speedup than the one before.
- Bugs such as hangs or mismatched ranks are harder to debug than on one GPU.

### 9.3 Trade-offs

Multi-GPU training speeds up training a lot but the speedup is rarely perfectly proportional to the number of GPUs. A larger batch also changes training behaviour so the learning rate may need tuning.

### 9.4 Common mistakes

- Using nn.DataParallel instead of DDP.
- Expecting linear speedup without measuring scaling efficiency.
- Forgetting DistributedSampler so every GPU trains on the same examples.
- Logging and saving from every rank instead of only rank 0.

---

## 10. Best Practices

### 10.1 Industry standards

The standard approach is DDP launched with torchrun for models that fit on one GPU and FSDP or DeepSpeed ZeRO for larger ones. Both are used with bf16 mixed precision.

### 10.2 Optimization techniques

Use gradient accumulation with no_sync. Increase the per GPU batch so each step has more computation to hide communication. Keep the data loader fast enough for all GPUs at once.

### 10.3 Performance recommendations

Measure samples per second on 1 2 4 and 8 GPUs and compute scaling efficiency. If efficiency drops sharply check the GPU topology and the data pipeline before adding more GPUs.

---

## 11. Real Company Usage

### 11.1 Google

Google's TPU pods and NVIDIA GPU offerings on Google Cloud both rely on fast links between accelerators. Google Cloud A3 virtual machines provide 8 H100 GPUs in one server for multi-GPU training.

### 11.2 OpenAI

OpenAI's GPT-3 paper describes training on a cluster of V100 GPUs where each model was split across GPUs within a matrix multiply and across layers.

### 11.3 Meta

Meta's engineers created FSDP in the FairScale library and it was later upstreamed into PyTorch where it is now a standard way to shard models across GPUs.

### 11.4 NVIDIA

NVIDIA DGX servers package 8 GPUs connected by NVLink and NVSwitch in one machine. They are a common building block for multi-GPU training and NVIDIA builds NCCL for the communication.

### 11.5 Amazon

Amazon Web Services P4d and P5 instances provide 8 A100 or H100 GPUs per instance with NVLink between them for multi-GPU training.

### 11.6 Microsoft

Microsoft created DeepSpeed whose ZeRO optimizer shards training state across GPUs so larger models fit on the same multi-GPU servers.

### 11.7 Production architecture

A typical setup is a server with 8 GPUs linked by NVLink running torchrun with DDP or FSDP. Larger jobs connect many such servers over InfiniBand and use the distributed training ideas from earlier in this module.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model using multi-GPU training and measure the speedup compared to single-GPU training.

### 12.2 Step-by-step implementation

1. Train a model on one GPU and record samples per second.
2. Run the DDP script from section 7 with 2 and then 4 GPUs using torchrun.
3. Compute speedup and scaling efficiency with the calculator from section 6.
4. Increase the per GPU batch size or the model size and measure again.
5. Try nn.DataParallel on the same model and compare its speed with DDP.

### 12.3 Production-ready approach

A production-ready approach uses torchrun with DDP or FSDP bf16 mixed precision gradient accumulation with no_sync and rank 0 checkpointing. It records scaling efficiency so the team knows how many GPUs are worth paying for.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include every GPU training on the same data because DistributedSampler is missing and jobs that hang because one rank skips a backward pass or runs a different number of batches. Unused parameters in the forward pass can also make DDP wait forever unless find_unused_parameters=True is set.

### 13.2 Debugging techniques

If scaling is poor check nvidia-smi for one GPU working harder than the others and use the PyTorch profiler to see time spent in NCCL calls. If a job hangs set NCCL_DEBUG=INFO and TORCH_DISTRIBUTED_DEBUG=DETAIL to find which rank is stuck.

### 13.3 Monitoring

Monitor utilisation and memory on every GPU. Uneven numbers point to an imbalanced data split or extra work on rank 0.

### 13.4 Logging

Log the number of GPUs strategy per GPU batch size accumulation steps and effective batch size for every run.

### 13.5 Security

On shared servers give each job its own set of GPUs with CUDA_VISIBLE_DEVICES or a scheduler so jobs cannot read each other's GPU memory or slow each other down.

### 13.6 Cost optimization

Use only as many GPUs as scale well. Four GPUs at 90 percent efficiency can be cheaper per epoch than eight GPUs at 60 percent.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-GPU training uses several GPUs in one machine on the same training run.
- DDP gives each GPU its own process and model copy and averages gradients with all-reduce.
- FSDP shards parameters gradients and optimizer states when the model does not fit on one GPU.
- Communication overhead means speedup grows less than the number of GPUs.

### 14.2 Important points to remember

- Prefer DDP over nn.DataParallel even on one machine.
- Launch with torchrun and save only from rank 0.
- The next lesson covers distributed inference which spreads the serving of large models across several GPUs or machines.

### 14.3 Quick revision

Multi-GPU training splits a training job across the GPUs in one machine with DDP or FSDP to train faster or to fit bigger models. The next lesson covers distributed inference which uses related ideas to serve models that are too large or too busy for one GPU.

