# Random Forest

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/random-forest

The previous lesson covered a single classification tree. This lesson covers Random Forest for classification combining many classification trees together for improved accuracy and stability.

![Several decision trees each voting with the majority vote deciding the final class](../images/random-forest/1785841983602-402285419.png)

*This is exactly what random forest does: it combines many trees' votes into one more reliable final class.*

---

## 1. Introduction

### 1.1 What is it?

Random Forest for classification builds many different classification trees on randomized subsets of the data and features then combines their predictions into the final class. Each tree is trained on a bootstrap sample which is a random draw of rows with replacement of the same size as the training set. At every split each tree may only look at a random subset of features. In scikit-learn the forest averages the class probabilities of all trees and picks the class with the highest average. This is called soft voting.

### 1.2 Why does it exist?

A single classification tree tends to overfit. Small changes in the data produce a very different tree. Combining many different randomized trees together averages away much of that randomness and produces a far more stable accurate final classification. The trick only works if the trees make different mistakes which is exactly what the row and feature randomness is for.

### 1.3 Why should you learn it?

Random Forest is one of the most popular reliable and genuinely practical classification algorithms. It needs no feature scaling and works well with default settings and gives a free accuracy estimate through out-of-bag scoring. It is a strong first model on almost any tabular problem and a baseline that more complex models such as Gradient Boosting must beat.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A panel of judges each independently voting on a decision then combining their votes together usually produces a more reliable outcome than relying on just one judge. Random Forest applies this same panel-of-judges idea to classification trees.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's single classification tree overfits badly to their loan approval training data. Building a Random Forest of many different trees instead produces a far more stable reliable final decision.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without ensemble methods like Random Forest teams would be stuck with the overfitting tendency of a single classification tree.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Soft voting | Averaging the predicted class probabilities of all trees and picking the highest. This is what scikit-learn does |
| Majority voting | Choosing the class most trees predicted. Breiman's original paper used this hard vote |
| Bagging | Training many models on bootstrap samples of the data then combining them |
| Bootstrap sample | A random sample of rows drawn with replacement. About 63 percent of unique rows appear in each one |
| Out-of-bag (OOB) score | Accuracy measured on the rows each tree did not see which acts as a free validation score |
| max_features | How many features each split may consider. The classifier default is sqrt of the feature count |

### 3.2 Fundamental principles

Each tree in a classification Random Forest sees a slightly different randomized version of the data and their individual predictions combine into a far more reliable final classification. The trees are usually grown deep so each one has low bias but high variance. Averaging many such trees keeps the low bias and cuts the variance. Adding more trees never makes a forest overfit more. It only stops helping after a point while costing more time and memory.

![Tree one voting for class A tree two voting for class A and tree three voting for class B together forming a majority vote across all trees](../images/random-forest/1785746884639-639994348.png)

*This voting process is exactly how Random Forest combines many individual classification trees into one final more reliable prediction.*

### 3.3 Important components

- The number of trees or estimators in the forest set by n_estimators. The scikit-learn default is 100.
- Bootstrap row sampling giving each tree a slightly different training set.
- Random feature sampling at each split controlled by max_features. For RandomForestClassifier the default is sqrt so a 25 feature dataset considers 5 features per split.
- Tree size limits such as max_depth and min_samples_leaf which control how detailed each tree becomes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a number of trees to build in the forest.
> - Train each tree on a bootstrap sample of rows using a random subset of features at every split.
> - Let each tree independently predict class probabilities for a new row.
> - Average those probabilities across all trees and pick the class with the highest average.

### 4.2 Internal processing

![Each tree seeing a random sample of rows and each split considering a random subset of features the same randomness as regression forests](../images/random-forest/1785746886038-32929244.png)

*This is the exact same randomization strategy covered for Random Forest Regression in Module 10 applied here to classification.*

### 4.3 Data flow

