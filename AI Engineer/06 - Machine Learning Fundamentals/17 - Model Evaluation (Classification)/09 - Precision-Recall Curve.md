# Precision-Recall Curve

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/precision-recall-curve

The previous lesson covered the ROC curve which plots true positive rate against false positive rate across every threshold. The precision-recall curve uses the same threshold sweep but plots precision against recall. That keeps the focus on the positive class which matters most when positives are rare.

![Every possible threshold plotted as precision against recall to form the precision recall curve](../images/precision-recall-curve/1785842300962-141960885.png)

*This is exactly what the precision recall curve shows: how precision and recall trade off against each other across thresholds.*

---

## 1. Introduction

### 1.1 What is it?

The precision-recall curve plots a classifier's precision on the vertical axis against its recall on the horizontal axis at every decision threshold. Precision asks how many flagged cases were really positive. Recall asks how many real positives were caught. The curve shows how much precision you lose as you push recall higher.

### 1.2 Why does it exist?

On imbalanced data the ROC curve can look excellent while the model is still poor at its real job. The false positive rate divides false alarms by the huge number of negatives so even hundreds of false alarms look like a tiny rate. Precision divides false alarms by the number of flagged cases instead so the same false alarms show up clearly. The precision-recall curve exists to give that honest picture.

### 1.3 Why should you learn it?

Most valuable detection problems are imbalanced. Fraud in UPI payments or defects on a factory line or a rare disease in screening all have far fewer positives than negatives. For these problems the precision-recall curve and its summary number average precision are usually the charts that decide whether a model ships.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A fraud detection team looking only at the ROC curve might believe their model is excellent since fraud is rare and true negatives are easy to get right. The precision-recall curve reveals how the model actually performs on the fraud cases that matter most.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team choosing a decision threshold for a rare-disease screening tool wants to see the exact trade-off between catching real cases and generating false alarms. The precision-recall curve shows this trade-off directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the precision-recall curve teams working with rare positive classes could be misled by an overly optimistic ROC curve.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Precision | TP divided by everything flagged positive. How trustworthy an alert is |
| Recall | TP divided by all actual positives. How many real cases were caught |
| Baseline | The precision of random guessing which equals the share of positives in the data. It is a horizontal line on the chart |
| Average precision (AP) | A single number summarising the curve. Higher is better and the random baseline is the positive share |
| Operating point | The one threshold you finally deploy which is one point on the curve |

### 3.2 Fundamental principles

The curve puts recall on the horizontal axis and precision on the vertical axis. A high threshold flags only the most confident cases so recall is low and precision is usually high. Lowering the threshold catches more positives and recall rises but more false alarms creep in and precision usually falls. Unlike recall precision does not always move in one direction so the curve can zig zag.

The random baseline is very different from the ROC curve. On ROC random guessing is the diagonal no matter the data. On a precision-recall chart random guessing is a flat line at the positive share. If 2% of transactions are fraud a random model has precision 0.02. That is why an average precision of 0.17 can be a real improvement on rare data even though it looks small.

![The x axis showing recall the y axis showing precision and together tracing the precision-recall curve](../images/precision-recall-curve/1785751501764-234252193.png)

*These two axes deliberately ignore true negatives keeping the focus entirely on the positive class.*

### 3.3 Important components

- Precision on the vertical axis.
- Recall on the horizontal axis.
- The threshold sweep that traces the curve just like the ROC curve.
- The random baseline line at the positive share which every useful model must beat.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the model's predicted probabilities or scores.
> - Sort examples by score and use each distinct score as a threshold.
> - At each threshold calculate precision and recall.
> - Plot recall on the x axis and precision on the y axis.
> - Draw the baseline at the positive share and pick an operating point.

### 4.2 Internal processing

Internally scikit-learn sorts the scores once and walks down the list counting true and false positives as the threshold drops. precision_recall_curve returns one more precision and recall value than thresholds. The extra last point is precision 1 and recall 0 which anchors the curve on the left edge and has no threshold.

### 4.3 Data flow

Predicted scores and actual labels go in. Three arrays come out: precision and recall and thresholds. You plot the curve and you also compute average precision with average_precision_score. Average precision is a weighted mean of precision at each threshold where the weight is the increase in recall at that step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

On severely imbalanced data the ROC curve can look overly optimistic since true negatives are easy to get right when negatives dominate the dataset. The precision-recall curve instead shows the model's real struggle with the rare positive class.

![Severely imbalanced data making the ROC curve look overly optimistic with the precision-recall curve showing the real struggle](../images/precision-recall-curve/1785751503268-65808423.png)

*This difference is exactly why the precision-recall curve is preferred for rare-event detection problems.*

### 5.2 Component interaction

- Precision and recall come from the Evaluation Metrics module of the Statistics & Probability course and from the confusion matrix lesson.
- It complements the ROC curve from the previous lesson and gives a more honest view on imbalanced data.
- The learning curve in the next lesson moves from judging one model to asking whether more training data would help.

### 5.3 Scalability considerations

