# CatBoost Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/catboost-regression

The previous lesson covered LightGBM optimized for raw speed and scale. This final lesson of the module covers CatBoost a boosting implementation optimized specifically for handling categorical features well.

![Gradient boosting that handles categorical features natively without manual encoding as in CatBoost](../images/catboost-regression/1785841920016-537093187.png)

*This is exactly what CatBoost regression offers: strong performance with categorical features handled automatically.*

---

## 1. Introduction

### 1.1 What is it?

CatBoost is an open source gradient boosting library from Yandex. Its name comes from Categorical Boosting. It turns categorical columns into numbers inside training using ordered target statistics which avoid target leakage. It also builds symmetric trees where every node at the same depth uses the same split.

### 1.2 Why does it exist?

Older boosting tools needed categorical columns encoded before training. One-hot encoding explodes the column count for features like locality or product ID. Plain target encoding leaks the target and overfits as you saw in Module 6. CatBoost was built to use categorical data directly and safely. Today XGBoost and LightGBM and scikit-learn's HistGradientBoosting also offer native categorical support but CatBoost's leakage-safe encoding remains its signature feature.

### 1.3 Why should you learn it?

Indian business data is full of categorical columns such as city and pincode and seller and payment mode. CatBoost often gives strong results on such data with default settings and little preprocessing. That makes it a valuable tool next to XGBoost and LightGBM.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A translator who understands multiple languages natively without needing every sentence pre-translated first mirrors exactly how CatBoost understands categorical features natively without needing manual encoding beforehand.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a dataset with many categorical columns like city and product category and payment method. They want to avoid building and maintaining the encoding steps covered in Module 6. CatBoost takes these columns directly as text and handles the encoding inside training.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without safe built-in encoding teams must choose an encoding for every categorical column and make sure target-based encodings never see the row they are encoding. Getting this wrong leaks the target and gives a model that looks great in validation and fails in production.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CatBoost | Categorical Boosting. A gradient boosting library from Yandex with built-in categorical handling |
| Ordered target statistics | Encode a category for one row using only the target values of earlier rows in a random order. The row's own target is never used |
| Ordered boosting | An optional training mode that computes residuals for each row with a model that never saw that row. Enable it with boosting_type="Ordered" |
| Symmetric tree | Also called an oblivious tree. Every node at the same depth uses the same feature and threshold. This is CatBoost's default tree shape |
| cat_features | The list of columns CatBoost should treat as categorical |

### 3.2 Fundamental principles

Normal target encoding replaces a category with the average target of all rows in that category including the current row. That leaks the answer into the feature. CatBoost shuffles the rows and encodes each row using only the rows that come before it. This is similar in spirit to the target encoding covered in Module 6 but built in and leakage safe.

![Other boosting methods needing manual encoding first but CatBoost handling categories natively and automatically](../images/catboost-regression/1785746349271-131402254.png)

*This native categorical support is exactly what distinguishes CatBoost from XGBoost and LightGBM.*

### 3.3 Important components

- Native categorical support through cat_features with ordered target statistics.
- Automatic combinations of categorical features such as city with furnishing.
- Symmetric trees which are fast to evaluate and act as a regulariser.
- Optional ordered boosting for small datasets where prediction shift matters most.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify which columns are categorical and keep them as strings or integers.
> - Pass their names in cat_features. CatBoost does not detect them on its own.
> - Train with a validation set and early_stopping_rounds.
> - Tune depth and learning_rate and l2_leaf_reg with cross-validation.

### 4.2 Internal processing

![An ordered boosting technique and careful internal data ordering together reducing a subtle overfitting risk](../images/catboost-regression/1785746350840-575052371.png)

*This careful internal handling is part of what makes CatBoost particularly reliable even with less manual tuning.*

### 4.3 Data flow

Raw categorical and numeric features go into CatBoost. For each tree it computes ordered target statistics for the categorical columns and their combinations. Then it builds a symmetric tree on those numbers and the numeric features.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered predicting numeric values through a wide range of regression techniques. The next module shifts focus to predicting categories instead through classification algorithms.

