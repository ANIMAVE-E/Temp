# Decision Tree Regression

*AI Engineer › Machine Learning Fundamentals › Regression Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/decision-tree-regression

The previous lesson covered Support Vector Regression a margin-based kernel-driven approach. This lesson introduces a genuinely different family: decision-based split-driven modeling through Decision Tree Regression.

![Training data split into regions by simple rules each region predicting a constant value](../images/decision-tree-regression/1785841912598-359862472.png)

*This is exactly what decision tree regression does: it splits data into regions and predicts a constant value for each one.*

---

## 1. Introduction

### 1.1 What is it?

Decision Tree Regression predicts a number by asking a chain of yes or no questions about the features such as "is the area above 1200 sq ft?". Each question sends a row left or right. The row finally lands in a leaf and the prediction is the average target value of the training rows in that leaf.

### 1.2 Why does it exist?

Some relationships are easier to describe as rules than as one formula. Price may jump when a flat is within 2 km of a metro station and stay flat otherwise. A straight line cannot show a jump like that but a single split can. Trees also handle interactions between features without you creating interaction features by hand.

### 1.3 Why should you learn it?

Decision trees are easy to read and draw. More importantly they are the building block of Random Forest and the gradient boosting libraries XGBoost LightGBM and CatBoost covered in the next five lessons. Understanding one tree well makes all of those much easier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor diagnosing a patient often follows a series of simple questions like "is the temperature above 100?" then "is there also a cough?" Decision trees model predictions in this same intuitive step-by-step way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a highly interpretable model where they can literally trace the exact reasoning behind every single prediction. A decision tree provides exactly this kind of transparent step-by-step logic.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without decision trees teams needing genuinely transparent easily explainable predictions would be limited to simpler linear models that cannot capture certain kinds of patterns.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Split | A question of the form feature <= threshold that divides the rows at a node into two groups |
| Node | Any point in the tree. The first node holding all training rows is the root |
| Leaf node | A final node with no further splits. It predicts the mean target of its training rows |
| Tree depth | The number of questions on the longest path from the root to a leaf |
| Squared error criterion | The measure scikit-learn uses by default to score a split. A good split makes the target values inside each group close to their own mean |

### 3.2 Fundamental principles

At every node the tree tries every feature and every possible threshold. It keeps the split that reduces the total squared error the most. Squared error here means the sum of (value - group mean) squared within the two child groups. The process repeats inside each child until a stopping rule is hit. Each leaf then predicts the average of the training targets it holds.

![All training data being split by the most useful question keeping splitting each group further and predicting the average of each final group](../images/decision-tree-regression/1785745922564-731953822.png)

*This repeated splitting process is exactly how a decision tree builds its prediction logic step by step.*

### 3.3 Important components

- Splits which are the feature and threshold questions learned from data.
- Leaf nodes which hold the final predictions as averages.
- Stopping rules such as max_depth and min_samples_leaf which control how complex the tree becomes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with all training rows in the root node.
> - Try every feature and threshold and pick the split that reduces squared error the most.
> - Repeat the search inside each child node.
> - Stop when a rule such as max_depth or min_samples_leaf is reached. Each leaf stores the mean target of its rows.

### 4.2 Internal processing

![Linear models and SVR needing feature scaling but decision trees not needing scaling since they split on raw feature thresholds](../images/decision-tree-regression/1785745924072-753067779.png)

*This is a genuinely useful practical advantage decision trees have over every technique covered earlier in this module.*

### 4.3 Data flow

A new row starts at the root and follows one branch per question until it reaches a leaf. The prediction is that leaf's stored average. This means a tree can only ever predict values it has already seen as leaf averages and it cannot extrapolate beyond the training range.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers one single decision tree. The next lesson covers combining many trees together called Random Forest Regression.

![This lesson covering one single decision tree with the next lesson covering combining many trees together](../images/decision-tree-regression/1785745925458-546225302.png)

*A single decision tree has real limitations exactly the ones the next lesson's ensemble approach helps address.*

### 5.2 Component interaction

- Decision trees do not require the feature scaling covered in Module 5 a genuine practical advantage.
- Their built-in feature importance connects directly to the tree-based selection covered in Module 8.
- Random Forest Regression covered next combines many decision trees together for improved accuracy and stability.

### 5.3 Scalability considerations

A single tree trains quickly. Training cost grows roughly with the number of rows times the number of features times the log of the rows. Prediction is very fast because it only walks one path of at most max_depth questions.

### 5.4 Where it fits in production

Production systems sometimes use a single decision tree specifically when full model transparency and easy explanation are required.

---

## 6. Examples

### 6.1 Beginner example

Fit a depth 2 tree on flat prices and print the rules it learned. Then ask it about a flat far bigger than any in the training data.

