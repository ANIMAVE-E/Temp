# Device Management

*AI Engineer › Hugging Face Ecosystem › Accelerate* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/device-management

The previous topic covered distributed training across several GPUs. This lesson covers device management in Accelerate. Accelerate finds the hardware on the machine and puts the model the optimizer state and every batch on the right device so one script runs on a laptop CPU an Apple Silicon Mac one GPU or a multi GPU server.

![A training script that might run on CPU one GPU or many GPUs Accelerate managing device placement automatically no matter the hardware resulting in same code runs correctly everywhere without manual device handling](../images/device-management/1785945357164-820559286.png)

*This is exactly what Accelerate's device management does: the same training code running correctly regardless of what hardware it actually finds itself on.*

---

## 1. Introduction

### 1.1 What is it?

Device management in Accelerate means that the Accelerator object decides where tensors live. It checks for CUDA GPUs Apple MPS Intel XPU or plain CPU and exposes the choice as accelerator.device. accelerator.prepare moves the model to that device and wraps the data loader so every batch it yields is already on the device. For inference on models too large for one GPU Accelerate also powers device_map="auto" which splits layers across GPUs CPU RAM and disk.

### 1.2 Why does it exist?

In plain PyTorch you write device = "cuda" if torch.cuda.is_available() else "cpu" and then add .to(device) to the model and to every tensor. These calls get scattered across the code. They break when a colleague runs the script on a Mac with MPS or when the script is launched on four GPUs where each process must use a different GPU. Accelerate keeps that decision in one place.

### 1.3 Why should you learn it?

Device mismatch errors such as Expected all tensors to be on the same device are among the most common PyTorch errors. This lesson builds on GPU and CUDA basics from the PyTorch Fundamentals module and on the earlier Accelerate topics in this module. It shows how to write one script that works on any hardware and how to load models that do not fit on a single GPU.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A universal travel adapter automatically working with any country's outlet rather than needing a different plug manually chosen for each destination removes real hassle. Accelerate gives training code that same automatic hardware-independent adaptability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's training script written with device calls hardcoded for their specific GPU setup broke immediately when a colleague tried running it on a machine with different hardware. Rewriting it using Accelerate's device management let the exact same script run correctly on both machines with zero manual changes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> GPU basics multi-GPU training and distributed training all covered earlier each handle a specific hardware scenario manually. Accelerate's device management unifies all of them useful for writing training code once that genuinely works everywhere.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Device-agnostic code | Code that never names a device and runs unchanged on any hardware |
| accelerator.device | The device this process should use such as cuda:0 mps or cpu |
| accelerator.prepare | Moves the model to the device and wraps the optimizer and data loader for it |
| Process index | The number of the current process when accelerate launch starts one process per GPU |
| device_map | A mapping from model layers to devices used when loading a large model for inference |
| Meta device | A PyTorch device that stores only shapes and no data so a huge model can be created without memory |
| Offloading | Keeping some layers in CPU RAM or on disk and moving them to the GPU only when needed |

### 3.2 Fundamental principles

With plain PyTorch every module and tensor is moved by hand. With Accelerate the device is chosen once when the Accelerator is created. Under accelerate launch each process gets its own GPU automatically so process 0 uses cuda:0 and process 1 uses cuda:1 with the same code.

