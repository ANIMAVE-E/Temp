# F1 Score

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/f1-score

Precision and recall often pull in opposite directions. F1 score combines both into a single balanced number so you do not have to compare two separate scores every time.

![Precision and recall combined through their harmonic mean into the F1 score](../images/f1-score/1785842293068-953800162.png)

*This is exactly what F1 score does: it balances precision and recall into a single combined number.*

---

## 1. Introduction

### 1.1 What is it?

F1 score is the harmonic mean of precision (P) and recall (R): F1 = 2 × P × R / (P + R). Written with confusion matrix counts it is F1 = 2TP / (2TP + FP + FN). It is a number between 0 and 1 and it is 1 only when both precision and recall are 1.

### 1.2 Why does it exist?

Comparing models on two separate numbers precision and recall is inconvenient. F1 score exists to summarize both into one easily comparable figure.

### 1.3 Why should you learn it?

F1 score is one of the most commonly reported classification metrics especially for imbalanced problems where both false alarms and missed cases matter.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team comparing two spam filters one with high precision but low recall and another with the opposite wants one number to decide which is better overall. F1 score gives exactly this single comparison point.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A manager tracking model performance across many releases wants one clear number that captures both false alarms and missed cases together. F1 score fits this need well.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without F1 score comparing models with different precision-recall trade-offs would require constantly juggling two separate numbers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Harmonic mean | An average that leans toward the smaller of two numbers |
| Balanced metric | A metric that considers both false alarms and missed cases together |
| F-beta score | A more general version of F1 that lets you weight precision or recall more heavily |

### 3.2 Fundamental principles

The harmonic mean pulls the result toward whichever of precision or recall is lower. With precision 0.9 and recall 0.1 the simple average is 0.5 but F1 is only 0.18. A model cannot hide a terrible recall behind a great precision or the other way round.

```python
precision, recall = 0.9, 0.1
simple_average = (precision + recall) / 2
f1 = 2 * precision * recall / (precision + recall)
print(simple_average, round(f1, 3))   # 0.5 0.18

tp, fp, fn = 30, 10, 20
p = tp / (tp + fp)
r = tp / (tp + fn)
print(round(p, 3), round(r, 3), round(2 * p * r / (p + r), 3), round(2 * tp / (2 * tp + fp + fn), 3))   # 0.75 0.6 0.667 0.667
```

![Taking precision and recall combining them with the harmonic mean and getting a balanced F1 score](../images/f1-score/1785751120997-61874472.png)

*This harmonic mean step is what makes F1 score sensitive to whichever of the two metrics is weaker.*

### 3.3 Important components

- Precision TP / (TP + FP) feeding directly into the F1 calculation.
- Recall TP / (TP + FN) feeding into the calculation alongside precision.
- The harmonic mean the specific averaging method that makes F1 score behave the way it does. Note that true negatives never appear so F1 ignores how well the negative class is handled.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate precision for the model.
> - Calculate recall for the model.
> - Combine both using the harmonic mean formula.
> - Interpret the resulting F1 score as a single balanced measure.

### 4.2 Internal processing

Internally F1 score reuses the same true positive false positive and false negative counts that precision and recall are built from.

### 4.3 Data flow

Predicted and actual labels flow into precision and recall calculations that are then combined by the harmonic mean into the final F1 score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If precision is high but recall is very low the harmonic mean pulls the F1 score toward the weaker recall value. This is what makes F1 score refuse to reward a model that is lopsided in only one direction.

![Precision being high while recall is very low the harmonic mean pulling toward the weaker one and F1 score staying low overall](../images/f1-score/1785751122315-896543361.png)

*This behavior is exactly why F1 score is considered a fairer single summary than a simple average of precision and recall.*

### 5.2 Component interaction

- F1 score directly combines precision and recall.
- Each decision threshold gives one point on the precision-recall curve and one F1 value so you can choose the threshold with the best F1.
- ROC curves and ROC AUC look at performance across all thresholds instead of at one chosen threshold.

### 5.3 Scalability considerations

F1 score is cheap to compute since it only combines two already-calculated numbers using a simple formula.

### 5.4 Where it fits in production

F1 score is a common headline metric in production model evaluation reports especially for imbalanced classification problems.

---

## 6. Examples

### 6.1 Beginner example

Compare two lopsided models on ten cases with F1 and with the F-beta score. F-beta = (1 + β²) × P × R / (β² × P + R). β = 2 weights recall more and β = 0.5 weights precision more.

