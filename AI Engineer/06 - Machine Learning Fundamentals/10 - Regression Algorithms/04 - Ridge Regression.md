# Ridge Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/ridge-regression

The previous lesson covered polynomial regression fitting curves with more flexibility. This lesson covers Ridge regression a technique that controls that flexibility using a penalty.

![Linear regression coefficients shrunk toward zero by an L2 penalty](../images/ridge-regression/1785841903551-990431941.png)

*This is exactly what ridge regression does: it shrinks coefficients toward zero to keep the model more stable.*

---

## 1. Introduction

### 1.1 What is it?

Ridge regression is a version of linear regression that adds a penalty discouraging overly large coefficients helping prevent overfitting. Plain least squares minimises the sum of squared residuals. Ridge minimises the sum of squared residuals plus α times the sum of squared coefficients. In scikit-learn the objective is ||y − Xw||² + α·||w||² and the intercept is not penalised. Textbooks often write the same α as λ (lambda).

### 1.2 Why does it exist?

Regular linear regression can sometimes produce extreme unstable coefficients especially with many or correlated features. Ridge regression keeps them more reasonable.

### 1.3 Why should you learn it?

Ridge regression is one of the most widely used techniques for making linear models more stable and reliable.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A strict budget cap that discourages any single expense from becoming excessively large keeps overall spending more balanced and reasonable. Ridge regression applies this same kind of restraint to model coefficients.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's linear regression model produces wildly large coefficients due to correlated features making the model unstable. Ridge regression keeps those coefficients more reasonable and stable.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> With two features that carry almost the same information plain least squares can give one a coefficient of plus 300 and the other minus 290. The predictions on the training data look fine but a tiny change in the data flips the numbers completely. Ridge pulls both coefficients towards a sensible shared value so the model stays stable when new data arrives.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ridge regression | Linear regression with a penalty that shrinks coefficients toward zero |
| Alpha (α) | The tunable parameter controlling how strong the shrinkage penalty is. α = 0 gives plain least squares |
| L2 regularization | A penalty equal to the sum of squared coefficients which is what Ridge adds |
| Shrinkage | Coefficients pulled towards zero compared to the unpenalised fit |

### 3.2 Fundamental principles

Ridge has a closed form solution w = (XᵀX + αI)⁻¹Xᵀy. Compare it with plain least squares from lesson 2 which needs (XᵀX)⁻¹. Adding α to the diagonal makes the matrix safely invertible even when features are strongly correlated. This is exactly why Ridge fixes unstable coefficients. The penalty shrinks every coefficient somewhat but never all the way down to exactly zero. Every feature stays in the model with a reduced influence.

![Regular regression producing large extreme coefficients Ridge adding a shrinkage penalty resulting in smaller more stable coefficients](../images/ridge-regression/1785745413141-291279211.png)

*This shrinkage effect is exactly what makes Ridge regression more stable than plain linear regression in many real situations.*

### 3.3 Important components

- The alpha parameter controlling how aggressively coefficients get shrunk.
- L2 regularization the specific mathematical penalty applied to coefficient size.
- The resulting more stable coefficient values compared to unregularized regression.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale your features since Ridge is sensitive to feature scale.
> - Choose an alpha value controlling the penalty strength.
> - Fit a Ridge regression model on the training data.
> - Validate the chosen alpha using cross-validation.

### 4.2 Internal processing

![No penalty giving low bias but high variance and too much penalty giving high bias but low variance with Ridge finding a better balance](../images/ridge-regression/1785745414586-738990248.png)

*This bias-variance balance is exactly what makes choosing the right alpha value so important when using Ridge regression.*

### 4.3 Data flow

Scaled feature values pass through Ridge training producing coefficients that balance fitting the data well against staying reasonably small and stable.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a penalty that shrinks coefficients but never all the way to zero. The next lesson covers Lasso Regression that can shrink coefficients all the way to exactly zero.

![This lesson covering shrinking coefficients never to zero with the next lesson covering shrinking coefficients all the way to zero](../images/ridge-regression/1785745415933-216569394.png)

*Ridge and Lasso regression share the same core motivation but differ in exactly this one important detail.*

