# Missing Value Imputation

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/missing-value-imputation

Filling a gap with a number is easy. Filling it with the right number is the actual skill. The Handling Missing Values lesson got you comfortable finding NaN and doing something reasonable about it dropping a row here forward filling a sensor reading there. This lesson goes deeper. It is about choosing a fill value on purpose backed by a reason you could defend to a teammate instead of reaching for whatever is easiest.

![Missing Value Imputation](../images/missing-value-imputation/1785442416166-564411571.png)

*Three ways to handle a gap. Only one of them is actually defensible.*

---

## 1. Introduction

Quick recap before we go further. isna finds the gaps dropna removes rows or columns that have them and fillna stuffs a value into each one whether that value is a constant a forward filled neighbor or a simple average. That toolkit gets you through plenty of real cleaning work. What it does not do is tell you which value is the right one to fill with or when a single number for the whole column is actually a bad idea. That is everything this lesson covers.

- Imputation is choosing a principled value to stand in for a missing one not just picking something that compiles
- Mean and median both describe the center of a column but they disagree sharply once a distribution gets skewed and picking the wrong one quietly damages your data
- groupby and transform that you already met in the Transform lesson let you fill a gap using that row's own group instead of the whole dataset
- scikit-learn's SimpleImputer is the standard tool for real ML pipelines and the fit and transform split it enforces exists for a very good reason
- Data leakage is one of the most damaging mistakes in practical machine learning and imputation is one of the easiest places to accidentally cause it
- Sometimes the fact that a value was missing in the first place is useful information on its own worth keeping around as its own column

---

## 2. The Core Idea of Imputation

Imputation just means filling in a missing value with an estimate instead of leaving it blank or throwing the row away. The word sounds fancier than the idea actually is. What matters is not the word it is the principle behind the number you choose. A principled fill value is one you can justify: it is the average of similar rows it is the most common category it is a number a small model predicted based on everything else you know about that row. An arbitrary fill value is one you picked because it was convenient zero negative one the string unknown with no real connection to what the true value probably was.

Sections 2 to 4 and section 7 all use one small customer table named df. It has eight customers across three departments with two gaps each in age and income and plan_tier so every fill strategy has something real to work on.

```python
import numpy as np
import pandas as pd

df = pd.DataFrame({
    "department": ["engineering", "engineering", "engineering", "sales", "sales", "sales", "support", "support"],
    "age":        [26, np.nan, 30, 41, np.nan, 45, 35, 33],
    "income":     [52000, 61000, np.nan, 48000, 47000, np.nan, 39000, 41000],
    "plan_tier":  ["pro", "basic", np.nan, "pro", "pro", "basic", np.nan, "basic"],
})
print(df.isna().sum())
# department    0
# age           2
# income        2
# plan_tier     2
# dtype: int64
```

---

### 2.1 Why Imputation Beats Dropping the Row

dropna is tempting because it is a single line and the problem just disappears. But every row you drop is a row of real information you are throwing away including all the other columns in that row that were perfectly fine. If ten percent of your rows are missing just one out of thirty columns dropping every one of those rows means losing ten percent of your entire dataset over a single field. In a small dataset that can be the difference between a model that generalizes and one that does not. In our eight customer table two missing incomes are enough to throw away a quarter of the data.

```python
print(len(df))                               # 8
print(len(df.dropna(subset=["income"])))     # 6, two customers gone
# both dropped customers still had a real department, age and plan_tier,
# all discarded because of one missing income
```

---

### 2.2 Why Imputation Beats an Arbitrary Constant

Filling every gap with zero feels harmless because it is fast but zero is rarely a neutral choice. Fill a missing income with zero and you have just told your model that a chunk of your customers earn nothing at all that is almost certainly false and will drag any average correlation or model coefficient involving that column in a completely wrong direction.

```python
print(df["income"].mean())             # 48000.0, the mean of the six real incomes
print(df["income"].fillna(0).mean())   # 36000.0, two fake zeros drag it down by a quarter
# every missing earner now looks like they reported zero income,
# which quietly poisons the column's mean, its correlations, everything downstream
```

> **An arbitrary constant is a silent distortion not a neutral placeholder**
> 
> Zero negative one or 999 might feel like a safe placeholder because it does not crash your code. But your model cannot tell the difference between a real zero and a fake one standing in for missing data. It will happily learn a pattern from your fake values and that pattern is wrong.

---

## 3. Simple Statistical Imputation: Mean Median and Mode

