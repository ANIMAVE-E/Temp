# Under Sampling

*AI Engineer › Machine Learning Fundamentals › Handling Imbalanced Data* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/under-sampling

The previous module covered preparing categorical features for modeling. This module shifts to a different but very common challenge: handling datasets where one class vastly outnumbers another.

![A large majority class reduced in size to match a smaller minority class](../images/under-sampling/1785841709570-592641302.png)

*This is exactly what under sampling does: it reduces the majority class so the two classes are closer in size.*

---

## 1. Introduction

### 1.1 What is it?

Under-sampling reduces the number of examples from the majority class so that the classes become more balanced in size.

### 1.2 Why does it exist?

A model trained on a heavily imbalanced dataset can end up simply predicting the majority class most of the time. Under-sampling directly addresses this by rebalancing the data.

### 1.3 Why should you learn it?

Imbalanced classes appear constantly in real-world problems like fraud detection and rare disease diagnosis making this a genuinely important practical skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If a class photo has ninety-five students wearing blue shirts and only five wearing red someone glancing quickly might barely notice the red shirts at all. A model trained on similarly imbalanced data can behave the same way barely noticing the minority class.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fraud detection dataset has 950 legitimate transactions and only 50 fraudulent ones. A model trained directly on this data might simply predict "legitimate" every time and still look 95 percent accurate while completely failing at its actual job.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without addressing class imbalance a model can achieve a high accuracy score while being genuinely useless at detecting the rare often most important cases.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Class imbalance | A dataset where one class has far more examples than another |
| Majority class | The class with significantly more examples |
| Minority class | The class with significantly fewer examples |
| Imbalance ratio | Majority count divided by minority count. 950 legitimate and 50 fraud rows give a ratio of 19 to 1 |
| Under-sampling | Reducing majority class examples to balance the dataset |
| Random under-sampling | Dropping majority rows at random until the chosen ratio is reached |
| Informed under-sampling | Choosing which majority rows to drop using distances between points. Examples are NearMiss Tomek links and Edited Nearest Neighbours |
| sampling_strategy | The target ratio of minority to majority after resampling. 1.0 means equal classes and 0.5 means one minority row for every two majority rows |

### 3.2 Fundamental principles

Under-sampling deliberately removes majority class examples until the two classes are closer in size forcing the model to pay proper attention to the minority class.

![A majority class of 950 rows having rows removed until balanced ending at 50 rows to match a minority class of 50 rows](../images/under-sampling/1785743022169-619611917.png)

*This is exactly the mechanism behind under-sampling deliberately shrinking the larger class down to match the smaller one.*

### 3.3 Important components

- Random under-sampling which removes majority class rows at random and is the usual baseline.
- Informed under-sampling such as NearMiss which keeps majority rows close to the minority class or Tomek links which remove only majority rows that sit right on the class boundary.
- The target ratio. Full balance is not required and a milder ratio such as 1 to 3 often keeps more useful data.
- The trade-off between balance and total training data size.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the majority and minority classes in your dataset.
> - Decide on a target balance often matching the minority class size.
> - Randomly remove majority class rows until that target balance is reached.
> - Train your model on this newly balanced dataset.

### 4.2 Internal processing

![Removing many majority rows leading to fewer total training examples creating a risk of losing useful information](../images/under-sampling/1785743023499-181615802.png)

*This is the central trade-off with under-sampling. Balance improves but at the cost of discarding real data.*

### 4.3 Data flow

The majority class is deliberately reduced in size producing a smaller but more balanced dataset for training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers shrinking the majority class. The next lesson covers the opposite approach: growing the minority class instead called over-sampling.

![This lesson covering shrinking the majority class with the next lesson covering growing the minority class](../images/under-sampling/1785743024804-239936656.png)

*Under-sampling and over-sampling are two complementary strategies for solving the exact same class imbalance problem.*

### 5.2 Component interaction

- Under-sampling must be applied only to the training set following the split-first rule from the Train Validation Test Split lesson in Module 2.
- Its effect must be judged with precision recall and F1 score from the Statistics and Probability course and with AUC from Module 17 because plain accuracy hides minority class failures.
- Over-sampling covered in the next lesson is the natural alternative approach worth comparing against.

### 5.3 Scalability considerations

Under-sampling actually reduces dataset size making it computationally cheaper though at the cost of discarding potentially useful data.

### 5.4 Where it fits in production

Under-sampling is applied only during training. Production systems still receive and predict on the full naturally imbalanced distribution of real-world data.

---

## 6. Examples

### 6.1 Beginner example

Randomly remove majority class rows from a small imbalanced dataset to reach a fifty-fifty class balance. pandas can do this in one line with groupby and sample.

```python
import pandas as pd

data = pd.DataFrame({
    "amount": range(1000),
    "is_fraud": [0] * 950 + [1] * 50
})

minority_size = data["is_fraud"].value_counts().min()
balanced = data.groupby("is_fraud").sample(n=minority_size, random_state=42)

print(data["is_fraud"].value_counts().to_dict())
print(balanced["is_fraud"].value_counts().to_dict())
print(len(data), "->", len(balanced))
```

