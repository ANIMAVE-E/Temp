# Correlation

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/correlation

The previous lesson introduced filter methods in general. This lesson covers the most common filter for numeric data: using correlation to decide which features to keep and which redundant ones to drop.

![A feature strongly correlated with the target compared with one weakly correlated used as a filter](../images/correlation/1785841764319-552619093.png)

*This is exactly how correlation is used for feature selection: features more strongly related to the target are favored.*

---

## 1. Introduction

### 1.1 What is it?

Using correlation for feature selection means two checks. First you keep numeric features that correlate strongly with the target. Then you drop features that are near copies of each other because two copies add little new information.

### 1.2 Why does it exist?

Correlation is cheap to compute and easy to explain. One pass over the data tells you which features move with the target and which pairs of features say almost the same thing. That makes it a natural first cut before any slower method.

### 1.3 Why should you learn it?

Almost every tabular project in banking or retail or healthcare has dozens of numeric columns. Many of them are duplicates in disguise such as salary per month and salary per year. Knowing how to find and trim them with correlation saves training time and makes models easier to explain.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If two friends always agree on everything listening to both of their opinions gives you barely more information than listening to just one. Correlation-based feature selection identifies this kind of redundancy between features.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset has both "monthly income" and "monthly income in thousands" two features that are perfectly correlated. Correlation-based selection identifies and removes this obvious redundancy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without checking correlation a dataset could end up with many redundant features adding unnecessary complexity without adding real useful signal.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pearson correlation (r) | A number from -1 to +1 that measures how close two numeric columns are to a straight line relationship |
| Spearman correlation | Pearson computed on the ranks of the values. It catches any steadily rising or falling (monotonic) relationship even if it is curved |
| Target correlation | How strongly a feature relates to the value being predicted. We usually look at its absolute value because -0.8 is as useful as +0.8 |
| Feature-feature correlation | How strongly two features relate to each other |
| Multicollinearity | A situation where several features carry largely overlapping information |
| Point-biserial correlation | Pearson correlation between a numeric feature and a 0/1 target. pandas computes it with the same corr() call |

### 3.2 Fundamental principles

Correlation-based selection does two related jobs. It keeps features with a strong target relationship and it drops features that are redundant with each other. Both jobs use the same number r.

Pearson r is the covariance of two columns divided by the product of their standard deviations. Dividing by the spreads removes the units so income in rupees and income in thousands give exactly the same r. A value near +1 means both rise together. A value near -1 means one falls as the other rises. A value near 0 means there is no straight line pattern. It does not mean there is no pattern at all.

Because the sign only tells the direction you rank features by |r|. A feature with r = -0.7 against loan default is just as informative as one with r = +0.7.

![Feature to target correlation being kept if strong and feature to feature correlation being dropped if redundant both part of correlation for feature selection](../images/correlation/1785743607746-972619871.png)

*These two complementary checks together make up the full correlation-based feature selection process.*

### 3.3 Important components

- A minimum absolute target correlation for keeping a feature. Values like 0.05 to 0.1 are common starting points but the right cutoff depends on the data.
- A maximum feature-feature correlation for treating two features as redundant. Teams often use 0.9 or 0.95.
- The correlation matrix you already met in the covariance and feature relationship lessons of Module 3 reused directly here.
- A tie-break rule for redundant pairs. Usually you keep the feature with the stronger target correlation or the one that is cheaper and more reliable to collect.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the correlation between each feature and the target.
> - Drop features with very weak correlation to the target.
> - Calculate correlation among the remaining features themselves.
> - For any highly correlated pair keep only one feature.

### 4.2 Internal processing

![Feature A and feature B correlating at 0.95 meaning both carry nearly the same information so only one of them is kept](../images/correlation/1785743609135-330727257.png)

*This is exactly the kind of redundancy correlation-based selection is designed to catch and remove.*

When two features correlate at 0.95 the model gets almost the same column twice. You keep one of them. A sensible rule is to keep the one with the higher |r| against the target. If both are close keep the one that is easier to collect in production or easier to explain to business users.

### 4.3 Data flow

Correlation values are calculated once on the training data. They then guide a clear decision process: which features to keep and which to drop and which redundant pairs to trim.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers correlation specifically for numeric features. The next lesson covers a similar filter tool designed specifically for categorical features called Chi-Square.

