# GPU (CUDA) Basics

*AI Engineer › PyTorch › PyTorch Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/gpu-cuda-basics

The previous lesson covered broadcasting automatic shape matching between tensors. This lesson closes out the PyTorch Fundamentals module with GPU and CUDA basics moving tensors onto a GPU to run the same computation dramatically faster.

![Tensor sitting on the CPU moving it to a GPU unlocking massively parallel computation resulting in same math dramatically faster execution](../images/gpu-cuda-basics/1785932151638-15810643.png)

*This is exactly what moving to a GPU does: the same tensor math running dramatically faster through massive parallelism.*

---

## 1. Introduction

### 1.1 What is it?

GPU and CUDA basics cover moving PyTorch tensors and models onto a graphics processing unit using NVIDIA's CUDA platform to run tensor operations dramatically faster than a CPU alone could manage.

### 1.2 Why does it exist?

GPU support exists because deep learning is dominated by a few huge operations such as multiplying large matrices. A GPU has thousands of simple cores so it can compute thousands of elements of one operation at the same time. A CPU has a handful of powerful general-purpose cores. For large matrix math a modern GPU is often tens of times faster than a CPU.

### 1.3 Why should you learn it?

Everything from the earlier lessons in this module still applies on a GPU. The same tensors and operations simply run on different hardware. What changes is that you must manage where each tensor lives and how much GPU memory you use. These two skills prevent the most common runtime errors in the training loops you will write in the next modules.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single chef preparing a thousand identical sandwiches works far slower than a thousand assistants each preparing one sandwich at the same time. A GPU applies that same massive parallelism to tensor math.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research team's model took three full days to train on a CPU-only machine badly slowing down their experimentation pace. Moving the exact same training code to a GPU cut that same training run down to under two hours.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tensors and broadcasting both covered earlier in this module define how PyTorch represents and combines data. GPU support is what actually makes running that math at real-world scale practical not just theoretically possible.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CUDA | NVIDIA's platform letting software run computation directly on a GPU |
| Device | Where a tensor or model lives such as cpu or cuda:0 for the first GPU |
| MPS | The backend for Apple silicon GPUs selected with torch.device('mps') |
| Asynchronous execution | GPU operations are queued and Python moves on before they finish. Reading a result or calling torch.cuda.synchronize waits for them |
| Pinned memory | Page-locked CPU memory that allows faster and non-blocking copies to the GPU |
| CUDA out of memory | An error that occurs when a GPU runs out of memory for the current batch or model |

### 3.2 Fundamental principles

A CPU has a few powerful cores great for general tasks. A GPU instead has thousands of simpler cores great for parallel tensor math.

![CPU having a few powerful cores great for general tasks compared with GPU having thousands of simpler cores great for parallel tensor math](../images/gpu-cuda-basics/1785932153654-818783861.png)

*This comparison shows exactly why a GPU is so well suited to deep learning: the same kind of simple repeated math run in massive parallel.*

### 3.3 Important components

- The device specifying whether a tensor or model runs on the CPU or a GPU.
- CUDA NVIDIA's software layer that PyTorch uses to communicate with GPU hardware.
- GPU memory a limited resource that must be managed carefully to avoid running out during training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check whether a compatible GPU is available.
> - Move the model and data tensors onto that device.
> - Run training and inference operations on the GPU.
> - Computation completes far faster than on a CPU alone.

### 4.2 Internal processing

When you call an operation on a cuda tensor PyTorch adds a kernel launch to a queue on the GPU and returns at once. The GPU works through the queue while Python prepares the next step. Your code only waits when it needs a value on the CPU such as loss.item() or printing a tensor. PyTorch also keeps freed GPU memory in a caching allocator so it can reuse it quickly. That is why nvidia-smi often shows more memory in use than torch.cuda.memory_allocated reports.

