# Feature Transformation

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/feature-transformation

The previous lesson built brand new features such as ratios and customer totals. This lesson works on features that already exist. You will change the shape of a column's values with log square root and power transforms so models can learn from them more easily.

![An existing feature transformed into a more useful form](../images/feature-transformation/1785841518739-704490986.png)

*This is exactly what feature transformation does: it reshapes a feature that already exists into a form more useful for modeling.*

---

## 1. Introduction

### 1.1 What is it?

Feature transformation applies a mathematical function to every value of an existing feature. The column keeps its meaning but its distribution changes. A log transform for example turns values of 10 thousand 1 lakh and 10 lakh into roughly evenly spaced numbers.

### 1.2 Why does it exist?

Many real columns such as income house price time on an app or number of purchases are right skewed. Most values are small and a long tail stretches far to the right. Linear models and neural networks struggle with such columns because the few huge values dominate the fit. Transformation pulls the tail in.

### 1.3 Why should you learn it?

A single well chosen transform can noticeably improve a linear model at almost no cost. It also prepares columns for the next two lessons. Normalization and standardization work much better on a column that is not heavily skewed.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sound is measured in decibels which is a logarithmic scale. Raw sound pressure from a whisper to a jet engine spans a range of millions so a plain scale would be useless. Every 10 decibels means ten times the intensity. A log transform does the same job for a skewed feature.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lender's income column runs from 15 thousand to several crore rupees a month. A linear model fitted on raw income is pulled around by the few very rich applicants. After a log transform a jump from 20 thousand to 40 thousand counts the same as a jump from 2 lakh to 4 lakh which matches how affordability really works.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without transformation the long tail of a skewed feature dominates squared error losses and distance calculations. The model ends up fitting a handful of extreme rows well and the typical rows badly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Skewness | A number describing how lopsided a distribution is. Positive means a long right tail |
| Log transform | Replacing x with log(x) or log(1 + x) to compress large values strongly |
| Square root transform | Replacing x with the square root of x which is a milder compression |
| Box-Cox transform | A power transform with a tuned parameter lambda that needs strictly positive values |
| Yeo-Johnson transform | A power transform similar to Box-Cox that also works with zero and negative values |
| Binning | Replacing a number with the range it falls in using pd.cut or pd.qcut |
| Inverse transform | The function that maps transformed values back such as expm1 for log1p |

### 3.2 Fundamental principles

The right transformation depends on the shape of the feature. A strongly right skewed feature usually needs a log. A mildly skewed one often only needs a square root. Power transforms learn the strength for you from the training data.

Transforms such as log and square root are monotonic. They never change the order of values. That is why tree based models gain almost nothing from them since trees only care about order. Linear models neural networks and distance based models gain the most.

![Log transform square root transform and power transform as common feature transformations](../images/feature-transformation/1785740966782-309179695.png)

*These three transformations cover most of the practical cases you will run into with skewed numeric data.*

### 3.3 Important components

- np.log1p for strongly right skewed data that may contain zeros.
- np.sqrt for milder skew and for count data.
- PowerTransformer from scikit-learn for Box-Cox or Yeo-Johnson with a learned lambda.
- pd.cut and pd.qcut for turning a number into ranges.
- The matching inverse function so predictions can be turned back into original units.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check the shape of the feature with skew() and a histogram on the training data.
> - Check the minimum value. Zeros rule out plain log and negatives rule out log square root and Box-Cox.
> - Choose a transform that matches the level of skew.
> - Fit any learned parameters on the training split only and apply them to both splits.
> - Recheck the skew and compare model scores with and without the transform.

### 4.2 Internal processing

np.log1p computes log(1 + x) element by element. The plus one keeps zero valid because log1p(0) is 0 while log(0) is minus infinity. PowerTransformer goes one step further. During fit() it searches for the lambda that makes the transformed training data look as close to a normal distribution as possible. By default it also standardizes the output to mean 0 and standard deviation 1.

![A heavily skewed raw feature having a log transform applied to become a more balanced model-friendly feature](../images/feature-transformation/1785740968164-3981761.png)

*This is exactly the kind of visible improvement a well-chosen transformation produces.*

### 4.3 Data flow

