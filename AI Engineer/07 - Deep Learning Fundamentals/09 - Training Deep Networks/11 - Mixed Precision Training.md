# Mixed Precision Training

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/mixed-precision-training

The previous lesson covered early stopping deciding exactly when to stop training. Mixed precision training takes a different approach to efficiency making every remaining training step run faster by using lower-precision numbers where it is safe to do so.

![Full precision numbers replaced with lower precision where safe giving faster training with similar accuracy](../images/mixed-precision-training/1785843259423-401290970.png)

*This is exactly what mixed precision training does: it uses lower precision numbers where safe to speed up training without hurting accuracy much.*

---

## 1. Introduction

### 1.1 What is it?

Mixed precision training runs most of the heavy maths such as matrix multiplications in a 16 bit number format while keeping the master copy of the weights and a few sensitive operations in 32 bit float32. Each 16 bit number takes 2 bytes instead of 4 so activations use about half the memory and GPU Tensor Cores process 16 bit maths several times faster.

There are two 16 bit formats and the difference matters. float16 also called FP16 or half precision has more precision but a tiny range: anything above 65,504 overflows and very small gradients round to zero. bfloat16 also called BF16 keeps the same range as float32 but with less precision. BF16 is the usual choice on newer hardware such as NVIDIA A100 H100 and RTX 30 series or later and on Google TPUs. FP16 is used on older GPUs such as the T4 common in Google Colab.

### 1.2 Why does it exist?

Mixed precision training exists because lower-precision numbers use less memory and compute faster on modern hardware without meaningfully hurting model quality when applied carefully.

### 1.3 Why should you learn it?

Mixed precision training is a standard technique for speeding up large-scale deep learning training directly relevant to training the large models covered in later modules of this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Rounding prices to the nearest dollar for a quick mental estimate is faster and good enough for most everyday decisions while exact cents still matter for a final receipt. Mixed precision training applies this same idea using quick approximate numbers most of the time and exact ones only when it truly matters.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a large model wants to reduce training time and memory usage without sacrificing model quality. Mixed precision training offers exactly this faster and more memory-efficient training with results comparable to full precision.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without mixed precision training large-scale model training would take longer and require more memory than necessary given that most calculations do not actually need full precision.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| float32 (FP32) | The standard 32 bit floating point format. 4 bytes per number |
| float16 (FP16) | A 16 bit format with a small range up to 65,504 and more precision bits. Needs loss scaling |
| bfloat16 (BF16) | A 16 bit format with the same range as float32 but fewer precision bits. Usually needs no loss scaling |
| Autocast | A context that runs each operation in the 16 bit format when it is safe and keeps others in float32 |
| Loss scaling | Multiplying the loss by a large factor before backward so tiny FP16 gradients do not round to zero then dividing the gradients back |

### 3.2 Fundamental principles

Full precision numbers are very accurate but use more memory. 16 bit numbers use half the memory and compute faster but are less accurate. The two 16 bit formats fail in different ways. FP16 fails on range: a gradient of 0.00000001 becomes exactly 0. BF16 fails on precision: 1 + 0.001 rounds back to 1. Mixed precision avoids both by doing the heavy maths in 16 bit while weight updates and sums such as losses and softmax normalisation stay in float32.

![Full precision being very accurate but using more memory versus half precision being slightly less accurate but using less memory both showing why choosing the right precision matters](../images/mixed-precision-training/1785764418821-637662513.png)

*This trade-off between accuracy and efficiency is exactly what mixed precision training is designed to balance well.*

### 3.3 Important components

- 16 bit numbers used for matrix multiplications and convolutions which are most of the compute.
- float32 master weights so that many small updates are not rounded away.
- float32 for precision sensitive operations such as loss functions softmax and normalisation layers. Autocast handles this list automatically.
- Loss scaling for FP16 only. PyTorch's GradScaler picks the scale factor automatically and lowers it whenever it sees overflow.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Keep the model weights in float32.
> - Run the forward pass inside autocast so matrix multiplications run in FP16 or BF16.
> - With FP16 multiply the loss by a scale factor before backpropagation so small gradients survive. With BF16 skip this step.
> - Divide the gradients back by the same factor. If any gradient is inf or nan skip this update and lower the scale.
> - Update the float32 weights with the optimizer as usual.

