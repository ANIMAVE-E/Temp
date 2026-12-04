# Quantile Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/quantile-regression

The previous lesson covered Bayesian regression providing uncertainty across the whole prediction. This lesson covers quantile regression that directly predicts specific percentiles of the target distribution.

![Training data used to predict a specific quantile like the ninetieth percentile instead of the mean](../images/quantile-regression/1785841909416-689964817.png)

*This is exactly what quantile regression does: it predicts a specific point in the outcome distribution not just the average.*

---

## 1. Introduction

### 1.1 What is it?

Quantile regression predicts a specific percentile of the target like the median or the 90th percentile rather than the average value. A 0.9 quantile prediction of 40 minutes means that for orders like this one about 90 percent are expected to arrive within 40 minutes and about 10 percent later.

### 1.2 Why does it exist?

Ordinary least squares from lesson 1 predicts the conditional mean: the average target for a given input. The mean hides the spread. Quantile regression exists to answer questions about the spread directly such as what a bad case or a good case looks like for this input.

### 1.3 Why should you learn it?

Quantile regression is genuinely useful whenever a specific percentile rather than the average is what actually matters for a decision.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing the average commute time is useful but knowing the 90th percentile commute time the time you should plan for to rarely be late is often far more practically useful. Quantile regression can predict exactly that specific percentile.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A delivery company wants to promise a delivery window that covers ninety percent of orders not just the average delivery time. Quantile regression directly predicts that 90th percentile delivery time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Average delivery time can look fine at 30 minutes while one order in five takes over an hour. If the app promises 30 minutes half the customers are disappointed. The 90th percentile answers the real question of what time to promise so that nine out of ten orders arrive on time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Quantile (τ) | A point in a distribution below which a fraction τ of values fall. τ = 0.5 is the median and τ = 0.9 is the 90th percentile |
| Pinball loss (quantile loss) | The loss that makes a model target quantile τ by penalising under and over predictions unequally |
| Prediction interval | A range built from two quantile predictions such as the 10th and 90th percentiles |
| Coverage | The share of real outcomes that actually fall below a quantile prediction. For τ = 0.9 it should be close to 90 percent |
| Quantile crossing | When separately fitted quantile lines cross so a lower percentile predicts more than a higher one |

### 3.2 Fundamental principles

The pinball loss for a residual r = y − ŷ is τ·r when the model under predicts (r ≥ 0) and (τ − 1)·r when it over predicts. For τ = 0.9 an under prediction costs 0.9 per minute while an over prediction costs only 0.1 per minute. The cheapest line is then one that sits above about 90 percent of the points. For τ = 0.5 both sides cost the same and the model predicts the median which is why median regression is robust to outliers.

![Regular regression predicting the average and quantile regression predicting a chosen percentile both compared as outputs](../images/quantile-regression/1785745759239-791654707.png)

*This is exactly the key difference that separates quantile regression from the standard regression techniques covered so far.*

### 3.3 Important components

- The target quantile like the 10th 50th or 90th percentile.
- The quantile loss function driving the model to target that specific percentile.
- Multiple quantile models together that can build a full prediction range.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide which specific percentile actually matters for your problem.
> - Fit a quantile regression model targeting that percentile.
> - Optionally fit several models at different percentiles for a full range.
> - Use the resulting predictions to plan for the specific outcome you care about.

### 4.2 Internal processing

![A 10th percentile line as a lower bound a 50th percentile line as the median and a 90th percentile line as an upper bound together forming a prediction range](../images/quantile-regression/1785745760839-151237816.png)

*Combining several quantile predictions together like this builds a genuinely useful prediction range rather than just a single number.*

### 4.3 Data flow

Training data passes through a specialized quantile loss calculation producing a model that specifically targets the chosen percentile of the target distribution.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson still uses a linear-style model underneath. The next lesson introduces a fundamentally different modeling approach called Support Vector Regression.

![This lesson covering still a linear-style model underneath with the next lesson covering a fundamentally different modeling approach](../images/quantile-regression/1785745762253-117246741.png)

*Having thoroughly covered linear-based regression techniques the next lesson introduces a genuinely different family of algorithms.*

### 5.2 Component interaction

- Quantile regression offers a complementary alternative to the Bayesian regression covered in the previous lesson. Bayesian regression assumes a noise distribution. Quantile regression makes no such assumption and learns each percentile directly.
- It connects directly to the percentiles and statistical summaries covered in Module 3.
- Support Vector Regression covered next introduces a genuinely different algorithm family for the rest of this module.

