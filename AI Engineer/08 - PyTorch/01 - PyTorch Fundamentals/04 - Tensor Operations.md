# Tensor Operations

*AI Engineer › PyTorch › PyTorch Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/tensor-operations

The previous lesson covered tensors PyTorch's core data structure. This lesson covers tensor operations the actual math addition multiplication matrix multiplication and more that you run directly on tensors to transform data.

![Two or more tensors tensor operations combining them with math like add multiply or matmul resulting in a new tensor holding the result](../images/tensor-operations/1785931763891-99426086.png)

*This is exactly what a tensor operation does: taking one or more tensors and producing a new tensor holding the mathematical result.*

---

## 1. Introduction

### 1.1 What is it?

A tensor operation is a mathematical function like addition multiplication or matrix multiplication applied directly to one or more tensors producing a new tensor as the result.

### 1.2 Why does it exist?

Tensor operations exist because every part of a neural network from a single layer to a full forward pass is really just a sequence of these mathematical operations applied to tensors.

### 1.3 Why should you learn it?

Every layer you will build later is a few tensor operations. A linear layer is one matrix multiplication plus a bias addition. A loss function is element-wise math followed by a reduction such as mean. Once you can read these operations and predict their output shapes the code of real models stops looking like magic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An assembly line applying the same step to every item at once rather than handling each item one by one finishes far faster. A vectorized tensor operation applies math to every element that same fast parallel way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early prototype used a Python for-loop to multiply each element of a large dataset one at a time taking several minutes per batch. Switching to a single vectorized tensor operation did the exact same math in a fraction of a second.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tensors covered in the previous lesson are the container holding data. Tensor operations are what actually transform that data useful for literally everything a neural network does internally.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Element-wise operation | An operation applied independently to each matching element like addition |
| Matrix multiplication | Combining two matrices with linear algebra rules. A (m, n) matrix times a (n, p) matrix gives a (m, p) result |
| Reduction | An operation such as sum mean or max that collapses one or more dimensions |
| dim argument | Tells a reduction which dimension to collapse. dim=0 works down the rows and dim=1 works across the columns |
| In-place operation | A method ending in an underscore such as add_ that changes the tensor itself instead of returning a new one |
| Vectorization | Running an operation across all elements at once instead of one at a time |

### 3.2 Fundamental principles

A Python for-loop over elements is slow working one value at a time. A vectorized tensor operation instead is fast working on every element at once.

![A Python for-loop over elements being slow one value at a time compared with a vectorized tensor operation being fast every element at once](../images/tensor-operations/1785931765788-886887654.png)

*This comparison shows exactly why tensor operations matter: the same math done dramatically faster through vectorization.*

### 3.3 Important components

- Element-wise operations like addition or multiplication applied independently across matching positions.
- Matrix multiplication combining two tensors following specific linear algebra rules.
- Reduction operations like sum or mean collapsing a tensor down to fewer values.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take one or more tensors as input.
> - Apply an operation like addition or matrix multiplication.
> - PyTorch runs the operation across every element in parallel.
> - A new result tensor is produced with the correct shape.

### 4.2 Internal processing

Each operation call is dispatched by PyTorch to a kernel for the tensor's device and dtype. On the CPU the kernel uses SIMD instructions and several threads. On a GPU thousands of threads each handle a few elements. Matrix multiplication goes to highly tuned libraries such as cuBLAS on NVIDIA GPUs. When dtypes differ PyTorch promotes them so an int64 tensor plus a float32 tensor gives a float32 result.

![Taking one or more tensors as input applying an operation like addition or matrix multiplication PyTorch running the operation across every element in parallel a new result tensor produced with the correct shape](../images/tensor-operations/1785931767503-73139537.png)

*This flow is exactly the practical process behind running any tensor operation.*

### 4.3 Data flow

Reasons to use built-in tensor operations instead of manual loops include running dramatically faster through vectorized parallel math working automatically on GPU and keeping gradient tracking intact for training.

![Why use built-in tensor operations instead of manual loops including running dramatically faster through vectorized parallel math working automatically on GPU and keeping gradient tracking intact for training](../images/tensor-operations/1785931769066-356540998.png)

*Recognizing these benefits together is exactly what a developer needs to see why built-in tensor operations always beat a manual loop.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model needing to transform input data through its layers has each layer apply tensor operations like matmul and element-wise math. Operations chain together each producing a new intermediate tensor until a final output tensor is produced after all operations complete.

![A model needing to transform input data through its layers each layer applying tensor operations like matmul and element-wise math operations chaining together each producing a new intermediate tensor final output tensor produced after all operations complete](../images/tensor-operations/1785931770657-734741921.png)

*This end-to-end view is exactly how tensor operations chain together inside a real neural network layer by layer.*

