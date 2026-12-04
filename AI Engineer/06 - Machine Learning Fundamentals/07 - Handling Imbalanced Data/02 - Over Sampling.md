# Over Sampling

*AI Engineer › Machine Learning Fundamentals › Handling Imbalanced Data* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/over-sampling

The previous lesson covered under-sampling shrinking the majority class. This lesson covers the opposite strategy: growing the minority class instead called over-sampling.

![A small minority class increased in size to match a larger majority class](../images/over-sampling/1785841711386-996848520.png)

*This is exactly what over sampling does: it increases the minority class so the two classes are closer in size.*

---

## 1. Introduction

### 1.1 What is it?

Over-sampling increases the number of examples from the minority class often by duplicating existing rows so that the classes become more balanced in size.

### 1.2 Why does it exist?

Under-sampling throws data away. When the whole dataset is small every majority row may carry useful patterns. Over-sampling solves the same balance problem without shrinking the dataset.

### 1.3 Why should you learn it?

Over-sampling is a widely used alternative to under-sampling especially valuable when preserving every bit of majority class data matters.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Photocopying a rare document multiple times to make sure it gets noticed alongside many common ones is a simple way to boost its presence. Over-sampling does something similar for a rare class in a dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fraud detection dataset has 950 legitimate transactions and only 50 fraudulent ones. Rather than throwing away legitimate transactions over-sampling duplicates the fraudulent ones until the classes balance out.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> When the full dataset is small a team cannot afford to throw away majority rows. Over-sampling lets them rebalance the classes while keeping every real example they collected.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Over-sampling | Increasing minority class examples to balance a dataset |
| Random over-sampling | The simplest form. It picks existing minority rows at random with replacement and adds copies of them |
| Sampling with replacement | The same row can be picked more than once so some fraud rows appear many times |
| Overfitting risk | The danger of a model memorizing exact duplicated examples instead of learning a general pattern |
| Leakage through duplicates | When copies of one row land in both the training and the validation data so the score looks far better than it is |

### 3.2 Fundamental principles

Over-sampling grows the minority class until it matches the majority class in size rather than shrinking the majority class down.

![A minority class of 50 rows having rows duplicated until balanced ending at 950 rows to match a majority class of 950 rows](../images/over-sampling/1785743101119-313539484.png)

*This is exactly the mechanism behind over-sampling deliberately growing the smaller class to match the larger one.*

### 3.3 Important components

- Random over-sampling the simplest approach duplicating existing rows.
- The resulting balanced class distribution.
- The overfitting risk introduced by exact row duplication.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the majority and minority classes in your dataset.
> - Decide on a target balance often matching the majority class size.
> - Randomly duplicate minority class rows until that target balance is reached.
> - Train your model on this newly balanced dataset.

### 4.2 Internal processing

![Simple duplication of minority rows causing a model to memorize exact duplicates creating a risk of overfitting](../images/over-sampling/1785743102825-976729268.png)

*This is the central trade-off with simple over-sampling better balance but a real risk of the model simply memorizing repeated examples.*

### 4.3 Data flow

Minority class rows are duplicated producing a larger more balanced dataset without discarding any of the original majority class data.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers simple exact duplication of minority rows. The next lesson covers a smarter approach that generates genuinely new synthetic examples instead called SMOTE.

![This lesson covering simple exact duplication with the next lesson covering smarter synthetic new examples](../images/over-sampling/1785743104265-555540936.png)

*The overfitting risk from simple duplication is exactly what the next lesson's technique is designed to reduce.*

### 5.2 Component interaction

- Over-sampling must be applied only to the training set after the split. The Train Validation Test Split and Data Leakage lessons in Module 2 explain why. With over-sampling the damage is bigger because exact copies of a row can end up on both sides of the split.
- Its effect must be judged with precision recall and F1 score from the Statistics and Probability course rather than accuracy.
- SMOTE covered in the next lesson directly addresses the overfitting risk that simple over-sampling introduces.

### 5.3 Scalability considerations

Over-sampling increases dataset size that can meaningfully slow down training compared to under-sampling.

### 5.4 Where it fits in production

Over-sampling is applied only during training. Production systems still receive and predict on the full naturally imbalanced distribution of real-world data.

---

## 6. Examples

### 6.1 Beginner example

Randomly duplicate minority class rows in a small imbalanced dataset to reach a fifty-fifty class balance. pandas sample with replace=True picks rows with replacement.

```python
import pandas as pd

data = pd.DataFrame({
    "amount": range(1000),
    "is_fraud": [0] * 950 + [1] * 50
})

majority = data[data["is_fraud"] == 0]
minority = data[data["is_fraud"] == 1]
extra = minority.sample(n=len(majority) - len(minority), replace=True, random_state=42)
balanced = pd.concat([majority, minority, extra])

print(balanced["is_fraud"].value_counts().to_dict())
print("unique fraud rows:", balanced.loc[balanced["is_fraud"] == 1, "amount"].nunique())
```

Output:

