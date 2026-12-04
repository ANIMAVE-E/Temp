# Yeo-Johnson Transformation

*AI Engineer › Machine Learning Fundamentals › Feature Scaling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/yeo-johnson-transformation

The previous lesson covered Box-Cox a transform that works only for strictly positive values. This final lesson of the module covers Yeo-Johnson a closely related transform that also handles zero and negative values.

![Data including negative values transformed by Yeo Johnson into a normal like distribution](../images/yeo-johnson-transformation/1785841584572-750187783.png)

*This is exactly what a Yeo Johnson transformation does: it works like Box Cox but also handles negative values.*

---

## 1. Introduction

### 1.1 What is it?

The Yeo-Johnson transformation is a power transform like Box-Cox that also works for zero and negative values. For values of zero or more it applies ((x + 1)^λ − 1) / λ which is Box-Cox applied to x + 1. For negative values it applies the mirror image −((1 − x)^(2 − λ) − 1) / (2 − λ). When λ is 0 the positive branch becomes log(1 + x) and when λ is 2 the negative branch becomes −log(1 − x).

### 1.2 Why does it exist?

Box-Cox cannot handle zero or negative values at all. In-Kwon Yeo and Richard Johnson published this transform in Biometrika in 2000 to remove that limitation while keeping the same idea of a single λ fitted by maximum likelihood.

### 1.3 Why should you learn it?

Yeo-Johnson is the default method in scikit-learn's PowerTransformer. Profit and growth rates and temperature changes and many engineered difference features can be negative so this is the power transform you will use most often in practice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A thermometer that reads only above freezing is far less useful than one that reads below freezing too. Box-Cox is the first thermometer and Yeo-Johnson is the second. It applies the same kind of correction on both sides of zero.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A chain of cloud kitchens records monthly profit per outlet. New outlets often run at a loss so the column has many negative values and a long right tail from a few very profitable outlets. Box-Cox refuses this column but Yeo-Johnson can reduce its skew directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Yeo-Johnson teams shift data by an arbitrary constant to make Box-Cox work. That constant changes the result and has to be maintained forever in production. Yeo-Johnson removes the need for that hack.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Yeo-Johnson transformation | A power transform defined for all real values: positive and zero and negative |
| Lambda (λ) | The parameter fitted by maximum likelihood that controls the strength of the transform |
| Positive branch | ((x + 1)^λ − 1) / λ for x ≥ 0 or log(1 + x) when λ = 0 |
| Negative branch | −((1 − x)^(2 − λ) − 1) / (2 − λ) for x < 0 or −log(1 − x) when λ = 2 |

### 3.2 Fundamental principles

Yeo-Johnson uses one λ but applies it differently on each side of zero. Positive values are compressed like Box-Cox on x + 1. Negative values are treated with 2 − λ so the transform stays smooth and keeps the order of values across zero. A value of zero always maps to zero.

![Positive values and zero and negative values both being handled by a single unified Yeo-Johnson formula](../images/yeo-johnson-transformation/1785742186167-782697530.png)

*This flexibility is exactly what makes Yeo-Johnson more broadly applicable than Box-Cox.*

### 3.3 Important components

- The λ parameter fitted by maximum likelihood just like Box-Cox.
- The positive branch which is Box-Cox applied to x + 1.
- The negative branch which uses 2 − λ and is the key addition over Box-Cox.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check whether your data contains any zero or negative values.
> - Fit a Yeo-Johnson transform on the training data only.
> - Let the fitting process automatically find the best lambda parameter.
> - Apply the fitted transform consistently to both training and test data.

### 4.2 Internal processing

![Data that is strictly positive working fine with either method but data with zero or negative values requiring Yeo-Johnson specifically](../images/yeo-johnson-transformation/1785742187585-712445739.png)

*This simple check is exactly how to decide between the two power transform methods covered in this module.*

### 4.3 Data flow

Every value passes through the branch that matches its sign with the same fitted λ. Because of the + 1 inside the formula the result depends on the units of the feature. The same profits measured in rupees and in thousands of rupees can give different λ values. Many teams therefore express large money features in sensible units such as thousands before fitting.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered preparing numeric features for modeling through various scaling and transformation techniques. The next module shifts focus to preparing categorical features called encoding.

![This module covering preparing numeric features for modeling with the next module covering preparing categorical features](../images/yeo-johnson-transformation/1785742189040-274642851.png)

*Every technique in this module dealt with numbers. The next module tackles the equally important challenge of categories.*

### 5.2 Component interaction

- Yeo-Johnson extends the Box-Cox lesson to all real values. With λ = 0 its positive branch is the log1p transform from the log lesson.
- It is the default method of scikit-learn's PowerTransformer covered in the power transformation lesson.
- Numeric features prepared in this module feed into the algorithms that start in Module 10.

### 5.3 Scalability considerations

Fitting Yeo-Johnson is a one-dimensional optimisation like Box-Cox and stays practical even for large datasets.

