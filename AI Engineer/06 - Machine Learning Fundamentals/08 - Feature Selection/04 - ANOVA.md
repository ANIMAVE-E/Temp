# ANOVA

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/anova

The previous lesson covered Chi-Square for comparing two categorical variables. This lesson covers ANOVA which compares a numeric feature across the groups of a categorical target.

![A numerical feature tested against a categorical target using ANOVA](../images/anova/1785841767471-825544326.png)

*This is exactly what ANOVA checks for feature selection: whether a numerical feature's values genuinely differ across target groups.*

---

## 1. Introduction

### 1.1 What is it?

ANOVA short for Analysis of Variance tests whether the average value of a numeric feature differs across the classes of a target. In feature selection a feature whose average is very different for churners and non churners is a useful feature.

### 1.2 Why does it exist?

Correlation handles numeric against numeric and Chi-Square handles categorical against categorical. ANOVA fills the remaining common case: a numeric feature against a categorical target. That is the most frequent case in classification problems.

### 1.3 Why should you learn it?

scikit-learn's default scoring function for SelectKBest is f_classif which is exactly the ANOVA F-test. So every time you call SelectKBest without choosing a score you are running ANOVA. Knowing what it measures and when it misleads is essential.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Comparing the average height of players across different sports teams can reveal whether height genuinely relates to which sport someone plays. ANOVA applies this exact same kind of group comparison to any numeric feature.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to know if average spending genuinely differs across different customer segments. ANOVA provides a clear statistically grounded answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without ANOVA teams would lack a straightforward statistically sound way to check whether a numeric feature genuinely varies across a categorical target's groups.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ANOVA | Analysis of Variance comparing the mean of a numeric feature across groups |
| Between-group variance | How far the group means are from the overall mean. Computed as SS_between / (k - 1) for k groups |
| Within-group variance | How much values vary inside each group. Computed as SS_within / (n - k) for n rows |
| F-statistic | Between-group variance divided by within-group variance. Large F means the groups are well separated |
| p-value | The chance of an F this large if all group means were really equal |
| f_classif | scikit-learn's function that runs a one-way ANOVA F-test for every feature against a class target |

### 3.2 Fundamental principles

ANOVA compares how much the group means differ from each other against how much individual values naturally vary inside each group. If groups differ a lot and values inside each group are tight then F is large and the feature separates the classes well.

Think of two coaching batches with average marks 62 and 70. If marks inside each batch range from 60 to 64 and from 68 to 72 the batches are clearly different. If marks inside each batch range from 20 to 100 the gap of 8 marks could easily be chance. ANOVA puts a number on exactly this intuition.

![Group A average spending and group B average spending being compared with a big difference meaning a real relationship](../images/anova/1785743761700-839543867.png)

*This straightforward group comparison is exactly what the ANOVA test formalizes into a single rankable statistic.*

### 3.3 Important components

- The group averages calculated for each category of the target.
- Between-group and within-group variance the two quantities ANOVA compares.
- The resulting F-statistic and p-value used to judge significance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Group the numeric feature by the categorical target.
> - Calculate the average value within each group.
> - Compare the variance between group averages against the variance within each group.
> - Use the resulting F-statistic and p-value to judge whether the difference is meaningful.

### 4.2 Internal processing

![Variation within each group and variation between different groups with ANOVA comparing these two](../images/anova/1785743763253-643173804.png)

*This comparison between within-group and between-group variance is the mathematical heart of the ANOVA test.*

ANOVA makes three assumptions. The rows are independent. Values in each group are roughly normally distributed. The groups have similar spread. With large groups the normality assumption matters less but very unequal spreads or heavy outliers can still mislead it. Levene's test checks equal spread and the Kruskal-Wallis test is a rank based fallback when the assumptions fail.

### 4.3 Data flow

Numeric feature values are grouped by target category and their variance patterns are compared to produce a single rankable ANOVA score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This closes the filter methods covered so far in this module. The module now moves into the second family of feature selection techniques: wrapper methods that actually use the model being trained.

![This module part 1 covering fast model-free filter checks with this module part 2 covering slower checks using the actual model](../images/anova/1785743764695-902682851.png)

*Having covered every common filter method combination this module now shifts into the wrapper method family.*

### 5.2 Component interaction

- ANOVA completes the filter toolkit started with correlation and Chi-Square earlier in this module.
- It is used with the classification targets you will model in Module 11. For a numeric target scikit-learn offers f_regression instead which is a correlation based F-test.
- Wrapper methods starting in the next lesson offer a slower model-aware alternative to all the filter methods covered so far.

### 5.3 Scalability considerations

f_classif scores every feature in one vectorised pass. Scoring thousands of numeric features takes well under a second so ANOVA is a common first cut on wide datasets such as gene expression data.

### 5.4 Where it fits in production

Production pipelines apply a fixed validated numeric feature set chosen through ANOVA testing consistently to every new incoming record.

---

## 6. Examples

### 6.1 Beginner example

Check whether income differs across three education groups. The code computes F by hand and then with SciPy to show they match.