```python
from sklearn.metrics import f1_score, fbeta_score

y_true = [1, 1, 1, 1, 0, 0, 0, 0, 0, 0]
model_a = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0]
model_b = [1, 1, 1, 1, 1, 1, 1, 0, 0, 0]

for name, pred in [("A", model_a), ("B", model_b)]:
    print(name,
          round(f1_score(y_true, pred), 3),
          round(fbeta_score(y_true, pred, beta=2), 3),
          round(fbeta_score(y_true, pred, beta=0.5), 3))
# A 0.4 0.294 0.625
# B 0.727 0.87 0.625
```

Model A has perfect precision but recall of only 0.25. Model B catches every positive but with precision 0.571. F1 prefers B and F2 prefers B even more strongly. With F0.5 the two models tie at 0.625 because the extra weight on precision exactly balances B's higher recall here.

### 6.2 Intermediate example

For more than two classes F1 is computed per class and averaged. Macro F1 gives every class equal weight so rare classes count fully. Weighted F1 weights each class by how often it appears. Micro F1 pools all predictions and for single-label problems equals accuracy.

```python
from sklearn.metrics import f1_score

y_true = ["spam", "ham", "promo", "spam", "ham", "promo", "ham", "spam"]
y_pred = ["spam", "ham", "spam", "spam", "promo", "promo", "ham", "ham"]
for avg in ["macro", "micro", "weighted"]:
    print(avg, round(f1_score(y_true, y_pred, average=avg), 3))
# macro 0.611
# micro 0.625
# weighted 0.625
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Public benchmarks use F1 in several forms. The CoNLL-2003 named entity recognition task is scored with entity-level F1 and the SQuAD question answering benchmark reports token-level F1 next to exact match.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that trains a classifier on imbalanced data reports precision recall and F1 on a held-out test set and then finds the threshold that gives the best F1.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import f1_score, precision_score, recall_score, precision_recall_curve

X, y = make_classification(n_samples=5000, n_features=10, weights=[0.9, 0.1], flip_y=0.02, random_state=3)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
predictions = model.predict(X_test)
print("Precision:", round(precision_score(y_test, predictions), 3))   # Precision: 0.986
print("Recall:", round(recall_score(y_test, predictions), 3))         # Recall: 0.875
print("F1 Score:", round(f1_score(y_test, predictions), 3))           # F1 Score: 0.927

scores = model.predict_proba(X_test)[:, 1]
precision, recall, thresholds = precision_recall_curve(y_test, scores)
f1_values = 2 * precision[:-1] * recall[:-1] / (precision[:-1] + recall[:-1] + 1e-12)
best = int(np.argmax(f1_values))
print("Best threshold:", round(float(thresholds[best]), 2), "F1:", round(float(f1_values[best]), 3))   # Best threshold: 0.43 F1: 0.935
```

### 7.2 Code explanation

- f1_score counts TP FP and FN from the predictions and applies 2TP / (2TP + FP + FN).
- F1 (0.927) sits between precision (0.986) and recall (0.875) but closer to the lower one as the harmonic mean should.
- precision_recall_curve gives precision and recall at every threshold so F1 can be computed for each and the best one picked. Here moving the threshold from 0.5 to 0.43 lifts F1 to 0.935.
- Pick the threshold on a validation set and report F1 on a separate test set or the result will be slightly optimistic.

### 7.3 Best coding practices

- Report F1 score alongside precision and recall individually not as a total replacement for them.
- Consider the F-beta score if you specifically need to weight precision or recall more heavily.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing f1_score fbeta_score and classification_report.
- Keras offering keras.metrics.F1Score and FBetaScore as built-in metrics.
- TorchMetrics providing F1 metrics for PyTorch since core PyTorch does not ship one.
- Hugging Face evaluate offering ready made F1 and SQuAD style metrics for NLP tasks.

### 8.2 Frameworks

Most classification frameworks and benchmark leaderboards report F1 score as a standard evaluation metric.

### 8.3 Tools

Model comparison dashboards commonly use F1 score as the single headline number for ranking imbalanced classification models.

### 8.4 When to use each

Use F1 score when you need one balanced number. Use precision or recall individually when one type of mistake matters far more than the other.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines precision and recall into one convenient comparable number.
- Penalizes models that are lopsided doing well on only one of the two metrics.

### 9.2 Drawbacks

