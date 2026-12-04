# Statistical Summary

*AI Engineer › Machine Learning Fundamentals › Exploratory Data Analysis (EDA)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/statistical-summary

The previous lesson looked at three or more columns together through pair plots and pivot tables. This lesson goes back to single numbers. You already met the mean and median in the statistics part of the course. Here the focus is on using a summary of every column to make machine learning decisions before any model is trained.

![Raw data condensed into mean median and standard deviation as a compact summary](../images/statistical-summary/1785841466610-305222729.png)

*This is exactly what a statistical summary provides: a small set of numbers that describe the shape of a much larger dataset.*

---

## 1. Introduction

### 1.1 What is it?

A statistical summary is a small set of numbers that describes each column of a dataset. For numeric columns it covers the center with mean and median. It covers the spread with standard deviation and the interquartile range. It covers the range with minimum and maximum. For categorical columns it covers the number of distinct values and the most frequent value. Together with the count of missing values these numbers form the first health report of a dataset.

### 1.2 Why does it exist?

Looking at thousands of individual values is impractical. A summary compresses each column into a few numbers you can read in seconds. More importantly it surfaces problems that would quietly hurt a model such as a column with missing values or a price column with one absurd entry or an ID column that is accidentally numeric.

### 1.3 Why should you learn it?

Almost every preprocessing choice in the coming modules starts from these numbers. Skewed columns may need a log transformation. Columns on very different scales need standardization. High cardinality categories need a different encoding than low cardinality ones. A summary tells you which of these apply before you write any preprocessing code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A school report card turns a whole term of tests into a few grades. A teacher reading a class summary does something similar. If the class average is 66 but the median is 55 a few toppers are pulling the average up. If the lowest mark is minus 5 someone made a data entry error. A statistical summary gives you that same quick sense for every column of a dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending team is about to train a default prediction model on loan applications. Before training they run a summary. It shows that income has missing values and that loan amounts have a mean far above the median because of a few very large business loans. It also shows that the default rate is 40 percent in this sample. Each of these facts changes how the model should be built.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Models do not complain about strange data. They simply learn from it. A summary is the cheapest way to catch impossible values and heavy skew and missing data and imbalanced labels before they become a bad model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Mean | The sum of the values divided by the count. Sensitive to extreme values |
| Median | The middle value after sorting. Not moved much by extreme values |
| Standard deviation | The typical distance of values from the mean. pandas uses the sample version with n minus 1 |
| Quartiles | The 25th and 50th and 75th percentiles that split sorted data into four parts |
| Interquartile range IQR | The 75th percentile minus the 25th percentile. The spread of the middle half of the data |
| Skewness | A number that shows how lopsided a distribution is. Positive means a long right tail |
| Cardinality | The number of distinct values in a categorical column |

### 3.2 Fundamental principles

No single number tells the whole story. The mean and median together tell you about skew. The standard deviation and IQR together tell you whether spread comes from the whole column or from a few extreme points. Count and missing values tell you how much of the column you can trust.

![Mean and median standard deviation and min max and quartiles as the key numbers in a statistical summary](../images/statistical-summary/1785740402747-788982611.png)

*These few numbers together capture the center the spread and the range of a column of data.*

### 3.3 Important components

- Measures of center such as mean and median.
- Measures of spread such as standard deviation and IQR and range.
- Measures of shape such as skewness.
- Completeness such as count and missing values.
- Categorical summaries such as unique count and the most frequent value with its frequency.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run describe() on the numeric columns and read count and mean and median and min and max.
> - Check the count row against the number of rows to find missing values.
> - Compare mean and median and look at skew() to find lopsided columns.
> - Check min and max for impossible values such as negative ages.
> - Summarise categorical columns for cardinality and the dominant category.
> - Group the summary by the target to see which columns differ between classes.

### 4.2 Internal processing

![Normal data where the mean is close to the median versus skewed data where the mean is far from the median](../images/statistical-summary/1785740404145-459701757.png)

*A large gap between the mean and median is one of the quickest signs that a column is skewed rather than evenly spread.*

### 4.3 Data flow