![Manual .to(device) calls covered in the PyTorch category being scattered throughout code compared with Accelerate's device management being handled centrally consistently in one place](../images/device-management/1785945359294-27664425.png)

*This comparison shows exactly what Accelerate simplifies: the same real device-handling need without scattering fragile hardware-specific calls throughout the codebase.*

### 3.3 Important components

- Hardware detection at Accelerator creation which checks CUDA MPS XPU and other backends and falls back to CPU.
- accelerator.prepare which moves the model and wraps the data loader so batches arrive on the right device.
- accelerator.device for the few tensors you create yourself such as a new input at inference time.
- Accelerator(cpu=True) or the ACCELERATE_USE_CPU environment variable to force CPU for debugging.
- Big model inference tools init_empty_weights and device_map="auto" for models larger than one GPU.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write training code without hardcoding a specific device.
> - Pass model optimizer and data through accelerator.prepare.
> - Accelerate detects available hardware and places everything correctly.
> - The same code runs correctly on CPU one GPU or many GPUs unchanged.

### 4.2 Internal processing

When you create Accelerator() it reads the launch settings. If the script was started with accelerate launch on four GPUs it learns its process index and picks the GPU with that index. Otherwise it picks the first available accelerator or the CPU. prepare then calls model.to(device) and wraps the data loader so each batch is moved with non blocking copies as it is produced. In multi GPU runs the wrapped loader also gives each process a different shard of the data.

![Writing training code without hardcoding a specific device passing model optimizer and data through accelerator.prepare Accelerate detecting available hardware and placing everything correctly same code runs correctly on CPU one GPU or many GPUs unchanged](../images/device-management/1785945360942-887830998.png)

*This flow is exactly the practical process behind writing genuinely portable hardware-independent training code with Accelerate.*

### 4.3 Data flow

Data starts on the CPU when the Dataset reads it. The prepared data loader moves each batch to accelerator.device just before your loop receives it. The model weights and optimizer state already live there after prepare. Results you want to log can be collected back with accelerator.gather_for_metrics which brings predictions from all processes together.

![Why Accelerate's device management matters for portable code including removing scattered error-prone manual.to device calls entirely letting the exact same script run on any available hardware and avoiding a whole class of device mismatch errors covered in the PyTorch category](../images/device-management/1785945362651-786645434.png)

*Recognizing these benefits together is exactly what a developer needs to see why Accelerate's device management is worth adopting for any real training script.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training script needing to run reliably across different machines has Accelerate detect hardware and manage device placement centrally. Model optimizer and data all place correctly with no manual device code needed letting an identical script run correctly on any available hardware configuration.

![A training script needing to run reliably across different machines Accelerate detecting hardware and managing device placement centrally model optimizer and data all placed correctly no manual device code needed identical script runs correctly on any available hardware configuration](../images/device-management/1785945364261-429713400.png)

*This end-to-end view is exactly how Accelerate's device management fits into a real portable training script.*

### 5.2 Component interaction

- The next module covers Diffusers generating images with Stable Diffusion and related models.
- This closes out the Accelerate module following multi-GPU training mixed precision and distributed training.
- It also connects directly to GPU basics covered in the PyTorch Fundamentals module the manual approach Accelerate's device management is designed to simplify.

### 5.3 Scalability considerations

The same pattern scales from one CPU to many GPUs on many machines because the device choice comes from the launcher. For models bigger than one GPU device_map="auto" spreads the layers in order across all visible GPUs and then CPU RAM and disk. Offloaded layers are slow because they must be copied to the GPU on every forward pass.

### 5.4 Where it fits in production

Teams develop and run unit tests on laptops or CPU CI runners and then launch the same file on GPU clusters with accelerate launch. Inference services use device_map="auto" to load large checkpoints across the GPUs of one server.

---

## 6. Examples

### 6.1 Beginner example

Control which device is used without touching the training code.

```bash
accelerate config
accelerate env

ACCELERATE_USE_CPU=1 python train.py
CUDA_VISIBLE_DEVICES=1 python train.py
accelerate launch --multi_gpu --num_processes 2 train.py
```

accelerate config saves your machine's defaults and accelerate env prints them. ACCELERATE_USE_CPU forces the CPU which is handy for debugging. CUDA_VISIBLE_DEVICES hides all GPUs except the one you choose. The last line starts two processes and each one gets its own GPU.

### 6.2 Intermediate example

Load a model with device_map="auto" so Transformers and Accelerate place it on the best available device. Inputs are moved with model.device.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

model_id = "gpt2"
tokenizer = AutoTokenizer.from_pretrained(model_id)
model = AutoModelForCausalLM.from_pretrained(model_id, device_map="auto", dtype=torch.float32)
print("Loaded on:", model.device)
print("Split map:", getattr(model, "hf_device_map", "whole model on one device"))

inputs = tokenizer("Mumbai is", return_tensors="pt").to(model.device)
out = model.generate(**inputs, max_new_tokens=5, do_sample=False)
print(tokenizer.decode(out[0]))
```

The first line prints the chosen device such as cuda:0 on an NVIDIA GPU mps:0 on a Mac or cpu. When a model does not fit on one device the layers are split and hf_device_map shows which layer went where. You can limit each device with max_memory such as max_memory={0: "20GiB", "cpu": "60GiB"}.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team writes one fine-tuning script with Accelerate. Developers run it on their MacBooks where it uses MPS and the CI pipeline runs a two step smoke test with ACCELERATE_USE_CPU=1. The real run uses accelerate launch on an 8 GPU server. Not a single line of the training code changes between the three environments.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete device-agnostic training script. Nothing in it names a device. It trains a linear model to learn the sum of eight numbers and then checks where the tensors live.

```python
import torch
from torch import nn
from torch.utils.data import DataLoader, TensorDataset
from accelerate import Accelerator
from accelerate.utils import set_seed

set_seed(0)
accelerator = Accelerator()
accelerator.print("Device:", accelerator.device, "| processes:", accelerator.num_processes)

X = torch.randn(256, 8)
y = X.sum(dim=1, keepdim=True)
loader = DataLoader(TensorDataset(X, y), batch_size=32, shuffle=True)
model = nn.Linear(8, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.05)

model, optimizer, loader = accelerator.prepare(model, optimizer, loader)

for epoch in range(20):
    for xb, yb in loader:
        loss = nn.functional.mse_loss(model(xb), yb)
        optimizer.zero_grad()
        accelerator.backward(loss)
        optimizer.step()

xb, yb = next(iter(loader))
weights_device = next(model.parameters()).device
accelerator.print("Batch and weights on same device:", xb.device == weights_device)

new_point = torch.ones(1, 8, device=accelerator.device)
with torch.no_grad():
    accelerator.print("Prediction for all ones:", round(model(new_point).item(), 2))

accelerator.wait_for_everyone()
accelerator.save_model(model, "linear-model")
accelerator.print("Saved from main process only")
```

Output on a laptop without a GPU:

```text
Device: cpu | processes: 1
Batch and weights on same device: True
Prediction for all ones: 8.0
Saved from main process only
```

On an Apple Silicon Mac the first line shows mps and on an NVIDIA GPU it shows cuda. With accelerate launch on two GPUs it shows processes 2 and the messages are still printed once because accelerator.print only prints on the main process.

### 7.2 Code explanation

- Accelerator() detects the hardware and accelerator.device holds the result.
- prepare moves the model to that device and wraps the data loader so xb and yb arrive on the same device as the weights.
- There is no .to(device) on any batch. The only manual placement is new_point which is created with device=accelerator.device.
- accelerator.backward replaces loss.backward so the same code also works with mixed precision and multiple GPUs.
- wait_for_everyone and save_model make sure all processes finish and the weights are written once in safetensors format.

### 7.3 Best coding practices

- Never hardcode cuda or cuda:0 in training code.
- Create new tensors with device=accelerator.device instead of moving them later.
- Use accelerator.print and accelerator.is_main_process for logging and saving so multi GPU runs do not repeat work.
- Call accelerator.unwrap_model before saving or inspecting a model that was wrapped for distributed training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Accelerate which provides the Accelerator class the launcher and big model inference helpers.
- PyTorch which provides the CUDA MPS and CPU backends that Accelerate chooses between.
- Transformers and Diffusers which accept device_map and use Accelerate to place model layers.

### 8.2 Frameworks

The Trainer API from the Training Models module creates an Accelerator internally so it already handles devices. TrainingArguments(use_cpu=True) forces the CPU there.

### 8.3 Tools

nvidia-smi shows which GPUs are busy and how much memory each process uses. accelerate env prints the detected hardware and config which is the first thing to share when asking for help with a device problem.

### 8.4 When to use each

Use accelerator.prepare for training loops. Use device_map="auto" when loading a large pre-trained model for inference. Use manual .to(device) only in small standalone scripts that will never run anywhere else.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No scattered .to(device) calls and fewer device mismatch errors.
- The same script runs on CPU MPS one GPU or many GPUs.
- device_map auto lets you run models larger than one GPU's memory.

### 9.2 Drawbacks

- Tensors you create yourself still need device=accelerator.device.
- Offloading layers to CPU or disk makes inference much slower.
- Some operations are not yet supported on MPS and may need PYTORCH_ENABLE_MPS_FALLBACK=1.

### 9.3 Trade-offs

Accelerate trades a little low level control for portable code. When you need a special placement such as a model split by hand you can still pass your own device_map or turn off automatic placement with Accelerator(device_placement=False).

### 9.4 Common mistakes

- Hardcoding cuda in one helper function while the rest of the code uses Accelerate.
- Creating new tensors on the CPU inside the loop and passing them to a model on the GPU.
- Saving the wrapped model instead of the unwrapped one in multi GPU runs.
- Moving a model loaded with device_map="auto" with .to() which breaks its layer placement.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is device-agnostic training code with the hardware chosen by accelerate config or accelerate launch.

### 10.2 Optimization techniques

Run a short smoke test on CPU in CI and the full run on GPUs. For inference of large models set max_memory so a little memory is left for activations.

### 10.3 Performance recommendations

Combine device management with bf16 mixed precision from the earlier topic in this module. Prefer fitting a model on GPUs over offloading to CPU because offloaded layers are much slower.

---

## 11. Real Company Usage

### 11.1 Hugging Face Trainer

The Transformers Trainer creates an Accelerator internally so every Trainer run uses the device handling described in this lesson.

Netflix uses Accelerate's device management for portable reliable training scripts.

### 11.2 Big Model Inference

Hugging Face built init_empty_weights and device_map into Accelerate so models such as BLOOM 176B could be loaded across several GPUs and CPU memory.

Uber uses Accelerate's device management for portable reliable training scripts.

### 11.3 Apple Silicon support

PyTorch added the MPS backend for Apple Silicon GPUs and Accelerate detects it automatically so Mac users can run the same scripts.

Airbnb uses Accelerate's device management for portable reliable training scripts.

### 11.4 Open source training scripts

The official example scripts in the Transformers and Diffusers repositories use Accelerate and run with accelerate launch on one or many GPUs.

Spotify uses Accelerate's device management for portable reliable training scripts.

Stripe uses Accelerate's device management for portable reliable training scripts.

Amazon uses Accelerate's device management for portable reliable training scripts.

### 11.5 Production architecture

A typical production setup keeps one training script in Git with a separate accelerate config per cluster. CI runs it on CPU and the scheduler runs it with accelerate launch on GPU nodes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a device-agnostic training script and run it on CPU on your laptop GPU if available and with accelerate launch.

### 12.2 Step-by-step implementation

1. Copy the script from section 7 and run it with python train.py.
2. Run it again with ACCELERATE_USE_CPU=1 and compare the device line.
3. Add a tensor created without a device inside the loop and read the device mismatch error on a GPU or MPS.
4. Fix it with device=accelerator.device.
5. If you have two GPUs run it with accelerate launch --multi_gpu --num_processes 2 and check the processes count.

### 12.3 Production-ready approach

A production-ready approach never names a device in code logs accelerator.device and accelerator.num_processes at the start of each run and uses accelerate config files per environment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is RuntimeError Expected all tensors to be on the same device. It usually comes from a tensor created inside the loop without device=accelerator.device or from a model that was not passed to prepare.

### 13.2 Debugging techniques

Print the .device of the model parameters and of every input in the failing line. Run with ACCELERATE_USE_CPU=1 to check whether the bug is about devices or about the logic.

### 13.3 Monitoring

Monitor which device Accelerate actually detects and uses across different environments confirming the expected hardware is genuinely being utilized.

### 13.4 Logging

Log accelerator.device at the start of every training run supporting a clear record of exactly what hardware was used.

### 13.5 Security

Logs that print device names and process counts are harmless but do not log environment variables wholesale because they may contain tokens such as HF_TOKEN.

### 13.6 Cost optimization

Debugging on CPU or a laptop before booking GPU hours avoids paying for crashed cloud runs. Keeping a model fully on GPUs instead of offloading also cuts inference time and therefore cost.

---

## 14. Summary

### 14.1 Key takeaways

- Accelerator detects CUDA MPS XPU or CPU and exposes it as accelerator.device.
- prepare moves the model and makes the data loader yield batches on the right device.
- device_map="auto" splits large models across GPUs CPU and disk for inference.
- The same script runs on any hardware with no code changes.

### 14.2 Important points to remember

- Never hardcode a device string in training code.
- Create new tensors with device=accelerator.device.
- The next module covers Diffusers which generates images with Stable Diffusion and related models.

### 14.3 Quick revision

Accelerate picks the right device once and prepare puts the model and every batch there so one script runs on CPU MPS one GPU or many GPUs. device_map auto extends this to models larger than one GPU. The next module covers Diffusers which generates images with Stable Diffusion and related models.

