# Z-Score Method

*AI Engineer › Machine Learning Fundamentals › Anomaly Detection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/z-score-method

The previous module covered finding hidden relationships between items. This module moves to a different unsupervised task: finding the data points that do not belong. It starts with the simplest tool for the job: the Z-Score Method.

![A point measured by its distance from the mean in standard deviations beyond a threshold marked anomaly](../images/z-score-method/1785842127818-789668381.png)

*The z-score method flags a point when it sits too many standard deviations away from the mean.*

---

## 1. Introduction

### 1.1 What is it?

The Z-Score Method flags a value as an anomaly when it is unusually far from the mean. Distance is measured in standard deviations. The z-score of a value x is z = (x - mean) / standard deviation. A z-score of 0 means the value equals the mean. A z-score of 3 means it is three standard deviations above the mean.

### 1.2 Why does it exist?

Many anomalies are simply extreme values in one column: a ₹5 lakh payment from an account that usually spends ₹500 or a temperature reading of 140 degrees from a sensor that normally reads 70. You do not need a machine learning model to catch these. A mean and a standard deviation are enough and they are cheap to compute and easy to explain.

### 1.3 Why should you learn it?

You already met the z-score in the Standardization lesson of Module 5 where it was used to rescale features. Here the same number becomes a detector. It is also the baseline every fancier method in this module should beat. If a simple z-score rule catches the problem you do not need a heavier model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adult heights in India average around 165 cm with a standard deviation of roughly 7 cm for men. A reading of 230 cm is (230 - 165) / 7 which is about 9 standard deviations above the mean. You would immediately suspect a typing error in the form. The Z-Score Method makes this gut feeling precise and repeatable.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A payments team sees about 1,000 UPI transactions an hour from a group of small shops. Most bills are around ₹1,200. They want a quick rule that flags unusually large or unusually small amounts for a human to review before the money settles. A z-score rule with a threshold of 3 does this in a few lines of code.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Teams need a first line of defence that is fast and transparent. A z-score alert can run on every new value in real time and anyone can understand why a value was flagged: it was more than three standard deviations from normal.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Mean | The average value. It marks the centre of the data |
| Standard deviation | A measure of how spread out values are around the mean |
| Z-score | How many standard deviations a value is from the mean. Positive above the mean and negative below it |
| Threshold | The cutoff on the absolute z-score beyond which a value is flagged. 3 is a common default |
| Masking | When extreme values inflate the mean and standard deviation so much that they hide themselves |

### 3.2 Fundamental principles

The method rests on the normal distribution from the Statistics and Probability part of this course. For normally distributed data about 68 percent of values lie within 1 standard deviation of the mean and about 95 percent within 2 and about 99.7 percent within 3. So a value beyond 3 standard deviations should appear only about 3 times in every 1,000 normal values. That rarity is what makes it suspicious.

![Subtracting the mean from the value dividing by the standard deviation resulting in the Z-score](../images/z-score-method/1785749093554-974889684.png)

*Subtract the mean and divide by the standard deviation. That single formula is the whole method.*

### 3.3 Important components

- The mean which marks the typical value.
- The standard deviation which says how much normal values usually vary.
- The threshold. 3 is common. 2 or 2.5 catches more but raises more false alarms.
- Optionally a robust version that uses the median and the median absolute deviation instead of the mean and standard deviation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick one numeric column such as transaction amount.
> - Compute its mean and standard deviation on data you believe is mostly normal.
> - Compute the z-score of every value.
> - Flag values whose absolute z-score is above the threshold.
> - Send flagged values for review rather than deleting them.

### 4.2 Internal processing

![A Z-score within the normal range and a Z-score beyond a chosen threshold together deciding what counts as an anomaly](../images/z-score-method/1785749095079-853165439.png)

*Values inside the threshold pass. Values beyond it in either direction are flagged.*

### 4.3 Data flow

Raw values go in. Two summary numbers come out of the reference data. Each new value is turned into a z-score with those two numbers and compared against the threshold. In a live system the mean and standard deviation are often computed over a rolling window such as the last 7 days so the baseline follows slow changes.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The Z-Score Method looks at one feature at a time. The next lesson covers Isolation Forest which looks at many features together and does not assume a bell-shaped distribution.

