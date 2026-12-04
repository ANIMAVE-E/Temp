# Broadcasting

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/broadcasting

The reshaping lesson just before this one showed how to change an array's shape on purpose. This lesson covers broadcasting. It is the rule that lets two arrays of different but compatible shapes take part in one element-wise operation without you resizing either of them by hand. NumPy defined the rule and PyTorch follows the same rule for tensors so everything here works in both libraries.

![A large tensor and a smaller tensor broadcasting automatically stretching the smaller shape to match resulting in operation running correctly without manual resizing](../images/broadcasting/1785932063691-92585269.png)

*This is exactly what broadcasting does: automatically matching shapes so an operation just works without a developer writing any resizing code.*

---

## 1. Introduction

### 1.1 What is it?

Broadcasting is the set of rules NumPy and PyTorch use to combine arrays whose shapes are not identical. When you write `a + b` and the shapes differ the library lines the shapes up from the right. Every axis where one side has size 1 is treated as if it were repeated to match the other side. The repeat is virtual. No bigger copy of the smaller array is ever built in memory.

A few words before we go further. An **element-wise** operation is one that works position by position such as `+` `-` `*` `/` and comparisons like `>`. A **singleton axis** is an axis of length 1 such as the second axis of shape `(4, 1)`. Broadcasting only ever stretches singleton axes or axes that are missing altogether.

### 1.2 Why does it exist?

Without broadcasting adding one bias vector to every row of a batch would mean first copying that vector once per row with something like `np.tile` and only then adding. That is extra code and extra memory on every single call. Broadcasting lets you write `batch + bias` and get the same answer straight away.

### 1.3 Why should you learn it?

Almost every line of numerical ML code depends on it. Centring data with `X - X.mean(axis=0)` uses it. Adding a bias in a linear layer uses it. Applying an attention mask uses it. It is also the source of one of the nastiest silent bugs in ML code where two shapes broadcast without any error but not in the way you meant. Knowing the rule exactly is how you avoid that bug.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shop owner in Pune wants to add 18 percent GST to every price in a long price list. Nobody writes 1.18 next to every single item first. You state the rate once and everyone understands it applies to each row. Broadcasting is that same idea in code. You give the smaller value once and NumPy applies it across every matching position.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a credit scoring model scaled every feature with a loop that went through 2 million rows one at a time subtracting the column mean and dividing by the column standard deviation. Preprocessing took minutes. Rewriting it as `(X - mean) / std` with a mean and std of shape `(n_features,)` let broadcasting do the work inside NumPy's compiled loops. The same step finished in well under a second and the code shrank to one line.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Reshaping changes a shape explicitly and permanently. Broadcasting is what you rely on once shapes are compatible. The two work together. You often reshape or add a new axis with `np.newaxis` exactly so that broadcasting lines the arrays up the way you intend.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Trailing axis | The last axis of a shape. Broadcasting compares shapes starting here and moving left. |
| Singleton axis | An axis of size 1. It can be stretched to any length. |
| Broadcast-compatible | Two shapes where every compared pair of sizes is either equal or contains a 1. |
| Broadcast shape | The shape of the result. Each axis takes the larger of the two compared sizes. |
| Stride 0 view | How the stretch is done in memory. The stretched axis has a stride of 0 bytes so every step along it reads the same value again. |

### 3.2 Fundamental principles

The whole rule fits in three steps. Learn these and you can predict any broadcast in your head.

1. Line the two shapes up on the right. If one shape has fewer axes pad it on the left with 1s. So `(4,)` against `(3, 4)` becomes `(1, 4)` against `(3, 4)`.
2. Compare the sizes axis by axis. Each pair must be equal or one of them must be 1. If any pair fails both tests the operation raises an error.
3. The result takes the larger size on every axis. Wherever a side had size 1 its single value is reused along that axis.

![Manually resizing a smaller tensor to match taking extra code and memory compared with broadcasting letting PyTorch expand shapes automatically with no extra memory used](../images/broadcasting/1785932065474-398041345.png)

*This comparison shows exactly why broadcasting matters: the same result as manual resizing without the extra code or wasted memory.*

