# Preparing Data for PyTorch/TensorFlow

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy + Pandas for ML* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/preparing-data-for-pytorchtensorflow

You have spent this entire course turning messy raw data into a clean NumPy array or a tidy pandas DataFrame. You have cleaned it encoded it scaled it split it. By now that array is genuinely ready for a model. Except PyTorch and TensorFlow will not actually accept it as is.

Both frameworks compute with their own object `torch.Tensor` for PyTorch and `tf.Tensor` for TensorFlow not a raw NumPy array and not a pandas DataFrame. There is always one last conversion step standing between your prepared data and a model that can actually train on it. This final lesson is entirely about that last step the actual handoff point from everything you have learned so far into real model training.

![Preparing Data for PyTorch/TensorFlow](../images/preparing-data-for-pytorchtensorflow/1785442706978-181478021.png)

*A finished NumPy array still needs one final conversion before PyTorch or TensorFlow can use it.*

---

## 1. Introduction: The Last Mile From Array to Tensor

It helps to be precise about why this step exists at all. A NumPy array is a block of memory with a shape and a dtype and that is basically it. A `torch.Tensor` or a `tf.Tensor` is that same idea plus a lot more: the ability to live on a GPU the ability to track gradients automatically during backpropagation and deep integration with each framework's own set of operations. NumPy was never built to do any of that and it does not need to be that was never its job.

So every deep learning pipeline no matter how it starts funnels down to the same narrow bridge at the end: take the finished array hand it to the framework get back a tensor. PyTorch gives you a couple of ways to do that TensorFlow gives you one fairly direct equivalent and the rest of this lesson walks through each of them along with the small details that trip people up the first time.

> **Why this is not just busywork**
> 
> This conversion is not a formality you can skip or ignore. The dtype you carry into it the memory behavior you pick and the device the resulting tensor ends up on all have real consequences for whether your training run works cleanly or throws a confusing error three lines into your training loop.

Despite PyTorch and TensorFlow disagreeing on almost everything else from how they build computation graphs to how they handle debugging they agree completely on this one point: neither one will train directly on a NumPy array. That agreement is exactly why this lesson can walk through both frameworks side by side the whole way through.

---

## 2. Converting to a PyTorch Tensor

PyTorch gives you two straightforward ways to turn a NumPy array into a tensor `torch.from_numpy()` and `torch.tensor()`. They look almost interchangeable at a glance and both hand you back a working tensor but they behave differently underneath in a way that is genuinely worth understanding before you pick one out of habit.

---

### 2.1 torch.from_numpy: Sharing Memory

`torch.from_numpy()` wraps the existing NumPy array without copying its data anywhere. The resulting tensor points at the exact same block of memory the array already occupies. That makes the conversion essentially free no matter how large the array is since nothing gets duplicated.

```python
import numpy as np
import torch

arr = np.array([1.0, 2.0, 3.0])
shared = torch.from_numpy(arr)
print(shared)   # tensor([1., 2., 3.], dtype=torch.float64)
```

The part that catches people off guard is what happens next. Because the tensor and the array share the same underlying memory changing one actually changes the other in place with no warning.

```python
arr[0] = 99.0
print(shared)   # tensor([99.,  2.,  3.], dtype=torch.float64), it changed too
print(arr)      # [99.  2.  3.], both point at the exact same memory
```

![torch.from_numpy: Sharing Memory](../images/preparing-data-for-pytorchtensorflow/1785442706978-191877157.png)

*from_numpy shares memory with the original array. torch.tensor copies it into something new and independent.*

![torch.from_numpy: Sharing Memory](../images/preparing-data-for-pytorchtensorflow/1785442706979-553109833.png)

*Edit the NumPy array after calling from_numpy and the tensor silently changes with it.*

> **The shared memory gotcha**
> 
> This is a real and genuinely easy mistake to make. If you preprocess an array further after wrapping it with from_numpy or if some other part of your code still holds a reference to that original array and edits it your tensor will change underneath you with zero errors and zero warnings. If you need a tensor that is fully independent from here on either use torch.tensor instead or call .clone() on the shared tensor right after creating it.

