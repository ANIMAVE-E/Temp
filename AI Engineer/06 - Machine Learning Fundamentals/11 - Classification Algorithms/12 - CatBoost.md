# CatBoost

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/catboost

The previous lesson covered LightGBM optimized for raw speed at classification scale. This final lesson of the module covers CatBoost for classification optimized specifically for handling categorical features well.

![Gradient boosting that handles categorical features natively without manual encoding as in CatBoost](../images/catboost/1785841993325-321772098.png)

*This is exactly what CatBoost offers: strong classification performance with categorical features handled automatically.*

---

## 1. Introduction

### 1.1 What is it?

CatBoost is a gradient boosting library from Yandex. Its name comes from Categorical Boosting. For classification it builds a sequence of decision trees where each tree corrects the errors of the earlier ones (exactly the gradient boosting idea from earlier in this module). What makes it different is how it handles categorical columns such as plan type or city. You pass the raw text values and tell CatBoost which columns are categorical. It converts them to numbers internally in a way that avoids target leakage.

### 1.2 Why does it exist?

XGBoost and LightGBM and scikit-learn's HistGradientBoosting can all accept categorical columns today. The real problem CatBoost solves is subtler. A good way to encode a category for classification is target encoding. That means replacing each category with the churn rate of that category. If you compute that rate using the same rows you train on the model sees each row's own label inside its features. This is target leakage and it makes the model look better in training than it really is. CatBoost was built to do target encoding without this leakage.

### 1.3 Why should you learn it?

Many Indian business datasets are full of categorical columns such as city and state and plan and payment mode and device. CatBoost often gives strong results on such data with default settings and very little preprocessing code. It is also the last of the three major boosting libraries in this module so knowing it lets you compare XGBoost and LightGBM and CatBoost properly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a new shopkeeper in Indore who wants to know which areas of the city pay late. A careless shopkeeper judges each customer using a record that already includes that same customer's payment and so becomes overconfident. A careful one judges each new customer only by customers who came before. CatBoost encodes categories the careful way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a churn classification dataset with many categorical columns like subscription plan region and device type and wants to avoid the extra manual encoding steps covered in Module 6. CatBoost handles these categories directly and automatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> One-hot encoding a column with hundreds of cities creates hundreds of sparse columns. Simple target encoding leaks the label. Without a leakage safe built in method teams would have to write and validate their own out of fold encoding code before every model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CatBoost | A gradient boosting library from Yandex with built in handling of categorical features |
| cat_features | The parameter that lists which columns CatBoost should treat as categorical |
| Target statistic | A number that replaces a category based on the average label of earlier rows with that category |
| Ordered target statistics | Computing that number for each row using only rows that come before it in a random order so the row's own label is never used |
| Symmetric tree | CatBoost's default tree shape where every node at the same depth uses the same split |
| Ordered boosting | An optional training mode (boosting_type='Ordered') that applies the same before only idea to the boosting steps |

### 3.2 Fundamental principles

CatBoost shuffles the training rows into a random order. For each row and each categorical column it computes a smoothed churn rate of that category using only the rows before it. Roughly: (count of earlier churners in this category + prior) / (count of earlier rows in this category + 1). The first rows of a rare category get a value close to the prior while common categories get a stable rate. Because a row never sees its own label the encoding does not leak. CatBoost also builds combinations of categorical columns such as plan_type with device when it finds them useful.

![Other classifiers needing manual encoding from Module 6 but CatBoost handling categories natively and automatically](../images/catboost/1785747367162-660478119.png)

*This native categorical support is exactly what distinguishes CatBoost from XGBoost and LightGBM for classification too.*

### 3.3 Important components

