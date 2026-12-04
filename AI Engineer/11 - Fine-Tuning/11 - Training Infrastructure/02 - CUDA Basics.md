# CUDA Basics

*AI Engineer › Fine-Tuning › Training Infrastructure* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/cuda-basics

The previous lesson covered GPU hardware: SMs and Tensor Cores and HBM memory. Hardware alone does nothing. This lesson covers CUDA: the NVIDIA software platform that lets your Python training code run work on those cores. You will see what a CUDA kernel is and how PyTorch uses CUDA and how to check and fix your CUDA setup.

![Python training code with CUDA translating instructions for the GPU letting the GPU execute operations in parallel](../images/cuda-basics/1785865077233-891909153.png)

*This is exactly what CUDA does: it translates the instructions from training code into something the GPU hardware can actually execute in parallel.*

---

## 1. Introduction

### 1.1 What is it?

CUDA (Compute Unified Device Architecture) is NVIDIA's platform for general purpose computing on its GPUs. It was released in 2007. It has three parts. A programming model where you write kernels: functions that run on the GPU in thousands of threads at once. A compiler (nvcc) and runtime that launch those kernels. And a set of tuned libraries such as cuBLAS for matrix multiplication and cuDNN for deep learning operations and NCCL for communication between GPUs.

### 1.2 Why does it exist?

A GPU does not run Python. Something must turn "multiply these two matrices" into thousands of GPU threads with the right memory addresses. Before CUDA people had to disguise math as graphics shaders. CUDA gave a C++ like language and libraries for it. That is a big reason NVIDIA GPUs became the default for deep learning: PyTorch and TensorFlow were built on CUDA libraries from the start.

### 1.3 Why should you learn it?

You rarely write CUDA yourself but you deal with it every day. You choose a PyTorch build for a CUDA version. You read errors like "CUDA out of memory" or "no kernel image is available". You time code that runs asynchronously. Later lessons such as FlashAttention are custom CUDA kernels so knowing what a kernel is makes them easy to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a Mumbai dabbawala network. The office (your Python code) does not deliver lunch boxes itself. It hands a job to the network: deliver these 5000 boxes. The network splits the job into groups (blocks) and each group into individual carriers (threads) who each handle one box at the same time. The office does not wait at the door. It moves on to planning tomorrow while deliveries happen. CUDA works like this network: Python hands over a kernel and moves on while thousands of threads do the work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Pune rents an A100 for a fine-tuning job. The script runs but is very slow. torch.cuda.is_available() returns False because pip installed a CPU-only PyTorch build and the code chooses the CPU when no GPU is found. Eight paid GPU hours are wasted. A two line CUDA check at the start of the script would have failed the job in the first second.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson explained why a GPU is fast for matrix math. CUDA explains how a single line like y = x @ w in PyTorch reaches those cores and why GPU work runs in the background while Python continues.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CUDA | NVIDIA's platform and programming model for running general code on its GPUs |
| Host and device | Host is the CPU and its RAM. Device is the GPU and its VRAM |
| Kernel | A function that runs on the GPU. One launch runs it in many threads in parallel |
| Thread / block / grid | A thread handles a small piece of work. Threads are grouped in blocks that run on one SM. All blocks of a launch form the grid |
| Warp | A group of 32 threads that execute the same instruction together |
| Stream | A queue of GPU work. Kernels in one stream run in order and the CPU does not wait for them |
| CUDA Toolkit | The nvcc compiler and CUDA runtime and developer libraries |
| cuBLAS / cuDNN / NCCL | NVIDIA libraries for matrix math and neural network layers and multi-GPU communication |
| NVIDIA driver | The low level software that talks to the GPU. It must be new enough for the CUDA version you use |
| Compute capability | A version number of the GPU's features such as 8.0 for A100 and 9.0 for H100 |

### 3.2 Fundamental principles

The CUDA model is simple. Write a kernel that says what one thread does for one element. Launch it with enough threads to cover all elements. Each thread computes its own index from its block number and thread number and works on that element. The hardware schedules the blocks over the SMs. Every launch is asynchronous: the CPU queues it and moves on.

