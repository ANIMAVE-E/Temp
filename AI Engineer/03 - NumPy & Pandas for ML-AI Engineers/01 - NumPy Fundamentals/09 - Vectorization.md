# Vectorization

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/vectorization

Picture two cashiers checking out the same cart of forty grocery items. One cashier picks up each item looks up its price keys it into the register and repeats that entire routine forty separate times. The other cashier drags the whole cart past a barcode scanner in one continuous sweep. Both cashiers land on the exact same total. One of them finishes in about three seconds. That gap between handling things one at a time and handling a whole batch in a single motion is exactly what vectorization means in NumPy.

![Vectorization](../images/vectorization/1785441971450-551730628.png)

*The entire idea of this lesson in one picture: pay the overhead once for the whole array not once per element.*

You already brushed up against this idea in the introduction to NumPy lesson where you learned that arrays are fast because the real looping happens down in compiled C rather than in the Python interpreter. This lesson goes underneath that claim. You will actually time a loop against a vectorized call with real numbers meet the family of functions called ufuncs that make vectorization possible learn where a real loop is still genuinely necessary and catch a common trap where code merely looks vectorized without actually being fast.

---

## 1. What Vectorization Actually Means

Vectorization is the practice of expressing a computation as a single operation over an entire array instead of writing an explicit Python for loop that visits one element at a time and does something to it. The math you want does not change. What changes is who does the looping and where that looping happens.

- Squaring every number in a list of a million values one at a time in a for loop versus writing arr ** 2 once.
- Adding two lists of prices together element by element in a loop versus writing price_a + price_b once.
- Checking every value against a threshold with an if statement inside a loop versus writing arr > threshold once.

```python
import numpy as np

numbers = [3, 1, 4, 1, 5]

# loop style thinking
squares = []
for x in numbers:
    squares.append(x ** 2)
print(squares)   # [9, 1, 16, 1, 25]

# array style thinking, the vectorized version
squares = np.array(numbers) ** 2
print(squares)   # [ 9  1 16  1 25]
```

> **The mental shift worth building**
> 
> Whenever you catch yourself reaching for a for loop over a NumPy array pause and ask whether the whole operation can be written as one array expression instead. Most of the time for plain numeric work it can.

---

### 1.1 The Loop You Have Been Avoiding

A plain Python for loop over a list walks through the list index by index. On every single pass Python has to figure out what type of object it is looking at unwrap it from its Python object wrapper run whatever operation you asked for wrap the result back up into a new Python object and only then move on to the next index. That routine repeats in full for every single element no matter how simple the operation is.

None of that is a flaw in Python. It is simply the price of a language where every value even a plain integer is a full object with type information attached to it. That flexibility is wonderful for general purpose programming and expensive for crunching millions of numbers.

---

### 1.2 One Call Whole Array

A vectorized call flips that arrangement around. You make exactly one call from Python handing NumPy the entire array in one shot. NumPy then does the actual looping down in compiled C completely out of view of the Python interpreter and hands you back a finished result array.

```python
prices = np.array([100, 250, 80, 400])
discounted = prices * 0.8   # one call, applies to every price at once
print(discounted)            # [ 80. 200.  64. 320.]
```

Notice the syntax reads almost like the math notation you would use on paper: multiply the whole array by 0.8. That resemblance to plain mathematical notation is not an accident it is a large part of why NumPy code tends to be shorter and easier to read than the equivalent loop.

---

## 2. Why Vectorization Is So Much Faster

There are really two separate reasons vectorized code wins and it helps to keep them apart. The first is that a vectorized call sidesteps the per-element interpreter overhead entirely. The second is that the compiled loop underneath can often lean on special CPU instructions that handle several numbers in one step. Both reasons stack on top of each other.

---

### 2.1 The Cost of the Python Interpreter Loop

Every single trip around a Python for loop costs something even before your actual math runs. The interpreter has to fetch the next bytecode instruction check types look up methods and manage reference counts for the objects involved. Multiply that fixed cost by a million elements and it adds up to real measurable time even though your actual arithmetic one multiplication or one addition is nearly instant on its own.

