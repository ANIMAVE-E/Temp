# MAPE

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Regression)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/mape

The previous lesson covered Adjusted R squared that penalizes useless features. This last lesson of the module covers MAPE Mean Absolute Percentage Error that expresses error as an average percentage instead of an absolute amount.

![The percentage error between predicted and actual values averaged across all points](../images/mape/1785842237866-3998731.png)

*This is exactly what MAPE measures: the average error expressed as a percentage of the actual value.*

---

## 1. Introduction

### 1.1 What is it?

Mean Absolute Percentage Error or MAPE measures the average size of a regression model's errors as a percentage of the actual values rather than in absolute units.

The formula is MAPE = (100 / n) × Σ |actual − forecast| / |actual|. Each row's absolute error is divided by that row's actual value. The results are averaged and multiplied by 100. A MAPE of 8 means the forecasts were off by 8 percent of the actual value on average.

### 1.2 Why does it exist?

Absolute error metrics like MAE do not say whether an error is large or small relative to the actual value. MAPE exists to express error in an easy percentage-based way.

### 1.3 Why should you learn it?

MAPE is extremely popular in business reporting since a percentage is one of the easiest ways to communicate accuracy to non-technical stakeholders.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Telling a manager the sales forecast was off by 500 units means little without context. Telling them it was off by 5 percent immediately communicates how good or bad that is. MAPE gives exactly this percentage view.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An executive comparing forecast accuracy across products with very different sales volumes wants one consistent percentage figure not raw unit counts. MAPE provides exactly this consistent comparison.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without MAPE communicating accuracy to non-technical audiences in absolute units alone can be confusing or hard to judge without extra context.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Percentage error | An individual absolute error divided by the actual value expressed as a percentage |
| Division by zero | A problem that occurs when the actual value is zero making percentage error undefined |
| Asymmetry | An under forecast can cost at most 100 percent when forecasts are not negative but an over forecast has no upper limit |
| WAPE | Weighted absolute percentage error. Total absolute error divided by total actual value. It stays stable when some actual values are tiny or zero. |

### 3.2 Fundamental principles

MAPE divides each individual error by its corresponding actual value before averaging converting absolute error into a relative percentage-based measure.

![Finding the error for every prediction dividing each error by the actual value and averaging all those percentages](../images/mape/1785750695187-871129188.png)

*This division step is what turns a plain average error into a percentage-based one.*

### 3.3 Important components

- Individual percentage errors each error expressed relative to its actual value.
- The averaging step combining all percentage errors into one summary figure.
- The zero-value problem a key limitation whenever actual values can be zero.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the absolute error for every prediction.
> - Divide each absolute error by the absolute value of its actual value.
> - Average all those ratios.
> - Multiply by 100 to read it as a percentage. scikit-learn skips this step and returns a fraction.

### 4.2 Internal processing

MAPE reuses the same basic error calculation as MAE but adds a division step to convert each error into a percentage before averaging.

### 4.3 Data flow

Predicted and actual values combine to produce individual errors. Each error is divided by its actual value then averaged into the final MAPE score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When an actual value is zero or very close to zero dividing by it makes the percentage error blow up. This makes MAPE unstable or even undefined on data containing zero values.

![An actual value being zero or near zero dividing by it blowing up the percentage and MAPE becoming unstable or undefined](../images/mape/1785750696562-719149853.png)

*This zero-value problem is MAPE's single most important practical limitation.*

### 5.2 Component interaction

- MAPE shares its core error calculation with MAE covered earlier in this module.
- It closes out Module 16 Model Evaluation for Regression that began with MAE.
- Module 17 covered next shifts entirely to evaluating classification models instead of regression ones.

### 5.3 Scalability considerations

MAPE is computationally cheap though it requires checking for zero or near-zero actual values before calculation.

### 5.4 Where it fits in production

MAPE is widely used in business-facing forecasting reports thanks to how easily a percentage communicates accuracy.

---

## 6. Examples

### 6.1 Beginner example

A bakery in Indore forecasts daily sales of four items. Compute MAPE by hand and check it against scikit-learn.

```python
import numpy as np
from sklearn.metrics import mean_absolute_percentage_error

actual = np.array([200, 50, 120, 400])
forecast = np.array([180, 60, 126, 380])

pct_errors = np.abs(actual - forecast) / np.abs(actual) * 100
print("Percentage error per day:", pct_errors)
print("MAPE by hand:", round(pct_errors.mean(), 2), "percent")
print("sklearn returns a fraction:", round(mean_absolute_percentage_error(actual, forecast), 4))
```

Output:

```text
Percentage error per day: [10. 20.  5.  5.]
MAPE by hand: 10.0 percent
sklearn returns a fraction: 0.1
```

