# Tree-Based Selection

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/tree-based-selection

The previous lesson covered Lasso which selects features by shrinking linear weights to zero. This lesson closes the Feature Selection module with the other popular embedded approach. Tree based models such as random forests and gradient boosting record how much each feature helped while they were being trained. Those importance scores can be used to keep the useful features and drop the rest.

![Features used most often for good tree splits ranked higher and selected](../images/tree-based-selection/1785841779342-758787622.png)

*This is exactly what tree based selection does: it uses how useful a feature was for splitting a tree as its selection score.*

---

## 1. Introduction

### 1.1 What is it?

Tree based selection ranks features by the importance scores that a trained tree model produces and keeps the top ranked ones. A decision tree splits data with questions such as is income above 50,000. Each split makes the groups below it purer. The importance of a feature adds up how much purity all its splits created. Purity is measured with Gini impurity or entropy for classification and with variance for regression.

### 1.2 Why does it exist?

Lasso only sees straight line relationships. Many real effects are curves or interactions. Risk may jump only when a customer is both young and has many open loans. Trees capture such patterns naturally so their importance scores can find features that a linear model would call useless.

### 1.3 Why should you learn it?

Random forests and gradient boosted trees such as XGBoost and LightGBM are the most used models for tabular data in industry. Their importance scores are available after every fit for free. Knowing what those scores mean and where they mislead is a daily skill for anyone who ships tabular models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a cricket selection committee reviewing a season. A batter who was sent in at key moments and changed the result many times earns a high rating. A player who rarely got a chance or made no difference when he did earns a low one. Tree importance works the same way. It credits each feature for how often it was used to split and how much each split actually improved the result.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery company predicts late deliveries with a random forest that uses 120 signals about the restaurant and the rider and traffic and weather. Computing and storing all 120 signals in real time is expensive. The team wants to know which 20 or 30 signals carry most of the predictive power so it can stop collecting the rest without losing accuracy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Linear selection methods would miss signals that only matter through interactions such as rain combined with peak hour. Without a non linear way to rank features the team would either keep paying for all 120 signals or drop useful ones by guesswork.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Split | A yes or no question on one feature that divides the rows at a tree node |
| Impurity | How mixed the labels are at a node. Gini or entropy for classes and variance for numbers |
| Mean decrease in impurity (MDI) | The default tree importance. Total impurity reduction from a feature's splits averaged over trees |
| Permutation importance | The drop in a model's score on held out data when one feature's values are shuffled |
| SelectFromModel | A scikit-learn tool that keeps features whose importance is above a threshold |

### 3.2 Fundamental principles

Every time a tree splits on a feature the impurity drops from the parent node to its two children. That drop is weighted by how many training rows reached the node. MDI adds up these weighted drops for each feature across the tree and normalises the totals so they sum to 1. A forest averages the scores of all its trees. Features used high up in many trees on many rows end up with the largest scores.

![A feature used often for splits earning a high importance score and a feature rarely used for splits earning a low importance score](../images/tree-based-selection/1785744317694-562186865.png)

*This split-frequency and effectiveness pattern is exactly what tree-based feature importance measures.*

### 3.3 Important components

- Individual splits are where the impurity reduction is measured.
- Averaging over hundreds of trees in a forest makes the scores far more stable than one tree.
- A threshold such as the mean importance or a fixed top k decides which features are kept.
- Validation on held out data confirms that the smaller feature set still predicts well.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the data into training and test sets.
> - Train a random forest or gradient boosted model on all candidate features using only the training set.
> - Read feature_importances_ and rank the features.
> - Cross check the top features with permutation importance on held out data.
> - Keep the features above a threshold with SelectFromModel and confirm with cross validation that accuracy holds.

### 4.2 Internal processing

![Importance from tree one importance from tree two and importance from many more trees all being averaged into a final importance score](../images/tree-based-selection/1785744319133-339993036.png)

*This averaging across many trees is exactly why ensemble-based importance scores tend to be more stable and trustworthy than a single decision tree alone.*

### 4.3 Data flow

