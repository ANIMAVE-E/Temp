# Tensors

*AI Engineer › PyTorch › PyTorch Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/tensors

The previous lesson covered installing and verifying PyTorch. This lesson covers tensors the core data structure every single PyTorch operation layer and model is ultimately built on top of.

![Raw numbers like an image's pixels or a sentence's words tensor holding them in a structured multi-dimensional array resulting in data ready for every PyTorch operation and model](../images/tensors/1785931680380-304795711.png)

*This is exactly what a tensor is: the structured container that turns raw numbers into something PyTorch can compute with directly.*

---

## 1. Introduction

### 1.1 What is it?

A tensor is PyTorch's core data structure a multi-dimensional array holding numeric data with a defined shape and data type ready for fast math operations and when needed automatic gradient tracking.

### 1.2 Why does it exist?

Tensors exist because plain Python lists are too slow for the heavy numeric computation deep learning requires. A list stores separate Python objects scattered in memory and every addition goes through the Python interpreter. A tensor stores all its numbers in one compact block of memory with a single data type. Its operations run in optimised C++ and CUDA code on the CPU or GPU and it can record operations for automatic gradients.

### 1.3 Why should you learn it?

Almost every error message you will see while learning PyTorch mentions a tensor's shape or dtype or device. If you can read those three properties quickly you can debug most beginner problems in seconds. Every later lesson from tensor operations to full training loops assumes you are comfortable with them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A spreadsheet organizes raw numbers into clear rows and columns making them easy to calculate with unlike a messy handwritten list. A tensor gives raw numeric data that same organized calculation-ready structure.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early prototype using plain Python lists to process image data took minutes to run a single training step. Converting that same data into PyTorch tensors and running it on a GPU cut that same step down to milliseconds.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The introduction to PyTorch covered earlier in this module explains the library at a high level. Tensors are the specific concrete data structure that makes everything else in PyTorch from simple math to full model training actually possible.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rank or ndim | The number of dimensions. A scalar has 0 and a vector has 1 and a matrix has 2 |
| Shape | The size of a tensor along each of its dimensions such as (8, 3, 32, 32) |
| Data type (dtype) | What kind of number a tensor holds like float32 or int64 |
| Device | Where a tensor lives in memory either the CPU or a GPU |
| requires_grad | A flag that tells PyTorch to record operations on this tensor so gradients can be computed later |

PyTorch picks sensible default dtypes. Python floats become float32 which is the standard precision for training. Python integers become int64 which is what classification labels and indices use. float16 and bfloat16 use half the memory and appear later in the mixed precision lesson.

### 3.2 Fundamental principles

A plain Python list is flexible but slow for numeric math. A PyTorch tensor instead is a fast GPU-ready gradient-trackable array.

![A plain Python list being flexible but slow for numeric math compared with a PyTorch tensor being a fast GPU-ready gradient-trackable array](../images/tensors/1785931682256-14989289.png)

*This comparison shows exactly what a tensor adds over an ordinary Python list: real speed hardware support and gradient tracking.*

### 3.3 Important components

- Shape describing how many dimensions a tensor has and their sizes.
- Data type defining what kind of numbers like decimals or integers a tensor stores.
- Device determining whether a tensor's computation happens on the CPU or a GPU.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take raw numeric data from any source.
> - Wrap it in a tensor with a defined shape and data type.
> - Move the tensor to a device CPU or GPU.
> - The tensor is ready for math operations and model input.

### 4.2 Internal processing

You take raw data wrap it in a tensor with a defined shape and type move it to the right device and the tensor is then ready for math operations and model input.

![Taking raw numeric data from any source wrapping it in a tensor with a defined shape and data type moving the tensor to a device CPU or GPU tensor ready for math operations and model input](../images/tensors/1785931683795-721296186.png)

*This flow is exactly the practical process behind turning raw data into a usable PyTorch tensor.*

### 4.3 Data flow

Reasons to use tensors instead of plain Python lists include running numeric operations far faster through vectorized math moving seamlessly between CPU and GPU hardware and supporting automatic gradient tracking for training.

![Why use tensors instead of plain Python lists including running numeric operations far faster through vectorized math moving seamlessly between CPU and GPU hardware and supporting automatic gradient tracking for training](../images/tensors/1785931685583-571433087.png)

*Recognizing these benefits together is exactly what a developer needs to see why tensors not plain lists are the foundation of every PyTorch program.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw data needing to enter a PyTorch model gets converted into a tensor with the right shape and type. That tensor flows through layers and operations inside the model producing an output tensor ready for loss calculation or prediction.

![Raw data needing to enter a PyTorch model data converted into a tensor with the right shape and type tensor flowing through layers and operations inside the model output tensor produced ready for loss calculation or prediction](../images/tensors/1785931687148-39290443.png)

*This end-to-end view is exactly how tensors fit into every stage of a real PyTorch model from raw input to final output.*

### 5.2 Component interaction

