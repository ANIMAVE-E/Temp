# Partial Dependence Plots

*AI Engineer › Machine Learning Fundamentals › Explainable AI (XAI)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/partial-dependence-plots

The previous lesson covered LIME which explains one prediction by zooming in locally. Partial dependence plots take the opposite view. They show how one feature changes the model's predictions on average across the whole dataset.

![One feature varied while others are held constant showing its average effect on predictions](../images/partial-dependence-plots/1785842524465-9369915.png)

*This is exactly what a partial dependence plot shows: the average effect of one feature holding everything else steady.*

---

## 1. Introduction

### 1.1 What is it?

A partial dependence plot (PDP) shows how a model's average prediction changes as one feature changes. For each value v on a grid you set that feature to v in every row of the dataset. All other columns stay as they are. Then you predict and take the mean. Plotting those means against v gives the partial dependence curve. In symbols PD(v) is the mean over all rows i of f(v with the other features of row i). The idea comes from Jerome Friedman's 2001 paper on gradient boosting machines.

### 1.2 Why does it exist?

Permutation importance and SHAP rankings tell you how much a feature matters. They do not show the shape of the effect. Does predicted price rise steadily with area or level off after 2000 square feet? Does risk jump past a certain age? Partial dependence plots exist to show that shape in one simple chart.

### 1.3 Why should you learn it?

PDPs are one of the quickest ways to sanity check a model with domain experts. Suppose a pricing model's PDP says older flats cost more. Or a credit model's risk falls as missed payments rise. Either model has learned something wrong. Showing the curve makes such problems obvious even to people who do not read code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A property portal in Pune wants to know how its price model treats flat size. Does predicted price rise steadily with area? Does it level off for very large flats or jump at some point? A partial dependence plot for area answers this in one picture.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A pricing team wants to visually confirm that their model's relationship between a key feature and predicted price makes intuitive business sense before trusting it in production.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without partial dependence plots teams would know a feature matters but have no easy way to visualize the actual shape of its relationship with the model's predictions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Partial dependence | The average prediction when one feature is set to a fixed value in every row and the other features keep their real values |
| Grid | The values swept for the feature. scikit-learn uses grid_resolution points between the 5th and 95th percentiles by default |
| Brute method | Actually predicting on the modified dataset for every grid value. Works for any model |
| Recursion method | A fast shortcut for tree models that walks the trees instead of predicting. Its values can differ from brute by a constant |
| Two-way PDP | The average prediction over a grid of two features which reveals interactions |
| ICE curve | One curve per row before averaging. The next lesson covers these |

### 3.2 Fundamental principles

PDP answers one question. If every row had this value for the feature then what would the model predict on average? The other columns keep their real values. So the curve averages over the real mix of everything else. That is its strength and its weakness. When the feature is correlated with others the PDP creates rows that never occur in reality such as a 400 square foot flat with five bedrooms. The model's predictions on those impossible rows still go into the average.

![Picking one feature and a range of values sweeping through values while averaging predictions across all rows and plotting the resulting curve of average effect](../images/partial-dependence-plots/1785753973267-805002499.png)

*This sweep-and-average process is the entire mechanism behind building a partial dependence plot.*

### 3.3 Important components

- The feature grid: the values to sweep. These are usually a set of percentiles of the feature.
- The modified datasets: one copy of the data per grid value with the feature overwritten.
- The averaging step: the mean prediction for each copy.
- The resulting curve or for two features a heat map.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a feature and a grid of values to sweep.
> - For each grid value make a copy of the dataset and set that feature to the value in every row.
> - Predict for all rows in the copy and average the predictions.
> - Plot the averages against the grid values.
> - Check the shape with domain knowledge and look for correlation with other features.

### 4.2 Internal processing

The brute method costs one prediction pass over n rows for each grid value. With 100 grid points and 10000 rows that is a million predictions. For tree ensembles scikit-learn offers a recursion method that walks each tree once using the training sample counts at each node. It is much faster. For gradient boosting models it leaves out the initial constant prediction so its curve has the same shape as brute but is shifted. The production example below shows this.

### 4.3 Data flow

The dataset is copied once per grid value with the chosen feature overwritten. Each copy flows through the model. The mean prediction of each copy becomes one point on the curve. For a classifier the average is taken over predicted probabilities or decision function values depending on the response_method setting.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A rising curve means predictions increase as the feature grows. A flat curve means the feature barely moves the average prediction. A curve that bends or levels off shows where the effect changes. The shape of the curve is the explanation.

