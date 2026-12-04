# PR-AUC

*AI Engineer › Deep Learning Fundamentals › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/pr-auc

The previous lesson covered ROC-AUC which measures how well a model ranks positives above negatives across all thresholds. PR-AUC uses a related but different curve. It gives a more realistic picture on imbalanced datasets where the positive class is rare.

![Precision plotted against recall as the precision recall curve summarized by PR AUC](../images/pr-auc/1785843293759-639780706.png)

*This is exactly what PR AUC does: it summarizes the entire precision recall curve into a single number useful especially for imbalanced data.*

---

## 1. Introduction

### 1.1 What is it?

PR-AUC measures classifier quality by plotting precision against recall across every possible threshold and then summarising this curve as a single number between zero and one.

Precision answers the question of how many flagged items were really positive. Recall answers the question of how many real positives were caught. Both look only at the positive class. True negatives never appear in either formula. That one fact explains almost everything about when PR-AUC is useful.

### 1.2 Why does it exist?

PR-AUC exists because ROC-AUC from the previous lesson can look overly optimistic on heavily imbalanced datasets. When negatives outnumber positives 100 to 1 even a few thousand false alarms barely move the false positive rate. PR-AUC focuses on the positive class instead so those false alarms show up clearly as a drop in precision.

### 1.3 Why should you learn it?

PR-AUC is essential for evaluating classifiers on imbalanced tasks like UPI fraud detection and rare disease screening and spam or abuse detection. In these tasks the rare class is the one the business actually cares about.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Judging a rare disease screening test purely by how well it identifies healthy people is not very useful since healthy people vastly outnumber sick ones. What actually matters is how well it identifies the sick people. PR-AUC focuses on exactly this performance on the rare positive class.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a fraud detection system where fraud cases are rare finds ROC-AUC looks excellent even for a mediocre model. PR-AUC gives a more honest picture of performance specifically on the fraud cases that actually matter.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without PR-AUC teams working with imbalanced data might trust an overly optimistic ROC-AUC score and deploy a model that actually performs poorly on the rare important class.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Precision | TP divided by (TP + FP). Of everything flagged as positive how much really was positive |
| Recall | TP divided by (TP + FN). Of all real positives how many were caught |
| Precision-recall curve | A plot of precision on the y axis against recall on the x axis as the threshold moves from high to low |
| PR-AUC | The area under the precision-recall curve |
| Average precision (AP) | The usual way to compute PR-AUC. It adds up precision at each threshold weighted by the gain in recall |
| Class imbalance | A situation where one class which is often the positive class is much rarer than the other |
| Baseline | The PR-AUC of a random model. It equals the share of positives in the data |

### 3.2 Fundamental principles

ROC-AUC uses the false positive rate which divides false positives by all negatives. With rare positives the number of negatives is huge so even many false positives keep that rate tiny. ROC-AUC then looks overly optimistic. PR-AUC avoids this by using precision which divides false positives by the number of flagged items. Here every false alarm hurts.

This also changes what random guessing scores. A random model has ROC-AUC 0.5 on any dataset. On the precision-recall curve a random model has precision equal to the share of positives at every recall. So the random baseline for PR-AUC is that share. With 1 percent fraud a PR-AUC of 0.30 is thirty times better than random even though the number looks small.

![ROC-AUC including true negatives in its calculation true negatives being trivially easy to get right with rare positives and this making ROC-AUC look overly optimistic](../images/pr-auc/1785764616035-648732211.png)

*This exact issue is why PR-AUC is preferred specifically for imbalanced classification tasks.*

### 3.3 Important components

- Precision from an earlier lesson in this module which measures how many predicted positives are actually correct.
- Recall from an earlier lesson in this module which measures how many actual positives were correctly found.
- The area under the precision-recall curve which summarises this trade-off as a single number.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the model's predicted probabilities for the positive class.
> - For every distinct threshold calculate precision and recall.
> - Plot these points to form the precision-recall curve.
> - Summarise the curve as one number. Average precision is the standard way to do this.

### 4.2 Internal processing

Internally the predictions are sorted by score from highest to lowest and the threshold is lowered one distinct score at a time. Recall can only go up or stay the same as the threshold drops. Precision can go up and down which is why the PR curve looks jagged and not smooth like an ROC curve.

