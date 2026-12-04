# Threshold Tuning

*AI Engineer › Machine Learning Fundamentals › Handling Imbalanced Data* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/threshold-tuning

The previous lesson covered class weighting changing how training penalizes mistakes. This final lesson of the module covers a technique applied after training: adjusting how predictions actually get decided.

![A default threshold missing minority cases compared with a tuned lower threshold catching more of them](../images/threshold-tuning/1785841717650-328100358.png)

*This is exactly what threshold tuning does: it adjusts the decision cutoff to catch more of the minority class correctly.*

---

## 1. Introduction

### 1.1 What is it?

Threshold tuning adjusts the probability cutoff a classification model uses to decide its final predicted class rather than always using the default of 0.5. A model might say a transaction has a 0.3 chance of being fraud. With the default cutoff that row is labelled normal. With a cutoff of 0.2 the same row is labelled fraud. The model itself has not changed. Only the rule that turns its score into a yes or no answer has moved.

### 1.2 Why does it exist?

Many classification models output a probability then apply a fixed 0.5 cutoff by default. For imbalanced problems this default cutoff often is not the best choice. When only 5 percent of rows are positive the model rarely becomes confident enough to cross 0.5 for a positive row so it misses most of them. The 0.5 cutoff also silently assumes that a false alarm and a missed case cost the same which is almost never true in fraud or medical screening.

### 1.3 Why should you learn it?

Threshold tuning is a simple powerful way to improve minority class detection without retraining a model or touching the data at all. It is also the step where a business decision enters the model. Product and risk teams can say how many false alarms they can handle per day and the threshold is where that answer becomes code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An airport security screener with a low tolerance for missing a threat will flag more items for extra inspection accepting more false alarms in exchange for catching more real threats. Threshold tuning lets a model make this same kind of deliberate trade-off.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fraud detection model using the default 0.5 threshold misses many actual fraud cases. Lowering the threshold makes the model flag more transactions as fraud catching more real fraud at the cost of more false alarms.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without threshold tuning a team is stuck with a default cutoff that may not reflect the real-world costs of missing a rare important case versus raising a false alarm.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Probability threshold | The cutoff probability used to decide the final predicted class |
| Default threshold | The commonly used starting cutoff of 0.5 for predict_proba. For decision_function scores it is 0 |
| Precision | Of all rows flagged as positive the share that really are positive |
| Recall | Of all real positive rows the share the model flagged |
| Precision-recall trade-off | The balance between false alarms and missed cases as the threshold shifts |

### 3.2 Fundamental principles

Most classification models can output a probability or a score before applying any cutoff. Logistic regression and tree ensembles give predict_proba. A support vector machine gives a decision_function score instead. Threshold tuning simply changes where that cutoff is placed. Lowering it flags more rows so recall rises and precision usually falls. Raising it does the opposite.

![A model outputting a probability score comparing it against a threshold and deciding the final predicted class](../images/threshold-tuning/1785743425679-513592978.png)

*This is exactly where threshold tuning intervenes adjusting the final decision step without touching the model itself.*

### 3.3 Important components

- The raw predicted probability produced by the model before any cutoff is applied.
- The chosen threshold that can be moved up or down from the default 0.5.
- The resulting trade-off between catching more minority cases and raising more false alarms.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a classification model as usual and obtain its predicted probabilities.
> - Try several different threshold values instead of the default 0.5.
> - Evaluate per-class metrics at each threshold.
> - Choose the threshold that best reflects the real-world costs of your specific problem.

### 4.2 Internal processing

![A default threshold of 0.5 being lowered catching more minority class cases but raising more false alarms](../images/threshold-tuning/1785743427108-115990922.png)

*This trade-off is the central decision to make when tuning a threshold for a specific real-world problem.*

### 4.3 Data flow

A model's raw probability outputs are compared against a chosen threshold producing the final class prediction used in practice. The threshold is picked on a validation set that the model did not train on. It is then frozen and the test set is used once to report honest numbers before deployment.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered handling datasets with unequal class sizes using several complementary techniques. The next module shifts focus to choosing the most useful features for a model called feature selection.