Raw feature values pass through the chosen function and come out with a more balanced shape. The transformed column then moves on to normalization or standardization in the next lessons. For a transformed target the model's predictions pass back through the inverse function before anyone reads them.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson reshapes the values of existing features. The next lesson covers data normalization which rescales a column into a fixed range such as 0 to 1. Transform first to fix the shape and then scale to fix the range.

### 5.2 Component interaction

- Skew is measured with the statistical tools from the NumPy and Pandas Fundamentals modules such as skew() and describe().
- Outlier handling from earlier in this module comes first. A log transform cannot fix a single wrong value as section 6.2 shows.
- Fitted transforms such as PowerTransformer follow the same fit on train only rule as the imputers in the missing value imputation lesson.
- After transformation most models still need normalization or standardization which the next two lessons cover.

### 5.3 Scalability considerations

Log and square root are vectorised and cost almost nothing even on hundreds of millions of rows. PowerTransformer needs one pass to learn lambda but it can be fitted on a sample of the training data and applied to the rest.

### 5.4 Where it fits in production

Production systems apply the exact same transform used during training to every new record. A fixed function such as log1p needs no saved state. A fitted PowerTransformer must be saved with the model and loaded at prediction time.

---

## 6. Examples

### 6.1 Beginner example

Apply log1p to an income column that contains a zero and then undo it with expm1. The round trip shows that no information is lost. The values are only re-expressed on a different scale.

```python
import numpy as np
import pandas as pd

income = pd.Series([0, 25000, 40000, 60000, 1200000], name="income")

income_log = np.log1p(income)
print(income_log.round(2).tolist())

back = np.expm1(income_log)
print(back.round(0).tolist())

# [0.0, 10.13, 10.6, 11.0, 14.0]
# [0.0, 25000.0, 40000.0, 60000.0, 1200000.0]
```

### 6.2 Intermediate example

Now compare several transforms on a skewed column of minutes spent on an app where about one user in ten has 0 minutes. Plain log is impossible because of the zeros. Yeo-Johnson is fitted on the first 800 rows only and then reused for the test rows.

```python
import numpy as np
import pandas as pd
from sklearn.preprocessing import PowerTransformer

rng = np.random.default_rng(7)
df = pd.DataFrame({"minutes_on_app": np.round(rng.exponential(scale=20, size=1000)) * (rng.random(1000) > 0.1)})
train, test = df.iloc[:800], df.iloc[800:]

results = {
    "raw": train["minutes_on_app"],
    "sqrt": np.sqrt(train["minutes_on_app"]),
    "log1p": np.log1p(train["minutes_on_app"]),
}

pt = PowerTransformer(method="yeo-johnson")
pt.fit(train[["minutes_on_app"]])
results["yeo-johnson"] = pd.Series(pt.transform(train[["minutes_on_app"]]).ravel())

for name, values in results.items():
    print(f"{name:12s} skew = {values.skew():.2f}")

test_transformed = pt.transform(test[["minutes_on_app"]])
print("learned lambda:", pt.lambdas_.round(3))

# raw          skew = 2.20
# sqrt         skew = 0.40
# log1p        skew = -0.56
# yeo-johnson  skew = -0.06
# learned lambda: [0.213]
```

Square root reduces the skew a lot. log1p overshoots and leaves a small left skew. Yeo-Johnson finds the strength that brings skew closest to 0. Remember that a lower skew is a means and not the goal. Always confirm with a model score.

> 💡 **A log cannot fix a single outlier**
> 
> Six incomes of 29 to 33 thousand plus one of 9 lakh have a skew of 2.45. After log1p the skew is still 2.44. The problem is one extreme row and not a long tail so the outlier detection lesson is the right tool here and not a transform.

### 6.3 Real-world production example

House prices are usually right skewed so price models often learn log price instead of price. scikit-learn's TransformedTargetRegressor applies the transform to the target during fit and the inverse during predict so the output comes back in rupees automatically.

