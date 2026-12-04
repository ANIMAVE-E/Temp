# Distribution Analysis

*AI Engineer › Data Cleaning & Data Visualization › Statistical Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/distribution-analysis

The previous lesson closed the Plotly module with animations. This lesson starts the Statistical Visualization module. Instead of learning a new library it uses the charts you already know such as the histogram and KDE plot to answer one statistical question: what is the full shape of how a column of data is spread out?

![A distribution shape branching into normal and skewed patterns](../images/distribution-analysis/1785841468142-315193328.png)

*This is exactly what distribution analysis examines: the overall shape of how values are spread across a variable.*

---

## 1. Introduction

### 1.1 What is it?

Distribution analysis studies the full shape of how values in a column are spread out not just a few summary numbers. It asks where most values sit and how widely they spread and whether the shape is symmetric or leans to one side and whether there are long tails or more than one peak.

### 1.2 Why does it exist?

Two columns can share the exact same mean and still look completely different once you see their full shape. One may be a tight bell around the mean. Another may be two separate groups far apart whose average happens to land in an empty gap. Summary numbers alone cannot tell these apart but a chart can.

### 1.3 Why should you learn it?

Many machine learning algorithms behave differently depending on the shape of the input data making distribution analysis a genuinely practical skill. Linear regression and many distance based models work best when features are not heavily skewed. Gradient boosted trees care much less. Knowing the shape tells you whether to transform a feature and which summary to report and which values to treat as outliers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two classrooms can have the exact same average test score. But one classroom might have everyone scoring near that average while the other has some students scoring very high and others very low. The distribution reveals this difference even though the average hides it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company sees an average order value that looks healthy. But the distribution reveals that most orders are actually quite small with a few very large orders pulling the average up.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Relying only on an average can hide important patterns. Distribution analysis reveals the real story behind that single number.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Histogram | A chart showing how often values fall into different ranges called bins |
| KDE | Kernel density estimate. A smooth curve that estimates the shape a histogram is approximating |
| Normal distribution | A symmetric bell-shaped spread of values around the mean |
| Skewed distribution | A spread where values lean more toward one side. Right skew has a long tail of large values |
| Skewness | A number for the direction and strength of the lean. Zero is symmetric and positive means right skew |
| Kurtosis | A number for how heavy the tails are. pandas reports excess kurtosis where a normal distribution scores zero |
| Q-Q plot | A chart that compares your data with a normal distribution. Points on a straight line mean the data is close to normal |

### 3.2 Fundamental principles

The shape of a distribution reveals patterns that a single summary number like the mean simply cannot show on its own.

A quick numeric check goes with every chart. In a symmetric distribution the mean and median are close. In a right skewed distribution a few large values pull the mean above the median. A common rule of thumb reads skewness below 0.5 in size as roughly symmetric and between 0.5 and 1 as moderately skewed and above 1 as highly skewed. These cut offs are guides and not strict laws so always look at the chart too.

![Normal distribution skewed distribution and uniform distribution as common distribution shapes](../images/distribution-analysis/1785740473573-799783083.png)

*Recognizing which of these shapes your data resembles tells you a lot about how to handle and model it.*

### 3.3 Important components

- Histograms for visualizing the shape of numeric data.
- Skewness describing which direction a distribution leans.
- Kurtosis describing how heavy the tails of a distribution are.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Plot a histogram of the column you want to study.
> - Look at the overall shape checking if it looks symmetric skewed or uniform.
> - Check whether the mean and median agree confirming what the shape suggests.
> - Decide whether the shape affects which modeling technique you should use.

### 4.2 Internal processing

A histogram first finds the smallest and largest values. It splits that range into a number of equal width bins. Each value is dropped into the bin it falls in and the bins are counted. Each count becomes the height of a bar. A KDE works differently. It places a small smooth bump on every value and adds the bumps together so the result is a curve with no bins at all.

![A raw column of values grouped into bins counted per bin and plotted as a histogram](../images/distribution-analysis/1785740475040-567669481.png)

