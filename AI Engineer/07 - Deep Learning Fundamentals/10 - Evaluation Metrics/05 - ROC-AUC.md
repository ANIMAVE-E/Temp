# ROC-AUC

*AI Engineer › Deep Learning Fundamentals › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/roc-auc

The previous module covered the practical mechanics of running training itself. This module covers evaluation metrics which are the tools for measuring how good a trained model actually is. After accuracy and precision and recall and F1 score this lesson moves to ROC-AUC. It is the first metric in this module that looks at the model's scores instead of its final yes or no answers.

![True positive rate plotted against false positive rate as the ROC curve summarized by ROC AUC](../images/roc-auc/1785843291802-409982594.png)

*This is exactly what ROC AUC does: it summarizes the entire ROC curve into a single number describing overall classifier quality.*

---

## 1. Introduction

### 1.1 What is it?

ROC-AUC measures how well a classifier separates positive and negative examples across every possible classification threshold. It summarises this as a single number between zero and one.

It also has a very handy meaning. ROC-AUC equals the probability that a randomly chosen positive example gets a higher score than a randomly chosen negative example. An AUC of 0.92 means that in 92 out of 100 such random pairs the model ranks the positive one above the negative one. So ROC-AUC is really a measure of ranking quality and not of any single decision.

### 1.2 Why does it exist?

ROC-AUC exists because accuracy and precision and recall from the earlier lessons in this module all depend on one fixed threshold which is usually 0.5. Change the threshold and those numbers change. ROC-AUC evaluates the model's scores across all thresholds at once. It tells you how good the model is before anyone decides where to draw the line.

### 1.3 Why should you learn it?

ROC-AUC is one of the most widely used metrics for binary classification. You will meet it in research papers and in Kaggle competitions and in model review meetings at work. It is especially useful for comparing models fairly when the deployment threshold has not been fixed yet.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a metal detector at a railway station. At low sensitivity it misses some metal objects. At high sensitivity it also beeps for belt buckles and coins. Judging the detector at one sensitivity setting tells you little. Judging how well it separates real threats from harmless items across every sensitivity setting gives a fuller picture. ROC-AUC gives this same fuller picture for a classifier across every possible decision threshold.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending team in Bengaluru is comparing two credit risk models. Model A has 86 percent accuracy at a threshold of 0.5 and Model B has 84 percent. But the risk team has not yet decided the approval threshold and at 0.3 the order may flip. Comparing accuracy at one threshold is unfair. ROC-AUC compares how well each model ranks risky borrowers above safe ones at every threshold at once.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without ROC-AUC comparing classifiers would require picking one specific threshold that can unfairly favor one model over another depending on the choice.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Threshold | The score cut off above which the model's output is treated as positive |
| True positive rate (TPR) | TP divided by (TP + FN). The same as recall from an earlier lesson in this module |
| False positive rate (FPR) | FP divided by (FP + TN). The share of actual negatives wrongly predicted as positive |
| Specificity | TN divided by (TN + FP). Equal to 1 minus FPR |
| ROC curve | A plot of TPR on the y axis against FPR on the x axis as the threshold moves from high to low |
| AUC | Area under the ROC curve. 1.0 is perfect ranking and 0.5 is random guessing |

### 3.2 Fundamental principles

Trying every possible classification threshold and plotting true positive rate against false positive rate at each one traces out the ROC curve. At a very high threshold nothing is predicted positive so the curve starts at the bottom left corner where both rates are zero. At a very low threshold everything is predicted positive so it ends at the top right corner where both rates are one. A good model climbs steeply towards the top left corner first. It catches many positives while letting in few negatives.

A random model draws the diagonal line between those two corners and that line has an area of exactly 0.5. A perfect model goes straight up the left edge and then straight across the top which gives an area of 1.0. An AUC below 0.5 means the model ranks things backwards. Flipping its scores would make it better than random.

![Trying every possible classification threshold plotting true positive rate against false positive rate and this tracing out the ROC curve](../images/roc-auc/1785764535757-112358586.png)

*This curve is the foundation that the single AUC number covered next is calculated from.*

### 3.3 Important components

- True positive rate which is identical to recall from an earlier lesson in this module.
- False positive rate which measures how often actual negatives are misclassified as positive.
- The area under the curve which condenses the entire ROC curve into one summary number.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the model's predicted probabilities for the positive class.
> - For every possible threshold calculate true positive rate and false positive rate.
> - Plot these points to form the ROC curve.
> - Calculate the area under this curve to get the ROC-AUC score.

