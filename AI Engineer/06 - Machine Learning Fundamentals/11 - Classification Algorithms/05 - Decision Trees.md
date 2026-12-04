# Decision Trees

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/decision-trees

The previous lesson covered Support Vector Machine using geometric margin-based reasoning. This lesson covers Decision Trees for classification using decision-based split-driven reasoning instead.

![A yes or no question about a feature branching down to a predicted class](../images/decision-trees/1785841981863-844753657.png)

*This is exactly what a decision tree does: it asks a series of simple yes or no questions to arrive at a class.*

---

## 1. Introduction

### 1.1 What is it?

A classification decision tree predicts a category by repeatedly splitting data into groups based on simple yes-or-no questions about the features. Each question looks like credit_score <= 650. Rows that answer yes go left and rows that answer no go right. The questions continue until a row lands in a final group called a leaf and the tree predicts the most common class in that leaf.

### 1.2 Why does it exist?

Just like in regression some classification patterns are best captured through a series of simple decisions rather than a mathematical formula or distance calculation. Rules such as approve only if the credit score is high and the income covers the EMIs are natural for a tree and awkward for logistic regression. A tree also handles features on very different scales with no scaling at all.

### 1.3 Why should you learn it?

Decision trees for classification are highly interpretable and form the foundation for the powerful ensemble classification methods covered later in this module. Random Forest and Extra Trees and Gradient Boosting and XGBoost and LightGBM and CatBoost are all built from trees. If you understand how one tree picks a split you understand the core of all of them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A loan officer following a series of simple questions like "is income above a threshold?" then "is credit history clean?" mirrors exactly how a classification decision tree reasons toward a final decision.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a fully transparent explainable model for approving or denying loan applications. A classification decision tree provides exactly this kind of traceable step-by-step logic.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without decision trees teams needing genuinely transparent easily explainable classification would be limited to simpler linear models like logistic regression.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Split | A decision point dividing data based on a feature threshold |
| Root node and leaf | The root is the first split at the top. A leaf is a final group that gives the prediction |
| Purity | How much a group of data belongs to a single class |
| Gini impurity | 1 minus the sum of squared class shares in a group. 0 means pure and 0.5 means a 50/50 mix of two classes |
| Entropy | Another impurity measure from information theory. The drop in entropy after a split is called information gain |
| max_depth and min_samples_leaf | Limits on how deep the tree grows and how few rows a leaf may hold |

### 3.2 Fundamental principles

A classification tree repeatedly splits data into increasingly pure groups ultimately predicting the majority class within each final group. At every node the algorithm tries every feature and many thresholds. For each candidate it computes the weighted impurity of the two child groups and keeps the split with the biggest drop in impurity. This greedy search never goes back to change an earlier split. predict_proba returns the share of each class in the leaf so a leaf with 8 approved and 2 rejected rows gives 0.8 for approved.

![All training examples being split by the most useful question keeping splitting each group further and predicting the majority class of each final group](../images/decision-trees/1785746805083-996080312.png)

*This repeated splitting process is exactly how a classification tree builds its decision logic step by step.*

### 3.3 Important components

- Splits the decision points dividing data based on feature values.
- Purity measures like Gini impurity or entropy guiding which splits are most useful. scikit-learn sets this with criterion="gini" or "entropy" or "log_loss".
- Stopping rules such as max_depth and min_samples_leaf and ccp_alpha that stop the tree from memorising noise.
- Leaf nodes the final groups holding each branch's predicted class and class proportions.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with all training data in one group.
> - Find the feature split that most increases group purity.
> - Repeat this splitting process on each resulting group.
> - Stop splitting once a stopping rule like maximum depth is reached.

### 4.2 Internal processing

![A group with mixed classes being impure and a group with one class being pure with trees preferring splits that increase purity](../images/decision-trees/1785746806495-273835753.png)

*This purity-seeking behavior is exactly what guides a classification tree toward useful informative splits.*

### 4.3 Data flow

Training data repeatedly splits into smaller purer groups based on feature thresholds until each final group predicts a single majority class. A new row at prediction time just follows the questions from the root down to one leaf. That walk takes only as many steps as the tree is deep so prediction is very fast.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers one single classification tree. The next lesson covers combining many classification trees together called Random Forest.

![This lesson covering one single classification tree with the next lesson covering combining many classification trees together](../images/decision-trees/1785746809737-944398199.png)

*A single classification tree has real limitations exactly the ones the next lesson's ensemble approach helps address.*

### 5.2 Component interaction

- Classification decision trees share the same core splitting logic covered for regression in Module 10.
- Their built-in feature importance connects directly to the tree-based selection covered in Module 8.
- Random Forest covered next combines many classification trees together for improved accuracy and stability.

### 5.3 Scalability considerations

A single classification tree trains quickly though very deep trees can become slow and prone to overfitting on large datasets. Training cost grows roughly with rows x features x log(rows) because each feature must be sorted to find thresholds. Prediction cost grows only with depth which is why trees suit low latency APIs.