![This lesson covering simple one feature at a time with the next lesson covering handles many features together](../images/z-score-method/1785749096619-293806959.png)

*The z-score works on one column at a time. Isolation Forest is the next step for many columns together.*

### 5.2 Component interaction

- It reuses the standard deviation from the Statistics and Probability part of the course and the standardization formula from Module 5.
- It is a fast first-pass check that can run before heavier detectors so they only see the remaining data.
- Isolation Forest in the next lesson catches anomalies that only show up when several features are combined.

### 5.3 Scalability considerations

The method needs only a running count and sum and sum of squares so it can be updated one value at a time. That makes it cheap enough to run on millions of values per second in a streaming job. The median based robust version needs a sort or an approximate quantile sketch which costs a little more.

### 5.4 Where it fits in production

Z-score rules are common as the first alert layer in monitoring: request latency or error rates or order counts compared against their recent average. Anything they flag can then go to a richer model or a human.

---

## 6. Examples

### 6.1 Beginner example

Here is a trap that catches many beginners. With only 7 values and one huge outlier the outlier pulls up both the mean and the standard deviation:

```python
import pandas as pd

data = pd.DataFrame({"transaction_amount": [50, 60, 55, 45, 65, 5000, 58]})

mean = data["transaction_amount"].mean()
std_dev = data["transaction_amount"].std()
data["z_score"] = ((data["transaction_amount"] - mean) / std_dev).round(2)

print(data)
print("Flagged with |z| > 3:", (data["z_score"].abs() > 3).sum())
```

Output:

```text
   transaction_amount  z_score
0                  50    -0.38
1                  60    -0.38
2                  55    -0.38
3                  45    -0.38
4                  65    -0.37
5                5000     2.27
6                  58    -0.38
Flagged with |z| > 3: 0
```

The ₹5,000 payment is obviously wrong yet its z-score is only 2.27 and nothing is flagged. This is masking. With n values and the sample standard deviation no z-score can ever exceed (n - 1) divided by the square root of n. For n = 7 that limit is 6 / 2.65 which is about 2.27. A threshold of 3 can never fire on 7 values. Use the z-score on larger samples or switch to the robust version shown next.

### 6.2 Intermediate example

First see how the threshold changes the number of flags on 1,000 transactions with three planted anomalies:

```python
import numpy as np
import pandas as pd
from scipy import stats

rng = np.random.default_rng(42)
amounts = rng.normal(loc=1200, scale=150, size=1000).round(0)
amounts[[10, 500, 900]] = [3000, 2800, 100]
z = np.abs(stats.zscore(amounts, ddof=1))

for threshold in [2.0, 2.5, 3.0, 3.5]:
    print(f"|z| > {threshold}: {int((z > threshold).sum())} flagged")
```

Output:

```text
|z| > 2.0: 26 flagged
|z| > 2.5: 9 flagged
|z| > 3.0: 4 flagged
|z| > 3.5: 3 flagged
```

A threshold of 2 flags 26 values though only 3 were planted. Most of those are normal values in the tails because about 5 percent of normal data lies beyond 2 standard deviations. A threshold of 3 flags 4 values: the 3 planted ones and one normal value. Now fix the small sample case with the modified z-score. It uses the median and the median absolute deviation or MAD which outliers cannot drag around. The 0.6745 factor and the 3.5 cutoff come from Iglewicz and Hoaglin.

```python
import numpy as np
import pandas as pd

data = pd.DataFrame({"transaction_amount": [50, 60, 55, 45, 65, 5000, 58]})
x = data["transaction_amount"]

median = x.median()
mad = (x - median).abs().median()
data["modified_z"] = (0.6745 * (x - median) / mad).round(2)
data["is_anomaly"] = data["modified_z"].abs() > 3.5

print("median:", median, "MAD:", mad)
print(data)
```

Output:

```text
median: 58.0 MAD: 7.0
   transaction_amount  modified_z  is_anomaly
0                  50       -0.77       False
1                  60        0.19       False
2                  55       -0.29       False
3                  45       -1.25       False
4                  65        0.67       False
5                5000      476.20        True
6                  58        0.00       False
```