---

### 2.2 torch.tensor: An Independent Copy

`torch.tensor()` takes the opposite approach. It always allocates a brand new block of memory and copies the array data into it. The tensor you get back has no relationship to the original array at all editing one never touches the other.

```python
arr = np.array([1.0, 2.0, 3.0])
copied = torch.tensor(arr)

arr[0] = 99.0
print(copied)   # tensor([1., 2., 3.], dtype=torch.float64), unaffected, a real independent copy
```

That safety is not free. Copying data takes a small amount of time and a small amount of extra memory proportional to the size of the array. For most arrays in a typical ML pipeline this cost is trivial and not worth worrying about. For a genuinely enormous array where you control both sides carefully and want to avoid any duplication from_numpy earns its keep.

---

### 2.3 Choosing Between the Two

As a general default reach for `torch.tensor()`. It is the safer choice and the copy cost is rarely something you will actually notice. Save `torch.from_numpy()` for cases where you specifically want zero copy behavior and you are confident nothing else in your code is going to mutate that array out from under you.

| Aspect | torch.from_numpy | torch.tensor |
|---|---|---|
| Memory | Shares the exact same memory as the NumPy array | Allocates a fresh independent copy |
| Speed | Essentially free no copying at all | A small copy cost usually negligible |
| Safety | Editing one changes the other a real gotcha | Fully isolated editing one never touches the other |
| Typical use | Very large arrays where you want zero copy overhead and control both sides | The safer general purpose default |

In practice most real codebases just default to torch.tensor everywhere and only reach for from_numpy in a narrow deliberate optimization pass once memory or speed actually becomes a measured problem not a guess.

---

## 3. Converting to a TensorFlow Tensor

TensorFlow keeps this part simpler. There is really just one function you reach for `tf.convert_to_tensor()` and it is TensorFlow's fairly direct equivalent of what torch.tensor does on the PyTorch side it takes your NumPy array and hands you back a proper `tf.Tensor`.

```python
import numpy as np
import tensorflow as tf

arr = np.array([1.0, 2.0, 3.0])
tf_tensor = tf.convert_to_tensor(arr)
print(tf_tensor)   # tf.Tensor([1. 2. 3.], shape=(3,), dtype=float64)
```

![Converting to a TensorFlow Tensor](../images/preparing-data-for-pytorchtensorflow/1785442706979-329473246.png)

*tf.convert_to_tensor is TensorFlow's direct one function equivalent of the NumPy to tensor conversion.*

You will also see `tf.constant()` used for the same purpose in a lot of TensorFlow code and it behaves almost identically when you hand it a NumPy array or a Python list. The difference shows up with objects that are already tensor like. `tf.convert_to_tensor()` hands an existing tf.Tensor back unchanged and knows how to convert things like a tf.Variable while tf.constant always builds a fresh constant. That is why convert_to_tensor is the usual choice inside functions that might receive either an array or a tensor.

> **A quiet but important difference**
> 
> Once your data becomes a tf.Tensor it is immutable you cannot assign into it the way you can index and reassign a NumPy array or even a torch.Tensor. TensorFlow gives you a separate object tf.Variable for values that genuinely need to change during training like model weights. Your converted input data almost never needs this tf.Tensor is exactly right for it.

---

## 4. The float32 Casting Step

Back in the NumPy dtype lesson you saw that `float32` is the practical default across every major deep learning framework trading away precision you do not need for half the memory and real speed on a GPU. This is the exact point in your pipeline where that fact stops being background knowledge and starts being something you have to actively handle.

Here is the concrete problem. If you built your array the ordinary way with plain decimal numbers and no dtype argument NumPy defaulted it to `float64`. Convert that straight into a tensor and you get a float64 tensor while the model layers you are about to feed it were built expecting float32 weights.

