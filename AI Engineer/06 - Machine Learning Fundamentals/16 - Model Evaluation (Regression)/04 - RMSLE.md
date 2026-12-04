# RMSLE

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Regression)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/rmsle

The previous lesson covered RMSE reported on the same scale as the target variable and sensitive to outliers. This lesson covers Root Mean Squared Log Error that works on a log scale and handles skewed data better.

![Predicted and actual values with a log applied before the squared error suited to values spanning many orders of magnitude](../images/rmsle/1785842232514-207165655.png)

*This is exactly what RMSLE does: it applies a log before measuring error making it well suited to values that vary hugely in scale.*

---

## 1. Introduction

### 1.1 What is it?

Root Mean Squared Log Error or RMSLE is RMSE calculated on log(1 + value) instead of the raw value. The formula is RMSLE = √( mean( (log(1 + ŷ) − log(1 + y))² ) ) where y is the actual value and ŷ is the prediction. The +1 lets the metric handle a true value of zero because log(0) is undefined.

Because log(1 + ŷ) − log(1 + y) = log((1 + ŷ) / (1 + y)) the metric really measures the ratio between prediction and truth. Predicting 110 for 100 and 11,000 for 10,000 cost almost the same.

### 1.2 Why does it exist?

Some targets span a huge range. Website visits can go from ten to ten million in the same dataset. With RMSE a 10 percent miss on the biggest page swamps every other error. RMSLE exists so that each row is judged by how far off it was in proportion to its size.

### 1.3 Why should you learn it?

RMSLE is common in forecasting competitions and business problems involving counts sales or other widely-varying quantities.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Being off by 100 units when predicting 100000 daily views is a tiny mistake. Being off by 100 units when predicting 150 is a huge mistake. RMSLE reflects this relative sense of error while plain RMSE would not.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retailer forecasting sales across thousands of products from a handful of units to millions needs a metric that treats relative error consistently across that huge range. RMSLE handles this well.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without RMSLE a metric like RMSE would let errors on huge values dominate the score drowning out important mistakes made on small values.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Log transform | Applying a logarithm to compress a wide range of values |
| log1p | log(1 + x). NumPy has np.log1p and its inverse np.expm1 |
| Relative error | Error measured as a proportion of the actual value not an absolute amount |
| Skewed data | Data where most values are small but a few are extremely large |

### 3.2 Fundamental principles

The logarithm compresses large numbers much more than small ones. 10 becomes about 2.4 while 10,000 becomes about 9.2. A gap of 100 at the top of the range almost disappears while the same gap near the bottom stays large. That is why RMSLE focuses on relative rather than absolute error. For values close to zero the +1 matters and the metric behaves more like an absolute error.

![Taking the log of predicted and actual values calculating squared errors on those log values then averaging and taking the square root](../images/rmsle/1785750451913-348694138.png)

*This log step at the very start is the only real difference between RMSLE and RMSE.*

### 3.3 Important components

- The log1p transform applied to both predicted and actual values before calculating error.
- Relative error focus treating a given percentage mistake roughly the same regardless of scale.
- Asymmetric penalty. For the same absolute gap an underestimate costs more than an overestimate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute log(1 + value) for every predicted and actual value.
> - Calculate the squared difference between these log values.
> - Average all the squared log errors.
> - Take the square root of that average.

### 4.2 Internal processing

RMSLE runs the exact same calculation as RMSE on log1p transformed values. One useful result follows. Minimising RMSLE on y is the same as minimising RMSE on log1p(y). So when a competition or a business scores you on RMSLE the usual trick is to train the model on log1p(y) with an ordinary squared error loss and convert predictions back with expm1.

### 4.3 Data flow

Predicted and actual values are first log-transformed. From there they flow through the same squaring averaging and square-root steps used by RMSE.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

RMSLE treats underestimating a value more harshly than overestimating it by the same absolute amount. For a true value of 100 predicting 50 gives an error of about 0.683 while predicting 150 gives about 0.402. The ratio 101/51 is bigger than 151/101 so the log gap is bigger. This suits problems where running out of stock hurts more than holding a little extra.

![Underestimating a value being penalized more heavily and overestimating by the same absolute amount being penalized less heavily](../images/rmsle/1785750453276-556413046.png)

*This asymmetric treatment is a defining sometimes surprising feature of RMSLE.*

### 5.2 Component interaction

- RMSLE reuses the same core formula as RMSE covered in the previous lesson adding a log transform step.
- It is especially useful for the kind of skewed wide-range data seen in demand forecasting.
- R squared covered next shifts focus from error size to how much variance the model explains.

### 5.3 Scalability considerations