```python
import numpy as np
import pandas as pd
from sklearn.compose import TransformedTargetRegressor
from sklearn.linear_model import LinearRegression

rng = np.random.default_rng(0)
area = rng.uniform(500, 3000, size=200)
price = np.exp(14 + 0.0008 * area + rng.normal(0, 0.2, size=200))
X = pd.DataFrame({"area_sqft": area})

model = TransformedTargetRegressor(
    regressor=LinearRegression(),
    func=np.log1p,
    inverse_func=np.expm1,
)
model.fit(X, price)

new_house = pd.DataFrame({"area_sqft": [1200]})
print("Predicted price in rupees:", round(model.predict(new_house)[0], -4))

# Predicted price in rupees: 3130000.0
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that applies a log transform to a right skewed income column and measures the skew before and after.

```python
import numpy as np
import pandas as pd

data = pd.DataFrame({
    "income": [18000, 22000, 25000, 30000, 34000, 41000, 52000, 75000, 140000, 400000]
})

print("Skew before:", round(data["income"].skew(), 2))

data["income_log"] = np.log1p(data["income"])

print("Skew after:", round(data["income_log"].skew(), 2))
print(data.round(2))

# Skew before: 2.67
# Skew after: 1.31
#    income  income_log
# 0   18000        9.80
# 1   22000       10.00
# 2   25000       10.13
# 3   30000       10.31
# 4   34000       10.43
# 5   41000       10.62
# 6   52000       10.86
# 7   75000       11.23
# 8  140000       11.85
# 9  400000       12.90
```

Binning is another kind of transformation. pd.cut makes equal width ranges which are almost useless on skewed data because most rows land in one bin. pd.qcut makes ranges with roughly equal numbers of rows.

```python
import pandas as pd

income = pd.Series([18000, 25000, 32000, 41000, 55000, 72000, 98000, 150000, 400000, 1200000])

equal_width = pd.cut(income, bins=3)
equal_count = pd.qcut(income, q=3, labels=["low", "mid", "high"])

print(equal_width.value_counts(sort=False))
print(equal_count.value_counts(sort=False))