The median and MAD ignore the outlier completely so the ₹5,000 payment now scores 476 and is flagged while the normal payments stay close to zero.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Factories have used this idea for about a hundred years. Walter Shewhart's control charts at Bell Labs in the 1920s drew limits at the mean plus and minus three standard deviations of a process measurement. A point outside the limits triggers an investigation of the machine. Modern sensor monitoring uses the same three sigma rule on live readings.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example scores 1,000 transaction amounts with SciPy's zscore function and flags anything beyond 3 standard deviations.

```python
import numpy as np
import pandas as pd
from scipy import stats

rng = np.random.default_rng(42)
amounts = rng.normal(loc=1200, scale=150, size=1000).round(0)
amounts[[10, 500, 900]] = [3000, 2800, 100]
data = pd.DataFrame({"amount": amounts})

data["z_score"] = stats.zscore(data["amount"], ddof=1)
data["is_anomaly"] = data["z_score"].abs() > 3

print("mean:", round(data["amount"].mean(), 1), "std:", round(data["amount"].std(), 1))
print("flagged:", int(data["is_anomaly"].sum()))
print(data[data["is_anomaly"]].round(2))
```

Output:

```text
mean: 1197.6 std: 170.3
flagged: 4
     amount  z_score  is_anomaly
10   3000.0    10.59        True
500  2800.0     9.41        True
900   100.0    -6.45        True
949   653.0    -3.20        True
```

### 7.2 Code explanation

- stats.zscore with ddof=1 uses the sample standard deviation which matches pandas .std(). NumPy's default is ddof=0 so the two can differ slightly.
- The three planted values 3000 and 2800 and 100 get huge z-scores and are flagged.
- Row 949 with ₹653 is a normal value that happens to sit in the far tail. With 1,000 normal values you should expect two or three such false alarms at a threshold of 3. That is why flags go to review rather than automatic blocking.

### 7.3 Best coding practices

- Compute the mean and standard deviation on clean reference data and then score new data with them. Otherwise a burst of anomalies shifts the baseline and hides itself.
- Use at least a few dozen values. For small samples use the median and MAD version.
- Flag for review. Never silently delete flagged rows because some will be real but rare events.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for mean and std on columns and rolling windows with .rolling().
- SciPy for stats.zscore and for distribution checks.
- NumPy for fast vectorised z-scores on large arrays.

### 8.2 Frameworks

Monitoring stacks support z-score rules directly. In Prometheus you can compute a z-score in a query with avg_over_time and stddev_over_time and alert when it crosses a threshold. Data quality libraries also include checks that a column's values stay within a number of standard deviations.

### 8.3 Tools

Histograms and box plots from the Data Visualization part of the course show whether a column looks roughly bell shaped before you trust a z-score rule on it.

### 8.4 When to use each

Use the plain z-score for roughly symmetric single columns with plenty of data. Use the modified z-score for small samples or when outliers are already present in the reference data. Use a log transform first for strongly skewed values such as prices or incomes. Move to Isolation Forest when anomalies depend on several columns together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Very simple to compute and explain to non-technical colleagues.
- Runs in constant time per value so it works on streams.
- Needs no labelled anomalies and no training.

### 9.2 Drawbacks

- Looks at one feature at a time and misses unusual combinations such as a normal amount at a very unusual hour.
- Assumes a roughly normal distribution. On skewed data it raises too many alarms on the long side and too few on the short side.
- Mean and standard deviation are themselves pulled by outliers which causes masking.

### 9.3 Trade-offs

The z-score buys speed and transparency at the cost of coverage. It cannot see multi-feature patterns and it trusts statistics that outliers can distort. Many teams keep it as a cheap first layer and add a multi-feature model behind it.

### 9.4 Common mistakes

- Using a threshold of 3 on a handful of values where it can never fire.
- Applying it to heavily skewed data such as incomes without a log transform first.
- Recomputing the baseline on data that already contains the anomaly you are trying to catch.

---

## 10. Best Practices

### 10.1 Industry standards

Fix the reference window and threshold in writing and review them with the people who act on the alerts. A threshold of 3 is a starting point and not a law.

### 10.2 Optimization techniques