```text
{0: 950, 1: 950}
unique fraud rows: 50
```

The fraud class now has 950 rows but only 50 of them are distinct. The other 900 are copies. Nothing new was learned about fraud. The model is simply told that each fraud row matters 19 times more.

### 6.2 Intermediate example

This example shows the most common over-sampling mistake. If you over-sample first and split afterwards copies of the same fraud row land in both training and test data. A decision tree memorizes them and the test score looks almost perfect. Done in the right order the same model is far weaker.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier
from sklearn.metrics import recall_score, precision_score

X, y = make_classification(n_samples=5000, n_features=10, n_informative=4,
                           weights=[0.97, 0.03], flip_y=0.02, random_state=1)

def oversample(X, y, seed=0):
    rng = np.random.default_rng(seed)
    pos = np.where(y == 1)[0]
    neg = np.where(y == 0)[0]
    extra = rng.choice(pos, size=len(neg) - len(pos), replace=True)
    idx = np.concatenate([neg, pos, extra])
    return X[idx], y[idx]

def report(name, model, X_test, y_test):
    pred = model.predict(X_test)
    print(f"{name:28s} recall={recall_score(y_test, pred):.3f} precision={precision_score(y_test, pred):.3f}")

X_big, y_big = oversample(X, y)
Xa_tr, Xa_te, ya_tr, ya_te = train_test_split(X_big, y_big, test_size=0.3, stratify=y_big, random_state=0)
wrong = DecisionTreeClassifier(random_state=0).fit(Xa_tr, ya_tr)
report("WRONG oversample then split", wrong, Xa_te, ya_te)

X_tr, X_te, y_tr, y_te = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)
X_tr_big, y_tr_big = oversample(X_tr, y_tr)
right = DecisionTreeClassifier(random_state=0).fit(X_tr_big, y_tr_big)
report("RIGHT split then oversample", right, X_te, y_te)
```

Output:

```text
WRONG oversample then split  recall=1.000 precision=0.963
RIGHT split then oversample  recall=0.241 precision=0.269
```

The wrong order reports recall of 1.000 because the test set is full of exact copies of training rows. The honest result after splitting first is a recall of 0.241. A fully grown decision tree also shows the overfitting risk clearly: it fits every duplicated fraud row perfectly yet generalizes poorly. Limiting tree depth or moving to SMOTE helps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Deep learning teams often over-sample inside the data loader instead of copying rows on disk. PyTorch's WeightedRandomSampler draws rare class examples more often in each batch so every batch has a healthier mix. It is random over-sampling done on the fly and it leaves the stored dataset unchanged.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same idea with the imbalanced-learn library (pip install imbalanced-learn). RandomOverSampler adds random copies of minority rows until both classes have the same count by default.

```python
import pandas as pd
from imblearn.over_sampling import RandomOverSampler

data = pd.DataFrame({
    "feature": range(1000),
    "is_fraud": [0] * 950 + [1] * 50
})

X = data[["feature"]]
y = data["is_fraud"]

sampler = RandomOverSampler(random_state=42)
X_resampled, y_resampled = sampler.fit_resample(X, y)

print("Class counts after over-sampling:")
print(y_resampled.value_counts())
```

Output:

```text
Class counts after over-sampling:
is_fraud
0    950
1    950
Name: count, dtype: int64
```

To use over-sampling inside cross validation put the sampler in an imbalanced-learn pipeline. The sampler then runs only on the training part of each fold and every validation fold keeps its natural imbalance.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import StratifiedKFold, cross_val_score
from sklearn.tree import DecisionTreeClassifier
from imblearn.over_sampling import RandomOverSampler
from imblearn.pipeline import make_pipeline

X, y = make_classification(n_samples=5000, n_features=10, n_informative=4,
                           weights=[0.97, 0.03], flip_y=0.02, random_state=1)

pipeline = make_pipeline(
    RandomOverSampler(random_state=42),
    DecisionTreeClassifier(max_depth=5, random_state=0),
)

cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=0)
scores = cross_val_score(pipeline, X, y, cv=cv, scoring="recall")
print("recall per fold:", scores.round(3))
```

### 7.2 Code explanation

- RandomOverSampler duplicates minority class rows at random. By default it grows the minority class to the size of the majority class.
- sampling_strategy=0.5 would stop at one minority row for every two majority rows.
- The shrinkage parameter adds small random noise to each copy instead of exact duplicates. This is called a smoothed bootstrap and reduces memorization.
- make_pipeline from imblearn.pipeline runs the sampler only during fit so cross_val_score never over-samples a validation fold.

### 7.3 Best coding practices

- Apply over-sampling only to the training set never to the validation or test set.
- Split first then over-sample. Inside cross validation use an imbalanced-learn pipeline.
- Watch closely for signs of overfitting caused by exact row duplication such as near perfect training recall with weak validation recall.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- imbalanced-learn the standard library for over-sampling. It provides RandomOverSampler SMOTE ADASYN BorderlineSMOTE and SMOTENC.
- PyTorch WeightedRandomSampler for over-sampling rare classes at the batch level during deep learning training.
- scikit-learn providing train-test splitting stratified folds and evaluation.

