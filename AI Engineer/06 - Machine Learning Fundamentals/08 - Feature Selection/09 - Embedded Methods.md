# Embedded Methods

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/embedded-methods

The previous lesson covered RFE which retrains a model many times. This lesson introduces embedded methods where feature selection happens as part of training the model itself.

![Feature selection happening as a built in part of model training itself](../images/embedded-methods/1785841776283-209851713.png)

*This is exactly what embedded methods do: feature selection happens naturally as part of training not as a separate step.*

---

## 1. Introduction

### 1.1 What is it?

Embedded methods select features as a side effect of training. Some models push the weights of unhelpful features to exactly zero during training (L1 regularisation as in Lasso). Others produce an importance score for every feature (decision trees and forests and gradient boosting). You train once and then keep the features the model itself found useful.

### 1.2 Why does it exist?

Wrapper methods train many models which is slow. Filter methods train none and so ignore how the model uses features. Embedded methods train one model (plus some tuning of its regularisation strength) and still use the model's own view of which features matter.

### 1.3 Why should you learn it?

In real projects embedded selection is often the default because it comes almost free with training. You will use it constantly through Lasso and tree importances in the next two lessons and through scikit-learn's SelectFromModel.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student preparing for an exam with a fixed number of hours naturally spends almost no time on chapters that never come in the paper. Nobody runs a separate planning exercise. The time budget forces the choice. L1 regularisation works the same way: a fixed penalty budget pushes the weights of useless features to zero during normal training.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants feature selection and model training to happen together efficiently without the expense of testing dozens of separate feature subsets. Embedded methods provide exactly this efficiency.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without embedded methods teams would be forced to choose between the speed of filter methods and the accuracy of the much more expensive wrapper methods.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedded method | Feature selection built into the model training process |
| Regularisation | A penalty added to the training loss that discourages large weights |
| L1 penalty | Penalty on the sum of absolute weights. It can push weights to exactly zero which removes features |
| L2 penalty | Penalty on the sum of squared weights. It shrinks weights but almost never to exactly zero so it does not select features |
| Built-in importance | Scores such as feature_importances_ that tree models produce during training |
| SelectFromModel | scikit-learn transformer that keeps features whose coefficient or importance is above a threshold |

### 3.2 Fundamental principles

Embedded methods rely on models that either set unhelpful weights to zero or produce an importance score as part of normal training. Selection is then just a threshold on those numbers.

![Training the model just once with feature selection happening automatically during training requiring no repeated retraining](../images/embedded-methods/1785744159566-982384298.png)

*This single-pass efficiency is exactly what separates embedded methods from the repeated retraining required by wrapper methods.*

### 3.3 Important components

- Lasso and L1 regularised logistic regression covered in the next lesson which set weak features' weights to exactly zero.
- Tree based importances covered later in this module which score every feature during training.
- The regularisation strength (alpha in Lasso and C in LogisticRegression where smaller C means a stronger penalty) which controls how many features survive.
- A threshold in SelectFromModel. The default is the mean importance or 1e-5 for L1 models.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose an algorithm that supports embedded selection such as an L1 model or a tree ensemble.
> - Train it once on the candidate features (tuning the regularisation strength with cross-validation if needed).
> - Read coef_ or feature_importances_ from the trained model.
> - Keep the features above a threshold with SelectFromModel and retrain the final model on them.

### 4.2 Internal processing

![Filter methods needing no model and being very fast wrapper methods needing many models and being slow but precise and embedded methods needing one model with balanced speed](../images/embedded-methods/1785744161072-288255772.png)

*This comparison across all three families gives a clear picture of where embedded methods fit within the full feature selection toolkit.*

Embedded methods sit in the middle. Filters need no model and are fastest. Wrappers need many models and are slowest. Embedded methods need one model per setting of the regularisation strength. In practice you also tune that strength with cross-validation so the true cost is a handful of fits rather than hundreds.

### 4.3 Data flow

A single training run produces both a trained model and a built-in signal for which features actually mattered combining selection and training into one efficient step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the general embedded method idea. The next lesson covers one specific very popular embedded technique called Lasso.

![This lesson covering the general embedded method idea with the next lesson covering one specific popular embedded technique](../images/embedded-methods/1785744162451-123652658.png)

*Embedded methods is the general concept. The next two lessons cover specific concrete implementations.*

### 5.2 Component interaction

- Embedded methods sit between the filter and wrapper methods covered earlier in this module.
- Lasso in the next lesson connects to the regularised regression of Module 10 (lasso-regression and ridge-regression).
- Tree-based selection later in this module connects to the tree models of Module 11 and the ensembles of Module 15.