### 5.4 Where it fits in production

Production systems sometimes use a single classification tree specifically when full model transparency and easy explanation are required.

---

## 6. Examples

### 6.1 Beginner example

Work out Gini impurity by hand for a split of 100 loan applications with 50 approved and 50 rejected.

```python
def gini(counts):
    total = sum(counts)
    return 1 - sum((c / total) ** 2 for c in counts)

parent = [50, 50]
left, right = [40, 10], [10, 40]

print(f"Parent Gini: {gini(parent):.3f}")
print(f"Left Gini:   {gini(left):.3f}")
print(f"Right Gini:  {gini(right):.3f}")
weighted = (sum(left) * gini(left) + sum(right) * gini(right)) / sum(parent)
print(f"Weighted Gini after split: {weighted:.3f}")
print(f"Impurity decrease: {gini(parent) - weighted:.3f}")
```

The parent group has Gini 0.500 which is the worst possible mix for two classes. The split sends 40 approved and 10 rejected to the left and 10 approved and 40 rejected to the right. Each child has Gini 0.320 so the weighted Gini after the split is 0.320 and the impurity drops by 0.180. The tree computes this for every candidate split and keeps the one with the largest drop.

### 6.2 Intermediate example

Grow trees of different depths on the breast cancer dataset and compare training and test accuracy.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.3, stratify=y, random_state=0
)

for depth in [1, 2, 3, 5, None]:
    tree = DecisionTreeClassifier(max_depth=depth, random_state=0).fit(X_train, y_train)
    print(f"max_depth={str(depth):<4} leaves={tree.get_n_leaves():2d} "
          f"train={tree.score(X_train, y_train):.3f} test={tree.score(X_test, y_test):.3f}")
```

A depth 1 tree with 2 leaves scores 0.932 on training data and 0.889 on test data. Depth 2 reaches 0.906 on test. An unlimited tree reaches a perfect 1.000 on training data but only 0.906 on test which is the classic sign of overfitting. Depth 5 happens to score best here at 0.912 but the gaps are small and would change with a different split so choose depth with cross-validation rather than one test set.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit and insurance teams often need to explain each decision to the customer and to the regulator. A shallow tree can be printed as a handful of if-else rules and checked by a risk officer line by line. Teams commonly use such a tree as a transparent baseline or as a policy rule set even when a boosted ensemble is used for the final score.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on 2000 synthetic loan applications with about 5 percent of labels flipped to act as noise. GridSearchCV picks max_depth and min_samples_leaf using only the training data and export_text prints the top of the learned rules.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import GridSearchCV, train_test_split
from sklearn.tree import DecisionTreeClassifier, export_text

rng = np.random.default_rng(7)
n = 2000
data = pd.DataFrame({
    "monthly_income": rng.integers(15000, 200000, n),
    "credit_score": rng.integers(300, 900, n),
    "existing_emis": rng.integers(0, 5, n),
})
good = (data["credit_score"] > 650) & (data["monthly_income"] > 30000 + 15000 * data["existing_emis"])
flip = rng.random(n) < 0.05
data["approved"] = (good ^ flip).astype(int)

X = data.drop(columns="approved")
y = data["approved"]
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=0
)

grid = GridSearchCV(
    DecisionTreeClassifier(random_state=0),
    param_grid={"max_depth": [2, 3, 4, 6, None], "min_samples_leaf": [1, 10, 30]},
    cv=5,
)
grid.fit(X_train, y_train)
tree = grid.best_estimator_

print("Best parameters:", grid.best_params_)
print(f"Test accuracy: {tree.score(X_test, y_test):.3f}")
print(f"Depth: {tree.get_depth()}  Leaves: {tree.get_n_leaves()}")
for name, imp in zip(X.columns, tree.feature_importances_):
    print(f"{name}: {imp:.2f}")
print(export_text(tree, feature_names=list(X.columns), max_depth=1))
```

The search picks max_depth=6 with min_samples_leaf=10 and the tree scores 0.940 on the test set with 40 leaves. credit_score gets an importance of 0.68 and monthly_income 0.24 and existing_emis 0.08. The first printed rule is credit_score <= 650.50 which almost exactly recovers the 650 cutoff used to build the data. Under the high score branch the next question is about monthly income which also matches the hidden rule.

### 7.2 Code explanation

- max_depth limits how many levels of splits the tree can make controlling its complexity.
- min_samples_leaf stops the tree from creating leaves for one or two noisy rows.
- GridSearchCV tries every combination with 5 fold cross-validation and refits the best one on all training rows.
- feature_importances_ shows how much each feature reduced impurity across all its splits. It can favour features with many unique values.
- export_text prints the learned rules as plain text and max_depth=1 limits the print to the top two levels.

### 7.3 Best coding practices

