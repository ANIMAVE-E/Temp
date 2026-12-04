# LightGBM

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/lightgbm

The previous lesson covered XGBoost a proven and widely adopted boosting library. This lesson covers LightGBM for classification. It was built by Microsoft Research for even greater speed and lower memory use on very large labelled datasets.

![Gradient boosting with trees grown leaf by leaf for very fast training as in LightGBM](../images/lightgbm/1785841991742-414251533.png)

*This is exactly what LightGBM does differently: it grows trees leaf by leaf making it especially fast on large datasets.*

---

## 1. Introduction

### 1.1 What is it?

LightGBM is an open source gradient boosting library for decision trees. For classification it builds trees one after another to reduce log loss just like XGBoost. Its main differences are how it grows each tree and how it cuts down the work needed to find splits. Guolin Ke and colleagues at Microsoft described it in their 2017 NeurIPS paper.

### 1.2 Why does it exist?

On tens of millions of rows even well optimised boosting spends most of its time scanning every row and every feature to find splits. LightGBM exists to cut that work. The paper reports training up to 20 times faster than a conventional gradient boosting implementation with almost the same accuracy.

### 1.3 Why should you learn it?

LightGBM is a practical choice whenever a classification project has a lot of tabular data and you need to retrain often. It also handles categorical columns natively and is one of the libraries you will see most often in tabular ML code at companies and on Kaggle.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Picture a construction crew building a housing society on a tight deadline. A level wise crew finishes every floor of every tower before starting the next floor. A leaf wise crew looks at which unfinished tower will give the most usable flats next and works there first. LightGBM is the leaf wise crew. You saw this analogy in the LightGBM regression lesson of Module 10 and the same idea now predicts a class.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery app has millions of labelled orders and wants a model that flags fraudulent refund claims. The data scientists want to try many feature ideas in a day. Even XGBoost takes too long per run at this size. LightGBM trains faster and uses less memory so each experiment finishes in minutes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a faster library the team would sample their data down to fit the time budget. That throws away rare fraud cases that the model most needs to see. LightGBM lets them train on the full data instead.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Leaf-wise growth | Growing a tree by always splitting the leaf that reduces the loss the most. Trees become deep and uneven |
| num_leaves | The maximum number of leaves in one tree. The main complexity control in LightGBM (default 31) |
| Histogram-based splitting | Grouping continuous values into bins (255 by default) so split search is fast |
| GOSS | Gradient-based One-Side Sampling. Keeps rows with large gradients and samples the rest |
| EFB | Exclusive Feature Bundling. Packs sparse features that are rarely non zero together into one feature |
| Class imbalance handling | Options like is_unbalance scale_pos_weight and class_weight that give more weight to the rare class |

### 3.2 Fundamental principles

LightGBM uses the same leaf wise growth covered for regression in Module 10. A level wise tree splits every node at the current depth. A leaf wise tree looks at all current leaves and splits only the one with the largest loss reduction. For the same number of leaves this usually reaches a lower loss. The price is that trees can become very deep in one branch which is why num_leaves max_depth and min_child_samples need care.

Two tricks from the LightGBM paper reduce work further. GOSS keeps every row with a large gradient (rows the model still gets badly wrong) and only a random sample of the well fitted rows. EFB notices sparse features that are almost never non zero together such as one hot columns and stores them as one feature. Both cut the rows or columns scanned without changing the result much.

![XGBoost growing trees level by level and LightGBM growing trees leaf by leaf the same growth strategy difference as regression](../images/lightgbm/1785747290408-779114112.png)

*This is exactly the same core distinction covered previously now applied specifically to classification problems.*

### 3.3 Important components

- Leaf-wise tree growth that always splits the most useful leaf first.
- Histogram-based splitting that bins each feature once so finding the best split is quick. XGBoost now uses histograms by default too.
- GOSS and EFB which cut the number of rows and features scanned per split. GOSS is switched on with data_sample_strategy set to goss.
- Native categorical support through the pandas category dtype or the categorical_feature argument.
- Built-in class imbalance options that connect to the class weighting lesson in Module 7.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Prepare your labelled data. Convert text columns to the pandas category dtype so LightGBM can split on them directly.
> - Choose starting values for learning_rate num_leaves and min_child_samples.
> - Train the classifier with a validation set and the early_stopping callback.
> - Validate using cross validation and watch the gap between training and validation loss.

### 4.2 Internal processing

![Millions of labeled examples training quickly with LightGBM leading to faster iteration during experimentation](../images/lightgbm/1785747291796-91311765.png)

