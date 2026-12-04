# Aggregation Functions

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/aggregation-functions

Say you have a spreadsheet of a thousand sales numbers and someone asks you for the total or the biggest single sale or which row that biggest sale actually came from. You are not looking for every single number anymore you are looking for one honest summary pulled out of the pile. That squeezing of many numbers down into fewer numbers is exactly what aggregation functions do in NumPy and they are some of the most used tools you will ever reach for once you start working with real data.

![Aggregation Functions](../images/aggregation-functions/1785441971928-286996748.png)

*This is the whole idea of aggregation in one picture: numbers go in a summary comes out.*

---

## 1. Introduction

This lesson covers the reduction side of NumPy: np.sum np.min and np.max as the core reducers the axis parameter that controls which direction they collapse np.argmin and np.argmax which hand back a position instead of a value the cumulative functions np.cumsum and np.cumprod and the keepdims parameter that controls whether a squeezed dimension disappears entirely or sticks around as a placeholder of size 1.

One thing this lesson deliberately skips over is mean median and standard deviation. Those are aggregation functions too technically but they were covered in the previous Statistical Operations lesson since they come with their own set of rules around variance and spread. Here the focus stays narrow: sums extremes positions and running totals.

> **Why this matters for ML/AI work**
> 
> You will use np.sum to total up a loss across a batch np.max and np.min to check the range of your data and np.argmax constantly to turn raw classifier scores into an actual predicted label. These are not academic exercises they show up in nearly every training loop and evaluation script you will ever write.

---

## 2. np.sum np.min np.max: The Core Reducers

These three functions are the simplest possible aggregations and once you understand how they behave the rest of this lesson is really just variations on the same theme. np.sum adds every number in an array together. np.min finds the smallest number. np.max finds the largest number. Each one takes a whole array and hands back a single value when you do not tell it anything else.

```python
import numpy as np

scores = np.array([72, 88, 95, 60, 81])

print(np.sum(scores))   # 396, every score added together
print(np.min(scores))   # 60, the lowest score
print(np.max(scores))   # 95, the highest score
```

![np.sum np.min np.max: The Core Reducers](../images/aggregation-functions/1785441972240-292619407.png)

*With no axis specified the whole array collapses into one number.*

Notice that scores itself is a 1-dimensional array with shape `(5,)` and every single one of these calls returns a plain scalar with shape `()`. That is the defining trait of a reduction: dimensions go in and fewer dimensions come out. Sum min and max are also available as array methods directly so `scores.sum()` `scores.min()` and `scores.max()` do exactly the same thing as the function calls above.

---

### 2.1 What Reduction Actually Means

It helps to think of these functions as collapsing a dimension rather than just returning an answer. A 1-D array has one dimension to collapse so with no axis argument it collapses all the way down to a single scalar. A 2-D array has two dimensions so it can collapse in more than one way and that is exactly what the axis parameter controls covered in the next section.

- np.sum adds every value together and returns their total.
- np.min returns the smallest single value found anywhere in the array.
- np.max returns the largest single value found anywhere in the array.
- With no axis given all three collapse an array of any shape down to one plain scalar.

---

## 3. The axis Parameter

Real data is rarely a flat list. It is usually a 2-D table rows and columns and a sum over the whole table often is not what you want. You might want one total per column or one total per row and that is precisely what the axis parameter lets you choose.

```python
M = np.array([
    [1, 2, 3],
    [4, 5, 6],
])
print(M.shape)   # (2, 3), 2 rows, 3 columns
```

Picture axis=0 as pointing down through the rows and axis=1 as pointing across through the columns. Summing along axis=0 collapses the rows together and leaves you with one value per column. Summing along axis=1 collapses the columns together and leaves you with one value per row.

```python
print(M.sum(axis=0))   # [5 7 9], one total per column, shape (3,)
print(M.sum(axis=1))   # [ 6 15], one total per row, shape (2,)
```

![The axis Parameter](../images/aggregation-functions/1785441972242-160725971.png)

*axis is 0 means walk down through the rows collapsing them into a single row of column totals.*

![The axis Parameter](../images/aggregation-functions/1785441972243-259027258.png)

*axis is 1 means walk across through the columns of each row collapsing them into one total per row.*

