# ndarray

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/ndarray

Every single thing NumPy does fast from adding a million numbers to reshaping a tensor for a neural network comes down to one object: the **ndarray**. It sounds like a small implementation detail but understanding what an ndarray actually is under the hood is the single most useful thing you can learn before touching any other NumPy feature. Get this right and things like slicing surprises broadcasting and memory usage stop feeling like magic and start feeling like plain arithmetic.

![ndarray](../images/ndarray/1785441592591-267011110.png)

*A Python list is a box of addresses. An ndarray is one solid block of numbers.*

---

## 1. What Is an ndarray Really?

An **ndarray** is a fixed size homogeneous type n dimensional grid of values. Break that phrase apart and you get the whole definition. Fixed size means once you create it the number of elements does not grow or shrink unlike a Python list where you can append forever. Homogeneous type means every single element is the exact same data type all 64 bit floats or all 32 bit integers never a mix. N dimensional means it can be a flat line of numbers a grid a cube or higher all using the same underlying machinery.

Under the hood an ndarray is really just two things bolted together: a single contiguous block of raw memory holding the actual numbers back to back with nothing in between plus a small bundle of metadata that tells NumPy how to interpret that raw memory as a shape a data type and a layout.

![What Is an ndarray Really?](../images/ndarray/1785441592591-365285747.png)

*The metadata describes the buffer. It does not contain the numbers itself.*

> **Why this split matters**
> 
> Because the metadata is small and separate from the actual number buffer NumPy can transpose an array and in most cases reshape it by just rewriting a few metadata fields without touching or copying the giant block of numbers underneath. That is why those operations are almost instant even on huge arrays.

A useful mental picture: think of a spreadsheet where every cell is forced to hold the same kind of value say a number with two decimal places and the sheet can never add or remove rows once it is created. The ndarray works the same way. It trades away the flexibility of a Python list growing shrinking mixing types freely in exchange for raw speed and a small predictable memory footprint.

---

### 1.1 The Metadata NumPy Keeps Around

Every ndarray carries around a small fixed set of metadata fields alongside its data buffer. You will meet all of them properly in the next two sections but at a glance they are: `shape` the size along each axis; `dtype` what each element is; and `strides` how many bytes to skip to move to the next element along each axis. Together these three answer every question you could ask about how the raw bytes should be read.

- shape tells NumPy how many rows columns or higher dimensions the array has.
- dtype tells NumPy how many bytes each single element takes and how to interpret those bytes.
- strides tells NumPy exactly how far to jump in memory to get from one element to the next along each axis.

---

## 2. Strides: How NumPy Jumps Around Memory

Here is the part that explains why NumPy is fast. Since the whole array lives in one contiguous strip of memory NumPy needs a rule for turning an index like `a[2, 3]` into an actual memory address. That rule is called a **stride** and every ndarray has one stride value per axis.

A stride is simply the number of bytes you have to skip in memory to move one step along a given axis. If you have a 1D array of 8 byte floats the stride along that single axis is 8 because the next element sits exactly 8 bytes further along in memory.

![Strides: How NumPy Jumps Around Memory](../images/ndarray/1785441592591-473240182.png)

*Moving from one element to the next is just adding the stride to the current address.*

```python
import numpy as np

a = np.array([10, 20, 30, 40], dtype=np.int64)
print(a.strides)   # (8,)  each int64 takes 8 bytes, so jump 8 bytes to reach the next one
```

Now stretch this to two dimensions. A 2D array with shape `(3, 4)` of int64 has strides `(32, 8)`. The second number 8 is the jump to move one column to the right same as before. The first number 32 is the jump to move one row down. That is 4 columns times 8 bytes each because an entire row has to be skipped over to land on the start of the next one.

```python
import numpy as np

b = np.array([[1, 2, 3, 4],
              [5, 6, 7, 8],
              [9, 10, 11, 12]], dtype=np.int64)
print(b.strides)   # (32, 8)
```

> **The big payoff**
> 
> A transpose only rewrites shape and strides so it never moves a single number in memory. A reshape works the same way whenever the new shape can be described with strides over the existing buffer which is always true for a contiguous array. In those cases the cost does not depend on the array size: reshaping a ten million element array takes the same tiny amount of time as reshaping a ten element one. When NumPy cannot express the new shape with strides for example reshaping a transposed array it quietly makes a copy instead.

