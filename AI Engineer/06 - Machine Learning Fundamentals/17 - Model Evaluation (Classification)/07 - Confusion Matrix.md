# Confusion Matrix

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/confusion-matrix

The previous lesson closed the Time Series Visualization module with forecast charts. This lesson opens the ML & AI Visualization module. Here the charts describe how a machine learning model behaves. The first and most basic of them is the confusion matrix which breaks every prediction a classifier makes into a small grid of right and wrong outcomes.

![True positive false positive false negative and true negative combined into a confusion matrix](../images/confusion-matrix/1785842297935-672606463.png)

*This is exactly what a confusion matrix organizes: every possible outcome of a prediction against reality in one table.*

---

## 1. Introduction

### 1.1 What is it?

A confusion matrix is a grid that counts how many predictions fell into each combination of actual class and predicted class. For a yes or no problem it is a 2 by 2 grid. For a problem with 10 classes it is a 10 by 10 grid. The diagonal holds the correct predictions and every cell off the diagonal is a specific kind of mistake.

### 1.2 Why does it exist?

Single-number metrics hide the details of exactly which mistakes a model is making. The confusion matrix exists to show every type of outcome at once.

### 1.3 Why should you learn it?

Accuracy and precision and recall and F1 score were introduced in the Evaluation Metrics module of the Statistics & Probability course. All of them are simple formulas on the cells of this grid. Seeing the grid makes those metrics concrete. It is also the first chart you should open when a classifier misbehaves because it tells you which mistake to fix.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor reviewing a diagnostic model wants to see exactly how many patients were correctly diagnosed missed or wrongly flagged not just one overall accuracy number. The confusion matrix shows all of this at once.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team debugging a misbehaving fraud model wants to see the exact breakdown of missed fraud cases versus false alarms. The confusion matrix gives them this detailed view directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the confusion matrix teams would only see summary metrics without understanding the specific pattern of mistakes behind them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Positive class | The class you care about catching such as fraud or disease. Usually labelled 1 |
| True positive (TP) | Actually positive and predicted positive. A fraud correctly caught |
| True negative (TN) | Actually negative and predicted negative. A genuine payment correctly allowed |
| False positive (FP) | Actually negative but predicted positive. A false alarm also called a Type I error |
| False negative (FN) | Actually positive but predicted negative. A missed case also called a Type II error |
| Normalized matrix | Each row divided by its total so the cells show rates instead of counts |

### 3.2 Fundamental principles

Every prediction falls into exactly one of the four cells. The confusion matrix simply counts them. In scikit-learn the rows are the actual classes and the columns are the predicted classes and labels are sorted so class 0 comes first. That gives this layout for a binary problem:

| Actual vs predicted | Predicted 0 | Predicted 1 |
|---|---|---|
| Actual 0 | TN | FP |
| Actual 1 | FN | TP |

Some textbooks and tools put predicted classes on the rows instead. Always read the axis labels before you read the numbers.

![True positive as correctly predicted positive true negative as correctly predicted negative false positive as wrongly predicted positive false negative as wrongly predicted negative forming the complete confusion matrix](../images/confusion-matrix/1785751348293-679626204.png)

*These four cells are the complete exhaustive breakdown of every possible prediction outcome.*

### 3.3 Important components

- The diagonal cells which hold the correct predictions.
- The off diagonal cells which hold the errors. In a binary problem these are false positives and false negatives.
- Row totals which equal how many examples of each actual class exist in the test set.
- Column totals which equal how many times the model predicted each class.
- The colour scale of the heatmap which should make large counts darker so the eye goes to the biggest cells first.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the model on a set of test data.
> - Compare every prediction against the actual class.
> - Sort each prediction into one of the four cells.
> - Arrange the resulting counts into the confusion matrix grid.

### 4.2 Internal processing