### 4.2 Internal processing

Internally PyTorch autocast keeps lists of operations. Operations on the lower precision list such as linear layers matmul and convolutions get their inputs cast to the 16 bit type. Operations on the float32 list such as many loss functions softmax and layer norm run in float32. The weights themselves stay float32 and are cast on the fly so the gradients and the optimizer update are float32 too.

### 4.3 Data flow

Data flows through most of the network in half precision converting to full precision only at specific points like weight updates where accuracy matters most.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Most calculations run in fast half precision while sensitive calculations stay in accurate full precision. This combination gives speed and memory savings while keeping training stable.

![Most calculations running in fast half precision sensitive calculations staying in accurate full precision and this combination giving speed and memory savings while keeping training stable](../images/mixed-precision-training/1785764420338-396492795.png)

*This careful mixing rather than using one precision everywhere is exactly what gives the technique its name.*

### 5.2 Component interaction

- Mixed precision training works alongside any optimizer covered in an earlier module since the optimizer still updates float32 weights.
- It interacts with gradient clipping covered in an earlier module. With FP16 the gradients are still multiplied by the scale factor after backward so you must call scaler.unscale_(optimizer) before clip_grad_norm_ or the clipping threshold is meaningless.
- This closes out the training mechanics covered in this module before moving to evaluation metrics next.

### 5.3 Scalability considerations

Mixed precision training's benefits become more significant at larger model and batch sizes where memory and compute savings matter most.

### 5.4 Where it fits in production

Mixed precision training is standard practice for training large models in production especially on modern hardware designed to accelerate half precision computation.

---

## 6. Examples

### 6.1 Beginner example

This example shows the numbers behind the whole idea: the range and precision of each format and what happens to a tiny gradient.

```python
import torch

for dtype in [torch.float32, torch.float16, torch.bfloat16]:
    info = torch.finfo(dtype)
    print(f"{str(dtype):<15} bytes {info.bits // 8}  max {info.max:.3g}  smallest normal {info.tiny:.3g}  step near 1.0 {info.eps:.3g}")

tiny_grad = torch.tensor(1e-8)
print("1e-8 in float16:", tiny_grad.half().item())
print("1e-8 x 65536 in float16:", (tiny_grad * 65536).half().item())
print("1e-8 in bfloat16:", tiny_grad.bfloat16().item())
print("1 + 0.001 in bfloat16:", (torch.tensor(1.0) + 0.001).bfloat16().item())

```

Output:

```text
torch.float32   bytes 4  max 3.4e+38  smallest normal 1.18e-38  step near 1.0 1.19e-07
torch.float16   bytes 2  max 6.55e+04  smallest normal 6.1e-05  step near 1.0 0.000977
torch.bfloat16  bytes 2  max 3.39e+38  smallest normal 1.18e-38  step near 1.0 0.00781
1e-8 in float16: 0.0
1e-8 x 65536 in float16: 0.0006551742553710938
1e-8 in bfloat16: 1.0011717677116394e-08
1 + 0.001 in bfloat16: 1.0
```

FP16 cannot hold 1e-8 so that gradient becomes exactly zero and the weight stops learning. After multiplying by 65,536 it survives which is exactly what loss scaling does. BF16 holds 1e-8 fine because it has the float32 range but its step near 1.0 is 0.0078 so adding 0.001 to 1 changes nothing. That is why the weights themselves must stay in float32.

### 6.2 Intermediate example

This example runs on any computer. It uses CPU autocast with bfloat16 to show which tensors change type and which do not.

```python
import torch
import torch.nn as nn

model = nn.Linear(8, 1)
x = torch.randn(4, 8)
y = torch.randn(4, 1)

with torch.autocast(device_type="cpu", dtype=torch.bfloat16):
    out = model(x)
    loss = nn.functional.mse_loss(out.float(), y)

print("weight dtype:", model.weight.dtype)
print("output dtype inside autocast:", out.dtype)
print("loss dtype:", loss.dtype)
loss.backward()
print("gradient dtype:", model.weight.grad.dtype)

```

Output:

```text
weight dtype: torch.float32
output dtype inside autocast: torch.bfloat16
loss dtype: torch.float32
gradient dtype: torch.float32
```

