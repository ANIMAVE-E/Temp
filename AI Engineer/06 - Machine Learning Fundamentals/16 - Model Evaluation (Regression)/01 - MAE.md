# MAE

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Regression)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/mae

The previous module covered combining multiple models for better results. This module covers a companion skill: measuring how good those results actually are. It starts with Mean Absolute Error.

![The absolute difference between predicted and actual values averaged across all points](../images/mae/1785842226883-501132464.png)

*This is exactly what MAE measures: the average size of the error without caring whether it was too high or too low.*

---

## 1. Introduction

### 1.1 What is it?

Mean Absolute Error or MAE measures the average size of a regression model's mistakes ignoring whether each mistake was too high or too low. It is reported in the same units as the target so an MAE of 3 on prices in lakh rupees means the model is off by 3 lakh on average.

> 💡 **Formula**
> 
> `MAE = (1/n) x sum of |y_i - y_hat_i|`
> 
> Here n is the number of predictions. y_i is the actual value and y_hat_i is the predicted value for row i. The bars mean absolute value so a minus sign is dropped.

### 1.2 Why does it exist?

Every regression model covered in Module 10 needs a way to measure its accuracy. You cannot simply average the raw errors because an overestimate of plus 5 and an underestimate of minus 5 would cancel to 0 and hide two real mistakes. MAE removes the sign first and then averages.

### 1.3 Why should you learn it?

MAE is one of the easiest regression metrics to explain to a manager. It also behaves differently from the squared error metrics in the next lessons so knowing it helps you pick the right metric for each problem.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Saying "on average my weather forecast is off by two degrees" is a simple intuitive way to describe forecast accuracy. MAE calculates exactly this kind of average error for a regression model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A property team wants to tell its sales staff how far off the house price model typically is in plain rupee terms. MAE gives them that number directly such as "on average the estimate is off by 4 lakh".

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a metric like MAE the team could only say the model is good or bad. MAE turns accuracy into one number in business units that can be compared across model versions on the same data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Error | The difference between a predicted value and the actual value |
| Absolute value | A number's distance from zero ignoring its positive or negative sign |
| Mean | The average calculated across every prediction's error |

### 3.2 Fundamental principles

MAE takes the absolute value of every prediction error before averaging so overestimates and underestimates do not cancel each other out. Every unit of error counts the same: an error of 10 adds exactly twice as much as an error of 5.

![Finding the error for every prediction taking the absolute value of each error and averaging all those absolute errors](../images/mae/1785750129942-588181295.png)

*This straightforward calculation is the entire formula behind Mean Absolute Error.*

### 3.3 Important components

- Individual prediction errors: the actual value minus the predicted value.
- The absolute value step ensuring errors do not cancel each other out.
- The final average summarising overall model accuracy in one number.

| Student | Actual score | Predicted score | Error | Absolute error |
|---|---|---|---|---|
| A | 72 | 70 | 2 | 2 |
| B | 85 | 80 | 5 | 5 |
| C | 60 | 65 | -5 | 5 |
| D | 90 | 88 | 2 | 2 |
| E | 55 | 61 | -6 | 6 |
| Total |  |  | -2 | 20 |

The raw errors add to minus 2 which would suggest an almost perfect model. The absolute errors add to 20 and 20 divided by 5 gives an MAE of 4 marks.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the error for every individual prediction on the test set.
> - Take the absolute value of each error.
> - Average all those absolute errors together.
> - Interpret the result in the original units of the target variable and compare it with a simple baseline such as always predicting the median.

### 4.2 Internal processing

![An MAE of 5000 on house prices in dollars being directly interpretable in original units easy to explain to non-technical stakeholders](../images/mae/1785750131331-663680059.png)

*This direct interpretability in original units is exactly what makes MAE such a useful communicable metric.*

### 4.3 Data flow

Predicted and actual values give one error per row. The errors lose their sign and are averaged into a single number in the target's units.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a metric that treats every error equally. The next lesson covers Mean Squared Error that penalizes large errors more heavily.

![This lesson covering treats every error equally with the next lesson covering penalizes large errors more](../images/mae/1785750132673-933986522.png)

*MAE treats a large error and several small errors of the same total size equally. The next lesson introduces a metric that treats them very differently.*

