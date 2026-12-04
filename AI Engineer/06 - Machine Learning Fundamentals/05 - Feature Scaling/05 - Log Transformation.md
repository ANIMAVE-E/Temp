# Log Transformation

*AI Engineer › Machine Learning Fundamentals › Feature Scaling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/log-transformation

The previous lesson covered min-max scaling which changes the scale but never the shape of a distribution. This lesson introduces a non-linear technique the log transform which changes the shape itself and is used to tame heavily right-skewed data.

![Skewed data with the log function applied producing a more symmetric distribution](../images/log-transformation/1785841579399-191799205.png)

*This is exactly what a log transformation does: it pulls in a long right tail making skewed data closer to symmetric.*

---

## 1. Introduction

### 1.1 What is it?

A log transformation replaces each value x with log(x) or more safely log(1 + x). Large values are compressed much more than small ones. Going from 10 to 100 and from 100 to 1000 both add the same amount on a log scale because each step is ten times larger.

### 1.2 Why does it exist?

Features like income or house prices or city population span several orders of magnitude. A few huge values form a long right tail. A log transform pulls that tail in and turns multiplicative differences into additive ones which linear models handle much better.

### 1.3 Why should you learn it?

Right-skewed money and count features show up in almost every real project. The log transform is the first tool most practitioners reach for and it is also the basis of common metrics such as RMSLE.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The Richter scale for earthquakes is logarithmic. Each whole step up means about ten times larger ground motion and roughly 32 times more energy. Writing magnitudes 5 and 7 is far easier than writing raw amplitudes that differ by a factor of 100. A log transform does the same for a feature that spans a huge range.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset of Indian company revenues ranges from a few lakh rupees for small firms to tens of thousands of crores for the largest. A linear model fitted on raw revenue is driven almost entirely by the few giants. After a log transform a doubling of revenue means the same change whether the company is small or huge.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a log transform a few extremely large values dominate squared error losses and gradients. The model spends its effort fitting the giants and does poorly on the typical rows that matter most.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Logarithm | The inverse of exponentiation. log(x) grows slowly so large values are compressed more than small ones |
| log1p | Computes log(1 + x). It works for zero and is numerically accurate for small x |
| expm1 | Computes exp(x) − 1 which exactly reverses log1p |
| Right-skewed data | Data with a long tail of unusually large values and a mean above the median |
| Skewness | A number that measures asymmetry. Zero means symmetric and positive means a right tail |

### 3.2 Fundamental principles

A log transform turns ratios into differences: log(a × b) = log(a) + log(b). So a value ten times larger than another always sits the same distance away after the transform. The base of the logarithm does not change the shape because log10 and natural log differ only by a constant factor.

![A small value of 100 and a huge value of 1000000 both going through a log transform to end up on a manageable scale](../images/log-transformation/1785741950950-213896870.png)

*This is precisely the compressing effect that makes log transforms so useful for heavily skewed data.*

### 3.3 Important components

- The natural logarithm np.log which is the usual choice in machine learning code.
- log1p a safe version that handles zero values.
- The inverse expm1 that converts predictions back to the original scale.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Plot the feature or compute its skewness to confirm a strong right tail.
> - Confirm the feature contains no values at or below −1. For log1p values must be greater than −1 and for plain log strictly positive.
> - Apply np.log1p to the feature or wrap it in a FunctionTransformer inside a Pipeline.
> - Recheck skewness and keep the transform only if it helped.

### 4.2 Internal processing

![A plain log of zero being an undefined error log1p adding one first and safely handling zero values as a result](../images/log-transformation/1785741952373-274426966.png)

*This small but important detail using log1p instead of a plain log avoids a very common bug when a feature contains zero values.*

### 4.3 Data flow

Prices of 2 lakh and 50 lakh rupees differ by a factor of 25. After log1p they become about 12.21 and 15.42. The gap is now about 3.2 units which is simply log(25). Every row passes through the same fixed formula so there is nothing to fit and no risk of leakage from the transform itself.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers one specific fixed transformation. The next lesson introduces a more flexible family of transformations called power transformations which choose the strength of the transform from the data.

![This lesson covering one specific fixed transformation with the next lesson covering a flexible family of transformations](../images/log-transformation/1785741953918-407706988.png)

*The log transform is a single specific tool. The next lesson generalizes this idea into a more flexible tunable family of transformations.*

### 5.2 Component interaction

- The log transform follows directly from the Univariate Analysis lesson in Module 3 where you learned to spot skewed distributions.
- It is one case of the general Feature Transformation idea from the NumPy and Pandas course.
- When the target is log-transformed predictions must be converted back with expm1 before reporting. Regression models in Module 10 often benefit from this on skewed targets.

