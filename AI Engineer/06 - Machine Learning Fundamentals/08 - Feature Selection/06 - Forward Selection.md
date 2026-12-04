# Forward Selection

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/forward-selection

The previous lesson introduced wrapper methods in general. This lesson covers forward selection which is the simplest wrapper strategy. It builds a feature set one feature at a time.

![Starting with no features and adding one at a time until adding no longer helps](../images/forward-selection/1785841771743-579587331.png)

*This is exactly what forward selection does: it builds up a feature set one addition at a time.*

---

## 1. Introduction

### 1.1 What is it?

Forward selection starts with no features. In each round it tries adding every remaining feature one at a time and scores the model for each option. It keeps the single addition that gives the best score. It stops when the chosen number of features is reached or when the best addition improves the score by less than a small tolerance.

### 1.2 Why does it exist?

Trying every subset of p features needs 2^p - 1 models. Forward selection only needs p + (p - 1) + (p - 2) + ... models for as many rounds as you run. For 50 features and 10 rounds that is 455 candidate scores instead of about a quadrillion subsets.

### 1.3 Why should you learn it?

Forward selection is easy to explain to a manager because the result reads like a story: the first feature alone gives this accuracy and the second adds this much. It is also built into scikit-learn as SequentialFeatureSelector so you can use it with any model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Building a sports team by picking the single best available player each round one at a time until the team is strong enough mirrors exactly how forward selection builds a feature set.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has fifty candidate features and wants to build a strong model without testing all possible combinations. Forward selection builds up a good feature set step by step testing only a manageable number of combinations.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a practical strategy like forward selection exploring every possible feature combination would be computationally impossible for anything beyond a tiny number of features.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Forward selection | Building a feature set by adding the best feature one at a time |
| Greedy algorithm | A strategy that always makes the locally best choice at each step and never undoes it |
| Stopping criterion | The rule deciding when to stop adding features: a fixed count or a minimum improvement (tol) |
| SequentialFeatureSelector | scikit-learn's class for forward and backward selection. It scores each candidate with cross-validation (cv=5 by default) |
| Floating selection | A variant (SFFS in mlxtend) that may drop an earlier feature after each addition to escape greedy mistakes |

### 3.2 Fundamental principles

Forward selection is a greedy algorithm. It always adds whichever single feature helps the most right now and never removes a feature once added. This keeps it fast but means it can miss pairs of features that are only useful together.

![Starting with no features adding the single best feature continuing to add the next best feature and stopping when adding no longer helps](../images/forward-selection/1785743920600-982122223.png)

*This four-step loop is exactly how forward selection gradually builds up a strong feature set.*

### 3.3 Important components

- The candidate feature pool features not yet added to the set.
- The evaluation step measuring performance after each potential addition.
- The stopping rule deciding when further additions stop being worthwhile.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with an empty feature set.
> - Try adding each remaining candidate feature one at a time.
> - Keep whichever single addition improves performance the most.
> - Repeat until no remaining feature improves performance further.

### 4.2 Internal processing

![At each step trying every remaining feature and keeping only the one that helps performance most](../images/forward-selection/1785743921983-527609048.png)

*This is exactly the greedy decision made at every single step of the forward selection process.*

In round r there are p - r + 1 candidates and each candidate is scored with k fold cross-validation. So round 1 on 30 features with cv=5 trains 150 models. Round 5 trains 130. This is why the first rounds are the slowest and why narrowing candidates with a filter first pays off.

### 4.3 Data flow

An empty feature set grows one feature at a time guided at each step by real model performance on the candidate additions.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers building up a feature set from nothing. The next lesson covers the opposite strategy: trimming a feature set down from everything called backward elimination.

![This lesson covering building up from nothing with the next lesson covering trimming down from everything](../images/forward-selection/1785743924190-392296445.png)

*Forward selection and backward elimination are two mirror-image strategies for achieving the same wrapper method goal.*

### 5.2 Component interaction

- Forward selection is one concrete implementation of the general wrapper idea from the previous lesson.
- It relies on the metrics of Modules 16 and 17 and the cross-validation of Module 18 to score each candidate.
- Backward elimination in the next lesson starts from the opposite end and can catch feature pairs that forward selection misses.

### 5.3 Scalability considerations

Selecting k of p features costs about k x p x cv training runs. It is fine for a few dozen features but for thousands of features use a filter or an embedded method first.

### 5.4 Where it fits in production

Forward selection is typically run once during development with the resulting validated feature set then used consistently in production.

---

## 6. Examples

### 6.1 Beginner example

Here is forward selection written by hand on four features of the breast cancer dataset so you can watch every round. It stops when the best gain is below 0.005.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
candidates = ["mean radius", "mean texture", "mean smoothness", "worst concave points"]
X = X[candidates]
model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))

