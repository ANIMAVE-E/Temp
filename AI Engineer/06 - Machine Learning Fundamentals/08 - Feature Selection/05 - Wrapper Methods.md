# Wrapper Methods

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/wrapper-methods

The previous lessons covered fast model-free filter methods. This lesson introduces wrapper methods which are slower but judge features by actually training and scoring the model you plan to use.

![Different feature subsets each trained and scored with the best performing subset selected](../images/wrapper-methods/1785841769083-673624588.png)

*This is exactly what wrapper methods do: they actually train a model on different feature subsets to find the best one.*

---

## 1. Introduction

### 1.1 What is it?

A wrapper method treats feature selection as a search problem. It picks a subset of features and trains the model on it and scores the model on validation data. It repeats this for many subsets and keeps the subset with the best score. The model is a black box that is 'wrapped' inside the search loop which gives the method its name.

### 1.2 Why does it exist?

Filter methods score each feature alone. They cannot see that two features may be useless alone but powerful together or that a feature that looks strong adds nothing once a similar feature is already in. Wrapper methods measure the combined effect directly.

### 1.3 Why should you learn it?

Forward selection and backward elimination and RFE in the next three lessons are all wrapper strategies. Understanding the common loop and its two big costs (compute time and the risk of overfitting the selection) makes those lessons much easier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef testing several ingredient combinations by actually cooking and tasting each version gets a far more accurate answer than just reading nutrition labels. Wrapper methods work the same way actually testing the real model instead of relying on indirect statistics.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to know exactly which combination of ten features produces the most accurate fraud detection model. Wrapper methods directly test different combinations using the real model to find out.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without wrapper methods teams would rely only on indirect statistical signals missing useful feature combinations that only reveal themselves when the actual model is trained.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Wrapper method | Selecting features by repeatedly training and scoring the actual model on different feature subsets |
| Feature subset | A specific combination of features being tested together |
| Search strategy | The rule for which subsets to try. Exhaustive search tries all of them. Greedy strategies like forward selection try a small guided set |
| Cross-validation | Splitting the training data into k parts and training k times with a different part held out each time. The average score is more reliable than one split. Module 18 covers it in depth |
| Selection bias | The optimism you get when you pick the best of many subsets using the same data you then report the score on |

### 3.2 Fundamental principles

Every wrapper method repeats the same loop: pick a subset and train the model and score it with cross-validation and use the score to decide which subset to try next.

The catch is the number of possible subsets. With p features there are 2^p - 1 non empty subsets. 10 features give 1,023 subsets. 30 features give more than a billion. That is why real wrapper methods use a search strategy instead of trying everything.

![Trying a specific set of features training the actual model on them and evaluating real model performance looping back to try again](../images/wrapper-methods/1785743842337-590784070.png)

*This training-and-evaluating loop is exactly what makes wrapper methods more thorough but also more computationally expensive than filter methods.*

### 3.3 Important components

- The model being wrapped. Any scikit-learn estimator works. In this module we use logistic regression and random forests as black boxes and study how they work in Module 11.
- The search strategy: exhaustive search or forward selection (next lesson) or backward elimination or RFE.
- The scoring metric and validation scheme such as 5 fold cross-validated accuracy or F1.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a search strategy for exploring feature subsets.
> - Train the actual model on a specific candidate subset.
> - Evaluate the model's real performance on that subset.
> - Repeat using each result to guide the search toward a better subset.

### 4.2 Internal processing

![Filter methods being fast but approximate and wrapper methods being slow but precise both options when choosing an approach](../images/wrapper-methods/1785743843688-438328234.png)

*This is exactly the trade-off to weigh when deciding between filter and wrapper methods for a specific project.*

Filters are fast but approximate because they ignore the model. Wrappers are slow but precise for the chosen model. A common recipe is to use a filter to cut hundreds of features down to a few dozen and then run a wrapper on the survivors.

### 4.3 Data flow

Different feature subsets are fed into the same model again and again. Each cross-validated score guides which subset to explore next. Only the training split is used during the search and the test split is touched once at the very end.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the general wrapper method idea. The next lesson covers one specific common wrapper strategy called forward selection.

![This lesson covering the general wrapper method idea with the next lesson covering one specific wrapper strategy](../images/wrapper-methods/1785743845081-670424855.png)

*Wrapper methods is the general concept. The next three lessons cover specific concrete implementations of it.*

### 5.2 Component interaction

- Wrapper methods often start from a smaller candidate set already narrowed down by the filter methods covered earlier in this module.
- They rely on the metrics of Module 16 and Module 17 and the cross-validation of Module 18 to score each subset.
- Embedded methods later in this module offer a middle ground between the speed of filters and the thoroughness of wrappers.

### 5.3 Scalability considerations

Cost is roughly number of subsets tried x number of CV folds x time to train one model. Trying 500 subsets with 5 fold CV means 2,500 training runs. Use n_jobs=-1 to parallelise and keep the wrapped model cheap during the search.

