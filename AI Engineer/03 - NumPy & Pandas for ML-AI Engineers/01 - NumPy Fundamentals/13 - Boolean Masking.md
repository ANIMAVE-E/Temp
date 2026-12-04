# Boolean Masking

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/boolean-masking

Picture a spreadsheet of exam scores and someone asks you to pull out every score above 60. You would not scan the list one number at a time and manually copy out the ones that qualify. You would ask one single question is this greater than 60 against every row at once and keep only the rows where the answer was yes. That question and answer step run against a whole array in one shot is exactly what boolean masking is.

![Boolean Masking](../images/boolean-masking/1785441972721-869157839.png)

*This is the entire idea of boolean masking in one picture.*

---

## 1. Introduction

This lesson is about filtering NumPy arrays by condition instead of by position. You already know how to grab element three or a slice from index one to four or even skip axes with ellipsis. All of that is basic indexing and it works off position off where a value physically sits in the array. Boolean masking works differently. It works off a condition off what a value actually is and it hands back only the elements that pass.

Two lessons sit right next to this one so it is worth being precise about what belongs where. Fancy indexing which is the very next lesson also skips plain positional indexing but it works by handing NumPy a list of exact integer positions you already know you want like index 0 4 and 7. Boolean masking never asks you to know positions ahead of time. It asks for a condition and NumPy works out which positions qualify for you.

---

## 2. Comparison Operators Produce a Boolean Array

Start with the piece that makes everything else in this lesson possible. Run a comparison operator greater than less than equals on a NumPy array and you do not get back a single True or False. You get back a brand new array of the exact same shape holding a True or False at every single position one answer per element.

```python
import numpy as np

scores = np.array([55, 82, 91, 40, 67])
result = scores > 60
print(result)          # [False  True  True False  True]
print(result.shape)     # (5,), same shape as scores
```

![Comparison Operators Produce a Boolean Array](../images/boolean-masking/1785441972722-676736884.png)

*A comparison on an array never gives you one answer. It gives you one answer per element.*

---

### 2.1 Every Position Gets Checked Independently

Nothing about position two affects the answer at position zero. NumPy walks the array and checks each number against the threshold entirely on its own the same way it handles addition or multiplication elementwise. The 60 on the right side of the comparison gets broadcast across every position so every element gets compared against the same threshold and the outcome for each one depends only on that single number.

```python
print(scores < 50)     # [False False False  True False]
print(scores == 82)    # [False  True False False False]
print(scores != 82)    # [ True False  True  True  True]
```

---

### 2.2 The Boolean Array Keeps the Original Shape

This holds no matter how many dimensions the original array has. Compare a 2D array against a threshold and you get back a 2D boolean array of the identical shape with True or False sitting in the same grid position as the value it came from.

```python
grid = np.array([[3, 12, 7], [15, 2, 9]])
mask = grid > 8
print(mask)
# [[False  True False]
#  [ True False  True]]
print(mask.shape)   # (2, 3), same as grid
```

![The Boolean Array Keeps the Original Shape](../images/boolean-masking/1785441972723-264776372.png)

*Shape is always preserved by a comparison whether the array is 1D 2D or deeper.*

---

## 3. Using a Boolean Array as an Index

A boolean array on its own is useful for inspection but its real power shows up the moment you drop it back inside the square brackets of the original array. Do that and NumPy pulls out only the elements sitting at every True position and drops everything sitting at a False position.

```python
scores = np.array([55, 82, 91, 40, 67])
mask = scores > 60
print(scores[mask])            # [82 91 67]
print(scores[scores > 60])      # [82 91 67], the same thing written inline
```

![Using a Boolean Array as an Index](../images/boolean-masking/1785441972724-365862691.png)

*Drop the boolean array back into the brackets and only the True positions survive.*

---

### 3.1 The Result Is Always Flat

Here is the part that catches people off guard the first time they mask a multi dimensional array. It does not matter whether the original array is 2D 3D or has ten axes. The moment you index with a boolean mask the result collapses into a single flat 1D array. Only the matching values survive and they get lined up one after another in reading order row by row.

```python
grid = np.array([[3, 12, 7], [15, 2, 9]])
print(grid[grid > 8])           # [12 15  9], flat, not 2D
print(grid[grid > 8].shape)      # (3,), one dimension no matter what
```

![The Result Is Always Flat](../images/boolean-masking/1785441972725-441599779.png)

*A 2D array in a flat 1D array out every single time you mask with a boolean array.*

---

### 3.2 The Result Is Always a Copy Never a View

