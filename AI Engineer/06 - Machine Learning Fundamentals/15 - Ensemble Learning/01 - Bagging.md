# Bagging

*AI Engineer › Machine Learning Fundamentals › Ensemble Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/bagging

The previous module covered anomaly detection. This module looks at ensemble learning which combines several models into one stronger model. You have already used ensembles such as Random Forest and Gradient Boosting. This module explains the general ideas behind them starting with Bagging.

![Several models trained in parallel on random bootstrap samples their results averaged together](../images/bagging/1785842175186-815123457.png)

*This is exactly what bagging does: it trains many models on random samples of the data in parallel and combines their results.*

---

## 1. Introduction

### 1.1 What is it?

Bagging is short for Bootstrap Aggregating. It trains many copies of the same model type on different bootstrap samples of the training data and then combines their predictions by averaging for regression or by voting for classification. Leo Breiman introduced it in the paper Bagging Predictors in 1996.

A bootstrap sample is drawn with replacement and has the same size as the original data. Some rows appear two or three times and others not at all. On average a bootstrap sample contains about 63.2 percent of the distinct rows because the chance that a given row is never picked in n draws is (1 − 1/n)^n which approaches 1/e ≈ 0.368. The rows left out of a model's sample are called its out of bag rows.

### 1.2 Why does it exist?

Some models are unstable. A deep decision tree can change shape completely when a few training rows change. That instability is high variance. Averaging many such models trained on slightly different data cancels much of the variance while keeping the low bias of each model.

### 1.3 Why should you learn it?

Bagging is the core idea behind Random Forest which you met in Modules 10 and 11. Understanding it on its own explains when an ensemble helps and when it does not and it gives you out of bag evaluation for free.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> At a livestock fair in Plymouth about 800 visitors guessed the weight of an ox. Individual guesses were far off in both directions but the middle guess landed within about 1 percent of the true weight. Francis Galton reported this in Nature in 1907. Bagging does the same with models: each one is noisy but their errors partly cancel when averaged.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lender's credit model built from a single decision tree gives a different answer for the same applicant every time it is retrained on a new month of data. Bagging trains many trees on resampled data and averages them so the score for an applicant stays far more stable across retrains.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without bagging teams would have to choose between flexible models that overfit and stable models that underfit. Bagging lets them keep a flexible model and remove much of its instability.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bootstrap sample | A sample of n rows drawn with replacement from n training rows |
| Base estimator | The model type that is trained many times such as a decision tree |
| Aggregation | Averaging predictions for regression or voting or averaging probabilities for classification |
| Out of bag (OOB) rows | Rows not drawn for a given model which can be used to test that model |
| Variance | How much a model's predictions change when it is trained on a different sample of data |

### 3.2 Fundamental principles

Bagging trains each model on its own bootstrap sample so the models differ a little. Their errors are only partly correlated so averaging reduces the variance of the final prediction without changing the bias much.

For B models that each have variance σ² and pairwise correlation ρ the variance of their average is ρσ² + (1 − ρ)σ² / B. More models shrink the second term but the first term stays. This is why Random Forest also picks a random subset of features at each split. It lowers ρ which bagging alone cannot do.

![Training several models on random data subsets each model learning slightly differently and combining their predictions together](../images/bagging/1785749561773-241254866.png)

*This is the exact same underlying idea already seen in Random Forest generalized here to any base model.*

### 3.3 Important components

- Bootstrap sampling which creates a different training set for each model.
- A base estimator with low bias and high variance such as a deep decision tree.
- Aggregation by averaging or voting.
- Out of bag rows which give a built in validation score.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Draw B bootstrap samples from the training data.
> - Train one copy of the base model on each sample. These can run in parallel.
> - For a new row collect the prediction of every model.
> - Average the predictions for regression or take a vote or average the probabilities for classification.
> - Optionally score each training row using only the models that did not see it to get the OOB score.

### 4.2 Internal processing

![Bagging as the general technique and Random Forest as bagging applied specifically to decision trees a specific famous example](../images/bagging/1785749563269-688291754.png)

*This connection is exactly why Random Forest covered in Modules 10 and 11 is best understood as a specific well-known application of the more general Bagging idea.*

### 4.3 Data flow

Training data is resampled B times and each sample trains an independent model. At prediction time a row passes through all B models and their outputs are combined into one answer.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers independent models trained in parallel. The next lesson covers Boosting which trains models one after another with each one focusing on the errors of the previous ones.

![This lesson covering independent models trained in parallel with the next lesson covering models trained one after another](../images/bagging/1785749564813-271496628.png)

*Having formalized the parallel ensemble idea the next lesson formalizes the sequential one already seen in Gradient Boosting.*

### 5.2 Component interaction

- Random Forest from Modules 10 and 11 is bagging of decision trees plus a random subset of features at each split.
- Bagging reduces variance and does little for bias. A model that underfits stays underfit after bagging.
- Boosting in the next lesson is the sequential strategy behind Gradient Boosting and AdaBoost and mainly reduces bias.

### 5.3 Scalability considerations