*This training speed advantage becomes especially valuable during rapid experimentation on very large classification datasets.*

### 4.3 Data flow

Each feature is binned into a histogram once. For every new tree LightGBM computes gradients for each row and builds gradient histograms per leaf. It finds the best split of the best leaf and repeats until the tree has num_leaves leaves. The scores are summed in log odds and the sigmoid turns them into the probabilities that predict_proba returns.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a variant optimized for raw speed at classification scale. The next lesson covers CatBoost optimized specifically for handling categorical classification features well.

![This lesson covering optimized for raw speed at classification scale with the next lesson covering optimized for categorical classification features](../images/lightgbm/1785747293322-255987831.png)

*Having covered the speed-focused variant for classification the next lesson introduces one focused on a different practical strength.*

### 5.2 Component interaction

- LightGBM for classification mirrors the exact same leaf-wise growth strategy covered for regression in Module 10.
- Its class imbalance handling connects directly to the resampling and weighting techniques covered in Module 7.
- CatBoost covered next offers yet another optimized variant with its own particular classification strengths.

### 5.3 Scalability considerations

LightGBM is designed to scale to very large labelled datasets. On a single machine it often trains faster and uses less memory than XGBoost at that scale. It also supports GPU training and distributed training through Dask and through SynapseML on Spark.

### 5.4 Where it fits in production

Production classification systems with very large tabular data often choose LightGBM for faster retraining. The trained booster is saved as a text model file with booster_.save_model and loaded by the scoring service.

---

## 6. Examples

### 6.1 Beginner example

Train XGBoost and LightGBM with similar settings on 20000 synthetic rows. verbose set to -1 hides LightGBM's training log.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score
import lightgbm as lgb
import xgboost as xgb

X, y = make_classification(n_samples=20000, n_features=20, n_informative=8, random_state=42)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42)

xgb_model = xgb.XGBClassifier(n_estimators=200, learning_rate=0.1, max_depth=6, random_state=42)
xgb_model.fit(X_train, y_train)

lgb_model = lgb.LGBMClassifier(n_estimators=200, learning_rate=0.1, num_leaves=31, random_state=42, verbose=-1)
lgb_model.fit(X_train, y_train)

print("XGBoost accuracy:", round(accuracy_score(y_test, xgb_model.predict(X_test)), 3))
print("LightGBM accuracy:", round(accuracy_score(y_test, lgb_model.predict(X_test)), 3))
print("Leaves in first LightGBM tree:", lgb_model.booster_.dump_model()["tree_info"][0]["num_leaves"])
```

Output:

```text
XGBoost accuracy: 0.957
LightGBM accuracy: 0.959
Leaves in first LightGBM tree: 31
```

Accuracy is almost the same. The first LightGBM tree has exactly 31 leaves because it keeps splitting the best leaf until it hits num_leaves. The speed difference grows with data size so time both on a few million rows to see it clearly.

### 6.2 Intermediate example

Grow trees with different num_leaves on a small noisy dataset and compare training and validation log loss. min_child_samples is lowered to 5 here so the overfitting is easy to see.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.metrics import log_loss
import lightgbm as lgb

X, y = make_classification(n_samples=2000, n_features=20, n_informative=5, flip_y=0.1, random_state=7)
X_train, X_val, y_train, y_val = train_test_split(X, y, test_size=0.3, random_state=7)

for num_leaves, max_depth in [(7, -1), (31, -1), (255, -1), (255, 4)]:
    model = lgb.LGBMClassifier(
        n_estimators=300,
        learning_rate=0.1,
        num_leaves=num_leaves,
        max_depth=max_depth,
        min_child_samples=5,
        random_state=7,
        verbose=-1,
    )
    model.fit(X_train, y_train)
    train_loss = log_loss(y_train, model.predict_proba(X_train)[:, 1])
    val_loss = log_loss(y_val, model.predict_proba(X_val)[:, 1])
    print(f"num_leaves={num_leaves:>3} max_depth={max_depth:>2} train_logloss={train_loss:.3f} val_logloss={val_loss:.3f}")
```

Output:

```text
num_leaves=  7 max_depth=-1 train_logloss=0.046 val_logloss=0.320
num_leaves= 31 max_depth=-1 train_logloss=0.000 val_logloss=0.648
num_leaves=255 max_depth=-1 train_logloss=0.000 val_logloss=0.699
num_leaves=255 max_depth= 4 train_logloss=0.016 val_logloss=0.376
```

