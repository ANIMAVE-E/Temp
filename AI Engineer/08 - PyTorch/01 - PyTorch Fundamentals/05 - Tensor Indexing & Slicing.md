# Tensor Indexing & Slicing

*AI Engineer › PyTorch › PyTorch Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/tensor-indexing-slicing

The previous lesson covered tensor operations the math you run on tensors. This lesson covers indexing and slicing how you select specific rows columns or elements from a tensor without touching the rest.

![Large tensor holding a full batch of data indexing and slicing selecting just the part you need resulting in smaller tensor containing only the selected values](../images/tensor-indexing-slicing/1785931849112-450779157.png)

*This is exactly what indexing and slicing do: pulling out exactly the part of a tensor you actually need nothing more.*

---

## 1. Introduction

### 1.1 What is it?

Indexing and slicing are ways to select specific elements rows columns or ranges from a tensor letting you work with exactly the portion of data you need.

### 1.2 Why does it exist?

Indexing and slicing exist because real work rarely needs an entire tensor at once. You often need one row one column or a specific range and selecting that directly is far more efficient than copying the whole tensor.

### 1.3 Why should you learn it?

Real training code is full of indexing. You split a dataset into features and labels. You pick the last time step of a sequence. You take the logits of the final token in a language model with logits[:, -1, :]. Reading these expressions quickly and knowing whether they copy data is a daily skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Pulling one specific book off a shelf rather than carrying the entire shelf to read one page saves real effort. Indexing and slicing let you pull exactly the tensor data you need the same efficient way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early data pipeline copied an entire large dataset tensor just to extract one column of labels wasting significant memory and time on every training run. Using proper slicing to select just that column directly cut memory usage and startup time noticeably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tensor operations covered in the previous lesson transform whole tensors. Indexing and slicing instead select a specific part of a tensor useful for splitting data into batches separating features from labels or grabbing a single example to inspect.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Index | A specific position along one dimension of a tensor like row zero. Negative indices count from the end |
| Slice | A range start:stop:step along a dimension. The stop position is not included |
| Boolean mask | A tensor of true and false values used to select elements matching a condition |
| Integer array indexing | Passing a tensor of positions such as torch.tensor([4, 0]) to pick rows in any order |
| View | A result that shares memory with the original tensor so changing one changes the other |

### 3.2 Fundamental principles

Copying an entire tensor to work with a small part is wasteful and slow. Indexing and slicing instead select exactly the part needed directly.

![Copying an entire tensor to work with a small part being wasteful and slow compared with indexing and slicing selecting exactly the part needed directly](../images/tensor-indexing-slicing/1785931850988-895469424.png)

*This comparison shows exactly why indexing and slicing matter: getting only what you need without the wasted overhead of a full copy.*

### 3.3 Important components

- Single indexing selecting one specific position along a dimension.
- Range slicing selecting a continuous span of positions along a dimension.
- Boolean masking selecting elements that satisfy a specific condition.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a multi-dimensional tensor.
> - Specify which indices or ranges you want along each dimension.
> - PyTorch selects exactly those positions from the tensor.
> - The resulting tensor contains only the selected data.

### 4.2 Internal processing

Basic indexing with integers and slices does not copy any data. PyTorch returns a view that points into the same memory with a new shape and new strides which is why it is so fast. Boolean masks and integer array indexing are called advanced indexing. They gather elements from scattered positions so they always return a new tensor with its own copy of the data.

![Starting with a multi-dimensional tensor specifying which indices or ranges you want along each dimension PyTorch selecting exactly those positions from the tensor resulting tensor contains only the selected data](../images/tensor-indexing-slicing/1785931852513-907054483.png)

*This flow is exactly the practical process behind indexing and slicing a tensor.*

### 4.3 Data flow

Reasons to master indexing and slicing instead of working with whole tensors include extracting exactly the data a step actually needs avoiding unnecessary copies saving memory and time and being essential for splitting batches labels and features.

![Why master indexing and slicing instead of working with whole tensors including extracting exactly the data a step actually needs avoiding unnecessary copies saving memory and time and being essential for splitting batches labels and features](../images/tensor-indexing-slicing/1785931854045-776675677.png)

*Recognizing these benefits together is exactly what a developer needs to see why indexing and slicing are used constantly throughout real PyTorch code.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training step needing specific rows columns or a batch has indexing or slicing applied to select the exact needed portion. That selected sub-tensor passes into the next step of the pipeline ensuring correct minimal data is used at each stage of processing.

![A training step needing specific rows columns or a batch indexing or slicing applied to select the exact needed portion selected sub-tensor passed into the next step of the pipeline correct minimal data used at each stage of processing](../images/tensor-indexing-slicing/1785931855551-672240080.png)

*This end-to-end view is exactly how indexing and slicing fit into a real training pipeline selecting the right data at every stage.*

### 5.2 Component interaction