The indexing and slicing lesson showed that a basic slice gives you a view and here is the other side of that story. A basic slice like `arr[1:4]` hands you a view that shares memory with the original array. A boolean mask never does that. `arr[mask]` always builds a brand new independent array copying the matching values out of the original into fresh memory.

```python
original = np.array([10, -5, 20, -8, 30])
positive_values = original[original > 0]
positive_values[0] = 999

print(positive_values)   # [999  20  30]
print(original)          # [10 -5 20 -8 30], completely untouched
```

![The Result Is Always a Copy Never a View](../images/boolean-masking/1785441972725-754910222.png)

*Same square brackets two completely different outcomes underneath.*

> **Same brackets different rules**
> 
> It is genuinely surprising that arr[1:4] and arr[arr > 0] look almost identical to write yet one shares memory with the original and the other never does. When you are chasing down a stray mutation checking whether the indexing you used was basic or boolean is one of the first things worth ruling out.

| Indexing style | Example | Returns a |
|---|---|---|
| Basic slice | arr[1:4] | View |
| Boolean mask | arr[arr > 0] | Copy |
| Fancy indexing | arr[[0, 2, 4]] | Copy |

---

### 3.3 Counting and Checking With a Mask

Very often you do not want the matching values at all. You want to know how many matched or whether any matched. Because True counts as 1 and False counts as 0 the aggregation functions from the previous lesson work directly on a boolean array. `mask.sum()` counts the True values and `mask.mean()` gives the fraction that are True. `np.any` and `np.all` answer whether at least one or every element passed.

```python
scores = np.array([55, 82, 91, 40, 67, 95])

print((scores > 60).sum())    # 4, how many scores passed
print((scores > 60).mean())   # 0.6666666666666666, the fraction that passed
print(np.any(scores > 90))    # True, at least one score is above 90
print(np.all(scores > 30))    # True, every score is above 30

# the same trick is how classification accuracy is computed
predictions = np.array([1, 0, 2, 1, 1])
labels      = np.array([1, 0, 1, 1, 2])
print((predictions == labels).mean())   # 0.6, three of five correct
```

That last line is worth remembering. Comparing predicted labels against true labels gives a boolean array and its mean is the accuracy. You will write exactly this line in almost every model evaluation script.

---

## 4. Combining Multiple Conditions

Real filtering rarely comes down to one single condition. You usually want elements that satisfy two or three conditions at once like a score above 60 and below 90 or a customer who is a certain age and above a certain income. NumPy handles this with the bitwise operators applied directly between two boolean arrays: the ampersand `&` means and the pipe `|` means or.

```python
scores = np.array([55, 82, 91, 40, 67, 95])
mask = (scores > 60) & (scores < 90)
print(mask)             # [False  True False False  True False]
print(scores[mask])     # [82 67]

either = (scores < 50) | (scores > 90)   # below 50 OR above 90
print(scores[either])   # [91 40 95]
```

![Combining Multiple Conditions](../images/boolean-masking/1785441972726-588355082.png)

*The ampersand combines two masks position by position keeping only where both were True.*

---

### 4.1 Parentheses Are Not Optional

Python evaluates the ampersand at a higher precedence than comparison operators like greater than and less than. That is the opposite of what your instinct expects. Skip the parentheses around each comparison and Python applies the ampersand directly between 60 and scores before the comparisons run. The expression then becomes a chained comparison `scores > (60 & scores) < 90` and Python tries to combine the two halves with a hidden and which fails on arrays.

```python
# scores > 60 & scores < 90
# ValueError: The truth value of an array with more than one element is ambiguous. Use a.any() or a.all()
# the ampersand grabs 60 & scores first, then the chained comparison needs a single True or False
```

```python
mask = (scores > 60) & (scores < 90)   # correct, each comparison finishes before combining
```

> **Wrap every comparison in its own parentheses**
> 
> Make this a reflex any time you combine conditions on arrays. Every comparison that feeds into an ampersand or a pipe needs its own set of parentheses no exceptions because operator precedence in Python will otherwise combine the wrong things first.

---

### 4.2 Why Python's and / or Fail on Arrays

It is tempting to reach for Python's own and and or keywords instead of the ampersand and the pipe especially since those keywords work everywhere else in Python. On arrays both keywords fail and understanding why makes the whole topic click. and and or are not operators tied to a method NumPy can override. They work by calling Python's built in bool function on the whole object to decide which branch to take. Calling bool on an array with more than one element is ambiguous. NumPy has no way to collapse many True and False values down into the single answer that and and or demand so it raises an error instead of guessing.

```python
# mask = (scores > 60) and (scores < 90)
# ValueError: The truth value of an array with more than one element is ambiguous. Use a.any() or a.all()
```