*This is exactly how a histogram gets built internally turning raw numbers into an easy-to-read shape.*

### 4.3 Data flow

Raw values from a single column are grouped into ranges and counted producing a chart that reveals their overall shape. The same column also flows into summary numbers such as mean and median and skew. You read the chart and the numbers together and then decide on an action such as keeping the column as it is or applying a log transform or flagging outliers.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the shape of a single variable. The next lesson moves to the correlation heatmap which shows how strongly pairs of variables move together across a whole dataset.

![This lesson covering the shape of one variable with the next lesson covering how strongly two variables move together](../images/distribution-analysis/1785740476613-454276581.png)

*Understanding one variable's shape sets up the next lesson that measures how two variables move together.*

### 5.2 Component interaction

- A skewed distribution found here often needs a transformation such as the one in the log transformation lesson of the NumPy and Pandas course.
- Distribution shape directly affects which feature scaling technique makes sense as covered in the feature scaling lesson of the same course.
- Outliers spotted in a distribution here get investigated more closely in the outlier visualization lesson later in this module.

### 5.3 Scalability considerations

Histograms remain fast to compute even for very large datasets since they only require counting values into a fixed number of bins. KDE curves are slower because every point adds a bump so on millions of rows plot a random sample of the data.

### 5.4 Where it fits in production

Production monitoring systems often track the distribution of key features over time watching for unexpected shifts.

---

## 6. Examples

### 6.1 Beginner example

Plotting a histogram of exam scores to see if they follow a roughly normal bell-shaped distribution. We simulate 500 scores with NumPy and draw a Seaborn histogram with a KDE curve and lines for the mean and median.

```python
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import seaborn as sns

rng = np.random.default_rng(42)
scores = pd.Series(rng.normal(loc=65, scale=10, size=500).clip(0, 100), name="score")

fig, ax = plt.subplots()
sns.histplot(scores, bins=20, kde=True, ax=ax)
ax.axvline(scores.mean(), color="red", label="mean")
ax.axvline(scores.median(), color="black", linestyle="--", label="median")
ax.legend()
fig.savefig("exam_scores.png")

print("Mean:", round(scores.mean(), 1))
print("Median:", round(scores.median(), 1))
print("Skewness:", round(scores.skew(), 2))
print("Excess kurtosis:", round(scores.kurt(), 2))

# Output
# Mean: 64.9
# Median: 65.0
# Skewness: 0.09
# Excess kurtosis: -0.04
```

Mean and median are almost equal and skewness and excess kurtosis are both close to zero. That is what a bell shape looks like in numbers. The two vertical lines sit on top of each other in the image.

### 6.2 Intermediate example

Income data is heavily right-skewed with most people earning near the median and a few earning far more. Here we simulate monthly incomes and compare the raw shape with the shape after np.log1p which takes the log of one plus each value.

```python
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import seaborn as sns

rng = np.random.default_rng(7)
income = pd.Series(rng.lognormal(mean=10.5, sigma=0.8, size=2000).round(-2), name="monthly_income")
log_income = np.log1p(income)

fig, axes = plt.subplots(1, 2, figsize=(10, 4))
sns.histplot(income, bins=40, ax=axes[0])
axes[0].set_title("Raw income")
sns.histplot(log_income, bins=40, ax=axes[1])
axes[1].set_title("log1p of income")
fig.tight_layout()
fig.savefig("income_shapes.png")

print("Mean:", round(income.mean()))
print("Median:", round(income.median()))
print("Skew before:", round(income.skew(), 2))
print("Skew after log1p:", round(log_income.skew(), 2))

# Output
# Mean: 48210
# Median: 34600
# Skew before: 2.72
# Skew after log1p: 0.09
```

The mean is far above the median because a small number of high earners pull it up. Skewness drops from about 2.7 to about 0.1 after the log transform so the right panel looks like a bell. This is why salaries and prices and order values are so often log transformed before linear models.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A delivery app tracks the distribution of delivery time every day. The average barely moves but the right tail grows longer during heavy rain in Mumbai. Watching the 90th and 99th percentiles and the histogram shows the problem that the average hides.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example plotting a histogram and checking skewness for a small income column with one very large value.

