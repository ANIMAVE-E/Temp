# ZeRO Stage 2

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/zero-2

The previous lesson covered ZeRO stage 1 which shards only the optimizer state. This lesson covers ZeRO stage 2 which also shards the gradients across GPUs. After stage 2 only the model weights are still fully copied on every GPU.

![Optimizer state and gradients both sharded across GPUs with only weights still duplicated](../images/zero-2/1785868328187-57980390.png)

*This is exactly what ZeRO stage 2 does: it shards both optimizer state and gradients across GPUs leaving only the model weights themselves duplicated.*

---

## 1. Introduction

### 1.1 What is it?

ZeRO stage 2 (P_os+g in the ZeRO paper) keeps everything from stage 1 and adds one change. After the backward pass each GPU keeps the averaged gradients only for the slice of parameters it owns. The gradients for the other slices are sent to their owners and then freed. Every GPU still holds the full bf16 weights for the forward and backward pass.

### 1.2 Why does it exist?

Under stage 1 every GPU still keeps a full gradient buffer of 2 bytes per parameter. That buffer is pointless after averaging because each GPU only updates its own slice. For a 7B model it is 14 GB per GPU. Stage 2 removes it with almost no extra cost because the gradient reduce-scatter it needs moves the same amount of data as the all-reduce that plain data parallelism already runs.

### 1.3 Why should you learn it?

Stage 2 is the most widely used ZeRO setting for fine-tuning. It saves most of the memory that stage 3 would save for mid sized models and keeps the speed of plain data parallelism. It is also the stage that ZeRO-Offload was first built on which lets a single GPU fine-tune much larger models by moving the optimizer to CPU.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> In the biryani kitchens from the last lesson each friend already keeps notes for only a quarter of the steps. But each friend still writes down everyone's tasting feedback for every step before passing it on. In stage 2 each friend only writes down the feedback for their own quarter. Feedback for other steps goes straight to the friend who owns them. Less paper and nothing extra to say aloud.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a 13B model on 8 A100 80 GB GPUs. With stage 1 each GPU needs 26 GB of weights plus 26 GB of gradients plus 156 / 8 = 19.5 GB of optimizer state which is 71.5 GB. Activations do not fit in the last 8.5 GB. With stage 2 gradients drop to 26 / 8 = 3.25 GB so the total is about 48.75 GB. That leaves around 30 GB for activations at the same speed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> ZeRO stage 1 from the previous lesson removed copies of optimizer state but left a full 2 bytes per parameter gradient buffer on every GPU. Stage 2 removes that copy too. Only the weights remain which is the job of stage 3 in the next lesson.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ZeRO stage 2 (P_os+g) | Shards optimizer state and gradients across data parallel GPUs. Weights stay fully copied |
| Reduce-scatter | A collective that averages tensors across GPUs and leaves each GPU with only its own slice of the result |
| Gradient shard | The averaged gradients for the slice of parameters one GPU owns |
| Bucket | A group of gradients that is reduced together. reduce_bucket_size sets its size in elements |
| overlap_comm | DeepSpeed option that runs gradient reduction while the backward pass is still computing later layers |
| contiguous_gradients | DeepSpeed option that copies each gradient shard into one contiguous buffer to avoid memory fragmentation |
| ZeRO-Offload | Moves the sharded optimizer state and optimizer step to CPU RAM. Introduced on top of stage 2 |

### 3.2 Fundamental principles

Memory per GPU under stage 2 is 2Ψ + (2Ψ + 12Ψ) / N bytes. Only the bf16 weights are not divided. In the ZeRO paper example of a 7.5B model on 64 GPUs this is about 16.6 GB per GPU compared with 31.4 GB for stage 1 and 120 GB for plain data parallelism. The communication volume per step is still 2Ψ: one reduce-scatter of gradients plus one all-gather of updated weights.

