# ICE Plots

*AI Engineer › Machine Learning Fundamentals › Explainable AI (XAI)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/ice-plots

The previous lesson covered partial dependence plots showing one averaged curve for the whole dataset. This final lesson of the module covers ICE plots that draw an individual curve for every single row revealing patterns that averaging can hide.

![One feature varied with a separate curve drawn per individual instance revealing differences an average would hide](../images/ice-plots/1785842526032-854705628.png)

*This is exactly what an ICE plot shows: individual curves per instance revealing variation that a single average curve would hide.*

---

## 1. Introduction

### 1.1 What is it?

An ICE plot short for Individual Conditional Expectation plot draws a separate curve for every single row in the dataset. Each curve shows how that one row's prediction changes as one feature is varied while every other feature of the row stays fixed.

The method was introduced by Alex Goldstein and co authors in the 2015 paper Peeking Inside the Black Box. They designed it as a direct extension of the partial dependence plot from the previous lesson. The average of all ICE curves at each grid value is exactly the partial dependence curve.

### 1.2 Why does it exist?

A partial dependence plot averages across all rows that can hide cases where different subgroups respond very differently to a feature. ICE plots exist to reveal exactly this hidden variation.

### 1.3 Why should you learn it?

ICE plots catch important interaction effects and hidden patterns that an averaged partial dependence plot alone would completely miss.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An averaged partial dependence plot might show that a medication dosage has roughly no overall effect while individual patient curves actually reveal that it helps younger patients and hurts older ones canceling out on average. ICE plots reveal exactly this kind of hidden split.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A pricing team wants to check whether a discount affects all customer segments the same way or whether some segments respond very differently. ICE plots let them see this variation directly rather than an average that could hide it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without ICE plots a team relying only on averaged partial dependence plots could completely miss important opposite-direction patterns hiding within different subgroups.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Individual curve | One row's prediction curve as a feature is swept through its range |
| Curve bundle | The full collection of individual curves overlaid on one chart |
| Heterogeneous effect | A situation where different rows respond very differently to the same feature |
| Centered ICE (c ICE) | Each curve shifted so it starts at zero at the left end of the grid which makes differences in slope easy to compare |
| Grid | The list of feature values at which every row is re scored |

### 3.2 Fundamental principles

An ICE plot performs the same feature-sweeping process as a partial dependence plot but keeps every row's resulting curve separate instead of averaging them together.

Written as a formula: for row i the ICE curve is f(x_s, x_c of row i) where x_s is the swept feature and x_c holds the row's own values for all other features. The partial dependence curve is simply the mean of these curves across rows. So whenever the ICE curves are roughly parallel the partial dependence plot tells the full story. Whenever they cross or fan out in different directions the model has an interaction between the swept feature and some other feature.

![Drawing one curve per row while sweeping the same feature overlaying all curves on one chart and the spread of curves revealing hidden variation](../images/ice-plots/1785754069818-716291447.png)

*This overlay of many individual curves is what lets ICE plots reveal variation that a single averaged curve would hide.*

### 3.3 Important components

- Individual curves one per row in the dataset.
- The curve bundle all individual curves displayed together on one chart.
- Curve spread indicating how much rows differ in their response to the feature.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a feature to study and a range of values to sweep through.
> - For each individual row calculate its predicted value at every point in that range.
> - Plot each row's resulting curve separately on the same chart.
> - Examine the spread of curves to spot any hidden variation or interaction effects.

### 4.2 Internal processing

Internally an ICE plot repeats the same sweeping calculation as a partial dependence plot but skips the final averaging step. With n rows and a grid of k values the model makes n times k predictions and returns an n by k array where each row of the array is one ICE curve.

Raw ICE curves often start at very different heights because rows have very different baseline predictions. That vertical spread can hide whether the curves actually differ in shape. Centered ICE fixes this by subtracting each curve's value at the first grid point so all curves start at zero. After centering any fanning out you see is a genuine difference in how rows respond to the feature.

### 4.3 Data flow

Each individual row flows through the model multiple times once per grid value of the chosen feature producing its own distinct curve rather than contributing to a single average.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An averaged partial dependence curve might look flat overall but individual rows can actually split into two opposite patterns that cancel each other out. Averaging quietly hides exactly this kind of interaction effect.

![An average curve looking flat overall individual rows actually splitting into two opposite patterns and averaging hiding this interaction effect](../images/ice-plots/1785754068416-535403930.png)

*This hidden variation is exactly the kind of important pattern that ICE plots are specifically designed to reveal.*

### 5.2 Component interaction

- ICE plots extend the exact same calculation as partial dependence plots covered in the previous lesson without the final averaging step.
- They pair especially well with SHAP covered earlier in this module for spotting and explaining individual variation.
- This closes out the Explainable AI module. The next module focuses on getting a trusted well-understood model into real production use.