### 5.4 Where it fits in production

Production systems save the fitted Yeo-Johnson lambda from training and apply it identically to every new incoming record.

---

## 6. Examples

### 6.1 Beginner example

Write the Yeo-Johnson formula by hand and confirm it matches SciPy for a fixed λ = 0.5.

```python
import numpy as np
from scipy import stats

def yeo_johnson(x, lam):
    x = np.asarray(x, dtype=float)
    out = np.empty_like(x)
    pos = x >= 0
    if lam != 0:
        out[pos] = ((x[pos] + 1) ** lam - 1) / lam
    else:
        out[pos] = np.log1p(x[pos])
    if lam != 2:
        out[~pos] = -((-x[~pos] + 1) ** (2 - lam) - 1) / (2 - lam)
    else:
        out[~pos] = -np.log1p(-x[~pos])
    return out

values = np.array([-3.0, -1.0, 0.0, 2.0, 5.0, 20.0])
lam = 0.5

print("Manual:", yeo_johnson(values, lam).round(3).tolist())
print("SciPy:", stats.yeojohnson(values, lmbda=lam).round(3).tolist())
print("lambda=0 on positives equals log1p:", np.allclose(stats.yeojohnson(values[2:], lmbda=0), np.log1p(values[2:])))

# Output:
# Manual: [-4.667, -1.219, 0.0, 1.464, 2.899, 7.165]
# SciPy: [-4.667, -1.219, 0.0, 1.464, 2.899, 7.165]
# lambda=0 on positives equals log1p: True
```

Both branches match SciPy exactly. Zero maps to zero and the order of values is preserved across zero. The last line confirms that with λ = 0 the positive branch is simply log1p.

### 6.2 Intermediate example

Compare Box-Cox and Yeo-Johnson on strictly positive order values to see how similar they are when both can be used.

```python
import numpy as np
from sklearn.preprocessing import PowerTransformer

rng = np.random.default_rng(2)
order_value = rng.lognormal(mean=6.0, sigma=0.8, size=(500, 1))

bc = PowerTransformer(method="box-cox").fit(order_value)
yj = PowerTransformer(method="yeo-johnson").fit(order_value)

bc_out = bc.transform(order_value).ravel()
yj_out = yj.transform(order_value).ravel()

print("Box-Cox lambda:", round(bc.lambdas_[0], 3))
print("Yeo-Johnson lambda:", round(yj.lambdas_[0], 3))
print("Correlation of outputs:", round(np.corrcoef(bc_out, yj_out)[0, 1], 4))

# Output:
# Box-Cox lambda: -0.065
# Yeo-Johnson lambda: -0.068
# Correlation of outputs: 1.0
```

On large positive values the two methods pick almost the same λ and their outputs are practically identical. The small difference comes from the + 1 that Yeo-Johnson adds. So on strictly positive data the choice rarely matters and on data with zeros or negatives only Yeo-Johnson works.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Finance and operations datasets often contain columns that can go negative such as profit or returns or month on month change. Yeo-Johnson can reshape such columns directly without the shift trick that Box-Cox would need.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying Yeo-Johnson to monthly profit data that contains loss months. It also shows the effect of units.

```python
import numpy as np
import pandas as pd
from sklearn.preprocessing import PowerTransformer

rng = np.random.default_rng(11)
profit = rng.gamma(shape=1.5, scale=20000, size=600) - 12000
data = pd.DataFrame({"monthly_profit": profit.round(0)})
data["profit_thousands"] = data["monthly_profit"] / 1000

raw_pt = PowerTransformer(method="yeo-johnson")
data["yj_raw_units"] = raw_pt.fit_transform(data[["monthly_profit"]]).ravel()

scaled_pt = PowerTransformer(method="yeo-johnson")
data["yj_thousands"] = scaled_pt.fit_transform(data[["profit_thousands"]]).ravel()

print("Loss months:", int((data["monthly_profit"] < 0).sum()))
print("Skew before:", round(data["monthly_profit"].skew(), 2))
print("Rupees: lambda", round(raw_pt.lambdas_[0], 3), "skew after", round(data["yj_raw_units"].skew(), 2))
print("Thousands: lambda", round(scaled_pt.lambdas_[0], 3), "skew after", round(data["yj_thousands"].skew(), 2))

# Output:
# Loss months: 139
# Skew before: 1.47
# Rupees: lambda 0.927 skew after 0.48
# Thousands: lambda 0.726 skew after 0.14
```

### 7.2 Code explanation

- PowerTransformer with method="yeo-johnson" fits without error even though 139 of 600 months are losses.
- In raw rupees the fitted λ is about 0.93 and skew only falls from 1.47 to 0.48.
- The same data expressed in thousands of rupees gets λ ≈ 0.73 and a skew of 0.14. Yeo-Johnson is not unit free so the scale of the input matters.
- Skew is not fully removed because the data has a hard lower bound from losses and a long right tail. No single λ is perfect and that is normal.

