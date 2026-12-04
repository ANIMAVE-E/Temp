# Accuracy

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/accuracy

Accuracy is the simplest way to measure how often a classification model's predictions are correct. It is usually the first number people look at and it is also the easiest one to be fooled by. This lesson covers both sides.

![Correct predictions divided by total predictions giving overall accuracy](../images/accuracy/1785842288389-692981811.png)

*This is exactly what accuracy measures: the simple fraction of predictions the model got right.*

---

## 1. Introduction

### 1.1 What is it?

Accuracy measures the fraction of a classification model's predictions that are correct out of all predictions made. For two classes accuracy = (TP + TN) / (TP + TN + FP + FN) where TN counts true negatives. For any number of classes it is simply correct predictions divided by total predictions.

### 1.2 Why does it exist?

Accuracy exists because it is the most intuitive possible way to ask how good a classification model is: how often is it simply right?

### 1.3 Why should you learn it?

Accuracy is the first metric everyone learns for classification and understanding its limits is essential before learning more advanced metrics.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A spam filter that correctly labels 950 out of 1000 emails has 95 percent accuracy. This single number gives a quick first impression of how well the filter works.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A manager wants one simple number to report on a new classification system's overall quality. Accuracy provides an easy immediately understandable starting point.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without accuracy as a starting point there would be no simple baseline to compare more advanced classification metrics against.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Correct predictions | Cases where the model's predicted class matches the actual class |
| Total predictions | The full count of predictions made correct or not |
| Class imbalance | A situation where one class appears far more often than another |
| Majority-class baseline | A dummy model that always predicts the most common class; its accuracy equals that class's share of the data |
| Balanced accuracy | The average of the recall of each class so every class counts equally |
| Error rate | 1 minus accuracy |

### 3.2 Fundamental principles

Accuracy is simply the count of correct predictions divided by the total number of predictions made. If a model labels 1000 emails and gets 950 right its accuracy is 950 / 1000 = 0.95 and its error rate is 0.05.

![Counting every correct prediction dividing by the total number of predictions and getting the accuracy score](../images/accuracy/1785750898259-843619209.png)

*This single division is the entire calculation behind accuracy.*

### 3.3 Important components

- Correct predictions the count of cases the model classified rightly.
- Total predictions the full count used as the denominator.
- Class imbalance a hidden trap that can make accuracy misleading.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the model on a set of test data.
> - Compare every prediction against the actual class.
> - Count how many predictions were correct.
> - Divide by the total number of predictions.

### 4.2 Internal processing

Internally accuracy checks every prediction against the actual label and counts the matches. In a confusion matrix those matches are the diagonal cells so accuracy is the sum of the diagonal divided by the sum of all cells.

### 4.3 Data flow

Predicted and actual class labels flow into a simple comparison producing a count of correct predictions that is then divided by the total.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If 99 percent of the data belongs to one class a model that always predicts that one class scores 99 percent accuracy despite being completely useless. This is accuracy's biggest weakness.

![99 percent of data belonging to one class always predicting that class alone and getting 99 percent accuracy despite being useless](../images/accuracy/1785750899717-822815144.png)

*This imbalance trap is exactly why metrics like precision recall and balanced accuracy are so important.*

### 5.2 Component interaction

- Accuracy is the first thing to doubt on imbalanced data such as fraud or rare disease detection.
- It uses the diagonal of the same confusion matrix that precision and recall read from.
- Precision recall and F1 score dig deeper into the quality of the positive predictions.

### 5.3 Scalability considerations

Accuracy is extremely cheap to compute requiring only a single pass over the predictions.

### 5.4 Where it fits in production

Accuracy is often reported as a first high-level metric though production systems usually track more detailed metrics alongside it.

---

## 6. Examples

### 6.1 Beginner example

Calculate accuracy by hand for a three class classifier and check it against scikit-learn.

```python
from sklearn.metrics import accuracy_score

y_true = ["cat", "dog", "dog", "cat", "bird", "dog", "cat", "bird", "dog", "cat"]
y_pred = ["cat", "dog", "cat", "cat", "bird", "dog", "dog", "bird", "dog", "cat"]

correct = sum(t == p for t, p in zip(y_true, y_pred))
print(correct, len(y_true), correct / len(y_true))   # 8 10 0.8
print(accuracy_score(y_true, y_pred))                # 0.8
```

