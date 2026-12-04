# VRAM Management

*AI Engineer › Fine-Tuning › Training Infrastructure* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/vram-management

The previous lesson covered CUDA and showed that PyTorch runs work on the GPU through kernels. Every tensor those kernels touch must live in the GPU's own memory called VRAM. This lesson shows exactly what fills VRAM during training and how to measure it and the main ways to make a job fit.

![A fixed GPU memory pool with model data and optimizer all competing for it requiring careful management to avoid overflow](../images/vram-management/1785865234448-602256360.png)

*This is exactly the challenge VRAM management addresses: a fixed pool of memory that the model data and optimizer all compete for during training.*

---

## 1. Introduction

### 1.1 What is it?

VRAM management means knowing what occupies GPU memory at each point of a training step and controlling it so the peak stays below the GPU's limit. During training VRAM holds five things: model weights and gradients and optimizer state (with fp32 master weights in mixed precision) and activations saved for the backward pass and extra overhead such as the CUDA context and library workspaces and cached free blocks.

### 1.2 Why does it exist?

VRAM is small compared with what models need. A T4 has 16 GB and an A100 has 80 GB while full fine-tuning a 7B model with AdamW needs over 110 GB. When a step asks for more memory than is free PyTorch raises torch.OutOfMemoryError ("CUDA out of memory") and the run stops. Unlike CPU RAM there is no swap space to fall back on.

### 1.3 Why should you learn it?

Most practical fine-tuning choices are VRAM choices: batch size and sequence length and LoRA versus full fine-tuning and bf16 and gradient checkpointing. If you can break a step's memory into its parts you can fix an out of memory error in minutes instead of trying random settings.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a Mumbai one BHK flat during a family function. The furniture (weights) is always there. The guests' bags (optimizer state) stay all day. The cooking vessels (activations) pile up while cooking and are washed only after serving (the backward pass). The function fails not on the average day but at the moment when every vessel is out at once. VRAM is the same: what matters is the peak during the step.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Gurugram fine-tunes a 7B model with LoRA on an RTX 4090 (24 GB). Sequence length 1024 works. When they raise it to 4096 for long legal documents the job crashes with CUDA out of memory. The weights and LoRA state did not change. The activations grew about four times with the longer sequence. Gradient checkpointing and a smaller micro-batch with gradient accumulation bring it back under 24 GB.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The optimizer module counted bytes per parameter for weights and gradients and state. The GPU lessons showed VRAM size. This lesson adds the missing piece: activations and overhead and how to see real numbers with PyTorch's memory tools.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| VRAM | The GPU's own memory. All tensors used by GPU kernels must be in it |
| Activations | Outputs of layers saved during the forward pass because the backward pass needs them to compute gradients |
| Peak memory | The highest memory use during a step. It decides whether the step fits |
| Caching allocator | PyTorch's allocator that keeps freed GPU blocks for reuse instead of returning them to the driver |
| Allocated vs reserved | Allocated is memory held by live tensors. Reserved is allocated plus cached free blocks held by PyTorch |
| Fragmentation | Free memory split into pieces too small for a new large tensor even though the total free amount is enough |
| Out of memory error | torch.OutOfMemoryError raised when an allocation cannot be served |
| Gradient accumulation | Running several small micro-batches and summing their gradients before one optimizer step to mimic a larger batch |

### 3.2 Fundamental principles

Weights and optimizer state are fixed: they depend only on the model and the optimizer and stay in memory for the whole run. Activations are dynamic: they grow with batch size and sequence length and number of layers and are freed during the backward pass. So peak memory usually happens at the end of the forward pass or at the start of backward. For small models with long sequences activations are the biggest part. For full fine-tuning of large models optimizer state usually is.

![System RAM being larger and shared across the machine compared with VRAM being smaller and dedicated specifically to the GPU](../images/vram-management/1785865236509-91364687.png)

*This comparison is exactly why VRAM not system RAM is usually the binding constraint during GPU-based training.*

### 3.3 Important components

- Weights: parameters × bytes per value. 2 bytes in bf16 and about 0.5 bytes for a 4-bit QLoRA base.
- Gradients: one per trainable parameter in the training precision.
- Optimizer state and master weights: about 12 bytes per trainable parameter for mixed precision AdamW as shown in the optimizer states lesson.
- Activations: grow roughly with batch size × sequence length × hidden size × number of layers.
- Overhead: the CUDA context (often several hundred MB) plus cuBLAS and cuDNN workspaces plus cached and fragmented blocks.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Model load: weights move to VRAM.
> - Batch load: inputs move to VRAM.
> - Forward pass: each layer's output is computed and the tensors needed for backward are saved. Memory climbs to its peak.
> - Backward pass: gradients are created and saved activations are freed layer by layer.
> - Optimizer step: on the first step the optimizer state is created. Then weights are updated.
> - zero_grad(set_to_none=True) frees the gradients ready for the next step.

