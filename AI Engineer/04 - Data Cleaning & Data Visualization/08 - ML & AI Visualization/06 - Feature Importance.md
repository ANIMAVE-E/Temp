# Feature Importance

*AI Engineer › Data Cleaning & Data Visualization › ML & AI Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/feature-importance

The previous lesson covered the validation curve which helps you tune a model. Once a model is trained the next question is which inputs it actually relies on. This lesson covers feature importance which ranks features by how much they matter to the model overall and shows how to draw that ranking as a chart.

![A trained model producing features ranked by high medium and low importance](../images/feature-importance/1785841780868-452562055.png)

*This is exactly what feature importance shows: how much each feature actually contributed to a trained model's predictions.*

---

## 1. Introduction

### 1.1 What is it?

Feature importance is a score for each input feature that says how much the model depends on it across the whole dataset. The scores are usually drawn as a sorted horizontal bar chart. There are two common ways to compute them. Tree models such as random forests give impurity based importance for free after training. Permutation importance works with any model and measures how much the test score drops when one feature's values are shuffled.

### 1.2 Why does it exist?

A model that is accurate but not understood is hard to trust. Feature importance is the quickest way to check whether the model relies on sensible signals. It also catches problems such as a leaked column or an ID number that should never have been an input.

### 1.3 Why should you learn it?

Feature importance is usually the first explainability chart anyone draws. It also has well known traps. Learning both the method and its traps prepares you for SHAP plots in the next lesson which explain individual predictions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor wants to know which patient measurements most influenced a diagnostic model's predictions overall not just whether the model was accurate. Feature importance directly answers exactly this kind of question.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team presenting a churn prediction model wants to tell stakeholders in simple terms which customer behaviours matter most. A feature importance chart gives a clear ranked answer. It also helped them notice that a signup date column was ranked first which turned out to be a data leak.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without feature importance a model would remain a black box with no simple way to communicate which inputs actually drive its behavior.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Global importance | How much a feature matters across the whole model and not for one prediction |
| Impurity based importance | For tree models the total drop in Gini impurity or entropy from every split on a feature. In scikit-learn the scores sum to 1. Also called mean decrease in impurity (MDI) |
| Permutation importance | The drop in a score such as accuracy when one feature's column is randomly shuffled on held out data |
| High cardinality feature | A feature with many unique values such as an ID or a continuous number |
| Ranking | Ordering features from most to least influential |

### 3.2 Fundamental principles

A decision tree splits the data on one feature at a time. Each split makes the groups purer which is measured as a drop in Gini impurity or entropy. Impurity based importance adds up those drops for each feature across all trees weighted by how many samples reached each split. scikit-learn then scales the totals so they sum to 1.

Permutation importance takes a different view. It shuffles one column on the test set which breaks the link between that feature and the target and then measures how much the score falls. A big drop means the model really needed the feature. No drop means the feature did not help on new data.

![Training a tree-based model the model tracking how much each feature reduced error and ranking features by their total contribution](../images/feature-importance/1785753641405-60308111.png)

*This built-in tracking is exactly why feature importance comes essentially for free with many tree-based models.*

### 3.3 Important components

- The importance score for each feature.
- The ranking which orders features from most to least influential.
- The calculation method which can be impurity based or permutation based or coefficient based for linear models with scaled inputs.
- Error bars for permutation importance which show how stable each score is across repeated shuffles.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train the model on the training set.
> - Read feature_importances_ for a quick first look if it is a tree model.
> - Compute permutation importance on the held out test set.
> - Draw the top features as a sorted horizontal bar chart.
> - Check the ranking against domain knowledge and look into anything surprising.

### 4.2 Internal processing

For impurity importance every split during training records how much it reduced impurity and which feature it used. The totals are already stored when training finishes so reading them costs nothing. For permutation importance scikit-learn scores the model once on the test set. Then for each feature it shuffles that column and scores again and repeats this several times. The importance is the average drop.

### 4.3 Data flow

Impurity importance comes from training data only so it can reward features that helped the trees memorise noise. Permutation importance runs on held out data so it measures what actually helps on new rows. That difference is why the two methods can disagree.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Feature importance answers a global question: which features matter most across the whole model. Explaining one individual prediction is a different question which SHAP plots in the next lesson answer.

![Feature importance giving an overall ranking across the whole model individual prediction explanation asking why this one specific case and different explainability tools answering different questions](../images/feature-importance/1785753643147-627406665.png)

*Recognizing this distinction between global and individual explanations is key to choosing the right tool for a given question.*

### 5.2 Component interaction

- The learning and validation curves earlier in this module help you build a good model. Feature importance explains what that model relies on.
- SHAP plots in the next lesson add direction and explain individual predictions as well as the global ranking.
- Feature importance can guide feature selection. Dropping features that score zero on permutation importance often gives a simpler model with the same accuracy.

### 5.3 Scalability considerations

Impurity importance is free because training already tracked it. Permutation importance needs features times repeats extra scoring passes. For 50 features and 10 repeats that is 500 predictions over the test set. Use n_jobs to parallelise and a sample of the test set if it is very large.

