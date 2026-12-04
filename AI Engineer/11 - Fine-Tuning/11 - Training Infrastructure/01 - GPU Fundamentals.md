# GPU Fundamentals

*AI Engineer › Fine-Tuning › Training Infrastructure* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/gpu-fundamentals

The previous module covered optimizers and showed that optimizer state can need more memory than the model itself. This module is about the hardware all of that runs on. We start with GPU fundamentals: what is inside a GPU and which of its numbers decide how fast and how big your training job can be.

![Thousands of small parallel cores performing many matrix operations at once ideal for training neural networks](../images/gpu-fundamentals/1785864985046-482672321.png)

*This is exactly what makes GPUs so useful for training: thousands of small cores working in parallel perfectly suited to the matrix operations neural networks rely on.*

---

## 1. Introduction

### 1.1 What is it?

A GPU (graphics processing unit) is a processor built to run the same simple operation on huge amounts of data at once. A server CPU has tens of powerful cores. An NVIDIA H100 has 132 streaming multiprocessors (SMs) holding about 17,000 simple arithmetic cores plus special Tensor Cores that multiply small matrices in one instruction. It sits next to its own fast memory called VRAM or HBM: 80 GB on an H100.

### 1.2 Why does it exist?

GPUs were built for graphics where millions of pixels each need the same small calculation. Neural networks have the same shape of work. A linear layer is a matrix multiplication where every output value is an independent dot product. In 2012 AlexNet was trained on two consumer NVIDIA GTX 580 GPUs and won ImageNet by a wide margin. Since then deep learning and GPUs have grown together and NVIDIA added Tensor Cores from the Volta generation (2017) just for this work.

### 1.3 Why should you learn it?

Almost every limit you meet in fine-tuning is a GPU limit: out of memory errors and slow steps and the price of a run. Knowing the three key numbers of a GPU (memory size and memory bandwidth and compute throughput) lets you predict whether a job will fit and whether it will be fast before you spend money on it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a big wedding kitchen in Lucknow. One master chef (the CPU) can cook any dish and switch tasks quickly but makes one thing at a time. The GPU is 500 helpers each cutting onions at the same time. They are not clever but for one huge repeated job they finish far faster. There is a catch. The helpers are only fast if onions reach them quickly. If the store room (memory) is slow they stand idle. GPU speed depends both on how many helpers there are and how fast the ingredients arrive.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Noida edtech team fine-tunes a 1B parameter model on student doubt data. On a 32 core CPU one epoch takes most of a week. On one A100 it takes under two hours. The GPU costs more per hour but the total bill is far lower and the team can try many more experiments.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The optimizer module showed how many bytes training needs per parameter. This module turns that into hardware decisions: which GPU and how many and how to use their memory well. CUDA and VRAM management and mixed precision in the next lessons all build on the ideas here.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| GPU | Graphics processing unit. A processor with thousands of simple cores built for parallel math |
| SM (streaming multiprocessor) | A block of cores with its own fast shared memory. Work is split across SMs. An H100 SXM has 132 |
| CUDA core | A simple unit that does one floating point operation such as a multiply add per clock |
| Tensor Core | A unit that multiplies small matrices in fp16 or bf16 or tf32 or fp8 in one step. Most training FLOPs run here |
| VRAM / HBM | The GPU's own memory. HBM (high bandwidth memory) is the stacked memory on data center GPUs |
| Memory bandwidth | How many bytes per second VRAM can feed to the cores. About 3.35 TB/s on an H100 SXM |
| TFLOPS | Trillions of floating point operations per second. About 989 dense fp16 or bf16 TFLOPS on an H100 SXM |
| Arithmetic intensity | FLOPs done per byte moved from memory. It decides whether a kernel is limited by compute or by memory |

### 3.2 Fundamental principles

A CPU spends its chip area on big caches and branch prediction so one thread runs fast. A GPU spends it on many arithmetic units and hides memory delays by keeping thousands of threads in flight. That design wins only when the work is large and uniform. A 4096 × 4096 matrix multiplication has 16.7 million independent dot products so it fits perfectly. A Python loop with one small operation at a time does not.

![CPU with few powerful cores great at sequential tasks compared with GPU with thousands of simple cores great at parallel math](../images/gpu-fundamentals/1785864987011-525524134.png)