- Ordered target statistics that turn each category into a leakage safe number.
- Automatic combinations of categorical features such as plan and device together.
- Symmetric (oblivious) trees which are the default grow_policy. They are fast at prediction time and act as a mild regulariser.
- Optional ordered boosting. On CPU the default boosting_type is Plain. Ordered mode is slower and mainly helps on small datasets.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify which columns in your classification data are categorical and keep them as strings or integers.
> - List them in cat_features (on the model or in a Pool).
> - Train with a validation set and early stopping.
> - Evaluate on a held out test set and compare with XGBoost or LightGBM on the same split.

### 4.2 Internal processing

![Raw categorical and numeric features going into a CatBoost classifier producing class predictions and probabilities](../images/catboost/1785747368558-605201956.png)

*This end-to-end simplicity raw features straight into the model is exactly what makes CatBoost so convenient for categorical-heavy classification problems.*

### 4.3 Data flow

Raw categorical and numeric features flow into CatBoost. It converts each categorical value into ordered target statistics and builds symmetric trees one after another on the logloss gradient. At prediction time categories are encoded with statistics computed from the full training data. The summed tree outputs are passed through a sigmoid to give a probability for each class.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered predicting categories through a wide range of classification techniques. The next module shifts to a genuinely different task: grouping data without any labels at all through clustering algorithms.

![This module covering predicting categories with the next module covering grouping data without any labels at all](../images/catboost/1785747370110-788475511.png)

*Having thoroughly covered supervised classification the course now moves into unsupervised learning through clustering.*

### 5.2 Component interaction

- CatBoost for classification uses the same categorical handling covered for regression in Module 10 (CatBoost Regression). Only the loss changes from RMSE to Logloss.
- Its target statistics are a leakage safe version of the target encoding covered in Module 6.
- The clustering algorithms in the next module are unsupervised. There is no label at all so target based encoding does not apply there.

### 5.3 Scalability considerations

CatBoost supports multi core CPU training and GPU training with task_type='GPU'. Symmetric trees make prediction very fast. On large purely numeric data LightGBM is often faster to train. Very high cardinality columns such as user IDs increase memory use.

### 5.4 Where it fits in production

Production classification systems with many categorical features commonly favor CatBoost specifically to avoid a separate manual encoding pipeline stage.

---

## 6. Examples

### 6.1 Beginner example

Fit CatBoost on a tiny churn table with raw text columns. First try without cat_features and then with it.

```python
import pandas as pd
from catboost import CatBoostClassifier

data = pd.DataFrame({
    "plan_type": ["basic", "premium", "basic", "premium", "basic", "premium", "basic", "premium"],
    "device": ["android", "ios", "android", "android", "ios", "ios", "android", "ios"],
    "monthly_spend": [199, 799, 249, 699, 199, 899, 299, 749],
    "churned": [1, 0, 1, 0, 1, 0, 0, 0],
})
X = data[["plan_type", "device", "monthly_spend"]]
y = data["churned"]

try:
    CatBoostClassifier(iterations=50, verbose=False, allow_writing_files=False).fit(X, y)
except Exception as error:
    print("Without cat_features:", type(error).__name__)

model = CatBoostClassifier(
    iterations=200,
    depth=2,
    cat_features=["plan_type", "device"],
    random_seed=0,
    verbose=False,
    allow_writing_files=False,
)
model.fit(X, y)

new_users = pd.DataFrame({
    "plan_type": ["basic", "premium"],
    "device": ["android", "ios"],
    "monthly_spend": [199, 799],
})
print("Churn probability:", model.predict_proba(new_users)[:, 1].round(3))
```

Output:

```text
Without cat_features: CatBoostError
Churn probability: [0.8   0.144]
```

Without cat_features CatBoost raises an error because it cannot treat a text column as a number. With the columns declared it trains straight away. A basic Android user spending ₹199 gets a churn probability of 0.8 while a premium iOS user gets 0.144. No encoding code was written.

### 6.2 Intermediate example

Compare CatBoost's native handling of a 300 value city column against one-hot encoding with scikit-learn's HistGradientBoostingClassifier on the same data.

