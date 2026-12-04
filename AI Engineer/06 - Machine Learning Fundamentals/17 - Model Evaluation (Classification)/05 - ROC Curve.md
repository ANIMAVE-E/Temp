# ROC Curve

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/roc-curve

The previous lesson covered the confusion matrix which counts right and wrong predictions at one fixed decision threshold. The ROC curve shows what happens to those counts as the threshold moves across every useful value at once.

![Every possible threshold plotted as true positive rate against false positive rate to form the ROC curve](../images/roc-curve/1785842294832-281143625.png)

*This is exactly what the ROC curve shows: how the trade-off between catching positives and false alarms shifts across thresholds.*

---

## 1. Introduction

### 1.1 What is it?

The ROC curve short for Receiver Operating Characteristic curve plots a classifier's true positive rate against its false positive rate at every decision threshold. Each point on the curve is one confusion matrix. Joining all those points shows the full trade-off between catching positives and raising false alarms.

### 1.2 Why does it exist?

Precision and recall and F1 score each describe the model at one threshold. Change the threshold from 0.5 to 0.3 and every one of those numbers changes. The ROC curve exists to show the behaviour across the whole range of thresholds so you can judge the model itself and then choose the threshold separately.

### 1.3 Why should you learn it?

The ROC curve is one of the most common charts for comparing classifiers. The area under it called AUC is a standard single number in model reports and in competitions. You will meet AUC in detail in the Machine Learning Fundamentals course. Here you learn to draw and read the curve itself.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital wants to know how a diagnostic test performs at many different sensitivity settings not just one fixed cutoff. The ROC curve shows this entire range in a single picture.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team choosing between two fraud detection models wants to see which one performs better across a whole range of possible alert thresholds not just one arbitrary cutoff. The ROC curve makes this comparison visual and clear.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the ROC curve comparing two models would require picking one specific threshold that might unfairly favor one model over the other.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| True positive rate (TPR) | TP divided by all actual positives. The same as recall. Also called sensitivity |
| False positive rate (FPR) | FP divided by all actual negatives. The share of negatives wrongly flagged |
| Decision threshold | The score above which a prediction is labelled positive |
| Diagonal line | The curve of a random guess. A useful model bends towards the top left corner |
| AUC | Area under the ROC curve. 1.0 is perfect ranking and 0.5 is random guessing |

### 3.2 Fundamental principles

The ROC curve puts the false positive rate on the horizontal axis and the true positive rate on the vertical axis. A very high threshold flags nothing so the curve starts at the point 0 and 0. A very low threshold flags everything so it ends at 1 and 1. A good model climbs steeply first which means it catches many positives before it raises many false alarms.

AUC has a simple meaning. It is the probability that a randomly chosen positive example gets a higher score than a randomly chosen negative example. An AUC of 0.94 means the model ranks a random positive above a random negative 94% of the time.

![The x axis showing false positive rate the y axis showing true positive rate or recall and together tracing the ROC curve](../images/roc-curve/1785751195884-307842106.png)

*These two axes are the entire foundation of how the ROC curve is built.*

### 3.3 Important components

- The true positive rate axis which is the same recall you met in the Evaluation Metrics module of the Statistics & Probability course.
- The false positive rate axis which measures how often negatives are wrongly flagged.
- The threshold sweep that traces the curve from the bottom left corner to the top right corner.
- The dashed diagonal that shows what random guessing would look like.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the model's predicted probabilities or scores and not just final labels.
> - Sort the examples by score.
> - Use each distinct score as a threshold.
> - At each threshold calculate the true positive rate and false positive rate.
> - Plot all these points and connect them into the ROC curve.

### 4.2 Internal processing

You do not need to try a thousand thresholds between 0 and 1. The curve only changes when the threshold crosses an actual score. So scikit-learn sorts the scores once and walks down the list. Each time it passes a positive example the curve steps up and each time it passes a negative example the curve steps right. It also drops points that lie on a straight segment to keep the output short.

### 4.3 Data flow

Predicted scores and actual labels go in. Three arrays come out of roc_curve: fpr and tpr and thresholds. The first threshold is infinity which stands for flagging nothing. You plot fpr against tpr and keep the thresholds array so that any point you like on the chart can be turned back into a real threshold for production.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Building the ROC curve means moving the threshold across every useful value and plotting the true and false positive rates at each one. Each point on the curve is one confusion matrix from the previous lesson.

![Trying every possible decision threshold plotting true versus false positive rate each time and connecting the points into a curve](../images/roc-curve/1785751197180-38997923.png)

*This threshold sweep is exactly how the ROC curve is constructed from a model's raw predicted probabilities.*

### 5.2 Component interaction

- Each point on the ROC curve is one confusion matrix from the previous lesson.
- Its vertical axis is recall from the Statistics & Probability course.
- The precision-recall curve in the next lesson uses the same threshold sweep but plots precision against recall which is more informative when positives are rare.
- AUC summarises the whole curve in one number and is covered in depth in the Machine Learning Fundamentals course.