### 7.3 Best coding practices

- Use Yeo-Johnson whenever a feature can contain zero or negative values.
- Express very large values in sensible units before fitting since the + 1 makes the result depend on scale.
- Always fit the transformer only on training data and save it for consistent reuse.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn PowerTransformer where yeo-johnson is the default method.
- SciPy stats.yeojohnson for single arrays and stats.yeojohnson_normmax for finding λ.

### 8.2 Frameworks

scikit-learn Pipelines can bundle a Yeo-Johnson transform together with a model keeping the whole process consistent.

### 8.3 Tools

Q-Q plots and histograms before and after the transform help confirm visually how close a Yeo-Johnson transformed feature comes to a normal distribution.

### 8.4 When to use each

Use Yeo-Johnson whenever data might include zero or negative values and Box-Cox only when data is guaranteed strictly positive. This closes Module 5 on Feature Scaling. The next module moves into Encoding Techniques.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Works correctly with positive zero and negative values.
- A safer more broadly applicable default choice than Box-Cox.

### 9.2 Drawbacks

- Slightly more complex than Box-Cox because of the two branches.
- Not unit free. Rescaling a feature can change the fitted λ and the result.
- Like other power transforms it is harder to explain than a plain log.

### 9.3 Trade-offs

Yeo-Johnson works on any real data while Box-Cox works only on positive data. On data that is already strictly positive and large the two give almost identical results.

### 9.4 Common mistakes

- Using Box-Cox on data that might contain zero or negative values and only finding out in production.
- Fitting on raw rupee amounts in the lakhs without checking whether a unit change gives a better λ.
- Forgetting to save and reuse the fitted transformer in production.

---

## 10. Best Practices

### 10.1 Industry standards

Use Yeo-Johnson unless you are certain a feature will always remain strictly positive and you specifically need Box-Cox.

### 10.2 Optimization techniques

Compare skewness before and after the transform to confirm it genuinely improved the data shape.

### 10.3 Performance recommendations

Bundle Yeo-Johnson into a Pipeline to keep training and production behavior consistent automatically.

---

## 11. Real Company Usage

### 11.1 Yeo and Johnson 2000

In-Kwon Yeo and Richard Johnson introduced the transform in the paper A new family of power transformations to improve normality or symmetry published in Biometrika in 2000.

### 11.2 scikit-learn default

scikit-learn's PowerTransformer uses method="yeo-johnson" by default which tells you how broadly applicable the maintainers consider it.

### 11.3 SciPy

SciPy provides stats.yeojohnson and stats.yeojohnson_normmax and stats.yeojohnson_llf for transforming data and finding and scoring λ.

### 11.4 Feature-engine

The open source Feature-engine library offers a YeoJohnsonTransformer that applies the transform to selected DataFrame columns inside scikit-learn pipelines.

### 11.5 scikit-learn documentation

The scikit-learn example Map data to a normal distribution shows Yeo-Johnson next to Box-Cox and QuantileTransformer on several skewed and negative valued distributions.

### 11.7 Production architecture

Production pipelines save the fitted Yeo-Johnson transformer with the model and apply it unchanged to every live prediction.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply a Yeo-Johnson transform to a real dataset that includes negative values.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric column that includes negative values.
2. Confirm Box-Cox would fail on this data.
3. Apply a Yeo-Johnson transform instead.
4. Compare skewness before and after the transform.

### 12.3 Production-ready approach

A production-ready approach saves the fitted Yeo-Johnson transformer and applies it identically to every new incoming record.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using Box-Cox by default and only discovering its strictly positive limitation when production data unexpectedly includes a negative value.

### 13.2 Debugging techniques

If a power transform throws an error in production check whether Box-Cox was used on data that could include zero or negative values.

### 13.3 Monitoring

Monitor the distribution of Yeo-Johnson transformed features in production for unexpected shifts over time.

### 13.4 Logging

Log the fitted lambda parameter used by the Yeo-Johnson transformer for easier debugging later.

### 13.5 Security

Yeo-Johnson has no special security concerns. Validate inputs at the API boundary so missing or non-numeric values are handled before the transform.

### 13.6 Cost optimization

Fitting the Yeo-Johnson lambda once and reusing it avoids repeated unnecessary parameter searches in production.

---

## 14. Summary

### 14.1 Key takeaways

- Yeo-Johnson is a power transform that works with positive zero and negative values.
- It removes the strictly positive limitation that Box-Cox has.
- It is generally a safer default choice for real-world data.

### 14.2 Important points to remember

- Default to Yeo-Johnson unless a feature is guaranteed strictly positive.
- The two methods perform similarly on strictly positive data.
- Save and reuse the fitted transformer consistently in production.

### 14.3 Quick revision

Yeo-Johnson is a power transform that works with positive zero and negative values making it a safer default than Box-Cox. This closes Module 5 on Feature Scaling. The next module moves into Encoding Techniques preparing categorical features for modeling.