### 4.2 Internal processing

Internally the predictions are sorted by score from highest to lowest. The threshold is then lowered one distinct score at a time. Each step either adds a true positive which moves the curve up or adds a false positive which moves it right. Tied scores move the curve diagonally. The area is then computed with the trapezoidal rule. The result is identical to counting what fraction of positive and negative pairs are ranked correctly with ties counted as half.

### 4.3 Data flow

Predicted probabilities and true labels flow into the threshold sweep producing pairs of true and false positive rates that are then plotted and integrated to get the AUC.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Read the AUC value like this. An area close to 0.5 means the classifier is no better than random guessing. Values from 0.7 to 0.8 are usually called acceptable and 0.8 to 0.9 good and above 0.9 excellent. What counts as good still depends heavily on the domain. An area close to 1.0 on a hard real world problem is a warning sign. Check for data leakage before celebrating.

![An area close to 0.5 meaning no better than guessing an area close to 1.0 meaning excellent separation and the area under the curve summarizing overall quality](../images/roc-auc/1785764537262-308770231.png)

*This single number makes it easy to compare classifiers without committing to any specific threshold.*

### 5.2 Component interaction

- ROC-AUC builds on true and false positive rates which come from the same confusion matrix as precision and recall in the earlier lessons of this module.
- PR-AUC covered next uses precision instead of false positive rate and is better suited to heavily imbalanced datasets.
- ROC-AUC is often reported alongside accuracy and F1 score at the chosen threshold. AUC describes ranking while the others describe the final decisions.

### 5.3 Scalability considerations

Calculating ROC-AUC scales well even for millions of predictions because the main cost is sorting the scores once which takes O(n log n) time. For very large evaluation sets that do not fit in memory TorchMetrics and Keras can approximate AUC by bucketing scores into a fixed number of thresholds. This trades a tiny amount of precision for constant memory.

### 5.4 Where it fits in production

ROC-AUC is a standard reported metric in production classification systems especially useful when the deployment threshold has not yet been finalized.

---

## 6. Examples

### 6.1 Beginner example

Calculating ROC-AUC by hand with the pair counting meaning and checking that it matches scikit-learn. With 4 positives and 3 negatives there are 12 positive and negative pairs to compare.

```python
import numpy as np
from sklearn.metrics import roc_auc_score, accuracy_score

y_true = np.array([0, 0, 1, 1, 1, 0, 1])
scores = np.array([0.1, 0.3, 0.6, 0.8, 0.9, 0.65, 0.7])

pos = scores[y_true == 1]
neg = scores[y_true == 0]
wins = sum(1.0 if p > n else 0.5 if p == n else 0.0 for p in pos for n in neg)
pairs = len(pos) * len(neg)
print("pairs ranked correctly:", wins, "of", pairs)
print("pair counting AUC:", round(wins / pairs, 4))
print("sklearn AUC:", round(roc_auc_score(y_true, scores), 4))

y_hat = (scores >= 0.5).astype(int)
print("accuracy at threshold 0.5:", round(accuracy_score(y_true, y_hat), 4))
```

```text
pairs ranked correctly: 11.0 of 12
pair counting AUC: 0.9167
sklearn AUC: 0.9167
accuracy at threshold 0.5: 0.8571
```

Only one pair is ranked wrongly. The negative with score 0.65 sits above the positive with score 0.6. That gives 11 out of 12 which is exactly the AUC that scikit-learn reports. Accuracy at 0.5 is a different number because it only looks at one threshold.

### 6.2 Intermediate example

Comparing ROC-AUC scores for two different models on the breast cancer dataset that ships with scikit-learn. No download is needed.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.tree import DecisionTreeClassifier
from sklearn.metrics import roc_auc_score, accuracy_score

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.3, stratify=y, random_state=42
)

models = {
    "logistic regression": make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000)),
    "shallow tree": DecisionTreeClassifier(max_depth=2, random_state=42),
}

for name, model in models.items():
    model.fit(X_train, y_train)
    proba = model.predict_proba(X_test)[:, 1]
    acc = accuracy_score(y_test, model.predict(X_test))
    auc = roc_auc_score(y_test, proba)
    print(f"{name:20s} accuracy {acc:.3f}  ROC-AUC {auc:.3f}")