Building the matrix is just counting. For each test example the code looks up the actual label and the predicted label and adds one to that cell. The interesting part is reading it. Accuracy is the diagonal divided by the total. Precision is TP divided by the whole predicted positive column. Recall is TP divided by the whole actual positive row. So a column tells you how trustworthy an alarm is and a row tells you how much of a class you caught.

### 4.3 Data flow

Actual labels from the test set and predicted labels from the model flow into the counting step and produce the grid. The grid then flows into the summary metrics and into a heatmap chart. Note that the matrix needs hard labels. A model that outputs probabilities must first apply a threshold such as 0.5. A different threshold gives a different matrix which is exactly the idea the next lesson on the ROC curve builds on.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The confusion matrix is not just one more metric. It is the shared base that accuracy and precision and recall and F1 score are all calculated from.

![The confusion matrix feeding accuracy precision recall and F1 with every metric so far coming from here](../images/confusion-matrix/1785751349823-939177016.png)

*This single grid is quietly behind every classification metric covered in this module so far.*

### 5.2 Component interaction

- Accuracy and precision and recall and F1 score from the Statistics & Probability course are formulas on the four cells.
- The ROC curve in the next lesson and the precision-recall curve after it are built by recomputing these cells at many thresholds.
- SHAP plots later in this module are often used to investigate the individual examples sitting in the false positive or false negative cell.

### 5.3 Scalability considerations

Counting is a single pass over the predictions so it is cheap even for millions of rows. The real limit is readability. Beyond about 15 to 20 classes a full heatmap becomes hard to read. Then you either show only the classes with the most errors or list the top confused pairs as a table.

### 5.4 Where it fits in production

The confusion matrix is a standard diagnostic tool used whenever a team needs to understand exactly what kind of mistakes a model is making.

---

## 6. Examples

### 6.1 Beginner example

Start with ten hand written labels so you can check every number yourself. ravel flattens the 2 by 2 grid in the order TN FP FN TP.

```python
from sklearn.metrics import confusion_matrix

actual    = [1, 0, 0, 1, 0, 1, 0, 0, 1, 0]
predicted = [1, 0, 1, 0, 0, 1, 0, 0, 1, 0]

matrix = confusion_matrix(actual, predicted)
print(matrix)

tn, fp, fn, tp = matrix.ravel()
print(f"TN={tn} FP={fp} FN={fn} TP={tp}")
print(f"Accuracy  = {(tp + tn) / matrix.sum():.2f}")
print(f"Precision = {tp / (tp + fp):.2f}")
print(f"Recall    = {tp / (tp + fn):.2f}")
```

Output:

```text
[[5 1]
 [1 3]]
TN=5 FP=1 FN=1 TP=3
Accuracy  = 0.80
Precision = 0.75
Recall    = 0.75
```

Count it by hand. Index 2 was actually 0 but predicted 1 which is the one false positive. Index 3 was actually 1 but predicted 0 which is the one false negative.

### 6.2 Intermediate example

With more than two classes the matrix shows which classes the model confuses with each other. This example uses the iris flowers dataset that ships with scikit-learn and only the first two features to make the task harder. normalize true divides each row by its total so the diagonal becomes the recall of each class.

```python
import matplotlib
matplotlib.use("Agg")
from sklearn.datasets import load_iris
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import ConfusionMatrixDisplay, confusion_matrix
from sklearn.model_selection import train_test_split

X, y = load_iris(return_X_y=True)
names = load_iris().target_names
X_train, X_test, y_train, y_test = train_test_split(X[:, :2], y, test_size=0.4, random_state=0, stratify=y)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
pred = model.predict(X_test)

print(confusion_matrix(y_test, pred))
print(confusion_matrix(y_test, pred, normalize="true").round(2))

disp = ConfusionMatrixDisplay.from_predictions(y_test, pred, display_labels=names, normalize="true", cmap="Blues")
disp.figure_.savefig("iris_confusion_matrix.png")
```

Output:

```text
[[20  0  0]
 [ 0 13  7]
 [ 0  7 13]]
[[1.   0.   0.  ]
 [0.   0.65 0.35]
 [0.   0.35 0.65]]
```