Output:

```text
{0: 950, 1: 50}
{0: 50, 1: 50}
1000 -> 100
```

Every one of the 50 fraud rows is kept and 900 of the 950 legitimate rows are thrown away. That loss of 90 percent of the data is the price of this method.

### 6.2 Intermediate example

Compare a model trained on the original imbalanced training set with one trained after under-sampling. The test set keeps its natural 2 percent fraud rate. The last part shows a side effect most tutorials skip: the under-sampled model's probabilities are far too high and must be corrected before they are used as real risk scores.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import precision_score, recall_score

X, y = make_classification(n_samples=20000, n_features=10, n_informative=4,
                           weights=[0.98, 0.02], flip_y=0, class_sep=1.2, random_state=0)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)

rng = np.random.default_rng(42)
pos = np.where(y_train == 1)[0]
neg = np.where(y_train == 0)[0]
keep = np.concatenate([pos, rng.choice(neg, size=len(pos), replace=False)])
X_bal, y_bal = X_train[keep], y_train[keep]
print("train before:", np.bincount(y_train), "after:", np.bincount(y_bal))

plain = LogisticRegression(max_iter=1000).fit(X_train, y_train)
under = LogisticRegression(max_iter=1000).fit(X_bal, y_bal)

for name, model in [("original", plain), ("under-sampled", under)]:
    pred = model.predict(X_test)
    proba = model.predict_proba(X_test)[:, 1]
    print(f"{name:14s} recall={recall_score(y_test, pred):.3f} "
          f"precision={precision_score(y_test, pred, zero_division=0):.3f} mean_proba={proba.mean():.3f}")
print("true fraud rate in test:", round(y_test.mean(), 3))

w = len(pos) / len(neg)
p = under.predict_proba(X_test)[:, 1]
q = p / (p + (1 - p) / w)
print("negative sampling rate w:", round(w, 4))
print("mean probability after re-calibration:", round(q.mean(), 3))
```

Output:

```text
train before: [13720   280] after: [280 280]
original       recall=0.108 precision=0.722 mean_proba=0.020
under-sampled  recall=0.733 precision=0.056 mean_proba=0.365
true fraud rate in test: 0.02
negative sampling rate w: 0.0204
mean probability after re-calibration: 0.018
```

- The plain model catches only 10.8 percent of fraud. After under-sampling it catches 73.3 percent.
- Precision falls from 0.722 to 0.056 because the model now raises many more false alarms. Under-sampling moves the balance between recall and precision. It does not make the model better at everything.
- The under-sampled model predicts an average fraud probability of 0.365 even though only 2 percent of test rows are fraud. It learned on 50 percent fraud data so its scores reflect that.
- The correction q = p / (p + (1 − p) / w) where w is the share of negatives kept brings the average back to 0.018 which is close to the true rate.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Facebook's 2014 paper *Practical Lessons from Predicting Clicks on Ads at Facebook* describes training on all clicks but only a fraction of non-clicks. This negative down-sampling cut training cost a lot. Because the model then over-predicted clicks the team re-calibrated every prediction with q = p / (p + (1 − p) / w) where w is the down-sampling rate. That is the same formula used in the example above.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same idea with the imbalanced-learn library (pip install imbalanced-learn) which is the standard tool for resampling in Python. RandomUnderSampler keeps every minority row and randomly picks the same number of majority rows by default.

```python
import pandas as pd
from imblearn.under_sampling import RandomUnderSampler

data = pd.DataFrame({
    "feature": range(1000),
    "is_fraud": [0] * 950 + [1] * 50
})

X = data[["feature"]]
y = data["is_fraud"]

sampler = RandomUnderSampler(random_state=42)
X_resampled, y_resampled = sampler.fit_resample(X, y)

