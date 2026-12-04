# Statistical Operations

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/statistical-operations

## 1. Introduction

Say you track your daily commute time for a month. At the end of it you probably do not want to stare at thirty individual numbers. You want one number that tells you "on average it takes 34 minutes" and maybe another that tells you "but some days it swings wildly other days it is dead consistent." That is exactly what statistics is for: turning a pile of numbers into a small handful of numbers you can actually reason about.

NumPy ships every one of these summary tools built in and they run fast on arrays of any size whether that is thirty commute times or thirty million rows of sensor data. This lesson covers the ones you will use constantly as an ML or AI engineer: **mean** **median** **standard deviation** and **variance** for describing a batch of numbers the **axis parameter** for controlling which direction you summarize across (this one trips up almost everyone at first so we will slow down for it) **percentiles and quantiles** for understanding the shape of a distribution and clipping outliers a quick preview of **correlation and covariance** the **ddof** parameter that is a classic interview gotcha and finally a real worked example computing per-feature statistics across a batch that is a preprocessing step you will use in almost every ML pipeline you ever write.

---

## 2. Core Descriptive Statistics

Four functions do almost all of the heavy lifting when you need to describe a batch of numbers: `np.mean` `np.median` `np.std` and `np.var`. Each one answers a slightly different question about the same pile of data.

![Core Descriptive Statistics](../images/statistical-operations/1785441732251-183004223.png)

*Three different questions about the same set of numbers.*

---

### 2.1 Mean: The Average

The **mean** is what most people just call the average: add up every value and divide by how many values there are. `np.mean` does exactly that and it works on arrays of any shape.

```python
import numpy as np

commute_times = np.array([32, 30, 45, 28, 31, 60, 29])
print(np.mean(commute_times))   # 36.42857142857143, about 36.4 minutes
```

Notice that one bad day the 60 minute commute pulls the average up to about 36.4 even though most days sit near 30. The mean is sensitive to extreme values like that. That is exactly why the next function exists.

---

### 2.2 Median: The Middle Value

The **median** is the value sitting right in the middle once you sort everything or the average of the two middle values if there is an even count. `np.median` handles the sorting for you.

```python
print(np.median(commute_times))   # 31.0 minutes
```

That 31 minutes is arguably a more honest description of a typical day than the mean was. The one outlier day barely moves the median at all because the median only cares about position not magnitude. When your data has weird outliers like income data or server response times with rare huge spikes the median is usually the more trustworthy summary.

---

### 2.3 Standard Deviation and Variance: How Spread Out Is It

Mean and median both answer "what is a typical value" but neither one tells you how consistent the data is. Two commutes could both average 35 minutes one where every single day is close to 35 and another where days swing between 10 and 60. **Standard deviation** is the standard tool for measuring exactly that spread.

The recipe behind it: for every value find how far it is from the mean square that distance so negatives do not cancel out positives average all those squared distances (that average is the **variance**) and then take the square root to bring the units back to something sensible. Standard deviation is just the square root of variance.

```python
print(np.var(commute_times))    # 120.81632653061224, in minutes squared
print(np.std(commute_times))    # 10.991648035240768, back in minutes
```

> **Why square root matters**
> 
> Variance is measured in squared units minutes squared in this example that is not something you can intuitively picture. Standard deviation undoes that squaring so it comes back in the original units minutes and that is why it is the number people usually quote and plot.

A small standard deviation means the values cluster tightly around the mean. A large one means they are scattered widely. In ML work you will check this constantly on model predictions on gradients during training and on raw features before you feed them into a model.

---

## 3. The Axis Parameter

Every function you just saw also accepts an `axis` argument and this single parameter is where most beginners get genuinely stuck. Real data is almost never a flat list. It is usually a 2D array with rows of samples and columns of features. The axis parameter controls which direction NumPy collapses when it computes a statistic. Getting it backwards silently gives you the wrong numbers without ever throwing an error.

Here is the mental model that actually sticks: **the axis you name is the one that disappears**. If you collapse axis 0 the rows vanish and you get one result per column. If you collapse axis 1 the columns vanish and you get one result per row.

---

### 3.1 No Axis at All: One Number for Everything

If you leave `axis` out entirely NumPy treats the whole array as one flat list of values and gives you a single number back no matter how many rows or columns it started with.