Training data flows into many independently built randomized trees whose individual probability predictions are then averaged into one final more reliable classification. The rows left out of each tree's bootstrap sample are used to compute the out-of-bag score so you get an honest accuracy estimate without holding back a separate validation set.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers randomness introduced through rows and features. The next lesson pushes this randomness even further into the splits themselves called Extra Trees.

![This lesson covering randomness in rows and features with the next lesson covering even more randomness in splits](../images/random-forest/1785746887485-768132858.png)

*Random Forest introduces meaningful randomness. The next lesson explores what happens when that randomness is pushed even further.*

### 5.2 Component interaction

- Classification Random Forest mirrors the exact same ensemble idea covered for regression in Module 10.
- Its built-in feature importance connects directly to the tree-based selection covered in Module 8.
- Extra Trees covered next pushes the randomization idea even further for potentially faster training.

### 5.3 Scalability considerations

Random Forest scales reasonably well and its individual trees can even be trained in parallel since they do not depend on each other. Setting n_jobs=-1 uses all CPU cores. The cost is memory and prediction latency. Every tree is stored and every tree must be walked for each prediction so 500 deep trees can take hundreds of megabytes and several milliseconds per row.

### 5.4 Where it fits in production

Random Forest is a genuinely popular production choice for classification balancing strong accuracy with reasonable training and prediction speed.

---

## 6. Examples

### 6.1 Beginner example

Compare a single tree and a forest with 5 fold cross-validation and check that the forest's probability is the average of its trees.

```python
import numpy as np
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import cross_val_score
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)

tree = DecisionTreeClassifier(random_state=0)
forest = RandomForestClassifier(n_estimators=200, random_state=0)

tree_scores = cross_val_score(tree, X, y, cv=5)
forest_scores = cross_val_score(forest, X, y, cv=5)
print(f"Single tree:   mean={tree_scores.mean():.3f} std={tree_scores.std():.3f}")
print(f"Random forest: mean={forest_scores.mean():.3f} std={forest_scores.std():.3f}")

forest.fit(X, y)
row = X[:1]
tree_probs = np.mean([t.predict_proba(row) for t in forest.estimators_], axis=0)
print("Mean of tree probabilities:", tree_probs.round(3))
print("forest.predict_proba:      ", forest.predict_proba(row).round(3))
```

The single tree scores a mean accuracy of 0.917 and the forest scores 0.960. For the first row the average of the 200 trees' probabilities is [0.985 0.015] and forest.predict_proba gives exactly the same numbers. This confirms that scikit-learn averages tree probabilities rather than counting hard votes.

### 6.2 Intermediate example

Watch the out-of-bag accuracy as the number of trees grows and compare a few max_features settings.

```python
from sklearn.datasets import make_classification
from sklearn.ensemble import RandomForestClassifier

X, y = make_classification(
    n_samples=3000, n_features=20, n_informative=6, random_state=0
)

for n in [25, 50, 200, 500]:
    forest = RandomForestClassifier(
        n_estimators=n, oob_score=True, n_jobs=-1, random_state=0
    ).fit(X, y)
    print(f"trees={n:3d} OOB accuracy={forest.oob_score_:.3f}")

for mf in ["sqrt", 0.5, 1.0]:
    forest = RandomForestClassifier(
        n_estimators=200, max_features=mf, oob_score=True, n_jobs=-1, random_state=0
    ).fit(X, y)
    print(f"max_features={str(mf):<4} OOB accuracy={forest.oob_score_:.3f}")
```