### 4.2 Internal processing

PyTorch does not hand memory back to the driver when a tensor is freed. Its caching allocator keeps the block and reuses it for the next tensor of a similar size. That is why nvidia-smi often shows much more memory in use than torch.cuda.memory_allocated(): nvidia-smi sees reserved memory plus the CUDA context. torch.cuda.empty_cache() returns unused cached blocks to the driver but it cannot free memory held by live tensors and it does not make your step use less memory.

![A training job loading model weights into VRAM optimizer state and activations claiming their share total usage staying within the GPU limit](../images/vram-management/1785865238118-675762550.png)

*This flow is exactly why a training job can fail even if the model itself would technically fit once optimizer state and activations are also accounted for.*

### 4.3 Data flow

The biggest levers each target one consumer. LoRA and QLoRA shrink gradients and optimizer state by training few parameters. 8-bit optimizers shrink state. Mixed precision shrinks activations and weights. Gradient checkpointing shrinks activations by recomputing them in backward. Smaller micro-batches with gradient accumulation shrink activations while keeping the effective batch size. FlashAttention avoids storing the full attention matrix. FSDP and ZeRO split weights and gradients and state across GPUs.

![Main VRAM consumers including model weights and optimizer state and activations stored during the forward pass](../images/vram-management/1785865239681-455077387.png)

*This is exactly the breakdown to check when diagnosing why a training job is running out of memory.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A VRAM budget is a stack: fixed weights and state at the bottom and the activation peak on top and a safety margin of about 10 percent for overhead and fragmentation. If the stack is taller than the GPU first cut activations (micro-batch and checkpointing) then cut state (LoRA and 8-bit optimizers) then shard across GPUs.

![A total VRAM budget split between model optimizer and activations reducing batch size or applying optimization to fit training running successfully](../images/vram-management/1785865241229-919251824.png)

*This end-to-end view is exactly how VRAM management ties together every memory-related decision made throughout a training setup.*

### 5.2 Component interaction

- The next lesson covers multi-GPU training which spreads work and memory over several GPUs. Distributed training and mixed precision training follow and then fp16 and bf16 and gradient checkpointing and FlashAttention.
- Optimizer states from the previous module gave the bytes per parameter for weights and gradients and state used here.
- LoRA and QLoRA from the earlier LoRA module are the most common way to cut VRAM in fine-tuning.
- Gradient checkpointing later in this module targets the activation part of the budget directly.

### 5.3 Scalability considerations

Fixed memory grows with parameter count and activation memory grows with tokens per micro-batch. Large models therefore hit the optimizer state limit and long context training hits the activation limit. Past a point no single GPU is enough and memory must be sharded across GPUs which the Distributed Training Techniques module covers.

### 5.4 Where it fits in production

Production teams estimate the budget before launch and then do a short run to measure real peak memory with torch.cuda.max_memory_allocated(). They pick the largest micro-batch that stays below about 90 percent of VRAM and use gradient accumulation to reach the target batch size.

---

## 6. Examples

### 6.1 Beginner example

Estimate VRAM for three ways of fine-tuning a 7B model. The activation numbers are assumptions for a modest sequence length. The point is how much LoRA and QLoRA remove.

```python
def training_vram_gb(total_params_b, trainable_params_b, weight_bytes, activations_gb, overhead_gb=1.0):
    weights = total_params_b * weight_bytes
    grads = trainable_params_b * 2
    master = trainable_params_b * 4
    adam_state = trainable_params_b * 8
    return weights + grads + master + adam_state + activations_gb + overhead_gb


gpus = {"RTX 4090 24 GB": 24, "A100 80 GB": 80}
plans = {
    "7B full fine-tune, bf16 + AdamW": training_vram_gb(7, 7, 2, activations_gb=8),
    "7B LoRA (40M trainable), bf16 base": training_vram_gb(7, 0.04, 2, activations_gb=4),
    "7B QLoRA (40M trainable), 4-bit base": training_vram_gb(7, 0.04, 0.55, activations_gb=4),
}
for name, need in plans.items():
    fits = [g for g, vram in gpus.items() if need <= vram * 0.9]
    print(f"{name:38s} ~{need:5.1f} GB  fits: {', '.join(fits) or 'none'}")
```

