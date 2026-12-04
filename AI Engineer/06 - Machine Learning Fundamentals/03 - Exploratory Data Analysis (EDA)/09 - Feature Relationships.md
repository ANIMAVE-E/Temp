# Feature Relationships

*AI Engineer › Machine Learning Fundamentals › Exploratory Data Analysis (EDA)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/feature-relationships

The previous lesson covered finding values that do not fit the overall pattern. This final lesson of the module pulls every exploratory finding together into one combined picture of how features relate to each other.

![Feature A feature B and feature C all connected in a network of relationships](../images/feature-relationships/1785841474421-648518166.png)

*This is exactly what studying feature relationships means: understanding how different features in a dataset connect to and influence each other.*

---

## 1. Introduction

### 1.1 What is it?

Feature relationships means combining everything learned from earlier exploratory steps into one clear picture of how the features in a dataset connect to each other and to the target. The target is the column the model will predict such as whether a customer buys or how much rent a flat earns. For every feature you want to answer three questions. How strongly does it relate to the target? Does it repeat information that another feature already carries? Does it need special care because of outliers or a skewed shape?

### 1.2 Why does it exist?

Individual techniques like correlation or outlier detection each reveal one piece of the picture. A feature can look weak in a correlation table only because three extreme values hide its real pattern. Another feature can look strong only because it is a copy of a stronger one. You only see these things when the findings sit next to each other.

### 1.3 Why should you learn it?

This combined understanding directly shapes the feature engineering decisions covered in the very next module. It tells you which columns to keep and which to drop. It also tells you which columns to transform and which pairs might be worth combining into a new feature.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor does not diagnose a patient from a single test result alone. They combine symptoms history and multiple test results into one overall picture. Feature relationships work the same way combining many exploratory findings into one clear understanding.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team at a lending startup in Bengaluru studied a loan dataset one technique at a time. Age correlates with repayment. Income has a few extreme values. Years of experience and age are almost the same column. Each finding sat in a different notebook. When they put the findings in one table they saw that experience could be dropped and that income needed a log transform before its real link to repayment showed up.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without pulling findings together a team risks treating each exploratory result in isolation and missing the bigger picture those results actually paint together.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Feature relationship map | A combined view of how features relate to each other and the target |
| Redundant feature | A feature that carries largely the same information as another |
| Informative feature | A feature that shows a clear meaningful relationship with the target |
| Multicollinearity | Two or more features that are strongly correlated with each other which makes linear model coefficients unstable |
| Non linear relationship | A pattern that bends or curves so a straight line correlation can miss it |

### 3.2 Fundamental principles

The real value of exploratory data analysis comes from combining its individual findings into a single coherent story about the dataset. Remember that Pearson correlation only measures straight line relationships. A feature with a correlation near zero can still matter a lot if its pattern is curved. A rank based measure like Spearman correlation or mutual information can catch these cases. Mutual information is zero when two columns are independent and grows as one tells you more about the other.

![Univariate and bivariate findings correlation and covariance findings and outlier and distribution findings combining into a combined feature relationship picture](../images/feature-relationships/1785740786732-37746640.png)

*This is exactly what this final lesson does. It gathers everything from this module into one unified view.*

### 3.3 Important components

- Findings from univariate and bivariate analysis covered earlier in this module.
- Correlation and covariance results showing which features move together.
- Outlier and distribution findings showing which features need extra care.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Review the findings from every earlier lesson in this module for each feature.
> - Group features by how strongly they relate to the target.
> - Identify redundant features that carry largely duplicate information.
> - Use this combined picture to guide the feature engineering decisions in the next module.

### 4.2 Internal processing

![Understanding how features relate to each other deciding which features to engineer or drop and moving into feature engineering](../images/feature-relationships/1785740788758-13678491.png)

*This is the practical outcome of this entire module: a clear informed decision about how to handle each feature going forward.*