![Strides: How NumPy Jumps Around Memory](../images/ndarray/1785441592592-827592369.png)

*Same numbers same buffer just a different shape and stride recipe for reading it.*

---

### 2.1 Computing a Memory Offset by Hand

The formula behind strides is nothing fancy. It is just multiplication and addition. To find the byte address of element `b[i, j]` NumPy takes the start of the buffer and adds `i * strides[0] + j * strides[1]`. Once you see this worked out on paper indexing stops looking like magic.

```python
import numpy as np

b = np.array([[1, 2, 3, 4],
              [5, 6, 7, 8],
              [9, 10, 11, 12]], dtype=np.int64)
print(b.strides)   # (32, 8)

# to reach b[1, 2], the value 7:
# offset = 1 * 32 + 2 * 8 = 32 + 16 = 48 bytes from the start
print(b[1, 2])   # 7
```

That single formula is the reason indexing an ndarray is a constant time operation no matter how big the array gets. NumPy never scans anything to find `b[1, 2]`. It just computes an address and reads eight bytes.

---

### 2.2 Row Major vs Column Major Order

There is more than one valid way to lay a multi dimensional array out in a single strip of memory and strides are what let NumPy support both without changing any of the code you write. By default NumPy uses **row major** order often called C order where it walks along a full row before moving to the next one. The alternative is **column major** order or F order borrowed from Fortran that walks down a full column first.

![Row Major vs Column Major Order](../images/ndarray/1785441592592-12392242.png)

*Same logical 2 by 2 array two different physical orderings in memory both handled by adjusting strides.*

```python
import numpy as np

c_order = np.array([[1, 2], [3, 4]], order="C")
print(c_order.strides)   # (16, 8), row major, walk a row first

f_order = np.array([[1, 2], [3, 4]], order="F")
print(f_order.strides)   # (8, 16), column major, walk a column first
```

> **You will rarely set this yourself**
> 
> Almost all NumPy code sticks with the default row major order. This mostly matters when you are interfacing with libraries like certain linear algebra backends that expect Fortran order or when you are debugging why two arrays with the same shape and values are not equally fast to operate on.

---

## 3. The Seven Attributes Every ndarray Exposes

Every single ndarray you ever create no matter its shape or dtype exposes the same small handful of attributes. Once you know what each one means you can look at any array and immediately understand its shape its memory footprint and how it is laid out.

![The Seven Attributes Every ndarray Exposes](../images/ndarray/1785441592592-894097352.png)

*The seven attributes every ndarray carries all readable in one line each.*

| Attribute | What it tells you |
|---|---|
| ndim | How many axes or dimensions the array has. |
| shape | The size of the array along each axis as a tuple. |
| size | The total number of elements the product of every value in shape. |
| dtype | The data type of every element for example int64 or float32. |
| itemsize | How many bytes a single element takes up. |
| nbytes | The total memory the array data occupies that is size times itemsize. |
| strides | How many bytes to skip to move one step along each axis. |

Let us print all seven on one real array so you can see exactly what each returns.

```python
import numpy as np

a = np.array([[1, 2, 3], [4, 5, 6]], dtype=np.float64)

print(a.ndim)       # 2, two axes: rows and columns
print(a.shape)      # (2, 3), 2 rows and 3 columns
print(a.size)       # 6, total elements, 2 times 3
print(a.dtype)      # float64
print(a.itemsize)   # 8, each float64 takes 8 bytes
print(a.nbytes)      # 48, size times itemsize, 6 times 8
print(a.strides)    # (24, 8), jump 24 bytes to move a row, 8 bytes to move a column
```

> **A quick sanity check you can always run**
> 
> nbytes should always equal size times itemsize. If you ever see it not match your own mental math you have probably misread the dtype since different dtypes have wildly different itemsize values for example 4 bytes for float32 versus 8 bytes for float64.

---

### 3.1 Shape Across 1D 2D and 3D

It helps to see shape side by side across a few dimensions so the pattern clicks. A 1D array of 4 numbers has shape `(4,)`. Arrange numbers into 2 rows and 3 columns and shape becomes `(2, 3)`. Stack two of those 2 by 3 grids and shape becomes `(2, 2, 3)` read as 2 blocks each 2 by 3.