*This comparison is exactly why GPUs not CPUs became the standard hardware for training neural networks.*

### 3.3 Important components

- SMs and their cores which do the arithmetic. Tensor Cores give most of the speed for fp16 and bf16 and fp8 matrix math.
- Memory hierarchy: registers and shared memory inside each SM then the L2 cache then HBM. Each level is bigger and slower than the one before.
- VRAM size which limits how much model and optimizer state and activation memory fits.
- Interconnect: PCIe to the CPU and NVLink between GPUs in the same server which matters when you use more than one GPU.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The CPU runs your Python code and decides what to compute.
> - Data and weights are copied once from CPU RAM to GPU VRAM over PCIe.
> - For each operation such as a matrix multiply the CPU launches a kernel on the GPU.
> - The kernel splits the output into tiles. Each tile goes to an SM that loads its inputs from HBM into shared memory and computes on Tensor Cores.
> - Results are written back to HBM and the next kernel uses them without returning to the CPU.

### 4.2 Internal processing

A matrix multiply of an (m × k) matrix by a (k × n) matrix needs 2·m·k·n FLOPs. The GPU's job is to keep its Tensor Cores busy. That only works if each byte loaded from HBM is used in many calculations. Tiling does this: a tile of inputs is loaded once into fast shared memory and reused for many partial products.

![A training step broken into many small matrix operations spread across thousands of GPU cores achieving massive speedup versus CPU](../images/gpu-fundamentals/1785864988646-940207369.png)

*This flow is exactly why GPUs make training times that would take weeks on a CPU feasible in hours or days.*

### 4.3 Data flow

Every GPU has a ridge point equal to peak FLOPS divided by memory bandwidth. For an H100 it is about 989 / 3.35 ≈ 295 FLOPs per byte. A kernel with lower arithmetic intensity than this is memory bound: the cores wait for data. Large training matmuls are compute bound. Element wise operations such as adding a bias or applying GELU are memory bound because they do one or two FLOPs per value loaded. That is why fused kernels and FlashAttention later in this module give big speedups.

![Key GPU specifications including VRAM for how much data fits and compute throughput for how fast it processes data](../images/gpu-fundamentals/1785864990411-549239752.png)

*This is exactly the pair of specifications most relevant to planning any real training or fine-tuning job.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training job keeps the model and optimizer state and the current batch in VRAM. The CPU process launches a long stream of kernels for the forward pass and backward pass and optimizer step. The data loader on the CPU prepares the next batch in parallel so the GPU never waits. Multiple GPUs in one server talk over NVLink and servers talk over InfiniBand or Ethernet.

![A training job with data and model loaded onto GPU memory cores processing matrix operations in parallel results returned for next step](../images/gpu-fundamentals/1785864991975-793542232.png)

*This end-to-end view is exactly how a GPU participates in every single step of a neural network training loop.*

### 5.2 Component interaction

- The next lesson covers CUDA basics: the NVIDIA software platform that launches kernels on the GPU and how PyTorch uses it.
- VRAM management later in this module breaks down where GPU memory goes and how to reduce it.
- fp16 and bf16 lessons later in this module show how lower precision doubles Tensor Core speed and halves memory.
- QLoRA from the LoRA module and the Quantization module later in this course both exist to fit models into limited VRAM.

### 5.3 Scalability considerations

One GPU has a fixed amount of VRAM and a fixed peak speed. When a model's training state does not fit or a run would take too long you add GPUs. The Distributed Training Techniques module covers how to split data and models across them. Communication between GPUs then becomes a new bottleneck which is why NVLink bandwidth matters.

### 5.4 Where it fits in production

Common choices are the T4 (16 GB) on free Colab for learning and the L4 or RTX 4090 (24 GB) for LoRA on small models and the A100 or H100 (80 GB) for serious fine-tuning. Indian cloud providers and the global clouds rent these by the hour so teams pick the smallest GPU whose memory fits the job and whose speed meets the deadline.

---

## 6. Examples

### 6.1 Beginner example

Compute each GPU's ridge point and compare it with the arithmetic intensity of two matmuls from an LLM. Numbers are published dense fp16 Tensor Core peaks and HBM bandwidths.

