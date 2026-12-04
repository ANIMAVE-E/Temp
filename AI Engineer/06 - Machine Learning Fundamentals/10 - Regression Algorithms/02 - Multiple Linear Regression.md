# Multiple Linear Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/multiple-linear-regression

The previous lesson covered simple linear regression using one input to predict one output. This lesson extends that same idea to use many input features together.

![Multiple inputs combined into a weighted sum that produces a predicted value](../images/multiple-linear-regression/1785841900412-91965087.png)

*This is exactly what multiple linear regression does: it combines several inputs into one weighted prediction.*

---

## 1. Introduction

### 1.1 What is it?

Multiple linear regression predicts a numeric target using a straight-line combination of several input features at once instead of just one. The model is ŷ = b₀ + b₁x₁ + b₂x₂ + ... + bₚxₚ where p is the number of features. Each feature xᵢ gets its own coefficient bᵢ and b₀ is the intercept.

### 1.2 Why does it exist?

Real-world outcomes are rarely explained by a single factor alone. Multiple linear regression lets several relevant features contribute to a prediction together.

### 1.3 Why should you learn it?

Multiple linear regression is one of the most commonly used genuinely practical regression techniques across countless real-world projects.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A house's price depends on more than just its size. Its number of bedrooms location and age all matter too. Multiple linear regression combines all of these factors into one prediction rather than relying on just one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company wants to predict sales using both advertising spend and seasonality together since either factor alone tells an incomplete story. Multiple linear regression combines them into a single more accurate model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A model that only looks at house size cannot tell a 1,200 sq ft flat in Bandra from one in a small town. With multiple features the model can separate the effect of size from the effect of location. Each coefficient then answers a cleaner question: how much does price change for one extra unit of this feature when the other features stay the same?

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Coefficient | The weight given to a specific input feature in the model |
| Holding other features constant | How a coefficient is read: the change in ŷ for one unit of that feature while every other feature stays fixed |
| Multicollinearity | When input features are highly correlated with each other |
| VIF (variance inflation factor) | A number per feature showing how well the other features predict it. Values above about 5 to 10 signal strong multicollinearity |
| Feature contribution | How much a specific feature adds to the final prediction (its coefficient times its value) |

### 3.2 Fundamental principles

Multiple linear regression assigns each input feature its own coefficient and adds up all their contributions into one prediction. Training still uses ordinary least squares from the previous lesson: pick the coefficients that make the sum of squared residuals as small as possible. With many features this is written in matrix form. Put the features in a matrix X with a column of ones for the intercept. The best coefficients solve the normal equations XᵀX b = Xᵀy. When two features are almost copies of each other XᵀX is close to singular and small changes in the data swing the coefficients wildly. That is the maths behind the multicollinearity warning in this lesson.

![Square footage number of bedrooms and neighborhood score all being combined into one prediction](../images/multiple-linear-regression/1785745251654-181093136.png)

*This combination of several inputs into a single prediction is exactly what separates multiple linear regression from the simple version.*

### 3.3 Important components

- A coefficient for every input feature describing its individual effect.
- The intercept the baseline prediction when every input is zero.
- Multicollinearity checks ensuring input features are not too redundant with each other.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Gather several input features believed to relate to the target.
> - Check for multicollinearity among the input features.
> - Fit a multiple linear regression model on the training data.
> - Interpret each coefficient to understand its individual contribution.

### 4.2 Internal processing

![Two inputs highly correlated with each other causing the model to struggle telling their individual effects apart](../images/multiple-linear-regression/1785745253246-326037530.png)

*This is exactly why checking for multicollinearity covered back in Module 8 matters so much before trusting individual coefficients.*

### 4.3 Data flow

Several input features flow together into one combined calculation producing coefficients that describe each feature's individual contribution to the final prediction.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson still assumes each input has a straight-line effect. The next lesson allows for curved effects instead called polynomial regression.

![This lesson still assuming straight-line effects with the next lesson allowing curved effects](../images/multiple-linear-regression/1785745254638-907700847.png)

*Multiple linear regression remains fundamentally linear. The next lesson introduces genuine curvature into the model.*

### 5.2 Component interaction