```python
import pandas as pd
from sklearn.tree import DecisionTreeRegressor, export_text

data = pd.DataFrame({
    "area_sqft": [450, 600, 750, 900, 1100, 1300, 1600, 1900],
    "price_lakh": [28, 35, 41, 52, 60, 71, 88, 99]
})

tree = DecisionTreeRegressor(max_depth=2, random_state=0)
tree.fit(data[["area_sqft"]], data["price_lakh"])

print(export_text(tree, feature_names=["area_sqft"]))
print("Prediction for 1000 sq ft:", tree.predict(pd.DataFrame({"area_sqft": [1000]}))[0])
print("Prediction for 5000 sq ft:", tree.predict(pd.DataFrame({"area_sqft": [5000]}))[0])
```

The printed rules show four leaves. Flats up to 825 sq ft get 34.67 lakh. Flats from 825 to 1200 sq ft get 56.0 lakh. Flats from 1200 to 1450 sq ft get 71.0 lakh. Larger flats get 93.5 lakh. A 1000 sq ft flat is predicted at 56.0 lakh. A 5000 sq ft flat is also predicted at only 93.5 lakh because a tree cannot go above its highest leaf average. This is the extrapolation limit you must remember.

### 6.2 Intermediate example

Grow trees of different depths on noisy curved data and compare training and test scores to see overfitting happen.

```python
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeRegressor

rng = np.random.default_rng(0)
X = rng.uniform(0, 6, 400).reshape(-1, 1)
y = np.sin(X).ravel() + rng.normal(0, 0.2, 400)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)

for depth in [1, 3, 5, None]:
    tree = DecisionTreeRegressor(max_depth=depth, random_state=0).fit(X_train, y_train)
    print(f"max_depth={str(depth):4} leaves={tree.get_n_leaves():3}  train R2={tree.score(X_train, y_train):.3f}  test R2={tree.score(X_test, y_test):.3f}")
```

Depth 1 gives train R2 0.791 and test R2 0.780 which is underfitting. Depth 5 gives train R2 0.945 and test R2 0.908 which is the best balance here. With no depth limit the tree grows 300 leaves for 300 training rows. It reaches a perfect train R2 of 1.000 but test R2 drops to 0.852 because it has memorised the noise.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit and insurance teams in regulated industries often need every decision to be explained to a customer or a regulator. A shallow tree with five or six levels can be printed as plain rules and reviewed line by line which a large ensemble cannot.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It predicts flat prices from area and bedrooms and distance to the metro. It tunes max_depth and min_samples_leaf with 5-fold cross-validation and reports error on a held out test set.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split, GridSearchCV
from sklearn.tree import DecisionTreeRegressor
from sklearn.metrics import mean_absolute_error

rng = np.random.default_rng(42)
n = 600
data = pd.DataFrame({
    "area_sqft": rng.uniform(400, 2500, n),
    "bedrooms": rng.integers(1, 5, n),
    "metro_km": rng.uniform(0.2, 15, n),
})
data["price_lakh"] = (
    0.04 * data["area_sqft"]
    + 4 * data["bedrooms"]
    + np.where(data["metro_km"] < 2, 15, 0)
    + rng.normal(0, 5, n)
)

X = data[["area_sqft", "bedrooms", "metro_km"]]
y = data["price_lakh"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=0)

search = GridSearchCV(
    DecisionTreeRegressor(random_state=0),
    {"max_depth": [2, 4, 6, 8, None], "min_samples_leaf": [1, 5, 20]},
    cv=5,
    scoring="neg_mean_absolute_error",
)
search.fit(X_train, y_train)
tree = search.best_estimator_

print("Best settings:", search.best_params_)
print(f"Leaves: {tree.get_n_leaves()}")
print(f"Test MAE: {mean_absolute_error(y_test, tree.predict(X_test)):.2f} lakh")
for name, score in zip(X.columns, tree.feature_importances_):
    print(f"{name}: {score:.2f}")
