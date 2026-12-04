# Distributed Training

*AI Engineer › Deep Learning Fundamentals › MLOps for Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/distributed-training

The previous lesson covered CI/CD which automates testing and deploying models. This lesson covers distributed training. It splits the work of training one model across many GPUs or machines so that bigger models and datasets can be trained in reasonable time.

![Training split across multiple worker machines running in parallel](../images/distributed-training/1785844356718-294383102.png)

*This is exactly what distributed training does: it splits the training workload across multiple machines to handle larger models and datasets.*

---

## 1. Introduction

### 1.1 What is it?

Distributed training runs one training job on many workers at the same time. A worker is usually one process driving one GPU. The workers can sit in one machine or in many machines connected by a fast network. They split either the data or the model between them and talk to each other every step so that together they produce one single trained model.

### 1.2 Why does it exist?

Distributed training exists for two reasons. The first is time. Training a large model on one GPU could take months while 64 GPUs can finish in days. The second is memory. A model with billions of parameters plus its gradients and Adam optimizer states can need hundreds of gigabytes which no single GPU has. Distributing the work solves both.

### 1.3 Why should you learn it?

Every large language model and most serious vision and recommendation models are trained this way. Even fine-tuning a 7 billion parameter model usually needs more than one GPU. Understanding data parallelism and sharding helps you pick the right setup and debug slow or hanging jobs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A massive construction project gets finished far faster by many workers collaborating together than by a single worker doing everything alone. Distributed training applies this same idea splitting training work across many machines working together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup wants to fine-tune a vision model on 20 million product photos. On one GPU an epoch takes 30 hours so trying five ideas takes over a week. With data parallel training on 8 GPUs each epoch takes about 4 hours and the team can test ideas the same day. The extra GPU cost is small compared with engineers waiting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without distributed training training today's largest models would be impractically slow or simply impossible on a single machine's limited memory and compute.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Distributed training | Training one model with many workers that share the work |
| Worker and rank | A worker is one training process. Its rank is its ID from 0 to world size minus 1 |
| World size | The total number of workers in the job |
| Data parallelism | Every worker holds a full copy of the model and trains on a different slice of each batch |
| All-reduce | A collective operation that sums or averages a tensor across all workers so each ends up with the same result |
| Model parallelism | Splitting the model itself across workers when it does not fit on one GPU |
| Tensor parallelism | Splitting the weight matrices inside a layer across GPUs |
| Pipeline parallelism | Placing different layers on different GPUs and passing activations along like an assembly line |
| Sharded data parallelism | Data parallelism where parameters gradients and optimizer states are split across workers as in FSDP and DeepSpeed ZeRO |
| Global batch size | Per worker batch size times world size which is the batch the optimizer effectively sees |

### 3.2 Fundamental principles

In data parallel training each worker gets a different slice of the data. Every worker runs a forward and backward pass on its own slice and computes gradients. The gradients are averaged across all workers with an all-reduce. Every worker then applies the same averaged gradient so all model copies stay identical after each step.

![A huge training dataset having its work split across multiple machines with the machines training together and combining results](../images/distributed-training/1785783150400-98734480.png)

*This splitting and combining of work is exactly what allows distributed training to handle datasets and models far beyond a single machine's capacity.*

### 3.3 Important components

- Workers each driving one GPU or CPU process.
- A communication backend. NCCL is used for NVIDIA GPUs and Gloo for CPUs.
- A launcher such as torchrun that starts the workers and tells each one its rank and the world size.
- A sampler such as DistributedSampler so every worker reads a different part of the dataset.
- A parallelism strategy such as DDP FSDP tensor or pipeline parallelism.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The launcher starts one process per GPU and each process joins a process group.
> - Every worker builds the same model with the same starting weights.
> - Each step every worker reads its own slice of the batch and runs forward and backward.
> - An all-reduce averages the gradients across workers. DDP overlaps this with the backward pass to save time.
> - Every worker applies the averaged gradient so all copies remain identical. Only rank 0 saves checkpoints and logs.

### 4.2 Internal processing