selected, best_so_far = [], 0.0
while candidates:
    scores = {f: cross_val_score(model, X[selected + [f]], y, cv=5).mean() for f in candidates}
    best = max(scores, key=scores.get)
    print(f"Step {len(selected) + 1}: " + ", ".join(f"{f}={s:.3f}" for f, s in scores.items()))
    if scores[best] - best_so_far < 0.005:
        print(f"Best gain only {scores[best] - best_so_far:.3f}, stop.")
        break
    selected.append(best)
    candidates.remove(best)
    best_so_far = scores[best]
    print(f"  add {best} -> {best_so_far:.3f}")
print("Final set:", selected)
```

Output:

```text
Step 1: mean radius=0.877, mean texture=0.694, mean smoothness=0.670, worst concave points=0.907
  add worst concave points -> 0.907
Step 2: mean radius=0.933, mean texture=0.912, mean smoothness=0.903
  add mean radius -> 0.933
Step 3: mean texture=0.949, mean smoothness=0.931
  add mean texture -> 0.949
Step 4: mean smoothness=0.951
Best gain only 0.002, stop.
Final set: ['worst concave points', 'mean radius', 'mean texture']
```

Round 1 picks worst concave points because it is the best single feature. Round 2 adds mean radius which describes size and lifts accuracy from 0.907 to 0.933. Round 3 adds mean texture. In round 4 mean smoothness would add only 0.002 so the loop stops with three features.

### 6.2 Intermediate example

scikit-learn does the same loop for you. With n_features_to_select="auto" and a tol value it stops on its own when the next feature adds less than tol to the cross-validated score.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.feature_selection import SequentialFeatureSelector
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)
model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))

selector = SequentialFeatureSelector(model, direction="forward", n_features_to_select="auto",
                                     tol=0.005, cv=5, n_jobs=-1)
selector.fit(X_train, y_train)
print("Stopped with", selector.n_features_to_select_, "features:")
print(X.columns[selector.get_support()].tolist())
```

Output:

```text
Stopped with 3 features:
['mean texture', 'worst area', 'worst concave points']
```

From 30 candidates forward selection stops at 3 features. Two of them overlap with the hand run above. worst area plays the size role that mean radius played there.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Hospitals often want risk scores built from a handful of routine measurements. Forward selection fits that need because the order of additions shows clinicians how much each extra test buys. Researchers still confirm the final short list on a separate group of patients.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete forward selection run on all 30 breast cancer features with a held out test set for the final check.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.feature_selection import SequentialFeatureSelector
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score, train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)

model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
selector = SequentialFeatureSelector(model, direction="forward", n_features_to_select=5, cv=5, n_jobs=-1)
selector.fit(X_train, y_train)

chosen = X.columns[selector.get_support()].tolist()
print("Selected features:", chosen)

for name, cols in [("All 30 features", X.columns), ("Forward selected 5", chosen)]:
    cv = cross_val_score(model, X_train[cols], y_train, cv=5).mean()
    test = model.fit(X_train[cols], y_train).score(X_test[cols], y_test)
    print(f"{name}: CV accuracy {cv:.3f}, test accuracy {test:.3f}")
```

Output:

```text
Selected features: ['mean texture', 'mean symmetry', 'worst radius', 'worst area', 'worst concave points']
All 30 features: CV accuracy 0.974, test accuracy 0.958
Forward selected 5: CV accuracy 0.984, test accuracy 0.951
```

Five features reach almost the same test accuracy as all thirty. The CV score of the selected five (0.984) is a little higher than its test score because those features were chosen using the same training data. That gap is the selection bias from the previous lesson.

### 7.2 Code explanation

- SequentialFeatureSelector with direction="forward" runs the round by round addition described in this lesson.
- It scores each candidate with 5 fold cross-validation by default. You do not need to add CV yourself.
- n_features_to_select sets the final size. "auto" with tol stops when the gain is too small.
- The model is a Pipeline so scaling is refit inside every fold.
- n_jobs=-1 scores candidates in parallel on all CPU cores.

### 7.3 Best coding practices

- Wrap scaling and the model in one Pipeline before passing it to the selector.
- Set tol or check scores per round instead of guessing the number of features.
- Keep a test set that the selector never sees.
- Start from a filtered candidate set to keep the search manageable.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing SequentialFeatureSelector with direction="forward".
- mlxtend providing SequentialFeatureSelector with floating forward selection (SFFS) and per round score logs.

### 8.2 Frameworks

Put the selector inside a Pipeline before the final model so GridSearchCV or cross_val_score repeats the selection in every fold.

### 8.3 Tools

Cross-validation tools covered in Module 18 are essential for evaluating each candidate addition reliably.

### 8.4 When to use each

Use forward selection when you want a small feature set and expect most useful features to help on their own. If features mostly matter in combination prefer backward elimination which the next lesson covers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Naturally produces a small often more interpretable feature set.
- Computationally cheaper than testing every possible feature combination.

### 9.2 Drawbacks

- As a greedy algorithm it can miss combinations that only work together. The example below shows this.
- Still expensive for very many features.
- The CV score of the chosen set is optimistic because the same data picked it.

In this dataset the label is switch_a XOR switch_b. Either switch alone tells you nothing but both together give the answer perfectly. weak_hint matches the label 60% of the time.

```python
import numpy as np
import pandas as pd
from sklearn.feature_selection import SequentialFeatureSelector
from sklearn.model_selection import cross_val_score
from sklearn.tree import DecisionTreeClassifier

