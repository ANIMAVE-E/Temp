# Stratified K-Fold

*AI Engineer › Machine Learning Fundamentals › Cross Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/stratified-k-fold

The previous lesson covered k-fold cross validation where folds are created without regard to class balance. Stratified K-Fold fixes this by ensuring every fold has the same class distribution as the full dataset.

![Data split into K folds that each keep the same class proportions for fairer evaluation on imbalanced classes](../images/stratified-k-fold/1785842340166-827173910.png)

*This is exactly what stratified k-fold does: it keeps class proportions consistent across every fold.*

---

## 1. Introduction

### 1.1 What is it?

Stratified K-Fold is a version of k-fold cross validation that keeps the proportion of each class in every fold close to the proportion in the full dataset. If 10 percent of your rows are positive then each fold also gets about 10 percent positive rows.

The word stratified comes from survey sampling. A stratum is a subgroup such as one class label. Stratified sampling draws from each subgroup separately so that every subgroup is fairly represented in the sample.

### 1.2 Why does it exist?

Plain k-fold splits rows by position or by a random shuffle. It never looks at the label. On a balanced dataset this is fine. On an imbalanced dataset one fold can end up with far fewer rare cases than another and its score then measures luck more than model quality. Stratified k-fold exists to remove that luck from the split.

### 1.3 Why should you learn it?

Stratified k-fold is the standard choice for classification problems and it is already the default inside scikit-learn. When you pass cv=5 to cross_val_score or GridSearchCV with a classifier and a binary or multiclass target scikit-learn quietly uses StratifiedKFold. Knowing this helps you read results correctly and tells you when you must build the splitter yourself.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If a rare disease affects only 5 percent of patients a plain random split might accidentally put most of those rare cases into just one or two folds. Stratified k-fold guarantees every fold gets a fair proportional share.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fraud detection team validating their model wants every fold to contain a realistic proportion of fraud cases so no single fold accidentally has zero fraud examples. Stratified k-fold guarantees this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without stratified k-fold cross validation on imbalanced data could produce wildly inconsistent fold scores some based on folds with very few or even zero positive examples.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Class proportion | The relative frequency of each class in the dataset |
| Stratification | The process of preserving class proportions across every fold |
| Imbalanced data | A dataset where one class is much rarer than another |

### 3.2 Fundamental principles

Stratified k-fold looks at the overall class distribution first. It then builds each test fold so that its class counts match that distribution as closely as whole numbers allow. With 20 positive rows and 5 folds every test fold gets exactly 4 positive rows.

![Looking at overall class ratio matching that same ratio in every fold and every fold representing the data fairly](../images/stratified-k-fold/1785751850403-292785433.png)

*This matching process is the entire difference between stratified and plain k-fold cross validation.*

### 3.3 Important components

- The overall class ratio calculated from the full dataset before splitting.
- The stratification process ensuring each fold matches that ratio.
- The resulting folds each a fair proportional representation of the whole dataset.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the overall proportion of each class in the dataset.
> - Construct each fold to match that same proportion as closely as possible.
> - Rotate through the folds just like standard k-fold cross validation.
> - Average the resulting scores into a final estimate.

### 4.2 Internal processing

Internally scikit-learn groups row indices by class label. It then shares out each class across the K folds in turn so every fold receives its fair slice of every class. If shuffle=True the rows inside each class are shuffled first using random_state. Each test fold is then one of these balanced slices and the training set is everything else.

A class needs at least K members for this to work. If a class has fewer rows than n_splits scikit-learn warns that the least populated class in y has fewer members than n_splits and some folds will miss that class completely.

### 4.3 Data flow

The dataset is grouped by class label then each group is evenly divided across the K folds ensuring every fold reflects the original class balance.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If a rare positive class makes up only 5 percent of the data plain k-fold might accidentally place most or all of those cases into just one fold leaving other folds with no positives at all. Stratified k-fold specifically prevents this.

![A rare positive class being only 5 percent plain k-fold possibly putting all of them in one fold and some folds having no positives at all](../images/stratified-k-fold/1785751848878-412277695.png)