![Without CUDA code cannot directly talk to GPU compared with CUDA letting code send instructions the GPU understands](../images/cuda-basics/1785865079314-736290372.png)

*This comparison is exactly why CUDA is a required piece of software infrastructure for GPU-based training.*

### 3.3 Important components

- The NVIDIA driver which is installed on the machine and talks to the hardware. nvidia-smi comes with it.
- The CUDA runtime and libraries (cuBLAS and cuDNN and NCCL). PyTorch pip wheels bundle their own copies so you usually do not install the CUDA Toolkit separately.
- The framework layer: PyTorch picks a kernel for each operation and launches it on the current CUDA stream.
- Optional custom kernels written in CUDA C++ or in OpenAI's Triton language for operations the libraries do not cover well.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Your code runs y = x @ w with x and w on cuda.
> - PyTorch's dispatcher sees CUDA tensors and calls the cuBLAS matrix multiply.
> - cuBLAS picks a kernel tuned for this GPU and shape and launches it on the current stream.
> - The launch returns at once. Python continues to the next line while the GPU computes.
> - When you need the value on the CPU (print or .item() or .cpu()) PyTorch waits for the stream to finish. That wait is called a synchronisation.

### 4.2 Internal processing

Inside a kernel launch the grid of blocks is spread over the SMs. Each SM runs its threads in warps of 32. When one warp waits for memory the SM switches to another warp so the cores stay busy. That is why GPUs need many more threads than cores. Memory a thread allocates with torch tensors comes from PyTorch's caching allocator which reuses VRAM blocks instead of asking the driver every time.

![A framework calling into CUDA CUDA translating calls into GPU instructions GPU executing the requested computation](../images/cuda-basics/1785865080913-227922009.png)

*This flow is exactly how a simple line of Python training code ultimately ends up running on parallel GPU hardware.*

### 4.3 Data flow

The software stack from top to bottom is: your training script then PyTorch then the CUDA libraries and runtime then the NVIDIA driver then the GPU. The driver is the only piece installed at system level. One rule matters most: a newer driver supports older CUDA versions but an old driver cannot run code built for a newer CUDA. nvidia-smi shows the newest CUDA version the driver supports. torch.version.cuda shows the version your PyTorch build uses.

![The CUDA software stack including the CUDA Toolkit with compilers and libraries and cuDNN with optimized neural network operations](../images/cuda-basics/1785865082755-721020966.png)

*This is exactly the software stack sitting between a training framework and the raw GPU hardware.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A deep learning framework calls cuBLAS and cuDNN for most work and its own CUDA kernels for the rest. NCCL handles communication when more than one GPU is used. The driver passes everything to the hardware. The whole chain is usually packed into a container image such as an NVIDIA or PyTorch base image so every machine runs the same versions.

![A deep learning framework relying on CUDA and cuDNN NVIDIA driver talking to hardware GPU executing the actual computation](../images/cuda-basics/1785865084295-991496622.png)

*This end-to-end view is exactly the layered software stack that makes GPU-accelerated training possible from ordinary Python code.*

### 5.2 Component interaction

- The next lesson covers VRAM management: how PyTorch's CUDA caching allocator uses GPU memory and how to measure and reduce it.
- GPU fundamentals from the previous lesson explained the SMs and memory that CUDA kernels run on.
- FlashAttention later in this module is a custom CUDA kernel that keeps attention data in fast on-chip memory.
- NCCL from this lesson is the library behind the data parallel and FSDP training in the Distributed Training Techniques module.

### 5.3 Scalability considerations

The same CUDA code runs on small and large NVIDIA GPUs because the grid of blocks is spread over however many SMs the GPU has. A kernel compiled for one compute capability may need recompiling for a newer one which is why PyTorch wheels ship kernels for several GPU generations. Across GPUs NCCL uses NVLink inside a server and InfiniBand between servers.

### 5.4 Where it fits in production

