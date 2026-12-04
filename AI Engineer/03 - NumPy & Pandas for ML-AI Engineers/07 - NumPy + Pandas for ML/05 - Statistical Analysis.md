# Statistical Analysis

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy + Pandas for ML* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/statistical-analysis

## 1. Introduction

Say you inherit a dataset and your instinct is to jump straight to training a model. That instinct is understandable the model is the fun part but it is also how people burn a week fitting a regression on an income column that is so heavily skewed the coefficients barely mean anything or building a classifier on a target that is 95 percent one class without noticing. The fix for both problems already existed in the data before you ever wrote a line of modeling code. You just had not looked yet.

The **statistical-operations** lesson already gave you the individual tools: mean median standard deviation percentiles the axis parameter all of it. This lesson does not add new formulas to that toolkit. It shows you how to point those tools at a whole realistic DataFrame in a specific order every single time you meet a new dataset before you touch a model. That deliberate order is what people mean when they say **exploratory data analysis** or EDA for short.

Running this routine is cheap. A few minutes of describe skew kurtosis and a couple of categorical checks will tell you exactly which columns need a log transform which ones are hiding outlier prone tails and whether your categories are balanced enough to trust. Skip it and you find all of that out later the hard way when your model quietly underperforms and you have no idea why.

![Introduction](../images/statistical-analysis/1785442705906-494164452.png)

*The five minutes this routine takes is cheaper than debugging a model later.*

- df.describe as the deliberate starting point of the routine not a one-off inspection command.
- df.skew to measure how lopsided a numeric column is and which direction it leans.
- df.kurt to measure how heavy or light a column's tails are compared to normal.
- value_counts with normalize true to read proportions in a categorical column instead of raw counts.
- pd.crosstab to see how two categorical columns relate to each other.
- A worked example running the whole routine end to end on one realistic dataset.

> **No new statistics here**
> 
> Every individual statistic in this lesson mean std quartiles was already covered in statistical-operations. What is new is the routine itself the habit of running them together in order on a whole DataFrame as the very first thing you do with new data.

---

## 2. describe Revisited as the Starting Point of a Routine

The data-inspection lesson introduced `df.describe()` as one tool among several sitting next to head shape info and dtypes useful for getting a first feel of a new DataFrame. That was true but it undersold describe a little. Here is the reframe: describe is not just one inspection command out of many it is the correct first move in a repeatable structured routine that you run on every dataset before modeling.

Every code block in this lesson runs on the same table so you can paste them one after another and get exactly the output shown. It is a made up customer table for an online store called TechCart with 5000 rows. Here is the code that builds it. The incomes come from a log normal distribution and the spends from another one which is why they will show a long right tail later.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
n = 5000

age = np.clip(rng.normal(33, 11, n), 18, 79).round().astype(int)
annual_income = (rng.lognormal(10.8, 0.5, n) / 1000).round() * 1000
monthly_spend = rng.lognormal(4.2, 0.7, n).round(2)
num_purchases = rng.negative_binomial(3, 3 / (3 + 7), n)
region = rng.choice(['East', 'North', 'South', 'West'], size=n, p=[0.25, 0.25, 0.2, 0.3])

tier_probs = {
    'East': [0.70, 0.22, 0.08],
    'North': [0.66, 0.25, 0.09],
    'South': [0.73, 0.21, 0.06],
    'West': [0.58, 0.28, 0.14],
}
subscription_tier = np.array([
    rng.choice(['Free', 'Basic', 'Premium'], p=tier_probs[r]) for r in region
])

df = pd.DataFrame({
    'age': age,
    'annual_income': annual_income,
    'monthly_spend': monthly_spend,
    'num_purchases': num_purchases,
    'region': region,
    'subscription_tier': subscription_tier,
})

print(df.shape)
# (5000, 6)
```

```python
print(df.describe().round(1))