### 8.2 Frameworks

A plain scikit-learn Pipeline cannot hold a sampler because samplers use fit_resample instead of transform. imbalanced-learn provides its own Pipeline and make_pipeline that call the sampler only while fitting.

### 8.3 Tools

Classification reports with per-class precision and recall and precision recall curves help confirm whether over-sampling actually improved minority class detection.

### 8.4 When to use each

Use over-sampling when the majority class cannot afford to lose data through under-sampling. The next lesson covers SMOTE a smarter synthetic alternative to simple duplication.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Preserves every row of the original majority class data.
- Directly addresses class imbalance helping a model pay proper attention to the minority class.

### 9.2 Drawbacks

- Simple duplication can lead to overfitting on the repeated minority examples.
- Increases dataset size that can slow down training.

### 9.3 Trade-offs

Over-sampling preserves all original data. But it trades away some protection against overfitting since simple duplication gives a model repeated identical examples to memorize.

### 9.4 Common mistakes

- Applying over-sampling to the test set that corrupts the honest evaluation of real-world performance.
- Ignoring the overfitting risk introduced by simple exact duplication.

---

## 10. Best Practices

### 10.1 Industry standards

Apply over-sampling strictly to the training set keeping validation and test sets in their natural imbalanced state.

### 10.2 Optimization techniques

Consider SMOTE covered in the next lesson when simple duplication risks overfitting too heavily.

### 10.3 Performance recommendations

Use precision recall and F1 score rather than plain accuracy to judge the effect of over-sampling. Always compare training and validation recall since a big gap is the clearest sign of memorized duplicates.

---

## 11. Real Company Usage

### 11.1 Batch sampling in deep learning

PyTorch ships WeightedRandomSampler for exactly this job. Image and text teams use it to show rare labels more often per batch without copying files on disk.

### 11.2 Kaggle and benchmark practice

On public imbalanced benchmarks such as the ULB credit card fraud dataset random over-sampling is a standard baseline that SMOTE and class weighting are compared against.

### 11.3 imbalanced-learn

The imbalanced-learn project in the scikit-learn ecosystem provides RandomOverSampler and its documentation warns that resampling must happen inside the training folds only.

### 11.4 Smoothed bootstrap

Random over-sampling with small added noise is known as ROSE or the smoothed bootstrap. It was described by Menardi and Torelli in 2014 and is available as the shrinkage option in RandomOverSampler.

### 11.5 Medical data

Medical datasets are often small so researchers prefer over-sampling or class weights over under-sampling because every patient record is costly to collect.

### 11.6 Fine-tuning with rare labels

When fine-tuning a text classifier with a few rare intents engineers often repeat the rare examples a few times in the training file. It is the same idea as random over-sampling and has the same overfitting risk.

### 11.7 Production architecture

Production training pipelines apply over-sampling only during the training stage while evaluation and live prediction still use the natural real-world class distribution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply over-sampling to a real imbalanced dataset and compare model performance before and after.

### 12.2 Step-by-step implementation

1. Load a dataset with a significant class imbalance.
2. Train a model on the original imbalanced training data.
3. Apply over-sampling and retrain the model.
4. Compare per-class performance metrics between the two models.

### 12.3 Production-ready approach

A production-ready approach applies over-sampling exclusively within the training pipeline keeping evaluation and production data in their natural imbalanced state.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is over-sampling the whole dataset before the train test split or before cross validation. Copies of the same row then appear in both training and test data and the score becomes meaningless as the example in section 6.2 shows.

### 13.2 Debugging techniques

If validation scores look too good check whether any validation row has an exact copy in the training set. A quick merge on all feature columns finds them. If a model overfits badly limit its complexity or switch to SMOTE.

### 13.3 Monitoring

Monitor real-world class distribution in production since it should reflect natural imbalance not the artificially balanced training set.

### 13.4 Logging

Log the exact over-sampling ratio and method used during training for easier debugging later.

### 13.5 Security

Over-sampling does not expose data by itself. One risk is that a few heavily copied minority rows dominate what the model learns. If those rows are mislabelled or poisoned the error is multiplied many times. Review minority labels carefully before copying them.

### 13.6 Cost optimization

Over-sampling increases dataset size that can raise training compute costs compared to under-sampling.

---

## 14. Summary

### 14.1 Key takeaways

- Over-sampling increases minority class examples to balance a dataset.
- It preserves all original majority class data unlike under-sampling.
- Simple duplication carries a real risk of overfitting.

### 14.2 Important points to remember

- Apply over-sampling strictly during training after the split.
- Watch for overfitting caused by exact row duplication.
- Compare it against under-sampling and SMOTE before choosing a final approach.

### 14.3 Quick revision

Over-sampling increases minority class examples to balance a dataset preserving all majority class data but risking overfitting through duplication. The next lesson covers SMOTE a smarter synthetic alternative.

