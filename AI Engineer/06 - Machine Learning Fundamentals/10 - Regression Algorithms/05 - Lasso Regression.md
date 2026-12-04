# Lasso Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/lasso-regression

The previous lesson covered Ridge regression that shrinks coefficients but never eliminates them. This lesson covers Lasso regression that can shrink coefficients all the way down to exactly zero.

![Linear regression coefficients with some shrunk all the way to zero by an L1 penalty](../images/lasso-regression/1785841905001-212644508.png)

*This is exactly what lasso regression does: it can shrink some coefficients all the way to zero effectively removing them.*

---

## 1. Introduction

### 1.1 What is it?

Lasso regression is a version of linear regression that adds a penalty capable of shrinking unimportant feature coefficients all the way to exactly zero automatically removing them from the model. Lasso stands for Least Absolute Shrinkage and Selection Operator. In scikit-learn the objective is (1 / 2n)·||y − Xw||² + α·||w||₁ where ||w||₁ is the sum of the absolute values of the coefficients and n is the number of rows.

### 1.2 Why does it exist?

Sometimes a team wants feature elimination built directly into the regression process itself. Lasso provides exactly that. One fit gives both the predictions and the list of features worth keeping.

### 1.3 Why should you learn it?

Lasso regression combines regularization and feature selection into one convenient technique making it genuinely practical for many real projects.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A strict budget review that completely eliminates any expense providing no real value rather than just trimming it slightly mirrors exactly how Lasso treats genuinely unhelpful features.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has thirty candidate features and wants an automatic built-in way to identify which ones genuinely matter for predicting sales. Lasso naturally zeroes out the unhelpful ones during training.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Lasso a team with thirty candidate features would run a separate selection step such as forward selection from Module 8. That means fitting dozens of models. Lasso does the selection inside one fit and the alpha value directly controls how many features survive.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Lasso regression | Linear regression with a penalty that can shrink coefficients to exactly zero |
| L1 regularization | A penalty equal to the sum of absolute coefficient values which is what Lasso adds |
| Sparse model | A model where many feature coefficients are exactly zero |
| Regularisation path | How each coefficient changes as alpha goes from large (all zero) to small (close to least squares) |

### 3.2 Fundamental principles

Why does L1 give exact zeros when L2 from the Ridge lesson does not? The L2 penalty α·w² has a slope of almost zero near w = 0 so there is little pressure to push a small coefficient the last bit to zero. The L1 penalty α·|w| pushes with the same force no matter how small w gets. If a feature cannot reduce the error by more than that constant push its coefficient lands exactly on zero. Mathematically Lasso applies soft thresholding: shrink each coefficient by a fixed amount and set it to zero if it crosses zero.

![Ten candidate features going through Lasso regression training with only four features surviving with nonzero weight](../images/lasso-regression/1785745500069-93277107.png)

*This automatic elimination is exactly what distinguishes Lasso from Ridge regression.*

### 3.3 Important components

- The alpha parameter controlling how aggressively coefficients get shrunk and eliminated.
- The resulting sparse model containing only the surviving genuinely useful features.
- L1 regularization the specific mathematical mechanism enabling this elimination.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale your features since Lasso is sensitive to feature scale.
> - Choose an alpha value controlling the penalty strength.
> - Fit a Lasso regression model on the training data.
> - Check which coefficients survive with a non-zero value.

### 4.2 Internal processing

![Wanting automatic feature elimination leading to Lasso and wanting every feature kept just shrunk leading to using Ridge instead](../images/lasso-regression/1785745501333-225413219.png)

*This simple question is exactly how to decide between Ridge and Lasso for a specific project.*

### 4.3 Data flow

Scaled feature values pass through Lasso training producing coefficients where unimportant features land exactly at zero naturally selecting the useful ones.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers one specific strong approach to feature elimination. The next lesson covers combining Ridge and Lasso together called Elastic Net.

![This lesson covering strong feature elimination as one approach with the next lesson covering combining Ridge and Lasso together](../images/lasso-regression/1785745502841-843358871.png)

*Having covered both Ridge and Lasso individually the next lesson combines their strengths into one unified technique.*

### 5.2 Component interaction

