# SHAP

*AI Engineer › Machine Learning Fundamentals › Explainable AI (XAI)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/shap

The previous lesson covered permutation importance ranking features by their overall impact on performance. SHAP goes a step further explaining individual predictions by fairly splitting credit among features using ideas from game theory.

![One prediction with each feature's contribution calculated fairly giving every feature a share of the prediction](../images/shap/1785842521360-152925655.png)

*This is exactly what SHAP does: it fairly distributes credit for a prediction across every feature that contributed to it.*

---

## 1. Introduction

### 1.1 What is it?

SHAP (SHapley Additive exPlanations) explains one prediction at a time. It starts from a base value which is the model's average prediction over a background dataset. It then gives every feature a number called its SHAP value. A positive value pushed this prediction above the average and a negative value pulled it below. The SHAP values always add up exactly to the gap between this prediction and the base value.

In symbols the prediction f(x) equals the base value plus φ1 plus φ2 and so on up to φn where φi is the SHAP value of feature i. Take a loan model as an example. The average approval score is 0.60. A high income adds 0.15. A short credit history subtracts 0.20. So this applicant scores 0.55.

### 1.2 Why does it exist?

Permutation importance from the previous lesson gives one global ranking for the whole model. It cannot tell a rejected applicant why their application was rejected. Many earlier local methods gave different answers depending on small choices. In 2017 Scott Lundberg and Su-In Lee showed that several of these methods were special cases of one framework and that Shapley values from game theory are the only additive attributions with a set of fairness properties. SHAP packages that result into practical algorithms.

### 1.3 Why should you learn it?

SHAP is one of the most widely used explainability techniques for tabular models and especially for tree ensembles such as XGBoost and LightGBM. It gives both local explanations for single predictions and global views from the same numbers. It also helps debug models: a SHAP plot that shows a model leaning on a leaky or unfair feature is often the first sign of a problem.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A rejected loan applicant deserves a clear answer for exactly why their specific application was denied not just a general statement about which factors matter across all applicants. SHAP provides exactly this individual-level explanation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A compliance team needs to explain for each individual customer precisely why a model made its specific decision in a way that is mathematically defensible if challenged. SHAP's game-theoretic foundation provides exactly this rigor.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without SHAP explaining an individual prediction would rely on rougher less rigorous approximations that may not fairly credit each feature's true contribution.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shapley value | A game theory method for splitting a team's payout fairly by averaging each player's marginal contribution over all orders in which players can join |
| SHAP value | A feature's contribution to one specific prediction measured against the base value |
| Base value | The expected model output over the background data. Every explanation starts from here |
| Background data | A sample of rows used to stand in for features that are treated as absent |
| Local accuracy (additivity) | Base value plus all SHAP values equals the model output for that row |
| Consistency | If a model changes so a feature matters more then that feature's SHAP value never goes down |
| Explanation object | What explainer(X) returns in the shap library. It holds .values and .base_values and .data |

### 3.2 Fundamental principles

Treat features as players and the prediction as the payout. For a feature i look at every subset S of the other features. Compare the model output with S plus i against the output with only S. The SHAP value is the weighted average of these differences with weight |S|!(n − |S| − 1)!/n!. That weight is the same as averaging over every order in which features could be added. A feature that is absent is filled in from the background data. So the model output for a subset is the average prediction when only those features are fixed to this row's values.

![Considering every possible order features could be added averaging each feature contribution across all orders and getting a fair mathematically grounded credit split](../images/shap/1785753810374-487942403.png)

*This exhaustive order-independent averaging is exactly what gives SHAP its strong mathematical fairness guarantee.*

### 3.3 Important components

- Shapley values: the game theory result that SHAP is built on.
- Local accuracy: contributions sum to the prediction minus the base value.
- Missingness: a feature that is not present gets zero credit.
- Consistency: a feature's credit never decreases if the model comes to rely on it more.
- The background dataset that defines what absent means and therefore the base value.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train the model and pick a background sample such as 100 to 1000 training rows.
> - Pick the explainer that matches the model: TreeExplainer for trees and LinearExplainer for linear models and a model agnostic explainer otherwise.
> - Call explainer(X) to get an Explanation for the rows you want to explain.
> - Read one row with a waterfall plot to explain a single decision.
> - Read all rows with a beeswarm or bar plot for the global picture.

### 4.2 Internal processing

Exact Shapley values need 2 to the power n model evaluations per row. With 30 features that is over a billion subsets. The shap library avoids this in different ways. TreeExplainer uses the Tree SHAP algorithm which walks each tree once and gets exact values in polynomial time. LinearExplainer uses the closed form coef × (x − mean of x) for independent features. KernelExplainer and PermutationExplainer sample subsets or orders and give approximate values for any model. DeepExplainer and GradientExplainer approximate SHAP for neural networks using gradients.

### 4.3 Data flow

A row to explain and a background sample flow into the explainer. Out comes one SHAP value per feature plus a base value. Stacking many rows gives a matrix with one row per explained row and one column per feature. Classifiers with one output per class add a third dimension for the class.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Individual SHAP values explain one prediction in detail. Averaging the absolute SHAP values over many rows gives a global importance ranking. So local and global explanations come from the same numbers.

![Individual SHAP values explaining one specific prediction averaging across many predictions giving global importance too and combining across all rows](../images/shap/1785753812290-131816734.png)

*This ability to zoom between individual and overall explanations is one of SHAP's most valuable features.*

### 5.2 Component interaction

- Permutation importance from the previous lesson gives a global ranking. SHAP adds the direction and size of each feature's effect for each row.
- TreeExplainer is exact and fast for the tree models from Module 11 such as random forests and XGBoost and LightGBM.
- LIME in the next lesson explains single predictions with a local linear model. It is simpler but lacks SHAP's guarantees.

### 5.3 Scalability considerations

TreeExplainer can explain thousands of rows per second on typical tree ensembles. KernelExplainer is far slower because it calls the model many times per row. Use a small background set (shap.sample or shap.kmeans) and explain a sample of rows when the model is not tree based.

### 5.4 Where it fits in production

SHAP is used offline in model reviews and online to produce reason codes such as the top three factors behind a credit decision. Online use needs a fast explainer and a fixed background set so that explanations are stable over time.

---

## 6. Examples

### 6.1 Beginner example

To see what SHAP computes here is the exact Shapley formula written from scratch for a three feature linear model. For linear models with independent features the answer should equal coef × (x − mean of x).

```python
from itertools import combinations
from math import factorial

import numpy as np
from sklearn.linear_model import LinearRegression

rng = np.random.default_rng(0)
X = rng.normal(size=(200, 3))
y = 3 * X[:, 0] - 2 * X[:, 1] + 0.5 * X[:, 2] + rng.normal(0, 0.1, 200)
model = LinearRegression().fit(X, y)

background = X
x = np.array([1.0, 2.0, -1.0])
n = len(x)

def value(subset):
    data = background.copy()
    data[:, list(subset)] = x[list(subset)]
    return model.predict(data).mean()

shapley = np.zeros(n)
for i in range(n):
    others = [j for j in range(n) if j != i]
    for size in range(n):
        for subset in combinations(others, size):
            weight = factorial(size) * factorial(n - size - 1) / factorial(n)
            shapley[i] += weight * (value(subset + (i,)) - value(subset))

base = value(())
print("Shapley values:   ", shapley.round(3))
print("coef * (x - mean):", (model.coef_ * (x - background.mean(axis=0))).round(3))
print(f"base {base:.3f} + sum {shapley.sum():.3f} = {base + shapley.sum():.3f}")
print(f"model prediction: {model.predict(x.reshape(1, -1))[0]:.3f}")
```

```text
Shapley values:    [ 3.18  -3.939 -0.483]
coef * (x - mean): [ 3.18  -3.939 -0.483]
base -0.296 + sum -1.241 = -1.537
model prediction: -1.537
```

The brute force Shapley values match the linear formula exactly. The base value plus the three contributions gives the model's prediction. That is the local accuracy property in action. With 3 features this needed only 8 subsets. With 30 features it would need over a billion. That is why the shap library uses faster algorithms.

### 6.2 Intermediate example

Turn SHAP values into a global importance ranking and check the direction of one feature's effect.

```python
import numpy as np
import pandas as pd
import shap
from sklearn.datasets import load_diabetes
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split

X, y = load_diabetes(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)
model = RandomForestRegressor(n_estimators=200, random_state=0).fit(X_train, y_train)

explanation = shap.TreeExplainer(model)(X_test)

global_importance = pd.Series(np.abs(explanation.values).mean(axis=0), index=X.columns)
print(global_importance.sort_values(ascending=False).round(2).head(5))

bmi = X_test["bmi"].to_numpy()
bmi_shap = explanation[:, "bmi"].values
print(f"Mean SHAP for bmi above median: {bmi_shap[bmi > np.median(bmi)].mean():+.2f}")
print(f"Mean SHAP for bmi below median: {bmi_shap[bmi <= np.median(bmi)].mean():+.2f}")
```

```text
bmi    30.41
s5     26.97
bp      8.28
s3      5.52
s6      3.57
dtype: float64
Mean SHAP for bmi above median: +35.18
Mean SHAP for bmi below median: -24.80
```

bmi and s5 top the list just as they did with permutation importance in the previous lesson. SHAP adds the direction. Patients with above median bmi get pushed up by about 35 on average and those below median get pulled down. In a notebook shap.plots.beeswarm(explanation) shows this for every feature at once.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Before showing SHAP values to anyone check what output they explain. For a scikit-learn random forest classifier SHAP explains probabilities and returns one set of values per class. For gradient boosting it explains log odds. So a value of +0.5 is not 50 percentage points. Reason codes built on the wrong output or the wrong class are a common production bug.

```python
import shap
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import GradientBoostingClassifier, RandomForestClassifier

X, y = load_breast_cancer(return_X_y=True, as_frame=True)

forest = RandomForestClassifier(n_estimators=100, random_state=0).fit(X, y)
boost = GradientBoostingClassifier(random_state=0).fit(X, y)

forest_exp = shap.TreeExplainer(forest)(X.iloc[:5])
boost_exp = shap.TreeExplainer(boost)(X.iloc[:5])

print("Random forest values shape:", forest_exp.values.shape)
print("Gradient boosting values shape:", boost_exp.values.shape)
print(f"Forest class 1 base value: {forest_exp.base_values[0, 1]:.3f} (a probability)")
print(f"Boosting base value: {boost_exp.base_values[0]:.3f} (log odds)")
```

```text
Random forest values shape: (5, 30, 2)
Gradient boosting values shape: (5, 30)
Forest class 1 base value: 0.628 (a probability)
Boosting base value: 1.842 (log odds)
```

The forest returns a third axis with one column per class. Use explanation[:, :, 1] for the positive class. The boosting model returns one value per feature in log odds. Older shap versions returned a Python list of arrays from shap_values() for classifiers. That is why many blog posts index with shap_values[1].

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that explains a random forest regressor on scikit-learn's diabetes data with the current Explanation API. The output below is what it prints with shap 0.54.

```python
import numpy as np
import shap
from sklearn.datasets import load_diabetes
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split

X, y = load_diabetes(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)
model = RandomForestRegressor(n_estimators=200, random_state=0).fit(X_train, y_train)

explainer = shap.TreeExplainer(model)
explanation = explainer(X_test)
print("Explanation shape:", explanation.values.shape)

row = explanation[0]
prediction = model.predict(X_test.iloc[[0]])[0]
print(f"Base value: {row.base_values:.2f}")
print(f"Base + sum of SHAP values: {row.base_values + row.values.sum():.2f}")
print(f"Model prediction: {prediction:.2f}")

top = np.argsort(-np.abs(row.values))[:3]
for i in top:
    print(f"{X.columns[i]:>4} = {X_test.iloc[0, i]:+.3f}  SHAP {row.values[i]:+.2f}")
```

```text
Explanation shape: (111, 10)
Base value: 151.70
Base + sum of SHAP values: 250.65
Model prediction: 250.66
 bmi = +0.105  SHAP +76.98
  bp = +0.070  SHAP +20.89
  s5 = +0.004  SHAP -5.93
```

### 7.2 Code explanation

- shap.TreeExplainer(model) builds the fast exact Tree SHAP explainer. By default it uses the trees' own training statistics as the background.
- explainer(X_test) returns an Explanation object. explanation.values has shape (111, 10): one SHAP value per feature for each test row.
- row.base_values is the average prediction (about 151.7). Adding all ten SHAP values gives 250.65 which matches the model's prediction of 250.66 up to floating point rounding.
- For this patient a high bmi adds about 77 to the predicted disease progression and blood pressure adds about 21.
- In a notebook shap.plots.waterfall(row) draws this explanation and shap.plots.beeswarm(explanation) draws all rows.

### 7.3 Best coding practices

- Use the fastest exact explainer that fits the model: TreeExplainer for trees and LinearExplainer for linear models.
- Prefer the explainer(X) Explanation API over the older shap_values() method because it keeps base values and feature names together.
- Check additivity on a few rows: base value plus the SHAP sum should equal the model output.
- Pick the background data on purpose. The base value and every explanation are relative to it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- shap: the reference Python library with Tree and Linear and Kernel and Permutation and Deep and Gradient explainers. It also draws waterfall and beeswarm and bar and scatter plots.
- XGBoost and LightGBM: can return SHAP contributions directly with pred_contribs=True and pred_contrib=True.
- Captum for PyTorch: offers Shapley value sampling and GradientShap for neural networks.

### 8.2 Frameworks

Cloud ML platforms expose SHAP style attributions as a service. Google Vertex AI offers sampled Shapley attributions. Amazon SageMaker Clarify uses Kernel SHAP. Azure Machine Learning's responsible AI dashboard includes SHAP based feature importance.

### 8.3 Tools

The shap plots cover most needs. A waterfall plot explains one row. A beeswarm shows every row and every feature at once. A scatter plot shows how one feature's SHAP value changes with its value and reveals interactions.

### 8.4 When to use each

Use TreeExplainer for any tree ensemble. Use LinearExplainer for linear and logistic regression. Use PermutationExplainer or KernelExplainer for other models with a small background set. Use permutation importance when you only need a global ranking quickly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Explanations always add up exactly to the prediction.
- The same values give local and global explanations.
- Fast and exact for tree models which are the most common models on tabular data.
- Shows the direction of each effect and not just its size.

### 9.2 Drawbacks

- Model agnostic explainers can be very slow.
- Results depend on the background data so two teams can get different numbers for the same model.
- With correlated features the credit is split in ways that can surprise people.
- SHAP explains the model and not the real world. A large SHAP value is not a causal effect.

### 9.3 Trade-offs

SHAP gives strong guarantees and consistent numbers but needs more compute and more care than LIME from the next lesson. Exact tree explanations are cheap. Approximate explanations for other models trade accuracy for speed through the number of samples you allow.

### 9.4 Common mistakes

- Using KernelExplainer on a tree model when TreeExplainer is exact and far faster.
- Mixing up the classes or output units of a classifier explanation.
- Reading SHAP values as causal effects.
- Using a tiny or unrepresentative background sample and getting unstable explanations.

---

## 10. Best Practices

### 10.1 Industry standards

Use SHAP for explaining individual predictions of tabular models. Record the background data and explainer type and check additivity before sharing results.

### 10.2 Optimization techniques

Summarise the background with shap.kmeans or shap.sample to cut the cost of model agnostic explainers. For trees the model's own pred_contribs option in XGBoost or LightGBM can be even faster.

### 10.3 Performance recommendations

Use waterfall plots for individual decisions and beeswarm plots for global review. Compare SHAP's global ranking with permutation importance. Big disagreements usually point to correlated features.

---

## 11. Real Company Usage

### 11.1 The original paper

Lundberg and Lee introduced SHAP at NeurIPS 2017 in A Unified Approach to Interpreting Model Predictions. Tree SHAP followed in a 2020 Nature Machine Intelligence paper by Lundberg and colleagues.

### 11.2 Healthcare research

Lundberg and colleagues used SHAP in the Prescience system (Nature Biomedical Engineering 2018) to explain real time predictions of low blood oxygen during surgery to anaesthesiologists.

### 11.3 Cloud ML platforms

Amazon SageMaker Clarify computes feature attributions with Kernel SHAP. Google Vertex AI Explainable AI offers sampled Shapley attributions. Microsoft's open source InterpretML and Azure responsible AI dashboard also use SHAP based explainers.

### 11.4 Production architecture

Production explainability pipelines in finance and healthcare commonly compute SHAP values alongside each prediction. They turn the top contributions into reason codes and store them for audits.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a gradient boosting classifier on a tabular dataset and use SHAP to explain one individual prediction and the model as a whole.

### 12.2 Step-by-step implementation

1. Load the breast cancer dataset and train a gradient boosting classifier.
2. Create a TreeExplainer and call it on the test set.
3. Pick one row and explain it with a waterfall plot. Convert the log odds back to a probability for the final number.
4. Draw a beeswarm plot and compare the top features with permutation importance.
5. Write three plain language reason codes for the chosen row.

### 12.3 Production-ready approach

A production-ready approach fixes the explainer type and background data per model version. It checks additivity in tests and returns the top contributions as reason codes in the units the business understands.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is indexing the wrong class or the wrong axis in a classifier explanation. Another is upgrading shap and finding that shap_values() now returns a 3D array where code expected a list.

### 13.2 Debugging techniques

If SHAP explanations look odd compared with domain knowledge then first check additivity and the output units. If those are right the model itself has learned something odd. SHAP faithfully shows what the model does even when that is wrong.

### 13.3 Monitoring

Track the mean absolute SHAP value of each feature over time. A sudden shift means the model is relying on different inputs which often follows a data change upstream.

### 13.4 Logging

Log the top SHAP contributions with each high stakes decision together with the model version and explainer settings so the explanation can be reproduced during an audit.

### 13.5 Security

Detailed explanations reveal how a model decides. For fraud or credit models share only coarse reason codes externally so that people cannot easily learn how to game the model.

### 13.6 Cost optimization

Use TreeExplainer wherever possible and explain a representative sample for global reports rather than every row.

---

## 14. Summary

### 14.1 Key takeaways

- SHAP splits a prediction into a base value plus one contribution per feature.
- It is based on Shapley values and has local accuracy and consistency guarantees.
- TreeExplainer is exact and fast for tree models.
- Averaging absolute SHAP values gives a global importance ranking.

### 14.2 Important points to remember

- Check which output and class you are explaining.
- Explanations depend on the background data.
- SHAP explains the model and not causes in the real world.

### 14.3 Quick revision

SHAP explains a single prediction as a base value plus fair contributions from each feature. It uses Shapley values from game theory. The next lesson covers LIME which explains single predictions with a simple local model instead.