![A rising curve meaning the feature increases predictions as it grows a flat curve meaning the feature barely affects predictions and the curve shape revealing the feature overall relationship](../images/partial-dependence-plots/1785753974656-108305209.png)

*Reading this curve shape is the entire point of building a partial dependence plot.*

### 5.2 Component interaction

- PDPs complement permutation importance from earlier in this module. Importance says how much a feature matters and the PDP shows how.
- They are commonly used with the tree based models from Modules 10 and 11 whose effects are hard to read from the model itself.
- ICE plots in the next lesson show one curve per row instead of the average. They reveal when the average hides very different behaviour.

### 5.3 Scalability considerations

Cost grows with grid points times rows. Use a sample of a few thousand rows and 20 to 50 grid points. For tree models the recursion method avoids prediction passes entirely.

### 5.4 Where it fits in production

PDPs are generated during model validation and review. Teams look at the top features from permutation importance and confirm each curve makes business sense before the model goes live. Some regulated teams also add monotonic constraints when a PDP shows a direction that must never reverse.

---

## 6. Examples

### 6.1 Beginner example

Compute a PDP by hand and check that it matches scikit-learn. The model depends on x1 linearly with slope 2 so the curve should rise by about 6 for every step of 3.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestRegressor
from sklearn.inspection import partial_dependence

rng = np.random.default_rng(1)
X = pd.DataFrame({"x1": rng.uniform(0, 10, 500), "x2": rng.uniform(0, 10, 500)})
y = 2 * X["x1"] + np.sin(X["x2"]) + rng.normal(0, 0.2, 500)
model = RandomForestRegressor(n_estimators=100, random_state=0).fit(X, y)

grid = [2.0, 5.0, 8.0]
manual = []
for value in grid:
    X_copy = X.copy()
    X_copy["x1"] = value
    manual.append(model.predict(X_copy).mean())

library = partial_dependence(
    model, X, ["x1"], custom_values={"x1": grid}, method="brute"
)["average"][0]

print("manual PDP: ", np.round(manual, 3))
print("sklearn PDP:", np.round(library, 3))
```

```text
manual PDP:  [ 4.037  9.75  16.227]
sklearn PDP: [ 4.037  9.75  16.227]
```

The manual loop and the library give identical numbers. That loop is the whole PDP algorithm. The curve rises by about 6 per step of 3 which matches the true slope of 2 that the forest learned.

### 6.2 Intermediate example

An e-commerce model predicts extra orders from a discount. Regular customers respond positively and premium customers respond negatively. Compare the one-way PDP for discount with a two-way PDP that also includes is_premium.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestRegressor
from sklearn.inspection import partial_dependence

rng = np.random.default_rng(2)
n = 2000
X = pd.DataFrame({
    "discount": rng.uniform(0, 30, n),
    "is_premium": rng.integers(0, 2, n).astype(float),
})
y = np.where(X["is_premium"] == 1, -0.5, 0.5) * X["discount"] + rng.normal(0, 1, n)
model = RandomForestRegressor(n_estimators=100, min_samples_leaf=20, random_state=0).fit(X, y)

one_way = partial_dependence(model, X, ["discount"], custom_values={"discount": [0, 15, 30]})
print("1-way PDP for discount:", one_way["average"][0].round(2))

two_way = partial_dependence(
    model, X, ["discount", "is_premium"], custom_values={"discount": [0, 15, 30], "is_premium": [0.0, 1.0]}
)
table = pd.DataFrame(
    two_way["average"][0].T.round(2),
    index=["regular", "premium"],
    columns=["disc 0", "disc 15", "disc 30"],
)
print(table)
```

```text
1-way PDP for discount: [0.04 0.17 0.08]
         disc 0  disc 15  disc 30
regular    0.26     7.85    14.94
premium   -0.18    -7.52   -14.81
```

The one-way PDP is almost flat and suggests discount barely matters. The two-way PDP shows two strong opposite effects that cancel in the average. When a feature looks unimportant in a PDP but ranks high in permutation importance check for interactions like this. ICE plots in the next lesson make the same problem visible without guessing the second feature.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Teams often compare PDP numbers across models or use them in reports. With gradient boosting the fast recursion method leaves out the model's starting constant. The curve has the right shape but the wrong level as shown below. Use method="brute" when the actual numbers matter.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import HistGradientBoostingRegressor
from sklearn.inspection import partial_dependence