Training rows flow down every tree. At each node the algorithm picks the feature and cut point that reduce impurity the most. Those reductions are recorded per feature during training. After training the per tree totals are normalised and averaged into one importance vector which SelectFromModel compares against the threshold.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson finishes the Feature Selection module which chose a subset of the original columns. The next module is Dimensionality Reduction. It starts with PCA which does something different. Instead of keeping some columns and dropping others it builds a few new columns that are combinations of all the original ones.

### 5.2 Component interaction

- Decision trees and random forests are covered in the Classification Algorithms module in Module 11 and boosting in the Ensemble Learning module in Module 15.
- It is the non linear partner of Lasso from the previous lesson.
- Permutation importance and SHAP are covered in depth in the Explainable AI module in Module 22.
- PCA in the next lesson reduces dimensions by combining features instead of selecting them.

### 5.3 Scalability considerations

Importance scores come out of a training run you would usually do anyway so the extra cost is close to zero. Permutation importance is more expensive because it rescores the model many times per feature. On wide data compute it only for the top features that MDI suggests.

### 5.4 Where it fits in production

In production the selection step and the final model are saved together as one pipeline. Some teams then retrain a smaller model only on the kept features so that the serving system needs fewer inputs.

---

## 6. Examples

### 6.1 Beginner example

Here is why trees matter for selection. The target depends on the product of x0 and x1 which is a pure interaction. A logistic regression sees almost nothing while the forest ranks both features clearly above the noise.

```python
import numpy as np
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression

rng = np.random.default_rng(0)
X = rng.normal(size=(1000, 5))
y = (X[:, 0] * X[:, 1] > 0).astype(int)
names = ["x0", "x1", "noise_1", "noise_2", "noise_3"]

forest = RandomForestClassifier(n_estimators=200, random_state=0).fit(X, y)
linear = LogisticRegression().fit(X, y)

print(f"{'feature':<8}{'forest':>8}{'linear |coef|':>15}")
for name, imp, coef in zip(names, forest.feature_importances_, np.abs(linear.coef_[0])):
    print(f"{name:<8}{imp:>8.3f}{coef:>15.3f}")
# feature   forest  linear |coef|
# x0         0.347          0.054
# x1         0.437          0.046
# noise_1    0.069          0.035
# noise_2    0.077          0.052
# noise_3    0.070          0.041
```

The linear coefficients for x0 and x1 are no larger than those of the noise columns. Lasso would happily drop them. The forest gives them about 0.35 and 0.44 while each noise feature gets about 0.07.

### 6.2 Intermediate example

Now the main trap. MDI is computed on training data and favours features with many unique values because they offer many possible cut points. Here a random ID column with a different value on every row is added to three real measurements.

```python
import numpy as np
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.inspection import permutation_importance
from sklearn.model_selection import train_test_split

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
X = X[["mean texture", "mean smoothness", "mean symmetry"]].copy()
rng = np.random.default_rng(0)
X["random_id"] = rng.permutation(len(X))

X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)
forest = RandomForestClassifier(n_estimators=200, random_state=0).fit(X_train, y_train)

perm = permutation_importance(forest, X_test, y_test, n_repeats=20, random_state=0)
print(f"{'feature':<17}{'impurity':>9}{'permutation':>13}")
for name, mdi, pi in zip(X.columns, forest.feature_importances_, perm.importances_mean):
    print(f"{name:<17}{mdi:>9.3f}{pi:>13.3f}")
# feature           impurity  permutation
# mean texture         0.375        0.119
# mean smoothness      0.271        0.047
# mean symmetry        0.206       -0.022
# random_id            0.148       -0.043
```

MDI gives the meaningless random_id an importance of 0.148. Permutation importance measured on the test set shows the truth. Shuffling random_id does not hurt the model at all so its score is around zero. Small negative values just mean shuffling made the score better by chance. Mean symmetry also turns out to be weak on unseen data even though MDI liked it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fraud and credit risk teams often train a gradient boosted model on hundreds of candidate signals. They rank features by gain importance and then by permutation importance on a recent holdout month. They drop the weakest signals and retrain. The smaller model is cheaper to serve and easier to explain to auditors and its accuracy is checked against the full model before release.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. We take the breast cancer dataset with its 30 real features and add 200 noise columns. A random forest inside SelectFromModel picks the features and a logistic regression is trained on what remains.