- The next lesson covers tensor reshaping changing a tensor's shape without changing its data.
- This builds directly on tensor operations covered in the previous lesson.
- It also connects to batch processing covered in the Data Loading module that relies heavily on slicing to split a dataset into individual batches.

### 5.3 Scalability considerations

Basic slicing stays cheap even on huge tensors because it only creates a view. Advanced indexing with masks or index tensors copies the selected elements so its cost grows with the size of the selection.

### 5.4 Where it fits in production

Every production data pipeline uses indexing and slicing constantly from splitting batches to separating features and labels during training.

---

## 6. Examples

### 6.1 Beginner example

Index a two-dimensional tensor of student marks. One index picks a row and two indices pick one element. .item() turns a one-element tensor into a plain Python number.

```python
import torch

marks = torch.tensor([[78, 85, 92],
                      [64, 70, 58],
                      [91, 88, 95]])

print(marks[0])
print(marks[1, 2])
print(marks[-1])
print(marks[1, 2].item())
```

```text
tensor([78, 85, 92])
tensor(58)
tensor([91, 88, 95])
58
```

### 6.2 Intermediate example

Split a small dataset into features and labels and pick ranges of rows. A colon on its own means every position along that dimension.

```python
import torch

data = torch.arange(20).reshape(5, 4)
print(data)

features = data[:, :3]
labels = data[:, 3]
print("features:", features.shape, "labels:", labels)

batch = data[1:4]
print("rows 1 to 3:\n", batch)

print("every other row:\n", data[::2])

picked = data[torch.tensor([4, 0])]
print("rows 4 and 0:\n", picked)
```

```text
tensor([[ 0,  1,  2,  3],
        [ 4,  5,  6,  7],
        [ 8,  9, 10, 11],
        [12, 13, 14, 15],
        [16, 17, 18, 19]])
features: torch.Size([5, 3]) labels: tensor([ 3,  7, 11, 15, 19])
rows 1 to 3:
 tensor([[ 4,  5,  6,  7],
        [ 8,  9, 10, 11],
        [12, 13, 14, 15]])
every other row:
 tensor([[ 0,  1,  2,  3],
        [ 8,  9, 10, 11],
        [16, 17, 18, 19]])
rows 4 and 0:
 tensor([[16, 17, 18, 19],
        [ 0,  1,  2,  3]])
```

PyTorch does not allow a negative step so data[::-1] raises a ValueError. Use torch.flip(data, dims=[0]) to reverse a tensor instead.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A training loop over a dataset held in memory as one tensor X of shape (50000, 784) takes X[i:i + 64] at each step. That slice is a view so no data is copied. To shuffle it first builds a random permutation perm and takes X[perm[i:i + 64]]. That is integer array indexing so only those 64 rows are copied into a fresh batch tensor.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a script that uses single indexing slicing column selection and a boolean mask. It then proves which results are views and which are copies.

```python
import torch


def select_examples(data):
    first_row = data[0]
    first_two_rows = data[0:2]
    last_column = data[:, -1]
    mask = data[:, 0] > 2
    filtered_rows = data[mask]
    return first_row, first_two_rows, last_column, filtered_rows


if __name__ == "__main__":
    data = torch.tensor([
        [1.0, 10.0],
        [2.0, 20.0],
        [3.0, 30.0],
        [4.0, 40.0],
    ])

    first_row, first_two_rows, last_column, filtered_rows = select_examples(data)
    print("First row:", first_row)
    print("First two rows:\n", first_two_rows)
    print("Last column:", last_column)
    print("Rows where first column > 2:\n", filtered_rows)

    view = data[0:2]
    view[0, 0] = -1.0
    print("Slice is a view, original changed:", data[0, 0].item())

    copy = data[data[:, 0] > 2]
    copy[0, 0] = 999.0
    print("Mask result is a copy, original kept:", data[2, 0].item())
```

```text
First row: tensor([ 1., 10.])
First two rows:
 tensor([[ 1., 10.],
        [ 2., 20.]])
Last column: tensor([10., 20., 30., 40.])
Rows where first column > 2:
 tensor([[ 3., 30.],
        [ 4., 40.]])
Slice is a view, original changed: -1.0
Mask result is a copy, original kept: 3.0
```

### 7.2 Code explanation

- data[0] selects the first row directly using single indexing.
- data[0:2] slices out a range of rows and data[:, -1] selects the last column across all rows.
- A boolean mask built from the condition data[:, 0] > 2 selects only the rows matching that condition.
- Changing the slice view also changed data[0, 0] to -1.0 because a slice shares memory. Changing the masked result left the original 3.0 untouched because a mask returns a copy.

### 7.3 Best coding practices

- Use slicing instead of a manual loop whenever selecting a contiguous range of a tensor.
- Prefer boolean masking over writing custom filtering logic when selecting elements by condition.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing indexing and slicing syntax closely matching Python and NumPy conventions.
- NumPy whose familiar indexing and slicing syntax transfers directly to PyTorch tensors.