![Checking whether a compatible GPU is available moving the model and data tensors onto that device running training and inference operations on the GPU computation completing far faster than on a CPU alone](../images/gpu-cuda-basics/1785932155299-415526718.png)

*This flow is exactly the practical process behind moving PyTorch work onto a GPU for real speed gains.*

### 4.3 Data flow

Reasons to train on a GPU instead of a CPU alone include computing thousands of elements of each tensor operation in parallel cutting training time from days down to hours and making large modern models practical to train at all.

![Why train on a GPU instead of a CPU alone including running thousands of tensor operations in true parallel cutting training time from days down to hours and making large modern models practical to train at all](../images/gpu-cuda-basics/1785932156972-502159981.png)

*Recognizing these benefits together is exactly what a developer needs to see why GPU acceleration is treated as essential not optional for real deep learning work.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training job needing to process millions of tensor operations has its model and data moved onto a GPU device. The GPU runs forward and backward passes in massive parallel letting training complete in a fraction of the CPU-only time.

![A training job needing to process millions of tensor operations model and data moved onto GPU device GPU running forward and backward passes in massive parallel training completing in a fraction of the CPU-only time](../images/gpu-cuda-basics/1785932158711-848075652.png)

*This end-to-end view is exactly how GPU acceleration fits into a real training job dramatically cutting down total time.*

### 5.2 Component interaction

- The next module covers Autograd automatic differentiation powering every model's training.
- This closes out the PyTorch Fundamentals module following tensors tensor operations indexing and slicing reshaping and broadcasting.
- It also connects to mixed precision training and multi-GPU training both covered in the Model Optimization module that build further on this same GPU foundation.

### 5.3 Scalability considerations

A single GPU speeds up training significantly and scaling further to multiple GPUs covered later in this category speeds up even larger training jobs further still.

### 5.4 Where it fits in production

Production model training almost always runs on GPU hardware reserving CPU-only execution mainly for lightweight inference or environments without GPU access.

---

## 6. Examples

### 6.1 Beginner example

Check for a GPU and create tensors directly on the chosen device. Creating with device= avoids building the tensor on the CPU first and then copying it.

```python
import torch

print("CUDA available:", torch.cuda.is_available())
print("GPU count:", torch.cuda.device_count())

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
x = torch.randn(3, 3, device=device)
y = torch.ones(3, 3).to(device)
z = x @ y
print("z lives on:", z.device)
print("back on CPU as NumPy:", z.cpu().numpy().shape)
```

Output on a machine without an NVIDIA GPU. With a GPU the first lines show True and the GPU count and the device shows cuda:0.

```text
CUDA available: False
GPU count: 0
z lives on: cpu
back on CPU as NumPy: (3, 3)
```

NumPy only works with CPU memory so a GPU tensor must come back with .cpu() before calling .numpy().

### 6.2 Intermediate example

Move the model to the device once and move each batch inside the loop. model.to(device) moves every parameter in place.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

model = nn.Linear(4, 1).to(device)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
loss_fn = nn.MSELoss()

X = torch.randn(64, 4)
y = X.sum(dim=1, keepdim=True)

for step in range(200):
    xb, yb = X.to(device), y.to(device)
    loss = loss_fn(model(xb), yb)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

print("model on:", next(model.parameters()).device)
print("final loss below 0.001:", loss.item() < 1e-3)
```

```text
model on: cpu
final loss below 0.001: True
```

Here the target is just the sum of the four inputs so a single linear layer learns it almost perfectly. On a GPU machine the first line shows cuda:0 and nothing else in the code changes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A computer vision team fine-tunes an image classifier on 2 lakh product photos. On a 16-core CPU server one epoch takes several hours. On a single data centre GPU the same code with model.to('cuda') and batches moved to the GPU finishes an epoch in minutes. The team now tries ten ideas in a day instead of one.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a script that picks a device moves a tensor to it and times a large matrix multiplication. On a GPU it also prints the GPU name and how much memory PyTorch has allocated.

```python
import time
import torch