### 5.2 Component interaction

- Ridge regression directly addresses the overfitting risk introduced by the polynomial regression covered in the previous lesson and the multicollinearity problem from lesson 2.
- It needs the feature scaling covered in Module 5 because the penalty treats every coefficient the same. The Lasso lesson of Module 8 had the same requirement.
- Lasso Regression covered in the next lesson offers a closely related but subtly different alternative.

### 5.3 Scalability considerations

Ridge regression trains efficiently remaining nearly as fast as plain linear regression.

### 5.4 Where it fits in production

Production systems commonly favor Ridge regression over plain linear regression whenever more stable reliable coefficients are needed.

---

## 6. Examples

### 6.1 Beginner example

Comparing coefficients from plain linear regression and Ridge regression on the same small correlated dataset.

```python
import numpy as np
from sklearn.linear_model import LinearRegression, Ridge

rng = np.random.default_rng(3)
x1 = rng.normal(0, 1, 30)
x2 = x1 + rng.normal(0, 0.01, 30)
y = 3 * x1 + 3 * x2 + rng.normal(0, 1, 30)
X = np.column_stack([x1, x2])

print("Plain least squares:", LinearRegression().fit(X, y).coef_.round(2).tolist())
print("Ridge alpha=1:", Ridge(alpha=1.0).fit(X, y).coef_.round(2).tolist())

# Output:
# Plain least squares: [-13.17, 19.02]
# Ridge alpha=1: [2.87, 2.91]
```

The true effect is 3 for each feature. Least squares splits it into two large opposite numbers because x1 and x2 are almost identical. Ridge returns two similar values close to the true ones and their sum stays about 6.

### 6.2 Intermediate example

Tuning the alpha parameter of a Ridge regression model with RidgeCV. Given a list of candidate alphas it picks the best one. By default it uses an efficient form of leave one out cross-validation so it is barely slower than one fit.

```python
import numpy as np
from sklearn.datasets import make_regression
from sklearn.linear_model import RidgeCV
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = make_regression(n_samples=80, n_features=30, n_informative=8, noise=15, random_state=0)
pipe = make_pipeline(StandardScaler(), RidgeCV(alphas=np.logspace(-3, 3, 13)))
pipe.fit(X, y)

ridge = pipe[-1]
print("Chosen alpha:", round(float(ridge.alpha_), 3))
print("Largest absolute coefficient:", round(float(np.abs(ridge.coef_).max()), 1))
print("Coefficients exactly zero:", int((ridge.coef_ == 0).sum()))

# Output:
# Chosen alpha: 0.1
# Largest absolute coefficient: 102.8
# Coefficients exactly zero: 0
```

Even with 22 useless features none of the coefficients is exactly zero. Ridge only shrinks. Removing features is the job of Lasso in the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Marketing mix modelling is a well documented Ridge use case. Meta's open source Robyn package fits weekly sales against spend on each channel using Ridge regression. Channel spends rise and fall together during festive campaigns so plain least squares gives unstable channel effects and the L2 penalty keeps them usable.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example fitting a Ridge regression model.

```python
import pandas as pd
from sklearn.linear_model import LinearRegression, Ridge
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "feature_1": [1, 2, 3, 4, 5, 6],
    "feature_2": [1.1, 2.1, 2.9, 4.2, 4.8, 6.1],
    "target": [10, 20, 30, 40, 50, 60]
})

X = data[["feature_1", "feature_2"]]
y = data["target"]

scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

plain = LinearRegression().fit(X_scaled, y)
model = Ridge(alpha=1.0)
model.fit(X_scaled, y)

print("Plain coefficients:", (plain.coef_.round(2) + 0.0).tolist())
print("Ridge coefficients:", model.coef_.round(2).tolist())

# Output:
# Plain coefficients: [17.08, 0.0]
# Ridge coefficients: [8.04, 7.72]
```

### 7.2 Code explanation

- Features are scaled first since Ridge is sensitive to differences in feature scale.
- The target equals exactly 10 times feature_1 so plain least squares puts all the weight on feature_1 and exactly zero on feature_2.
- Ridge spreads the weight across the two nearly identical features. Both coefficients are positive and similar which is far more stable if the data changes slightly.