- The next lesson covers tensor operations the math you can perform directly on tensors.
- This builds directly on the introduction to PyTorch covered earlier in this module.
- It also connects to automatic differentiation covered in the Autograd module that tracks gradients specifically on tensor operations.

### 5.3 Scalability considerations

Tensors scale from a single small array up to massive multi-dimensional batches of data spread across multiple GPUs covered later in this category.

### 5.4 Where it fits in production

Every stage of a production deep learning pipeline from raw data loading to final model output represents data as tensors internally.

---

## 6. Examples

### 6.1 Beginner example

Create a one-dimensional tensor and check its shape and dtype. Notice that float values default to float32 while integer values default to int64.

```python
import torch

prices = torch.tensor([120.0, 250.5, 99.0])
counts = torch.tensor([3, 1, 4])

print(prices)
print("shape:", prices.shape, "dtype:", prices.dtype)
print("shape:", counts.shape, "dtype:", counts.dtype)
print("ndim:", prices.ndim, "elements:", prices.numel())
```

```text
tensor([120.0000, 250.5000,  99.0000])
shape: torch.Size([3]) dtype: torch.float32
shape: torch.Size([3]) dtype: torch.int64
ndim: 1 elements: 3
```

### 6.2 Intermediate example

Create a batch of images in the usual batch channels height width layout and move it to the best device. This example also shows an important memory detail. torch.from_numpy shares memory with the NumPy array while torch.tensor always copies the data.

```python
import numpy as np
import torch

images = torch.rand(8, 3, 32, 32)
print("batch shape:", images.shape)
print("one image:", images[0].shape)

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
images = images.to(device)
print("device:", images.device)

arr = np.array([1.0, 2.0, 3.0])
shared = torch.from_numpy(arr)
copied = torch.tensor(arr)
arr[0] = 100.0
print("from_numpy:", shared)
print("torch.tensor:", copied)

w = torch.tensor([0.5, -1.0], requires_grad=True)
print("tracks gradients:", w.requires_grad)
```

```text
batch shape: torch.Size([8, 3, 32, 32])
one image: torch.Size([3, 32, 32])
device: cpu
from_numpy: tensor([100.,   2.,   3.], dtype=torch.float64)
torch.tensor: tensor([1., 2., 3.], dtype=torch.float64)
tracks gradients: True
```

On a machine with an NVIDIA GPU the device line shows cuda:0. The from_numpy tensor changed to 100 when the NumPy array changed because both point to the same memory. The tensor made with torch.tensor kept its own copy.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An image classification pipeline loads 32 photos of size 224 by 224 and converts them into one four-dimensional float32 tensor of shape (32, 3, 224, 224) for batch size then colour channels then height then width. That tensor holds about 4.8 million numbers or roughly 19 MB. It is moved to the GPU in one transfer and passed to the model as a whole batch.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small script that creates tensors of different ranks and dtypes and prints their key properties.

```python
import torch


def describe_tensor(t):
    return {
        "shape": tuple(t.shape),
        "ndim": t.ndim,
        "dtype": t.dtype,
        "device": str(t.device),
    }


if __name__ == "__main__":
    scalar = torch.tensor(5.0)
    vector = torch.tensor([1.0, 2.0, 3.0])
    matrix = torch.zeros(2, 3)
    labels = torch.tensor([0, 1, 1])
    batch = torch.ones(4, 3, 28, 28, dtype=torch.float16)

    for name, tensor in [("scalar", scalar), ("vector", vector), ("matrix", matrix), ("labels", labels), ("batch", batch)]:
        info = describe_tensor(tensor)
        print(f"{name}: shape={info['shape']}, ndim={info['ndim']}, dtype={info['dtype']}, device={info['device']}")
```

```text
scalar: shape=(), ndim=0, dtype=torch.float32, device=cpu
vector: shape=(3,), ndim=1, dtype=torch.float32, device=cpu
matrix: shape=(2, 3), ndim=2, dtype=torch.float32, device=cpu
labels: shape=(3,), ndim=1, dtype=torch.int64, device=cpu
batch: shape=(4, 3, 28, 28), ndim=4, dtype=torch.float16, device=cpu
```

### 7.2 Code explanation

- torch.tensor creates a tensor directly from Python numbers or lists and infers the dtype from the values.
- torch.zeros and torch.ones create a tensor of a given shape filled with zeros or ones. The dtype argument overrides the default as with float16 here.
- The scalar has shape () and ndim 0 because it has no dimensions at all.
- labels are int64 because they were created from Python integers which is exactly what loss functions expect for class labels.

### 7.3 Best coding practices

- Check a tensor's shape immediately after creating or transforming it catching mistakes early.
- Be explicit about a tensor's data type when precision matters rather than relying on defaults.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing the core torch.Tensor class used throughout every part of the library.
- NumPy whose array interface closely resembles PyTorch tensors. torch.from_numpy and tensor.numpy convert between them and share memory on the CPU.
- Hugging Face Transformers whose tokenizers return PyTorch tensors directly when you pass return_tensors set to pt.