The item that sold 50 was off by 10 units which is 20 percent. The item that sold 400 was off by 20 units which is only 5 percent. MAPE treats every row equally so the small item pulls the average up. Note that scikit-learn returns 0.1 and not 10.

### 6.2 Intermediate example

Now add a day when an item sold nothing and a day when it sold only 2.

```python
import numpy as np
from sklearn.metrics import mean_absolute_percentage_error, mean_absolute_error

actual = np.array([120, 80, 0, 95, 2])
forecast = np.array([110, 85, 3, 100, 6])

print("MAE:", mean_absolute_error(actual, forecast))
print("MAPE:", mean_absolute_percentage_error(actual, forecast))

wape = np.abs(actual - forecast).sum() / np.abs(actual).sum()
print("WAPE:", round(wape, 4))

mask = actual != 0
print("MAPE without the zero day:", round(mean_absolute_percentage_error(actual[mask], forecast[mask]), 4))
```

Output:

```text
MAE: 5.4
MAPE: 2702159776422298.0
WAPE: 0.0909
MAPE without the zero day: 0.5496
```

scikit-learn does not raise an error on a zero actual value. It divides by a tiny epsilon instead so one zero day turns MAPE into a meaningless huge number. Even after dropping that day MAPE is about 55 percent because the forecast of 6 against an actual of 2 counts as a 200 percent error. WAPE divides total error by total sales and gives a sensible 9 percent.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Retail and demand forecasting teams frequently report MAPE as the headline accuracy figure in business reviews since a percentage is instantly understandable.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. It fits a model on ad spend to predict unit sales and scores it on a held out test set. It checks that actual values are positive before computing MAPE and also reports MAE and WAPE.

```python
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_percentage_error, mean_absolute_error

rng = np.random.default_rng(1)
n = 200
ad_spend = rng.uniform(5, 100, n)
sales = 300 + 25 * ad_spend + rng.normal(0, 150, n)
data = pd.DataFrame({"ad_spend_thousand": ad_spend, "sales_units": sales})

X = data[["ad_spend_thousand"]]
y = data["sales_units"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0)

if (y_test <= 0).any():
    raise ValueError("MAPE needs strictly positive actual values")

model = LinearRegression().fit(X_train, y_train)
pred = model.predict(X_test)

mape = mean_absolute_percentage_error(y_test, pred)
wape = np.abs(y_test - pred).sum() / np.abs(y_test).sum()
print(f"Test MAE:  {mean_absolute_error(y_test, pred):.1f} units")
print(f"Test MAPE: {mape * 100:.2f} percent")
print(f"Test WAPE: {wape * 100:.2f} percent")
```

Output:

```text
Test MAE:  104.2 units
Test MAPE: 7.99 percent
Test WAPE: 7.08 percent
```

### 7.2 Code explanation

- mean_absolute_percentage_error divides each absolute error by the actual value and averages. It returns a fraction so the code multiplies by 100.
- The ValueError guard stops the script before a zero or negative actual value can produce a meaningless MAPE.
- WAPE comes out a little lower than MAPE here because rows with low sales have larger percentage errors and MAPE weights every row equally.

### 7.3 Best coding practices

- Check for zero or near-zero actual values before relying on MAPE.
- Report MAPE alongside an absolute error metric like MAE for a fuller picture.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing mean_absolute_percentage_error which returns a fraction and not a percentage.
- Forecasting libraries such as sktime and Darts which include MAPE alongside sMAPE and MASE in their metrics modules.

### 8.2 Frameworks

Most time series and forecasting frameworks report MAPE as one of their standard built-in evaluation metrics.

### 8.3 Tools

Business dashboards and executive reports commonly display MAPE since a percentage is instantly understandable to any audience.

### 8.4 When to use each

Use MAPE for business-facing reporting on non-zero positive targets. Avoid it when actual values can be zero or negative.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Easy to explain to non-technical audiences as a simple percentage.
- Allows fair comparison of accuracy across targets of very different scales.

### 9.2 Drawbacks

- Breaks down when actual values are zero or near zero.
- Can disproportionately penalize errors on very small actual values.
- Is asymmetric. With non negative forecasts an under forecast can cost at most 100 percent while an over forecast has no ceiling. A model tuned to minimise MAPE tends to forecast low.

You can see the asymmetry with one actual value of 100.

```python
import numpy as np
from sklearn.metrics import mean_absolute_percentage_error

actual = np.array([100])
print("Forecast 50  (under by 50):", mean_absolute_percentage_error(actual, [50]))
print("Forecast 150 (over by 50): ", mean_absolute_percentage_error(actual, [150]))
print("Forecast 0   (under by 100):", mean_absolute_percentage_error(actual, [0]))
print("Forecast 300 (over by 200):", mean_absolute_percentage_error(actual, [300]))
```