### 5.3 Scalability considerations

Linear quantile regression is solved as a linear program. scikit-learn's QuantileRegressor uses the HiGHS solver which handles tens of thousands of rows well but gets slow on millions. For large data use a gradient boosting model with a quantile loss or statsmodels QuantReg. Each extra quantile means another full fit.

### 5.4 Where it fits in production

Production systems use quantile regression specifically when planning around a particular percentile like a service level guarantee matters more than the average.

---

## 6. Examples

### 6.1 Beginner example

Predicting the median exam score from hours studied when one student scored far below the trend. The median line ignores the outlier while the mean line from least squares is dragged down.

```python
import numpy as np
from sklearn.linear_model import LinearRegression, QuantileRegressor

hours = np.array([1, 2, 3, 4, 5, 6, 7, 8]).reshape(-1, 1)
score = np.array([50, 55, 60, 65, 70, 75, 80, 20])

mean_line = LinearRegression().fit(hours, score)
median_line = QuantileRegressor(quantile=0.5, alpha=0).fit(hours, score)

print("Least squares slope:", round(float(mean_line.coef_[0]), 2))
print("Median regression slope:", round(float(median_line.coef_[0]), 2))
print("Predicted score for 6 hours:", round(float(mean_line.predict([[6]])[0]), 1), "vs", round(float(median_line.predict([[6]])[0]), 1))

# Output:
# Least squares slope: -0.42
# Median regression slope: 5.0
# Predicted score for 6 hours: 58.8 vs 75.0
```

One bad row turns the least squares slope negative so more study appears to lower marks. The median line keeps the true slope of 5 marks per hour.

### 6.2 Intermediate example

Fitting quantile regression models at the 10th 50th and 90th percentiles to build a delivery time range. The spread of delivery times grows with distance so the three lines fan out. The last line checks coverage on fresh data.

```python
import numpy as np
from sklearn.linear_model import QuantileRegressor

rng = np.random.default_rng(0)
def make(n):
    km = rng.uniform(1, 12, n)
    minutes = 10 + 3 * km + rng.normal(0, 1 + 0.8 * km, n)
    return km.reshape(-1, 1), minutes

X_train, y_train = make(400)
X_test, y_test = make(400)

for q in [0.1, 0.5, 0.9]:
    model = QuantileRegressor(quantile=q, alpha=0).fit(X_train, y_train)
    at_2, at_10 = model.predict([[2], [10]])
    below = (y_test <= model.predict(X_test)).mean()
    print(f"q={q}: 2 km={at_2:.1f} min  10 km={at_10:.1f} min  test coverage={below:.0%}")

# Output:
# q=0.1: 2 km=13.0 min  10 km=27.9 min  test coverage=10%
# q=0.5: 2 km=15.9 min  10 km=39.9 min  test coverage=47%
# q=0.9: 2 km=19.4 min  10 km=51.4 min  test coverage=88%
```

At 2 km the gap between the 10th and 90th percentile is small. At 10 km it is much wider. A single mean line could never show that. The coverage numbers on unseen data land close to 10 50 and 90 percent which means the models are well calibrated.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Amazon's forecasting research team published MQ-RNN in 2017 a neural network trained with the quantile loss to produce P10 P50 and P90 demand forecasts. The same P10 P50 P90 style was the default output of the Amazon Forecast service. Retail teams stock to a high percentile rather than to the average so they rarely run out.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example fitting a quantile regression model using scikit-learn.

```python
import pandas as pd
from sklearn.linear_model import QuantileRegressor

data = pd.DataFrame({
    "distance_km": [1, 3, 5, 7, 9, 11],
    "delivery_minutes": [10, 18, 25, 40, 42, 60]
})

X = data[["distance_km"]]
y = data["delivery_minutes"]

model_90th = QuantileRegressor(quantile=0.9, alpha=0)
model_90th.fit(X, y)

print("90th percentile predictions:", model_90th.predict(X).round(1).tolist())
print("Actual:", y.tolist())

# Output:
# 90th percentile predictions: [10.0, 20.0, 30.0, 40.0, 50.0, 60.0]
# Actual: [10, 18, 25, 40, 42, 60]
```

### 7.2 Code explanation

- quantile=0.9 tells the model to target the 90th percentile of delivery time not the average.
- alpha=0 switches off the L1 penalty. QuantileRegressor's default is alpha=1.0 which silently shrinks the coefficients so always set it on purpose.
- With only six rows the 90th percentile line passes exactly through three of the points (1 7 and 11 km) and sits above the other three. Real models need far more data for the upper quantiles to be stable.
- Fitting a separate model at a different quantile value gives a different percentile line.

