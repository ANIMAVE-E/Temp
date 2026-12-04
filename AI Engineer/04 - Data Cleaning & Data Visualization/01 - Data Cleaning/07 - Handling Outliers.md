# Handling Outliers

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/handling-outliers

The previous lesson covered handling invalid values: catching values that don't make logical sense. This lesson covers handling outliers. An outlier is a value that is possible but sits far away from the rest of the data.

![A value that is technically valid but far outside the normal range handled by deciding how to treat that extreme value resulting in analysis no longer distorted by a rare extreme case](../images/handling-outliers/1785920527513-385092887.png)

*This is exactly what handling outliers does: deciding how to treat a value that is valid but far outside the normal range.*

---

## 1. Introduction

### 1.1 What is it?

Handling outliers means finding values that sit far outside a dataset's typical range and then deciding how to treat them. Most outliers are real but rare events like a bulk order. Some turn out to be data errors like an extra zero typed by mistake. Part of the job is telling the two apart.

### 1.2 Why does it exist?

Handling outliers exists because a single extreme value even a genuine one can heavily distort statistics like an average making the whole dataset look different than it really is.

### 1.3 Why should you learn it?

Linear regression and k-means and plain averages are all pulled hard by a few extreme points. Deleting those points blindly can be just as bad because they may be the most important rows like fraud or a sudden spike in demand. You need a clear method to detect outliers and a reason for every decision you make about them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> One extremely high salary in a small group can pull the average salary far above what almost everyone actually earns. Handling outliers decides deliberately whether to let a value like that influence the analysis or treat it separately.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's average order value looked unusually high because a handful of genuinely large bulk orders skewed the number. Handling those outliers separately gave a more representative picture of typical customer behavior.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Handling invalid values covered in the previous lesson catches values that are simply wrong. Outliers instead are genuinely valid just rare requiring a more careful deliberate decision rather than automatic correction.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Outlier | A valid value that sits far outside a dataset's typical range |
| IQR | The interquartile range the spread of the middle 50 percent of values |
| Z-score | A measure of how many standard deviations a value is from the mean |

### 3.2 Fundamental principles

An invalid value covered previously is logically impossible and clearly wrong. An outlier instead is logically possible but extremely rare compared to the rest of the data.

![Invalid value covered previously being logically impossible and clearly wrong compared with an outlier being logically possible but extremely rare compared to the rest of the data](../images/handling-outliers/1785920530363-559999855.png)

*This comparison shows exactly what makes an outlier different from an invalid value: it is genuinely possible just unusual.*

### 3.3 Important components

- A typical range describing where most values in the field normally fall.
- Outlier detection identifying values that fall far outside that typical range.
- A handling decision choosing to keep adjust or remove each detected outlier.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Measure the typical range of values for a field.
> - Identify values far outside that typical range.
> - Decide whether each outlier is a genuine rare event or a data error.
> - Keep adjust or remove the outlier based on that decision.

### 4.2 Internal processing

You measure the typical range of values for a field identify values far outside it decide whether each is a genuine rare event or a data error and then keep adjust or remove it based on that decision.

![Measuring the typical range of values for a field identifying values far outside that typical range deciding whether each outlier is a genuine rare event or a data error keeping adjusting or removing the outlier based on that decision](../images/handling-outliers/1785920532416-761599682.png)

*This flow is exactly the practical process behind handling an extreme value deliberately not automatically.*

### 4.3 Data flow

Common outlier detection methods include the IQR method using the spread of the middle 50 percent of values the z-score measuring how many standard deviations away a value is and visual inspection spotting extreme points on a plot.

![Common outlier detection methods including IQR method using the spread of the middle 50 percent of values z-score measuring how many standard deviations away a value is and visual inspection spotting extreme points on a plot](../images/handling-outliers/1785920534383-662706839.png)

*Recognizing these methods together is exactly what a developer needs to reliably detect outliers in a real dataset.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset where a rare extreme value could distort analysis has its typical range measured and outliers identified against it. Each outlier is reviewed and handled based on whether it is real or an error so analysis reflects the data accurately without distortion.

![A dataset where a rare extreme value could distort analysis typical range measured and outliers identified against it each outlier reviewed and handled based on whether it is real or an error analysis reflecting the data accurately without distortion from extreme values](../images/handling-outliers/1785920536551-874557818.png)

*This end-to-end view is exactly how handling outliers fits into a real dataset at risk of distortion from extreme values.*

### 5.2 Component interaction

- The next lesson covers data type conversion making sure every column uses the correct data type.
- This builds directly on handling invalid values covered in the previous lesson.
- It also connects to box plots in the Matplotlib module and outlier visualization in the Statistical Visualization module later in this course. Both help you spot outliers visually.

### 5.3 Scalability considerations

Statistical outlier detection methods like IQR or z-score scale well to large datasets unlike manually inspecting every value one by one.