The three simplest principled fill values all come from basic descriptive statistics you already know: the mean the median and the mode. Each one answers a slightly different question about a column and picking the right one for the column you are actually looking at is most of the skill here.

---

### 3.1 Mean and Median for Numeric Columns

For numeric columns fillna paired with mean or median is the standard starting point. Both describe where the center of the column sits just computed differently and pandas makes either one a one line call. Notice that fillna returns a new Series. Assign it back (or to a new name as below) or the gaps stay where they were.

```python
print(df["age"].mean())     # 35.0
print(df["age"].median())   # 34.0

age_filled = df["age"].fillna(df["age"].median())
print(age_filled.tolist())
# [26.0, 34.0, 30.0, 41.0, 34.0, 45.0, 35.0, 33.0]
```

---

### 3.2 Mode for Categorical Columns

Mean and median only make sense for numbers. For a categorical column like a subscription tier or a shipping method the equivalent principled fill value is the mode the single most frequently occurring category. mode returns a Series in case there is a tie so grabbing the first entry with [0] is the usual pattern.

```python
print(df["plan_tier"].mode()[0])   # basic
tier_filled = df["plan_tier"].fillna(df["plan_tier"].mode()[0])
print(tier_filled.tolist())
# ['pro', 'basic', 'basic', 'pro', 'pro', 'basic', 'basic', 'basic']
# both missing plan_tier values become the most common tier
```

---

### 3.3 Mean vs Median: Choosing the Robust One

Here is the distinction that actually matters in practice. Mean adds up every value and divides by the count so a single extreme value can drag it a long way from where most of your data actually sits. Median just finds the middle ranked value so it does not care how extreme the outliers on either side get only their rank. For a column that is roughly symmetric with no wild outliers mean and median land in almost the same place and either one works fine. For a skewed column they diverge hard and picking the wrong one silently pushes every imputed row toward a number that does not represent anything real.

![Mean vs Median: Choosing the Robust One](../images/missing-value-imputation/1785442416166-533327980.png)

*Same column two different centers. Only one of them describes where most people actually are.*

```python
income = pd.Series([42000, 45000, 47000, 51000, 998000])  # one very high earner

print(income.mean())    # 236600.0, dragged way up by that single outlier
print(income.median())  # 47000.0, sitting right where the bulk of the data actually is
```

| Statistic | How it reacts to outliers | When to reach for it |
|---|---|---|
| Mean | One extreme value can shift it a large distance | Roughly symmetric distributions with no heavy outliers like a normally distributed test score |
| Median | Ignores how extreme the outliers are only their rank matters | Skewed distributions income housing price or any column you already suspect has outliers |

> **This is the exact same idea the Outlier Detection lesson builds on**
> 
> A right skewed income column is almost always the textbook case for imputing with median instead of mean. The very same skew that makes mean the wrong choice here is what the Outlier Detection lesson (the very next one in this module) is specifically built to catch and flag. Robust statistics and outlier detection are really two sides of the same coin.

---

## 4. Group Aware Imputation with groupby and transform

A single mean or median for the whole column is still a compromise. It assumes every row belongs to the same underlying population and that assumption is often false. Back in the Transform lesson you saw exactly this problem with a missing age column: filling every gap with one company wide mean age ignores the fact that engineering sales and support can each have a genuinely different typical age. The fix there was groupby paired with transform and it is exactly the same fix you reach for during imputation.

![Group Aware Imputation with groupby and transform](../images/missing-value-imputation/1785442416166-217309139.png)

*The group aware fill lands close to reality. The global fill just drags toward whatever the rest of the company looks like.*

---

### 4.1 The Transform Pattern Applied to Imputation

This is the exact line from the Transform lesson and it is worth seeing again here because imputation is precisely the situation it was built for.

```python
df["age"] = df.groupby("department")["age"].transform(lambda x: x.fillna(x.mean()))
print(df["age"].tolist())
# [26.0, 28.0, 30.0, 41.0, 43.0, 45.0, 35.0, 33.0]

# the missing engineering age gets engineering's own mean (28)
# the missing sales age gets sales' own mean (43)
# compare that with the single global median of 34 from section 3.1
```

Read the lambda the same way you did the first time. x is one department's age Series at a time missing values included. x.mean() automatically ignores the NaNs and computes that department's own average. x.fillna fills only the gaps inside that same Series with that department specific number and transform hands the whole thing back at the original row count and row order ready to assign straight into the column.

