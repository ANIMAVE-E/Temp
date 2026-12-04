# Filter Methods

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/filter-methods

The previous module covered handling datasets with unequal class sizes. This module shifts to a new but related challenge: choosing which features are actually worth keeping.

![All features ranked by a statistical score with no model needed top ranked ones kept](../images/filter-methods/1785841762619-738679498.png)

*This is exactly what filter methods do: they rank features using a statistical score independent of any specific model.*

---

## 1. Introduction

### 1.1 What is it?

Filter methods select features by evaluating each one individually using a statistical measure entirely independent of any specific model. You compute a score for every column such as its correlation with the target or a statistical test result. Then you keep the best scoring columns and drop the rest. No model is trained while the scores are calculated.

### 1.2 Why does it exist?

Not every feature helps a model. Irrelevant columns add noise and slow down training and can make a model overfit by learning chance patterns. Filter methods provide a fast simple first pass for identifying which features are genuinely worth keeping before you spend compute on anything heavier.

### 1.3 Why should you learn it?

Filter methods are the fastest simplest starting point for feature selection making them an essential first tool in this module. The next three lessons on Correlation and Chi-Square and ANOVA are all specific filter statistics so this lesson gives you the common frame they share.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hiring manager might do a first quick pass over resumes filtering out clearly unqualified candidates before spending real time on detailed interviews. Filter methods do something similar quickly filtering features before deeper more expensive evaluation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset has two hundred features many likely irrelevant. Filter methods quickly narrow this down to a smaller more promising set before any model training even begins.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a fast first pass like filter methods evaluating every possible feature combination using a full model would be far too slow and expensive.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Filter method | Selecting features using a statistical measure independent of any model |
| Univariate statistic | A measure calculated using one feature at a time |
| Feature ranking | Ordering features by how strongly they relate to the target |
| Variance threshold | A filter that drops columns which barely change and so carry no information |
| Mutual information | A score of how much knowing a feature reduces uncertainty about the target. It can catch non-linear links that correlation misses |

### 3.2 Fundamental principles

Filter methods never actually train a model. They rely purely on statistical relationships between each feature and the target. Some filters do not even need the target. A variance threshold simply removes columns that are constant or nearly constant. Because each column is judged alone a filter cannot tell when two kept columns say the same thing or when a column is only useful in combination with another.

![Filter methods checking each feature alone requiring no model training yet and being very fast even on many features](../images/filter-methods/1785743529246-30189588.png)

*This model independence is exactly why filter methods are the fastest feature selection approach covered in this module.*

### 3.3 Important components

- Variance threshold for removing constant or near constant columns before anything else.
- Correlation covered in the next lesson for numeric feature-target relationships.
- Chi-Square covered later in this module for categorical feature-target relationships. In scikit-learn chi2 needs non-negative values such as counts or one-hot columns.
- ANOVA also covered later for comparing a numeric feature across categorical groups. scikit-learn exposes it as f_classif.
- Mutual information through mutual_info_classif and mutual_info_regression for relationships that are not straight lines.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a statistical measure appropriate for your feature and target types.
> - Calculate that measure for every individual feature.
> - Rank features by how strongly they relate to the target.
> - Keep the top-ranked features and discard the rest.

### 4.2 Internal processing

![Correlation Chi-Square and ANOVA as common filter statistics](../images/filter-methods/1785743530608-562780900.png)

*These three statistics covered individually in the next three lessons are the most widely used filter method tools.*

### 4.3 Data flow

Each feature is compared individually against the target using a chosen statistic producing a ranked list that guides which features to keep. The selector learns which columns to keep from the training data only. That fixed list of columns is then applied to validation and test data and later to live data in production.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers fast model-free feature checks. The next lesson family covers slower more thorough checks that actually use the model being trained called wrapper methods.

![This lesson covering fast model-free feature checks with the next lesson covering slower checks using the actual model](../images/filter-methods/1785743531968-997677613.png)

