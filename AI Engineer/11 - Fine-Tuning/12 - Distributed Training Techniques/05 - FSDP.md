# FSDP

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/fsdp

The previous lesson covered pipeline parallelism which splits a model into stages and keeps every stage busy with micro batches. This lesson covers FSDP or Fully Sharded Data Parallel. It keeps the simple programming model of data parallelism but shards the weights gradients and optimizer state across GPUs instead of copying them to every GPU.

![Model weights gradients and optimizer state sharded across GPUs with each GPU holding only a fraction of each](../images/fsdp/1785866052022-231872797.png)

*This is exactly what FSDP does: it shards a model's weights gradients and optimizer state across GPUs so no single GPU needs to hold the full amount of any of them.*

---

## 1. Introduction

### 1.1 What is it?

FSDP is PyTorch's implementation of fully sharded data parallel training. Like data parallelism every GPU runs the whole model on its own slice of the batch. Unlike plain data parallelism no GPU keeps a full copy of the model state. Each of N GPUs stores only 1/N of the parameters 1/N of the gradients and 1/N of the optimizer state. Just before a layer runs the GPUs all-gather that layer's full weights. After the layer has run the full copy is freed again.

The idea comes from the ZeRO paper by Microsoft in 2019. ZeRO stage 3 shards all three kinds of state. Meta's FairScale library built FSDP on top of it and it became part of PyTorch in version 1.11 in 2022. The current version called FSDP2 is used through torch.distributed.fsdp.fully_shard and shards every parameter as a DTensor.

### 1.2 Why does it exist?

Data parallelism from the first lesson of this module replicates everything. With mixed precision training and AdamW every parameter costs about 16 bytes: 4 for the fp32 weight 4 for the gradient and 8 for Adam's two moment estimates. A 7B model therefore needs about 112 GB per GPU before a single activation is stored. That does not fit even on an 80 GB GPU. Eight GPUs holding eight identical copies is a huge waste.

Model parallelism and pipeline parallelism from the earlier lessons solve this by splitting the model itself but they need changes to the model code and careful balancing. FSDP gets most of the memory saving with almost no change to the model. You wrap the layers and train as usual.

### 1.3 Why should you learn it?

FSDP is the default way to fine-tune or train models that do not fit on one GPU in the PyTorch ecosystem. Hugging Face Accelerate and Trainer TorchTitan and many fine-tuning tools use it underneath. Knowing how it works lets you estimate memory before renting GPUs choose a sharding strategy read its errors and save checkpoints correctly. The next lessons on DeepSpeed and ZeRO stages 1 2 and 3 describe the same ideas in DeepSpeed's terms.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Four friends in a Delhi hostel are preparing for the same exam from one big set of notes. Instead of each person photocopying the whole set each keeps one quarter. When the group studies a chapter the owner passes his pages around. Everyone reads it and the extra copies are returned. Each person needs only a quarter of the shelf space and the whole group still studies every chapter. FSDP treats the model's state the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Mumbai wants to fully fine-tune a 7B model on 8 A100 GPUs with 40 GB each. With data parallelism each GPU needs about 112 GB for weights gradients and AdamW state so the job cannot even start. With FSDP full sharding the same state takes about 14 GB per GPU. That leaves room for activations and a reasonable batch size on the hardware they already have.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data parallelism scales speed but not memory. Tensor and pipeline parallelism scale memory but need model changes and fast links for every layer. FSDP sits between them. It scales memory almost linearly with the number of GPUs while keeping each GPU's code the same as single GPU training.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sharding | Splitting a tensor into N pieces so that each GPU stores one piece |
| All-gather | A collective in which every GPU sends its shard and receives every other shard so all GPUs end up with the full tensor |
| Reduce-scatter | A collective that sums or averages tensors across GPUs and leaves each GPU with only its own shard of the result |
| FSDP unit | A module wrapped with fully_shard. Its parameters are gathered and freed together. Usually one transformer block |
| Reshard after forward | Freeing the gathered weights right after the forward pass of a unit and gathering them again for backward |
| HSDP | Hybrid sharding. Shard inside a node and replicate across nodes to keep most traffic on fast links |
| DTensor | PyTorch's distributed tensor type. In FSDP2 every parameter is a DTensor that knows which shard each rank holds |