The linear layer ran in bfloat16 but the weights and their gradients are float32. Calling .float() before the loss keeps the loss calculation in full precision. This is the mixed in mixed precision.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Most large language models today are trained in BF16 mixed precision. Newer runs go further. DeepSeek-V3 published in December 2024 used FP8 for most of its matrix multiplications with higher precision kept for sensitive parts and reported this as one of the reasons its training cost was low.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of mixed precision training with the current PyTorch API. It uses BF16 when the hardware supports it and falls back to FP16 with a GradScaler on older GPUs such as the T4. On a computer without a GPU it runs with BF16 on the CPU so you can try it anywhere.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
device = "cuda" if torch.cuda.is_available() else "cpu"
use_fp16 = device == "cuda" and not torch.cuda.is_bf16_supported(including_emulation=False)
amp_dtype = torch.float16 if use_fp16 else torch.bfloat16

X = torch.randn(512, 20, device=device)
y = X @ torch.randn(20, 1, device=device)

model = nn.Sequential(nn.Linear(20, 64), nn.ReLU(), nn.Linear(64, 1)).to(device)
optimizer = torch.optim.AdamW(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()
scaler = torch.amp.GradScaler(device, enabled=use_fp16)

for step in range(1, 201):
    with torch.autocast(device_type=device, dtype=amp_dtype):
        predictions = model(X)
    loss = loss_fn(predictions.float(), y)

    optimizer.zero_grad()
    scaler.scale(loss).backward()
    scaler.unscale_(optimizer)
    torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm=1.0)
    scaler.step(optimizer)
    scaler.update()
    if step % 50 == 0:
        print(f"step {step}: loss {loss.item():.4f}")

print("device:", device, "| autocast dtype:", amp_dtype, "| loss scaling:", use_fp16)
print("weights stay in", model[0].weight.dtype)

