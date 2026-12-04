# Outlier Detection

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/outlier-detection

The previous lesson filled the gaps in a dataset with imputation. This lesson looks at the opposite problem. The values are present but a few of them clearly do not fit the overall pattern. You will learn how to find those values with pandas and how to decide what to do with them.

![Two normal data points and one outlier that sits far from the rest](../images/outlier-detection/1785841472851-596985957.png)

*This is exactly what outlier detection looks for: a point that stands apart from the normal pattern of the data.*

---

## 1. Introduction

### 1.1 What is it?

An outlier is a data point that differs sharply from the rest of the values in a column. Outlier detection is the set of rules you use to flag such points. In pandas this usually means computing a threshold from the column itself and then filtering the rows that fall outside it.

### 1.2 Why does it exist?

A few extreme values can quietly distort statistics. One wrong entry of 5000 in a column of 50s pushes the mean from about 56 to about 762. Models that rely on means squared errors or distances get pulled in the same way. Outlier detection exists so you can see these values before they bend your analysis.

### 1.3 Why should you learn it?

It is one of the first checks done on any real dataset. It catches data entry errors and unit mistakes such as rupees typed as paise. It also matters for the next lessons in this module. Min max normalization in particular can be wrecked by a single extreme value.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If nine friends earn a modest salary and one friend is a billionaire then the average income of the group says nothing useful about a typical friend. That billionaire is an outlier. The median income of the group is barely affected by them while the mean is ruined.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A single mistakenly entered order of one million units can badly distort a company's average order size. Demand forecasts built on that average would then order far too much stock. Flagging the row early saves a costly wrong decision.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without checking for outliers a model can be pulled towards a handful of unusual and possibly incorrect rows. With outlier checks you decide on purpose whether each extreme value is an error to fix or a rare event worth keeping.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Outlier | A value that differs sharply from the rest of the data |
| Quartiles (Q1 and Q3) | The values below which 25 percent and 75 percent of the sorted data fall |
| IQR | The interquartile range Q3 minus Q1 which is the spread of the middle fifty percent of the data |
| Tukey fences | The bounds Q1 minus 1.5 times IQR and Q3 plus 1.5 times IQR used to flag outliers |
| Z-score | How many standard deviations a value sits from the mean |
| Median absolute deviation (MAD) | The median of the absolute distances from the median which is a robust measure of spread |
| Capping (winsorizing) | Replacing extreme values with a chosen boundary value instead of deleting the row |

### 3.2 Fundamental principles

Not every unusual value is a mistake. A salary of one crore in a list of IT salaries may be a real senior leader. A height of 17 metres is certainly a typo. Each flagged value deserves a look before you decide how to handle it.

The second principle is that the detector itself can be fooled. The mean and the standard deviation are both pulled by the outlier you are trying to find. Quartiles and the median are not. This is why the IQR rule and the median based z-score are called robust methods.

The second principle is that the detector itself can be fooled. The mean and the standard deviation are both pulled by the outlier you are trying to find. Quartiles and the median are not. This is why the IQR rule and the median based z-score are called robust methods.

### 3.3 Important components

- Box plots that draw the IQR fences visually and show points beyond them as dots.
- The IQR method which flags values beyond Q1 minus 1.5 times IQR or Q3 plus 1.5 times IQR.
- The z-score method which flags values whose absolute z-score is above a cut off such as 3.
- The robust z-score which uses the median and MAD instead of the mean and standard deviation.
- A handling step that keeps caps or removes each flagged value with a reason.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Look at the column with describe() and a box plot to see its shape.
> - Choose a method. Use IQR or the robust z-score for skewed data and the plain z-score only for roughly bell shaped data.
> - Calculate the threshold from the column.
> - Build a boolean mask and inspect the flagged rows.
> - Decide for each case whether to keep cap or remove it and record the reason.

### 4.2 Internal processing

Under the hood the IQR method sorts the values and reads two positions from them. pandas quantile() uses linear interpolation between neighbouring values by default. So for the seven order amounts in section 7 Q1 comes out as 52.5 even though no order had that exact value. The fences are then plain arithmetic on Q1 Q3 and the IQR.

### 4.2 Internal processing

### 4.3 Data flow

Raw column values go in. A threshold is computed from those same values. A boolean mask marks the rows outside the threshold. You then filter inspect cap or drop those rows and pass the cleaned column on to encoding and scaling.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson sits second in the Data Cleaning and Feature Engineering module. Imputation came first and filled missing values. Outlier detection comes next and deals with values that are present but suspicious. The next lesson turns category text into numbers with encoding.

### 5.2 Component interaction

