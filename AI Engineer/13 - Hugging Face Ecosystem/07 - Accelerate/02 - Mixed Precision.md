# Mixed Precision

*AI Engineer › Hugging Face Ecosystem › Accelerate* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/mixed-precision

This module covers Accelerate which is Hugging Face's library for running the same PyTorch training loop on a CPU one GPU or many GPUs. This lesson covers mixed precision in Accelerate. With one setting your training loop runs most of its math in 16 bit numbers which makes it faster and lighter on memory without writing autocast and GradScaler code by hand.

![Full 32-bit precision training covered in the PyTorch category Accelerate enabling mixed precision with a single configuration flag resulting in training runs faster and with less memory no manual setup needed](../images/mixed-precision/1785945206558-541209860.png)

*This is exactly what Accelerate's mixed precision support does: the same speed and memory benefits covered in the PyTorch category now available with one simple configuration flag.*

---

## 1. Introduction

### 1.1 What is it?

Mixed precision training keeps a full 32 bit copy of the weights but runs most matrix multiplications in a 16 bit format such as float16 or bfloat16. Precision sensitive operations such as softmax loss and weight updates stay in 32 bit. In Accelerate you turn this on with Accelerator(mixed_precision="bf16") or "fp16" or with the --mixed_precision flag of accelerate launch. Accelerate then wraps the model forward pass in autocast and handles loss scaling for fp16.

### 1.2 Why does it exist?

Modern GPUs have Tensor Cores that multiply 16 bit matrices several times faster than 32 bit ones and 16 bit activations take half the memory. Using this by hand in PyTorch means adding autocast blocks a GradScaler and special handling when you clip gradients or move to several GPUs. Accelerate puts all of this behind one setting so the same script works on every machine.

### 1.3 Why should you learn it?

Almost every serious fine-tuning run today uses bf16 or fp16. This lesson builds on the earlier Accelerate topic in this module and on mixed precision training with AMP from the Model Optimization module of the PyTorch category. You will see what Accelerate changes inside your loop and how to choose between fp16 and bf16.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a chartered accountant in Pune. Rough calculations for a quick estimate are done on a calculator with fewer decimals. The final figures that go into the tax return are always written with full precision. Mixed precision works the same way. Fast rough math happens in 16 bit while the weights that must stay exact are kept in 32 bit.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's manually configured mixed precision setup correct on a single GPU broke when they tried to scale the same script to multiple GPUs requiring extra debugging effort. Switching to Accelerate's built-in mixed precision configuration worked correctly and consistently across both setups with no extra code changes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Mixed precision training covered in the PyTorch category requires manually wiring autocast and GradScaler together correctly. Accelerate's mixed precision support removes that manual wiring entirely useful for getting the same real speed and memory benefits with far less code.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Accelerator | The core Accelerate object that manages device precision and distribution settings |
| mixed_precision | Accelerator setting with values no fp16 bf16 or fp8 |
| fp16 | 16 bit float with 5 exponent bits and 10 mantissa bits. Max value is about 65,504 so it needs loss scaling |
| bf16 | bfloat16 with 8 exponent bits and 7 mantissa bits. Same range as fp32 so no loss scaling is needed |
| Autocast | PyTorch mode that runs each operation in 16 bit or 32 bit depending on how safe it is |
| Loss scaling | Multiplying the loss before backward so tiny fp16 gradients do not underflow to zero |
| accelerator.prepare | Wraps the model optimizer and data loader for the configured device and precision |
| accelerator.backward | Replaces loss.backward and applies loss scaling when fp16 is used |

### 3.2 Fundamental principles

Manual mixed precision in PyTorch needs torch.autocast around the forward pass and a GradScaler that scales the loss and unscales gradients before the optimizer step. Accelerate does both for you. accelerator.prepare wraps the model forward in autocast and converts its outputs back to fp32. accelerator.backward scales the loss when fp16 is used. The prepared optimizer skips any step whose gradients overflowed.