```python
import pandas as pd
import matplotlib.pyplot as plt

data = pd.DataFrame({
    "income": [30000, 32000, 31000, 29000, 33000, 250000, 34000]
})

data["income"].hist(bins=10)
plt.xlabel("Income")
plt.ylabel("Count")
plt.title("Income Distribution")
plt.savefig("income_hist.png")

print("Mean:", round(data["income"].mean()))
print("Median:", data["income"].median())
print("Skewness:", round(data["income"].skew(), 2))

# Output
# Mean: 62714
# Median: 32000.0
# Skewness: 2.64
```

### 7.2 Code explanation

- hist() groups values into bins and plots how many values fall into each bin. savefig writes the chart to a file and in a notebook you can call plt.show() instead.
- The single value of 250000 pulls the mean up to about 62714 while the median stays at 32000.
- skew() returns a number showing which direction the distribution leans with values far from zero indicating strong skew. Here 2.64 is strong right skew.

### 7.3 Best coding practices

- Try a few different bin counts when plotting a histogram since too few or too many bins can hide the real shape. Seaborn histplot also accepts bins set to auto.
- Check skewness numerically to confirm what a histogram visually suggests.
- Draw a Q-Q plot when a method assumes normal data.

A Q-Q plot from SciPy puts your sorted values against the values a normal distribution would give. Here exponential data bends away from the straight line and the fit value r falls well below 1.

```python
import matplotlib.pyplot as plt
import numpy as np
from scipy import stats

rng = np.random.default_rng(1)
values = rng.exponential(scale=2.0, size=300)

fig, ax = plt.subplots()
(theoretical, ordered), (slope, intercept, r) = stats.probplot(values, dist="norm", plot=ax)
fig.savefig("qq_plot.png")
print("Straight line fit r:", round(r, 3))

# Output
# Straight line fit r: 0.882
```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- matplotlib and seaborn for plotting histograms and density plots. Seaborn histplot and kdeplot and ecdfplot cover most needs.
- pandas for quick skewness and kurtosis calculations with skew and kurt.
- SciPy for Q-Q plots with stats.probplot and for distribution tests such as the Kolmogorov Smirnov test.

### 8.2 Frameworks

seaborn provides smoother density plots that can complement a basic histogram nicely. Setting kde to True in histplot draws both on one chart.

### 8.3 Tools

Automated profiling tools such as ydata-profiling can generate distribution plots for every column in a dataset in one step.

### 8.4 When to use each

Use a histogram for a quick visual check and skewness for a precise numeric confirmation. Use a KDE to compare the shape of a few groups on one chart and a Q-Q plot to check normality. The next lesson covers the correlation heatmap showing how strongly pairs of variables move together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals the true shape of data that a single summary number cannot show.
- Helps decide which transformations or algorithms suit the data best.

### 9.2 Drawbacks

- The chosen bin count can change how a histogram looks sometimes misleadingly.
- A distribution shape alone does not explain why the data looks that way.

### 9.3 Trade-offs

A detailed distribution view gives more insight than a summary number. But it takes more effort to interpret and compare across many columns.

### 9.4 Common mistakes

- Assuming all data is normally distributed without actually checking.
- Choosing a bin count that hides or exaggerates the true shape of the data.

---

## 10. Best Practices

### 10.1 Industry standards

Always plot a histogram for important numeric columns before choosing a modeling approach.

### 10.2 Optimization techniques

Apply a transformation like a log transform to heavily skewed data before feeding it into certain algorithms. Use np.log1p rather than np.log when a column can contain zero since the log of zero is minus infinity.

### 10.3 Performance recommendations

Check distribution shape early. Catching a heavily skewed feature before modeling saves significant rework later.

---

## 11. Real Company Usage

### 11.1 Google SRE latency monitoring