> **The direction is the opposite of what feels natural at first**
> 
> axis=0 does not mean summing row 0. It means summing along the row axis which slides down through every row and leaves the columns standing. Most people get this backwards the first few times. If you are ever unsure just check the shape of the result: summing a `(2, 3)` matrix along axis=0 gives shape `(3,)` with one number per column and along axis=1 gives shape `(2,)` with one number per row.

| Call | What collapses | Result shape for a 2 by 3 array |
|---|---|---|
| M.sum() | Both dimensions | () a single scalar |
| M.sum(axis=0) | The row axis top to bottom | (3,) one value per column |
| M.sum(axis=1) | The column axis left to right | (2,) one value per row |

---

### 3.1 Min and Max Along an Axis

np.min and np.max accept the exact same axis argument and they behave the exact same way as sum does. axis=0 gives you the minimum or maximum found in each column and axis=1 gives you the minimum or maximum found in each row.

```python
print(M.min(axis=0))   # [1 2 3], smallest value in each column
print(M.max(axis=0))   # [4 5 6], largest value in each column
print(M.min(axis=1))   # [1 4], smallest value in each row
print(M.max(axis=1))   # [3 6], largest value in each row
```

![Min and Max Along an Axis](../images/aggregation-functions/1785441972243-15843562.png)

*Min and max are the same idea as sum just answering a different question about the collapsed values.*

This is exactly how you would check the range of every feature column in a dataset before training a model running min and max with axis=0 across your whole feature matrix in one line each no loop required.

---

## 4. argmin and argmax: Finding the Position Not the Value

np.min tells you the smallest value in an array. np.argmin tells you where that smallest value lives the index it sits at not the value itself. np.argmax does the same job for the largest value. This sounds like a small difference but it turns out to be one of the most useful operations in all of applied machine learning.

```python
values = np.array([3, 7, 2, 9, 5])

print(np.max(values))      # 9, the value itself
print(np.argmax(values))   # 3, the index where 9 lives

print(np.min(values))      # 2, the value itself
print(np.argmin(values))   # 2, the index where 2 lives
```

![argmin and argmax: Finding the Position Not the Value](../images/aggregation-functions/1785441972244-29670984.png)

*np.max hands back a value; np.argmax hands back a position. They are answering two genuinely different questions.*

> **Ties go to the first match**
> 
> If the maximum or minimum value shows up more than once in the array argmax and argmin always return the index of the first occurrence reading left to right and silently ignore every later tie. That is worth remembering if your data ever has duplicate extreme values.

---

### 4.1 Predicting a Class from Classifier Scores

Here is exactly where argmax earns its keep in real ML code. A classifier does not output a class label directly it outputs a score or a probability for every possible class. Turning that list of scores into an actual predicted label is a single call to argmax.

```python
class_names = ["cat", "dog", "rabbit"]

# one prediction for a single image: scores for cat, dog, rabbit
scores = np.array([0.10, 0.70, 0.20])
predicted_index = np.argmax(scores)
print(predicted_index)              # 1
print(class_names[predicted_index])  # dog
```

![Predicting a Class from Classifier Scores](../images/aggregation-functions/1785441972245-343683640.png)

*The single most common real world use of argmax: turning raw scores into the actual predicted class.*

Real models do not predict one example at a time they predict a whole batch at once and the scores come back as a 2-D array one row per example one column per class. Passing axis=1 tells argmax to find the highest scoring class within each row giving you back one predicted class index per example in a single call.

```python
# a batch of 4 predictions, 3 classes each: cat, dog, rabbit
batch_scores = np.array([
    [0.10, 0.70, 0.20],
    [0.05, 0.15, 0.80],
    [0.60, 0.30, 0.10],
    [0.33, 0.34, 0.33],
])

predicted = np.argmax(batch_scores, axis=1)
print(predicted)   # [1 2 0 1]

labels = [class_names[i] for i in predicted]
print(labels)   # ['dog', 'rabbit', 'cat', 'dog']
```

That last row is a genuinely close call 0.33 0.34 and 0.33 are nearly tied and argmax still commits to a single answer index 1 since it is the largest by however small a margin. argmax never expresses uncertainty on its own it always returns exactly one index so if the confidence of a prediction matters to you you need to look at the actual score values too not just the winning index.

---

## 5. Cumulative Functions: cumsum and cumprod