Production teams pin a container image with a fixed PyTorch build and CUDA version and only check that each node's driver is new enough. Kernel heavy libraries such as FlashAttention and bitsandbytes and vLLM are built for specific CUDA versions so they are pinned too.

---

## 6. Examples

### 6.1 Beginner example

This is a real CUDA kernel in CUDA C++. Each thread adds one pair of numbers. The launch vector_add>> starts 4096 blocks of 256 threads which covers about one million elements. Compile it on a machine with the CUDA Toolkit using nvcc vector_add.cu -o vector_add.

```cpp
vector_add.cu
```

It prints:

```text
blocks=4096 threads=256 out[0]=3.0 out[n-1]=3.0
```

The line int i = blockIdx.x * blockDim.x + threadIdx.x is the heart of CUDA. Each thread works out which element it owns from its block number and its position in the block. The if (i < n) check stops extra threads in the last block from writing past the end.

### 6.2 Intermediate example

CUDA work is asynchronous. This example needs an NVIDIA GPU. It uses CUDA events which are timestamps recorded on the GPU stream itself so they measure GPU time correctly. The print right after the matmul runs before the GPU has finished.

```python
import torch

assert torch.cuda.is_available(), "this example needs an NVIDIA GPU"
a = torch.randn(8192, 8192, device="cuda")
torch.cuda.synchronize()

start = torch.cuda.Event(enable_timing=True)
end = torch.cuda.Event(enable_timing=True)

start.record()
c = a @ a
end.record()
print("Python reached this line before the GPU finished")
torch.cuda.synchronize()
ms = start.elapsed_time(end)
print(f"GPU time for one 8192x8192 matmul: {ms:.1f} ms")
print(f"Throughput: {2 * 8192 ** 3 / (ms / 1000) / 1e12:.1f} TFLOPS")
```

On an NVIDIA GPU the first print appears at once and the timing appears only after torch.cuda.synchronize(). If you timed the matmul with time.time() and no synchronisation you would only measure the launch which takes microseconds.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI released Triton in 2021 as a Python based language for writing GPU kernels without CUDA C++. PyTorch 2's torch.compile uses Triton to generate fused GPU kernels for many models. This is a real example of how CUDA level work has moved closer to Python: engineers write or generate custom kernels when the standard cuBLAS and cuDNN calls are not enough.

---

## 7. Code Implementation

### 7.1 Complete implementation

Run this check at the start of every training script. It reports the PyTorch build and CUDA version and each GPU and tells you exactly why CUDA is missing if it is.

```python
import torch


def cuda_report():
    print("PyTorch version:", torch.__version__)
    print("Built with CUDA:", torch.version.cuda)
    print("CUDA available:", torch.cuda.is_available())
    if not torch.cuda.is_available():
        if torch.version.cuda is None:
            print("This is a CPU-only PyTorch build. Install a CUDA build to use an NVIDIA GPU.")
        else:
            print("CUDA build found but no usable GPU. Check the NVIDIA driver with nvidia-smi.")
        return "cpu"
    print("cuDNN version:", torch.backends.cudnn.version())
    for i in range(torch.cuda.device_count()):
        props = torch.cuda.get_device_properties(i)
        major, minor = torch.cuda.get_device_capability(i)
        print(f"GPU {i}: {props.name}, compute capability {major}.{minor}, "
              f"{props.total_memory / 1e9:.1f} GB, {props.multi_processor_count} SMs")
    print("bf16 supported:", torch.cuda.is_bf16_supported())
    return "cuda"


if __name__ == "__main__":
    device = cuda_report()
    x = torch.randn(1000, 1000, device=device)
    print("Test matmul ran on:", (x @ x).device)
```

Output on a Mac with no NVIDIA GPU:

```text
PyTorch version: 2.15.0
Built with CUDA: None
CUDA available: False
This is a CPU-only PyTorch build. Install a CUDA build to use an NVIDIA GPU.
Test matmul ran on: cpu
```

On a CUDA machine the same script prints the CUDA version and cuDNN version and one line per GPU with its name and compute capability and memory and SM count and the test matmul runs on cuda:0.