### 3.3 Important components

- Singleton axes are the only axes that can stretch. A size 3 axis can never stretch to size 6.
- Missing leading axes count as size 1. That is why a `(3,)` bias works against a `(2, 3)` batch.
- The stretch is virtual. The library reads the same memory again instead of copying it.
- The result itself is a brand new full sized array. Broadcasting saves memory on the inputs and not on the output.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - You write an element-wise operation on two arrays such as `a + b`.
> - The library pads the shorter shape on the left with 1s.
> - It checks every axis pair from the right. Equal or 1 passes and anything else raises an error.
> - It computes the result shape by taking the larger size on each axis.
> - It runs the operation reading stretched axes with a stride of 0 so no copy is made.

You can ask NumPy to do steps 2 to 4 without running any operation. `np.broadcast_shapes` returns the result shape or raises the same error the real operation would.

```python
import numpy as np

print(np.broadcast_shapes((3, 4), (4,)))        # (3, 4)
print(np.broadcast_shapes((5, 1, 6), (4, 6)))   # (5, 4, 6)
print(np.broadcast_shapes((8, 1), (1, 3)))      # (8, 3)

try:
    np.broadcast_shapes((3, 4), (3,))
except ValueError as err:
    print("ValueError:", err)
# ValueError: shape mismatch: objects cannot be broadcast to a single shape.  Mismatch is between arg 0 with shape (3, 4) and arg 1 with shape (3,).
```

Walk through the second line by hand. `(5, 1, 6)` and `(4, 6)` become `(5, 1, 6)` and `(1, 4, 6)`. The pairs are 6 and 6 then 1 and 4 then 5 and 1. Every pair passes so the result is `(5, 4, 6)`. In the last call 4 and 3 are neither equal nor 1 so it fails.

### 4.2 Internal processing

The stretch costs nothing because of strides which you met in the ndarray and reshaping lessons. A stride says how many bytes to jump to reach the next element along an axis. For a stretched axis NumPy sets that stride to 0. Moving along it means reading the very same number again. `np.broadcast_to` shows this directly.

```python
import numpy as np

bias = np.array([10.0, 20.0, 30.0])
stretched = np.broadcast_to(bias, (4, 3))

print(stretched.shape)                    # (4, 3)
print(stretched.strides)                  # (0, 8)
print(np.shares_memory(stretched, bias))  # True
print(stretched.flags.writeable)          # False
```

The stretched view is read only because writing to one cell would change every cell that shares it. If you really need an independent full copy call `.copy()` on it.