### 3.2 Fundamental principles

Two collectives do all the work. Plain data parallelism averages gradients with one all-reduce. An all-reduce is the same as a reduce-scatter followed by an all-gather. FSDP splits it into those two halves and moves them to different places. It all-gathers weights just before they are needed and reduce-scatters gradients so each GPU keeps only the gradient shard for the parameters it owns. Each GPU then runs the optimizer step only on its own shard.

Per GPU model state falls from 16 bytes per parameter to 16 divided by N. The price is communication. Data parallelism moves about two times the model size per step. Full sharding moves about three times: one all-gather in forward one in backward and one reduce-scatter. With fast links much of this is hidden by prefetching the next unit's weights while the current unit computes.

![Data parallelism duplicating full model state on every GPU compared with FSDP sharding state and gathering it only when needed](../images/fsdp/1785866054161-292639415.png)

*This comparison is exactly why FSDP uses so much less memory per GPU than standard data parallelism for the same model.*

### 3.3 Important components

- Wrapping. You call fully_shard on each transformer block and then on the whole model. Each block becomes a unit that is gathered and freed as one piece.
- Prefetching. While one block computes FSDP starts the all-gather for the next block so communication overlaps compute.
- Mixed precision policy. Sharded master weights stay in fp32 while gathered weights are cast to bf16 for compute and gradients can be reduced in fp32.
- Sharded optimizer state. The optimizer sees only local shards so Adam's moments are automatically sharded too.
- Distributed checkpointing. Each rank saves its own shards through torch.distributed.checkpoint and they can be loaded on a different number of GPUs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At start up each GPU keeps only its 1/N shard of every parameter.
> - Forward: for each unit all-gather the full weights then compute then free the gathered weights.
> - Backward: for each unit in reverse all-gather the weights again then compute gradients then free the weights.
> - Reduce-scatter the gradients so each GPU holds the averaged gradient for its own shard only.
> - Each GPU runs the optimizer step on its own shard of weights and optimizer state.

### 4.2 Internal processing

The table below compares per GPU memory for model state only. It assumes fp32 master weights fp32 gradients and two fp32 AdamW moments for a 7B model. The middle row keeps full weights on every GPU and shards only gradients and optimizer state. That is FSDP's SHARD_GRAD_OP strategy in FSDP1 and is similar to ZeRO stage 2 which you will meet later in this module.

```python
def per_gpu_gb(params_billion, num_gpus, strategy):
    params = params_billion * 1e9
    weights, grads, optimizer = 4 * params, 4 * params, 8 * params
    if strategy == "DDP (no sharding)":
        total = weights + grads + optimizer
    elif strategy == "shard grads + optimizer":
        total = weights + (grads + optimizer) / num_gpus
    else:
        total = (weights + grads + optimizer) / num_gpus
    return total / 1e9

print(f"{'7B model, AdamW':<24}", " | ".join(f"{n:>2} GPUs  " for n in [2, 4, 8, 16]))
for strategy in ["DDP (no sharding)", "shard grads + optimizer", "FSDP full shard"]:
    row = [f"{per_gpu_gb(7, n, strategy):6.1f} GB" for n in [2, 4, 8, 16]]
    print(f"{strategy:<24}", " | ".join(row))


# Output:
# 7B model, AdamW           2 GPUs   |  4 GPUs   |  8 GPUs   | 16 GPUs  
# DDP (no sharding)         112.0 GB |  112.0 GB |  112.0 GB |  112.0 GB
# shard grads + optimizer    70.0 GB |   49.0 GB |   38.5 GB |   33.2 GB
# FSDP full shard            56.0 GB |   28.0 GB |   14.0 GB |    7.0 GB
```