Output:

```text
7B full fine-tune, bf16 + AdamW        ~121.0 GB  fits: none
7B LoRA (40M trainable), bf16 base     ~ 19.6 GB  fits: RTX 4090 24 GB, A100 80 GB
7B QLoRA (40M trainable), 4-bit base   ~  9.4 GB  fits: RTX 4090 24 GB, A100 80 GB
```

Full fine-tuning does not fit even on an 80 GB card because gradients and master weights and AdamW state cost 14 bytes per parameter on top of the weights. With LoRA only 40 million parameters carry that cost.

### 6.2 Intermediate example

Activations are the part people underestimate. This measures exactly how many bytes a transformer layer saves for backward using PyTorch's saved tensor hooks. It runs on CPU so you can try it anywhere.

```python
import torch
from torch import nn


def saved_activation_mib(model, x, grad_enabled=True):
    weight_ptrs = {p.untyped_storage().data_ptr() for p in model.parameters()}
    total = 0

    def pack(t):
        nonlocal total
        if t.untyped_storage().data_ptr() not in weight_ptrs:
            total += t.numel() * t.element_size()
        return t

    with torch.set_grad_enabled(grad_enabled), torch.autograd.graph.saved_tensors_hooks(pack, lambda t: t):
        model(x)
    return total / 2**20


torch.manual_seed(0)
layer = nn.TransformerEncoderLayer(d_model=512, nhead=8, dim_feedforward=2048, batch_first=True)
layer.eval()
for batch, seq in [(8, 256), (16, 256), (8, 512)]:
    x = torch.randn(batch, seq, 512)
    print(f"batch {batch:2d} seq {seq}: {saved_activation_mib(layer, x):6.1f} MiB saved for backward")
x = torch.randn(8, 256, 512)
print(f"under torch.no_grad()  : {saved_activation_mib(layer, x, grad_enabled=False):6.1f} MiB saved for backward")
```

Output:

```text
batch  8 seq 256:   68.1 MiB saved for backward
batch 16 seq 256:  136.2 MiB saved for backward
batch  8 seq 512:  136.2 MiB saved for backward
under torch.no_grad()  :    0.0 MiB saved for backward
```

Doubling the batch or the sequence length doubles activation memory for this layer. Here the sequence case is also linear because PyTorch's fused attention kernel does not keep the full seq × seq attention matrix. A naive attention would add memory that grows with the square of the sequence length. Under torch.no_grad() nothing is saved which is why evaluation must always run inside no_grad or inference_mode.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The QLoRA paper (Dettmers et al. 2023) is the best known case of VRAM management deciding what is possible. By storing the base model in 4-bit NF4 and training only LoRA adapters and paging optimizer state to CPU memory during spikes it fine-tuned a 65B model on a single 48 GB GPU. Full 16-bit fine-tuning of the same model needs more than 780 GB of GPU memory according to the paper.

---

## 7. Code Implementation

### 7.1 Complete implementation

This tracks memory through one real training step. It works on an NVIDIA GPU (cuda) or Apple silicon (mps). The model has four 2048 × 2048 fp32 layers so the weights are exactly 64 MiB.

```python
import torch
from torch import nn

if torch.cuda.is_available():
    device = "cuda"
    allocated = torch.cuda.memory_allocated
elif torch.backends.mps.is_available():
    device = "mps"
    allocated = torch.mps.current_allocated_memory
else:
    raise SystemExit("this example needs a CUDA or Apple silicon GPU")


def mib():
    return allocated() / 2**20


torch.manual_seed(0)
model = nn.Sequential(*[nn.Linear(2048, 2048, bias=False) for _ in range(4)]).to(device)
print(f"after loading weights      : {mib():7.1f} MiB")

optimizer = torch.optim.AdamW(model.parameters(), lr=1e-4)
x = torch.randn(512, 2048, device=device)
print(f"after creating the batch   : {mib():7.1f} MiB")

loss = model(x).pow(2).mean()
print(f"after forward (activations): {mib():7.1f} MiB")

loss.backward()
del loss
print(f"after backward (gradients) : {mib():7.1f} MiB")

optimizer.step()
print(f"after first step (AdamW)   : {mib():7.1f} MiB")

optimizer.zero_grad(set_to_none=True)
print(f"after zero_grad            : {mib():7.1f} MiB")
```