- Outlier checks build on the describe() and quantile() tools from the data inspection lesson in the Pandas Fundamentals module.
- Per group checks reuse groupby() and transform() from the Data Manipulation module.
- Normalization later in this module depends on the minimum and maximum of a column so a single outlier can squeeze every other value close to 0.
- Like imputation the thresholds should be computed on the training split only and then reused on new data.

### 5.3 Scalability considerations

Quantiles medians and z-scores are vectorised in pandas and stay fast on millions of rows. For data that does not fit in memory you can compute approximate quantiles in chunks or inside the database and then apply the same fences row by row.

### 5.4 Where it fits in production

In production the fences learned during training are stored with the model. Incoming records are checked against those stored fences. Flagged records are logged and sent for review instead of being silently fed to the model or silently dropped.

---

## 6. Examples

### 6.1 Beginner example

A class of twelve students wrote a test. One score of 12 looks wrong next to scores in the 70s. A plain z-score flags it because the rest of the column is tightly bunched.

```python
import pandas as pd

scores = pd.Series([72, 68, 75, 80, 71, 69, 74, 77, 70, 73, 76, 12], name="exam_score")

z = (scores - scores.mean()) / scores.std()
print("z-score of the 12 mark paper:", round(z.iloc[-1], 2))
print(scores[z.abs() > 3])

# z-score of the 12 mark paper: -3.12
# 11    12
# Name: exam_score, dtype: int64
```

Here the cut off of 3 works because there are enough normal values to keep the standard deviation small.

### 6.2 Intermediate example

Now try the same z-score on the seven order amounts from section 7. The single 5000 inflates both the mean and the standard deviation so much that its own z-score stays below 3. This effect is called masking. The robust z-score uses the median and MAD instead and flags the row easily. The constant 0.6745 makes MAD comparable to a standard deviation for normal data and 3.5 is the usual cut off for this score.

```python
import pandas as pd

amounts = pd.Series([50, 60, 55, 45, 65, 5000, 58], name="order_amount")

z = (amounts - amounts.mean()) / amounts.std()
print(z.round(2).tolist())
print("Flagged by z > 3:", (z.abs() > 3).sum())

median = amounts.median()
mad = (amounts - median).abs().median()
robust_z = 0.6745 * (amounts - median) / mad
print(robust_z.round(2).tolist())
print(amounts[robust_z.abs() > 3.5])

# [-0.38, -0.38, -0.38, -0.38, -0.37, 2.27, -0.38]
# Flagged by z > 3: 0
# [-0.77, 0.19, -0.29, -1.25, 0.67, 476.2, 0.0]
# 5    5000
# Name: order_amount, dtype: int64
```

> 💡 **Why the plain z-score missed it**
> 
> With only a few rows one extreme value can never get a very large z-score because it drags the mean and standard deviation towards itself. On small samples prefer the IQR rule or the robust z-score.

### 6.3 Real-world production example

Payment systems compare each transaction with the usual pattern of that customer rather than with the whole table. A 4000 rupee payment looks small next to the usual 9000 of customer B. For customer A it is eight times the usual amount. A global IQR check sees nothing odd while a per customer check built with groupby() and transform() catches it.

```python
import pandas as pd

txns = pd.DataFrame({
    "customer": ["A", "A", "A", "A", "A", "B", "B", "B", "B", "B"],
    "amount": [500, 450, 520, 480, 4000, 9000, 9500, 8800, 9200, 9100],
})

q1 = txns["amount"].quantile(0.25)
q3 = txns["amount"].quantile(0.75)
iqr = q3 - q1
txns["global_flag"] = ~txns["amount"].between(q1 - 1.5 * iqr, q3 + 1.5 * iqr)

grp = txns.groupby("customer")["amount"]
txns["cust_median"] = grp.transform("median")
txns["ratio_to_usual"] = (txns["amount"] / txns["cust_median"]).round(2)
txns["customer_flag"] = txns["ratio_to_usual"] > 3

print(txns)

#   customer  amount  global_flag  cust_median  ratio_to_usual  customer_flag
# 0        A     500        False        500.0            1.00          False
# 1        A     450        False        500.0            0.90          False
# 2        A     520        False        500.0            1.04          False
# 3        A     480        False        500.0            0.96          False
# 4        A    4000        False        500.0            8.00           True
# 5        B    9000        False       9100.0            0.99          False
# 6        B    9500        False       9100.0            1.04          False
# 7        B    8800        False       9100.0            0.97          False
# 8        B    9200        False       9100.0            1.01          False
# 9        B    9100        False       9100.0            1.00          False
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that detects outliers in an order amount column with the IQR method.

```python
import pandas as pd

data = pd.DataFrame({
    "order_amount": [50, 60, 55, 45, 65, 5000, 58]
})

