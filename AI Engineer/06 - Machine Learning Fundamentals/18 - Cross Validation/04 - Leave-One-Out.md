# Leave-One-Out

*AI Engineer › Machine Learning Fundamentals › Cross Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/leave-one-out

The previous lesson covered stratified k-fold that balances folds by class distribution. Leave-One-Out pushes cross validation to its mathematical extreme using the maximum possible number of folds: one per data point.

![Every single point used as the test set one at a time with the rest used for training](../images/leave-one-out/1785842341863-952603285.png)

*This is exactly what leave one out does: it tests on a single point at a time using everything else to train.*

---

## 1. Introduction

### 1.1 What is it?

Leave-One-Out cross validation often shortened to LOOCV trains the model on all but one data point and tests on that single leftover point. It repeats this for every point in the dataset. With N rows you get N rounds and N small test results that are averaged into one estimate.

### 1.2 Why does it exist?

On very small datasets even losing a handful of rows to a test set can hurt training. With 5-fold cross validation on 30 rows each model trains on only 24 rows. Leave-one-out trains on 29 rows every time so each model is almost the same as the final model you would train on all 30.

### 1.3 Why should you learn it?

Leave-one-out is the extreme end of the k-fold family and seeing it clearly helps you understand the bias and variance trade-off behind choosing K. It is still useful for tiny datasets and for models like ridge regression where a mathematical shortcut makes it almost free.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A medical study with only 40 rare patient records cannot afford to hold out a large test set for even one round. Leave-one-out lets the model train on 39 patients and test on the remaining one repeated 40 times.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research team with a very small expensive-to-collect dataset wants to squeeze out every last drop of training data in each round. Leave-one-out maximizes training data usage more than any other cross validation method.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without leave-one-out very small datasets would have to sacrifice a meaningful chunk of already-scarce data to a held-out test fold in every round.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| N | The total number of rows in the dataset and also the number of rounds performed |
| Single-row test set | The one data point held out and tested on in each round |
| Computational cost | The main practical limitation of leave-one-out since it requires N separate training runs |

### 3.2 Fundamental principles

Leave-one-out is simply k-fold cross validation where K equals the total number of rows N. Every row gets its own test round. Because each model trains on N-1 rows the estimate has very little pessimistic bias. The price is that the N training sets are almost identical so their errors are highly correlated and the averaged estimate can have high variance.

![Leaving exactly one row out training on every other row and testing on that single row](../images/leave-one-out/1785751927968-906532678.png)

*This single-row test set repeated for every row is the entire idea behind leave-one-out cross validation.*

### 3.3 Important components

- The single held-out row different in every round.
- The remaining N-1 rows used for training in that round.
- The full repetition across all N rows producing N separate test scores.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick one row from the dataset to hold out.
> - Train the model on every remaining row.
> - Test the model on the single held-out row.
> - Repeat this for every row in the dataset and average all the scores.

### 4.2 Internal processing

Internally leave-one-out trains a brand new model N separate times. Each test set holds one row so a classification round scores either 0 or 1 for accuracy. Metrics that need several rows such as R2 or ROC AUC cannot be computed inside a single round. For those you collect all N out-of-fold predictions with cross_val_predict and compute the metric once on the pooled predictions.

### 4.3 Data flow

For each round N-1 rows flow into training and the one remaining row flows into testing repeating until every row has served as the test set exactly once.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If a dataset has N rows leave-one-out trains the model N separate times one for every single row. This makes it extremely slow on large datasets even though it works well on small ones.

![A dataset having N rows the model getting trained N separate times and this being extremely slow for large datasets](../images/leave-one-out/1785751929836-457118004.png)

*This computational cost is the single biggest practical limitation of leave-one-out cross validation.*

### 5.2 Component interaction

- Leave-one-out is the extreme case of k-fold cross validation covered two lessons ago where K equals N.
- It cannot be stratified because each test fold has one row. On imbalanced data stratified k-fold from the previous lesson is usually the safer choice.
- Time series split covered next addresses a completely different problem: respecting the order data occurred in.

### 5.3 Scalability considerations

Leave-one-out needs N training runs. On 20,000 rows that is 20,000 fits against 5 for 5-fold cross validation. The exception is linear models such as ridge regression where the leave-one-out error can be computed exactly from a single fit using the hat matrix. scikit-learn RidgeCV does this by default when cv is not set.

### 5.4 Where it fits in production

Leave-one-out is mostly used in research settings with very small expensive-to-collect datasets rather than in large-scale production systems.

---

## 6. Examples

### 6.1 Beginner example

Estimate flat rent from area using 20 rows. Leave-one-out gives one error per row. R2 is computed on the pooled out-of-fold predictions because it is undefined on a single row.

