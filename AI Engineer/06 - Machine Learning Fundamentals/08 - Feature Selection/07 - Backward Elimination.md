# Backward Elimination

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/backward-elimination

The previous lesson covered forward selection which builds a feature set up from nothing. This lesson covers backward elimination which is the mirror image: it starts with every feature and trims the set down.

![Starting with all features and removing one at a time until removing hurts performance](../images/backward-elimination/1785841773338-264146982.png)

*This is exactly what backward elimination does: it trims down a full feature set one removal at a time.*

---

## 1. Introduction

### 1.1 What is it?

Backward elimination starts with all candidate features. In each round it tries removing every remaining feature one at a time and scores the model for each option. It removes the feature whose removal hurts the score least (or even improves it). It stops at a chosen number of features or when every possible removal would cost more than a small tolerance.

### 1.2 Why does it exist?

Some features are only useful together. Forward selection judges each newcomer on its own and can miss such pairs. Backward elimination starts with every feature in the model so it sees those combined effects from the first round.

### 1.3 Why should you learn it?

Backward elimination appears in two forms that you will meet in practice. Machine learning code uses a cross-validated score through scikit-learn's SequentialFeatureSelector. Classical statistics drops the feature with the highest p-value from a regression. This lesson shows both and when each one misleads.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Packing for a trip by starting with everything you own and removing items one at a time until only the essentials remain mirrors exactly how backward elimination trims a feature set.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team starts with fifty candidate features already included in a model and wants to trim down to only the genuinely useful ones. Backward elimination removes features one at a time until only the essential ones remain.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a systematic trimming strategy like backward elimination a model could keep unnecessary features that add complexity without adding real value.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Backward elimination | Trimming a feature set by removing the least useful feature one at a time |
| Full feature set | The complete starting collection of candidate features |
| Stopping criterion | The rule deciding when to stop removing: a target count or a maximum allowed drop in score (tol) |
| p-value based elimination | The statistics version: fit a regression and drop the feature with the largest p-value above a cutoff such as 0.05 and repeat |

### 3.2 Fundamental principles

Like forward selection backward elimination is greedy. It removes whichever single feature hurts the score the least in each round and never adds a feature back.

![Starting with every feature removing the least useful feature continuing to remove the next least useful and stopping when removing starts hurting](../images/backward-elimination/1785744000851-213757430.png)

*This four-step loop is exactly the mirror image of the forward selection process covered in the previous lesson.*

### 3.3 Important components

- The full starting feature set before any removal begins.
- The evaluation step measuring performance after each potential removal.
- The stopping rule deciding when further removals start to hurt performance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with every candidate feature included in the model.
> - Try removing each remaining feature one at a time.
> - Remove whichever single feature hurts performance the least or improves it.
> - Repeat until removing any further feature would hurt performance too much.

### 4.2 Internal processing

![At each step trying to remove every remaining feature and removing whichever one hurts performance least](../images/backward-elimination/1785744002479-779552069.png)

*This is exactly the greedy decision made at every single step of the backward elimination process.*

Each round tries every remaining feature as the one to drop. With p features the first round trains p models each on p - 1 features and each with k fold cross-validation. Going from 30 features down to 5 means 30 + 29 + ... + 6 = 450 candidates x 5 folds = 2,250 training runs. Forward selection from 0 to 5 needs only 140 candidates. That is why backward elimination is slower when you want a small final set.

### 4.3 Data flow

A full feature set shrinks one feature at a time guided at each step by real model performance on the candidate removals.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson scores every possible removal with cross-validation. The next lesson covers recursive feature elimination (RFE) which is cheaper. RFE trains one model per round and drops the feature with the smallest coefficient or importance instead of scoring every removal.

![This lesson covering manual step-by-step trimming with the next lesson covering a more automated systematic version](../images/backward-elimination/1785744004195-367008051.png)

*Backward elimination sets up the core intuition for the more formalized technique covered in the next lesson.*

### 5.2 Component interaction

- Backward elimination is the mirror image of the forward selection covered in the previous lesson.
- It relies on the metrics of Modules 16 and 17 and the cross-validation of Module 18 to score each removal.
- Recursive feature elimination in the next lesson keeps the backward direction but ranks features with the model's own coefficients or importances to save time.

### 5.3 Scalability considerations

The first rounds are the most expensive because each candidate model still has almost every feature. Narrow candidates with a filter first and set n_jobs=-1.

### 5.4 Where it fits in production

Backward elimination is typically run once during development with the resulting validated feature set then used consistently in production.

---

## 6. Examples

### 6.1 Beginner example

Here is backward elimination written by hand on five breast cancer features. It stops when the best removal would cost more than 0.005 accuracy.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
selected = ["mean radius", "mean texture", "mean smoothness", "mean fractal dimension", "worst concave points"]
X = X[selected]
model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))

