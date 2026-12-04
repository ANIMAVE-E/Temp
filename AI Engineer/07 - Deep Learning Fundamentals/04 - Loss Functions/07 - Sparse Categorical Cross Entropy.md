# Sparse Categorical Cross Entropy

*AI Engineer › Deep Learning Fundamentals › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/sparse-categorical-cross-entropy

The previous lesson covered Categorical Cross Entropy that expects a full one-hot encoded label. Sparse Categorical Cross Entropy achieves the exact same mathematical result but works directly with a simple integer label instead.

![Predicted class probabilities compared to a true class label given as an integer](../images/sparse-categorical-cross-entropy/1785842960243-654588960.png)

*This is exactly what sparse categorical cross entropy does: it works the same as categorical cross entropy but expects integer labels instead of one hot vectors.*

---

## 1. Introduction

### 1.1 What is it?

Sparse Categorical Cross Entropy calculates the exact same loss as regular categorical cross entropy but accepts true labels as simple integers instead of one-hot encoded vectors.

### 1.2 Why does it exist?

Creating a full one-hot vector for every label wastes memory and compute. For 1000 classes each label becomes 1000 numbers of which 999 are zero. For a language model with a vocabulary of over 100000 tokens it gets far worse. Sparse categorical cross entropy avoids building these vectors at all.

### 1.3 Why should you learn it?

Most real datasets store labels as integers already. Class 0 is cat and class 1 is dog and so on. Token ids in language models are integers too. Knowing that the sparse form is the default in PyTorch and how it handles padding with ignore_index will save you many confusing shape and dtype errors.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Writing down just a student's ID number is far more efficient than writing out a full roster with everyone else marked absent just to indicate who is present. Sparse labels give this same efficiency compared to one-hot encoding.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a language model predicting the next word from a vocabulary of 50000 words wants to avoid the massive memory waste of one-hot encoding every single label. Sparse categorical cross entropy solves this directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without sparse categorical cross entropy working with problems involving thousands or millions of classes would require unnecessarily large memory-hungry one-hot label representations.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Integer label | The true class represented as a single number like 3 instead of a full vector |
| Sparse representation | A memory-efficient way of representing data that avoids storing mostly-zero vectors |
| Equivalent loss | The property that sparse and regular categorical cross entropy give the exact same result |

### 3.2 Fundamental principles

Sparse categorical cross entropy directly indexes into the model's predicted log probabilities using the integer label. For an example with label c the loss is

```text
loss = -log(p[c])
```

That is exactly what categorical cross entropy reduces to when the target is one-hot. So the two give the same number for the same data. The difference is only how the label is stored.

![A one-hot label for 100000 classes being a huge sparse vector a sparse label for the same problem being just one integer and this producing massive memory savings for large class counts](../images/sparse-categorical-cross-entropy/1785758621555-845874177.png)

*This memory efficiency becomes dramatically important as the number of classes grows very large.*

### 3.3 Important components

- The integer label directly specifying the correct class as a single number.
- Direct indexing pulling out the correct class's probability without a full one-hot vector.
- Mathematical equivalence guaranteeing the exact same loss value as the one-hot version.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the model's softmax probability distribution across all classes.
> - Get the true class directly as a single integer label.
> - Directly look up the probability assigned to that specific class index.
> - Take the negative logarithm of that probability and average across examples.

### 4.2 Internal processing

Internally the framework computes log_softmax over the logits then gathers the single entry at the label index for each row. No one-hot tensor is ever created. In PyTorch the labels must be an integer tensor of dtype int64 with values from 0 to K minus 1. Any label equal to ignore_index (default minus 100) is skipped and left out of the average. Language model code uses this to ignore padding tokens and prompt tokens.

### 4.3 Data flow

Softmax probabilities and integer true labels flow directly into the loss calculation that indexes the correct class's probability without ever constructing a full one-hot vector.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Categorical cross entropy multiplies by a full one-hot vector while the sparse version directly indexes the correct class. Both produce the exact same loss value just computed differently.

![Categorical cross entropy multiplying by a one-hot vector the sparse version directly indexing the correct class and both producing the exact same loss value](../images/sparse-categorical-cross-entropy/1785758623076-319025941.png)

*This mathematical equivalence despite the different implementation is exactly why sparse categorical cross entropy is a safe efficient drop-in replacement.*

### 5.2 Component interaction

- Sparse categorical cross entropy gives the same value as categorical cross entropy covered in the previous lesson whenever the target is one-hot.
- It is used with the same softmax output covered earlier in Module 3. In PyTorch the softmax lives inside the loss so the model outputs raw logits.
- This closes out the basic cross entropy losses. Hinge loss covered next takes a margin based approach. Focal loss later in this module modifies cross entropy to focus on hard examples.

