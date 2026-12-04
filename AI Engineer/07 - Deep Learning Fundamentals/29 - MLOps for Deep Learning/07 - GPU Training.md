# GPU Training

*AI Engineer › Deep Learning Fundamentals › MLOps for Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/gpu-training

The previous lesson covered distributed training which spreads one training job across many workers. Each of those workers is usually one GPU. This lesson covers GPU training which is how to make one GPU train a model as fast and as memory efficiently as possible.

![Training computation run on a GPU's massively parallel cores much faster than on a CPU](../images/gpu-training/1785844358294-424730203.png)

*This is exactly what GPU training does: it exploits a GPU's massive parallelism to train models far faster than a CPU could.*

---

## 1. Introduction

### 1.1 What is it?

GPU training means running the forward pass backward pass and optimizer step of a neural network on a graphics processing unit instead of the CPU. Doing it well means more than moving tensors to cuda. It also means feeding the GPU data fast enough using lower precision maths and fitting the model and batch into its limited memory.

### 1.2 Why does it exist?

GPU training exists because neural network training is mostly large matrix multiplications. A CPU has tens of powerful cores. A modern data centre GPU has thousands of simpler cores plus Tensor Cores built for matrix maths and memory bandwidth of several terabytes per second. For this kind of work a GPU is often tens of times faster than a CPU.

### 1.3 Why should you learn it?

GPU time is the biggest cost in most deep learning projects. Renting an H100 in the cloud costs a few hundred rupees per hour so a training script that keeps the GPU only half busy wastes half the money. Knowing mixed precision memory budgeting and data loading tricks makes every later topic such as multi-GPU training cheaper and faster.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team of many workers doing simple repetitive tasks in parallel finishes much faster than one highly skilled worker doing everything alone one step at a time. A GPU works similarly using many simple cores in parallel to handle neural network math quickly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Chennai health tech team trains an X-ray classifier on a rented GPU. Each epoch takes 3 hours and nvidia-smi shows the GPU busy only 35 percent of the time. The data loader is decoding images on a single CPU worker and training runs in full FP32. With more loader workers pinned memory and bf16 mixed precision the same epoch takes under an hour on the same GPU.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without GPU training training even moderately sized neural networks would take impractically long on standard CPU hardware making deep learning development far less feasible.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| GPU | A processor with thousands of cores built for parallel maths |
| CUDA | NVIDIA's platform that lets software such as PyTorch run code on NVIDIA GPUs |
| VRAM | The GPU's own memory. The model gradients optimizer states and activations must fit in it |
| Tensor Cores | Special units in modern NVIDIA GPUs that run matrix multiplies very fast in FP16 BF16 TF32 or FP8 |
| Mixed precision | Running most maths in 16 bit formats such as BF16 or FP16 while keeping sensitive parts in FP32 |
| GPU utilisation | The share of time the GPU is busy. Low utilisation usually means it is waiting for data |
| Pinned memory | CPU memory locked in place so copies to the GPU are faster and can run in the background |
| Gradient checkpointing | Saving fewer activations in the forward pass and recomputing them in the backward pass to save memory |

### 3.2 Fundamental principles

A CPU has few powerful cores that are good at varied step by step work. A GPU has many simpler cores that all run the same operation on different numbers at once. A matrix multiply is exactly that kind of work so GPUs handle neural network maths much faster.

![A CPU having few powerful cores with sequential-style processing and a GPU having many simpler cores with massively parallel processing resulting in GPUs handling neural network math much faster](../images/gpu-training/1785783235073-59632924.png)

*This difference in core design is exactly why GPUs excel at the kind of repeated parallel math that neural network training requires.*

### 3.3 Important components

- A GPU with enough VRAM for the model and batch.
- The CUDA driver and a PyTorch build compiled for that CUDA version.
- A data pipeline that can prepare batches as fast as the GPU consumes them.
- Training code that keeps the model and every batch on the same device.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick the device and move the model to it once before creating the optimizer.
> - Load batches with several DataLoader workers and pinned memory.
> - Move each batch to the GPU with non_blocking=True.
> - Run the forward pass and loss inside torch.autocast for mixed precision.
> - Call backward and the optimizer step then log metrics without forcing a sync every step.

### 4.2 Internal processing

The CPU and GPU work in parallel. The CPU loads and prepares the next batch while the GPU computes the current one. PyTorch sends GPU operations to a queue and returns immediately so Python code keeps running ahead of the GPU. Calls such as loss.item() or printing a tensor force the CPU to wait for the GPU to finish which is why calling them every step slows training.

![Training data moving onto the GPU the GPU performing the heavy math computation and results moving back for further use](../images/gpu-training/1785783236601-383132835.png)

*This flow of data onto and off the GPU is exactly how GPU training integrates into a standard training workflow.*

### 4.3 Data flow

Batches flow from disk into CPU memory where loader workers decode them. They are copied over PCIe into VRAM. Weights gradients and optimizer states stay in VRAM for the whole run. Only small values such as the loss go back to the CPU for logging.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Memory is usually the first limit on one GPU. With Adam and mixed precision training needs about 16 bytes per parameter for weights gradients and optimizer states before counting activations. Activations grow with batch size and sequence length. When the model fits but is slow the next step is more GPUs in one machine which the next lesson covers.

![This lesson covering using a single GPU to speed up training and the next lesson covering multi-GPU training using several GPUs together for even more speed](../images/gpu-training/1785783238050-835009780.png)

*Multi-GPU training covered next extends this single-GPU foundation to squeeze out even more training speed.*

### 5.2 Component interaction

- Each worker in the distributed training from the previous lesson is one GPU running the techniques in this lesson.
- It underlies every model architecture in this course from CNNs to transformers.
- Multi-GPU training in the next lesson builds on these single GPU settings.

### 5.3 Scalability considerations

When the model or batch does not fit in VRAM you can use gradient accumulation to simulate a large batch with small ones. Gradient checkpointing trades extra compute for less activation memory. Lower precision and 8 bit optimizers shrink state. If none of these are enough the model must be split across GPUs.

### 5.4 Where it fits in production

Production training runs on cloud or on premise GPUs such as NVIDIA A100 H100 or L4 for smaller jobs. Teams choose the GPU by VRAM and price per hour and monitor utilisation to be sure they use what they pay for.

---

## 6. Examples

### 6.1 Beginner example

Before renting a GPU estimate whether the model fits. With mixed precision and Adam a common rule is 16 bytes per parameter. That is 2 bytes for 16 bit weights 2 for gradients 4 for an FP32 master copy and 8 for Adam's two moment estimates.

```python
def training_memory_gb(num_params):
    weights = num_params * 2
    gradients = num_params * 2
    master_weights = num_params * 4
    adam_states = num_params * 4 * 2
    total_bytes = weights + gradients + master_weights + adam_states
    return total_bytes / 1e9

for name, params in [("ResNet-50", 25_600_000), ("BERT-base", 110_000_000), ("7B LLM", 7_000_000_000)]:
    print(f"{name:10s} needs about {training_memory_gb(params):7.1f} GB before activations")
```

Output:

```text
ResNet-50  needs about     0.4 GB before activations
BERT-base  needs about     1.8 GB before activations
7B LLM     needs about   112.0 GB before activations
```

A 7B model cannot be fully trained with Adam on one 80 GB GPU even before activations. That is why such models use sharding across GPUs or parameter efficient methods such as LoRA.

### 6.2 Intermediate example

Timing GPU code needs care. CUDA calls are asynchronous so the clock must be read only after torch.cuda.synchronize() or you measure how fast Python queued the work instead of how fast the GPU did it. The script also runs warm-up steps first because the first CUDA calls include setup cost.

```python
import time
import torch
import torch.nn as nn

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
torch.manual_seed(0)
model = nn.Sequential(nn.Linear(1024, 4096), nn.ReLU(), nn.Linear(4096, 10)).to(device)
x = torch.randn(512, 1024, device=device)

def timed_forward(steps=20):
    for _ in range(3):
        model(x)
    if device.type == "cuda":
        torch.cuda.synchronize()
    start = time.perf_counter()
    for _ in range(steps):
        model(x)
    if device.type == "cuda":
        torch.cuda.synchronize()
    return (time.perf_counter() - start) / steps * 1000

print(f"device={device.type}  average forward time {timed_forward():.2f} ms")
```

Sample output on a laptop CPU. On a GPU the same script prints device=cuda and a much smaller time:

```text
device=cpu  average forward time 5.18 ms
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> When fine-tuning a BERT sized model on one A100 teams usually turn on bf16 autocast set DataLoader num_workers to the number of spare CPU cores use pinned memory and pick the largest batch that fits. If memory runs out they add gradient accumulation instead of shrinking the effective batch. These few settings often double throughput compared with a plain FP32 script.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete GPU training loop with the settings used in real projects. It runs on a GPU when one is present and falls back to the CPU so you can try it anywhere.

```python
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
use_cuda = device.type == "cuda"
if use_cuda:
    torch.set_float32_matmul_precision("high")

torch.manual_seed(0)
x = torch.randn(4096, 20)
y = (x[:, 0] + x[:, 1] > 0).long()
loader = DataLoader(TensorDataset(x, y), batch_size=256, shuffle=True,
                    num_workers=2 if use_cuda else 0, pin_memory=use_cuda)

model = nn.Sequential(nn.Linear(20, 256), nn.ReLU(), nn.Linear(256, 2)).to(device)
optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3)
loss_fn = nn.CrossEntropyLoss()