Because of this zig zag shape the trapezoidal rule that works for ROC curves tends to overestimate the PR area. Scikit-learn's average_precision_score instead uses a step sum. It adds precision at each threshold multiplied by how much recall increased at that threshold. This is the number most papers and libraries report as PR-AUC.

### 4.3 Data flow

Predicted probabilities and true labels flow into the threshold sweep producing precision and recall pairs that are then plotted and integrated to get PR-AUC.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Trying every possible classification threshold and plotting precision against recall at each one traces out the precision-recall curve. A perfect model stays at precision 1.0 all the way to recall 1.0. A useless model sits flat at the share of positives.

![Trying every possible classification threshold plotting precision against recall and this tracing out the precision-recall curve](../images/pr-auc/1785764617529-848206800.png)

*This curve focuses entirely on positive class performance unlike the ROC curve covered in the previous lesson.*

### 5.2 Component interaction

- PR-AUC is closely related to ROC-AUC from the previous lesson. Both use the same sorted scores. ROC-AUC looks at both classes while PR-AUC focuses on the positive class.
- It relies directly on precision and recall from the earlier lessons in this module.
- The confusion matrix covered next shows the full unsummarised breakdown that these metrics are calculated from.

### 5.3 Scalability considerations

Calculating PR-AUC scales just like ROC-AUC. The main cost is sorting the scores once which takes O(n log n) time. On very large imbalanced test sets make sure the test split still contains enough positives. A PR-AUC measured on 15 fraud cases will swing a lot from run to run.

### 5.4 Where it fits in production

PR-AUC is a standard reported metric in production systems dealing with imbalanced classification such as fraud and anomaly detection and content moderation. It is usually computed offline on a labelled test set before a new model version is promoted.

---

## 6. Examples

### 6.1 Beginner example

Calculating ROC-AUC and PR-AUC side by side for a simple imbalanced task where only about 1 percent of examples are positive.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score, average_precision_score

X, y = make_classification(
    n_samples=20000, n_features=20, n_informative=5,
    weights=[0.99, 0.01], flip_y=0.005, random_state=7
)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.3, stratify=y, random_state=7
)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
proba = model.predict_proba(X_test)[:, 1]

print("share of positives:", round(y_test.mean(), 4))
print("ROC-AUC:", round(roc_auc_score(y_test, proba), 3))
print("PR-AUC :", round(average_precision_score(y_test, proba), 3))
```

```text
share of positives: 0.0125
ROC-AUC: 0.754
PR-AUC : 0.28
```

ROC-AUC says the model is decent. PR-AUC says that on average only about 28 percent of what it flags near the top is truly positive. Both are correct. They answer different questions. Remember that the PR-AUC baseline here is only 0.0125 so 0.28 is still far better than random.

### 6.2 Intermediate example

Comparing two fraud models on 20 frauds and 2000 normal payments. Model A puts half the frauds right at the top but hides the other half in the middle. Model B scores every fraud fairly high but never above the most suspicious normal payments.

```python
import numpy as np
from sklearn.metrics import roc_auc_score, average_precision_score

rng = np.random.default_rng(0)
y = np.array([1] * 20 + [0] * 2000)

model_a = np.concatenate([rng.uniform(0.90, 1.00, 10),
                          rng.uniform(0.30, 0.60, 10),
                          rng.uniform(0.00, 0.80, 2000)])
model_b = np.concatenate([rng.uniform(0.70, 0.90, 20),
                          rng.uniform(0.00, 0.85, 2000)])

for name, scores in [("model A", model_a), ("model B", model_b)]:
    print(f"{name}  ROC-AUC {roc_auc_score(y, scores):.3f}  "
          f"PR-AUC {average_precision_score(y, scores):.3f}")
```

```text
model A  ROC-AUC 0.777  PR-AUC 0.509
model B  ROC-AUC 0.934  PR-AUC 0.319
```

ROC-AUC prefers model B because it ranks the average fraud above more normal payments. PR-AUC prefers model A because its top alerts are much cleaner. If the fraud team can only review the top 50 alerts a day then model A is the better choice. This is why you must pick the metric that matches how the model will be used.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fraud detection and rare disease screening systems commonly report PR-AUC as a primary metric because these tasks involve a rare but important positive class. Review teams can only check a limited number of alerts so the precision of the top ranked cases matters more than how well the model ranks the millions of normal cases.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that calculates PR-AUC with scikit-learn. It also shows the trapezoid area and the curve points so you can see the difference between the two ways of summarising the curve.

```python
import numpy as np
from sklearn.metrics import average_precision_score, precision_recall_curve, auc

