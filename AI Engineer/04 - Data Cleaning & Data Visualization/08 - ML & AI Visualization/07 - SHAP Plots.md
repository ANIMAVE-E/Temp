# SHAP Plots

*AI Engineer › Data Cleaning & Data Visualization › ML & AI Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/shap-plots

The previous lesson covered feature importance ranking which features matter most across a whole model. This lesson covers SHAP plots that explain one specific prediction showing exactly which features pushed it up or down and by how much.

![One specific prediction from a trained model SHAP plot showing each feature's push toward or away from that prediction resulting in exactly why the model decided what it did becoming clear](../images/shap-plots/1785930826876-739050180.png)

*This is exactly what a SHAP plot does: breaking down one specific prediction into the individual push from each feature.*

---

## 1. Introduction

### 1.1 What is it?

SHAP stands for SHapley Additive exPlanations. It gives every feature a SHAP value for every single prediction. A SHAP value is the amount that feature pushed this prediction above or below the model's average prediction. SHAP plots draw these values. A waterfall plot explains one prediction. A beeswarm plot and a bar plot summarise all predictions to give a global picture.

### 1.2 Why does it exist?

Feature importance from the previous lesson says which features matter overall. It cannot say why one particular customer was flagged or which way a feature pushed. SHAP answers both. It explains a single prediction with direction and size. When you average the size of the pushes over many rows you also get a global ranking.

### 1.3 Why should you learn it?

This builds on feature importance and moves from one model wide ranking to explaining individual predictions in detail. SHAP is the most widely used explanation library for tabular models. It is also a common interview topic for ML and AI engineering roles. Install it separately with pip install shap.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A loan officer explaining exactly why one specific application was denied not just general lending criteria gives the applicant a real actionable answer. A SHAP plot gives a model that same specific individual explanation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer disputed a fraud model flagging their transaction and the team could only point to general feature importance not the specific reason for that one flag. A SHAP plot showed exactly which features pushed that specific transaction toward being flagged giving the team a concrete defensible answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Feature importance covered in the previous lesson gives one overall ranking across the whole model. A SHAP plot instead explains one specific prediction feature by feature useful whenever a single individual decision needs justifying.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shapley value | A method from cooperative game theory by Lloyd Shapley that splits a total payout fairly among players. In SHAP the players are features and the payout is the prediction |
| SHAP value | How much one feature pushed one specific prediction up or down compared with the base value |
| Base value | The model's average prediction over the background data. Every explanation starts from here |
| Additivity | Base value plus the sum of all SHAP values for a row equals the model's prediction for that row |
| Waterfall plot | A local plot for one prediction showing each feature's push as a bar from the base value to the final output |
| Beeswarm plot | A global plot with one dot per row per feature. Position shows the SHAP value and colour shows whether the feature value was high or low |
| Force plot | An older local plot that shows features pushing the prediction in opposite directions along one line |

### 3.2 Fundamental principles

Feature importance gives one ranking for the whole model. SHAP explains each prediction feature by feature and the explanations add up exactly. If the average predicted rent is ₹9,800 and a flat is predicted at ₹18,800 then the SHAP values of its features sum to exactly ₹9,000.

The Shapley idea is fairness over all orders. Imagine adding features one at a time in every possible order and noting how much the prediction changes when a feature joins. The SHAP value is the average of those changes. Doing this exactly needs every subset of features which grows as 2 to the power of the number of features. So the library uses fast exact algorithms for trees and approximations for other models.

![Feature importance covered earlier giving one overall ranking across the whole model compared with SHAP plot explaining one specific prediction feature by feature](../images/shap-plots/1785930828870-823331409.png)

*This comparison shows exactly what a SHAP plot adds: a specific individual explanation instead of a general model-wide ranking.*

### 3.3 Important components

- The base value: the model's average prediction before considering this specific case.
- SHAP values: each feature's push toward or away from the final prediction.
- Direction: positive values push the prediction up and negative values push it down.
- The explainer: TreeExplainer for tree models and LinearExplainer for linear models and the generic Explainer or KernelExplainer for anything else.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train the model.
> - Create an explainer that matches the model type such as shap.TreeExplainer.
> - Call the explainer on the rows to explain. It returns an Explanation object.
> - Use a waterfall plot for one prediction.
> - Use beeswarm and bar plots for the global picture.

### 4.2 Internal processing

For tree models TreeExplainer uses the Tree SHAP algorithm. It walks each tree once and computes exact SHAP values in time that grows with the depth and number of leaves and not with 2 to the power of the number of features. For other models the generic explainers estimate SHAP values by replacing features with values from a background sample and measuring how the prediction changes. That is slower and only approximate.

![Taking one specific prediction needing an explanation computing each feature's SHAP value its push toward or away from the prediction plotting features ranked by the size of their push exactly which features drove this prediction becomes clear](../images/shap-plots/1785930830510-927149595.png)

*This flow is exactly the practical process behind building and reading a SHAP plot for one prediction.*

### 4.3 Data flow

Using SHAP instead of plain feature importance explains one prediction and not only the whole model. It shows direction and builds trust by justifying a specific decision. Data flows from the trained model and the rows to explain into the explainer. The explainer returns an Explanation object holding values and base_values and the original data. Plot functions in shap.plots read that object directly.

![Why use SHAP over overall feature importance including explaining one individual prediction not just the whole model showing direction whether a feature pushed up or down and building trust by justifying a specific real decision](../images/shap-plots/1785930832204-689004369.png)

*Recognizing these benefits together is exactly what a developer needs to see why SHAP plots matter for explaining individual real-world decisions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A prediction that needs justification gets a SHAP value for every feature. The waterfall plot ranks features by the size and direction of their push and shows the path from the base value to the final prediction. That makes it clear enough to justify or to challenge.

![A specific prediction needing justification for a stakeholder or user SHAP value computed for every feature in that prediction features plotted ranked by the size and direction of their push prediction explained clearly enough to justify or challenge](../images/shap-plots/1785930833835-697089664.png)

*This end-to-end view is exactly how a SHAP plot fits into a real situation needing to justify one specific model decision.*

### 5.2 Component interaction

- The next lesson covers PCA visualization reducing many features down to a viewable few.
- This builds directly on feature importance covered in the previous lesson.
- It also connects to the confusion matrix covered earlier in this module since SHAP plots are often used to investigate specific misclassified cases.

### 5.3 Scalability considerations

Tree SHAP is fast enough to explain thousands of rows of a gradient boosted model in seconds. Model agnostic explainers such as KernelExplainer are much slower because they run the model many times per row. For those use a small background sample of about 100 rows and explain only the rows you need.

### 5.4 Where it fits in production

Lenders and insurers in many countries must give reasons for adverse automated decisions. SHAP values are one common way to produce those reason codes. Teams also use SHAP during debugging to inspect false positives found in the confusion matrix.

---

## 6. Examples

### 6.1 Beginner example

Before using the library compute SHAP values by hand for a tiny rent model with three features. The code tries every subset of features and fills the missing ones from a small background dataset. That is the exact Shapley definition and it only needs numpy.

```python
from itertools import combinations
from math import factorial

import numpy as np


def model(x):
    area_sqft, distance_km, age_years = x
    return 5000 + 15 * area_sqft - 800 * distance_km - 150 * age_years


background = np.array([
    [600, 12, 15],
    [900, 6, 10],
    [1200, 9, 5],
])
flat = np.array([1100, 3, 2])
names = ["area_sqft", "distance_km", "age_years"]
n = len(flat)


def value(subset):
    rows = background.copy()
    rows[:, list(subset)] = flat[list(subset)]
    return np.mean([model(r) for r in rows])


shap_values = []
for i in range(n):
    others = [j for j in range(n) if j != i]
    total = 0.0
    for size in range(n):
        for s in combinations(others, size):
            weight = factorial(size) * factorial(n - size - 1) / factorial(n)
            total += weight * (value(s + (i,)) - value(s))
    shap_values.append(total)

base = value(())
print(f"Base value (average prediction): {base:.0f}")
for name, v in zip(names, shap_values):
    print(f"{name:12s} {v:+.0f}")
print(f"Base + sum of SHAP values: {base + sum(shap_values):.0f}")
print(f"Model prediction:          {model(flat):.0f}")
```

Output:

```text
Base value (average prediction): 9800
area_sqft    +3000
distance_km  +4800
age_years    +1200
Base + sum of SHAP values: 18800
Model prediction:          18800
```

The base value ₹9,800 is the average prediction on the background flats. The flat is close to the city so distance pushes its rent up by ₹4,800. The pushes add up exactly to the prediction. For a linear model each SHAP value equals the weight times the gap from the background average. For area that is 15 times 1100 minus 900 which gives 3000.

### 6.2 Intermediate example

Classifiers add one more axis. For a scikit-learn random forest classifier the Explanation has a class dimension so you must pick the class you want to explain. Older tutorials use shap_values[1] from the old list output. In current SHAP versions TreeExplainer returns a single array with the class as the last axis so that indexing would silently pick the second row instead of class 1.

```python
import numpy as np
import shap
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier

X, y = load_breast_cancer(return_X_y=True, as_frame=True)
model = RandomForestClassifier(n_estimators=100, random_state=0).fit(X, y)

explanation = shap.TreeExplainer(model)(X.iloc[:50])
print("Shape with a class axis:", explanation.values.shape)

benign = explanation[:, :, 1]
print("Shape for class 1 only:", benign.values.shape)

row = 0
top = np.argsort(-np.abs(benign.values[row]))[:3]
for i in top:
    print(f"{X.columns[i]:22s} {benign.values[row, i]:+.3f}")
print(f"Base + sum:       {benign.base_values[row] + benign.values[row].sum():.3f}")
print(f"predict_proba[1]: {model.predict_proba(X.iloc[[row]])[0, 1]:.3f}")
```

Output:

```text
Shape with a class axis: (50, 30, 2)
Shape for class 1 only: (50, 30)
worst perimeter        -0.096
worst concave points   -0.086
worst radius           -0.075
Base + sum:       0.020
predict_proba[1]: 0.020
```

In this dataset class 1 means benign. The first patient's large worst perimeter pushes the benign probability down by about 0.1 and the final probability is 0.02. So the model is confident the tumour is malignant. The additivity check matches predict_proba exactly.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lending team stores the top three SHAP values for every declined application. When a customer asks why they were declined the service team can say that a short credit history and high existing EMIs mattered most and that income was not the main factor.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on the diabetes dataset that ships with scikit-learn. The target is a measure of disease progression after one year. The code explains a random forest regressor and checks additivity. Then it saves the three most used SHAP plots.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import shap
from sklearn.datasets import load_diabetes
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split

X, y = load_diabetes(return_X_y=True, as_frame=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)
model = RandomForestRegressor(n_estimators=200, max_depth=6, random_state=0).fit(X_train, y_train)

explainer = shap.TreeExplainer(model)
shap_values = explainer(X_test)
print("SHAP values shape:", shap_values.values.shape)

row = 0
print(f"Base value:                 {shap_values.base_values[row]:.1f}")
print(f"Base + sum of SHAP values:  {shap_values.base_values[row] + shap_values.values[row].sum():.1f}")
print(f"Model prediction:           {model.predict(X_test.iloc[[row]])[0]:.1f}")

shap.plots.waterfall(shap_values[row], show=False)
plt.savefig("shap_waterfall.png", dpi=150, bbox_inches="tight")
plt.close()

shap.plots.beeswarm(shap_values, show=False)
plt.savefig("shap_beeswarm.png", dpi=150, bbox_inches="tight")
plt.close()

shap.plots.bar(shap_values, show=False)
plt.savefig("shap_bar.png", dpi=150, bbox_inches="tight")
plt.close()
```

Output:

```text
SHAP values shape: (111, 10)
Base value:                 151.7
Base + sum of SHAP values:  250.6
Model prediction:           250.6
```

In the waterfall plot for this first test patient bmi adds about 77 and bp adds about 20 to the base value of 151.7 while small pushes from the other features nearly cancel out.

### 7.2 Code explanation

- shap.TreeExplainer(model) builds the fast exact explainer for tree models and calling explainer(X_test) returns an Explanation object.
- shap_values.values has one row per test patient and one column per feature which is why the shape is 111 by 10.
- The additivity check prints the same number twice which confirms that the base value plus the SHAP values rebuild the prediction.
- shap.plots.waterfall explains one row. shap.plots.beeswarm shows every row for every feature. shap.plots.bar shows the mean absolute SHAP value per feature which is a global importance ranking.
- show=False lets Matplotlib save each figure to a file instead of opening a window.

### 7.3 Best coding practices

- Use the explainer that matches your model such as TreeExplainer for tree models for exact and fast results.
- Use the modern call explainer(X) which returns an Explanation object and pick the class axis explicitly for classifiers.
- Always show the base value with SHAP values because the pushes are relative to it.
- Explain held out or production rows and not only the training data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- SHAP: the standard library with explainers and the waterfall, beeswarm, bar, scatter and force plots.
- LIME: an alternative that explains a prediction by fitting a small local model around it.
- XGBoost and LightGBM which can return SHAP style contributions directly with pred_contribs or pred_contrib options.

### 8.2 Frameworks

Model governance and compliance frameworks in regulated industries commonly require SHAP-style explanations for automated decisions.

### 8.3 Tools

Model monitoring platforms commonly integrate SHAP plots to help teams investigate individual predictions flagged as unusual.

### 8.4 When to use each

Use a waterfall plot to explain one specific prediction. Use a beeswarm or bar plot when you want the global picture with direction. Use plain feature importance from the previous lesson when a quick model wide ranking is enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Explains each individual prediction and not just the model as a whole.
- Shows direction and size and the values add up exactly to the prediction.
- The same values give both local and global views.

### 9.2 Drawbacks

- Model agnostic explainers can be slow for complex models or large datasets.
- SHAP explains what the model did and not whether the model's reasoning is correct or causal.
- With strongly correlated features the credit can be split between them in ways that look odd.

### 9.3 Trade-offs

SHAP trades the speed of built in feature importance for a more detailed and consistent explanation. For tree models the extra cost is small. For other models it can be large.

### 9.4 Common mistakes

- Treating a SHAP explanation as proof the model's decision was correct rather than just an explanation of what it did.
- Using a generic explainer instead of one matched to the actual model type producing slower or less accurate results.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses SHAP plots specifically for individual decisions needing justification especially in regulated industries with compliance requirements.

### 10.2 Optimization techniques

Use the explainer type matched to your model architecture since a generic explainer is often slower and less precise.

### 10.3 Performance recommendations

Cache or precompute SHAP values for predictions likely to need explanation avoiding repeated slow computation in production.

---

## 11. Real Company Usage

### 11.1 Original research

SHAP was introduced by Scott Lundberg and Su-In Lee at the University of Washington in the 2017 NeurIPS paper A Unified Approach to Interpreting Model Predictions. The fast Tree SHAP algorithm followed in later work by Lundberg and colleagues.

### 11.2 Healthcare research

Lundberg and colleagues used SHAP in a 2018 Nature Biomedical Engineering paper to explain a model that warned anaesthesiologists about low blood oxygen during surgery. Each warning came with the features that drove it.

### 11.3 Gradient boosting libraries

XGBoost and LightGBM have built in options that return SHAP contributions for each prediction. This shows how standard the method has become for tabular models.

### 11.4 Cloud ML platforms

Managed ML platforms such as Amazon SageMaker Clarify and Vertex AI explainability use Shapley value based methods to report feature attributions for deployed models.

### 11.5 Lending and insurance

Lenders and insurers use SHAP style reason codes to explain individual decisions to customers and to model risk reviewers.

### 11.6 Fraud review

Fraud analysts look at the SHAP values of a flagged transaction to decide quickly whether the alert is real. A flag driven by an unusual device and a new payee reads very differently from one driven only by a large amount.

### 11.7 Production architecture

A typical production architecture computes SHAP values on demand for a flagged or disputed prediction feeding the explanation into a customer service or compliance tool.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a SHAP explanation for one prediction from a sample classifier.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with a numeric feature set and a binary label.
2. Train a simple tree-based model and compute SHAP values for one specific row.
3. Identify which feature had the largest push toward or away from the prediction.
4. Discuss how you would explain this specific prediction to someone affected by it.

### 12.3 Production-ready approach

A production-ready approach uses a matched explainer type caches results for repeated use and always presents the base value alongside SHAP values for context.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using old tutorial code such as shap_values[1] for a classifier. In current SHAP versions this picks a row and not a class. Select the class with explanation[:, :, 1] instead. Another bug is using a slow generic explainer when TreeExplainer would be exact and much faster.

### 13.2 Debugging techniques

When a SHAP explanation looks surprising check additivity first. The base value plus the sum of SHAP values should equal the model output in the same units. For classifiers TreeExplainer on some models works in log odds instead of probability so the units may differ. Then check that the feature values shown match what the model actually saw after preprocessing.

### 13.3 Monitoring

Monitor which features most often dominate SHAP explanations across many predictions watching for an unexpected shift over time.

### 13.4 Logging

Log SHAP explanations for flagged or disputed predictions supporting later review and compliance documentation.

### 13.5 Security

Ensure SHAP explanations involving sensitive features respect appropriate access controls before being shared with a customer or external party.

### 13.6 Cost optimization

Computing SHAP values only for predictions that genuinely need explanation rather than every prediction keeps computation cost manageable.

---

## 14. Summary

### 14.1 Key takeaways

- SHAP gives each feature a push for each prediction and the pushes add up exactly to the prediction minus the base value.
- A waterfall plot explains one prediction and beeswarm and bar plots give the global picture.
- TreeExplainer is fast and exact for tree models.
- For classifiers select the class axis explicitly.

### 14.2 Important points to remember

- Use a matched explainer type for your model.
- Always present the base value alongside SHAP values.
- The next lesson covers PCA visualization which reduces many features to a few that can be plotted.

### 14.3 Quick revision

A SHAP plot explains one specific prediction showing exactly which features pushed it toward or away from the final outcome. The next lesson covers PCA visualization reducing many features down to a viewable few.