### 5.2 Component interaction

- MAE is used to evaluate every regression algorithm covered in Module 10.
- It is the average size of the residuals introduced with linear regression.
- If you must predict one constant value for every row the constant with the lowest MAE is the median of the targets. That is why a median baseline is the natural one to compare against.
- Mean Squared Error covered next offers an alternative that weighs errors differently.

### 5.3 Scalability considerations

MAE needs one pass over the predictions so it is cheap even on millions of rows. It is scale dependent: an MAE of 4 means nothing until you know the units so you cannot compare MAE across different targets or datasets.

### 5.4 Where it fits in production

Production systems commonly track MAE on recent labelled data as an easy measure of ongoing prediction accuracy. When MAE is used as a training loss scikit-learn calls it absolute_error such as in DecisionTreeRegressor(criterion="absolute_error").

---

## 6. Examples

### 6.1 Beginner example

Calculate MAE by hand and with scikit-learn for five predicted exam scores from the table above.

```python
import numpy as np
from sklearn.metrics import mean_absolute_error

actual = np.array([72, 85, 60, 90, 55])
predicted = np.array([70, 80, 65, 88, 61])

errors = actual - predicted
print("Errors:", errors)
print("Absolute errors:", np.abs(errors))
print("MAE by hand:", np.abs(errors).mean())
print("MAE from scikit-learn:", mean_absolute_error(actual, predicted))

# Output:
# Errors: [ 2  5 -5  2 -6]
# Absolute errors: [2 5 5 2 6]
# MAE by hand: 4.0
# MAE from scikit-learn: 4.0
```

### 6.2 Intermediate example

Compare several regression algorithms on the same test set together with a median baseline that ignores the features.

```python
from sklearn.datasets import load_diabetes
from sklearn.model_selection import train_test_split
from sklearn.dummy import DummyRegressor
from sklearn.linear_model import LinearRegression
from sklearn.ensemble import RandomForestRegressor
from sklearn.neighbors import KNeighborsRegressor
from sklearn.metrics import mean_absolute_error

X, y = load_diabetes(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42)

models = {
    "median baseline": DummyRegressor(strategy="median"),
    "linear regression": LinearRegression(),
    "k nearest neighbours": KNeighborsRegressor(n_neighbors=10),
    "random forest": RandomForestRegressor(n_estimators=200, random_state=42),
}
for name, model in models.items():
    model.fit(X_train, y_train)
    mae = mean_absolute_error(y_test, model.predict(X_test))
    print(f"{name:22s} test MAE: {mae:.1f}")

# Output:
# median baseline        test MAE: 64.0
# linear regression      test MAE: 41.5
# k nearest neighbours   test MAE: 43.6
# random forest          test MAE: 43.3
```

Every real model beats the baseline by more than 20 points. Linear regression has the lowest MAE here so it is off by about 41.5 units of disease progression on average.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Demand forecasting teams commonly report MAE to business stakeholders since "our forecast is typically off by X units" is easy for anyone to understand. Kaggle's Allstate Claims Severity competition also used MAE as its official score.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example calculating MAE on a held out test set for a house price model in lakh rupees.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error

rng = np.random.default_rng(42)
area = rng.integers(500, 2500, size=200)
price_lakh = 15 + 0.04 * area + rng.normal(0, 6, size=200)
data = pd.DataFrame({"area_sqft": area, "price_lakh": price_lakh})

X = data[["area_sqft"]]
y = data["price_lakh"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42)

model = LinearRegression().fit(X_train, y_train)

train_mae = mean_absolute_error(y_train, model.predict(X_train))
test_mae = mean_absolute_error(y_test, model.predict(X_test))
print(f"Train MAE: {train_mae:.2f} lakh")
print(f"Test MAE: {test_mae:.2f} lakh")

