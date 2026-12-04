# AUC

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/auc

The previous lesson covered the ROC curve a visual chart across every possible decision threshold. AUC Area Under the Curve condenses that entire chart into a single easy-to-compare number.

![The area underneath the ROC curve where a value closer to one is better](../images/auc/1785842296393-118271551.png)

*This is exactly what AUC measures: how much area sits under the ROC curve summarizing overall classifier quality in one number.*

---

## 1. Introduction

### 1.1 What is it?

AUC or Area Under the Curve measures the area underneath the ROC curve. It produces a single number between 0 and 1 that summarizes how well a model separates the two classes across every possible threshold.

A random model scores about 0.5 and a perfect ranking scores 1.0. A score below 0.5 means the model ranks the classes the wrong way round. Usually that points to a bug such as using the probability of the wrong class.

### 1.2 Why does it exist?

Visually comparing ROC curves for many models is tedious. AUC exists to condense that comparison into one simple number.

### 1.3 Why should you learn it?

AUC is one of the most widely used single-number summaries for classification model quality especially when comparing many candidate models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team testing dozens of candidate models wants to quickly rank them without staring at dozens of overlapping ROC curves. AUC gives them one number per model to sort by instantly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A manager reviewing a model performance report wants a single figure summarizing how well the model separates positive from negative cases overall. AUC provides exactly this summary.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without AUC comparing many models' ROC curves would require visual inspection every time that does not scale well.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Area under the curve | The total area beneath the ROC curve ranging from 0 to 1 |
| Random baseline | An AUC of 0.5 representing no better than random guessing |
| Below 0.5 | Worse than random which almost always means the scores or labels are flipped |
| Class separation | How well a model ranks positive cases above negative ones |

### 3.2 Fundamental principles

AUC is the probability that the model gives a randomly chosen positive case a higher score than a randomly chosen negative case. Ties count as half. So you can compute AUC without drawing any curve. Compare every positive with every negative and count the share of pairs the model orders correctly. Statisticians know this same number as the Mann Whitney U statistic divided by the number of pairs.

![Taking the ROC curve measuring the area underneath it and getting a single AUC score](../images/auc/1785751271682-364204489.png)

*This single area calculation is what turns an entire curve into one comparable number.*

### 3.3 Important components

- The ROC curve covered in the previous lesson providing the shape AUC measures.
- The random baseline of 0.5 representing a model with no real skill.
- The perfect score of 1.0 representing flawless separation between classes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build the ROC curve using predicted probabilities.
> - Calculate the area underneath that curve.
> - Interpret the resulting AUC score from 0.5 as random to 1.0 as perfect.

### 4.2 Internal processing

scikit-learn sorts the scores and builds the ROC points and then adds up the area with the trapezoidal rule. That gives exactly the same value as the pair counting view in section 3.2 including the half credit for ties.

### 4.3 Data flow

Predicted probabilities and actual labels build the ROC curve first. That curve's shape is then integrated to produce the final AUC score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An AUC of 0.5 means the model performs no better than random guessing. An AUC of 0.95 means the model separates positive and negative cases very strongly. Both numbers are easy to compare at a glance.

![An AUC of 0.5 being no better than random guessing an AUC of 0.95 showing very strong separation and both easy to compare at a glance](../images/auc/1785751273200-36856129.png)

*This simple 0 to 1 scale is exactly what makes AUC such a popular single-number summary.*

### 5.2 Component interaction

- AUC is calculated directly from the ROC curve covered in the previous lesson.
- It is one of the most common metrics reported alongside the confusion matrix covered next.
- It complements precision recall and F1 score by summarizing performance across all thresholds at once.

### 5.3 Scalability considerations

AUC is cheap to compute once the ROC curve's points are available requiring only a simple area calculation.

### 5.4 Where it fits in production

AUC is a standard reported metric in production model evaluation dashboards often used to track model quality over time.

---

## 6. Examples

### 6.1 Beginner example

Seven patients with three positives and four negatives. Count the correctly ordered pairs by hand and compare with scikit-learn.

```python
from itertools import product
from sklearn.metrics import roc_auc_score

actual = [1, 1, 1, 0, 0, 0, 0]
scores = [0.90, 0.70, 0.40, 0.60, 0.30, 0.20, 0.40]

positives = [s for s, y in zip(scores, actual) if y == 1]
negatives = [s for s, y in zip(scores, actual) if y == 0]

wins = 0.0
for p, n in product(positives, negatives):
    if p > n:
        wins += 1
    elif p == n:
        wins += 0.5

pairs = len(positives) * len(negatives)
print("Pairs compared:", pairs)
print("Pairs ranked correctly:", wins)
print("AUC by counting pairs:", round(wins / pairs, 4))
print("AUC from sklearn:", round(roc_auc_score(actual, scores), 4))
```