RMSLE is computationally cheap. The target and predictions should be non-negative because log(1 + x) is undefined at x ≤ −1. Recent scikit-learn versions raise a ValueError only for values ≤ −1 while older versions rejected any negative value. In practice clip predictions at zero.

### 5.4 Where it fits in production

RMSLE is commonly used in demand forecasting and count-prediction systems where target values can vary across several orders of magnitude.

---

## 6. Examples

### 6.1 Beginner example

Two products have true daily sales of 150 and 100,000. In one case the model misses the small product by 100 and in the other it misses the big product by 100. RMSE cannot tell the two cases apart. RMSLE says the first miss is about a thousand times worse. The second half shows the asymmetry for a true value of 100.

```python
import numpy as np
from sklearn.metrics import root_mean_squared_error, root_mean_squared_log_error
y_true = np.array([150, 100000])
small_miss = np.array([50, 100000])
big_miss = np.array([150, 99900])
for name, pred in [("Off by 100 on the small item", small_miss), ("Off by 100 on the big item", big_miss)]:
    print(name, "| RMSE:", round(root_mean_squared_error(y_true, pred), 2), "| RMSLE:", round(root_mean_squared_log_error(y_true, pred), 4))
print("Under by 50:", round(root_mean_squared_log_error([100], [50]), 4))
print("Over by 50:", round(root_mean_squared_log_error([100], [150]), 4))
```

```text
Off by 100 on the small item | RMSE: 70.71 | RMSLE: 0.7675
Off by 100 on the big item | RMSE: 70.71 | RMSLE: 0.0007
Under by 50: 0.6833
Over by 50: 0.4022
```

### 6.2 Intermediate example

Compare RMSE and RMSLE on a skewed dataset where one model is trained on the raw target and another on log1p of the target. The complete implementation in section 7 does exactly this. Notice that the log trained model wins hugely on RMSLE while RMSE barely moves because RMSE is dominated by a few very large rows.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> RMSLE became well known through Kaggle forecasting competitions such as Bike Sharing Demand Recruit Restaurant Visitor Forecasting and Mercari Price Suggestion. In all of them targets span a wide range and the winning recipes trained on log1p of the target.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on 500 synthetic rows where daily views grow with ad spend and vary over several orders of magnitude. It trains one linear model on raw views and one on log1p(views) and scores both with RMSE and RMSLE. It also checks the formula by hand.

```python
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import root_mean_squared_error, root_mean_squared_log_error

rng = np.random.default_rng(42)
ad_spend = rng.uniform(1, 10000, size=500)
daily_views = np.round(30 * ad_spend ** 0.9 * rng.lognormal(0, 0.3, size=500))
data = pd.DataFrame({"log_ad_spend": np.log1p(ad_spend), "daily_views": daily_views})

X_train, X_test, y_train, y_test = train_test_split(
    data[["log_ad_spend"]], data["daily_views"], test_size=0.2, random_state=42
)

raw_model = LinearRegression().fit(X_train, y_train)
raw_pred = np.clip(raw_model.predict(X_test), 0, None)

log_model = LinearRegression().fit(X_train, np.log1p(y_train))
log_pred = np.expm1(log_model.predict(X_test))

for name, pred in [("Trained on raw views", raw_pred), ("Trained on log1p(views)", log_pred)]:
    rmse = root_mean_squared_error(y_test, pred)
    rmsle = root_mean_squared_log_error(y_test, pred)
    print(f"{name:<24} RMSE: {rmse:>10,.0f}   RMSLE: {rmsle:.3f}")

manual = np.sqrt(np.mean((np.log1p(log_pred) - np.log1p(y_test)) ** 2))
print("Manual RMSLE matches:", np.isclose(manual, root_mean_squared_log_error(y_test, log_pred)))
```

```text
Trained on raw views     RMSE:     24,701   RMSLE: 2.558
Trained on log1p(views)  RMSE:     22,425   RMSLE: 0.291
Manual RMSLE matches: True
```

### 7.2 Code explanation

- root_mean_squared_log_error (scikit-learn 1.4 and later) returns RMSLE directly. Older code used np.sqrt(mean_squared_log_error(...)) or mean_squared_log_error(..., squared=False) and the squared argument has since been removed.
- np.clip keeps the raw model's predictions at zero or above. A straight line fitted to skewed data often predicts negative views for small budgets.
- The log model is trained on np.log1p(y_train) and its predictions are converted back with np.expm1 so both models are scored on the same scale.
- The manual line shows the metric is nothing more than RMSE between log1p(prediction) and log1p(actual).

### 7.3 Best coding practices