With 31 or 255 leaves the training loss reaches almost zero while validation loss is much worse. The model has memorised noise. Fewer leaves or a depth limit of 4 gives a far better validation score. This is the main tuning lesson for LightGBM on small data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Online advertising click prediction is a classic use of fast boosted trees. These systems log billions of impressions with a clicked or not clicked label and must retrain often as campaigns change. Fast libraries like LightGBM make frequent retraining on that much data practical.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on a synthetic fraud dataset of 20000 transactions. It includes a categorical city column and uses early stopping on a validation set.

```python
import numpy as np
import pandas as pd
import lightgbm as lgb
from sklearn.model_selection import train_test_split
from sklearn.metrics import roc_auc_score, average_precision_score

rng = np.random.default_rng(42)
n = 20000
cities = np.array(["Mumbai", "Delhi", "Bengaluru", "Indore", "Patna"])
data = pd.DataFrame({
    "amount": rng.lognormal(7, 1, n),
    "hour": rng.integers(0, 24, n),
    "account_age_days": rng.integers(1, 2000, n),
    "city": pd.Categorical(rng.choice(cities, n)),
})
risk = (
    0.0006 * data["amount"]
    + 2.0 * (data["hour"] < 5)
    - 0.003 * data["account_age_days"]
    + 1.0 * (data["city"] == "Patna")
    - 2.5
)
data["is_fraud"] = (rng.random(n) < 1 / (1 + np.exp(-risk))).astype(int)

X = data.drop(columns="is_fraud")
y = data["is_fraud"]
X_train, X_val, y_train, y_val = train_test_split(X, y, test_size=0.25, stratify=y, random_state=42)

model = lgb.LGBMClassifier(
    n_estimators=2000,
    learning_rate=0.05,
    num_leaves=31,
    min_child_samples=50,
    subsample=0.8,
    subsample_freq=1,
    colsample_bytree=0.8,
    random_state=42,
    verbose=-1,
)
model.fit(
    X_train,
    y_train,
    eval_X=X_val,
    eval_y=y_val,
    callbacks=[lgb.early_stopping(100, verbose=False)],
)

proba = model.predict_proba(X_val)[:, 1]
print("Fraud rate:", round(y.mean(), 3))
print("Best iteration:", model.best_iteration_)
print("Validation ROC AUC:", round(roc_auc_score(y_val, proba), 3))
print("Validation average precision:", round(average_precision_score(y_val, proba), 3))
print("Top features by split count:")
print(pd.Series(model.feature_importances_, index=X.columns).sort_values(ascending=False))
```

Output:

```text
Fraud rate: 0.097
Best iteration: 101
Validation ROC AUC: 0.905
Validation average precision: 0.625
Top features by split count:
account_age_days    1154
amount              1122
hour                 592
city                 162
dtype: int32
```

Early stopping picked about 100 trees out of the 2000 allowed. The city column was used in splits without any encoding step. Amount and account age carry most of the signal as designed in the synthetic data.

### 7.2 Code explanation

- LGBMClassifier uses the familiar scikit-learn style fit predict and predict_proba methods.
- The city column has the pandas category dtype so LightGBM splits on it directly without one hot encoding.
- lgb.early_stopping(100) stops training when validation log loss has not improved for 100 rounds. best_iteration_ is the best round and prediction uses it automatically.
- eval_X and eval_y pass the validation data. Older LightGBM versions use eval_set=[(X_val, y_val)] which still works but now shows a deprecation warning.
- subsample needs subsample_freq set to 1 or higher or row sampling never happens.
- Average precision is reported next to ROC AUC because only about 10 percent of rows are fraud and it focuses on the rare class.

### 7.3 Best coding practices

- Watch num_leaves carefully since leaf wise growth can overfit more easily than level wise growth on small datasets.
- Keep num_leaves below 2 to the power max_depth when you set both. Otherwise max_depth becomes the real limit.
- Use early stopping with a validation set to avoid unnecessary extra training rounds.
- Set verbose to -1 in notebooks to hide the per tree warnings LightGBM prints.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- lightgbm the official Python package providing LGBMClassifier and the lower level lgb.train API.
- scikit-learn providing train_test_split cross validation and metrics used with LightGBM.
- SynapseML which runs LightGBM on Apache Spark clusters.
- Optuna which has a dedicated LightGBM tuner and is covered in Module 19.

### 8.2 Frameworks

LightGBM integrates smoothly into scikit-learn Pipelines thanks to its compatible interface.

### 8.3 Tools

lgb.cv runs k fold cross validation with the native API. lgb.plot_importance and the feature_importances_ attribute show which features the trees use most.