### 8.2 Frameworks

Every PyTorch-based framework including TorchVision and PyTorch Lightning covered later in this category builds directly on top of tensors.

### 8.3 Tools

Debugging tools and notebooks commonly print tensor shapes and values directly to help understand what is happening inside a model.

### 8.4 When to use each

Use a tensor for any data feeding into or coming out of a PyTorch model and a plain Python list only for simple non-numeric bookkeeping outside the model itself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tensors run numeric operations far faster than plain Python lists through vectorized math.
- They move seamlessly between CPU and GPU supporting hardware acceleration directly.

### 9.2 Drawbacks

- Tensors require a consistent shape and data type less flexible than a plain Python list.
- Moving a tensor between CPU and GPU has a real performance cost if done carelessly or too often.

### 9.3 Trade-offs

Tensors trade some of a plain list's flexibility for the speed structure and hardware support deep learning genuinely requires.

### 9.4 Common mistakes

- Mixing tensors on different devices like CPU and GPU in the same operation causing a device mismatch error.
- Assuming a tensor's shape without checking it leading to confusing errors deeper in a model.
- Passing float labels to a classification loss that expects int64 class indices.
- Forgetting that torch.from_numpy shares memory so changing the NumPy array also changes the tensor.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks tensor shapes and devices carefully at every step especially when debugging an unexpected error.

### 10.2 Optimization techniques

Minimize unnecessary movement of tensors between CPU and GPU since each transfer has a real performance cost.

### 10.3 Performance recommendations

Use vectorized tensor operations instead of Python loops wherever possible taking full advantage of PyTorch's speed.

---

## 11. Real Company Usage

### 11.1 Meta

PyTorch was created at Meta AI. Its tensor type is backed by a C++ library called ATen which holds the actual implementations for CPU and GPU.

### 11.2 OpenAI

OpenAI announced in January 2020 that it was standardising its deep learning work on PyTorch. Every model input and weight in that work is a tensor.

### 11.3 Tesla

Tesla's AI team described at PyTorch Developer Conference 2019 how its Autopilot networks are trained with PyTorch. Camera frames from the car become batches of image tensors.

### 11.4 Hugging Face

Hugging Face Transformers turns text into tensors of token IDs and attention masks with shapes such as (batch, sequence length) before any model sees it.

### 11.5 Uber

Uber AI Labs built Pyro a probabilistic programming library on top of PyTorch tensors and released it as open source in 2017.

### 11.6 NVIDIA

NVIDIA libraries such as cuBLAS and cuDNN run the actual math when a PyTorch tensor lives on an NVIDIA GPU.

### 11.7 Production architecture

A typical production architecture converts raw data into tensors as the very first step of a pipeline keeping that tensor representation consistent all the way through to the final model output.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script creating tensors of different shapes and inspecting their properties.

### 12.2 Step-by-step implementation

1. Create a scalar a vector and a two-dimensional tensor.
2. Print the shape data type and device of each tensor.
3. Move one tensor to a GPU if available or note that it remains on the CPU otherwise.
4. Discuss what would go wrong if two tensors of mismatched shapes were combined in an operation.

### 12.3 Production-ready approach

A production-ready approach checks tensor shapes and devices explicitly at key points minimizing unnecessary device transfers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is combining two tensors on different devices like one on the CPU and one on a GPU causing a runtime error.

### 13.2 Debugging techniques

When a tensor operation fails unexpectedly print the shape data type and device of every tensor involved to spot the mismatch quickly.

### 13.3 Monitoring

A tensor's memory use is numel multiplied by element_size. A float32 tensor of shape (64, 3, 224, 224) needs about 38.5 MB. Do this quick calculation before choosing batch sizes so you are not surprised by GPU memory errors.

### 13.4 Logging

Log tensor shapes at key points in a data pipeline supporting debugging when a model receives unexpected input.

### 13.5 Security

Ensure tensors holding sensitive raw data are handled with the same access controls as the original data source.

### 13.6 Cost optimization

Minimizing unnecessary CPU-GPU transfers and using efficient tensor operations reduces both training time and compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- A tensor is PyTorch's core data structure a multi-dimensional array with a defined shape type and device.
- Tensors run far faster than plain Python lists and support automatic gradient tracking.
- Every PyTorch operation layer and model is ultimately built on tensors.

### 14.2 Important points to remember

- Check a tensor's shape data type and device whenever debugging an unexpected error.
- Minimize unnecessary transfers between CPU and GPU for better performance.
- The next lesson covers tensor operations the math you can perform directly on tensors.

### 14.3 Quick revision

A tensor is PyTorch's core data structure a fast GPU-ready multi-dimensional array that every PyTorch operation and model is built on. The next lesson covers tensor operations the math you can perform directly on tensors.