rng = np.random.default_rng(0)
n = 1000
data = pd.DataFrame({
    "switch_a": rng.integers(0, 2, n),
    "switch_b": rng.integers(0, 2, n),
})
y = (data["switch_a"] ^ data["switch_b"]).to_numpy()
data["weak_hint"] = np.where(rng.random(n) < 0.6, y, 1 - y)

tree = DecisionTreeClassifier(max_depth=3, random_state=0)
for direction in ["forward", "backward"]:
    sfs = SequentialFeatureSelector(tree, direction=direction, n_features_to_select=2, cv=5)
    sfs.fit(data, y)
    kept = data.columns[sfs.get_support()].tolist()
    score = cross_val_score(tree, data[kept], y, cv=5).mean()
    print(f"{direction:8s} keeps {kept} -> accuracy {score:.3f}")
```

Output:

```text
forward  keeps ['switch_a', 'weak_hint'] -> accuracy 0.628
backward keeps ['switch_a', 'switch_b'] -> accuracy 1.000
```

Forward selection grabs weak_hint first because it is the best single feature. With room for only two features it never gets both switches. Backward elimination starts with all three and sees that dropping weak_hint costs nothing so it keeps the perfect pair.

### 9.3 Trade-offs

Forward selection is more practical than exhaustive search. But it trades away the guarantee of finding the absolute best possible feature combination.

### 9.4 Common mistakes

- Applying forward selection to hundreds of candidate features without first narrowing them using a filter method.
- Evaluating each step using a single train-test split instead of proper cross-validation.

---

## 10. Best Practices

### 10.1 Industry standards

Narrow candidate features using a filter method before applying forward selection.

### 10.2 Optimization techniques

Use cross-validation consistently when evaluating each candidate addition during the forward search.

### 10.3 Performance recommendations

Set a reasonable target number of features to avoid an overly long expensive search.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn added SequentialFeatureSelector in version 0.24. Its documentation compares it with model based selection on the diabetes dataset.

### 11.2 mlxtend

mlxtend's SequentialFeatureSelector supports forward and floating forward selection and returns a per round log of scores that is handy for plots.

### 11.3 Stepwise regression in statistics

Forward stepwise regression is a decades old statistical technique available in R through the step function. Statisticians often warn that its p-values are optimistic after selection.

### 11.4 Clinical prediction models

Forward selection is widely reported in medical papers that build short risk scores from routinely collected measurements.

### 11.5 Credit scorecards

Scorecard builders use forward stepwise logistic regression to pick a compact set of variables that can be explained to regulators.

### 11.6 Textbook reference

The book An Introduction to Statistical Learning describes forward stepwise selection as the standard cheaper alternative to best subset selection.

### 11.7 Production architecture

Forward selection is typically run once during model development with the resulting validated feature set then used consistently in production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply forward selection to a real dataset and inspect the resulting feature set.

### 12.2 Step-by-step implementation

1. Load a dataset with several candidate features and a target and split off a test set.
2. Apply SequentialFeatureSelector with direction="forward" and n_features_to_select="auto" with a tol.
3. Print the selected features and compare CV and test accuracy with the full feature set.
4. Repeat with mlxtend floating selection and see whether the chosen set changes.

### 12.3 Production-ready approach

A production-ready approach documents the final forward-selected feature set clearly since the search itself is typically a one-time development step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing an unscaled linear model to the selector. Features with large raw values dominate and the chosen set changes when you change units. Put StandardScaler and the model in one Pipeline.

### 13.2 Debugging techniques

If forward selection is slow count the work first: p candidates x cv folds x rounds. Cut the candidate list with a filter or set n_jobs=-1.

### 13.3 Monitoring

Periodically revisit the forward-selected feature set as new data or new candidate features become available.

### 13.4 Logging

Log the exact sequence of features added and their corresponding performance improvements at each step.

### 13.5 Security

Forward selection optimises only the score. If a proxy for a protected attribute raises accuracy it will be added. Review the final list before the model makes decisions about people.

### 13.6 Cost optimization

Narrowing candidates with a filter method first significantly reduces the compute cost of a subsequent forward selection search.

---

## 14. Summary

### 14.1 Key takeaways

- Forward selection builds a feature set by adding the best feature one at a time.
- It is greedy and never removes a feature once added.
- SequentialFeatureSelector runs it with built in 5 fold cross-validation.

### 14.2 Important points to remember

- Narrow candidates with a filter method before applying forward selection.
- Use cross-validation to evaluate each candidate addition reliably.
- A greedy approach can miss combinations that only help together not individually.

### 14.3 Quick revision

Forward selection builds a feature set step by step adding the single best-performing feature at each stage. The next lesson covers Backward Elimination the mirror-image strategy of trimming down from everything.