![This lesson covering correlation for numeric features with the next lesson covering a similar tool for categorical features](../images/correlation/1785743610474-227250408.png)

*Correlation handles numeric relationships well. The next lesson introduces the equivalent tool for categorical data.*

### 5.2 Component interaction

- This lesson reuses the correlation analysis from the Exploratory Data Analysis module (Module 3).
- Removing redundant features here helps prevent the multicollinearity issues that make coefficients unstable in the linear regression models of Module 10.
- Chi-Square in the next lesson extends the same filtering idea to categorical features.

### 5.3 Scalability considerations

A full correlation matrix for p features has p x p entries. For 50 features that is 2,500 values which is instant. For 20,000 features it is 400 million values and memory becomes the bottleneck. In that case compute only target correlations first and check redundancy among the few hundred survivors.

### 5.4 Where it fits in production

Production pipelines apply a fixed validated feature set chosen through correlation-based selection consistently to every new incoming record.

---

## 6. Examples

### 6.1 Beginner example

A small exam dataset has three features. Only study_hours actually drives the score. roll_number and shoe_size are noise. A quick target correlation check finds them.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
n = 300
data = pd.DataFrame({
    "study_hours": rng.uniform(1, 10, n),
    "roll_number": np.arange(n),
    "shoe_size": rng.integers(6, 11, n),
})
data["exam_score"] = 40 + 5 * data["study_hours"] + rng.normal(0, 5, n)

target_corr = data.corr()["exam_score"].drop("exam_score")
print(target_corr.round(3))

weak = target_corr[target_corr.abs() < 0.1].index.tolist()
print("Dropped for weak target correlation:", weak)
```

Output:

```text
study_hours    0.937
roll_number    0.045
shoe_size      0.054
Name: exam_score, dtype: float64
Dropped for weak target correlation: ['roll_number', 'shoe_size']
```

study_hours has r = 0.937 with the score so it stays. The two noise columns sit near zero and fall below the 0.1 cutoff. Before dropping them for real you would plot them against the target to make sure there is no curved pattern hiding (see section 13.1).

### 6.2 Intermediate example

A housing dataset has area in square feet and the same area in square metres plus bedrooms and distance to the nearest metro. The code below runs both checks on the training split only and drops the weaker member of every pair above 0.9.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(42)
n = 500
area_sqft = rng.uniform(500, 3000, n)
houses = pd.DataFrame({
    "area_sqft": area_sqft,
    "area_sqm": area_sqft * 0.0929 + rng.normal(0, 5, n),
    "bedrooms": np.clip(np.round(area_sqft / 700 + rng.normal(0, 0.7, n)), 1, 6),
    "distance_to_metro_km": rng.uniform(0.2, 15, n),
    "floor_number": rng.integers(0, 20, n),
})
houses["price_lakh"] = (0.03 * area_sqft - 2.5 * houses["distance_to_metro_km"]
                        + rng.normal(0, 8, n) + 20)

X_train, X_test = train_test_split(houses.drop(columns="price_lakh"), test_size=0.2, random_state=0)
y_train = houses.loc[X_train.index, "price_lakh"]

target_corr = X_train.corrwith(y_train).abs()
feature_corr = X_train.corr().abs()
upper = feature_corr.where(np.triu(np.ones(feature_corr.shape, dtype=bool), k=1))

to_drop = set()
for col in upper.columns:
    for row in upper.index:
        value = upper.loc[row, col]
        if value > 0.9:
            weaker = row if target_corr[row] < target_corr[col] else col
            to_drop.add(weaker)
            print(f"{row} vs {col}: r = {value:.3f}, drop {weaker}")

print("Target correlation:")
print(target_corr.round(3).sort_values(ascending=False))
print("Kept:", [c for c in X_train.columns if c not in to_drop])
```

Output:

```text
area_sqft vs area_sqm: r = 0.997, drop area_sqm
Target correlation:
area_sqft               0.849
area_sqm                0.846
bedrooms                0.716
distance_to_metro_km    0.369
floor_number            0.018
dtype: float64
Kept: ['area_sqft', 'bedrooms', 'distance_to_metro_km', 'floor_number']
```

