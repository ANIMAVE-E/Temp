# Extra Trees

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/extra-trees

The previous lesson covered Random Forest introducing randomness through rows and features. This lesson covers Extra Trees that pushes that randomness even further into how splits themselves are chosen.

![Many trees with extra randomized splits their votes combined into a fast diverse ensemble](../images/extra-trees/1785841985301-864268349.png)

*This is exactly what extra trees does: it adds even more randomness to each tree's splits for a fast diverse ensemble.*

---

## 1. Introduction

### 1.1 What is it?

Extra Trees short for Extremely Randomized Trees builds an ensemble of trees similar to Random Forest but chooses split thresholds randomly instead of searching for the single best one. At each node it takes a random subset of features. For each of those features it draws one random threshold between the feature's smallest and largest value in that node. It then keeps whichever of these random candidate splits reduces impurity the most. So the randomness is in the candidates and the choice among them is still guided by the data.

### 1.2 Why does it exist?

Searching for the absolute best split threshold at every step means sorting each feature and testing many cut points. Extra Trees skips that search and tests just one random cut per feature. This makes training faster. It also makes the trees more different from each other which lowers the variance of the ensemble a little more than Random Forest at the cost of slightly higher bias.

### 1.3 Why should you learn it?

Extra Trees is a genuinely useful alternative to Random Forest often achieving comparable or better accuracy with less training time. It has the same scikit-learn interface so trying it costs one line of code. On noisy datasets with many features the extra randomness often helps.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Choosing a good-enough parking spot quickly rather than circling the lot exhaustively searching for the absolute closest one often saves meaningful time with only a small trade-off. Extra Trees applies this same "good enough but faster" logic to choosing split thresholds.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to train many Random Forest models repeatedly during experimentation and finds the process too slow. Extra Trees offers a faster alternative with similar overall accuracy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Extra Trees teams needing faster ensemble training would have fewer good options beyond Random Forest's more exhaustive split search.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Extremely randomized trees | Trees that test one random threshold per candidate feature and keep the best of those random candidates |
| Split threshold | The specific value a feature is compared against at a split |
| bootstrap | Whether each tree trains on a bootstrap sample. Extra Trees defaults to bootstrap=False so every tree sees all training rows |
| Bias-variance trade-off | The balance between a model being too simple and too sensitive to noise. Extra Trees accepts a little more bias for a little less variance |

### 3.2 Fundamental principles

Rather than exhaustively searching for the optimal split threshold like Random Forest Extra Trees draws random thresholds and keeps the best of those random candidates. Because it does not resample rows by default its diversity comes mainly from these random cuts and from the random feature subsets. The paper that introduced the method is by Pierre Geurts and Damien Ernst and Louis Wehenkel in 2006.

![Random Forest finding the best split threshold and Extra Trees picking a random split threshold instead](../images/extra-trees/1785746966390-625700798.png)

*This single difference is exactly what separates Extra Trees from Random Forest.*

### 3.3 Important components

- Randomly drawn split thresholds the key difference from Random Forest.
- Random feature subsets at each split controlled by max_features with sqrt as the classifier default just like Random Forest.
- No bootstrap sampling by default so each tree uses the full training set. Set bootstrap=True if you want out-of-bag scores.
- Soft voting that averages the predicted class probabilities across all trees in the ensemble.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a number of trees to build in the ensemble.
> - At each node pick a random subset of features and draw one random threshold for each of them.
> - Keep the random candidate split that reduces impurity the most and repeat until the stopping rules are met.
> - For a new row average the class probabilities from all trees and pick the class with the highest average.

### 4.2 Internal processing

![More randomness in each tree and less time spent searching for best splits together producing faster training with slightly more bias](../images/extra-trees/1785746968077-490031365.png)

*This trade-off speed for a small amount of added bias is exactly the practical benefit Extra Trees offers.*

### 4.3 Data flow

Training data flows into many trees built with randomly drawn split thresholds whose averaged probabilities still produce a reliable final classification. The trees tend to be deeper and have more nodes than Random Forest trees because random cuts are less efficient at separating classes. So training is faster but the saved model can be larger.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson closes out this module's coverage of randomized tree ensembles. The next lesson introduces a genuinely different sequential error-correcting ensemble strategy for classification called Gradient Boosting.

![This lesson closing out randomized tree ensembles with the next lesson covering sequential error correcting ensembles instead](../images/extra-trees/1785746969567-225807058.png)

*Having covered both Random Forest and Extra Trees the next lesson shifts to a fundamentally different ensemble family for classification.*

### 5.2 Component interaction

- Extra Trees builds directly on the Random Forest concept covered in the previous lesson.
- It shares the same feature importance interpretation covered for Random Forest and connects to Module 8.
- Gradient Boosting covered next introduces a genuinely different sequential ensemble strategy for classification.

### 5.3 Scalability considerations