Averaging gradients is mathematically the same as computing the gradient on the full global batch because the loss is a mean over examples. That is why data parallel training on 8 GPUs with a batch of 32 each behaves like one GPU with a batch of 256. Note that what is averaged is the gradient and not the weights. When the model is too large for one GPU sharded data parallelism splits the parameters gradients and optimizer states across workers and gathers each layer's full weights only when it is needed. Tensor and pipeline parallelism go further and split the computation of the model itself.

### 4.3 Data flow

Data flows from storage to each worker through its sampler. Activations stay inside each worker. Gradients flow between workers through all-reduce every step. In sharded setups parameters also flow between workers as layers are gathered and released.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A single machine is limited by its own memory and speed. Distributed training removes this limit by letting many workers share the workload while staying in sync every step.

![A single machine being limited by its own memory and speed and distributed training removing this limit as many machines share the workload](../images/distributed-training/1785783152045-128689560.png)

*This removal of single-machine limits is exactly why distributed training is essential for today's largest models and datasets.*

### 5.2 Component interaction

- Distributed training uses the same training loop from earlier modules. Only the launcher sampler and model wrapper change.
- GPU training covered in the next lesson explains how to use one GPU well which is the base for every distributed setup.
- Multi-GPU training later in this module goes deeper into running several GPUs inside one machine.
- Distributed inference at the end of this module applies similar ideas to serving very large models.

### 5.3 Scalability considerations

Adding workers speeds up training only while computation dominates communication. Inside one machine GPUs talk over NVLink or PCIe which is fast. Between machines traffic goes over InfiniBand or Ethernet which is slower so scaling across nodes needs a fast network. A larger global batch may also need a higher learning rate with warm-up to keep accuracy the same.

### 5.4 Where it fits in production

Distributed training is standard for large language models large vision models and big recommendation models. Cloud platforms provide managed clusters so teams can launch multi node jobs without building the network themselves.

---

## 6. Examples

### 6.1 Beginner example

All-reduce is the heart of data parallel training. This script starts two CPU workers with the Gloo backend. Worker 0 has a gradient of 2.0 and worker 1 has 4.0. After all-reduce and dividing by the world size both workers hold the average 3.0.

```python
import os
import torch
import torch.distributed as dist
import torch.multiprocessing as mp


def worker(rank, world_size):
    os.environ["MASTER_ADDR"] = "127.0.0.1"
    os.environ["MASTER_PORT"] = "29501"
    dist.init_process_group("gloo", rank=rank, world_size=world_size)

    local_grad = torch.tensor([float(rank + 1) * 2.0])
    dist.all_reduce(local_grad, op=dist.ReduceOp.SUM)
    averaged = local_grad / world_size

    if rank == 0:
        print("gradients on each worker: [2.0, 4.0]")
        print("after all_reduce and divide:", averaged.item())
    dist.destroy_process_group()


if __name__ == "__main__":
    mp.spawn(worker, args=(2,), nprocs=2)
```

Output:

```text
gradients on each worker: [2.0, 4.0]
after all_reduce and divide: 3.0
```

### 6.2 Intermediate example

Compare training time for the same model with one worker and with two or more workers using the full script in section 7. Run it with --nproc_per_node=1 and then 2 and note the time per epoch. On a small model the speedup is small because communication costs as much as the maths. On a large model on GPUs it gets much closer to linear.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 3 paper describes training its largest model on up to 16 thousand H100 GPUs. It combined four kinds of parallelism. Tensor parallelism split layers inside a server. Pipeline parallelism split the stack of layers. Context parallelism split long sequences. Sharded data parallelism split the data across groups of GPUs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete DistributedDataParallel training script. It uses NCCL on GPUs and falls back to Gloo on CPUs so you can run it on a laptop. Save it as train_ddp.py and launch it with torchrun --nproc_per_node=2 train_ddp.py.