current = cross_val_score(model, X[selected], y, cv=5).mean()
print(f"Start with all {len(selected)}: {current:.3f}")
while len(selected) > 1:
    scores = {f: cross_val_score(model, X[[c for c in selected if c != f]], y, cv=5).mean() for f in selected}
    drop = max(scores, key=scores.get)
    if current - scores[drop] > 0.005:
        print(f"Removing {drop} would cost {current - scores[drop]:.3f}, stop.")
        break
    selected.remove(drop)
    current = scores[drop]
    print(f"Drop {drop} -> {current:.3f}")
print("Final set:", selected)
```

Output:

```text
Start with all 5: 0.947
Drop mean fractal dimension -> 0.951
Drop mean smoothness -> 0.949
Removing mean texture would cost 0.016, stop.
Final set: ['mean radius', 'mean texture', 'worst concave points']
```

Removing mean fractal dimension actually raises accuracy a little so it goes first. mean smoothness goes next at almost no cost. Removing anything else would cost 0.016 or more so the loop stops with three features. These are the same three that forward selection picked on similar features in the previous lesson.

### 6.2 Intermediate example

The statistics version fits an ordinary least squares regression with statsmodels and drops the feature with the largest p-value until every p-value is below 0.05. Here house price really depends only on area and age and distance. door_colour_code and flat_number are pure noise.

```python
import numpy as np
import pandas as pd
import statsmodels.api as sm

rng = np.random.default_rng(1)
n = 200
X = pd.DataFrame({
    "area_sqft": rng.uniform(500, 3000, n),
    "age_years": rng.uniform(0, 40, n),
    "distance_km": rng.uniform(0.5, 20, n),
    "door_colour_code": rng.integers(1, 6, n),
    "flat_number": rng.integers(1, 400, n),
})
price = 20 + 0.04 * X["area_sqft"] - 0.5 * X["age_years"] - 1.5 * X["distance_km"] + rng.normal(0, 8, n)

features = list(X.columns)
while True:
    fit = sm.OLS(price, sm.add_constant(X[features])).fit()
    p_values = fit.pvalues.drop("const")
    worst = p_values.idxmax()
    if p_values[worst] < 0.05:
        break
    print(f"Drop {worst} (p = {p_values[worst]:.3f})")
    features.remove(worst)
print("Kept:", features)
print(fit.pvalues.drop("const").map("{:.2e}".format).to_string())
```

Output:

```text
Drop door_colour_code (p = 0.480)
Kept: ['area_sqft', 'age_years', 'distance_km', 'flat_number']
area_sqft      6.58e-120
age_years       1.46e-23
distance_km     1.06e-26
flat_number     1.52e-02
```

door_colour_code is dropped. But flat_number survives with p = 0.015 even though it is random noise. At a 0.05 cutoff roughly one noise feature in twenty passes by chance. The p-values after many rounds of selection are also too optimistic. This is why many statisticians discourage p-value stepwise selection and why the cross-validated version is preferred in machine learning.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Teams that inherit a model with dozens of legacy features often run backward elimination to see which ones can go. Dropping columns that cost nothing to remove means fewer data pipelines to maintain and fewer inputs to monitor in production.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete backward elimination run on all 30 breast cancer features down to 5 with a held out test set.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.feature_selection import SequentialFeatureSelector
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score, train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)

model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
selector = SequentialFeatureSelector(model, direction="backward", n_features_to_select=5, cv=5, n_jobs=-1)
selector.fit(X_train, y_train)

chosen = X.columns[selector.get_support()].tolist()
print("Selected features:", chosen)

for name, cols in [("All 30 features", X.columns), ("Backward kept 5", chosen)]:
    cv = cross_val_score(model, X_train[cols], y_train, cv=5).mean()
    test = model.fit(X_train[cols], y_train).score(X_test[cols], y_test)
    print(f"{name}: CV accuracy {cv:.3f}, test accuracy {test:.3f}")
```

Output:

```text
Selected features: ['mean perimeter', 'concavity error', 'worst texture', 'worst concavity', 'worst concave points']
All 30 features: CV accuracy 0.974, test accuracy 0.958
Backward kept 5: CV accuracy 0.972, test accuracy 0.923
```

Backward elimination keeps a different five features from forward selection in the previous lesson and does a little worse on the test set (0.923 against 0.951). The two greedy paths ended in different places. That is normal and is why comparing both directions is useful.

### 7.2 Code explanation

- SequentialFeatureSelector with direction="backward" runs the round by round removal described in this lesson.
- Each candidate removal is scored with 5 fold cross-validation by default.
- n_features_to_select sets the final size. "auto" with a negative tol lets it stop when removals start to hurt.
- This run takes several seconds because it trains about 2,250 models.

### 7.3 Best coding practices

