# Linear Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/linear-regression

The previous module covered reducing and understanding dimensions. This module moves into actually building predictive models starting with the simplest most foundational one: linear regression.

![Scattered data points with a single straight line fit through them](../images/linear-regression/1785841898517-516634809.png)

*This is exactly what linear regression does: it fits one straight line through the data to predict a continuous value.*

---

## 1. Introduction

### 1.1 What is it?

Linear regression predicts a numeric value by fitting a straight line through the relationship between one input feature and the target. The line has the form ŷ = b₀ + b₁x where x is the input and ŷ (read y hat) is the prediction. b₁ is the slope and b₀ is the intercept. Training means finding the two numbers b₀ and b₁ that fit the data best.

### 1.2 Why does it exist?

Many real-world relationships genuinely follow a roughly straight-line pattern and linear regression provides the simplest most interpretable way to model them.

### 1.3 Why should you learn it?

Linear regression is the foundational algorithm nearly every other regression technique in this module builds on or compares against.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The more hours someone studies the higher their exam score tends to be following a roughly steady predictable pattern. Linear regression captures exactly this kind of steady relationship as a simple mathematical line.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company wants to predict monthly sales based on advertising spend. Linear regression fits a simple interpretable line describing exactly how sales tend to change as spend increases.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A straight line gives two numbers that anyone in the room can read. If the slope is 4.2 then every extra ₹1 lakh of ad spend adds about 4.2 lakh of sales. Without linear regression even this simple question would be handed to a complex model whose answer nobody can explain to the finance team.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Slope (b₁) | How much the predicted value changes for each unit increase in the input |
| Intercept (b₀) | The predicted value when the input is zero |
| Prediction (ŷ) | The value the fitted line gives for an input x |
| Residual | The difference between an actual value and the model's prediction (y minus ŷ) |
| Ordinary least squares (OLS) | The fitting rule that picks the line with the smallest sum of squared residuals |

### 3.2 Fundamental principles

Linear regression finds the single straight line that minimises the sum of squared residuals. This rule is called ordinary least squares. Squaring makes every error positive and punishes big misses much more than small ones. For one input there is a direct formula. The slope is b₁ = cov(x, y) / var(x) which is how strongly x and y move together divided by how much x varies on its own. The intercept is b₀ = ȳ − b₁x̄ which forces the line to pass through the point of averages (x̄, ȳ). No trial and error is needed. The formula gives the best line in one step.

![Scattered data points having the best fitting straight line found then used to predict new values](../images/linear-regression/1785745160743-939938379.png)

*This fitting process is exactly what linear regression does mathematically finding the line that fits the data as closely as possible.*

### 3.3 Important components

- The slope describing the strength and direction of the relationship.
- The intercept anchoring the line at a specific starting point.
- Residuals the leftover errors between predictions and actual values.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Confirm the relationship between your input and target looks roughly linear.
> - Split your data into training and test sets.
> - Fit a linear regression model on the training data.
> - Evaluate its predictions on the test set.

### 4.2 Internal processing

![Slope describing how much Y changes per X and intercept describing where the line starts together making up the simple linear equation](../images/linear-regression/1785745162088-273351385.png)

*These two numbers the slope and intercept are the entire mathematical description of a fitted linear regression line.*

### 4.3 Data flow

Training data flows into a line-fitting calculation producing a slope and intercept that can then predict a numeric output for any new input value.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers one input predicting one output. The next lesson extends this same idea to many inputs predicting one output called multiple linear regression.

![This lesson covering one input predicting one output with the next lesson covering many inputs predicting one output](../images/linear-regression/1785745164151-691093447.png)

*Simple linear regression is the foundation. The next lesson generalizes it to handle more than one input feature at once.*

### 5.2 Component interaction

- Plain least squares does not need feature scaling. Rescaling x changes the units of the slope but the predictions stay exactly the same. Scaling becomes important for Ridge and Lasso later in this module.
- Its evaluation uses the regression metrics covered in Module 16 such as MAE and R².
- Multiple linear regression covered in the next lesson extends this same core idea to handle several input features together.

### 5.3 Scalability considerations