- Lasso regression here is the same embedded feature selection method introduced in the lasso topic of Module 8. This lesson looks at it as a prediction model.
- It shares the same feature scaling requirement covered for Ridge regression in the previous lesson.
- Elastic Net covered next combines both Ridge and Lasso penalties into a single flexible technique.

### 5.3 Scalability considerations

Lasso has no closed form solution. scikit-learn fits it with coordinate descent which updates one coefficient at a time. It is still fast for tens of thousands of features. LassoCV fits the whole regularisation path once per fold so tuning costs only a few times one fit.

### 5.4 Where it fits in production

Production systems can use a fitted Lasso model directly since it already combines feature selection and prediction in one trained model.

---

## 6. Examples

### 6.1 Beginner example

Training a Lasso regression model on a small dataset and observing which feature coefficients shrink to zero.

```python
import numpy as np
from sklearn.datasets import make_regression
from sklearn.linear_model import Lasso
from sklearn.preprocessing import StandardScaler

X, y = make_regression(n_samples=100, n_features=10, n_informative=3, noise=5, random_state=7)
X = StandardScaler().fit_transform(X)

for alpha in [0.1, 1, 10, 30]:
    model = Lasso(alpha=alpha).fit(X, y)
    kept = np.flatnonzero(model.coef_).tolist()
    print("alpha", alpha, "kept features:", kept)

# Output:
# alpha 0.1 kept features: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
# alpha 1 kept features: [0, 2, 8]
# alpha 10 kept features: [0, 2, 8]
# alpha 30 kept features: [2, 8]
```

Only 3 of the 10 features carry signal. At alpha 0.1 every feature survives with a small weight. At alpha 1 and 10 only the three real features 0 2 and 8 remain. At alpha 30 Lasso starts removing real features too and feature 0 is lost. This is why alpha must be tuned with LassoCV rather than guessed.

### 6.2 Intermediate example

Comparing Ridge and Lasso regression results on the same correlated dataset to see how differently they treat coefficients.

```python
import numpy as np
from sklearn.linear_model import Ridge, Lasso

rng = np.random.default_rng(5)
x1 = rng.normal(0, 1, 200)
x2 = x1 + rng.normal(0, 0.01, 200)
x3 = rng.normal(0, 1, 200)
X = np.column_stack([x1, x2, x3])
y = 2 * x1 + 2 * x2 + 1 * x3 + rng.normal(0, 0.5, 200)

print("Ridge:", Ridge(alpha=1.0).fit(X, y).coef_.round(2).tolist())
print("Lasso:", (Lasso(alpha=0.1).fit(X, y).coef_.round(2) + 0.0).tolist())

# Output:
# Ridge: [2.02, 1.96, 1.01]
# Lasso: [3.88, 0.0, 0.91]
```

x1 and x2 are near copies. Ridge shares the weight between them. Lasso keeps x1 with almost the whole combined weight of about 4 and sets x2 to exactly zero. Which one it keeps can change with a small change in the data and that instability is the main motivation for Elastic Net in the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's 2013 paper Ad Click Prediction: a View from the Trenches describes an L1 regularised model trained with the FTRL-Proximal algorithm. The L1 penalty drives most of the billions of possible feature weights to exactly zero which saves a large amount of memory at serving time. It is a classification model but the sparsity mechanism is the same as Lasso.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example fitting a Lasso regression model.

```python
import pandas as pd
from sklearn.linear_model import Lasso
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "feature_1": [1, 2, 3, 4, 5, 6],
    "feature_2": [10, 20, 10, 20, 10, 20],
    "feature_3": [5, 3, 6, 2, 7, 1],
    "target": [2, 4, 6, 8, 10, 12]
})

X = data[["feature_1", "feature_2", "feature_3"]]
y = data["target"]

scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

model = Lasso(alpha=0.5)
model.fit(X_scaled, y)

print("Coefficients:", {c: round(float(v), 3) + 0.0 for c, v in zip(X.columns, model.coef_)})

# Output:
# Coefficients: {'feature_1': 2.916, 'feature_2': 0.0, 'feature_3': 0.0}
```

### 7.2 Code explanation

- Features are scaled first since Lasso is sensitive to differences in feature scale.
- The target is exactly 2 times feature_1 so Lasso keeps feature_1 and sets feature_2 and feature_3 to exactly zero.
- The kept coefficient is smaller than the unpenalised value (about 3.4 on the scaled feature). That shrinkage is the price Lasso pays for selection.