### 7.2 Code explanation

- torch.version.cuda is the CUDA version PyTorch was built with. None means a CPU-only build and is the most common cause of a missing GPU.
- torch.cuda.is_available() is True only when a CUDA build finds a working driver and at least one GPU.
- get_device_capability tells you the GPU generation. bf16 needs compute capability 8.0 or higher (A100 and newer).
- The function returns the device string so the rest of the script uses one variable for every .to(device) call.

### 7.3 Best coding practices

- Fail fast: if you expect a GPU call sys.exit with a clear message when torch.cuda.is_available() is False instead of quietly training on CPU.
- Install PyTorch with the command from pytorch.org for your CUDA version. The wheel brings its own CUDA libraries so you only need a recent enough driver.
- Use CUDA events or torch.cuda.synchronize() when timing.
- Set CUDA_VISIBLE_DEVICES to choose which GPUs a process sees.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- CUDA Toolkit: the nvcc compiler and runtime for writing your own kernels.
- cuBLAS and cuDNN: matrix math and neural network primitives used by PyTorch.
- NCCL: fast collective communication between GPUs for distributed training.
- Triton: a Python language for writing GPU kernels used by torch.compile.

### 8.2 Frameworks

PyTorch and TensorFlow and JAX all run on top of CUDA libraries on NVIDIA GPUs. AMD GPUs use ROCm instead and PyTorch's ROCm build keeps the torch.cuda API names so most code runs unchanged.

### 8.3 Tools

nvidia-smi shows the driver version and the highest CUDA version it supports plus memory and utilisation per GPU. python -m torch.utils.collect_env prints the full PyTorch and CUDA and driver setup which is the first thing to share when asking for help. Nsight Systems shows the timeline of kernel launches.

### 8.4 When to use each

Use plain PyTorch on CUDA for almost everything. Use torch.compile when you want fused kernels without writing them. Write Triton or CUDA C++ kernels only when profiling shows one operation dominates and no library kernel is fast enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Mature and very fast libraries for every common deep learning operation.
- Supported by every major framework so most code needs no CUDA knowledge.
- Asynchronous launches keep the GPU busy while Python prepares the next work.
- A large ecosystem of custom kernels such as FlashAttention.

### 9.2 Drawbacks

- Tied to NVIDIA hardware. Other vendors need ROCm or other stacks.
- Driver and CUDA and library versions must be compatible and mismatches cause confusing errors.
- Asynchronous execution makes timing and error locations harder to read. An error can surface at a later line.
- Writing fast custom kernels needs deep knowledge of the memory hierarchy.

### 9.3 Trade-offs

CUDA gives deep performance on NVIDIA GPUs in exchange for vendor lock in and some version management work.

### 9.4 Common mistakes

- Installing a CPU-only PyTorch wheel on a GPU machine.
- Running with a driver older than the CUDA version of the PyTorch build which makes torch.cuda.is_available() return False.
- Timing GPU code with time.time() and no synchronisation.
- Reading the line number of a CUDA error literally. Use CUDA_LAUNCH_BLOCKING=1 to find the real failing line while debugging.

---

## 10. Best Practices

### 10.1 Industry standards

Teams build training images from a fixed PyTorch and CUDA base image and record the driver version of each node. Upgrades of PyTorch or CUDA happen together and are tested on a short run first.

### 10.2 Optimization techniques

Turn on torch.backends.cuda.matmul.allow_tf32 or torch.set_float32_matmul_precision("high") on A100 and newer GPUs to use Tensor Cores for fp32 matmuls. Try torch.compile to fuse small operations into fewer kernels. Set torch.backends.cudnn.benchmark = True for convolution models with fixed input shapes.

### 10.3 Performance recommendations

Profile before optimising. torch.profiler shows which CUDA kernels take the most time so you change the part that matters.

---

## 11. Real Company Usage

### 11.1 Google

Google trains mainly on TPUs with JAX and XLA rather than CUDA. Its GPU support in JAX and TensorFlow still runs through CUDA libraries on NVIDIA hardware.

