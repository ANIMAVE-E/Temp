# Target Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/target-encoding

The previous lessons encoded a category by identity or by how often it appears. This lesson introduces a more powerful but riskier idea: encoding a category by its relationship with the target variable.

![A category replaced with the average target value observed for that category](../images/target-encoding/1785841658426-313489448.png)

*This is exactly what target encoding does: it replaces a category with a statistic computed from the target variable.*

---

## 1. Introduction

### 1.1 What is it?

Target encoding replaces each category with a number computed from the target for that category. For a yes or no target this is usually the share of yes rows. For a numeric target like order amount it is the average amount. A city where 70 percent of visitors buy gets 0.7.

### 1.2 Why does it exist?

Some categories have a strong link with the target that identity or count based encodings do not show directly. Target encoding puts that link into one column which works even for columns with thousands of values.

### 1.3 Why should you learn it?

Target encoding is one of the strongest encodings for high-cardinality columns and is built into libraries like scikit-learn and CatBoost. It also uses the answer you are trying to predict so it is the easiest encoding to get wrong through leakage.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A coaching centre known for many top rankers carries useful information about a new student's likely result. Target encoding captures this kind of category to outcome relationship as a number.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices that a specific store location has a much higher average return rate than others. Target encoding captures that store's specific relationship with returns directly as a feature.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without target encoding a model sees only an ID for a store or a city. With thousands of such IDs a linear model cannot learn a weight for each one. Target encoding hands it the historical outcome rate of every category in a single column.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Target encoding | Replacing a category with a statistic of the target for that category such as its mean |
| Target leakage | When a row's own target value influences its features so validation scores look better than real performance |
| Cross fitting | Computing each row's encoding from the other folds of the training data so its own target is never used |
| Smoothing | Pulling the estimate for a small category toward the overall mean of the target |
| Overall mean | The average target over the whole training set used as the fallback for unknown categories |

### 3.2 Fundamental principles

Target encoding must be done carefully. If a row's own target is used to compute its encoding the feature partly contains the answer. That is the leakage covered in Module 2 and it is worst for rare categories where one row can decide the whole average.

![A category city A having its target value looked at for every row and being replaced with its average target value](../images/target-encoding/1785742751098-15473609.png)

*This is the basic idea behind target encoding though doing it safely requires more care than this simple version shows.*

### 3.3 Important components

- The per-category target statistic usually a mean computed from training data.
- Cross fitting so that training rows are encoded without their own target.
- Smoothing that blends small category estimates with the overall mean.
- A fallback value for categories never seen in training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the training data into folds as in the cross-validation covered in Module 18.
> - For each fold compute the category statistics using only the other folds.
> - Encode the rows of the held-out fold with those statistics.
> - Repeat until every training row is encoded and then fit the final statistics on all training data for test and production rows.

### 4.2 Internal processing

![Naive target encoding using all rows directly and risking leakage versus careful cross-validated encoding avoiding this leakage risk](../images/target-encoding/1785742752588-845800334.png)

*This distinction is the single most important thing to understand before ever using target encoding in a real project.*

### 4.3 Data flow

Training rows get cross fitted values. Validation test and production rows get values from statistics fitted on the full training set. Unknown categories get the overall mean.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the general target-based encoding idea. The next lesson covers one specific very common implementation of it called mean encoding.

![This lesson covering the general target-based idea with the next lesson covering one specific common implementation](../images/target-encoding/1785742754017-233330116.png)

*Target encoding is the general concept. The next lesson zooms into its most common specific form.*

### 5.2 Component interaction

- Target encoding risks the data leakage problem covered in Module 2 if not done carefully.
- It uses the same fold idea as the cross-validation techniques covered in Module 18.
- Mean encoding covered in the next lesson looks closely at the mean statistic and the smoothing formula behind it.

### 5.3 Scalability considerations

Target encoding needs one group by per fold so it costs a few passes over the data. That is still cheap compared with model training.

### 5.4 Where it fits in production

Production systems save the encoder fitted on the full training set and apply it to new records. They never refit it on live data that includes outcomes the model is supposed to predict.

---

## 6. Examples

### 6.1 Beginner example

Target encoding a city column by average order amount. This naive version shows the idea but it uses every row's own target.

```python
import pandas as pd

orders = pd.DataFrame({
    "city": ["Delhi", "Delhi", "Mumbai", "Mumbai", "Mumbai", "Pune"],
    "amount": [800, 1200, 2500, 3100, 2700, 1500],
})

city_average = orders.groupby("city")["amount"].mean().round(1)
print(city_average.to_dict())

orders["city_encoded"] = orders["city"].map(city_average)
print(orders)
```

Output:

```text
{'Delhi': 1000.0, 'Mumbai': 2766.7, 'Pune': 1500.0}
     city  amount  city_encoded
0   Delhi     800        1000.0
1   Delhi    1200        1000.0
2  Mumbai    2500        2766.7
3  Mumbai    3100        2766.7
4  Mumbai    2700        2766.7
5    Pune    1500        1500.0
```