Building a precision-recall curve requires sorting predictions by probability that is cheap even for fairly large datasets.

### 5.4 Where it fits in production

The precision-recall curve is commonly used during model development for imbalanced classification problems before a final decision threshold is chosen.

---

## 6. Examples

### 6.1 Beginner example

Use the same eight scores as the ROC lesson so you can compare the two views.

```python
from sklearn.metrics import precision_recall_curve

actual = [0, 0, 1, 0, 1, 0, 1, 1]
scores = [0.10, 0.30, 0.35, 0.40, 0.60, 0.70, 0.80, 0.90]

precision, recall, thresholds = precision_recall_curve(actual, scores)
for t, p, r in zip(thresholds, precision, recall):
    print(f"threshold {t:.2f}  precision {p:.2f}  recall {r:.2f}")
print(f"final point     precision {precision[-1]:.2f}  recall {recall[-1]:.2f}")
```

Output:

```text
threshold 0.10  precision 0.50  recall 1.00
threshold 0.30  precision 0.57  recall 1.00
threshold 0.35  precision 0.67  recall 1.00
threshold 0.40  precision 0.60  recall 0.75
threshold 0.60  precision 0.75  recall 0.75
threshold 0.70  precision 0.67  recall 0.50
threshold 0.80  precision 1.00  recall 0.50
threshold 0.90  precision 1.00  recall 0.25
final point     precision 1.00  recall 0.00
```

Notice that precision goes up and down as the threshold rises. Moving from 0.35 to 0.40 drops a positive and keeps a negative so precision falls from 0.67 to 0.60. This zig zag is normal.

### 6.2 Intermediate example

A chart is the start of a decision. This example uses the imbalanced data from section 7 and prints precision and recall at a few candidate thresholds so a fraud team can see what each choice costs.

```python
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import precision_score, recall_score
from sklearn.model_selection import train_test_split

X, y = make_classification(n_samples=20000, n_features=10, n_informative=4, weights=[0.98], flip_y=0, class_sep=1.2, random_state=1)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=1)
scores = LogisticRegression(max_iter=1000).fit(X_train, y_train).predict_proba(X_test)[:, 1]

for threshold in [0.02, 0.05, 0.10, 0.20, 0.50]:
    flagged = (scores >= threshold).astype(int)
    p = precision_score(y_test, flagged, zero_division=0)
    r = recall_score(y_test, flagged)
    print(f"threshold {threshold:.2f}  flagged {flagged.sum():4d}  precision {p:.2f}  recall {r:.2f}")
```

Output:

```text
threshold 0.02  flagged 1033  precision 0.11  recall 0.93
threshold 0.05  flagged  482  precision 0.18  recall 0.72
threshold 0.10  flagged  250  precision 0.20  recall 0.42
threshold 0.20  flagged   90  precision 0.18  recall 0.13
threshold 0.50  flagged   14  precision 0.00  recall 0.00
```

The default threshold of 0.5 catches nothing on this rare class. A threshold of 0.05 catches 72% of fraud but only about 1 in 5 alerts is real. Whether that is acceptable depends on how many alerts the review team can check each day.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fraud detection and rare disease screening teams commonly rely on the precision-recall curve since it gives a far more honest view of performance than the ROC curve on their naturally imbalanced data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on data where only 2% of rows are positive. It prints ROC AUC and average precision side by side and draws the precision-recall curve with the random baseline.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import PrecisionRecallDisplay, average_precision_score, roc_auc_score
from sklearn.model_selection import train_test_split

X, y = make_classification(n_samples=20000, n_features=10, n_informative=4, weights=[0.98], flip_y=0, class_sep=1.2, random_state=1)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=1)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
scores = model.predict_proba(X_test)[:, 1]

base_rate = y_test.mean()
print(f"Fraud share in test set: {base_rate:.3f}")
print(f"ROC AUC:           {roc_auc_score(y_test, scores):.3f}")
print(f"Average precision: {average_precision_score(y_test, scores):.3f}")