Only full sharding keeps falling as you add GPUs because the 28 GB of full weights in the middle row never shrinks. Activations come on top of these numbers and are reduced separately with gradient checkpointing.

![Each GPU holding a shard gathering full weights temporarily computing forward and backward pass discarding full weights afterward](../images/fsdp/1785866055812-800404041.png)

*This flow is exactly how FSDP keeps memory usage low while still computing correct results by only briefly reconstructing full weights when necessary.*

### 4.3 Data flow

For a model wrapped per transformer block only one or two blocks are ever fully gathered at a time. Peak memory is roughly the sharded state plus the largest unit or two in bf16 plus activations. This is why wrapping granularity matters. Wrapping only the whole model gathers all weights at once and removes most of the saving. Wrapping every tiny layer adds too many small collectives.

The setting reshard_after_forward controls one more trade-off. When it is True the weights are freed after forward and gathered again in backward which uses the least memory. When it is False the gathered weights stay until backward which saves one all-gather per unit but uses more memory. In FSDP1 these two choices are called FULL_SHARD and SHARD_GRAD_OP.

![FSDP saving memory because no GPU holds all of weights gradients and optimizer state total memory divided across available GPUs](../images/fsdp/1785866057549-785809196.png)

*This is exactly why FSDP can train much larger models than standard data parallelism using the same number of GPUs.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Picture 8 GPUs in one node each running the same training loop on a different slice of the batch. Each transformer block is an FSDP unit. Fast NVLink connects the GPUs so the all-gathers and reduce-scatters overlap with compute. Across several nodes HSDP shards within each node and replicates across nodes. Only one gradient all-reduce then crosses the slower network between nodes.

![A large model trained across GPUs with FSDP sharding weights gradients and optimizer state memory load reduced larger models trainable](../images/fsdp/1785866059161-462481076.png)

*This end-to-end view is exactly how FSDP extends what data parallelism alone could achieve purely through smarter memory management.*

### 5.2 Component interaction

- It keeps the training loop of data parallelism from the first lesson of this module and adds sharding.
- It is often combined with tensor parallelism inside a node and sometimes pipeline parallelism across nodes. Large runs mix all of them on a multi dimensional device mesh.
- It works with bf16 and gradient checkpointing from the previous module to cut weights and activations together.
- The next lesson covers DeepSpeed whose ZeRO stages 1 2 and 3 shard optimizer state then gradients then weights. ZeRO-3 is the DeepSpeed equivalent of FSDP full sharding.

### 5.3 Scalability considerations

Model state per GPU shrinks with every GPU you add but communication per GPU stays about three times the model size per step. On one node with NVLink this overlaps well. Across nodes on slower Ethernet the all-gathers can dominate step time. HSDP fixes much of this. Very small per GPU batches also hurt because there is too little compute to hide the communication behind.

### 5.4 Where it fits in production

FSDP is a common choice for full fine-tuning of 7B to 70B models on one or a few nodes and for pretraining when combined with tensor and pipeline parallelism. For LoRA on a model that already fits on one GPU plain data parallelism is simpler and faster.

---

## 6. Examples

### 6.1 Beginner example

Before you write any distributed code work out the memory. The calculator in section 4.2 is the beginner example. Change the model size to your own and see how many GPUs you need for each strategy. Then add room for activations. A safe rule of thumb is to leave at least a quarter of each GPU for activations and temporary buffers.

### 6.2 Intermediate example

This script fine-tunes a Hugging Face model with FSDP2 on one node. Each decoder layer becomes its own unit. Compute runs in bf16 while sharded master weights stay in fp32. Gradients are reduced in fp32 for stability. It needs CUDA GPUs and is started with torchrun which launches one process per GPU.