Output on Apple silicon (mps). On CUDA the numbers are close but can include small library workspaces:

```text
after loading weights      :    64.0 MiB
after creating the batch   :    68.0 MiB
after forward (activations):    84.0 MiB
after backward (gradients) :   132.0 MiB
after first step (AdamW)   :   260.0 MiB
after zero_grad            :   196.0 MiB
```

### 7.2 Code explanation

- Weights take 4 layers × 2048 × 2048 × 4 bytes = 64 MiB and the batch of 512 × 2048 fp32 values takes 4 MiB.
- The forward pass adds 16 MiB of saved activations: the inputs of the three later layers plus the output kept for the pow in the loss.
- Backward adds 64 MiB of gradients (one per weight) and frees the activations so the total is 68 + 64 = 132 MiB.
- The first optimizer.step() creates AdamW's exp_avg and exp_avg_sq: 2 × 64 = 128 MiB. This is why memory jumps at the first step.
- zero_grad(set_to_none=True) frees the 64 MiB of gradients until the next backward.

### 7.3 Best coding practices

- Measure with torch.cuda.max_memory_allocated() after a few real steps. Call torch.cuda.reset_peak_memory_stats() before each measurement.
- Accumulate the loss for logging with loss.item() or loss.detach(). Adding the loss tensor itself keeps every step's graph alive and leaks memory.
- Run evaluation inside torch.no_grad() or torch.inference_mode().
- Keep about 10 percent of VRAM free for fragmentation and spikes from longer batches.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.cuda.memory_allocated and memory_reserved and max_memory_allocated and memory_summary.
- PyTorch memory snapshots: torch.cuda.memory._record_memory_history() and _dump_snapshot() whose file you open at pytorch.org/memory_viz to see every allocation over time.
- Hugging Face Accelerate: the accelerate estimate-memory command for Hub models.
- bitsandbytes and PEFT for 8-bit optimizers and LoRA and QLoRA.

### 8.2 Frameworks

The Hugging Face Trainer exposes most VRAM controls as TrainingArguments: per_device_train_batch_size and gradient_accumulation_steps and gradient_checkpointing and bf16 and optim (for example adamw_bnb_8bit). Setting PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True lets the allocator grow segments and reduces fragmentation in many training jobs.

### 8.3 Tools

nvidia-smi shows memory used per GPU and per process. Remember that it shows reserved memory and the CUDA context not only live tensors. nvtop gives a live graph. The PyTorch profiler with profile_memory=True shows memory per operator.

### 8.4 When to use each

Use the estimate before choosing a GPU. Use max_memory_allocated to tune batch size. Use memory snapshots when an out of memory error is hard to explain. Use nvidia-smi to check whether other processes are holding memory on the same GPU.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A clear breakdown turns out of memory errors into a quick fix instead of guesswork.
- Good VRAM use lets you train larger models or longer sequences on the same GPU.
- Running close to the limit with a large micro-batch keeps the GPU busy and lowers cost per sample.

### 9.2 Drawbacks

- Peak memory is hard to predict exactly because of fragmentation and library workspaces and variable sequence lengths.
- Most memory savers cost speed: gradient checkpointing recomputes activations and CPU offload moves data over PCIe.
- A batch with unusually long sequences can crash a run hours in.

### 9.3 Trade-offs

Each memory saving technique trades something: speed for checkpointing and offload or model quality risk for 4-bit weights or more engineering for sharding. Pick the cheapest trade that makes the step fit.

### 9.4 Common mistakes

- Sizing the GPU from the model file size alone.
- Summing loss tensors for logging instead of loss.item().
- Calling torch.cuda.empty_cache() every step expecting it to save memory. It only slows training.
- Testing batch size on short samples and then crashing on the longest sequence in the data. Test with max length batches.

---

## 10. Best Practices

### 10.1 Industry standards

Teams sort or bucket samples by length or test the batch size on the longest batch first. They log peak memory for every run and keep a safety margin rather than running at 100 percent.

### 10.2 Optimization techniques

In order of ease: lower the micro-batch and raise gradient_accumulation_steps. Turn on bf16. Turn on gradient checkpointing. Use LoRA or QLoRA. Use an 8-bit optimizer. Use FlashAttention through scaled_dot_product_attention. Shard with FSDP or ZeRO when one GPU is not enough.

### 10.3 Performance recommendations