> **The same edge case from the Transform lesson still applies here**
> 
> If an entire group has no non missing values at all that group's mean is NaN too so the fill does nothing for that group. Keep a second more general fillna as a fallback for that situation exactly like the Transform lesson called out.

---

### 4.2 When Group Aware Imputation Wins Big

Group aware imputation earns its extra complexity most when the groups genuinely differ from each other. If every department at your company has roughly the same age distribution a global mean and a group aware mean will land close enough that the extra groupby barely matters. If the groups are meaningfully different an intern heavy department next to a senior leadership team for instance the gap between the two approaches gets large fast and the global fill starts actively hurting your data.

| Situation | Global statistic | Group aware statistic |
|---|---|---|
| Groups are similar to each other | Close enough extra complexity barely helps | Slightly more accurate but the gain is small |
| Groups genuinely differ | Systematically wrong for every group that differs from the overall average | Tracks each group's own reality |
| A group is small | Still usable | Can be noisy with very few rows worth a sanity check |

---

## 5. scikit-learn's SimpleImputer

Hand rolled fillna calls work fine for exploration but once you are building an actual ML pipeline scikit-learn's SimpleImputer is the standard tool people reach for instead. It does the same basic job mean median or most frequent but it fits into the same fit and transform interface every other scikit-learn preprocessing step uses that makes it slot cleanly into a Pipeline alongside scaling encoding and the model itself.

---

### 5.1 The fit and transform Pattern

SimpleImputer separates learning the fill value from actually applying it. fit looks at the data you give it and computes the statistic the mean the median whichever strategy you chose and stores it inside the imputer object. transform then takes that already computed statistic and uses it to fill gaps in whatever data you hand it next without recomputing anything.

The scikit-learn examples use a small housing feature table X with ten homes and three missing square_feet values. It is split into training and test rows first exactly the way a real project would do it.

```python
import numpy as np
import pandas as pd
from sklearn.impute import SimpleImputer
from sklearn.model_selection import train_test_split

X = pd.DataFrame({
    "square_feet": [1450, np.nan, 1600, 2400, 2550, np.nan, 2300, 1800, 3400, np.nan],
    "bedrooms":    [2, 2, 3, 4, 4, 3, 4, 3, 5, 3],
})
X_train, X_test = train_test_split(X, test_size=0.2, random_state=42)
```

```python
imputer = SimpleImputer(strategy="median")
imputer.fit(X_train[["square_feet"]])
print(imputer.statistics_)   # [2050.], the median learned from training rows only

X_train[["square_feet"]] = imputer.transform(X_train[["square_feet"]])
X_test[["square_feet"]] = imputer.transform(X_test[["square_feet"]])
print(X_test)
#    square_feet  bedrooms
# 8       3400.0         5
# 1       2050.0         2
```

![The fit and transform Pattern](../images/missing-value-imputation/1785442416167-703500157.png)

*fit looks at training data once and remembers a number. Nothing about test data is involved yet.*

![The fit and transform Pattern](../images/missing-value-imputation/1785442416167-574134477.png)

*transform reuses that same stored number on both splits. It never recomputes anything from test data.*

---

### 5.2 Data Leakage: Why the Split Matters

Here is the part that trips up almost everyone the first time. It is tempting to just call fit_transform once on your whole dataset before splitting it into train and test. Do not. Fitting the imputer on the full dataset means the statistic it learns is partly computed from rows that are supposed to be your test set rows your model is never supposed to have seen anything about during training. That is data leakage: information from the test set quietly leaking into the training process making your model look better during evaluation than it will ever perform in the real world.

```python
# WRONG: fitting before the split lets test rows influence the statistic
imputer_wrong = SimpleImputer(strategy="median")
imputer_wrong.fit(X[["square_feet"]])          # X still contains the test rows here
print(imputer_wrong.statistics_)               # [2300.], pulled up by the 3400 test home

# RIGHT: split first, fit only on the training rows
X_train, X_test = train_test_split(X, test_size=0.2, random_state=42)
imputer_right = SimpleImputer(strategy="median")
imputer_right.fit(X_train[["square_feet"]])     # only ever sees training rows
print(imputer_right.statistics_)                # [2050.]
X_train[["square_feet"]] = imputer_right.transform(X_train[["square_feet"]])
X_test[["square_feet"]] = imputer_right.transform(X_test[["square_feet"]])
```