### 5.3 Scalability considerations

ICE plots can become visually cluttered and computationally heavier with very large datasets often requiring a representative sample of rows instead of the full dataset.

### 5.4 Where it fits in production

ICE plots are commonly used during deeper model validation especially when a team suspects a feature might affect different subgroups differently.

---

## 6. Examples

### 6.1 Beginner example

Generating an ICE plot for a single feature in a simple house price model and comparing it against the matching partial dependence plot. The full code for this is in section 7.1. With only a few rows and an almost linear relationship the curves should look nearly parallel which tells you there is no strong interaction.

### 6.2 Intermediate example

Identifying a hidden interaction effect by noticing that individual ICE curves split into two distinct groups that a partial dependence plot alone would have averaged away. The code below builds a synthetic dataset where a dose helps patients younger than 50 and hurts older patients. The model learns this pattern and the ICE array exposes it.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import GradientBoostingRegressor
from sklearn.inspection import partial_dependence

rng = np.random.default_rng(0)
n = 400
age = rng.integers(20, 80, n)
dose = rng.uniform(0, 10, n)
effect = np.where(age < 50, 2.0 * dose, -2.0 * dose)
recovery = 50 + effect + rng.normal(0, 1, n)

X = pd.DataFrame({"age": age, "dose": dose})
model = GradientBoostingRegressor(random_state=0).fit(X, recovery)

result = partial_dependence(model, X, ["dose"], kind="both", grid_resolution=5)
grid = result["grid_values"][0]
average = result["average"][0]
individual = result["individual"][0]

print("grid:", np.round(grid, 1))
print("PDP average:", np.round(average, 1))
young = individual[X["age"].to_numpy() < 50].mean(axis=0)
old = individual[X["age"].to_numpy() >= 50].mean(axis=0)
print("ICE mean for age < 50:", np.round(young, 1))
print("ICE mean for age >= 50:", np.round(old, 1))
print("ICE array shape:", individual.shape)

```

Expected output:

```text
grid: [0.7 2.9 5.1 7.3 9.4]
PDP average: [50.1 49.3 48.4 48.  47.8]
ICE mean for age < 50: [51.7 56.4 59.7 63.9 68.6]
ICE mean for age >= 50: [48.9 43.6 39.3 35.2 31. ]
ICE array shape: (400, 5)
```

The PDP average barely moves from about 50 to about 48 so on its own it suggests the dose does almost nothing. Splitting the ICE curves by age shows the truth: younger patients climb from about 52 to about 69 while older patients fall from about 49 to about 31. The two effects cancel in the average.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Healthcare and credit risk teams use ICE plots during model validation to check whether a feature effect is consistent across people or varies by subgroup. For example a credit team may sweep income for a sample of applicants and confirm that predicted risk falls for everyone as income rises. If some curves rise instead the team digs into which other feature is driving that interaction before the model is approved.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example generating an ICE plot using scikit-learn.

```python
import pandas as pd
from sklearn.ensemble import RandomForestRegressor
from sklearn.inspection import PartialDependenceDisplay
import matplotlib.pyplot as plt

data = pd.DataFrame({
    "square_footage": [1000, 1200, 1500, 1800, 2000, 2200, 2500],
    "bedrooms": [2, 2, 3, 3, 4, 4, 5],
    "price": [200000, 220000, 260000, 300000, 340000, 360000, 400000]
})

X = data[["square_footage", "bedrooms"]].astype(float)
y = data["price"]

model = RandomForestRegressor(random_state=42).fit(X, y)

display = PartialDependenceDisplay.from_estimator(
    model,
    X,
    ["square_footage"],
    kind="both",
    centered=True,
    subsample=50,
    random_state=0,
)
plt.savefig("ice_square_footage.png")
print("Saved ice_square_footage.png")