### 5.4 Where it fits in production

Production data pipelines flag statistical outliers automatically routing them for review rather than letting them silently distort downstream analysis.

---

## 6. Examples

### 6.1 Beginner example

Identifying a single unusually high value in a small list of numbers using the IQR method.

The IQR method uses two fences. Q1 is the value below which 25 percent of the data sits and Q3 is the value below which 75 percent sits. The IQR is Q3 minus Q1. Anything below Q1 minus 1.5 times the IQR or above Q3 plus 1.5 times the IQR is flagged.

```python
import pandas as pd

delivery_minutes = pd.Series([28, 31, 25, 35, 30, 27, 33, 29, 140])
q1 = delivery_minutes.quantile(0.25)
q3 = delivery_minutes.quantile(0.75)
iqr = q3 - q1
lower, upper = q1 - 1.5 * iqr, q3 + 1.5 * iqr
print(f"Q1={q1} Q3={q3} IQR={iqr}")
print(f"Fences: {lower} to {upper}")
print("Outliers:", delivery_minutes[(delivery_minutes < lower) | (delivery_minutes > upper)].tolist())
```

```text
Q1=28.0 Q3=33.0 IQR=5.0
Fences: 20.5 to 40.5
Outliers: [140]
```

### 6.2 Intermediate example

Comparing z-score and IQR methods on the same dataset to see how their outlier flags differ.

The common z-score rule flags values more than 3 standard deviations from the mean. On a small sample it can fail completely. The extreme value pulls the mean up and inflates the standard deviation so it hides itself. This is called masking. The modified z-score uses the median and the median absolute deviation (MAD) instead. Neither of them moves much because of one extreme point.

```python
import pandas as pd

order_values = pd.Series([50, 55, 60, 58, 62, 5000, 57])

z = (order_values - order_values.mean()) / order_values.std(ddof=0)
print("z-scores:", z.round(2).tolist())
print("Flagged by |z| > 3:", order_values[z.abs() > 3].tolist())

median = order_values.median()
mad = (order_values - median).abs().median()
modified_z = 0.6745 * (order_values - median) / mad
print("Modified z-scores:", modified_z.round(1).tolist())
print("Flagged by |modified z| > 3.5:", order_values[modified_z.abs() > 3.5].tolist())
```

```text
z-scores: [-0.41, -0.41, -0.41, -0.41, -0.41, 2.45, -0.41]
Flagged by |z| > 3: []
Modified z-scores: [-1.8, -0.7, 0.4, 0.0, 0.9, 1111.1, -0.2]
Flagged by |modified z| > 3.5: [5000]
```

The plain z-score of 5000 is only 2.45 so the |z| > 3 rule misses it. With 7 values no point can ever get a z-score above the square root of 6 which is about 2.45. The modified z-score flags 5000 clearly. The cutoff of 3.5 for the modified z-score is a common rule of thumb from Iglewicz and Hoaglin.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fraud detection system flags transaction amounts that are statistical outliers compared to a customer's normal spending treating them as a signal worth reviewing rather than automatically removing.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of detecting outliers using the IQR method.

```python
import pandas as pd

# A simplified illustration of outlier detection using IQR

def detect_outliers_iqr(series):
    q1 = series.quantile(0.25)
    q3 = series.quantile(0.75)
    iqr = q3 - q1
    lower_bound = q1 - 1.5 * iqr
    upper_bound = q3 + 1.5 * iqr
    return series[(series < lower_bound) | (series > upper_bound)]

if __name__ == "__main__":
    order_values = pd.Series([50, 55, 60, 58, 62, 5000, 57])
    outliers = detect_outliers_iqr(order_values)
    print(f"Detected outliers: {list(outliers)}")
```

```text
Detected outliers: [5000]
```

### 7.2 Code explanation

- The interquartile range or IQR measures the spread of the middle 50 percent of values.
- Values below Q1 minus 1.5 times the IQR or above Q3 plus 1.5 times the IQR are flagged as outliers. The 1.5 factor comes from John Tukey's box plot rule.
- The function only returns the outliers. It does not delete them so you can review them before deciding what to do.
- Running this file flags the single 5000 order among mostly typical values as shown in the output.

### 7.3 Best coding practices

- Review flagged outliers manually where feasible since a genuine meaningful value shouldn't be removed automatically.
- Choose a detection method that suits the data. The plain z-score assumes a roughly normal shape and is unreliable on small samples. IQR and the modified z-score are more robust.
- If you decide to limit extreme values instead of removing them use capping. Series.clip with lower and upper set to the fences replaces anything outside the fences with the fence value. This is also called winsorizing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for quantile and clip which cover IQR detection and capping.
- SciPy for scipy.stats.zscore and scipy.stats.mstats.winsorize.
- scikit-learn for IsolationForest and LocalOutlierFactor when outliers only show up across several columns together. It also has RobustScaler which scales features with the median and IQR so outliers affect it less.

