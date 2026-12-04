# Optimizer States

*AI Engineer › Fine-Tuning › Optimizers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/optimizer-states

The previous lessons covered SGD and Adafactor and Lion. Each one kept a different amount of extra data between steps. This final lesson of the module looks at that extra data directly. You will learn what optimizer state contains and how to count its bytes and how to save and restore it and why it often uses more GPU memory than the model weights.

![An optimizer's extra tracked values stored alongside model weights used to make smarter updates](../images/optimizer-states/1785864870623-639248353.png)

*This is exactly what optimizer state is: extra values an optimizer tracks and stores alongside the model's weights used to make smarter more informed updates.*

---

## 1. Introduction

### 1.1 What is it?

Optimizer state is every tensor an optimizer keeps from one step to the next. For SGD with momentum it is one momentum buffer per parameter. For Adam and AdamW it is two buffers per parameter called exp_avg (the first moment) and exp_avg_sq (the second moment) plus a step counter. In mixed precision training an fp32 master copy of the weights is usually counted as optimizer state too because the optimizer updates that copy.

### 1.2 Why does it exist?

A smart update needs history. Momentum needs the average of past gradients to smooth noise. Adam needs the average of past squared gradients to give each weight its own step size. That history cannot be recomputed from the current batch so it must be stored. Each stored buffer has exactly the same shape as the parameter it belongs to.

### 1.3 Why should you learn it?

Optimizer state decides whether a training job fits on your GPU. It also decides how big your checkpoints are and whether a resumed run continues smoothly. The memory techniques in the next modules such as ZeRO and FSDP and 8-bit optimizers mostly exist to shrink or split this state.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a cricket coach at an academy in Chennai. For each of 50 players he keeps the current batting average (that is the weight). For a smarter plan he also keeps a running average of recent scores and a running average of how much the scores swing. Now his register has three columns per player instead of one. Adam's optimizer state is those two extra columns for every one of billions of weights.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Hyderabad wants to fully fine-tune a 7B model. In bf16 the weights are only 14 GB so they rent a single 80 GB GPU. The job crashes with an out of memory error at the first optimizer.step(). With mixed precision AdamW they actually need 16 bytes per parameter: 112 GB before counting activations. The fix is either LoRA so only a small set of parameters has state or an 8-bit optimizer or sharding the state across GPUs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> SGD keeps no state or one buffer. Adam keeps two. Adafactor keeps tiny factored statistics. Lion keeps one buffer. This lesson turns those words into a byte count you can use to size real hardware.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Optimizer state | All tensors an optimizer keeps between steps. Stored in optimizer.state in PyTorch |
| First moment (exp_avg) | Running average of gradients used by Adam and AdamW and Lion. Same shape as the parameter |
| Second moment (exp_avg_sq) | Running average of squared gradients used by Adam and AdamW. Same shape as the parameter |
| Momentum buffer | SGD's running sum of past gradients. Same shape as the parameter |
| Master weights | An fp32 copy of the weights kept in mixed precision training so small updates are not lost in bf16 or fp16 |
| state_dict | A dictionary with the optimizer's state tensors and its param_groups settings used for checkpoints |
| Bytes per parameter | The total memory each trainable parameter needs: weight plus gradient plus master copy plus state |

### 3.2 Fundamental principles

Weights are what you deploy. Gradients exist only during training and are recomputed every step. Optimizer state exists only during training but must be kept across steps. Only trainable parameters get gradients and optimizer state. That is why freezing most of the model as in LoRA cuts optimizer memory so sharply.

![Model weights as the parameters being trained compared with optimizer state as extra memory helping update those weights](../images/optimizer-states/1785864872559-229811743.png)

*This comparison is exactly why total training memory needs to account for both the model itself and its optimizer state together.*

### 3.3 Important components

- State tensors: momentum or exp_avg and exp_avg_sq usually stored in fp32 so 4 bytes each per parameter.
- Master weights: 4 bytes per parameter in bf16 or fp16 mixed precision training.
- Step counters and hyperparameters: tiny but needed for bias correction and schedules.
- The total footprint: model weights plus gradients plus master weights plus optimizer state plus activations.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - On the first optimizer.step() PyTorch creates the state tensors lazily for each parameter that has a gradient. This is why memory jumps at the first step and not at model load.
> - Each step reads the gradient and updates exp_avg = β1·exp_avg + (1 − β1)·g.
> - It updates exp_avg_sq = β2·exp_avg_sq + (1 − β2)·g².
> - It uses both with bias correction to update the weight.
> - The state stays in GPU memory until training ends or it is saved with optimizer.state_dict().

### 4.2 Internal processing

In PyTorch optimizer.state is a dictionary keyed by parameter. Each value is another dictionary such as {step, exp_avg, exp_avg_sq} for AdamW or {momentum_buffer} for SGD with momentum. optimizer.state_dict() converts parameter keys to integer indices so the state can be saved and loaded into a new optimizer built over the same parameters in the same order.

![An Adam-style optimizer tracking a running average of gradients and squared gradients both stored as optimizer state](../images/optimizer-states/1785864874307-930942114.png)

*This flow is exactly why Adam needs roughly double the model's own memory just for its optimizer state.*

### 4.3 Data flow

Per trainable parameter the state cost is: plain SGD 0 bytes. SGD with momentum 4 bytes. Lion 4 bytes. AdamW 8 bytes. Adafactor without momentum close to 0 bytes for matrices. 8-bit AdamW about 2 bytes. Add 4 bytes of fp32 master weights in mixed precision training. Mixed precision AdamW therefore costs 2 (bf16 weight) + 2 (bf16 gradient) + 4 (master) + 8 (state) = 16 bytes per parameter.

![Optimizer state size varying by type with SGD needing little to no extra state and Adam needing roughly double the model size](../images/optimizer-states/1785864876016-2806166.png)

*This is exactly why choosing an optimizer covered throughout this module has such a direct impact on total training memory.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Training memory is a stack. At the bottom are weights. Above them are gradients and then master weights and optimizer state. On top are activations which depend on batch size and sequence length. For full fine-tuning with AdamW the optimizer state plus master weights take 12 of the 16 bytes per parameter so they are the biggest part of the stack.

![Total training memory as model weights plus optimizer state optimizer state rivaling model size memory planning accounting for both](../images/optimizer-states/1785864877648-496560999.png)

*This end-to-end view is exactly why understanding optimizer state matters for realistic memory planning during training.*

### 5.2 Component interaction

- The next module covers Training Infrastructure: GPU fundamentals and CUDA and VRAM management and fp16 and bf16 mixed precision.
- Adafactor and Lion from this module are two ways to shrink state: factoring it or keeping only one buffer.
- The Distributed Training Techniques module after that covers ZeRO stage 1 which splits optimizer state across GPUs and FSDP which splits weights and gradients too.
- LoRA style parameter efficient fine-tuning shrinks state by making only a small fraction of parameters trainable.

### 5.3 Scalability considerations

Optimizer state grows linearly with the number of trainable parameters. A 70B model with mixed precision AdamW needs about 70 × 16 = 1120 GB before activations which is why such models are trained only with state sharded over many GPUs. With LoRA on a 7B model and about 20 million trainable parameters the AdamW state is only about 160 MB.

### 5.4 Where it fits in production

Before launching a job teams estimate bytes per parameter for the chosen optimizer and precision. They then decide between full fine-tuning and LoRA and between AdamW and 8-bit AdamW and whether state must be sharded. Checkpoints include optimizer state so that a preempted spot instance can resume without losing momentum.

---

## 6. Examples

### 6.1 Beginner example

Estimate total training memory for a 7B model under different optimizer and precision choices. GB here means 10⁹ bytes and activations are not included.

```python
def training_memory_gb(params_billion, weight_bytes, grad_bytes, master_bytes, state_bytes):
    per_param = weight_bytes + grad_bytes + master_bytes + state_bytes
    return params_billion * per_param, per_param


setups = {
    "fp32 SGD (no momentum)": (4, 4, 0, 0),
    "fp32 SGD + momentum": (4, 4, 0, 4),
    "fp32 AdamW": (4, 4, 0, 8),
    "bf16 mixed precision AdamW": (2, 2, 4, 8),
    "bf16 mixed precision 8-bit AdamW": (2, 2, 4, 2),
}
for name, sizes in setups.items():
    total, per_param = training_memory_gb(7, *sizes)
    print(f"{name:34s} {per_param:2d} bytes/param  7B model: {total:5.0f} GB")
```

Output:

```text
fp32 SGD (no momentum)              8 bytes/param  7B model:    56 GB
fp32 SGD + momentum                12 bytes/param  7B model:    84 GB
fp32 AdamW                         16 bytes/param  7B model:   112 GB
bf16 mixed precision AdamW         16 bytes/param  7B model:   112 GB
bf16 mixed precision 8-bit AdamW   10 bytes/param  7B model:    70 GB
```

Mixed precision does not save memory for AdamW here because the fp32 master copy cancels the saving on weights and gradients. Its main gain is speed. The 8-bit optimizer is what cuts memory.

### 6.2 Intermediate example

Now measure real state bytes. This creates each optimizer on the same 1024 × 1024 linear layer and runs one step so the state is created.

```python
import torch
from torch import nn


def state_bytes(optimizer):
    total = 0
    for state in optimizer.state.values():
        for value in state.values():
            if torch.is_tensor(value) and value.dim() > 0:
                total += value.numel() * value.element_size()
    return total


torch.manual_seed(0)
optimizers = {
    "SGD": lambda p: torch.optim.SGD(p, lr=0.1),
    "SGD momentum": lambda p: torch.optim.SGD(p, lr=0.1, momentum=0.9),
    "AdamW": lambda p: torch.optim.AdamW(p, lr=1e-3),
    "Adafactor": lambda p: torch.optim.Adafactor(p, lr=1e-2),
}
for name, make in optimizers.items():
    model = nn.Linear(1024, 1024)
    weight_bytes = sum(p.numel() * p.element_size() for p in model.parameters())
    opt = make(model.parameters())
    model(torch.randn(8, 1024)).sum().backward()
    opt.step()
    sb = state_bytes(opt)
    print(f"{name:13s} weights {weight_bytes / 2**20:.2f} MiB  state {sb / 2**20:.4f} MiB  ratio {sb / weight_bytes:.3f}")
```

Output:

```text
SGD           weights 4.00 MiB  state 0.0000 MiB  ratio 0.000
SGD momentum  weights 4.00 MiB  state 4.0039 MiB  ratio 1.000
AdamW         weights 4.00 MiB  state 8.0078 MiB  ratio 2.000
Adafactor     weights 4.00 MiB  state 0.0117 MiB  ratio 0.003
```

The measured ratios match the theory: SGD with momentum 1× and AdamW 2× and Adafactor almost nothing.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The ZeRO paper from Microsoft (Rajbhandari et al. 2020) uses exactly this count. For mixed precision Adam it states 2 bytes for fp16 weights and 2 bytes for gradients and 12 bytes for optimizer state (fp32 master weights and momentum and variance) giving 16 bytes per parameter. For a 1.5B parameter GPT-2 that is 24 GB just for these items. That observation led to ZeRO which partitions optimizer state across data parallel GPUs.

---

## 7. Code Implementation

### 7.1 Complete implementation

This trains a small model with AdamW for three steps and then inspects the state and saves it and restores it into a fresh optimizer which is what a resumable checkpoint does.

```python
import io
import torch
from torch import nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(512, 2048), nn.GELU(), nn.Linear(2048, 512))
optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3, weight_decay=0.01)

for _ in range(3):
    optimizer.zero_grad()
    loss = model(torch.randn(16, 512)).pow(2).mean()
    loss.backward()
    optimizer.step()

sd = optimizer.state_dict()
first = sd["state"][0]
print("state keys for parameter 0:", list(first.keys()))
print("step:", first["step"].item())
print("exp_avg shape:", tuple(first["exp_avg"].shape), "same as weight:", tuple(model[0].weight.shape))
print("param_groups lr:", sd["param_groups"][0]["lr"], "betas:", sd["param_groups"][0]["betas"])


def size_mb(obj):
    buf = io.BytesIO()
    torch.save(obj, buf)
    return buf.tell() / 2**20


print(f"model checkpoint: {size_mb(model.state_dict()):.2f} MiB")
print(f"optimizer checkpoint: {size_mb(sd):.2f} MiB")

new_model = nn.Sequential(nn.Linear(512, 2048), nn.GELU(), nn.Linear(2048, 512))
new_model.load_state_dict(model.state_dict())
new_opt = torch.optim.AdamW(new_model.parameters(), lr=1e-3, weight_decay=0.01)
new_opt.load_state_dict(sd)
print("resumed step:", new_opt.state_dict()["state"][0]["step"].item())
```

Output:

```text
state keys for parameter 0: ['step', 'exp_avg', 'exp_avg_sq']
step: 3.0
exp_avg shape: (2048, 512) same as weight: (2048, 512)
param_groups lr: 0.001 betas: (0.9, 0.999)
model checkpoint: 8.01 MiB
optimizer checkpoint: 16.02 MiB
resumed step: 3.0
```

### 7.2 Code explanation

- optimizer.state_dict() returns two parts: state with the tensors per parameter index and param_groups with settings such as lr and betas.
- exp_avg has exactly the shape of the weight which is why AdamW state is twice the model size in fp32.
- The optimizer checkpoint is twice the size of the model checkpoint. For a 7B model in fp32 that is about 56 GB of optimizer data per checkpoint.
- Loading the saved state into a new AdamW built over the same parameters restores the step count and both moments so training continues exactly where it stopped.

### 7.3 Best coding practices

- Always save optimizer.state_dict() together with model.state_dict() and the scheduler state in resumable checkpoints.
- Create the optimizer after moving the model to the GPU so the state is created on the same device.
- Pass only trainable parameters to the optimizer such as [p for p in model.parameters() if p.requires_grad] so frozen weights never get state.
- For final release checkpoints save only the model weights. The optimizer state is not needed for inference.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: optimizer.state and optimizer.state_dict() and load_state_dict().
- bitsandbytes: 8-bit and paged AdamW and Lion which store state in 8 bits and can page it to CPU memory.
- DeepSpeed ZeRO and PyTorch FSDP which shard optimizer state across GPUs and can offload it to CPU.
- Hugging Face Accelerate: the accelerate estimate-memory command estimates model and training memory for Hub models.

### 8.2 Frameworks

The Hugging Face Trainer saves optimizer.pt and scheduler.pt in every checkpoint folder next to the model weights. Setting save_only_model=True in TrainingArguments skips them when you do not need to resume.

### 8.3 Tools

torch.cuda.memory_allocated() before and after the first optimizer.step() shows exactly how much memory the state adds. torch.cuda.memory_summary() and the PyTorch memory snapshot tool give a fuller breakdown.

### 8.4 When to use each

Use plain counting with bytes per parameter for planning. Use 8-bit optimizers when state is too large on one GPU. Use ZeRO or FSDP when it is too large even then. Use LoRA when you do not need to update all weights.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- State makes momentum and adaptive per weight steps possible which train much faster than plain SGD.
- It is predictable: you can compute its size exactly from parameter count and optimizer type.
- Saving it makes training resumable without a loss spike.

### 9.2 Drawbacks

- AdamW state is twice the fp32 model size and often the largest single item in training memory.
- It makes checkpoints two to three times larger than the model alone.
- It is easy to forget when sizing GPUs since memory jumps only at the first optimizer.step().

### 9.3 Trade-offs

More state gives better updates and costs memory. 8-bit and factored and sharded state reduce the memory while trying to keep the update quality.

### 9.4 Common mistakes

- Sizing a GPU from the bf16 model size alone and ignoring gradients and master weights and state.
- Passing frozen parameters to the optimizer. PyTorch skips parameters without gradients but it is cleaner and safer to pass only trainable ones.
- Resuming from a checkpoint that has only model weights so Adam's moments restart at zero and the loss jumps.
- Loading an optimizer state_dict into an optimizer built over parameters in a different order.

---

## 10. Best Practices

### 10.1 Industry standards

The standard planning rule is 16 bytes per trainable parameter for mixed precision AdamW plus activations. Resumable checkpoints always include optimizer and scheduler state.

### 10.2 Optimization techniques

Shrink state in this order of effort: train fewer parameters with LoRA then switch to 8-bit AdamW then shard with ZeRO or FSDP then offload to CPU. Adafactor is another option when you can accept its different behaviour.

### 10.3 Performance recommendations

Measure memory after the first optimizer step on a short run and compare with your estimate before booking expensive GPUs for a long run.

---

## 11. Real Company Usage

### 11.1 Google

The Adafactor paper from Google (2018) was written to cut Adam's state for large Transformers by storing factored second moments.

### 11.2 Microsoft DeepSpeed

Microsoft's ZeRO paper (2020) counted 16 bytes per parameter for mixed precision Adam. ZeRO stage 1 in DeepSpeed partitions the optimizer state across data parallel GPUs.

### 11.3 Meta PyTorch

PyTorch FSDP developed at Meta shards parameters and gradients and optimizer state across GPUs and is used to train large models.

### 11.4 bitsandbytes

Dettmers et al. (2021) "8-bit Optimizers via Block-wise Quantization" introduced 8-bit Adam in the bitsandbytes library which keeps Adam's two moments in 8 bits.

### 11.5 QLoRA

The QLoRA paper (2023) introduced paged optimizers that move optimizer state to CPU memory during memory spikes so a 65B model could be fine-tuned on a single 48 GB GPU.

### 11.6 Hugging Face

The Hugging Face Trainer stores optimizer state as optimizer.pt in each checkpoint and supports optimizers such as adamw_torch and adamw_bnb_8bit and adafactor through TrainingArguments.

### 11.7 Production architecture

A typical pipeline computes bytes per parameter from the config before launch. It picks LoRA or full fine-tuning and the optimizer and sharding level from that number. It writes model and optimizer and scheduler state in every checkpoint so preempted jobs resume cleanly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a training memory planner. Given a Hugging Face model name and choices for precision and optimizer and LoRA rank it reports memory for weights and gradients and master weights and optimizer state and checks the numbers against a real step.

### 12.2 Step-by-step implementation

1. Load a small model such as gpt2 and count total and trainable parameters.
2. Apply the bytes per parameter table from section 6.1 to estimate each part.
3. Add a LoRA option using the peft library and count trainable parameters again.
4. Run one real optimizer.step() and measure state bytes with the function from section 6.2.
5. Print a table comparing estimate and measurement for AdamW and SGD with momentum and Adafactor.

### 12.3 Production-ready approach

In production put the memory estimate in the launch script and fail early with a clear message if it exceeds the GPU budget. Save optimizer state in resumable checkpoints and drop it from release checkpoints.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an out of memory error at the very first optimizer.step() even though the forward and backward passes ran. That is the state being created. Another is a loss spike after resuming because the optimizer state was not saved or failed to load.

### 13.2 Debugging techniques

Print torch.cuda.memory_allocated() right before and right after the first step. If the jump is about twice the trainable fp32 weight size it is AdamW state. Check that the optimizer receives only trainable parameters.

### 13.3 Monitoring

Track peak GPU memory per step and the size of each checkpoint. A sudden jump in either often means more parameters became trainable than intended.

### 13.4 Logging

Log total and trainable parameter counts and the optimizer and precision and the estimated bytes per parameter for every run.

### 13.5 Security

Optimizer checkpoints are pickled Python objects. Load them only from trusted storage and with torch.load(weights_only=True) which is the default in recent PyTorch versions.

### 13.6 Cost optimization

Cutting state from 8 to about 2 bytes per parameter with an 8-bit optimizer or training only LoRA parameters can move a job to a smaller GPU. Dropping optimizer state from release checkpoints also cuts storage costs.

---

## 14. Summary

### 14.1 Key takeaways

- Optimizer state is the per parameter history an optimizer keeps between steps: 0 for SGD and 1 buffer for momentum or Lion and 2 for AdamW.
- Mixed precision AdamW needs about 16 bytes per trainable parameter before activations.
- Only trainable parameters get state so LoRA cuts it sharply.
- Save and load optimizer.state_dict() to resume training without a loss spike.

### 14.2 Important points to remember

- Size GPUs with the full bytes per parameter count not the model file size.
- Use 8-bit optimizers or ZeRO or FSDP when state does not fit.
- The next module covers Training Infrastructure starting with GPU fundamentals.

### 14.3 Quick revision

Optimizer state is the history an optimizer stores for each trainable parameter. AdamW keeps two fp32 buffers and with master weights this makes about 16 bytes per parameter in mixed precision training. It decides GPU sizing and checkpoint size. The next module covers Training Infrastructure starting with GPU fundamentals.

