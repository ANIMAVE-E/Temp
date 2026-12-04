# Mixed Precision Training (AMP)

*AI Engineer › PyTorch › Model Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/mixed-precision-training-amp

The previous lesson covered weight initialization. It gives a model a stable starting point. This lesson covers mixed precision training with PyTorch's automatic mixed precision (AMP). Most of the math runs in fast 16-bit numbers while numerically sensitive steps and the stored weights stay in 32-bit.

![Every number stored in full 32-bit precision mixed precision using lower precision where it is safe to do so resulting in training runs faster with far less memory used](../images/mixed-precision-training-amp/1785935938834-661086179.png)

*This is exactly what mixed precision training does: using faster lighter math wherever it is safe and full precision only where genuinely needed.*

---

## 1. Introduction

### 1.1 What is it?

Mixed precision training runs most operations such as matrix multiplies and convolutions in a 16-bit format. That format is either float16 (FP16) or bfloat16 (BF16). Operations that need more precision such as softmax and losses and reductions stay in float32 (FP32). The model's weights and optimizer state are also kept in FP32. In PyTorch torch.autocast picks the precision for each operation automatically.

### 1.2 Why does it exist?

FP32 everywhere gives more precision than training needs. It also costs speed and memory. Modern NVIDIA GPUs have Tensor Cores that run 16-bit matrix math several times faster than FP32. 16-bit activations also take half the memory. Mixed precision gets most of that gain without hurting final accuracy.

### 1.3 Why should you learn it?

This builds on GPU basics from the PyTorch Fundamentals module. Mixed precision is one of the cheapest speedups in deep learning. It is usually a few lines of code. Almost every large model today is trained this way so you will see autocast in most training scripts you read.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A tailor uses a precise measuring tape for the final cut but marks rough lines quickly with chalk. Matching precision to each step saves time without spoiling the suit. Mixed precision does the same. Fast 16-bit math does the bulk work and FP32 is kept for the steps where small errors would add up.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tuning a vision transformer on a single 24 GB GPU kept running out of memory at batch size 64. Turning on bf16 autocast roughly halved the memory used by activations. The batch fit and each epoch ran noticeably faster with the same validation accuracy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Moving a model to the GPU from the PyTorch Fundamentals module gets you fast hardware. Mixed precision lets you use that hardware's fastest units. It matters most for large models where memory and training time translate directly into cloud cost.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| FP32 (float32) | The standard 32-bit float. About 7 decimal digits of precision and a huge range up to about 3.4e38 |
| FP16 (float16) | A 16-bit float with about 3 decimal digits. Its range is small. The largest value is 65504 and values below about 6e-8 become zero |
| BF16 (bfloat16) | A 16-bit float with the same range as FP32 but fewer digits. Supported on NVIDIA Ampere (A100 and RTX 30 series) and newer GPUs and on TPUs |
| Autocast | torch.autocast. A context manager that runs each operation in 16-bit or FP32 depending on what is safe for that operation |
| Underflow | A small number such as a gradient of 1e-8 becoming exactly zero because the format cannot represent it |
| Loss scaling | Multiplying the loss by a large factor before backward so small FP16 gradients do not underflow and dividing the gradients back before the optimizer step |
| GradScaler | torch.amp.GradScaler. Does loss scaling automatically and lowers the scale when it finds inf or nan gradients. Needed for FP16 but not for BF16 |

### 3.2 Fundamental principles

FP32 everywhere is accurate but slow and memory hungry. Mixed precision uses 16-bit math where it is safe and FP32 where it is needed. The two 16-bit formats fail in different ways. FP16 has more digits but a tiny range so gradients can underflow to zero. That is why FP16 needs loss scaling. BF16 keeps FP32's range so gradients do not underflow and no scaler is needed. It has fewer digits but training tolerates that well. On hardware that supports it BF16 is the simpler choice.

![Full 32-bit precision everywhere being accurate but slow and memory-hungry compared with mixed precision using faster 16-bit math where safe 32-bit where needed](../images/mixed-precision-training-amp/1785935942215-917605291.png)