```

```text
logistic regression  accuracy 0.988  ROC-AUC 0.998
shallow tree         accuracy 0.918  ROC-AUC 0.916
```

The shallow tree can only produce a handful of distinct probabilities with one per leaf. Its ranking is coarse so its AUC is lower. Logistic regression gives a smooth score for every patient and ranks almost every malignant case above every benign one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fraud and credit risk teams commonly report ROC-AUC as a key offline metric. The approval or blocking threshold often changes with business needs such as a festive sale with higher fraud risk. So the team wants a number that does not depend on one threshold. The IEEE CIS Fraud Detection and Home Credit Default Risk competitions on Kaggle both used ROC-AUC as their official metric for this reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that calculates ROC-AUC with scikit-learn and also prints the points of the ROC curve itself.

```python
import numpy as np
from sklearn.metrics import roc_auc_score, roc_curve

y_true = np.array([0, 0, 1, 1, 1, 0, 1])
y_pred_proba = np.array([0.1, 0.3, 0.6, 0.8, 0.9, 0.65, 0.7])

auc = roc_auc_score(y_true, y_pred_proba)
print("ROC-AUC score:", round(auc, 4))

fpr, tpr, thresholds = roc_curve(y_true, y_pred_proba)
for f, t, th in zip(fpr, tpr, thresholds):
    print(f"threshold {th:.2f}  FPR {f:.2f}  TPR {t:.2f}")