### 5.3 Scalability considerations

Building an ROC curve needs one sort of the scores so it handles millions of rows easily. For plotting you do not need every point. The default drop_intermediate behaviour in scikit-learn already removes redundant points.

### 5.4 Where it fits in production

The ROC curve is commonly used during model development and comparison before a final decision threshold is chosen for production.

---

## 6. Examples

### 6.1 Beginner example

Eight examples are enough to see how the curve is traced. Four are positives and four are negatives.

```python
from sklearn.metrics import roc_curve

actual = [0, 0, 1, 0, 1, 0, 1, 1]
scores = [0.10, 0.30, 0.35, 0.40, 0.60, 0.70, 0.80, 0.90]

fpr, tpr, thresholds = roc_curve(actual, scores)
for t, f, r in zip(thresholds, fpr, tpr):
    print(f"threshold {t:5.2f}  FPR {f:.2f}  TPR {r:.2f}")
```

Output:

```text
threshold   inf  FPR 0.00  TPR 0.00
threshold  0.90  FPR 0.00  TPR 0.25
threshold  0.80  FPR 0.00  TPR 0.50
threshold  0.70  FPR 0.25  TPR 0.50
threshold  0.60  FPR 0.25  TPR 0.75
threshold  0.40  FPR 0.50  TPR 0.75
threshold  0.35  FPR 0.50  TPR 1.00
threshold  0.10  FPR 1.00  TPR 1.00
```

Read it from the top. At threshold 0.9 only the top score is flagged and it is a positive so TPR rises to 0.25 with no false alarm. At 0.7 a negative is flagged so FPR moves to 0.25. The score 0.30 does not appear because it lies on a straight segment and scikit-learn drops it.

### 6.2 Intermediate example

A curve is only useful if you can turn a point on it into a threshold. This example picks a threshold in two common ways: the lowest false alarm rate that still catches 90% of positives and the point with the largest gap between TPR and FPR which is called Youden's J.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_curve
from sklearn.model_selection import train_test_split

X, y = make_classification(n_samples=3000, n_features=10, n_informative=4, flip_y=0.05, random_state=7)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=7)
scores = LogisticRegression(max_iter=1000).fit(X_train, y_train).predict_proba(X_test)[:, 1]

fpr, tpr, thresholds = roc_curve(y_test, scores)

i = np.argmax(tpr >= 0.90)
print(f"Catch at least 90% of positives: threshold {thresholds[i]:.2f}  TPR {tpr[i]:.2f}  FPR {fpr[i]:.2f}")

j = np.argmax(tpr - fpr)
print(f"Best balance (Youden J):        threshold {thresholds[j]:.2f}  TPR {tpr[j]:.2f}  FPR {fpr[j]:.2f}")
```

Output:

```text
Catch at least 90% of positives: threshold 0.51  TPR 0.90  FPR 0.13
Best balance (Youden J):        threshold 0.42  TPR 0.94  FPR 0.15
```

Both answers come from the same curve. Which one you choose depends on the cost of a miss compared with the cost of a false alarm in your product.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Radiology and lab test studies have used ROC curves for decades to compare diagnostic tests across sensitivity settings. A hospital can then pick the operating point that fits its own capacity for follow up tests.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that trains two models on the same data and draws both ROC curves with the random guess diagonal on one chart. Everything is evaluated on a held out test set.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import RocCurveDisplay, roc_auc_score
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier

X, y = make_classification(n_samples=3000, n_features=10, n_informative=4, flip_y=0.05, random_state=7)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=7)

models = {
    "Logistic regression": LogisticRegression(max_iter=1000),
    "Shallow tree": DecisionTreeClassifier(max_depth=3, random_state=7),
}

fig, ax = plt.subplots(figsize=(5, 5))
for name, model in models.items():
    model.fit(X_train, y_train)
    scores = model.predict_proba(X_test)[:, 1]
    print(f"{name}: AUC = {roc_auc_score(y_test, scores):.3f}")
    RocCurveDisplay.from_predictions(y_test, scores, name=name, ax=ax)

ax.plot([0, 1], [0, 1], linestyle="--", color="grey", label="Random guess")
ax.legend(loc="lower right")
fig.savefig("roc_curve.png", dpi=150)
```

Output:

```text
Logistic regression: AUC = 0.941
Shallow tree: AUC = 0.925
```

### 7.2 Code explanation

- predict_proba returns probability scores and [:, 1] keeps the score of the positive class which the ROC curve needs.
- RocCurveDisplay.from_predictions computes the curve and draws it and puts the AUC in the legend.
- Passing the same ax draws both models on one chart so the comparison is direct.
- The dashed diagonal is the random guess line. Both curves sit well above it.
- The logistic regression curve has the higher AUC of 0.941 so it ranks positives above negatives slightly more often than the shallow tree.

### 7.3 Best coding practices