The outcome of this step is one decision per feature. Keep it as it is. Transform it with a log or a scaler. Combine it with another feature. Or drop it because another column already carries the same signal. Writing the decision and the reason next to each feature is what turns exploration into a plan.

### 4.3 Data flow

Findings from every earlier exploratory step flow together into one combined summary that then feeds directly into feature engineering decisions.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered exploring and understanding the data. The next module moves into actively transforming features based on everything learned here.

![This module covering exploring and understanding data with the next module covering actively transforming features](../images/feature-relationships/1785740790238-997755999.png)

*Exploration always comes before transformation. This is exactly the transition happening between these two modules.*

### 5.2 Component interaction

- Every technique covered earlier in this module feeds into the combined picture built in this lesson.
- This combined picture directly drives the feature engineering steps covered in Module 4.
- Redundant features identified here connect to the feature selection techniques covered later in Module 8.

### 5.3 Scalability considerations

Combining findings across many features can become time-consuming manually. Larger projects often use automated data profiling tools to help.

### 5.4 Where it fits in production

The feature relationship understanding built here typically shapes decisions made once at pipeline design time rather than being repeated on every production run.

---

## 6. Examples

### 6.1 Beginner example

Spotting a redundant feature in a small flats dataset. Area is stored twice once in square feet and once in square metres. The correlation matrix shows both have the same link to rent and a correlation of 1.00 with each other so one of them can go.

```python
import pandas as pd

flats = pd.DataFrame({
    "area_sqft": [650, 800, 1000, 1200, 1500, 1800],
    "area_sqm": [60.4, 74.3, 92.9, 111.5, 139.4, 167.2],
    "floor": [2, 7, 1, 4, 3, 6],
    "rent": [18000, 21000, 26000, 30000, 37000, 44000],
})

print(flats.corr().round(2))

# Output
#            area_sqft  area_sqm  floor  rent
# area_sqft       1.00      1.00   0.27  1.00
# area_sqm        1.00      1.00   0.27  1.00
# floor           0.27      0.27   1.00  0.26
# rent            1.00      1.00   0.26  1.00
```

### 6.2 Intermediate example

Catching a curved relationship that correlation misses. Monthly spend in this simulated dataset peaks for customers around age 35 and falls on both sides. Pearson correlation says age is useless while mutual information from scikit-learn shows it is by far the most informative column.

```python
import numpy as np
import pandas as pd
from sklearn.feature_selection import mutual_info_regression

rng = np.random.default_rng(0)
age = rng.uniform(18, 52, 500)
spend = 5000 - 12 * (age - 35) ** 2 + rng.normal(0, 300, 500)
pincode_digit = rng.integers(0, 10, 500)

data = pd.DataFrame({"age": age, "pincode_digit": pincode_digit, "monthly_spend": spend})
X = data[["age", "pincode_digit"]]

pearson = X.corrwith(data["monthly_spend"])
mi = mutual_info_regression(X, data["monthly_spend"], random_state=0)

print(pd.DataFrame({"pearson": pearson, "mutual_info": mi}).round(2))

# Output
#                pearson  mutual_info
# age              -0.07         1.17
# pincode_digit     0.02         0.00
```

If you had looked only at the correlation column you would have dropped age. This is exactly why the combined picture uses more than one measure.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Before a churn model is built a telecom data team usually writes a short EDA report. It lists for each feature its link to churn and its missing values and outliers and any near duplicate column. Reviewers sign off on that report before modelling starts so that nobody spends a week tuning a model on a leaking or duplicated feature.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that builds one summary table per feature. It combines the correlation with the target and the most similar other feature and the skewness and an IQR outlier count. The dataset is simulated so you can run it anywhere.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
n = 300
age = rng.integers(21, 60, n)
income = (age * 1500 + rng.normal(0, 8000, n)).round(-2)
income[:3] = [900000, 850000, 1000000]
experience = (age - 21 - rng.integers(0, 4, n)).clip(0)
city_tier = rng.integers(1, 4, n)
score = 0.04 * age + 0.00002 * income - 0.3 * city_tier + rng.normal(0, 1, n)
bought = (score > np.median(score)).astype(int)