![ZeRO stage 1 sharding only optimizer state compared with ZeRO stage 2 sharding optimizer state and gradients](../images/zero-2/1785868330030-824955022.png)

*This comparison is exactly the incremental step stage 2 takes beyond stage 1 targeting an additional source of duplicated memory.*

### 3.3 Important components

- Gradient hooks: during backward DeepSpeed collects finished gradients into buckets as each layer completes.
- Reduce-scatter per bucket: each full bucket is averaged across GPUs and each GPU keeps only its own part. The rest is freed straight away.
- Sharded optimizer from stage 1: each GPU updates only its slice using its own gradient shard.
- All-gather of weights: updated slices are shared so every GPU has the full weights for the next step.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each GPU runs forward and backward on its own mini batch with the full weights.
> - As each layer's gradients are ready they go into a bucket. A full bucket is reduce-scattered so each GPU keeps the averaged gradients for its own slice only.
> - Gradients that belong to other GPUs are freed so a full gradient buffer never builds up.
> - Each GPU runs the optimizer step on its slice.
> - An all-gather shares the updated weight slices so every GPU has the full model again.

### 4.2 Internal processing

Because reduction happens bucket by bucket during backward a GPU never needs to hold all gradients at once. With overlap_comm the reduce-scatter for the last layers runs while the earlier layers are still computing their gradients so the network time is mostly hidden. The final update is exactly the same as stage 1 and as plain data parallelism. The code in section 7 checks this.

![Each GPU computing local gradients gradients reduced and sharded each GPU updating its shard weight shards synced](../images/zero-2/1785868331737-736962602.png)

*This flow is exactly how ZeRO stage 2 extends stage 1's sharding to include gradients while still keeping the model correctly synchronized.*

### 4.3 Data flow

One detail matters with gradient accumulation. DeepSpeed's stage 1 can add up gradients locally over many micro batches and reduce once per optimizer step. Stage 2 reduce-scatters after every micro batch so it can keep only the shard. With many accumulation steps stage 2 therefore sends more data than stage 1. This is one reason large pretraining runs with heavy accumulation stay on stage 1.

![Additional savings from gradient memory no longer being fully duplicated freeing meaningful extra memory for larger models](../images/zero-2/1785868333634-607864494.png)

*This is exactly the extra headroom stage 2 provides beyond stage 1 alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each data parallel GPU holds the full weights one Nth of the gradients and one Nth of the optimizer state. Reduce-scatter during backward and all-gather after the step keep everything in sync.

![Data parallel training with ZeRO stage 2 sharding optimizer state and gradients only weights duplicated greater memory savings than stage 1](../images/zero-2/1785868335074-88261985.png)

*This end-to-end view is exactly how stage 2 builds incrementally on stage 1 targeting an additional major source of memory duplication.*

### 5.2 Component interaction

- The next lesson covers ZeRO stage 3 which also shards the model weights.
- ZeRO stage 1 from the previous lesson is the base this stage extends.
- DeepSpeed from earlier in this module turns it on with "zero_optimization": {"stage": 2}.
- Gradient checkpointing from the Training Infrastructure module is the usual partner since stage 2 does not reduce activation memory.

### 5.3 Scalability considerations

The 2Ψ for weights is the floor that does not shrink with more GPUs. For a 7B model that is 14 GB and for a 70B model it is 140 GB which no single GPU can hold. So stage 2 works for models whose bf16 weights fit on one GPU with room to spare. Beyond that you need stage 3 or tensor parallelism.

### 5.4 Where it fits in production

Stage 2 is the default in many fine-tuning recipes for 1B to 13B models on a single 8 GPU node. With CPU offload of the optimizer it also lets one or two GPUs fully fine-tune models that would otherwise need a full node.

---

## 6. Examples

### 6.1 Beginner example

Run the same fine-tuning job with stage 1 and stage 2 configs and compare peak memory. This is a typical stage 2 config.