### 5.3 Scalability considerations

Sparse categorical cross entropy scales dramatically better than the one-hot version for problems with very large numbers of classes like large vocabularies.

### 5.4 Where it fits in production

Sparse categorical cross entropy is the practical standard choice in production for multi-class classification especially with large class counts like language modeling.

---

## 6. Examples

### 6.1 Beginner example

Compute the sparse loss by indexing the correct class and confirm it matches nn.CrossEntropyLoss with integer labels and with one-hot labels.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

logits = torch.tensor([[2.0, 1.0, 0.1],
                       [0.5, 2.5, 0.3]])
labels = torch.tensor([0, 1])

log_probs = F.log_softmax(logits, dim=1)
picked = log_probs[torch.arange(len(labels)), labels]
print("log prob of correct class:", [round(v, 4) for v in picked.tolist()])
print("manual sparse loss :", round(-picked.mean().item(), 4))

loss_fn = nn.CrossEntropyLoss()
print("integer labels     :", round(loss_fn(logits, labels).item(), 4))
print("one-hot labels     :", round(loss_fn(logits, F.one_hot(labels, 3).float()).item(), 4))

```

Output:

```text
log prob of correct class: [-0.417, -0.22]
manual sparse loss : 0.3185
integer labels     : 0.3185
one-hot labels     : 0.3185
```

All three numbers match. The sparse form simply picks the log probability at the label index and averages the negatives.

### 6.2 Intermediate example

Compare the memory needed to store 10000 labels for 1000 classes in each format. Then estimate the one-hot cost for one language model batch of 8 sequences of 2048 tokens with a 128000 token vocabulary.

```python
import torch
import torch.nn.functional as F

num_labels, num_classes = 10_000, 1_000
labels = torch.randint(0, num_classes, (num_labels,))
one_hot = F.one_hot(labels, num_classes).float()

def megabytes(t):
    return t.element_size() * t.nelement() / 1e6

print(f"integer labels: {megabytes(labels):.2f} MB")
print(f"one-hot labels: {megabytes(one_hot):.2f} MB")

batch, seq_len, vocab = 8, 2048, 128_000
one_hot_bytes = batch * seq_len * vocab * 4
int_bytes = batch * seq_len * 8
print(f"LLM batch one-hot: {one_hot_bytes / 1e9:.2f} GB  integer: {int_bytes / 1e6:.3f} MB")

```

Output:

```text
integer labels: 0.08 MB
one-hot labels: 40.00 MB
LLM batch one-hot: 8.39 GB  integer: 0.131 MB
```

One-hot labels need 500 times more memory here even though int64 labels use 8 bytes each. For the language model batch one-hot targets would need over 8 GB just for labels. That is why next token training always uses integer token ids.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Language models predicting the next token from a vocabulary of tens of thousands of tokens use integer token ids as labels. In Hugging Face Transformers you pass labels as token ids and set positions you want ignored such as padding to minus 100. The model then computes cross entropy with ignore_index set to minus 100.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example training a 3-class classifier with integer labels. The last few lines show ignore_index skipping padding positions the way language model training does.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
centers = torch.tensor([[2.0, 0.0], [-2.0, 2.0], [0.0, -2.5]])
y = torch.randint(0, 3, (300,))
X = centers[y] + 0.8 * torch.randn(300, 2)

model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 3))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.CrossEntropyLoss()

for epoch in range(200):
    optimizer.zero_grad()
    logits = model(X)
    loss = loss_fn(logits, y)
    loss.backward()
    optimizer.step()

accuracy = (model(X).argmax(dim=1) == y).float().mean().item()
print(f"labels dtype {y.dtype}  final loss {loss.item():.4f}  accuracy {accuracy:.2f}")

token_logits = torch.randn(5, 10)
token_labels = torch.tensor([3, 7, 1, -100, -100])
full = nn.CrossEntropyLoss()(token_logits, token_labels)
real = nn.CrossEntropyLoss()(token_logits[:3], token_labels[:3])
print(f"with padding ignored {full.item():.4f}  first three only {real.item():.4f}")

```

Output:

```text
labels dtype torch.int64  final loss 0.0952  accuracy 0.96
with padding ignored 2.4024  first three only 2.4024
```

### 7.2 Code explanation

- y holds integer class ids of dtype int64 so no one-hot conversion is needed.
- nn.CrossEntropyLoss treats an integer target as class indices which is the sparse form. Given a float tensor of the same shape as the logits it treats it as probabilities instead.
- The final loss and accuracy match the one-hot version from the previous lesson because the data and seed are the same.
- Labels of minus 100 are ignored so the loss over five tokens with two padding positions equals the loss over the three real tokens.

### 7.3 Best coding practices