- Use RMSLE only on targets that are zero or positive such as counts prices and sales.
- Clip negative predictions at zero before scoring.
- If you will be judged on RMSLE train on log1p(y) and invert with expm1.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing mean_squared_log_error and root_mean_squared_log_error.
- NumPy providing log1p expm1 and clip for manual calculations and target transforms.
- scikit-learn's TransformedTargetRegressor which can wrap any model with func=np.log1p and inverse_func=np.expm1.

### 8.2 Frameworks

Gradient boosting libraries do not need a special RMSLE loss. You train them with squared error on log1p(y). XGBoost also ships a reg:squaredlogerror objective and an rmsle evaluation metric for when you prefer to keep the raw target.

### 8.3 Tools

Kaggle has used RMSLE as the official leaderboard metric in several competitions with skewed targets. Plotting a histogram of y before choosing a metric quickly shows whether the target is skewed enough to need it.

### 8.4 When to use each

Use RMSLE specifically for non-negative widely-skewed targets like counts or sales where relative error matters more than absolute error.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles widely-skewed data far better than plain RMSE.
- Focuses on relative error treating a given percentage mistake consistently across scales.

### 9.2 Drawbacks

- Only works on non-negative values since logarithms of negative numbers are undefined.
- Its asymmetric treatment of underestimation and overestimation can surprise newcomers.

### 9.3 Trade-offs

RMSLE handles skewed wide-range data much better than RMSE. But it trades away the ability to handle negative target values at all.

### 9.4 Common mistakes

- Applying RMSLE to data that includes negative values without any adjustment.
- Not realizing RMSLE penalizes underestimation more heavily than overestimation.

---

## 10. Best Practices

### 10.1 Industry standards

Use RMSLE specifically for skewed non-negative targets like sales counts demand or population figures.

### 10.2 Optimization techniques

Clip negative predictions to zero before calculating RMSLE. Better still train on log1p(y) so predictions after expm1 can never fall below −1.

### 10.3 Performance recommendations

Compare RMSLE against RMSE on the same data to confirm which one better reflects your actual business priorities.

---

## 11. Real Company Usage

### 11.1 Bike Sharing Demand

Kaggle's Bike Sharing Demand competition scored hourly rental counts with RMSLE. Counts ran from zero at night to many hundreds at rush hour.

### 11.2 Recruit Restaurant Visitor Forecasting

This Kaggle competition from the Japanese company Recruit Holdings asked for daily restaurant visitor forecasts and was scored on RMSLE.

### 11.3 Mercari Price Suggestion

Mercari a Japanese shopping app ran a Kaggle competition to suggest listing prices. Prices ranged from a few dollars to thousands and the metric was RMSLE.

### 11.4 Corporación Favorita

The Ecuadorian grocery chain Corporación Favorita ran a sales forecasting competition on Kaggle scored with a normalised weighted RMSLE that gave perishable items a higher weight.

### 11.5 Production architecture

Production forecasting pipelines dealing with skewed count data commonly report RMSLE alongside more standard metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate RMSE and RMSLE for a skewed dataset and compare how differently they score the same predictions.

### 12.2 Step-by-step implementation

1. Load or create a dataset where the target variable spans several orders of magnitude.
2. Fit a regression model on the data.
3. Calculate both RMSE and RMSLE.
4. Discuss which metric better reflects the actual business priority.

### 12.3 Production-ready approach

A production-ready approach uses RMSLE specifically for skewed non-negative targets and RMSE or MAE otherwise.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing negative predictions into an RMSLE calculation that raises an error since logarithms of negative numbers are undefined.

### 13.2 Debugging techniques

If RMSLE calculation fails check for negative predictions or actual values first since that is the most common cause.

### 13.3 Monitoring

Monitor RMSLE in production for any forecasting system dealing with widely-varying non-negative target values.

### 13.4 Logging

Log RMSLE alongside RMSE to track both relative and absolute error trends over time.

### 13.5 Security

RMSLE adds no security risk of its own. The data behind it such as product sales is often commercially sensitive so the usual access controls on forecasts and logs still apply.

### 13.6 Cost optimization

RMSLE adds negligible computational cost since the log transform is a very cheap operation.

---

## 14. Summary

### 14.1 Key takeaways

- RMSLE applies RMSE's formula to log(1 + value) of predicted and actual values.
- It measures the ratio between prediction and truth so it handles skewed wide-range data far better than plain RMSE.
- It is meant for non-negative targets.

### 14.2 Important points to remember

- For the same absolute gap RMSLE penalises underestimation more than overestimation.
- Use it for counts sales prices or other widely varying non-negative targets.
- Minimising RMSLE equals minimising RMSE on log1p(y) so train on the log target.

### 14.3 Quick revision

RMSLE applies RMSE's calculation on a log scale making it well suited to skewed wide-range non-negative data. The next lesson covers R squared that shifts focus from error size to how much variance the model actually explains.