### 11.2 OpenAI

OpenAI created Triton a Python language for writing GPU kernels released as open source in 2021.

### 11.3 Meta

Meta maintains PyTorch whose CUDA backend calls cuBLAS and cuDNN and NCCL and whose torch.compile generates Triton kernels.

### 11.4 FlashAttention

FlashAttention from Tri Dao and colleagues (2022) is a custom CUDA kernel for attention. It is now used by PyTorch's scaled_dot_product_attention and by most LLM training stacks.

### 11.5 Amazon

AWS Deep Learning AMIs and containers ship with tested NVIDIA drivers and CUDA and PyTorch versions for its GPU instances.

### 11.6 Microsoft

Microsoft's DeepSpeed library includes custom CUDA kernels such as fused Adam and fused transformer kernels for faster training.

### 11.7 Production architecture

A typical pipeline builds one container image per PyTorch and CUDA combination. A startup check prints the CUDA environment and fails fast if a GPU is missing. Nodes run a driver at least as new as the image needs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a CUDA environment doctor script. It reports the full CUDA setup and diagnoses the common failure cases and runs a short GPU benchmark when a GPU is found.

### 12.2 Step-by-step implementation

1. Start from the check in section 7 and add the driver version from nvidia-smi --query-gpu=driver_version --format=csv.
2. Diagnose three cases: CPU-only PyTorch build, CUDA build with no visible GPU and a working GPU.
3. On a working GPU time a large matmul with CUDA events and report TFLOPS.
4. Print bf16 support and compute capability so the user knows which precisions to use.
5. Run it on Google Colab with a T4 runtime and on a CPU runtime and compare the reports.

### 12.3 Production-ready approach

In production run the doctor check at container start and send its output to your logs. Pin PyTorch and CUDA versions in the image and keep node drivers up to date.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is torch.cuda.is_available() returning False on a GPU machine because of a CPU-only wheel or an old driver. Another is "CUDA error: no kernel image is available for execution on the device" which means a library was not compiled for your GPU's compute capability.

### 13.2 Debugging techniques

Run nvidia-smi to confirm the driver sees the GPU. Run python -m torch.utils.collect_env to see versions. Set CUDA_LAUNCH_BLOCKING=1 so kernels run one at a time and the error points to the real line.

### 13.3 Monitoring

Monitor GPU utilisation with nvidia-smi or DCGM exporters. Near zero utilisation during training usually means work is running on the CPU or the GPU is waiting on data.

### 13.4 Logging

Log the PyTorch version and torch.version.cuda and the cuDNN version and the driver version and the GPU name for every run.

### 13.5 Security

Install drivers and CUDA libraries only from NVIDIA or official framework channels and keep drivers patched since NVIDIA publishes security fixes for them. Do not load custom compiled kernels from untrusted sources because they run native code.

### 13.6 Cost optimization

A fail fast CUDA check prevents paying for GPU hours spent on CPU training. TF32 and torch.compile can speed up training on the same hardware at no extra cost.

---

## 14. Summary

### 14.1 Key takeaways

- CUDA is NVIDIA's platform for running kernels on GPUs through threads grouped into blocks and a grid.
- PyTorch uses CUDA libraries such as cuBLAS and cuDNN and NCCL and its pip wheels bundle them.
- Kernel launches are asynchronous so time GPU code with synchronisation.
- The driver must be new enough for the CUDA version of your PyTorch build.

### 14.2 Important points to remember

- Check torch.version.cuda and torch.cuda.is_available() at the start of every script.
- Use CUDA_LAUNCH_BLOCKING=1 to debug CUDA errors.
- The next lesson covers VRAM management: understanding and controlling GPU memory usage.

### 14.3 Quick revision

CUDA turns framework calls into GPU kernels that run in thousands of threads. PyTorch hides most of it behind cuBLAS and cuDNN and NCCL but you still manage versions and asynchronous timing and CUDA errors. The next lesson covers VRAM management understanding and controlling GPU memory usage.