![This module covering predicting numeric values with the next module covering predicting categories instead](../images/catboost-regression/1785746352257-69138007.png)

*Having thoroughly covered regression the course now moves into the equally important world of classification.*

### 5.2 Component interaction

- CatBoost implements the same Gradient Boosting idea covered earlier in this module.
- Its ordered target statistics are a leakage safe form of the target encoding covered in Module 6.
- The next module covers classification versions of XGBoost LightGBM and CatBoost as well.

### 5.3 Scalability considerations

CatBoost trains on all CPU cores and has strong GPU support. On large purely numeric data LightGBM is often faster to train. Symmetric trees make CatBoost very fast at prediction time which helps low latency serving.

### 5.4 Where it fits in production

Production systems with many categorical features often choose CatBoost to remove a separate encoding stage. It saves models in its own .cbm format and can also export to ONNX and other formats.

---

## 6. Examples

### 6.1 Beginner example

Fit CatBoost on a tiny table of flats with a raw text city column. First try without cat_features and then with it.

```python
import pandas as pd
from catboost import CatBoostRegressor

data = pd.DataFrame({
    "city": ["Mumbai", "Pune", "Mumbai", "Indore", "Pune", "Indore", "Mumbai", "Pune"],
    "area_sqft": [600, 800, 900, 1000, 1200, 1500, 1100, 700],
    "price_lakh": [95, 60, 140, 45, 85, 65, 170, 52]
})
X = data[["city", "area_sqft"]]
y = data["price_lakh"]

try:
    CatBoostRegressor(iterations=50, verbose=False, allow_writing_files=False).fit(X, y)
except Exception as error:
    print("Without cat_features:", type(error).__name__)

model = CatBoostRegressor(iterations=200, depth=2, learning_rate=0.1, cat_features=["city"], verbose=False, random_seed=0, allow_writing_files=False)
model.fit(X, y)
new_flats = pd.DataFrame({"city": ["Mumbai", "Indore"], "area_sqft": [1000, 1000]})
print("1000 sq ft in Mumbai and Indore:", model.predict(new_flats).round(1))
```

Without cat_features CatBoost raises a CatBoostError because it cannot treat the text city column as a number. With cat_features=["city"] it trains and predicts 137.8 lakh for a 1000 sq ft flat in Mumbai and 44.9 lakh for the same flat in Indore. No encoding code was written at all.

### 6.2 Intermediate example

Compare CatBoost's native handling of a 300 value locality column against XGBoost with one-hot encoding on the same data.

```python
import numpy as np
import pandas as pd
import xgboost as xgb
from catboost import CatBoostRegressor
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error

rng = np.random.default_rng(0)
n = 4000
localities = [f"locality_{i}" for i in range(300)]
locality_premium = dict(zip(localities, rng.normal(0, 15, 300)))
data = pd.DataFrame({
    "locality": rng.choice(localities, n),
    "area_sqft": rng.uniform(400, 2500, n),
})
data["price_lakh"] = data["locality"].map(locality_premium) + 0.04 * data["area_sqft"] + rng.normal(0, 5, n)

X = data[["locality", "area_sqft"]]
y = data["price_lakh"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0)

cat = CatBoostRegressor(iterations=1000, learning_rate=0.05, cat_features=["locality"], verbose=False, random_seed=0, allow_writing_files=False)
cat.fit(X_train, y_train)
print(f"CatBoost native categories: test MAE = {mean_absolute_error(y_test, cat.predict(X_test)):.2f}")

X_train_oh = pd.get_dummies(X_train, columns=["locality"])
X_test_oh = pd.get_dummies(X_test, columns=["locality"]).reindex(columns=X_train_oh.columns, fill_value=False)
xgbm = xgb.XGBRegressor(n_estimators=1000, learning_rate=0.05, max_depth=6, random_state=0)
xgbm.fit(X_train_oh, y_train)
print(f"XGBoost with one-hot ({X_train_oh.shape[1]} columns): test MAE = {mean_absolute_error(y_test, xgbm.predict(X_test_oh)):.2f}")
```

