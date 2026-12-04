# Correlation Analysis

*AI Engineer › Machine Learning Fundamentals › Exploratory Data Analysis (EDA)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/correlation-analysis

The previous lesson ran a routine on single columns: describe skew and kurt for numeric columns and value_counts and crosstab for categorical ones. It left one question open on purpose. How do two numeric columns relate to each other? Does monthly spend rise with income or not at all? This lesson answers that with correlation.

![One variable increasing while a second variable increases or decreases along with it](../images/correlation-analysis/1785841469730-128206759.png)

*This is exactly what correlation analysis measures: whether two variables tend to move together and in which direction.*

---

## 1. Introduction

### 1.1 What is it?

Correlation is a number between negative one and positive one that measures how strongly two numeric variables move together in a straight line. The version you will use most is the Pearson correlation coefficient usually written as r. When people say correlation without naming a method they almost always mean Pearson and it is also the default in pandas.

### 1.2 Why does it exist?

A scatter plot shows a relationship visually but correlation gives that relationship a single precise number that is easy to compare across many variable pairs. With three columns you can eyeball three scatter plots. With thirty columns there are 435 pairs and nobody looks at 435 charts. A correlation matrix gives you all of them in one table.

### 1.3 Why should you learn it?

Correlation is one of the fastest ways to scan a large dataset and find which features are most related to your target. It also shows you which features are near copies of each other. Both of those feed straight into the feature selection and model preparation steps in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Height and shoe size tend to move together. Taller people generally have larger feet. Correlation puts an exact number on how strong that tendency actually is.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A marketing team wants to know if ad spend and sales actually move together. A correlation value quickly confirms whether that relationship is strong weak or nearly absent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without correlation comparing the strength of many different relationships would rely purely on eyeballing charts that is slow and inconsistent.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Positive correlation | Both variables tend to increase together |
| Negative correlation | One variable tends to increase as the other decreases |
| Zero correlation | No consistent linear relationship between the variables |

### 3.2 Fundamental principles

Correlation always falls between negative one and positive one. The sign tells you the direction and the size tells you the strength. A value of 1 means the points sit exactly on a rising straight line. A value of minus 1 means they sit exactly on a falling line. A value near 0 means there is no straight line pattern though there may still be a curved one.

| Absolute value of r | Common reading |
|---|---|
| 0.0 to 0.1 | No real linear relationship |
| 0.1 to 0.3 | Weak |
| 0.3 to 0.7 | Moderate |
| 0.7 to 1.0 | Strong |

These bands are a rule of thumb and not a law. In physics experiments 0.7 might count as weak while in social science data 0.3 can be an important finding. Always read the number together with the size of the dataset and a scatter plot.

![Negative one meaning a perfect opposite move zero meaning no linear relationship and positive one meaning a perfect same move](../images/correlation-analysis/1785740549608-808303604.png)

*This simple scale is what makes correlation so easy to interpret at a glance.*

### 3.3 Important components

- The correlation coefficient itself a single number describing relationship strength.
- The sign of the coefficient showing the direction of the relationship.
- The method Pearson for straight line relationships or Spearman and Kendall for any steady rising or falling trend based on ranks.
- The correlation matrix showing correlation across every pair of numeric columns at once.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose two numeric variables you want to compare.
> - Calculate the correlation coefficient between them.
> - Check both the sign and the size of that number.
> - Confirm the relationship visually with a scatter plot before drawing conclusions.

### 4.2 Internal processing

Under the hood Pearson correlation is built from covariance. For each row you take how far x sits from its mean and how far y sits from its mean and multiply the two. If big x values tend to come with big y values those products are mostly positive. Averaging them gives the covariance. Covariance depends on units though so income in rupees gives a far bigger number than income in lakhs. Dividing the covariance by the standard deviation of x and the standard deviation of y removes the units and squeezes the result into the range minus 1 to 1. That standardized number is r.

```python
import pandas as pd

x = pd.Series([1, 2, 3, 4, 5, 6, 7, 8])
y = pd.Series([50, 55, 60, 65, 70, 78, 85, 90])

cov = ((x - x.mean()) * (y - y.mean())).sum() / (len(x) - 1)
r = cov / (x.std() * y.std())

print(round(cov, 3), round(x.cov(y), 3))
print(round(r, 3), round(x.corr(y), 3))
# 34.929 34.929
# 0.997 0.997
```

The hand computed numbers match what pandas gives you with cov and corr. One warning applies to every correlation number you will ever compute and the diagram below shows it well.

![Ice cream sales rising in summer and drowning cases rising in summer correlated with each other but not causing each other directly](../images/correlation-analysis/1785740551089-807457866.png)

