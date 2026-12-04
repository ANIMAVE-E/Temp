# Permutation Importance

*AI Engineer › Machine Learning Fundamentals › Explainable AI (XAI)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/permutation-importance

Tree models such as random forests report a built-in feature importance that is computed during training. Permutation importance takes a different route. It measures importance after training by checking how much the model's score drops when one feature's values are scrambled.

![A feature's values shuffled with the resulting performance drop measured to gauge importance](../images/permutation-importance/1785842519313-207883401.png)

*This is exactly what permutation importance does: it shuffles one feature and sees how much worse the model performs.*

---

## 1. Introduction

### 1.1 What is it?

Permutation importance measures how much a trained model depends on a feature. You take a held-out dataset and score the model. Then you randomly shuffle one column so its values no longer line up with the right rows. You score again. The drop in score is that feature's importance. A big drop means the model relied on the feature. No drop means the model could do without it.

### 1.2 Why does it exist?

Built-in importance only exists for some models. Linear models give coefficients that depend on feature scale. Neural networks give nothing ready made. The impurity based importance of tree models is computed on training data and is biased towards features with many unique values such as IDs. Permutation importance works the same way for every model and can be measured on test data.

### 1.3 Why should you learn it?

It is often the first explainability check after training a model. It answers a simple question that product teams and reviewers ask: which inputs does this model actually use? It also catches bugs. A leaky feature or an ID column at the top of the ranking is a warning sign that the model learned something it should not have.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine a diagnostic model. If scrambling patients' ages barely changes its accuracy then the model does not rely much on age. If scrambling blood pressure ruins its accuracy then blood pressure clearly mattered a great deal. You learn this without opening the model at all.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team using a linear model or a neural network that lacks built-in feature importance still wants a reliable way to rank which features matter most. Permutation importance works for any of these model types equally well.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without permutation importance teams using non-tree-based models would have no straightforward reliable way to rank feature contributions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shuffling (permuting) | Randomly reordering one feature's values while keeping every other column unchanged |
| Baseline score | The model's score on the held-out data before any shuffling |
| Importance | Baseline score minus the score after shuffling. Averaged over several shuffles |
| n_repeats | How many times each feature is shuffled. More repeats give a more stable average |
| Model-agnostic | A technique that works regardless of the model type because it only calls predict |
| Impurity importance | The built-in feature_importances_ of tree models computed from training splits |

### 3.2 Fundamental principles

Shuffling a column keeps its distribution but breaks its link with the target. If the model used that link its predictions get worse. The importance is measured in units of the chosen metric. With R² a value of 0.16 means the score fell by 0.16 points. An important subtlety is that permutation importance measures what the model uses and not what is truly causal. If two features carry the same information the model may split its reliance between them and each looks less important than it is.

![Shuffling one feature randomly measuring how much worse the model gets and a bigger drop meaning a more important feature](../images/permutation-importance/1785753716149-207193854.png)

*This shuffle-and-measure cycle is the entire mechanism behind permutation importance repeated once for every feature.*

### 3.3 Important components

- A trained model and a held-out dataset that the model did not see in training.
- A scoring metric such as accuracy or R² or ROC AUC.
- The shuffle step repeated n_repeats times per feature.
- The mean and standard deviation of the drop which gives the importance and its uncertainty.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Measure the trained model's baseline performance on a held-out dataset.
> - Randomly shuffle the values of one feature breaking its relationship with the target.
> - Measure performance again and record how much it dropped.
> - Repeat for every feature and rank them by the size of their performance drop.

### 4.2 Internal processing

Permutation importance only calls the model's predict or predict_proba function. It never looks at weights or trees. That is exactly why it works with any model. The cost is one full prediction pass per feature per repeat. So 20 features with 10 repeats means 200 passes over the test set plus one baseline pass.

### 4.3 Data flow

The held-out dataset flows through the model once for the baseline. Then for each feature and each repeat a copy with that one column shuffled flows through again. The drops are collected into a matrix of shape (n_features, n_repeats). Its row means and standard deviations become the final table.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Permutation importance works on tree models or linear models or anything else because it only needs predictions and not the model's internal structure. The same code explains a random forest and a neural network.

![Working on tree models linear models and anything else only needing predictions not internal structure and not being limited to a single model family](../images/permutation-importance/1785753717769-328979014.png)

*This model-agnostic property is exactly what makes permutation importance so broadly useful across the entire machine learning landscape.*

### 5.2 Component interaction

- It fixes the main weaknesses of the impurity based importance of the tree models from Module 11.
- It is a natural follow up to the feature selection methods from Module 8. Features with near zero or negative importance are candidates to drop.
- SHAP in the next lesson goes further. It explains individual predictions and splits credit between features fairly.

### 5.3 Scalability considerations

Cost grows with features times repeats times test rows. For wide datasets use a sample of the test set and fewer repeats or permute groups of related features together. The n_jobs argument runs features in parallel.

### 5.4 Where it fits in production

Permutation importance is usually computed during model validation and stored as part of the model report. Comparing reports across retraining runs shows when a model starts leaning on a different feature.

---

## 6. Examples

### 6.1 Beginner example

Compute permutation importance for a Ridge regression on scikit-learn's built in diabetes dataset. Ridge has no feature_importances_ attribute but permutation importance works the same way. The score here is R² on the test set.

```python
import pandas as pd
from sklearn.datasets import load_diabetes
from sklearn.inspection import permutation_importance
from sklearn.linear_model import Ridge
from sklearn.model_selection import train_test_split

X, y = load_diabetes(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)

model = Ridge(alpha=0.1).fit(X_train, y_train)
print(f"Test R2: {model.score(X_test, y_test):.3f}")

result = permutation_importance(model, X_test, y_test, n_repeats=30, random_state=0)
table = pd.DataFrame({"mean_drop": result.importances_mean, "std": result.importances_std}, index=X.columns)
print(table.sort_values("mean_drop", ascending=False).round(3).head(5))
```

```text
Test R2: 0.369
     mean_drop    std
bmi      0.164  0.044
s5       0.137  0.038
bp       0.085  0.030
sex      0.047  0.020
s3       0.018  0.018
```

Shuffling bmi lowers test R² by about 0.16 which is almost half of the 0.369 baseline. Body mass index is clearly the feature this model leans on most. The std column shows how much the drop varies between shuffles.

### 6.2 Intermediate example

Add a pure noise column called random_id to a random forest and compare the built-in importance with permutation importance on test data.

```python
import numpy as np
import pandas as pd
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.inspection import permutation_importance
from sklearn.model_selection import train_test_split

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
X = X[["mean radius", "mean texture", "mean concave points", "worst area"]].copy()
rng = np.random.default_rng(0)
X["random_id"] = rng.integers(0, 10_000, len(X))

X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)
forest = RandomForestClassifier(n_estimators=300, random_state=0).fit(X_train, y_train)

builtin = pd.Series(forest.feature_importances_, index=X.columns)
perm = permutation_importance(forest, X_test, y_test, n_repeats=30, random_state=0)
perm_mean = pd.Series(perm.importances_mean, index=X.columns)

print(pd.DataFrame({"builtin": builtin, "permutation_test": perm_mean}).round(3))
```

```text
                     builtin  permutation_test
mean radius            0.163             0.008
mean texture           0.090             0.008
mean concave points    0.348             0.091
worst area             0.378             0.152
random_id              0.021            -0.008
```

The built-in importance gives random_id about 0.02 because trees can always find splits on a column with thousands of unique values in the training data. On test data permutation importance shows the truth. Shuffling random_id does not hurt at all and the small negative value is just shuffle noise. The two rankings also disagree on mean radius. It looks useful in training but adds almost nothing on unseen data once the other features are present.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Correlated features are the main trap. Below a house price model sees area in square feet and the same area in square metres. When both are present the model can fall back on the copy so each one looks far less important than area really is.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestRegressor
from sklearn.inspection import permutation_importance
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(1)
n = 2000
area_sqft = rng.uniform(400, 2500, n)
area_sqm = area_sqft * 0.0929 + rng.normal(0, 1, n)
floor = rng.integers(0, 20, n)
price = 0.05 * area_sqft + 0.5 * floor + rng.normal(0, 5, n)

X = pd.DataFrame({"area_sqft": area_sqft, "area_sqm": area_sqm, "floor": floor})
X_train, X_test, y_train, y_test = train_test_split(X, price, random_state=0)

for cols in [["area_sqft", "floor"], ["area_sqft", "area_sqm", "floor"]]:
    model = RandomForestRegressor(n_estimators=200, random_state=0).fit(X_train[cols], y_train)
    result = permutation_importance(model, X_test[cols], y_test, n_repeats=10, random_state=0)
    print(pd.Series(result.importances_mean, index=cols).round(3).to_dict())
```

```text
{'area_sqft': 1.972, 'floor': 0.02}
{'area_sqft': 0.729, 'area_sqm': 0.329, 'floor': 0.018}
```

Area alone has an importance of about 1.97. With the duplicate column it drops to 0.73 and the copy gets 0.33. Neither number tells you how much area matters. The fix is to group correlated features and permute them together or keep only one from each group. scikit-learn's documentation shows this with hierarchical clustering on Spearman correlations.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete classification example on scikit-learn's built in wine dataset. Scaling sits inside a pipeline. The model is trained on one split and permutation importance is computed on the other split. The output below is exactly what it prints.

```python
import pandas as pd
from sklearn.datasets import load_wine
from sklearn.inspection import permutation_importance
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=42)