![This module covering handling datasets with unequal class sizes with the next module covering choosing the most useful features](../images/threshold-tuning/1785743428639-292356351.png)

*Having thoroughly covered class imbalance the next module addresses a different equally important part of building a good model.*

### 5.2 Component interaction

- Threshold tuning works alongside every other technique covered in this module including resampling and class weighting.
- It relies directly on the classification evaluation metrics covered in Module 17 like precision and recall.
- A well-tuned threshold is often the final practical step after choosing a resampling or weighting strategy.

### 5.3 Scalability considerations

Threshold tuning is extremely cheap computationally since it only requires evaluating existing predictions at different cutoff values. You score the validation set once and then sweep hundreds of cutoffs over the saved probabilities in milliseconds. Even tools that cross-validate the threshold only need to fit the model a few times.

### 5.4 Where it fits in production

Production systems apply a carefully chosen fixed threshold consistently to every new prediction based on validated real-world cost trade-offs.

---

## 6. Examples

### 6.1 Beginner example

Try several threshold values on an imbalanced validation set and watch precision and recall shift.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import precision_score, recall_score

X, y = make_classification(
    n_samples=4000, n_features=6, n_informative=3,
    weights=[0.95], class_sep=0.9, random_state=1
)
X_train, X_val, y_train, y_val = train_test_split(
    X, y, test_size=0.3, stratify=y, random_state=1
)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
proba = model.predict_proba(X_val)[:, 1]

for threshold in [0.5, 0.3, 0.2, 0.1]:
    pred = (proba >= threshold).astype(int)
    print(f"threshold={threshold:.1f} "
          f"flagged={pred.sum():3d} "
          f"precision={precision_score(y_val, pred):.2f} "
          f"recall={recall_score(y_val, pred):.2f}")
```

At the default 0.5 the model flags only 24 rows with precision 0.96 but recall is just 0.35. At 0.3 it flags 42 rows with precision 0.71 and recall 0.46. At 0.1 it flags 135 rows and recall climbs to 0.69 while precision drops to 0.33. Every step down catches more positives and raises more false alarms.

### 6.2 Intermediate example

Use precision_recall_curve to check every possible cutoff and pick one by a stated rule.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import precision_recall_curve

X, y = make_classification(
    n_samples=4000, n_features=6, n_informative=3,
    weights=[0.95], class_sep=0.9, random_state=1
)
X_train, X_val, y_train, y_val = train_test_split(
    X, y, test_size=0.3, stratify=y, random_state=1
)

model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
proba = model.predict_proba(X_val)[:, 1]

precision, recall, thresholds = precision_recall_curve(y_val, proba)
precision, recall = precision[:-1], recall[:-1]

ok = recall >= 0.60
best = np.argmax(np.where(ok, precision, -1))
print(f"Highest precision with recall >= 0.60")
print(f"threshold={thresholds[best]:.3f} precision={precision[best]:.2f} recall={recall[best]:.2f}")

f1 = 2 * precision * recall / (precision + recall + 1e-12)
best_f1 = np.argmax(f1)
print(f"Best F1 threshold={thresholds[best_f1]:.3f} F1={f1[best_f1]:.2f}")
```

The first rule asks for the highest precision while still catching at least 60 percent of positives. It picks a threshold of 0.148 with precision 0.50 and recall 0.63. The second rule maximises F1 and picks 0.246 with an F1 of 0.58. Note that precision_recall_curve returns one more precision and recall value than thresholds so the last value is dropped before matching them up.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Medical screening models often use a deliberately lowered threshold accepting more false alarms to avoid the far more serious cost of missing an actual disease case. A flagged patient gets a confirmatory test which is cheap compared with a missed diagnosis. The opposite happens in email marketing where a high threshold avoids annoying customers who are unlikely to respond.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. Missing a fraud case costs Rs 5000 and a false alarm costs Rs 200 for a customer support call. scikit-learn's TunedThresholdClassifierCV searches for the threshold that gives the lowest total cost using cross-validation on the training data only. The test set is touched once at the end.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split, TunedThresholdClassifierCV
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import make_scorer, precision_score, recall_score