*This classic example is a reminder that correlation only measures a relationship. It never proves that one thing causes the other.*

### 4.3 Data flow

Two numeric columns of the same length go in. pandas drops any row where either value is missing then centres both columns computes the covariance and divides by both standard deviations. One number comes out. When you call corr on a whole DataFrame the same thing happens for every pair of numeric columns and you get back a square table with 1 on the diagonal since every column correlates perfectly with itself.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Correlation and covariance measure the same idea. Covariance is the raw version and its size depends on the units of the columns so it is hard to compare across pairs. Correlation is covariance divided by both standard deviations which makes it unit free. That is why correlation is the one you use for scanning and comparing while covariance mostly shows up inside other formulas such as the covariance matrix used by PCA.

![This lesson covering correlation a standardized measure with the next lesson covering covariance the measure it is built on](../images/correlation-analysis/1785740552737-295932209.png)

*Correlation is covariance with the units divided out. That is what makes it comparable across every pair of columns.*

### 5.2 Component interaction

- Correlation with the target is one of the inputs to the feature-selection lesson earlier in this module.
- A very high correlation between two features signals redundancy which matters for linear models and for dimensionality reduction techniques you will meet later in the course.
- Correlation with the target variable is one of the simplest fastest ways to judge a feature's usefulness though a low value does not rule out a non linear relationship.

### 5.3 Scalability considerations

Calculating a full correlation matrix gets slower as the number of columns grows since every pair of columns must be compared. With p columns there are p times p minus 1 over 2 pairs so 100 columns already means 4950 pairs and the work also grows with the number of rows. For very wide data you usually compute correlation with the target first and only build the full matrix on the shortlisted features.

### 5.4 Where it fits in production

In production the same idea shows up in data monitoring. A team records how strongly key features correlate with each other and with the target when a model is trained and checks those numbers again on new data. If a relationship the model depended on suddenly weakens that is an early warning that the incoming data has changed.

---

## 6. Examples

### 6.1 Beginner example

Calculating the correlation between hours studied and exam score for eight students. Both columns rise together almost perfectly so r should be close to 1.

```python
import pandas as pd

hours = pd.Series([1, 2, 3, 4, 5, 6, 7, 8])
score = pd.Series([50, 55, 60, 65, 70, 78, 85, 90])

print(round(hours.corr(score), 3))
# 0.997
```

### 6.2 Intermediate example

Building a full correlation matrix across the ten features of the diabetes dataset that ships inside scikit-learn and ranking every feature by how strongly it relates to the target which measures disease progression one year later. No download is needed since the data is bundled with the library.

```python
from sklearn.datasets import load_diabetes

db = load_diabetes(as_frame=True).frame

target_corr = db.corr()["target"].drop("target").sort_values(ascending=False)
print(target_corr.round(2))
# bmi    0.59
# s5     0.57
# bp     0.44
# s4     0.43
# s6     0.38
# s1     0.21
# age    0.19
# s2     0.17
# sex    0.04
# s3    -0.39
# Name: target, dtype: float64
```

bmi and s5 a blood serum measurement are the strongest positive signals. s3 is a solid negative one. Note that sorting by the signed value puts s3 at the bottom even though at 0.39 it is stronger than s6 s1 age s2 and sex. When you rank by strength sort by the absolute value instead.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Investment firms study correlation between the returns of different assets. Two funds whose returns have a correlation of 0.95 rise and fall together so holding both adds little diversification. Modern portfolio theory is built on exactly this idea and a correlation matrix of asset returns is one of the first things a portfolio risk report shows.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example calculating correlation between two variables and across a full dataset with the real output.

```python
import pandas as pd

data = pd.DataFrame({
    "hours_studied": [1, 2, 3, 4, 5, 6, 7, 8],
    "exam_score": [50, 55, 60, 65, 70, 78, 85, 90],
    "sleep_hours": [8, 7, 8, 6, 7, 5, 6, 5]
})

print("Correlation between hours studied and exam score:")
print(round(data["hours_studied"].corr(data["exam_score"]), 3))

print("Full correlation matrix:")
print(data.corr().round(3))

print("Spearman correlation matrix:")
print(data.corr(method="spearman").round(3))

# Correlation between hours studied and exam score:
# 0.997
# Full correlation matrix:
#                hours_studied  exam_score  sleep_hours
# hours_studied          1.000       0.997       -0.830
# exam_score             0.997       1.000       -0.831
# sleep_hours           -0.830      -0.831        1.000
# Spearman correlation matrix:
#                hours_studied  exam_score  sleep_hours
# hours_studied           1.00        1.00        -0.83
# exam_score              1.00        1.00        -0.83
# sleep_hours            -0.83       -0.83         1.00
```

### 7.2 Code explanation