#           age  annual_income  monthly_spend  num_purchases
# count  5000.0         5000.0         5000.0         5000.0
# mean     33.2        55310.6           85.0            6.9
# std      10.1        29362.0           66.6            4.8
# min      18.0         9000.0            5.8            0.0
# 25%      25.0        35000.0           41.9            3.0
# 50%      33.0        49000.0           66.8            6.0
# 75%      40.0        68000.0          106.8           10.0
# max      78.0       322000.0         1019.3           45.0
```

Everything you need to read that table was already covered in statistical-operations and data-inspection: count catches missing values mean and std describe center and spread the quartiles sketch the shape. What matters now is what you do with that reading. Notice that annual_income has a mean of about 55300 and a median of 49000 but a max of 322000 while the 75th percentile is only 68000. That gap between the 75th percentile and the max is your first hint of a long right tail and the next two sections turn that hint into an actual number.

![describe Revisited as the Starting Point of a Routine](../images/statistical-analysis/1785442705907-786142293.png)

*describe is step one of a routine not a report you glance at once and forget.*

> **Read describe for shape not just for values**
> 
> Do not just skim describe for outright errors like a negative age. Compare mean to median that is the 50% row and compare the 75th percentile to the max. Big gaps in either comparison are exactly what the next two sections quantify directly.

---

### 2.1 From a One-Off Check to a Repeatable Routine

Treat the following as a checklist you run on any new DataFrame in this order before you write a single line of modeling code. Each step below gets its own section in this lesson.

1. Run describe on the numeric columns to see center spread and quartiles.
2. Run skew on the numeric columns to quantify asymmetry.
3. Run kurt on the numeric columns to quantify tail weight.
4. Run value_counts with normalize true on every categorical column to check balance.
5. Run crosstab between pairs of categorical columns that plausibly relate to each other.
6. Move on to correlation analysis the next lesson for numeric to numeric relationships.

---

## 3. Measuring Skewness with df.skew()

describe hints at asymmetry through the gap between mean median and the tails but a hint is not a number you can act on. `df.skew()` turns that hint into a single value per column that tells you exactly how lopsided the distribution is and which direction it leans.

```python
num_cols = ['age', 'annual_income', 'monthly_spend', 'num_purchases']
print(df[num_cols].skew().round(2))

# age              0.38
# annual_income    1.83
# monthly_spend    2.78
# num_purchases    1.23
# dtype: float64
```

A skew of 0 means a perfectly symmetric distribution. A positive skew means the tail stretches toward higher values. A negative skew means the tail stretches toward lower values. The sign tells you the direction the size tells you how severe it is and both matter for what you do next.

---

### 3.1 Positive Skew: A Long Tail Stretching Toward Higher Values

annual_income above has a skew of 1.83 clearly positive. Picture why: most customers earn somewhere ordinary a smaller group earns noticeably more and a tiny handful earn a lot more than everyone else. That small group of very high earners drags the mean up above the median while barely moving the median at all because the median only cares about the middle position not the magnitude of the extremes.

![Positive Skew: A Long Tail Stretching Toward Higher Values](../images/statistical-analysis/1785442705907-644026408.png)

*Positive skew the classic shape for income prices and transaction amounts.*

> **A useful gut check**
> 
> If the mean sits noticeably above the median in describe output expect a positive skew value. If the mean sits below the median expect negative skew. skew just confirms and quantifies what that comparison already suggested.

---

### 3.2 Negative Skew: A Long Tail Stretching Toward Lower Values

Negative skew is the mirror image. Picture an exam where most students score close to full marks and only a handful score poorly. The bulk of the distribution sits high a thin tail stretches down toward low scores and the mean gets pulled below the median by that small group of low scorers.

![Negative Skew: A Long Tail Stretching Toward Lower Values](../images/statistical-analysis/1785442705907-190136476.png)

*Negative skew common in capped scores ratings and near ceiling measurements.*

Neither direction is inherently good or bad. Skew is just a description of shape. What you do about it depends on how large the value is and what you plan to do with the column next.

---

### 3.3 How Much Skew Is Worth Addressing

There is no universal legal threshold here but the following rule of thumb is widely used in practice and is a reasonable default to reach for.

| Absolute skew value | Interpretation |
|---|---|
| Below 0.5 | Roughly symmetric. Usually fine to leave alone. |
| 0.5 to 1.0 | Moderate skew. Worth a look not always worth transforming. |
| Above 1.0 | Substantial skew. Generally worth transforming before modeling with methods sensitive to it. |

By that rule annual_income at 1.83 and monthly_spend at 2.78 are clearly substantial. num_purchases at 1.23 also crosses the line though only just. age at 0.38 is close enough to symmetric to leave untouched. Treat this as a starting point for judgment not a strict cutoff. A skew of 0.95 on a column that a tree based model will consume is a very different situation from the same skew feeding into linear regression.

---

### 3.4 Where the Fix Actually Lives

This lesson's job stops at detection. Once skew crosses a threshold you care about the actual fix is a transform: a log transform for strong positive skew or a gentler square root transform for milder cases. You already met these in the **feature-transformation** lesson earlier in this course and that is where to go back for log versus log1p. Think of this section as the smoke detector and that lesson as the fire extinguisher.

![Where the Fix Actually Lives](../images/statistical-analysis/1785442705908-271578887.png)

*Detection happens here. The fix itself lives in the feature-transformation lesson.*

---

## 4. Measuring Kurtosis with df.kurt()

Skew tells you which way a distribution leans. `df.kurt()` answers a different question entirely: how heavy or light are the tails compared to a normal distribution. A column can have almost zero skew perfectly symmetric and still have tails that are far more extreme than a bell curve would predict.

```python
print(df[num_cols].kurt().round(2))

