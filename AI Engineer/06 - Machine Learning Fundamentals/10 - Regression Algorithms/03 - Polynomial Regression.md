# Polynomial Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/polynomial-regression

The previous lesson covered multiple linear regression still assuming straight-line effects. This lesson allows for genuinely curved relationships instead using polynomial regression.

![Scattered data points with a curved line fit using higher powers of the input](../images/polynomial-regression/1785841901920-654962922.png)

*This is exactly what polynomial regression does: it fits a curved line capturing patterns a straight line cannot.*

---

## 1. Introduction

### 1.1 What is it?

Polynomial regression fits a curved line by including squared cubed or higher-power versions of the input features alongside a standard linear regression model. With one input and degree d the model is ŷ = b₀ + b₁x + b₂x² + ... + b_d·x^d. Degree 1 is the ordinary straight line from lesson 1. Degree 2 gives a parabola that can bend once.

### 1.2 Why does it exist?

Some relationships genuinely curve rather than follow a straight line. Polynomial regression lets a linear-style model capture this curvature.

### 1.3 Why should you learn it?

Polynomial regression bridges the gap between simple linear models and more complex non-linear algorithms while remaining easy to understand.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Drop a ball from a building and measure how far it has fallen each second. After 1 second it has fallen about 4.9 m. After 2 seconds about 19.6 m. After 3 seconds about 44 m. The distance grows with the square of time (d = ½gt²) so a straight line badly misses it. A degree two polynomial regression recovers the curve almost perfectly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company notices that sales increase quickly at first as marketing spend rises then level off. A straight line cannot capture this pattern well but polynomial regression can.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without polynomial regression a genuinely curved relationship would be forced into an ill-fitting straight line producing systematically poor predictions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Polynomial degree | The highest power used like squared or cubed in the model |
| Polynomial features | New columns such as x² and x³ created from the original input before fitting |
| Linear in the parameters | The model is a weighted sum of its features so ordinary least squares still works even though the curve bends |
| Curved fit | A prediction line that bends to follow a non-straight pattern |
| Overfitting risk | The danger of a very high degree fitting noise instead of a real pattern |

### 3.2 Fundamental principles

Polynomial regression is still a linear model. The word linear refers to the coefficients not to the shape of the curve. Once x² and x³ are added as new columns the model is just a weighted sum of columns so the same least squares fitting from lesson 1 applies. The catch is how fast the columns grow. With n original features and degree d PolynomialFeatures creates every power and every interaction term. Ten features at degree 3 already become 285 columns plus the bias column.

![A straight line missing a curve then squared and cubed terms being added resulting in a curve that fits the real pattern well](../images/polynomial-regression/1785745331247-424769397.png)

*This is exactly how polynomial regression turns a simple linear model into one capable of fitting genuinely curved data.*

### 3.3 Important components

- The polynomial degree controlling how much curvature the model can capture.
- The underlying linear regression fit on top of the newly created polynomial features.
- Cross-validation used to choose a degree that generalizes well.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check whether the input-target relationship looks curved rather than straight.
> - Generate polynomial features up to a chosen degree.
> - Fit a standard linear regression on these new polynomial features.
> - Validate the chosen degree using cross-validation to avoid overfitting.

### 4.2 Internal processing

![A low degree possibly underfitting and a high degree possibly overfitting together requiring choosing the right degree](../images/polynomial-regression/1785745332770-360639838.png)

*This balance is the single most important decision to make when using polynomial regression.*

### 4.3 Data flow

Original input features are expanded into polynomial versions that then pass through a standard linear regression fitting process to produce curved predictions.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers fitting curves with more flexibility. The next lesson covers controlling that flexibility with a penalty called Ridge regression.

![This lesson covering fitting curves with more flexibility with the next lesson covering controlling that flexibility with a penalty](../images/polynomial-regression/1785745334132-366575411.png)

*More flexibility raises overfitting risk that is exactly the problem Ridge regression is introduced to help control.*

### 5.2 Component interaction

- Polynomial regression directly reuses the polynomial features covered in Module 4.
- Its overfitting risk is detected by comparing training and validation error with the cross-validation methods of Module 18 and measured with the regression metrics of Module 16.
- Ridge regression covered next offers a way to control the added flexibility polynomial regression introduces.

### 5.3 Scalability considerations