# (16818.0, 412000.0]      9
# (412000.0, 806000.0]     0
# (806000.0, 1200000.0]    1
# Name: count, dtype: int64
# low     4
# mid     3
# high    3
# Name: count, dtype: int64
```

### 7.2 Code explanation

- skew() returns the sample skewness of a column. Values above about 1 usually mean strong right skew.
- np.log1p applies log(1 + x) so zero values stay valid and np.expm1 reverses it exactly.
- PowerTransformer learns lambda in fit() and stores it in lambdas_ for reuse on new data.
- pd.qcut uses quantiles so each bin holds about the same number of rows.

### 7.3 Best coding practices

- Check the minimum of a column before choosing a transform.
- Use log1p instead of log whenever zeros are possible.
- Fit learned transforms on training data only and save them with the model.
- Keep the inverse function next to the forward one when you transform a target.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy for np.log1p np.sqrt np.expm1 and other element wise functions.
- pandas for skew() pd.cut() and pd.qcut().
- scikit-learn for PowerTransformer QuantileTransformer and FunctionTransformer.
- SciPy for scipy.stats.boxcox and scipy.stats.yeojohnson on plain arrays.

### 8.2 Frameworks

scikit-learn Pipelines and ColumnTransformer let you apply a log to some columns and a power transform to others inside one object. The whole object is fitted on training data and saved with the model so training and production stay identical.

### 8.3 Tools

Histograms from pandas or Matplotlib are the quickest way to see whether a transform helped. Plot the column before and after side by side.

### 8.4 When to use each

| Situation | Transform |
|---|---|
| Strong right skew and values of zero or more | np.log1p |
| Mild right skew or count data | np.sqrt |
| Strictly positive values and you want the strength learned | PowerTransformer with method box-cox |
| Values can be zero or negative | PowerTransformer with method yeo-johnson |
| Very irregular shape or many outliers | QuantileTransformer or pd.qcut bins |
| Tree based models | Usually no transform needed |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can noticeably improve linear models and neural networks on skewed data.
- Reduces the pull of the long tail without deleting any rows.
- Simple transforms are cheap and need no saved state.

### 9.2 Drawbacks

- Transformed values are harder for people to interpret directly.
- The wrong transform can over correct and create skew in the other direction.
- Predicting a log target and converting back gives a typical value rather than the mean which can bias totals slightly.

### 9.3 Trade-offs

A transformed feature often works better for modelling but it trades away the plain meaning of the raw values. One common solution is to keep the raw column for reports and dashboards and give the transformed column to the model.

### 9.4 Common mistakes

- Applying a transform without first checking that the feature is skewed.
- Using np.log on a column with zeros and getting minus infinity.
- Fitting PowerTransformer on the full dataset before the train and test split.
- Forgetting to apply the inverse transform to predictions of a transformed target.

---

## 10. Best Practices

### 10.1 Industry standards

Look at the distribution before deciding whether a transform is needed. Choose the mildest transform that works and record the choice in your pipeline code rather than in a notebook cell.

### 10.2 Optimization techniques

Fit any learned parameters only on training data. This is the same rule you used for imputers. Wrap transforms in a ColumnTransformer so the fitted state travels with the model.

### 10.3 Performance recommendations

Compare a validation score with and without each transform before keeping it. A lower skew that does not improve the score is not worth the loss of readability.

---

## 11. Real Company Usage

### 11.1 Kaggle House Prices

The well known Kaggle competition House Prices Advanced Regression Techniques scores submissions by RMSE between the logarithm of predicted and actual sale prices. The log was chosen so errors on expensive and cheap houses count equally which is the same reasoning as this lesson.

### 11.2 Google Machine Learning Crash Course

Google's free Machine Learning Crash Course recommends log scaling for features whose values follow a power law where a few items have huge counts and most have small ones. It sits next to clipping and z-score scaling in its section on numerical data.

### 11.3 scikit-learn

scikit-learn ships PowerTransformer with Box-Cox and Yeo-Johnson along with QuantileTransformer and TransformedTargetRegressor. Its documentation includes examples comparing these transforms on skewed data.

### 11.4 Production architecture

In production the transform lives inside the saved model pipeline. Each new record passes through the same fitted transform before the model sees it and predictions pass back through the inverse when the target was transformed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use the California housing dataset from scikit-learn. Find the most skewed features transform them and measure the effect on a linear regression model.

### 12.2 Step-by-step implementation

1. Load the data with fetch_california_housing(as_frame=True) and split it into train and test.
2. Print skew() for every feature on the training split and pick the three most skewed.
3. Apply log1p or a Yeo-Johnson PowerTransformer to those features inside a ColumnTransformer.
4. Train LinearRegression with and without the transforms and compare test scores.
5. Try TransformedTargetRegressor with log1p on the target and compare again.

### 12.3 Production-ready approach

Put the transforms and the model in one Pipeline fit it on training data and save it with joblib. Load the same object for prediction so the learned lambdas and the inverse target transform are always applied the same way.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is applying a log to a column with zero or negative values. You get minus infinity or NaN that silently spreads through later steps. Check min() before transforming.

### 13.2 Debugging techniques

If transformed values look wrong run describe() on the raw column and look for zeros negatives and text values stored as numbers. Then check that the inverse transform brings a few sample values back exactly.

### 13.3 Monitoring

Monitor the skew and range of transformed features in production. If new data has negative values where training data had none a Box-Cox transform will fail and a log will return NaN.

### 13.4 Logging

Log which transform was applied to each feature and any learned parameters such as the lambdas of a PowerTransformer. This makes it possible to reproduce a model exactly.

### 13.5 Security

Transforms are not anonymisation. A log transformed salary can be turned back into the exact salary with one line of code so treat transformed sensitive columns with the same care as the raw ones.

### 13.6 Cost optimization

Simple transforms add almost no cost to a pipeline. The bigger saving is avoiding wasted training runs on a model that struggles with a skewed feature that one line of log1p would have fixed.

---

## 14. Summary

### 14.1 Key takeaways

- Feature transformation changes the shape of an existing feature's values.
- log1p suits strong right skew and sqrt suits milder skew.
- Yeo-Johnson handles zeros and negatives while Box-Cox needs strictly positive values.
- Always confirm with a model score that a transform actually helped.

### 14.2 Important points to remember

- A transform cannot fix a single wrong value. Handle outliers first.
- Fit learned transforms on training data only and save them with the model.
- Tree based models rarely need monotonic transforms.
- Apply the inverse transform to predictions of a transformed target.

### 14.3 Quick revision

Feature transformation reshapes existing values with log square root power transforms or bins so skewed features become easier for models to learn from. The next lesson covers data normalization which rescales a column into a fixed range such as 0 to 1.