for epoch in range(3):
    model.train()
    correct = 0
    for features, labels in loader:
        features = features.to(device, non_blocking=True)
        labels = labels.to(device, non_blocking=True)
        optimizer.zero_grad(set_to_none=True)
        with torch.autocast(device_type=device.type, dtype=torch.bfloat16):
            logits = model(features)
            loss = loss_fn(logits, labels)
        loss.backward()
        optimizer.step()
        correct += (logits.argmax(dim=1) == labels).sum().item()
    print(f"epoch {epoch} accuracy {correct / len(x):.3f}")

if use_cuda:
    print(f"peak GPU memory {torch.cuda.max_memory_allocated() / 1e6:.1f} MB")
print("trained on", device.type)
```

Output on a CPU. On a GPU the accuracy is close but not identical and it also prints the peak GPU memory:

```text
epoch 0 accuracy 0.721
epoch 1 accuracy 0.910
epoch 2 accuracy 0.948
trained on cpu
```

### 7.2 Code explanation

- torch.set_float32_matmul_precision("high") lets FP32 matrix multiplies use TF32 Tensor Cores on Ampere and newer GPUs.
- pin_memory=True and non_blocking=True let batch copies to the GPU overlap with computation. num_workers prepares batches in parallel CPU processes.
- torch.autocast runs the forward pass and loss in bfloat16 where it is safe and keeps numerically sensitive operations in FP32. BF16 has the same range as FP32 so no gradient scaler is needed.
- If you use float16 instead of bfloat16 add torch.amp.GradScaler("cuda") to scale the loss because FP16 gradients can underflow to zero.
- zero_grad(set_to_none=True) frees gradient memory instead of filling it with zeros and torch.cuda.max_memory_allocated reports the peak VRAM used.

### 7.3 Best coding practices

- Create the optimizer after moving the model to the device.
- Prefer bf16 autocast on GPUs that support it such as A100 H100 and L4.
- Avoid loss.item() or printing tensors every step because each forces a GPU sync.
- Pick the largest batch that fits then tune the learning rate for it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch with torch.autocast torch.compile and torch.cuda utilities built in.
- NVIDIA CUDA and cuDNN which provide the GPU kernels PyTorch calls.
- bitsandbytes for 8 bit optimizers that cut Adam memory.
- Hugging Face Accelerate and Trainer which turn on mixed precision and device placement with one setting.

### 8.2 Frameworks

torch.compile can fuse many small operations into fewer GPU kernels and often speeds up training without code changes. PyTorch Lightning and the Hugging Face Trainer expose mixed precision gradient accumulation and checkpointing as simple flags.

### 8.3 Tools

nvidia-smi shows GPU utilisation and memory. nvtop gives a live view. torch.profiler and NVIDIA Nsight Systems show exactly which operations take time and whether the GPU waits for data.

### 8.4 When to use each

Use a GPU for any real deep learning training. Use the CPU only for tiny models and unit tests. Choose a GPU by VRAM first and then by speed and price.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically speeds up neural network training compared to CPU-only computation.
- Makes training large modern deep learning models practically feasible.

### 9.2 Drawbacks

- GPUs are expensive and high end ones are often in short supply.
- VRAM limits the model size and batch size on one GPU.
- Data loading and CPU preprocessing can leave a fast GPU idle.

### 9.3 Trade-offs

A GPU gives a huge speedup but only if the rest of the pipeline keeps up. Lower precision saves memory and time but needs checks that the loss stays stable.

### 9.4 Common mistakes

- Moving the model to the GPU but leaving a batch or a new tensor on the CPU which raises a device mismatch error.
- Training in full FP32 when bf16 mixed precision would be faster and use less memory.
- Calling loss.item() every step and slowing training with constant syncs.
- Timing GPU code without torch.cuda.synchronize() and reporting wrong speeds.

---

## 10. Best Practices

### 10.1 Industry standards

The standard setup is bf16 mixed precision on Ampere or newer GPUs a tuned DataLoader and the largest batch that fits with gradient accumulation when needed.

### 10.2 Optimization techniques

Use mixed precision torch.compile and fused optimizers such as torch.optim.AdamW with fused=True. Use gradient checkpointing for long sequences and gradient accumulation for large effective batches.

### 10.3 Performance recommendations

Watch GPU utilisation during training. If it stays well below 90 percent profile the data pipeline first since that is the most common bottleneck.

---

## 11. Real Company Usage

### 11.1 Google

Google trains many of its largest models on its own TPUs which are accelerators built for matrix maths. Google Cloud also rents NVIDIA GPUs and TPUs to customers.

### 11.2 OpenAI

OpenAI's papers such as the GPT-3 paper report training on NVIDIA V100 GPUs and OpenAI works closely with Microsoft Azure for its GPU clusters.

### 11.3 Meta

Meta has published details of its AI Research SuperCluster built with NVIDIA A100 GPUs and its later H100 clusters used to train Llama models.

### 11.4 NVIDIA

NVIDIA publishes the automatic mixed precision guide and Tensor Core documentation that most frameworks follow. Its research showed mixed precision training matching FP32 accuracy with much less memory.

### 11.5 Amazon

Amazon Web Services rents NVIDIA GPU instances such as the P5 family with H100 GPUs and has built its own Trainium chips for training.

### 11.6 Microsoft

Microsoft Azure offers ND series virtual machines with NVIDIA GPUs and built the supercomputers used to train OpenAI's models.

### 11.7 Production architecture

A typical training node has 8 GPUs connected by NVLink fast local NVMe storage for data and many CPU cores for loading. Each GPU runs the techniques in this lesson.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a simple model on both a CPU and a GPU comparing the resulting training time.

### 12.2 Step-by-step implementation

1. Train the model from section 7 on a CPU and record time per epoch.
2. Run it on a free cloud notebook GPU and record time per epoch with FP32.
3. Turn on bf16 autocast and pinned memory and record the time again.
4. Increase num_workers and the batch size and watch nvidia-smi utilisation.
5. Make a table of time and peak memory for each setting.

### 12.3 Production-ready approach

A production-ready approach uses mixed precision a tuned data pipeline and torch.compile logs GPU utilisation and memory for every run and picks the cheapest GPU that fits the job.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a device mismatch where the model is on the GPU but a batch or a newly created tensor is on the CPU. Create new tensors with device=... or .to(device). Another is CUDA out of memory which is fixed by a smaller batch gradient accumulation mixed precision or gradient checkpointing.

### 13.2 Debugging techniques

For device errors print tensor.device for each input. For out of memory errors call torch.cuda.memory_summary(). For slow training run torch.profiler and check whether time goes to data loading or GPU kernels. Setting CUDA_LAUNCH_BLOCKING=1 makes CUDA errors point to the right line.

### 13.3 Monitoring

Monitor GPU utilisation memory use and temperature throughout training. Long periods of low use mean the GPU is waiting on data or on syncs.

### 13.4 Logging

Log the GPU type driver and CUDA versions precision setting batch size and peak memory for each run so speed differences can be explained.

### 13.5 Security

On shared GPU servers isolate users with containers and separate GPUs. Leftover data in GPU memory is not guaranteed to be cleared between jobs so use trusted schedulers on multi tenant machines.

### 13.6 Cost optimization

Pick the smallest GPU that fits the job. Use spot instances with regular checkpoints. Mixed precision and a busy GPU cut the number of paid hours more than any other change.

---

## 14. Summary

### 14.1 Key takeaways

- GPU training runs neural network maths on thousands of parallel cores and Tensor Cores.
- Memory is the main limit. Adam with mixed precision needs about 16 bytes per parameter plus activations.
- bf16 autocast a fast data pipeline and few syncs keep the GPU busy.

### 14.2 Important points to remember

- Keep the model and every tensor on the same device.
- Time GPU code only after torch.cuda.synchronize().
- The next lesson covers multi-GPU training which uses several GPUs in one machine together.

### 14.3 Quick revision

GPU training uses massively parallel hardware to speed up neural network maths and depends on good memory budgeting mixed precision and a fast data pipeline. The next lesson covers multi-GPU training which uses several GPUs together for even more speed.

