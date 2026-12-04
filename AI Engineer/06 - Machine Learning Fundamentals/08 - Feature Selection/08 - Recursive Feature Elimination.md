# Recursive Feature Elimination

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/recursive-feature-elimination

The previous lesson covered backward elimination which scores every possible removal with cross-validation. This lesson covers recursive feature elimination (RFE) which also works backward but uses the model's own coefficients or importances to decide what to drop. That makes each round much cheaper.

![All features with the least important one repeatedly removed leaving a small strong feature set](../images/recursive-feature-elimination/1785841774804-703934835.png)

*This is exactly what recursive feature elimination does: it repeatedly strips away the weakest feature until a strong compact set remains.*

---

## 1. Introduction

### 1.1 What is it?

Recursive Feature Elimination or RFE trains a model on the current features and ranks them by the model's coefficients (absolute value) or feature importances. It removes the lowest ranked feature (or several at once through the step setting) and repeats until the target number of features remains.

### 1.2 Why does it exist?

Backward elimination with cross-validation trains a model for every candidate removal in every round. RFE trains only one model per round and reads the ranking from it. Going from 30 features to 5 takes 25 fits with RFE against about 2,250 with cross-validated backward elimination.

### 1.3 Why should you learn it?

RFE is the most widely used wrapper style selector in scikit-learn. Its cross-validated version RFECV also tells you how many features to keep which is a question every feature selection project has to answer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A sports coach repeatedly cuts the weakest-performing player from the roster after every evaluation round reassessing the remaining team each time. RFE applies this same repeated ranking-and-cutting process to features.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a systematic repeatable way to trim fifty features down to the ten most important ones for a production model. RFE provides exactly that repeatable well-defined process.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without RFE you would either score every removal (slow) or drop features based on a single model's importances once (fast but crude because importances change when correlated features leave). RFE sits in between: it refits after each removal so the ranking stays up to date.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| RFE | Recursive Feature Elimination: repeatedly fit and rank and remove features |
| Feature importance | A score from the fitted model: absolute coef_ for linear models or feature_importances_ for tree models |
| step | How many features to remove per round. An integer or a fraction such as 0.1 for 10% per round |
| n_features_to_select | The final number of features. Defaults to half of the features if not set |
| ranking_ | Rank 1 for kept features. Higher numbers were removed earlier |
| RFECV | RFE inside cross-validation that scores every feature count and picks the best one |

### 3.2 Fundamental principles

RFE needs a model that exposes coef_ or feature_importances_. For linear models the coefficients are only comparable when features are on the same scale so standardise them first.

Why refit after every removal? When two features are correlated they share the credit. Remove one and the other's coefficient or importance usually jumps. Ranking once and cutting the bottom half would miss that shift.

![Training a model and ranking every feature removing the lowest ranked feature retraining and re-ranking and repeating until the target count is reached](../images/recursive-feature-elimination/1785744076535-149917970.png)

*This is exactly the repeated cycle that makes RFE both systematic and effective.*

### 3.3 Important components

- The underlying model that must support some form of feature importance.
- The ranking step ordering features from most to least important.
- The target feature count deciding when the process stops.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model on the current set of features.
> - Rank every feature by its importance score.
> - Remove the single lowest-ranked feature.
> - Repeat until the target number of features remains.

### 4.2 Internal processing

![Model coefficients and tree-based importance scores as sources of feature importance for RFE](../images/recursive-feature-elimination/1785744077969-808649828.png)

*These are the two most common ways RFE actually determines which feature is least important at each step.*

For linear and logistic regression RFE uses the absolute size of each coefficient. A coefficient depends on the feature's units so salary in rupees gets a tiny coefficient even if it matters a lot. Always scale features before RFE with a linear model. Tree models give feature_importances_ which do not depend on units.

### 4.3 Data flow

A full feature set is repeatedly retrained ranked and trimmed by one feature at a time until only the target number of top features remains.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson closes out wrapper methods that rely on repeated model retraining. The next lesson introduces embedded methods a faster middle ground between filter and wrapper approaches.

![This lesson covering wrapper methods with repeated retraining with the next lesson covering a faster middle ground approach](../images/recursive-feature-elimination/1785744079323-609849985.png)

*RFE is the last wrapper method covered in this module. The next lesson introduces a genuinely different family of techniques.*

### 5.2 Component interaction

- RFE keeps the backward direction of the previous lesson but ranks with the model instead of scoring every removal.
- With tree models it uses the same feature importances you will study in the tree-based selection lesson later in this module.
- Embedded methods in the next lesson go one step further and select features in a single training run.

### 5.3 Scalability considerations

RFE trains about (p - k) / step models. Using step=0.1 or a larger integer on wide data cuts the number of rounds sharply. RFECV multiplies this by the number of folds.

### 5.4 Where it fits in production

RFE is typically run once during development with the resulting validated feature set then used consistently in production.

