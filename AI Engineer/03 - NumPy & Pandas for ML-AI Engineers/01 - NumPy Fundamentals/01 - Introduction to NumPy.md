# Introduction to NumPy

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/introduction-to-numpy

Every serious Python data or AI project you will ever touch whether it is a pandas notebook a scikit learn model or a PyTorch training loop is quietly standing on top of one small unglamorous library called NumPy. You almost never see it directly once you are deep into a project but it is doing the heavy lifting underneath almost everything. This lesson is the very first stop in the NumPy Fundamentals module and it exists to answer one question properly before you touch a single array method: what actually is NumPy and why does it exist at all.

![Introduction to NumPy](../images/introduction-to-numpy/1785441729992-875628943.png)

*Almost the entire Python data and ML stack is built directly on top of NumPy arrays.*

---

## 1. What Is NumPy Really?

NumPy stands for Numerical Python. Strip away the marketing and it is a library that gives Python two things it does not have on its own: a fast compact array object called the **ndarray** and a huge set of functions to do math on that array without writing a single explicit loop yourself. That is the whole pitch. Everything else you will learn in this module is really just exploring the consequences of that one design.

---

### 1.1 Plain Python Is Not Built for Number Crunching

Python lists are wonderfully flexible. You can throw an integer a string and a dictionary into the same list and Python will not complain. That flexibility has a real cost though. A Python list does not actually store your numbers directly it stores a list of pointers and each pointer points off to a separate full Python object sitting somewhere else in memory. Squaring a million numbers in a plain Python list means chasing a million pointers unwrapping a million objects and running the Python interpreter loop a million times.

![Plain Python Is Not Built for Number Crunching](../images/introduction-to-numpy/1785441729992-574899359.png)

*A Python list is a list of pointers to scattered objects. A NumPy array is one solid block of raw numbers.*

> **Why this matters in practice**
> 
> This is not just a theory concern. A training script that loops over millions of rows in plain Python instead of using vectorized NumPy calls can genuinely be the difference between a job finishing in two seconds versus two minutes.

---

### 1.2 NumPy's Fix: One Block of Memory One Data Type

NumPy solves this by storing your numbers in one single contiguous block of memory all of the same fixed type sitting right next to each other like eggs in a carton. There is no chasing pointers and no unwrapping objects. Under the hood NumPy hands the actual number crunching off to compiled C code that runs the loop over that memory block directly at machine speed instead of going through the Python interpreter one item at a time.

| Aspect | Python list | NumPy array |
|---|---|---|
| What it stores | Pointers to objects scattered in memory | Raw numbers packed in one contiguous block |
| Element types | Can mix any types freely | One fixed type for the whole array |
| Looping in Python | Required for elementwise math | Not required math is vectorized |
| Typical speed for numeric work | Slow interpreter overhead per element | Fast work done in compiled C |

---

## 2. The Before and After: A List Loop Versus One Vectorized Call

Talk is cheap so let us actually square one million numbers two different ways and feel the difference for ourselves. First the plain Python way using an explicit loop.

```python
import time

numbers = list(range(1_000_000))

start = time.perf_counter()
squared = []
for n in numbers:
    squared.append(n * n)
end = time.perf_counter()

print("pure python loop:", end - start, "seconds")
```

Now the NumPy way using a single vectorized call instead of a loop.

```python
import numpy as np
import time

arr = np.arange(1_000_000)

start = time.perf_counter()
squared = arr ** 2
end = time.perf_counter()

print("numpy vectorized:", end - start, "seconds")
```

![The Before and After: A List Loop Versus One Vectorized Call](../images/introduction-to-numpy/1785441729993-742801285.png)

*Same task two very different execution paths under the hood.*

---

### 2.1 Roughly How Big Is the Gap?

Run those two snippets on your own machine. On a modern laptop the plain Python loop usually takes a few hundredths of a second to square a million numbers and older machines can take closer to a tenth of a second. The NumPy version typically finishes in about a millisecond or less. That usually works out to somewhere between twenty and fifty times faster and sometimes more depending on your machine and Python version. The exact multiplier is not the point to memorize. The point is that the gap is not small or occasional. It shows up every single time you do numeric work at scale and it compounds fast across a real pipeline with many such steps. Both snippets use `time.perf_counter()` which is the clock Python recommends for measuring short durations.

> **This is not a Python for loop being run badly**
> 
> There is no special trick to make the plain Python loop faster while still writing it as a loop. The overhead is baked into how Python objects and the interpreter work. Vectorizing the operation meaning expressing it as one array level call instead of an explicit loop is what actually removes the overhead.