```

### 7.2 Code explanation

- astype(float) converts the integer columns to floats. Recent scikit-learn versions raise a ValueError if the swept feature has integer dtype so this line is required.
- kind="individual" draws only the ICE curves while kind="both" draws the ICE curves together with the averaged partial dependence curve on top.
- centered=True draws centered ICE so every curve starts at zero and differences in slope become easy to see.
- subsample=50 draws at most 50 randomly chosen rows which keeps the chart readable on large datasets. random_state makes that sample repeatable.
- Each thin line in the resulting chart represents one row's prediction curve and the thick line is their average.

### 7.3 Best coding practices

- Use a representative sample of rows for large datasets to keep the ICE plot readable.
- Compare the ICE plot directly against its corresponding partial dependence plot to spot any hidden variation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing ICE plots through PartialDependenceDisplay and the partial_dependence function with kind set to individual or both.
- PDPbox offering more customizable ICE and partial dependence visualizations.
- ICEbox the original R package released by the authors of the ICE paper.
- H2O which includes ICE plots in its model explanation module.

### 8.2 Frameworks

Most model explainability toolkits that support partial dependence plots also support ICE plots as a closely related option.

### 8.3 Tools

Model validation dashboards increasingly include ICE plots alongside partial dependence plots for a fuller explainability picture.

### 8.4 When to use each

Use ICE plots when you suspect a feature might affect different subgroups differently or want to double check what a partial dependence plot might be hiding.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals hidden variation and interaction effects that averaging can hide.
- Provides a complete individual-level view of feature behavior.

### 9.2 Drawbacks

- Can become visually cluttered with very large datasets.
- Requires more computation than a single averaged partial dependence plot.
- Like partial dependence plots it can create unrealistic rows. Sweeping square footage to 2500 for a house that has only 2 bedrooms asks the model about a house that may never exist so curves in such regions should be trusted less.
- Shows only one feature at a time so the interaction you spot still has to be traced to the other feature responsible.

### 9.3 Trade-offs

ICE plots reveal detailed individual-level variation. But they trade away the clean easy-to-read simplicity of a single averaged partial dependence curve.

### 9.4 Common mistakes

- Generating an ICE plot on the full dataset without sampling resulting in an unreadable overcrowded chart.
- Relying only on partial dependence plots and missing important hidden variation that ICE plots would have revealed.

---

## 10. Best Practices

### 10.1 Industry standards

Generate ICE plots alongside partial dependence plots for a complete picture especially for the most important features.

### 10.2 Optimization techniques

Sample a representative subset of rows for large datasets to keep ICE plots readable and computationally manageable.

### 10.3 Performance recommendations

Look specifically for curve bundles that split into distinct groups since this often signals a meaningful interaction effect worth investigating further.

---

## 11. Real Company Usage

### 11.1 Where ICE plots came from

ICE plots were published in 2015 by Goldstein Kapelner Bleich and Pitkin in the Journal of Computational and Graphical Statistics. The authors also released the ICEbox package for R so the idea spread quickly through statistics and data science teams.

### 11.2 scikit-learn

scikit-learn added ICE support to its inspection module through the kind parameter and later added centered ICE and subsampling. Because so many Python teams already use scikit-learn this is how most engineers first meet ICE plots.

### 11.3 H2O and other explainability tools

H2O includes ICE plots in its model explanation output next to partial dependence and SHAP style views. Libraries such as PDPbox and the R packages iml and DALEX offer similar individual curve views.

### 11.4 Regulated industries

Banks lenders insurers and healthcare teams have to show that a model treats similar people consistently. ICE plots are one of the standard ways to check that a feature such as income or age moves predictions in a sensible direction for every individual and not just on average.

### 11.5 Production architecture

Production model validation pipelines generate ICE plots for the top features on a sampled set of rows. The charts are saved with the model's documentation so reviewers can compare them across model versions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Generate an ICE plot for a house price model and check whether it reveals any hidden variation not visible in the corresponding partial dependence plot.

### 12.2 Step-by-step implementation

1. Load a house price dataset with several numeric features.
2. Train a tree-based regression model.
3. Generate both a partial dependence plot and an ICE plot for the same feature.
4. Compare the two and discuss any hidden variation revealed by the ICE plot.

### 12.3 Production-ready approach

A production-ready approach generates ICE plots alongside partial dependence plots as standard practice for the most important model features.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is generating an ICE plot on an extremely large dataset without sampling producing an unreadable overcrowded chart.

### 13.2 Debugging techniques

If a partial dependence plot looks unexpectedly flat generate the corresponding ICE plot to check for hidden canceling-out variation.

### 13.3 Monitoring

Periodically regenerate ICE plots after model retraining to confirm that individual-level behavior patterns remain consistent.

### 13.4 Logging

Store ICE plots alongside partial dependence plots in model documentation for a complete explainability record.

### 13.5 Security

There are no special security concerns unique to ICE plots beyond standard data handling practices.

### 13.6 Cost optimization

Use a representative sample of rows rather than the full dataset to manage the computational cost of generating ICE plots.

---

## 14. Summary

### 14.1 Key takeaways

- ICE plots show an individual curve for every row rather than one averaged curve.
- They reveal hidden variation and interaction effects that averaging can hide.
- They can become cluttered on very large datasets without sampling.

### 14.2 Important points to remember

- Generate ICE plots alongside partial dependence plots for a complete picture.
- Sample large datasets to keep ICE plots readable.
- Look for curve bundles splitting into distinct groups.

### 14.3 Quick revision

ICE plots reveal individual-level variation in how a feature affects predictions catching hidden patterns that an averaged partial dependence plot alone would miss. This closes out the Explainable AI module. The next module focuses on getting a trusted well-understood model into real production use.

