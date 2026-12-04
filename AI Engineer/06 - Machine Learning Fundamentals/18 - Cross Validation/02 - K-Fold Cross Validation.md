# K-Fold Cross Validation

*AI Engineer › Machine Learning Fundamentals › Cross Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/k-fold-cross-validation

The previous lesson covered hold-out validation that relies on a single train-test split. K-Fold Cross Validation improves on this by rotating through many splits and averaging the results.

![Data split into K folds each used as the test set once with scores averaged across all folds](../images/k-fold-cross-validation/1785842338543-664385965.png)

*This is exactly what k-fold cross validation does: it rotates which fold is the test set giving a more reliable average score.*

---

## 1. Introduction

### 1.1 What is it?

K-Fold Cross Validation splits data into K roughly equal parts called folds and rotates through them so each fold serves as the test set exactly once.

The K scores are averaged into one estimate. That estimate describes how well your whole modelling recipe performs on unseen data. It is not the score of one particular model. After cross validation you usually train one final model on all the data with the chosen recipe.

### 1.2 Why does it exist?

A single hold-out split can be lucky or unlucky by chance. K-fold cross validation exists to average over many splits producing a more reliable estimate.

### 1.3 Why should you learn it?

K-fold cross validation is the most widely used validation technique in machine learning forming the default choice for most modeling projects.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Grading a student on five different exams and averaging the scores gives a fairer picture of their ability than grading on just one exam that might have been unusually easy or hard. K-fold cross validation applies this same idea to model evaluation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team choosing between two candidate models on a modestly sized dataset wants a reliable comparison not one that depends on a lucky test split. K-fold cross validation gives them a fairer averaged comparison.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without k-fold cross validation model comparisons on smaller datasets could be swayed by which specific rows happened to land in a single test set.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fold | One roughly equal chunk of the dataset used in the rotation |
| K | The number of folds commonly 5 or 10 |
| Cross-validation score | The average of the test scores across all K rounds |
| Out-of-fold prediction | The prediction for each row made by the fold model that did not train on it |

### 3.2 Fundamental principles

K-fold cross validation splits the data into K folds trains on K-1 of them tests on the remaining one and repeats this K times so every fold gets a turn as the test set.

![Splitting data into K equal folds rotating which fold is test each round and averaging all K test scores](../images/k-fold-cross-validation/1785751773994-716115577.png)

*This rotation and averaging is the entire mechanism behind k-fold cross validation.*

### 3.3 Important components

- The K folds equally sized chunks the data is divided into.
- The rotation ensuring every fold serves as the test set exactly once.
- The averaging step combining all K test scores into one final estimate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the dataset into K equally sized folds.
> - For each round train on K-1 folds and test on the remaining one.
> - Repeat this process K times rotating which fold is held out.
> - Average the K test scores into one final performance estimate.

### 4.2 Internal processing

Internally k-fold cross validation trains the model K separate times each time on a slightly different combination of folds.

### 4.3 Data flow

The full dataset splits into K folds. Each round K-1 folds flow into training and the remaining fold flows into testing producing one score per round.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Because every row ends up in the test set exactly once and in the training set for the other rounds the average score is much more stable than a single hold-out split.

One caution. The K training sets overlap heavily so the fold scores are not independent. The standard deviation across folds is a useful sign of instability but it understates the true uncertainty of the estimate.

![Every row being in the test set once every row being in training for other rounds and this being far more reliable than a single lucky split](../images/k-fold-cross-validation/1785751775539-247788816.png)

*This complete coverage of every row is exactly why k-fold cross validation is trusted more than a single hold-out split.*

### 5.2 Component interaction

- K-fold cross validation directly improves on hold-out validation covered in the previous lesson.
- It requires training the model K times unlike hold-out validation's single training run.
- Stratified k-fold covered next fixes a specific weakness around class balance in the folds.

### 5.3 Scalability considerations

K-fold cross validation costs roughly K times more compute than a single hold-out split since the model is trained K separate times.

### 5.4 Where it fits in production

K-fold cross validation is commonly used during model development and hyperparameter tuning before a final model is trained on the full dataset for production.

---

## 6. Examples

### 6.1 Beginner example