### 5.2 Component interaction

- The next lesson covers tensor indexing and slicing selecting specific parts of a tensor.
- This builds directly on tensors covered in the previous lesson.
- It also connects to layers covered in the Neural Network Basics module each of which is really just a specific combination of tensor operations.

### 5.3 Scalability considerations

Tensor operations scale efficiently to very large batches and high-dimensional data especially when run on a GPU designed for exactly this kind of parallel math.

### 5.4 Where it fits in production

Every production PyTorch model relies entirely on tensor operations internally from the first layer through to the final prediction.

---

## 6. Examples

### 6.1 Beginner example

Element-wise operations pair up elements in the same position. Operators such as + and * and / and ** all work this way and torch functions such as torch.sqrt apply to every element.

```python
import torch

a = torch.tensor([1.0, 2.0, 3.0])
b = torch.tensor([10.0, 20.0, 30.0])

print(a + b)
print(a * b)
print(b / a)
print(a ** 2)
print(torch.sqrt(a))
```

```text
tensor([11., 22., 33.])
tensor([10., 40., 90.])
tensor([10., 10., 10.])
tensor([1., 4., 9.])
tensor([1.0000, 1.4142, 1.7321])
```

### 6.2 Intermediate example

A linear layer multiplies a batch of inputs by a weight matrix and adds a bias. Two rows of three features times a (3, 2) weight matrix gives two rows of two outputs. The inner sizes must match. Then reductions with dim summarise the result.

```python
import torch

x = torch.tensor([[1.0, 2.0, 3.0],
                  [4.0, 5.0, 6.0]])
W = torch.tensor([[0.1, 0.2],
                  [0.3, 0.4],
                  [0.5, 0.6]])
bias = torch.tensor([1.0, -1.0])

out = x @ W + bias
print("x:", x.shape, "W:", W.shape, "out:", out.shape)
print(out)
print("row sums:", out.sum(dim=1))
print("column means:", out.mean(dim=0))
```

```text
x: torch.Size([2, 3]) W: torch.Size([3, 2]) out: torch.Size([2, 2])
tensor([[3.2000, 1.8000],
        [5.9000, 5.4000]])
row sums: tensor([ 5.0000, 11.3000])
column means: tensor([4.5500, 3.6000])
```

Check the first value by hand: 1 times 0.1 plus 2 times 0.3 plus 3 times 0.5 is 2.2 and adding the bias 1.0 gives 3.2. The bias of shape (2,) is added to every row which is broadcasting covered later in this module.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A neural network layer computes its output by multiplying an input tensor against a weight matrix using matrix multiplication then adding a bias tensor all in one fast vectorized sequence of tensor operations.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a script that runs the most common operation types on two small matrices and shows the difference between an in-place method and a normal one.

```python
import torch


def run_operations(a, b):
    return {
        "sum": a + b,
        "elementwise_product": a * b,
        "matmul": a @ b.T,
        "mean": a.mean(),
        "max_per_row": a.max(dim=1).values,
    }


if __name__ == "__main__":
    a = torch.tensor([[1.0, 2.0], [3.0, 4.0]])
    b = torch.tensor([[5.0, 6.0], [7.0, 8.0]])

    for name, value in run_operations(a, b).items():
        print(f"{name}:\n{value}\n")

    c = a.clone()
    c.add_(1.0)
    print("in-place add_ changed c:\n", c)
    print("a is unchanged:\n", a)
```

```text
sum:
tensor([[ 6.,  8.],
        [10., 12.]])

elementwise_product:
tensor([[ 5., 12.],
        [21., 32.]])

matmul:
tensor([[17., 23.],
        [39., 53.]])

mean:
2.5

max_per_row:
tensor([2., 4.])

in-place add_ changed c:
 tensor([[2., 3.],
        [4., 5.]])
a is unchanged:
 tensor([[1., 2.],
        [3., 4.]])
```

### 7.2 Code explanation

- The + and * operators run element-wise addition and multiplication directly on matching tensors.
- The @ operator is the same as torch.matmul and performs real matrix multiplication. Compare its result with the element-wise product to see how different they are.
- a.mean() reduces all four values to a single number 2.5. a.max(dim=1).values reduces each row to its largest value.
- clone makes an independent copy so add_ changes c in place while a stays the same.

### 7.3 Best coding practices

- Use built-in vectorized operations instead of writing a manual Python loop over tensor elements.
- Double-check whether you need element-wise multiplication or true matrix multiplication since they behave very differently.
- Always pass dim to reductions on batched data. A plain sum adds the whole batch together.
- Avoid in-place operations on tensors that need gradients because autograd may still need the old values.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing a comprehensive set of tensor operations covering nearly every mathematical need.
- NumPy whose operation naming and behavior closely parallel PyTorch's tensor operations.