### 7.3 Best coding practices

- Always scale features before training a Ridge regression model.
- Tune the alpha parameter using cross-validation rather than an arbitrary guess.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing Ridge and RidgeCV for automatic alpha tuning.
- StandardScaler required as a preprocessing step alongside Ridge.
- glmnet in R and its Python ports which fit the whole regularisation path quickly.

### 8.2 Frameworks

scikit-learn Pipelines can bundle scaling and Ridge together keeping the whole process consistent.

### 8.3 Tools

Cross-validation tools covered in Module 18 integrate directly with RidgeCV for automatic penalty tuning.

### 8.4 When to use each

Use Ridge regression when linear regression produces unstable coefficients especially with correlated features. The next lesson covers Lasso Regression a related technique that can eliminate features entirely.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces more stable reliable coefficients than plain linear regression.
- Handles correlated features more gracefully than unregularized regression.

### 9.2 Drawbacks

- Never fully eliminates any feature unlike Lasso.
- Requires tuning the alpha parameter for best results.
- Coefficients are deliberately biased towards zero so they should not be read as exact effect sizes.

### 9.3 Trade-offs

Ridge regression improves stability over plain linear regression. But it trades away the automatic feature elimination that Lasso regression can provide.

### 9.4 Common mistakes

- Forgetting to scale features before training a Ridge regression model.
- Choosing an alpha value arbitrarily instead of validating it with cross-validation.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features and tune alpha using cross-validation when applying Ridge regression.

### 10.2 Optimization techniques

Use RidgeCV to automatically find a well-validated penalty strength rather than guessing.

### 10.3 Performance recommendations

Consider Ridge regression whenever plain linear regression produces unstable or extreme coefficients.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Marketing mix models: Meta's open source Robyn package uses Ridge regression for channel effects.
- Statistics history: Hoerl and Kennard introduced ridge regression in 1970 to handle correlated predictors.
- Kaggle and industry baselines: Ridge on scaled features is a standard first model for tabular regression and for text features from TF-IDF.
- Neural networks: weight decay in deep learning is the same L2 penalty applied to network weights.

### 11.2 Production architecture

Production pipelines commonly default to Ridge regression over plain linear regression whenever feature correlation is a known concern.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare plain linear regression and Ridge regression on a real correlated dataset.

### 12.2 Step-by-step implementation

1. Load a dataset with correlated numeric features and a numeric target.
2. Scale the features appropriately.
3. Fit both a plain linear regression and a Ridge regression model.
4. Compare the resulting coefficients between the two models.

### 12.3 Production-ready approach

A production-ready approach uses RidgeCV to select a validated alpha value saving the fitted scaler and model together for consistent production use.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training Ridge on unscaled features causing the penalty to affect features unfairly based on their raw scale.

### 13.2 Debugging techniques

If Ridge coefficients look unexpectedly small or large check whether features were properly scaled before training.

### 13.3 Monitoring

Periodically retrain and re-tune Ridge regression as new data arrives since the ideal alpha value can shift over time.

### 13.4 Logging

Log the exact alpha value and resulting coefficients used for each Ridge regression model version.

### 13.5 Security

Ridge itself adds no new security risk. The real risk is a scaler and model saved separately. If an attacker or a bad deploy swaps the scaler the model silently receives wrongly scaled inputs. Save the whole Pipeline as one versioned artefact.

### 13.6 Cost optimization

Ridge regression remains computationally cheap adding negligible cost over plain linear regression.

---

## 14. Summary

### 14.1 Key takeaways

- Ridge regression adds a penalty that shrinks coefficients toward zero without eliminating any entirely.
- It produces more stable reliable coefficients especially with correlated features.
- It requires properly scaled features to work correctly.

### 14.2 Important points to remember

- Always scale features before applying Ridge regression.
- Use RidgeCV to validate the penalty strength.
- Ridge never fully eliminates a feature unlike Lasso.

### 14.3 Quick revision

Ridge regression shrinks coefficients toward zero to improve stability without ever eliminating a feature entirely. The next lesson covers Lasso Regression that can shrink coefficients all the way to zero.

