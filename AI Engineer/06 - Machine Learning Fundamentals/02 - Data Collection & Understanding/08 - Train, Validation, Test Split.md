# Train, Validation, Test Split

*AI Engineer › Machine Learning Fundamentals › Data Collection & Understanding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/train-validation-test-split

The previous lesson covered avoiding data leakage. This lesson covers exactly where that split-first principle gets applied: dividing your data into training validation and test sets.

![A full dataset split into train validation and test portions](../images/train-validation-test-split/1785841418779-202619130.png)

*This is exactly the standard split used to train a model tune it and finally evaluate it honestly.*

---

## 1. Introduction

### 1.1 What is it?

A train-validation-test split divides your dataset into three separate parts each with its own distinct job during model development.

### 1.2 Why does it exist?

A model needs data to learn from data to tune decisions on and completely fresh data for an honest final check. One single dataset cannot do all three jobs well.

### 1.3 Why should you learn it?

Every serious machine learning project starts with this split. Getting it wrong quietly invalidates every result that follows because you can no longer tell whether the model learned real patterns or simply memorised the data it was checked on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think about preparing for a driving test. You practice on familiar roads a driving instructor checks your progress on a few different roads and the final exam happens on roads you have genuinely never driven before. Each stage serves a different purpose.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team keeps tuning their model against the same test set over and over. Eventually the model performs great on that specific test set but poorly on genuinely new customers because it was indirectly tuned to fit that one set of examples.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a proper three-way split a team has no honest way to know how a model will actually perform once it meets real unseen data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Training set | The data the model directly learns patterns from |
| Validation set | Data used to tune choices and compare models during development |
| Test set | Untouched data used only once for a final honest check |
| Hyperparameter | A setting you choose before training such as tree depth. The validation set helps you pick it |
| Stratified split | A split that keeps the share of each class the same in every set |
| random_state | A fixed seed that makes a random split come out the same every run |

### 3.2 Fundamental principles

Each of the three sets must serve only its own purpose. Mixing their roles quietly breaks the honesty of the entire evaluation.

Why is one held out set not enough? Every time you look at a score and change something in response you leak a little knowledge of that data into your choices. After fifty such changes the model is partly tuned to that set. The validation set absorbs this tuning. The test set is kept away from all of it so its score stays an unbiased estimate of performance on new data.

| Dataset size | Typical split | Reason |
|---|---|---|
| A few thousand rows | 70 / 15 / 15 or 60 / 20 / 20 | Each set needs enough rows for a stable score |
| Around a lakh rows | 80 / 10 / 10 | 10,000 rows already give a reliable estimate |
| Millions of rows | 98 / 1 / 1 | Even 1 percent is tens of thousands of examples |

![A full dataset dividing into a training set a validation set and a test set](../images/train-validation-test-split/1785740163939-734786646.png)

*A typical split keeps most of the data for training and divides the rest between validation and testing.*

### 3.3 Important components

- The training set used to fit the model.
- The validation set used to tune choices like hyperparameters.
- The test set touched only once at the very end.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide on a split ratio commonly 60 to 80 percent for training.
> - Split off the test set first and set it aside completely.
> - Split the remaining data into training and validation sets.
> - Train and tune your model using only the training and validation sets.
> - Check the test set exactly once at the very end for a final honest result.

### 4.2 Internal processing

![The training set teaching the model the validation set tuning choices during development and the test set giving a final honest check](../images/train-validation-test-split/1785740165278-913425507.png)

*Keeping these three roles cleanly separated is exactly what makes the final test score trustworthy.*

### 4.3 Data flow

Data flows from a single source into three separate non-overlapping groups each used at a different stage of the project.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson closes out Module 2 on data collection and understanding. The next module moves into exploring the training data deeply through exploratory data analysis.

![This lesson covering splitting data correctly with the next module covering exploring the training data deeply](../images/train-validation-test-split/1785740166725-991110284.png)

*A correct split sets up everything that follows starting with the deep exploratory analysis covered in the next module.*

### 5.2 Component interaction

- The training set flows directly into the exploratory data analysis covered in Module 3.
- The validation set is used repeatedly throughout feature engineering and model tuning in later modules.
- The test set stays untouched until the very final evaluation covered much later in this course.

### 5.3 Scalability considerations

For very large datasets even a small percentage set aside for validation and testing still gives plenty of examples. With 10 million rows a 1 percent test set has 100,000 examples which is more than enough for a stable score. Splitting is also cheap at this scale because it only shuffles row positions.

### 5.4 Where it fits in production

Production systems often keep a rolling time based test set so that the model is always checked against the most recent real world data before a new version goes live.

---

## 6. Examples

### 6.1 Beginner example

A random split can give very different class shares when one class is rare. Fraud is a good example because only a small share of transactions are fraud. Passing stratify keeps that share equal in every set.