Each model trains independently so bagging scales almost linearly with the number of CPU cores. Setting n_jobs=-1 in scikit-learn uses all cores. Prediction cost grows with the number of models so very large ensembles can slow down real time serving.

### 5.4 Where it fits in production

In production bagging usually appears as Random Forest or Extra Trees. The generic BaggingClassifier and BaggingRegressor are useful when you want to bag another model type or control the sampling yourself.

---

## 6. Examples

### 6.1 Beginner example

See what bootstrap samples look like and check the 63.2 percent rule.

```python
import numpy as np

rng = np.random.default_rng(42)
rows = np.arange(10)

for model_id in range(3):
    sample = rng.choice(rows, size=len(rows), replace=True)
    left_out = sorted(set(rows.tolist()) - set(sample.tolist()))
    print(f"Model {model_id + 1} trains on {sorted(sample.tolist())}  left out {left_out}")

big = rng.choice(100_000, size=100_000, replace=True)
print("Share of unique rows in a large bootstrap sample:", round(len(np.unique(big)) / 100_000, 3))
```

Output:

```text
Model 1 trains on [0, 0, 0, 2, 4, 4, 6, 6, 7, 8]  left out [1, 3, 5, 9]
Model 2 trains on [1, 4, 5, 5, 7, 7, 7, 7, 8, 9]  left out [0, 2, 3, 6]
Model 3 trains on [1, 3, 4, 4, 5, 5, 6, 7, 8, 9]  left out [0, 2]
Share of unique rows in a large bootstrap sample: 0.633
```

Each model sees some rows several times and misses others. Across 100,000 draws the share of distinct rows is 0.633 which matches 1 − 1/e.

### 6.2 Intermediate example

Compare a single decision tree with bagged trees and Random Forest using 10 fold cross validation on the breast cancer dataset that ships with scikit-learn.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import BaggingClassifier, RandomForestClassifier
from sklearn.model_selection import cross_val_score
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)

models = {
    "Single decision tree": DecisionTreeClassifier(random_state=0),
    "Bagged trees (100)": BaggingClassifier(
        estimator=DecisionTreeClassifier(), n_estimators=100, random_state=0),
    "Random Forest (100)": RandomForestClassifier(n_estimators=100, random_state=0),
}

for name, model in models.items():
    scores = cross_val_score(model, X, y, cv=10)
    print(f"{name:<22} mean accuracy {scores.mean():.3f}  std {scores.std():.3f}")
```

Output:

```text
Single decision tree   mean accuracy 0.917  std 0.033
Bagged trees (100)     mean accuracy 0.958  std 0.035
Random Forest (100)    mean accuracy 0.965  std 0.030
```

Bagging lifts mean accuracy from 0.917 to 0.958. Random Forest adds feature sampling and reaches 0.965. The std column is the spread across folds. It mostly reflects how hard each fold is so it is not a direct measure of model variance.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Random Forest is one of the most widely used models for tabular data in industry and in Kaggle style competitions. It is bagged decision trees plus random feature selection at each split.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that trains BaggingClassifier with a growing number of trees and compares the test accuracy with the out of bag estimate.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import BaggingClassifier
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=42)

single = DecisionTreeClassifier(random_state=42).fit(X_train, y_train)
print("Single tree test accuracy:", round(single.score(X_test, y_test), 3))

for n in [1, 25, 100, 300]:
    bag = BaggingClassifier(
        estimator=DecisionTreeClassifier(),
        n_estimators=n,
        max_samples=1.0,
        bootstrap=True,
        oob_score=n >= 25,
        n_jobs=-1,
        random_state=42,
    ).fit(X_train, y_train)
    oob = f"{bag.oob_score_:.3f}" if n >= 25 else "n/a"
    print(f"{n:>3} trees  test accuracy {bag.score(X_test, y_test):.3f}  OOB accuracy {oob}")
```

Output:

```text
Single tree test accuracy: 0.923
  1 trees  test accuracy 0.923  OOB accuracy n/a
 25 trees  test accuracy 0.951  OOB accuracy 0.951
100 trees  test accuracy 0.951  OOB accuracy 0.955
300 trees  test accuracy 0.951  OOB accuracy 0.958
```

### 7.2 Code explanation

- estimator=DecisionTreeClassifier() sets the base model. The tree is fully grown so each one has low bias and high variance.
- n_estimators is the number of bootstrap models. Accuracy rises from 0.923 with one tree to 0.951 with 25 and then levels off.
- max_samples=1.0 and bootstrap=True draw samples of full size with replacement. Setting bootstrap=False gives pasting which samples without replacement.
- oob_score=True scores each training row with the models that did not see it. The OOB accuracy tracks the test accuracy closely without using the test set. It needs enough trees so that every row is out of bag for at least one model which is why it is off for the single tree.
- n_jobs=-1 trains the trees on all CPU cores.

### 7.3 Best coding practices