# Output:
# Train MAE: 4.73 lakh
# Test MAE: 4.38 lakh
```

### 7.2 Code explanation

- mean_absolute_error takes the actual values first and the predictions second and implements the formula above.
- The model is trained on the training rows only and the test MAE is the number to report.
- Train and test MAE are close so the simple linear model is not overfitting.
- The result is in the same units as the target here lakh rupees.

### 7.3 Best coding practices

- Always evaluate MAE on a held out test set never on the same data used for training.
- Report MAE alongside its original units for the clearest possible interpretation.
- Compare against a median baseline to show how much the model actually adds.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing mean_absolute_error and the neg_mean_absolute_error scorer for cross validation and tuning.
- NumPy for checking the calculation by hand with np.abs and mean.

### 8.2 Frameworks

PyTorch provides L1Loss and Keras provides MeanAbsoluteError so the same metric can be used as a training loss for neural networks.

### 8.3 Tools

In scikit-learn scoring the scorer is called neg_mean_absolute_error. It returns the negative MAE because scikit-learn scorers always treat higher as better so remember to flip the sign when you report it.

### 8.4 When to use each

Use MAE when you want a simple directly interpretable measure of average error size and every unit of error costs the same. The next lesson covers Mean Squared Error penalising large errors more heavily.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple intuitive and directly interpretable in the original units.
- Less sensitive than squared error metrics to a few large unusual errors.

### 9.2 Drawbacks

- Treats a single large error the same as many small errors adding up to the same total.
- Does not emphasise the seriousness of occasional very large mistakes.
- Scale dependent so it cannot compare models across different targets.

### 9.3 Trade-offs

MAE is simple and robust to occasional large errors. But it does not penalise those large errors more heavily which some problems need.

### 9.4 Common mistakes

- Evaluating MAE on training data instead of a held out test set.
- Using MAE alone when large errors are specifically more costly for the business problem at hand.
- Comparing MAE values from datasets with different units or scales.

---

## 10. Best Practices

### 10.1 Industry standards

Always evaluate MAE on a held out test set following the split practices covered in Module 2.

### 10.2 Optimization techniques

Report MAE alongside its original units and a baseline so that stakeholders can judge whether the number is good.

### 10.3 Performance recommendations

Combine MAE with other metrics like those covered in the rest of this module for a fuller picture of model performance.

---

## 11. Real Company Usage

### 11.1 Kaggle Allstate Claims Severity

Allstate's insurance claims competition on Kaggle in 2016 scored every entry by MAE on the claim amount.

### 11.2 Zillow Prize

Zillow's home value competition scored entries by the mean absolute error between predicted and actual log errors of its Zestimate.

### 11.3 Earthquake prediction on Kaggle

The LANL Earthquake Prediction competition used MAE on the predicted time to the next lab earthquake.

### 11.4 Demand and delivery time forecasting

Retail and food delivery teams often report MAE in units or minutes because store managers and operations staff can act on it directly.

### 11.5 Production architecture

Production monitoring dashboards commonly display MAE prominently since it is easy for both technical and non-technical audiences to understand.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate MAE for a real regression model and interpret the result clearly.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric target and split it into training and test sets.
2. Fit a regression model on the training data.
3. Calculate MAE on the held-out test set.
4. Write a plain-language interpretation of what the MAE value means.

### 12.3 Production-ready approach

A production-ready approach computes MAE on newly labelled data on a schedule and alerts the team if it rises well above the test MAE recorded at deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is calculating MAE on training data producing an overly optimistic misleading result.

### 13.2 Debugging techniques

If MAE looks unexpectedly low double check that it was calculated on a held out test set and that no target information leaked into the features.

### 13.3 Monitoring

Monitor MAE continuously in production since a rising value can signal model drift or a changing data pattern.

### 13.4 Logging

Log MAE alongside every model version for easy comparison over time.

### 13.5 Security

There are no special security concerns unique to MAE. Treat the labelled evaluation data with the same care as the training data.

### 13.6 Cost optimization

MAE is computationally very cheap adding negligible cost to a model evaluation pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- MAE measures the average absolute size of a regression model's errors.
- It is simple intuitive and directly interpretable in original units.
- It treats every error equally regardless of size.

### 14.2 Important points to remember

- Always evaluate on a held out test set.
- Report MAE alongside its original units and a baseline.
- Combine with other metrics for a fuller picture.

### 14.3 Quick revision

MAE measures the average absolute size of a regression model's errors offering a simple directly interpretable accuracy summary. The next lesson covers Mean Squared Error that penalizes large errors more heavily.

