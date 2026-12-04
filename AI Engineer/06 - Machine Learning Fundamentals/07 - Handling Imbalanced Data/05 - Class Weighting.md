# Class Weighting

*AI Engineer › Machine Learning Fundamentals › Handling Imbalanced Data* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/class-weighting

The previous lesson covered generating new synthetic training examples. This lesson introduces a fundamentally different approach: leaving the data completely unchanged and instead adjusting how much each class matters during training.

![Minority class errors weighted more heavily so the model pays more attention to them](../images/class-weighting/1785841715968-867534351.png)

*This is exactly what class weighting does: it makes mistakes on the minority class cost more during training.*

---

## 1. Introduction

### 1.1 What is it?

Class weighting assigns a higher importance or penalty to mistakes made on the minority class during model training without changing the dataset itself. Most models learn by adding up a loss value for every training row and trying to make that total as small as possible. Class weighting multiplies each row's loss by a weight that depends on its class. If fraud rows carry a weight of 10 then one missed fraud case hurts the total as much as ten ordinary mistakes.

### 1.2 Why does it exist?

Resampling techniques from the earlier lessons in this module change the data. Under-sampling throws rows away and over-sampling or SMOTE adds copies or synthetic rows. Class weighting achieves a similar effect by changing how much each mistake costs during training instead. Nothing is deleted and nothing is invented so the model still sees every real row exactly once.

### 1.3 Why should you learn it?

Class weighting is often simpler to apply than resampling and is directly supported by many popular algorithms out of the box. In scikit-learn it is one argument. In XGBoost and LightGBM it is one parameter. In PyTorch it is one tensor passed to the loss function. Knowing what that argument really does helps you avoid the common trap of turning it on and then judging the model by plain accuracy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A safety inspector treats a missed critical defect far more seriously than a missed minor cosmetic flaw even without changing what they actually inspect. Class weighting works the same way treating minority class mistakes as more serious without changing the data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fraud detection model trained normally learns to mostly ignore fraud since it is rare. Class weighting tells the model that missing a fraud case is far more costly than falsely flagging a legitimate transaction.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without class weighting or resampling a model trained on imbalanced data has no reason to treat the rare often more important class with any special attention.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Class weight | A multiplier controlling how heavily mistakes on a class are penalized |
| Balanced class weight | An automatic scheme where each class gets weight n_samples / (n_classes x rows_in_that_class) |
| Sample weight | A weight attached to each individual row. Class weights are a special case where every row of a class shares the same value |
| Cost-sensitive learning | The broader idea of treating different mistakes with different costs |

### 3.2 Fundamental principles

Instead of adding or removing data class weighting changes the training penalty making mistakes on the minority class cost the model more during learning. With the balanced scheme the total weight of each class becomes equal. A dataset with 950 normal rows and 50 fraud rows gives normal rows a weight of about 0.53 and fraud rows a weight of 10. Both classes then contribute 500 units of weight to the loss so the model can no longer win by ignoring fraud.

![A model misclassifying a minority example having a larger penalty applied and learning to take the minority class seriously](../images/class-weighting/1785743346438-739666247.png)

*This is exactly the mechanism through which class weighting shapes model behavior without touching the underlying data.*

### 3.3 Important components

- The class weight values often set automatically based on class frequency.
- The loss function that uses these weights to adjust training penalties.
- Built-in support in many algorithms like a simple class_weight parameter.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check whether your chosen algorithm supports a class weighting option.
> - Set the weights automatically based on class frequency or define them manually.
> - Train the model as usual letting it apply the higher penalty internally.
> - Evaluate using per-class metrics to confirm the weighting actually helped.

### 4.2 Internal processing

![The original dataset staying unchanged with only the training penalty changing together making up class weighting](../images/class-weighting/1785743347993-222256702.png)

*This is the defining characteristic of class weighting achieving better minority class attention without ever touching the original data.*

### 4.3 Data flow