Linear regression is very fast to train. The closed form solution touches every row once so millions of rows fit in seconds on a laptop. When the data is too large for memory scikit-learn's SGDRegressor can learn the same kind of line in small batches.

### 5.4 Where it fits in production

Production systems commonly use linear regression for its speed and interpretability especially when a genuinely linear relationship is confirmed.

---

## 6. Examples

### 6.1 Beginner example

Fitting a simple linear regression model predicting exam scores from hours studied.

```python
import numpy as np

hours = np.array([1, 2, 3, 4, 5, 6, 7, 8])
score = np.array([50, 55, 60, 65, 70, 78, 85, 90])

slope = np.cov(hours, score, ddof=1)[0, 1] / np.var(hours, ddof=1)
intercept = score.mean() - slope * hours.mean()

print("Slope by hand:", round(slope, 3))
print("Intercept by hand:", round(intercept, 3))
print("Predicted score for 9 hours:", round(intercept + slope * 9, 1))

# Output:
# Slope by hand: 5.821
# Intercept by hand: 42.929
# Predicted score for 9 hours: 95.3
```

The slope says each extra hour of study adds about 5.8 marks. You can check this against scikit-learn in section 7 and see that the library gives the same line when trained on the same rows.

### 6.2 Intermediate example

Evaluating how well a linear regression model predicts house prices from square footage alone. The model is trained on one part of the data and judged on the part it has never seen. MAE is the average size of the error in rupees and R² is the share of the variation in price the line explains. Both metrics get full lessons in Module 16.

```python
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error, r2_score

rng = np.random.default_rng(0)
sqft = rng.uniform(500, 2500, 200).reshape(-1, 1)
price_lakh = 15 + 0.04 * sqft[:, 0] + rng.normal(0, 6, 200)

X_train, X_test, y_train, y_test = train_test_split(sqft, price_lakh, test_size=0.2, random_state=0)
model = LinearRegression().fit(X_train, y_train)
pred = model.predict(X_test)

print("Lakh per extra sq ft:", round(model.coef_[0], 4))
print("MAE in lakh:", round(mean_absolute_error(y_test, pred), 2))
print("R2 on test set:", round(r2_score(y_test, pred), 3))

# Output:
# Lakh per extra sq ft: 0.0389
# MAE in lakh: 5.55
# R2 on test set: 0.928
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Finance teams estimate a stock's beta with simple linear regression. They regress the stock's daily returns on the daily returns of an index such as the Nifty 50. The slope of that line is the beta. A beta of 1.3 means the stock tends to move about 1.3 percent when the index moves 1 percent. This is the textbook CAPM beta and it is computed this way in almost every equity research report.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example fitting a simple linear regression model.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression

data = pd.DataFrame({
    "hours_studied": [1, 2, 3, 4, 5, 6, 7, 8],
    "exam_score": [50, 55, 60, 65, 70, 78, 85, 90]
})

X = data[["hours_studied"]]
y = data["exam_score"]

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42)

model = LinearRegression()
model.fit(X_train, y_train)

print("Test rows:", X_test["hours_studied"].tolist())
print("Slope:", round(float(model.coef_[0]), 2))
print("Intercept:", round(float(model.intercept_), 2))
print("Predictions:", model.predict(X_test).round(1).tolist())
print("Actual:", y_test.tolist())

# Output:
# Test rows: [2, 6]
# Slope: 5.85
# Intercept: 42.7
# Predictions: [54.4, 77.8]
# Actual: [55, 78]
```

### 7.2 Code explanation

- X is passed as a DataFrame with double brackets because scikit-learn expects a 2D table of features even when there is only one column.
- train_test_split keeps two rows aside so the model is judged on data it never saw.
- fit() finds the slope and intercept that best describe the training data using least squares.
- coef_ and intercept_ give the exact line the model learned. The slope here is slightly different from the by hand value in section 6.1 because only six rows were used for training.
- predict() applies that line to the unseen test rows.

### 7.3 Best coding practices