```python
import os

import torch
import torch.distributed as dist
import torch.nn as nn
from torch.nn.parallel import DistributedDataParallel as DDP
from torch.utils.data import DataLoader, DistributedSampler, TensorDataset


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
    x = torch.randn(1024, 10)
    y = x.sum(dim=1, keepdim=True)
    dataset = TensorDataset(x, y)
    sampler = DistributedSampler(dataset, num_replicas=world_size, rank=rank, shuffle=True)
    loader = DataLoader(dataset, batch_size=32, sampler=sampler)

    model = nn.Linear(10, 1).to(device)
    ddp_model = DDP(model, device_ids=[local_rank] if use_cuda else None)
    optimizer = torch.optim.SGD(ddp_model.parameters(), lr=0.05)
    loss_fn = nn.MSELoss()

    for epoch in range(3):
        sampler.set_epoch(epoch)
        for features, targets in loader:
            features, targets = features.to(device), targets.to(device)
            optimizer.zero_grad()
            loss = loss_fn(ddp_model(features), targets)
            loss.backward()
            optimizer.step()
        if rank == 0:
            print(f"epoch {epoch} loss {loss.item():.4f} rows per worker {len(sampler)}")

    if rank == 0:
        torch.save(ddp_model.module.state_dict(), "model.pt")
        print("saved model.pt from rank 0 of", world_size)
    dist.destroy_process_group()


if __name__ == "__main__":
    main()
```

Output with two CPU workers. Exact loss values can differ slightly on other hardware:

```text
epoch 0 loss 0.5269 rows per worker 512
epoch 1 loss 0.0154 rows per worker 512
epoch 2 loss 0.0007 rows per worker 512
saved model.pt from rank 0 of 2
```

### 7.2 Code explanation

- torchrun starts one process per worker and sets RANK WORLD_SIZE and LOCAL_RANK so init_process_group needs no extra arguments.
- The earlier version called init_process_group with NCCL and moved the model to cuda without a launcher or a device per rank so it could not run as shown.
- DistributedSampler gives each of the 2 workers a different 512 rows of the 1024 and set_epoch reshuffles them differently every epoch.
- DDP wraps the model and all-reduces gradients during loss.backward() so every worker steps with the same averaged gradient.
- Only rank 0 prints and saves. ddp_model.module is the original model so the saved state_dict has no DDP prefix.

### 7.3 Best coding practices

- Use DDP when the model fits on one GPU and FSDP or DeepSpeed ZeRO when it does not.
- Always use DistributedSampler and call set_epoch every epoch.
- Save checkpoints and write logs only from rank 0.
- Scale the learning rate with care when the global batch grows and add warm-up.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch Distributed with DDP FSDP and tensor parallel APIs built in.
- DeepSpeed from Microsoft with ZeRO sharding and pipeline parallelism.
- Megatron-LM from NVIDIA for tensor and pipeline parallel training of very large transformers.
- Hugging Face Accelerate which runs the same script on one GPU many GPUs or many machines with little code change.

### 8.2 Frameworks

Ray Train and PyTorch Lightning wrap these libraries with simpler APIs. Managed services such as SageMaker training jobs Vertex AI custom training and Azure ML run multi node jobs on rented clusters.

### 8.3 Tools

Slurm and Kubernetes schedule distributed jobs on clusters. nvidia-smi and the PyTorch profiler show whether GPUs are busy or waiting on communication. Setting NCCL_DEBUG=INFO prints details when NCCL fails to connect.

### 8.4 When to use each

Use DDP when the model fits on one GPU and you want more speed. Use FSDP or ZeRO when the model and optimizer states do not fit. Add tensor and pipeline parallelism only for very large models with billions of parameters across many nodes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables training models and datasets far beyond a single machine's capacity.
- Significantly reduces total training time by working in parallel.

### 9.2 Drawbacks

- Needs more infrastructure such as fast networks and a launcher or scheduler.
- Communication overhead limits the speedup especially across machines.
- Bugs such as hangs or ranks getting out of sync are harder to debug than single GPU bugs.

### 9.3 Trade-offs

Distributed training trades extra cost and complexity for speed and the ability to train models that would not fit otherwise. Doubling GPUs rarely halves training time so measure the actual speedup.

### 9.4 Common mistakes

- Forgetting DistributedSampler so every worker trains on the same data.
- Saving checkpoints from every rank at the same time and corrupting the file.
- Increasing the global batch size without adjusting the learning rate.
- Using model parallelism when DDP would do which adds complexity for no gain.

---

## 10. Best Practices

### 10.1 Industry standards

The usual approach is to start with DDP on one machine move to FSDP or ZeRO when memory runs out and only then add tensor and pipeline parallelism for very large models.