```python
data = np.array([
    [1, 2, 3, 4],
    [5, 6, 7, 8],
    [9, 10, 11, 12],
])
print(data.shape)       # (3, 4), 3 rows, 4 columns

print(np.mean(data))    # 6.5, the average of all 12 numbers
```

![No Axis at All: One Number for Everything](../images/statistical-operations/1785441732251-794405151.png)

*With no axis argument every value in the array counts equally toward one final number.*

---

### 3.2 Axis is 0: Collapsing Down the Columns

Setting `axis=0` tells NumPy to walk down each column collapsing the rows and hand you back one value per column. If your rows are samples and your columns are features this gives you a per-feature statistic across your whole dataset that is exactly what you want most of the time in ML.

```python
print(np.mean(data, axis=0))
# [5. 6. 7. 8.]
# column 1 mean: (1+5+9)/3 = 5
# column 2 mean: (2+6+10)/3 = 6
# and so on
```

![Axis is 0: Collapsing Down the Columns](../images/statistical-operations/1785441732251-572149690.png)

*axis is 0 walks down each column and removes the row dimension one output per column.*

---

### 3.3 Axis is 1: Collapsing Across the Rows

Setting `axis=1` does the opposite: it walks across each row collapsing the columns and hands you back one value per row. If your rows are samples this gives you a per-sample statistic like the average score across all features for a single student or a single training example.

```python
print(np.mean(data, axis=1))
# [ 2.5  6.5 10.5]
# row 1 mean: (1+2+3+4)/4 = 2.5
# row 2 mean: (5+6+7+8)/4 = 6.5
# row 3 mean: (9+10+11+12)/4 = 10.5
```

![Axis is 1: Collapsing Across the Rows](../images/statistical-operations/1785441971446-953941014.png)

*axis is 1 walks across each row and removes the column dimension one output per row.*

---

### 3.4 A Worked Example: Column Means vs Row Means

Picture a small grade book: 3 students 4 quizzes each. Rows are students columns are quizzes.

```python
scores = np.array([
    [80, 90, 70, 85],   # student A
    [60, 65, 75, 70],   # student B
    [95, 88, 92, 91],   # student C
])

# axis 0: mean score per quiz, averaged over all students
print(np.mean(scores, axis=0))
# [78.33333333 81.         79.         82.        ]

# axis 1: mean score per student, averaged over all quizzes
print(np.mean(scores, axis=1))
# [81.25 67.5  91.5 ]
```

If you wanted to know "which quiz was hardest for the class" you would look at axis 0. It that gives you one number per quiz. If you wanted to know "which student is doing best overall" you would look at axis 1. It that gives you one number per student. The shape of the output is the giveaway too: `np.mean(scores, axis=0)` comes back shaped like the columns. `np.mean(scores, axis=1)` comes back shaped like the rows.

![A Worked Example: Column Means vs Row Means](../images/statistical-operations/1785441971448-158358863.png)

*The same array summarized two different directions gives two genuinely different answers.*

> **The confusion almost everyone hits**
> 
> It is tempting to think axis 0 means "summarize the rows" because rows are the first thing you see. It actually means the opposite: axis 0 refers to the row dimension and naming it makes that dimension collapse leaving the columns intact. If your answer comes out the wrong shape that is your signal you picked the wrong axis not that NumPy is buggy.

---

## 4. Population vs Sample: The ddof Parameter

Both `np.std` and `np.var` take an argument called `ddof` short for delta degrees of freedom and it is one of those small details that quietly changes your answer and shows up constantly in interviews.

By default `ddof=0` that means NumPy divides by `N` the plain count of values. This is the correct formula when your data really is the entire population you care about every single commute you will ever take for example. But most of the time in real ML work your data is a **sample** drawn from some larger population and dividing by `N` in that case slightly underestimates the true spread. The fix is `ddof=1` that divides by `N minus 1` instead giving what is called the sample standard deviation.

```python
data = np.array([2, 4, 4, 4, 5, 5, 7, 9])

print(np.std(data))          # 2.0, ddof=0 by default, divides by N
print(np.std(data, ddof=1))  # 2.138089935299395, divides by N minus 1, slightly larger
```

![Population vs Sample: The ddof Parameter](../images/statistical-operations/1785441971449-56227663.png)

*Same data two slightly different formulas depending on whether you have the whole population or just a sample of it.*