```python
import os
import torch
import torch.distributed as dist
from torch.distributed.fsdp import fully_shard, MixedPrecisionPolicy
from transformers import AutoModelForCausalLM

def main():
    dist.init_process_group("nccl")
    local_rank = int(os.environ["LOCAL_RANK"])
    torch.cuda.set_device(local_rank)

    model = AutoModelForCausalLM.from_pretrained("Qwen/Qwen2.5-1.5B", dtype=torch.float32)
    mp_policy = MixedPrecisionPolicy(param_dtype=torch.bfloat16, reduce_dtype=torch.float32)
    for layer in model.model.layers:
        fully_shard(layer, mp_policy=mp_policy)
    fully_shard(model, mp_policy=mp_policy)

    optimizer = torch.optim.AdamW(model.parameters(), lr=2e-5)
    input_ids = torch.randint(0, model.config.vocab_size, (4, 512), device="cuda")
    for step in range(10):
        loss = model(input_ids=input_ids, labels=input_ids).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        if dist.get_rank() == 0:
            print(f"step {step} loss {loss.item():.3f}")
    dist.destroy_process_group()

if __name__ == "__main__":
    main()

# Launch on one machine with 8 GPUs:
# torchrun --nproc_per_node=8 train_fsdp.py
```

Every rank loads the full model on the CPU before sharding. That is fine for 1.5B but for 70B models you create the model on the meta device and load sharded weights instead. Hugging Face Accelerate and Trainer expose the same FSDP2 options through a config file so you can use them without writing this loop.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running a multi hour fine-tune on spot GPUs must survive interruptions. They save checkpoints with PyTorch Distributed Checkpoint. Every rank writes its own shards in parallel and the checkpoint can be resumed on a different number of GPUs.

```python
import torch.distributed.checkpoint as dcp
from torch.distributed.checkpoint.state_dict import get_state_dict, set_state_dict

def save_checkpoint(model, optimizer, path):
    model_state, optim_state = get_state_dict(model, optimizer)
    dcp.save({"model": model_state, "optim": optim_state}, checkpoint_id=path)

def load_checkpoint(model, optimizer, path):
    model_state, optim_state = get_state_dict(model, optimizer)
    state = {"model": model_state, "optim": optim_state}
    dcp.load(state, checkpoint_id=path)
    set_state_dict(model, optimizer, model_state_dict=state["model"], optim_state_dict=state["optim"])
```

Do not call model.state_dict() and torch.save on rank 0 for a large FSDP model. That gathers the full model onto one GPU or CPU and is slow or runs out of memory. Use DCP for training checkpoints and convert to a single Hugging Face file only once at the end.

---

## 7. Code Implementation

### 7.1 Complete implementation

This program runs real FSDP2 on 4 CPU processes with the gloo backend so you can try it on a laptop. It shards a small MLP trains 3 steps where each rank sees a quarter of the batch and checks that the result equals ordinary single process training on the whole batch.