```python
gpus = {
    "T4 (Colab free tier)": {"tflops_fp16": 65, "bandwidth_tbs": 0.32, "vram_gb": 16},
    "A100 80GB SXM": {"tflops_fp16": 312, "bandwidth_tbs": 2.04, "vram_gb": 80},
    "H100 80GB SXM": {"tflops_fp16": 989, "bandwidth_tbs": 3.35, "vram_gb": 80},
}


def matmul_intensity(m, k, n, bytes_per_value=2):
    flops = 2 * m * k * n
    bytes_moved = bytes_per_value * (m * k + k * n + m * n)
    return flops / bytes_moved


for name, g in gpus.items():
    ridge = g["tflops_fp16"] / g["bandwidth_tbs"]
    print(f"{name:22s} ridge point {ridge:5.0f} FLOPs/byte  VRAM {g['vram_gb']} GB")

print()
for m, k, n, label in [(1, 4096, 4096, "batch 1 decode step"), (4096, 4096, 4096, "big training matmul")]:
    ai = matmul_intensity(m, k, n)
    print(f"{label:20s} intensity {ai:7.1f} FLOPs/byte")
```

Output:

```text
T4 (Colab free tier)   ridge point   203 FLOPs/byte  VRAM 16 GB
A100 80GB SXM          ridge point   153 FLOPs/byte  VRAM 80 GB
H100 80GB SXM          ridge point   295 FLOPs/byte  VRAM 80 GB

batch 1 decode step  intensity     1.0 FLOPs/byte
big training matmul  intensity  1365.3 FLOPs/byte
```

A training matmul is far above every ridge point so it is compute bound and uses the Tensor Cores well. A batch of 1 multiplied by a weight matrix does about 1 FLOP per byte so it is badly memory bound. That is why batching matters so much on GPUs.

### 6.2 Intermediate example

Section 7 measures real matmul speed on the CPU and on whatever GPU your machine has. Run it on a Colab T4 and on your laptop and compare. It also shows fp16 running much faster than fp32 on hardware with fast half precision units.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 3 paper (2024) reports pre-training the 405B model on up to 16,384 H100 GPUs. Even at that scale the team measured utilisation as a share of peak bf16 FLOPS and reported about 38 to 43 percent model FLOPs utilisation. Getting close to a GPU's peak is hard. Memory bound operations and communication and failures all eat into it.

---

## 7. Code Implementation

### 7.1 Complete implementation

This benchmark times a 4096 × 4096 matrix multiplication on the CPU and on the GPU and converts the time to TFLOPS using 2·n³ FLOPs per matmul. It works with an NVIDIA GPU (cuda) or Apple silicon (mps) or CPU only.

```python
import time
import torch

if torch.cuda.is_available():
    device = "cuda"
    props = torch.cuda.get_device_properties(0)
    print(f"GPU: {props.name}  SMs: {props.multi_processor_count}  VRAM: {props.total_memory / 1e9:.1f} GB")
elif torch.backends.mps.is_available():
    device = "mps"
    print("GPU: Apple silicon (MPS backend)")
else:
    device = "cpu"
    print("No GPU found, running on CPU only")


def sync(dev):
    if dev == "cuda":
        torch.cuda.synchronize()
    elif dev == "mps":
        torch.mps.synchronize()


def matmul_tflops(dev, n=4096, dtype=torch.float32, repeats=10):
    a = torch.randn(n, n, device=dev, dtype=dtype)
    b = torch.randn(n, n, device=dev, dtype=dtype)
    a @ b
    sync(dev)
    start = time.perf_counter()
    for _ in range(repeats):
        c = a @ b
    sync(dev)
    seconds = (time.perf_counter() - start) / repeats
    return 2 * n ** 3 / seconds / 1e12, c


cpu_tflops, _ = matmul_tflops("cpu")
print(f"CPU   fp32 4096x4096 matmul: {cpu_tflops:6.2f} TFLOPS")
if device != "cpu":
    gpu_tflops, _ = matmul_tflops(device)
    print(f"{device.upper():5s} fp32 4096x4096 matmul: {gpu_tflops:6.2f} TFLOPS")
    half_tflops, _ = matmul_tflops(device, dtype=torch.float16)
    print(f"{device.upper():5s} fp16 4096x4096 matmul: {half_tflops:6.2f} TFLOPS")
```