- Hides whether a low score comes from poor precision poor recall or both.
- Treats precision and recall as equally important that is not always true for every business problem.

### 9.3 Trade-offs

F1 score gives a convenient single number. But it trades away the detailed view that looking at precision and recall separately provides.

### 9.4 Common mistakes

- Reporting F1 score alone without checking the underlying precision and recall values.
- Using plain F1 score when the business problem actually cares more about one metric than the other.

---

## 10. Best Practices

### 10.1 Industry standards

Report F1 score alongside precision and recall so the full picture is always visible.

### 10.2 Optimization techniques

Use the F-beta score to shift the balance toward precision or recall when the business problem calls for it.

### 10.3 Performance recommendations

Track F1 score over time across model versions to catch any regression in the precision-recall balance.

---

## 11. Real Company Usage

### 11.1 Named entity recognition

NER systems are compared with entity-level F1 where an entity counts as correct only if both its span and type match. This has been the standard since the CoNLL shared tasks.

### 11.2 Question answering

SQuAD style evaluation compares the words of a predicted answer with the reference answer and reports token-level F1 so partly correct answers get partial credit. The code in section 11.7 shows how it works.

### 11.3 Content moderation

Moderation classifiers have rare positive classes so teams report F1 or the precision-recall curve per category rather than accuracy which would look high even for a useless model.

### 11.4 Information extraction

Invoice and document extraction tools are often scored with field-level F1 so both missing fields and wrongly extracted fields lower the score.

### 11.5 Fraud and anomaly detection

When both blocked genuine customers and missed fraud matter F1 or an F-beta score with the business's preferred β is a common single number for comparing models.

### 11.6 Medical text classification

Clinical NLP papers usually report per-class and macro F1 so that rare diagnoses are not drowned out by common ones.

### 11.7 Token-level F1 for generated text

For generated text the same formula is applied to words. Precision is the share of predicted words found in the reference and recall is the share of reference words found in the prediction.

```python
from collections import Counter

def token_f1(prediction, reference):
    pred_tokens = prediction.lower().split()
    ref_tokens = reference.lower().split()
    common = Counter(pred_tokens) & Counter(ref_tokens)
    overlap = sum(common.values())
    if overlap == 0:
        return 0.0
    precision = overlap / len(pred_tokens)
    recall = overlap / len(ref_tokens)
    return 2 * precision * recall / (precision + recall)

print(round(token_f1("the capital is New Delhi", "New Delhi"), 3))   # 0.571
print(round(token_f1("Delhi", "New Delhi"), 3))                      # 0.667
```

The longer answer contains the full reference but is penalised for three extra words while the short answer is penalised for missing one word. Official SQuAD scoring also removes punctuation and articles such as the before comparing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a classification model and calculate F1 score alongside precision and recall to see how they relate.

### 12.2 Step-by-step implementation

1. Load a dataset with an imbalanced positive class.
2. Fit a classification model on the data.
3. Calculate precision recall and F1 score.
4. Discuss how the F1 score reflects the balance between the other two.

### 12.3 Production-ready approach

A production-ready approach tracks F1 score as a headline metric while keeping precision and recall visible for deeper debugging.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is treating a moderate F1 score as automatically fine without checking whether it hides very poor precision or recall.

### 13.2 Debugging techniques

If F1 score drops always check precision and recall individually to identify which one is actually driving the change.

### 13.3 Monitoring

Monitor F1 score in production alongside its two components so a drop can be traced back to its source quickly.

### 13.4 Logging

Log F1 score precision and recall together for every model version to make debugging easier.

### 13.5 Security

F1 can hide a security problem. A fraud or abuse model can keep the same F1 while attackers shift to the cases it misses. Track recall on known attack patterns separately and keep labelled evaluation data access controlled.

### 13.6 Cost optimization

F1 score is computationally very cheap adding negligible cost on top of precision and recall.

---

## 14. Summary

### 14.1 Key takeaways

- F1 score is the harmonic mean of precision and recall.
- It penalizes models that do well on only one of the two metrics.
- It hides whether a low score comes from poor precision poor recall or both.

### 14.2 Important points to remember

- Always check precision and recall individually alongside F1 score.
- Use F-beta score to weight one metric more heavily when needed.
- F1 score is especially useful for imbalanced classification problems.

### 14.3 Quick revision

F1 score combines precision and recall into one balanced number using the harmonic mean and penalises models that are lopsided. Use F-beta when one kind of mistake matters more and always look at precision and recall next to it.

