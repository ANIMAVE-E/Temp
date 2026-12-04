# ZeRO Stage 1

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/zero-1

The previous lesson covered DeepSpeed the PyTorch library that runs training through one engine and one JSON config. This lesson covers ZeRO stage 1 the first and lightest level of DeepSpeed's memory sharding. It splits only the optimizer state across GPUs and leaves weights and gradients as full copies on every GPU.

![Optimizer state only sharded across GPUs with weights and gradients still duplicated](../images/zero-1/1785868228393-721652199.png)

*This is exactly what ZeRO stage 1 does: it shards only the optimizer state across GPUs while weights and gradients remain duplicated everywhere.*

---

## 1. Introduction

### 1.1 What is it?

ZeRO stage 1 (also written ZeRO-1 or P_os in the ZeRO paper) is data parallel training where each GPU keeps the optimizer state for only one slice of the parameters. With 4 GPUs each GPU owns one quarter of the Adam momentum variance and fp32 master weights. Every GPU still holds the full bf16 weights and computes full gradients for its own mini batch exactly as in plain data parallelism.

### 1.2 Why does it exist?

With mixed precision Adam each parameter costs 2 bytes of weights 2 bytes of gradients and 12 bytes of optimizer state (fp32 master copy momentum and variance). So the optimizer state is 75 percent of the 16 bytes and is six times larger than the bf16 weights. Plain data parallelism stores those 12 bytes on every GPU even though each GPU computes the exact same update. ZeRO stage 1 removes that waste first because it is the biggest piece and because removing it adds no extra communication.

### 1.3 Why should you learn it?

ZeRO stage 1 is the safest ZeRO setting. It gives a large memory saving with the same communication volume as normal data parallelism so training speed barely changes. It is also the only ZeRO stage that works with DeepSpeed's own pipeline parallel engine which is why large pretraining runs such as BLOOM used it. Understanding it also makes stages 2 and 3 easy to follow because they apply the same idea to more pieces.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Four friends cook the same biryani in four kitchens from the same recipe. Each of them keeps a full notebook of spice notes and timings for every step which is a lot of paper. They decide that each friend keeps notes only for one quarter of the steps and they read out their part to the others after each attempt. Everyone still cooks the whole dish but the notebook pile is four times smaller. ZeRO stage 1 does this with optimizer state.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a 7B model on 8 A100 80 GB GPUs with plain data parallelism. Each GPU needs 7 x 16 = 112 GB of model state so the job cannot start. With ZeRO stage 1 each GPU holds 14 GB of weights plus 14 GB of gradients plus 84 / 8 = 10.5 GB of optimizer state which is 38.5 GB. That leaves room for activations and the team changes one line in the config.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The optimizer states lesson showed that Adam keeps two extra values per parameter and that mixed precision adds an fp32 master copy. ZeRO stage 1 is the first concrete method that stops every GPU from storing all of them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ZeRO | Zero Redundancy Optimizer. A family of stages that remove copies of training state across data parallel GPUs |
| ZeRO stage 1 (P_os) | Shards only the optimizer state. Weights and gradients stay fully copied |
| Optimizer state | For Adam the fp32 master weights momentum and variance. About 12 bytes per parameter |
| Shard | The slice of the flattened parameters that one GPU owns and updates |
| All-reduce or reduce-scatter | Collective operations that average gradients across GPUs. Reduce-scatter leaves each GPU with only its slice of the average |
| All-gather | Collective that sends each GPU's updated slice to every other GPU so all hold the full new weights |
| Data parallel degree (N) | The number of GPUs that share the shards. Optimizer memory per GPU is divided by N |

### 3.2 Fundamental principles

Memory per GPU under stage 1 is 2Ψ + 2Ψ + 12Ψ / N bytes where Ψ is the parameter count and N the number of GPUs. Plain data parallelism needs 16Ψ. The ZeRO paper uses a 7.5B model on 64 GPUs as its example: 120 GB per GPU drops to about 31.4 GB. Communication stays at 2Ψ per step: averaging the gradients plus gathering the updated weights costs the same as one all-reduce.