*This comparison shows exactly what mixed precision balances: real speed and memory gains without sacrificing the accuracy that genuinely matters.*

### 3.3 Important components

- torch.autocast which runs matrix multiplies and convolutions in 16-bit and keeps softmax and losses and reductions in FP32.
- FP32 master weights and optimizer state that the model keeps by default so tiny updates are not lost.
- torch.amp.GradScaler which scales the loss for FP16 training and skips any step whose gradients contain inf or nan.
- Tensor Cores on the GPU which give the actual speedup for 16-bit matrix math.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick the 16-bit type. Use BF16 if the GPU supports it and FP16 otherwise.
> - Run the forward pass and the loss inside torch.autocast.
> - For FP16 scale the loss with GradScaler and call backward. For BF16 call backward directly.
> - Unscale the gradients if you clip them. Then step the optimizer and update the scaler.

### 4.2 Internal processing

Inside autocast each operation checks a list. Operations like linear layers and matmul and conv run in 16-bit. Operations like softmax and log and exp and mse_loss and cross_entropy run in FP32. The weights themselves stay FP32 and autocast casts them on the fly. Backward runs in the same precision as forward for each operation. GradScaler multiplies the loss by a scale such as 65536. If any gradient comes out as inf or nan it skips that optimizer step and halves the scale. If many steps pass without overflow it doubles the scale again.

![Enabling automatic mixed precision for a training run most operations running in faster lower-precision 16-bit math sensitive operations automatically staying in full 32-bit precision training completes faster using meaningfully less GPU memory](../images/mixed-precision-training-amp/1785935944142-8817107.png)

*This flow is exactly the practical process behind using mixed precision training in PyTorch.*

### 4.3 Data flow

The main reasons to use mixed precision are faster training on GPUs with Tensor Cores and less memory for activations. That lets a larger batch or a longer sequence fit on the same GPU. The memory saving is mostly in activations. Weights and optimizer state stay in FP32 under standard AMP so a large model's parameter memory does not halve.

![Why use mixed precision training instead of full precision always including speeding up training significantly on modern GPU hardware using meaningfully less GPU memory for the same model and letting a larger batch size fit into the same available memory](../images/mixed-precision-training-amp/1785935946082-361409271.png)

*Recognizing these benefits together is exactly what a developer needs to see why mixed precision training is a standard technique on modern GPU hardware.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A large model needing faster training on limited GPU memory has automatic mixed precision applied across the training loop. Most computation runs in fast 16-bit precision with sensitive steps staying 32-bit letting training complete faster with a larger batch size fitting in memory.

![A large model needing faster training on limited GPU memory automatic mixed precision applied across the training loop most computation running in fast 16-bit precision sensitive steps staying 32-bit training completes faster with a larger batch size fitting in memory](../images/mixed-precision-training-amp/1785935947823-495064751.png)

*This end-to-end view is exactly how mixed precision training fits into a real GPU-constrained training pipeline.*

### 5.2 Component interaction

- The next lesson covers Distributed Training (DDP). DDP and mixed precision are almost always used together.
- The previous lesson on weight initialization keeps early activations at a sensible scale. That also keeps them inside FP16's range.
- It builds on GPU basics from the PyTorch Fundamentals module and on batch processing from the Data Loading module since the saved memory often goes into a larger batch.

### 5.3 Scalability considerations

Savings grow with model size because large models spend most of their time in big matrix multiplies. Very large language models also use techniques such as sharded optimizers and 8-bit or FP8 formats on the newest GPUs. Those build on the same idea of using fewer bits where it is safe.

### 5.4 Where it fits in production

Mixed precision is a standard part of production training. Most large language model training today uses BF16 mixed precision. FP16 with loss scaling is still common on older GPUs such as V100 and T4.

---

## 6. Examples

### 6.1 Beginner example

See the three formats side by side and watch FP16 underflow and overflow. This shows why loss scaling exists and why BF16 avoids it.