# age              -0.36
# annual_income     6.61
# monthly_spend    16.58
# num_purchases     2.50
# dtype: float64
```

pandas reports **excess kurtosis** meaning a normal distribution scores 0 here not 3. A value near 0 means tails behave about like a normal distribution. A positive value means heavier tails more extreme values sitting further out than normal would predict. A negative value means lighter flatter tails with fewer extreme values than normal.

---

### 4.1 High Kurtosis Means Outlier Prone Tails

monthly_spend above scores 16.58 a genuinely high kurtosis. That number is telling you before you have looked at a single individual row that this column is likely to contain values sitting unusually far from the bulk of the data. This is exactly the situation the **outlier-detection** lesson from earlier in the course is built for: once kurtosis has flagged a column as tail heavy running the IQR rule or a z-score check on that specific column is how you find and evaluate the actual candidate rows.

![High Kurtosis Means Outlier Prone Tails](../images/statistical-analysis/1785442705908-187010807.png)

*High kurtosis is the shape level warning. IQR and z-score are how you act on it row by row.*

> **Kurtosis has the same circularity problem as z-score**
> 
> A single wildly extreme value can inflate kurtosis on its own the same way one extreme value distorts a mean or a z-score as covered in outlier-detection. Treat a high kurtosis reading as a reason to look closer not as final proof of anything.

---

## 5. Categorical Distributions with value_counts(normalize=True)

Every statistic so far in this lesson and in statistical-operations before it describes a numeric column. Real DataFrames also carry categorical columns region subscription tier device type and describe by default skips right past them. You need a different equally quick habit for those columns and value_counts is it.

```python
print(df['subscription_tier'].value_counts())

# subscription_tier
# Free       3325
# Basic      1201
# Premium     474
# Name: count, dtype: int64

print(df['subscription_tier'].value_counts(normalize=True).round(3))

# subscription_tier
# Free       0.665
# Basic      0.240
# Premium    0.095
# Name: proportion, dtype: float64
```

The raw counts are correct but they are hard to reason about on their own especially once you start comparing datasets of different sizes or subsets of the same dataset. Passing `normalize=True` converts every count into a proportion of the whole column so the numbers always sum to 1 regardless of how many rows you have. That single argument turns value_counts from a tally into an actual distribution you can reason about at a glance.

Notice the last line of each output. In current pandas the counts Series is named count and the proportions Series is named proportion. Older tutorials show the column name there instead so do not be surprised if a blog post looks slightly different.

![Categorical Distributions with value_countsnormalize=True](../images/statistical-analysis/1785442706347-285216110.png)

*Proportions are comparable across datasets of any size. Raw counts are not.*

> **A genuinely practical habit**
> 
> Run value_counts with normalize true on your target column before you train a classifier. A split like 67 percent 24 percent 9 percent tells you immediately that plain accuracy will be a misleading metric and that you likely need stratified sampling or class weighting.

---

### 5.1 Reading Class Balance and Category Dominance

The subscription_tier proportions above show Free at about 67 percent Basic at 24 percent and Premium at under 10 percent. That is a meaningfully imbalanced categorical column. If you were building a model to predict who upgrades to Premium a naive model that always guesses not Premium would already be right about 90 percent of the time. That tells you accuracy alone will not be a useful metric later and that this imbalance is worth carrying forward as a modeling decision not just a curiosity you noticed once.

---

## 6. Cross Tabulation with pd.crosstab()

value_counts tells you about one categorical column in isolation. Plenty of real questions involve two categorical columns at once: does region relate to subscription tier at all or are they independent of each other? `pd.crosstab()` answers exactly that by building a joint frequency table between two columns.

```python
print(pd.crosstab(df['region'], df['subscription_tier']))