model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
model.fit(X_train, y_train)
print(f"Test accuracy: {model.score(X_test, y_test):.3f}")

result = permutation_importance(
    model, X_test, y_test, scoring="neg_log_loss", n_repeats=20, random_state=42
)
importances = pd.Series(result.importances_mean, index=X.columns)
print(importances.sort_values(ascending=False).head(5).round(3))
```

```text
Test accuracy: 1.000
proline              0.162
flavanoids           0.116
alcohol              0.111
alcalinity_of_ash    0.097
hue                  0.087
dtype: float64
```

### 7.2 Code explanation

- make_pipeline(StandardScaler(), LogisticRegression()) puts every feature on the same scale. Without it the solver struggles and the coefficients are not comparable.
- permutation_importance is called on X_test and y_test so it measures what the model uses on unseen data.
- scoring="neg_log_loss" is used because test accuracy is already 1.000. Accuracy would barely move when a single feature is shuffled. Log loss still shows how much less confident the model becomes.
- n_repeats=20 shuffles each feature 20 times. result.importances_std gives the spread if you want error bars.
- Proline and flavanoids top the list. Shuffling proline raises the test log loss by about 0.16.

### 7.3 Best coding practices

- Compute it on held-out data. On training data an overfit model can show importance for pure noise.
- Choose a metric that is not already saturated. Prefer log loss or ROC AUC over accuracy when accuracy is near 1.
- Report the standard deviation with the mean and treat small or negative values as zero importance.
- Check correlations first and permute correlated groups together.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: sklearn.inspection.permutation_importance works with any fitted estimator or pipeline.
- ELI5: has a PermutationImportance wrapper but sees little maintenance now. Prefer scikit-learn for new work.
- SHAP and Alibi: offer permutation based explainers alongside other methods.
- rfpimp: a small library that supports permuting groups of correlated features together.

### 8.2 Frameworks

Deep learning workflows can use the same idea by wrapping the network in a predict function and shuffling one input column or one input channel at a time. Captum for PyTorch includes a FeaturePermutation attribution method.

### 8.3 Tools

Model cards and validation reports commonly include a bar chart of permutation importance with error bars. It is easy for non specialists to read.

### 8.4 When to use each

Use permutation importance for a global ranking of features for any model. Use the built-in importance of trees only as a quick first look. Use SHAP from the next lesson when you need to explain individual predictions or the direction of an effect.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Works with any model since it only needs predictions.
- Measured on test data so it reflects generalisation and not memorisation.
- Avoids the high cardinality bias of impurity based importance.
- Results are in the units of a metric that the team already understands.

### 9.2 Drawbacks

- Needs one prediction pass per feature per repeat which is slow for large models.
- Splits importance between correlated features and can make all of them look unimportant.
- Shuffling can create unrealistic rows such as a 400 square foot flat with 6 bedrooms.
- Gives a global ranking only. It does not say whether a feature pushes predictions up or down.

### 9.3 Trade-offs

More repeats and a larger test sample give stable numbers but cost more time. Permuting groups of features fixes the correlation problem but gives up feature level detail inside each group.

### 9.4 Common mistakes

- Computing it on training data instead of held-out data.
- Reading a low score as proof that a feature is useless when a correlated twin is still in the model.
- Using accuracy when it is already near 100 percent.
- Treating importance as causal effect. It only describes the model.

---

## 10. Best Practices

### 10.1 Industry standards

Compute permutation importance on held-out data with several repeats and report the mean with its standard deviation. Investigate any ID like or leaky feature that ranks highly.

### 10.2 Optimization techniques

Cluster features by Spearman correlation and keep one per cluster or permute each cluster as a unit. scikit-learn's user guide demonstrates this on the breast cancer dataset.

### 10.3 Performance recommendations

Pass n_jobs=-1 to use all CPU cores and set max_samples to permute on a random subset of rows when the test set is large.

---

## 11. Real Company Usage

### 11.1 Random forests (Breiman 2001)

Leo Breiman introduced the permutation idea in his 2001 random forest paper. He shuffled each variable in the out of bag samples and measured the rise in error. It remains the most cited reason the method exists.

### 11.2 Model class reliance

Fisher and Rudin and Dominici (2019) generalised the idea to any model in their paper on model class reliance. They used it to study how much recidivism prediction models rely on protected attributes such as race.

### 11.3 scikit-learn

scikit-learn added permutation_importance in version 0.22 in 2019. Its documentation explicitly warns about the bias of impurity importance and about correlated features using the same experiments shown in this lesson.

### 11.4 Production architecture

Production validation pipelines commonly compute permutation importance on the latest holdout set after each retrain. They store it with the model version and flag large changes in the ranking for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate permutation importance for a linear model and a random forest on the same dataset and compare it with the forest's built-in importance.

### 12.2 Step-by-step implementation

1. Load a dataset such as scikit-learn's breast cancer data and split it into train and test sets.
2. Train a scaled logistic regression and a random forest.
3. Add a random noise column and retrain both models.
4. Compute permutation importance on the test set for both models and the built-in importance for the forest.
5. Check where the noise column lands in each ranking and explain the difference.

### 12.3 Production-ready approach

A production-ready approach computes permutation importance on fresh holdout data after each retrain. It groups correlated features and stores the mean and standard deviation with the model version.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing importance on the training set. An overfit model then shows high importance for noise columns that it memorised. Another is shuffling a feature before the preprocessing step that depends on it. Always pass the whole pipeline so shuffling happens on raw inputs.

### 13.2 Debugging techniques

If results change between runs increase n_repeats and check the standard deviations. If every feature shows near zero importance check for correlated duplicates or a saturated metric.

### 13.3 Monitoring

Track the importance ranking across retraining cycles. A sudden jump for one feature often means a data change upstream such as a new default value filling a column.

### 13.4 Logging

Log the metric and n_repeats and the test set version with the importance table so the numbers can be reproduced later.

### 13.5 Security

Importance reports reveal what a model relies on. For fraud or credit models treat them as internal because they can help someone game the model.

### 13.6 Cost optimization

Cost grows with features times repeats times rows. Use max_samples and group features to keep runs cheap on large models.

---

## 14. Summary

### 14.1 Key takeaways

- Permutation importance is the drop in a model's score when one feature is shuffled.
- It works with any model because it only needs predictions.
- Compute it on held-out data to avoid the bias of training based importance.
- Correlated features share importance so permute them as a group.

### 14.2 Important points to remember

- Use held-out data and several repeats.
- Pick a metric that is not saturated.
- It describes the model and not the real world causes.

### 14.3 Quick revision

Permutation importance shuffles one feature at a time and measures how much the model's held-out score drops. It works for any model but correlated features can hide each other. The next lesson covers SHAP which explains individual predictions with a fair split of credit between features.