- Always use predicted probabilities or decision scores and never final class labels.
- Evaluate on a held out test set or with cross validation.
- Plot several models on the same axes and always include the diagonal.
- Keep the thresholds array so the point you pick can be used in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn which provides roc_curve and roc_auc_score and RocCurveDisplay.
- Matplotlib for custom charts and Plotly for interactive curves in dashboards.

### 8.2 Frameworks

Most machine learning frameworks and evaluation libraries include ROC curve plotting as a standard built-in tool.

### 8.3 Tools

Model evaluation dashboards commonly include an ROC curve visualization for comparing classifier performance.

### 8.4 When to use each

Use the ROC curve to compare models across all thresholds on roughly balanced data. Use the precision-recall curve from the next lesson when positives are rare. Use precision and recall and F1 score when you need numbers at one chosen threshold.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows model performance across the entire range of decision thresholds.
- Makes visual comparison between models easy and intuitive.

### 9.2 Drawbacks

- Can look overly optimistic when negatives vastly outnumber positives because a large number of false positives is still a small false positive rate.
- Needs scores or probabilities and not just labels.
- Says nothing about whether the probabilities are well calibrated. Two models with the same curve can give very different probability values.

### 9.3 Trade-offs

The ROC curve gives a full view across all thresholds. It trades away the simplicity of a single number so teams often report AUC beside it.

### 9.4 Common mistakes

- Relying on the ROC curve alone for a severely imbalanced dataset without checking the precision-recall curve too.
- Building the curve from final class labels instead of predicted probabilities.

---

## 10. Best Practices

### 10.1 Industry standards

Use the ROC curve for a full picture of threshold-based performance especially on roughly balanced datasets.

### 10.2 Optimization techniques

Pick a decision threshold from a point on the ROC curve that best matches your specific false alarm and missed case tolerance.

### 10.3 Performance recommendations

Use the precision-recall curve covered later in this module alongside the ROC curve for imbalanced datasets.

---

## 11. Real Company Usage

### 11.1 Medical diagnostics

ROC analysis is a standard method in diagnostic test research. Papers commonly report the ROC curve and AUC for a new blood test or imaging model next to an existing test.

### 11.2 Origin in radar

The method was developed during the Second World War to measure how well radar operators separated real aircraft from noise. That is where the name receiver operating characteristic comes from.

### 11.3 Credit risk

Credit scoring teams have long used ROC based measures to compare scorecards. The Gini coefficient they often quote is simply 2 times AUC minus 1.

### 11.4 Machine learning competitions

Many Kaggle classification competitions use ROC AUC as the official leaderboard metric because it does not depend on any single threshold.

### 11.5 Fraud and risk teams

Fraud teams use ROC curves during model comparison. Because fraud is rare they usually check the precision-recall curve as well before choosing a threshold.

### 11.6 Security detection

Intrusion and malware detection research often reports detection rate at a fixed low false positive rate. That number is just one point read off the ROC curve.

### 11.7 Production architecture

Model development pipelines commonly generate ROC curves as part of the standard model comparison and threshold selection process.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plot ROC curves for two different classification models and compare their performance visually.

### 12.2 Step-by-step implementation

1. Load a binary classification dataset.
2. Fit two different classification models on the data.
3. Generate predicted probabilities for both models.
4. Plot both ROC curves on the same chart and compare.

### 12.3 Production-ready approach

A production-ready approach uses the ROC curve during model selection then finalizes one specific decision threshold for actual deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing predicted class labels instead of probabilities. The curve then has only one bend and looks blocky. Another is passing the probability of the wrong class such as column 0 instead of column 1 which flips the curve below the diagonal and gives an AUC below 0.5.

### 13.2 Debugging techniques

If the ROC curve looks unusually optimistic check whether the dataset is severely imbalanced since ROC curves can be misleading in that case.

### 13.3 Monitoring

Regenerate the ROC curve periodically in production to confirm the chosen decision threshold is still well placed as data shifts over time.

### 13.4 Logging

Log the predicted probabilities used to build the ROC curve so it can be regenerated later for auditing or comparison.

### 13.5 Security

The curve itself holds no personal data. The stored scores and labels behind it can so keep them under the same access controls as the training data.

### 13.6 Cost optimization

Building an ROC curve is computationally cheap even on fairly large datasets.

---

## 14. Summary

### 14.1 Key takeaways

- The ROC curve plots true positive rate against false positive rate across every threshold.
- Each point on it is one confusion matrix and the diagonal is random guessing.
- AUC is the probability that a random positive is scored above a random negative.
- It needs predicted probabilities and not final class labels.

### 14.2 Important points to remember

- Use the ROC curve to compare models visually across all thresholds.
- Turn a chosen point back into a real threshold using the thresholds array.
- Be cautious on severely imbalanced data and pair it with the precision-recall curve covered next.

### 14.3 Quick revision

The ROC curve shows a classifier's trade-off between catching positives and raising false alarms across every threshold in one chart. The next lesson covers the precision-recall curve which gives a more honest picture when the positive class is rare.

