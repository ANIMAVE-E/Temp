# Interaction Features

*AI Engineer › Machine Learning Fundamentals › Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/interaction-features

The previous lesson covered features guided by expert knowledge. This lesson covers a related but more general idea: building features from combining two existing variables together.

![Feature A and feature B combined together into a new interaction feature](../images/interaction-features/1785841525779-533163832.png)

*This is exactly what an interaction feature captures: the combined effect of two features together not just each one alone.*

---

## 1. Introduction

### 1.1 What is it?

An interaction feature is created by combining two existing features together often through multiplication to capture how they affect the target jointly. If x1 is ad spend and x2 is a festive season flag then the interaction feature is x1 times x2. It is zero outside the festive season and equal to the ad spend during it.

### 1.2 Why does it exist?

Sometimes the effect of one variable depends on the value of another. A linear model predicts y as w1 times x1 plus w2 times x2 plus a constant. In that equation one extra rupee of ad spend always adds the same w1 to sales whatever the season. Adding a third term w3 times x1 times x2 lets the effect of ad spend become w1 plus w3 during the festive season and just w1 otherwise.

### 1.3 Why should you learn it?

Many real-world patterns only appear as an interaction between variables not from either variable considered alone. Knowing how to add them by hand matters most for linear and logistic regression which are still widely used because they are fast and easy to explain.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The effect of medicine dosage often depends on a patient's body weight. Neither dosage nor weight alone tells the full story. Combined together they reveal something neither one shows on its own.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Advertising spend has a much bigger effect on sales during the holiday season than during a normal month. An interaction feature between spend and season captures this combined effect directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Linear and logistic regression add up the effect of each feature separately. They cannot learn on their own that the effect of one variable changes with another. Tree based models like random forests and gradient boosting can pick up interactions through successive splits but they still benefit when a strong interaction is given to them directly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Interaction feature | A new feature built by combining two existing features together |
| Interaction effect | A pattern where the effect of one variable depends on another |
| Multiplicative interaction | An interaction feature created by multiplying two variables together |
| Main effect | The effect of a single feature on its own which is kept in the model next to the interaction |

### 3.2 Fundamental principles

An interaction feature is most useful when there is a genuine reason to believe two variables affect the target differently together than they would separately. Always keep the two original features in the model as well. The interaction term only describes how the effect changes and the main effects still describe the baseline.

![A bedrooms feature and a bathrooms feature multiplied together to create a new total room score feature](../images/interaction-features/1785741249672-473014566.png)

*Multiplying two features is the simplest way to build an interaction. The product is not a count of rooms. It is a new signal that is large only when both inputs are large.*

### 3.3 Important components

- Multiplication of two numeric features the most common way to build an interaction.
- Combinations of a numeric and a categorical feature capturing group-specific effects.
- A validation step confirming the interaction actually improves the model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify two features that might genuinely affect the target differently together.
> - Create a new feature by combining them often through multiplication.
> - Check whether this new interaction feature relates to the target.
> - Keep the interaction only if it adds genuine value over the original features alone.

### 4.2 Internal processing

![High ad spend alone having a modest effect but high ad spend plus holiday season having a big effect and high ad spend plus off season having a small effect](../images/interaction-features/1785741251612-995172417.png)

*This is exactly the kind of pattern an interaction feature is designed to capture directly.*

### 4.3 Data flow

Two existing feature columns are combined mathematically producing a new column that captures their joint effect.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers combining two different features together. The next lesson covers combining a feature with itself called polynomial features.

![This lesson covering combining two different features with the next lesson covering combining a feature with itself](../images/interaction-features/1785741254888-876513410.png)

*Interaction features combine different variables. The next lesson extends this idea to a single variable combined with itself.*

### 5.2 Component interaction

- Interaction features often emerge from the domain knowledge covered in the previous lesson.
- Too many interaction features can lead to the dimensionality issues addressed in Module 9.
- Interaction terms are a core building block of the polynomial features covered in the next lesson.

### 5.3 Scalability considerations

The number of possible interaction pairs grows quickly as more features are added so interactions should be chosen carefully rather than created exhaustively.

### 5.4 Where it fits in production

Production pipelines calculate validated interaction features using the exact same combination logic used during training.

---

## 6. Examples

### 6.1 Beginner example

Delivery time grows with distance but rain makes every extra kilometre slower. Multiplying distance by a rain flag gives a column that is zero on dry days and equal to the distance on rainy days. A model can then learn a separate per kilometre delay for rainy days.

