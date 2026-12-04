# Adjusted R²

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Regression)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/adjusted-r

The previous lesson covered R squared that always rises or stays the same when a new feature is added even a useless one. This lesson covers Adjusted R squared that fixes this by specifically penalizing useless features.

![R squared adjusted for the number of predictors used penalizing predictors that do not actually help](../images/adjusted-r/1785842236058-683290481.png)

*This is exactly what adjusted R squared does: it corrects R squared so adding a useless predictor does not artificially inflate the score.*

---

## 1. Introduction

### 1.1 What is it?

Adjusted R squared is a modified version of R squared that charges a price for every feature the model uses. The formula is adjusted R² = 1 − (1 − R²) × (n − 1) / (n − k − 1). Here n is the number of rows and k is the number of features not counting the intercept.

When k is small compared with n the factor (n − 1) / (n − k − 1) is close to 1 and adjusted R squared is almost equal to R squared. When k grows the factor grows and the score is pulled down. Adjusted R squared is always at or below R squared and it can even be negative.

### 1.2 Why does it exist?

For a least squares model R squared on the training data never falls when you add a feature even random noise. So it always prefers the bigger model. Adjusted R squared exists to correct this by making each extra feature earn its place.

### 1.3 Why should you learn it?

Adjusted R squared is essential whenever comparing models with different numbers of features that is extremely common in real feature selection work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adding a customer's random ID number as a feature might slightly raise plain R squared just by chance even though it carries no real information. Adjusted R squared correctly penalizes this kind of useless addition.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deciding whether a newly added feature is genuinely worth keeping needs a metric that fairly weighs the benefit against the added complexity. Adjusted R squared provides exactly this fair comparison.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without adjusted R squared teams could be fooled into keeping unnecessary features simply because plain R squared never penalizes them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| n | Number of rows used to fit the model |
| k | Number of features in the model not counting the intercept. Every one hot column and every polynomial term counts. |
| Penalty factor | (n − 1) / (n − k − 1) which multiplies the unexplained share 1 − R² |
| Overfitting guard | Adjusted R squared's role in discouraging features that add almost nothing |

### 3.2 Fundamental principles

Adjusted R squared starts from the unexplained share 1 − R² and scales it up by the penalty factor. A new feature raises adjusted R squared only if it shrinks the unexplained share by more than the penalty grows. With many rows the penalty per feature is tiny. With few rows it is large.

![Starting with plain R squared applying a penalty based on feature count and getting adjusted R squared](../images/adjusted-r/1785750622892-366950657.png)

*This single penalty step is what separates adjusted R squared from its plain counterpart.*

### 3.3 Important components

- Plain R squared the starting point before any adjustment.
- The feature-count penalty that grows as more predictors are added.
- The net effect that can rise or fall depending on whether a new feature is genuinely useful.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate plain R squared on the data the model was fitted on.
> - Count the rows n and the features k without the intercept.
> - Compute 1 − (1 − R²) × (n − 1) / (n − k − 1).
> - Compare the result for models with different feature sets. The higher value wins only if the gap is meaningful.

### 4.2 Internal processing

Internally there is no extra model fitting. The adjustment is pure arithmetic on R squared and the two counts n and k. That is why statsmodels can print it for free next to plain R squared.

### 4.3 Data flow

Actual and predicted values first produce plain R squared. The feature count and sample size are then used to apply the final penalty adjustment.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Adding a genuinely useful feature usually raises adjusted R squared because the improvement in fit outweighs the penalty. Adding a useless feature usually lowers it. Usually is the key word. Adjusted R squared rises whenever the new feature's t statistic is larger than 1 in absolute value and a pure noise feature crosses that bar roughly one time in three.

![Adding a genuinely useful feature raising adjusted R squared and adding a useless random feature lowering it](../images/adjusted-r/1785750624232-410748955.png)

*This behavior is exactly why adjusted R squared is preferred over plain R squared for feature selection decisions.*

### 5.2 Component interaction

- Adjusted R squared builds directly on plain R squared covered in the previous lesson.
- It is especially useful alongside feature selection techniques covered earlier in Module 8.
- MAPE covered next shifts focus again this time to average percentage error.

### 5.3 Scalability considerations

Adjusted R squared is just as cheap to compute as plain R squared adding only a simple formula-based adjustment.

### 5.4 Where it fits in production

Adjusted R squared is commonly used during feature selection and model comparison stages before a model is finalized for production.

---

## 6. Examples

### 6.1 Beginner example

The same R squared of 0.80 gives different adjusted values depending on how many rows and features produced it.