### 5.3 Scalability considerations

Embedded methods scale much better than wrappers. An L1 model or a forest on hundreds of thousands of rows and thousands of features trains in seconds to minutes on a laptop.

### 5.4 Where it fits in production

Embedded methods fit naturally into a normal production training pipeline since feature selection happens as part of the same training step already required.

---

## 6. Examples

### 6.1 Beginner example

Train one random forest on a small credit dataset and read its importances. Two features really drive default. Two are pure noise. The forest is used as a black box here and Module 11 explains how it works.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier

rng = np.random.default_rng(0)
n = 1000
X = pd.DataFrame({
    "late_payments": rng.integers(0, 5, n),
    "credit_utilisation": rng.uniform(0, 1, n),
    "noise_a": rng.normal(size=n),
    "noise_b": rng.normal(size=n),
})
risk = 0.6 * X["late_payments"] + 3 * X["credit_utilisation"] - 3
y = (rng.random(n) < 1 / (1 + np.exp(-risk))).astype(int)

model = RandomForestClassifier(n_estimators=200, min_samples_leaf=20, random_state=0).fit(X, y)
importances = pd.Series(model.feature_importances_, index=X.columns)
print(importances.sort_values(ascending=False).round(3))
```

Output:

```text
credit_utilisation    0.488
late_payments         0.327
noise_b               0.098
noise_a               0.087
dtype: float64
```

The two real drivers get about 80% of the importance between them. The noise columns still get about 0.09 each. Tree importances are never exactly zero so you always need a threshold such as the mean or median importance to turn them into a selection.

### 6.2 Intermediate example

L1 regularised logistic regression sets some coefficients to exactly zero. The smaller C is the stronger the penalty and the fewer features survive.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.feature_selection import SelectFromModel
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)
scaler = StandardScaler().fit(X_train)
X_train_s = scaler.transform(X_train)

for C in [0.01, 0.05, 0.1, 1.0]:
    l1 = LogisticRegression(l1_ratio=1.0, solver="liblinear", C=C, random_state=0).fit(X_train_s, y_train)
    kept = SelectFromModel(l1, prefit=True, threshold=1e-5).get_support().sum()
    print(f"C = {C:<4}: {kept:2d} of 30 coefficients are non zero")
```

Output:

```text
C = 0.01:  2 of 30 coefficients are non zero
C = 0.05:  5 of 30 coefficients are non zero
C = 0.1 :  7 of 30 coefficients are non zero
C = 1.0 : 14 of 30 coefficients are non zero
```

With C = 0.01 only 2 features survive. With C = 1.0 about half do. Choosing C with cross-validation is how you choose the number of features in this method. scikit-learn 1.8 and later selects the L1 penalty with l1_ratio=1.0. The older penalty="l1" still runs but is deprecated.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Gradient boosted tree models on tabular data such as fraud or credit risk come with built-in importance scores. Teams commonly drop features with near zero gain importance after a first training run which shrinks the data pipeline without a separate selection stage.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete embedded selection Pipeline. A random forest picks the top half of features by importance and a logistic regression is trained on them. Both versions are scored with 5 fold cross-validation.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_selection import SelectFromModel
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)

selector = SelectFromModel(RandomForestClassifier(n_estimators=200, random_state=0), threshold="median")
pipe = make_pipeline(StandardScaler(), selector, LogisticRegression(max_iter=1000))
baseline = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))

print(f"All 30 features: CV accuracy {cross_val_score(baseline, X, y, cv=5).mean():.3f}")
print(f"Embedded top 15: CV accuracy {cross_val_score(pipe, X, y, cv=5).mean():.3f}")