Output:

```text
Pairs compared: 12
Pairs ranked correctly: 10.5
AUC by counting pairs: 0.875
AUC from sklearn: 0.875
```

There are 3 × 4 = 12 positive and negative pairs. The positive scored 0.40 loses to the negative scored 0.60 and ties with the other negative scored 0.40 which earns half credit. Everything else is ordered correctly so AUC is 10.5 / 12 = 0.875.

### 6.2 Intermediate example

AUC only looks at the order of the scores. This example raises every score to the power 6 which keeps the order but changes the probabilities a lot.

```python
import numpy as np
from sklearn.metrics import roc_auc_score, log_loss

actual = np.array([1, 1, 1, 0, 0, 0, 0])
scores = np.array([0.90, 0.70, 0.40, 0.60, 0.30, 0.20, 0.40])
squashed = scores ** 6

print("AUC original scores:", round(roc_auc_score(actual, scores), 4))
print("AUC squashed scores:", round(roc_auc_score(actual, squashed), 4))
print("Log loss original:", round(log_loss(actual, scores), 4))
print("Log loss squashed:", round(log_loss(actual, squashed), 4))
print("AUC if scores are flipped:", round(roc_auc_score(actual, 1 - scores), 4))
```

Output:

```text
AUC original scores: 0.875
AUC squashed scores: 0.875
Log loss original: 0.4836
Log loss squashed: 1.1889
AUC if scores are flipped: 0.125
```

AUC does not move at all while log loss more than doubles. So a high AUC tells you nothing about whether the probabilities can be trusted as probabilities. Flipping the scores gives 1 − 0.875 = 0.125 which is the classic sign that the wrong column of predict_proba was used.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many machine learning competitions use AUC as the primary leaderboard metric since it summarizes a model's overall discriminative power in one number.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on an imbalanced dataset with about 5 percent positives. It compares a base rate baseline with two models on a held out test set. It also prints average precision which summarises the precision-recall curve covered later in this module.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier
from sklearn.dummy import DummyClassifier
from sklearn.metrics import roc_auc_score, average_precision_score

X, y = make_classification(n_samples=5000, n_features=12, n_informative=5,
                           weights=[0.95, 0.05], flip_y=0.01, random_state=3)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=3)

models = {
    "Always guess base rate": DummyClassifier(strategy="prior"),
    "Logistic regression": LogisticRegression(max_iter=1000),
    "Random forest": RandomForestClassifier(n_estimators=300, random_state=3),
}
print(f"Positive rate in test set: {y_test.mean():.3f}")
for name, model in models.items():
    model.fit(X_train, y_train)
    scores = model.predict_proba(X_test)[:, 1]
    print(f"{name:24s} ROC AUC {roc_auc_score(y_test, scores):.3f}  PR AUC {average_precision_score(y_test, scores):.3f}")