Each column of raw values is reduced to a handful of numbers. Those numbers are compared with what makes sense for the domain. The result is a short list of actions such as fill missing income or cap extreme loan amounts or log transform price. That list feeds the cleaning and feature scaling steps.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A statistical summary sits right at the start of a modelling workflow. Raw data comes in. The summary flags problems. Cleaning and transformations fix them. The same summary is then saved as a reference so future data can be compared against it.

### 5.2 Component interaction

- Extreme min and max values found here lead to outlier handling which you saw in the Data Cleaning part of the course.
- Large gaps between mean and median point to the log and power transformations in Module 5 Feature Scaling.
- Very different standard deviations across columns are the reason scaling methods such as standardization exist.
- The next lesson on covariance analysis builds on the variance you see here by measuring how two columns vary together.

### 5.3 Scalability considerations

Count and mean and standard deviation and min and max can all be computed in a single pass through the data. Exact medians and quantiles need sorting or more memory which matters for billions of rows. Warehouses and Spark therefore offer approximate quantile functions such as approxQuantile in Spark and approx_percentile in Spark SQL that trade a tiny error for speed.

### 5.4 Where it fits in production

In production the summary of the training data is stored. Each new batch of data gets the same summary. If the mean or missing rate of a column moves far from the training reference the team is alerted. This is one of the simplest forms of data drift monitoring.

---

## 6. Examples

### 6.1 Beginner example

Start with one column of ten exam scores. The mean and median are close so the scores are roughly balanced. One student scored 98 but it is not extreme enough to pull the mean far.

```python
import pandas as pd

scores = pd.Series([45, 52, 58, 61, 64, 67, 70, 72, 75, 98])
print("Mean:", scores.mean())
print("Median:", scores.median())
print("Std:", round(scores.std(), 2))
print("Range:", scores.max() - scores.min())
```

```text
Mean: 66.2
Median: 65.5
Std: 14.48
Range: 53
```

Now look at flat prices in lakh rupees where one luxury penthouse sits in the data. The mean jumps far above the median. skew() confirms a long right tail and the IQR rule flags the penthouse.

Comparing the mean and median of a column of house prices to spot signs of skew caused by a few very expensive homes.

```python
import pandas as pd

prices_lakh = pd.Series([42, 48, 51, 55, 58, 60, 63, 67, 72, 450])
print("Mean:", prices_lakh.mean())
print("Median:", prices_lakh.median())
print("Skew:", round(prices_lakh.skew(), 2))

q1, q3 = prices_lakh.quantile([0.25, 0.75])
iqr = q3 - q1
upper_fence = q3 + 1.5 * iqr
print("IQR:", iqr, "Upper fence:", upper_fence)
print("Above fence:", prices_lakh[prices_lakh > upper_fence].tolist())
```

```text
Mean: 96.6
Median: 59.0
Skew: 3.13
IQR: 14.0 Upper fence: 87.0
Above fence: [450]
```

The mean of 96.6 is far above the median of 59. Any model or report that uses the mean here would describe a flat that hardly anyone buys. The IQR fence of 87 lakh correctly flags only the penthouse.

> 💡 **Real-world production example**
> 
> Payment companies track daily summaries of transaction amounts and counts per merchant. If the median transaction for a merchant suddenly doubles or the share of missing fields jumps the data or the merchant behaviour has changed. Such summary checks are a cheap first line of monitoring before any model based fraud detection runs.

> 💡 **Real-world production example**
> 
> Financial institutions monitor daily statistical summaries of transaction amounts since a sudden shift in these numbers can be an early warning of a problem.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example summarises a small loan dataset the way you would on a real project. It covers numeric and categorical columns and missing values and skew and a comparison across the target.

```python
import numpy as np
import pandas as pd

loans = pd.DataFrame({
    "income_k": [25, 32, 41, 38, 55, 60, 120, 29, 47, np.nan],
    "loan_amount_k": [100, 150, 200, 120, 300, 250, 900, 90, 180, 160],
    "city": ["Pune", "Delhi", "Pune", "Jaipur", "Delhi", "Pune", "Mumbai", "Jaipur", "Delhi", "Pune"],
    "defaulted": [1, 0, 0, 1, 0, 0, 0, 1, 0, 1],
})

print(loans.describe().round(1))
print()
print(loans["city"].describe())
print()
print("Missing values:")
print(loans.isna().sum())
print()
print("Skew:")
print(loans[["income_k", "loan_amount_k"]].skew().round(2))
print()
print("Mean by default status:")
print(loans.groupby("defaulted")[["income_k", "loan_amount_k"]].mean().round(1))
```