- Multiple linear regression relies on the correlation-based redundancy checks covered in Module 8.
- It benefits from the feature scaling covered in Module 5 especially when comparing coefficient sizes.
- Polynomial regression covered in the next lesson extends this same framework to capture curved relationships.

### 5.3 Scalability considerations

Multiple linear regression remains fast to train even with a fairly large number of input features.

### 5.4 Where it fits in production

Production systems commonly use multiple linear regression when interpretability and speed matter alongside reasonably accurate predictions.

---

## 6. Examples

### 6.1 Beginner example

Predicting house prices using square footage and number of bedrooms together.

```python
import pandas as pd
from sklearn.linear_model import LinearRegression

homes = pd.DataFrame({
    "sqft": [800, 950, 1100, 1200, 1400, 1500, 1700, 1900],
    "bedrooms": [1, 2, 2, 2, 3, 3, 3, 4],
    "price_lakh": [42, 50, 57, 60, 71, 75, 83, 94]
})
X = homes[["sqft", "bedrooms"]]
model = LinearRegression().fit(X, homes["price_lakh"])

pair = pd.DataFrame({"sqft": [1300, 1300], "bedrooms": [2, 3]})
low, high = model.predict(pair)
print("Coefficients:", {c: round(float(v), 3) for c, v in zip(X.columns, model.coef_)})
print("Same size one more bedroom adds:", round(high - low, 2), "lakh")

# Output:
# Coefficients: {'sqft': 0.04, 'bedrooms': 2.503}
# Same size one more bedroom adds: 2.5 lakh
```

The difference between the two predictions equals the bedrooms coefficient exactly. That is what holding the other features constant means in practice.

### 6.2 Intermediate example

Checking for multicollinearity before interpreting the coefficients of a sales prediction model. Here TV spend and YouTube spend are planned together so they move almost in lockstep. VIF from statsmodels flags the problem before anyone reads too much into either coefficient.

```python
import numpy as np
import pandas as pd
from statsmodels.stats.outliers_influence import variance_inflation_factor
from statsmodels.tools import add_constant

rng = np.random.default_rng(1)
tv = rng.uniform(10, 50, 100)
youtube = 0.5 * tv + rng.normal(0, 1, 100)
radio = rng.uniform(5, 20, 100)
X = add_constant(pd.DataFrame({"tv": tv, "youtube": youtube, "radio": radio}))

for i, col in enumerate(X.columns):
    if col != "const":
        print(col, "VIF:", round(variance_inflation_factor(X.values, i), 1))

# Output:
# tv VIF: 35.1
# youtube VIF: 35.2
# radio VIF: 1.0
```

TV and YouTube have very high VIF values while radio stays close to 1. The fix is to drop one of the pair, combine them into one total spend feature or move to Ridge regression which is covered in lesson 4 of this module.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Statistical agencies use hedonic regression which is multiple linear regression of price on product features. The US Bureau of Labor Statistics uses it to adjust consumer price indices for quality changes in goods such as clothing and appliances. Property valuation models follow the same idea with size floor age and locality as features.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example fitting a multiple linear regression model.

```python
import pandas as pd
from sklearn.linear_model import LinearRegression

data = pd.DataFrame({
    "square_footage": [1000, 1500, 1200, 1800, 2000],
    "bedrooms": [2, 3, 2, 4, 4],
    "price": [200000, 300000, 220000, 350000, 400000]
})

X = data[["square_footage", "bedrooms"]]
y = data["price"]

model = LinearRegression()
model.fit(X, y)

print("Coefficients:", {c: round(float(v), 2) for c, v in zip(X.columns, model.coef_)})
print("Intercept:", round(float(model.intercept_), 2))

# Output:
# Coefficients: {'square_footage': 175.0, 'bedrooms': 12500.0}
# Intercept: -6000.0
```

### 7.2 Code explanation

- fit() finds a separate coefficient for each of the two input features simultaneously.
- Each coefficient shows how much the price changes per unit increase in that specific feature holding the other feature constant. Here each extra square foot adds ₹175 and each extra bedroom adds ₹12,500.
- The intercept of minus 6,000 has no real meaning because no house has zero square feet and zero bedrooms. It only positions the plane.
- Five rows for three numbers (two coefficients and an intercept) is only a demo. Real models need many more rows than features or the coefficients become unreliable.