The two area columns correlate at 0.997 so one goes. area_sqft has the slightly higher target correlation so it is kept. Notice that floor_number has a near zero target correlation. A second pass with a minimum target cutoff would remove it too. bedrooms correlates with area but not above 0.9 so both stay.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit risk teams build scorecards from many bureau variables such as total outstanding debt and debt to income ratio and credit utilisation. Several of these are close relatives. Teams check pairwise correlation (and often the variance inflation factor) so that the final logistic regression scorecard has stable coefficients that can be explained to auditors.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the basic version of both checks on a tiny purchase dataset.

```python
import pandas as pd

data = pd.DataFrame({
    "income": [30000, 55000, 62000, 48000, 71000],
    "income_thousands": [30, 55, 62, 48, 71],
    "age": [25, 34, 45, 23, 52],
    "purchased": [0, 1, 1, 0, 1]
})

correlation_matrix = data.corr()
print("Correlation with target:")
print(correlation_matrix["purchased"].round(2))

feature_correlation = data[["income", "income_thousands", "age"]].corr()
print("Correlation among features:")
print(feature_correlation.round(2))
```

Output:

```text
Correlation with target:
income              0.84
income_thousands    0.84
age                 0.86
purchased           1.00
Name: purchased, dtype: float64
Correlation among features:
                  income  income_thousands   age
income              1.00              1.00  0.88
income_thousands    1.00              1.00  0.88
age                 0.88              0.88  1.00
```

income and income_thousands correlate at exactly 1.00 because one is the other divided by 1,000. Keep only one. Notice also that age correlates 0.88 with income here. With only five rows that number is mostly chance. Never trust correlations from a handful of rows.

### 7.2 Code explanation

- data.corr() computes Pearson r for every pair of numeric columns. Selecting the purchased column gives the target correlation of each feature.
- Because purchased is 0/1 these values are point-biserial correlations.
- The second matrix compares features with each other and exposes the redundant income pair.

### 7.3 Best coding practices

- Compute correlations on the training split only. Using the full dataset leaks information from the test rows into your choice of features.
- Rank by absolute correlation and set reasoned thresholds for both checks.
- Inspect a redundant pair before deciding which one to keep.
- Use method="spearman" in corr() when relationships look curved but steadily rising or falling.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing corr() and corrwith() with method set to pearson or spearman or kendall.
- seaborn for viewing correlation matrices as heatmaps.
- statsmodels providing variance_inflation_factor for detecting multicollinearity that involves more than two features.

### 8.2 Frameworks

scikit-learn has no built-in transformer that drops correlated features. You either write a small custom transformer or use the feature-engine library whose DropCorrelatedFeatures and SmartCorrelatedSelection classes plug into a scikit-learn Pipeline.

### 8.3 Tools

Profiling tools such as ydata-profiling show correlation heatmaps and raise high correlation alerts for column pairs automatically.

### 8.4 When to use each

Use Pearson for roughly straight line numeric relationships and Spearman for curved but steady ones. Use VIF when you suspect one feature is a mix of several others. The next lesson covers Chi-Square which plays the same role for categorical features.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple fast and easy to interpret.
- Effectively catches obvious redundancy such as the same value stored in two units.
- Works on any numeric feature without training a model.

### 9.2 Drawbacks

- Pearson only captures straight line relationships and Spearman only steady ones. A U shaped relationship can show r close to 0.
- Pairwise checks miss redundancy spread across three or more features.
- Only applies directly to numeric features. A 0/1 target is fine but multi-class targets need ANOVA or other tools.

### 9.3 Trade-offs

Correlation-based selection is simple and fast. But it trades away the ability to detect more complex non-linear feature relationships.

### 9.4 Common mistakes

- Removing a feature with weak linear correlation that actually has a strong non-linear relationship with the target.
- Failing to check feature-feature correlation leaving redundant features in the dataset.

---

## 10. Best Practices

### 10.1 Industry standards

Check both target correlation and feature-feature correlation as part of a thorough selection process.

### 10.2 Optimization techniques

Combine correlation-based selection with a non-linear-aware method like tree-based selection covered later in this module.

### 10.3 Performance recommendations