Pune has a single order so its encoding is just that order's amount. A model trained on this column can learn the answer for Pune directly which is the leakage problem.

### 6.2 Intermediate example

Showing leakage with a user ID column that has no real link to clicks. The naive encoding and the cross fitted TargetEncoder are compared with AUC which is 0.5 for random guessing and 1.0 for perfect ranking.

```python
import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.model_selection import StratifiedKFold, train_test_split
from sklearn.preprocessing import TargetEncoder

rng = np.random.default_rng(42)
n_rows = 3000
data = pd.DataFrame({"user_id": rng.integers(0, 1500, n_rows).astype(str)})
data["clicked"] = rng.integers(0, 2, n_rows)

X_train, X_test, y_train, y_test = train_test_split(
    data[["user_id"]], data["clicked"], test_size=0.3, random_state=0
)

naive_map = y_train.groupby(X_train["user_id"]).mean()
train_naive = X_train["user_id"].map(naive_map).to_frame()
test_naive = X_test["user_id"].map(naive_map).fillna(y_train.mean()).to_frame()
model = LogisticRegression().fit(train_naive, y_train)
print("Naive   train AUC:", round(roc_auc_score(y_train, model.predict_proba(train_naive)[:, 1]), 3))
print("Naive   test AUC: ", round(roc_auc_score(y_test, model.predict_proba(test_naive)[:, 1]), 3))

encoder = TargetEncoder(
    target_type="binary",
    cv=StratifiedKFold(n_splits=5, shuffle=True, random_state=0),
)
train_safe = encoder.fit_transform(X_train, y_train)
test_safe = encoder.transform(X_test)
model = LogisticRegression().fit(train_safe, y_train)
print("Crossfit train AUC:", round(roc_auc_score(y_train, model.predict_proba(train_safe)[:, 1]), 3))
print("Crossfit test AUC: ", round(roc_auc_score(y_test, model.predict_proba(test_safe)[:, 1]), 3))
```

Output:

```text
Naive   train AUC: 0.912
Naive   test AUC:  0.519
Crossfit train AUC: 0.493
Crossfit test AUC:  0.519
```

The naive version scores 0.912 on training data and 0.519 on test data. The model memorised targets through the encoding. The cross fitted version scores close to 0.5 on both which honestly shows that user ID carries no signal here.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Insurance and lending models sometimes use cross fitted target encoding for location codes such as pin codes. This captures regional risk differences without one column per location.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example with scikit-learn's TargetEncoder which applies cross fitting and smoothing for you.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import StratifiedKFold
from sklearn.preprocessing import TargetEncoder

rng = np.random.default_rng(0)
cities = rng.choice(["Delhi", "Mumbai", "Pune", "Jaipur"], size=400, p=[0.4, 0.3, 0.2, 0.1])
base_rate = {"Delhi": 0.2, "Mumbai": 0.5, "Pune": 0.35, "Jaipur": 0.7}
purchased = (rng.random(400) < pd.Series(cities).map(base_rate)).astype(int)
X = pd.DataFrame({"city": cities})

encoder = TargetEncoder(
    target_type="binary",
    cv=StratifiedKFold(n_splits=5, shuffle=True, random_state=0),
)
X_train_encoded = encoder.fit_transform(X, purchased)

print("Overall mean:", round(encoder.target_mean_, 3))
print("Learned encodings:")
for city, value in zip(encoder.categories_[0], encoder.encodings_[0]):
    print(f"  {city:<7}{value:.3f}")

print("First 3 training rows:", X_train_encoded[:3].ravel().round(3).tolist())
print("Encoding for new rows:", encoder.transform(pd.DataFrame({"city": ["Pune", "Indore"]})).ravel().round(3).tolist())
```

Output:

```text
Overall mean: 0.372
Learned encodings:
  Delhi  0.176
  Jaipur 0.714
  Mumbai 0.516
  Pune   0.312
