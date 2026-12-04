# Polynomial Features

*AI Engineer › Machine Learning Fundamentals › Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/polynomial-features

The previous lesson covered combining two different features together. This lesson covers a related idea: combining a single feature with itself to capture curved patterns.

![A feature x expanded into x squared and x cubed](../images/polynomial-features/1785841527492-438980183.png)

*This is exactly what polynomial features are: higher powers of an existing feature letting a model capture curved relationships.*

---

## 1. Introduction

### 1.1 What is it?

A polynomial feature is created by raising an existing feature to a power like squaring or cubing it to help capture curved relationships. With one feature x and degree 2 you get x and x squared. With two features and degree 2 you also get their product so polynomial features include the interaction terms from the previous lesson.

### 1.2 Why does it exist?

Many algorithms especially linear ones can only fit straight-line relationships unless given extra help. A linear regression on x and x squared fits y as w1 times x plus w2 times x squared plus a constant. That is a curve in x but the model is still linear in its weights so the same fast and simple training method works. Polynomial features provide exactly that help.

### 1.3 Why should you learn it?

Polynomial features are a simple and powerful way to let simpler algorithms capture curved patterns. They are also the clearest place to see overfitting in action which makes them a good lesson before the model evaluation and cross validation modules.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The distance a ball falls does not increase in a straight line over time. It follows a curve because falling distance depends on time squared. A simple straight-line model would completely miss this pattern without a polynomial feature.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Sales might increase quickly at first as marketing spend rises then level off at higher spend levels. A squared term with a negative weight lets a linear model bend to follow this curve within the range of the data. Be careful outside that range. A quadratic eventually turns downward and would predict falling sales for very high spend. For pure diminishing returns a log transform from Module 5 is often the better fit.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without polynomial features a linear model would force a straight line onto a pattern that is genuinely curved producing poor predictions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Polynomial feature | A feature created by raising an existing feature to a power |
| Degree | The power a feature is raised to like two for squared |
| Overfitting | When a model fits the training data too closely and fails on new data |

### 3.2 Fundamental principles

A higher polynomial degree can fit more complex curves but it also increases the risk of overfitting the training data. The number of columns also grows fast. With n features and degree d PolynomialFeatures without the bias column creates (n + d choose d) minus 1 columns. Ten features give 65 columns at degree 2 and 285 columns at degree 3.

![A straight line unable to fit a curve then a squared term being added resulting in a curve that fits the real pattern](../images/polynomial-features/1785741327488-675971524.png)

*This is exactly why a polynomial feature can turn a straight-line model into one that fits curved data well.*

### 3.3 Important components

- The squared term the simplest and most common polynomial feature.
- Higher-degree terms like cubed values for more complex curves.
- A validation check confirming a higher degree genuinely improves results rather than overfitting.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Plot the feature against the target to check for a curved relationship.
> - Add a squared version of the feature as a new column.
> - Compare model performance with and without the new polynomial term.
> - Increase the degree cautiously always checking for overfitting.

### 4.2 Internal processing

![Degree one as the original feature degree two adding a squared term and degree three or higher risking overfitting all needing careful degree selection](../images/polynomial-features/1785741328837-414621624.png)

*Choosing the right polynomial degree is a balance between capturing real curves and avoiding an overly complex model.*

### 4.3 Data flow

An existing numeric feature is raised to one or more powers producing new columns that capture increasingly complex curved relationships.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers general numeric curve fitting. The next lesson moves to a more specific case: features built directly from dates.

![This lesson covering general numeric curve fitting with the next lesson covering features built specifically from dates](../images/polynomial-features/1785741330256-478313057.png)

*Polynomial features are a general numeric technique. The next lesson applies feature engineering ideas specifically to date data.*

### 5.2 Component interaction

- Polynomial features often follow directly from the curved patterns spotted in the bivariate analysis covered in Module 3.
- Higher-degree polynomial features increase the risk of overfitting connecting to the model evaluation topics covered in Module 16.
- Polynomial terms need the same scaling covered in Module 5 as any other numeric feature.

### 5.3 Scalability considerations

Generating many polynomial terms across many features can quickly multiply the total number of columns so degree and scope should be chosen carefully.

### 5.4 Where it fits in production

Production pipelines generate the exact same polynomial terms used during training applied consistently to new incoming data.

---

## 6. Examples

### 6.1 Beginner example

Household electricity use is high on very hot days and also rises a little on cold nights so its link with temperature is U shaped. A straight line cannot follow a U. Adding a squared temperature term lets the same LinearRegression fit the curve.