```python
import numpy as np
import pandas as pd
from catboost import CatBoostClassifier
from sklearn.ensemble import HistGradientBoostingClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import roc_auc_score

rng = np.random.default_rng(0)
n = 6000
cities = [f"city_{i}" for i in range(300)]
city_risk = dict(zip(cities, rng.normal(0, 1.0, 300)))
data = pd.DataFrame({
    "city": rng.choice(cities, n),
    "tenure_months": rng.integers(1, 60, n),
})
logit = data["city"].map(city_risk) - 0.04 * data["tenure_months"] + 0.5
data["churned"] = (rng.random(n) < 1 / (1 + np.exp(-logit))).astype(int)

X = data[["city", "tenure_months"]]
y = data["churned"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0, stratify=y)

cat = CatBoostClassifier(iterations=500, learning_rate=0.05, cat_features=["city"],
                         random_seed=0, verbose=False, allow_writing_files=False)
cat.fit(X_train, y_train)
print(f"CatBoost native categories: test AUC = {roc_auc_score(y_test, cat.predict_proba(X_test)[:, 1]):.3f}")

X_train_oh = pd.get_dummies(X_train, columns=["city"])
X_test_oh = pd.get_dummies(X_test, columns=["city"]).reindex(columns=X_train_oh.columns, fill_value=False)
hgb = HistGradientBoostingClassifier(max_iter=500, learning_rate=0.05, early_stopping=False, random_state=0)
hgb.fit(X_train_oh, y_train)
print(f"One-hot ({X_train_oh.shape[1]} columns) + HistGradientBoosting: test AUC = {roc_auc_score(y_test, hgb.predict_proba(X_test_oh)[:, 1]):.3f}")
```

Output:

```text
CatBoost native categories: test AUC = 0.724
One-hot (301 columns) + HistGradientBoosting: test AUC = 0.653
```

One-hot encoding needed 301 columns and each city has only about 15 training rows so the trees struggle to use them. CatBoost's target statistics put each city's churn tendency into one column and gave a clearly better AUC here. On low cardinality data the gap is usually small so always compare on your own data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Yandex built CatBoost for its own services and open sourced it in July 2017. It replaced Yandex's earlier MatrixNet system in many products. Churn and fraud and lead scoring models built on customer tables with many categorical attributes are a common use of CatBoostClassifier.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete churn example on 5000 synthetic customers with three categorical columns. It uses Pool objects and a validation set with early stopping and saves the model in CatBoost's own format.

```python
import numpy as np
import pandas as pd
from catboost import CatBoostClassifier, Pool
from sklearn.model_selection import train_test_split
from sklearn.metrics import roc_auc_score, accuracy_score

rng = np.random.default_rng(42)
n = 5000
data = pd.DataFrame({
    "plan_type": rng.choice(["basic", "standard", "premium"], n),
    "region": rng.choice(["north", "south", "east", "west"], n),
    "device": rng.choice(["android", "ios", "web"], n),
    "tenure_months": rng.integers(1, 60, n),
    "support_tickets": rng.poisson(1.5, n),
})
logit = (
    data["plan_type"].map({"basic": 0.8, "standard": 0.0, "premium": -0.8})
    + data["device"].map({"android": 0.3, "ios": -0.2, "web": 0.0})
    - 0.05 * data["tenure_months"]
    + 0.4 * data["support_tickets"]
)
data["churned"] = (rng.random(n) < 1 / (1 + np.exp(-logit))).astype(int)

X = data.drop(columns="churned")
y = data["churned"]
cat_cols = ["plan_type", "region", "device"]
X_train, X_rest, y_train, y_rest = train_test_split(X, y, test_size=0.3, random_state=0, stratify=y)
X_val, X_test, y_val, y_test = train_test_split(X_rest, y_rest, test_size=0.5, random_state=0, stratify=y_rest)

train_pool = Pool(X_train, y_train, cat_features=cat_cols)
val_pool = Pool(X_val, y_val, cat_features=cat_cols)
test_pool = Pool(X_test, cat_features=cat_cols)

model = CatBoostClassifier(
    iterations=2000,
    learning_rate=0.05,
    depth=4,
    loss_function="Logloss",
    eval_metric="AUC",
    random_seed=0,
    verbose=False,
    allow_writing_files=False,
)
model.fit(train_pool, eval_set=val_pool, early_stopping_rounds=100)

proba = model.predict_proba(test_pool)[:, 1]
print(f"Best iteration: {model.get_best_iteration()}")
print(f"Test AUC: {roc_auc_score(y_test, proba):.3f}")
print(f"Test accuracy: {accuracy_score(y_test, model.predict(test_pool)):.3f}")
for name, score in zip(X.columns, model.get_feature_importance()):
    print(f"{name}: {score:.1f}")
model.save_model("churn_model.cbm")
```