```python
import pandas as pd
from sklearn.model_selection import train_test_split

data = pd.DataFrame({
    "amount": range(200),
    "is_fraud": [1 if i % 10 == 0 else 0 for i in range(200)]
})
X = data[["amount"]]
y = data["is_fraud"]

X_train_val, X_test, y_train_val, y_test = train_test_split(X, y, test_size=0.15, random_state=7)
print("Fraud share without stratify:", round(y_train_val.mean(), 3), "train+val vs", round(y_test.mean(), 3), "test")

X_train_val, X_test, y_train_val, y_test = train_test_split(X, y, test_size=0.15, random_state=7, stratify=y)
print("Fraud share with stratify:   ", round(y_train_val.mean(), 3), "train+val vs", round(y_test.mean(), 3), "test")
```

Running this prints:

```text
Fraud share without stratify: 0.112 train+val vs 0.033 test
Fraud share with stratify:    0.1 train+val vs 0.1 test
```

Without stratify the test set has only 3.3 percent fraud while the real rate is 10 percent. A test score on such a set would be misleading. With stratify both sets have exactly 10 percent fraud.

### 6.2 Intermediate example

The validation set is where you compare candidate models. You pick the winner using validation scores only and then check the test set once for the final number.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)
X_temp, X_test, y_temp, y_test = train_test_split(X, y, test_size=0.15, random_state=42, stratify=y)
X_train, X_val, y_train, y_val = train_test_split(X_temp, y_temp, test_size=0.1765, random_state=42, stratify=y_temp)
print("Sizes:", len(X_train), len(X_val), len(X_test))

candidates = {
    "logistic regression": make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000)),
    "decision tree": DecisionTreeClassifier(random_state=42),
}
val_scores = {}
for name, model in candidates.items():
    model.fit(X_train, y_train)
    val_scores[name] = model.score(X_val, y_val)
    print(f"{name} validation accuracy: {val_scores[name]:.3f}")

best_name = max(val_scores, key=val_scores.get)
print("Chosen on validation:", best_name)
print(f"Final test accuracy: {candidates[best_name].score(X_test, y_test):.3f}")
```

Running this prints:

```text
Sizes: 397 86 86
logistic regression validation accuracy: 1.000
decision tree validation accuracy: 0.953
Chosen on validation: logistic regression
Final test accuracy: 0.965
```

The second split uses test_size 0.1765 because 17.65 percent of the remaining 85 percent is about 15 percent of the full data. The final test score of 0.965 is a little lower than the perfect validation score. That is normal. The validation score is slightly optimistic because it was used to pick the winner while the test score is the honest one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Kaggle competitions show this lesson in public. During a contest the public leaderboard is scored on one part of the hidden test data. The final ranking uses a separate private part revealed only at the end. Teams that tuned their models again and again against the public leaderboard often drop many places when the private scores appear. Teams that trusted their own validation set usually hold their position.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example splitting a dataset into training validation and test sets.

```python
import pandas as pd
from sklearn.model_selection import train_test_split

data = pd.DataFrame({
    "feature": range(100),
    "target": [i % 2 for i in range(100)]
})

X = data[["feature"]]
y = data["target"]

X_train, X_temp, y_train, y_temp = train_test_split(X, y, test_size=0.3, random_state=42, stratify=y)
X_val, X_test, y_val, y_test = train_test_split(X_temp, y_temp, test_size=0.5, random_state=42, stratify=y_temp)

print("Train size:", len(X_train))
print("Validation size:", len(X_val))
print("Test size:", len(X_test))

train_ids, val_ids, test_ids = set(X_train.index), set(X_val.index), set(X_test.index)
print("Overlap train/val:", len(train_ids & val_ids))
print("Overlap train/test:", len(train_ids & test_ids))
print("Overlap val/test:", len(val_ids & test_ids))
```

Running this prints:

```text
Train size: 70
Validation size: 15
Test size: 15
Overlap train/val: 0
Overlap train/test: 0
Overlap val/test: 0
```

### 7.2 Code explanation

- The first split separates 70 percent training data from a temporary 30 percent chunk.
- The second split cuts that temporary chunk in half giving 15 percent validation and 15 percent test.
- stratify keeps the share of each target class the same in all three sets.
- random_state keeps the split the same across runs so results can be compared fairly.
- The overlap checks compare row index labels and confirm that no row sits in two sets.

### 7.3 Best coding practices

- Set aside the test set immediately before any tuning begins.
- Never look at test set results until the very end of a project.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn train_test_split the standard tool for random and stratified splits in Python.
- scikit-learn TimeSeriesSplit for data with a time order.
- scikit-learn GroupShuffleSplit when many rows belong to one customer or patient and they must stay together.
- pandas for inspecting split sizes date ranges and class shares.

### 8.2 Frameworks

scikit-learn provides the most widely used splitting function across the Python machine learning ecosystem.

### 8.3 Tools

Cross-validation tools covered later in this course extend this same splitting idea. They rotate which part of the data acts as validation so that you depend less on one lucky or unlucky split.

### 8.4 When to use each

Use train_test_split with stratify for most classification projects. Use a date based split when rows have a time order and a group based split when one person appears in many rows. This closes Module 2. The next module moves into Exploratory Data Analysis digging deeply into the training data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives an honest trustworthy final estimate of model performance.
- Keeps tuning decisions separate from the final evaluation avoiding hidden bias.

### 9.2 Drawbacks

- Reduces the amount of data available for actual training.
- A single random split can sometimes be unlucky especially with small datasets.

### 9.3 Trade-offs

More data reserved for validation and testing gives more reliable checks. But it leaves less data for the model to actually learn from.

### 9.4 Common mistakes

- Checking the test set multiple times during development quietly turning it into a second validation set.
- Splitting data randomly when the data has a time order causing future information to leak backward.

---

## 10. Best Practices

### 10.1 Industry standards

Set aside the test set early and check it only once at the very end of a project.

### 10.2 Optimization techniques

For time-based data split chronologically instead of randomly keeping the test set as the most recent period.

```python
import pandas as pd