```

Output:

```text
Positive rate in test set: 0.053
Always guess base rate   ROC AUC 0.500  PR AUC 0.053
Logistic regression      ROC AUC 0.882  PR AUC 0.709
Random forest            ROC AUC 0.944  PR AUC 0.748
```

### 7.2 Code explanation

- predict_proba(X_test)[:, 1] keeps the score of the positive class. roc_auc_score needs scores and not hard labels.
- The baseline gives every row the same score so it cannot rank anything and lands exactly on 0.5.
- Both real models look strong by ROC AUC. Average precision is much lower because positives are rare and some negatives still outrank them. This is why imbalanced problems need both numbers.
- stratify=y keeps the 5 percent positive rate the same in train and test.

### 7.3 Best coding practices

- Always use predicted probabilities or decision scores and never final class labels when calculating AUC.
- Compute AUC on a held out set or with cross validation and never on the training data.
- For more than two classes pass the full probability matrix with multi_class set to ovr or ovo.
- Use AUC for quick model ranking but still inspect the full ROC curve for deeper understanding.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing the standard roc_auc_score function.
- XGBoost and LightGBM both supporting AUC directly as a built-in training evaluation metric.

### 8.2 Frameworks

Most classification frameworks and competition platforms report AUC as a standard evaluation metric.

### 8.3 Tools

Model leaderboard and comparison tools commonly rank candidate models by AUC score.

### 8.4 When to use each

Use AUC when you need one number to rank many models quickly. Use the full ROC curve when you need to understand behavior at a specific threshold.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Condenses the entire ROC curve into one easy-to-compare number.
- Works well for ranking and comparing many candidate models quickly.

### 9.2 Drawbacks

- Can look overly optimistic on severely imbalanced datasets just like the ROC curve it is built from.
- Ignores calibration. Two models with the same AUC can produce very different probabilities.
- Averages over every threshold including ones you would never use in production.
- Does not tell you which decision threshold to actually use.

### 9.3 Trade-offs

AUC gives an extremely convenient single summary. But it trades away the detailed threshold-specific information the full ROC curve provides.

### 9.4 Common mistakes

- Relying on AUC alone for a severely imbalanced dataset without checking other metrics too.
- Assuming a high AUC guarantees good performance at whatever threshold is actually used in production.

---

## 10. Best Practices

### 10.1 Industry standards

Use AUC for quick model comparison then dig into the ROC curve and other metrics before finalizing a production threshold.

### 10.2 Optimization techniques

Track AUC across model versions over time to catch any gradual decline in overall ranking quality.

### 10.3 Performance recommendations

Pair AUC with precision recall and the confusion matrix covered next for a complete evaluation picture.

---

## 11. Real Company Usage

### 11.1 Credit scoring

Banks and credit bureaus have long compared scorecards with the Gini coefficient which is simply 2 × AUC − 1. An AUC of 0.75 is a Gini of 0.50.

### 11.2 Kaggle Home Credit Default Risk

The Home Credit Default Risk competition on Kaggle scored loan default predictions by ROC AUC.

### 11.3 Kaggle IEEE-CIS Fraud Detection

The IEEE-CIS Fraud Detection competition on Kaggle used ROC AUC on card transactions where fraud is rare. It is a good public example of AUC on imbalanced data.

### 11.4 Medical diagnostics

Diagnostic accuracy studies for blood tests and imaging models commonly report AUC with a confidence interval so a new test can be compared with an existing one across all cut off values.

### 11.5 Click-through prediction

Research papers on ad click prediction such as those using the public Criteo dataset usually report AUC together with log loss. AUC checks the ranking and log loss checks the probabilities.

### 11.6 Gradient boosting libraries

XGBoost and LightGBM both accept auc as a built in evaluation metric and can stop training early when validation AUC stops improving.

### 11.7 Production architecture

Production model comparison pipelines commonly use AUC to automatically rank candidate models before deeper review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train several candidate classification models and rank them using AUC before picking a final one for deeper evaluation.

### 12.2 Step-by-step implementation

1. Load a binary classification dataset.
2. Fit several different classification models on the data.
3. Calculate AUC for each model.
4. Rank the models by AUC and select the top candidates for further review.

### 12.3 Production-ready approach

A production-ready approach uses AUC for initial model ranking then confirms the final choice with precision recall and the confusion matrix.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing predicted class labels instead of probabilities. The curve then has a single bend and the AUC collapses to the average of the true positive rate and true negative rate at one threshold. Another is passing column 0 of predict_proba which flips the score below 0.5.

### 13.2 Debugging techniques

If AUC looks surprisingly high first check for leakage such as a feature recorded after the outcome happened. Then on an imbalanced dataset check the precision-recall curve too since it can tell a very different story.

### 13.3 Monitoring

Monitor AUC in production since a declining trend often signals the model is losing its ability to separate classes well.

### 13.4 Logging

Log AUC alongside the ROC curve's raw points so the full curve can be reconstructed later if needed.

### 13.5 Security

AUC itself is harmless. The per customer scores you store to compute it are not. A credit risk or medical risk score is personal data so keep evaluation files under the same access rules as the training data.

### 13.6 Cost optimization

AUC is computationally cheap once the ROC curve points are already available.

---

## 14. Summary

### 14.1 Key takeaways

- AUC measures the area under the ROC curve as a single number between 0 and 1.
- It is the probability a model ranks a random positive above a random negative with ties counted as half.
- An AUC of 0.5 is random guessing and 1.0 is perfect separation. Below 0.5 usually means flipped scores.

### 14.2 Important points to remember

- Use AUC for quick convenient model ranking.
- Be cautious using it alone on severely imbalanced datasets.
- Always confirm with other metrics before choosing a production threshold.

### 14.3 Quick revision

AUC condenses the ROC curve into one number summarizing overall class separation quality. The next lesson covers the confusion matrix that breaks down every single type of prediction outcome in detail.