Output:

```text
Best iteration: 137
Test AUC: 0.760
Test accuracy: 0.733
plan_type: 27.0
region: 2.4
device: 5.8
tenure_months: 40.9
support_tickets: 23.9
```

Region had no effect in the data generator and CatBoost correctly gives it the lowest importance. The importances add up to 100.

### 7.2 Code explanation

- Pool bundles features and labels and cat_features into one object for training and evaluation.
- cat_features tells CatBoost which columns are categorical. A text column that is not listed causes an error. An integer coded column that is not listed is silently treated as a number.
- eval_metric='AUC' with eval_set and early_stopping_rounds=100 stops training when validation AUC has not improved for 100 iterations. The model keeps the best iteration.
- predict_proba returns class probabilities. predict uses a 0.5 threshold.
- allow_writing_files=False stops CatBoost from creating a catboost_info folder of logs.
- save_model writes the model in CatBoost's .cbm format.

### 7.3 Best coding practices

- Always list categorical columns in cat_features. CatBoost does not detect them automatically.
- Keep categorical columns as strings or integers. Do not one-hot or target encode them first.
- Use a validation set with early stopping instead of guessing iterations.
- For imbalanced classes look at AUC or precision and recall and consider auto_class_weights='Balanced'.
- Compare against XGBoost or LightGBM on the same validation data before choosing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- catboost is the official package with CatBoostClassifier and CatBoostRegressor and CatBoostRanker and Pool.
- scikit-learn provides the splitting and metrics and cross-validation tools used around CatBoost.
- SHAP values are built in through model.get_feature_importance(type='ShapValues').

### 8.2 Frameworks

CatBoost follows the scikit-learn fit and predict interface so it can sit at the end of a scikit-learn Pipeline. Pass cat_features as column names and keep earlier pipeline steps from converting those columns to numbers.

### 8.3 Tools

catboost.cv runs cross-validation on a Pool with early stopping. CatBoost's built in grid_search and randomized_search methods tune parameters. A catboost_info folder and plot=True in Jupyter show training curves.

### 8.4 When to use each

Use CatBoost when a classification dataset has many categorical columns especially high cardinality ones or when you want strong results with little tuning. Use LightGBM when training speed on very large numeric data matters most. This closes Module 11 on Classification Algorithms. The next module moves into Clustering Algorithms starting with K-Means.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles categorical features with leakage safe ordered target statistics.
- Strong results with default parameters on many tabular problems.
- Fast prediction thanks to symmetric trees.
- Built in support for GPU training and SHAP values and class weights.

### 9.2 Drawbacks

- Can train more slowly than LightGBM on very large purely numeric datasets.
- Ordered boosting mode is noticeably slower when enabled.
- The .cbm model format and internal encodings need the catboost library at serving time.

### 9.3 Trade-offs

CatBoost offers excellent native categorical support for classification. But it trades away some of the raw speed advantage LightGBM provides on very large purely numeric datasets.

### 9.4 Common mistakes