---

### 2.2 It Is Not Only About Raw Speed

Speed gets all the attention but there is a second quieter benefit to vectorized code: it is genuinely easier to read once you get used to it. Compare the two squaring approaches again. The loop version needs an empty list an accumulator pattern and a manual append call before it even gets to the actual math. The vectorized version is one line that says exactly what it means: square the array. Fewer moving parts means fewer places for a bug to hide on top of running faster.

> **A habit worth building early**
> 
> Any time you catch yourself writing a for loop over a NumPy array just to do simple math on each element pause. There is very likely a one-line vectorized version waiting and it will almost always be both faster and shorter.

---

## 3. Why NumPy Underlies Basically the Entire Python Data Stack

Once a library needs to store a lot of numbers and do fast math on them reinventing that wheel makes very little sense when NumPy already solved it well. So almost every major Python data and machine learning library either wraps a NumPy array directly or mirrors its API closely enough that switching between them feels familiar.

- pandas: for numeric columns the values underneath the friendly labels usually live in a NumPy array and `Series.to_numpy()` hands it to you directly. Recent pandas versions can also store some columns such as text in other formats like Apache Arrow.
- scikit learn: models accept lists DataFrames and arrays but convert your data to NumPy arrays internally and return predictions as NumPy arrays.
- PyTorch and TensorFlow: their tensors are separate array types that copy NumPy's ideas of shape dtype and broadcasting and add GPU support and automatic gradients. `torch.from_numpy()` turns a NumPy array into a CPU tensor that shares the same memory.
- matplotlib: when you plot a line or a scatter plot the x and y values you hand it are converted to NumPy arrays before drawing.

![Why NumPy Underlies Basically the Entire Python Data Stack](../images/introduction-to-numpy/1785441729993-142445807.png)

*pandas reads your raw data but the numbers underneath are still a NumPy array the whole time.*

> **The practical upshot**
> 
> Learning NumPy well is not just learning one library among many. It is learning the shared vocabulary shape dtype indexing broadcasting that every other tool in this stack assumes you already understand.

---

## 4. Installing and Importing NumPy

Getting NumPy onto your machine is a single line in your terminal.

```bash
pip install numpy
```

Once it is installed every single file in this entire module and honestly in most of the Python data world starts with the exact same import line. This is not just convention for its own sake it is so universal that seeing anything else in someone's code is genuinely surprising.

```python
import numpy as np
```

![Installing and Importing NumPy](../images/introduction-to-numpy/1785441730653-195769150.png)

*Two lines and you are ready to use NumPy in any script.*

> **Why the alias np specifically**
> 
> You could technically write import numpy and then call numpy.array everywhere but nobody does because np is so deeply standard that using anything else makes your code harder for other people and future you to read at a glance.

---

### 4.1 Checking Which Version You Have

Once in a while a tutorial or a job posting will mention a specific NumPy version or you will hit a bug that only shows up on older releases. Checking your installed version takes one line.

```python
import numpy as np
print(np.__version__)
```

If you ever need to upgrade run `pip install --upgrade numpy` to pull the latest release. NumPy 2.0 released in 2024 removed some old aliases and changed a few type rules so very old tutorials can show code that no longer runs. Apart from that most day to day NumPy code works the same across recent versions so do not worry about chasing the newest release unless something specific you are reading calls for it.

---

## 5. Creating and Inspecting Your First Array

The most basic thing you can do with NumPy is turn an ordinary Python list into an ndarray. Once you have that array a handful of properties tell you everything you need to know about what is actually sitting in memory.

```python
import numpy as np

arr = np.array([1, 2, 3, 4, 5])

print(arr)          # [1 2 3 4 5]
print(arr.shape)    # (5,)      how many elements along each axis
print(arr.dtype)    # int64     the single data type of every element
print(arr.ndim)      # 1        how many axes, or dimensions, the array has
print(type(arr))    # <class 'numpy.ndarray'>
```

![Creating and Inspecting Your First Array](../images/introduction-to-numpy/1785441730655-722999416.png)

*One array three quick questions you can ask it: shape dtype and ndim.*

---

### 5.1 shape dtype and ndim in Plain Words

- shape tells you how many elements sit along each axis. For a simple list of five numbers it is `(5,)` where the trailing comma is how Python writes a tuple with one item.
- dtype tells you the single data type every element in the array shares like int64 or float64.
- ndim tells you how many axes the array has: one for a plain list of numbers two for a grid of rows and columns and so on.

You will use these three properties constantly on almost every single line of debugging you ever do with NumPy. When something breaks printing shape and dtype is usually the fastest way to see what actually went wrong.