Log transform positive skewed features before scoring using the transformations from Module 5. Use the median and MAD when the baseline data may contain outliers.

### 10.3 Performance recommendations

Pair the z-score with a multi-feature detector such as Isolation Forest. Let the z-score catch the obvious extremes in real time and let the heavier model look at combinations on a schedule.

---

## 11. Real Company Usage

### 11.1 Manufacturing control charts

Walter Shewhart introduced control charts at Bell Labs in the 1920s. Limits at three standard deviations around the process mean are still the default in statistical process control and Six Sigma programmes.

### 11.2 GitLab and Prometheus

GitLab's infrastructure team published a blog post in 2019 on detecting anomalies in their Prometheus metrics. They computed z-scores of request rates against a one week average and standard deviation and alerted on large values.

### 11.3 Twitter

Twitter open sourced its AnomalyDetection package in 2015. It is built on the Generalized ESD test which repeatedly computes a z-score like statistic and removes the most extreme value. Twitter added seasonal decomposition and the median so it works on noisy time series.

### 11.4 Laboratory data

Grubbs' test is used in laboratories to decide if one measurement in a sample is an outlier. Its test statistic is simply the largest absolute z-score in the sample compared against a critical value that depends on the sample size.

### 11.5 Payments and banking

Banks and payment apps commonly run simple per-customer statistical rules such as an amount far above the customer's usual spend as a first layer before their machine learning fraud models.

### 11.6 Cloud monitoring

Cloud dashboards let engineers set alerts on how far a metric moves from its recent average. A z-score rule is the simplest way to express such an alert and it is often the first one a team writes.

### 11.7 Production architecture

The usual production shape is a streaming job that keeps a rolling mean and standard deviation per metric and emits an alert when the absolute z-score crosses the threshold. Alerts go to a queue for review together with the baseline values used.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a z-score alert for daily sales of each product in a store dataset such as the Kaggle Store Sales or any CSV of daily orders.

### 12.2 Step-by-step implementation

1. Load the data and pick one numeric column such as daily units sold for one product.
2. Compute the mean and standard deviation on the first 60 days and z-scores for the remaining days.
3. Flag days with an absolute z-score above 3 and also compute the modified z-score for comparison.
4. Look at each flagged day and check the calendar. Festival days such as Diwali often explain spikes that are real and not errors.

### 12.3 Production-ready approach

A production version stores the baseline window and threshold in config. It recomputes the baseline on a schedule and sends flagged values with their z-score and baseline to a review queue rather than acting on them automatically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is masking: computing the mean and standard deviation on the same small batch that contains the outlier. The second is applying the rule to skewed data without a log transform.

### 13.2 Debugging techniques

When flags look wrong plot a histogram of the column. A long right tail means you should transform first. Then print the mean and standard deviation used and check if a few huge values inflated them.

### 13.3 Monitoring

Track the share of values flagged each day. A sudden jump usually means a real incident or a broken upstream pipeline. A drop to zero may mean the baseline has been polluted.

### 13.4 Logging

Log the threshold and the mean and standard deviation used with every alert. Without them nobody can later tell why a value was flagged.

### 13.5 Security

An attacker who knows the threshold can keep each fraudulent payment just under it. Combine the z-score with count based rules and multi-feature models so a single public number is not the only gate.

### 13.6 Cost optimization

The Z-Score Method is almost free to run. Use it to filter out the obvious cases cheaply so expensive models only score what is left.

---

## 14. Summary

### 14.1 Key takeaways

- A z-score is (value - mean) / standard deviation.
- Values with an absolute z-score above a threshold such as 3 are flagged.
- It works on one feature at a time and assumes roughly normal data.
- Outliers inflate the mean and standard deviation and can hide themselves.

### 14.2 Important points to remember

- With n values the largest possible z-score is (n - 1) divided by the square root of n.
- Use the median and MAD based modified z-score for small or dirty samples.
- Transform skewed data first and send flags for review.

### 14.3 Quick revision

The Z-Score Method flags values that are many standard deviations from the mean. It is fast and easy to explain but it looks at one feature at a time and can be fooled by the outliers it is hunting. The next lesson covers Isolation Forest which handles many features together.