```

```text
ROC-AUC score: 0.9167
threshold inf  FPR 0.00  TPR 0.00
threshold 0.90  FPR 0.00  TPR 0.25
threshold 0.70  FPR 0.00  TPR 0.75
threshold 0.65  FPR 0.33  TPR 0.75
threshold 0.60  FPR 0.33  TPR 1.00
threshold 0.10  FPR 1.00  TPR 1.00
```

### 7.2 Code explanation

- roc_auc_score takes predicted probabilities or any real valued scores and not hard class labels since it needs to sweep across all thresholds.
- roc_curve returns the FPR and TPR and threshold arrays. The first threshold is inf which gives the starting point where nothing is predicted positive.
- By default roc_curve drops intermediate points that lie on a straight line. That is why 0.8 does not appear in the list. Pass drop_intermediate=False to see every threshold.
- The curve moves right only once at threshold 0.65 because that is the single negative ranked above a positive. That one mistake is why the score is 0.9167 and not 1.0.

### 7.3 Best coding practices

- Always pass predicted probabilities such as model.predict_proba(X)[:, 1] or decision_function scores. Never pass the output of model.predict.
- Make sure the score column matches the positive class. Using predict_proba(X)[:, 0] by mistake gives 1 minus the real AUC.
- For multiclass problems pass the full probability matrix with multi_class='ovr' or multi_class='ovo' to roc_auc_score.
- Report ROC-AUC alongside threshold based metrics like precision and recall and F1 score for a complete evaluation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Scikit-learn provides roc_auc_score and roc_curve and RocCurveDisplay for calculating and plotting ROC-AUC.
- TorchMetrics provides AUROC and ROC classes that work directly on PyTorch tensors and across GPUs.
- Keras provides keras.metrics.AUC which can track AUC during training batch by batch.

### 8.2 Frameworks

Most training frameworks can track AUC as a validation metric while the model trains. You can watch ranking quality improve epoch by epoch instead of only checking it at the end.

### 8.3 Tools

RocCurveDisplay.from_predictions in scikit-learn plots the full ROC curve in one line. Experiment trackers such as MLflow and Weights and Biases can log the curve and the AUC for each run so that models can be compared side by side.

### 8.4 When to use each

Use ROC-AUC when both classes matter and the dataset is balanced or moderately imbalanced. Consider PR-AUC covered next when positives are rare as in fraud or rare disease detection and you care mainly about how clean the positive predictions are.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Evaluates classifier performance independently of any specific threshold choice.
- Provides a single easy-to-compare number summarizing overall class separation quality.

### 9.2 Drawbacks

- Can give an overly optimistic picture on heavily imbalanced datasets because the huge number of true negatives keeps the false positive rate small.
- Does not directly indicate the best threshold to use in production.
- Treats every part of the curve equally even though in practice only a narrow range of thresholds is ever used.
- Says nothing about calibration. A model can have a high AUC while its probabilities are badly over or under confident.

### 9.3 Trade-offs

ROC-AUC gives a broad threshold-independent view of classifier quality but for heavily imbalanced data PR-AUC covered next often paints a more realistic picture.

### 9.4 Common mistakes

- Using ROC-AUC as the sole metric for a heavily imbalanced classification task.
- Passing hard class predictions instead of probabilities into the ROC-AUC calculation.
- Computing AUC on the training set instead of a held out test set.
- Treating a near perfect AUC as good news without checking for a leaked feature.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice reports ROC-AUC on a held out test set alongside threshold based metrics rather than relying on it in isolation. Many teams also add a confidence interval by bootstrapping the test set. A difference of 0.005 between two models is often just noise.

### 10.2 Optimization techniques

Compare ROC-AUC alongside PR-AUC covered next especially when the dataset has a significant class imbalance. If only low false positive rates matter then the max_fpr argument of roc_auc_score computes a partial AUC over just that region.

### 10.3 Performance recommendations

Use ROC-AUC to compare and select models during development. Then choose the deployment threshold separately. For example pick the point on the ROC curve that meets the business limit on false positive rate.

---

## 11. Real Company Usage

### 11.1 Kaggle competitions

Many public Kaggle competitions use ROC-AUC as the official score. Examples include IEEE CIS Fraud Detection and Home Credit Default Risk. The Jigsaw Toxic Comment Classification Challenge used the mean ROC-AUC across its six labels.

### 11.2 Credit scoring

Credit risk teams in banks and lending apps have long measured scorecards with the Gini coefficient which is simply 2 times AUC minus 1. A scorecard with AUC 0.80 has a Gini of 0.60.

### 11.3 Medical diagnosis

ROC analysis started in radar signal detection and became standard in medical testing. Diagnostic studies routinely report the AUC of a test or model because doctors may choose different cut offs for screening and for confirmation.

### 11.4 Teaching material

Google's Machine Learning Crash Course teaches ROC and AUC as a standard way of comparing classification models. This shows how basic the metric is to everyday ML work.

### 11.5 Production architecture

In a production pipeline ROC-AUC is usually computed in the offline evaluation step on a fixed test set. It is logged with the model version and used as a gate. A new model is promoted only if its AUC is not worse than the current model's AUC by more than a set margin.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate and plot the ROC curve for a trained classifier and compare ROC-AUC scores across two different models.

### 12.2 Step-by-step implementation

1. Train two different classifiers on the same dataset.
2. Calculate predicted probabilities for both on a held-out test set.
3. Plot the ROC curve for each classifier on the same chart.
4. Compare their ROC-AUC scores and discuss which classifier separates classes better.

### 12.3 Production-ready approach

A production-ready approach computes ROC-AUC on a held out test set and adds bootstrap confidence intervals. It saves the ROC curve plot with the model version and only then picks a deployment threshold from the curve.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing hard class predictions from model.predict instead of probability scores. With hard labels the curve has only one middle point so the AUC is badly underestimated. Another common bug is using the probability column of the wrong class which gives 1 minus the real AUC.

### 13.2 Debugging techniques

If ROC-AUC looks unexpectedly high on an imbalanced dataset then cross-check with PR-AUC covered next. If it is close to 1.0 then look for leaked features. If it is below 0.5 then check whether the labels or the score column are flipped.

### 13.3 Monitoring

Monitor ROC-AUC over time in production on freshly labelled data to detect gradual degradation in a classifier's ability to separate classes. Labels often arrive late. A loan default for example shows up months later so plan for delayed AUC tracking.

### 13.4 Logging

Log ROC-AUC alongside the test set size and the class balance and threshold based metrics for every model evaluation. Then numbers from different runs can be compared honestly.

### 13.5 Security

ROC-AUC itself has no special security risk but evaluation data often contains personal details such as loan or health records. Keep test sets access controlled and log only aggregate metrics and not raw predictions linked to people.

### 13.6 Cost optimization

Using ROC-AUC to compare models early avoids the cost of deploying and later replacing a poorly performing classifier.

---

## 14. Summary

### 14.1 Key takeaways

- ROC-AUC measures classifier quality across every possible decision threshold.
- It equals the probability that a random positive is scored above a random negative.
- 0.5 means random ranking and 1.0 means perfect ranking.
- It can be overly optimistic on heavily imbalanced datasets.

### 14.2 Important points to remember

- Always use predicted probabilities not hard class labels when calculating ROC-AUC.
- Pair ROC-AUC with other metrics for a complete evaluation picture.
- The next lesson covers PR-AUC a related curve better suited to imbalanced data.

### 14.3 Quick revision

ROC-AUC summarizes a classifier's quality across every possible threshold as a single number with values closer to one indicating better class separation. The next lesson covers PR-AUC a related curve that gives a more realistic picture on imbalanced datasets.