Output on an Apple M5 Pro laptop. Your numbers will depend on your hardware:

```text
GPU: Apple silicon (MPS backend)
CPU   fp32 4096x4096 matmul:   0.58 TFLOPS
MPS   fp32 4096x4096 matmul:   6.00 TFLOPS
MPS   fp16 4096x4096 matmul:  25.31 TFLOPS
```

### 7.2 Code explanation

- The device check picks cuda first then Apple's mps then cpu. On an NVIDIA machine it also prints the GPU name and SM count and VRAM from torch.cuda.get_device_properties.
- GPU kernels run asynchronously. sync() waits for them to finish before reading the clock or the timing would only measure the launch.
- The first a @ b is a warm up so one time setup cost is not counted.
- TFLOPS = 2·n³ / seconds / 10¹². Compare your number with the GPU's published peak to see how well it is used.
- fp16 is several times faster than fp32 here. On NVIDIA GPUs fp16 and bf16 run on Tensor Cores which is the main reason for mixed precision training.

### 7.3 Best coding practices

- Move the model and each batch to the GPU once with .to(device). Avoid moving tensors back and forth inside the loop.
- Avoid .item() or print on GPU tensors every step. Each forces the CPU to wait for the GPU.
- Use batch sizes and hidden sizes that are multiples of 8 or 64 so Tensor Cores are used fully.
- Always synchronise before timing GPU code.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.cuda for NVIDIA GPUs and torch.backends.mps for Apple silicon and torch.xpu for Intel GPUs.
- cuBLAS and cuDNN: NVIDIA libraries that PyTorch calls for matrix multiplication and convolutions.
- JAX and TensorFlow which also run on NVIDIA GPUs and Google TPUs.
- AMD's ROCm platform which runs PyTorch on AMD Instinct GPUs such as the MI300X.

### 8.2 Frameworks

PyTorch hides most GPU details. You write model.to("cuda") and every operation then launches GPU kernels from libraries such as cuBLAS. The same code runs on many GPUs as long as the framework has a backend for them.

### 8.3 Tools

nvidia-smi shows each GPU's memory used and utilisation and temperature and power. nvtop gives a live view. NVIDIA Nsight Systems and the PyTorch profiler show which kernels take the time.

### 8.4 When to use each

Use a free T4 for learning and small LoRA runs. Use a 24 GB card for LoRA and QLoRA on models up to about 8B. Use A100 or H100 80 GB GPUs for full fine-tuning and long contexts and move to multiple GPUs when one is not enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tens to hundreds of times the throughput of a CPU for large matrix math.
- Tensor Cores make fp16 and bf16 and fp8 matrix math especially fast.
- High bandwidth memory feeds data far faster than CPU RAM.
- Available by the hour from many cloud providers.

### 9.2 Drawbacks

- VRAM is limited (16 to 80 GB on common GPUs and up to about 192 GB on the newest ones) and is often the real limit.
- Small or sequential work gives little speedup because launch overhead and memory waits dominate.
- High end GPUs are expensive and often in short supply.
- Copying data between CPU and GPU over PCIe is slow compared with on GPU memory.

### 9.3 Trade-offs

A GPU gives huge throughput for large uniform work in exchange for limited memory and higher cost and the need to keep it fed with data.

### 9.4 Common mistakes

- Picking a GPU by TFLOPS alone and then running out of VRAM.
- Timing GPU code without synchronising and reporting impossibly fast results.
- Letting the data loader run on a single CPU worker so the GPU waits idle between batches.
- Running a batch size of 1 and wondering why the expensive GPU is barely faster than a laptop.

---

## 10. Best Practices

### 10.1 Industry standards

Teams first estimate memory per parameter for the chosen method then pick the smallest GPU that fits. They track GPU utilisation and model FLOPs utilisation (MFU) to see how much of the hardware they actually use.

### 10.2 Optimization techniques

Use mixed precision so Tensor Cores are used. Increase batch size until memory is nearly full. Use several data loader workers with pinned memory. Use fused kernels and FlashAttention for memory bound parts.

### 10.3 Performance recommendations

If nvidia-smi shows utilisation well below 90 percent during training look for data loading stalls or frequent CPU synchronisation before buying faster GPUs.