![The Cost of the Python Interpreter Loop](../images/vectorization/1785441971450-991028271.png)

*The overhead is not in the math itself it is in everything the interpreter has to do around that math on every single pass.*

---

### 2.2 Where NumPy Speed Actually Comes From

When you call a vectorized NumPy function Python only pays its overhead once for that single function call. From there NumPy hands the actual looping over to compiled C code that already knows exactly what type of number it is dealing with because a NumPy array stores one single fixed type packed tightly in memory rather than a bag of loosely typed Python objects. That C loop runs at machine speed with none of the per-step interpreter bookkeeping.

> **Tying back to the introduction lesson**
> 
> This is the same contiguous memory idea from the introduction to NumPy lesson taken one step further. Contiguous memory is what makes the compiled loop possible in the first place and vectorization is what lets you actually trigger that compiled loop instead of writing your own in Python.

---

### 2.3 SIMD: Doing Several Numbers At Once

Most modern CPUs support something called SIMD short for single instruction multiple data. In plain terms one single CPU instruction can add multiply or compare several numbers packed together in one step instead of handling them one at a time. NumPy compiled loops are frequently built in a way that lets the CPU apply these wide instructions automatically so a chunk of four or eight numbers can genuinely be processed together in roughly the time it would otherwise take to process one.

![SIMD: Doing Several Numbers At Once](../images/vectorization/1785441971923-274604227.png)

*SIMD lets one CPU instruction chew through several numbers together instead of one at a time.*

You never have to write code that specifically asks for SIMD. It is simply one more layer of speed that vectorized NumPy calls can take advantage of automatically on top of already avoiding the interpreter overhead.

---

## 3. Measuring It For Real

Claims about speed are worth almost nothing until you actually measure them. Python ships a simple built in time module for exactly this and it is worth running these two small experiments yourself at least once so the difference stops being an abstract claim and becomes something you have personally watched happen.

---

### 3.1 Elementwise Squares: Loop vs Vectorized

```python
import time
import numpy as np

n = 10_000_000
numbers = list(range(n))
arr = np.arange(n)

start = time.perf_counter()
squares_loop = [x * x for x in numbers]
loop_time = time.perf_counter() - start

start = time.perf_counter()
squares_vectorized = arr * arr
vector_time = time.perf_counter() - start

print(f"loop time:       {loop_time:.4f} seconds")
print(f"vectorized time: {vector_time:.4f} seconds")
print(f"speedup:         {loop_time / vector_time:.0f}x")
```

Run that on a typical laptop with a recent Python and the loop version usually lands somewhere between a tenth of a second and about a second while the vectorized line finishes in around ten milliseconds. The exact numbers wander depending on your machine and Python version. For a cheap operation like squaring the vectorized version is usually ten to fifty times faster and the gap grows for heavier math. Run it twice because the very first vectorized run also pays a one time cost to grab memory for the 80 MB result.

| Version | Approx time for 10 million elements | What is happening |
|---|---|---|
| Python list comprehension loop | around 0.1 to 1 second | Interpreter overhead paid ten million separate times |
| Vectorized arr * arr | around 5 to 30 milliseconds | One call and the entire loop runs once in compiled C |

![Elementwise Squares: Loop vs Vectorized](../images/vectorization/1785441971924-297011372.png)

*Same math same answer two very different amounts of waiting.*

> **Your exact numbers will differ**
> 
> The precise seconds depend on your CPU your Python version and what else is running on your machine at the time. Newer Python versions have made plain loops faster so the gap is smaller than older tutorials claim. What stays consistent is the order of magnitude: vectorized code wins by roughly ten to a hundred times on jobs like this one.

---

### 3.2 Dot Product: Loop vs Vectorized

The same story repeats with a dot product that just means multiplying two arrays together position by position and then summing all of those products into one single number.