pipe.fit(X, y)
kept = X.columns[pipe.named_steps["selectfrommodel"].get_support()]
print("Kept", len(kept), "features, for example:", kept[:4].tolist())
```

Output:

```text
All 30 features: CV accuracy 0.981
Embedded top 15: CV accuracy 0.965
Kept 15 features, for example: ['mean radius', 'mean perimeter', 'mean area', 'mean concavity']
```

Keeping half the features costs about 1.6 points of accuracy here. That is a real trade off and not a free win. Embedded selection reduces features cheaply but you should always measure what it costs.

### 7.2 Code explanation

- SelectFromModel trains the random forest on each training fold and keeps features with importance above the median.
- Because it sits inside the Pipeline the selection is redone in every fold so test folds never influence it.
- The final logistic regression only sees the kept features.

### 7.3 Best coding practices

- Scale features before L1 models so the penalty treats them fairly.
- Tune the regularisation strength or threshold with cross-validation.
- Compare against the full feature set to see the real cost of selection.
- Use the same model family for selection that you will deploy when you can.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing Lasso and LogisticRegression with an L1 penalty and tree ensembles and SelectFromModel.
- XGBoost and LightGBM providing gain and split based importances for gradient boosted trees.

### 8.2 Frameworks

SelectFromModel works inside a scikit-learn Pipeline. It accepts any estimator with coef_ or feature_importances_ and a threshold such as "mean" or "median" or a number.

### 8.3 Tools

Permutation importance and SHAP from the Explainable AI module (Module 22) give model agnostic checks on whether the embedded ranking makes sense.

### 8.4 When to use each

Use L1 models when a linear model suits the problem and tree importances when you use tree models. The next lesson covers Lasso in detail.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Much faster than wrapper methods requiring only a single training run.
- Often more accurate than filter methods since it directly uses the model itself.

### 9.2 Drawbacks

- Only works with algorithms that produce coefficients or importances.
- Importances are specific to the model that produced them and may not suit a different model.
- Tree importances are biased toward features with many unique values and split credit among correlated features.
- L1 picks one feature from a group of correlated features somewhat arbitrarily.

### 9.3 Trade-offs

Embedded methods offer a strong balance of speed and accuracy. But they trade away the algorithm-agnostic flexibility that filter methods provide.

### 9.4 Common mistakes

- Assuming feature importance from one algorithm will transfer to a completely different one.
- Using L1 on unscaled features so the penalty hits small unit features harder.
- Treating any non zero tree importance as proof that a feature is useful.

---

## 10. Best Practices

### 10.1 Industry standards

Use embedded methods as a strong efficient default when your chosen algorithm supports them.

### 10.2 Optimization techniques

Validate selected features using cross-validation before finalizing a production feature set.

### 10.3 Performance recommendations

Choose an embedded method that matches the same algorithm family you actually plan to use in production.

---

## 11. Real Company Usage

### 11.1 Lasso paper

Robert Tibshirani introduced the Lasso in 1996. Its ability to set coefficients to exactly zero is the classic example of embedded selection.

### 11.2 scikit-learn

scikit-learn's SelectFromModel documentation shows embedded selection with L1 based models and tree based models as two of its main approaches.

### 11.3 Gradient boosting libraries

XGBoost and LightGBM report feature importance by gain or split count after training. Pruning near zero importance features is common in tabular projects.

### 11.4 Elastic Net

Elastic Net by Zou and Hastie in 2005 mixes L1 and L2 penalties so that groups of correlated features are kept or dropped together. It is widely used for genomics data.

### 11.5 Credit risk

Credit risk teams often fit L1 regularised logistic regression on hundreds of candidate variables to get a sparse model that is easier to explain and monitor.

### 11.6 Text classification

L1 regularised linear models on bag of words features keep only a small vocabulary of useful words which makes large text models smaller and faster.

### 11.7 Production architecture

Production pipelines commonly favor embedded methods since they add feature selection with minimal extra cost on top of normal model training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply an embedded feature selection technique to a real dataset using a tree-based model.

### 12.2 Step-by-step implementation

1. Load a dataset with several candidate features and a target.
2. Train a tree-based model on the full feature set.
3. Extract and rank the built-in feature importances.
4. Keep only the top-ranked features and retrain to confirm performance holds.

### 12.3 Production-ready approach

A production-ready approach uses SelectFromModel or an equivalent tool to apply embedded selection consistently within a single automated Pipeline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fitting an L1 model on unscaled features. A feature measured in rupees and one measured in lakhs get very different penalties for the same information.

### 13.2 Debugging techniques

If selected features do not transfer well to a different model verify whether the embedded method used was specific to the original algorithm.

### 13.3 Monitoring

Periodically retrain and re-check feature importance since embedded selection results can shift as new data arrives.

### 13.4 Logging

Log the exact feature importance scores and selection cutoff used for each model version.

### 13.5 Security

Embedded selection keeps whatever helps the score. Check the kept features for proxies of protected attributes before the model makes decisions about people.

### 13.6 Cost optimization

Embedded methods add feature selection essentially for free since they piggyback on a training run that would already happen anyway.

---

## 14. Summary

### 14.1 Key takeaways

- Embedded methods select features as part of training a model.
- L1 models set weak weights to exactly zero and tree models give importance scores.
- SelectFromModel turns coefficients or importances into a selection.

### 14.2 Important points to remember

- Tune the regularisation strength or threshold with cross-validation.
- Scale features before L1 models.
- Measure the accuracy cost of selection against the full feature set.

### 14.3 Quick revision

Embedded methods perform feature selection automatically during a single model training run balancing speed and accuracy. The next lesson covers Lasso a specific widely used embedded technique.