- corr() between two Series returns a single correlation value between them.
- corr() called on the whole DataFrame returns a full matrix comparing every pair of numeric columns with 1.0 on the diagonal.
- The matrix is symmetric so the value for hours_studied and exam_score appears twice.
- method="spearman" correlates the ranks instead of the raw values. Scores rise every time hours rise so the ranks line up perfectly and Spearman gives exactly 1.0 even though the points are not on a perfect straight line.
- sleep_hours has a correlation of about minus 0.83 with both other columns. Students who studied more slept less in this small sample.

```python
import numpy as np
import pandas as pd

x = np.arange(-5, 6)
curve = pd.DataFrame({"x": x, "y": x ** 2})
print(round(curve["x"].corr(curve["y"]), 3))
# 0.0

spiky = pd.DataFrame({
    "a": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
    "b": [2, 1, 4, 3, 6, 5, 8, 7, 10, 100],
})
print(round(spiky["a"].corr(spiky["b"]), 2))
print(round(spiky["a"].corr(spiky["b"], method="spearman"), 2))
# 0.59
# 0.95
```

Two lessons sit in that block. First y is completely determined by x through y equals x squared and yet Pearson gives exactly 0 because the left half falls and the right half rises and the two cancel out. Second a single extreme value of 100 drags Pearson down to 0.59 even though b clearly rises with a. Spearman only looks at ranks so the outlier counts as just the largest value and the result stays at 0.95.

### 7.3 Best coding practices

- Always plot a scatter plot alongside a correlation value to confirm the relationship makes sense visually.
- Remember that Pearson correlation only measures a straight line relationship and can miss curved patterns entirely.
- Reach for method="spearman" when a column is heavily skewed or has outliers like the income and spend columns from the previous lesson.
- Pass numeric_only=True when your DataFrame also holds text columns.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing Series.corr and DataFrame.corr with the pearson spearman and kendall methods.
- NumPy providing np.corrcoef for plain arrays.
- SciPy providing scipy.stats.pearsonr and spearmanr which also return a p value telling you whether the correlation could be chance.
- seaborn for visualizing correlation matrices as heatmaps with sns.heatmap.

### 8.2 Frameworks

pandas remains the standard tool for calculating correlation quickly across a dataset. SciPy is what you reach for when you also need a significance test for a single pair.

### 8.3 Tools

Automated profiling tools such as ydata-profiling can build a full report that includes correlation matrices and flags highly correlated column pairs. They are handy for a first look but the same numbers come from a single corr call.

### 8.4 When to use each

Use pairwise correlation for a quick check between two variables and a full matrix when scanning many features at once. Use Pearson for roughly straight line relationships on well behaved columns and Spearman when data is skewed ranked or has outliers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a single easy-to-compare number for relationship strength.
- Scales well to comparing many feature pairs at once through a correlation matrix.

### 9.2 Drawbacks

- Pearson only captures straight line relationships missing curved or more complex patterns.
- A few outliers can push Pearson up or down a lot.
- Correlation never proves that one variable causes changes in another. A third hidden factor can drive both.

### 9.3 Trade-offs

Correlation is simple and fast to calculate. But it trades away the ability to detect more complex non-linear relationships.

### 9.4 Common mistakes

- Assuming a strong correlation proves one variable causes the other.
- Missing a real relationship because it is curved rather than a straight line.
- Sorting features by signed correlation and forgetting that strong negative values matter too.
- Trusting a correlation from a tiny sample. With eight rows as in the example above a high r can appear by chance.

---

## 10. Best Practices

### 10.1 Industry standards

Always pair a correlation matrix with visual scatter plots for the strongest relationships found.

### 10.2 Optimization techniques

Watch for very highly correlated feature pairs since they often carry duplicate information that can be safely reduced. The snippet below lists the most correlated pairs in the diabetes data by keeping only the upper triangle of the matrix so each pair appears once.

```python
import numpy as np
from sklearn.datasets import load_diabetes

db = load_diabetes(as_frame=True).frame
corr = db.drop(columns="target").corr().abs()
upper = corr.where(np.triu(np.ones(corr.shape, dtype=bool), k=1))
pairs = upper.stack().sort_values(ascending=False)

print(pairs.head(3).round(2))
# s1  s2    0.90
# s3  s4    0.74
# s2  s4    0.66
# dtype: float64
```

s1 and s2 two blood serum measurements correlate at 0.90. A linear model given both will struggle to split credit between them so dropping or combining one is a reasonable choice.

### 10.3 Performance recommendations

Prioritize checking correlation between each feature and the target before checking every feature against every other feature.

---

## 11. Where Correlation Is Used in Practice

### 11.1 Portfolio risk in finance