Google's Site Reliability Engineering book advises looking at latency distributions and high percentiles rather than averages because a slow tail can hurt many users while the mean still looks fine.

### 11.2 TensorFlow Data Validation

Google's open source TensorFlow Data Validation library computes statistics and histograms for every feature and can flag skew between training data and serving data.

### 11.3 Prometheus histograms

The Prometheus monitoring system has a histogram metric type. Engineering teams use it to record request durations in buckets and plot their distribution in Grafana.

### 11.4 ydata-profiling

The ydata-profiling library formerly called pandas-profiling builds an HTML report with a histogram and skewness and kurtosis for every numeric column.

### 11.5 Amazon SageMaker Model Monitor

Amazon SageMaker Model Monitor builds baseline statistics from training data and compares the distributions of live data against that baseline to detect drift.

### 11.6 Evidently

The open source Evidently library produces data drift reports that compare feature distributions between a reference dataset and current data using statistical tests.

### 11.7 Production architecture

Production monitoring dashboards commonly plot live distributions of key features catching unexpected shifts quickly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plot the distribution of a real numeric column and decide whether it needs any transformation. The diabetes dataset in scikit-learn or the California housing dataset are good choices.

### 12.2 Step-by-step implementation

- Load a dataset with a numeric column of interest.
- Plot a histogram of that column with a KDE curve and mark the mean and median.
- Calculate its skewness and excess kurtosis.
- Decide whether a transformation would help based on what you see and plot the column again after the transform.

### 12.3 Production-ready approach

A production-ready approach automatically tracks distribution shape for key features over time alerting the team when the shape shifts unexpectedly. A simple version compares each new batch with the training data using the two sample Kolmogorov Smirnov test from SciPy.

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(0)
training = rng.normal(loc=500, scale=50, size=5000)
this_week = rng.normal(loc=540, scale=50, size=5000)
same_as_before = rng.normal(loc=500, scale=50, size=5000)

for name, batch in [("same", same_as_before), ("shifted", this_week)]:
    result = stats.ks_2samp(training, batch)
    print(name, "KS statistic:", round(result.statistic, 3), "drift:", result.pvalue < 0.01)

# Output
# same KS statistic: 0.016 drift: False
# shifted KS statistic: 0.326 drift: True
```

The KS statistic is the largest gap between the two cumulative distributions. A batch drawn from the same distribution gives a tiny statistic. A batch whose centre moved from 500 to 540 gives a much larger one and is flagged. With very large batches even tiny harmless shifts give small p values so teams also set a minimum size for the statistic itself.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is misreading a histogram because the bin count was too coarse or too fine. Another is plotting a column that still holds placeholder values such as minus 1 or 999999 for missing data which creates a fake spike at one end.

### 13.2 Debugging techniques

If a model behaves oddly on certain inputs check the distribution of the relevant feature for unexpected skew. Compare the histogram of that feature in training data with the histogram in the failing inputs on the same axes.

### 13.3 Monitoring

Track feature distributions in production and alert when a distribution shifts noticeably from its historical shape.

### 13.4 Logging

Log summary distribution statistics alongside each new batch of data for easier comparison over time.

### 13.5 Security

Be careful when publishing distribution charts involving sensitive personal data since shapes can sometimes reveal private patterns.

### 13.6 Cost optimization

Catching a shifted distribution early can prevent an expensive silent drop in model performance.

---

## 14. Summary

### 14.1 Key takeaways

- Distribution analysis reveals the full shape of how a column of data is spread.
- Common shapes include normal skewed and uniform distributions.
- A histogram combined with a skewness number gives a clear complete picture.

### 14.2 Important points to remember

- Two columns with the same mean can still have very different shapes.
- Check distribution shape before choosing a modeling technique.
- Monitor distribution shifts continuously in production.

### 14.3 Quick revision

Distribution analysis reveals the complete shape of a column of data going beyond what a single summary number can show. The next lesson covers the correlation heatmap showing how strongly pairs of variables move together.