### 5.3 Scalability considerations

A log transform is a single vectorised function call. It needs no fitting pass and scales to any dataset size.

### 5.4 Where it fits in production

Production systems apply the exact same log formula used in training to every new record. Putting it in a FunctionTransformer or TransformedTargetRegressor keeps it inside the saved model so nobody forgets it.

---

## 6. Examples

### 6.1 Beginner example

Apply log1p to a skewed column of house prices in lakh rupees and measure the change in skewness.

```python
import numpy as np
import pandas as pd

prices = pd.Series([35, 42, 48, 55, 60, 72, 85, 110, 150, 240, 900], name="price_lakh")

log_prices = np.log1p(prices)

print("Skew before:", round(prices.skew(), 2))
print("Skew after log1p:", round(log_prices.skew(), 2))
print("Ratio max to min before:", round(prices.max() / prices.min(), 1))
print("Ratio max to min after:", round(log_prices.max() / log_prices.min(), 2))

# Output:
# Skew before: 3.0
# Skew after log1p: 1.54
# Ratio max to min before: 25.7
# Ratio max to min after: 1.9
```

The skewness halves and the gap between the cheapest and most expensive house shrinks from a factor of about 26 to under 2. The skewness is still positive because one house at 900 lakh is extreme even on a log scale. When a fixed log is not enough the power transforms in the next lessons can choose a stronger or weaker transform.

### 6.2 Intermediate example

Log-transform a target variable inside TransformedTargetRegressor so the model trains on log prices and predictions come back in rupees automatically.

```python
import numpy as np
from sklearn.compose import TransformedTargetRegressor
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_percentage_error
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(42)
area = rng.uniform(400, 3000, size=300)
price = np.exp(10 + 0.0009 * area + rng.normal(0, 0.25, size=300))
X = area.reshape(-1, 1)

X_train, X_test, y_train, y_test = train_test_split(X, price, random_state=0)

plain = LinearRegression().fit(X_train, y_train)
logged = TransformedTargetRegressor(
    regressor=LinearRegression(), func=np.log1p, inverse_func=np.expm1
).fit(X_train, y_train)

print("MAPE plain target:", round(mean_absolute_percentage_error(y_test, plain.predict(X_test)), 3))
print("MAPE log target:", round(mean_absolute_percentage_error(y_test, logged.predict(X_test)), 3))

# Output:
# MAPE plain target: 0.305
# MAPE log target: 0.214
```

The prices here grow exponentially with area so a straight line on raw prices fits badly. Training on log prices lowers the mean absolute percentage error from about 30 percent to about 21 percent. TransformedTargetRegressor applies log1p before fitting and expm1 after predicting so you can never forget the reverse step.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> House price models commonly train on log prices. Kaggle's well known House Prices competition even scores submissions by RMSE between the log of predicted and actual prices so a 10 percent miss on a cheap house counts the same as a 10 percent miss on an expensive one.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying a log transform and reversing it correctly.

```python
import pandas as pd
import numpy as np

data = pd.DataFrame({
    "price": [200000, 220000, 210000, 195000, 205000, 5000000]
})

data["price_log"] = np.log1p(data["price"])
print("Log-transformed values:", data["price_log"].round(2).tolist())

data["price_back"] = np.expm1(data["price_log"])
print("Values converted back:", data["price_back"].round(0).tolist())

# Output:
# Log-transformed values: [12.21, 12.3, 12.25, 12.18, 12.23, 15.42]
# Values converted back: [200000.0, 220000.0, 210000.0, 195000.0, 205000.0, 5000000.0]
```

### 7.2 Code explanation

- np.log1p compresses the 50 lakh outlier to 15.42 while the normal prices sit around 12.2.
- np.expm1 reverses the transform exactly and gives back the original prices.
- Notice that the outlier is now only about 3 units away from the rest instead of 48 lakh rupees.

### 7.3 Best coding practices

- Use log1p instead of a plain log when a feature can contain zeros.
- Convert predictions back to the original scale before reporting or computing business metrics.
- Remember that expm1 of an average log prediction is closer to the median than the mean. If you need unbiased totals such as monthly revenue check the bias on a validation set.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy providing log log1p and expm1.
- pandas for checking skewness with Series.skew() before and after the transform.
- scikit-learn FunctionTransformer and TransformedTargetRegressor for putting the transform inside a Pipeline.

### 8.2 Frameworks

scikit-learn Pipelines can include a FunctionTransformer with func=np.log1p and inverse_func=np.expm1 as a preprocessing step for features and TransformedTargetRegressor for the target.

### 8.3 Tools