```python
def adjusted_r2(r2, n, k):
    return 1 - (1 - r2) * (n - 1) / (n - k - 1)

r2 = 0.80
for n, k in [(50, 5), (50, 20), (500, 20)]:
    print(f"n={n} k={k}: adjusted R2 = {adjusted_r2(r2, n, k):.4f}")
```

Output:

```text
n=50 k=5: adjusted R2 = 0.7773
n=50 k=20: adjusted R2 = 0.6621
n=500 k=20: adjusted R2 = 0.7916
```

With 50 rows and 20 features the penalty is heavy and the score drops to 0.66. Give the same 20 features 500 rows and the penalty almost disappears. Adjusted R squared matters most when the dataset is small compared with the number of features.

### 6.2 Intermediate example

This is the example most tutorials use. Seven flats and one random noise column added to square footage. Run it and look closely at the output.

```python
import numpy as np
import pandas as pd
from sklearn.metrics import r2_score
from sklearn.linear_model import LinearRegression

np.random.seed(0)
data = pd.DataFrame({
    "square_footage": [1000, 1200, 1500, 1800, 2000, 2200, 2500],
    "price": [200000, 220000, 260000, 300000, 340000, 360000, 400000]
})
data["random_noise"] = np.random.rand(len(data))

def adjusted_r2(r2, n, k):
    return 1 - (1 - r2) * (n - 1) / (n - k - 1)

X1 = data[["square_footage"]]
X2 = data[["square_footage", "random_noise"]]
y = data["price"]

model1 = LinearRegression().fit(X1, y)
model2 = LinearRegression().fit(X2, y)

r2_1 = r2_score(y, model1.predict(X1))
r2_2 = r2_score(y, model2.predict(X2))

print("R2 without noise:", r2_1, "Adjusted:", adjusted_r2(r2_1, len(y), 1))
print("R2 with noise:", r2_2, "Adjusted:", adjusted_r2(r2_2, len(y), 2))
```

Output:

```text
R2 without noise: 0.9961438183347351 Adjusted: 0.9953725820016821
R2 with noise: 0.9974625932024503 Adjusted: 0.9961938898036755
```

Adjusted R squared went up from 0.99537 to 0.99619 even though the extra column is pure noise. With only seven rows the noise column happened to line up with the small leftover errors and its t statistic was about −1.44 which is 1.44 in absolute value. That beat the penalty. The lesson is that adjusted R squared is a mild guard and not a guarantee. On tiny datasets it can still reward a useless feature.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Teams doing feature selection commonly track adjusted R squared to decide whether a candidate feature is actually worth the added model complexity.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example with 60 flats. It fits a model on area alone and then on area plus five columns of random noise. It computes adjusted R squared by hand and checks it against statsmodels.

```python
import numpy as np
import statsmodels.api as sm
from sklearn.linear_model import LinearRegression
from sklearn.metrics import r2_score

def adjusted_r2(r2, n, k):
    return 1 - (1 - r2) * (n - 1) / (n - k - 1)

rng = np.random.default_rng(7)
n = 60
area = rng.uniform(500, 2500, n)
price = 20 + 0.04 * area + rng.normal(0, 10, n)
noise = rng.normal(size=(n, 5))

X_small = area.reshape(-1, 1)
X_big = np.column_stack([area, noise])

for name, X in [("1 real feature", X_small), ("1 real + 5 noise", X_big)]:
    model = LinearRegression().fit(X, price)
    r2 = r2_score(price, model.predict(X))
    k = X.shape[1]
    ols = sm.OLS(price, sm.add_constant(X)).fit()
    print(f"{name:17s} k={k}  R2 {r2:.4f}  adjusted {adjusted_r2(r2, n, k):.4f}  statsmodels adjusted {ols.rsquared_adj:.4f}")
```

Output:

```text
1 real feature    k=1  R2 0.8944  adjusted 0.8926  statsmodels adjusted 0.8926
1 real + 5 noise  k=6  R2 0.8974  adjusted 0.8857  statsmodels adjusted 0.8857
```

### 7.2 Code explanation

- Adding five noise columns lifts plain R squared from 0.8944 to 0.8974 even though they carry no information.
- Adjusted R squared falls from 0.8926 to 0.8857 because five extra features cost more than the tiny gain.
- The manual function and statsmodels rsquared_adj agree which confirms k excludes the intercept.

### 7.3 Best coding practices

- Compute adjusted R squared on the training fit of a linear model. For test data report test R squared or cross validation scores directly.
- Count k after encoding. Ten one hot columns are ten features.
- Use adjusted R squared as one signal among several during feature selection and not the only one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- statsmodels providing adjusted R squared directly in its regression summary output.
- scikit-learn that requires calculating adjusted R squared manually from its plain r2_score.

