# Feature Creation

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/feature-creation

The previous lesson pulled useful pieces such as day of week and delivery time out of datetime columns. That was already a kind of feature creation. This lesson widens the idea. You will build brand new columns from ratios sums group summaries and simple business rules using pandas.

![Raw data combined and derived into a brand new feature](../images/feature-creation/1785841516523-1211175.png)

*This is exactly what feature creation does: it derives a genuinely new feature from the raw data available.*

---

## 1. Introduction

### 1.1 What is it?

Feature creation means building new input columns for a model from the data you already have. A feature is any column the model learns from. A created or derived feature is one you calculate yourself such as age from a date of birth or price per square foot from price and area.

### 1.2 Why does it exist?

Raw data often hides useful information in a form a model cannot use directly. A model sees price and area as two separate numbers. It does not automatically know that the ratio between them is what buyers really compare. Feature creation hands that relationship to the model directly.

### 1.3 Why should you learn it?

Well designed features often improve a model more than switching to a fancier algorithm. They also make models easier to explain. Telling a manager that days since last order matters is far clearer than pointing at a raw timestamp.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A birth date alone does not directly tell you how old someone is. Calculating age from that birth date creates a new and far more directly useful piece of information. An insurance pricing model cares about age and not about the exact calendar day someone was born.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online store has one row per order but wants to predict which customers will stop buying. The model needs one row per customer. Creating total spend order count average order value and days since last order turns a long order log into exactly the summary the model needs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without feature creation a model is limited to the raw columns it was given. Simple models such as linear regression cannot invent a ratio or a group total on their own. Even powerful tree models learn faster and generalise better when the most useful relationships are given to them directly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Feature | An individual measurable input column used by a model |
| Derived feature | A new feature calculated from one or more existing columns |
| Ratio feature | One column divided by another such as price per square foot |
| Aggregate feature | A group summary such as total spend per customer built with groupby |
| Binning | Turning a number into ranges such as small medium and large with pd.cut |
| Domain knowledge | Real world understanding of a problem that suggests which features matter |
| Data leakage | Using information in a feature that would not be available at prediction time |

### 3.2 Fundamental principles

The best new features usually come from understanding the problem and not from blindly combining columns. Ask what a human expert would look at. A loan officer looks at EMI as a share of salary. A delivery manager looks at time since order. Those questions point straight at useful features.

The second principle is time. A feature may only use information that exists at the moment a prediction is made. Total spend including next month's orders looks great in training and fails completely in production.

![A birth date becoming the new feature age and purchase history becoming the new feature total spend both leading to better model input](../images/feature-creation/1785740886893-590303293.png)

*These two simple examples show exactly the kind of transformation feature creation is about.*

### 3.3 Important components

- Arithmetic combinations of existing columns such as ratios differences and sums.
- Date based features such as age tenure and days since an event.
- Group summaries built with groupby() and agg() or transform().
- Bins and flags built with pd.cut() and boolean conditions.
- A validation step that checks whether each new feature actually helps.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Understand the business problem and what might genuinely matter for it.
> - Write down candidate features with a one line reason for each.
> - Build them with vectorised pandas operations inside one function.
> - Check each one against the target with a quick correlation or a model comparison.
> - Keep the features that add value and drop the rest.

### 4.2 Internal processing

Most created features are vectorised column operations. When you write df['a'] / df['b'] pandas divides the two columns element by element in fast compiled code and lines up rows by their index. Group features add one extra step. groupby() splits rows by a key then agg() returns one row per group while transform() returns a value for every original row so the result fits straight back into the table.

![Understanding the business problem combining or transforming existing columns and checking if the new feature actually helps](../images/feature-creation/1785740889552-331129810.png)

*This three-step loop is exactly how experienced practitioners approach feature creation in real projects.*

### 4.3 Data flow

Raw columns go in. Each candidate feature is calculated as a new column. The candidates are scored against the target and only the useful ones move on to transformation and scaling in the next lessons of this module.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers creating brand new features. The next lesson covers feature transformation which reshapes the values of features that already exist such as taking the log of a skewed column.