```json
{
  "train_micro_batch_size_per_gpu": 4,
  "gradient_accumulation_steps": 4,
  "bf16": {"enabled": true},
  "optimizer": {"type": "AdamW", "params": {"lr": 2e-5}},
  "zero_optimization": {
    "stage": 2,
    "overlap_comm": true,
    "contiguous_gradients": true,
    "reduce_scatter": true,
    "reduce_bucket_size": 500000000,
    "allgather_bucket_size": 500000000
  }
}
```

The bucket sizes are counted in elements. Bigger buckets mean fewer and larger messages which is faster on good networks but each bucket needs temporary memory. 5e8 elements is the value in DeepSpeed's own examples. Lower it to 2e8 if you are short on memory.

### 6.2 Intermediate example

Fully fine-tune a 7B model on 2 GPUs of 48 GB with stage 2 plus CPU offload of the optimizer. Each GPU keeps 14 GB of weights and 7 GB of gradients and the 84 GB of Adam state lives in CPU RAM. The step is slower because the optimizer runs on CPU but the job fits.

```json
{
  "train_micro_batch_size_per_gpu": 2,
  "gradient_accumulation_steps": 8,
  "bf16": {"enabled": true},
  "optimizer": {"type": "AdamW", "params": {"lr": 2e-5}},
  "zero_optimization": {
    "stage": 2,
    "overlap_comm": true,
    "contiguous_gradients": true,
    "offload_optimizer": {"device": "cpu", "pin_memory": true}
  }
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The ZeRO-Offload paper from Microsoft (2021) built on stage 2 and showed training of models with over 13 billion parameters on a single NVIDIA V100 GPU by keeping the optimizer state and update on the CPU. This is the same offload_optimizer setting shown in the intermediate example.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable script simulates 4 GPUs in one process. It runs stage 1 style training (all-reduce then use own slice) and stage 2 style training (reduce-scatter) and compares the result and the gradient memory each GPU keeps.

```python
import torch

torch.manual_seed(0)
NUM_GPUS = 4
X = torch.randn(64, 31)
Y = torch.randn(64, 1)


def loss_fn(w, x, y):
    prediction = x @ w[:31].unsqueeze(1) + w[31]
    return ((prediction - y) ** 2).mean()


def local_gradients(w):
    grads = []
    for x, y in zip(X.chunk(NUM_GPUS), Y.chunk(NUM_GPUS)):
        w_local = w.detach().clone().requires_grad_(True)
        loss_fn(w_local, x, y).backward()
        grads.append(w_local.grad)
    return grads


def all_reduce(grads):
    average = torch.stack(grads).mean(dim=0)
    return [average.clone() for _ in grads]


def reduce_scatter(grads):
    average = torch.stack(grads).mean(dim=0)
    return [piece.clone() for piece in average.chunk(len(grads))]


def train(stage, w0, steps):
    shards = [torch.nn.Parameter(s.clone()) for s in w0.chunk(NUM_GPUS)]
    opts = [torch.optim.Adam([s], lr=0.1) for s in shards]
    grad_values_kept = 0
    for _ in range(steps):
        full_w = torch.cat([s.detach() for s in shards])
        grads = local_gradients(full_w)
        if stage == 1:
            reduced = all_reduce(grads)
            grad_values_kept = reduced[0].numel()
            my_slices = [g.chunk(NUM_GPUS)[rank] for rank, g in enumerate(reduced)]
        else:
            my_slices = reduce_scatter(grads)
            grad_values_kept = my_slices[0].numel()
        for shard, opt, g in zip(shards, opts, my_slices):
            shard.grad = g
            opt.step()
    return torch.cat([s.detach() for s in shards]), grad_values_kept


if __name__ == "__main__":
    w0 = torch.zeros(32)
    w_stage1, kept1 = train(stage=1, w0=w0, steps=20)
    w_stage2, kept2 = train(stage=2, w0=w0, steps=20)
    print("Max difference in final weights:", (w_stage1 - w_stage2).abs().max().item())
    print("Reduced gradient values kept per GPU (stage 1):", kept1)
    print("Reduced gradient values kept per GPU (stage 2):", kept2)