*Filter methods offer speed. The wrapper methods covered later in this module trade some of that speed for potentially better accuracy.*

### 5.2 Component interaction

- Filter methods build directly on the correlation and distribution analysis covered in Module 3.
- They provide a fast first pass before the more expensive wrapper methods covered later in this module.
- Selected features flow directly into the algorithms covered starting in Module 10.

### 5.3 Scalability considerations

Filter methods scale extremely well since they evaluate each feature independently and never require training a full model. Scoring 5000 columns with f_classif takes well under a second on a laptop. Mutual information is slower because it estimates densities with nearest neighbours but it is still far cheaper than training a model for every subset of features.

### 5.4 Where it fits in production

Production pipelines commonly use filter methods as an early automated pruning step before more expensive feature selection or model training.

---

## 6. Examples

### 6.1 Beginner example

Drop a constant column with VarianceThreshold and then rank the remaining features by their absolute correlation with a churn target.

```python
import numpy as np
import pandas as pd
from sklearn.feature_selection import VarianceThreshold

rng = np.random.default_rng(0)
n = 500
data = pd.DataFrame({
    "monthly_spend": rng.normal(2000, 500, n),
    "support_calls": rng.poisson(2, n),
    "app_logins": rng.poisson(20, n),
    "country_code": np.full(n, 91),
    "random_id": rng.normal(0, 1, n),
})
data["churned"] = ((data["support_calls"] > 3) | (data["app_logins"] < 15)).astype(int)

X = data.drop(columns="churned")
y = data["churned"]

vt = VarianceThreshold(threshold=0.0)
vt.fit(X)
print("Dropped as constant:", X.columns[~vt.get_support()].tolist())

X = X.loc[:, vt.get_support()]
ranking = X.corrwith(y).abs().sort_values(ascending=False)
print(ranking.round(3))
```

country_code is dropped because every row has the value 91. The ranking puts support_calls first at 0.572 and app_logins second at 0.350. random_id scores 0.009 and monthly_spend 0.006 so both are good candidates to drop. Absolute values are used because a strong negative correlation is just as useful as a positive one.

### 6.2 Intermediate example

Apply different filter statistics to different feature types and see where a simple linear score fails.

```python
import numpy as np
from sklearn.feature_selection import f_classif, mutual_info_classif, chi2

rng = np.random.default_rng(1)
n = 2000
linear = rng.normal(0, 1, n)
curved = rng.normal(0, 1, n)
noise = rng.normal(0, 1, n)
city_tier = rng.integers(1, 4, n)

y = ((linear > 0.3) | (np.abs(curved) > 1.2) | (city_tier == 1)).astype(int)
X = np.column_stack([linear, curved, noise])
names = ["linear", "curved", "noise"]

f_scores, _ = f_classif(X, y)
mi_scores = mutual_info_classif(X, y, random_state=0)
for name, f, mi in zip(names, f_scores, mi_scores):
    print(f"{name:<7} F={f:7.1f}  MI={mi:.3f}")

tier_onehot = np.eye(3)[city_tier - 1]
chi_scores, p_values = chi2(tier_onehot, y)
for tier, score, p in zip([1, 2, 3], chi_scores, p_values):
    print(f"city_tier_{tier} chi2={score:6.1f} p={p:.3g}")
```

The linear feature gets a high F score of 432.1 and a mutual information of 0.192. The curved feature matters only when its absolute value is large so the F test sees no difference in means and scores it 0.0. Mutual information still gives it 0.097 while the pure noise column gets 0.000. For the categorical city_tier the one-hot columns get chi2 scores of 333.1 and 65.4 and 109.4 all with tiny p values so city tier is clearly related to the target.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Gene expression studies often have tens of thousands of features and only a few hundred patients. Researchers commonly start with a univariate filter such as a t-test or ANOVA per gene to cut the list down before trying slower wrapper methods. The same idea applies to text models built on large vocabularies where chi-square filters are used to keep the most useful words.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on scikit-learn's built in breast cancer dataset which has 30 numeric features. The filter sits inside a Pipeline so it is refitted on each cross-validation fold and never sees the validation rows.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.feature_selection import SelectKBest, f_classif
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score, train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

