# Precision

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/precision

Accuracy alone can hide serious problems especially on imbalanced data where one class is rare. Precision answers a more focused question: of everything the model predicted as positive how many of those predictions were actually correct?

![Predicted positives checked for how many were actually positive giving the precision score](../images/precision/1785842290152-277796395.png)

*This is exactly what precision measures: how trustworthy a positive prediction actually is.*

---

## 1. Introduction

### 1.1 What is it?

Precision measures out of everything a model predicted as positive what fraction was actually positive. As a formula precision = TP / (TP + FP) where TP is the number of true positives and FP the number of false positives. It is a number between 0 and 1.

### 1.2 Why does it exist?

Accuracy does not distinguish between different kinds of mistakes. A fraud model that wrongly blocks 50 good customers and one that misses 50 frauds can have the same accuracy. Precision exists to specifically measure how trustworthy a model's positive predictions are.

### 1.3 Why should you learn it?

Precision is critical whenever a false alarm is costly like flagging a legitimate transaction as fraud or a healthy patient as sick.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A spam filter that flags 100 emails as spam but 30 of them are actually legitimate has a precision problem. Users will lose important emails even if the filter's overall accuracy looks fine.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fraud detection team wants to avoid blocking legitimate customer transactions too often since each false alarm frustrates a real customer. Precision directly measures how often a fraud alert is actually correct.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without precision teams would have no direct way to measure how often a positive prediction turns out to be a false alarm.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Positive class | The class you care about detecting such as fraud spam or disease |
| True positive (TP) | A case correctly predicted as positive |
| False positive (FP) | A case incorrectly predicted as positive when it was actually negative |
| Confusion matrix | A 2 × 2 table counting TP FP true negatives and false negatives for a binary classifier |
| Positive predictive value | Another name for precision describing the same calculation |
| Decision threshold | The probability above which a model's score is turned into a positive prediction (0.5 by default) |

### 3.2 Fundamental principles

Precision divides the number of true positives by the total number of predictions the model labelled as positive whether correct or not. If a spam filter flags 100 emails and 70 really are spam then TP = 70 and FP = 30 so precision = 70 / 100 = 0.7.

![Counting predictions correctly called positive dividing by all predictions called positive and getting the precision score](../images/precision/1785750970171-328439507.png)

*This ratio is the entire calculation behind precision.*

### 3.3 Important components

- True positives the correctly identified positive cases.
- False positives the incorrectly flagged positive cases.
- The denominator made up of all positive predictions correct or not.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the model and collect all predictions labeled positive.
> - Count how many of those were actually correct the true positives.
> - Count how many were actually wrong the false positives.
> - Divide true positives by the sum of true and false positives.

### 4.2 Internal processing

Precision is read straight from the confusion matrix. Take the column of cases the model predicted as positive. Of those the true positives are the correct ones and the false positives are the wrong ones. True negatives and false negatives do not enter the formula at all which is why precision says nothing about missed cases.

### 4.3 Data flow

Predicted and actual labels are compared to separate true positives from false positives that are then combined into the precision ratio.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If a model predicts positive very often many of those predictions are likely to be wrong guesses. This drags precision down even if the model's overall accuracy still looks decent.

![A model predicting positive a lot many being actually wrong guesses and low precision even with decent accuracy](../images/precision/1785750971546-517882577.png)

*This tension is exactly why precision and accuracy can tell very different stories about the same model.*

### 5.2 Component interaction

- Precision uses the same confusion matrix counts as accuracy but only the predicted positive column.
- It directly trades off against recall covered next forming one of the most important relationships in classification evaluation.
- F1 score covered after recall combines precision and recall into a single number.

### 5.3 Scalability considerations

Precision is cheap to compute requiring only a count of true and false positives from the model's predictions.

### 5.4 Where it fits in production

Precision is closely monitored in production systems where false alarms carry a real cost like fraud detection or medical screening.

---