```python
import numpy as np
import pandas as pd
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_selection import SelectFromModel
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
rng = np.random.default_rng(42)
noise = pd.DataFrame(rng.normal(size=(len(X), 200)), columns=[f"noise_{i}" for i in range(200)])
X = pd.concat([X, noise], axis=1)

selector = SelectFromModel(RandomForestClassifier(n_estimators=300, random_state=42))
all_features = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
selected = make_pipeline(selector, StandardScaler(), LogisticRegression(max_iter=1000))

for name, pipe in [("all 230 features", all_features), ("forest selected", selected)]:
    scores = cross_val_score(pipe, X, y, cv=5)
    print(f"{name:<17} accuracy {scores.mean():.3f}")

selected.fit(X, y)
kept = X.columns[selected[0].get_support()]
print(f"Kept {len(kept)} features, {kept.str.startswith('noise').sum()} of them noise")
# all 230 features  accuracy 0.944
# forest selected   accuracy 0.981
# Kept 24 features, 0 of them noise
```

### 7.2 Code explanation

- SelectFromModel trains the forest and keeps every feature whose importance is above the mean importance which is its default threshold for tree models.
- Because the selector is inside the pipeline the forest is retrained inside every cross validation fold. Selection never sees the test fold.
- With all 230 features the logistic regression scores 0.944 because the noise lets it overfit. With the 24 selected features it scores 0.981.
- None of the 200 noise columns survived the selection.

### 7.3 Best coding practices

- Use a forest or boosted ensemble rather than a single tree for stable scores.
- Put the selector inside the Pipeline so selection happens only on training folds.
- Confirm important features with permutation importance on held out data before you drop anything costly.
- Remember that correlated features share importance. Two copies of one signal each get about half the credit.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides feature_importances_ and SelectFromModel and sklearn.inspection.permutation_importance.
- XGBoost offers importance types weight and gain and cover through get_score.
- LightGBM offers split and gain importance through feature_importance.
- The shap library computes SHAP values for tree models quickly.

### 8.2 Frameworks

SelectFromModel plugs into a scikit-learn Pipeline like any other transformer. Its threshold accepts values such as mean and median and 1.25*mean or a number. You can also set max_features to keep a fixed top k.

### 8.3 Tools

Plot importances as a sorted horizontal bar chart. The feature importance and SHAP plot lessons in the Data Cleaning and Data Visualization course show how to draw them clearly.

### 8.4 When to use each

Use tree based selection when you plan to use tree models or when you suspect non linear effects. Use Lasso when the final model is linear. The next lesson starts the Dimensionality Reduction module with PCA.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures non linear effects and interactions that Lasso misses.
- Comes for free with a model you were going to train anyway.
- Needs no feature scaling because tree splits only compare values.

### 9.2 Drawbacks

- MDI is biased towards features with many unique values such as IDs and continuous columns.
- MDI is computed on training data so features the model overfits on can look important.
- Correlated features split the credit so each can look weaker than it really is.
- Scores describe this particular model and may not carry over to a different model type.

### 9.3 Trade-offs

MDI is fast but can mislead. Permutation importance is slower but measured on unseen data. A sensible workflow uses MDI to shortlist and permutation importance to confirm.

### 9.4 Common mistakes

- Trusting MDI for an ID or timestamp column that has a unique value on every row.
- Reading importances from a single deep decision tree whose splits change with every small change in the data.
- Selecting features on the full dataset before cross validation which leaks information and inflates scores.
- Dropping a feature because it looks weak when a correlated twin is taking its credit.

---

## 10. Best Practices

### 10.1 Industry standards

Remove ID like columns before training. Select inside a Pipeline. Confirm the final list with permutation importance on a holdout set.