### 8.2 Frameworks

Statistical modeling frameworks commonly report adjusted R squared automatically alongside plain R squared.

### 8.3 Tools

Feature selection tools and reports often track adjusted R squared to justify whether a feature should be kept.

### 8.4 When to use each

Use adjusted R squared whenever comparing models with different numbers of features. Use plain R squared only when the feature count is identical.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Correctly penalizes useless features unlike plain R squared.
- Enables fair comparison between models with different numbers of predictors.

### 9.2 Drawbacks

- The penalty is mild. A pure noise feature still raises adjusted R squared whenever its absolute t statistic is above 1.
- It is designed for least squares models compared on their training data. It does not replace a held out test set or cross validation.
- Slightly less intuitive to explain to non-technical stakeholders than plain R squared.

### 9.3 Trade-offs

Adjusted R squared gives a fairer comparison across models with different feature counts. But it trades away some of plain R squared's simplicity.

### 9.4 Common mistakes

- Using plain R squared to justify adding more and more features.
- Counting a categorical column as one feature after it has been one hot encoded into many columns.
- Treating a small rise in adjusted R squared as proof that a feature is useful.

---

## 10. Best Practices

### 10.1 Industry standards

Use adjusted R squared not plain R squared whenever comparing models with different numbers of features.

### 10.2 Optimization techniques

Track adjusted R squared during feature selection to catch and remove features that do not genuinely improve the model.

### 10.3 Performance recommendations

Combine adjusted R squared with cross-validation covered later in Module 18 for a more robust feature selection process.

---

## 11. Real Company Usage

### 11.1 statsmodels

Every fitted OLS result in statsmodels has an rsquared_adj attribute and the summary table prints it as Adj. R-squared next to plain R squared.

### 11.2 R language

The summary of an lm model in R prints Multiple R-squared and Adjusted R-squared on the same line. Generations of statistics students learnt the idea from this output.

### 11.3 Excel

The Regression tool in Excel's Analysis ToolPak lists Adjusted R Square in its summary output. Business analysts often meet the metric here first.

### 11.4 scikit-learn

scikit-learn has no built in adjusted R squared function. Teams compute it from r2_score with the formula in this lesson as section 7 does.

### 11.5 Information criteria

statsmodels results also expose aic and bic. These penalise extra features more firmly than adjusted R squared and are widely used in econometrics for choosing between models.

### 11.6 Research papers

Regression tables in economics and social science papers commonly report adjusted R squared together with the number of observations so readers can judge fit against model size.

### 11.7 Production architecture

Production feature selection pipelines commonly track adjusted R squared to decide which candidate features to keep.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add several candidate features to a regression model and use adjusted R squared to decide which ones are genuinely worth keeping.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric target and several candidate features.
2. Fit models with different combinations of features.
3. Calculate adjusted R squared for each combination.
4. Select the feature set with the highest adjusted R squared.

### 12.3 Production-ready approach

A production-ready approach uses adjusted R squared as one input into a broader feature selection process alongside cross-validation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is miscounting k. People count the intercept as a feature or count a categorical column once after one hot encoding has turned it into many columns. Both give the wrong penalty.

### 13.2 Debugging techniques

If adjusted R squared behaves unexpectedly double check the feature count and sample size used in the formula.

### 13.3 Monitoring

Monitor adjusted R squared whenever the feature set of a production model changes to catch any silently added useless features.

### 13.4 Logging

Log both plain and adjusted R squared together so the gap between them is easy to review later.

### 13.5 Security

Adjusted R squared holds no personal data. Watch the decisions it drives though. If a sensitive attribute such as gender or a close proxy such as pin code raises adjusted R squared that is not a reason to keep it when the law or your fairness policy rules it out.

### 13.6 Cost optimization

Adjusted R squared adds negligible computational cost on top of plain R squared.

---

## 14. Summary

### 14.1 Key takeaways

- Adjusted R squared is 1 − (1 − R²) × (n − 1) / (n − k − 1).
- It rises with a new feature only if the gain in fit beats the penalty which happens when the feature's absolute t statistic is above 1.
- It enables fairer comparison between linear models with different feature counts on the same data.

### 14.2 Important points to remember

- Always prefer adjusted R squared over plain R squared during feature selection.
- A falling adjusted R squared signals a newly added feature is not helping.
- Pair with cross-validation for a more robust selection process.

### 14.3 Quick revision

Adjusted R squared fixes plain R squared's tendency to reward any new feature by specifically penalizing ones that do not genuinely help. The next lesson covers MAPE that measures error as an average percentage rather than an absolute amount.