### 6.2 Intermediate example

An accuracy score measured on a test set is an estimate with uncertainty. The standard error is √(p × (1 − p) / n) so a 95 percent confidence interval is roughly p ± 1.96 × that value. The same 85 percent accuracy means much more on 1000 test cases than on 100.

```python
import math

def accuracy_interval(correct, total, z=1.96):
    p = correct / total
    margin = z * math.sqrt(p * (1 - p) / total)
    return round(p, 3), round(p - margin, 3), round(p + margin, 3)

print(accuracy_interval(85, 100))    # (0.85, 0.78, 0.92)
print(accuracy_interval(850, 1000))  # (0.85, 0.828, 0.872)
```

On 100 test cases the true accuracy could be anywhere from about 78 to 92 percent. So a model that scores 86 percent is not clearly better than one that scores 84 percent unless the test set is large.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fraud detection teams learned early on that accuracy alone is dangerously misleading since fraud is rare and a model that predicts no fraud ever still scores extremely high accuracy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on a fraud style dataset where only 1 percent of cases are positive. It compares a dummy model that never predicts fraud with two logistic regression models on a held-out test set.

```python
from sklearn.datasets import make_classification
from sklearn.dummy import DummyClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, balanced_accuracy_score, recall_score

X, y = make_classification(n_samples=10000, n_features=10, weights=[0.99, 0.01], flip_y=0, random_state=0)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)

baseline = DummyClassifier(strategy="most_frequent").fit(X_train, y_train)
model = LogisticRegression(max_iter=1000).fit(X_train, y_train)
weighted = LogisticRegression(max_iter=1000, class_weight="balanced").fit(X_train, y_train)

for name, m in [("Always no fraud", baseline), ("Logistic regression", model), ("Balanced weights", weighted)]:
    pred = m.predict(X_test)
    print(name,
          round(accuracy_score(y_test, pred), 3),
          round(balanced_accuracy_score(y_test, pred), 3),
          round(recall_score(y_test, pred), 3))
# Always no fraud 0.99 0.5 0.0
# Logistic regression 0.99 0.55 0.1
# Balanced weights 0.849 0.808 0.767
```

### 7.2 Code explanation

- The dummy model never predicts fraud and still scores 0.99 accuracy because 99 percent of transactions are genuine.
- Plain logistic regression also scores 0.99 but catches only 10 percent of fraud. Accuracy cannot tell these two apart.
- With class_weight="balanced" accuracy drops to 0.849 yet the model now catches 76.7 percent of fraud. For a fraud team this is by far the most useful model even though it has the lowest accuracy.
- balanced_accuracy_score averages recall over both classes so it is 0.5 for the useless dummy and rises with the useful model.

### 7.3 Best coding practices

- Never rely on accuracy alone for imbalanced classification problems.
- Always check class distribution before trusting an accuracy score.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing accuracy_score balanced_accuracy_score top_k_accuracy_score and DummyClassifier for baselines.
- Keras offering accuracy metrics such as keras.metrics.BinaryAccuracy and CategoricalAccuracy during training.
- TorchMetrics providing accuracy for PyTorch training loops since core PyTorch does not ship metrics.

### 8.2 Frameworks

Virtually every machine learning framework includes accuracy as a default built-in classification metric.

### 8.3 Tools

Model training dashboards commonly plot accuracy over training epochs as a quick health check.

### 8.4 When to use each

Use accuracy on balanced datasets for a quick overview. Switch to precision recall F1 score or balanced accuracy whenever classes are imbalanced.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely simple and intuitive to understand.
- Cheap and fast to calculate.

### 9.2 Drawbacks

- Dangerously misleading on imbalanced datasets.
- Does not distinguish between different types of mistakes.

### 9.3 Trade-offs

Accuracy is simple and easy to explain. But it trades away any insight into how a model performs on a rare important minority class.

### 9.4 Common mistakes