```python
import copy
import os
import torch
import torch.distributed as dist
import torch.multiprocessing as mp
import torch.nn as nn
from torch.distributed.device_mesh import init_device_mesh
from torch.distributed.fsdp import fully_shard

def build_model():
    torch.manual_seed(0)
    return nn.Sequential(
        nn.Linear(32, 128), nn.GELU(),
        nn.Linear(128, 128), nn.GELU(),
        nn.Linear(128, 4),
    )

def worker(rank, world_size):
    os.environ["MASTER_ADDR"] = "127.0.0.1"
    os.environ["MASTER_PORT"] = "29541"
    dist.init_process_group("gloo", rank=rank, world_size=world_size)
    mesh = init_device_mesh("cpu", (world_size,))

    model = build_model()
    reference = copy.deepcopy(model)
    for layer in model:
        if isinstance(layer, nn.Linear):
            fully_shard(layer, mesh=mesh)
    fully_shard(model, mesh=mesh)

    optimizer = torch.optim.AdamW(model.parameters(), lr=1e-2)
    ref_optimizer = torch.optim.AdamW(reference.parameters(), lr=1e-2)

    torch.manual_seed(42)
    inputs, targets = torch.randn(16, 32), torch.randn(16, 4)
    local = slice(rank * 4, rank * 4 + 4)

    for step in range(3):
        loss = nn.functional.mse_loss(model(inputs[local]), targets[local])
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()

        ref_loss = nn.functional.mse_loss(reference(inputs), targets)
        ref_loss.backward()
        ref_optimizer.step()
        ref_optimizer.zero_grad()

    local_numel = sum(p.to_local().numel() for p in model.parameters())
    all_numel = [None] * world_size
    dist.all_gather_object(all_numel, local_numel)
    same = all(
        torch.allclose(p.full_tensor(), r, atol=1e-4)
        for p, r in zip(model.parameters(), reference.parameters())
    )
    if rank == 0:
        total = sum(p.numel() for p in reference.parameters())
        print(f"full model parameters: {total}")
        print(f"parameters stored on each rank: {all_numel}")
        print(f"weights match single process training after 3 steps: {same}")
    dist.destroy_process_group()

if __name__ == "__main__":
    mp.spawn(worker, args=(4,), nprocs=4)

# Output:
# full model parameters: 21252
# parameters stored on each rank: [5313, 5313, 5313, 5313]
# weights match single process training after 3 steps: True
```

### 7.2 Code explanation

- mp.spawn starts 4 processes. Each joins the same process group with the gloo backend. On GPUs you would use torchrun and nccl instead.
- init_device_mesh("cpu", (4,)) describes the 4 ranks. On GPUs you can leave out mesh and fully_shard builds a CUDA mesh for you.
- fully_shard is called on every Linear layer first and then on the whole model. The inner calls create the units and the outer call handles anything left over.
- Each rank stores 5,313 of the 21,252 parameters which is exactly a quarter. The optimizer state is sharded the same way because AdamW only sees local shards.
- Each rank computes the loss on its own 4 examples. FSDP averages gradients with reduce-scatter so the update equals training on all 16 examples together.
- full_tensor() all-gathers a parameter for checking. It is a collective so every rank must call it or the program hangs.

### 7.3 Best coding practices

- Use FSDP2 fully_shard for new code. The older FullyShardedDataParallel wrapper is still available but is being phased out.
- Wrap each transformer block and then the root model. Do not wrap only the root.
- Create the optimizer after calling fully_shard so it holds the sharded parameters.
- Use MixedPrecisionPolicy with bf16 param_dtype and fp32 reduce_dtype for stable large runs.
- Save checkpoints with torch.distributed.checkpoint rather than a full state dict on one rank.
- Make every collective call such as full_tensor() or a checkpoint save on all ranks never only inside if rank == 0.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch FSDP2 with fully_shard MixedPrecisionPolicy and CPUOffloadPolicy in torch.distributed.fsdp.
- PyTorch FSDP1 with FullyShardedDataParallel and the sharding strategies FULL_SHARD SHARD_GRAD_OP NO_SHARD and HYBRID_SHARD.
- torch.distributed.checkpoint for saving and loading sharded state.
- DeepSpeed ZeRO covered in the next lessons which offers the same sharding ideas with its own engine.
- JAX and XLA which express the same idea through sharding annotations on arrays.

### 8.2 Frameworks

Hugging Face Accelerate and the Trainer turn on FSDP through a config with options such as reshard_after_forward cpu_offload and the layer class to wrap. TorchTitan is PyTorch's reference project for pretraining with FSDP2 tensor parallelism and pipeline parallelism. Axolotl TRL and LLaMA-Factory expose FSDP through the same Accelerate configs. PyTorch Lightning has an FSDP strategy.

### 8.3 Tools