## 6. Examples

### 6.1 Beginner example

Calculate precision by hand for ten predictions from a spam classifier where 1 means spam.

```python
y_true = [1, 0, 1, 1, 0, 0, 1, 0, 0, 0]
y_pred = [1, 1, 1, 0, 0, 1, 1, 0, 0, 0]

tp = sum(1 for t, p in zip(y_true, y_pred) if t == 1 and p == 1)
fp = sum(1 for t, p in zip(y_true, y_pred) if t == 0 and p == 1)
precision = tp / (tp + fp)
print(tp, fp, precision)   # 3 2 0.6
```

The model flagged five emails and three of them were spam so precision is 0.6. In plain words four out of ten emails that land in the spam folder are actually genuine. That is a bad experience for users even though the model is right on 7 of the 10 emails overall.

### 6.2 Intermediate example

Precision for more than two classes is computed per class and then averaged. Macro averaging gives every class equal weight. Micro averaging pools all predictions together and for single-label problems it equals accuracy.

```python
from sklearn.metrics import precision_score

y_true = ["spam", "ham", "promo", "spam", "ham", "promo", "ham", "spam"]
y_pred = ["spam", "ham", "spam", "spam", "promo", "promo", "ham", "ham"]

print(precision_score(y_true, y_pred, average=None, labels=["spam", "ham", "promo"]).round(3))   # [0.667 0.667 0.5  ]
print(round(precision_score(y_true, y_pred, average="macro"), 3))   # 0.611
print(round(precision_score(y_true, y_pred, average="micro"), 3))   # 0.625
print(precision_score([1, 0, 1], [0, 0, 0], zero_division=0))        # 0.0
```

The last line shows an edge case. When a model predicts no positives at all TP + FP is 0 and precision is undefined. scikit-learn warns and returns 0 unless you set zero_division yourself so always check how many positive predictions were made before trusting a precision value.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fraud detection systems carefully track precision since blocking too many legitimate transactions as false alarms directly frustrates real customers.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that trains a fraud style classifier on imbalanced data and measures precision on a held-out test set at three decision thresholds.

```python
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import precision_score, recall_score

X, y = make_classification(n_samples=5000, n_features=10, weights=[0.95, 0.05], random_state=0)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
fraud_probability = model.predict_proba(X_test)[:, 1]

for threshold in [0.2, 0.5, 0.8]:
    predictions = (fraud_probability >= threshold).astype(int)
    print(threshold,
          round(precision_score(y_test, predictions), 3),
          round(recall_score(y_test, predictions), 3),
          int(predictions.sum()))
# 0.2 0.823 0.802 79
# 0.5 0.967 0.728 61
# 0.8 0.981 0.654 54
```

### 7.2 Code explanation

- make_classification creates data where only about 5 percent of cases are positive which is close to real fraud rates.
- precision_score counts TP and FP among the predictions and returns TP / (TP + FP). It treats label 1 as positive unless you pass pos_label.
- Raising the threshold from 0.2 to 0.8 makes the model flag fewer cases (79 down to 54) so precision rises from 0.823 to 0.981 while recall falls from 0.802 to 0.654.
- Always measure on data the model has not seen. Precision on training data is almost always too optimistic.

### 7.3 Best coding practices

- Always check which class is treated as positive since precision depends entirely on that choice.
- Report precision alongside recall since either one alone can be misleading.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing precision_score classification_report and precision_recall_curve.
- Keras offering keras.metrics.Precision as a built-in training metric.
- TorchMetrics providing precision metrics for PyTorch since core PyTorch does not ship one.

### 8.2 Frameworks

Most classification frameworks report precision as a standard evaluation metric alongside accuracy and recall.

### 8.3 Tools

Fraud and anomaly detection dashboards commonly track precision closely since false alarms have a direct business cost.

### 8.4 When to use each