This prints a test MAE of 6.36 for CatBoost and 6.18 for XGBoost with one-hot encoding. One-hot encoding needed 301 columns while CatBoost worked on the original 2 columns. Here one-hot encoding won by a small margin. Native handling saves work and avoids leakage but it is not a guaranteed accuracy win so always compare on your own data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Yandex built CatBoost for its own products and open sourced it in 2017. It has been used across Yandex services including search ranking and weather forecasting where many inputs are categorical.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on 5000 synthetic flats with two categorical columns. It uses Pool objects and a validation set with early stopping and saves the model in CatBoost's own format.

```python
import numpy as np
import pandas as pd
from catboost import CatBoostRegressor, Pool
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error

rng = np.random.default_rng(42)
n = 5000
city_premium = {"Mumbai": 40, "Bengaluru": 25, "Pune": 15, "Indore": 0, "Jaipur": 5}
data = pd.DataFrame({
    "city": rng.choice(list(city_premium), n),
    "furnishing": rng.choice(["unfurnished", "semi", "full"], n),
    "area_sqft": rng.uniform(400, 2500, n),
    "building_age": rng.uniform(0, 30, n),
})
data["price_lakh"] = (
    data["city"].map(city_premium)
    + data["furnishing"].map({"unfurnished": 0, "semi": 3, "full": 6})
    + 0.04 * data["area_sqft"]
    - 0.5 * data["building_age"]
    + rng.normal(0, 5, n)
)

X = data.drop(columns="price_lakh")
y = data["price_lakh"]
cat_cols = ["city", "furnishing"]
X_train, X_rest, y_train, y_rest = train_test_split(X, y, test_size=0.3, random_state=0)
X_val, X_test, y_val, y_test = train_test_split(X_rest, y_rest, test_size=0.5, random_state=0)

train_pool = Pool(X_train, y_train, cat_features=cat_cols)
val_pool = Pool(X_val, y_val, cat_features=cat_cols)

model = CatBoostRegressor(
    iterations=3000,
    learning_rate=0.05,
    depth=6,
    loss_function="RMSE",
    random_seed=0,
    verbose=False,
    allow_writing_files=False,
)
model.fit(train_pool, eval_set=val_pool, early_stopping_rounds=100)

pred = model.predict(Pool(X_test, cat_features=cat_cols))
print(f"Best iteration: {model.get_best_iteration()}")
print(f"Test MAE: {mean_absolute_error(y_test, pred):.2f} lakh")
for name, score in zip(X.columns, model.get_feature_importance()):
    print(f"{name}: {score:.1f}")
model.save_model("flat_price.cbm")
```

Running this prints a best iteration of 354 and a test MAE of 4.10 lakh. The feature importances are 33.1 for city and 1.4 for furnishing and 59.4 for area_sqft and 6.0 for building_age. CatBoost's importances add up to 100.

### 7.2 Code explanation

- Pool bundles the features and target and cat_features into one object that CatBoost uses for training and evaluation.
- cat_features tells CatBoost which columns are categorical. Text columns not listed here cause an error.
- eval_set with early_stopping_rounds=100 stops training when the validation RMSE has not improved for 100 iterations.
- allow_writing_files=False stops CatBoost from creating a catboost_info folder of training logs.
- save_model writes the model in CatBoost's .cbm format.

### 7.3 Best coding practices

- Always list categorical columns in cat_features. CatBoost does not detect them automatically.
- Keep categorical columns as strings or integers. Do not one-hot encode them first.
- Compare CatBoost against XGBoost or LightGBM on the same validation data before choosing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- catboost the official Python package with CatBoostRegressor CatBoostClassifier and CatBoostRanker.
- scikit-learn for splitting data and cross-validation which work with CatBoost's estimators.

### 8.2 Frameworks

CatBoostRegressor follows the scikit-learn estimator interface so it fits inside Pipelines and GridSearchCV. CatBoost also has an Apache Spark package for distributed training.

### 8.3 Tools

The catboost.cv function runs cross-validation on a Pool. CatBoost also ships grid_search and randomized_search methods on its models.

### 8.4 When to use each