Q1 = data["order_amount"].quantile(0.25)
Q3 = data["order_amount"].quantile(0.75)
IQR = Q3 - Q1

lower_bound = Q1 - 1.5 * IQR
upper_bound = Q3 + 1.5 * IQR
print("Q1:", Q1, "Q3:", Q3, "IQR:", IQR)
print("Bounds:", lower_bound, upper_bound)

outliers = data[(data["order_amount"] < lower_bound) | (data["order_amount"] > upper_bound)]
print("Outliers found:")
print(outliers)

# Q1: 52.5 Q3: 62.5 IQR: 10.0
# Bounds: 37.5 77.5
# Outliers found:
#    order_amount
# 5          5000
```

Once a value is confirmed as an error or as too extreme to keep you can cap it at the fence with clip() instead of deleting the whole row. The row and its other columns survive and the mean stops being dragged.

```python
import pandas as pd

amounts = pd.Series([50, 60, 55, 45, 65, 5000, 58], name="order_amount")

q1, q3 = amounts.quantile([0.25, 0.75])
iqr = q3 - q1
capped = amounts.clip(lower=q1 - 1.5 * iqr, upper=q3 + 1.5 * iqr)

print(pd.DataFrame({"raw": amounts, "capped": capped}))
print("Mean before:", round(amounts.mean(), 2), "Mean after:", round(capped.mean(), 2))

#     raw  capped
# 0    50    50.0
# 1    60    60.0
# 2    55    55.0
# 3    45    45.0
# 4    65    65.0
# 5  5000    77.5
# 6    58    58.0
# Mean before: 761.86 Mean after: 58.64
```

### 7.2 Code explanation

- quantile(0.25) and quantile(0.75) find the boundaries of the middle fifty percent of the data.
- The 1.5 times IQR rule comes from John Tukey's box plot and is the most widely used default.
- The boolean mask with | keeps rows below the lower fence or above the upper fence.
- between() in section 6.3 is a shorter way to write the same two sided check.
- clip() replaces values outside the fences with the fence values themselves.

### 7.3 Best coding practices

- Always look at a flagged outlier before deciding to remove it.
- Compute fences on training data only and store them for reuse on new data.
- Prefer capping or a separate is_outlier flag column over deleting rows when the other columns are still useful.
- Check outliers per group when groups have very different normal ranges.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for quantile() median() std() clip() and boolean filtering.
- SciPy for scipy.stats.zscore and scipy.stats.iqr which compute the same quantities on arrays.
- Matplotlib and seaborn for box plots that show the IQR fences visually.

### 8.2 Frameworks

scikit-learn provides model based detectors for many columns at once such as IsolationForest and LocalOutlierFactor. They look at combinations of features. A 9000 rupee payment at 3 AM can be unusual even when neither the amount nor the hour is extreme alone.

```python
import pandas as pd
from sklearn.ensemble import IsolationForest

df = pd.DataFrame({
    "amount": [500, 520, 480, 510, 495, 505, 490, 515, 9000, 498],
    "hour": [14, 15, 13, 14, 16, 15, 14, 13, 3, 15],
})

model = IsolationForest(contamination=0.1, random_state=42)
df["flag"] = model.fit_predict(df[["amount", "hour"]])
print(df[df["flag"] == -1])