### 8.2 Frameworks

Data pipeline frameworks commonly include automated outlier flagging as part of a data quality stage.

### 8.3 Tools

Visualization tools like box plots are commonly used alongside statistical methods to confirm detected outliers visually.

### 8.4 When to use each

Use IQR or the modified z-score for skewed data and small samples. Use the plain z-score only for large samples that look roughly normal. On heavily right skewed data like income or order value try a log transform first since IQR fences on the raw values flag much of the long tail. Use IsolationForest when an outlier is only unusual as a combination of columns.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handling outliers prevents rare extreme values from distorting statistics like the average.
- It provides a deliberate reviewable decision instead of ignoring or blindly removing unusual data.

### 9.2 Drawbacks

- Removing a genuine outlier can discard meaningful real information.
- A chosen detection method can miss outliers that don't fit its specific statistical assumptions.

### 9.3 Trade-offs

Handling outliers trades some risk of discarding meaningful rare data for statistics that better reflect typical everyday behavior.

### 9.4 Common mistakes

- Automatically removing every detected outlier without reviewing whether it's actually meaningful.
- Using a detection method poorly suited to the data's actual distribution.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reviews flagged outliers before deciding how to handle them rather than removing them automatically.

### 10.2 Optimization techniques

Combine statistical detection with visual inspection like a box plot to build more confidence in which values are genuine outliers.

### 10.3 Performance recommendations

Quantiles and z-scores are vectorized in pandas and run in milliseconds on lakhs of rows. For grouped data such as order values per city compute the fences per group with groupby and transform instead of looping over groups. IsolationForest is slower so fit it on a sample and then score the full dataset.

---

## 11. Real Company Usage

### 11.1 Tukey's box plot rule

The 1.5 times IQR fences come from John Tukey's work on exploratory data analysis in the 1970s. They are still the default whiskers in Matplotlib's boxplot where whis=1.5.

### 11.2 scikit-learn

scikit-learn ships IsolationForest and LocalOutlierFactor and EllipticEnvelope for outlier and novelty detection. Its documentation compares them on the same toy datasets.

### 11.3 Amazon SageMaker

Amazon SageMaker has a built-in Random Cut Forest algorithm for anomaly detection. It gives each data point an anomaly score instead of a plain yes or no.

### 11.4 Stripe Radar

Stripe Radar scores every payment for fraud risk with machine learning. Unusual payments are blocked or sent for review instead of being deleted. That is the same keep and review idea taught in this lesson.

### 11.5 Twitter AnomalyDetection

Twitter open sourced an R package called AnomalyDetection in 2015. It used the Seasonal Hybrid ESD method to find spikes in time series that have daily or weekly patterns.

### 11.6 Winsorizing in finance research

Finance and economics papers often winsorize variables at the 1st and 99th percentiles. Extreme values are capped at those points instead of being removed so the sample size stays the same.

### 11.7 Production architecture

A typical production architecture flags statistical outliers automatically routes them for review and applies a deliberate handling decision rather than blind removal.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that detects outliers in a sample dataset using the IQR method.

### 12.2 Step-by-step implementation

1. Load a sample dataset with a few genuine outlier values.
2. Write a function computing the IQR-based valid range.
3. Write a function flagging values outside that range as outliers.
4. Review the flagged values and decide how each should be handled.

### 12.3 Production-ready approach

A production-ready approach automates outlier detection routes flagged values for review and applies a deliberate documented handling decision.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a meaningful genuine data point being automatically removed as an outlier quietly losing real information.

### 13.2 Debugging techniques

When an analysis seems to be missing expected data check whether it was accidentally removed as a flagged outlier.

### 13.3 Monitoring

Monitor how many values are flagged as outliers over time watching for changes that might reflect a genuine shift in the data rather than noise.

### 13.4 Logging

Log every value flagged as an outlier and how it was ultimately handled supporting review and debugging.

### 13.5 Security

Outliers are often exactly where attacks and fraud show up. A cleaning step that silently drops extreme transactions or login counts can hide an attack from the security team. Keep flagged rows in a separate table instead of deleting them.

### 13.6 Cost optimization

Automated outlier detection catches problematic data early avoiding the cost of decisions made on top of distorted statistics.

---

## 14. Summary

### 14.1 Key takeaways

- Handling outliers means deliberately deciding how to treat values that are valid but extremely rare.
- IQR z-score and visual inspection are common ways to detect them.
- A genuine outlier deserves review not automatic removal.

### 14.2 Important points to remember

- Review flagged outliers before deciding how to handle them.
- Choose a detection method suited to the data's actual distribution.
- The next lesson covers data type conversion making sure every column uses the correct data type.

### 14.3 Quick revision

Handling outliers means detecting valid but extremely rare values and deliberately deciding whether to keep adjust or remove them. The next lesson covers data type conversion making sure every column uses the correct data type.