Find the largest micro-batch that fits with a quick search over powers of two using real max length batches. Larger micro-batches usually raise GPU utilisation so use the largest that fits.

---

## 11. Real Company Usage

### 11.1 Google

Google's Adafactor paper (2018) was motivated by fitting large Transformer training into accelerator memory by shrinking optimizer state.

### 11.2 Microsoft DeepSpeed

Microsoft's ZeRO (2020) partitions optimizer state and gradients and weights across GPUs and ZeRO-Offload and ZeRO-Infinity move them to CPU or NVMe to train models that do not fit in VRAM.

### 11.3 Meta

PyTorch from Meta provides the CUDA caching allocator and memory snapshot tools and FSDP for sharding model state across GPUs.

### 11.4 QLoRA

The QLoRA paper from the University of Washington (2023) fine-tuned a 65B model on one 48 GB GPU using 4-bit weights and LoRA and paged optimizers.

### 11.5 Hugging Face

Hugging Face Transformers and PEFT expose gradient checkpointing and 8-bit optimizers and LoRA as simple flags and Accelerate offers a memory estimator for Hub models.

### 11.6 FlashAttention

FlashAttention (Dao et al. 2022) computes exact attention without storing the full attention matrix so attention memory grows linearly with sequence length instead of quadratically.

### 11.7 Production architecture

A typical pipeline runs a short memory probe job with the longest batches before the real run. It records peak memory and picks micro-batch and accumulation steps from it and logs peak memory in every training run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a VRAM planner. It estimates memory for a chosen model and method and then runs a short real training probe to measure peak memory and suggests the largest safe micro-batch.

### 12.2 Step-by-step implementation

1. Write the estimator from section 6.1 with inputs for total and trainable parameters and precision and optimizer.
2. Measure activation memory for your model with saved tensor hooks as in section 6.2 for one sample at the maximum sequence length.
3. On a GPU run three training steps per candidate micro-batch and record torch.cuda.max_memory_allocated().
4. Choose the largest micro-batch below 90 percent of VRAM and compute gradient_accumulation_steps for the target batch size.
5. Save a memory snapshot of one step and open it at pytorch.org/memory_viz to see the peak.

### 12.3 Production-ready approach

In production run the probe automatically before long jobs and store its result with the run config. Fail early with a clear message if even micro-batch 1 does not fit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an out of memory error hours into training caused by one unusually long batch. Another is memory that grows slowly every step because the loss tensor or outputs are stored in a Python list for logging and keep their graphs alive.

### 13.2 Debugging techniques

Read the error message: it reports how much was requested and how much is reserved but unallocated. Large reserved but unallocated memory points to fragmentation so try expandable_segments. Otherwise print memory_allocated after each phase as in section 7 to find the phase that peaks.

### 13.3 Monitoring

Log torch.cuda.max_memory_allocated() per step or per logging interval. A steady upward trend means a leak. A spike that lines up with long batches means you need length bucketing or a smaller micro-batch.

### 13.4 Logging

Log peak allocated and peak reserved memory and GPU model and micro-batch and sequence length and accumulation steps for every run.

### 13.5 Security

Freed GPU memory is not zeroed by PyTorch's allocator and a GPU shared between users can expose data across processes in some setups. Give sensitive training jobs dedicated GPUs or isolated containers.

### 13.6 Cost optimization

Fitting a job on a 24 GB card with LoRA and checkpointing instead of an 80 GB card can cut rental cost several times. Running near the memory limit with a large micro-batch also improves throughput per rupee.

---

## 14. Summary

### 14.1 Key takeaways

- VRAM holds weights and gradients and optimizer state and activations and overhead. The peak during the step decides whether it fits.
- Activations grow with batch size and sequence length and are freed during backward.
- Measure with max_memory_allocated and memory snapshots. nvidia-smi shows reserved memory not live tensors.
- Cut activations first with micro-batches and checkpointing and then state with LoRA and 8-bit optimizers and then shard.

### 14.2 Important points to remember

- Account for optimizer state and activations not just model size.
- Keep about 10 percent headroom and test with the longest batches.
- The next lesson covers multi-GPU training spreading a training job across several GPUs.

### 14.3 Quick revision

VRAM management means knowing how weights and gradients and optimizer state and activations share a GPU's fixed memory and measuring the peak. Micro-batching and checkpointing and LoRA and 8-bit optimizers and sharding each cut one part. The next lesson covers multi-GPU training spreading a training job across several GPUs.