Use torch.cuda.max_memory_allocated() per rank to check the saving. The PyTorch profiler shows whether all-gather and reduce-scatter kernels overlap with compute. Set TORCH_NCCL_ASYNC_ERROR_HANDLING and a sensible timeout so a hung collective fails instead of blocking forever.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Model state fits on one GPU with room for activations | Plain data parallelism with DDP |
| Model state does not fit but one node of GPUs is enough | FSDP full sharding wrapped per transformer block |
| Several nodes with slower links between them | HSDP which shards inside each node and replicates across nodes |
| Hundreds of GPUs and very large models | FSDP combined with tensor and pipeline parallelism |
| Still out of GPU memory after full sharding | Add gradient checkpointing then CPU offloading |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Per GPU memory for weights gradients and optimizer state falls by a factor of N.
- The training loop and model code stay almost the same as single GPU training.
- Results match ordinary data parallel training because the math is unchanged.
- Sharded checkpoints save and load in parallel and can be resharded to a different GPU count.

### 9.2 Drawbacks

- Communication rises to about 1.5 times that of data parallelism per step.
- Performance depends heavily on interconnect speed and on wrapping granularity.
- Debugging is harder because a mismatch in collective calls between ranks causes hangs rather than clear errors.
- Some code that touches parameters directly such as weight tying or custom initialisation needs care with sharded DTensors.

### 9.3 Trade-offs

FSDP pays extra communication to divide memory. Keeping weights gathered between forward and backward or using HSDP gives some memory back for speed. Full sharding with CPU offload gives the most memory at the lowest speed. Pick the least sharding that fits because each step up costs throughput.

### 9.4 Common mistakes

- Wrapping only the root module so all weights are gathered at once and memory barely improves.
- Creating the optimizer before sharding so it points at the original full parameters.
- Saving with model.state_dict() on rank 0 and running out of memory at checkpoint time.
- Calling a collective only on rank 0 such as printing a full_tensor() which hangs the job.
- Running full sharding across nodes on slow Ethernet instead of HSDP.

---

## 10. Best Practices

### 10.1 Industry standards

Shard per transformer block with bf16 compute and fp32 reduction. Use distributed checkpoints and turn on activation checkpointing when activations are the remaining bottleneck. For multi node runs use a 2D mesh with HSDP or combine FSDP with tensor parallelism inside each node.

### 10.2 Optimization techniques

Let FSDP prefetch the next unit's weights so communication overlaps compute. Set reshard_after_forward to False for the last block or two whose weights are needed again almost immediately in backward. Increase the per GPU batch where memory allows so there is more compute to hide communication. Use FSDP's activation checkpointing support rather than a separate wrapper so it does not trigger extra all-gathers.

### 10.3 Performance recommendations

Measure tokens per second per GPU and model FLOPs utilisation. Compare full sharding reshard_after_forward False and HSDP on your cluster for 100 steps. Keep the configuration that gives the best throughput while still fitting in memory.

---

## 11. Real Company Usage

### 11.1 Google

Google's JAX and XLA use GSPMD sharding annotations. Fully sharding parameters and optimizer state across the data parallel axis is a standard pattern there with the same idea as FSDP.

### 11.2 Microsoft

Microsoft researchers introduced the ZeRO optimizer in 2019 and released it in DeepSpeed. ZeRO stage 3 is the design FSDP follows.

### 11.3 Meta

Meta built FSDP in FairScale moved it into PyTorch and later rewrote it as FSDP2. The Llama 3 paper describes fully sharded data parallelism as one of the four parallelism dimensions used to train the model.

### 11.4 Hugging Face

Accelerate and the Transformers Trainer let users switch on FSDP through a config file and the documentation includes FSDP guides for fine-tuning large models.

### 11.5 Amazon

AWS's SageMaker model parallelism library version 2 is built on PyTorch FSDP and adds its own options for hybrid sharding and tensor parallelism.

### 11.6 PyTorch TorchTitan

TorchTitan is PyTorch's open reference code for large scale LLM pretraining. It uses FSDP2 as the base layer and adds tensor pipeline and context parallelism on top.