data = pd.DataFrame({"age": age, "income": income, "experience": experience,
                     "city_tier": city_tier, "bought_premium": bought})

target = "bought_premium"
features = data.drop(columns=target)
corr = data.corr()
feature_corr = features.corr().abs()
feature_corr = feature_corr.mask(np.eye(len(feature_corr), dtype=bool), 0.0)

q1 = features.quantile(0.25)
q3 = features.quantile(0.75)
iqr = q3 - q1
outliers = ((features < q1 - 1.5 * iqr) | (features > q3 + 1.5 * iqr)).sum()

summary = pd.DataFrame({
    "corr_with_target": corr[target].drop(target),
    "most_similar_feature": feature_corr.idxmax(),
    "similarity": feature_corr.max(),
    "skew": features.skew(),
    "outliers": outliers,
}).round(2)

summary = summary.sort_values("corr_with_target", key=abs, ascending=False)
print(summary)

# Output
#             corr_with_target most_similar_feature  similarity  skew  outliers
# age                     0.51           experience        1.00 -0.08         0
# experience              0.51                  age        1.00 -0.06         0
# city_tier              -0.22                  age        0.05 -0.02         0
# income                  0.21           experience        0.27  9.31         3
```

### 7.2 Code explanation

- corr_with_target comes from the full correlation matrix. The target row itself is dropped because a column always has a correlation of 1 with itself.
- feature_corr holds the absolute correlation between every pair of features. The diagonal is masked to zero so a feature is never reported as most similar to itself. With pandas 3 copy on write you use mask instead of editing the values array in place.
- age and experience have a similarity of 1.00. They carry the same information so one of them is redundant.
- income shows a skew of 9.31 and three IQR outliers. Its weak correlation of 0.21 is partly caused by those three extreme rows so the right move is a log transform and a second look rather than dropping it.
- Sorting by the absolute correlation puts the most useful features on top whether their link is positive or negative.

### 7.3 Best coding practices

- Build a single combined summary table rather than checking each finding in isolation.
- Look at absolute correlation when ranking features since a strong negative link is as useful as a strong positive one.
- Write a short interpretation alongside the numbers explaining what each finding means for the project.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for combining multiple exploratory results into one summary table.
- seaborn heatmap and pairplot for seeing the correlation matrix and every pairwise scatter plot at a glance.
- scikit-learn mutual_info_regression and mutual_info_classif for relationships that are not straight lines.
- ydata-profiling which was earlier called pandas-profiling for a full automated report.

### 8.2 Frameworks

pandas remains the central tool for pulling together the exploratory findings covered throughout this module.

### 8.3 Tools

ydata-profiling and Sweetviz generate an HTML report for a whole DataFrame in a few lines. The report includes correlations and missing values and alerts such as high correlation between two columns. Treat the report as a starting point and still write your own conclusions.

### 8.4 When to use each

Use a manual combined summary for smaller projects and an automated report for larger datasets with many features. This closes Module 3. The next module moves into Feature Engineering starting with Feature Creation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a complete unified understanding of the dataset before modeling begins.
- Directly informs which features deserve the most attention going forward.

### 9.2 Drawbacks

- Combining many findings manually can be time-consuming for datasets with many features.
- A combined summary is still only as good as the individual analyses feeding into it.

### 9.3 Trade-offs

A thorough combined analysis takes real time upfront. But it pays off through much better-informed feature engineering decisions later.

### 9.4 Common mistakes

- Skipping this combining step and jumping straight into feature engineering without a clear picture.
- Focusing only on correlation and ignoring outliers or distribution shape.
- Dropping a feature because its Pearson correlation is near zero without checking for a curved pattern.

---

## 10. Best Practices

### 10.1 Industry standards

Always write a short exploratory data analysis summary before moving into feature engineering.

### 10.2 Optimization techniques

Use automated profiling tools to speed up this combining step for datasets with many features.

### 10.3 Performance recommendations

Prioritize understanding relationships involving the target variable before worrying about relationships among the features themselves. Then check feature pairs with an absolute correlation above about 0.9 since these are the usual redundancy candidates.

---

## 11. Real Company Usage

### 11.1 Google Rules of Machine Learning

Google's public guide Rules of Machine Learning by Martin Zinkevich advises teams to understand and document their features and to clean up features that no longer add value. The combined summary in this lesson is a simple way to follow that advice.

### 11.2 ydata-profiling reports

The open source ydata-profiling library builds an HTML report with a correlation section and an interactions section and alerts that flag highly correlated columns. Many teams attach this report to their EDA notes.

### 11.3 seaborn pairplot

seaborn pairplot draws a scatter plot for every pair of numeric columns and a histogram on the diagonal. It is a quick visual check for curved patterns and near duplicate features.

### 11.4 scikit-learn mutual information

scikit-learn ships mutual_info_classif and mutual_info_regression in sklearn.feature_selection. They estimate how much a feature tells you about the target even when the relationship is not a straight line.

### 11.5 statsmodels variance inflation factor

statsmodels provides variance_inflation_factor in statsmodels.stats.outliers_influence. A VIF above about 5 to 10 is a common warning sign that a feature is largely explained by the other features.

### 11.6 Kaggle EDA notebooks

Public Kaggle competition notebooks usually open with an EDA section that combines target correlations with missing value counts and outlier checks before any model is trained. Reading a few of them is a good way to see this lesson in practice.

### 11.7 Production architecture

Many production teams maintain a living exploratory data analysis report updated whenever the underlying dataset changes meaningfully.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a short exploratory data analysis summary for a real dataset combining everything covered in this module. The diabetes dataset from sklearn.datasets.load_diabetes is a good choice because it ships with scikit-learn and has ten numeric features and a numeric target.

### 12.2 Step-by-step implementation

1. Load the dataset into a pandas DataFrame with the target as a column.
2. Run univariate and bivariate and correlation checks on it.
3. Check for outliers and note the overall distribution shape of key features.
4. Add mutual information next to correlation so curved patterns are not missed.
5. Combine all these findings into one summary table and write a short conclusion listing which features look most promising and which look redundant.

### 12.3 Production-ready approach

A production-ready approach documents this combined feature understanding clearly so future team members can quickly understand why specific features were chosen.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is rushing through this combining step and missing an important relationship that individual checks each hinted at separately.

### 13.2 Debugging techniques

If a model underperforms unexpectedly revisit this combined feature relationship summary to check for anything that was missed.

### 13.3 Monitoring

Revisit and update the feature relationship summary whenever a dataset changes significantly.

### 13.4 Logging

Keep the exploratory data analysis summary alongside the project's documentation for future reference.

### 13.5 Security

Be careful that a combined feature summary does not casually expose sensitive relationships between personal attributes.

### 13.6 Cost optimization

A thorough exploratory summary upfront saves significant wasted modeling effort later on features that turn out to be uninformative.

---

## 14. Summary

### 14.1 Key takeaways

- Feature relationships combine every exploratory finding into one unified picture.
- This combined picture directly guides feature engineering decisions.
- A thorough exploratory phase pays off through better-informed modeling later.

### 14.2 Important points to remember

- Always write a combined summary before moving into feature engineering.
- Prioritize relationships involving the target variable.
- Document findings clearly for future reference.

### 14.3 Quick revision

Feature relationships pull together everything learned in this module into one clear picture guiding what comes next. This closes Module 3 on exploratory data analysis. The next module moves into Feature Engineering actively transforming features based on these findings.