See exactly which rows land in which fold. Ten rows and five folds give two test rows per round.

```python
import numpy as np
from sklearn.model_selection import KFold

rows = np.arange(10)
kfold = KFold(n_splits=5, shuffle=True, random_state=0)
for i, (train_idx, test_idx) in enumerate(kfold.split(rows), start=1):
    print(f"Round {i}: test rows {test_idx}  train rows {train_idx}")
```

Output:

```text
Round 1: test rows [2 8]  train rows [0 1 3 4 5 6 7 9]
Round 2: test rows [4 9]  train rows [0 1 2 3 5 6 7 8]
Round 3: test rows [1 6]  train rows [0 2 3 4 5 7 8 9]
Round 4: test rows [3 7]  train rows [0 1 2 4 5 6 8 9]
Round 5: test rows [0 5]  train rows [1 2 3 4 6 7 8 9]
```

Every row from 0 to 9 appears in exactly one test set and in four training sets. shuffle=True mixed the order first so the folds are not just consecutive blocks.

### 6.2 Intermediate example

Compare two models with 10-fold cross validation. cross_validate can score several metrics at once and also return training scores.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import cross_validate, KFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)
kfold = KFold(n_splits=10, shuffle=True, random_state=0)

models = {
    "Logistic regression": make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000)),
    "Decision tree": DecisionTreeClassifier(random_state=0),
}
for name, model in models.items():
    res = cross_validate(model, X, y, cv=kfold, scoring=["accuracy", "roc_auc"], return_train_score=True)
    print(f"{name:20s} train acc {res['train_accuracy'].mean():.3f}  "
          f"test acc {res['test_accuracy'].mean():.3f} +/- {res['test_accuracy'].std():.3f}  "
          f"test AUC {res['test_roc_auc'].mean():.3f}")
```

Output:

```text
Logistic regression  train acc 0.988  test acc 0.979 +/- 0.020  test AUC 0.995
Decision tree        train acc 1.000  test acc 0.919 +/- 0.042  test AUC 0.917
```

The tree memorises every training fold and reaches 100 percent there. On the held out folds it drops to 91.9 percent with twice the spread of logistic regression. The fold spread and the train to test gap together tell you the tree is overfitting.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> K-fold cross validation is the default validation technique in most machine learning competitions and research papers since it gives a far more trustworthy performance estimate than a single split.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of 5-fold cross validation on the breast cancer dataset that ships with scikit-learn. Scaling sits inside a pipeline so each fold fits its own scaler on its own training rows.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import cross_val_score, KFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression

X, y = load_breast_cancer(return_X_y=True)

model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
kfold = KFold(n_splits=5, shuffle=True, random_state=42)

scores = cross_val_score(model, X, y, cv=kfold, scoring="accuracy")

print("Fold scores:", scores.round(4))
print(f"Mean accuracy: {scores.mean():.4f}")
print(f"Standard deviation: {scores.std():.4f}")
```

Output:

```text
Fold scores: [0.9737 0.9825 0.9649 0.9912 0.9735]
Mean accuracy: 0.9771
Standard deviation: 0.0090
```

### 7.2 Code explanation

- KFold with shuffle=True defines five rotating folds in a reproducible random order.
- make_pipeline makes sure the scaler is refit inside every fold so no test fold statistics leak into training.
- cross_val_score trains and evaluates the pipeline five times and returns each fold score.
- If you pass cv=5 instead of a KFold object scikit-learn uses StratifiedKFold for classifiers and plain KFold for regressors. Passing KFold explicitly as here gives plain k-fold.

### 7.3 Best coding practices

- Set shuffle=True unless data order must be preserved as in time series problems.
- Put every preprocessing step inside a Pipeline so it is fitted per fold.
- Report both the average score and its spread across folds and not the average alone.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing KFold and cross_val_score as standard tools.
- XGBoost and LightGBM both supporting built-in cross validation utilities.

### 8.2 Frameworks

Most machine learning frameworks include k-fold cross validation as a standard built-in evaluation tool.

### 8.3 Tools

AutoML tools commonly use k-fold cross validation internally to compare many candidate models fairly.

### 8.4 When to use each