### 5.4 Where it fits in production

Wrapper methods are typically run once during development to determine a final validated feature set that is then used consistently in production.

---

## 6. Examples

### 6.1 Beginner example

Compare three hand picked subsets of the breast cancer dataset bundled with scikit-learn. The model is a scaled logistic regression and each subset is scored with 5 fold cross-validation.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))

subsets = {
    "size only": ["mean radius", "mean area"],
    "texture only": ["mean texture", "texture error"],
    "size + shape": ["mean radius", "mean area", "worst concave points", "worst texture"],
}
for name, features in subsets.items():
    scores = cross_val_score(model, X[features], y, cv=5)
    print(f"{name:14s} {len(features)} features: accuracy = {scores.mean():.3f}")
```

Output:

```text
size only      2 features: accuracy = 0.875
texture only   2 features: accuracy = 0.715
size + shape   4 features: accuracy = 0.956
```

Texture features alone are weak. Size features alone are decent. Adding two shape and texture features to the size features jumps accuracy to 0.956. This is the wrapper idea in its simplest form: the model itself tells you which combination works.

### 6.2 Intermediate example

This example shows the biggest danger of wrapper methods. Every feature here is pure random noise so no subset can truly beat 50% accuracy. We still search all 190 pairs and pick the best one by cross-validation.

```python
import numpy as np
from itertools import combinations
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score, train_test_split

rng = np.random.default_rng(0)
X = rng.normal(size=(200, 20))
y = rng.integers(0, 2, 200)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.5, random_state=0)

best_score, best_pair = 0, None
for pair in combinations(range(20), 2):
    score = cross_val_score(LogisticRegression(), X_train[:, pair], y_train, cv=5).mean()
    if score > best_score:
        best_score, best_pair = score, pair

final = LogisticRegression().fit(X_train[:, best_pair], y_train)
print("Pairs tried:", len(list(combinations(range(20), 2))))
print(f"Best pair {best_pair} cross-validated accuracy: {best_score:.3f}")
print(f"Same pair on untouched test data: {final.score(X_test[:, best_pair], y_test):.3f}")
```

Output:

```text
Pairs tried: 190
Best pair (0, 6) cross-validated accuracy: 0.610
Same pair on untouched test data: 0.480
```

The winning pair scores 0.610 in cross-validation only because it was the luckiest of 190 tries. On untouched test data it falls to 0.480 which is coin toss level. Always confirm the final subset on data the search never saw or run the whole selection inside an outer cross-validation loop.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Clinical risk scores are often built from a short list of lab values because each test costs money. Researchers compare candidate subsets with cross-validation and confirm the final short list on a separate patient group before publishing. The final check on new patients guards against the selection bias shown above.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete exhaustive wrapper search over all 63 non empty subsets of 6 features. It is only possible because 6 is small.

```python
from itertools import combinations
import pandas as pd
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score, train_test_split

X, y = make_classification(n_samples=600, n_features=6, n_informative=3, n_redundant=0,
                           random_state=1)
X = pd.DataFrame(X, columns=[f"f{i}" for i in range(6)])
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0)

results = []
for size in range(1, 7):
    for subset in combinations(X.columns, size):
        score = cross_val_score(LogisticRegression(), X_train[list(subset)], y_train, cv=5).mean()
        results.append((score, subset))

results.sort(reverse=True)
print("Subsets evaluated:", len(results))
for score, subset in results[:3]:
    print(f"{score:.3f}  {list(subset)}")