- Always visually check the relationship between input and target before assuming it is linear.
- Evaluate using the regression metrics covered in Module 16 not just visual inspection.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing the standard LinearRegression implementation.
- statsmodels providing detailed statistical output such as standard errors and p values for the slope through its OLS class.
- NumPy and SciPy offering quick one line fits through numpy.polyfit with degree 1 and scipy.stats.linregress.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and linear regression together keeping the whole process consistent.

### 8.3 Tools

Plot the data with the fitted line using matplotlib or seaborn's regplot. Then plot the residuals against x. If the residuals form a curve or a funnel shape instead of a random cloud the straight line assumption is wrong.

### 8.4 When to use each

Use simple linear regression when a single input feature shows a clear roughly linear relationship with the target. The next lesson covers Multiple Linear Regression extending this to many inputs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely simple fast and easy to interpret.
- Serves as a strong easy-to-understand baseline for regression problems.

### 9.2 Drawbacks

- Cannot capture relationships that genuinely curve rather than follow a straight line.
- Sensitive to outliers. Because errors are squared one extreme point can pull the whole line towards it.
- Only uses a single input feature missing information from other potentially useful features.

### 9.3 Trade-offs

Linear regression is simple and highly interpretable. But it trades away the ability to capture more complex curved or multi-feature relationships.

### 9.4 Common mistakes

- Applying linear regression to a relationship that is clearly curved rather than straight.
- Extrapolating far outside the training range. A line fitted on 1 to 8 hours of study will happily predict 130 marks for 15 hours.
- Reading the slope as cause and effect. Regression shows association and the slope can be driven by a hidden third factor.

---

## 10. Best Practices

### 10.1 Industry standards

Always visualize the input-target relationship before assuming linear regression is the right fit.

### 10.2 Optimization techniques

Consider polynomial regression covered later in this module if the relationship shows a clear curve.

### 10.3 Performance recommendations

Use linear regression as a fast interpretable baseline before trying more complex algorithms.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Finance: CAPM beta for a stock is the slope of a simple linear regression of its returns on market index returns.
- Economics: the term regression itself comes from Francis Galton's 1880s study of parent and child heights which used exactly this kind of straight line fit.
- Analytics teams: a single variable trend line is the default baseline in spreadsheet tools such as Excel and Google Sheets and in BI dashboards.
- Machine learning teams: a linear baseline is trained first so that any complex model has a clear number to beat.

### 11.2 Production architecture

Production systems commonly start with a linear regression baseline before justifying the added complexity of a more advanced algorithm.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a simple linear regression model on a real dataset and evaluate its predictions.

### 12.2 Step-by-step implementation

1. Load a dataset with one numeric feature that appears linearly related to a target.
2. Split the data into training and test sets.
3. Fit a LinearRegression model.
4. Evaluate its predictions on the test set and visualize the fitted line.

### 12.3 Production-ready approach

A production-ready approach saves the fitted model and confirms the linear relationship remains valid as new data arrives over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying linear regression to a relationship that is actually curved producing systematically biased predictions.

### 13.2 Debugging techniques

If predictions look systematically off plot the residuals to check for a pattern suggesting a non-linear relationship.

### 13.3 Monitoring

Monitor prediction error over time since a previously linear relationship can shift as underlying conditions change.

### 13.4 Logging

Log the fitted slope and intercept for every model version for easier debugging later.

### 13.5 Security

Because one extreme point can drag a least squares line a long way an attacker or a buggy upstream job can shift predictions by injecting a few absurd values. Validate input ranges before retraining and keep the training data source access controlled.

### 13.6 Cost optimization

Linear regression is extremely cheap to train and predict with making it a very cost-efficient choice when it fits the data well.

---

## 14. Summary

### 14.1 Key takeaways

- Linear regression fits a straight line describing the relationship between one input and a numeric target.
- It is simple fast and highly interpretable.
- It only works well when the true relationship is genuinely linear.

### 14.2 Important points to remember

- Always visually confirm a linear relationship before applying this model.
- Use it as a strong interpretable baseline.
- Consider more complex algorithms if the relationship curves.

### 14.3 Quick revision

Linear regression fits a simple straight line to predict a numeric target from one input feature serving as the foundation for every other regression technique in this module. The next lesson covers Multiple Linear Regression extending this idea to many inputs.