Every aggregation so far has collapsed an array down to fewer numbers. Cumulative functions do something different: they keep every position in the array but replace each one with a running result computed from everything that came before it including itself. np.cumsum computes a running total and np.cumprod computes a running product.

```python
daily_sales = np.array([10, 20, 30, 40])
running_total = np.cumsum(daily_sales)
print(running_total)   # [ 10  30  60 100]
```

![Cumulative Functions: cumsum and cumprod](../images/aggregation-functions/1785441972246-872289963.png)

*Each output position is the sum of everything up to and including that point nothing is dropped.*

Look at the shape carefully: daily_sales has shape `(4,)` and running_total also has shape `(4,)`. Cumulative functions never shrink the array the way sum min and max do. They just replace each value with a running answer so the output always matches the input in shape. Like the reducers they also accept axis: `np.cumsum(M, axis=0)` runs down each column and `np.cumsum(M, axis=1)` runs across each row.

This running total pattern shows up constantly. A bank balance after each transaction is a cumulative sum. Total distance covered after each leg of a trip is a cumulative sum. And turning a list of discrete probabilities (a probability mass function) into a cumulative distribution function is the same running total. Each entry of the result is the probability that the outcome falls at or below that position.

```python
probabilities = np.array([0.10, 0.25, 0.40, 0.15, 0.10])
cumulative_distribution = np.cumsum(probabilities)
print(cumulative_distribution)   # [0.1  0.35 0.75 0.9  1.  ]
```

> **A quick sanity check for a proper cumulative distribution**
> 
> If your probabilities genuinely add up to 1 across the whole array the very last value of np.cumsum will also land on 1 since that final position is the running total of everything. Because of floating point rounding it can come out as 0.9999999999999999 instead of exactly 1 so compare with `np.isclose(cdf[-1], 1.0)` rather than `==`. If it is clearly off your original probabilities were not properly normalized to begin with.

---

### 5.1 cumprod and a Running Product

np.cumprod is the exact same idea as cumsum except each step multiplies instead of adds. It is the natural tool anytime a quantity compounds on itself rather than accumulating on top of itself like year over year growth or the combined probability of several independent events all happening in sequence.

```python
growth_factors = np.array([1.10, 1.20, 1.05])
cumulative_growth = np.cumprod(growth_factors)
print(cumulative_growth)   # [1.1   1.32  1.386]
```

![cumprod and a Running Product](../images/aggregation-functions/1785441972246-318907004.png)

*Each output position multiplies together every factor seen so far exactly like compounding interest.*

Reading that result directly: after the first period the value grew by 10 percent landing at 1.10 times the original. After the second period it grew another 20 percent on top of that landing at 1.32 times the original. After the third period another 5 percent brings it to 1.386 times the original. Each entry already includes every earlier multiplication that is exactly what makes it cumulative rather than just a plain elementwise product.

---

## 6. keepdims: Keeping the Reduced Dimension Alive

By default when np.sum np.min or np.max collapses a dimension that dimension disappears from the result entirely. Passing keepdims=True changes that behavior: the dimension stays in the shape just shrunk down to size 1 instead of being removed altogether.

```python
M = np.array([
    [4, 8, 6, 2],
    [1, 9, 3, 7],
    [5, 5, 5, 5],
])

row_max = M.max(axis=1)
print(row_max)          # [8 9 5]
print(row_max.shape)    # (3,) , the column dimension is gone entirely

row_max_kept = M.max(axis=1, keepdims=True)
print(row_max_kept)
# [[8]
#  [9]
#  [5]]
print(row_max_kept.shape)   # (3, 1) , the column dimension survives as size 1
```

![keepdims: Keeping the Reduced Dimension Alive](../images/aggregation-functions/1785441972246-191585869.png)

*By default the collapsed dimension is dropped from the shape completely.*

![keepdims: Keeping the Reduced Dimension Alive](../images/aggregation-functions/1785441972247-644171449.png)

*With keepdims True the same numbers come back but the shape still remembers there used to be a dimension there.*

> **Same numbers different shape**
> 
> row_max and row_max_kept hold the exact same three numbers 8 9 and 5. The only difference is shape `(3,)` versus `(3, 1)`. That difference sounds cosmetic until you try to use the result together with the original array. That is exactly the next section.

---

### 6.1 Broadcasting an Aggregate Back Against the Original Array