---

## 6. Examples

### 6.1 Beginner example

This example shows the most common RFE trap. Spending depends strongly on salary but salary is stored in rupees so its coefficient is tiny. We ask RFE to keep 2 of 3 features with and without scaling.

```python
import numpy as np
import pandas as pd
from sklearn.feature_selection import RFE
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(0)
n = 500
X = pd.DataFrame({
    "salary_rupees": rng.normal(60000, 15000, n),
    "credit_cards": rng.integers(0, 5, n).astype(float),
    "age_years": rng.normal(35, 8, n),
})
spend = 0.002 * X["salary_rupees"] + 8 * X["credit_cards"] + 0.1 * X["age_years"] + rng.normal(0, 5, n)

raw = RFE(LinearRegression(), n_features_to_select=2).fit(X, spend)
print("Raw units    ranking:", dict(zip(X.columns, raw.ranking_.tolist())))

scaled = RFE(LinearRegression(), n_features_to_select=2).fit(StandardScaler().fit_transform(X), spend)
print("Standardised ranking:", dict(zip(X.columns, scaled.ranking_.tolist())))
```

Output:

```text
Raw units    ranking: {'salary_rupees': 2, 'credit_cards': 1, 'age_years': 1}
Standardised ranking: {'salary_rupees': 1, 'credit_cards': 1, 'age_years': 2}
```

In raw units RFE removes salary first (rank 2) because 0.002 per rupee looks small. After standardising salary has a large coefficient and RFE correctly removes age instead.

### 6.2 Intermediate example

RFECV runs RFE inside cross-validation and scores every feature count. Here the scaler and model are wrapped in a Pipeline and importance_getter tells RFECV where to find the coefficients.

```python
import numpy as np
from sklearn.datasets import load_breast_cancer
from sklearn.feature_selection import RFECV
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import StratifiedKFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))

rfecv = RFECV(model, step=1, cv=StratifiedKFold(5), scoring="accuracy", n_jobs=-1,
              importance_getter="named_steps.logisticregression.coef_")
rfecv.fit(X, y)

scores = rfecv.cv_results_["mean_test_score"]
for k in [1, 3, 5, 10, 15, 20, 30]:
    print(f"{k:2d} features: CV accuracy {scores[k - 1]:.3f}")
print("RFECV chose", rfecv.n_features_, "features")
smallest_close = int(np.argmax(scores >= scores.max() - 0.01)) + 1
print("Smallest count within 0.01 of the best:", smallest_close)
```

Output:

```text
 1 features: CV accuracy 0.919
 3 features: CV accuracy 0.947
 5 features: CV accuracy 0.960
10 features: CV accuracy 0.968
15 features: CV accuracy 0.972
20 features: CV accuracy 0.972
30 features: CV accuracy 0.981
RFECV chose 30 features
Smallest count within 0.01 of the best: 15
```

Accuracy climbs fast up to about 10 features and then flattens. RFECV picks the single best count which is all 30. But 15 features are within one percentage point of the best. If a simpler model matters choose the smallest count close to the best score instead of the absolute maximum.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> RFE with a linear support vector machine was introduced by Guyon and colleagues in 2002 to select genes for cancer classification from thousands of expression measurements. Gene selection remains one of the best known uses of RFE.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete RFE run inside a Pipeline on the breast cancer dataset. Scaling happens first then RFE keeps 5 features and a final logistic regression is trained on them.

```python
import pandas as pd
from sklearn.datasets import load_breast_cancer
from sklearn.feature_selection import RFE
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)

pipe = make_pipeline(
    StandardScaler(),
    RFE(LogisticRegression(max_iter=1000), n_features_to_select=5, step=1),
    LogisticRegression(max_iter=1000),
)
pipe.fit(X_train, y_train)

rfe = pipe.named_steps["rfe"]
print("Selected features:", X.columns[rfe.support_].tolist())
ranking = pd.Series(rfe.ranking_, index=X.columns).sort_values()
print("Ranked 2 to 4 (removed last):", ranking.index[5:8].tolist())
print("Removed first:", ranking.index[-1])
print(f"Test accuracy with 5 features: {pipe.score(X_test, y_test):.3f}")
```

Output:

```text
Selected features: ['mean concave points', 'worst radius', 'worst texture', 'worst area', 'worst concave points']
Ranked 2 to 4 (removed last): ['worst perimeter', 'radius error', 'worst concavity']
Removed first: concavity error
Test accuracy with 5 features: 0.937
```

RFE keeps four size and concave point features plus worst texture. ranking_ also tells you which features came closest to surviving and which went first. With only 5 of 30 features the test accuracy is 0.937 against 0.958 with all features from the earlier lessons.

### 7.2 Code explanation

- Inside the Pipeline RFE is refit on each training set so test rows never influence the selection.
- support_ marks the kept features. ranking_ gives 1 to kept features and larger numbers to features removed earlier.
- step=1 removes one feature per round. A larger step is faster but coarser.