### 7.3 Best coding practices

- Always scale features before training a Lasso regression model.
- Tune the alpha parameter using cross-validation rather than an arbitrary guess.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing Lasso and LassoCV for automatic alpha tuning.
- StandardScaler required as a preprocessing step alongside Lasso.

### 8.2 Frameworks

scikit-learn Pipelines can bundle scaling and Lasso together keeping the whole process consistent.

### 8.3 Tools

Cross-validation tools covered in Module 18 integrate directly with LassoCV for automatic penalty tuning.

### 8.4 When to use each

Use Lasso regression when automatic feature elimination is genuinely desired alongside regularization. The next lesson covers Elastic Net combining Ridge and Lasso together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines regularization and feature selection into a single convenient step.
- Produces a simpler sparser final model than Ridge regression.

### 9.2 Drawbacks

- Can arbitrarily pick just one feature among a group of highly correlated ones dropping the rest.
- When there are more features than rows Lasso can keep at most as many features as there are rows.
- Sensitive to feature scale requiring proper scaling beforehand.

### 9.3 Trade-offs

Lasso regression provides built-in feature elimination. But it trades away Ridge's more graceful handling of groups of correlated features.

### 9.4 Common mistakes

- Forgetting to scale features before training a Lasso regression model.
- Being surprised when Lasso arbitrarily keeps one correlated feature while dropping similar ones.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features and tune alpha using cross-validation when applying Lasso regression.

### 10.2 Optimization techniques

Use LassoCV to automatically find a well-validated penalty strength rather than guessing.

### 10.3 Performance recommendations

Consider Elastic Net covered next if you have groups of correlated features and want more graceful handling than Lasso alone provides.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Statistics history: Robert Tibshirani introduced the Lasso in 1996 and it is now standard in every major ML library.
- Online advertising: Google's published ad click prediction system uses L1 regularisation to keep models sparse.
- Genomics and medicine: Lasso is widely used to pick a handful of predictive genes or biomarkers out of thousands.
- Economics: double selection Lasso methods are used to choose control variables in policy studies.

### 11.2 Production architecture

Production pipelines using Lasso deploy the already-fitted sparse model directly since feature selection and prediction happen together in one step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare Ridge and Lasso regression on the same real dataset with correlated features.

### 12.2 Step-by-step implementation

1. Load a dataset with correlated numeric features and a numeric target.
2. Scale the features appropriately.
3. Fit both a Ridge and a Lasso regression model.
4. Compare which features Lasso eliminated versus how Ridge treated the same features.

### 12.3 Production-ready approach

A production-ready approach uses LassoCV to select a validated alpha value saving the fitted scaler and model together for consistent production use.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training Lasso on unscaled features causing it to shrink features unfairly based on their raw scale rather than their true importance.

### 13.2 Debugging techniques

If Lasso removes a feature you strongly expected to matter check whether features were properly scaled before training.

### 13.3 Monitoring

Periodically retrain Lasso as new data arrives since which features get shrunk to zero can shift over time.

### 13.4 Logging

Log the exact alpha value and resulting feature coefficients used for each Lasso regression model version.

### 13.5 Security

A sparse model makes its few important features obvious. Anyone who can read the coefficients knows which inputs to tamper with to move a prediction. For models used in pricing or fraud keep the coefficients private and monitor the few kept features for sudden shifts.

### 13.6 Cost optimization

Lasso regression combines training and feature selection into one step avoiding the extra compute cost of a separate selection stage.

---

## 14. Summary

### 14.1 Key takeaways

- Lasso regression adds a penalty that can shrink unimportant feature coefficients all the way to zero.
- It combines regularization and feature selection into one step.
- It can arbitrarily pick one feature among a correlated group dropping the rest.

### 14.2 Important points to remember

- Always scale features before applying Lasso regression.
- Use LassoCV to validate the penalty strength.
- Consider Elastic Net for groups of correlated features.

### 14.3 Quick revision

Lasso regression automatically shrinks unimportant feature coefficients to exactly zero combining regularization with built-in feature selection. The next lesson covers Elastic Net combining Ridge and Lasso together.