best = list(results[0][1])
all_score = cross_val_score(LogisticRegression(), X_train, y_train, cv=5).mean()
print(f"All 6 features: {all_score:.3f}")
model = LogisticRegression().fit(X_train[best], y_train)
print(f"Best subset on test data: {model.score(X_test[best], y_test):.3f}")
full = LogisticRegression().fit(X_train, y_train)
print(f"All 6 features on test data: {full.score(X_test, y_test):.3f}")
```

Output:

```text
Subsets evaluated: 63
0.882  ['f1', 'f2']
0.880  ['f1', 'f2', 'f5']
0.880  ['f1', 'f2', 'f4']
All 6 features: 0.869
Best subset on test data: 0.833
All 6 features on test data: 0.820
```

### 7.2 Code explanation

- combinations generates every subset of each size so 63 subsets are scored in total.
- Each subset gets a 5 fold cross-validated accuracy on the training split only.
- The best subset uses just 2 features and beats all 6 features slightly in cross-validation and on test data.
- Its test score of 0.833 is lower than its CV score of 0.882 which is the selection bias from picking the best of 63.

### 7.3 Best coding practices

- Score each subset with cross-validation (Module 18) rather than a single split.
- Keep a test set that the search never touches.
- Start from a filtered candidate set to keep the number of subsets manageable.
- Put scaling inside a Pipeline with the model so each fold is scaled using only its own training rows.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing SequentialFeatureSelector (forward and backward) and RFE and RFECV.
- mlxtend providing SequentialFeatureSelector with floating variants and an ExhaustiveFeatureSelector.

### 8.2 Frameworks

Wrapper selectors in scikit-learn are transformers. Put them in a Pipeline before the final model so cross_val_score or GridSearchCV refits the selection inside every fold.

### 8.3 Tools

cross_val_score and GridSearchCV from Module 18 do the scoring. joblib parallelism through n_jobs=-1 spreads the many training runs across CPU cores.

### 8.4 When to use each

Use wrapper methods when accuracy matters more than search time and the candidate list is a few dozen features at most. The next lesson covers Forward Selection which is the simplest greedy wrapper strategy.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly measures real model performance rather than relying on indirect statistics.
- Often finds better feature combinations than filter methods alone.

### 9.2 Drawbacks

- Computationally expensive since many subsets must each be trained and evaluated.
- Exhaustive search is impossible beyond about 20 features.
- Searching many subsets overfits the validation data unless the result is checked on held out data.
- The chosen subset is tuned to one model and may not suit a different model.

### 9.3 Trade-offs

Wrapper methods offer more accurate model-aware feature selection. But they trade away the speed and scalability that filter methods provide.

### 9.4 Common mistakes

- Applying a wrapper method to hundreds of features without first narrowing the candidates.
- Reporting the best cross-validated score from the search as the final model score.
- Running feature selection on the full dataset before splitting off a test set.

---

## 10. Best Practices

### 10.1 Industry standards

Narrow candidate features using a filter method before applying a more expensive wrapper method.

### 10.2 Optimization techniques

Use cross-validation consistently when evaluating each candidate subset within a wrapper search.

### 10.3 Performance recommendations

Reserve wrapper methods for problems where model accuracy is critical enough to justify the added computational cost.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn ships SequentialFeatureSelector and RFE and RFECV as its wrapper style selectors. Its user guide groups them under feature selection with a warning about computational cost.

### 11.2 mlxtend

The mlxtend library by Sebastian Raschka provides sequential forward and backward selection with floating variants plus an exhaustive selector for small feature sets.

### 11.3 Research on selection bias

Ambroise and McLachlan showed in 2002 that selecting genes on the full dataset and then cross-validating gives badly optimistic error rates. This is the classic reference for the trap in section 6.2.

### 11.4 Clinical risk scores

Medical risk scores are kept short so they can be used at the bedside. Teams compare candidate variable sets by validated performance before fixing the final list.

### 11.5 Credit scorecards

Lenders search for small variable sets that keep scorecard performance high while staying explainable to regulators. Stepwise searches are a long standing part of that process.

### 11.6 AutoML tools

AutoML libraries such as TPOT search over pipelines that include feature selection steps and score each candidate pipeline by cross-validation which is a wrapper idea at a larger scale.

### 11.7 Production architecture

Wrapper method searches are typically run once during model development with the resulting validated feature set then used consistently in production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare several candidate feature subsets using cross-validated model performance on a real dataset.

### 12.2 Step-by-step implementation

1. Load a dataset and narrow candidates using a filter method from earlier in this module.
2. Split off a test set and do not touch it during the search.
3. Evaluate several candidate subsets with cross-validation on the training split.
4. Confirm the chosen subset once on the test set and compare it with using all features.

### 12.3 Production-ready approach

A production-ready approach documents the final wrapper-selected feature set clearly since the search itself is typically a one-time development step not repeated in production.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most damaging bug is silent: selecting features on all the data and then reporting a cross-validated score. The score looks great and the model disappoints in production.

### 13.2 Debugging techniques

If a wrapper search takes too long count the subsets it will try and time one training run. Multiply them out before starting so you know what you are signing up for.

### 13.3 Monitoring

Periodically revisit the wrapper-selected feature set as new data or new features become available.

### 13.4 Logging

Log the exact search strategy and evaluation results for each candidate subset explored.

### 13.5 Security

A wrapper search only sees the score so it will happily pick a proxy for a protected attribute if that raises accuracy. Review the final subset for such features before it is used for decisions about people.

### 13.6 Cost optimization

Narrowing candidates with a filter method first significantly reduces the compute cost of a subsequent wrapper search.

---

## 14. Summary

### 14.1 Key takeaways

- Wrapper methods select features by training and scoring the actual model on different subsets.
- Exhaustive search grows as 2^p so practical wrappers use a search strategy.
- Picking the best of many subsets is optimistic so confirm on held out data.

### 14.2 Important points to remember

- Use cross-validation to score each subset.
- Narrow candidates with a filter method first.
- Keep a test set that the search never sees.

### 14.3 Quick revision

Wrapper methods select features by directly training and scoring the real model on different subsets. They trade speed for precision and need a held out check against selection bias. The next lesson covers Forward Selection which is one specific wrapper strategy.