```python
a = [float(i) for i in range(2_000_000)]
b = [float(i) for i in range(2_000_000)]
arr_a = np.arange(2_000_000, dtype=np.float64)
arr_b = np.arange(2_000_000, dtype=np.float64)

start = time.perf_counter()
total = 0.0
for i in range(len(a)):
    total += a[i] * b[i]
loop_time = time.perf_counter() - start

start = time.perf_counter()
total_vectorized = np.dot(arr_a, arr_b)
vector_time = time.perf_counter() - start

print(f"loop time:       {loop_time:.4f} seconds")
print(f"vectorized time: {vector_time:.4f} seconds")
print(f"speedup:         {loop_time / vector_time:.0f}x")
```

np.dot usually wins by an even wider margin than the plain squaring example. For float32 and float64 arrays np.dot does not just avoid the interpreter loop. It hands the work to a highly tuned linear algebra library called BLAS that ships with NumPy and has been optimised for exactly this kind of sum of products for decades. Integer arrays do not go through BLAS so for the biggest gains keep numeric data as floats which is what ML code does anyway.

---

## 4. Universal Functions NumPy Ufuncs

A ufunc short for universal function is NumPy's name for a function built from the ground up to operate elementwise on arrays. Every ufunc is implemented in compiled C applies its operation independently to each element and supports broadcasting so it can work across arrays of compatible shapes without you writing any loop at all.

- np.add np.subtract np.multiply np.divide the elementwise arithmetic family.
- np.sqrt np.exp np.log the elementwise math function family.
- np.sin np.cos the trigonometric family.
- np.greater np.less np.equal the comparison family that produces boolean arrays.

![Universal Functions NumPy Ufuncs](../images/vectorization/1785441971925-2549177.png)

*A ufunc is any NumPy function built to run elementwise across a whole array in compiled code.*

---

### 4.1 What Makes A Function A Ufunc

A few properties are consistent across every ufunc. It takes an array in and returns an array out matching the input shape unless broadcasting is involved. It applies a simple scalar operation to every element completely independently of every other element. And you never write a Python level loop to make it happen the looping lives entirely inside NumPy's compiled implementation.

```python
values = np.array([4.0, 9.0, 16.0, 25.0])
print(np.sqrt(values))   # [2. 3. 4. 5.]
```

---

### 4.2 Operators Are Secretly Ufuncs Too

The plus and star operators you already use every day are not special syntax tricks that live outside the ufunc system they are simply a friendlier way of writing a ufunc call. When Python sees a + b for two NumPy arrays it calls the array's own `__add__` method that turns straight around and dispatches to np.add underneath. Writing a + b and writing `np.add(a, b)` produce exactly the same result through exactly the same compiled code path.

```python
a = np.array([1, 2, 3])
b = np.array([10, 20, 30])

print(a + b)          # [11 22 33]
print(np.add(a, b))   # [11 22 33]
print(np.array_equal(a + b, np.add(a, b)))   # True
```

![Operators Are Secretly Ufuncs Too](../images/vectorization/1785441971925-925680116.png)

*Writing a plus b is just a friendlier spelling of calling the np.add ufunc directly.*

> **A gotcha worth flagging**
> 
> This equivalence only holds for NumPy arrays. The plus operator between two plain Python lists means something completely different list concatenation not elementwise addition precisely because plain lists have no ufunc machinery backing their operators at all.

---

## 5. When You Still Need An Actual Loop

Vectorization is not magic and it does not cover every situation. Some computations involve genuinely complex branching logic or depend on a running result that carries over from one element to the next or need to reach out to something outside the array entirely like a file or a network call for every single row. None of that fits neatly into a single array expression and pretending otherwise usually produces worse code not faster code. The good news is that np.where and np.select can often rescue you from an explicit loop before you need to write one so it is worth trying those first.

---

### 5.1 np.where: A Vectorized If Else

A huge share of what looks like it needs a loop is really just a simple conditional applied to every element and that is exactly what np.where handles without any looping at all. It takes a condition array a value to use where the condition is true and a value to use where it is false and returns one combined result array.