```text
       income_k  loan_amount_k  defaulted
count       9.0           10.0       10.0
mean       49.7          245.0        0.4
std        28.8          239.3        0.5
min        25.0           90.0        0.0
25%        32.0          127.5        0.0
50%        41.0          170.0        0.0
75%        55.0          237.5        1.0
max       120.0          900.0        1.0

count       10
unique       4
top       Pune
freq         4
Name: city, dtype: object

Missing values:
income_k         1
loan_amount_k    0
city             0
defaulted        0
dtype: int64

Skew:
income_k         2.13
loan_amount_k    2.74
dtype: float64

Mean by default status:
           income_k  loan_amount_k
defaulted                         
0              59.2          330.0
1              30.7          117.5
```

### 7.2 Code explanation

- describe() covers only numeric columns by default. Note that income_k has a count of 9 while the others have 10 which reveals one missing value.
- The mean of loan_amount_k is 245 while the median shown as 50% is 170. The 900 loan drags the mean up and skew of 2.74 confirms a long right tail.
- describe() on the city column gives count and unique and top and freq. Pune appears 4 times out of 10.
- The mean of the defaulted column is 0.4 which means 40 percent of rows are defaults. The mean of a 0 or 1 column is always the share of ones.
- Grouping by defaulted shows that defaulters have much lower average income. That is a hint that income will be a useful feature.

### 7.3 Best coding practices

- Run describe() on every new dataset and on train and test splits separately to see if they differ.
- Report the median and IQR alongside the mean and standard deviation for skewed columns.
- Summarise categorical columns too since describe() skips them by default.
- Round summaries for reading but keep full precision for any value you store as a monitoring reference.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for describe() and quantile() and skew() and value_counts() and groupby summaries.
- NumPy for fast mean and median and std and percentile on arrays. Note that np.std uses n by default while pandas std uses n minus 1.
- SciPy for scipy.stats.describe and other summary functions such as kurtosis.

### 8.2 Frameworks

For larger data Spark DataFrames provide describe() and summary() which also include approximate percentiles. SQL warehouses offer AVG and STDDEV and approximate percentile functions so summaries can run where the data lives.

### 8.3 Tools

Profiling tools such as ydata-profiling and Sweetviz create a full report for every column in one call. They include missing counts and histograms and warnings for skewed or constant columns. They are useful for a first look at a wide dataset but read the numbers yourself rather than just the warnings.

### 8.4 When to use each

| Situation | Good choice |
|---|---|
| Quick look at a new DataFrame | df.describe() and df.isna().sum() |
| Skewed numeric column | median and quantile and skew |
| Categorical column | value_counts and nunique |
| Wide dataset with many columns | ydata-profiling report |
| Data too large for one machine | Spark summary or warehouse SQL |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a fast easy-to-share overview of an entire column of data.
- Makes it easy to compare different datasets or different time periods at a glance.

### 9.2 Drawbacks

- A few summary numbers cannot capture every detail about the shape of the data.
- The mean can be misleading on its own when a dataset contains extreme values.

### 9.3 Trade-offs

A statistical summary is quick to compute and easy to share. It trades away the full shape of the data. Two columns can have the same mean and standard deviation yet look completely different when plotted. Anscombe's quartet is the classic demonstration. So pair a summary with a histogram or box plot for any column that matters.

### 9.4 Common mistakes

- Trusting the mean alone on a skewed column such as income or price.
- Missing that the count row is lower than the number of rows which means missing values.
- Treating an ID or pin code column as a real number just because describe() summarised it.
- Summarising the full dataset including the test split and then using those numbers to transform training data which leaks test information.

---

## 10. Best Practices

### 10.1 Industry standards