- Always set a reasonable max_depth or min_samples_leaf to avoid an overly complex overfit tree.
- Visualize the fitted tree with plot_tree or export_text to confirm its decision logic makes intuitive sense.
- Fix random_state so results are repeatable since ties between equally good splits are broken randomly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing DecisionTreeClassifier which implements an optimised version of the CART algorithm along with plot_tree and export_text.
- Graphviz through export_graphviz for publication quality tree diagrams.
- dtreeviz as a third party library for richer tree visualisations.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and classification tree training together keeping the whole process consistent.

### 8.3 Tools

Tree visualization tools help communicate a fitted tree's decision logic clearly to non-technical stakeholders.

### 8.4 When to use each

Use a single classification tree when full transparency matters more than maximum accuracy. The next lesson covers Random Forest combining many trees for better classification performance.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Highly interpretable with a clear step-by-step decision logic.
- Does not require feature scaling unlike many other algorithms.

### 9.2 Drawbacks

- Prone to overfitting especially with a large maximum depth.
- Unstable: a small change in the training rows can produce a very different tree.
- Splits are axis aligned so a diagonal boundary needs many small steps.
- Can be less accurate than ensemble methods that combine many trees together.

### 9.3 Trade-offs

A single classification tree offers excellent transparency and simplicity. But it trades away some of the accuracy and stability that ensemble methods can provide.

### 9.4 Common mistakes

- Allowing a tree to grow too deep causing severe overfitting.
- Reading feature_importances_ as proof of cause when it only shows what the tree used.
- Ignoring class imbalance. A tree on 95 percent negative data can predict negative everywhere unless you use class_weight or check per-class metrics.
- Expecting a single tree to match the accuracy of the ensemble methods covered later in this module.

---

## 10. Best Practices

### 10.1 Industry standards

Always set a reasonable maximum depth to control overfitting in a classification tree.

### 10.2 Optimization techniques

Use cross-validation to tune max_depth and min_samples_leaf together. scikit-learn also supports cost complexity pruning through ccp_alpha. cost_complexity_pruning_path gives a list of alpha values to try and larger alphas prune more branches away.

### 10.3 Performance recommendations

Consider Random Forest covered next whenever accuracy matters more than the simplicity of a single tree.

---

## 11. Real Company Usage

### 11.1 CART

Leo Breiman and Jerome Friedman and Richard Olshen and Charles Stone described Classification and Regression Trees in their 1984 book. scikit-learn's trees use an optimised version of this CART algorithm.

### 11.2 ID3 and C4.5

Ross Quinlan's ID3 and C4.5 algorithms introduced the entropy and information gain approach to choosing splits. C4.5 became one of the most cited algorithms in data mining.

### 11.3 Tree ensembles

XGBoost and LightGBM from Microsoft and CatBoost from Yandex are widely used in industry and in Kaggle competitions. Every one of them is built from many decision trees so a single tree is the building block behind a large share of production tabular models.

### 11.4 Production architecture

Production systems requiring full model transparency sometimes deploy a single well-validated classification tree instead of a more complex ensemble.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a classification decision tree on a real dataset and visualize its structure.

### 12.2 Step-by-step implementation

1. Load a labeled classification dataset with numeric features.
2. Fit a DecisionTreeClassifier with a reasonable maximum depth.
3. Visualize the fitted tree structure.
4. Trace through the tree logic for a specific prediction.

### 12.3 Production-ready approach

A production-ready approach validates the chosen maximum depth using cross-validation documenting the tree's decision logic clearly for stakeholders.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is allowing an unconstrained tree to grow extremely deep causing severe overfitting to the training data.

### 13.2 Debugging techniques

If a tree performs great on training data but poorly on new data check whether its maximum depth needs to be reduced. Print get_depth() and get_n_leaves(). A tree with almost as many leaves as training rows has memorised the data. Also check for a leaked feature. If one column gives a perfect first split it may contain the answer such as a loan disbursal date that only exists for approved loans.

### 13.3 Monitoring

Monitor classification performance over time since an overfit tree tends to degrade faster on genuinely new data.

### 13.4 Logging

Log the exact tree structure and depth used for each model version for easier debugging later.

### 13.5 Security

A deep tree can expose training data. A leaf that holds one or two rows effectively stores those people's values in its rules. If the tree's rules are shared outside the team set min_samples_leaf high enough that no leaf describes an individual.

### 13.6 Cost optimization

A single decision tree remains cheap to train and predict with especially compared to larger ensemble methods.

---

## 14. Summary

### 14.1 Key takeaways

- Classification decision trees predict categories through a series of simple interpretable splits.
- They use purity measures like Gini impurity to guide useful splits.
- A single tree is prone to overfitting especially when grown too deep.

### 14.2 Important points to remember

- Always set a reasonable maximum depth to control overfitting.
- Visualize the tree to confirm its logic makes sense.
- Consider ensemble methods when accuracy matters more than transparency.

### 14.3 Quick revision

Classification decision trees predict categories through a series of simple interpretable splits based on feature thresholds. The next lesson covers Random Forest combining many trees for improved classification accuracy.