![Why Python's and / or Fail on Arrays](../images/boolean-masking/1785441972726-267957339.png)

*Python's and and or force a single True or False out of a whole array and that is exactly what breaks.*

> **Why the ampersand and pipe do work**
> 
> The ampersand and the pipe are genuine operators in Python tied to methods NumPy overrides so NumPy gets full control over what they do between two arrays. It defines them to run elementwise comparing position by position and returning a full boolean array exactly what and and or cannot do.

---

### 4.3 Negating a Mask With the Tilde Operator

Flip every True to False and every False to True with the tilde operator. This is the boolean array equivalent of Python's not keyword and it is handy whenever it is easier to describe what you want to exclude rather than what you want to keep.

```python
scores = np.array([55, 82, 91, 40, 67, 95])
mask = scores > 60
print(mask)              # [False  True  True False  True  True]
print(~mask)              # [ True False False  True False False]
print(scores[~mask])       # [55 40]
```

---

## 5. Assigning Values Conditionally With a Mask

So far every mask has been used to read values out of an array. Masks are just as useful for writing values into an array and this is one of the most common patterns for cleaning up data. Put a mask on the left side of an assignment and NumPy sets every matching position to whatever value you assign leaving every non matching position exactly as it was.

```python
readings = np.array([10, -3, 25, -8, 14, -1])
readings[readings < 0] = 0
print(readings)   # [10  0 25  0 14  0]
```

![Assigning Values Conditionally With a Mask](../images/boolean-masking/1785441972726-450489119.png)

*A single line finds every negative value and zeroes it out wherever it happens to sit.*

---

### 5.1 Mask Assignment Mutates the Original Array

This is worth calling out directly because it seems to contradict everything from section three. Reading with a mask arr[mask] always hands you a brand new copy. Writing with a mask arr[mask] = value never makes a copy at all. It reaches directly into the original array's memory and overwrites the matching positions in place. The square brackets look the same but reading through them and writing through them are two entirely different operations under the hood.

```python
original = np.array([5, -2, 8, -1, 3])
original[original < 0] = 0
print(original)   # [5 0 8 0 3], the original array itself changed, not a copy of it
```

> **No copy involved this time**
> 
> Reassigning with a mask does not build an intermediate array anywhere. It is the exact same trick as `arr[3] = 99` for a single position just applied to every position the mask marks as True at once. If you wanted the original left untouched you would need to call `.copy()` first and assign into the copy. That is the same rule that applies to any in place mutation in NumPy.

---

## 6. np.where: A Vectorized Ternary

Sometimes mutating the original array is exactly wrong. You want a brand new array back and the original left alone. That is the job of np.where. It behaves like a vectorized version of the ternary expression you already know from plain Python `value if condition else other_value` except it runs across an entire array in one shot instead of one value at a time.

```python
readings = np.array([10, -3, 25, -8, 14, -1])
cleaned = np.where(readings < 0, 0, readings)
print(cleaned)     # [10  0 25  0 14  0]
print(readings)     # [10 -3 25 -8 14 -1], completely unchanged
```

![np.where: A Vectorized Ternary](../images/boolean-masking/1785441973282-921837313.png)

*np.where picks elementwise between two choices and always hands back a new array.*

---

### 6.1 Feeding np.where Two Full Arrays

The second and third arguments to np.where do not have to be plain scalars like 0. They can be entire arrays the same shape as the condition and np.where will pick elementwise from one or the other depending on whether the condition was True or False at that position.

```python
plan_a = np.array([100, 250, 80, 400])
plan_b = np.array([120, 200, 90, 380])
cheapest = np.where(plan_a < plan_b, plan_a, plan_b)
print(cheapest)   # [100 200  80 380]
```

---

### 6.2 Mask Assignment Versus np.where

Both tools solve overlapping problems and picking between them comes down to one question: do you want to change the array you already have or do you want a new array while leaving the original untouched?

| Situation | Tool | What happens to the original |
|---|---|---|
| You want to overwrite matching values directly | Mask assignment arr[mask] = value | Mutated in place |
| You need the original preserved untouched | np.where | Untouched a brand new array is returned |
| You need to choose between two full arrays elementwise | np.where | Untouched a brand new array is returned |

![Mask Assignment Versus np.where](../images/boolean-masking/1785441973284-783174195.png)

*One question decides it: change what you have or keep it and build something new.*

---

## 7. Worked Example: Cleaning a Small Sensor Dataset

Put everything from this lesson to work on a problem that shows up constantly in real data pipelines. Imagine a temperature sensor that logs a reading every hour. Whenever the sensor fails to get a reading it logs a sentinel value of negative 999 instead of leaving a gap. Every so often an electrical glitch also produces a wild spike far outside anything physically possible for the room the sensor sits in.

```python
import numpy as np

temps = np.array([21.5, 22.0, -999, 21.8, 145.0, 20.9, -999, 22.4, 21.1, -60.0])
print(temps)
# [  21.5   22.  -999.    21.8  145.    20.9 -999.    22.4   21.1  -60. ]
```

---

### 7.1 Replacing Sentinel Values

The sentinel value negative 999 is not a real temperature. It is a signal meaning no reading at all and it needs to disappear before any statistics get computed on this data otherwise it would drag the average down dramatically. A boolean mask finds every sentinel position in one line and mask assignment swaps them out for something sane here the value np.nan NumPy's built in stand in for missing data. This works because temps is a float array. An integer array cannot hold NaN so assigning np.nan into one raises a ValueError.

```python
temps[temps == -999] = np.nan
print(temps)
# [ 21.5  22.    nan  21.8 145.   20.9   nan  22.4  21.1 -60. ]
```

![Replacing Sentinel Values](../images/boolean-masking/1785441973284-217908988.png)

*One mask one assignment and every sentinel value is gone from the dataset.*

---

### 7.2 Clipping Outliers

Two values left in this data are still not believable readings for an indoor room 145 degrees and negative 60 degrees. Rather than throwing those readings away entirely a common cleanup step is clipping pulling any value outside a reasonable range back to the nearest edge of that range instead of deleting it. A mask combined with the conditions from earlier finds exactly which values fall outside the bounds.

```python
lower, upper = 0.0, 40.0
temps[temps > upper] = upper
temps[temps < lower] = lower
print(temps)
# [21.5 22.   nan 21.8 40.  20.9  nan 22.4 21.1  0. ]
```

NumPy also ships a dedicated shortcut for exactly this pattern np.clip that handles both bounds in a single call instead of two separate mask assignments.

```python
sample = np.array([21.5, 145.0, -60.0, 22.4])
print(np.clip(sample, 0.0, 40.0))   # [21.5 40.   0.  22.4]
```

![Clipping Outliers](../images/boolean-masking/1785441973285-969218377.png)

*Instead of deleting the outlier the mask pulls it back to a believable edge value.*

---

### 7.3 Putting It All Together

Here is the full cleaning pipeline end to end from raw sensor dump to something safe to average in a handful of lines every one of them a boolean mask doing exactly one job.

```python
import numpy as np

raw = np.array([21.5, 22.0, -999, 21.8, 145.0, 20.9, -999, 22.4, 21.1, -60.0])

cleaned = raw.copy()
cleaned[cleaned == -999] = np.nan
cleaned[cleaned > 40.0] = 40.0
cleaned[cleaned < 0.0] = 0.0

print(cleaned)
# [21.5 22.   nan 21.8 40.  20.9  nan 22.4 21.1  0. ]
print(np.nanmean(cleaned))   # 21.2125, average ignoring the missing readings
```

Notice that the comparisons against NaN quietly return False so the two clipping lines never touch the missing readings. Also notice the trade off in clipping. The 145 and negative 60 readings were electrical glitches and clipping turned them into 40 and 0 which still pull the average around. When a value is physically impossible rather than just extreme many pipelines mark it as NaN with the same mask pattern `cleaned[(cleaned > 40) | (cleaned < 0)] = np.nan` and keep clipping for values that are rare but real.

---

## 8. Recap

A comparison operator on an array never returns one answer. It returns a whole boolean array of the same shape one True or False per position. Drop that boolean array back into the square brackets of the original array and NumPy pulls out only the matching elements always as a flat 1D copy never a view no matter what shape the original array had.

Combine conditions with the ampersand and the pipe never with Python's own and and or since those keywords demand a single True or False and an array cannot give them one. Assigning through a mask arr[mask] = value mutates the original array directly while np.where builds a brand new array and leaves the original alone. Both are core tools for cleaning real data exactly as the sensor example showed.

- A comparison operator on an array produces a boolean array of the same shape not one answer.
- arr[mask] pulls out matching elements as a flat 1D copy regardless of the original shape.
- Combine conditions with the ampersand and the pipe wrapping every comparison in parentheses.
- mask.sum() counts matches and mask.mean() gives the fraction that matched which is exactly how accuracy is computed.
- Python's and and or fail on arrays because they demand one single True or False.
- arr[mask] = value mutates the original array in place unlike reading with a mask.
- np.where acts like a vectorized ternary and always returns a brand new array.
- Sentinel values and outliers are both cleaned with the same boolean mask pattern.