# subscription_tier  Basic  Free  Premium
# region
# East                 251   975       84
# North                330   786      104
# South                212   724       66
# West                 408   840      220
```

![Cross Tabulation with pd.crosstab](../images/statistical-analysis/1785442706349-171643889.png)

*crosstab is value_counts for two categorical columns at the same time.*

Each cell counts how many rows share that particular combination of region and tier. Notice that crosstab sorts the tier columns alphabetically so Basic comes before Free. Reading raw counts across regions of different total size is awkward though. West has 1468 customers and South only 1002. That is exactly the same problem raw value_counts had and normalize solves it the same way here too.

> **crosstab defaults to raw counts**
> 
> Just like value_counts plain crosstab hands you raw counts. Reach for the normalize argument covered next whenever you actually want to compare proportions across rows or columns of different sizes.

---

### 6.1 Normalizing a Crosstab for Percentages

Passing `normalize='index'` converts every row into percentages of that row's own total that is the natural way to ask a question like within each region what share of customers picked each tier.

```python
print(pd.crosstab(df['region'], df['subscription_tier'], normalize='index').round(2))

# subscription_tier  Basic  Free  Premium
# region
# East                0.19  0.74     0.06
# North               0.27  0.64     0.09
# South               0.21  0.72     0.07
# West                0.28  0.57     0.15
```

Now the comparison is fair regardless of how many customers each region has. West stands out immediately at 0.15. Its Premium share is more than double that of East and South and well above North at 0.09. That is precisely the kind of relationship raw counts would have buried under West simply having more total customers.

---

## 7. What Comes Next: Correlation for Numeric Relationships

This lesson closed the loop on two things: the shape of individual numeric columns through describe skew and kurt and the relationship between categorical columns through value_counts and crosstab. One relationship is still missing. How does annual_income relate to monthly_spend? Does num_purchases move together with income or not at all? That is a numeric to numeric question and crosstab does not answer it correlation does. That is exactly what the next lesson **correlation-analysis** covers.

![What Comes Next: Correlation for Numeric Relationships](../images/statistical-analysis/1785442706349-373735099.png)

*One relationship type down one to go right in the next lesson.*

---

## 8. Worked Example: A Full EDA Routine on a Realistic Dataset

Time to run the entire routine end to end on the TechCart table the same way you would on day one with any new project. It has 5000 rows with age annual_income monthly_spend and num_purchases as numeric columns and region and subscription_tier as categorical columns. The outputs match the earlier sections because it is the same table. The point here is to see the steps in order and to read the findings together.

```python
print(df.shape)
# (5000, 6)

print(df.columns.tolist())
# ['age', 'annual_income', 'monthly_spend', 'num_purchases', 'region', 'subscription_tier']
```

![Worked Example: A Full EDA Routine on a Realistic Dataset](../images/statistical-analysis/1785442706349-135288558.png)

*The same five steps from this lesson run back to back on one real table.*

---

### 8.1 Step One: describe

```python
print(df.describe().round(1))

#           age  annual_income  monthly_spend  num_purchases
# count  5000.0         5000.0         5000.0         5000.0
# mean     33.2        55310.6           85.0            6.9
# std      10.1        29362.0           66.6            4.8
# min      18.0         9000.0            5.8            0.0
# 25%      25.0        35000.0           41.9            3.0
# 50%      33.0        49000.0           66.8            6.0
# 75%      40.0        68000.0          106.8           10.0
# max      78.0       322000.0         1019.3           45.0
```

Already a few things stand out. annual_income has a mean of about 55300 against a median of 49000 and a max of 322000 with the 75th percentile at only 68000 a huge gap. monthly_spend shows the same pattern even more sharply a max of 1019.3 against a 75th percentile of 106.8. age looks tame by comparison mean and median both sitting at about 33. Those are hints. The next two steps turn them into numbers.

---

### 8.2 Step Two: skew

```python
num_cols = ['age', 'annual_income', 'monthly_spend', 'num_purchases']
print(df[num_cols].skew().round(2))