### 7.3 Best coding practices

- Fit multiple quantile models together when a full prediction range is genuinely needed.
- Choose the target quantile based on the actual real-world decision the prediction will inform.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing QuantileRegressor for straightforward quantile regression.
- statsmodels providing a more detailed traditional quantile regression implementation.

### 8.2 Frameworks

Gradient boosting libraries covered later in this module support the quantile loss directly. scikit-learn's GradientBoostingRegressor uses loss='quantile' with alpha set to the quantile and HistGradientBoostingRegressor uses loss='quantile' with the quantile parameter. LightGBM has objective='quantile' and XGBoost has objective='reg:quantileerror'.

### 8.3 Tools

Visualization tools can plot multiple quantile predictions together to display a clear useful prediction range.

### 8.4 When to use each

Use quantile regression when a specific percentile rather than the average matters most for your decision. The next lesson covers Support Vector Regression a fundamentally different modeling approach.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly targets a specific practically useful percentile.
- Can be combined across several percentiles to build a full prediction range.

### 9.2 Drawbacks

- Requires training a separate model for each target percentile.
- Separately fitted quantile lines can cross so the 10th percentile may come out above the 50th for some inputs. Sort the predictions or use a model that fits all quantiles jointly.
- Extreme quantiles such as 0.99 need a lot of data because only 1 percent of rows sit above them.

### 9.3 Trade-offs

Quantile regression targets exactly the percentile a decision needs. But it trades away the single simple average prediction that standard regression provides.

### 9.4 Common mistakes

- Using the median quantile when the average was actually needed or vice versa.
- Forgetting that separate models are needed for each different target percentile.

---

## 10. Best Practices

### 10.1 Industry standards

Choose the target quantile based on the specific real-world decision the prediction will support.

### 10.2 Optimization techniques

Fit several quantile models together when a full prediction range genuinely adds value.

### 10.3 Performance recommendations

Validate quantile predictions by checking how often actual outcomes fall below the predicted percentile as expected.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Retail demand forecasting: Amazon's MQ-RNN research and the P10 P50 P90 forecasts of Amazon Forecast.
- Economics: Koenker and Bassett introduced quantile regression in 1978 and it is widely used to study wage gaps at the bottom and top of the pay scale.
- Gradient boosting in industry: LightGBM and XGBoost quantile objectives are a common way to build prediction intervals for tabular data.
- Service level planning: engineering teams track p95 and p99 latency rather than averages and quantile models predict those percentiles.

### 11.2 Production architecture

Production systems needing a service level guarantee commonly rely on quantile regression to set realistic well-validated upper-bound estimates.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit quantile regression models at several percentiles on a real dataset to build a full prediction range.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric feature and target.
2. Fit QuantileRegressor models at the 10th 50th and 90th percentiles.
3. Plot all three prediction lines together.
4. Discuss what practical decision each percentile could support.

### 12.3 Production-ready approach

A production-ready approach validates each quantile model's calibration confirming that actual outcomes fall below the predicted percentile roughly as often as expected.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is confusing a quantile prediction with an average prediction leading to misinterpreted results.

### 13.2 Debugging techniques

If quantile predictions look inconsistent verify the correct quantile value was set for each specific model.

### 13.3 Monitoring

Monitor how often actual outcomes fall below the predicted percentile in production confirming the model stays well calibrated over time.

### 13.4 Logging

Log the exact target quantile used for each specific model version.

### 13.5 Security

Quantile predictions often become promises to customers such as a delivery time. If someone can push a few extreme values into the training data the 90th percentile line shifts and the promise changes. Validate training data ranges and watch coverage on live data so manipulation shows up quickly.

### 13.6 Cost optimization

Fitting only the specific quantiles genuinely needed avoids the extra cost of training unnecessary additional models.

---

## 14. Summary

### 14.1 Key takeaways

- Quantile regression predicts a specific percentile of the target not just the average.
- Multiple quantile models together can build a full useful prediction range.
- It requires choosing the target quantile based on the actual decision it will inform.

### 14.2 Important points to remember

- Choose the target quantile based on real-world decision needs.
- Fit separate models for each different target percentile.
- Validate calibration by checking how often actual outcomes fall below the predicted percentile.

### 14.3 Quick revision

Quantile regression predicts a specific percentile of the target like the median or 90th percentile rather than just the average. The next lesson covers Support Vector Regression a fundamentally different modeling approach.