### 8.4 When to use each

Use LightGBM specifically when training speed on very large classification datasets is a genuine priority. The next lesson covers CatBoost optimized for handling categorical features well.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Often trains faster than XGBoost on very large classification datasets.
- Uses memory efficiently thanks to histogram based splitting and feature bundling.
- Handles categorical columns and missing values natively.

### 9.2 Drawbacks

- Its leaf wise growth can overfit more easily on smaller datasets if not carefully tuned.
- Requires careful attention to num_leaves min_child_samples and depth settings together.
- Default min_child_samples of 20 means it cannot split at all on toy datasets with only a few rows.

### 9.3 Trade-offs

LightGBM offers excellent speed at large classification scale. In return its deep uneven trees need closer tuning than XGBoost's default depth wise trees to avoid overfitting.

### 9.4 Common mistakes

- Using a very high num_leaves value on a small classification dataset causing significant overfitting.
- Setting subsample below 1 without subsample_freq so no row sampling actually happens.
- Testing LightGBM on five or six rows and seeing the same prediction for every row because no leaf can reach min_child_samples.

---

## 10. Best Practices

### 10.1 Industry standards

Tune num_leaves and min_child_samples together. A common start is num_leaves between 15 and 63 with min_child_samples between 20 and 100 and learning_rate around 0.05.

### 10.2 Optimization techniques

Use early stopping with a held-out validation set to avoid unnecessary extra training rounds.

### 10.3 Performance recommendations

Reserve LightGBM specifically for larger classification datasets where its training speed genuinely matters.

---

## 11. Real Company Usage

### 11.1 Microsoft

LightGBM was created at Microsoft Research and is maintained as an open source project on GitHub. Microsoft's SynapseML library brings it to Apache Spark for distributed training.

### 11.2 Kaggle competitions

LightGBM is one of the most common libraries in strong tabular solutions on Kaggle because fast training allows many more feature experiments in the same time.

### 11.3 Amazon SageMaker

Amazon SageMaker offers LightGBM as a built in algorithm for tabular classification and regression next to XGBoost and CatBoost.

### 11.4 Online advertising and ranking

Click prediction and ranking teams across the ad tech industry commonly use fast gradient boosted trees. LightGBM also has a lambdarank objective for learning to rank tasks.

### 11.5 Production architecture

Pipelines with very large labelled datasets often pick LightGBM for frequent retraining. The model file is versioned in a registry and loaded by a batch or real time scoring service.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a LightGBM classifier on a real dataset and compare its training speed against XGBoost.

### 12.2 Step-by-step implementation

1. Load a labelled classification dataset with several numeric features or create one with make_classification.
2. Fit both an XGBClassifier and an LGBMClassifier with similar settings.
3. Compare their training time with time.perf_counter and their test accuracy.
4. Tune LightGBM's num_leaves and min_child_samples to control overfitting.

### 12.3 Production-ready approach

A production-ready approach validates num_leaves and depth limits through cross-validation using early stopping to avoid unnecessary training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using a very high num_leaves value on a smaller classification dataset. Training loss drops to almost zero while validation loss rises as the 6.2 example shows.

### 13.2 Debugging techniques

If a LightGBM classifier overfits reduce num_leaves or set a max_depth. Raising min_child_samples and adding reg_lambda also help.

### 13.3 Monitoring

Monitor training and validation performance together during tuning watching for signs of overfitting from leaf-wise growth.

### 13.4 Logging

Log num_leaves learning rate and other key hyperparameters for each LightGBM model version.

### 13.5 Security

Load model files only from trusted locations and prefer the text model format from save_model over pickle. Unpickling a file can run arbitrary code.

### 13.6 Cost optimization

LightGBM's speed and memory efficiency directly reduce compute costs for very large-scale classification training workloads.

---

## 14. Summary

### 14.1 Key takeaways

- LightGBM classification is optimized for speed on very large labeled datasets.
- Its leaf-wise tree growth strategy differs from XGBoost's level-wise approach.
- It can overfit more easily on smaller datasets if not tuned carefully.

### 14.2 Important points to remember

- Carefully tune num_leaves and depth together especially on smaller data.
- Reserve LightGBM specifically for larger-scale classification datasets.
- Use early stopping to avoid unnecessary training.

### 14.3 Quick revision

LightGBM for classification is optimized for speed and memory efficiency on very large labeled datasets using a distinctive leaf-wise growth strategy. The next lesson covers CatBoost optimized for handling categorical classification features well.