Set clear documented thresholds for both types of correlation checks rather than relying on arbitrary cutoffs.

---

## 11. Real Company Usage

### 11.1 pandas and seaborn

pandas DataFrame.corr supports pearson and spearman and kendall methods. seaborn heatmap is the usual way teams draw the matrix during EDA.

### 11.2 feature-engine

The open source feature-engine library ships DropCorrelatedFeatures and SmartCorrelatedSelection. The second one keeps the best feature from each correlated group using a model score.

### 11.3 statsmodels VIF

statsmodels provides variance_inflation_factor. A VIF above about 5 to 10 is a common warning sign of multicollinearity in regression work.

### 11.4 scikit-learn documentation

The scikit-learn example on permutation importance with multicollinear features groups correlated features by Spearman correlation and keeps one per group. It shows why correlated features confuse importance scores.

### 11.5 Credit scoring

Banks and NBFCs that build logistic regression scorecards routinely remove highly correlated bureau variables so that each coefficient has a stable and explainable sign.

### 11.6 Data profiling

ydata-profiling reports flag column pairs with high correlation as alerts. Many teams run such a report before any modelling starts.

### 11.7 Production architecture

Production pipelines run correlation-based checks automatically before finalizing a feature set for training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply correlation-based feature selection to a real dataset checking both target and feature-feature correlation.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric features and a target.
2. Calculate correlation between each feature and the target.
3. Calculate correlation among the features themselves.
4. Decide which features to keep drop or trim for redundancy.

### 12.3 Production-ready approach

A production-ready approach documents the exact correlation thresholds used and applies the resulting feature set consistently to new data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is dropping a feature because its linear correlation is weak when it has a strong curved relationship with the target. The example below shows how badly Pearson can miss a U shape.

```python
import numpy as np
import pandas as pd
from sklearn.feature_selection import mutual_info_regression

rng = np.random.default_rng(1)
x = rng.uniform(-3, 3, 1000)
data = pd.DataFrame({"temperature_gap": x, "noise": rng.normal(size=1000)})
y = x ** 2 + rng.normal(0, 0.3, 1000)

print("Pearson:", data.corrwith(pd.Series(y)).round(3).to_dict())
print("Spearman:", data.corrwith(pd.Series(y), method="spearman").round(3).to_dict())
mi = mutual_info_regression(data, y, random_state=0)
mi = [round(float(v), 3) for v in mi]
print("Mutual information:", dict(zip(data.columns, mi)))
```

Output:

```text
Pearson: {'temperature_gap': 0.054, 'noise': -0.016}
Spearman: {'temperature_gap': 0.032, 'noise': -0.012}
Mutual information: {'temperature_gap': 1.972, 'noise': 0.005}
```

Both Pearson and Spearman say temperature_gap is useless because the target goes down and then up. Mutual information is another filter score in scikit-learn. It measures any kind of dependence between two variables and it spots the U shape clearly. Always plot a feature before dropping it on correlation alone.

### 13.2 Debugging techniques

If a model underperforms after correlation-based selection double check dropped features for non-linear relationships using a visualization.

### 13.3 Monitoring

Periodically re-check correlations as new data arrives since feature relationships can shift over time.

### 13.4 Logging

Log the exact correlation thresholds and resulting feature set used for each model version.

### 13.5 Security

Correlation can reveal proxies for sensitive attributes. A PIN code or surname column that correlates strongly with religion or gender lets a model discriminate even after the sensitive column is removed. Check correlations against protected attributes and restrict who can see raw feature reports.

### 13.6 Cost optimization

Removing redundant features reduces both training and prediction compute costs without meaningfully hurting model performance.

---

## 14. Summary

### 14.1 Key takeaways

- Correlation-based selection keeps features with a strong target relationship and drops redundant ones.
- It only captures straight-line relationships missing non-linear ones.
- It only applies directly to numeric features.

### 14.2 Important points to remember

- Check both target correlation and feature-feature correlation.
- Set clear documented thresholds for both checks.
- Combine with non-linear-aware methods for a more complete picture.

### 14.3 Quick revision

Correlation-based feature selection keeps strongly target-related numeric features and removes redundant ones. The next lesson covers Chi-Square a similar filter tool for categorical features.