```python
scores = np.array([55, 82, 91, 40, 67])
labels = np.where(scores >= 60, "pass", "fail")
print(labels)   # ['fail' 'pass' 'pass' 'fail' 'pass']
```

![np.where: A Vectorized If Else](../images/vectorization/1785441971926-703987640.png)

*np.where replaces a huge share of the if else loops people reach for out of habit.*

That one line replaces a loop that would otherwise walk every score run an if statement and append the right label to a growing list. Nothing about the outcome changes only how much code you had to write and how fast it runs.

---

### 5.2 When Even np.where Is Not Enough

Some situations genuinely go past what np.where or a chain of array expressions can express cleanly.

- Several nested conditions with different outcomes for each where np.select is worth trying before a real loop.
- A running value that depends on the result computed for the previous element like a cumulative streak that resets under some rule.
- Logic that calls out to a database an API or the file system separately for every single row.
- Deeply irregular row specific business rules that genuinely differ from row to row in structure not just in values.

The first case is worth a quick example because `np.select` handles several conditions in one call. You give it a list of conditions and a matching list of results and it picks the first condition that is true for each element. Simple running values like a running total are also covered by ufunc helpers such as `np.cumsum`. It is only when the running value follows a rule that changes based on earlier results that you truly need a loop.

```python
scores = np.array([55, 82, 91, 40, 67])
grades = np.select(
    [scores >= 90, scores >= 75, scores >= 60],
    ["A", "B", "C"],
    default="F",
)
print(grades)              # ['F' 'B' 'A' 'F' 'C']

daily_sales = np.array([3, 5, 2, 8])
print(np.cumsum(daily_sales))   # [ 3  8 10 18]
```

In any of those cases writing a plain Python for loop is the honest correct choice. There is no shame in it and forcing an awkward vectorized version onto logic like this usually just produces code that is harder to read and no faster in practice since the real bottleneck in these cases is rarely the loop itself.

---

## 6. The np.vectorize Gotcha

NumPy ships a function literally named np.vectorize and the name causes more confusion than almost anything else in this whole lesson. It sounds like it should turn any plain Python function into a fast ufunc. It does not.

---

### 6.1 What np.vectorize Actually Does

```python
def classify(score):
    if score >= 60:
        return "pass"
    return "fail"

vectorized_classify = np.vectorize(classify)
labels = vectorized_classify(scores)
print(labels)   # ['fail' 'pass' 'pass' 'fail' 'pass']
```

This looks exactly like calling a ufunc and it does return an array. But underneath np.vectorize simply loops over the array in plain Python and calls your ordinary Python function once for every single element then stitches the individual results back together into an array. It changes the syntax you write. It does not change where the actual looping happens.

---

### 6.2 Why It Is Not Actually Fast

> **An important gotcha many beginners get wrong**
> 
> Because of the name it is extremely tempting to assume np.vectorize gives you ufunc level speed. Timing it tells a different story. np.vectorize runs your Python function once per element so it is about as slow as a plain Python loop and often slower because it adds its own overhead on top. On a million scores the np.vectorize version of classify is typically several times slower than a plain list comprehension and close to a hundred times slower than `np.where`.

| Approach | Where the loop actually runs | Typical speed |
|---|---|---|
| Plain Python for loop | In the Python interpreter | Slow |
| np.vectorize | Still in the Python interpreter hidden inside NumPy | Slow about the same as a loop |
| A true ufunc or array expression | In compiled C | Fast |

![Why It Is Not Actually Fast](../images/vectorization/1785441971926-191699197.png)

*The name is misleading. np.vectorize only changes how the loop looks not where it actually runs.*

That does not make np.vectorize useless. It can still be handy for its broadcasting convenience or for quickly wiring an arbitrary Python function across an array during exploration. Just do not reach for it expecting a performance win because that win is exactly what it fails to deliver.

---

## 7. Worked Example: Rewriting A Feature Computation

Say you have a dataset of orders each with a price and a discount percentage and you need to compute a discount_amount feature capped so no single discount ever exceeds a fixed maximum. This is a small realistic feature engineering task and it is a good one to actually rewrite end to end.