print("Class counts after under-sampling:")
print(y_resampled.value_counts())
```

Output:

```text
Class counts after under-sampling:
is_fraud
0    50
1    50
Name: count, dtype: int64
```

### 7.2 Code explanation

- RandomUnderSampler removes majority class rows at random. Its default sampling_strategy makes the majority class the same size as the minority class.
- sampling_strategy=0.5 would instead keep two majority rows for every minority row.
- fit_resample returns the newly balanced features and labels. Samplers have no transform method so they never touch validation or test data inside an imbalanced-learn pipeline.
- random_state fixes which rows are dropped so the result can be reproduced.

### 7.3 Best coding practices

- Apply under-sampling only to the training set never to the validation or test set.
- Always compare model performance with and without under-sampling before deciding to use it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- imbalanced-learn the standard library for resampling. It provides RandomUnderSampler NearMiss TomekLinks EditedNearestNeighbours and ClusterCentroids.
- imbalanced-learn ensembles such as BalancedRandomForestClassifier and EasyEnsembleClassifier which under-sample a fresh subset for each tree or model so no majority data is wasted overall.
- scikit-learn providing train-test splitting stratified folds and evaluation.

### 8.2 Frameworks

A plain scikit-learn Pipeline cannot hold a sampler because samplers use fit_resample instead of transform. imbalanced-learn provides its own Pipeline and make_pipeline that run the sampler only during fit. Inside cross validation this means each training fold is under-sampled while each validation fold stays untouched.

### 8.3 Tools

Classification reports with per-class precision and recall and precision recall curves help confirm whether under-sampling actually improved minority class detection.

### 8.4 When to use each

Use under-sampling when the majority class has more than enough data to spare after reduction. The next lesson covers Over Sampling the complementary alternative approach.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly addresses class imbalance helping a model pay proper attention to the minority class.
- Reduces dataset size that can speed up training.

### 9.2 Drawbacks

- Discards potentially useful information contained in the removed majority class rows.
- Can hurt performance if the majority class did not actually have enough spare data to lose.

### 9.3 Trade-offs

Under-sampling improves class balance and speeds up training. But it trades away real data that might have contained useful patterns.

### 9.4 Common mistakes

- Applying under-sampling to the test set that corrupts the honest evaluation of real-world performance.
- Under-sampling so aggressively that too little training data remains overall.

---

## 10. Best Practices

### 10.1 Industry standards

Apply under-sampling strictly to the training set keeping validation and test sets in their natural imbalanced state.

### 10.2 Optimization techniques

Compare under-sampling against over-sampling and class weighting covered later in this module to find the best fit for a specific problem.

### 10.3 Performance recommendations

Use precision recall F1 and the precision recall curve rather than plain accuracy to judge the effect of under-sampling. Also try a milder ratio such as sampling_strategy=0.3 since full balance often throws away more data than needed.

---

## 11. Real Company Usage

### 11.1 Ad click prediction at Facebook

The 2014 Facebook paper on ad click prediction reported that keeping all clicks and a small share of non-clicks cut training cost a lot while losing little accuracy. It is one of the best known public descriptions of under-sampling at scale.

### 11.2 Credit card fraud benchmark

The widely used credit card fraud dataset released by ULB on Kaggle has 492 frauds among 284,807 transactions or about 0.17 percent. It is a standard playground for comparing under-sampling with other methods.

### 11.3 Balanced random forests

Chen Liaw and Breiman proposed balanced random forests in 2004. Each tree is grown on a bootstrap sample that under-samples the majority class. imbalanced-learn ships this as BalancedRandomForestClassifier.

### 11.4 EasyEnsemble

Liu Wu and Zhou introduced EasyEnsemble in 2009. It trains several models on different random under-samples and combines them so most majority rows are used by some model.

### 11.5 Tomek links

Tomek links come from a 1976 paper by Ivan Tomek. Removing the majority row of each link cleans the class boundary instead of shrinking the whole class.

### 11.6 Large scale training

Teams training on billions of log rows often keep every positive event and sample the negatives because most negatives add little new information. They log the sampling rate so predictions can be re-calibrated.

### 11.7 Production architecture

Production training pipelines apply under-sampling only during the training stage while evaluation and live prediction still use the natural real-world class distribution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply under-sampling to a real imbalanced dataset and compare model performance before and after.

### 12.2 Step-by-step implementation

1. Load a dataset with a significant class imbalance.
2. Train a model on the original imbalanced training data.
3. Apply under-sampling and retrain the model.
4. Compare per-class performance metrics between the two models.

### 12.3 Production-ready approach

A production-ready approach applies under-sampling exclusively within the training pipeline keeping evaluation and production data in their natural imbalanced state.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally under-sampling the test set producing an evaluation that no longer reflects real-world performance.

### 13.2 Debugging techniques

If evaluation results look unrealistic check whether under-sampling was mistakenly applied outside the training set.

### 13.3 Monitoring

Monitor real-world class distribution in production since it should reflect natural imbalance not the artificially balanced training set.

### 13.4 Logging

Log the exact under-sampling ratio and method used during training for easier debugging later.

### 13.5 Security

Under-sampling does not expose data by itself. The risk is blind spots. Random removal can drop most rows of a rare attack pattern or a small customer group so a fraud or abuse model stops seeing it. Check subgroup counts after sampling and keep the random seed so the training set can be rebuilt in an audit.

### 13.6 Cost optimization

Under-sampling reduces dataset size that can meaningfully lower training compute costs. In the example above training data fell from 14,000 rows to 560.

---

## 14. Summary

### 14.1 Key takeaways

- Under-sampling reduces majority class examples to balance a dataset.
- It should be applied only to the training set never to validation or test data.
- It trades away potentially useful data for better class balance.

### 14.2 Important points to remember

- Apply under-sampling strictly during training.
- Use per-class metrics to properly evaluate its effect.
- Re-calibrate probabilities if the scores are used as real risk estimates.
- Compare it against over-sampling and class weighting before choosing a final approach.

### 14.3 Quick revision

Under-sampling reduces majority class examples to balance a dataset applied only during training. The next lesson covers Over Sampling the complementary strategy of growing the minority class instead.