```python
import pandas as pd

orders = pd.DataFrame({
    "distance_km": [2, 5, 2, 5, 8, 8],
    "is_raining": [0, 0, 1, 1, 0, 1],
})

orders["distance_x_rain"] = orders["distance_km"] * orders["is_raining"]
print(orders)

# Output
#    distance_km  is_raining  distance_x_rain
# 0            2           0                0
# 1            5           0                0
# 2            2           1                2
# 3            5           1                5
# 4            8           0                0
# 5            8           1                8
```

### 6.2 Intermediate example

Checking whether an interaction actually helps. The simulated sales data below has a real festive season boost to ad spend. A linear regression is trained with and without the interaction term and both are scored on a held out test set using R2 which is 1 for perfect predictions.

```python
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(42)
n = 400
ad_spend = rng.uniform(10, 100, n)
festive = rng.integers(0, 2, n)
sales = 50 + 1.0 * ad_spend + 20 * festive + 2.0 * ad_spend * festive + rng.normal(0, 15, n)

data = pd.DataFrame({"ad_spend": ad_spend, "festive": festive, "sales": sales})
data["spend_x_festive"] = data["ad_spend"] * data["festive"]

train, test = train_test_split(data, test_size=0.25, random_state=0)

for cols in (["ad_spend", "festive"], ["ad_spend", "festive", "spend_x_festive"]):
    model = LinearRegression().fit(train[cols], train["sales"])
    r2 = model.score(test[cols], test["sales"])
    print(f"{len(cols)} features  test R2 = {r2:.3f}  coefs = {np.round(model.coef_, 2)}")

# Output
# 2 features  test R2 = 0.876  coefs = [  2.02 132.02]
# 3 features  test R2 = 0.962  coefs = [ 0.97 17.6   2.05]
```

Without the interaction the model squeezes the festive effect into one large constant jump of about 132. With it the model recovers the true story. Each rupee of ad spend adds about 1 normally and about 1 plus 2.05 during the festive season. Test R2 rises from 0.876 to 0.962.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Motor insurance pricing often uses an interaction between driver age and claim history. A past claim is a much stronger risk signal for a young driver than for an experienced one so the two are combined rather than priced separately.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example creating an interaction feature between two existing columns.

```python
import pandas as pd

data = pd.DataFrame({
    "ad_spend": [1000, 2000, 1500, 3000],
    "is_holiday_season": [0, 1, 0, 1]
})

data["spend_holiday_interaction"] = data["ad_spend"] * data["is_holiday_season"]

print(data)

# Output
#    ad_spend  is_holiday_season  spend_holiday_interaction
# 0      1000                  0                          0
# 1      2000                  1                       2000
# 2      1500                  0                          0
# 3      3000                  1                       3000
```

### 7.2 Code explanation

- Multiplying ad_spend by is_holiday_season creates a feature that is only active during the holiday season.
- This lets a model directly learn a different effect for ad spend depending on the season.
- Keep ad_spend and is_holiday_season in the feature set as well. Without the main effects the model would have to explain all ad spend effects through the interaction alone.

### 7.3 Best coding practices

- Only create interaction features with a genuine reasoned hypothesis behind them.
- Validate each interaction feature against the target before keeping it.
- Scale numeric features before multiplying them when you plan to use a regularised model so the product does not dwarf every other column.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for manually creating specific well-reasoned interaction features.
- scikit-learn PolynomialFeatures with interaction_only=True that generates every pairwise product automatically.

### 8.2 Frameworks

scikit-learn PolynomialFeatures with interaction_only=True builds every pairwise product and skips squared terms. With set_output the result stays a DataFrame with readable column names.

```python
import pandas as pd
from sklearn.preprocessing import PolynomialFeatures

X = pd.DataFrame({"ad_spend": [10, 20], "festive": [0, 1], "discount": [5, 15]})

pairs = PolynomialFeatures(degree=2, interaction_only=True, include_bias=False)
pairs.set_output(transform="pandas")
out = pairs.fit_transform(X)

print(list(out.columns))
print(out.to_string())

# Output
# ['ad_spend', 'festive', 'discount', 'ad_spend festive', 'ad_spend discount', 'festive discount']
#    ad_spend  festive  discount  ad_spend festive  ad_spend discount  festive discount
# 0      10.0      0.0       5.0               0.0               50.0               0.0
# 1      20.0      1.0      15.0              20.0              300.0              15.0
```