Use precision when false positives are especially costly. Use recall covered next when false negatives are the bigger concern.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly measures how trustworthy a model's positive predictions are.
- Especially useful whenever false alarms carry a real cost.

### 9.2 Drawbacks

- Says nothing about how many actual positive cases the model missed.
- Can be gamed by a model that predicts positive very rarely only when extremely confident.

### 9.3 Trade-offs

Precision directly measures false alarm rate. But it trades away any insight into missed positive cases that recall covers instead.

### 9.4 Common mistakes

- Optimizing for precision alone and ending up with a model that misses most real positive cases.
- Reporting precision without clarifying which class was treated as positive.

---

## 10. Best Practices

### 10.1 Industry standards

Report precision alongside recall so both false alarms and missed cases are visible together.

### 10.2 Optimization techniques

Adjust the model's decision threshold to trade off precision against recall based on business priorities.

### 10.3 Performance recommendations

Use a precision-recall curve to see this trade-off across every possible threshold. scikit-learn's precision_recall_curve returns the precision and recall at each threshold so you can pick the lowest threshold that still meets your precision target.

---

## 11. Real Company Usage

### 11.1 Email spam filtering

Spam filters care a lot about precision because a genuine email sent to the spam folder may never be seen. Teams usually set the threshold so that only a tiny share of flagged mail is genuine.

### 11.2 Content moderation

OpenAI's 2022 paper on its moderation classifier reports results with precision recall and AUPRC per category. Wrongly removing safe content upsets users so precision is tracked next to recall.

### 11.3 Social media integrity

Large social platforms publish transparency reports that include how much removed content was restored after appeal. A high restore rate is a direct sign of low precision.

### 11.4 Search and recommendations

In search and recommendation the same idea appears as precision at K: of the top K results shown how many were relevant. It is a ranking metric built on exactly the same idea.

### 11.5 Payments fraud

Card and UPI fraud systems decline or hold suspicious payments. Every false positive is a genuine customer whose payment failed so these systems are tuned to a target precision before recall is pushed higher.

### 11.6 Security alerting

Security operations teams measure how many alerts turn out to be real incidents. Low precision leads to alert fatigue where analysts start ignoring alerts altogether.

### 11.7 Production architecture

Production alerting systems commonly tune their decision threshold specifically to hit a target precision level.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a fraud detection model and calculate precision to see how trustworthy its fraud alerts actually are.

### 12.2 Step-by-step implementation

1. Load a dataset with a rare positive class like fraud or disease.
2. Fit a classification model on the data.
3. Calculate precision for the positive class.
4. Discuss what the precision score means for real users affected by false alarms.

### 12.3 Production-ready approach

A production-ready approach tunes the decision threshold to hit a target precision level balancing false alarms against missed cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is calculating precision with the wrong class treated as positive producing a misleading score.

### 13.2 Debugging techniques

If precision looks unexpectedly low review a sample of false positives to understand what is confusing the model.

### 13.3 Monitoring

Monitor precision in production since a sudden drop often signals the model is producing more false alarms than before.

### 13.4 Logging

Log precision alongside recall for every model version to track the full trade-off over time.

### 13.5 Security

Attackers adapt to fraud and abuse models so precision measured on last month's data can be optimistic. Re-measure on recent labelled cases and keep the labelled evaluation data access controlled since it often contains sensitive customer records.

### 13.6 Cost optimization

Precision is computationally very cheap adding negligible cost to a model evaluation pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Precision measures how many of the model's positive predictions were actually correct.
- It is critical whenever false alarms carry a real cost.
- It says nothing about how many actual positive cases were missed.

### 14.2 Important points to remember

- Always check which class is treated as positive.
- Report precision alongside recall for a complete picture.
- Adjust the decision threshold to balance precision against recall.

### 14.3 Quick revision

Precision measures how trustworthy a model's positive predictions are but it ignores missed positive cases entirely. The next lesson covers recall that measures exactly how many of the true positives the model actually caught.