### 8.2 Frameworks

DataLoader covered in the Data Loading module asks a sampler for indices and calls dataset[i] for each one. It then stacks the samples into a batch so indexing sits at the heart of every PyTorch data pipeline.

### 8.3 Tools

Debugging tools commonly use indexing to inspect a single example from a larger batch tensor during development.

### 8.4 When to use each

Use simple indexing for a single specific position slicing for a contiguous range and boolean masking when selecting based on a condition.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Indexing and slicing extract exactly the data a step actually needs avoiding wasted computation.
- They avoid unnecessary copies saving both memory and time compared to a full tensor duplication.

### 9.2 Drawbacks

- Complex multi-dimensional indexing can become hard to read if not written carefully.
- Some indexing operations create a view sharing memory with the original tensor that can cause unexpected side effects if not understood.

### 9.3 Trade-offs

Indexing and slicing trade a small amount of upfront learning curve for major gains in memory efficiency and code clarity.

### 9.4 Common mistakes

- Assuming a sliced tensor is always an independent copy when it can share memory with the original.
- Off-by-one errors when specifying a slice range forgetting that the stop index is not included.
- Writing data[::-1] to reverse a tensor which raises an error in PyTorch.
- Using a mask with the wrong shape or dtype. A boolean mask must be torch.bool not 0 and 1 integers.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses slicing and boolean masking as the default way to select data avoiding manual loops entirely.

### 10.2 Optimization techniques

Understand when a slice shares memory with its original tensor versus when it creates a genuine copy avoiding unexpected bugs.

### 10.3 Performance recommendations

Prefer boolean masking for conditional selection over writing custom filtering logic since it is both clearer and faster.

---

## 11. Real Company Usage

### 11.1 Meta

Meta's torchvision applies crops to image tensors by slicing the height and width dimensions which is why a crop is so cheap.

### 11.2 Hugging Face

Text generation in Hugging Face Transformers takes the logits of the last position with an index such as [:, -1, :] at every step before choosing the next token.

### 11.3 OpenAI

OpenAI's GPT-2 release code applies a causal mask so each token only attends to earlier tokens. Masking with boolean or 0 and 1 tensors is the same idea as the boolean masks in this lesson.

### 11.4 NVIDIA

NVIDIA GPUs run gather and scatter kernels for advanced indexing. These kernels read scattered memory which is why mask based selection is slower than plain slicing on large tensors.

### 11.5 Recommendation systems

Recommendation models look up user and item embeddings by indexing a large embedding table with a tensor of IDs. torch.nn.Embedding does exactly this integer array indexing.

### 11.6 Fraud and risk models

Risk models often filter a batch with a boolean mask such as amount greater than a threshold before running an expensive second model only on the flagged rows.

### 11.7 Production architecture

A typical production architecture relies on efficient slicing throughout its data pipeline from batch splitting to feature and label separation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script practicing indexing slicing and boolean masking on a sample tensor.

### 12.2 Step-by-step implementation

1. Create a two-dimensional tensor representing a small sample dataset.
2. Select a single row a range of rows and a single column using indexing and slicing.
3. Use a boolean mask to select only rows matching a specific condition.
4. Discuss when each selection technique would be most appropriate.

### 12.3 Production-ready approach

A production-ready approach uses slicing and masking deliberately understands when a copy versus a view is created and avoids manual loops entirely.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is modifying a sliced tensor unknowingly also modifying the original tensor because the slice shared its underlying memory.

### 13.2 Debugging techniques

When a tensor changes unexpectedly check whether an earlier slice created a view sharing memory rather than an independent copy.

### 13.3 Monitoring

Monitor memory usage in a data pipeline watching for unnecessary full-tensor copies where slicing would have been more efficient.

### 13.4 Logging

Log the shape of selected sub-tensors at key pipeline steps supporting debugging of unexpected data selection.

### 13.5 Security

Ensure indexing and slicing on sensitive data does not accidentally expose more of a tensor than intended.

### 13.6 Cost optimization

Using slicing instead of full-tensor copies reduces memory usage and speeds up data pipelines lowering overall compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Indexing and slicing select specific elements rows or ranges from a tensor without copying the whole thing.
- Boolean masking selects elements matching a specific condition.
- They are essential for splitting batches labels and features throughout a real pipeline.

### 14.2 Important points to remember

- Understand when a slice creates a view versus an independent copy.
- Prefer boolean masking over manual filtering logic for conditional selection.
- The next lesson covers tensor reshaping changing a tensor's shape without changing its data.

### 14.3 Quick revision

Indexing and slicing select specific elements rows or ranges from a tensor efficiently without needing to copy the whole thing. The next lesson covers tensor reshaping changing a tensor's shape without changing its data.