---

## 11. Real Company Usage

### 11.1 Google

Google trains its largest models mainly on its own TPUs rather than GPUs. TPUs follow the same idea of many parallel matrix units next to high bandwidth memory.

### 11.2 OpenAI

OpenAI has said publicly that it trains its models on large NVIDIA GPU supercomputers built with Microsoft Azure.

### 11.3 Meta

Meta's Llama 3 paper reports training on clusters of up to 16,384 H100 GPUs with about 38 to 43 percent model FLOPs utilisation.

### 11.4 AlexNet

AlexNet (Krizhevsky and Sutskever and Hinton 2012) was trained on two NVIDIA GTX 580 GPUs with 3 GB each. It split the network across the two cards because one could not hold it.

### 11.5 Amazon

Amazon Web Services rents NVIDIA GPUs through EC2 instances such as the P4d with A100s and the P5 with H100s and also offers its own Trainium training chips.

### 11.6 Microsoft

Microsoft Azure offers NVIDIA GPU virtual machines such as the ND H100 v5 series for training.

### 11.7 Production architecture

A typical setup runs training jobs in containers on GPU nodes managed by Kubernetes or Slurm. Each job asks for a GPU type and count. Monitoring collects GPU memory and utilisation from every node.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a GPU fit and speed checker. For a given model size and method it estimates memory and checks it against the VRAM of a few common GPUs. It also benchmarks matmul TFLOPS on your own machine.

### 12.2 Step-by-step implementation

1. Write a function that estimates training memory in GB from parameters and bytes per parameter (16 for full AdamW and about 2 to 4 for LoRA style training plus activations).
2. Store VRAM and peak TFLOPS for T4 and L4 and A100 80GB and H100 80GB in a dictionary.
3. Report which GPUs fit a 1B and a 7B model for full fine-tuning and for LoRA.
4. Run the benchmark from section 7 and compare your measured TFLOPS with the peak of your device.
5. Repeat the benchmark for n = 256 and 1024 and 4096 and plot TFLOPS against n to see small work under use the GPU.

### 12.3 Production-ready approach

In production record the GPU type and driver and CUDA version with every run. Check memory fit before launch and watch utilisation during training so you notice stalls early.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the error "Expected all tensors to be on the same device" when the model is on cuda and a batch is still on cpu. Another is a CUDA out of memory error from a batch that is too large or from activations that were never freed.

### 13.2 Debugging techniques

Run nvidia-smi while training. Low utilisation means the GPU is waiting so check the data loader and CPU sync points. Use torch.cuda.memory_summary() to see what fills VRAM when you hit out of memory.

### 13.3 Monitoring

Track GPU utilisation and memory used and power and temperature for every GPU. Alert on GPUs that sit near zero utilisation during a job because they cost money for nothing.

### 13.4 Logging

Log GPU model and count and driver version and CUDA version and PyTorch version for every run. Results and speed can change between them.

### 13.5 Security

GPU memory is not always cleared between jobs on shared machines. Use isolated containers or dedicated instances for sensitive training data and restrict who can run jobs on GPU nodes.

### 13.6 Cost optimization

Pick the smallest GPU that fits. Use spot or preemptible instances with checkpointing for long jobs. Raise utilisation before adding more GPUs because a GPU at 40 percent utilisation wastes more than half its cost.

---

## 14. Summary

### 14.1 Key takeaways

- A GPU has thousands of simple cores grouped into SMs plus Tensor Cores for fast matrix math.
- Three numbers matter most: VRAM size and memory bandwidth and peak TFLOPS.
- Large matmuls are compute bound while element wise work and batch 1 inference are memory bound.
- Keeping the GPU busy needs large batches and few CPU syncs and a fast data loader.

### 14.2 Important points to remember

- Check memory fit first and speed second.
- Always synchronise before timing GPU code.
- The next lesson covers CUDA basics the software layer that lets code use GPUs.

### 14.3 Quick revision

A GPU runs the same operation on huge amounts of data at once using many SMs and Tensor Cores next to fast HBM memory. VRAM size and bandwidth and TFLOPS decide what fits and how fast it runs. The next lesson covers CUDA basics the software layer that lets code use GPUs.

