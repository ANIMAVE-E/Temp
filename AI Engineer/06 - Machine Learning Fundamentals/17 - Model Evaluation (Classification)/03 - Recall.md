# Recall

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/recall

The previous lesson covered precision that measures how trustworthy a model's positive predictions are. Recall answers a different question: of all the actual positive cases that exist how many did the model actually catch?

![Actual positives checked for how many were correctly predicted giving the recall score](../images/recall/1785842291648-100101463.png)

*This is exactly what recall measures: how many of the genuinely positive cases the model actually caught.*

---

## 1. Introduction

### 1.1 What is it?

Recall measures out of all the actual positive cases in the data what fraction the model successfully identified. As a formula recall = TP / (TP + FN) where TP is the number of true positives and FN the number of false negatives (real positives the model missed). It is a number between 0 and 1.

### 1.2 Why does it exist?

Precision does not say anything about missed positive cases. A model can be right every time it says positive and still miss most of the real positives. Recall exists specifically to measure how completely a model catches every real positive.

### 1.3 Why should you learn it?

Recall is critical whenever missing a real positive case is dangerous like missing a disease diagnosis or a genuine security threat.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cancer screening test that misses 40 out of 100 actual cancer cases has a serious recall problem even if every positive result it does give turns out correct.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A security team wants to catch as many genuine threats as possible even if that means a few extra false alarms along the way. Recall directly measures how completely real threats are being caught.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without recall teams would have no direct way to measure how many real positive cases a model is silently missing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| True positive (TP) | A real positive case the model correctly identified |
| False negative (FN) | A real positive case the model missed and labelled negative |
| Confusion matrix | A 2 × 2 table counting TP FP true negatives and FN for a binary classifier |
| Sensitivity | Another name for recall common in medical contexts |
| True positive rate | Another name for recall used on ROC curves |
| Specificity | The recall of the negative class: TN / (TN + FP) |

### 3.2 Fundamental principles

Recall divides the number of true positives by the total number of actual positive cases which includes both the ones caught and the ones missed. If 100 patients really have a disease and the test flags 60 of them then TP = 60 and FN = 40 so recall = 60 / 100 = 0.6.

![Counting actual positives correctly caught dividing by all actual positives that exist and getting the recall score](../images/recall/1785751038765-195112654.png)

*This ratio captures exactly how completely a model catches the real positive cases.*

### 3.3 Important components

- True positives the correctly caught real positive cases.
- False negatives the real positive cases the model missed entirely.
- The denominator made up of every actual positive case caught or not.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify every actual positive case in the data.
> - Count how many of those the model correctly caught the true positives.
> - Count how many it missed the false negatives.
> - Divide true positives by the sum of true positives and false negatives.

### 4.2 Internal processing

Recall is read straight from the confusion matrix. Take the row of cases that are actually positive. The true positives are the ones the model caught and the false negatives are the ones it missed. False positives do not enter the formula at all which is why recall says nothing about false alarms.

### 4.3 Data flow

Predicted and actual labels are compared to separate true positives from false negatives that are then combined into the recall ratio.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If a model rarely predicts positive at all many real positive cases will slip through undetected. This drags recall down even if the few positive predictions it does make are highly precise.

![A model rarely predicting positive many real positives slipping through undetected and low recall even with high precision](../images/recall/1785751040184-117268361.png)

*This tension between precision and recall is one of the most important ideas in all of classification evaluation.*

### 5.2 Component interaction

- Recall uses the same confusion matrix counts as precision but reads the actual positive row instead of the predicted positive column.
- It directly trades off against precision covered in the previous lesson forming a central tension in model tuning.
- F1 score covered next combines precision and recall into a single balanced number.

### 5.3 Scalability considerations

Recall is cheap to compute requiring only a count of true positives and false negatives from the model's predictions.

### 5.4 Where it fits in production

Recall is closely monitored in production systems where missing a real positive case is dangerous like medical or security screening.

---

## 6. Examples

### 6.1 Beginner example

Calculate recall by hand for ten patients where 1 means the patient has the disease.

```python
y_true = [1, 0, 1, 1, 0, 0, 1, 0, 1, 0]
y_pred = [1, 0, 0, 1, 0, 1, 0, 0, 1, 0]

tp = sum(1 for t, p in zip(y_true, y_pred) if t == 1 and p == 1)
fn = sum(1 for t, p in zip(y_true, y_pred) if t == 1 and p == 0)
recall = tp / (tp + fn)
print(tp, fn, recall)   # 3 2 0.6
```

Five patients have the disease and the model caught three of them so recall is 0.6. Two sick patients were sent home as healthy. In screening that is usually far worse than the one healthy patient who was flagged and later cleared by a follow-up test.

### 6.2 Intermediate example

Recall is easy to game and is computed per class when there are more than two classes. The code below shows both. Predicting positive for everyone gives perfect recall with poor precision. For several classes macro recall averages the recall of each class and that is exactly what balanced accuracy is.

```python
from sklearn.metrics import recall_score, precision_score, balanced_accuracy_score

y_true = [1, 0, 1, 1, 0, 0, 1, 0, 1, 0]
always_positive = [1] * 10
print(recall_score(y_true, always_positive), precision_score(y_true, always_positive))   # 1.0 0.5

y_true_3 = ["cat", "dog", "bird", "cat", "dog", "bird", "dog", "cat"]
y_pred_3 = ["cat", "dog", "cat", "cat", "bird", "bird", "dog", "dog"]
print(recall_score(y_true_3, y_pred_3, average=None, labels=["cat", "dog", "bird"]).round(3))   # [0.667 0.667 0.5  ]
print(round(recall_score(y_true_3, y_pred_3, average="macro"), 3))   # 0.611
print(round(balanced_accuracy_score(y_true_3, y_pred_3), 3))        # 0.611
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Medical screening systems are tuned specifically for high recall since missing a real disease case is far more dangerous than a false alarm that gets ruled out later.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that trains a screening style classifier on imbalanced data and shows how lowering the decision threshold raises recall on a held-out test set.

```python
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import recall_score, precision_score