```python
arr = np.array([1.0, 2.0, 3.0])   # dtype float64 by default
print(arr.dtype)   # float64

layer = torch.nn.Linear(3, 1)   # this layer's weights default to float32
tensor = torch.tensor(arr)
output = layer(tensor)
# RuntimeError: mat1 and mat2 must have the same dtype, but got Double and Float
```

That error is the loud obvious version. Double is PyTorch's name for float64 and Float is its name for float32. The quieter version is just as costly. When you combine a float32 tensor with a float64 tensor in ordinary arithmetic PyTorch does not error. It promotes the result to float64 which doubles your memory footprint and slows down every step that touches it without ever telling you why.

```python
a = torch.ones(2, dtype=torch.float32)
b = torch.ones(2, dtype=torch.float64)
print((a + b).dtype)   # torch.float64, silently promoted
```

![The float32 Casting Step](../images/preparing-data-for-pytorchtensorflow/1785442706979-719684289.png)

*Converting a float64 array directly can throw a dtype error. Casting to float32 first fixes it cleanly.*

The fix is one line and it is worth making a habit rather than a thing you remember only after hitting the error once.

```python
arr32 = arr.astype('float32')
print(arr32.dtype)   # float32

tensor32 = torch.tensor(arr32)
output = layer(tensor32)   # works cleanly, no dtype mismatch
print(output.dtype)   # torch.float32
```

> **A very common beginner error**
> 
> Almost everyone who starts working with PyTorch or TensorFlow hits a dtype mismatch error at some point usually right after their first successful preprocessing pipeline precisely because NumPy defaults to float64 and the frameworks default to float32. The exact wording of the error varies by operation and by framework but the fix is always the same: cast to float32 with `array.astype("float32")` before or during the conversion not after something has already broken.

- Some operations such as a Linear layer raise an immediate hard error the moment dtypes disagree.
- Plain arithmetic between float32 and float64 tensors silently promotes the result to float64 quietly doubling memory use with no warning at all.
- float64 math on most GPUs runs far slower than float32 so a stray float64 tensor can slow training down noticeably.

A defensive habit worth building: check the dtype before you convert instead of finding out only after an error three steps later.

```python
features = np.random.rand(5, 3)   # float64, like most arrays you build in NumPy

if features.dtype != np.float32:
    features = features.astype('float32')

tensor = torch.tensor(features)
print(tensor.dtype)   # torch.float32
```

---

## 5. NumPy and Pandas Are CPU Only: The GPU Handoff

Here is a fact worth stating plainly because nothing earlier in this course needed you to know it: NumPy arrays and pandas DataFrames only ever live in regular system memory on the CPU. There is no such thing as a NumPy array sitting on a GPU. That was never a limitation you needed to think about while cleaning data or engineering features since none of that work happens on a GPU anyway.

![NumPy and Pandas Are CPU Only: The GPU Handoff](../images/preparing-data-for-pytorchtensorflow/1785442706979-453989458.png)

*NumPy and pandas data is always CPU bound. It never touches a GPU on its own.*

The tensor conversion you just learned is genuinely the first and only point where that changes. A `torch.Tensor` or a `tf.Tensor` can be moved onto a GPU and once it is there the framework can run the matrix heavy operations that make deep learning training fast. This conversion step is not just a type change it is the actual handoff from CPU only preprocessing into GPU accelerated training.

---

### 5.1 Moving a Tensor to the GPU in PyTorch

PyTorch makes device placement explicit. A tensor starts out on the CPU by default and you move it onto a GPU with `.to` passing the device you want.

```python
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
tensor32 = tensor32.to(device)
print(tensor32.device)   # cuda:0 on a machine with a GPU, cpu otherwise
```

![Moving a Tensor to the GPU in PyTorch](../images/preparing-data-for-pytorchtensorflow/1785442706979-630511454.png)

*Calling .to('cuda') moves a tensor from CPU memory onto the GPU the real handoff into accelerated training.*