y_true = np.array([0, 0, 0, 0, 1, 0, 1, 0, 0, 1])
y_pred_proba = np.array([0.1, 0.2, 0.15, 0.3, 0.8, 0.25, 0.32, 0.35, 0.05, 0.9])

ap = average_precision_score(y_true, y_pred_proba)
precision, recall, thresholds = precision_recall_curve(y_true, y_pred_proba)
trapezoid_area = auc(recall, precision)

print("Average precision (PR-AUC):", round(ap, 4))
print("Trapezoid area under PR curve:", round(trapezoid_area, 4))
print("Baseline (share of positives):", y_true.mean())

for p, r, t in zip(precision, recall, thresholds):
    print(f"threshold {t:.2f}  precision {p:.2f}  recall {r:.2f}")
```

```text
Average precision (PR-AUC): 0.9167
Trapezoid area under PR curve: 0.9028
Baseline (share of positives): 0.3
threshold 0.05  precision 0.30  recall 1.00
threshold 0.10  precision 0.33  recall 1.00
threshold 0.15  precision 0.38  recall 1.00
threshold 0.20  precision 0.43  recall 1.00
threshold 0.25  precision 0.50  recall 1.00
threshold 0.30  precision 0.60  recall 1.00
threshold 0.32  precision 0.75  recall 1.00
threshold 0.35  precision 0.67  recall 0.67
threshold 0.80  precision 1.00  recall 0.67
threshold 0.90  precision 1.00  recall 0.33
```

### 7.2 Code explanation

- average_precision_score computes average precision directly from predicted probabilities. Here the positives at 0.9 and 0.8 come first with precision 1.0 and the third positive at 0.32 comes after one negative so precision there is 3 out of 4. The average is (1 + 1 + 0.75) divided by 3 which gives 0.9167.
- auc(recall, precision) applies the trapezoidal rule to the same curve and gives a slightly different number. Always say which one you report.
- precision_recall_curve returns one more precision and recall value than thresholds. The extra final point is precision 1 and recall 0 so zip simply drops it here.
- Notice that precision drops from 1.00 to 0.67 at threshold 0.35 and then rises to 0.75 at 0.32. That zig zag is normal for PR curves.

### 7.3 Best coding practices

- Use PR-AUC and not just ROC-AUC when evaluating classifiers on imbalanced datasets.
- Always pass predicted probabilities and not hard class predictions when calculating PR-AUC.
- Set pos_label correctly if your positive class is not labelled 1.
- Always print the share of positives next to PR-AUC so readers know the random baseline.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Scikit-learn provides average_precision_score and precision_recall_curve and PrecisionRecallDisplay for calculating and plotting PR-AUC.
- TorchMetrics provides AveragePrecision and PrecisionRecallCurve for PyTorch tensors.
- Keras provides keras.metrics.AUC(curve='PR') to track PR-AUC during training.

### 8.2 Frameworks

Most training frameworks let you track PR-AUC as a validation metric during training. For imbalanced tasks it is often a better metric for early stopping than accuracy or loss.

### 8.3 Tools

PrecisionRecallDisplay.from_predictions in scikit-learn plots the full precision-recall curve in one line. Experiment trackers such as MLflow and Weights and Biases can log the curve for each run so that models can be compared beyond the single number.

### 8.4 When to use each

Use PR-AUC when positives are rare and the quality of the positive predictions matters most. Use ROC-AUC from the previous lesson for balanced or moderately imbalanced data or when both classes matter equally. Reporting both is common and costs nothing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a more realistic picture of classifier performance on imbalanced datasets than ROC-AUC.
- Focuses directly on the positive class that is usually the class of actual interest.

### 9.2 Drawbacks

- Less commonly known and understood than ROC-AUC or accuracy.
- Its baseline value depends on the positive class proportion so scores cannot be compared across datasets with different class balance.
- Different libraries summarise the curve differently so the same model can get slightly different PR-AUC values.
- It is noisy when the test set has only a few positives.

### 9.3 Trade-offs

PR-AUC gives a more honest picture on imbalanced data. The cost is that it is less intuitive than ROC-AUC and has no fixed random baseline like 0.5.

### 9.4 Common mistakes

- Relying solely on ROC-AUC for a heavily imbalanced classification task missing a more realistic view from PR-AUC.
- Comparing PR-AUC scores across datasets with very different class balances without accounting for the difference.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice reports PR-AUC alongside ROC-AUC for imbalanced classification tasks together with the share of positives in the test set.

### 10.2 Optimization techniques

Compare PR-AUC against the simple baseline which is the positive class proportion to judge whether a model is meaningfully better than a naive guess. When the review team works on a fixed number of alerts also report precision at that number such as precision at the top 100.

### 10.3 Performance recommendations

Prioritise PR-AUC over ROC-AUC when the positive class is rare and business decisions depend heavily on catching it correctly without flooding people with false alarms.

---

## 11. Real Company Usage

### 11.1 Kaggle competitions

Imbalanced Kaggle tasks often use precision and recall based scores. The Credit Card Fraud Detection dataset on Kaggle which has about 0.17 percent fraud recommends measuring results with the area under the precision-recall curve because accuracy is meaningless at that imbalance.

### 11.2 Object detection

Computer vision uses average precision as its main metric. The PASCAL VOC and COCO benchmarks rank object detectors by mean average precision which is average precision computed per class and then averaged.

### 11.3 Information retrieval

Search engines and recommendation systems have long used average precision and mean average precision to measure how well relevant results are ranked near the top. PR-AUC in classification comes from the same idea.

### 11.4 Medical screening

Medical machine learning papers on rare conditions increasingly report the precision-recall curve along with ROC because ROC alone can hide a large number of false alarms when the condition is rare.

### 11.5 Production architecture

In production PR-AUC is computed in the offline evaluation step on a labelled test set that keeps the real class balance. It is logged with the share of positives and the model version and used to decide whether a new model replaces the current one.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare ROC-AUC and PR-AUC scores for a classifier on a heavily imbalanced dataset.

### 12.2 Step-by-step implementation

1. Create or find a heavily imbalanced classification dataset.
2. Train a classifier and calculate its predicted probabilities on a held-out test set.
3. Calculate both ROC-AUC and PR-AUC for this classifier.
4. Discuss why the two scores might tell different stories about the model's performance.

### 12.3 Production-ready approach

A production-ready approach reports PR-AUC alongside ROC-AUC and the positive share for imbalanced classification tasks. It then picks an operating threshold from the precision-recall curve based on how many alerts the team can review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating PR-AUC on a test set that was rebalanced by oversampling. That changes the positive share and inflates PR-AUC compared with what production will see. Always evaluate on data with the real class balance.

### 13.2 Debugging techniques

If a model performs poorly in production despite a high ROC-AUC then check its PR-AUC and look at the top ranked false positives. They usually reveal what the model is confusing with the positive class.

### 13.3 Monitoring

Monitor PR-AUC over time in production for imbalanced tasks to detect gradual degradation in positive class performance. Track the positive share as well because PR-AUC moves when the fraud rate itself changes.

### 13.4 Logging

Log PR-AUC alongside ROC-AUC and the number of positives in the evaluation set for every model evaluation on imbalanced data.

### 13.5 Security

PR-AUC itself has no special security risk. Fraud and abuse labels are sensitive though and attackers adapt to the model. Keep the evaluation data access controlled and refresh it often so the metric reflects current attack patterns.

### 13.6 Cost optimization

Using PR-AUC to properly evaluate imbalanced classifiers avoids the cost of deploying a model that looks good on paper but performs poorly on the rare important class.

---

## 14. Summary

### 14.1 Key takeaways

- PR-AUC plots precision against recall across every threshold and summarises it as a single number.
- It gives a more honest picture than ROC-AUC on heavily imbalanced datasets.
- Its random baseline is the share of positives and not 0.5.
- Average precision is the standard way to compute it.

### 14.2 Important points to remember

- Prioritise PR-AUC over ROC-AUC for heavily imbalanced classification tasks.
- Always report the share of positives next to PR-AUC.
- The next lesson covers the confusion matrix which shows the full unsummarised breakdown.

### 14.3 Quick revision

PR-AUC plots precision against recall across every threshold and gives a more realistic picture than ROC-AUC on imbalanced datasets. Its baseline is the share of positives. The next lesson covers the confusion matrix which shows the full unsummarised breakdown that both of these metrics are built from.