The original unchanged dataset flows into training while an adjusted penalty structure shapes how the model responds to mistakes on each class. Inside the model the weights act only on the loss and its gradients. At prediction time nothing extra happens. The trained model simply has a decision boundary that has moved towards the majority class so more rows get labelled as the minority class.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers changing how training penalizes mistakes. The next lesson covers a related but different idea: changing how a trained model's predictions get decided called threshold tuning.

![This lesson covering changing how training penalizes mistakes with the next lesson covering changing how predictions get decided](../images/class-weighting/1785743349420-263482425.png)

*Class weighting changes training itself. The next lesson changes something that happens after training at prediction time.*

### 5.2 Component interaction

- Class weighting is a genuine alternative to the resampling techniques covered earlier in this module.
- It is directly supported by many algorithms covered in Module 10 and Module 11.
- Threshold tuning covered in the next lesson can be combined with class weighting for even better control.

### 5.3 Scalability considerations

Class weighting adds essentially no extra computational cost since it only changes how existing training penalties are calculated. The dataset size stays the same which is a real advantage over over-sampling and SMOTE where the training set can grow several times larger. For very large datasets teams sometimes combine both ideas. They downsample the majority class to save compute and then upweight the kept majority rows so the model still sees the true balance.

### 5.4 Where it fits in production

Since class weighting does not change the data it fits naturally into any existing production training pipeline with minimal extra complexity.

---

## 6. Examples

### 6.1 Beginner example

See exactly what weights the balanced option produces for a dataset with 950 normal and 50 fraud rows.

```python
import numpy as np
from sklearn.utils.class_weight import compute_class_weight

y = np.array([0] * 950 + [1] * 50)
weights = compute_class_weight(class_weight="balanced", classes=np.array([0, 1]), y=y)

print(f"Weight for class 0 (normal): {weights[0]:.3f}")
print(f"Weight for class 1 (fraud):  {weights[1]:.3f}")
print(f"Total weight of class 0 rows: {950 * weights[0]:.0f}")
print(f"Total weight of class 1 rows: {50 * weights[1]:.0f}")
```

This prints a weight of 0.526 for class 0 and 10.000 for class 1. The total weight of each class comes out to 500 which is exactly what balanced means. The formula is n_samples / (n_classes x rows_in_class) so it is 1000 / (2 x 950) for normal rows and 1000 / (2 x 50) for fraud rows.

### 6.2 Intermediate example

Compare no weighting with a manual weight of 5 and with the balanced option on the same imbalanced data.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import precision_score, recall_score

X, y = make_classification(
    n_samples=5000, n_features=8, n_informative=4,
    weights=[0.97], class_sep=0.8, random_state=7
)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.3, stratify=y, random_state=7
)

for setting in [None, {0: 1, 1: 5}, "balanced"]:
    model = LogisticRegression(class_weight=setting, max_iter=1000)
    model.fit(X_train, y_train)
    pred = model.predict(X_test)
    print(f"class_weight={str(setting):<14} "
          f"recall={recall_score(y_test, pred):.2f} "
          f"precision={precision_score(y_test, pred):.2f}")
```

The output shows the trade-off clearly. With no weighting recall on the rare class is 0.24 and precision is 0.86. A manual weight of 5 lifts recall to 0.63 with precision 0.51. The balanced option pushes recall to 0.76 but precision falls to 0.12. Higher weights catch more of the rare class and raise more false alarms so the right weight depends on what each kind of mistake costs your business.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A UPI fraud team might score lakhs of transactions a day where only a tiny fraction are fraud. Retraining with class weighting keeps the data pipeline untouched because no rows are copied or deleted. The team usually picks the weight together with a decision threshold since the weight alone decides how many legitimate customers get their payments blocked.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on a synthetic transactions table where about 8 percent of rows are fraud. It trains the same logistic regression model with and without class weighting and prints a per-class report for both.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report

rng = np.random.default_rng(42)
n = 4000
data = pd.DataFrame({
    "amount": rng.lognormal(7, 1, n),
    "night_txn": rng.integers(0, 2, n),
    "new_device": rng.integers(0, 2, n),
})
risk = 0.0004 * data["amount"] + 1.5 * data["night_txn"] + 2 * data["new_device"]
noise = rng.normal(0, 1.2, n)
data["is_fraud"] = (risk + noise > 5.2).astype(int)
print("Fraud share:", round(data["is_fraud"].mean(), 3))

X = data[["amount", "night_txn", "new_device"]]
y = data["is_fraud"]
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=0
)

plain = LogisticRegression(max_iter=1000).fit(X_train, y_train)
weighted = LogisticRegression(class_weight="balanced", max_iter=1000).fit(X_train, y_train)

print("Without class weighting")
print(classification_report(y_test, plain.predict(X_test), digits=2))
print("With class_weight='balanced'")
print(classification_report(y_test, weighted.predict(X_test), digits=2))
```