rng = np.random.default_rng(42)
n = 6000
data = pd.DataFrame({
    "amount": rng.lognormal(7, 1, n),
    "night_txn": rng.integers(0, 2, n),
    "new_device": rng.integers(0, 2, n),
})
risk = 0.0004 * data["amount"] + 1.5 * data["night_txn"] + 2 * data["new_device"]
data["is_fraud"] = (risk + rng.normal(0, 1.2, n) > 5.2).astype(int)

X = data[["amount", "night_txn", "new_device"]]
y = data["is_fraud"]
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=0
)

def business_gain(y_true, y_pred):
    missed = ((y_true == 1) & (y_pred == 0)).sum()
    false_alarm = ((y_true == 0) & (y_pred == 1)).sum()
    return -(5000 * missed + 200 * false_alarm)

base = LogisticRegression(max_iter=1000)
tuned = TunedThresholdClassifierCV(
    base, scoring=make_scorer(business_gain), cv=5, random_state=0
)
tuned.fit(X_train, y_train)
base.fit(X_train, y_train)

print(f"Chosen threshold: {tuned.best_threshold_:.3f}")
for name, model in [("default 0.5", base), ("tuned", tuned)]:
    pred = model.predict(X_test)
    print(f"{name:<12} precision={precision_score(y_test, pred):.2f} "
          f"recall={recall_score(y_test, pred):.2f} "
          f"cost=Rs {-business_gain(y_test.to_numpy(), pred)}")