Checking `torch.cuda.is_available()` first like the example above does matters because your code should not assume a GPU exists. Writing it this way lets the exact same script run correctly on a laptop with no GPU and on a training server with several.

> **Getting back to NumPy later**
> 
> Once a tensor is on a GPU you cannot hand it straight back to a NumPy function and a CPU tensor that tracks gradients needs one extra step too. To go the other direction call `.cpu().numpy()` on the tensor and add `.detach()` first if it requires gradients so the full form is `tensor.detach().cpu().numpy()`. That moves it back to CPU memory and converts it back into a plain NumPy array. You will use this constantly for saving predictions plotting results or logging metrics after training.

---

### 5.2 Device Placement in TensorFlow

TensorFlow handles this more implicitly. If a compatible GPU is visible to TensorFlow it will place a tensor on that GPU automatically without you writing any explicit device code at all.

```python
tf_tensor = tf.convert_to_tensor(arr32)
print(tf_tensor.device)   # points at a GPU automatically if one is visible, otherwise the CPU
```

You can still take explicit control when you want it using a `tf.device` context manager to pin an operation to a specific device.

```python
with tf.device('/GPU:0'):
    explicit_tensor = tf.convert_to_tensor(arr32)
# on a machine with no GPU TensorFlow quietly falls back to the CPU here
```

![Device Placement in TensorFlow](../images/preparing-data-for-pytorchtensorflow/1785442707229-568233164.png)

*PyTorch device placement is explicit you call .to('cuda') yourself. TensorFlow usually does it for you.*

| Framework | Default device behavior | How to be explicit |
|---|---|---|
| PyTorch | A tensor stays on the CPU until you move it yourself | Call .to on the tensor with the device you want |
| TensorFlow | Places a tensor on a visible GPU automatically | Wrap the operation in a tf.device context manager |

---

## 6. What Comes Next: Dataset and DataLoader

A single tensor holding your whole dataset is not quite how real training loops consume data. Training in batches shuffled differently every epoch is what actually works well in practice and PyTorch has a standard pattern built specifically for that: wrap your tensors in a `Dataset` then wrap that Dataset in a `DataLoader`.

```python
import numpy as np
import torch
from torch.utils.data import TensorDataset, DataLoader

rng = np.random.default_rng(0)
features = rng.normal(size=(100, 3))
labels = rng.integers(0, 2, size=100)

features_tensor = torch.tensor(features.astype('float32'))
labels_tensor = torch.tensor(labels.astype('float32'))

dataset = TensorDataset(features_tensor, labels_tensor)
loader = DataLoader(dataset, batch_size=32, shuffle=True)

print(len(dataset), len(loader))
for batch_features, batch_labels in loader:
    print(batch_features.shape, batch_labels.shape)

# 100 4
# torch.Size([32, 3]) torch.Size([32])
# torch.Size([32, 3]) torch.Size([32])
# torch.Size([32, 3]) torch.Size([32])
# torch.Size([4, 3]) torch.Size([4])
```

100 rows in batches of 32 gives three full batches and one last batch of 4. Set drop_last=True on the DataLoader if your model needs every batch to be the same size. Because shuffle=True a different set of rows lands in each batch every time you loop over the loader which is what happens at the start of every epoch.

![What Comes Next: Dataset and DataLoader](../images/preparing-data-for-pytorchtensorflow/1785442707230-992976523.png)

*Dataset and DataLoader turn a single tensor into shuffled batched training data the natural next step from here.*

- Automatic batching so your training loop pulls fixed size chunks instead of the whole dataset at once.
- Shuffling between epochs that helps a model avoid learning the order of your data instead of the patterns in it.
- Optional parallel loading with multiple worker processes useful once your preprocessing gets heavier.

TensorFlow has its own version of this same idea tf.data.Dataset built for exactly the same job of batching and shuffling data efficiently during training. The concept transfers directly even though the API looks different.