![This lesson covering creating brand new features with the next lesson covering reshaping features that already exist](../images/feature-creation/1785740891134-184500209.png)

*Creating new features and reshaping existing ones are two closely related complementary parts of feature engineering.*

### 5.2 Component interaction

- Group features reuse groupby() agg() and transform() from the Data Manipulation module.
- Date features build directly on the dt accessor from the previous lesson.
- Created features usually need transformation and scaling later in this module before linear models and neural networks use them well.
- Leakage rules from the missing value imputation lesson apply here too. Anything learned from data must come from the training rows only.

### 5.3 Scalability considerations

Keep feature logic vectorised. A ratio computed with column arithmetic runs on millions of rows in well under a second while apply() with a Python function can take minutes. For very large order logs compute group features inside the database or in chunks and then join the results.

### 5.4 Where it fits in production

Production systems run the exact same feature code for training and for live prediction. The safest way is one function that takes raw data and a cutoff time and returns the feature table. Both the training job and the prediction service call that function.

---

## 6. Examples

### 6.1 Beginner example

Create an age column from a date of birth. A fixed reference date keeps the result reproducible. Dividing the number of days by 365 gives an age that is close enough for a model although it can be off by one day around a birthday.

```python
import pandas as pd

customers = pd.DataFrame({
    "name": ["Asha", "Ravi", "Neha"],
    "date_of_birth": ["1990-04-12", "1985-11-30", "2001-08-05"],
})
customers["date_of_birth"] = pd.to_datetime(customers["date_of_birth"])

reference_date = pd.Timestamp("2026-01-01")
customers["age"] = (reference_date - customers["date_of_birth"]).dt.days // 365

print(customers)

#    name date_of_birth  age
# 0  Asha    1990-04-12   35
# 1  Ravi    1985-11-30   40
# 2  Neha    2001-08-05   24
```

### 6.2 Intermediate example

House data gives a ratio a flag and a bin in a few lines. Notice the house with an area of 0. That is a bad record and dividing by it would produce infinity. Replacing 0 with NaN first turns the result into a missing value you can see and handle.

```python
import numpy as np
import pandas as pd

houses = pd.DataFrame({
    "price_lakh": [85, 120, 64, 210, 95],
    "area_sqft": [950, 1400, 0, 2100, 1000],
    "bedrooms": [2, 3, 1, 4, 2],
})

houses["price_per_sqft"] = (houses["price_lakh"] * 100000 / houses["area_sqft"].replace(0, np.nan)).round(0)
houses["sqft_per_bedroom"] = houses["area_sqft"] / houses["bedrooms"]
houses["size_band"] = pd.cut(houses["area_sqft"], bins=[0, 1000, 1800, np.inf], labels=["small", "medium", "large"], include_lowest=True)
houses["is_large_family_home"] = (houses["bedrooms"] >= 3).astype(int)

print(houses[["price_per_sqft", "sqft_per_bedroom", "size_band", "is_large_family_home"]])

#    price_per_sqft  sqft_per_bedroom size_band  is_large_family_home
# 0          8947.0        475.000000     small                     0
# 1          8571.0        466.666667    medium                     1
# 2             NaN          0.000000     small                     0
# 3         10000.0        525.000000     large                     1
# 4          9500.0        500.000000     small                     0
```

### 6.3 Real-world production example

Churn models in e commerce work on one row per customer. The function below builds features only from orders placed before a cutoff date. Training uses an older cutoff and prediction uses today. Orders after the cutoff can never leak into the features.

```python
import pandas as pd

def build_features(orders, cutoff):
    past = orders[orders["order_date"] < cutoff]
    feats = past.groupby("customer_id").agg(
        total_spend=("amount", "sum"),
        order_count=("amount", "count"),
        last_order=("order_date", "max"),
    )
    feats["days_since_last_order"] = (cutoff - feats["last_order"]).dt.days
    return feats.drop(columns="last_order")

orders = pd.DataFrame({
    "customer_id": [1, 1, 1, 2, 2, 3],
    "order_date": pd.to_datetime(["2025-09-02", "2025-10-15", "2025-12-20", "2025-08-11", "2025-12-28", "2025-11-05"]),
    "amount": [1200, 800, 2500, 450, 600, 3000],
})

print(build_features(orders, pd.Timestamp("2025-12-01")))

#              total_spend  order_count  days_since_last_order
# customer_id                                                 
# 1                   2000            2                     47
# 2                    450            1                    112
# 3                   3000            1                     26
```