```

The chosen threshold is 0.041. At the default 0.5 the model has precision 0.73 and recall 0.37 and the test set cost is Rs 363200. The tuned model has precision 0.23 and recall 0.96 and the cost falls to Rs 98600. Precision looks worse yet the business loses far less money because missed fraud is 25 times more expensive than a false alarm.

### 7.2 Code explanation

- business_gain turns the confusion matrix into money. Higher is better so it returns the negative of the total cost.
- make_scorer wraps that function so scikit-learn can use it as a scoring rule.
- TunedThresholdClassifierCV fits the model inside 5 fold cross-validation and tries 100 thresholds by default. It keeps the one with the best score and stores it in best_threshold_.
- base is the same model with the default 0.5 cutoff so the two can be compared fairly on the same test rows.
- You can do the same by hand with predict_proba and a loop as in the examples above.

### 7.3 Best coding practices

- Choose a threshold based on validation data never based on the test set.
- Base the final threshold choice on the real-world cost of false alarms versus missed cases.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: predict_proba and decision_function and precision_recall_curve and roc_curve. Since version 1.5 it also has TunedThresholdClassifierCV to search for a threshold and FixedThresholdClassifier to wrap a model with a threshold you already chose.
- Matplotlib for visualizing how metrics shift across different threshold values.

### 8.2 Frameworks

Most classification frameworks expose raw probability outputs making threshold tuning broadly applicable across tools. XGBoost and LightGBM and CatBoost all have predict_proba. Deep learning models give probabilities through a sigmoid or softmax output. The threshold logic is a single comparison that you write yourself.

### 8.3 Tools

Precision-recall curve tools covered in Module 17 help visualize the full range of threshold trade-offs systematically.

### 8.4 When to use each

Use threshold tuning after training especially in combination with resampling or class weighting. If your model must be shipped as one object use FixedThresholdClassifier so the cutoff travels with it. This closes Module 7 on Handling Imbalanced Data. The next module moves into Feature Selection.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Requires no retraining or changes to the model or data.
- Directly lets a team encode the real-world costs of different types of mistakes.

### 9.2 Drawbacks

- Choosing a threshold requires a clear understanding of the real-world costs involved.
- A poorly chosen threshold can hurt performance just as easily as a well-chosen one can help.
- It cannot add information. If the model ranks positives and negatives poorly no threshold will separate them well.
- The best threshold depends on the class balance. If the fraud rate in production changes the old threshold may stop being right.

### 9.3 Trade-offs

Threshold tuning gives fine control after training with almost no extra cost. But it trades away simplicity requiring careful judgment about real-world trade-offs.

### 9.4 Common mistakes

- Choosing a threshold based on the test set rather than a separate validation set.
- Sticking with the default 0.5 threshold without considering whether it actually fits the problem.
- Tuning the threshold on training predictions where the model is overconfident.
- Using model.predict() in production after tuning which still applies 0.5 and ignores your chosen threshold.

---

## 10. Best Practices

### 10.1 Industry standards

Always choose a threshold using validation data never the test set to avoid an overly optimistic result.

### 10.2 Optimization techniques

Use a precision-recall curve to visualize the full range of threshold trade-offs before committing to one.

### 10.3 Performance recommendations

Base the final threshold choice on a clear understanding of the real-world cost of a false alarm versus a missed case.

---

## 11. Real Company Usage

### 11.1 Google

Google's Machine Learning Crash Course teaches the classification threshold as its own topic. It shows how moving the threshold changes the confusion matrix and stresses that the right value depends on the relative cost of false positives and false negatives.

### 11.2 OpenAI

OpenAI's Moderation API returns a score for every category such as harassment or violence along with a flagged result. Developers can use the scores to set their own stricter or looser cutoffs for their product which is threshold tuning on a model they did not train.

### 11.3 Microsoft

Azure OpenAI content filtering lets customers choose at which severity level harmful content gets blocked for each category. Picking a severity level is the same decision as picking a threshold on a classifier score.

### 11.4 scikit-learn

scikit-learn added TunedThresholdClassifierCV and FixedThresholdClassifier in version 1.5 because so many users were hand writing threshold loops. Its documentation example tunes a threshold against a cost matrix much like the code in this lesson.

### 11.5 Production architecture

Production systems apply a carefully validated fixed threshold consistently often revisiting it periodically as real-world costs or data patterns shift.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Tune the decision threshold for a real imbalanced classification model and choose the best fit for a specific scenario.

### 12.2 Step-by-step implementation

1. Load a dataset with a significant class imbalance and train a classification model.
2. Obtain predicted probabilities on a validation set.
3. Evaluate precision and recall across several different threshold values.
4. Choose a final threshold based on a stated real-world cost trade-off.

### 12.3 Production-ready approach

A production-ready approach documents the chosen threshold and the real-world reasoning behind it clearly revisiting the choice periodically as conditions change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing a threshold using the test set silently inflating the reported evaluation results. Another frequent bug is tuning a threshold in a notebook and then calling model.predict() in the serving code. predict() still uses 0.5 so the tuned value is lost. Either compare predict_proba against the threshold in code or wrap the model in FixedThresholdClassifier.

### 13.2 Debugging techniques

If real-world performance does not match validation results check whether the threshold was tuned on the wrong dataset split. Then compare the share of rows flagged in production with the share flagged on validation data. A big gap usually means the input data or the fraud rate has shifted.

### 13.3 Monitoring

Monitor real-world precision and recall in production since the ideal threshold can shift as underlying data patterns change over time.

### 13.4 Logging

Log the exact threshold used for every production prediction making later analysis and adjustment easier.

### 13.5 Security

If a public API returns your raw scores attackers can probe it and learn how close a request is to the cutoff. They then tweak inputs until they land just below it. Return only the final decision to untrusted callers and keep the threshold value out of client side code.

### 13.6 Cost optimization

Threshold tuning adds essentially no computational cost making it one of the most cost-effective techniques covered in this module.

---

## 14. Summary

### 14.1 Key takeaways

- Threshold tuning adjusts the probability cutoff used to make final predictions.
- It requires no retraining or changes to the model or data.
- The right threshold depends on the real-world cost of false alarms versus missed cases.

### 14.2 Important points to remember

- Always tune the threshold using validation data never the test set.
- Combine threshold tuning with resampling or class weighting for the best results.
- Revisit the chosen threshold periodically as real-world conditions change.

### 14.3 Quick revision

Threshold tuning adjusts the probability cutoff used for final predictions letting a team encode real-world costs without retraining. This closes Module 7 on Handling Imbalanced Data. The next module moves into Feature Selection.