- Keep labels as int64 class ids and pass raw logits to nn.CrossEntropyLoss.
- Use ignore_index for padding or masked positions instead of filtering tensors by hand.
- Switch to probability targets only when you need soft labels such as knowledge distillation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.CrossEntropyLoss accepts integer class indices directly and that is its most common use.
- TensorFlow and Keras provide keras.losses.SparseCategoricalCrossentropy alongside CategoricalCrossentropy for one-hot targets.
- Hugging Face Transformers computes this loss internally when you pass integer labels to a model.

### 8.2 Frameworks

Most deep learning frameworks provide a sparse version of categorical cross entropy as a standard memory-efficient option.

### 8.3 Tools

Large language model training libraries such as Hugging Face Transformers and Megatron-LM use integer token labels with sparse cross entropy and often fuse it with the final layer to save memory.

### 8.4 When to use each

Default to sparse categorical cross entropy for multi-class problems using the one-hot version only when a specific tool or workflow genuinely requires one-hot labels.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically more memory efficient than one-hot encoding for large class counts.
- Mathematically identical to regular categorical cross entropy with no accuracy trade-off.

### 9.2 Drawbacks

- Requires integer labels of the right dtype. In PyTorch int32 or float class ids of shape (N,) raise an error saying the target must be Long.
- Can only express one hard label per example. Soft targets such as distillation outputs need the full categorical form.

### 9.3 Trade-offs

Sparse categorical cross entropy offers large memory savings with no change in the loss value. But it can only express a single correct class per example so soft or mixed targets need the full categorical form.

### 9.4 Common mistakes

- Unnecessarily converting labels to one-hot vectors when the sparse version would work perfectly well.
- Mixing up integer and one-hot label formats causing a shape mismatch error.

---

## 10. Best Practices

### 10.1 Industry standards

Default to sparse categorical cross entropy for multi-class classification problems especially those with many classes.

### 10.2 Optimization techniques

Avoid unnecessary one-hot encoding conversions keeping labels as simple integers whenever the tooling supports it.

### 10.3 Performance recommendations

Use sparse categorical cross entropy specifically for very large class counts like vocabularies in language models to save significant memory.

---

## 11. Real Company Usage

### 11.1 Google

Keras which is developed at Google provides SparseCategoricalCrossentropy and uses it in its official image classification and text generation tutorials where labels are integers.

### 11.2 Hugging Face

Causal language models in the Transformers library compute the loss from integer token labels with ignore_index of minus 100. Fine tuning scripts set prompt and padding positions to minus 100 so only answer tokens are trained.

### 11.3 Large language model labs

Next token pretraining at labs such as OpenAI and Meta is cross entropy over integer token ids. Nobody builds one-hot targets at that scale for the memory reasons shown in section 6.2.

### 11.4 Production architecture

Production systems with large numbers of classes especially language models universally rely on sparse categorical cross entropy for memory efficiency.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare memory usage between sparse and one-hot label representations for a multi-class problem with a large number of classes.

### 12.2 Step-by-step implementation

1. Create a dataset with 1000 possible classes.
2. Represent the labels using one-hot encoding and measure the resulting memory usage.
3. Represent the same labels as simple integers and measure the memory usage.
4. Compare the two and discuss the practical implications for even larger class counts.

### 12.3 Production-ready approach

A production-ready approach defaults to sparse categorical cross entropy for any multi-class classification problem especially those with many classes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is accidentally passing one-hot encoded labels into a loss function expecting sparse integer labels causing a shape mismatch.

### 13.2 Debugging techniques

If a cross entropy loss function raises a shape error check whether it expects sparse integer labels or one-hot vectors and match accordingly.

### 13.3 Monitoring

Monitor sparse categorical cross entropy loss alongside accuracy throughout training for a complete view of classifier progress.

### 13.4 Logging

Log loss values at regular intervals during training to track convergence and catch instability early.

### 13.5 Security

There are no special security concerns unique to sparse categorical cross entropy beyond standard model handling practices.

### 13.6 Cost optimization

Sparse labels directly reduce memory cost especially valuable for problems with very large numbers of classes.

---

## 14. Summary

### 14.1 Key takeaways

- Sparse categorical cross entropy gives the exact same result as categorical cross entropy.
- It works directly with simple integer labels avoiding one-hot encoding.
- It offers major memory savings for problems with many classes.

### 14.2 Important points to remember

- Default to the sparse version for multi-class classification.
- It is mathematically identical to one-hot categorical cross entropy.
- It is especially valuable for very large class counts.

### 14.3 Quick revision

Sparse categorical cross entropy gives the same loss as its one-hot counterpart while working directly with integer labels. It saves large amounts of memory for big class counts and supports ignore_index for padding. The next lesson covers Hinge loss a margin based approach used by support vector machines.