rng = np.random.default_rng(0)
X = pd.DataFrame({"a": rng.uniform(0, 10, 1000), "b": rng.uniform(0, 10, 1000)})
y = 100 + 3 * X["a"] + X["b"]
model = HistGradientBoostingRegressor(random_state=0).fit(X, y)
for method in ["recursion", "brute"]:
    pdp = partial_dependence(model, X, ["a"], custom_values={"a": [1, 9]}, method=method)
    print(f"{method:<9} a=1: {pdp['average'][0][0]:6.1f}   a=9: {pdp['average'][0][1]:6.1f}")
```

```text
recursion a=1:  -12.4   a=9:   11.7
brute     a=1:  108.0   a=9:  132.1
```

Both methods agree that moving a from 1 to 9 adds about 24. Only brute gives the actual average prediction level near 108 to 132.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example for a house price model in lakh rupees. It prints the partial dependence values for area and saves the PDPs for three features to a PNG file. The output below is exactly what it prints.

```python
import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from sklearn.ensemble import HistGradientBoostingRegressor
from sklearn.inspection import PartialDependenceDisplay, partial_dependence

rng = np.random.default_rng(0)
n = 2000
area_sqft = rng.uniform(400, 3000, n)
age_years = rng.uniform(0, 40, n)
metro_km = rng.uniform(0, 15, n)
price_lakh = (
    40
    + 0.05 * np.minimum(area_sqft, 2000)
    - 0.8 * age_years
    - 3 * np.maximum(metro_km - 5, 0)
    + rng.normal(0, 5, n)
)
X = pd.DataFrame({"area_sqft": area_sqft, "age_years": age_years, "metro_km": metro_km})

model = HistGradientBoostingRegressor(random_state=0).fit(X, price_lakh)

result = partial_dependence(model, X, ["area_sqft"], grid_resolution=6, method="brute")
for value, avg in zip(result["grid_values"][0], result["average"][0]):
    print(f"area {value:6.0f} sqft -> average predicted price {avg:6.1f} lakh")