Adding polynomial terms increases the number of features that can slow down training as the degree or number of original features grows.

### 5.4 Where it fits in production

Production systems save the fitted polynomial transformation alongside the regression model applying both consistently to new data.

---

## 6. Examples

### 6.1 Beginner example

Fitting a degree-two polynomial regression to capture a simple curved relationship.

```python
import numpy as np
from sklearn.preprocessing import PolynomialFeatures
from sklearn.linear_model import LinearRegression

t = np.arange(1, 7).reshape(-1, 1)
rng = np.random.default_rng(0)
distance = 0.5 * 9.8 * t[:, 0] ** 2 + rng.normal(0, 0.5, 6)

poly = PolynomialFeatures(degree=2, include_bias=False)
T = poly.fit_transform(t)
model = LinearRegression().fit(T, distance)

print("Columns:", poly.get_feature_names_out(["t"]).tolist())
print("Coefficients:", model.coef_.round(2).tolist())
print("Straight line R2:", round(LinearRegression().fit(t, distance).score(t, distance), 3))
print("Degree 2 R2:", round(model.score(T, distance), 4))

# Output:
# Columns: ['t', 't^2']
# Coefficients: [-0.02, 4.9]
# Straight line R2: 0.958
# Degree 2 R2: 1.0
```

The t² coefficient comes out close to 4.9 which is ½g. The straight line fit already looks decent on R² but its errors follow a clear U shape while the degree two fit matches the physics.

### 6.2 Intermediate example

Comparing several polynomial degrees with 5 fold cross-validation. A Pipeline keeps the feature expansion inside each fold so validation rows never leak into training.

```python
import numpy as np
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import PolynomialFeatures, StandardScaler
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import cross_val_score, KFold

rng = np.random.default_rng(42)
x = rng.uniform(0, 10, 60).reshape(-1, 1)
y = 20 * np.log1p(x[:, 0]) + rng.normal(0, 2, 60)

cv = KFold(n_splits=5, shuffle=True, random_state=0)
for degree in [1, 2, 3, 6, 12]:
    pipe = make_pipeline(PolynomialFeatures(degree, include_bias=False), StandardScaler(), LinearRegression())
    rmse = -cross_val_score(pipe, x, y, cv=cv, scoring="neg_root_mean_squared_error").mean()
    print("degree", degree, "CV RMSE:", round(rmse, 2))

# Output:
# degree 1 CV RMSE: 3.38
# degree 2 CV RMSE: 2.23
# degree 3 CV RMSE: 1.77
# degree 6 CV RMSE: 2.27
# degree 12 CV RMSE: 2.04
```

The error falls from 3.38 at degree 1 to 1.77 at degree 3. Degrees 6 and 12 do worse than degree 3 because they start fitting noise. Degree 3 is the pick here. In general choose the smallest degree near the bottom of this curve.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Economists add an experience squared term to the Mincer wage equation because earnings rise fast early in a career and then flatten. That single x² term is polynomial regression and it appears in thousands of published labour studies. Physics labs use the same tool to fit projectile paths and calibration curves.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example fitting a polynomial regression model.

```python
import pandas as pd
from sklearn.preprocessing import PolynomialFeatures
from sklearn.linear_model import LinearRegression

data = pd.DataFrame({
    "ad_spend": [1, 2, 3, 4, 5],
    "sales": [10, 25, 45, 55, 58]
})

X = data[["ad_spend"]]
y = data["sales"]

poly = PolynomialFeatures(degree=2, include_bias=False)
X_poly = poly.fit_transform(X)

model = LinearRegression()
model.fit(X_poly, y)

print("Features:", poly.get_feature_names_out().tolist())
print("Coefficients:", model.coef_.round(3).tolist())
print("Intercept:", round(float(model.intercept_), 3))
print("Predictions:", model.predict(X_poly).round(2).tolist())

# Output:
# Features: ['ad_spend', 'ad_spend^2']
# Coefficients: [27.171, -2.429]
# Intercept: -16.2
# Predictions: [8.54, 28.43, 43.46, 53.63, 58.94]
```

### 7.2 Code explanation

- PolynomialFeatures generates the squared version of ad_spend alongside the original. include_bias=False stops it adding a column of ones because LinearRegression already fits the intercept.
- A standard LinearRegression is then fit on these expanded features producing a curved overall prediction.
- The negative coefficient on ad_spend² is what bends the curve down and captures the levelling off in sales.