### 10.2 Optimization techniques

Use mixed precision to halve communication volume. Use gradient accumulation to cut how often gradients are synced. Keep the data loader fast with enough workers so GPUs never wait for data.

### 10.3 Performance recommendations

Measure throughput in samples per second as you add workers. Scaling efficiency is the measured speedup divided by the number of workers and values below about 0.7 suggest a communication or data loading bottleneck.

---

## 11. Real Company Usage

### 11.1 Google

Google's PaLM paper describes training a 540 billion parameter model on 6144 TPU v4 chips across two TPU pods using its Pathways system.

### 11.2 OpenAI

OpenAI's GPT-3 paper states that its models were trained on V100 GPUs on a high bandwidth cluster provided by Microsoft using model parallelism within each matrix multiply and across layers.

### 11.3 Meta

Meta's Llama 3 paper describes 4D parallelism combining tensor pipeline context and sharded data parallelism on clusters of up to 16 thousand H100 GPUs.

### 11.4 NVIDIA

NVIDIA's Megatron-LM papers introduced efficient tensor parallelism for transformers and the open source Megatron-LM library is widely used for large scale training.

### 11.5 Amazon

Amazon SageMaker offers distributed training libraries and SageMaker HyperPod which provides resilient clusters for training large models over many nodes.

### 11.6 Microsoft

Microsoft built DeepSpeed and its ZeRO optimizer which shards optimizer states gradients and parameters across GPUs. The ZeRO paper showed this lets far larger models be trained on the same hardware.

### 11.7 Production architecture

A typical large scale setup has a scheduler such as Slurm or Kubernetes launching torchrun on each node. Nodes are linked by InfiniBand. The job uses sharded data parallelism and often tensor parallelism inside each node and writes sharded checkpoints to shared storage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Set up a simple distributed data parallel training run across multiple processes and measure the speedup compared to single-process training.

### 12.2 Step-by-step implementation

1. Run the train_ddp.py script from section 7 with one worker and time three epochs.
2. Run it again with two and four workers and record the time.
3. Increase the model size such as hidden layers of 4096 units and repeat the timing.
4. Compute scaling efficiency for each setup and explain why the larger model scales better.

### 12.3 Production-ready approach

A production-ready approach picks the parallelism strategy from model size and memory needs. It uses torchrun or a cluster scheduler saves sharded checkpoints regularly so a failed node does not lose days of work and monitors GPU use on every node.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a training job that hangs because one rank skipped a collective call. This happens when only some ranks enter an if block or when ranks get different numbers of batches. Another is getting NCCL timeouts because one node cannot reach another over the network.

### 13.2 Debugging techniques

If a job hangs set NCCL_DEBUG=INFO and TORCH_DISTRIBUTED_DEBUG=DETAIL to see which collective is stuck. Test with two processes on one machine before going multi node. Make sure every rank runs the same number of steps.

### 13.3 Monitoring

Monitor throughput GPU use and memory on every node. One slow node holds back all the others because every step waits for the slowest worker.

### 13.4 Logging

Log the world size per worker batch size global batch size and parallelism strategy for each run so results can be reproduced.

### 13.5 Security

Training traffic between nodes is usually unencrypted for speed so keep clusters on a private network and restrict which machines can join the process group.

### 13.6 Cost optimization

Spot or preemptible GPUs cut cost a lot for long runs if checkpoints are saved often and the launcher can restart workers. torchrun supports elastic restarts for this.

---

## 14. Summary

### 14.1 Key takeaways

- Distributed training splits one training job across many workers that stay in sync every step.
- Data parallelism averages gradients with all-reduce while model and sharded parallelism split the model itself.
- Communication overhead and correct data sharding decide how much speedup you actually get.

### 14.2 Important points to remember

- DDP for models that fit on one GPU and FSDP or ZeRO for those that do not.
- Use DistributedSampler and save only from rank 0.
- The next lesson covers GPU training which explains how to use a single GPU efficiently.

### 14.3 Quick revision

Distributed training spreads one training job across many GPUs or machines by splitting the data or the model and syncing every step. The next lesson covers GPU training which shows how to make full use of each GPU in such a setup.