```python
import numpy as np
import pandas as pd
from scipy.stats import f_oneway

data = pd.DataFrame({
    "education": ["school"] * 4 + ["graduate"] * 4 + ["postgraduate"] * 4,
    "income_lakh": [3.0, 3.5, 4.0, 3.5, 5.0, 6.0, 5.5, 6.5, 7.5, 9.0, 8.0, 8.5],
})

groups = [g["income_lakh"].to_numpy() for _, g in data.groupby("education", sort=False)]
print(data.groupby("education", sort=False)["income_lakh"].mean())

grand_mean = data["income_lakh"].mean()
k, n = len(groups), len(data)
ss_between = sum(len(g) * (g.mean() - grand_mean) ** 2 for g in groups)
ss_within = sum(((g - g.mean()) ** 2).sum() for g in groups)
f_manual = (ss_between / (k - 1)) / (ss_within / (n - k))
print(f"Manual F = {f_manual:.2f}")

result = f_oneway(*groups)
print(f"SciPy F = {result.statistic:.2f}, p-value = {result.pvalue:.6f}")
```

Output:

```text
education
school          3.50
graduate        5.75
postgraduate    8.25
Name: income_lakh, dtype: float64
Manual F = 67.75
SciPy F = 67.75, p-value = 0.000004
```

The group means rise from 3.5 to 8.25 lakh while values inside each group vary by only about one lakh. So the between-group variance is about 68 times the within-group variance and the p-value is tiny.

### 6.2 Intermediate example

Rank the four features of the Iris dataset (bundled with scikit-learn) against its three class target.

```python
import pandas as pd
from sklearn.datasets import load_iris
from sklearn.feature_selection import SelectKBest, f_classif

iris = load_iris(as_frame=True)
X, y = iris.data, iris.target

selector = SelectKBest(f_classif, k=2).fit(X, y)
ranking = pd.DataFrame({"F": selector.scores_, "p_value": selector.pvalues_}, index=X.columns)
print(ranking.sort_values("F", ascending=False).round(2))
print("Kept:", X.columns[selector.get_support()].tolist())
```

Output:

```text
                         F  p_value
petal length (cm)  1180.16      0.0
petal width (cm)    960.01      0.0
sepal length (cm)   119.26      0.0
sepal width (cm)     49.16      0.0
Kept: ['petal length (cm)', 'petal width (cm)']
```

Petal length and petal width have F values around 1,000 because the three species have very different petal sizes. Sepal width is the weakest. All p-values round to 0 here so the F value is what separates them. SelectKBest with k=2 keeps the two petal features.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Gene expression studies measure thousands of genes for a few hundred patients. Researchers commonly run ANOVA per gene across disease subtypes and keep only the genes with the strongest group differences before training a classifier. Because thousands of tests are run they adjust p-values for multiple testing.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the smallest version using scikit-learn on a spending feature with two customer segments.

```python
import pandas as pd
from sklearn.feature_selection import f_classif

data = pd.DataFrame({
    "spending": [200, 220, 800, 850, 210, 830],
    "segment": [0, 0, 1, 1, 0, 1]
})

X = data[["spending"]]
y = data["segment"]

f_scores, p_values = f_classif(X, y)
print(f"F-score: {f_scores[0]:.1f}")
print(f"P-value: {p_values[0]:.2e}")
```

Output:

```text
F-score: 1555.7
P-value: 2.47e-06
```

Segment 0 spends around 210 and segment 1 around 830 with very little spread inside each group so F is huge. With only six rows treat this as a demonstration and not evidence.

### 7.2 Code explanation

- f_classif returns one F-score and one p-value per feature column.
- A high F with a low p-value means the feature's mean differs clearly across target classes.
- It only looks at means. Two classes with the same mean but very different spread get F close to 0.

### 7.3 Best coding practices

- Use f_classif for numeric features against a class target and f_regression for a numeric target.
- Compute scores on the training split only.
- Compare features by F and use p-values mainly to reject clearly useless ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing the f_classif scoring function for feature selection.
- SciPy providing a more general-purpose ANOVA test implementation.

### 8.2 Frameworks

SelectKBest uses f_classif as its default score_func. Put SelectKBest inside a Pipeline with the model so the selection is refit inside every cross-validation fold.

### 8.3 Tools

Box plots or violin plots of the feature per class (seaborn boxplot) show group differences and spreads at a glance before you trust the F-score.

### 8.4 When to use each

Use f_classif for numeric features with a categorical target. Use chi2 for categorical features and correlation or f_regression for a numeric target. The next lesson covers Wrapper Methods which judge features by actually training a model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A well-established statistically grounded method for numeric-categorical relationships.
- Fast and easy to apply across many numeric features at once.

### 9.2 Drawbacks

- Assumes roughly normal values with similar spread in each group which is not always true.
- Only compares means. It misses classes that differ in spread or shape but share the same mean.
- Tests each feature alone so it misses features that only help in combination.
- Outliers can inflate or hide an F-score.