Setosa is never confused. Versicolor and virginica are mixed up with each other 35% of the time. That points to a clear next step: find features that separate those two species.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A hospital screening model reports 96% accuracy. The confusion matrix shows that the test set had only 50 sick patients and the model missed 20 of them. That one cell of false negatives is what the doctors care about. The team lowers the threshold and accepts more false alarms because a follow up test is cheap and a missed case is not.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on an imbalanced fraud style dataset where only about 5% of transactions are fraud. The model is trained on one part of the data and judged on a held out test set. It prints the matrix and the metrics and saves a labelled heatmap.

```python
import matplotlib
matplotlib.use("Agg")
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import ConfusionMatrixDisplay, confusion_matrix, precision_score, recall_score
from sklearn.model_selection import train_test_split

X, y = make_classification(n_samples=2000, n_features=6, n_informative=3, weights=[0.95], flip_y=0.01, random_state=42)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=42)

model = LogisticRegression().fit(X_train, y_train)
predictions = model.predict(X_test)

matrix = confusion_matrix(y_test, predictions, labels=[0, 1])
tn, fp, fn, tp = matrix.ravel()
print("Confusion matrix (rows = actual, columns = predicted):")
print(matrix)
print(f"Fraud caught: {tp}  Fraud missed: {fn}  False alarms: {fp}")
print(f"Accuracy {(tp + tn) / matrix.sum():.3f}  Precision {precision_score(y_test, predictions):.3f}  Recall {recall_score(y_test, predictions):.3f}")

disp = ConfusionMatrixDisplay(matrix, display_labels=["Genuine", "Fraud"])
disp.plot(cmap="Blues", values_format="d")
disp.ax_.set_title("Fraud model on 600 test transactions")
disp.figure_.savefig("confusion_matrix.png", dpi=150)
```

Output:

```text
Confusion matrix (rows = actual, columns = predicted):
[[566   3]
 [ 12  19]]
Fraud caught: 19  Fraud missed: 12  False alarms: 3
Accuracy 0.975  Precision 0.864  Recall 0.613
```

### 7.2 Code explanation

- make_classification with weights 0.95 creates a dataset where about 95% of rows are genuine and about 5% are fraud.
- stratify keeps the same fraud share in the train and test sets so the test matrix is representative.
- confusion_matrix with labels 0 and 1 fixes the order so ravel always returns TN FP FN TP.
- Accuracy is 97.5% which looks excellent. The matrix shows the truth: 12 of 31 frauds were missed so recall is only 61%.
- ConfusionMatrixDisplay draws the grid as a heatmap with readable class names instead of 0 and 1.

### 7.3 Best coding practices

- Always build the matrix on a held out test set and never on the training data.
- Pass labels explicitly so the cell order never changes between runs.
- Use display_labels with real class names and show raw counts and a normalized version for imbalanced data.
- Read the axis titles before the numbers because tools differ in which axis is actual.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn which provides confusion_matrix and ConfusionMatrixDisplay with from_predictions and from_estimator helpers.
- Seaborn whose heatmap function is a common way to draw a custom styled matrix.
- Plotly whose imshow gives an interactive heatmap for dashboards.

### 8.2 Frameworks

Experiment tracking tools such as MLflow and Weights & Biases can log a confusion matrix image or table for every training run so you can compare model versions side by side.

### 8.3 Tools

Model evaluation dashboards commonly display the confusion matrix as a heatmap for quick visual diagnosis.

### 8.4 When to use each

Use the confusion matrix whenever you need to understand exactly what kind of mistakes a model is making not just how often it is right.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows the complete detailed breakdown of every prediction outcome.
- Serves as the foundation for calculating many other classification metrics.

### 9.2 Drawbacks

- Becomes hard to read at a glance for problems with many classes.
- Depends on one fixed threshold so it hides how the model behaves at other thresholds.
- Raw counts can mislead on imbalanced data unless you also look at the normalized view.