sales = pd.DataFrame({
    "date": pd.date_range("2025-01-01", periods=12, freq="MS"),
    "orders": [120, 135, 150, 160, 158, 170, 182, 190, 205, 210, 230, 260]
})
sales = sales.sort_values("date")

train = sales[sales["date"] < "2025-09-01"]
val = sales[(sales["date"] >= "2025-09-01") & (sales["date"] < "2025-11-01")]
test = sales[sales["date"] >= "2025-11-01"]

for name, part in [("train", train), ("val", val), ("test", test)]:
    print(name, part["date"].min().date(), "to", part["date"].max().date(), len(part), "rows")
```

Running this prints:

```text
train 2025-01-01 to 2025-08-01 8 rows
val 2025-09-01 to 2025-10-01 2 rows
test 2025-11-01 to 2025-12-01 2 rows
```

Every validation month comes after every training month and the test months come last. This mirrors real use where a model trained on the past must predict the future.

### 10.3 Performance recommendations

Use cross-validation covered later in this course when a dataset is too small for a single validation set to feel reliable.

---

## 11. Real Company Usage

### 11.1 Google

Google's Machine Learning Crash Course teaches the same three way split. It warns that repeatedly evaluating on one set slowly makes that set less trustworthy and recommends a separate validation set for tuning.

### 11.2 OpenAI

OpenAI's fine tuning API accepts a separate validation file next to the training file. It reports validation loss during training so you can spot overfitting without touching your own final test data.

### 11.3 Meta

Meta publishes evaluation results for its Llama models on standard benchmarks kept separate from training data and includes contamination checks to confirm those test sets did not leak into training.

### 11.4 Netflix

The Netflix Prize used this discipline in public. The released data held a probe set for validation while the hidden qualifying set was split into a quiz half shown on the leaderboard and a test half used only to decide the winner.

### 11.5 Amazon

Amazon SageMaker built in algorithms accept separate train and validation data channels. Automatic model tuning picks hyperparameters using a validation metric such as validation:rmse.

### 11.6 Microsoft

Azure Machine Learning AutoML lets you supply separate validation data or ask for cross validation and also accepts a separate test dataset for a final evaluation of the best model.

### 11.7 Production architecture

Production systems commonly retrain on a rolling window of recent data while always testing on the newest most recent examples.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Split a real dataset into training validation and test sets then confirm none of the sets overlap.

### 12.2 Step-by-step implementation

1. Load a dataset and decide on a split ratio based on its size.
2. Split off the test set first with stratify and set it aside.
3. Split the remaining data into training and validation sets.
4. Confirm the three sets do not share any rows and that class shares match.
5. Train two models compare them on validation and check the test set once for the winner.

### 12.3 Production-ready approach

A production-ready approach automates this split as a fixed early step in the pipeline applied identically every time new data arrives.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally re-splitting the data differently on each run making results impossible to compare fairly. Another is removing duplicates or filling missing values after the split in a way that uses all rows. That brings back the leakage from the previous lesson.

### 13.2 Debugging techniques

If results seem inconsistent across runs check that random_state is set and the split logic has not changed.

### 13.3 Monitoring

Track the exact split sizes and ratios used for every model version to catch any accidental changes.

### 13.4 Logging

Log which rows went into which set making it possible to trace exactly what data trained a given model.

### 13.5 Security

Be careful that sensitive data in the test set is handled with the same care as the training data.

### 13.6 Cost optimization

A well-designed split avoids wasted retraining caused by discovering evaluation problems too late.

---

## 14. Summary

### 14.1 Key takeaways

- A dataset gets split into training validation and test sets each with its own distinct role.
- The test set should be touched only once at the very end.
- A correct split is what makes a model evaluation honest and trustworthy.

### 14.2 Important points to remember

- Set the test set aside early and never tune decisions using it.
- Split chronologically for time-based data not randomly.
- Use cross-validation for small datasets covered later in this course.

### 14.3 Quick revision

A train-validation-test split divides data into three roles: learning tuning and a final honest check. This closes Module 2. The next module moves into Exploratory Data Analysis digging deeply into the training data.