| Situation | ddof value | What it divides by |
|---|---|---|
| You truly have every data point in existence | 0 the default | N |
| You have a sample and want to estimate the true population spread | 1 | N minus 1 |
| pandas default behavior for comparison | 1 by default in pandas | N minus 1 |

> **The interview gotcha**
> 
> NumPy defaults to ddof=0 but pandas defaults to ddof=1. If you compute the standard deviation of the same column in both libraries without thinking about it you will get two different numbers and spend twenty confused minutes before remembering this. When it actually matters (small sample sizes especially) pick ddof deliberately instead of trusting the default.

---

## 5. Percentiles and Quantiles

Mean and standard deviation describe a distribution using just two numbers but sometimes you want to know something more specific like "what value marks the bottom 5 percent of my data" or "what is the value at the halfway point." That is what percentiles and quantiles are for.

---

### 5.1 np.percentile and np.quantile

A **percentile** answers "what value is X percent of the way through my sorted data." The 50th percentile is just the median. `np.percentile` takes a percentage from 0 to 100.

```python
scores = np.array([55, 60, 62, 68, 70, 72, 75, 80, 85, 95])

print(np.percentile(scores, 50))   # 71.0, same as the median
print(np.percentile(scores, 90))   # 86.0, near the top of the data
print(np.percentile(scores, 10))   # 59.5, near the bottom
```

**Quantile** is the exact same idea just expressed as a fraction from 0 to 1 instead of a percentage from 0 to 100. `np.quantile(scores, 0.9)` gives you the identical answer as `np.percentile(scores, 90)`. Most people use whichever function matches how they are already thinking about the cutoff.

```python
print(np.quantile(scores, 0.9))    # 86.0, same value as np.percentile(scores, 90)
```

---

### 5.2 Clipping Outliers with Percentiles

One of the most common real uses of percentiles in ML preprocessing is **outlier clipping**. Real world data almost always has a few extreme probably-broken values a sensor reading of negative one a price entered as 999999 by mistake. Rather than deleting those rows a common trick is to clip anything below the 1st percentile up to the 1st percentile value and anything above the 99th percentile down to the 99th percentile value.

```python
# 200 normal readings between 12 and 16 plus two broken ones
raw = np.concatenate([np.tile([12, 13, 14, 15, 16], 40), [1000, -50]])

low, high = np.percentile(raw, [1, 99])
print(low, high)                  # 12.0 16.0
clipped = np.clip(raw, low, high)
print(raw.min(), raw.max())       # -50 1000
print(clipped.min(), clipped.max())   # 12.0 16.0
```

Both broken readings are pulled back to the edge of the normal range while the 200 real readings stay exactly as they were. One caution: this trick needs a reasonable amount of data. On a tiny array of ten or twelve values the 1st and 99th percentiles are interpolated almost all the way to the minimum and maximum so the outliers barely move. With hundreds or thousands of rows the percentiles sit inside the real data and the clipping does its job.

![Clipping Outliers with Percentiles](../images/statistical-operations/1785441971449-999378663.png)

*Anything past the 1st and 99th percentile marks gets pulled back in rather than left to distort the rest of your data.*

> **Why not just clip at the min and max**
> 
> Clipping at the actual minimum and maximum does nothing since nothing lies outside them. Clipping at the 1st and 99th percentile specifically targets the extreme tail values while leaving 98 percent of the real data completely untouched that is the whole point.

---

## 6. Correlation and Covariance: A Quick Preview

So far every statistic in this lesson describes a single array on its own. But a huge amount of ML work is about how two different features move together. Does house price go up when square footage goes up? Does a stock tend to fall on days a competitor rises? NumPy has two functions for exactly this `np.cov` for covariance and `np.corrcoef` for correlation.

```python
height = np.array([160, 165, 170, 175, 180])
weight = np.array([55, 60, 65, 70, 78])

print(np.cov(height, weight))         # covariance matrix
# [[62.5 70. ]
#  [70.  79.3]]
print(np.corrcoef(height, weight))    # correlation matrix, values between -1 and 1
# [[1.         0.99430915]
#  [0.99430915 1.        ]]
```

Covariance tells you the direction two variables move together positive means they rise and fall together negative means one rises while the other falls but the raw number is hard to interpret on its own because it depends on the units of your data. Correlation fixes that by rescaling the same idea down to a clean number between -1 and 1 where 1 means perfectly moving together -1 means perfectly moving opposite and 0 means no relationship at all.