![Standard data parallelism duplicating optimizer state everywhere compared with ZeRO stage 1 sharding optimizer state across GPUs](../images/zero-1/1785868231960-912110355.png)

*This comparison is exactly the first simplest step ZeRO takes beyond standard data parallelism.*

### 3.3 Important components

- Flattened parameter buffer: DeepSpeed flattens all parameters into one long vector and cuts it into N equal slices with padding if needed.
- Per GPU optimizer: each GPU runs Adam only on its slice and so stores momentum variance and fp32 master weights only for that slice.
- Gradient averaging: after backward the gradients are averaged across GPUs and each GPU uses the averaged values for its own slice.
- All-gather of weights: after the step each GPU sends its updated slice so every GPU has the full new bf16 weights for the next forward pass.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each GPU runs forward and backward on its own mini batch with the full weights and gets full gradients.
> - Gradients are averaged across GPUs. Each GPU keeps the averaged gradient for its own slice.
> - Each GPU runs the Adam step only on its slice using its local fp32 master weights momentum and variance.
> - Each GPU casts its updated slice to bf16 and an all-gather shares it so every GPU has the full updated weights.

### 4.2 Internal processing

The update is mathematically the same as plain data parallel Adam because Adam works element by element. The momentum and variance for one parameter only depend on that parameter's gradient. So it does not matter which GPU stores them as long as exactly one GPU updates each parameter and then shares the result. The code in section 7 checks this and gets the same final weights both ways.

![Each GPU computing full gradients optimizer state split with each GPU updating its shard weight shards shared back to all GPUs](../images/zero-1/1785868234563-917759864.png)

*This flow is exactly how ZeRO stage 1 achieves memory savings while still producing a fully synchronized model across all GPUs.*

### 4.3 Data flow

Per step the data moves as gradients out to be averaged and updated weight slices back in. Optimizer state never moves at all. Weights and gradients are still fully copied during forward and backward so stage 1 does not help if activations or the full gradient buffer are what overflow memory.

![ZeRO stage 1 saving memory on optimizer state often the largest consumer while weights and gradients remain fully duplicated](../images/zero-1/1785868236434-893951285.png)

*This is exactly the scope of ZeRO stage 1's memory savings targeted specifically and only at optimizer state.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each data parallel GPU holds the full model and full gradients and one Nth of the optimizer state. One averaging step and one all-gather per optimizer step keep every GPU in sync.

![Data parallel training with ZeRO stage 1 sharding optimizer state meaningful memory savings with minimal complexity good first step](../images/zero-1/1785868238184-504635401.png)

*This end-to-end view is exactly why ZeRO stage 1 is often the recommended starting point before considering more aggressive sharding stages.*

### 5.2 Component interaction

- The next lesson covers ZeRO stage 2 which also shards gradients.
- DeepSpeed from the previous lesson turns this stage on with "zero_optimization": {"stage": 1}.
- Optimizer states from the Optimizers module are the exact memory this stage divides by N.
- Pipeline parallelism from this module combines with stage 1 in DeepSpeed while stages 2 and 3 are not supported by its pipeline engine.

### 5.3 Scalability considerations

Only the 12Ψ part shrinks with more GPUs. The 4Ψ for weights and gradients stays fixed. For a 7B model that floor is 28 GB per GPU no matter how many GPUs you add. Once optimizer state is small the next limit is gradients which is what stage 2 fixes.

### 5.4 Where it fits in production

Stage 1 is common in large pretraining where it is combined with tensor and pipeline parallelism and in fine-tuning jobs where the model already almost fits. It is a sensible default when you want memory savings with no change in speed.

---

## 6. Examples

### 6.1 Beginner example