---

## 6. The Core Idea: One Fixed Homogeneous Block of Memory

If you remember exactly one sentence from this entire lesson make it this one: a NumPy array is a single fixed size block of memory holding elements that are all the same type while a Python list is an array of pointers to arbitrary objects scattered anywhere in memory. Everything about why NumPy is fast and everything about its few restrictions traces back to that one sentence.

```python
import numpy as np

mixed_list = [1, "two", 3.0, True]     # perfectly fine in plain python

mixed_array = np.array([1, "two", 3.0])
print(mixed_array)                      # ['1' 'two' '3.0']
print(mixed_array.dtype)                # <U32, everything got coerced to strings
```

![The Core Idea: One Fixed Homogeneous Block of Memory](../images/introduction-to-numpy/1785441730655-357855894.png)

*A Python list tolerates mixed types. A NumPy array quietly converts everything to one shared type instead.*

> **A gotcha worth remembering early**
> 
> If you build a NumPy array from a Python list that mixes types NumPy does not throw an error. It silently upcasts everything to one common type often turning your numbers into strings if even one string sneaks into the list. Always sanity check dtype right after creating an array from mixed looking data.

---

### 6.1 A Peek at What Shape and Dtype Are Really Sitting On

An ndarray object itself is small it is really just a little header describing shape dtype and how to step through memory called strides. That small header then points at the real payload the raw block of numbers packed tightly together. This is exactly why reshaping an array that you will meet later in this module can often be close to free because it is frequently just rewriting that small header not moving a single number in memory.

![A Peek at What Shape and Dtype Are Really Sitting On](../images/introduction-to-numpy/1785441730656-248542054.png)

*The header is tiny. The real weight is the one contiguous block it points to.*

---

### 6.2 One Dtype Chosen Once For the Whole Array

Because every element shares one dtype NumPy knows in advance exactly how many bytes each element takes up. That predictability is what lets it jump straight to any element by simple arithmetic and what lets the underlying C code process the whole block in one tight fast loop instead of guessing about each element as it goes.

![One Dtype Chosen Once For the Whole Array](../images/introduction-to-numpy/1785441730656-11334825.png)

*One decision made once at creation time that pays off on every operation afterward.*

---

## 7. Vectorization in One Sentence

Vectorization just means expressing an operation across a whole array at once letting NumPy's compiled internals handle the looping instead of you writing that loop yourself in Python. You already saw this above with arr ** 2 and it works the same way for adding two arrays comparing them or applying almost any math function.

```python
import numpy as np

a = np.array([1, 2, 3])
b = np.array([10, 20, 30])

print(a + b)     # [11 22 33], elementwise, no loop written by you
print(a * b)     # [10 40 90]
print(a > 2)     # [False False  True]
```

![Vectorization in One Sentence](../images/introduction-to-numpy/1785441730657-326602749.png)

*One call one elementwise result. No index variable no loop body no accumulator list.*

---

## 8. What the Rest of This Module Covers

This lesson was the why. The rest of NumPy Fundamentals is the how. The next lesson ndarray opens up the array object itself and the lessons after it build up in this order so each idea rests on the one before it.

1. ndarray internals: shape strides and dtype in real depth beyond the quick preview in this lesson.
2. Array creation: zeros ones arange linspace and other ways to build arrays.
3. Data types: choosing and converting between int float bool and more plus what happens when you mix them.
4. Array attributes: shape size and ndim used in practice.
5. Indexing and slicing: pulling out the rows columns or elements you want.
6. Reshaping: rearranging an array's shape without copying its underlying data.
7. Broadcasting: how NumPy lets arrays of different shapes still combine in one operation.
8. Vectorization and mathematical operations: replacing loops with fast expressive array level code.
9. Statistical operations and aggregation functions: mean std sum max and friends along any axis.
10. Boolean masking and fancy indexing: selecting elements by condition or by a list of positions.
11. The random module: reproducible random numbers for sampling and experiments.
12. Linear algebra with numpy.linalg: matrix products inverses and the decompositions you met in the Linear Algebra module.
13. Saving and loading arrays: writing arrays to disk and reading them back.

![What the Rest of This Module Covers](../images/introduction-to-numpy/1785441730657-93624744.png)

*The road ahead for the rest of the NumPy Fundamentals module.*

> **Take your time with this one lesson**
> 
> Everything downstream in this module and honestly in pandas and scikit learn later on assumes you are comfortable with the one idea from section 6: a NumPy array is one fixed homogeneous block of memory. If that idea feels solid the rest of this module will click far faster.