*This exact risk is what stratified k-fold is specifically designed to eliminate.*

### 5.2 Component interaction

- Stratified k-fold directly improves on plain k-fold cross validation covered in the previous lesson.
- It pairs with the imbalanced data techniques from Module 7 such as SMOTE and class weighting. Resampling must happen inside each training fold only and never before the split.
- Leave-one-out covered next takes the opposite extreme and uses the maximum possible number of folds.

### 5.3 Scalability considerations

Stratified k-fold costs the same as plain k-fold. The model is still trained K times and the only extra work is grouping row indices by label which is instant even for millions of rows.

### 5.4 Where it fits in production

Stratified k-fold is the default recommended validation technique for classification problems in most production machine learning pipelines.

---

## 6. Examples

### 6.1 Beginner example

Take 100 rows where only 10 are positive. Split them into 5 folds both ways and count the positives that land in each test fold.

```python
import numpy as np
from sklearn.model_selection import KFold, StratifiedKFold

y = np.array([1] * 10 + [0] * 90)
X = np.zeros((100, 1))

plain = KFold(n_splits=5, shuffle=True, random_state=7)
strat = StratifiedKFold(n_splits=5, shuffle=True, random_state=7)

print("KFold positives per fold:          ", [int(y[test].sum()) for _, test in plain.split(X, y)])
print("StratifiedKFold positives per fold:", [int(y[test].sum()) for _, test in strat.split(X, y)])
```

```text
KFold positives per fold:           [0, 2, 2, 3, 3]
StratifiedKFold positives per fold: [2, 2, 2, 2, 2]
```

Plain KFold produced a fold with zero positive rows. Recall or F1 on that fold cannot be measured at all. StratifiedKFold gives every fold exactly 2 positives which mirrors the 10 percent rate in the full data.

### 6.2 Intermediate example

Now train a real model and repeat the split with 30 different shuffles. The code counts how often a test fold ends up with 0 or 1 positive rows and how much the recall score jumps between folds.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import make_scorer, recall_score
from sklearn.model_selection import KFold, StratifiedKFold, cross_val_score

X, y = make_classification(n_samples=400, weights=[0.95], flip_y=0, class_sep=1.5, random_state=0)
print("Positive cases:", int(y.sum()), "of", len(y))

model = LogisticRegression(max_iter=1000)
recall = make_scorer(recall_score, zero_division=0)

for name, splitter in [("KFold", KFold), ("StratifiedKFold", StratifiedKFold)]:
    spreads, bad_runs = [], 0
    for seed in range(30):
        cv = splitter(n_splits=5, shuffle=True, random_state=seed)
        if min(int(y[test].sum()) for _, test in cv.split(X, y)) <= 1:
            bad_runs += 1
        spreads.append(cross_val_score(model, X, y, cv=cv, scoring=recall).std())
    print(f"{name:16} runs with a fold holding 0 or 1 positives: {bad_runs:2d} of 30   average recall spread: {np.mean(spreads):.3f}")
```

```text
Positive cases: 20 of 400
KFold            runs with a fold holding 0 or 1 positives:  6 of 30   average recall spread: 0.289
StratifiedKFold  runs with a fold holding 0 or 1 positives:  0 of 30   average recall spread: 0.249
```

In 6 of the 30 shuffles plain KFold created a fold with almost no positive rows. Stratification never did and the fold scores are also less spread out. The spread does not disappear because 4 positives per fold is still a small number. That is a property of the data and not of the splitter.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The public credit card fraud dataset from ULB on Kaggle has 492 frauds among 284,807 transactions which is about 0.17 percent. With 5 stratified folds each test fold gets about 98 frauds. With plain KFold the count in each fold depends on where the fraud rows happen to fall and can drift well away from 98. This is why fraud and medical diagnosis teams default to stratified splits.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of stratified k-fold cross validation using scikit-learn. It first prints how many fraud rows each test fold received and then scores the model.

```python
import pandas as pd
from sklearn.model_selection import StratifiedKFold, cross_val_score
from sklearn.linear_model import LogisticRegression