```

Output:

```text
Max difference in final weights: 0.0
Reduced gradient values kept per GPU (stage 1): 32
Reduced gradient values kept per GPU (stage 2): 8
```

### 7.2 Code explanation

- local_gradients gives each simulated GPU its own quarter of the data and its own full gradient as in data parallelism.
- all_reduce returns the full averaged gradient to every GPU which is what stage 1 keeps.
- reduce_scatter returns only the averaged slice each GPU owns which is what stage 2 keeps.
- Both runs end with the same weights because the optimizer sees the same averaged values for each slice.
- Real DeepSpeed does the reduce-scatter in buckets during backward so even the local full gradient is never held all at once.

### 7.3 Best coding practices

- Turn on stage 2 through the DeepSpeed config rather than writing your own hooks.
- Keep overlap_comm and contiguous_gradients on. They are the usual stage 2 settings.
- Tune reduce_bucket_size down if you see memory spikes during backward.
- Use engine.backward so DeepSpeed's gradient hooks run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepSpeed: "zero_optimization": {"stage": 2} plus optional offload_optimizer.
- Hugging Face Trainer and Accelerate: accept stage 2 configs and fill auto values.
- PyTorch FSDP: the SHARD_GRAD_OP sharding strategy (or reshard_after_forward=False in FSDP2) keeps parameters gathered between forward and backward which behaves much like stage 2.
- Axolotl and LLaMA-Factory: ship ready zero2 config files.

### 8.2 Frameworks

In the Hugging Face Trainer you only point deepspeed at a stage 2 file. The training loop does not change. For FSDP users the closest equivalent is the SHARD_GRAD_OP strategy.

### 8.3 Tools

Use torch.cuda.max_memory_allocated to compare stage 1 and stage 2 runs. DeepSpeed's wall_clock_breakdown option shows how long backward and step take so you can see whether communication is hidden by overlap_comm.

### 8.4 When to use each

Use stage 2 when the bf16 weights fit on one GPU but full gradients and optimizer state do not. Add CPU optimizer offload when you have few GPUs and plenty of CPU RAM. Use stage 3 when even the weights do not fit.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gradients and optimizer state both shrink by N while speed stays close to plain data parallelism.
- Works with CPU optimizer offload for small GPU counts.
- No change to model code. Weights are full on every GPU so custom layers behave normally.

### 9.2 Drawbacks

- Weights stay fully copied so very large models still do not fit.
- With many gradient accumulation steps it communicates more than stage 1.
- DeepSpeed's pipeline parallel engine does not support it.
- Bucket buffers add temporary memory and need tuning on tight GPUs.

### 9.3 Trade-offs

Stage 2 gives a much bigger saving than stage 1 for the same communication per optimizer step. The costs are extra communication when accumulating gradients over many micro batches and losing pipeline parallel support.

### 9.4 Common mistakes

- Jumping to stage 3 when stage 2 already fits so the job runs slower for no reason.
- Using stage 2 with very high gradient_accumulation_steps on a slow network and blaming the GPUs for low throughput.
- Setting reduce_bucket_size too high on small GPUs and getting out of memory errors during backward.
- Expecting stage 2 to fix activation memory problems.

---

## 10. Best Practices

### 10.1 Industry standards

Many fine-tuning templates for models up to about 13B on one node use stage 2 with bf16 overlap_comm and contiguous_gradients turned on.

### 10.2 Optimization techniques

Turn on gradient checkpointing to free activation memory and use the space for a larger micro batch. A larger micro batch also means fewer accumulation steps and so less stage 2 communication.

### 10.3 Performance recommendations

Compare tokens per second for stage 1 and stage 2 on 20 to 50 steps. If stage 2 is clearly slower and stage 1 fits keep stage 1.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft's ZeRO paper defined stage 2 and its ZeRO-Offload work (2021) built on it to train 13B parameter models on a single V100 GPU.

### 11.2 Hugging Face

The Hugging Face DeepSpeed integration docs give a full stage 2 config template with auto values that many fine-tuning projects copy.

### 11.3 Meta and PyTorch

PyTorch FSDP offers a SHARD_GRAD_OP strategy that shards gradients and optimizer state while keeping parameters gathered during the step which is close to ZeRO stage 2.

### 11.4 Fine-tuning tools

Axolotl and LLaMA-Factory ship zero2 configs and their docs suggest stage 2 for multi GPU full fine-tuning of small and mid sized models.

### 11.5 Amazon

AWS documents running DeepSpeed training on Amazon SageMaker and EC2 so the same stage 2 configs can be used in managed training jobs.

### 11.6 Microsoft Azure

Azure Machine Learning documents DeepSpeed support for distributed training jobs which lets teams pass a ZeRO config to managed GPU clusters.

### 11.7 Production architecture

A typical pipeline tries stage 1 first. If memory is short it moves to stage 2 with overlap_comm. If still short it adds gradient checkpointing then CPU optimizer offload and only then stage 3.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a memory planner that compares stage 1 and stage 2 for a given model and GPU count and decides which one to use.

### 12.2 Step-by-step implementation

1. Run the section 7 script with NUM_GPUS set to 2 and 8 and confirm the kept gradient values divide by N for stage 2 only.
2. Write functions for stage 1 memory (4Ψ + 12Ψ / N) and stage 2 memory (2Ψ + 14Ψ / N).
3. For 7B and 13B models on 4 and 8 GPUs print both values and the activation room left on 80 GB GPUs.
4. Pick stage 1 if it leaves at least 20 percent of memory free and stage 2 otherwise.

### 12.3 Production-ready approach

In production keep a tested stage 2 config template and record the chosen stage and bucket sizes with each run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical stage 2 bugs are out of memory errors during backward from large buckets and slow steps when gradient accumulation is high. Another is an assertion error when combining stage 2 with DeepSpeed's pipeline engine.

### 13.2 Debugging techniques

If memory peaks during backward lower reduce_bucket_size. If steps are slow compare with stage 1 at the same accumulation and check that overlap_comm is on. Use NCCL_DEBUG=INFO to confirm NCCL picked the fast network interface.

### 13.3 Monitoring

Track peak memory per GPU tokens per second and the share of step time spent in backward. A large jump in backward time after enabling stage 2 points to communication that is not overlapped.

### 13.4 Logging

Log the ZeRO stage bucket sizes overlap settings accumulation steps and data parallel size for every run.

### 13.5 Security

Keep NCCL traffic inside a private network and store sharded checkpoints with the same access control as final model weights.

### 13.6 Cost optimization

Stage 2 often lets a 7B or 13B full fine-tune fit on one 8 GPU node instead of two. CPU offload can cut that further at the cost of time so compare total cost per run.

---

## 14. Summary

### 14.1 Key takeaways

- ZeRO stage 2 shards optimizer state and gradients across data parallel GPUs.
- Memory per GPU is 2Ψ + 14Ψ / N bytes for mixed precision Adam.
- Gradients are reduce-scattered in buckets during backward so each GPU keeps only its slice.

### 14.2 Important points to remember

- Per optimizer step it communicates the same as plain data parallelism but more with heavy gradient accumulation.
- It pairs well with CPU optimizer offload and is the base of ZeRO-Offload.
- The next lesson covers ZeRO stage 3 which also shards the model weights.

### 14.3 Quick revision

ZeRO stage 2 adds gradient sharding to stage 1 so each GPU keeps only the averaged gradients and optimizer state for its own slice. Only the bf16 weights stay fully copied. The next lesson covers ZeRO stage 3 which also shards the model weights themselves.