Both functions return a 2 by 2 matrix rather than a single number. The diagonal holds each variable compared with itself: the variance of height (62.5) and of weight (79.3) for `np.cov` and always 1 for `np.corrcoef`. The off diagonal value is the one you care about. Here the correlation of about 0.994 says height and weight rise together almost perfectly in this tiny sample. Note that `np.cov` divides by N minus 1 by default unlike `np.var`.

![Correlation and Covariance: A Quick Preview](../images/statistical-operations/1785441971449-724846158.png)

*Covariance and correlation measure the same relationship correlation just puts it on a clean comparable scale.*

This lesson only needs you to recognize what these two functions do at a glance. The Correlation Analysis lesson in the NumPy + Pandas for ML module goes deep on reading correlation matrices spotting feature redundancy and the difference between correlation and causation.

---

## 7. Worked Example: Per-Feature Mean and Std Across a Batch

Here is the single most common real use of everything in this lesson combined: given a batch of feature vectors one row per sample one column per feature compute the mean and standard deviation of each individual feature across the whole batch. This is the exact first step of standardizing your data before training almost any model.

```python
# 5 samples, 3 features each: say, age, income in thousands, years of experience
batch = np.array([
    [25,  40, 2],
    [32,  65, 8],
    [47,  90, 20],
    [23,  38, 1],
    [51, 120, 25],
])

feature_mean = np.mean(batch, axis=0)
feature_std  = np.std(batch, axis=0, ddof=1)

print(feature_mean)   # [35.6 70.6 11.2], one mean per feature
print(feature_std)    # [12.75931033 34.81091783 10.80277742], one spread per feature
```

Notice the choices baked into that snippet. `axis=0` because we want one statistic per column per feature not per row per sample. `ddof=1` because this batch is a sample of your users not literally every user who will ever exist so the sample standard deviation is the more honest estimate.

![Worked Example: Per-Feature Mean and Std Across a Batch](../images/statistical-operations/1785441971449-940712179.png)

*The same axis 0 idea from earlier in this lesson applied to real feature columns like age income and experience.*

Once you have `feature_mean` and `feature_std` the natural next step is to subtract the mean and divide by the std for every value that centers each feature around 0 and rescales it to a comparable spread. That single step called standardization is what keeps a model from treating income in the tens of thousands as somehow more important than age just because the raw numbers are bigger.

```python
standardized = (batch - feature_mean) / feature_std
print(standardized.mean(axis=0).round(6))        # [-0.  0.  0.]  the -0. is only float rounding noise
print(standardized.std(axis=0, ddof=1).round(6))  # [1. 1. 1.]
```

![Worked Example: Per-Feature Mean and Std Across a Batch](../images/statistical-operations/1785441971449-652608863.png)

*The full normalization pipeline in one line: subtract then divide one feature at a time.*

> **Where this goes next**
> 
> This lesson only needed the mean and std to compute standardization once. The Data Normalization and Data Standardization lessons in the Data Cleaning & Feature Engineering module go much deeper: why scaling matters for gradient descent how it differs from min-max scaling and why you must reuse the training set statistics when you transform new unseen data.

---

## 8. Summary and What Comes Next

You now have the core toolkit for describing a batch of numbers with NumPy: mean and median for a typical value standard deviation and variance for spread percentiles and quantiles for specific cutoffs and a first look at correlation and covariance for how two features relate.

- np.mean np.median: what a typical value looks like.
- np.std np.var: how spread out the values are and the ddof choice between population and sample.
- axis parameter: no axis collapses everything to one number axis is 0 gives one result per column axis is 1 gives one result per row.
- np.percentile np.quantile: pinpoint a specific cutoff in the data commonly used to clip outliers at the 1st and 99th percentile.
- np.corrcoef np.cov: a preview of measuring how two features move together covered fully in a later lesson.

![Summary and What Comes Next](../images/statistical-operations/1785441971449-873163048.png)

*Keep this one bookmarked. Most axis confusion disappears once this mapping is automatic.*

Every one of these functions will keep showing up for the rest of this course especially the axis parameter that you will use again the moment you get to normalization batch processing and just about any lesson that works with real 2D feature data. Get comfortable with axis 0 versus axis 1 now and a lot of future confusion disappears before it starts.