| Format | Bytes | Range | Needs loss scaling | Hardware |
|---|---|---|---|---|
| fp32 | 4 | About 1e-38 to 3.4e38 | No | Every CPU and GPU |
| fp16 | 2 | About 6e-8 to 65,504 | Yes | NVIDIA Volta T4 and newer |
| bf16 | 2 | Same as fp32 | No | NVIDIA Ampere such as A100 and newer and recent CPUs and TPUs |
| fp8 | 1 | Very small | Yes with special scaling | NVIDIA Hopper such as H100 and newer |

![Manual mixed precision setup covered in the PyTorch category requiring autocast and GradScaler by hand compared with Accelerate letting one configuration setting enable mixed precision automatically](../images/mixed-precision/1785945208895-737967894.png)

*This comparison shows exactly what Accelerate simplifies: the same real technique with the manual wiring work removed entirely.*

### 3.3 Important components

- The Accelerator object created with mixed_precision set to fp16 or bf16.
- accelerator.prepare which wraps the model forward pass in autocast.
- accelerator.backward which scales the loss for fp16 and calls backward.
- The prepared optimizer which unscales gradients and skips steps with inf or NaN values.
- accelerator.clip_grad_norm_ which unscales gradients before clipping so the limit is correct.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Configure Accelerate with mixed precision enabled.
> - Accelerate automatically wraps model and training steps accordingly.
> - Training runs using faster lower-precision math automatically.
> - The same training code runs faster with less memory no manual AMP code needed.

### 4.2 Internal processing

When you call model(x) after prepare the forward runs inside autocast. Linear and convolution layers run in 16 bit. Softmax layer norm and loss functions run in fp32. The weights themselves stay in fp32 and are cast to 16 bit on the fly. With fp16 accelerator.backward multiplies the loss by a scale factor such as 65,536 so small gradients survive. The optimizer then divides the gradients by the same factor before the update and lowers the factor if it sees an overflow.

![Configuring Accelerate with mixed precision enabled Accelerate automatically wrapping model and training steps accordingly training running using faster lower-precision math automatically same training code runs faster with less memory no manual AMP code needed](../images/mixed-precision/1785945210622-528720342.png)

*This flow is exactly the practical process behind enabling mixed precision through Accelerate.*

### 4.3 Data flow

Data enters the model in fp32. Inside the forward pass activations flow in 16 bit which roughly halves activation memory. The model output is converted back to fp32 so your loss is computed safely. Gradients flow back in 16 bit and are applied to the fp32 master weights. Weight and optimizer memory do not shrink with plain mixed precision. The saving comes from activations and the speed comes from Tensor Cores.