```python
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.metrics import r2_score
from sklearn.model_selection import LeaveOneOut, cross_val_predict, cross_val_score

rng = np.random.default_rng(0)
area = rng.uniform(500, 2000, size=20).reshape(-1, 1)
rent = 10 * area.ravel() + rng.normal(0, 1500, size=20)

loo = LeaveOneOut()
print("Rounds:", loo.get_n_splits(area))

mae = -cross_val_score(LinearRegression(), area, rent, cv=loo, scoring="neg_mean_absolute_error")
print("First 5 round errors:", np.round(mae[:5]))
print("LOO mean absolute error:", round(mae.mean()))

preds = cross_val_predict(LinearRegression(), area, rent, cv=loo)
print("LOO R2 from pooled predictions:", round(r2_score(rent, preds), 3))
```

```text
Rounds: 20
First 5 round errors: [ 188. 1892. 1787.    2. 1684.]
LOO mean absolute error: 894
LOO R2 from pooled predictions: 0.943
```

Each round error comes from one flat so the individual numbers jump around a lot. Only the average is meaningful.

### 6.2 Intermediate example

Compare how many models each method trains as the data grows. Then see the ridge regression shortcut give the same leave-one-out error from one fit.

```python
import numpy as np
from sklearn.linear_model import Ridge, RidgeCV
from sklearn.model_selection import KFold, LeaveOneOut, cross_val_score

rng = np.random.default_rng(1)
X = rng.normal(size=(200, 5))
y = X @ np.array([3.0, -2.0, 0.5, 0.0, 1.0]) + rng.normal(0, 1, size=200)

for n in [50, 200, 2000, 20000]:
    print(f"{n:6d} rows: 5-fold trains 5 models  LOO trains {LeaveOneOut().get_n_splits(np.zeros((n, 1))):6d} models")

loo_mse = -cross_val_score(Ridge(alpha=1.0), X, y, cv=LeaveOneOut(), scoring="neg_mean_squared_error").mean()
fast = RidgeCV(alphas=[1.0], store_cv_results=True).fit(X, y)
print("Explicit LOO MSE (200 fits):", round(loo_mse, 4))
print("RidgeCV shortcut MSE (1 fit):", round(fast.cv_results_.mean(), 4))
```

```text
    50 rows: 5-fold trains 5 models  LOO trains     50 models
   200 rows: 5-fold trains 5 models  LOO trains    200 models
  2000 rows: 5-fold trains 5 models  LOO trains   2000 models
 20000 rows: 5-fold trains 5 models  LOO trains  20000 models
Explicit LOO MSE (200 fits): 1.0953
RidgeCV shortcut MSE (1 fit): 1.0953
```

Training time grows in line with the number of fits so leave-one-out on 20,000 rows is about 4,000 times the work of 5-fold. For ridge regression the shortcut gives exactly the same number with a single fit. In scikit-learn 1.5 and later the option is store_cv_results and the old name store_cv_values has been removed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Studies in medicine and chemistry often have only a few dozen samples such as patients in a pilot trial or measured molecules. Leave-one-out is common there because every sample is costly to collect. Many papers also report leave-one-subject-out validation where all rows from one person are held out together.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of leave-one-out cross validation using scikit-learn.

```python
import pandas as pd
from sklearn.model_selection import LeaveOneOut, cross_val_score
from sklearn.linear_model import LogisticRegression

data = pd.DataFrame({
    "tumor_size": [1.2, 1.5, 0.9, 4.5, 1.1, 1.4, 4.8, 1.0],
    "is_malignant": [0,   0,   0,   1,   0,   0,   1,   0]
})

X = data[["tumor_size"]]
y = data["is_malignant"]

model = LogisticRegression()
loo = LeaveOneOut()

scores = cross_val_score(model, X, y, cv=loo, scoring="accuracy")

print("Number of rounds:", len(scores))
print("Average accuracy:", scores.mean())
print("Per-round scores:", scores)
```

```text
Number of rounds: 8
Average accuracy: 1.0
Per-round scores: [1. 1. 1. 1. 1. 1. 1. 1.]
```

### 7.2 Code explanation

- LeaveOneOut automatically creates as many rounds as there are rows so 8 rows give 8 rounds.
- Each round trains on 7 rows and tests on the single leftover row.
- Every per-round accuracy is either 0 or 1 because there is only one test row. Here all are 1 because malignant tumours are all above 4.5 and the toy data is perfectly separable.
- Do not use scoring="f1" or "roc_auc" per round with LeaveOneOut. Use cross_val_predict and compute those metrics on the pooled predictions.

### 7.3 Best coding practices

- Reserve leave-one-out for genuinely small datasets or for models with a closed form shortcut.
- Use 5 or 10 fold cross validation as a faster alternative for larger datasets. It is usually just as reliable.
- If one subject contributes many rows use LeaveOneGroupOut instead so all of that subject's rows are held out together.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing LeaveOneOut LeavePOut and LeaveOneGroupOut.
- scikit-learn RidgeCV which computes leave-one-out error efficiently from a single fit.
- R packages such as caret and boot whose cv.glm function supports leave-one-out for small studies.

### 8.2 Frameworks

Any scikit-learn tool that accepts a cv argument such as cross_val_score cross_val_predict and GridSearchCV can take LeaveOneOut() directly.

### 8.3 Tools

Statistics courses often teach leave-one-out through the PRESS statistic for linear regression. PRESS is the sum of squared leave-one-out errors and it can be computed from one fit.