Compare this with the output in section 7.1 which used every order. With the cutoff of 1 December customer 1 has spent 2000 and not 4500 because the December order has not happened yet from the model's point of view.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that turns an order log into customer level features with groupby() and named aggregations.

```python
import pandas as pd

orders = pd.DataFrame({
    "customer_id": [1, 1, 1, 2, 2, 3],
    "order_date": pd.to_datetime(["2025-09-02", "2025-10-15", "2025-12-20", "2025-08-11", "2025-12-28", "2025-11-05"]),
    "amount": [1200, 800, 2500, 450, 600, 3000],
})

cutoff = pd.Timestamp("2026-01-01")

features = orders.groupby("customer_id").agg(
    total_spend=("amount", "sum"),
    order_count=("amount", "count"),
    last_order=("order_date", "max"),
)
features["avg_order_value"] = features["total_spend"] / features["order_count"]
features["days_since_last_order"] = (cutoff - features["last_order"]).dt.days
features = features.drop(columns="last_order")

print(features)

#              total_spend  order_count  avg_order_value  days_since_last_order
# customer_id                                                                  
# 1                   4500            3           1500.0                     12
# 2                   1050            2            525.0                      4
# 3                   3000            1           3000.0                     57
```

### 7.2 Code explanation

- groupby('customer_id').agg() with named aggregations returns one row per customer and gives each new column a clear name.
- avg_order_value is a ratio feature created from two aggregate features.
- days_since_last_order subtracts the last order date from a fixed cutoff and uses dt.days to get a plain integer.
- The helper column last_order is dropped once it has been used so only model ready numbers remain.

### 7.3 Best coding practices

- Wrap feature logic in one function so training and prediction use identical code.
- Use a fixed cutoff or reference date instead of today's date inside feature code.
- Guard every division against zero by replacing 0 with NaN first.
- Give features clear names that say what and over which period such as spend_last_90_days.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for column arithmetic groupby() agg() transform() pd.cut() and the dt accessor.
- NumPy for np.where() np.log1p() and other fast element wise maths.
- scikit-learn PolynomialFeatures for automatically creating products of numeric columns.

### 8.2 Frameworks

scikit-learn Pipelines can wrap custom feature code with FunctionTransformer so the same logic runs during fit and predict. Featuretools is an open source library that automatically builds aggregate features across related tables.

### 8.3 Tools

Feature stores such as the open source Feast keep feature definitions and values in one place. Teams then reuse the same tested features across many models and serve them at low latency.

### 8.4 When to use each

Use plain pandas inside a function for most projects. Add a Pipeline when the features must travel with a scikit-learn model. Consider a feature store only when several teams or models need the same features online.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Often improves model performance more than switching algorithms.
- Puts domain knowledge directly into the data the model sees.
- Makes models easier to explain because features have business meaning.

### 9.2 Drawbacks

- Too many weak features add noise and slow down training.
- A carelessly built feature can leak future or target information.
- Every feature is code that must be maintained and kept identical in production.

### 9.3 Trade-offs

More features can capture more signal but each one adds complexity and risk. A small set of well reasoned features usually beats hundreds of automatic combinations especially on small datasets.

### 9.4 Common mistakes

- Creating a feature from information that is not available at prediction time.
- Using today's date inside feature code so results change every day.
- Dividing by a column that can be zero and getting infinity in the data.
- Keeping a new feature without checking that it helps.

---

## 10. Best Practices

### 10.1 Industry standards

Base features on domain reasoning and write down why each one exists. Compute every feature relative to a cutoff time. Keep one shared function for training and serving.

### 10.2 Optimization techniques

Validate a new feature before keeping it. A quick first check is its correlation with the target. In the house data below area alone tracks price strongly while the created area per year of age feature is weaker. Creating it did not help.