### 7.3 Best coding practices

- Start with a low degree like two before considering anything higher.
- Always validate the chosen degree using cross-validation to avoid overfitting.
- Scale the features (after or before the expansion) when the degree is above 2. Values like x⁶ become huge and make the fit numerically unstable.
- Put PolynomialFeatures and the model in one Pipeline so the same transformation is applied at prediction time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing PolynomialFeatures and LinearRegression together.
- NumPy useful for manually inspecting the generated polynomial terms.

### 8.2 Frameworks

scikit-learn Pipelines can bundle PolynomialFeatures and LinearRegression together keeping the whole process consistent.

### 8.3 Tools

Cross-validation tools covered in Module 18 help choose the polynomial degree that generalizes best.

### 8.4 When to use each

Use polynomial regression when a relationship clearly curves and a moderate degree can capture it well. The next lesson covers Ridge Regression controlling model flexibility with a penalty.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures curved relationships that plain linear regression would miss.
- Remains relatively simple and interpretable at low polynomial degrees.

### 9.2 Drawbacks

- Higher degrees can lead to serious overfitting.
- Behaves badly outside the training range. A parabola fitted to rising then flattening sales will predict sales falling as spend keeps growing.
- Becomes harder to interpret as the degree and number of original features grow.

### 9.3 Trade-offs

Polynomial regression captures curvature that linear regression cannot. But it trades away simplicity and generalization as the degree increases.

### 9.4 Common mistakes

- Choosing a very high polynomial degree without validating it against overfitting.
- Applying polynomial regression to a relationship that does not actually show any real curvature.

---

## 10. Best Practices

### 10.1 Industry standards

Start with degree two and only increase it if validation results clearly justify the added complexity.

### 10.2 Optimization techniques

Use cross-validation to select the polynomial degree that generalizes best to new data.

### 10.3 Performance recommendations

Combine polynomial regression with regularization like Ridge if overfitting becomes a concern at higher degrees.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Labour economics: the experience squared term in the Mincer earnings equation.
- Physics and engineering: fitting projectile motion and sensor calibration curves.
- Spreadsheets: the Polynomial trendline option in Excel and Google Sheets is polynomial regression.
- Scientific Python: numpy.polyfit fits a polynomial of any degree by least squares in one call.

### 11.2 Production architecture

Production pipelines generate validated polynomial terms as a standard preprocessing step for models known to benefit from them.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit polynomial regression models at several degrees on a real curved dataset and compare their performance.

### 12.2 Step-by-step implementation

1. Load a dataset where the feature-target relationship looks curved.
2. Fit polynomial regression models at degrees one two and three.
3. Evaluate each model using cross-validation.
4. Choose the degree that generalizes best without overfitting.

### 12.3 Production-ready approach

A production-ready approach saves the fitted PolynomialFeatures transformer and regression model together applying both consistently to every new incoming record.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing too high a polynomial degree causing the model to fit noise instead of a real pattern.

### 13.2 Debugging techniques

If a model performs great on training data but poorly on new data check whether the polynomial degree is too high.

### 13.3 Monitoring

Monitor prediction performance over time since a model overfit with high-degree polynomial terms often degrades faster.

### 13.4 Logging

Log the polynomial degree and resulting model coefficients for each model version for easier debugging later.

### 13.5 Security

High degree polynomials can produce extreme outputs for inputs slightly outside the training range. In production clip or reject inputs outside the range seen in training so that a bad or malicious value cannot produce an absurd prediction.

### 13.6 Cost optimization

Keeping the polynomial degree low reduces the number of generated features saving both training and prediction time.

---

## 14. Summary

### 14.1 Key takeaways

- Polynomial regression adds curved terms to a linear model to fit non-straight relationships.
- A higher degree fits more complex curves but risks overfitting.
- It remains a linear model mathematically just applied to expanded curved features.

### 14.2 Important points to remember

- Start with a low degree before considering anything higher.
- Validate the chosen degree using cross-validation.
- Watch closely for signs of overfitting as the degree increases.

### 14.3 Quick revision

Polynomial regression adds curved terms to a linear model letting it fit genuinely curved relationships while remaining mathematically simple. The next lesson covers Ridge Regression controlling model flexibility with a penalty.