First 3 training rows: [0.532, 0.186, 0.178]
Encoding for new rows: [0.312, 0.372]
```

### 7.2 Code explanation

- fit_transform uses cross fitting. That is why the first training rows show 0.532 and 0.186 instead of the final Mumbai and Delhi values.
- encodings_ holds the final values fitted on all training data. transform uses these for new rows.
- Indore was not seen in training so it gets target_mean_ which is 0.372.
- smooth="auto" is the default and pulls small categories toward the overall mean.
- The cv argument takes a splitter object. On scikit-learn 1.9 the old shuffle and random_state arguments are deprecated.

### 7.3 Best coding practices

- Use fit_transform on training data and transform on everything else. fit(X).transform(X) on training data brings the leakage back.
- Fit the encoder on training data only and never include test rows.
- Put the encoder inside a Pipeline so cross-validation refits it in every fold.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn TargetEncoder with cross fitting smoothing and binary multiclass and continuous targets.
- category_encoders TargetEncoder which applies smoothing but does not cross fit so you must add folds yourself.
- CatBoost which applies ordered target statistics to categorical columns automatically.

### 8.2 Frameworks

scikit-learn Pipelines can bundle TargetEncoder with a model. When the Pipeline is fitted TargetEncoder calls fit_transform so cross fitting happens automatically.

### 8.3 Tools

The cross-validation splitters covered in Module 18 such as KFold and StratifiedKFold control how TargetEncoder builds its folds.

### 8.4 When to use each

Use target encoding for high-cardinality categories that are likely to relate to the target. The next lesson covers Mean Encoding and the smoothing formula behind it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures the relationship between a category and the target directly.
- Compresses even a high-cardinality category into a single numeric feature.
- Gives a sensible fallback for unknown categories through the overall mean.

### 9.2 Drawbacks

- Carries a real risk of data leakage if not implemented carefully.
- Rare categories produce noisy estimates without smoothing.
- The encoding can go stale if the relationship between category and target changes.

### 9.3 Trade-offs

Target encoding is often stronger than identity or count based encodings for high-cardinality data. It trades away simplicity and needs careful cross fitting to avoid leakage.

### 9.4 Common mistakes

- Computing the encoding on all training rows and then training on those same rows.
- Calling fit and then transform on training data instead of fit_transform.
- Ignoring rare categories with very few rows so their estimates are noisy.

---

## 10. Best Practices

### 10.1 Industry standards

Always use cross fitted and smoothed target encoding for training rows. Never use a plain average computed on the same rows the model trains on.

### 10.2 Optimization techniques

Apply smoothing that blends small category estimates toward the overall mean. scikit-learn's smooth="auto" chooses the amount from the data.

### 10.3 Performance recommendations

Reserve target encoding for columns where a meaningful relationship with the target is expected and check its value on a proper validation split.

---

## 11. Real Company Usage

### 11.1 Original research

Target encoding was described by Daniele Micci-Barreca in a 2001 SIGKDD Explorations paper on preprocessing high-cardinality categorical attributes. It introduced blending category means with the overall mean.

### 11.2 scikit-learn

scikit-learn added TargetEncoder in version 1.3. Its documentation explains that fit_transform uses cross fitting and so gives different values from fit followed by transform.

### 11.3 CatBoost

CatBoost from Yandex uses ordered target statistics. Each row is encoded using only rows that come before it in a random order which is another way to avoid leakage.

### 11.4 H2O

The H2O machine learning platform includes a target encoder with options for blending and for leave one out and k fold strategies.

### 11.5 Tabular competitions

Out of fold target encoding is a standard technique in Kaggle solutions for tabular data with high-cardinality columns.

### 11.6 Risk and pricing models

Insurance and credit models often need location or product codes with thousands of values. Smoothed target encoding is a common way to use them in linear and boosting models.

### 11.7 Production architecture

Production pipelines fit the encoder once on training data save it with the model and validate that test scores match cross-validation scores to catch leakage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply target encoding to a categorical column in a real dataset and measure the effect of leakage.

### 12.2 Step-by-step implementation

1. Load a dataset with a high-cardinality categorical column and a binary target.
2. Build a naive mean encoding on the training split and train a model on it.
3. Build a TargetEncoder version with fit_transform on the training split.
4. Compare training and test scores for both versions and explain the gap.

### 12.3 Production-ready approach

A production-ready approach uses scikit-learn's TargetEncoder inside a Pipeline. The fitted Pipeline is saved and unknown categories fall back to the overall mean.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a validation score far higher than the production score. Naive target encoding is one of the most frequent causes.

### 13.2 Debugging techniques

If a model performs suspiciously well compare training and test scores. A large gap with a target encoded column usually means the encoding saw each row's own target.

### 13.3 Monitoring

Monitor production performance against validation performance. A large gap can indicate hidden target leakage or a category whose outcome rate has changed.

### 13.4 Logging

Log the encoder settings such as smoothing cv folds and target type and the encodings_ table for each model version.

### 13.5 Security

Target encoded values reveal outcome rates per group such as default rate by pin code. Treat the fitted encoder as sensitive data and check that the feature does not act as a proxy for protected attributes.

### 13.6 Cost optimization

A properly validated target encoding avoids costly retraining caused by discovering leakage after deployment.

---

## 14. Summary

### 14.1 Key takeaways

- Target encoding replaces a category with a statistic of the target for that category.
- Using a row's own target in its encoding causes leakage.
- Cross fitting and smoothing make target encoding safe.

### 14.2 Important points to remember

- Use fit_transform on training data and transform on new data.
- Apply smoothing for categories with few rows.
- Prefer a tested library implementation such as scikit-learn's TargetEncoder.

### 14.3 Quick revision

Target encoding replaces a category with a summary of its target values. It is powerful for high-cardinality columns but leaks unless training rows are cross fitted. The next lesson covers Mean Encoding and its smoothing formula.