```python
import pandas as pd

df = pd.DataFrame({
    "price_lakh": [42, 58, 61, 75, 88, 96, 120, 135],
    "area_sqft": [600, 900, 750, 1100, 1000, 1350, 1500, 1800],
    "age_years": [25, 10, 3, 18, 2, 8, 5, 12],
})
df["area_x_newness"] = df["area_sqft"] / (1 + df["age_years"])

print(df.corr()["price_lakh"].drop("price_lakh").round(2))

# area_sqft         0.97
# age_years        -0.39
# area_x_newness    0.47
# Name: price_lakh, dtype: float64
```

Correlation only catches straight line relationships. The stronger check is to train the same model with and without the feature and compare the validation score.

### 10.3 Performance recommendations

Prefer vectorised column operations and groupby() over loops and apply(). Compute expensive group features once and join them instead of recomputing them for every model.

---

## 11. Real Company Usage

### 11.1 Uber

Uber described its Michelangelo machine learning platform publicly in 2017. A central part of it is a shared feature store so that features such as a restaurant's average meal preparation time over recent days can be computed once and reused by many models.

### 11.2 Airbnb

Airbnb has spoken publicly about Zipline its internal framework for defining features once and producing point in time correct training data from them. The aim is the same as section 6.3. Features must only use data that existed at the moment of each prediction.

### 11.3 Feast

Feast is an open source feature store started by Gojek with Google Cloud. It exists to solve exactly the problems in this lesson. It keeps feature definitions in one place and returns point in time correct values so training data does not leak future information.

### 11.4 Production architecture

A typical production setup has batch jobs that compute features from raw tables on a schedule. The results are stored in an offline store for training and an online store for fast lookups during prediction. The same feature definitions feed both.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take any order or transaction dataset such as the public Online Retail dataset from the UCI repository. Build a customer level feature table and check which features relate most to future spending.

### 12.2 Step-by-step implementation

1. Load the transactions and convert the date column with pd.to_datetime().
2. Pick a cutoff date and split orders into before and after.
3. Build features from the before part only such as total spend order count average order value and days since last order.
4. Build a target from the after part such as spend in the next 90 days.
5. Check the correlation of each feature with the target and keep the useful ones.

### 12.3 Production-ready approach

Put the feature code in one function that takes raw orders and a cutoff. Write a small test that checks no order after the cutoff affects the output. Call the same function from the training script and from the prediction service.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a feature calculated differently in production than in training. Typical causes are a different cutoff date a different time zone or a filter that exists in one code path but not the other.

### 13.2 Debugging techniques

If a model looks brilliant in validation but fails live suspect leakage first. Check whether any feature uses dates after the prediction time or uses the target itself. Then compute features for a few customers by hand and compare them with the pipeline output.

### 13.3 Monitoring

Track the distribution of each created feature in production such as its mean and share of missing values. A sudden shift often means an upstream column changed meaning.

### 13.4 Logging

Log the feature code version and the cutoff used for each training run so any model can be traced back to exactly how its features were built.

### 13.5 Security

Be careful that combined features do not reveal sensitive personal information. A pin code joined with a birth date and gender can be enough to identify a person even when names are removed.

### 13.6 Cost optimization

Drop features that do not help. Every extra feature costs compute during training and storage and lookup time during prediction.

---

## 14. Summary

### 14.1 Key takeaways

- Feature creation builds new model inputs from existing columns.
- Ratios date differences group summaries bins and flags are the most common kinds.
- groupby() with agg() gives one row per group and transform() keeps one value per original row.
- Always validate that a new feature helps before keeping it.

### 14.2 Important points to remember

- Only use information available at prediction time and compute features relative to a cutoff.
- Guard divisions against zero and avoid using today's date inside feature code.
- Keep one feature function for both training and production.

### 14.3 Quick revision

Feature creation builds useful new columns from raw data using ratios dates group summaries and domain rules. Build them with vectorised pandas code inside one function and keep only the ones that help. The next lesson covers feature transformation which reshapes the values of existing features.