```python
import torch

for name, dtype in [("float32", torch.float32), ("float16", torch.float16), ("bfloat16", torch.bfloat16)]:
    info = torch.finfo(dtype)
    print(f"{name:9s} bits={info.bits}  max={info.max:.3e}  smallest normal={info.tiny:.3e}  eps={info.eps:.3e}")

tiny_grad = torch.tensor(1e-8)
print("1e-8 in float16:", tiny_grad.half().item())
print("1e-8 * 65536 in float16:", (tiny_grad * 65536).half().item())
print("1e-8 in bfloat16:", tiny_grad.bfloat16().item())
print("70000 in float16:", torch.tensor(70000.0).half().item())

```

Expected output:

```python
float32   bits=32  max=3.403e+38  smallest normal=1.175e-38  eps=1.192e-07
float16   bits=16  max=6.550e+04  smallest normal=6.104e-05  eps=9.766e-04
bfloat16  bits=16  max=3.390e+38  smallest normal=1.175e-38  eps=7.812e-03
1e-8 in float16: 0.0
1e-8 * 65536 in float16: 0.0006551742553710938
1e-8 in bfloat16: 1.0011717677116394e-08
70000 in float16: inf
```

A gradient of 1e-8 is lost in FP16 but survives after multiplying by 65536. That is exactly what GradScaler does. BF16 keeps 1e-8 without scaling but with less precision. FP16 also overflows to inf above 65504.

### 6.2 Intermediate example

Check which dtype each step gets inside autocast. This runs on CPU with BF16 or on a CUDA GPU with FP16.

```python
import torch
import torch.nn as nn

device = "cuda" if torch.cuda.is_available() else "cpu"
amp_dtype = torch.float16 if device == "cuda" else torch.bfloat16

model = nn.Linear(4, 1).to(device)
x = torch.rand(8, 4, device=device)
y = torch.rand(8, 1, device=device)

with torch.autocast(device_type=device, dtype=amp_dtype):
    predictions = model(x)
    loss = nn.functional.mse_loss(predictions, y)

print("Weights dtype:", model.weight.dtype)
print("Predictions dtype:", predictions.dtype)
print("Loss dtype:", loss.dtype)

```

Expected output on a machine without a CUDA GPU:

```python
Weights dtype: torch.float32
Predictions dtype: torch.bfloat16
Loss dtype: torch.float32
```

The linear layer ran in 16-bit but its weights are still FP32. The loss was computed in FP32 because autocast keeps losses at full precision. On a CUDA GPU the predictions line shows torch.float16 instead. To measure the speed and memory gain on a GPU time 100 steps with and without autocast and compare torch.cuda.max_memory_allocated().

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning a 1 billion parameter language model on A100 GPUs uses BF16 autocast with no GradScaler. Activations take about half the memory so they double the sequence length. They keep gradient clipping at 1.0 and log the loss every step. Earlier on V100 GPUs which lack BF16 they used FP16 with GradScaler for the same job.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training loop that picks BF16 or FP16 automatically. It uses GradScaler only for FP16 and clips gradients correctly. It runs on a CUDA GPU or on CPU.

```python
import torch
import torch.nn as nn


def pick_amp_settings():
    if torch.cuda.is_available():
        if torch.cuda.is_bf16_supported():
            return "cuda", torch.bfloat16
        return "cuda", torch.float16
    return "cpu", torch.bfloat16


def train_step(model, optimizer, loss_fn, scaler, x_batch, y_batch, device, amp_dtype):
    optimizer.zero_grad(set_to_none=True)
    with torch.autocast(device_type=device, dtype=amp_dtype):
        predictions = model(x_batch)
        loss = loss_fn(predictions, y_batch)

    scaler.scale(loss).backward()
    scaler.unscale_(optimizer)
    torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm=1.0)
    scaler.step(optimizer)
    scaler.update()
    return loss.item()


if __name__ == "__main__":
    torch.manual_seed(0)
    device, amp_dtype = pick_amp_settings()
    use_scaler = amp_dtype == torch.float16

    model = nn.Sequential(nn.Linear(16, 64), nn.ReLU(), nn.Linear(64, 1)).to(device)
    optimizer = torch.optim.AdamW(model.parameters(), lr=1e-2)
    loss_fn = nn.MSELoss()
    scaler = torch.amp.GradScaler(device, enabled=use_scaler)

    x = torch.randn(256, 16, device=device)
    y = x[:, :4].sum(dim=1, keepdim=True)

    print("Device:", device, "| autocast dtype:", amp_dtype, "| GradScaler on:", use_scaler)
    for step in range(1, 201):
        loss_value = train_step(model, optimizer, loss_fn, scaler, x, y, device, amp_dtype)
        if step in (1, 100, 200):
            print(f"step {step:3d}  loss {loss_value:.4f}")
    print("Parameters stay in:", next(model.parameters()).dtype)

```