25 trees reach an OOB accuracy of 0.895. 50 trees reach 0.906 and 200 trees reach 0.913 while 500 trees add almost nothing at 0.914. max_features of sqrt and 0.5 and 1.0 give 0.913 and 0.916 and 0.916 so on this data the setting matters little. On other datasets it can matter a lot so treat it as the first parameter to tune.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A telecom churn team can train a Random Forest on tenure and bills and support tickets to rank customers by churn risk each month. The model needs little tuning and its out-of-bag score gives a quick health check after each retrain. The ranked list goes to a retention team who call the highest risk customers first.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on 4000 synthetic telecom customers. It includes a meaningless customer_id_hash column on purpose to show how impurity based importance can mislead and how permutation importance fixes it.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.inspection import permutation_importance
from sklearn.metrics import classification_report
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(3)
n = 4000
data = pd.DataFrame({
    "tenure_months": rng.integers(1, 72, n),
    "monthly_bill": rng.uniform(199, 1499, n).round(),
    "support_tickets": rng.poisson(1.5, n),
    "customer_id_hash": rng.integers(0, 1_000_000, n),
})
score = -0.05 * data["tenure_months"] + 0.6 * data["support_tickets"] + 0.001 * data["monthly_bill"]
data["churned"] = (score + rng.normal(0, 0.8, n) > 0.5).astype(int)
print("Churn rate:", round(data["churned"].mean(), 3))

X = data.drop(columns="churned")
y = data["churned"]
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=0
)

model = RandomForestClassifier(
    n_estimators=300,
    min_samples_leaf=5,
    oob_score=True,
    n_jobs=-1,
    random_state=0,
)
model.fit(X_train, y_train)

print(f"OOB accuracy: {model.oob_score_:.3f}")
print(classification_report(y_test, model.predict(X_test), digits=3))

perm = permutation_importance(model, X_test, y_test, n_repeats=10, random_state=0)
for name, imp, pimp in zip(X.columns, model.feature_importances_, perm.importances_mean):
    print(f"{name:<17} impurity={imp:.3f} permutation={pimp:.3f}")