### 7.3 Best coding practices

- Check for multicollinearity among input features before trusting individual coefficients.
- Scale features if you want to directly compare the relative size of different coefficients.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing the same LinearRegression class used for both simple and multiple regression.
- statsmodels providing detailed statistical significance testing for each coefficient.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and multiple linear regression together keeping the whole process consistent.

### 8.3 Tools

Correlation matrix tools covered in Module 8 help check for multicollinearity before trusting the model's coefficients.

### 8.4 When to use each

Use multiple linear regression whenever several relevant input features are available and their relationships appear roughly linear. The next lesson covers Polynomial Regression allowing curved effects.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines information from multiple relevant features into one prediction.
- Remains fast simple and interpretable even with several inputs.

### 9.2 Drawbacks

- Multicollinearity can make individual coefficients unreliable or hard to interpret.
- Still cannot capture genuinely curved relationships between features and the target.

### 9.3 Trade-offs

Multiple linear regression captures more information than simple regression. But it trades away some ease of interpretation when features are correlated with each other.

### 9.4 Common mistakes

- Ignoring multicollinearity and misinterpreting individual coefficients as a result.
- Falling into the dummy variable trap: keeping every one hot column from Module 6 alongside the intercept. The columns then add up to the intercept column. Use drop='first' in OneHotEncoder for plain linear regression.
- Including far too many weakly relevant features adding noise rather than signal.

---

## 10. Best Practices

### 10.1 Industry standards

Check for multicollinearity among input features before finalizing a multiple linear regression model.

### 10.2 Optimization techniques

Apply the feature selection techniques covered in Module 8 to keep only genuinely relevant non-redundant features.

### 10.3 Performance recommendations

Scale features before comparing coefficient magnitudes to judge relative feature importance fairly.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Price statistics: hedonic regression for quality adjustment in consumer price indices at the US Bureau of Labor Statistics.
- Labour economics: the Mincer earnings equation regresses log wages on years of schooling and work experience and is one of the most cited models in economics.
- Marketing: marketing mix models regress weekly sales on spend per channel plus seasonality. Meta's open source Robyn tool builds on this idea using the Ridge penalty covered later in this module.
- Real estate: automated valuation models start from a multi feature regression of price on size age and location.

### 11.2 Production architecture

Production systems commonly favor multiple linear regression when stakeholders need to clearly understand each feature's individual contribution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a multiple linear regression model on a real dataset with several input features.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric input features and a target.
2. Check for multicollinearity among the input features.
3. Fit a LinearRegression model using all relevant features.
4. Interpret each coefficient and discuss its individual contribution.

### 12.3 Production-ready approach

A production-ready approach documents each coefficient's interpretation clearly especially important when stakeholders rely on the model's explanations.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is trusting an individual coefficient's sign or size despite significant multicollinearity among the features.

### 13.2 Debugging techniques

If a coefficient looks surprising or counterintuitive check for multicollinearity among the input features first.

### 13.3 Monitoring

Monitor prediction error over time since relationships between multiple features and the target can shift as conditions change.

### 13.4 Logging

Log the fitted coefficients and intercept for every model version for easier debugging later.

### 13.5 Security

Coefficients can leak sensitive information. A published model whose coefficients include caste religion or a proxy such as pin code can reveal or encode discrimination. Review which features go into a model that affects people and check coefficients for proxies before release.

### 13.6 Cost optimization

Multiple linear regression remains cheap to train and predict with even as more input features are added.

---

## 14. Summary

### 14.1 Key takeaways

- Multiple linear regression combines several input features to predict a numeric target.
- Each feature gets its own coefficient describing its individual contribution.
- Multicollinearity can make individual coefficients unreliable.

### 14.2 Important points to remember

- Check for multicollinearity before trusting individual coefficients.
- Scale features to fairly compare their relative importance.
- It still only captures straight-line relationships.

### 14.3 Quick revision

Multiple linear regression combines several input features into one prediction extending the simple linear regression idea to real-world multi-factor problems. The next lesson covers Polynomial Regression allowing curved effects.