X, y = make_classification(n_samples=5000, n_features=10, weights=[0.95, 0.05], flip_y=0.02, random_state=1)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
disease_probability = model.predict_proba(X_test)[:, 1]

for threshold in [0.5, 0.3, 0.1]:
    predictions = (disease_probability >= threshold).astype(int)
    print(threshold,
          round(recall_score(y_test, predictions), 3),
          round(precision_score(y_test, predictions), 3))
# 0.5 0.282 0.774
# 0.3 0.471 0.645
# 0.1 0.647 0.301
```

### 7.2 Code explanation

- With the default threshold of 0.5 the model catches only 28 percent of the sick patients even though its precision is 0.774. This is typical when the positive class is rare.
- Lowering the threshold to 0.1 raises recall to 0.647 but precision falls to 0.301 because many more healthy people are flagged.
- recall_score treats label 1 as positive unless you pass pos_label so check that the positive class is the one you care about.
- Always measure on data the model has not seen. Recall on training data is almost always too optimistic.

### 7.3 Best coding practices

- Always check which class is treated as positive since recall depends entirely on that choice.
- Report recall alongside precision since either one alone can be misleading.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing recall_score balanced_accuracy_score and classification_report.
- Keras offering keras.metrics.Recall as a built-in training metric.
- TorchMetrics providing recall metrics for PyTorch since core PyTorch does not ship one.

### 8.2 Frameworks

Most classification frameworks report recall as a standard evaluation metric alongside accuracy and precision.

### 8.3 Tools

Medical and security screening dashboards commonly track recall closely since missed cases carry serious consequences.

### 8.4 When to use each

Use recall when missing a real positive case is especially costly. Use precision when false alarms are the bigger concern.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly measures how completely a model catches real positive cases.
- Especially useful whenever missed cases carry a serious cost.

### 9.2 Drawbacks

- Says nothing about how many false alarms the model produces.
- Can be gamed by a model that predicts positive very often catching everything but with many false alarms.

### 9.3 Trade-offs

Recall directly measures missed case rate. But it trades away any insight into false alarms that precision covers instead.

### 9.4 Common mistakes

- Optimizing for recall alone and ending up with a model that produces too many false alarms.
- Reporting recall without clarifying which class was treated as positive.

---

## 10. Best Practices

### 10.1 Industry standards

Report recall alongside precision so both missed cases and false alarms are visible together.

### 10.2 Optimization techniques

Adjust the model's decision threshold to trade off recall against precision based on business priorities.

### 10.3 Performance recommendations

Use a precision-recall curve to see this trade-off across every possible threshold. scikit-learn's precision_recall_curve returns precision and recall at each threshold so you can pick the highest threshold that still meets your recall target.

---

## 11. Real Company Usage

### 11.1 Medical screening

Screening tests are judged first on sensitivity which is recall under its medical name. Doctors accept extra false alarms because a positive screen is followed by a more precise confirmatory test.

### 11.2 Content safety

OpenAI's 2022 paper on its moderation classifier reports precision and recall for each harmful category. For the most severe categories missing harmful content is the bigger risk so recall gets more weight.

### 11.3 Search and retrieval

In retrieval-augmented generation the retriever must first find the right passages. If recall is low the language model never sees the answer so recall at K is the first metric teams check.

### 11.4 Legal and compliance review

In document review for legal cases missing a relevant document can be costly so review tools are tuned for high recall and humans remove the false positives.

### 11.5 Payments fraud

Every fraud case a payments model misses is direct money lost. Fraud teams therefore track how much fraud value is caught as well as how many cases.

### 11.6 Security threat detection

A missed intrusion can be very expensive so detection rules are often tuned for high recall and a second layer of triage handles the extra alerts.

### 11.7 Production architecture

Production alerting systems commonly tune their decision threshold specifically to hit a target recall level.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a disease detection model and calculate recall to see how completely it catches actual positive cases.

### 12.2 Step-by-step implementation

1. Load a dataset with a rare positive class like disease or fraud.
2. Fit a classification model on the data.
3. Calculate recall for the positive class.
4. Discuss what the recall score means for cases the model might be missing.

### 12.3 Production-ready approach

A production-ready approach tunes the decision threshold to hit a target recall level balancing missed cases against false alarms.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is calculating recall with the wrong class treated as positive producing a misleading score.

### 13.2 Debugging techniques

If recall looks unexpectedly low review a sample of false negatives to understand what kind of cases the model is missing.

### 13.3 Monitoring

Monitor recall in production since a sudden drop often signals the model is missing more real positive cases than before.

### 13.4 Logging

Log recall alongside precision for every model version to track the full trade-off over time.

### 13.5 Security

Attackers try to slip past detection models so recall measured on old labelled data can be optimistic. Re-test on recent cases including known evasion attempts and keep labelled evaluation data access controlled since it often contains sensitive records.

### 13.6 Cost optimization

Recall is computationally very cheap adding negligible cost to a model evaluation pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Recall measures how many of the actual positive cases the model successfully caught.
- It is critical whenever missing a real positive case is dangerous.
- It says nothing about how many false alarms the model produces.

### 14.2 Important points to remember

- Always check which class is treated as positive.
- Report recall alongside precision for a complete picture.
- Adjust the decision threshold to balance recall against precision.

### 14.3 Quick revision

Recall measures how completely a model catches real positive cases but it ignores false alarms entirely. Precision and recall often pull in opposite directions. The next lesson covers F1 score that combines both into a single balanced number.