### 10.2 Optimization techniques

For quick pruning use SelectFromModel with threshold set to mean or median. For a fixed budget of inputs use max_features. Repeat the selection on a few random seeds and keep features that are chosen every time.

### 10.3 Performance recommendations

Choose the selection method that matches the model you will deploy. Tree importance for tree models and Lasso for linear ones.

---

## 11. Real Company Usage

### 11.1 Meta

Facebook's 2014 paper Practical Lessons from Predicting Clicks on Ads at Facebook used boosted decision trees as feature transformers for a linear model. The authors reported that the top 10 features accounted for about half of the total feature importance while the last 300 features contributed less than 1 percent.

### 11.2 Google

BigQuery ML provides an ML.FEATURE_IMPORTANCE function for its boosted tree and random forest models. It returns weight and gain and cover style importance for each feature directly in SQL.

### 11.3 Microsoft

LightGBM is an open source gradient boosting library from Microsoft. Its feature_importance method reports either how many times a feature was used to split or the total gain of those splits.

### 11.4 XGBoost

XGBoost lets you choose the importance type through get_score. Weight counts splits and gain averages the loss reduction per split while cover measures how many rows the splits touched. The three types can rank features differently which is a good reason to check more than one.

### 11.5 Amazon

Amazon SageMaker Clarify computes SHAP based feature attributions for trained models. Teams use it to check whether the features a tree model relies on are reasonable before deployment.

### 11.6 scikit-learn

The scikit-learn documentation warns that impurity based importances are biased towards high cardinality features and are computed on training data. It recommends permutation importance on held out data as the alternative. Strobl and colleagues described this bias in a 2007 paper.

### 11.7 Production architecture

A common setup trains the full model and logs both MDI and permutation importance. It then retrains a slimmer model on the kept features and compares the two on the same holdout data before release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use the breast cancer dataset or any tabular dataset you know. Find out how many features you can drop without losing accuracy.

### 12.2 Step-by-step implementation

1. Load the data and add one random ID column and a few noise columns as controls.
2. Train a RandomForestClassifier and plot feature_importances_.
3. Compute permutation_importance on a test split and compare the two rankings.
4. Use SelectFromModel inside a Pipeline and compare cross validated accuracy with all features and with the kept ones.

### 12.3 Production-ready approach

A production ready version saves the whole Pipeline with joblib. It logs the threshold and the kept feature list and fails the training job if a control column such as the random ID is ever kept.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a leaked column that looks hugely important. If one feature has far more importance than everything else check whether it is derived from the target. A refund_issued flag in a fraud dataset is a classic example.

### 13.2 Debugging techniques

If importances change a lot between runs increase n_estimators and fix random_state. Compare MDI with permutation importance. Look for correlated groups that might be sharing credit.

### 13.3 Monitoring

After each retrain compare the new importance ranking with the previous one. A large shift can signal data drift or a broken upstream feature.

### 13.4 Logging

Log the importance scores and the threshold and the kept feature list for every model version so you can explain later why a feature was dropped.

### 13.5 Security

Importance rankings can reveal which personal attributes a model leans on. Review them for sensitive features such as gender or proxies for it like certain pin codes before deployment.

### 13.6 Cost optimization

Dropping low importance features reduces the cost of computing and storing features at serving time which is often larger than the cost of training.

---

## 14. Summary

### 14.1 Key takeaways

- Tree based selection keeps the features with the highest importance from a trained forest or boosted model.
- It captures non linear effects and interactions that Lasso misses.
- MDI is biased towards high cardinality features. Confirm with permutation importance on held out data.

### 14.2 Important points to remember

- Use an ensemble rather than a single tree.
- Select inside a Pipeline to avoid leakage.
- Correlated features share importance.

### 14.3 Quick revision

Tree based selection uses the impurity based importance that forests and boosted trees record during training to keep the most useful features. It handles non linear patterns but is biased towards features with many unique values so confirm with permutation importance. The next lesson starts the Dimensionality Reduction module with PCA.