Output:

```text
Forecast 50  (under by 50): 0.5
Forecast 150 (over by 50):  0.5
Forecast 0   (under by 100): 1.0
Forecast 300 (over by 200): 2.0
```

Missing by the same 50 units in either direction costs the same 50 percent. But the worst possible under forecast is 0 which costs 100 percent while an over forecast can cost 200 percent or more. Inventory teams that reward a low MAPE can end up with empty shelves.

### 9.3 Trade-offs

MAPE communicates accuracy in an extremely intuitive way. But it trades away reliability whenever the data includes zero or near-zero values.

### 9.4 Common mistakes

- Using MAPE on data that includes zero actual values without checking first.
- Reporting MAPE as the only metric hiding how it might be skewed by a few small actual values.

---

## 10. Best Practices

### 10.1 Industry standards

Use MAPE for business-facing reporting on strictly positive targets and pair it with an absolute error metric for technical review.

### 10.2 Optimization techniques

Check the target variable for zero or near-zero values before adopting MAPE as a primary metric.

### 10.3 Performance recommendations

Consider WAPE when some actual values are small. It divides total absolute error by total actual value so a slow selling item cannot dominate the score. Symmetric MAPE is another option but it has its own quirks.

---

## 11. Real Company Usage

### 11.1 M3 and M4 forecasting competitions

The M3 competition and the M4 competition led by Spyros Makridakis scored thousands of time series with symmetric MAPE. M4 combined sMAPE with MASE into one overall score so that no single percentage metric decided the winner.

### 11.2 Forecasting research

The 2006 paper Another look at measures of forecast accuracy by Rob Hyndman and Anne Koehler showed the problems of MAPE with zero and small values and proposed MASE as a scale free alternative.

### 11.3 Cloud forecasting services

Amazon Forecast the AWS forecasting service reported WAPE and MAPE and MASE among its accuracy metrics. Its documentation explained when each one is suitable.

### 11.4 Retail demand planning

Retail and FMCG demand planners commonly report MAPE or the weighted version WAPE at store and product level because buyers and category managers understand percentages.

### 11.5 Electricity load forecasting

Studies of day ahead electricity load forecasting routinely report MAPE. Grid load never drops to zero so the division problem does not arise.

### 11.6 Spreadsheets and BI tools

MAPE is easy to build as a calculated column in Excel or Power BI. That is one reason it shows up in so many monthly business reviews.

### 11.7 Production architecture

Business forecasting dashboards commonly report MAPE as the headline accuracy figure for stakeholders.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate MAE and MAPE for a sales forecasting model and compare how each communicates model accuracy.

### 12.2 Step-by-step implementation

1. Load a dataset with a strictly positive numeric target like sales figures.
2. Fit a regression model on the data.
3. Calculate both MAE and MAPE.
4. Discuss which metric communicates accuracy more clearly to a business audience.

### 12.3 Production-ready approach

A production-ready approach reports MAPE for business stakeholders while keeping MAE or RMSE available for technical evaluation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a zero actual value. scikit-learn does not raise an error. It divides by a tiny machine epsilon and returns an enormous number like 2.7 × 10¹⁵ which can silently land on a dashboard. Hand written code that divides by the actual value gives inf or nan instead.

### 13.2 Debugging techniques

If MAPE looks unexpectedly extreme check for zero or very small actual values driving a few percentage errors sky high.

### 13.3 Monitoring

Monitor MAPE in business dashboards since a rising trend often signals declining forecast quality.

### 13.4 Logging

Log MAPE alongside MAE for every model version to track both the percentage and absolute views of error.

### 13.5 Security

MAPE looks harmless to share but combined with MAE it gives a rough idea of average sales volume. When you send forecast accuracy reports to outside partners such as distributors share only the metrics they need.

### 13.6 Cost optimization

MAPE is computationally very cheap adding negligible cost to a model evaluation pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- MAPE expresses average regression error as a percentage of the actual value.
- It is easy to explain to non-technical stakeholders.
- It breaks down when actual values are zero or near zero and it favours under forecasting.

### 14.2 Important points to remember

- Never use MAPE on data with zero or negative actual values.
- scikit-learn returns MAPE as a fraction so multiply by 100 for a percentage.
- Use WAPE or MAE alongside MAPE for a fuller view.

### 14.3 Quick revision

MAPE expresses regression error as an easy-to-understand average percentage though it becomes unreliable when actual values are zero or near zero. This closes out regression evaluation. The next module shifts to evaluating classification models starting with accuracy.