- Put scaling and the model in one Pipeline so each fold is scaled on its own training rows.
- Compare the result with forward selection on the same data.
- Keep a test set that the selector never sees.
- Prefer cross-validated scores over p-value elimination for prediction tasks.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing SequentialFeatureSelector with direction="backward".
- statsmodels providing OLS and Logit summaries with p-values for the classical version.
- mlxtend providing sequential backward selection with a floating variant (SBFS).

### 8.2 Frameworks

scikit-learn Pipelines can incorporate backward elimination as part of a larger automated modeling workflow.

### 8.3 Tools

Cross-validation tools covered in Module 18 are essential for evaluating each candidate removal reliably.

### 8.4 When to use each

Use backward elimination when the candidate list is modest and you suspect features help in combination. Use p-value elimination only for explanatory regression work with care. The next lesson covers Recursive Feature Elimination which keeps the backward direction but uses model coefficients or importances to decide what to drop.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Sees combined effects from the start so it can keep pairs of features that only work together.
- A natural complement to forward selection on the same data.

The XOR example from the previous lesson shows the benefit. With room for two features forward selection kept a weak hint and reached 0.628 accuracy. Backward elimination dropped the weak hint and kept both switches for 1.000 accuracy.

### 9.2 Drawbacks

- Expensive when the final set is small because the early rounds use almost every feature.
- As a greedy algorithm it can still miss the best possible combination.
- The p-value version keeps noise features by chance and gives optimistic p-values.

### 9.3 Trade-offs

Backward elimination can reveal different useful patterns than forward selection. But it trades away efficiency since it starts from the most expensive possible feature set.

### 9.4 Common mistakes

- Starting backward elimination on hundreds of features without first narrowing them.
- Trusting p-values from the final model as if no selection had happened.
- Reporting the cross-validated score from the search as the final model score.

---

## 10. Best Practices

### 10.1 Industry standards

Narrow candidate features using a filter method before applying backward elimination especially for large feature sets.

### 10.2 Optimization techniques

Use cross-validation consistently when evaluating each candidate removal during the backward search.

### 10.3 Performance recommendations

Compare results from both forward selection and backward elimination to build more confidence in a final feature set.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn's SequentialFeatureSelector supports direction="backward". Its documentation notes that forward and backward selection can pick different features.

### 11.2 statsmodels and R

statsmodels OLS summaries and the R step function are the usual tools for classical backward stepwise regression in analytics teams.

### 11.3 Statistical warnings

Frank Harrell's Regression Modeling Strategies is a widely cited critique of p-value stepwise selection. It explains why the resulting p-values and coefficients are biased.

### 11.4 Legacy model clean up

Teams that maintain long lived models use backward style checks to drop features that no longer add value and cut the cost of the pipelines that feed them.

### 11.5 Econometrics

General to specific modelling in econometrics starts from a large model and removes insignificant variables step by step which is backward elimination by another name.

### 11.6 mlxtend

mlxtend offers sequential backward selection and its floating variant which may re-add a removed feature when that helps.

### 11.7 Production architecture

Backward elimination is typically run once during model development with the resulting validated feature set then used consistently in production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply backward elimination to a real dataset and compare the result against forward selection.

### 12.2 Step-by-step implementation

1. Load a dataset with several candidate features and a target.
2. Apply SequentialFeatureSelector with direction="backward".
3. Apply SequentialFeatureSelector with direction="forward" on the same data.
4. Compare the two resulting feature sets and discuss any differences.

### 12.3 Production-ready approach

A production-ready approach documents the final backward-eliminated feature set clearly since the search itself is typically a one-time development step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is running the p-value version and then quoting the final p-values as proof. They are biased by the selection itself. Another is passing an unscaled linear model so units decide which feature goes first.

### 13.2 Debugging techniques

If backward elimination is taking too long check whether the candidate feature count was properly narrowed using a filter method first.

### 13.3 Monitoring

Periodically revisit the backward-eliminated feature set as new data or new candidate features become available.

### 13.4 Logging

Log the exact sequence of features removed and their corresponding performance impact at each step.

### 13.5 Security

Backward elimination only cares about the score. A proxy for a protected attribute that helps accuracy will survive every round so review the final list before the model makes decisions about people.

### 13.6 Cost optimization

Narrowing candidates with a filter method first significantly reduces the compute cost of a subsequent backward elimination search.

---

## 14. Summary

### 14.1 Key takeaways

- Backward elimination trims a feature set by removing the least useful feature one at a time.
- It starts from the full feature set and can keep features that only work together.
- It is slower than forward selection when the final set is small.

### 14.2 Important points to remember

- Narrow candidates with a filter method before applying backward elimination.
- Use cross-validation to evaluate each candidate removal reliably.
- Compare results against forward selection for added confidence.

### 14.3 Quick revision

Backward elimination trims a feature set down from everything by removing the least useful feature at each step. The next lesson covers Recursive Feature Elimination which ranks features by the model's coefficients or importances to make each round cheaper.