Extra Trees typically trains faster than Random Forest since it skips the search for optimal split thresholds. It still trains trees in parallel with n_jobs=-1. Watch memory and prediction time though. With fully grown trees the total node count can be several times higher than a Random Forest on the same data so set min_samples_leaf or max_depth when model size matters.

### 5.4 Where it fits in production

Production systems facing tight training time constraints sometimes prefer Extra Trees over Random Forest for its faster training speed.

---

## 6. Examples

### 6.1 Beginner example

See the randomness directly. Fit a one split decision tree and five one split Extra Trees on the breast cancer data and print each root split.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import ExtraTreesClassifier
from sklearn.tree import DecisionTreeClassifier

data = load_breast_cancer()
X, y = data.data, data.target

best = DecisionTreeClassifier(max_depth=1, random_state=0).fit(X, y)
f = best.tree_.feature[0]
print(f"Best split tree: {data.feature_names[f]} <= {best.tree_.threshold[0]:.2f}")

forest = ExtraTreesClassifier(n_estimators=5, max_depth=1, random_state=0).fit(X, y)
for i, tree in enumerate(forest.estimators_):
    f = tree.tree_.feature[0]
    print(f"Extra tree {i}: {data.feature_names[f]} <= {tree.tree_.threshold[0]:.2f}")

print("bootstrap default:", ExtraTreesClassifier().bootstrap)
```

The ordinary tree always picks the best split which is worst radius <= 16.80. The five extra trees pick different splits such as mean area <= 901.28 and worst concave points <= 0.18 and worst texture <= 33.27. Each one is the best of a few random candidates. The last line prints False which confirms that Extra Trees does not bootstrap rows by default.

### 6.2 Intermediate example

Compare accuracy and training time and model size on 20000 rows.

```python
import time
from sklearn.datasets import make_classification
from sklearn.ensemble import ExtraTreesClassifier, RandomForestClassifier
from sklearn.model_selection import train_test_split

X, y = make_classification(
    n_samples=20000, n_features=40, n_informative=10, random_state=0
)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)

for name, cls in [("Random Forest", RandomForestClassifier), ("Extra Trees", ExtraTreesClassifier)]:
    model = cls(n_estimators=200, n_jobs=-1, random_state=0)
    start = time.perf_counter()
    model.fit(X_train, y_train)
    seconds = time.perf_counter() - start
    nodes = sum(t.tree_.node_count for t in model.estimators_)
    print(f"{name:<13} test accuracy={model.score(X_test, y_test):.3f} "
          f"fit time={seconds:.1f}s total nodes={nodes}")
```

On our run Random Forest reached a test accuracy of 0.950 in 1.3 seconds and Extra Trees reached 0.952 in 0.8 seconds. The fit times will differ on your machine but Extra Trees is usually faster. The accuracies and node counts are fixed by random_state. Extra Trees built 1536862 nodes against 450434 for Random Forest so it was faster to train but more than three times larger to store.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team that retrains a model every night on fresh sensor or transaction data can cut the training window by switching from Random Forest to Extra Trees after confirming accuracy on a validation set. If the model is served on a small machine they also cap min_samples_leaf so the larger Extra Trees model still fits in memory.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on scikit-learn's wine dataset which has three classes. It compares a Random Forest baseline with an Extra Trees model tuned by GridSearchCV using only the training data.

```python
from sklearn.datasets import load_wine
from sklearn.ensemble import ExtraTreesClassifier, RandomForestClassifier
from sklearn.model_selection import GridSearchCV, cross_val_score, train_test_split

X, y = load_wine(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.3, stratify=y, random_state=0
)

rf = RandomForestClassifier(n_estimators=300, random_state=0)
print(f"Random Forest CV accuracy: {cross_val_score(rf, X_train, y_train, cv=5).mean():.3f}")