![Shape Across 1D 2D and 3D](../images/ndarray/1785441729989-115649223.png)

*The number of entries in shape always equals ndim one entry per axis.*

```python
import numpy as np

v = np.array([1, 2, 3, 4])
print(v.ndim, v.shape)          # 1 (4,)

m = np.array([[1, 2, 3], [4, 5, 6]])
print(m.ndim, m.shape)          # 2 (2, 3)

t = np.array([[[1, 2, 3], [4, 5, 6]], [[7, 8, 9], [10, 11, 12]]])
print(t.ndim, t.shape)          # 3 (2, 2, 3)
```

---

### 3.2 itemsize in Practice: float32 vs float64

The dtype you pick changes itemsize directly and itemsize changes nbytes for the whole array. This is not just trivia it matters a lot once your arrays get into the millions of elements that happens constantly in ML pipelines holding training data or model weights.

```python
import numpy as np

a32 = np.array([1, 2, 3, 4], dtype=np.float32)
a64 = np.array([1, 2, 3, 4], dtype=np.float64)

print(a32.itemsize, a32.nbytes)   # 4 16
print(a64.itemsize, a64.nbytes)   # 8 32
```

Same four numbers same shape but the float64 version takes exactly twice the memory. Scale that difference across a training set with millions of rows and the choice of dtype can be the difference between an array fitting comfortably in memory and one that does not fit at all.

---

## 4. View vs Copy: The Gotcha That Catches Everyone

Here is the single most common surprise beginners hit with NumPy. When you slice an ndarray you usually do not get a fresh copy of the data. You get a **view** a brand new ndarray object with its own shape and strides but pointing at the exact same underlying data buffer as the original.

![View vs Copy: The Gotcha That Catches Everyone](../images/ndarray/1785441729991-667867139.png)

*Slicing hands you a new window onto the same numbers not a fresh set of numbers.*

This matters because if a view shares memory with the original changing a value through the view changes the original too and changing the original changes what you see through the view. Nothing was copied so there is nothing separate to protect either side from the other.

```python
import numpy as np

original = np.array([10, 20, 30, 40, 50])
view = original[1:4]     # this is a VIEW, not a copy
print(view)               # [20 30 40]

view[0] = 999
print(view)                # [999  30  40]
print(original)            # [ 10 999  30  40  50]  the original changed too!
```

> **This is not a bug it is the whole point**
> 
> NumPy returns views from basic slicing on purpose because copying data every time you slice a large array would be painfully slow and would waste enormous amounts of memory. The tradeoff is that you have to stay aware of when you are holding a view versus a genuinely separate array.

![View vs Copy: The Gotcha That Catches Everyone](../images/ndarray/1785441729991-100318990.png)

*One assignment through the view is visible through the original since they read the same bytes.*

---

### 4.1 Checking Whether You Have a View

You do not have to guess. Every ndarray has a `.base` attribute that points back to the original array it was sliced from or is `None` if the array owns its own data. A quick check of `.base is None` tells you immediately whether you are looking at a view or an independent array.

```python
import numpy as np

original = np.array([10, 20, 30, 40, 50])
view = original[1:4]

print(view.base is original)   # True, view is watching original's memory
print(original.base is None)   # True, original owns its own data
```

---

### 4.2 Forcing an Actual Copy with .copy()

Whenever you need a genuinely independent array one where changes on one side never leak to the other call `.copy()`. This allocates a brand new block of memory copies every number over and hands you back an ndarray whose `.base` is `None`.

![Forcing an Actual Copy with .copy](../images/ndarray/1785441729991-477768753.png)

*.copy() allocates its own memory. Nothing is shared with the source array anymore.*

```python
import numpy as np

original = np.array([10, 20, 30, 40, 50])
safe_copy = original[1:4].copy()   # an actual, independent copy this time

safe_copy[0] = 999
print(safe_copy)     # [999  30  40]
print(original)      # [10 20 30 40 50]  unchanged, because safe_copy owns its own memory
```

![Forcing an Actual Copy with .copy](../images/ndarray/1785441729992-227137846.png)

*Mutating the copy never touches the original because they no longer share a buffer.*

> **Rule of thumb**
> 
> If you are about to hand a slice off to a function that mutates it or you are keeping a slice around long after the original array might change call `.copy()`. If you are just reading a slice briefly a view is fine and faster.