![Data Leakage: Why the Split Matters](../images/missing-value-imputation/1785442416428-411165394.png)

*This is data leakage. The fix is always the same: split first then fit only on the training half.*

> **Data leakage is one of the most common real world ML mistakes**
> 
> It rarely shows up as an error. Your code runs fine your validation score even looks great and the model quietly fails once it meets genuinely unseen data in production. Any time you compute a statistic a scaler an encoder anything that gets fit always fit it on training data only and only ever transform with it afterward never refit on test or production data.

---

## 6. Beyond Flat Statistics: KNNImputer and IterativeImputer

Mean median mode and their group aware versions all fill a gap with one flat number computed from a single column. Sometimes a missing value correlates strongly with other columns in the same row and a smarter fill would take advantage of that relationship instead of ignoring it. That is exactly what scikit-learn's KNNImputer and IterativeImputer are built for.

```python
from sklearn.impute import KNNImputer

X_train, X_test = train_test_split(X, test_size=0.2, random_state=42)

knn_imputer = KNNImputer(n_neighbors=2).set_output(transform="pandas")
X_train_filled = knn_imputer.fit_transform(X_train)
X_test_filled = knn_imputer.transform(X_test)
print(X_test_filled)
#    square_feet  bedrooms
# 8       3400.0       5.0
# 1       1625.0       2.0
# the missing 2 bedroom home is filled from the 2 most similar training homes,
# similarity measured across the other columns (here bedrooms), not one flat statistic
```

IterativeImputer takes this even further. It treats each column with missing values as something to predict from all the other columns using a regression model then cycles through every column repeatedly refining its guesses each pass. scikit-learn still marks it as experimental so you must run `from sklearn.experimental import enable_iterative_imputer` before `from sklearn.impute import IterativeImputer` will work. Both of these are genuinely more powerful than a flat statistic and both cost more to compute and are easier to misuse. Like SimpleImputer they must be fit on training rows only. This lesson will not go deep into either one. Just know they exist and that they are the natural next step once simple and group aware imputation stop being enough.

![Beyond Flat Statistics: KNNImputer and IterativeImputer](../images/missing-value-imputation/1785442416429-179536681.png)

*KNNImputer and IterativeImputer look at the whole row not just one column's average.*

---

## 7. Indicator Columns: Marking What Was Imputed

Every technique so far focuses on choosing a good value to fill the gap with. There is a second easy to miss idea sitting right next to it: the fact that a value was missing in the first place can itself be useful information and filling the gap erases that information unless you save it somewhere first.

---

### 7.1 Adding the Indicator Before You Fill

Think about why a value might be missing. A survey respondent who skips the income question might be skipping it for a reason connected to their income. A sensor that stops reporting might be failing in a way that correlates with the exact condition you are trying to predict. In cases like these whether a row was missing can carry real predictive signal separate from whatever value you end up filling in. The fix is a boolean indicator column set before you touch the original column at all.

```python
df["income_was_missing"] = df["income"].isna()
df["income"] = df.groupby("department")["income"].transform(
    lambda x: x.fillna(x.median())
)
print(df[["department", "income", "income_was_missing"]])
#     department   income  income_was_missing
# 0  engineering  52000.0               False
# 1  engineering  61000.0               False
# 2  engineering  56500.0                True
# 3        sales  48000.0               False
# 4        sales  47000.0               False
# 5        sales  47500.0                True
# 6      support  39000.0               False
# 7      support  41000.0               False
# income_was_missing preserves exactly which rows got a filled in guess,
# even after the actual gap in income is long gone
```

![Adding the Indicator Before You Fill](../images/missing-value-imputation/1785442416430-930845459.png)

*The gap gets filled but the fact that it was a gap does not disappear it just moves into its own column.*

> **Create the indicator before you fill never after**
> 
> isna only finds gaps that are still actually there. If you fill the column first and add the indicator second isna on the already filled column finds nothing since every gap is already gone. Always mark the missing rows first then fill. Inside a scikit-learn pipeline you get the same thing with `SimpleImputer(strategy="median", add_indicator=True)` which appends one missing indicator column for every feature that had gaps during fit.

---

## 8. Worked Example: Housing Square Footage by Neighborhood

Time to put every idea in this lesson onto one small real feeling example. A housing dataset has a square_feet column with a few gaps and two very different neighborhoods sitting inside it. Watch what happens when you fill those gaps the naive way versus the group aware way.

---

### 8.1 Setting Up the Data