- One-hot or label encoding categorical columns before passing them to CatBoost which throws away its main advantage.
- Forgetting to list an integer coded category such as a pincode in cat_features so it is treated as a number.
- Training without a validation set and using the default 1000 iterations blindly.
- Judging an imbalanced churn model by accuracy alone.

---

## 10. Best Practices

### 10.1 Industry standards

Declare categorical columns explicitly with cat_features and keep the same column names and types between training and serving.

### 10.2 Optimization techniques

Tune depth (usually 4 to 10) and learning_rate and l2_leaf_reg with early stopping. Try one_hot_max_size for columns with only a few values.

### 10.3 Performance recommendations

Set thread_count to the cores you have and use task_type='GPU' for large datasets. Drop columns that are just unique IDs because they add memory cost and no signal.

---

## 11. Real Company Usage

### 11.1 Yandex

Yandex developed CatBoost and open sourced it in July 2017 under the Apache 2.0 licence. It replaced the earlier MatrixNet boosting system in many Yandex services.

### 11.2 NeurIPS 2018 paper

The paper CatBoost: unbiased boosting with categorical features by Liudmila Prokhorenkova and colleagues at Yandex was published at NeurIPS 2018. It explains ordered target statistics and ordered boosting.

### 11.3 Amazon SageMaker

Amazon SageMaker offers CatBoost as a built in algorithm for tabular classification and regression alongside LightGBM and XGBoost.

### 11.4 Apache Spark

CatBoost provides an official package for Apache Spark so teams can train on data spread across a cluster.

### 11.5 Production architecture

Production classification pipelines with heavy categorical data often feed raw columns straight into CatBoost. They save the .cbm model together with the list of categorical columns and the chosen probability threshold so serving code passes the same columns in the same form.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a CatBoost classifier on a real dataset with categorical features and compare it against a manually encoded alternative.

### 12.2 Step-by-step implementation

1. Load a classification dataset with both numeric and categorical features such as a telecom churn or loan default dataset.
2. Split it into train and validation and test sets with stratify.
3. Fit a CatBoostClassifier with cat_features and early stopping on the validation set.
4. Fit a HistGradientBoostingClassifier (or XGBoost if installed) on one-hot encoded data.
5. Compare test AUC and training time and the amount of preprocessing code each needed.

### 12.3 Production-ready approach

A production-ready approach declares categorical columns explicitly validates key hyperparameters through cross-validation and confirms performance before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is leaving an integer coded category such as a pincode or plan ID out of cat_features. CatBoost then treats it as a number and splits on meaningless thresholds like pincode below 452001. Text columns left out raise a CatBoostError instead.

### 13.2 Debugging techniques

If results look odd print model.get_cat_feature_indices() to confirm which columns were treated as categorical. Check get_feature_importance and get_best_iteration and compare training and validation curves for overfitting.

### 13.3 Monitoring

Monitor the share of unseen categories in live data such as a new city launch. CatBoost handles an unseen category with the prior value but a large share of them means the model needs retraining.

### 13.4 Logging

Log the declared categorical features and other key hyperparameters for each CatBoost model version.

### 13.5 Security

Load .cbm files only from trusted storage. Target statistics are computed from training labels so a saved model carries aggregate information about your customers. Treat model files with the same access control as the data.

### 13.6 Cost optimization

Avoiding a separate manual encoding pipeline stage can meaningfully simplify and reduce the overall cost of a production classification pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- CatBoost handles categorical features natively using ordered target statistics that avoid target leakage.
- Its default trees are symmetric and ordered boosting is an optional slower mode.
- It is especially valuable for classification datasets with many important categorical features.

### 14.2 Important points to remember

- Always declare categorical columns using cat_features.
- Use a validation set with early stopping.
- Compare against XGBoost and LightGBM on the same split to confirm the best fit.

### 14.3 Quick revision

CatBoost for classification natively handles categorical features without manual encoding making it especially valuable for categorical-rich classification data. This closes Module 11 on Classification Algorithms. The next module moves into Clustering Algorithms.