```python
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import PolynomialFeatures

rng = np.random.default_rng(1)
temp = rng.uniform(15, 45, 200).reshape(-1, 1)
power_units = 0.08 * (temp[:, 0] - 22) ** 2 + 20 + rng.normal(0, 2, 200)

line = LinearRegression().fit(temp, power_units)
print("Straight line R2:", round(line.score(temp, power_units), 3))

poly = PolynomialFeatures(degree=2, include_bias=False)
temp_poly = poly.fit_transform(temp)
curve = LinearRegression().fit(temp_poly, power_units)
print("With squared term R2:", round(curve.score(temp_poly, power_units), 3))

# Output
# Straight line R2: 0.803
# With squared term R2: 0.979
```

### 6.2 Intermediate example

Choosing the degree with cross validation. The true pattern below is a gentle quadratic with noise and only 30 points. Each degree is wrapped in a pipeline with scaling and scored on five folds. Training R2 keeps rising as the degree grows but validation R2 peaks at degree 2 and then collapses.

```python
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import KFold, cross_validate
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import PolynomialFeatures, StandardScaler

rng = np.random.default_rng(3)
x = rng.uniform(0, 6, 30).reshape(-1, 1)
y = 2 + 1.5 * x[:, 0] - 0.3 * x[:, 0] ** 2 + rng.normal(0, 0.6, 30)

folds = KFold(n_splits=5, shuffle=True, random_state=0)
for degree in [1, 2, 4, 8, 12]:
    model = make_pipeline(
        PolynomialFeatures(degree=degree, include_bias=False),
        StandardScaler(),
        LinearRegression(),
    )
    scores = cross_validate(model, x, y, cv=folds, scoring="r2", return_train_score=True)
    print(f"degree {degree:>2}  train R2 {scores['train_score'].mean():.2f}  validation R2 {scores['test_score'].mean():.2f}")

# Output
# degree  1  train R2 0.16  validation R2 -0.28
# degree  2  train R2 0.74  validation R2 0.59
# degree  4  train R2 0.75  validation R2 0.53
# degree  8  train R2 0.81  validation R2 -2.41
# degree 12  train R2 0.82  validation R2 -453.98
```

A validation R2 below zero means the model predicts worse than simply guessing the average. Degree 12 fits the training folds well but swings wildly between points which is overfitting in its plainest form. Cross validation is covered in full in Module 18.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Physical science and engineering models often rely on polynomial features since many real physical relationships genuinely follow curved rather than straight-line patterns.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example generating polynomial features using scikit-learn.

```python
import pandas as pd
from sklearn.preprocessing import PolynomialFeatures

data = pd.DataFrame({
    "ad_spend": [1, 2, 3, 4, 5],
    "discount": [0, 5, 10, 5, 0],
})

poly = PolynomialFeatures(degree=2, include_bias=False)
poly_features = poly.fit_transform(data[["ad_spend"]])
poly_df = pd.DataFrame(poly_features, columns=poly.get_feature_names_out())
print(poly_df)

both = poly.fit_transform(data[["ad_spend", "discount"]])
print(list(poly.get_feature_names_out()))
print("Columns created:", both.shape[1])

# Output
#    ad_spend  ad_spend^2
# 0       1.0         1.0
# 1       2.0         4.0
# 2       3.0         9.0
# 3       4.0        16.0
# 4       5.0        25.0
# ['ad_spend', 'discount', 'ad_spend^2', 'ad_spend discount', 'discount^2']
# Columns created: 5
```

### 7.2 Code explanation

- PolynomialFeatures with degree=2 automatically generates the original feature plus its squared version.
- include_bias=False avoids adding a constant column of ones because LinearRegression already fits its own intercept.
- get_feature_names_out returns the real column names so you never have to type them by hand and risk a mismatch.
- With two input features degree 2 creates five columns. The ad_spend discount column is the interaction term from the previous lesson.

### 7.3 Best coding practices

- Start with a low polynomial degree like two before considering anything higher.
- Always validate on a held-out set or with cross validation to check for overfitting when increasing the degree.
- Put PolynomialFeatures and StandardScaler inside a Pipeline so the same steps run at training and prediction time. High powers produce huge numbers so scaling matters.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn PolynomialFeatures the standard tool for generating these terms automatically.
- pandas for manually creating specific polynomial terms when needed.

### 8.2 Frameworks

scikit-learn Pipelines can include a polynomial feature step keeping training and production behavior consistent.

### 8.3 Tools