### 5.4 Where it fits in production

Feature importance is commonly reported in production model documentation and monitoring dashboards as a basic always-available explainability signal.

---

## 6. Examples

### 6.1 Beginner example

Train a small random forest and read its built in importance scores. city_tier was added as a column that has no real link to purchases.

```python
import pandas as pd
from sklearn.ensemble import RandomForestClassifier

data = pd.DataFrame({
    "age": [25, 45, 35, 50, 23, 41, 33, 48, 29, 52, 38, 27],
    "income": [30000, 80000, 55000, 90000, 28000, 75000, 52000, 88000, 61000, 47000, 83000, 35000],
    "city_tier": [1, 2, 1, 3, 2, 1, 3, 2, 1, 3, 2, 1],
    "purchased": [0, 1, 0, 1, 0, 1, 0, 1, 1, 0, 1, 0],
})

X = data[["age", "income", "city_tier"]]
y = data["purchased"]

model = RandomForestClassifier(random_state=42).fit(X, y)
importances = pd.Series(model.feature_importances_, index=X.columns)
print(importances.sort_values(ascending=False).round(3))
print("Sum:", round(importances.sum(), 3))
```

Output:

```text
income       0.596
age          0.322
city_tier    0.082
dtype: float64
Sum: 1.0
```

Income ranks first and the scores sum to 1. On only 12 rows these numbers are very rough. Treat them as a first look and not a conclusion.

### 6.2 Intermediate example

This example shows the best known trap. A column of random numbers called customer_id_number has no link to the target at all. A forest can still split on its many unique values to memorise the training rows.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.inspection import permutation_importance
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(0)
n = 2000
X = pd.DataFrame({
    "late_payments": rng.integers(0, 4, n),
    "has_credit_card": rng.integers(0, 2, n),
    "customer_id_number": rng.normal(size=n),
})
logit = 1.2 * X["late_payments"] + 0.8 * X["has_credit_card"] - 2.5
y = (rng.random(n) < 1 / (1 + np.exp(-logit))).astype(int)

X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)
model = RandomForestClassifier(n_estimators=200, random_state=0).fit(X_train, y_train)

impurity = pd.Series(model.feature_importances_, index=X.columns)
perm = permutation_importance(model, X_test, y_test, n_repeats=10, random_state=0)
result = pd.DataFrame({"impurity": impurity, "permutation_on_test": perm.importances_mean})
print(result.round(3).sort_values("impurity", ascending=False))
```

Output:

```text
                    impurity  permutation_on_test
customer_id_number     0.704               -0.006
late_payments          0.273                0.118
has_credit_card        0.023               -0.003
```

Impurity importance puts the random ID first with 70% of the total. Permutation importance on the test set shows the truth: shuffling the ID changes nothing while shuffling late_payments drops accuracy by about 12 points. Tiny negative values just mean the feature did not help and the shuffle happened to land slightly better.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit scoring teams report the factors that drive a model's decisions to risk and compliance reviewers. They typically rely on permutation importance or SHAP on held out data rather than only the built in tree scores because of the bias shown above.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on the breast cancer dataset that ships with scikit-learn. It prints the built in top 5 and then draws a permutation importance chart with error bars computed on the test set.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.inspection import permutation_importance
from sklearn.model_selection import train_test_split

data = load_breast_cancer(as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(data.data, data.target, stratify=data.target, random_state=0)

model = RandomForestClassifier(n_estimators=300, random_state=0).fit(X_train, y_train)
print(f"Test accuracy: {model.score(X_test, y_test):.3f}")

impurity = pd.Series(model.feature_importances_, index=X_train.columns).nlargest(5)
print("Top 5 by impurity importance:")
print(impurity.round(3).to_string())

perm = permutation_importance(model, X_test, y_test, n_repeats=10, random_state=0, n_jobs=-1)
order = perm.importances_mean.argsort()[::-1][:10]
top = pd.DataFrame({"mean": perm.importances_mean[order], "std": perm.importances_std[order]}, index=X_train.columns[order])

fig, ax = plt.subplots(figsize=(7, 4))
ax.barh(top.index[::-1], top["mean"][::-1], xerr=top["std"][::-1], color="#2563EB")
ax.set_xlabel("Drop in test accuracy when the feature is shuffled")
ax.set_title("Permutation importance (top 10)")
fig.tight_layout()
fig.savefig("feature_importance.png", dpi=150)
```

Output:

```text
Test accuracy: 0.944
Top 5 by impurity importance:
worst perimeter         0.145
worst radius            0.134
worst concave points    0.121
worst area              0.101
mean concave points     0.100
```

### 7.2 Code explanation

- feature_importances_ is the impurity based score available on scikit-learn tree models and ensembles. nlargest(5) keeps the top five.
- permutation_importance from sklearn.inspection shuffles each column 10 times on the test set and returns importances_mean and importances_std.
- Several top features such as worst perimeter and worst radius and worst area are strongly correlated. When features are correlated the model can use any of them so their importance gets split and shuffling one may hurt little because the others still carry the signal.
- barh with xerr draws a sorted horizontal bar chart with error bars which is the standard way to show importance.