Train a model with PyTorch's built in ZeroRedundancyOptimizer which is a ZeRO stage 1 style optimizer. Wrap the model in DDP as usual and swap the optimizer. Start it with torchrun --nproc_per_node 4 train.py.

```python
import os

import torch
import torch.distributed as dist
from torch.distributed.optim import ZeroRedundancyOptimizer
from torch.nn.parallel import DistributedDataParallel as DDP

dist.init_process_group("nccl")
local_rank = int(os.environ["LOCAL_RANK"])
torch.cuda.set_device(local_rank)

model = DDP(torch.nn.Linear(4096, 4096).cuda(), device_ids=[local_rank])
optimizer = ZeroRedundancyOptimizer(
    model.parameters(),
    optimizer_class=torch.optim.AdamW,
    lr=1e-4,
)

for step in range(10):
    x = torch.randn(32, 4096, device="cuda")
    loss = model(x).pow(2).mean()
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()

dist.destroy_process_group()
```

### 6.2 Intermediate example

Fine-tune a 7B model on 8 GPUs with DeepSpeed and this config. Compare peak memory with stage 0 and use the freed memory for a larger micro batch.

```json
{
  "train_micro_batch_size_per_gpu": 4,
  "gradient_accumulation_steps": 8,
  "bf16": {"enabled": true},
  "optimizer": {"type": "AdamW", "params": {"lr": 2e-5}},
  "zero_optimization": {"stage": 1}
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> BigScience trained the 176B BLOOM model on 384 A100 GPUs using Megatron-DeepSpeed with ZeRO stage 1 together with tensor parallelism and pipeline parallelism. Stage 1 was chosen because it adds no communication over data parallelism and works with pipeline parallelism.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable script simulates 4 GPUs in one process. It trains the same small model with plain data parallel Adam and with ZeRO stage 1 style sharded Adam and compares the final weights and the optimizer state each GPU stores.

```python
import torch

torch.manual_seed(0)
NUM_GPUS = 4
X = torch.randn(64, 31)
Y = torch.randn(64, 1)


def loss_fn(w, x, y):
    prediction = x @ w[:31].unsqueeze(1) + w[31]
    return ((prediction - y) ** 2).mean()


def averaged_gradient(w):
    grads = []
    for x, y in zip(X.chunk(NUM_GPUS), Y.chunk(NUM_GPUS)):
        w_local = w.detach().clone().requires_grad_(True)
        loss_fn(w_local, x, y).backward()
        grads.append(w_local.grad)
    return torch.stack(grads).mean(dim=0)


def plain_data_parallel(w0, steps):
    w = torch.nn.Parameter(w0.clone())
    opt = torch.optim.Adam([w], lr=0.1)
    for _ in range(steps):
        w.grad = averaged_gradient(w)
        opt.step()
    return w.detach(), [opt] * NUM_GPUS


def zero_stage_1(w0, steps):
    shards = [torch.nn.Parameter(s.clone()) for s in w0.chunk(NUM_GPUS)]
    opts = [torch.optim.Adam([s], lr=0.1) for s in shards]
    for _ in range(steps):
        full_w = torch.cat([s.detach() for s in shards])
        grad = averaged_gradient(full_w)
        for shard, opt, g in zip(shards, opts, grad.chunk(NUM_GPUS)):
            shard.grad = g.clone()
            opt.step()
    return torch.cat([s.detach() for s in shards]), opts


def adam_state_values(opt):
    return sum(
        v.numel()
        for state in opt.state.values()
        for v in state.values()
        if torch.is_tensor(v) and v.dim() > 0
    )


if __name__ == "__main__":
    w0 = torch.zeros(32)
    w_dp, dp_opts = plain_data_parallel(w0, steps=20)
    w_z1, z1_opts = zero_stage_1(w0, steps=20)
    print("Max difference in final weights:", (w_dp - w_z1).abs().max().item())
    print("Adam state values per GPU (plain DP):", [adam_state_values(o) for o in dp_opts])
    print("Adam state values per GPU (ZeRO-1):  ", [adam_state_values(o) for o in z1_opts])
    print("Weight values per GPU (both):", w0.numel())