seaborn histplot with log_scale=True and pandas Series.skew() are quick ways to see whether a feature would benefit from a log transform before you commit to it.

### 8.4 When to use each

Use a log transform for strongly right-skewed non-negative data. The next lesson covers Power Transformation a more flexible family of transformations.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Compresses a wide range of values into a manageable scale.
- Turns multiplicative effects into additive ones which suits linear models.
- Simple and well understood and exactly reversible.

### 9.2 Drawbacks

- Plain log needs strictly positive values and log1p needs values above −1. Negative values need a different method such as Yeo-Johnson later in this module.
- The strength is fixed. It can under-correct strong skew or over-correct mild skew and create a left tail.
- Back-transformed predictions estimate the median rather than the mean.

### 9.3 Trade-offs

A log transform is simple and highly interpretable. But it trades away the flexibility of a more tunable adjustable transformation.

### 9.4 Common mistakes

- Applying a plain log to data containing zeros which produces negative infinity.
- Forgetting to convert predictions back to the original scale after training on a log target.
- Log-transforming every numeric column including ones that were not skewed.

---

## 10. Best Practices

### 10.1 Industry standards

Always check skewness before and after applying a log transform to confirm it actually helped.

### 10.2 Optimization techniques

Use log1p by default for non-negative counts and amounts so zeros are handled without extra checks.

### 10.3 Performance recommendations

Apply a log transform selectively to features that show genuine right-skew not indiscriminately to every numeric column.

---

## 11. Real Company Usage

### 11.1 Google Machine Learning Crash Course

Google's Machine Learning Crash Course teaches log scaling as one of its core numerical data techniques and recommends it for features that follow a power law where a few values are huge and most are small.

### 11.2 OpenAI Whisper

OpenAI's Whisper speech recognition model converts audio into a log-Mel spectrogram before the transformer sees it. Taking the log of audio energy compresses its huge dynamic range in the same way this lesson compresses prices.

### 11.3 Kaggle House Prices competition

Kaggle's House Prices Advanced Regression Techniques competition evaluates RMSE on the logarithm of sale prices. Most strong public solutions train directly on log prices for this reason.

### 11.4 RMSLE metric

Root mean squared logarithmic error is RMSE computed after log1p on both actual and predicted values. scikit-learn ships it as root_mean_squared_log_error and many forecasting competitions use it for demand and sales targets.

### 11.5 scikit-learn documentation

The scikit-learn user guide demonstrates TransformedTargetRegressor with log1p and expm1 on a skewed regression target and shows how much the fit improves.

### 11.6 Decibels and pH

Sound levels in decibels and acidity as pH are both logarithmic scales used across engineering and science. They exist for the same reason as this lesson: raw values span too many orders of magnitude to read on a linear scale.

### 11.7 Production architecture

Production pipelines keep the log transform inside the saved model and apply the reverse step automatically before predictions are shown to users.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply a log transform to a skewed feature in a real dataset and confirm the improvement.

### 12.2 Step-by-step implementation

1. Load a dataset with a heavily right-skewed numeric column.
2. Check its skewness before any transformation.
3. Apply a log1p transform to that column.
4. Check skewness again to confirm the improvement.

### 12.3 Production-ready approach

A production-ready approach applies the log transform consistently in both training and production and always includes a matching reverse transform step for reporting predictions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is applying a plain log to data containing zero or negative values. NumPy returns negative infinity or NaN with only a warning and the model then trains on broken rows.

### 13.2 Debugging techniques

If log-transformed values contain inf or NaN check the original column for zeros or negative values. Then switch to log1p or to Yeo-Johnson.

### 13.3 Monitoring

Monitor the distribution of log-transformed features in production watching for signs the transform is no longer appropriate.

### 13.4 Logging

Log clearly which features were log-transformed and confirm the corresponding reverse transform is applied consistently.

### 13.5 Security

Log transformation has no special security concerns. Validate inputs at the API boundary so a negative or missing value cannot silently produce NaN predictions.

### 13.6 Cost optimization

Log transforms are computationally cheap adding negligible cost to a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- A log transform compresses large values much more than small ones.
- It is especially useful for strongly right-skewed non-negative data.
- Use log1p to safely handle zero values and remember to reverse the transform for predictions.

### 14.2 Important points to remember

- Log transforms only work cleanly on non-negative data.
- Always confirm the transform actually reduced skew before keeping it.
- Reverse the transform before reporting predictions made on a log-transformed target.

### 14.3 Quick revision

A log transform compresses heavily right-skewed data into a more manageable scale and can be exactly reversed afterward. The next lesson covers Power Transformation a more flexible family of transformations.