### 11.7 Production architecture

A typical full fine-tune runs 8 GPUs per node launched with torchrun. Each decoder block is an FSDP unit with bf16 compute fp32 reduction and activation checkpointing. Distributed checkpoints go to shared storage every few hundred steps. At the end one job converts the final sharded checkpoint into a single Hugging Face model for serving.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a memory planner and a working FSDP training script. The planner tells you which strategy fits a given model on a given cluster. The script proves the choice on real hardware or on CPU processes.

### 12.2 Step-by-step implementation

1. Extend the calculator in section 4.2 with activation memory per token and a GPU size and print which strategy fits.
2. Take the script in section 7.1 and replace the MLP with a few nn.TransformerEncoderLayer blocks each wrapped with fully_shard.
3. Add a distributed checkpoint save after step 2 and a load on a fresh run to show training resumes from the same weights.
4. Run it with 2 and with 4 processes and confirm the parameter count per rank halves.
5. If you have GPUs move to torchrun with nccl and record peak memory per rank for DDP and FSDP.

### 12.3 Production-ready approach

Use Accelerate or TorchTitan configs rather than a hand written loop. Pin PyTorch and NCCL versions. Test resume from checkpoint before the long run starts. Log memory throughput and step time per rank from the first steps.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A job that hangs with no error usually means ranks called different collectives. One rank skipped a step or entered an if rank == 0 block that gathers. Out of memory at checkpoint time means a full state dict was gathered on one rank. Out of memory at the first step often means only the root was wrapped. Shape errors in custom code come from reading a sharded parameter as if it were the full tensor.

### 13.2 Debugging techniques

Reproduce problems on 2 CPU processes with gloo as in section 7.1. Set TORCH_DISTRIBUTED_DEBUG=DETAIL to log collective calls per rank. Print local shard shapes with p.to_local().shape. Lower the NCCL timeout so hangs turn into stack traces you can read.

### 13.3 Monitoring

Track peak memory step time and tokens per second for every rank. One rank that is much slower than the others points to a bad GPU or link. A step time that grows when you add nodes points to communication limits so try HSDP.

### 13.4 Logging

Log the FSDP version the mesh shape the wrapping policy reshard_after_forward the mixed precision policy and offload settings with every run. These settings change memory and speed more than most hyperparameters.

### 13.5 Security

Process group traffic is not encrypted or authenticated. Run training on a private network or VPC and never expose the rendezvous port MASTER_PORT to the internet. Sharded checkpoints contain the full model across their files so protect the storage bucket like the final weights.

### 13.6 Cost optimization

FSDP often lets a full fine-tune run on 40 GB GPUs instead of 80 GB ones or on one node instead of two. Compare total cost per run including the slowdown from communication. Sharded checkpoints also make spot instances practical because a resume loses only the steps since the last save.

---

## 14. Summary

### 14.1 Key takeaways

- FSDP is data parallel training where weights gradients and optimizer state are sharded across N GPUs.
- Weights are all-gathered per unit just in time and gradients are reduce-scattered so each GPU updates only its shard.
- Model state per GPU drops from about 16 bytes per parameter to 16 divided by N with AdamW.
- Communication is about 1.5 times that of plain data parallelism so fast links and good wrapping matter.

### 14.2 Important points to remember

- Use fully_shard per transformer block and then on the root and create the optimizer afterwards.
- Use bf16 compute fp32 reduction and distributed checkpoints.
- Use HSDP across nodes on slower networks.
- The next lesson covers DeepSpeed and its ZeRO stages which implement the same sharding ideas.

### 14.3 Quick revision

FSDP keeps the data parallel training loop but stores only 1/N of every parameter gradient and optimizer state on each GPU. It all-gathers each block's weights just before use and reduce-scatters gradients after backward. Memory falls almost linearly with GPU count at the cost of about 1.5 times the communication. The next lesson covers DeepSpeed and its ZeRO stages which implement the same sharding ideas.