This is the entire reason keepdims exists. Once you compute an aggregate like a per row maximum a very common next step is to use that aggregate against the original array again for example to normalize every row by its own maximum value. That only lines up correctly if the shapes are compatible for broadcasting and dropping the reduced dimension usually breaks that.

```python
M = np.array([
    [4, 8, 6, 2],
    [1, 9, 3, 7],
    [5, 5, 5, 5],
])

row_max_kept = M.max(axis=1, keepdims=True)   # shape (3, 1)
normalized = M / row_max_kept
print(normalized)
# [[0.5        1.         0.75       0.25      ]
#  [0.11111111 1.         0.33333333 0.77777778]
#  [1.         1.         1.         1.        ]]
```

![Broadcasting an Aggregate Back Against the Original Array](../images/aggregation-functions/1785441972720-110284512.png)

*The size 1 dimension from keepdims is exactly what lets NumPy stretch the per row max back across every column of that row.*

Every row above now has its own maximum value scaled to exactly 1 with the rest of that row scaled proportionally. This works because a shape `(3, 1)` array broadcasts cleanly against a shape `(3, 4)` array. NumPy stretches the single column across all four columns automatically. Now try the same division with row_max which has shape `(3,)`. A 1-D shape lines up against the last axis (the columns) not the rows so the result depends on the shape of M.

```python
row_max = M.max(axis=1)   # shape (3,), no keepdims
try:
    M / row_max
except ValueError as e:
    print("ValueError:", e)
# ValueError: operands could not be broadcast together with shapes (3,4) (3,)

# the worse case: a square matrix, where the wrong shape still "works"
S = np.array([
    [2, 4, 6],
    [1, 1, 1],
    [3, 6, 9],
])
print(S / S.max(axis=1))                  # silently divides each COLUMN by a row max
# [[0.33333333 4.         0.66666667]
#  [0.16666667 1.         0.11111111]
#  [0.5        6.         1.        ]]
print(S / S.max(axis=1, keepdims=True))   # correct: each row divided by its own max
# [[0.33333333 0.66666667 1.        ]
#  [1.         1.         1.        ]
#  [0.33333333 0.66666667 1.        ]]
```

With a 3 by 4 matrix you at least get a loud error. With a square matrix there is no error at all and you get values like 4 and 6 that should be impossible after dividing a row by its own maximum. The full mechanics of how shapes are matched up during broadcasting were covered in the Broadcasting lesson. keepdims is the piece that makes an aggregated result broadcastable back against its source in the first place.

---

## 7. Common Mistakes

- Confusing axis=0 with summing row 0. axis=0 means collapsing down through every row producing one value per column not one value for a single row.
- Reaching for np.max when you actually need the position of the maximum. If you need to know where the biggest value is not just what it is you want np.argmax instead.
- Assuming argmax reports confidence. It only ever returns the winning index even when the top two scores are nearly tied so a close call and a landslide look identical from argmax alone.
- Dropping keepdims and then being confused why dividing an array by its own row max throws a shape error or produces obviously wrong numbers.
- Mixing up np.cumsum with np.sum. Cumsum keeps every position and returns a running total the same shape as the input; sum collapses the array down to fewer numbers entirely.
- Forgetting about NaN. A single NaN makes np.sum np.min and np.max return nan for the whole array or axis. Use np.nansum np.nanmin np.nanmax and np.nanargmax when your data may contain missing values: np.nansum(np.array([3.0, np.nan, 5.0])) gives 8.0.

---

## 8. Key Takeaway

np.sum np.min and np.max collapse an array down to fewer numbers a single scalar with no axis given or one value per row or per column once you pick an axis. np.argmin and np.argmax answer a different question entirely handing back the index of the extreme value rather than the value itself that is exactly how a classifier turns raw scores into a predicted label. np.cumsum and np.cumprod never shrink the array they replace every position with a running total or running product built from everything before it.

keepdims is the small parameter with an outsized effect: it decides whether a reduced dimension vanishes or survives as size 1. That survival is exactly what lets you broadcast an aggregated result like a per row maximum back against the array it came from. Mean median and standard deviation from the previous Statistical Operations lesson follow the same axis and keepdims rules as everything here. Next up is Boolean Masking where you stop summarizing arrays and start filtering them by condition.