- Bag high variance models such as deep trees. Bagging a stable model like linear regression changes almost nothing.
- Use the OOB score for quick tuning on small data sets.
- Increase n_estimators until the OOB score stops improving. More trees do not cause overfitting but they cost time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: BaggingClassifier and BaggingRegressor for any base model and RandomForest and ExtraTrees for trees.
- scikit-learn options max_features and bootstrap_features give the random subspace and random patches variants.
- joblib: the parallel backend that scikit-learn uses for n_jobs.
- XGBoost and LightGBM: can train random forest style bagged ensembles through row and column subsampling settings.

### 8.2 Frameworks

scikit-learn Pipelines can wrap preprocessing and a bagging model. Place scaling inside the pipeline so that each cross validation fold fits its own scaler.

### 8.3 Tools

Plot the OOB score against n_estimators to choose the ensemble size. The curve usually flattens after a few dozen to a few hundred models.

### 8.4 When to use each

Use bagging when a flexible model overfits or gives unstable results. For trees use Random Forest by default. The next lesson covers Boosting the sequential alternative.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces variance and overfitting of unstable models.
- Trains in parallel.
- Gives a free OOB validation score.
- Works with any base model through BaggingClassifier and BaggingRegressor.

### 9.2 Drawbacks

- Does not reduce bias so it cannot fix a model that underfits.
- Less interpretable than a single tree.
- Prediction time and memory grow with the number of models.
- Gains stop once the models are highly correlated. Feature sampling as in Random Forest is needed to go further.

### 9.3 Trade-offs

Bagging trades interpretability and prediction speed for stability. It fixes variance but not bias. Boosting in the next lesson works on the opposite problem.

### 9.4 Common mistakes

- Bagging a stable or underfitting model and expecting a big gain.
- Fitting a scaler on the full data before cross validation which leaks information into every fold.
- Comparing the OOB score of one model with the test score of another as if they were the same measure.

---

## 10. Best Practices

### 10.1 Industry standards

For tabular data use RandomForestClassifier or RandomForestRegressor as the default bagging model and reach for the generic Bagging classes only when bagging a different model type.

### 10.2 Optimization techniques

Tune max_samples and max_features. Smaller samples make the models more different from each other which can help when the base model is very flexible.

### 10.3 Performance recommendations

Keep the ensemble as small as gives a stable OOB score when latency matters since every extra model adds prediction time.

---

## 11. Real Company Usage

### 11.1 Research origin

Leo Breiman introduced bagging in Bagging Predictors in the journal Machine Learning in 1996 and built Random Forests on it in 2001.

### 11.2 Industry use

Random Forest is widely used for tabular problems such as credit scoring and churn prediction and is a standard baseline in data science teams.

### 11.3 Open source tooling

scikit-learn provides BaggingClassifier and BaggingRegressor and RandomForest and ExtraTrees. Spark MLlib provides RandomForestClassifier for distributed data.

### 11.4 Production architecture

A typical setup trains the ensemble in a batch job using all cores and stores it with joblib. Serving loads the model once and predicts in batches to keep latency low.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply generic bagging with a decision tree and compare it with a single tree and with Random Forest on a real tabular dataset.

### 12.2 Step-by-step implementation

1. Load a tabular dataset with a clear target such as a public loan default dataset.
2. Train a single DecisionTreeClassifier and record cross validated accuracy.
3. Train BaggingClassifier with 25 and 100 and 300 trees and record test and OOB accuracy.
4. Train RandomForestClassifier with the same number of trees.
5. Retrain each model with five different random seeds and compare how much individual predictions change.

### 12.3 Production-ready approach

A production ready approach usually uses RandomForestClassifier. It fixes random_state and stores the model with its feature list and checks prediction latency against the serving budget.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating the bagged model on the training data. Fully grown trees memorise the training rows so training accuracy is close to 100 percent and says nothing about real performance.

### 13.2 Debugging techniques

If bagging gives no gain check whether the base model is already stable or underfitting. Try deeper trees or a more flexible base model.

### 13.3 Monitoring

Monitor accuracy on fresh labelled data and the distribution of predicted probabilities. Bagging smooths predictions so sudden shifts usually mean the input data changed.

### 13.4 Logging

Log the base estimator and its settings and n_estimators and max_samples and max_features and random_state for every model version.

### 13.5 Security

A saved model loaded with pickle or joblib can run arbitrary code when loaded. Only load model files from trusted storage.

### 13.6 Cost optimization

Training cost grows with the number of models. Stop adding models when the OOB score flattens and train on all cores to keep wall clock time low.

---

## 14. Summary

### 14.1 Key takeaways

- Bagging trains many models on bootstrap samples and averages or votes.
- It reduces variance and not bias.
- Each bootstrap sample has about 63.2 percent of distinct rows and the rest are out of bag.
- Random Forest is bagged trees plus random feature selection.

### 14.2 Important points to remember

- Bag high variance models such as deep trees.
- Use the OOB score for quick validation.
- Add models until the OOB score stops improving.

### 14.3 Quick revision

Bagging trains many models on bootstrap samples and combines them to cut variance. Random Forest is its best known form. The next lesson covers Boosting the sequential ensemble alternative.