#    amount  hour  flag
# 8    9000     3    -1
```

The contamination argument tells the model roughly what share of rows you expect to be outliers. fit_predict() returns 1 for normal rows and -1 for outliers.

### 8.3 Tools

Data validation libraries such as Great Expectations and pandera let you write rules like a column must stay between two values. Pipelines then run these rules on every new batch of data and report failures.

### 8.4 When to use each

| Situation | Method |
|---|---|
| Roughly bell shaped column with many rows | Plain z-score with a cut off of 3 |
| Skewed column or small sample | IQR fences or robust z-score with median and MAD |
| Groups with different normal ranges | Per group check with groupby() and transform() |
| Many features where only the combination is unusual | IsolationForest or LocalOutlierFactor |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches data entry and unit errors before they distort statistics or a trained model.
- Simple statistical rules are fast and easy to explain to non technical teammates.
- Robust methods keep working even when the outlier itself is very large.

### 9.2 Drawbacks

- Not every flagged outlier is a mistake. Some are genuine rare events.
- Removing outliers carelessly can throw away exactly the cases you care about such as fraud.
- Single column rules miss values that are only unusual in combination with other columns.
- Heavily skewed data such as incomes will flag many genuine values under the 1.5 times IQR rule.

### 9.3 Trade-offs

Removing or capping outliers makes means and fitted models more stable. It also hides rare cases the model might need to learn. A common middle path is to cap the value and add a boolean is_outlier column so the model still knows something unusual happened.

### 9.4 Common mistakes

- Automatically deleting every flagged row without investigating it first.
- Using the plain z-score on a small or skewed column where masking hides the outlier.
- Computing fences on the full dataset before the train and test split.
- Dropping rows in place and losing the record of which rows were removed and why.

---

## 10. Best Practices

### 10.1 Industry standards

Treat the 1.5 times IQR fence and the z-score cut off of 3 as starting points. Adjust them with domain knowledge. A bank may use a much wider fence for salary credits than for ATM withdrawals.

### 10.2 Optimization techniques

Combine a box plot with a statistical rule for a more reliable check. For skewed positive data such as prices try a log transform first. The feature transformation lesson later in this module covers it. Fences computed on the log scale flag far fewer genuine large values.

### 10.3 Performance recommendations

Compute all quantiles in one call such as quantile([0.25, 0.75]) instead of two separate passes. Use vectorised masks instead of apply() with a Python function. On very large tables compute fences once and reuse them.

---

## 11. Real Company Usage

### 11.1 Google

Google Analytics 4 runs anomaly detection on report metrics and surfaces unusual spikes or drops as insights. The idea is the same as this lesson. It learns an expected range and flags values outside it.

### 11.2 Netflix

Netflix published RAD in 2015 as part of its open source Surus project. RAD used robust principal component analysis to find unusual values in large business metrics. It is a good example of a robust method chosen because plain averages were pulled by the outliers themselves.

### 11.3 Amazon Web Services

Amazon CloudWatch offers anomaly detection on metrics. It learns an expected band for a metric such as request latency and raises an alarm when values move outside that band.

### 11.4 Payments in India

Banks and payment apps screen transactions against each customer's usual behaviour. The exact rules are private but the core idea is the per customer comparison shown in section 6.3 combined with many more features.

### 11.5 Production architecture

Production fraud and monitoring systems are large scale real time outlier detectors. They store learned thresholds or models. They score every new event and route high scores to human review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small outlier report for a public dataset such as the California housing data from scikit-learn or any sales CSV. Compare the IQR rule the plain z-score and the robust z-score on the same column.

### 12.2 Step-by-step implementation

1. Load the data into a DataFrame and pick two numeric columns.
2. Write a function iqr_flags(series) that returns a boolean mask from the Tukey fences.
3. Write a function robust_z(series) that returns the median and MAD based score.
4. Count how many rows each method flags and print the rows flagged by one method but not the other.
5. Cap the confirmed outliers with clip() and compare the mean and median before and after.

### 12.3 Production-ready approach

Fit the fences on the training split and save them as a small dictionary or JSON file. Apply the saved fences to new data. Add an is_outlier column and log every capped value with its original number so the change can be audited later.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is applying a z-score rule to a heavily skewed column and flagging hundreds of genuine values. Another is computing quantiles on a column that is still stored as text. Check dtypes with info() first.

### 13.2 Debugging techniques

If a model behaves strangely sort the column with sort_values() and look at the top and bottom ten rows. Then compare mean with median. A large gap between them is a quick sign that extreme values are pulling the mean.

### 13.3 Monitoring

Track the share of flagged rows for every batch. A sudden jump from 1 percent to 15 percent usually means an upstream change such as a new unit or a broken form rather than a real change in behaviour.

### 13.4 Logging

Log every flagged value with the rule that flagged it and the decision taken. This creates an audit trail when someone later asks why a row was capped or removed.

### 13.5 Security

Be careful that outlier rules do not unfairly exclude a legitimate group. Customers from a small town or a rare age group can look unusual simply because there are few of them in the data.

### 13.6 Cost optimization

Catching outliers before training avoids wasted training runs on a skewed dataset. Capping instead of deleting also avoids collecting replacement data for rows that were mostly fine.

---

## 14. Summary

### 14.1 Key takeaways

- An outlier is a value that differs sharply from the rest of the data.
- The IQR rule flags values beyond Q1 minus 1.5 times IQR or Q3 plus 1.5 times IQR.
- The plain z-score can miss outliers in small samples because the outlier inflates the mean and standard deviation.
- The robust z-score with median and MAD avoids that masking effect.

### 14.2 Important points to remember

- Not every outlier is a mistake. Investigate before you act.
- Capping with clip() plus a flag column is often safer than deleting rows.
- Compute fences on training data only and reuse them on new data.
- Check outliers per group when groups have different normal ranges.

### 14.3 Quick revision

Outlier detection finds values that differ sharply from the rest of the data using IQR fences z-scores or robust z-scores. You then keep cap or remove each one with a reason. The next lesson moves on to encoding categories so text columns can be turned into numbers a model can use.