![Combining two tensors of different but compatible shapes PyTorch checking whether their shapes are broadcast-compatible smaller tensor's dimensions virtually stretched operation running element-wise as if shapes already matched](../images/broadcasting/1785932067055-61851798.png)

*This flow is exactly the practical process behind how broadcasting resolves a shape mismatch automatically.*

### 4.3 Data flow

These are the shape pairs you will meet most often. Read each one with the three rules from section 3.2.

| Left shape | Right shape | Result | Why |
|---|---|---|---|
| (2, 3) | () a scalar | (2, 3) | A scalar has no axes so it pads to (1, 1) |
| (2, 3) | (3,) | (2, 3) | Pads to (1, 3) and the 1 stretches over rows |
| (2, 3) | (2, 1) | (2, 3) | The 1 stretches over columns |
| (3, 1) | (1, 4) | (3, 4) | Both sides stretch giving an outer operation |
| (8, 1, 6, 1) | (7, 1, 5) | (8, 7, 6, 5) | Pads to (1, 7, 1, 5) then every pair has a 1 or matches |
| (2, 3) | (2,) | Error | Pads to (1, 2) and 3 against 2 fails |
| (4, 3) | (4,) | Error | Pads to (1, 4) and 3 against 4 fails |

![Why rely on broadcasting instead of manually resizing tensors including removing boilerplate code for matching shapes avoiding wasting memory on an actually expanded copy and matching how common operations like adding a bias naturally work](../images/broadcasting/1785932068697-647069908.png)

*Recognizing these benefits together is exactly what a developer needs to see why broadcasting is used constantly instead of manual resizing.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The most common place broadcasting sits in a model is the bias add of a dense layer. The layer computes `X @ W` which has shape `(batch, out_features)`. The bias has shape `(out_features,)`. Broadcasting pads the bias to `(1, out_features)` and reuses it for every row so each example in the batch gets the same bias without the bias ever being repeated in memory.

![A layer needing to add a small bias to every row of a batch broadcasting stretching the bias tensor to match the batch's shape element-wise addition applying the bias to every row automatically correct result produced without manually repeating the bias tensor](../images/broadcasting/1785932070205-645914085.png)

*This end-to-end view is exactly how broadcasting fits into a real neural network layer applying a shared bias.*

### 5.2 Component interaction

- It builds directly on the reshaping lesson. Reshape and `np.newaxis` are how you turn a shape that does not broadcast into one that does.
- In the NumPy track the next lesson is Vectorization which explains why replacing Python loops with whole array operations like these is so much faster.
- In the PyTorch track the next lesson is GPU (CUDA) Basics. Broadcasting works the same way on GPU tensors.
- Later lessons on neural network layers and attention rely on it for bias adds and for masks.

### 5.3 Scalability considerations

Broadcasting avoids copying the inputs but it does not shrink the output. If both sides stretch the result can be far bigger than either input. A classic trap is computing pairwise distances between 2,000 query vectors and 3,000 stored vectors of size 128 by broadcasting `(2000, 1, 128)` against `(1, 3000, 128)`. That intermediate has 768 million numbers.

```python
import numpy as np

n, m, d = 2000, 3000, 128
a = np.zeros((n, 1, d), dtype=np.float32)
b = np.zeros((1, m, d), dtype=np.float32)

print(np.broadcast_shapes(a.shape, b.shape))   # (2000, 3000, 128)
intermediate_bytes = n * m * d * 4
print(intermediate_bytes / 1e9, "GB")          # 3.072 GB

sq_a = (a[:, 0, :] ** 2).sum(axis=1, keepdims=True)    # (2000, 1)
sq_b = (b[0] ** 2).sum(axis=1)                         # (3000,)
dist_sq = sq_a + sq_b - 2 * a[:, 0, :] @ b[0].T        # (2000, 3000)
print(dist_sq.shape, dist_sq.nbytes / 1e6, "MB")       # (2000, 3000) 24.0 MB
```

The matrix multiply version uses the identity that the squared distance equals the squared length of a plus the squared length of b minus two times their dot product. It still uses broadcasting for the final add but only on a `(2000, 1)` column and a `(3000,)` row so the largest array is the 24 MB answer itself.

### 5.4 Where it fits in production

In production code broadcasting shows up in feature scaling inside preprocessing pipelines in the bias add of every dense layer in normalisation layers that subtract a mean computed with `keepdims=True` and in attention where a mask of shape `(batch, 1, 1, seq_len)` is added to scores of shape `(batch, heads, seq_len, seq_len)`.

---

## 6. Examples

### 6.1 Beginner example

The simplest broadcast is an array combined with a single number. The scalar has shape `()` so it pads to all 1s and is reused for every element.

```python
import numpy as np

prices = np.array([120.0, 80.0, 45.5])
with_gst = prices * 1.18
print(with_gst)   # [141.6   94.4   53.69]
```

### 6.2 Intermediate example

Now combine arrays with real axes. A `(3,)` vector adds one value per column. A `(2, 1)` column adds one value per row. A column times a row stretches both sides and builds a full table which is exactly how an outer product works.

```python
import numpy as np

batch = np.array([
    [1.0, 2.0, 3.0],
    [4.0, 5.0, 6.0],
])                                   # shape (2, 3)
bias = np.array([10.0, 20.0, 30.0])  # shape (3,)
print(batch + bias)
# [[11. 22. 33.]
#  [14. 25. 36.]]

row_offsets = np.array([[100.0], [200.0]])  # shape (2, 1)
print(batch + row_offsets)
# [[101. 102. 103.]
#  [204. 205. 206.]]

col = np.array([1, 2, 3])[:, np.newaxis]    # shape (3, 1)
row = np.array([10, 20])[np.newaxis, :]     # shape (1, 2)
print(col * row)
# [[10 20]
#  [20 40]
#  [30 60]]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Standardising features before training is broadcasting in its purest form. The mean and standard deviation are computed per column giving shape `(n_features,)` and they broadcast down every row. Per row operations need `keepdims=True` so the reduced axis stays as a singleton and lines up correctly. scikit-learn's `StandardScaler` does exactly this subtraction and division inside its `transform` method.

```python
import numpy as np

rng = np.random.default_rng(seed=42)
X = rng.normal(loc=50.0, scale=10.0, size=(1000, 4))   # 1000 rows, 4 features

mean = X.mean(axis=0)            # shape (4,)
std = X.std(axis=0)              # shape (4,)
X_scaled = (X - mean) / std      # (1000, 4) with (4,) broadcasts per column

print(X_scaled.shape)                      # (1000, 4)
print(np.allclose(X_scaled.mean(axis=0), 0))   # True, every column now has mean 0
print(np.allclose(X_scaled.std(axis=0), 1))    # True, every column now has std 1

row_max = X.max(axis=1, keepdims=True)     # shape (1000, 1)
X_row_norm = X / row_max                   # each row divided by its own max
print(row_max.shape, X_row_norm.max(axis=1)[:3])   # (1000, 1) [1. 1. 1.]
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same bias add written once and run on a NumPy array and on a PyTorch tensor. The function does not change because both libraries apply the same broadcasting rule.

```python
import numpy as np
import torch

def add_bias(batch, bias):
    return batch + bias

batch_np = np.array([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
bias_np = np.array([10.0, 20.0, 30.0])

batch_t = torch.tensor([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
bias_t = torch.tensor([10.0, 20.0, 30.0])

print("NumPy shapes:", batch_np.shape, bias_np.shape)
print(add_bias(batch_np, bias_np))
print("PyTorch shapes:", tuple(batch_t.shape), tuple(bias_t.shape))
print(add_bias(batch_t, bias_t))
print(torch.broadcast_shapes((2, 3), (3,)))

# NumPy shapes: (2, 3) (3,)
# [[11. 22. 33.]
#  [14. 25. 36.]]
# PyTorch shapes: (2, 3) (3,)
# tensor([[11., 22., 33.],
#         [14., 25., 36.]])
# torch.Size([2, 3])
```

### 7.2 Code explanation

- `batch` has shape `(2, 3)` and `bias` has shape `(3,)`.
- The bias pads to `(1, 3)` and its single row is reused for both rows of the batch.
- `torch.broadcast_shapes` is the PyTorch twin of `np.broadcast_shapes` and is handy for checking shapes before running anything heavy.

### 7.3 Best coding practices

- Make your intent visible. Write `x[:, np.newaxis]` or use `keepdims=True` instead of relying on a shape that happens to work.
- Assert the result shape after any broadcast you are not fully sure of such as `assert out.shape == (n, d)`.
- Flatten model outputs of shape `(n, 1)` before comparing them with labels of shape `(n,)`. Section 9 shows why.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy defines the rule that everyone else follows.
- PyTorch JAX and TensorFlow all use the same NumPy style broadcasting rule for their tensors.
- pandas is the odd one out. When you add two Series or DataFrames it first aligns them by index labels and only then works element by element. Mismatched labels give NaN instead of a broadcast. Use `.to_numpy()` when you want pure positional broadcasting.

### 8.2 Frameworks

Deep learning layers lean on broadcasting all the time. A linear layer adds its bias by broadcasting a `(out_features,)` vector over the batch. Normalisation layers subtract a mean and divide by a standard deviation that were reduced with the axis kept. You rarely see it because it happens inside the framework but the shapes follow exactly the rules in this lesson.

### 8.3 Tools

- `np.broadcast_shapes` and `torch.broadcast_shapes` predict the result shape without computing anything.
- `np.broadcast_to` builds a read only stretched view so you can inspect what broadcasting would do.
- `np.newaxis` or `None` inside indexing and `np.expand_dims` insert singleton axes where you need them.

### 8.4 When to use each

Rely on broadcasting whenever one operand is naturally shared across an axis of the other such as a per feature mean or a per class weight. Reach for `np.newaxis` or reshape first when the shapes do not line up on their own. Use `np.broadcast_to` only for inspection or when an API needs an array of the full shape and you do not want to pay for a copy.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shorter code. One expression replaces a tile and an add or an entire Python loop.
- Less memory on the inputs since the small operand is never copied.
- Speed. The work runs inside NumPy's compiled loops instead of the Python interpreter.

### 9.2 Drawbacks

- Two shapes can be compatible in a way you did not intend. The library cannot know your intent so it computes the wrong thing without any error.
- Broadcasts that stretch both sides can create huge outputs as section 5.3 showed.

The most famous silent bug is mixing shape `(n, 1)` with shape `(n,)`. Model outputs often come out as a column while labels are a flat vector. Subtracting them does not fail. It builds an `(n, n)` table of every prediction minus every label.

```python
import numpy as np

y_true = np.array([3.0, 5.0, 7.0, 9.0])            # shape (4,)
y_pred = np.array([[2.5], [5.5], [6.0], [9.5]])    # shape (4, 1), like model output

wrong = ((y_pred - y_true) ** 2).mean()
print((y_pred - y_true).shape)   # (4, 4), a silent outer difference
print(wrong)                     # 11.1875, not the real error

right = ((y_pred.ravel() - y_true) ** 2).mean()
print(right)                     # 0.4375
```

### 9.3 Trade-offs

Broadcasting trades explicitness for brevity. You save the copy and the extra lines but the shape logic moves into your head. The fix is cheap. Keep shapes visible with `keepdims=True` and `np.newaxis` and check result shapes at the boundaries of your functions.

### 9.4 Common mistakes

- Comparing `(n, 1)` predictions with `(n,)` labels and getting an `(n, n)` result.
- Reducing with `mean(axis=1)` and then dividing a `(n, d)` array by the `(n,)` result. It fails or worse lines up with the wrong axis when n equals d. Use `keepdims=True`.
- Expecting a 1D vector to broadcast down the rows. A `(n,)` vector always lines up with the last axis so it matches columns not rows.

---

## 10. Best Practices

### 10.1 Industry standards

Well maintained codebases write the expected shape next to tensor operations either as a short comment like `# (batch, seq, dim)` or as an assert. Reviewers then check the broadcast against that written shape instead of guessing.

### 10.2 Optimization techniques

Prefer broadcasting over `np.tile` or `np.repeat` when the repeated array is only used in one operation. When a broadcast would stretch both sides into a large intermediate look for a matrix multiply or a reduction that gives the same result in less memory as in section 5.3.

### 10.3 Performance recommendations

In place operations such as `+=` write into the left operand so the left side must already have the full broadcast shape. The right side may be smaller but never the left.

```python
import numpy as np

totals = np.zeros(3)
totals += np.ones((2, 3)).sum(axis=0)   # fine, right side is (3,)
print(totals)                           # [2. 2. 2.]

try:
    totals += np.ones((2, 3))           # output would need shape (2, 3)
except ValueError as err:
    print("ValueError:", err)
# ValueError: non-broadcastable output operand with shape (3,) doesn't match the broadcast shape (2,3)
```

---

## 11. Real Company Usage

### 11.1 scikit-learn StandardScaler

scikit-learn's `StandardScaler.transform` stores `mean_` and `scale_` as one value per feature and applies them to the whole input matrix by broadcasting. The source code is public on GitHub and you can read the subtraction and division directly.

### 11.2 PyTorch nn.Linear

The PyTorch documentation describes `nn.Linear` as computing x times the transposed weight plus b. The bias b has shape `(out_features,)` and is broadcast across every row of the batch.

### 11.3 Hugging Face Transformers

Attention code in the open source Transformers library turns a padding mask of shape `(batch, seq_len)` into shape `(batch, 1, 1, seq_len)` and adds it to attention scores of shape `(batch, heads, seq_len, seq_len)`. Broadcasting applies the same mask to every head and every query position.

### 11.4 Production architecture

In a typical production system you will find broadcasting at three layers. Preprocessing scales features with stored per column statistics. The model adds biases and masks inside its layers. Postprocessing applies per class thresholds or calibration weights of shape `(n_classes,)` to a `(batch, n_classes)` score matrix.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a small script that proves broadcasting gives the same answer as manual repetition and then shows how to fix a shape that does not broadcast.

### 12.2 Step-by-step implementation

1. Create a `(4, 3)` batch of 4 samples with 3 features.
2. Create a `(3,)` bias and add it with broadcasting.
3. Build the same result by tiling the bias into a `(4, 3)` array and check the two match with `np.array_equal`.
4. Try adding a `(4,)` per sample value and read the error.
5. Fix it by turning that vector into a `(4, 1)` column with `np.newaxis`.

```python
import numpy as np

batch = np.arange(12, dtype=float).reshape(4, 3)   # 4 samples, 3 features
bias = np.array([0.5, -1.0, 2.0])

broadcast_result = batch + bias
manual_result = batch + np.tile(bias, (4, 1))
print(np.array_equal(broadcast_result, manual_result))   # True

col_bias = np.array([1.0, 2.0, 3.0, 4.0])
try:
    batch + col_bias
except ValueError as err:
    print("ValueError:", err)
# ValueError: operands could not be broadcast together with shapes (4,3) (4,)

print((batch + col_bias[:, np.newaxis]).shape)   # (4, 3)
```

### 12.3 Production-ready approach

In real code wrap shape sensitive steps in small functions that check their inputs. Assert the number of axes and the feature size at the top of the function and assert the output shape before returning. That turns a silent mis-broadcast into a clear error at the exact place it happens.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The bugs you will actually hit are the `(n, 1)` against `(n,)` outer table from section 9 a reduction done without `keepdims=True` and a square array where rows and columns have the same size so a wrong broadcast still produces the expected shape and hides the mistake.

### 13.2 Debugging techniques

Print both operand shapes and the result shape. Then run the three rules by hand or call `np.broadcast_shapes`. For square arrays test with a non square example such as 3 rows and 5 columns. A wrong axis will then fail loudly instead of passing by luck.

### 13.3 Monitoring

A loss that suddenly looks far too high or too low after a refactor is a common sign of an accidental outer broadcast. Track metrics against a known baseline after every change to preprocessing or model output shapes.

### 13.4 Logging

During development log the shapes going into and out of each pipeline stage. Shapes are tiny to log and they make a mis-broadcast obvious in the very first batch.

### 13.5 Security

Validate the shape of any array that comes from outside your service such as a request payload. A caller who sends `(1, d)` where you expected `(n, d)` can still broadcast into a valid looking result that is quietly wrong. A caller who sends a huge shape can trigger an outer broadcast that exhausts memory.

### 13.6 Cost optimization

Broadcasting avoids paying for repeated copies of small operands. Watch for broadcasts that stretch both sides because their output size multiplies and can push a job onto a bigger and more expensive machine for no reason.

---

## 14. Summary

### 14.1 Key takeaways

- Broadcasting lines shapes up from the right and pads the shorter one with 1s on the left.
- Each axis pair must be equal or contain a 1. The result takes the larger size on every axis.
- The stretch is a stride 0 view so the inputs are never copied. The output is still full size.
- NumPy and PyTorch follow the same rule. pandas aligns by labels first.

### 14.2 Important points to remember

- Use `keepdims=True` and `np.newaxis` to make the axis you mean explicit.
- Never mix `(n, 1)` and `(n,)` without flattening one of them first.
- Check result shapes with asserts or `np.broadcast_shapes` whenever you are unsure.

### 14.3 Quick revision

Pad on the left with 1s. Compare from the right. Equal or 1 passes. The result takes the bigger size. The small side is reused through a stride 0 view and nothing is copied. Watch out for `(n, 1)` against `(n,)` and for broadcasts that stretch both sides.

