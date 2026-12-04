# Univariate Analysis

*AI Engineer › Machine Learning Fundamentals › Exploratory Data Analysis (EDA)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/univariate-analysis

Module 2 covered understanding your data and splitting it properly. Module 3 gets into exploring it. This first lesson starts with the simplest possible view which is looking at one column at a time. Do this exploration on the training set from the previous lesson so the test set stays unseen.

![One variable examined alone on its own](../images/univariate-analysis/1785841461218-564515168.png)

*This is exactly what univariate analysis does: it looks at a single variable in isolation before considering how it relates to anything else.*

---

## 1. Introduction

### 1.1 What is it?

Univariate analysis means examining a single column on its own. You look at its typical value its spread and the shape of its distribution before comparing it with anything else. Uni means one and variate means variable.

### 1.2 Why does it exist?

Before comparing columns to each other you need to understand each one individually. Univariate analysis exists as this essential first step.

### 1.3 Why should you learn it?

This is the simplest exploratory technique and it catches a surprising number of problems. A salary column in rupees mixed with one in thousands. An age of 200. A category spelt three ways. The habits you build here carry into every other lesson in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before judging whether a student's test score is good you first need to know the typical range of scores in their class. Univariate analysis is exactly this step understanding one thing on its own before judging it against anything else.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team receiving a new customer dataset first checks the typical age income and purchase amount for each column individually before trying to understand how these columns relate to each other.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding each column individually first it becomes much harder to correctly interpret relationships between columns later.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Univariate | Involving just one variable or column at a time |
| Central tendency | A typical value for a column such as the mean or the median |
| Mean | The sum of the values divided by how many there are. Pulled strongly by extreme values |
| Median | The middle value after sorting. Not pulled much by extreme values |
| Spread | How much the values vary. Measured by the standard deviation range or interquartile range |
| Skewness | How lopsided the distribution is. A long right tail gives positive skew |
| Frequency | How often each category appears in a categorical column |
| Distribution | The overall pattern of which values occur and how often |

### 3.2 Fundamental principles

Understanding one column at a time before looking at how columns relate to each other gives you a solid foundation for everything that follows.

Numeric and categorical columns need different tools. A numeric column like income is summarised with numbers such as mean median and standard deviation and drawn with a histogram or a box plot. A categorical column like city is summarised with counts and percentages and drawn with a bar chart. Some columns look numeric but are really categories. A pincode or an employee ID is stored as a number yet its average means nothing.

![Looking at just one column understanding its own shape and spread before comparing it to anything else](../images/univariate-analysis/1785738155180-519345932.png)

*This single-column focus is what makes univariate analysis the natural starting point for any data exploration.*

### 3.3 Important components

- A single column examined completely on its own.
- Summary values like the average or most common category.
- A sense of spread showing how much the values actually vary.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick one column to examine.
> - Check whether it is numeric or categorical.
> - For numeric columns check the average spread and shape.
> - For categorical columns check which categories appear and how often.

### 4.2 Internal processing

![Numeric column checking average spread and shape and categorical column checking which categories and how often two kinds of columns two kinds of checks](../images/univariate-analysis/1785738156662-94763485.png)

*The type of column numeric or categorical decides exactly which checks actually make sense.*

Under the hood describe() counts the non missing values and computes the mean standard deviation minimum maximum and the 25th 50th and 75th percentiles. The 50th percentile is the median. value_counts() groups identical values and counts each group then sorts them from most to least common. A histogram splits the numeric range into equal bins and counts how many values fall in each bin.

### 4.3 Data flow

Data flows column by column into this analysis with each column examined completely on its own before any comparison happens.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers understanding one column alone. The next lesson moves to comparing two columns together.

![This lesson covering understanding one column alone with the next lesson covering comparing two columns together](../images/univariate-analysis/1785738158134-880728303.png)

*This natural progression from one column to two is exactly how exploratory analysis typically unfolds.*

### 5.2 Component interaction

- The tabular data from Module 2 provides the columns examined here.
- pandas provides the summary functions used to check each column.
- This groundwork directly supports the bivariate analysis covered in the next lesson.

### 5.3 Scalability considerations

Univariate checks stay fast even on very large datasets since each column is scanned once. For billions of rows the same summaries are computed in SQL or Spark or on a random sample of a few lakh rows which gives nearly the same picture.

### 5.4 Where it fits in production

Automated data quality monitoring often includes univariate checks flagging when a column's typical value suddenly shifts.

---

## 6. Examples

### 6.1 Beginner example

House prices are a classic skewed column. Most homes in a city cost a similar amount but a few luxury flats cost far more. Comparing the mean with the median shows this at once.