> **Not covered in depth here and that is fine**
> 
> Dataset and DataLoader are genuinely their own topic with enough detail in things like custom Dataset classes and sampler strategies to fill a lesson on their own. This course stops at the handoff point getting your data into a clean correctly typed tensor. Batching and training loops are the natural next place to go from here.

---

## 7. Worked Example: One Array Two Frameworks

Let us close the technical part of this lesson by running the whole pipeline end to end once for PyTorch and once for TensorFlow side by side so the parallel between the two is completely concrete.

```python
import numpy as np
import torch
import tensorflow as tf

# a fully cleaned, preprocessed feature array from earlier in the pipeline
features = np.array([
    [0.42, -1.13, 2.05],
    [1.87,  0.03, -0.66],
    [-0.29, 1.44,  0.91],
])
print(features.dtype)   # float64, the numpy default

# the casting step from section 4, done once, used by both frameworks
features32 = features.astype('float32')

# PyTorch side
pytorch_tensor = torch.tensor(features32)
print(pytorch_tensor.dtype, pytorch_tensor.shape)   # torch.float32 torch.Size([3, 3])

# TensorFlow side
tensorflow_tensor = tf.convert_to_tensor(features32)
print(tensorflow_tensor.dtype, tensorflow_tensor.shape)   # <dtype: 'float32'> (3, 3)
```

![Worked Example: One Array Two Frameworks](../images/preparing-data-for-pytorchtensorflow/1785442707230-254502080.png)

*One cleaned casted array two frameworks two tensor objects the same underlying numbers.*

Notice what stayed the same and what changed. The numbers are identical in both tensors the shape is identical and the dtype is identical float32 in both cases because you cast it once up front. What differs is only the object each framework gives you back and the function you called to get there.

| Framework | Function used | Result dtype | Result type |
|---|---|---|---|
| PyTorch | torch.tensor | torch.float32 | torch.Tensor |
| TensorFlow | tf.convert_to_tensor | float32 | tf.Tensor |

---

## 8. Summary and Looking Back at the Whole Course

This is genuinely the last stop. It is worth taking a moment to look back at how far the data actually traveled to get here.

You started this course with a raw NumPy array and its single shared dtype then learned to index it reshape it broadcast operations across it and vectorize your way out of slow Python loops. From there you moved into pandas reading real files inspecting messy columns filtering and sorting rows joining and grouping tables together. Then came the harder more judgment heavy work: imputing missing values catching outliers encoding categories engineering and scaling features until the data actually looked like something a model could learn from. Every one of those steps was building toward exactly this moment a clean correctly typed array that a real framework can finally take off your hands.

![Summary and Looking Back at the Whole Course](../images/preparing-data-for-pytorchtensorflow/1785442707231-605941789.png)

*From a raw NumPy array all the way to this final handoff into GPU accelerated model training.*

- A NumPy array or pandas DataFrame is not the finish line PyTorch and TensorFlow need their own tensor objects torch.Tensor and tf.Tensor.
- torch.from_numpy shares memory with the original array fast but a real gotcha if either side gets modified afterward.
- torch.tensor always makes an independent copy a small cost for real safety and the sensible default.
- tf.convert_to_tensor is TensorFlow's direct one function equivalent for the same conversion.
- NumPy defaults to float64 deep learning frameworks default to float32 and skipping an explicit .astype("float32") cast is one of the most common beginner errors there is.
- NumPy and pandas data is always CPU only. The tensor conversion step is the actual handoff into GPU accelerated training.
- PyTorch device placement is explicit through .to while TensorFlow usually handles it implicitly on your behalf.
- Dataset and DataLoader are the natural next step after this lesson turning a single tensor into shuffled batched training data.

That is the whole arc from a single raw array with one shared dtype all the way to a properly typed tensor handed off to a GPU. Whatever you build next a small experiment or a full production model it all rests on the habits this course spent so much time building: know your shapes know your dtypes and never assume the next tool in the chain will just figure it out for you. Congratulations on finishing the course.