fig, ax = plt.subplots(figsize=(5, 5))
PrecisionRecallDisplay.from_predictions(y_test, scores, name="Logistic regression", ax=ax)
ax.axhline(base_rate, linestyle="--", color="grey", label=f"Random guess ({base_rate:.3f})")
ax.legend(loc="upper right")
fig.savefig("precision_recall_curve.png", dpi=150)
```

Output:

```text
Fraud share in test set: 0.020
ROC AUC:           0.940
Average precision: 0.171
```

### 7.2 Code explanation

- weights 0.98 makes only 2% of rows positive which is typical of fraud data.
- ROC AUC is 0.94 which sounds excellent.
- Average precision is only 0.171. It beats the random baseline of 0.02 by more than 8 times but it shows that most alerts at useful recall levels will be false alarms.
- PrecisionRecallDisplay.from_predictions draws the curve and axhline draws the baseline at the positive share.

### 7.3 Best coding practices

- Prefer the precision-recall curve over the ROC curve for imbalanced classification problems.
- Always use predicted probabilities and not final class labels.
- Draw the baseline at the positive share so readers can judge the curve.
- Report average precision from average_precision_score and do not compute the area with the trapezoid rule because straight lines between PR points are too optimistic.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn which provides precision_recall_curve and average_precision_score and PrecisionRecallDisplay.
- Matplotlib for custom charts and Plotly for interactive curves in dashboards.

### 8.2 Frameworks

Most machine learning frameworks and evaluation libraries include precision-recall curve plotting as a standard built-in tool.

### 8.3 Tools

Fraud and anomaly detection dashboards commonly include a precision-recall curve visualization for evaluating imbalanced classifiers.

### 8.4 When to use each

Use the precision-recall curve for imbalanced datasets. Use the ROC curve covered earlier for roughly balanced datasets.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a more honest view of performance on imbalanced datasets than the ROC curve.
- Focuses specifically on the positive class that is usually the class that matters most.

### 9.2 Drawbacks

- Less familiar to some audiences than the ROC curve.
- Its baseline changes with the positive share so curves from datasets with different imbalance cannot be compared directly.
- Needs predicted probabilities or scores.

### 9.3 Trade-offs

The precision-recall curve gives a more honest view on imbalanced data. But it trades away the ROC curve's broader familiarity and its consideration of true negatives.

### 9.4 Common mistakes

- Relying only on the ROC curve for a severely imbalanced classification problem.
- Building the curve from final class labels instead of predicted probabilities.

---

## 10. Best Practices

### 10.1 Industry standards

Use the precision-recall curve as the primary evaluation chart for any rare-event detection problem.

### 10.2 Optimization techniques

Pick a decision threshold from a point on the precision-recall curve that best matches your specific false alarm and missed case tolerance.

### 10.3 Performance recommendations

Report both the ROC curve and precision-recall curve together when the audience is unsure which one to trust for a given dataset.

---

## 11. Real Company Usage

### 11.1 Fraud detection

Fraud is a small fraction of payments so fraud teams care about how many alerts are real at a given recall. The precision-recall curve answers that directly.

### 11.2 Information retrieval

Precision and recall came from search and information retrieval research. Precision-recall curves have been used to compare search systems for decades and average precision is the base of the MAP metric used for ranking.

### 11.3 Object detection

Computer vision benchmarks such as PASCAL VOC and COCO score object detectors with mean average precision which is built from precision-recall curves per object class.

### 11.4 Medical screening

In screening for rare conditions precision is called positive predictive value. Clinicians check it because a test with high sensitivity can still produce mostly false alarms when the disease is rare.

### 11.5 Content moderation

Harmful posts are a small share of all posts. Moderation teams pick thresholds from precision-recall curves so that human reviewers are not flooded with safe content.

### 11.6 Security alerts

Security alerting has the same shape. Real attacks are rare so precision at a given recall decides whether analysts trust the alerts or ignore them.

### 11.7 Production architecture

Production pipelines for rare event detection usually log average precision for every model version and keep the precision-recall curve in the model report. The chosen threshold is stored with the model so the deployed operating point is known.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plot both the ROC curve and precision-recall curve for an imbalanced classification model and compare what each reveals.

### 12.2 Step-by-step implementation

1. Load an imbalanced binary classification dataset.
2. Fit a classification model on the data.
3. Generate both the ROC curve and precision-recall curve.
4. Discuss which curve gives a more honest picture of model performance.

### 12.3 Production-ready approach

A production-ready approach uses the precision-recall curve as the primary evaluation tool for any rare-event detection problem.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing predicted labels instead of probabilities. Another is reading the default threshold of 0.5 as meaningful on rare data. As the intermediate example shows it may flag almost nothing. A third is forgetting that precision has one extra value compared with thresholds and pairing the wrong elements.

### 13.2 Debugging techniques

If the ROC curve looks great but stakeholders report poor real-world performance check the precision-recall curve for a more honest picture.

### 13.3 Monitoring

Regenerate the precision-recall curve periodically in production to confirm the chosen decision threshold is still well placed as data shifts over time.

### 13.4 Logging

Log the predicted probabilities used to build the precision-recall curve so it can be regenerated later for auditing or comparison.

### 13.5 Security

The curve holds no personal data but the stored scores and labels behind it may. Keep them under the same access controls as the training data.

### 13.6 Cost optimization

Building a precision-recall curve is computationally cheap even on fairly large datasets.

---

## 14. Summary

### 14.1 Key takeaways

- The precision-recall curve plots precision against recall across every threshold.
- Its random baseline is a flat line at the positive share and not a diagonal.
- On rare positives it exposes weaknesses that a high ROC AUC can hide.
- Average precision summarises the curve in one number.

### 14.2 Important points to remember

- Prefer the precision-recall curve for rare event detection problems.
- Use predicted probabilities and draw the baseline.
- Choose the operating threshold from the curve and not from the default 0.5.

### 14.3 Quick revision

The precision-recall curve focuses on positive class performance and gives a more honest view than the ROC curve on imbalanced data. The next lesson covers the learning curve which shows whether more training data would help a model.