def get_device():
    if torch.cuda.is_available():
        return torch.device("cuda")
    return torch.device("cpu")


def timed_matmul(device, size=2048, repeats=10):
    a = torch.randn(size, size, device=device)
    b = torch.randn(size, size, device=device)
    a @ b
    if device.type == "cuda":
        torch.cuda.synchronize()
    start = time.perf_counter()
    for _ in range(repeats):
        a @ b
    if device.type == "cuda":
        torch.cuda.synchronize()
    return (time.perf_counter() - start) / repeats


if __name__ == "__main__":
    device = get_device()
    print("Using device:", device)

    data = torch.tensor([1.0, 2.0, 3.0])
    data_on_device = data.to(device)
    print("Tensor device:", data_on_device.device)

    if device.type == "cuda":
        print("GPU name:", torch.cuda.get_device_name(0))
        print(f"GPU matmul: {timed_matmul(device) * 1000:.2f} ms")
        print(f"Memory allocated: {torch.cuda.memory_allocated() / 1e6:.1f} MB")
    print(f"CPU matmul: {timed_matmul(torch.device('cpu')) * 1000:.2f} ms")
```

Example output on a laptop without an NVIDIA GPU. The timing changes from run to run and machine to machine. On a GPU machine you also see the GPU name and a GPU time that is usually many times smaller than the CPU time.

```text
Using device: cpu
Tensor device: cpu
CPU matmul: 17.28 ms
```

### 7.2 Code explanation

- torch.cuda.is_available checks whether a compatible NVIDIA GPU and driver are present on the current machine.
- torch.device creates a device object representing either the GPU or a CPU fallback.
- The to method returns a copy of the tensor on the chosen device. For a tensor you must keep the returned value because the original stays where it was.
- timed_matmul runs one warm-up multiplication first and calls torch.cuda.synchronize before reading the clock. Without it you would only measure how long it took to queue the work.
- torch.cuda.memory_allocated reports memory used by live tensors which helps when tuning batch size.

### 7.3 Best coding practices

- Always check GPU availability with a fallback to CPU so code runs correctly on any machine.
- Move both the model and its data to the same device before running any operation between them.
- Avoid calling .item() or printing GPU tensors on every step since each call forces the CPU to wait for the GPU.
- Use pin_memory=True in DataLoader and .to(device, non_blocking=True) to overlap data copies with computation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing built-in device management through torch.cuda and torch.device.
- NVIDIA libraries such as cuBLAS and cuDNN which PyTorch GPU wheels ship with so you do not install them separately. Only the NVIDIA driver must be installed on the machine.
- ROCm builds of PyTorch for AMD GPUs which still use the same torch.cuda API and the cuda device name.
- nvidia-smi the command line tool that shows GPU utilisation memory and running processes.

### 8.2 Frameworks

Distributed training frameworks covered in the Model Optimization module build directly on top of these GPU basics to scale across multiple devices.

### 8.3 Tools

Run nvidia-smi or watch -n 1 nvidia-smi during training. Low GPU utilisation usually means the data loader is too slow. torch.cuda.max_memory_allocated shows the peak memory a training step needed.

### 8.4 When to use each

Use a GPU whenever available for training or heavy inference and CPU-only execution for lightweight tasks or environments without GPU access.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A GPU computes thousands of elements of each tensor operation in parallel dramatically speeding up training.
- It makes training large modern deep learning models practical within a reasonable amount of time.

### 9.2 Drawbacks

- GPU memory is limited and a model or batch that is too large can trigger an out-of-memory error.
- Not every machine has a compatible GPU so code must handle a CPU fallback gracefully.

### 9.3 Trade-offs

GPU training trades hardware cost and setup complexity for dramatically faster training times that make real experimentation practical.

### 9.4 Common mistakes

- Leaving a model on the CPU while data is on the GPU or vice versa causing a device mismatch error.
- Using a batch size too large for available GPU memory triggering an out-of-memory error.
- Writing x.to(device) without assigning the result so x stays on the CPU.
- Timing GPU code without torch.cuda.synchronize and concluding that the GPU is impossibly fast.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always checks GPU availability with a graceful CPU fallback and monitors GPU memory usage during training.

### 10.2 Optimization techniques

Choose a batch size that fits comfortably within available GPU memory. If you hit an out-of-memory error halve the batch size first. Mixed precision covered in the Model Optimization module roughly halves activation memory too.

### 10.3 Performance recommendations

Move the model to the device once at the start rather than moving individual tensors back and forth repeatedly during training.

---

## 11. Real Company Usage

### 11.1 NVIDIA

NVIDIA created CUDA in 2007 and ships the cuBLAS and cuDNN libraries that PyTorch calls for matrix multiplication and convolution on its GPUs.

### 11.2 Meta

Meta reported in its Llama 3 paper that the largest model was trained on up to 16 thousand H100 GPUs. Each one runs the same kind of cuda tensors shown in this lesson.

### 11.3 OpenAI

OpenAI trains its models on large GPU supercomputers built with Microsoft Azure.

### 11.4 Amazon Web Services

AWS rents NVIDIA GPU machines such as the EC2 P5 instances with H100 GPUs so teams can train without buying hardware.

### 11.5 Google

Google Colab offers free notebook access to NVIDIA GPUs with usage limits which makes it a common starting point for learners without a GPU.

### 11.6 Apple

Apple worked with the PyTorch team to add the MPS backend in PyTorch 1.12 so Macs with Apple silicon can run tensors on their built-in GPU with torch.device('mps').

### 11.7 Production architecture

A typical production architecture provisions dedicated GPU machines for training reserving lighter CPU-based infrastructure mainly for serving smaller models at inference time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that checks for GPU availability and moves both a model and data onto the correct device.

### 12.2 Step-by-step implementation

1. Write a function that returns cuda then mps then cpu depending on what is available.
2. Create two 4096 by 4096 tensors on that device and time a matrix multiplication with proper synchronisation.
3. Run the same multiplication on the CPU and compare the times.
4. Combine one GPU tensor with one CPU tensor on purpose and read the device mismatch error message carefully.

### 12.3 Production-ready approach

A production-ready approach always includes a CPU fallback moves the model once at the start and monitors GPU memory usage throughout training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a device mismatch where the model sits on one device and the input data sits on another causing a clear but sometimes confusing runtime error.

### 13.2 Debugging techniques

When a device mismatch error occurs print x.device for every input and next(model.parameters()).device for the model. For an out-of-memory error print torch.cuda.memory_summary() to see what is using memory and check that you are not keeping old loss tensors with their graphs in a list.

### 13.3 Monitoring

Monitor GPU memory usage and utilization throughout training watching for an out-of-memory error or an underused GPU.

### 13.4 Logging

Log which device a training run used supporting later comparison of training speed across different hardware setups.

### 13.5 Security

Ensure shared GPU infrastructure used for sensitive training data has appropriate access controls between different users or teams.

### 13.6 Cost optimization

Choosing an appropriately sized GPU and batch size for a given model avoids paying for unused capacity or wasting time on out-of-memory retries.

---

## 14. Summary

### 14.1 Key takeaways

- GPU acceleration runs tensor operations in massive parallel dramatically speeding up training.
- A device check with a CPU fallback keeps code working correctly on any machine.
- GPU memory is a limited resource requiring careful batch size and model size management.

### 14.2 Important points to remember

- Always include a graceful CPU fallback when checking for GPU availability.
- Keep the model and data on the same device to avoid a mismatch error.
- The next module covers Autograd automatic differentiation powering every model's training.

### 14.3 Quick revision

GPU and CUDA basics move tensors and models onto a GPU running the same math dramatically faster through massive parallelism. The next module covers Autograd automatic differentiation powering every model's training.