grid = GridSearchCV(
    ExtraTreesClassifier(n_estimators=300, random_state=0),
    param_grid={"max_features": ["sqrt", 0.5, 1.0], "min_samples_leaf": [1, 3]},
    cv=5,
)
grid.fit(X_train, y_train)
print("Best Extra Trees parameters:", grid.best_params_)
print(f"Extra Trees CV accuracy: {grid.best_score_:.3f}")
print(f"Extra Trees test accuracy: {grid.best_estimator_.score(X_test, y_test):.3f}")
```

Random Forest scores a CV accuracy of 0.960. The best Extra Trees setting is max_features='sqrt' with min_samples_leaf=1 and it scores 0.976 in cross-validation and 1.000 on the 54 test rows. The test set is small so a perfect score here should not be over read. The CV numbers are the fairer comparison.

### 7.2 Code explanation

- ExtraTreesClassifier uses the same familiar interface as RandomForestClassifier so it is a drop in swap.
- Internally it draws random split thresholds rather than searching all of them which makes training faster.
- GridSearchCV tunes max_features and min_samples_leaf which matter most for Extra Trees.
- The same cross-validation folds are used for both models so the comparison is fair.

### 7.3 Best coding practices

- Compare Extra Trees against Random Forest to confirm the speed benefit is worth any accuracy trade-off for your specific dataset.
- Use enough trees similar to Random Forest for stable reliable results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing ExtraTreesClassifier and ExtraTreesRegressor and the single tree ExtraTreeClassifier used inside them.
- joblib useful for saving and loading a trained Extra Trees model. Use compress to shrink the large file.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and Extra Trees classification together keeping the whole process consistent.

### 8.3 Tools

Cross-validation tools covered in Module 18 help compare Extra Trees fairly against Random Forest for a specific problem.

### 8.4 When to use each

Use Extra Trees when faster training is a priority and a small accuracy trade-off is acceptable. The next lesson covers Gradient Boosting a sequential ensemble strategy for classification.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Trains faster than Random Forest thanks to its randomized split thresholds.
- Often achieves comparable or slightly better accuracy than Random Forest on noisy data.
- Smoother decision boundaries because averaging many random cuts blurs sharp steps.

### 9.2 Drawbacks

- Can sometimes be slightly less accurate than Random Forest on certain datasets especially with few informative features.
- Larger models with more nodes so prediction can be slower and files bigger.
- No out-of-bag score unless you turn on bootstrap=True.
- Less directly interpretable than a single decision tree.

### 9.3 Trade-offs

Extra Trees offers faster training than Random Forest. But it trades away a small amount of split-finding precision that can occasionally cost a bit of accuracy.

### 9.4 Common mistakes

- Assuming Extra Trees will always match Random Forest's accuracy without actually testing both.
- Asking for oob_score=True without bootstrap=True which raises an error.
- Ignoring model size when deploying fully grown Extra Trees.
- Using too few trees missing out on the stability benefit of averaging.

---

## 10. Best Practices

### 10.1 Industry standards

Always compare Extra Trees against Random Forest before choosing one over the other for a specific project.

### 10.2 Optimization techniques

Use a reasonably large number of trees similar to Random Forest for stable results.

### 10.3 Performance recommendations

Consider Extra Trees specifically when training time is a genuine bottleneck in your workflow.

---

## 11. Real Company Usage

### 11.1 University of Liège

Pierre Geurts and Damien Ernst and Louis Wehenkel at the University of Liège published Extremely Randomized Trees in the journal Machine Learning in 2006. scikit-learn's implementation follows that paper.

### 11.2 Bioinformatics

The GENIE3 method for inferring gene regulatory networks from the same research group uses tree ensembles including Extra Trees to score which genes influence others. It was a top performer in the DREAM network inference challenges.

### 11.3 scikit-learn

scikit-learn ships ExtraTreesClassifier and ExtraTreesRegressor next to Random Forest and documents both in its ensemble methods guide. That makes Extra Trees available to anyone who already uses Random Forest with a one line change.

### 11.4 Production architecture

Production pipelines with frequent retraining needs sometimes favor Extra Trees over Random Forest specifically for its training speed advantage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit an Extra Trees classifier on a real dataset and compare it against Random Forest.

### 12.2 Step-by-step implementation

1. Load a labeled classification dataset with several numeric features.
2. Fit both a RandomForestClassifier and an ExtraTreesClassifier.
3. Compare their training time.
4. Compare their classification accuracy using cross-validation.

### 12.3 Production-ready approach

A production-ready approach validates whether Extra Trees' speed advantage is worth any accuracy trade-off for the specific problem before deploying it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing Extra Trees purely for speed without confirming its accuracy remains acceptable for the specific problem. Another is setting oob_score=True and forgetting that Extra Trees has bootstrap=False by default. scikit-learn raises a ValueError saying out of bag estimation is only available if bootstrap=True.

### 13.2 Debugging techniques

If Extra Trees underperforms Random Forest noticeably try a larger max_features so each split sees more random candidates. If it still lags the data may have a few very informative features where exact thresholds matter and Random Forest or Gradient Boosting is the better fit.

### 13.3 Monitoring

Monitor classification performance over time just as with any other ensemble tree method.

### 13.4 Logging

Log the number of trees and other key hyperparameters used for each Extra Trees model version.

### 13.5 Security

Like other fully grown tree ensembles Extra Trees can memorise individual training rows. If the model is trained on personal data limit leaf size and avoid exposing raw probabilities to untrusted users.

### 13.6 Cost optimization

Extra Trees' faster training directly reduces compute costs especially valuable during frequent model retraining.

---

## 14. Summary

### 14.1 Key takeaways

- Extra Trees builds an ensemble similar to Random Forest but with randomly chosen split thresholds.
- It typically trains faster often with comparable accuracy.
- It can occasionally be slightly less accurate than Random Forest on certain datasets.

### 14.2 Important points to remember

- Always compare it against Random Forest for a specific project.
- Use it specifically when training speed is a genuine priority.
- Use a reasonably large number of trees for stable results.

### 14.3 Quick revision

Extra Trees builds a tree ensemble similar to Random Forest but chooses split thresholds randomly for faster training with comparable accuracy. The next lesson covers Gradient Boosting a sequential ensemble strategy for classification.