# age              0.38
# annual_income    1.83
# monthly_spend    2.78
# num_purchases    1.23
# dtype: float64
```

The hint from describe checks out. annual_income at 1.83 and monthly_spend at 2.78 both cross well past the 1.0 threshold from earlier in this lesson confirming strong positive skew. num_purchases at 1.23 sits just above 1.0. It is a count column so a mild right tail is normal for it but it is still worth noting. age at 0.38 stays comfortably in symmetric territory matching how close its mean and median already looked in describe.

---

### 8.3 Step Three: kurt

```python
print(df[num_cols].kurt().round(2))

# age              -0.36
# annual_income     6.61
# monthly_spend    16.58
# num_purchases     2.50
# dtype: float64
```

monthly_spend's kurtosis of 16.58 is the loudest signal in the whole table. Combined with its skew of 2.78 this column is both heavily lopsided and carrying unusually extreme values in its tail. annual_income is next at 6.61. age again looks the most ordinary. Its slightly negative kurtosis of minus 0.36 just means marginally flatter tails than a normal distribution which is nothing alarming.

---

### 8.4 Step Four: value_counts

```python
print(df['subscription_tier'].value_counts(normalize=True).round(3))

# subscription_tier
# Free       0.665
# Basic      0.240
# Premium    0.095
# Name: proportion, dtype: float64
```

The target like column here subscription_tier is meaningfully imbalanced. Two in three customers sit on the Free tier and Premium customers make up less than one in ten. Worth remembering for whenever this dataset feeds a classification model down the line.

---

### 8.5 Step Five: crosstab

```python
print(pd.crosstab(df['region'], df['subscription_tier'], normalize='index').round(2))

# subscription_tier  Basic  Free  Premium
# region
# East                0.19  0.74     0.06
# North               0.27  0.64     0.09
# South               0.21  0.72     0.07
# West                0.28  0.57     0.15
```

The imbalance from step four is not uniform across regions. West has a noticeably higher Premium share 0.15 versus 0.06 to 0.09 everywhere else. That is a real relationship between region and tier exactly the kind of pattern crosstab exists to surface and it is the sort of thing a model or a marketing team would want to know about directly.

---

### 8.6 What This Routine Tells You to Do Next

Five quick steps and the dataset has already told you most of what you need to plan the rest of this module's workflow before touching a model.

| Finding from this routine | What it suggests doing next |
|---|---|
| annual_income skew of 1.83 monthly_spend skew of 2.78 | Apply a log transform to both using the technique from feature-transformation. |
| monthly_spend kurtosis of 16.58 annual_income kurtosis of 6.61 | Run the IQR and z-score checks from outlier-detection specifically on these two columns. |
| subscription_tier is about 67 percent Free and under 10 percent Premium | Use stratified sampling for any train test split and avoid plain accuracy as the only metric. |
| West shows a distinctly higher Premium share than other regions | Keep region as a candidate feature and encode it with the methods from the encoding-categories lesson. |

![What This Routine Tells You to Do Next](../images/statistical-analysis/1785442706349-740941293.png)

*Every finding from this routine points at a specific actionable next step.*

> **This is the whole point of the lesson**
> 
> None of these five steps took more than a couple of lines of code and together they already told you which columns need transforming which need outlier checks and how to split your data responsibly. That is the entire value of running statistics as a routine instead of skipping straight to modeling.

---

## 9. Summary and What Comes Next

- describe is the deliberate first step of an EDA routine not a one-off command use the gap between mean median and the tails as your first hint of trouble.
- skew quantifies asymmetry: positive skew stretches toward higher values negative skew stretches toward lower values and roughly above 1.0 in absolute value is generally worth addressing.
- The actual fix for high skew log or square root transforms lives in the feature-transformation lesson. This lesson only detects it.
- kurt measures tail weight relative to normal. High kurtosis flags a column likely to contain the kind of extreme values the outlier-detection lesson's IQR and z-score methods are built to catch.
- value_counts with normalize true turns raw category counts into comparable proportions the fastest way to spot class imbalance or category dominance.
- crosstab extends that same idea to two categorical columns at once revealing relationships that raw per-column counts would hide.
- Numeric to numeric relationships are the one piece this lesson deliberately left out. That is exactly where correlation-analysis the next lesson picks up.

You now have a full repeatable routine: describe skew kurt value_counts crosstab run in that order on any new dataset before you touch a model. Every finding it produces is either a green light to move forward or a specific named task a transform an outlier check a stratified split that some other lesson in this module already knows how to handle.