### 8.3 Tools

Gradient boosting libraries such as XGBoost and LightGBM learn interactions through their trees. Tools like SHAP interaction values can then show which pairs of features the model relied on together which is a good source of ideas for manual interaction features.

### 8.4 When to use each

Create interactions manually when you have a clear hypothesis and use automated tools to explore a wider range of possibilities. The next lesson covers Polynomial Features combining a feature with itself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures combined effects that neither original feature shows on its own.
- Can meaningfully improve model performance when a real interaction exists.

### 9.2 Drawbacks

- The number of possible pairs is n times n minus 1 divided by 2. Ten features give 45 pairs and 50 features give 1225 pairs.
- Interaction features can be harder to interpret than the original simpler features.

### 9.3 Trade-offs

Interaction features can reveal powerful combined effects. But they add complexity and can be difficult to interpret without careful validation.

### 9.4 Common mistakes

- Creating every possible interaction pair without any reasoned hypothesis adding pure noise.
- Forgetting to validate whether an interaction actually improves model performance.

---

## 10. Best Practices

### 10.1 Industry standards

Start with a genuine hypothesis about why two features might interact before creating the feature.

### 10.2 Optimization techniques

Use tree-based models that can sometimes capture interactions automatically as a comparison point for manually engineered interactions.

### 10.3 Performance recommendations

Limit interaction features to a reasonable well-justified set rather than generating every possible combination.

---

## 11. Real Company Usage

### 11.1 Statistics regression formulas

Interaction terms are a standard part of regression in statistics. In statsmodels formulas you write sales ~ ad_spend * festive and the library adds both main effects and their product automatically.

### 11.2 scikit-learn PolynomialFeatures

scikit-learn documents the interaction_only option of PolynomialFeatures for generating pairwise products inside a pipeline so the same terms are created at training and prediction time.

### 11.3 Factorization machines

Factorization machines were introduced by Steffen Rendle in 2010 to learn pairwise interactions between sparse features such as user and item IDs. They became a common model for click through rate prediction in online advertising.

### 11.4 Wide and Deep learning

Google's published Wide and Deep paper from 2016 used crossed features on the wide side of the model for app recommendations in Google Play. A crossed feature is an interaction between categorical values such as installed app and impression app.

### 11.5 SHAP interaction values

The open source SHAP library can compute interaction values for tree models. They split a prediction into the effect of each feature alone and the extra effect of each pair which helps you confirm that an interaction is real.

### 11.6 Insurance pricing

Generalised linear models used for insurance pricing routinely include interaction terms such as driver age with vehicle type because actuaries know these risks do not simply add up.

### 11.7 Production architecture

Production feature pipelines calculate validated interaction terms as a standard step before final model input.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Create an interaction feature for a real dataset and check whether it improves the model over the original features alone.

### 12.2 Step-by-step implementation

1. Load a dataset with two features that might interact meaningfully.
2. Create an interaction feature by combining them.
3. Compare model performance with and without the interaction feature.
4. Decide whether to keep the interaction based on that comparison.

### 12.3 Production-ready approach

A production-ready approach documents the hypothesis behind each interaction feature and validates it carefully before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is creating an interaction feature and then dropping one of the original features. The model can no longer separate the baseline effect from the change and its coefficients become misleading.

### 13.2 Debugging techniques

If adding an interaction feature does not improve results revisit whether the underlying hypothesis actually holds in the data.

### 13.3 Monitoring

Monitor interaction feature values in production for unexpected shifts caused by changes in the underlying raw features.

### 13.4 Logging

Log the reasoning and formula behind each interaction feature for future reference.

### 13.5 Security

Be careful that interaction features do not accidentally combine into something that reveals sensitive personal information.

### 13.6 Cost optimization

Limiting interaction features to a well-justified set keeps training and prediction time manageable.

---

## 14. Summary

### 14.1 Key takeaways

- Interaction features combine two existing features to capture their joint effect.
- They work best when there is a genuine reason to expect a combined effect.
- The number of possible interactions grows quickly so choose them carefully.

### 14.2 Important points to remember

- Start with a clear hypothesis before creating an interaction feature.
- Validate each interaction against the target before keeping it.
- Avoid generating every possible interaction pair without reason.

### 14.3 Quick revision

Interaction features combine two existing features to capture how they affect the target jointly beyond what either shows alone. The next lesson covers Polynomial Features combining a feature with itself.