data = pd.DataFrame({
    "transaction_amount": [10, 20, 15, 5000, 12, 18, 4800, 22, 4600, 30, 25, 4700],
    "is_fraud":            [0,  0,  0,  1,    0,  0,  1,    0,  1,    0,  0,  1]
})

X = data[["transaction_amount"]]
y = data["is_fraud"]

model = LogisticRegression()
skfold = StratifiedKFold(n_splits=4, shuffle=True, random_state=42)

for fold, (train_idx, test_idx) in enumerate(skfold.split(X, y), start=1):
    print(f"Fold {fold}: test rows {len(test_idx)} fraud cases in test {int(y.iloc[test_idx].sum())}")

scores = cross_val_score(model, X, y, cv=skfold, scoring="f1")

print("Fold F1 scores:", scores)
print("Average F1:", scores.mean())
```

```text
Fold 1: test rows 3 fraud cases in test 1
Fold 2: test rows 3 fraud cases in test 1
Fold 3: test rows 3 fraud cases in test 1
Fold 4: test rows 3 fraud cases in test 1
Fold F1 scores: [1. 1. 1. 1.]
Average F1: 1.0
```

### 7.2 Code explanation

- StratifiedKFold(n_splits=4) shares the 4 fraud rows across 4 folds so each test fold holds exactly 1 fraud case and 2 normal cases.
- split(X, y) needs y because the splitter must see the labels to stratify. Plain KFold ignores y.
- shuffle=True with random_state=42 shuffles rows within each class first so the split is random but repeatable.
- F1 is a better metric than accuracy here because a model that always says not fraud would still get 75 percent accuracy.
- Every fold scores 1.0 only because this toy data is perfectly separable. Fraud amounts are all above 4,000 and normal amounts are all below 50. Real data will give lower and more varied scores.

### 7.3 Best coding practices

- Default to stratified k-fold for classification problems especially with any degree of class imbalance.
- Put scaling and resampling steps inside a Pipeline so they are fitted on each training fold only.
- If rows belong to groups such as several transactions from one customer use StratifiedGroupKFold so one customer never appears in both train and test.
- For regression you can still stratify by binning the target with pd.qcut and passing the bins as y to the splitter.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing StratifiedKFold along with RepeatedStratifiedKFold StratifiedShuffleSplit and StratifiedGroupKFold.
- imbalanced-learn whose Pipeline applies samplers like SMOTE only inside each training fold.
- iterative-stratification which offers MultilabelStratifiedKFold for problems where one row can have several labels.

### 8.2 Frameworks

scikit-learn search tools such as GridSearchCV and RandomizedSearchCV accept any splitter object through the cv argument. XGBoost and LightGBM also accept a stratified option in their own cv helper functions.

### 8.3 Tools

Notebooks and competition code commonly build a fold column once with StratifiedKFold and save it to disk. Every experiment then reuses the same folds so scores from different models are directly comparable.

### 8.4 When to use each

Use stratified k-fold for classification problems especially imbalanced ones. Use plain k-fold for regression problems where there is no class label to stratify by.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Guarantees every fold fairly represents the overall class distribution.
- Produces more stable reliable fold scores on imbalanced data.

### 9.2 Drawbacks

- Needs a label to stratify on so it does not apply directly to regression unless you bin the target.
- Each class must have at least as many rows as n_splits.
- Plain StratifiedKFold does not handle multilabel targets or grouped rows. You need StratifiedGroupKFold or a multilabel splitter for those.

### 9.3 Trade-offs

Stratified k-fold gives more reliable folds for classification at no extra cost. The trade-off is that it only balances the label. It does nothing about groups or time order so leakage from those sources still needs its own splitter.

### 9.4 Common mistakes

- Using plain KFold with shuffle=False on data sorted by label so whole folds contain only one class.
- Applying SMOTE or oversampling to the full dataset before splitting which leaks copies of test rows into training.
- Forgetting to pass y to split() when calling the splitter manually.

---

## 10. Best Practices

### 10.1 Industry standards

Default to stratified k-fold for any classification problem unless there is a specific reason not to.

### 10.2 Optimization techniques

Combine stratified k-fold with the imbalanced data techniques from Module 7 by placing them inside an imbalanced-learn Pipeline. For small datasets use RepeatedStratifiedKFold to average over several different shuffles and get a steadier estimate.

### 10.3 Performance recommendations

Check the class distribution within each fold manually at least once to confirm stratification is working as expected.

---

## 11. Real Company Usage

### 11.1 scikit-learn default

scikit-learn documents that cross_val_score and its search tools use StratifiedKFold when cv is an integer and the estimator is a classifier with a binary or multiclass target. Most people therefore use stratified folds without writing the class name at all.

### 11.2 Credit card fraud benchmark

The widely used ULB credit card fraud dataset has fraud in only about 0.17 percent of rows. Public notebooks on this dataset routinely use stratified splits because a plain split can leave a fold with very few frauds.

### 11.3 StratifiedGroupKFold

scikit-learn added StratifiedGroupKFold in version 1.0. It keeps class balance while making sure all rows from one group such as one patient stay in the same fold. Medical imaging work needs this because one patient often contributes many images.

### 11.4 Multilabel data

When each row can carry several labels such as tags on a support ticket simple stratification does not work. The iterative stratification method by Sechidis and colleagues from 2011 handles this and is available in the iterative-stratification and scikit-multilearn packages.

### 11.5 Kaggle competitions

Kaggle classification competitions commonly publish starter notebooks that create a fold column with StratifiedKFold. Teams then check that their local cross validation score tracks the public leaderboard before trusting it.

### 11.6 Regression by binning

For a skewed regression target such as house prices practitioners often cut the target into quantile bins with pd.qcut and stratify on those bins. Each fold then gets a fair mix of cheap and expensive houses.

### 11.7 Production architecture

Production classification pipelines commonly default to stratified k-fold as the standard validation step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare plain k-fold and stratified k-fold on an imbalanced classification dataset to see the difference in fold score stability.

### 12.2 Step-by-step implementation

1. Load an imbalanced classification dataset.
2. Run plain k-fold cross validation and record the fold scores.
3. Run stratified k-fold cross validation and record the fold scores.
4. Compare the stability and reliability of both sets of results.

### 12.3 Production-ready approach

A production-ready approach always uses stratified k-fold for classification problems reserving plain k-fold for regression tasks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is calling KFold(n_splits=5) without shuffle on a dataset that was saved sorted by label. The first folds then contain only one class. Another is building folds on the oversampled dataset instead of the original one.

### 13.2 Debugging techniques

If fold scores vary wildly print np.bincount(y[test_idx]) for every fold. If the counts differ a lot stratification was not applied. If a class count is zero that class has fewer rows than n_splits.

### 13.3 Monitoring

Track class distribution within folds during any automated retraining pipeline to confirm stratification remains correct as new data arrives.

### 13.4 Logging

Log the class distribution of each fold alongside its score making it easy to verify stratification worked as intended.

### 13.5 Security

Stratification itself has no security risk. Fold files saved to disk may contain row ids from sensitive data so store them with the same access controls as the data.

### 13.6 Cost optimization

Stratified k-fold adds negligible extra cost compared to plain k-fold cross validation.

---

## 14. Summary

### 14.1 Key takeaways

- Stratified k-fold ensures every fold matches the overall class distribution.
- It is especially important for imbalanced classification problems.
- It only applies to classification tasks with a class label to stratify by.

### 14.2 Important points to remember

- Default to stratified k-fold for classification problems.
- Use plain k-fold for regression tasks instead.
- Always verify class balance within folds for critical imbalanced problems.

### 14.3 Quick revision

Stratified k-fold makes every fold mirror the overall class distribution so cross validation stays reliable on imbalanced data. It is the default for classifiers in scikit-learn. The next lesson covers leave-one-out which takes cross validation to its extreme by using one fold per row.