Expected output on a machine without a CUDA GPU (on a GPU the first line changes and the loss values differ slightly):

```python
Device: cpu | autocast dtype: torch.bfloat16 | GradScaler on: False
step   1  loss 4.6692
step 100  loss 0.0009
step 200  loss 0.0001
Parameters stay in: torch.float32
```

### 7.2 Code explanation

- pick_amp_settings chooses BF16 when the GPU supports it and FP16 otherwise. CPU autocast supports BF16.
- torch.autocast with the chosen device_type and dtype wraps only the forward pass and the loss. Backward is called outside it.
- torch.amp.GradScaler with enabled=use_scaler replaces the older torch.cuda.amp.GradScaler which is deprecated. With enabled=False all its methods pass values through unchanged so the same loop works for BF16.
- scaler.unscale_(optimizer) divides the gradients by the scale before clip_grad_norm_. Without it you would clip scaled gradients against the wrong threshold.
- scaler.step skips the optimizer step if any gradient is inf or nan and scaler.update adjusts the scale for the next step.
- The last line shows the parameters are still FP32. Only the computation used 16-bit.

### 7.3 Best coding practices

- Prefer BF16 on GPUs that support it. Use FP16 with GradScaler on older GPUs.
- Use torch.autocast and torch.amp.GradScaler. The torch.cuda.amp versions are deprecated.
- Wrap only the forward pass and loss in autocast. Do not call .half() on the whole model for training.
- Call scaler.unscale_(optimizer) before gradient clipping.
- Save scaler.state_dict() in checkpoints together with the model and optimizer.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing torch.autocast and torch.amp.GradScaler.
- PyTorch Lightning which comes later in the PyTorch Ecosystem module. Trainer(precision="bf16-mixed") or Trainer(precision="16-mixed") turns it on.
- Hugging Face Transformers where TrainingArguments has bf16=True and fp16=True flags.

### 8.2 Frameworks

Hugging Face Accelerate and DeepSpeed and PyTorch FSDP all support BF16 and FP16 mixed precision through a configuration option.

### 8.3 Tools

nvidia-smi shows GPU memory use. torch.cuda.max_memory_allocated() measures peak memory inside your script. The PyTorch profiler shows whether matrix multiplies run on Tensor Cores.

### 8.4 When to use each

Use BF16 autocast on Ampere and newer NVIDIA GPUs and on TPUs. Use FP16 autocast with GradScaler on Volta and Turing GPUs such as V100 and T4. Older GPUs without Tensor Cores gain little speed though they still save memory.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Matrix math on Tensor Cores runs several times faster in 16-bit than in FP32.
- Activations use about half the memory so larger batches or longer sequences fit.
- Final accuracy usually matches FP32 training when done correctly.

### 9.2 Drawbacks

- FP16 can underflow or overflow without loss scaling and may produce nan losses.
- BF16 has only about 2 to 3 decimal digits so a few operations such as large sums need FP32. Autocast handles the common ones.
- GPUs without Tensor Cores see little speedup.
- Weights and optimizer state stay FP32 so parameter memory does not shrink under standard AMP.

### 9.3 Trade-offs

Mixed precision trades a little numerical precision for large gains in speed and memory. Autocast and FP32 master weights manage that precision loss carefully. BF16 removes most of the risk on hardware that supports it.

### 9.4 Common mistakes