A common habit in teams is to save the training data summary next to the model. It becomes the reference for later drift checks and helps anyone who inherits the model understand the data it learned from.

### 10.2 Optimization techniques

Summarise by segment and not only overall. Split by target class and by city or time period. A column whose summary differs sharply between classes is a promising feature. A column whose summary differs between time periods may be drifting.

### 10.3 Performance recommendations

Compute summaries with vectorised pandas methods instead of Python loops. For very large tables push the work into the database or use approximate quantiles.

---

## 11. Real Company Usage

### 11.1 Google TFX

TensorFlow Data Validation from Google computes summary statistics for every feature in a dataset. These statistics drive its schema inference and its checks for anomalies and drift between training and serving data.

### 11.2 Amazon Deequ

Deequ is an open source library from Amazon that runs on Spark. It computes metrics such as completeness and mean and approximate quantiles over large datasets and lets teams write checks on them.

### 11.3 Great Expectations

Great Expectations is a widely used open source tool where you declare expectations such as the mean of a column staying between two values. Its checks are built on the same summary numbers described in this lesson.

### 11.4 Anscombe's quartet

Statistician Francis Anscombe built four small datasets in 1973 that share nearly the same mean and variance and correlation yet look completely different when plotted. It is still the standard warning that summaries must be paired with charts.

### 11.5 ydata-profiling

ydata-profiling formerly called pandas-profiling generates an HTML report of summary statistics for every column of a DataFrame. Many data scientists run it as the first step on a new dataset.

### 11.6 Spark

Apache Spark DataFrames offer describe() and summary() for count and mean and stddev and min and max and approximate percentiles. This lets the same first look run on datasets far bigger than one machine can hold.

### 11.7 Production architecture

A typical production setup computes a summary profile of the training data and stores it. Each new batch of incoming data is profiled the same way and compared against that reference. Large differences trigger alerts before the model makes many bad predictions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Summarise the Titanic dataset or any loan dataset from Kaggle and write down the preprocessing decisions the summary suggests.

### 12.2 Step-by-step implementation

1. Load the dataset with pandas and print df.shape.
2. Run df.describe() and df.isna().sum() and note every column with missing values.
3. Compare mean and median for each numeric column and compute skew().
4. Run value_counts() on each categorical column and note the cardinality.
5. Group by the target and compare the means of each numeric column.
6. Write five preprocessing decisions such as fill Age with the median or log transform Fare.

### 12.3 Production-ready approach

A production-ready approach saves the training summary as a JSON file next to the model. A scheduled job profiles each new batch and fails or alerts when a column's missing rate or median moves outside an agreed range.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a numeric column stored as text. A price column with values like 1,200 or a stray NA string becomes an object column. describe() then skips it silently. Convert with pd.to_numeric with errors set to coerce and check how many values became NaN.

### 13.2 Debugging techniques

If a summary looks wrong check df.dtypes first. Then look at the rows with the minimum and maximum values using nsmallest and nlargest. Unexpected values such as 0 or 999999 often turn out to be placeholders for missing data.

### 13.3 Monitoring

Track key summary statistics over time watching for sudden shifts that might signal a data problem.

### 13.4 Logging

Log statistical summaries alongside each dataset version making changes over time easy to trace.

### 13.5 Security

Summaries of small groups can reveal individual values. An average salary for a team of two lets each person work out the other's salary. Suppress or merge very small groups before sharing summaries outside the team.

### 13.6 Cost optimization

A quick statistical summary check can catch a data problem early saving significant wasted compute later.

---

## 14. Summary

### 14.1 Key takeaways

- A statistical summary compresses a column of data into a few key numbers.
- Mean median standard deviation and quartiles together describe the center spread and shape of data.
- A gap between mean and median is a quick sign of skewed data.

### 14.2 Important points to remember

- Always run a statistical summary early when exploring a new dataset.
- Compare the mean and median together rather than trusting either alone.
- Compute summaries on the training split and store them as a reference for monitoring.

### 14.3 Quick revision

A statistical summary describes each column with a few numbers covering center and spread and shape and completeness. Use it to find missing values and skew and impossible values and to compare classes. The next lesson covers covariance analysis which measures how two numeric columns vary together.