data = load_breast_cancer(as_frame=True)
X, y = data.data, data.target
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=0
)

for k in [5, 10, 30]:
    pipe = make_pipeline(
        StandardScaler(),
        SelectKBest(score_func=f_classif, k=k),
        LogisticRegression(max_iter=1000),
    )
    scores = cross_val_score(pipe, X_train, y_train, cv=5)
    print(f"k={k:2d} features  CV accuracy={scores.mean():.3f}")

final = make_pipeline(
    StandardScaler(),
    SelectKBest(score_func=f_classif, k=10),
    LogisticRegression(max_iter=1000),
)
final.fit(X_train, y_train)
kept = X.columns[final.named_steps["selectkbest"].get_support()]
print("Kept:", list(kept))
print(f"Test accuracy with 10 features: {final.score(X_test, y_test):.3f}")
```

Running this prints a CV accuracy of 0.948 with 5 features and 0.946 with 10 and 0.974 with all 30. The 10 kept columns are mean radius and mean perimeter and mean area and mean concavity and mean concave points and their worst versions. Test accuracy with 10 features is 0.951. Notice that radius and perimeter and area measure almost the same thing. A filter scores each column alone so it happily keeps all three. This is why the result here is a little worse than using every feature and why filters are a first pass rather than the final answer.

### 7.2 Code explanation

- SelectKBest automatically ranks features using the chosen statistical function and keeps the top k.
- f_classif applies a one way ANOVA F test which suits a categorical target with numeric features.
- StandardScaler is not needed for the F test but helps logistic regression converge.
- make_pipeline chains the steps so cross_val_score refits the selector inside every fold.
- named_steps["selectkbest"].get_support() returns a True or False mask showing exactly which features were kept.

### 7.3 Best coding practices

- Choose a filter statistic that matches the actual types of your features and target.
- Fit the filter selection only on training data following the same rule as scalers and encoders.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing VarianceThreshold and SelectKBest and SelectPercentile with scoring functions such as f_classif and f_regression and chi2 and mutual_info_classif and mutual_info_regression.
- pandas for manually calculating and ranking correlation-based statistics with corr and corrwith.
- SciPy for the underlying statistical tests such as pearsonr and chi2_contingency and f_oneway.

### 8.2 Frameworks

scikit-learn Pipelines can bundle filter-based feature selection together with a model keeping the whole process consistent.

### 8.3 Tools

A simple bar chart of feature scores in matplotlib or seaborn helps you see where scores drop sharply. That elbow is often a better cutoff than an arbitrary k. A correlation heatmap from Module 3 helps you spot redundant features that a filter would keep together.

### 8.4 When to use each

Use filter methods as a fast first pass especially with a very large number of features. The next lesson covers Correlation a specific filter method statistic for numeric features.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely fast since no model training is required.
- Scales easily to datasets with a very large number of features.

### 9.2 Drawbacks

- Evaluates each feature independently missing useful feature combinations. Two features can be useless alone and very useful together.
- Keeps redundant features because it never compares features with each other.
- Does not account for how a specific chosen algorithm actually uses the features together.
- Choosing k or the score cutoff is still a judgement call that should be checked with cross-validation.

### 9.3 Trade-offs

Filter methods are fast and simple. But they trade away the ability to detect useful interactions between features that wrapper methods can capture.

### 9.4 Common mistakes

- Using a filter statistic that does not match the actual feature or target type.
- Running the filter on the full dataset before splitting which leaks information from the test rows.
- Passing negative values to chi2 which raises an error.
- Assuming filter method rankings alone guarantee the best possible final feature set.

---

## 10. Best Practices

### 10.1 Industry standards

Use filter methods as an early fast pruning step before applying more expensive selection techniques.

### 10.2 Optimization techniques

Combine filter methods with a wrapper or embedded method covered later in this module for a more thorough final selection.

### 10.3 Performance recommendations

Choose the specific filter statistic based on whether your features and target are numeric or categorical.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn's feature_selection module ships VarianceThreshold and SelectKBest and SelectPercentile and GenericUnivariateSelect. Its documentation also has a worked example of univariate selection on noisy data which is a good next read after this lesson.

### 11.2 Genomics research

Gene expression and genome wide association studies routinely test each gene or variant one at a time against the outcome before any multivariate model. This is a filter method at a scale of tens of thousands to millions of features.

### 11.3 Text classification

Chi-square and mutual information filters on word counts are a standard step in classic text classifiers such as spam filters built on bag of words features. scikit-learn's text classification examples use SelectKBest with chi2 in exactly this way.

### 11.4 Production architecture

Production pipelines commonly run a fast filter-based pruning step automatically before any more expensive feature selection or model training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply a filter method to a real dataset with many features and select the top-ranked ones.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric features and a target.
2. Apply SelectKBest with an appropriate scoring function.
3. Inspect the resulting feature rankings.
4. Discuss whether the top-ranked features make intuitive sense.

### 12.3 Production-ready approach

A production-ready approach documents the chosen filter statistic and cutoff clearly applying the same selected feature set consistently to new data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying a numeric-only filter statistic to categorical features without proper encoding first. A worse bug is selecting features on the full dataset and then cross-validating. The code below uses 5000 columns of pure random noise and random labels so no real signal exists. Selecting before cross-validation still reports a convincing score.

```python
import numpy as np
from sklearn.feature_selection import SelectKBest, f_classif
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline

rng = np.random.default_rng(0)
X = rng.normal(0, 1, (200, 5000))
y = rng.integers(0, 2, 200)

selector = SelectKBest(f_classif, k=20)
X_leaky = selector.fit_transform(X, y)
leaky = cross_val_score(LogisticRegression(max_iter=1000), X_leaky, y, cv=5)
print(f"Selection before CV (leaky): {leaky.mean():.2f}")

pipe = make_pipeline(SelectKBest(f_classif, k=20), LogisticRegression(max_iter=1000))
honest = cross_val_score(pipe, X, y, cv=5)
print(f"Selection inside pipeline:   {honest.mean():.2f}")
```

The leaky version reports 0.79 accuracy on pure noise. The pipeline version reports 0.51 which is what a coin flip should give. The selector saw the validation labels in the leaky version and picked the 20 noise columns that happened to match them.

### 13.2 Debugging techniques

If filter rankings look strange check that the chosen statistic actually matches the types of the features involved. Look for inf or NaN scores which usually mean a constant column or a column that perfectly separates the classes in a tiny sample. Run VarianceThreshold first and make sure you have enough rows.

### 13.3 Monitoring

Periodically re-run filter-based feature selection as new data arrives since feature relevance can shift over time.

### 13.4 Logging

Log the exact filter statistic and selected feature set used for each model version.

### 13.5 Security

Feature rankings can reveal sensitive information. A report showing that a column like pin code or gender strongly predicts a credit decision is a fairness and compliance warning. Review ranked features for sensitive attributes and proxies before they reach a production model.

### 13.6 Cost optimization

Filter methods reduce the number of features early lowering both training and prediction compute costs downstream.

---

## 14. Summary

### 14.1 Key takeaways

- Filter methods select features using a statistical measure independent of any model.
- They are extremely fast and scale well to many features.
- They evaluate each feature independently missing useful combinations.

### 14.2 Important points to remember

- Choose a filter statistic that matches your feature and target types.
- Use filter methods as a fast first pass before more expensive techniques.
- Combine with wrapper or embedded methods for a more thorough final selection.

### 14.3 Quick revision

Filter methods select features using fast model-independent statistics making them an ideal first pass for feature selection. The next lesson covers Correlation a specific filter method statistic for numeric features.