### 8.4 When to use each

Use leave-one-out specifically for very small datasets. Use k-fold cross validation covered earlier for anything larger.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Uses the maximum possible amount of data for training in every round so the estimate has low pessimistic bias.
- Has no randomness at all. Running it twice always gives the same folds and the same score.
- Has an exact single fit shortcut for linear and ridge regression.

### 9.2 Drawbacks

- Extremely slow on large datasets for most models since it trains once per row.
- The estimate can have high variance because the N training sets overlap almost completely.
- Cannot be stratified. On classification it can behave badly. A majority class predictor on a perfectly balanced dataset scores 0 percent under leave-one-out because removing one row always makes the other class the majority.

### 9.3 Trade-offs

Leave-one-out maximizes training data usage in every round. But it trades away speed entirely becoming impractical for anything beyond small datasets.

### 9.4 Common mistakes

- Using leave-one-out on a large dataset causing training to take an impractically long time.
- Expecting leave-one-out to always outperform k-fold cross validation when the two are often comparably reliable.

---

## 10. Best Practices

### 10.1 Industry standards

Reserve leave-one-out for genuinely small datasets typically under a few hundred rows.

### 10.2 Optimization techniques

Use a moderate K like 5 or 10 with regular k-fold cross validation as a faster alternative once the dataset grows beyond a small size.

### 10.3 Performance recommendations

Estimate total runtime before committing to leave-one-out since it scales directly with dataset size.

---

## 11. Real Company Usage

### 11.1 RidgeCV in scikit-learn

RidgeCV uses an efficient leave-one-out method by default to choose the regularisation strength. The documentation calls it efficient Leave-One-Out cross validation and it costs about the same as one ridge fit.

### 11.2 PRESS statistic

The predicted residual sum of squares introduced by David Allen in 1974 is the leave-one-out error of a linear model. It is still reported by statistical software for regression diagnostics.

### 11.3 Leave-one-subject-out

Research on wearable sensors and EEG signals commonly holds out one person at a time. This is leave-one-out applied to groups and it tests whether a model works on a new person rather than on new rows from known people.

### 11.4 Small clinical studies

Diagnostic models built on a few dozen patients often report leave-one-out results because holding out 20 percent of such a small group would leave too little data to train on.

### 11.5 Gaussian process models

Gaussian process regression which comes later in Module 20 also has a closed form leave-one-out error. The Rasmussen and Williams textbook on Gaussian processes describes it as a cheap alternative to the marginal likelihood for tuning kernel settings.

### 11.6 Where it is avoided

Large scale systems with millions of rows such as recommendation or ad models do not use leave-one-out. A single hold-out set or a few folds already give a precise estimate there and N separate fits would be far too expensive.

### 11.7 Production architecture

Leave-one-out is rarely used in large-scale production systems appearing mostly in research and small-scale experimentation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run leave-one-out cross validation on a small dataset and compare its runtime and results against 5-fold cross validation.

### 12.2 Step-by-step implementation

1. Load a small dataset with fewer than 100 rows.
2. Run leave-one-out cross validation and record both the score and runtime.
3. Run 5-fold cross validation on the same data and record its score and runtime.
4. Compare the reliability and speed of both approaches.

### 12.3 Production-ready approach

A production-ready approach reserves leave-one-out for genuinely small research-style datasets defaulting to k-fold cross validation otherwise.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing scoring="r2" or "roc_auc" with LeaveOneOut. Every round returns nan because a single row cannot produce those metrics. Another is running leave-one-out on a large dataset with a slow model and waiting hours for a result 5-fold would give in minutes.

### 13.2 Debugging techniques

If the average score is nan check the metric first. If the score looks strangely low on a balanced classification problem compare it with stratified 5-fold. Leave-one-out can punish simple models because removing one row shifts the class balance of the training set.

### 13.3 Monitoring

Monitor total runtime closely when using leave-one-out since it grows directly with the number of rows in the dataset.

### 13.4 Logging

Log the total number of rounds and total runtime for any leave-one-out evaluation for future reference.

### 13.5 Security

There are no special security concerns unique to leave-one-out. Per row results can reveal which individual records the model gets wrong so treat those logs like the source data.

### 13.6 Cost optimization

Avoid leave-one-out on anything but small datasets since its computational cost scales directly with dataset size.

---

## 14. Summary

### 14.1 Key takeaways

- Leave-one-out trains the model N times holding out one row for testing each time.
- It maximizes training data usage in every round.
- It becomes prohibitively slow on anything but small datasets.

### 14.2 Important points to remember

- Reserve leave-one-out for genuinely small datasets.
- Use k-fold cross validation for anything larger.
- Estimate runtime carefully before committing to leave-one-out.

### 14.3 Quick revision

Leave-one-out uses every row as its own test round. It gives a low bias estimate and works well for tiny datasets and for ridge regression through its single fit shortcut. It is slow for most models on large data and needs pooled predictions for metrics like R2. The next lesson covers time series split which respects the order data actually occurred in.