### 7.3 Best coding practices

- Scale features before RFE when the model is linear.
- Use RFECV or your own CV loop to choose the number of features.
- Prefer the smallest feature count whose score is close to the best when simplicity matters.
- Use importance_getter when the model sits inside a Pipeline.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing RFE and RFECV.
- Tree libraries such as XGBoost and LightGBM whose scikit-learn style models expose feature_importances_ and so work with RFE.

### 8.2 Frameworks

scikit-learn Pipelines can incorporate RFE as part of a larger automated modeling workflow.

### 8.3 Tools

RFECV takes a cv argument such as StratifiedKFold from Module 18 and stores the score for each feature count in cv_results_.

### 8.4 When to use each

Use RFE when your model gives meaningful coefficients or importances and you want a fast backward search. The next lesson covers Embedded Methods which select features during a single training run.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Systematic well-supported and widely used across the machine learning community.
- Directly integrates with cross-validation for automatic feature count selection.

### 9.2 Drawbacks

- Retrains a model every round which is costly for very wide data unless step is large.
- Only as good as the model's importance scores. Unscaled coefficients or biased tree importances give a bad ranking.
- Correlated features can swap ranks between runs.

### 9.3 Trade-offs

RFE offers a clean systematic implementation of backward elimination. But it trades away speed since it repeatedly retrains a model throughout the entire process.

### 9.4 Common mistakes

- Using RFE with an unscaled linear model.
- Choosing n_features_to_select arbitrarily instead of checking scores with RFECV.
- Running RFE on the full dataset before splitting off a test set.

---

## 10. Best Practices

### 10.1 Industry standards

Use RFECV or a cross-validated score curve to choose the number of features and put RFE inside a Pipeline.

### 10.2 Optimization techniques

Narrow candidate features using a filter method before applying RFE to reduce its computational cost.

### 10.3 Performance recommendations

Choose an underlying model whose feature importance scores are already trusted and well understood for your specific problem.

---

## 11. Real Company Usage

### 11.1 Original research

Guyon and colleagues introduced SVM-RFE in 2002 in the paper Gene Selection for Cancer Classification using Support Vector Machines. It is one of the most cited feature selection papers.

### 11.2 scikit-learn

scikit-learn provides RFE and RFECV. Its examples include RFE on digit images and RFECV plotting accuracy against the number of features.

### 11.3 caret in R

The R caret package offers recursive feature elimination with resampling through its rfe function which follows the same idea as RFECV.

### 11.4 Bioinformatics

Gene expression and biomarker studies use RFE to reduce thousands of measurements to a short panel that can be tested cheaply.

### 11.5 Kaggle practice

RFE and RFECV with gradient boosting models are common in public Kaggle notebooks for tabular competitions as a way to prune weak features.

### 11.6 Healthcare models

Clinical prediction studies often report RFE with cross-validation as the step that chose their final small set of predictors.

### 11.7 Production architecture

RFE is typically run once during model development with the resulting validated feature set then used consistently in production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply RFE to a real dataset and use RFECV to automatically validate the best feature count.

### 12.2 Step-by-step implementation

1. Load a dataset with several candidate features and a target.
2. Apply RFE with a manually chosen target feature count.
3. Apply RFECV to let cross-validation choose the count automatically.
4. Compare the two resulting feature sets.

### 12.3 Production-ready approach

A production-ready approach documents the final RFE-selected feature set clearly since the search itself is typically a one-time development step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is running RFE on unscaled data with a linear model. The ranking then reflects units rather than usefulness as the salary example shows.

### 13.2 Debugging techniques

If the ranking looks odd check feature scales and look for groups of correlated features. Run RFE with a few random seeds or folds and see which features are stable.

### 13.3 Monitoring

Periodically revisit the RFE-selected feature set as new data or new candidate features become available.

### 13.4 Logging

Log the exact feature ranking and elimination order produced by RFE for easier debugging later.

### 13.5 Security

RFE keeps whatever helps the model most. Check the final list for proxies of protected attributes such as location codes before the model makes decisions about people.

### 13.6 Cost optimization

Narrowing candidates with a filter method first significantly reduces the compute cost of a subsequent RFE search.

---

## 14. Summary

### 14.1 Key takeaways

- RFE repeatedly fits a model and removes the lowest ranked features until a target count remains.
- It ranks with coef_ or feature_importances_ so it is much cheaper than scoring every removal.
- Linear models need scaled features for a fair ranking.

### 14.2 Important points to remember

- Use RFECV to choose the feature count.
- Put scaling and RFE inside a Pipeline.
- Use step to speed up RFE on wide data.

### 14.3 Quick revision

Recursive Feature Elimination repeatedly fits a model and drops the weakest features by coefficient or importance until a target count remains. The next lesson covers Embedded Methods which select features within a single training run.