```python
import pandas as pd

prices = pd.Series([45, 52, 48, 60, 55, 50, 58, 47, 62, 350], name="price_lakh")

print("Mean:  ", prices.mean())
print("Median:", prices.median())
print("Std:   ", round(prices.std(), 1))
print("Skew:  ", round(prices.skew(), 2))
```

Running this prints:

```text
Mean:   82.7
Median: 53.5
Std:    94.1
Skew:   3.14
```

One flat at 350 lakh pulls the mean up to 82.7 while the median stays at 53.5 which is close to what a typical home costs. A positive skew of 3.14 confirms a long right tail. When the mean and median differ a lot report the median as the typical value.

### 6.2 Intermediate example

Categorical columns need counts. Passing dropna as False shows missing values as their own row and normalize as True turns counts into shares. This also exposes spelling problems.

```python
import pandas as pd

orders = pd.Series(["UPI", "Card", "UPI", "COD", "UPI", None, "Card", "UPI", "upi", "COD"], name="payment")

print(orders.value_counts(dropna=False))
print()
print(orders.str.upper().value_counts(normalize=True).round(2))
```

Running this prints:

```text
payment
UPI     4
Card    2
COD     2
NaN     1
upi     1
Name: count, dtype: int64

payment
UPI     0.56
CARD    0.22
COD     0.22
Name: proportion, dtype: float64
```

The first table shows a missing value and a lowercase upi that would otherwise be counted as a separate payment method. After converting to upper case UPI is 56 percent of the known payments. Note that normalize drops missing values by default so the shares are out of 9 known rows not 10.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A retail chain looks at the distribution of daily sales for each store before any forecasting work. A histogram quickly shows festival days like Diwali as a cluster far to the right and shows days with zero sales that turn out to be store closures or a broken billing system. Each of these needs a decision before a model sees the data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example running univariate analysis on both a numeric and a categorical column.

```python
import pandas as pd

data = pd.DataFrame({
    "age": [25, 34, 45, 29, 52, 31, 40, 27],
    "city": ["Mumbai", "Delhi", "Mumbai", "Bangalore", "Delhi", "Mumbai", "Delhi", "Bangalore"]
})

print("Numeric column summary:")
print(data["age"].describe())

print("Categorical column frequency:")
print(data["city"].value_counts())
```

Running this prints:

```text
Numeric column summary:
count     8.000000
mean     35.375000
std       9.485892
min      25.000000
25%      28.500000
50%      32.500000
75%      41.250000
max      52.000000
Name: age, dtype: float64
Categorical column frequency:
city
Mumbai       3
Delhi        3
Bangalore    2
Name: count, dtype: int64
```

Numbers only tell part of the story. A quick plot of each column shows the shape at a glance.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

data = pd.DataFrame({
    "age": [25, 34, 45, 29, 52, 31, 40, 27],
    "city": ["Mumbai", "Delhi", "Mumbai", "Bangalore", "Delhi", "Mumbai", "Delhi", "Bangalore"]
})

fig, axes = plt.subplots(1, 2, figsize=(9, 3.5))
data["age"].plot.hist(bins=5, ax=axes[0], title="Age histogram")
data["city"].value_counts().plot.bar(ax=axes[1], title="Customers per city")
fig.tight_layout()
fig.savefig("univariate.png")
print("Saved univariate.png")
```

### 7.2 Code explanation

- describe on the age column gives the count mean standard deviation minimum quartiles and maximum in one call. The 50% row is the median.
- Here the mean of 35.4 is close to the median of 32.5 so age is not strongly skewed.
- value_counts on the city column shows how often each category appears sorted from most to least common.
- The plotting code draws a histogram for the numeric column and a bar chart for the categorical one and saves both into one image file.
- Every call looks at exactly one column at a time which is the defining trait of univariate analysis.

### 7.3 Best coding practices

- Run univariate checks on every column before moving to comparisons between columns.
- Choose the right summary describe for numeric or value_counts for categorical based on the column type.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing describe value_counts skew and quantile for quick univariate summaries.
- matplotlib for histograms box plots and bar charts of a single column.
- seaborn functions such as histplot boxplot and countplot which draw the same charts with less code.

### 8.2 Frameworks

pandas provides the core summary functions used throughout this entire module of exploratory analysis.

### 8.3 Tools

Data profiling tools such as ydata-profiling and Sweetviz generate univariate summaries and charts for every column of a dataset in one call.

### 8.4 When to use each

Run univariate analysis on every new dataset as your very first exploratory step. The next lesson covers Bivariate Analysis comparing two columns together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple fast and a natural first step for any new dataset.
- Immediately reveals obvious issues like an unexpected range of values.

### 9.2 Drawbacks

- Cannot reveal relationships between columns only their individual shapes.
- Some important patterns only appear when comparing columns together a limitation the next lesson addresses.

### 9.3 Trade-offs

Univariate analysis trades a complete picture of relationships for a fast simple understanding of each column on its own.

### 9.4 Common mistakes

- Skipping straight to comparing columns without first understanding each one individually.
- Treating ID or code columns like pincode as numeric and reading meaning into their mean.
- Reporting only the mean for a skewed column like income instead of the median.
- Forgetting dropna as False in value_counts and missing the empty values.

```python
import pandas as pd
customers = pd.DataFrame({"pincode": [400001, 110001, 560001, 400001], "city": ["Mumbai", "Delhi", "Bangalore", "Mumbai"]})
print(customers.describe(include="all"))
```

Running this prints:

```text
              pincode    city