```

Output:

```text
Max difference in final weights: 0.0
Adam state values per GPU (plain DP): [64, 64, 64, 64]
Adam state values per GPU (ZeRO-1):   [16, 16, 16, 16]
Weight values per GPU (both): 32
```

### 7.2 Code explanation

- averaged_gradient splits the data into 4 parts like 4 GPUs and averages their gradients which is what the gradient all-reduce does.
- plain_data_parallel runs one Adam over all 32 values. Every GPU would hold this same optimizer so each stores 64 state values (momentum and variance for 32 weights).
- zero_stage_1 cuts the 32 weights into 4 slices of 8. Each simulated GPU runs its own Adam on its slice so it stores only 16 state values.
- torch.cat over the slices plays the role of the all-gather that rebuilds the full weights for the next step.
- The final weights match exactly because Adam updates each element independently.

### 7.3 Best coding practices

- Turn on stage 1 through the DeepSpeed config or use ZeroRedundancyOptimizer rather than writing sharding code yourself.
- Save checkpoints with the framework's own function because each GPU holds a different part of the optimizer state.
- Keep the number of GPUs in mind when resuming since sharded optimizer state is tied to the data parallel layout unless you use universal checkpoints or conversion scripts.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepSpeed: "zero_optimization": {"stage": 1} in the config.
- PyTorch: torch.distributed.optim.ZeroRedundancyOptimizer wraps any optimizer class and shards its state across the DDP group.
- Hugging Face Trainer and Accelerate: pass a DeepSpeed config with stage 1.
- Megatron-LM: its distributed optimizer option shards optimizer state across data parallel ranks in the same spirit.

### 8.2 Frameworks

Training frameworks expose stage 1 as a single setting so the training loop does not change. With the Hugging Face Trainer you point the deepspeed argument at a config with stage 1. With plain PyTorch you replace the optimizer with ZeroRedundancyOptimizer.

### 8.3 Tools

torch.cuda.max_memory_allocated and torch.cuda.memory_summary show the saving per GPU. DeepSpeed's see_memory_usage helper prints memory at chosen points of the step so you can see the optimizer state shrink.

### 8.4 When to use each

Use stage 1 when optimizer state is the main memory problem and you want no slowdown or when you also use DeepSpeed pipeline parallelism. Move to stage 2 if the full gradient buffer is still too large and to stage 3 when even the weights do not fit.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Optimizer memory per GPU drops by a factor of N with no extra communication.
- The math is identical to plain data parallel Adam so results do not change.
- It is a one line config change and works with pipeline parallelism.

### 9.2 Drawbacks

- Weights and gradients are still fully copied so 4 bytes per parameter remain on every GPU.
- For very large models the weights and gradients alone exceed GPU memory and stage 1 is not enough.
- Checkpoints contain sharded optimizer state which makes resuming on a different GPU count harder.

### 9.3 Trade-offs

Stage 1 gives the smallest saving of the three stages but costs nothing in speed. Stages 2 and 3 save more and stage 3 adds communication so stage 1 is the right choice whenever its memory saving is enough.

### 9.4 Common mistakes

- Expecting stage 1 to fix out of memory errors caused by activations. Use gradient checkpointing or a smaller micro batch for that.
- Expecting the saving to grow forever with more GPUs. The 4Ψ floor for weights and gradients stays.
- Calling optimizer.state_dict() on one rank and assuming it is complete. Each rank only has its own shard.

---

## 10. Best Practices

### 10.1 Industry standards

A common pattern is to start at stage 1 for fine-tuning and pretraining jobs and move to a higher stage only when memory profiling shows it is needed.

### 10.2 Optimization techniques

Use the memory freed by stage 1 for a larger micro batch since larger batches use the GPU better. Combine with gradient checkpointing if activations are the next limit.

### 10.3 Performance recommendations

Use bf16 mixed precision together with stage 1 and keep the gradient averaging overlapped with the backward pass (overlap_comm in DeepSpeed or DDP buckets in PyTorch).

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft's ZeRO paper (2019) introduced the three stages and showed that optimizer state partitioning alone cuts memory about 4x for large data parallel groups.

### 11.2 BigScience

BLOOM 176B was trained with ZeRO stage 1 plus tensor and pipeline parallelism in Megatron-DeepSpeed. Its configs are public.

### 11.3 Meta and PyTorch

PyTorch maintained by Meta and the community ships ZeroRedundancyOptimizer as its native stage 1 style optimizer for DDP training.

### 11.4 NVIDIA

NVIDIA's Megatron-LM offers a distributed optimizer that shards optimizer state across data parallel ranks which applies the same idea in NVIDIA's training stack.

### 11.5 Hugging Face

The Hugging Face Trainer and Accelerate accept DeepSpeed configs with stage 1 and their docs include stage 1 examples.

### 11.6 Fine-tuning tools

Axolotl ships a ready zero1.json config that many people use to fine-tune open models across several GPUs.

### 11.7 Production architecture

A typical pipeline starts at stage 1 with bf16. It measures peak memory on a short run. It moves to stage 2 or 3 only if the job does not fit with a reasonable micro batch.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the section 7 simulation into a memory calculator that compares plain data parallelism and stage 1 for a real model size and GPU count.

### 12.2 Step-by-step implementation

1. Run the section 7 script and change NUM_GPUS to 2 and 8 to confirm the state per GPU divides by N.
2. Write a function that returns 16Ψ for plain data parallelism and 4Ψ + 12Ψ / N for stage 1.
3. Print a table for 1B 7B and 13B models on 2 4 8 and 16 GPUs.
4. Mark which combinations fit in 40 GB and 80 GB GPUs after leaving 20 percent for activations.

### 12.3 Production-ready approach

In production put the stage 1 setting in a versioned config and confirm the saving with a short profiled run on the real hardware before the full job.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The usual surprise is an out of memory error that remains after turning on stage 1. This happens because activations or the full gradient buffer are the real problem. Another bug is loading a stage 1 checkpoint on a different number of GPUs without converting it.

### 13.2 Debugging techniques

Print memory after the forward pass after backward and after the optimizer step. If memory peaks during backward the cause is activations or gradients and stage 1 will not help.

### 13.3 Monitoring

Watch peak memory per GPU and step time. Step time should stay almost the same as plain data parallelism. If it does not check the gradient communication settings.

### 13.4 Logging

Log the ZeRO stage the data parallel size and the micro batch with every run since all three affect memory and results.

### 13.5 Security

Sharded checkpoints are split across many files. Store them with the same access control as the final model weights since together they contain the full model.

### 13.6 Cost optimization

Stage 1 can let a job fit on 8 GPUs instead of 16 or on 40 GB cards instead of 80 GB with no slowdown which makes it a cheap first change.

---

## 14. Summary

### 14.1 Key takeaways

- ZeRO stage 1 shards only the optimizer state across data parallel GPUs.
- Memory per GPU is 4Ψ + 12Ψ / N bytes instead of 16Ψ for mixed precision Adam.
- Communication is the same as plain data parallelism and the results are identical.

### 14.2 Important points to remember

- Weights and gradients stay fully copied so they set a floor on memory.
- PyTorch's ZeroRedundancyOptimizer gives the same idea without DeepSpeed.
- The next lesson covers ZeRO stage 2 which also shards gradients across GPUs.

### 14.3 Quick revision

ZeRO stage 1 lets each GPU keep Adam's state for only its own slice of the parameters while weights and gradients stay fully copied. Memory falls from 16Ψ to 4Ψ + 12Ψ / N bytes with no extra communication. The next lesson covers ZeRO stage 2 which also shards gradients across GPUs.