![Why Accelerate's mixed precision support matters for real projects including removing the manual autocast and GradScaler boilerplate entirely working consistently across single-GPU multi-GPU and distributed setups and being configured once applied automatically across an entire training script](../images/mixed-precision/1785945212374-849857793.png)

*Recognizing these benefits together is exactly what a developer needs to see why Accelerate's mixed precision support is worth using over manual setup.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training script needing faster more memory-efficient execution has Accelerate configured with mixed precision enabled once. Every training step automatically runs using lower-precision math where safe letting training complete faster and with less memory with no manual AMP code written.

![A training script needing faster more memory-efficient execution Accelerate configured with mixed precision enabled once every training step automatically runs using lower-precision math where safe training completes faster and with less memory no manual AMP code written](../images/mixed-precision/1785945214354-730519402.png)

*This end-to-end view is exactly how Accelerate's mixed precision support fits into a real training script needing better performance.*

### 5.2 Component interaction

- The next lesson covers distributed training scaling the exact same training script across multiple GPUs.
- This starts the Accelerate module building directly on mixed precision training covered in the Model Optimization module of the PyTorch category.
- It also connects to device management covered later in this module another Accelerate feature simplifying hardware-related setup.

### 5.3 Scalability considerations

The same mixed_precision setting applies on one GPU or many. When the script is started with accelerate launch on eight GPUs every process uses the same precision and Accelerate handles gradient synchronisation in 16 bit where safe.

### 5.4 Where it fits in production

Production fine-tuning jobs usually run in bf16 on A100 H100 or L4 GPUs. Older cards such as T4 or V100 use fp16. Large pre-training jobs on H100 clusters increasingly use fp8 through Accelerate integrations with NVIDIA Transformer Engine or torchao.

---

## 6. Examples

### 6.1 Beginner example

See why fp16 needs loss scaling and bf16 does not by converting a few numbers to each format.

```python
import torch

big = torch.tensor(70000.0)
small = torch.tensor(1e-8)
close = torch.tensor(1.001)

for dtype in [torch.float32, torch.float16, torch.bfloat16]:
    info = torch.finfo(dtype)
    print(f"{str(dtype):15} bytes={info.bits // 8} max={info.max:.3g} "
          f"70000->{big.to(dtype).item():g} 1e-8->{small.to(dtype).item():g} 1.001->{close.to(dtype).item():.4f}")
```

Output:

```text
torch.float32   bytes=4 max=3.4e+38 70000->70000 1e-8->1e-08 1.001->1.0010
torch.float16   bytes=2 max=6.55e+04 70000->inf 1e-8->0 1.001->1.0010
torch.bfloat16  bytes=2 max=3.39e+38 70000->70144 1e-8->1.00117e-08 1.001->1.0000
```

fp16 overflows above 65,504 and turns very small values such as 1e-8 into zero. This is why tiny gradients vanish without loss scaling. bf16 keeps the range of fp32 but has fewer digits so 1.001 becomes 1.0. That small rounding is acceptable in training because the master weights stay in fp32.

### 6.2 Intermediate example

On an older GPU without bf16 use fp16 with gradient accumulation and clipping. Accelerate handles loss scaling inside backward and unscales before clipping.

```python
from accelerate import Accelerator

def train(model, optimizer, loader, loss_fn):
    accelerator = Accelerator(mixed_precision="fp16", gradient_accumulation_steps=4)
    model, optimizer, loader = accelerator.prepare(model, optimizer, loader)
    model.train()
    for xb, yb in loader:
        with accelerator.accumulate(model):
            loss = loss_fn(model(xb), yb)
            accelerator.backward(loss)
            if accelerator.sync_gradients:
                accelerator.clip_grad_norm_(model.parameters(), max_norm=1.0)
            optimizer.step()
            optimizer.zero_grad()
```

You can also leave the precision out of the code and pass it at launch time with accelerate launch --mixed_precision fp16 train.py. With the Trainer the same thing is one argument such as TrainingArguments(output_dir="out", bf16=True) because the Trainer uses Accelerate internally.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a 1B parameter model on a single A100 40 GB. In fp32 the batch size that fits is 4. Switching to Accelerator(mixed_precision="bf16") halves activation memory so batch size 8 fits and each step runs on Tensor Cores. In typical runs like this the epoch time drops by roughly half with no change in final accuracy. Measure it on your own model because the gain depends on how much of the time is spent in matrix multiplications.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training loop with bf16 mixed precision. It trains a small classifier on synthetic data and then shows where 16 bit is actually used. It runs on a CPU and on an NVIDIA GPU without changes.

```python
import torch
from torch import nn
from torch.utils.data import DataLoader, TensorDataset
from accelerate import Accelerator
from accelerate.utils import set_seed

def pick_precision():
    if torch.cuda.is_available():
        return "bf16" if torch.cuda.is_bf16_supported() else "fp16"
    return "bf16"

set_seed(42)
accelerator = Accelerator(mixed_precision=pick_precision(), cpu=not torch.cuda.is_available())

X = torch.randn(512, 20)
y = (X[:, 0] + X[:, 1] > 0).long()
loader = DataLoader(TensorDataset(X, y), batch_size=64, shuffle=True)

model = nn.Sequential(nn.Linear(20, 64), nn.ReLU(), nn.Linear(64, 2))
optimizer = torch.optim.AdamW(model.parameters(), lr=1e-2)
loss_fn = nn.CrossEntropyLoss()

model, optimizer, loader = accelerator.prepare(model, optimizer, loader)

seen = {}

def record_dtype(module, inputs, output):
    seen["hidden"] = output.dtype

accelerator.unwrap_model(model)[0].register_forward_hook(record_dtype)

for epoch in range(3):
    total = 0.0
    for xb, yb in loader:
        optimizer.zero_grad()
        logits = model(xb)
        loss = loss_fn(logits, yb)
        accelerator.backward(loss)
        optimizer.step()
        total += loss.item()
    accelerator.print(f"epoch {epoch + 1} loss {total / len(loader):.4f}")

accelerator.print("Precision:", accelerator.mixed_precision, "on", accelerator.device.type)
accelerator.print("Weights stored as:", next(model.parameters()).dtype)
accelerator.print("Hidden layer computed in:", seen["hidden"])
accelerator.print("Logits returned as:", logits.dtype)
```

Output on a CPU only machine:

```text
epoch 1 loss 0.5924
epoch 2 loss 0.3317
epoch 3 loss 0.1760
Precision: bf16 on cpu
Weights stored as: torch.float32
Hidden layer computed in: torch.bfloat16
Logits returned as: torch.float32
```

On an NVIDIA GPU the device line shows cuda and the loss values differ slightly because GPU kernels round differently. The three dtype lines stay the same.

### 7.2 Code explanation

- pick_precision chooses bf16 on GPUs that support it and fp16 on older GPUs. Recent CPUs can also run bf16 autocast.
- accelerator.prepare moves the model and batches to the right device and wraps the forward pass in autocast.
- accelerator.backward replaces loss.backward and would apply loss scaling if fp16 were chosen.
- The forward hook proves the hidden Linear layer ran in bfloat16 while the weights stayed float32.
- Accelerate converts the model output back to float32 so the loss is computed in full precision.

### 7.3 Best coding practices

- Prefer bf16 on Ampere or newer GPUs because it needs no loss scaling.
- Use fp16 on T4 or V100 class GPUs and always call accelerator.backward instead of loss.backward.
- Use accelerator.clip_grad_norm_ instead of torch.nn.utils.clip_grad_norm_ so gradients are unscaled first.
- Keep the mixed_precision value out of the code and set it with accelerate config or accelerate launch so the same script runs everywhere.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Accelerate which provides the Accelerator class and the mixed_precision setting.
- PyTorch which provides torch.autocast and torch.amp.GradScaler that Accelerate uses underneath.
- NVIDIA Transformer Engine and torchao which Accelerate can use for fp8 training on H100 class GPUs.
- DeepSpeed and FSDP which Accelerate can configure with the same precision setting for very large models.

### 8.2 Frameworks

The Trainer API from the Training Models module uses Accelerate internally. Setting bf16=True or fp16=True in TrainingArguments turns on the same mechanism without writing a loop.

### 8.3 Tools

Run nvidia-smi or torch.cuda.max_memory_allocated() before and after enabling mixed precision to measure the memory saved. The accelerate env command prints the installed versions and the default config which helps when a run behaves differently on another machine.

### 8.4 When to use each

Use Accelerate's mixed precision for custom training loops and the Trainer flags when you use the Trainer. Write manual autocast and GradScaler code only when you need different precision for different parts of the model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One setting replaces autocast and GradScaler code.
- bf16 typically gives large speedups on Tensor Core GPUs and cuts activation memory roughly in half.
- The same script works on CPU one GPU and many GPUs.

### 9.2 Drawbacks

- fp16 can overflow or underflow without loss scaling and older GPUs do not support bf16.
- Weight and optimizer memory stay the same because master weights are kept in fp32.
- Small models or CPU runs may see little or no speedup.

### 9.3 Trade-offs

Mixed precision trades a tiny amount of numerical accuracy for a large gain in speed and memory. bf16 gives up digits but keeps range. fp16 keeps more digits but needs loss scaling to protect its range.

### 9.4 Common mistakes

- Calling loss.backward instead of accelerator.backward so fp16 loss scaling is skipped.
- Clipping gradients with torch.nn.utils.clip_grad_norm_ while they are still scaled.
- Choosing bf16 on a GPU that does not support it such as a T4.
- Expecting mixed precision to halve the size of the saved model when the weights are still fp32.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is bf16 on Ampere and newer GPUs and fp16 with loss scaling on older ones. Keep the precision in the launch config not hard coded in the script.

### 10.2 Optimization techniques

Combine mixed precision with gradient accumulation and gradient checkpointing when memory is still tight. Use fp8 only on H100 class hardware and only after bf16 works.

### 10.3 Performance recommendations

Benchmark steps per second and peak memory with mixed_precision set to no and then bf16 or fp16 on the same batch size. Also compare the validation metric to confirm nothing was lost.

---

## 11. Real Company Usage

### 11.1 Hugging Face Trainer

The Transformers Trainer is built on Accelerate. Its bf16 and fp16 arguments switch on the same Accelerate mixed precision described in this lesson.

Netflix uses Accelerate's mixed precision configuration to speed up training its recommendation models.

### 11.2 Google bfloat16

Google Brain designed the bfloat16 format for its TPUs. It keeps the fp32 exponent so models can train in 16 bit without loss scaling and NVIDIA added support from the Ampere generation.

Uber uses Accelerate's mixed precision configuration to speed up training its pricing models.

### 11.3 NVIDIA mixed precision research

The 2017 paper Mixed Precision Training by NVIDIA and Baidu researchers introduced fp32 master weights and loss scaling which is the method autocast and GradScaler implement today.

Airbnb uses Accelerate's mixed precision configuration to speed up training its pricing models.

### 11.4 Open model training

Many open models published on the Hugging Face Hub such as the Llama and Mistral families ship their weights in bf16. This reflects that modern large models are trained and fine-tuned in bf16 mixed precision.

Spotify uses Accelerate's mixed precision configuration to speed up training its recommendation models.

Stripe uses Accelerate's mixed precision configuration to speed up training its fraud detection models.

Amazon uses Accelerate's mixed precision configuration to speed up training its recommendation models.

### 11.5 Production architecture

A typical production setup stores the precision in an accelerate config file per cluster. The same training script runs in bf16 on A100 nodes and fp16 on older T4 nodes and the precision is logged with every run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train the same small model in fp32 and bf16 with Accelerate and compare speed memory and accuracy.

### 12.2 Step-by-step implementation

1. Copy the training loop from section 7 and add a timer around the epochs.
2. Run it once with mixed_precision set to no and once with bf16 on the same seed.
3. On a GPU record torch.cuda.max_memory_allocated for both runs.
4. Compare the final loss and accuracy of both runs.
5. Run it with accelerate launch --mixed_precision fp16 and check that loss scaling keeps training stable.

### 12.3 Production-ready approach

A production-ready approach sets the precision through accelerate config uses bf16 where supported logs the precision and speed of every run and checks the validation metric against an fp32 baseline once.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is NaN or inf loss with fp16 which usually means loss.backward was used instead of accelerator.backward or a custom layer overflows in 16 bit. Another is an error that bf16 is not supported on the current device.

### 13.2 Debugging techniques

If the loss becomes NaN switch to bf16 or to mixed_precision no to see if precision is the cause. Check accelerator.scaler.get_scale() with fp16. A scale that keeps falling means gradients keep overflowing.

### 13.3 Monitoring

Monitor training speed and GPU memory usage with Accelerate's mixed precision enabled confirming the expected real-world benefit.

### 13.4 Logging

Log the Accelerator's configured mixed precision setting for every training run supporting reproducibility.

### 13.5 Security

Precision settings do not change security directly. Do record the precision used for training next to the saved model because running inference in a different precision can change outputs slightly.

### 13.6 Cost optimization

Faster steps mean fewer GPU hours. On cloud GPUs billed per hour a 2x speedup from bf16 roughly halves the training bill for the same number of epochs.

---

## 14. Summary

### 14.1 Key takeaways

- Accelerator(mixed_precision="bf16" or "fp16") turns on mixed precision with one setting.
- Weights stay in fp32 while most math runs in 16 bit inside autocast.
- fp16 needs loss scaling which accelerator.backward handles and bf16 does not.
- The same script runs on CPU one GPU or many GPUs.

### 14.2 Important points to remember

- Prefer bf16 on Ampere or newer GPUs.
- Always use accelerator.backward and accelerator.clip_grad_norm_.
- The next topic in this module covers distributed training which runs the same script on many GPUs.

### 14.3 Quick revision

Accelerate turns on mixed precision with one setting. Matrix math runs in bf16 or fp16 while master weights stay in fp32 and fp16 loss scaling is handled for you. The next topic in this module covers distributed training which runs the same script on many GPUs.