- Using FP16 autocast without GradScaler so small gradients silently become zero.
- Clipping gradients before calling scaler.unscale_.
- Calling model.half() and training fully in FP16 without FP32 master weights.
- Calling backward inside the autocast block for no reason or wrapping the optimizer step in it.
- Expecting a big speedup on GPUs without Tensor Cores.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice turns mixed precision on for any sizable training run on modern GPUs. BF16 is the default for large language model training and FP16 with loss scaling is used where BF16 is not available.

### 10.2 Optimization techniques

Use FP16 with GradScaler or use BF16 without it. Keep tensor sizes such as hidden size and batch size multiples of 8 so Tensor Cores are fully used.

### 10.3 Performance recommendations

Spend the saved memory on a larger batch or a longer sequence. If you increase the batch size also revisit the learning rate.

---

## 11. Real Company Usage

### 11.1 NVIDIA and Baidu

The 2018 paper Mixed Precision Training by researchers from NVIDIA and Baidu introduced the recipe AMP uses today. It keeps FP32 master weights and does FP16 math with loss scaling.

### 11.2 Google

The bfloat16 format was developed at Google Brain and is the native training format on Google's TPUs. NVIDIA added BF16 support to its GPUs starting with the Ampere generation.

### 11.3 Large language model training

Most public reports on training large open language models describe BF16 mixed precision. Libraries such as Hugging Face Transformers and DeepSpeed expose it as a single flag.

### 11.4 Production architecture

A typical production training job sets the precision once in its config. It logs the GradScaler scale and any skipped steps for FP16 and stores the scaler state in every checkpoint.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add mixed precision to a training loop and measure its effect.

### 12.2 Step-by-step implementation

1. Take the training loop from section 7.1 and run it once with autocast removed to get an FP32 baseline.
2. Run it with autocast on and compare the final loss.
3. On a CUDA GPU time 100 steps of a larger model in both modes and compare torch.cuda.max_memory_allocated().
4. Force FP16 and remove GradScaler and watch whether the loss stalls or turns into nan.
5. Print scaler.get_scale() every 50 steps in the FP16 run to see the scale change.

### 12.3 Production-ready approach

A production-ready approach chooses BF16 or FP16 based on the hardware. It uses GradScaler only for FP16 and unscales before clipping. It saves the scaler state in checkpoints and spends the memory saving on a larger batch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is FP16 autocast without GradScaler. Small gradients become zero and the model trains poorly without any error. Another common bug is clipping gradients that are still scaled so clipping never triggers or always triggers.

### 13.2 Debugging techniques

When the loss becomes nan under FP16 check for overflow first. Look for very large activations and for a scale from scaler.get_scale() that keeps dropping. Try BF16 if the hardware supports it. If accuracy is worse than FP32 confirm that the loss is computed inside autocast so it runs in FP32.

### 13.3 Monitoring

Monitor step time and peak GPU memory with and without mixed precision. For FP16 also log the loss scale and the number of skipped steps.

### 13.4 Logging

Log the precision mode and the PyTorch version for every run. Precision choices can change results slightly so you need them to reproduce a run.

### 13.5 Security

Precision has no direct security impact. Record the precision used in training and in serving so that a later accuracy difference between the two can be explained.

### 13.6 Cost optimization

Mixed precision training directly reduces both training time and required GPU memory translating into meaningful infrastructure cost savings at scale.

---

## 14. Summary

### 14.1 Key takeaways

- Mixed precision runs most computation in 16-bit and keeps sensitive operations and weights in FP32.
- FP16 has a small range and needs loss scaling with GradScaler. BF16 has FP32's range and does not.
- It speeds up training on GPUs with Tensor Cores and roughly halves activation memory.

### 14.2 Important points to remember

- Use torch.autocast and torch.amp.GradScaler. The torch.cuda.amp names are deprecated.
- Unscale before clipping and save the scaler state in checkpoints.
- Spend the saved memory on a larger batch or longer sequences.
- The next lesson covers Distributed Training (DDP) across multiple GPUs.

### 14.3 Quick revision

Mixed precision training runs most math in FP16 or BF16 while weights and sensitive operations stay in FP32. Use GradScaler with FP16 and prefer BF16 where the GPU supports it. The next lesson covers Distributed Training (DDP) across multiple GPUs.