Use CatBoost specifically when a dataset has many categorical features that would otherwise require extensive manual encoding. This closes Module 10 on Regression Algorithms. The next module moves into Classification Algorithms.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles categorical features natively with leakage safe ordered target statistics.
- Strong results with default settings including an automatically chosen learning rate when you do not set one.
- Symmetric trees give very fast predictions.

### 9.2 Drawbacks

- Can train more slowly than LightGBM on very large purely numeric datasets.
- Its internals such as ordered statistics and symmetric trees take more effort to understand fully.

### 9.3 Trade-offs

CatBoost offers excellent native categorical support. But it trades away some of the raw speed advantage LightGBM provides on very large purely numeric datasets.

### 9.4 Common mistakes

- One-hot or label encoding categorical columns before passing them to CatBoost and losing its built-in advantage.
- Forgetting cat_features. Text columns then raise an error and integer coded categories are silently treated as numbers.
- Leaving the catboost_info folder to fill up disk on training servers.

---

## 10. Best Practices

### 10.1 Industry standards

Always list categorical columns in cat_features and keep them unencoded.

### 10.2 Optimization techniques

Compare CatBoost against XGBoost or LightGBM with manual encoding to confirm which approach performs better for a specific dataset.

### 10.3 Performance recommendations

Reserve CatBoost specifically for datasets with many genuinely important categorical features.

---

## 11. Real Company Usage

### 11.1 Yandex

Yandex developed CatBoost and open sourced it in July 2017. It replaced Yandex's earlier MatrixNet boosting system in many of its services.

### 11.2 NeurIPS 2018 paper

The paper CatBoost: unbiased boosting with categorical features by Liudmila Prokhorenkova and colleagues at Yandex was published at NeurIPS 2018. It explains ordered target statistics and ordered boosting.

### 11.3 Amazon

Amazon SageMaker offers CatBoost as a built-in algorithm for tabular classification and regression alongside LightGBM and XGBoost.

### 11.4 Apache Spark

CatBoost provides an official package for Apache Spark so teams can train on data spread across a cluster.

### 11.5 Production architecture

Production pipelines with heavy categorical data often feed raw columns straight into CatBoost. They save the .cbm model with the list of categorical columns so serving code passes the same columns in the same form.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a CatBoost regression model on a real dataset with categorical features and compare it against a manually encoded alternative.

### 12.2 Step-by-step implementation

1. Load a dataset with both numeric and categorical features.
2. Fit a CatBoostRegressor declaring the categorical columns directly.
3. Fit an XGBRegressor with manually one-hot encoded categorical features for comparison.
4. Compare their accuracy and preprocessing effort required.

### 12.3 Production-ready approach

A production-ready approach declares categorical columns explicitly validates key hyperparameters through cross-validation and confirms performance before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to list a categorical column in cat_features. A text column then raises an error but an integer coded column such as a pincode is silently treated as a number. The model then learns meaningless rules such as pincode above 450000.

### 13.2 Debugging techniques

If CatBoost results look unexpected print model.get_cat_feature_indices() to confirm which columns were treated as categorical. Then check the validation curve to make sure early stopping worked.

### 13.3 Monitoring

Monitor prediction performance over time since category distributions can shift as new data arrives.

### 13.4 Logging

Log the declared categorical features and other key hyperparameters for each CatBoost model version.

### 13.5 Security

Save models in CatBoost's .cbm format with save_model instead of pickle. Loading pickle files can run code so load them only from trusted sources. Also remember that categorical statistics are built from training targets so treat the model file as sensitive when the targets are private.

### 13.6 Cost optimization

Avoiding a separate manual encoding pipeline stage can meaningfully simplify and reduce the overall cost of a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- CatBoost handles categorical features natively using leakage safe ordered target statistics.
- It builds symmetric trees by default and can use ordered boosting.
- It is especially useful for datasets with many categorical features.

### 14.2 Important points to remember

- Always list categorical columns in cat_features.
- Use a validation set with early stopping.
- Compare against XGBoost and LightGBM on your own data.

### 14.3 Quick revision

CatBoost natively handles categorical features without manual encoding making it especially valuable for datasets rich in categorical data. This closes Module 10 on Regression Algorithms. The next module moves into Classification Algorithms.