Use k-fold cross validation for most small to medium-sized datasets. Use hold-out validation for very large datasets where speed matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a far more reliable performance estimate than a single hold-out split.
- Uses every row in the dataset for both training and testing at some point.

### 9.2 Drawbacks

- Costs roughly K times more compute than a single train-test split.
- Does not automatically preserve class balance across folds for imbalanced data.

### 9.3 Trade-offs

K-fold cross validation gives a much more reliable estimate. But it trades away the speed advantage that a single hold-out split provides.

### 9.4 Common mistakes

- Forgetting to shuffle the data before creating folds especially for sorted datasets.
- Using plain k-fold on severely imbalanced data instead of stratified k-fold covered next.

---

## 10. Best Practices

### 10.1 Industry standards

Use 5 or 10 folds as a common default. Ron Kohavi's 1995 study of accuracy estimation recommended stratified 10-fold cross validation for model selection and that advice is still widely followed.

### 10.2 Optimization techniques

Use stratified k-fold covered next whenever the target class is imbalanced.

### 10.3 Performance recommendations

Report both the mean and standard deviation of fold scores since a large spread signals an unstable model.

---

## 11. Real Company Usage

### 11.1 The Kohavi study

Ron Kohavi's 1995 IJCAI paper A Study of Cross-Validation and Bootstrap for Accuracy Estimation and Model Selection compared these methods on real datasets and recommended stratified 10-fold cross validation.

### 11.2 scikit-learn defaults

Since scikit-learn 0.22 cross_val_score and GridSearchCV use 5 folds when you do not pass cv. That default shapes how a huge number of projects validate models.

### 11.3 Kaggle stacking

Top Kaggle solutions commonly train first level models with k-fold and keep their out-of-fold predictions. A second level model is then trained on those predictions without leaking any row's own label.

### 11.4 Gradient boosting libraries

XGBoost provides xgb.cv and LightGBM provides lgb.cv. Both run k-fold cross validation while training and report the metric for each boosting round.

### 11.5 Textbook guidance

The Elements of Statistical Learning by Hastie and Tibshirani and Friedman recommends five or ten fold cross validation as a good compromise between bias and variance of the estimate.

### 11.6 AutoML tools

H2O AutoML uses 5-fold cross validation by default to compare and stack the models it trains.

### 11.7 Production architecture

Model development pipelines commonly use k-fold cross validation as the default validation step before final training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run k-fold cross validation on a classification model and compare its average score against a single hold-out split.

### 12.2 Step-by-step implementation

1. Load a classification dataset.
2. Evaluate a model using a single hold-out split.
3. Evaluate the same model using 5-fold cross validation.
4. Compare the reliability of both estimates.

### 12.3 Production-ready approach

A production-ready approach uses k-fold cross validation during model development then trains a final model on the full dataset for deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is performing feature engineering on the full dataset before splitting into folds which leaks information across folds. Another is having several rows from the same customer or patient. Plain k-fold can put the same person in training and test folds. Use GroupKFold so each person stays in one fold.

### 13.2 Debugging techniques

If fold scores vary widely that instability often signals either a small dataset or an unstable overly complex model.

### 13.3 Monitoring

Track cross-validation scores across model versions to catch regressions before deploying a new model.

### 13.4 Logging

Log all individual fold scores not just the average so instability is easy to spot later.

### 13.5 Security

Cross validation creates K extra models. Some of them such as k nearest neighbours store raw training rows inside the saved model. Do not keep fold models around after evaluation when the data is personal.

### 13.6 Cost optimization

Reduce the number of folds or use hold-out validation instead when compute budget is tight and the dataset is already large.

---

## 14. Summary

### 14.1 Key takeaways

- K-fold cross validation rotates through K splits using every row for both training and testing.
- It gives a far more reliable estimate than a single hold-out split.
- It costs roughly K times more compute than a single split.

### 14.2 Important points to remember

- Shuffle data before creating folds unless order matters.
- Report both the mean and spread of fold scores.
- Use stratified k-fold for imbalanced classification problems.

### 14.3 Quick revision

K-fold cross validation rotates through multiple splits and averages the results giving a much more reliable performance estimate than a single hold-out split. The next lesson covers stratified k-fold that preserves class balance exactly across every fold.