The data has a fraud share of 0.08. Without weighting the model reaches 0.94 accuracy but catches only 34 percent of fraud (recall 0.34) with precision 0.87. With class_weight='balanced' fraud recall jumps to 0.95 while precision drops to 0.25 and accuracy falls to 0.77. Accuracy went down yet the model became far more useful for catching fraud. This is why per-class metrics matter more than accuracy on imbalanced data.

### 7.2 Code explanation

- class_weight="balanced" automatically calculates weights inversely proportional to class frequency.
- stratify=y in train_test_split keeps the same fraud share in the train and test sets. Without it a small test set might hold very few fraud rows.
- max_iter=1000 gives the solver enough iterations to converge on unscaled features.
- classification_report prints precision and recall and F1 for each class so you can see what happened to the minority class instead of only overall accuracy.
- The model treats mistakes on the rarer class as more costly during training without any change to the data itself.

### 7.3 Best coding practices

- Start with the automatic "balanced" option before manually tuning specific class weights.
- Always evaluate using per-class metrics to confirm the weighting actually helped.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: class_weight="balanced" or a dict such as {0: 1, 1: 5} on LogisticRegression and SVC and DecisionTreeClassifier and RandomForestClassifier and many more. Estimators without that argument often accept sample_weight in fit().
- XGBoost: scale_pos_weight for binary problems. Its documentation suggests starting with sum(negative rows) / sum(positive rows).
- LightGBM: is_unbalance=True or scale_pos_weight for binary problems and class_weight in its scikit-learn style API.
- PyTorch: the weight argument of nn.CrossEntropyLoss and pos_weight of nn.BCEWithLogitsLoss.
- Keras: the class_weight argument of model.fit().

### 8.2 Frameworks

Most major machine learning frameworks include some form of built-in class weighting support. The names differ but the idea is the same: each row's loss is multiplied by a number before the model updates itself. If a framework only supports sample_weight you can build class weights yourself by giving every row the weight of its class.

### 8.3 Tools

Evaluation tools that report per-class metrics covered in Module 17 are essential for judging the effect of class weighting.

### 8.4 When to use each

Use class weighting when your algorithm supports it and you prefer not to modify the underlying dataset. Prefer resampling when the algorithm has no weighting option such as k-nearest neighbors or when you want to shrink a huge majority class to save training time. The next lesson covers Threshold Tuning adjusting how predictions get decided after training.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Requires no changes to the underlying dataset.
- Often built directly into popular algorithms making it simple to apply.

### 9.2 Drawbacks

- Not every algorithm supports class weighting natively. k-nearest neighbors in scikit-learn has no class_weight option.
- Manually tuning custom weights can require careful experimentation.
- Predicted probabilities get distorted. A balanced model might say 0.6 for a row whose true fraud chance is only 0.05 so the scores should not be read as real probabilities without recalibration.
- Very large weights amplify label noise in the minority class since each wrong label now counts many times.

### 9.3 Trade-offs

Class weighting is simple and requires no data changes. But it trades away the flexibility that resampling techniques offer for algorithms without native weighting support. It also gives no new information to the model. SMOTE at least creates new points between real minority rows while weighting only makes the existing ones louder.

### 9.4 Common mistakes

- Assuming every algorithm supports class weighting when some do not.
- Forgetting to evaluate with per-class metrics missing whether the weighting actually helped.
- Using weighting and heavy over-sampling together which can double count the minority class.
- Treating the predicted probabilities of a weighted model as calibrated risk scores.