Cross-validation tools covered in Module 18 help choose the right polynomial degree without overfitting. scikit-learn also offers SplineTransformer which fits smooth piecewise curves and often behaves better than a single high degree polynomial at the edges of the data.

### 8.4 When to use each

Use polynomial features when a linear model needs to fit a genuinely curved relationship. The next lesson covers Date Features features built specifically from dates.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets simple linear models capture curved non-linear relationships.
- Easy to generate automatically using standard library tools.

### 9.2 Drawbacks

- Higher degrees can quickly lead to overfitting.
- Too many polynomial terms can make a model much harder to interpret.

### 9.3 Trade-offs

A higher polynomial degree can fit training data more closely. But it trades away generalization to genuinely new unseen data.

### 9.4 Common mistakes

- Choosing a very high polynomial degree without checking for overfitting.
- Applying polynomial features to a feature that does not actually show a curved relationship.
- Forgetting that degree 3 on 20 features creates 1770 columns which slows training and invites overfitting.

---

## 10. Best Practices

### 10.1 Industry standards

Start with degree two and only increase it if validation results clearly justify the added complexity.

### 10.2 Optimization techniques

Use cross-validation to select the polynomial degree that generalizes best rather than guessing.

### 10.3 Performance recommendations

Apply polynomial features selectively to features that show a genuine curved pattern not to every numeric column.

---

## 11. Real Company Usage

### 11.1 NumPy polyfit

NumPy has long provided polyfit for fitting polynomials to data and the newer numpy.polynomial.Polynomial.fit class is the recommended interface today. Scientists and engineers use them to fit calibration curves.

### 11.2 scikit-learn PolynomialFeatures and SplineTransformer

scikit-learn documents PolynomialFeatures and SplineTransformer side by side in its preprocessing guide. Its examples show polynomial and spline fits on curved data inside a Pipeline.

### 11.3 Polynomial kernel in SVMs

Support vector machines in scikit-learn accept kernel="poly". The kernel computes the effect of all polynomial terms without building the columns explicitly which saves memory when the degree is high.

### 11.4 Response surface methodology

Industrial process engineers fit second order polynomial models to experiment results in a method called response surface methodology. It is used to find settings such as temperature and pressure that maximise yield.

### 11.5 Runge's phenomenon

Runge's phenomenon is the classic numerical analysis example where a high degree polynomial through evenly spaced points swings wildly near the edges. It is the same failure that the degree 12 model showed in the example above.

### 11.6 statsmodels formulas

In statsmodels formulas you can write y ~ x + I(x**2) to add a squared term. Economists use this routinely for curved effects such as wages rising with experience and then flattening.

### 11.7 Production architecture

Production pipelines generate validated polynomial terms as a standard preprocessing step for models known to benefit from them.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Generate polynomial features for a dataset with a curved relationship and compare model performance before and after. The diabetes dataset bundled with scikit-learn or any city temperature and electricity dataset works well.

### 12.2 Step-by-step implementation

1. Load a dataset where the feature-target relationship looks curved in a scatter plot.
2. Build a Pipeline with PolynomialFeatures and StandardScaler and LinearRegression.
3. Score degrees 1 to 5 with cross validation.
4. Pick the degree with the best validation score and confirm it on a held out test set.

### 12.3 Production-ready approach

A production-ready approach saves the fitted PolynomialFeatures transformer and applies it identically to every new incoming record.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing too high a polynomial degree causing the model to fit noise instead of a real pattern.

### 13.2 Debugging techniques

If a model performs great on training data but poorly on new data check whether the polynomial degree is too high.

### 13.3 Monitoring

Monitor prediction performance over time since a model overfit with high-degree polynomial terms often degrades faster.

### 13.4 Logging

Log the polynomial degree and features used for each model version for easier debugging later.

### 13.5 Security

There are no special security concerns unique to polynomial features beyond standard data handling practices.

### 13.6 Cost optimization

Keeping the polynomial degree low reduces the number of generated columns saving both training and prediction time.

---

## 14. Summary

### 14.1 Key takeaways

- Polynomial features raise an existing feature to a power to capture curved relationships.
- A higher degree can fit more complex curves but risks overfitting.
- Always validate a chosen degree using a held-out or cross-validation set.

### 14.2 Important points to remember

- Start with a low degree like two before considering anything higher.
- Apply polynomial features only where a curved pattern genuinely exists.
- Watch closely for signs of overfitting as the degree increases.

### 14.3 Quick revision

Polynomial features raise an existing feature to a power helping simpler models capture genuinely curved relationships. The next lesson covers Date Features features built specifically from dates.