```

Running this prints best settings of max_depth 6 and min_samples_leaf 1 and a tree with 59 leaves. The test MAE is 5.11 lakh. The feature importances are 0.94 for area_sqft and 0.02 for bedrooms and 0.04 for metro_km. Area dominates because it drives most of the price range in this data.

### 7.2 Code explanation

- max_depth and min_samples_leaf are the two main brakes on tree growth. GridSearchCV tries each combination with 5-fold cross-validation.
- scoring="neg_mean_absolute_error" makes the search pick the settings with the lowest average error in lakh.
- No StandardScaler is used because a split threshold works the same on raw values.
- feature_importances_ shows how much each feature reduced squared error across all splits. The values add up to 1.

### 7.3 Best coding practices

- Always limit growth with max_depth or min_samples_leaf and tune them with cross-validation.
- Evaluate on a held out test set. Predicting on the training rows tells you nothing because a full tree can memorise them.
- Print the rules with export_text or draw them with plot_tree to check they make sense.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn DecisionTreeRegressor which implements an optimised version of the CART algorithm.
- sklearn.tree.export_text and sklearn.tree.plot_tree for viewing a fitted tree without extra installs.
- Graphviz through export_graphviz when you want a polished tree diagram.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and decision tree regression together keeping the whole process consistent.

### 8.3 Tools

export_text gives plain rules you can paste into a document. plot_tree draws the tree with matplotlib. Both help explain the model to non-technical stakeholders.

### 8.4 When to use each

Use a single decision tree when full transparency matters more than maximum accuracy. The next lesson covers Random Forest Regression combining many trees for better performance.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Highly interpretable with a clear step-by-step decision logic.
- Does not require feature scaling unlike many other algorithms.

### 9.2 Drawbacks

- Prone to overfitting when grown deep.
- Unstable since a small change in the training data can produce a very different tree.
- Predicts in steps and cannot extrapolate beyond the range of targets seen in training.

### 9.3 Trade-offs

A single decision tree offers excellent transparency and simplicity. But it trades away some of the accuracy and stability that ensemble methods can provide.

### 9.4 Common mistakes

- Letting a tree grow without max_depth or min_samples_leaf so it memorises the training data.
- Judging the tree on training data where a full tree always scores close to perfect.
- Using a tree to forecast values above the training range such as future prices that keep rising.

---

## 10. Best Practices

### 10.1 Industry standards

Always set a reasonable maximum depth to control overfitting in a decision tree.

### 10.2 Optimization techniques

Use cross-validation to tune max_depth min_samples_leaf and min_samples_split. Cost complexity pruning through the ccp_alpha parameter is another way to trim a grown tree back.

### 10.3 Performance recommendations

Consider Random Forest Regression covered next whenever accuracy matters more than the simplicity of a single tree.

---

## 11. Real Company Usage

### 11.1 CART at Berkeley and Stanford

The algorithm behind scikit-learn's DecisionTreeRegressor is CART which stands for Classification and Regression Trees. Leo Breiman and Jerome Friedman and Richard Olshen and Charles Stone published it as a book in 1984.

### 11.2 scikit-learn

scikit-learn documents its tree module as an optimised version of CART. It is the most common way Python developers fit a single regression tree today.

### 11.3 Google

Google open sourced TensorFlow Decision Forests and the Yggdrasil Decision Forests library in 2021. Both train tree models including single CART trees inside the TensorFlow and C++ ecosystems.

### 11.4 Credit scoring

Lenders often use shallow trees to find natural cut points in a variable such as income bands before building a scorecard. The tree's thresholds become simple rules that risk teams and auditors can check.

### 11.5 Production architecture

In production a single tree is chosen when transparency is a hard requirement. Most accuracy focused systems use the tree as a building block inside Random Forest or gradient boosting instead.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a decision tree regression model on a real dataset and visualize its structure.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric feature and target.
2. Fit a DecisionTreeRegressor with a reasonable maximum depth.
3. Visualize the fitted tree structure.
4. Trace through the tree logic for a specific prediction.

### 12.3 Production-ready approach

A production-ready approach validates the chosen maximum depth using cross-validation documenting the tree's decision logic clearly for stakeholders.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is allowing an unconstrained tree to grow until every leaf holds one row. It then scores perfectly on training data and poorly on new data. Another is passing a column with IDs or row numbers as a feature which the tree happily splits on.

### 13.2 Debugging techniques

If a tree performs great on training data but poorly on new data check whether its maximum depth needs to be reduced.

### 13.3 Monitoring

Monitor prediction error and watch for inputs outside the training range. A tree will silently clamp such rows to its edge leaf so a rise in out of range inputs is an early warning.

### 13.4 Logging

Log the exact tree structure and depth used for each model version for easier debugging later.

### 13.5 Security

Each leaf stores the average target of its training rows. A very deep tree can have leaves with only one or two rows so the saved model can reveal individual values such as one person's salary. Setting min_samples_leaf above a small number reduces this risk. Load pickle or joblib model files only from trusted sources.

### 13.6 Cost optimization

A single decision tree remains cheap to train and predict with especially compared to larger ensemble methods.

---

## 14. Summary

### 14.1 Key takeaways

- Decision tree regression predicts by splitting rows with feature threshold questions and averaging the targets in each leaf.
- Splits are chosen to reduce squared error the most.
- It needs no feature scaling and is easy to read.
- A single tree overfits easily and cannot extrapolate beyond its training range.

### 14.2 Important points to remember

- Always limit depth or leaf size and tune it with cross-validation.
- Evaluate on held out data and not on training rows.
- Use ensembles when accuracy matters more than transparency.

### 14.3 Quick revision

Decision tree regression predicts values through a series of simple interpretable splits based on feature thresholds. The next lesson covers Random Forest Regression combining many trees for improved accuracy.