---

### 7.1 The Naive Loop Version

```python
prices = [120.0, 45.0, 300.0, 80.0, 500.0]
discount_pct = [0.10, 0.05, 0.20, 0.15, 0.30]
max_discount = 40.0

discounts = []
for i in range(len(prices)):
    price = prices[i]
    pct = discount_pct[i]
    amount = price * pct
    if amount > max_discount:
        amount = max_discount
    discounts.append(amount)

print(discounts)   # [12.0, 2.25, 40.0, 12.0, 40.0]
```

![The Naive Loop Version](../images/vectorization/1785441971927-752568754.png)

*The loop version reads fine but it pays interpreter overhead on every single row.*

This works correctly. On a small list of five orders the speed difference will not matter to anyone. The moment this dataset grows to hundreds of thousands or millions of orders that is a completely normal size for real feature engineering this loop becomes a genuine bottleneck.

---

### 7.2 The Vectorized Rewrite

```python
prices = np.array([120.0, 45.0, 300.0, 80.0, 500.0])
discount_pct = np.array([0.10, 0.05, 0.20, 0.15, 0.30])
max_discount = 40.0

raw_discount = prices * discount_pct
discounts = np.minimum(raw_discount, max_discount)

print(discounts)   # [12.    2.25 40.   12.   40.  ]
```

Every piece of the loop maps to something specific here. The multiplication that used to happen inside the loop body becomes one array multiplication prices times discount_pct computed for every order in a single call. The if statement that capped the amount becomes np.minimum a ufunc that elementwise compares each value against max_discount and keeps whichever is smaller. The append that grew the result list disappears entirely because the array is produced whole in one motion rather than built up piece by piece.

| Loop construct | Vectorized equivalent |
|---|---|
| for i in range over the rows | One array expression covering every row at once |
| price times pct inside the loop body | prices * discount_pct one multiplication ufunc call |
| if amount is greater than max_discount clip it | np.minimum(raw_discount, max_discount) |
| discounts.append(amount) growing a list | The array is created directly nothing to append to |

![The Vectorized Rewrite](../images/vectorization/1785441971927-47986864.png)

*The rewritten version produces the whole feature column in one motion instead of one row at a time.*

> **The speedup here is real not cosmetic**
> 
> On a dataset of a few million orders this rewrite is not a stylistic preference it is the difference between a feature pipeline that finishes in under a second and one that visibly hangs for a noticeable stretch of time.

---

## 8. Choosing The Right Tool

![Choosing The Right Tool](../images/vectorization/1785441971927-489907705.png)

*A quick mental checklist for picking between a ufunc np.where a real loop or np.vectorize.*

---

### 8.1 A Quick Decision Guide

1. First try to express the computation as a single array expression using arithmetic operators or ufuncs.
2. If the logic is a simple condition try np.where or np.select for several conditions before reaching for a loop.
3. If the logic is genuinely stateful sequential or depends on external calls per row write a real Python for loop and do not feel bad about it.
4. Only reach for np.vectorize for its convenient broadcasting syntax during quick exploration never as a performance strategy.

---

### 8.2 Key Takeaways

- Vectorization means expressing a computation as one array operation instead of an explicit Python for loop.
- It is fast because it avoids per-element interpreter overhead and can take advantage of SIMD CPU instructions.
- Measuring with `time.perf_counter()` on real code instead of trusting the claim shows speedups of roughly ten to a hundred times on typical numeric work.
- Ufuncs are NumPy's family of compiled elementwise functions and everyday operators like plus and star are themselves ufuncs under the hood.
- np.where and np.select cover most conditional logic without a loop but genuinely complex or stateful logic still needs a real loop.
- np.vectorize changes the syntax of a loop not its speed so never reach for it expecting a performance win.

> **Where this goes next**
> 
> The next lesson Mathematical Operations builds directly on the ufunc idea introduced here walking through the full family of elementwise arithmetic math and comparison functions you will use constantly in real ML/AI feature work.