### 7.3 Best coding practices

- Remember that built in impurity importance is biased toward high cardinality and continuous features.
- Compute permutation importance on held out data and show error bars.
- Group or remove strongly correlated features before reading the ranking.
- Use a horizontal bar chart sorted from top to bottom with readable feature names.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn which provides feature_importances_ on tree models and permutation_importance in sklearn.inspection.
- XGBoost and LightGBM which offer importance by gain or split count through their own plot_importance helpers.
- SHAP which gives a more detailed global view and is covered in the next lesson.

### 8.2 Frameworks

Most tree-based machine learning frameworks include built-in feature importance as a standard easily accessible output.

### 8.3 Tools

Model documentation and monitoring tools commonly display feature importance charts as a standard explainability report.

### 8.4 When to use each

Use built in feature importance for a quick first look at a tree model. Use permutation importance on test data for a reliable ranking that works with any model. Use SHAP from the next lesson when you also need direction or explanations for single predictions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Essentially free to calculate since it uses information already tracked during training.
- Simple and intuitive to interpret as a ranked list.

### 9.2 Drawbacks

- Built in importance is biased toward features with many unique values.
- Built in importance only exists for tree models. Permutation importance costs extra computation.
- Correlated features share or hide each other's importance.
- Importance shows what the model uses and not what causes the outcome in the real world.

### 9.3 Trade-offs

Built in feature importance is fast and convenient. It trades away the reliability and model agnostic reach of permutation importance and SHAP.

### 9.4 Common mistakes

- Treating built-in importance as an unbiased universally reliable measure without cross-checking it.
- Assuming feature importance explains individual predictions rather than overall model behavior.

---

## 10. Best Practices

### 10.1 Industry standards

Use built-in feature importance as a quick first check then confirm with a more rigorous method for important decisions.

### 10.2 Optimization techniques

Cross-check feature importance rankings against domain knowledge to catch potentially biased or surprising results.

### 10.3 Performance recommendations

Combine feature importance with permutation importance or SHAP for a fuller more trustworthy picture of model behavior.

---

## 11. Real Company Usage

### 11.1 scikit-learn documentation

The scikit-learn user guide has an example that adds a random column to the Titanic dataset and shows impurity importance ranking it highly while permutation importance does not. The intermediate example above follows the same idea.

### 11.2 Research on the bias

Strobl and colleagues showed in 2007 that random forest variable importance is biased toward variables with many categories or values. This paper is the usual reference for the warning in this lesson.

### 11.3 Credit and lending

Lenders must explain which factors drive their models to internal risk teams and regulators. Global importance charts are a standard part of that model documentation.

### 11.4 Gradient boosting libraries

XGBoost and LightGBM let you measure importance by gain or by the number of splits. The two options often give different rankings for the same model which is another reason to cross check with permutation importance.

### 11.5 Healthcare models

Clinical prediction models are reviewed by doctors who check whether the top features make medical sense. A surprising top feature such as a hospital ID often reveals a data problem.

### 11.6 Leak detection

Data scientists use importance charts to catch target leakage. A feature that is created after the outcome such as a refund flag in a fraud model will often dominate the ranking.

### 11.7 Production architecture

Production model documentation pipelines commonly generate and store feature importance reports for every trained model version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a random forest model on a real dataset and use feature importance to identify and explain its top predictive features.

### 12.2 Step-by-step implementation

1. Load a classification dataset with several candidate features.
2. Train a random forest model.
3. Extract and rank the built-in feature importance scores.
4. Discuss whether the ranking matches domain expectations.

### 12.3 Production-ready approach

A production-ready approach reports feature importance alongside a more rigorous method like permutation importance for critical model decisions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is treating built-in feature importance as definitive without recognizing its known bias toward high-cardinality features.

### 13.2 Debugging techniques

If feature importance rankings seem surprising cross-check with permutation importance to see if the built-in bias is the cause.

### 13.3 Monitoring

Monitor feature importance rankings across model retraining cycles to catch unexpected shifts in what the model is relying on.

### 13.4 Logging

Log feature importance scores alongside every model version for easier auditing and comparison over time.

### 13.5 Security

Importance charts can reveal which signals a fraud or abuse model relies on. Share detailed rankings only with people who need them because attackers could use them to avoid detection.

### 13.6 Cost optimization

Built in importance is free. Permutation importance costs extra passes over the test set. Features with zero permutation importance can often be dropped which saves data collection and serving cost.

---

## 14. Summary

### 14.1 Key takeaways

- Feature importance ranks features by their overall contribution to a model.
- Built in impurity importance is free for tree models but biased toward high cardinality features.
- Permutation importance on held out data is a more reliable and model agnostic check.
- Importance explains overall model behaviour and not individual predictions.

### 14.2 Important points to remember

- Use built in importance as a quick first check and not the final word.
- Cross check with permutation importance and watch for correlated features.
- The next lesson covers SHAP plots which explain individual predictions with direction.

### 14.3 Quick revision

Feature importance gives a quick ranking of which features matter most to a model overall. The next lesson covers SHAP plots which show how much each feature pushed one specific prediction up or down.