---

## 10. Best Practices

### 10.1 Industry standards

Start with the automatic "balanced" class weighting option before manually tuning specific values. Then treat the weight as a hyperparameter. Try a few values such as 1 and 3 and 10 and balanced inside cross-validation and pick the one that gives the best score on a metric that matches the business cost such as recall at a fixed precision.

### 10.2 Optimization techniques

Combine class weighting with threshold tuning covered in the next lesson for finer control over model behavior.

### 10.3 Performance recommendations

Compare class weighting against resampling techniques to find the best fit for a specific algorithm and dataset.

---

## 11. Real Company Usage

### 11.1 Google

Google's Machine Learning Crash Course recommends a two step recipe for imbalanced data: downsample the majority class and then upweight the downsampled examples by the same factor. This is class weighting used to undo the bias that downsampling would otherwise introduce.

### 11.2 Microsoft

LightGBM was developed at Microsoft and ships with is_unbalance and scale_pos_weight parameters for binary problems. These are the gradient boosting versions of the same idea and you will meet LightGBM later in this module.

### 11.3 Meta

PyTorch which came out of Meta AI lets you pass a weight tensor to nn.CrossEntropyLoss and a pos_weight tensor to nn.BCEWithLogitsLoss. Deep learning models for rare classes use exactly this mechanism.

### 11.4 scikit-learn

scikit-learn's balanced option uses the formula n_samples / (n_classes x bincount) which its documentation credits to King and Zeng's 2001 paper on logistic regression for rare events data.

### 11.5 Production architecture

Production training pipelines commonly favor class weighting when the underlying algorithm supports it avoiding the need for a separate resampling step. The weight lives in the model config next to other hyperparameters so it is versioned and reviewed like any other setting.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply class weighting to a real imbalanced dataset and compare model performance against resampling.

### 12.2 Step-by-step implementation

1. Load a dataset with a significant class imbalance.
2. Train a model with default settings and evaluate per-class metrics.
3. Retrain the same model with class_weight="balanced".
4. Compare per-class performance metrics between the two approaches.

### 12.3 Production-ready approach

A production-ready approach documents the chosen class weighting scheme clearly and validates its effect using proper per-class metrics before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming class weighting is active by default when many algorithms require it to be explicitly enabled. In scikit-learn the default is class_weight=None which means every class has weight 1. Another bug is passing a dict keyed by the wrong labels. If your labels are the strings "yes" and "no" then a dict like {0: 1, 1: 10} does not match them and scikit-learn raises an error.

### 13.2 Debugging techniques

If a model still ignores the minority class after applying class weighting confirm the weighting parameter was actually set correctly. Print model.get_params() to check it. Then compare the confusion matrix with and without weighting. If nothing moves the features may simply carry little signal about the minority class and no weight can fix that.

### 13.3 Monitoring

Monitor per-class performance in production since class weighting alone does not guarantee good real-world minority class detection.

### 13.4 Logging

Log the exact class weighting scheme used for each trained model version.

### 13.5 Security

Class weights multiply the influence of every minority row. If an attacker can slip a few wrongly labelled rows into the minority class those rows now count ten or more times. Protect the labelling pipeline and review new minority class labels before they enter training.

### 13.6 Cost optimization

Class weighting adds essentially no extra computational cost compared to resampling techniques.

---

## 14. Summary

### 14.1 Key takeaways

- Class weighting adjusts training penalties without changing the underlying dataset.
- It is often built directly into popular algorithms.
- It should be validated using per-class metrics not plain accuracy.

### 14.2 Important points to remember

- Start with automatic "balanced" weighting before manual tuning.
- Confirm your chosen algorithm actually supports class weighting.
- Compare class weighting against resampling for your specific problem.

### 14.3 Quick revision

Class weighting adjusts how heavily training penalizes mistakes on each class achieving better balance without changing the underlying data. The next lesson covers Threshold Tuning adjusting how predictions get decided after training.