```

The churn rate is 0.364 and the OOB accuracy is 0.838. On the test set accuracy is 0.827 and the churn class has precision 0.796 and recall 0.706. Look at the importances. The impurity based scores give customer_id_hash 0.096 even though it is random. Permutation importance on the test set gives it 0.000 and ranks tenure_months first at 0.201 then support_tickets at 0.095 and monthly_bill at 0.040.

### 7.2 Code explanation

- n_estimators=300 builds three hundred trees.
- min_samples_leaf=5 stops leaves from holding a single row which makes the probabilities smoother.
- oob_score=True scores each training row using only the trees that did not see it.
- n_jobs=-1 trains trees on all CPU cores in parallel.
- feature_importances_ is the impurity based importance averaged over all trees. It favours features with many unique values such as IDs.
- permutation_importance shuffles one column at a time on held out data and measures how much the score drops which is a more trustworthy ranking.

### 7.3 Best coding practices

- Start with a few hundred trees and check that the OOB score has flattened.
- Tune max_features and min_samples_leaf with cross-validation. These matter more than the tree count.
- Use permutation importance on held out data before drawing conclusions from importances.
- For imbalanced classes try class_weight="balanced_subsample" which reweights classes inside each bootstrap sample.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing RandomForestClassifier and permutation_importance.
- joblib useful for saving and loading a trained Random Forest efficiently.
- Yggdrasil Decision Forests and TensorFlow Decision Forests from Google for fast forest training and serving.
- XGBoost can also train random forests through its num_parallel_tree option.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and Random Forest classification together keeping the whole process consistent.

### 8.3 Tools

Feature importance visualization tools help communicate a classification Random Forest's learned patterns clearly to stakeholders.

### 8.4 When to use each

Use Random Forest whenever strong reliable classification accuracy matters more than the transparency of a single decision tree. The next lesson covers Extra Trees pushing randomization even further.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly more accurate and stable than a single classification tree.
- Adding more trees does not cause overfitting unlike making each tree deeper.
- Works with default settings and needs no feature scaling.
- Gives a free validation estimate through the out-of-bag score.

### 9.2 Drawbacks

- Less directly interpretable than a single classification tree.
- Slower to train and predict with than a simple linear model like logistic regression.
- Large memory footprint since every tree is stored.
- Usually a little less accurate than well tuned Gradient Boosting on tabular data.

### 9.3 Trade-offs

Random Forest offers strong classification accuracy and stability. But it trades away the simple step-by-step transparency that a single decision tree provides.

### 9.4 Common mistakes

- Using too few trees missing out on the stability benefit of averaging.
- Trusting impurity based feature importances that favour high cardinality columns.
- Assuming Random Forest is as easily explainable as a single decision tree.
- Thinking the forest cannot overfit at all. Deep trees on noisy data still overfit and min_samples_leaf helps.

---

## 10. Best Practices

### 10.1 Industry standards

Use a reasonably large number of trees commonly one hundred or more for stable results.

### 10.2 Optimization techniques

Tune maximum depth and minimum samples per split using cross-validation to control overfitting.

### 10.3 Performance recommendations

Use Random Forest as a strong reliable default when starting a new classification project.

---

## 11. Real Company Usage

### 11.1 Leo Breiman

Leo Breiman introduced Random Forests in his 2001 paper in the journal Machine Learning. It built on his earlier work on bagging and on randomised feature selection ideas from Tin Kam Ho and from Amit and Geman.

### 11.2 Microsoft

Microsoft Research used randomised decision forests to recognise body parts from depth images in the Kinect body tracking system as described by Shotton and colleagues in 2011. The forest ran in real time on the Xbox.

### 11.3 Google

Google open sourced TensorFlow Decision Forests and the Yggdrasil Decision Forests library which train and serve Random Forests and gradient boosted trees in production.

### 11.4 Production architecture

Production pipelines commonly use Random Forest as a strong dependable default classification model balancing accuracy with reasonable training speed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a classification Random Forest on a real dataset and compare its performance against a single decision tree.

### 12.2 Step-by-step implementation

1. Load a labeled classification dataset with several numeric features.
2. Fit a single DecisionTreeClassifier and evaluate its performance.
3. Fit a RandomForestClassifier with the same data.
4. Compare the two models' performance and feature importance.

### 12.3 Production-ready approach

A production-ready approach validates the number of trees and other key parameters using cross-validation before deploying the final model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using far too few trees leaving predictions less stable than a properly sized forest would provide. With oob_score=True and fewer than about 20 trees scikit-learn even warns that some rows have no OOB prediction. Another bug is a model file that is far too large to deploy because trees were grown fully on millions of rows. Limit max_depth or min_samples_leaf to keep the size in check.

### 13.2 Debugging techniques

If classification Random Forest predictions seem inconsistent between runs check that random_state is fixed and the number of trees is large enough. If the OOB score is much higher than the test score look for leakage or a shift between the training and test periods.

### 13.3 Monitoring

Monitor classification performance and feature importance over time since underlying data patterns can shift.

### 13.4 Logging

Log the number of trees and other key hyperparameters used for each Random Forest model version.

### 13.5 Security

Fully grown trees can memorise individual rows so a forest trained on private data can leak membership information. Attackers can sometimes tell whether a person was in the training set from very confident predictions. Setting min_samples_leaf above 1 and returning only labels or rounded scores reduces this risk.

### 13.6 Cost optimization

Balancing the number of trees against training time helps control compute costs while maintaining strong accuracy.

---

## 14. Summary

### 14.1 Key takeaways

- Random Forest classification combines many randomized trees voting on the final class.
- It is significantly more accurate and stable than a single classification tree.
- It trades away some interpretability compared to an individual tree.

### 14.2 Important points to remember

- Use a reasonably large number of trees for stable results.
- Tune tree depth and other parameters using cross-validation.
- Use it as a strong reliable default for classification projects.

### 14.3 Quick revision

Random Forest classification combines many randomized classification trees voting together for improved accuracy and stability. The next lesson covers Extra Trees pushing randomization even further.