- Reporting only accuracy for a fraud disease or other rare-event detection problem.
- Assuming a high accuracy score automatically means a genuinely useful model.

---

## 10. Best Practices

### 10.1 Industry standards

Check class balance first then decide whether accuracy alone is a fair metric or whether precision and recall are needed too.

### 10.2 Optimization techniques

Compare a model's accuracy against a simple majority-class baseline to see if it is actually adding value.

### 10.3 Performance recommendations

Always report accuracy alongside at least one other metric like precision recall or F1 score for imbalanced problems.

---

## 11. Real Company Usage

### 11.1 Image classification benchmarks

ImageNet results are reported as top-1 and top-5 accuracy. Top-5 counts a prediction as correct if the true label is among the model's five highest scoring classes.

### 11.2 LLM benchmarks

Multiple-choice benchmarks such as MMLU report plain accuracy: the share of questions where the model picked the correct option. With four options random guessing already scores about 25 percent so that is the baseline to beat.

### 11.3 Fraud and risk

Because fraud is rare fraud teams almost never report accuracy on its own. They report recall precision or the amount of fraud value caught.

### 11.4 Medical diagnosis

Diagnostic studies report sensitivity and specificity rather than accuracy because accuracy depends heavily on how common the disease is in the tested group.

### 11.5 Intent classification

Chatbot intent classifiers with many roughly balanced intents often use accuracy as a headline number and add per-intent recall to catch weak intents.

### 11.6 Production monitoring

Once true labels arrive teams track accuracy over time. A drop usually signals data drift but on imbalanced data a stable accuracy can still hide a collapse in minority class recall.

### 11.7 Accuracy for LLM outputs

For language model answers accuracy is usually exact match after normalization. Lowercase the text strip punctuation and extra spaces and then compare. Without normalization a correct answer such as New Delhi. with a full stop counts as wrong.

```python
import re
import string

def normalize(text):
    text = text.lower().strip()
    text = "".join(ch for ch in text if ch not in string.punctuation)
    return re.sub(r"\s+", " ", text)

predictions = ["New Delhi.", "mumbai", "Bengaluru ", "Chennai"]
references = ["New Delhi", "Mumbai", "Bengaluru", "Kolkata"]

raw = sum(p == r for p, r in zip(predictions, references)) / len(references)
normalized = sum(normalize(p) == normalize(r) for p, r in zip(predictions, references)) / len(references)
print(raw, normalized)   # 0.0 0.75
```

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple classification model and compare its accuracy against a naive majority-class baseline.

### 12.2 Step-by-step implementation

1. Load a classification dataset ideally with some class imbalance.
2. Fit a classification model on the data.
3. Calculate accuracy for the model and for a majority-class baseline.
4. Discuss whether accuracy alone tells the full story.

### 12.3 Production-ready approach

A production-ready approach reports accuracy alongside precision recall and other metrics suited to the specific class balance of the problem.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is celebrating a high accuracy score without checking whether the dataset is imbalanced.

### 13.2 Debugging techniques

If accuracy looks suspiciously high always check the class distribution and compare against a naive baseline first.

### 13.3 Monitoring

Monitor accuracy over time in production but always alongside metrics that catch problems on minority classes.

### 13.4 Logging

Log accuracy alongside the full confusion matrix so any imbalance-driven distortion is easy to spot later.

### 13.5 Security

Accuracy can be gamed if test data leaks into training or if the evaluation set is public. Keep a private held-out set and check for duplicates between training and test data before trusting a high score.

### 13.6 Cost optimization

Accuracy is computationally very cheap adding negligible cost to any evaluation pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Accuracy measures the fraction of correct predictions out of all predictions made.
- It is simple and intuitive but dangerously misleading on imbalanced data.
- It should almost always be paired with other classification metrics.

### 14.2 Important points to remember

- Always check class balance before trusting an accuracy score.
- Compare against a naive baseline to judge whether accuracy is meaningful.
- Use precision recall or F1 score for imbalanced problems.

### 14.3 Quick revision

Accuracy measures how often a classification model is simply correct but it can be dangerously misleading on imbalanced data. Always compare it with a majority-class baseline and pair it with precision recall or balanced accuracy when classes are uneven.