### 8.2 Frameworks

Every neural network layer covered in the Neural Network Basics module is internally implemented using a specific sequence of tensor operations.

### 8.3 Tools

torch.profiler shows which operations take the most time. torch.compile can fuse several small element-wise operations into one GPU kernel which you will meet in the Production PyTorch module.

### 8.4 When to use each

Use element-wise operations for independent per-position math and matrix multiplication specifically when combining data through a linear transformation like a neural network layer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tensor operations run dramatically faster than manual loops through vectorized parallel math.
- They work automatically on GPU hardware without any special code changes.

### 9.2 Drawbacks

- Mismatched tensor shapes in an operation cause a runtime error that can be confusing at first.
- Some operations like matrix multiplication follow strict mathematical rules that differ from simple element-wise math.

### 9.3 Trade-offs

Tensor operations trade the flexibility of a manual loop for dramatically better speed and automatic hardware acceleration.

### 9.4 Common mistakes

- Confusing element-wise multiplication with matrix multiplication producing an unexpected result shape.
- Running an operation on tensors with incompatible shapes causing a runtime error.
- Calling sum or mean without dim and silently mixing values from different examples in a batch.
- Dividing two int64 tensors with // and losing the fractional part when / was intended.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always prefers built-in vectorized tensor operations over any manual Python loop for numeric computation.

### 10.2 Optimization techniques

Combine multiple operations into fewer larger vectorized calls where possible reducing overhead compared to many small operations.

### 10.3 Performance recommendations

Check tensor shapes before an operation runs catching a mismatch early rather than debugging a confusing downstream error.

---

## 11. Real Company Usage

### 11.1 Meta

Meta builds and maintains PyTorch. Every operation in this lesson is listed in its native function registry and has separate CPU and CUDA implementations.

### 11.2 NVIDIA

When tensors live on an NVIDIA GPU PyTorch calls NVIDIA's cuBLAS library for matrix multiplication and cuDNN for convolutions.

### 11.3 OpenAI

OpenAI created Triton a language for writing GPU kernels. torch.compile uses Triton to generate fused kernels that combine many element-wise tensor operations into one.

### 11.4 Microsoft

Microsoft's DeepSpeed library builds on PyTorch tensor operations and adds custom fused kernels to train and serve very large models.

### 11.5 Google

The PyTorch/XLA project lets the same tensor operations run on Google Cloud TPUs by compiling them with the XLA compiler.

### 11.6 Hugging Face

The attention code in Hugging Face Transformers is built from the operations in this lesson: a matrix multiplication of queries and keys then a softmax then another matrix multiplication with values.

### 11.7 Production architecture

A typical production architecture runs millions of tensor operations per second during training and inference almost entirely on GPU hardware for speed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script performing several common tensor operations and comparing their results.

### 12.2 Step-by-step implementation

1. Create two small matrices as tensors.
2. Compute their element-wise sum element-wise product and matrix multiplication.
3. Print each result and note how the shapes differ between element-wise and matrix multiplication.
4. Discuss when you would use each type of operation in a real neural network layer.

### 12.3 Production-ready approach

A production-ready approach always uses vectorized operations checks shapes before combining tensors and chooses the correct operation type deliberately.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using element-wise multiplication when matrix multiplication was actually intended producing a silently wrong result shape.

### 13.2 Debugging techniques

When a tensor operation produces an unexpected shape print the shapes of every input tensor and check which operation type was actually used.

### 13.3 Monitoring

GPU operations run asynchronously. When timing an operation call torch.cuda.synchronize before reading the clock or the measured time will be far too small.

### 13.4 Logging

Log tensor shapes at key operations in a model's forward pass supporting debugging of unexpected shape errors.

### 13.5 Security

Ensure tensor operations on sensitive data run in an appropriately access-controlled environment.

### 13.6 Cost optimization

Using efficient vectorized tensor operations instead of manual loops significantly reduces both training time and compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Tensor operations are the mathematical functions like addition and matrix multiplication run directly on tensors.
- They run dramatically faster than manual loops through vectorized parallel math.
- Every neural network layer is internally built from a specific sequence of tensor operations.

### 14.2 Important points to remember

- Always prefer built-in vectorized operations over a manual Python loop.
- Distinguish carefully between element-wise operations and matrix multiplication.
- The next lesson covers tensor indexing and slicing selecting specific parts of a tensor.

### 14.3 Quick revision

Tensor operations are the mathematical functions like addition and matrix multiplication that transform tensors running dramatically faster than a manual loop through vectorized math. The next lesson covers tensor indexing and slicing selecting specific parts of a tensor.