```python
import pandas as pd
import numpy as np

housing = pd.DataFrame({
    "neighborhood": ["oakwood", "oakwood", "oakwood",
                      "riverside", "riverside", "riverside", "riverside"],
    "square_feet": [1450, np.nan, 1600, 2400, 2550, np.nan, 2300],
})
```

```python
print(housing.isna().sum())
# neighborhood    0
# square_feet     2
# dtype: int64
```

---

### 8.2 Naive Global Mean Imputation

```python
global_mean = housing["square_feet"].mean()
housing["naive_fill"] = housing["square_feet"].fillna(global_mean)

print(global_mean)  # 2060.0
```

2060 square feet does not describe either neighborhood well. Oakwood is the smaller older neighborhood in this dataset every real value there sits at 1600 or below. Riverside is bigger every real value there sits at 2300 or above. The global mean lands in the empty space between the two neighborhoods a number that barely resembles a real home in either one.

---

### 8.3 Group Aware Median Imputation With an Indicator Column

```python
housing["sqft_was_missing"] = housing["square_feet"].isna()
housing["group_fill"] = housing.groupby("neighborhood")["square_feet"].transform(
    lambda x: x.fillna(x.median())
)

print(housing[["neighborhood", "group_fill"]])
#   neighborhood  group_fill
# 0      oakwood      1450.0
# 1      oakwood      1525.0
# 2      oakwood      1600.0
# 3    riverside      2400.0
# 4    riverside      2550.0
# 5    riverside      2400.0
# 6    riverside      2300.0
# oakwood's missing row gets 1525.0, the median of 1450 and 1600
# riverside's missing row gets 2400.0, the median of 2300, 2400, and 2550
```

![Group Aware Median Imputation With an Indicator Column](../images/missing-value-imputation/1785442416430-558687365.png)

*Oakwood's gap gets an oakwood sized number. Riverside's gap gets a riverside sized number.*

That is the entire point of group aware imputation sitting in two real numbers. 1525 square feet is a completely plausible oakwood home. 2400 square feet is a completely plausible riverside home. Neither one is the global average pretending to represent a neighborhood it has nothing to do with.

---

### 8.4 Comparing the Two Results

| neighborhood | square_feet | naive_fill | group_fill | sqft_was_missing |
|---|---|---|---|---|
| oakwood | 1450 | 1450 | 1450 | False |
| oakwood | missing | 2060.0 | 1525.0 | True |
| oakwood | 1600 | 1600 | 1600 | False |
| riverside | 2400 | 2400 | 2400 | False |
| riverside | 2550 | 2550 | 2550 | False |
| riverside | missing | 2060.0 | 2400.0 | True |
| riverside | 2300 | 2300 | 2300 | False |

![Comparing the Two Results](../images/missing-value-imputation/1785442416431-12625025.png)

*Same missing rows two different fill strategies two very different answers.*

Look at that oakwood row one more time. The naive fill hands it 2060 square feet larger than every single real oakwood home in the dataset. The group aware fill hands it 1525 sitting comfortably between its two real neighbors. Multiply that gap across a few hundred rows and a few dozen neighborhoods and naive global imputation is not a small rounding error anymore it is a systematic distortion baked into your training data.

> **A quick sanity check worth running every time**
> 
> After any group aware fill group the result by the same key again and confirm each group's imputed rows fall within a reasonable range of that group's real values. If a filled value looks like an outlier for its own group something in the groupby or transform call is probably misaligned.

---

## 9. Recap

![Recap](../images/missing-value-imputation/1785442416431-621186504.png)

*Start simple add group awareness when groups genuinely differ formalize it with SimpleImputer reach for KNN or Iterative only when you need it.*

- Imputation means choosing a principled fill value you can justify not dropping the row and not reaching for an arbitrary constant
- Median beats mean whenever a column is skewed or has real outliers since mean gets dragged toward extreme values and median does not
- groupby paired with transform the exact pattern from the Transform lesson fills a gap using that row's own group instead of one number for the whole dataset
- SimpleImputer is the standard scikit-learn tool for real pipelines and it always fits on training data only then transforms both train and test with that same learned statistic
- Fitting an imputer or any preprocessing step on data that includes your test set is data leakage and it makes your model look better than it actually is
- KNNImputer and IterativeImputer predict a missing value from correlated columns instead of using one flat statistic worth knowing about even without going deep here
- An indicator column marking which rows were originally missing can carry real signal on its own so create it before you fill the gap never after