count        4.000000       4
unique            NaN       3
top               NaN  Mumbai
freq              NaN       2
mean    367501.000000     NaN
std     187505.555473     NaN
min     110001.000000     NaN
25%     327501.000000     NaN
50%     400001.000000     NaN
75%     440001.000000     NaN
max     560001.000000     NaN
```

describe with include set to all summarises both kinds of columns. The mean pincode of 367501 is a number that points to no real place which shows why such columns must be treated as categories.

---

## 10. Best Practices

### 10.1 Industry standards

Always run univariate checks on every column before moving to any deeper analysis.

### 10.2 Optimization techniques

Use data profiling tools to produce univariate summaries for many columns at once and then read the columns that look unusual in detail.

### 10.3 Performance recommendations

Univariate checks are cheap. Run them liberally even on very wide datasets with many columns.

---

## 11. Real Company Usage

### 11.1 Google

Google's Facets Overview tool open sourced by the PAIR team shows per feature statistics and histograms for a dataset. TensorFlow Data Validation produces the same kind of per feature summary inside TFX pipelines.

### 11.2 OpenAI

The GPT-3 paper reports simple per source statistics of its training data such as the number of tokens from each dataset. Looking at one variable like document length or source at a time is how large text datasets are first understood.

### 11.3 Meta

Meta open sourced the Prophet forecasting library which models one time series at a time by splitting it into trend weekly and yearly seasonality and holiday effects. Studying that single series on its own is univariate analysis in action.

### 11.4 Netflix

Streaming services look at single variable distributions such as watch time per session. Such distributions are usually heavily right skewed which is why median values are often reported instead of means.

### 11.5 Amazon

Amazon SageMaker Data Wrangler can generate a data quality and insights report that shows a histogram and summary statistics for each column.

### 11.6 Microsoft

Power BI from Microsoft has column profiling in Power Query that shows value distribution counts of distinct and empty values and basic statistics for one column at a time.

### 11.7 Production architecture

Automated data monitoring systems commonly run univariate checks continuously flagging unexpected shifts in any single column.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run univariate analysis on every column of a real dataset. The Kaggle Titanic training file works well because Fare is strongly skewed Age has missing values and Pclass is a number that behaves like a category.

### 12.2 Step-by-step implementation

1. Load a real dataset with both numeric and categorical columns.
2. Run describe on every numeric column and compare the mean with the median.
3. Run value_counts with dropna as False on every categorical column.
4. Draw a histogram for each numeric column and a bar chart for each categorical column.
5. Write a short note on each column covering its typical value spread missing values and anything odd.

### 12.3 Production-ready approach

A production-ready approach automates univariate checks for every new dataset catching unexpected shifts before they cause downstream problems.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is running numeric summaries on columns that are really categories such as IDs pincodes or class numbers and then reading meaning into their mean.

### 13.2 Debugging techniques

If a summary looks strange check the column's dtype. A numeric column stored as text will not appear in describe at all and a category stored as numbers will appear when it should not.

### 13.3 Monitoring

Track univariate summaries over time watching for sudden unexpected shifts in any single column.

### 13.4 Logging

Log the univariate summary of key columns for every new dataset your pipeline processes.

### 13.5 Security

Be mindful when sharing univariate summaries since even simple averages can sometimes reveal sensitive information.

### 13.6 Cost optimization

Univariate checks are extremely cheap so there is no reason to skip them even on very large datasets.

---

## 14. Summary

### 14.1 Key takeaways

- Univariate analysis examines a single column completely on its own.
- Numeric and categorical columns each need their own kind of summary check.
- This is the natural first step of any exploratory data analysis.

### 14.2 Important points to remember

- Always understand each column individually before comparing columns to each other.
- Use describe for numeric columns and value_counts for categorical ones.
- This groundwork directly supports the bivariate analysis covered next.

### 14.3 Quick revision

Univariate analysis examines one column at a time checking its typical value spread or frequency before any comparison happens. The next lesson covers Bivariate Analysis comparing two columns together to find relationships between them.