Fund managers and risk teams compute correlation matrices of asset returns to judge diversification. This is the core idea behind modern portfolio theory and is a standard part of portfolio risk reports.

### 11.2 Feature screening in ML projects

Data scientists rank candidate features by their correlation with the target and drop near duplicate features before training. scikit-learn's own feature selection tools such as f_regression are built on this same correlation.

### 11.3 Product and marketing analytics

Analytics teams check whether metrics such as ad spend and sign ups or app usage and retention move together before running a proper experiment to test cause and effect.

### 11.4 Medical and public health research

Researchers report correlations between risk factors and outcomes as a first step such as body mass index and blood pressure. The diabetes data you used above came from exactly this kind of study.

### 11.5 Model and metric evaluation

When a team tracks several evaluation metrics for a model they check how correlated those metrics are. Two metrics with a correlation near 1 are telling you the same thing.

### 11.6 Data quality checks

Data validation tools compare correlations in new data against a reference dataset. A sudden change in a correlation that used to be stable often points to a broken pipeline or a changed upstream source.

### 11.7 Production architecture

A common production setup computes a correlation matrix when the model is trained stores it with the model and recomputes it on each new batch of data. A monitoring job compares the two and raises an alert when an important pair moves by more than a set threshold.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a full correlation matrix for the scikit-learn diabetes dataset visualise it as a heatmap and identify its strongest relationships with the target.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric columns.
2. Calculate the full correlation matrix.
3. Visualize it as a heatmap.
4. Identify the feature most strongly correlated with the target.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.datasets import load_diabetes

db = load_diabetes(as_frame=True).frame
corr = db.corr()

plt.figure(figsize=(9, 7))
sns.heatmap(corr, annot=True, fmt=".2f", cmap="coolwarm", vmin=-1, vmax=1)
plt.title("Diabetes dataset correlation matrix")
plt.tight_layout()
plt.savefig("diabetes_corr.png")

strongest = corr["target"].drop("target").abs().sort_values(ascending=False)
print(strongest.head(3).round(2))
# bmi    0.59
# s5     0.57
# bp     0.44
# Name: target, dtype: float64
```

Setting vmin to minus 1 and vmax to 1 keeps the colour scale honest so a 0.3 never looks as dark as a 0.9. Sorting by absolute value ranks features by strength whatever their sign.

### 12.3 Production-ready approach

A production-ready approach tracks correlation between key features over time alerting the team if a previously strong relationship suddenly weakens.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is calling corr on a DataFrame that still has text columns. Since pandas 2.0 DataFrame.corr no longer silently skips them. It raises a ValueError instead so you either pass numeric_only=True or select the numeric columns first.

```python
import pandas as pd

df = pd.DataFrame({
    "hours_studied": [1, 2, 3, 4],
    "exam_score": [50, 55, 60, 66],
    "name": ["Asha", "Ravi", "Meena", "Arjun"],
})

try:
    df.corr()
except ValueError as e:
    print("ValueError:", e)

print(df.corr(numeric_only=True).round(3))
# ValueError: could not convert string to float: 'Asha'
#                hours_studied  exam_score
# hours_studied          1.000       0.999
# exam_score             0.999       1.000
```

### 13.2 Debugging techniques

If a correlation value looks surprising plot a scatter plot to visually confirm the relationship actually looks that way.

### 13.3 Monitoring

Monitor correlation between important feature pairs in production since a sudden change can signal a data quality problem.

### 13.4 Logging

Log correlation matrices alongside each dataset version making shifts over time easy to trace.

### 13.5 Security

Be careful publishing correlation results involving sensitive personal attributes since strong correlations can sometimes reveal private information.

### 13.6 Cost optimization

Removing highly correlated redundant features can reduce training time without hurting model performance.

---

## 14. Summary

### 14.1 Key takeaways

- Correlation measures how strongly two numeric variables move together on a scale from negative one to positive one.
- Pearson correlation is covariance divided by both standard deviations which makes it unit free.
- A strong correlation never proves that one variable causes the other.
- Pearson only captures straight line relationships and is sensitive to outliers. Spearman works on ranks and handles skewed data better.

### 14.2 Important points to remember

- Always confirm a correlation value with a scatter plot.
- Pass numeric_only=True when the DataFrame holds text columns.
- Rank features by absolute correlation so strong negative relationships are not missed.
- Watch for highly correlated redundant feature pairs.
- Correlation with the target is a fast first check for feature usefulness.

### 14.3 Quick revision

Correlation gives a single number describing how strongly two variables move together though it never proves causation. The next lesson Preparing Data for Scikit-Learn takes everything from this module and turns a DataFrame into the X and y arrays a scikit-learn model expects.