---

### 4.3 Which Operations Give You a View and Which Give You a Copy

Not every kind of indexing behaves the same way and this is exactly where people get burned. Basic slicing with colons always returns a view. Fancy indexing where you pass in a list or array of indices and boolean masking where you index with a condition both always return a copy because the selected elements are not sitting in one predictable contiguous stretch of memory anymore.

| Operation | View or copy |
|---|---|
| Basic slicing a[1:4] | View |
| Fancy indexing a[[0, 2, 4]] | Copy |
| Boolean masking a[a > 5] | Copy |
| reshape() when the new shape fits the existing strides | View (otherwise a copy) |
| Transpose a.T | Always a view |
| ravel() | View when possible |
| flatten() | Always a copy |
| .copy() | Always a copy guaranteed |

> **When you truly are not sure**
> 
> Check `.base is None` on the result. If it prints True you are holding an array that owns its data. If `.base` is something other than None you are holding a view of that something.

---

## 5. Why This Is Nothing Like a Python List

A Python list is not a block of numbers at all. It is a block of pointers. Each slot in the list holds the memory address of a separate Python object living somewhere else on the heap and those objects can be scattered anywhere with no guarantee they sit near each other.

An ndarray throws that entire design out. There are no pointers to separate objects and no per element Python object overhead. Every number is written directly into one dense contiguous strip of memory back to back using a fixed number of bytes each.

|  | Python list | NumPy ndarray |
|---|---|---|
| Memory layout | Array of pointers to scattered objects | One contiguous block of raw values |
| Element types | Can mix types freely | Every element is the same dtype |
| Per element overhead | Full Python object header on every item | Just the raw bytes no per item overhead |
| Math over all elements | A Python level loop slow | A single vectorized C level loop fast |
| Resizing | Grows and shrinks freely | Fixed size once created |

![Why This Is Nothing Like a Python List](../images/ndarray/1785441729992-182630710.png)

*Same idea as the very first diagram in this lesson now as the closing takeaway.*

This is exactly why ndarray math is so much faster and so much more memory efficient than looping over a Python list. Adding a million numbers in an ndarray runs as one tight loop over one dense strip of memory with predictable strides telling it exactly where every next value lives. Doing the same over a list means chasing a pointer jumping to some random address on the heap reading a full Python object and repeating that a million times.

---

### 5.1 A Quick Feel for the Difference

You do not need a formal benchmark to feel this. Adding one to every element of a list needs an explicit Python loop or a list comprehension both of which run at Python speed one object at a time. Adding one to every element of an ndarray is a single vectorized call that runs in compiled code no Python level loop at all.

```python
# Python list: a Python level loop, one object at a time
py_list = [1, 2, 3, 4, 5]
py_list = [x + 1 for x in py_list]

# ndarray: one vectorized operation over contiguous memory
import numpy as np
arr = np.array([1, 2, 3, 4, 5])
arr = arr + 1   # no explicit loop, NumPy does this in compiled code
```

> **Scale is where it really shows**
> 
> On five numbers the difference barely registers. On five million numbers the vectorized ndarray version can be tens to over a hundred times faster purely because of contiguous memory and no per element Python overhead.

---

## 6. Putting It All Together

An ndarray is one contiguous block of same type numbers described by a small metadata bundle of shape dtype and strides. Strides are the arithmetic that lets NumPy jump straight to any element without searching and the same reason transposing and most reshapes barely cost anything. Slicing hands you a view sharing that same memory. That is fast but means mutations travel both ways and calling `.copy()` is how you break that link on purpose.

- ndarray equals one contiguous data buffer plus shape dtype and strides metadata.
- Strides are byte jumps per axis they make reshape and transpose nearly free.
- The seven core attributes: ndim shape size dtype itemsize nbytes strides.
- Slicing usually returns a view not a copy so mutations can surprise you.
- Call .copy() whenever you need a genuinely independent array.
- A Python list is scattered pointers an ndarray is one dense block that is why ndarray math is faster and lighter on memory.

Every other NumPy feature you learn after this such as broadcasting fancy indexing reshaping and vectorized math is really just more ways of using this same underlying object. Get comfortable with what an ndarray is in memory and the rest of NumPy stops feeling like a bag of tricks. The next lesson Array Creation shows the many ways to build these arrays from scratch.