The code below checks the assumptions on skewed income like data.

```python
import numpy as np
from scipy.stats import f_oneway, kruskal, levene

rng = np.random.default_rng(5)
group_a = rng.lognormal(mean=6.0, sigma=0.4, size=200)
group_b = rng.lognormal(mean=6.0, sigma=1.2, size=200)
group_c = rng.lognormal(mean=6.1, sigma=0.4, size=200)

print(f"Levene p-value (equal spread?): {levene(group_a, group_b, group_c).pvalue:.4f}")
print(f"ANOVA p-value: {f_oneway(group_a, group_b, group_c).pvalue:.4f}")
print(f"Kruskal-Wallis p-value: {kruskal(group_a, group_b, group_c).pvalue:.4f}")
```

Output:

```text
Levene p-value (equal spread?): 0.0000
ANOVA p-value: 0.0000
Kruskal-Wallis p-value: 0.0054
```

Levene's p-value of 0.0000 says the group spreads are clearly unequal so the ANOVA assumption is broken. Group B's long right tail drives much of the ANOVA result. Kruskal-Wallis compares ranks instead of means and gives a more modest p = 0.0054. On skewed data like this a log transform before ANOVA or a rank based test is safer.

### 9.3 Trade-offs

ANOVA is fast and statistically grounded for numeric against categorical relationships. But it only sees differences in means and trusts its assumptions so check plots for skew and outliers before acting on it.

### 9.4 Common mistakes

- Using f_classif with a numeric target. Each distinct target value becomes its own class and the result is meaningless. Use f_regression instead.
- Running ANOVA on heavily skewed features without a log transform or a rank based check.
- Ignoring the p-value and relying solely on the raw F-score.

---

## 10. Best Practices

### 10.1 Industry standards

Use ANOVA for numeric features against a categorical target. For a numeric target use f_regression or correlation.

### 10.2 Optimization techniques

Look at the F-score and p-value together and plot the top and bottom features per class to confirm the ranking makes sense.

### 10.3 Performance recommendations

Combine ANOVA with correlation and Chi-Square to cover every common feature-target type combination thoroughly.

---

## 11. Real Company Usage

### 11.1 scikit-learn default

f_classif is the default score_func of SelectKBest and SelectPercentile in scikit-learn. It is the most used ANOVA implementation in machine learning code.

### 11.2 SciPy and statsmodels

scipy.stats.f_oneway runs a one-way ANOVA and statsmodels provides full ANOVA tables for designed experiments.

### 11.3 Genomics

Bioinformatics pipelines routinely filter genes with ANOVA or similar tests across disease groups before classification.

### 11.4 Clinical research

ANOVA is a standard test in medical papers for comparing a measurement such as blood pressure across three or more treatment groups.

### 11.5 Manufacturing quality

Quality engineers use ANOVA to check whether machine or shift or supplier changes the mean of a measured part dimension.

### 11.6 Experiments with many variants

When a product team tests three or more versions of a page on a numeric metric such as time spent ANOVA is the classic first test before pairwise comparisons.

### 11.7 Production architecture

Production pipelines run ANOVA-based checks automatically before finalizing a numeric feature set for a classification model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply ANOVA feature selection to numeric features in a real dataset with a categorical target.

### 12.2 Step-by-step implementation

1. Load a dataset with numeric features and a categorical target such as the breast cancer dataset in scikit-learn.
2. Apply f_classif on the training split and sort features by F.
3. Plot the top three and bottom three features per class with box plots.
4. Check skewed features with Levene and Kruskal-Wallis and compare the ranking after a log transform.

### 12.3 Production-ready approach

A production-ready approach documents the exact ANOVA thresholds used and applies the resulting feature set consistently to new data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing a numeric target to f_classif. It runs without error but treats every distinct value as its own class.

### 13.2 Debugging techniques

If ANOVA results look strange confirm the target is categorical with a few classes and look at box plots for outliers or very unequal spreads.

### 13.3 Monitoring

Periodically re-check ANOVA relationships as new data arrives since group differences can shift over time.

### 13.4 Logging

Log the exact ANOVA scores and thresholds used for each model version.

### 13.5 Security

A numeric feature such as an area level income index can act as a proxy for a protected group. If such a feature scores very high against the target review it for fairness before using it in decisions about people.

### 13.6 Cost optimization

ANOVA testing is computationally cheap adding negligible cost to a feature selection pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- ANOVA tests whether a numeric feature's mean differs across categorical target groups.
- F is between-group variance divided by within-group variance.
- f_classif is scikit-learn's ANOVA score and the default for SelectKBest.

### 14.2 Important points to remember

- Use f_classif for a class target and f_regression for a numeric target.
- Check skew and spread because ANOVA assumes normal groups with equal variance.
- Combine with correlation and Chi-Square to cover every feature and target type.

### 14.3 Quick revision

ANOVA tests whether a numeric feature genuinely differs across categorical target groups completing the filter method toolkit. The next lesson covers Wrapper Methods a more thorough model-aware family of feature selection techniques.