### 9.3 Trade-offs

The confusion matrix gives the most detailed possible view of model mistakes. But it trades away the convenience of a single comparable number.

### 9.4 Common mistakes

- Misreading which axis represents predicted versus actual class.
- Skipping the confusion matrix entirely and relying only on summary metrics missing important error patterns.

---

## 10. Best Practices

### 10.1 Industry standards

Always review the confusion matrix alongside summary metrics like accuracy precision and recall.

### 10.2 Optimization techniques

Visualize the confusion matrix as a heatmap to quickly spot which type of error dominates.

### 10.3 Performance recommendations

For problems with many classes focus on the specific rows or columns most relevant to your business priorities rather than the whole grid at once.

---

## 11. Real Company Usage

### 11.1 Medical screening

Diagnostic accuracy studies in medicine report the same 2 by 2 table of true and false positives and negatives. Sensitivity and specificity in those papers are just recall of the positive and negative rows.

### 11.2 Content moderation

Moderation classifiers are judged per category. A multi class confusion matrix shows which harmful categories get mixed up with each other and which safe posts get wrongly removed.

### 11.3 Banking and UPI fraud

Fraud teams track the false negative cell as money lost and the false positive cell as genuine customers blocked. Both numbers are reported together because improving one usually worsens the other.

### 11.4 Spam filtering

For email spam a false positive means a real email lands in the spam folder. Teams usually accept a few more spam messages in the inbox to keep that cell very small.

### 11.5 Document classification

Teams that route support tickets or invoices into categories read the off diagonal cells to find category pairs that need clearer labelling rules or more training examples.

### 11.6 Security alerts

Security operations teams use the matrix to balance missed intrusions against alert fatigue. A model that floods analysts with false positives gets ignored even if its recall is high.

### 11.7 Production architecture

Production debugging workflows commonly start with a confusion matrix to identify exactly what kind of mistakes a misbehaving model is making.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a classification model generate its confusion matrix and use it to diagnose the model's specific weaknesses.

### 12.2 Step-by-step implementation

1. Load a binary classification dataset.
2. Fit a classification model on the data.
3. Generate and visualize the confusion matrix.
4. Discuss which type of error false positives or false negatives the model makes more often.

### 12.3 Production-ready approach

A production-ready approach reviews the confusion matrix regularly especially after any model update to catch shifting error patterns early.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is mixing up the axes and reading false positives as false negatives. Another is building the matrix on training data which hides the real errors. A third is forgetting that labels are sorted so a string positive class like yes may not sit where you expect. Pass labels explicitly to avoid this.

### 13.2 Debugging techniques

If a model seems to be underperforming start with the confusion matrix to see exactly which type of error is most common.

### 13.3 Monitoring

Monitor the confusion matrix's shape over time in production since a shifting error pattern often signals data drift.

### 13.4 Logging

Log the full confusion matrix for every model version not just summary metrics to enable deeper debugging later.

### 13.5 Security

The cells in the matrix are counts and are usually safe to share. The individual misclassified examples behind them may contain customer data. Mask personal details before you paste false positive or false negative examples into a report.

### 13.6 Cost optimization

Building a confusion matrix is computationally very cheap adding negligible cost to any evaluation pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- The confusion matrix breaks every prediction into true positive and true negative and false positive and false negative cells.
- In scikit-learn rows are actual classes and columns are predicted classes.
- Accuracy and precision and recall and F1 score are all simple formulas on these cells.
- On imbalanced data high accuracy can hide a large false negative cell.

### 14.2 Important points to remember

- Always build it on held out test data.
- Visualize it as a heatmap and also check the normalized version.
- The matrix depends on one threshold. The next lesson shows how the ROC curve looks at all thresholds at once.

### 14.3 Quick revision

The confusion matrix breaks down every prediction outcome in detail and forms the base of most classification metrics. The next lesson covers the ROC curve which tracks how the true positive and false positive rates change as the decision threshold moves.