```

Output on a CPU:

```text
step 50: loss 0.0190
step 100: loss 0.0027
step 150: loss 0.0009
step 200: loss 0.0005
device: cpu | autocast dtype: torch.bfloat16 | loss scaling: False
weights stay in torch.float32
```

### 7.2 Code explanation

- torch.autocast(device_type=..., dtype=...) is the current API. The older torch.cuda.amp.autocast() and torch.cuda.amp.GradScaler() still appear in many tutorials but are deprecated in favour of torch.autocast and torch.amp.GradScaler("cuda").
- Only the forward pass is inside autocast. backward() is called outside it and automatically uses matching types.
- GradScaler is enabled only for FP16. With enabled=False every scaler call simply passes through so the same loop works for BF16.
- scaler.unscale_(optimizer) divides the gradients back before clip_grad_norm_ so clipping sees the real gradient size.
- is_bf16_supported(including_emulation=False) checks for native BF16 so a T4 correctly falls back to FP16 instead of slow emulated BF16.
- scaler.step skips the update if it finds inf or nan gradients and scaler.update adjusts the scale factor for the next step.
- The last line confirms the weights stay in float32 the whole time.

### 7.3 Best coding practices

- Use the framework's automatic mixed precision tools rather than casting tensors by hand.
- Prefer BF16 when the GPU supports it. Use FP16 with GradScaler only on GPUs without BF16 support.
- Do not call .half() on the whole model for training. That puts the weights in FP16 too and small updates get rounded away.
- Unscale gradients before clipping them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing torch.autocast and torch.amp.GradScaler for automatic mixed precision.
- Keras providing mixed precision policies such as keras.mixed_precision.set_global_policy("mixed_bfloat16") or "mixed_float16".
- Hugging Face Trainer and Accelerate providing a single bf16=True or fp16=True option or mixed_precision="bf16".
- NVIDIA Transformer Engine adding FP8 training on Hopper and newer GPUs.

### 8.2 Frameworks

Most major deep learning frameworks provide automatic mixed precision support minimizing the manual work needed to adopt it.

### 8.3 Tools

Hardware monitoring tools can confirm whether half precision computation is actually being utilized during training.

### 8.4 When to use each

Use mixed precision training whenever the hardware supports it and memory or speed is a meaningful constraint that is common for large models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces memory usage allowing larger models or batch sizes to fit on the same hardware.
- Speeds up training on hardware optimized for half precision computation.

### 9.2 Drawbacks

- FP16 needs loss scaling to avoid underflow and can still overflow above 65,504.
- BF16 has low precision so accumulations and weight updates must stay in float32.
- Speed benefits depend on hardware with 16 bit Tensor Cores. On a CPU or an old GPU it may be no faster.

### 9.3 Trade-offs

Mixed precision training trades a small amount of implementation complexity for meaningful speed and memory improvements a trade that has become standard for large-scale training.

### 9.4 Common mistakes

- Skipping loss scaling with FP16 which can cause small gradients to disappear entirely.
- Converting the whole model with .half() instead of using autocast.
- Assuming mixed precision always speeds things up when older hardware may not accelerate 16 bit computation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses automatic mixed precision tools provided by major frameworks rather than manually managing precision.

### 10.2 Optimization techniques

Check what your GPU supports before choosing a format. torch.cuda.is_bf16_supported(including_emulation=False) returns True only on GPUs with native BF16 such as Ampere and newer NVIDIA GPUs like A100 H100 and RTX 30 or 40 series. Without that argument it can also return True when BF16 is only emulated and slow. Older GPUs such as V100 and T4 support fast FP16 but not native BF16.

### 10.3 Performance recommendations

Combine mixed precision training with an appropriately larger batch size covered earlier in this module to make full use of the memory savings.

---

## 11. Real Company Usage

### 11.1 NVIDIA and Baidu: the original method

The 2018 paper Mixed Precision Training by researchers from NVIDIA and Baidu introduced the recipe used today: FP16 compute float32 master weights and loss scaling. It showed matching accuracy on image speech and language models.

### 11.2 Google: bfloat16

The bfloat16 format was developed at Google Brain and is supported natively by Google TPUs. Keeping the float32 range is what lets TPU training run in 16 bit without loss scaling.

### 11.3 DeepSeek: FP8 training

The DeepSeek-V3 technical report describes an FP8 mixed precision framework used to train the 671 billion parameter model. It keeps master weights and some sensitive operations in higher precision which is the same mixed idea pushed one step further.

### 11.4 Production architecture

Mixed precision training is a standard near-universal practice in production large-scale model training pipelines.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model with and without mixed precision and compare training speed and memory usage.

### 12.2 Step-by-step implementation

1. Train a moderately sized model using standard full precision training.
2. Train an identical model using automatic mixed precision.
3. Compare training time and memory usage between the two.
4. Confirm final validation performance remains comparable between both versions.

### 12.3 Production-ready approach

A production-ready approach uses automatic mixed precision training by default on supported hardware for large models where speed and memory matter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training in FP16 without loss scaling which can make training silently stop learning because gradients round to zero. Another is loss becoming nan in FP16 because an activation overflowed the 65,504 limit. Switching to BF16 if the hardware supports it usually fixes both.

### 13.2 Debugging techniques

If mixed precision training becomes unstable first run a few hundred steps in plain float32 to confirm the problem is precision related. With FP16 log scaler.get_scale(). A scale that keeps falling means gradients overflow every step.

### 13.3 Monitoring

Monitor loss and gradient values closely when first adopting mixed precision training to confirm stability.

### 13.4 Logging

Log whether mixed precision training was used alongside training speed and memory usage for easy comparison across experiments.

### 13.5 Security

Mixed precision has no security risk of its own. One related point is that 16 bit results differ slightly from float32 results. If a model's output feeds a strict threshold such as a content safety filter re check that threshold after changing precision.

### 13.6 Cost optimization

Mixed precision training directly reduces training time and memory requirements translating into meaningful compute cost savings at scale.

---

## 14. Summary

### 14.1 Key takeaways

- Mixed precision training runs heavy maths in a 16 bit format while weights and sensitive operations stay in float32.
- It roughly halves activation memory and speeds up training on GPUs with Tensor Cores.
- FP16 needs loss scaling. BF16 has the float32 range and usually does not.

### 14.2 Important points to remember

- Use torch.autocast and torch.amp.GradScaler not the deprecated torch.cuda.amp versions.
- Prefer BF16 when the hardware supports it.
- This closes out the training mechanics covered in this module.

### 14.3 Quick revision

Mixed precision training speeds up training and cuts memory by running most calculations in FP16 or BF16 while keeping the weights in float32 with loss scaling needed for FP16. This closes out training deep networks. The next module covers evaluation metrics the tools used to measure how good a trained model actually is.