PartialDependenceDisplay.from_estimator(model, X, ["area_sqft", "age_years", "metro_km"])
plt.tight_layout()
plt.savefig("pdp_house_prices.png")
```

```text
area    513 sqft -> average predicted price   40.0 lakh
area    984 sqft -> average predicted price   63.6 lakh
area   1456 sqft -> average predicted price   86.4 lakh
area   1927 sqft -> average predicted price  111.0 lakh
area   2398 sqft -> average predicted price  114.1 lakh
area   2870 sqft -> average predicted price  114.6 lakh
```

### 7.2 Code explanation

- The synthetic price rises with area up to 2000 square feet and then stays flat. It falls with age and falls with distance beyond 5 km from a metro station.
- partial_dependence returns a Bunch with grid_values and average. method="brute" gives true average predictions. The default recursion method for this model would shift the values by a constant.
- The printed curve rises by about 23 lakh per 470 square feet and then flattens after about 2000 square feet. The model has learned the cap that was built into the data.
- PartialDependenceDisplay.from_estimator draws one panel per feature. matplotlib.use("Agg") lets the script save the figure on a machine without a display.
- All features are floats. Recent scikit-learn versions refuse integer columns in partial dependence so convert them with astype(float) first.

### 7.3 Best coding practices

- Plot PDPs for the top features from permutation importance rather than for every column.
- Convert integer features to float before calling partial_dependence.
- Use method="brute" when you need the actual prediction level and recursion when you only need the shape quickly.
- Add kind="both" to PartialDependenceDisplay to overlay ICE curves on the average.
- Check correlations first and be careful with PDPs of correlated features.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: partial_dependence for the numbers and PartialDependenceDisplay for the plots including two-way plots and ICE overlays.
- PDPbox: a dedicated library for PDP and ICE plots with extra styling.
- Alibi: offers PartialDependence and accumulated local effects (ALE) which handle correlated features better.
- InterpretML and DALEX: include partial dependence in their model exploration dashboards.

### 8.2 Frameworks

Gradient boosting libraries such as XGBoost and LightGBM work with scikit-learn's PDP tools through their scikit-learn wrappers. They also support monotone constraints. Teams often use these when a PDP shows a direction that business rules say must never flip.

### 8.3 Tools

Model review reports usually include a grid of PDPs for the top features with a small histogram of the feature underneath. The histogram shows where the data is dense and where the curve rests on very few rows.

### 8.4 When to use each

Use a one-way PDP to see the average shape of a feature's effect. Use a two-way PDP to check a suspected interaction. Use ICE plots when you suspect the effect differs between rows. Use ALE plots when the feature is strongly correlated with others.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows the shape of a feature's effect in one simple chart.
- Works with any model that can predict.
- Easy to explain to non technical reviewers.
- Two-way plots reveal interactions between features.

### 9.2 Drawbacks

- Creates unrealistic rows when features are correlated and averages predictions on them.
- Averages can hide opposite effects in different groups as the discount example showed.
- One and two feature plots are the practical limit because people cannot read higher dimensions.
- Regions with little data can show confident looking curves that rest on very few rows.

### 9.3 Trade-offs

PDPs give a clear big picture view of a feature's average effect. They trade away the row level detail that ICE plots keep and the robustness to correlation that ALE plots offer.

### 9.4 Common mistakes

- Interpreting a PDP for a feature that is strongly correlated with another feature.
- Assuming a flat PDP means the feature is unimportant when interactions may cancel out.
- Reading the curve far into ranges where the data has few rows.
- Comparing recursion based PDP values with real prediction levels.

---

## 10. Best Practices

### 10.1 Industry standards

Generate PDPs for the most important features found by permutation importance earlier in this module and review them with a domain expert before deployment.

### 10.2 Optimization techniques

Check correlations before trusting a PDP. If two features are strongly correlated use a two-way PDP or an ALE plot instead.

### 10.3 Performance recommendations

Combine PDPs with ICE plots from the next lesson so you see both the average effect and how much individual rows differ from it.

---

## 11. Real Company Usage

### 11.1 Friedman 2001

Jerome Friedman introduced partial dependence plots in Greedy Function Approximation: A Gradient Boosting Machine (Annals of Statistics 2001) to interpret boosted tree models.

### 11.2 ALE plots

Apley and Zhu (2020) proposed accumulated local effects plots because PDPs break down with correlated features. ALE plots average local changes within narrow bins so they avoid impossible feature combinations.

### 11.3 Monotonic constraints

XGBoost and LightGBM and scikit-learn's HistGradientBoosting all support monotonic constraints. Credit and pricing teams use them when a PDP review shows that a feature must only ever push predictions in one direction.

### 11.4 Production architecture

Production model review commonly includes PDPs for the top features in the model documentation. They are regenerated after each retrain and compared with the previous version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a house price model and generate partial dependence plots for its most important features.

### 12.2 Step-by-step implementation

1. Load the California housing dataset from scikit-learn or a local property dataset.
2. Train a gradient boosting regressor and compute permutation importance on a test split.
3. Draw one-way PDPs for the top four features with method="brute".
4. Draw a two-way PDP for latitude and longitude to see the location effect.
5. Check correlations among the top features and note which PDPs might be unreliable.

### 12.3 Production-ready approach

A production-ready approach stores PDP data with each model version. It reviews the curves for the top features with a domain expert and adds monotonic constraints where a direction must never reverse.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug in recent scikit-learn versions is passing integer columns which raises a ValueError. Another is mixing recursion and brute numbers in the same report.

### 13.2 Debugging techniques

If a PDP has an unexpected shape then look at how many training rows sit in that range and check correlations with other features. Then look at ICE curves to see whether the average hides different groups.

### 13.3 Monitoring

Regenerate PDPs after every retrain and compare them with the previous model. A curve that changes direction is a red flag even if accuracy looks fine.

### 13.4 Logging

Store the grid values and averages as data and not only as images so that versions can be compared numerically.

### 13.5 Security

PDPs reveal how a model reacts to each feature. For fraud or credit models keep them internal so they do not become a guide for gaming the model.

### 13.6 Cost optimization

Use a row sample and a modest grid. Use the recursion method for quick shape checks on tree models and brute only for the final report.

---

## 14. Summary

### 14.1 Key takeaways

- A PDP shows the average prediction as one feature is swept across a grid.
- It reveals the shape of a feature's effect and not only its size.
- Correlated features and interactions can make a PDP misleading.
- Recursion and brute methods give the same shape but can differ in level for gradient boosting.

### 14.2 Important points to remember

- Check correlations before trusting a PDP.
- Convert integer features to float.
- Combine with ICE plots for a row level view.

### 14.3 Quick revision

Partial dependence plots show how a model's average prediction changes as one feature changes. They are simple and model agnostic but can mislead with correlated features or hidden interactions. The next lesson covers ICE plots which draw one curve for every row instead of a single average.

