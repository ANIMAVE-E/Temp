# Handling Missing Values

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/handling-missing-values

The previous lesson covered selecting columns so you can now pull out exactly the part of a table you need. This lesson covers the first real cleaning job you will do on those columns: handling missing values. These are gaps where data should exist but does not. A customer skipped the age field on a sign up form. A sensor went offline for an hour. A join with another table found no match. Every real dataset has some and pandas gives you a small set of tools to find them and deal with them on purpose.

![A dataset with gaps where values should be fixed by handling missing values filling or removing those gaps resulting in a complete dataset ready for reliable analysis](../images/handling-missing-values/1785920125697-335405234.png)

*This is exactly what handling missing values does: turning a dataset full of gaps into one that is complete and reliable.*

---

## 1. Introduction

### 1.1 What is it?

Handling missing values means deciding how to deal with gaps in a dataset. You either fill them with a reasonable value remove the affected rows or columns or keep them but mark them clearly. In pandas a gap usually shows up as NaN which stands for Not a Number. Text columns may show None or NaN and date columns show NaT.

### 1.2 Why does it exist?

Most machine learning models in scikit-learn refuse to train on data that contains NaN and raise an error. Worse pandas statistics quietly skip NaN by default so a mean or a total can look perfectly normal while being calculated on far fewer rows than you think. Handling missing values turns those silent decisions into explicit ones.

### 1.3 Why should you learn it?

You will do this on almost every dataset you touch. It is also the step where a careless choice most often changes the answer. Filling missing ages with 0 for example drags the average age down and teaches a model that some customers are newborn babies. Learning the basic tools here sets you up for the deeper imputation techniques in the Data Cleaning and Feature Engineering module later in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A college feedback form has fifty questions and some students leave a few blank. The office can call those students back drop their forms or fill the blanks with a sensible default like Not answered. Each choice changes the final report. Handling missing values makes that same deliberate choice for a dataset instead of leaving it to chance.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team reported average order value from a table where a third of the rows had no amount because a payment callback failed. pandas skipped those rows in the mean without any warning so the report looked fine but described only two thirds of the orders. One line of `df.isna().sum()` before the report would have exposed the gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The data inspection lesson showed you how to spot gaps with info() and describe(). Handling missing values is the deliberate next step: measuring exactly how many gaps each column has and actually deciding what to do about each one.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Missing value | A gap in the data where a value should exist but does not |
| NaN | The floating point marker pandas uses for a missing number |
| None | Python's own empty value. pandas treats it as missing and usually converts it to NaN |
| pd.NA and NaT | The missing marker for nullable dtypes such as Int64 and the missing marker for dates |
| Imputation | Filling a missing value with a reasonable estimated value |
| Deletion | Removing a row or column with too many missing values |
| Flagging | Adding a True or False column that records where a value was missing |

### 3.2 Fundamental principles

Ignoring missing values leaves gaps in place quietly breaking later steps. Handling missing values instead deliberately fills or removes those gaps first.

![Ignoring missing values leaving gaps in place quietly breaking later steps compared with handling missing values deliberately filling or removing those gaps first](../images/handling-missing-values/1785920127719-755288599.png)

*This comparison shows exactly why handling missing values matters: an unhandled gap causes silent problems later.*

One rule you must know first: NaN is not equal to anything not even itself. np.nan == np.nan is False. That means df[df['age'] == np.nan] never finds a single row. Always use isna() or notna() to test for missing values.

```python
import numpy as np
import pandas as pd

print(np.nan == np.nan)         # False
print(pd.isna(np.nan))          # True
print(pd.isna(None))            # True
```

A second rule: a regular int64 column cannot hold NaN. The moment one value is missing pandas stores the whole column as float64 which is why customer_id in the table below shows 1.0 2.0 and so on. The Changing Data Types lesson shows the nullable Int64 type that avoids this.

### 3.3 Important components

- Identification finding exactly where values are missing with isna() and counting them per column.
- A handling strategy deciding whether to drop fill or flag each column's gaps.
- Consistent application applying that strategy the same way every time the data is refreshed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Count missing values per column with `df.isna().sum()`.
> - Decide per column whether to drop fill or flag the gaps.
> - Apply the chosen strategy with `dropna` and `fillna`.
> - Check `df.isna().sum()` again to confirm no unexpected gaps remain.

### 4.2 Internal processing

Here is a small customer table with gaps in every column. The rest of the lesson uses it. isna() returns a True or False table of the same shape and calling sum() on it counts the True values in each column. mean() gives the share of missing values which is often easier to judge.

```python
import pandas as pd

df = pd.DataFrame({
    "customer_id": [1, 2, None, 4, 5],
    "city": ["Pune", None, "Indore", "Pune", "Bhopal"],
    "age": [25, None, 40, 35, None],
    "monthly_spend": [1200.0, 800.0, None, 450.0, 950.0],
})
print(df)
#    customer_id    city   age  monthly_spend
# 0          1.0    Pune  25.0         1200.0
# 1          2.0     NaN   NaN          800.0
# 2          NaN  Indore  40.0            NaN
# 3          4.0    Pune  35.0          450.0
# 4          5.0  Bhopal   NaN          950.0

print(df.isna().sum())
# customer_id      1
# city             1
# age              2
# monthly_spend    1
# dtype: int64

print((df.isna().mean() * 100).round(1))
# customer_id      20.0
# city             20.0
# age              40.0
# monthly_spend    20.0
# dtype: float64
```

![Identifying where values are missing in the dataset deciding whether to fill or remove each missing value applying the chosen strategy consistently across the data dataset no longer having unexpected gaps](../images/handling-missing-values/1785920130019-195553261.png)

*This flow is exactly the practical process behind turning a dataset with gaps into a complete one.*

Also notice how pandas statistics behave around gaps. mean() and sum() skip NaN by default. That is convenient but it is also exactly how the business problem in section 2.2 happened.

```python
print(df["age"].mean())             # 33.333333333333336  average of 25 40 and 35 only
print(df["age"].fillna(0).mean())   # 20.0  filling with 0 drags the average down
```

### 4.3 Data flow

There are three common strategies. Deletion removes rows or columns with dropna(). Imputation fills gaps with fillna() using a constant the mean the median the most common value or the previous value in time order. Flagging adds a column that records where a value was missing so a model or an analyst can still see it.

```python
print(len(df.dropna()))                         # 2  rows with no gaps at all
print(len(df.dropna(subset=["customer_id"])))   # 4  only rows missing customer_id are dropped
print(len(df.dropna(thresh=3)))                 # 3  keep rows with at least 3 real values

filled = df.fillna({"city": "Unknown", "age": df["age"].median()})
print(filled["city"].tolist())   # ['Pune', 'Unknown', 'Indore', 'Pune', 'Bhopal']
print(filled["age"].tolist())    # [25.0, 35.0, 40.0, 35.0, 35.0]
```

![Common missing value strategies including deletion removing rows or columns with too many gaps imputation filling gaps with a reasonable estimated value and flagging marking a value as missing rather than guessing](../images/handling-missing-values/1785920132489-347837647.png)

*Recognizing these strategies together is exactly what a developer needs to choose the right approach for a specific dataset.*

For data in time order such as daily prices or sensor readings ffill() carries the last known value forward bfill() pulls the next value back and interpolate() draws a straight line between the neighbours.

```python
readings = pd.Series([10, None, None, 13])
print(readings.ffill().tolist())        # [10.0, 10.0, 10.0, 13.0]
print(readings.bfill().tolist())        # [10.0, 13.0, 13.0, 13.0]
print(readings.interpolate().tolist())  # [10.0, 11.0, 12.0, 13.0]
```

> **Plain dropna() is usually too aggressive**
> 
> Our table has only five rows and one or two gaps per column yet dropna() with no arguments keeps just two rows. On wide real tables it can throw away almost everything. Use subset to drop only on the columns that truly matter.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A raw dataset with gaps enters the cleaning step. Missing values are counted per column and a strategy is chosen for each one. That strategy is applied the same way on every run producing a complete dataset plus a small report of what was dropped or filled.

![A dataset with gaps that could break downstream analysis or models missing values identified and a handling strategy chosen strategy applied consistently across the whole dataset complete dataset safe to use for analysis or modeling](../images/handling-missing-values/1785920134312-383941655.png)

*This end-to-end view is exactly how handling missing values fits into a real dataset with gaps that could break downstream work.*

### 5.2 Component interaction

- The next lesson covers removing duplicates catching entries that appear more than once. Handle missing values first because two copies of a record can differ only by a gap.
- This builds directly on the data inspection lesson where info() first showed you the non null counts.
- Module 4 Data Cleaning and Feature Engineering returns to this topic in Missing Value Imputation with model based methods such as scikit-learn's KNNImputer.

### 5.3 Scalability considerations

Write the strategy as a function that takes a DataFrame and returns a cleaned one. The same function then runs on a thousand rows or ten million rows and on every daily refresh without anyone deciding again by hand. Compute fill values such as a median once on training data and reuse them on new data so the two never drift apart.

### 5.4 Where it fits in production

In a production pipeline this step sits right after loading and type fixing and before feature engineering and model training. The fill values are saved alongside the model so predictions on fresh data are cleaned with exactly the same numbers.

---

## 6. Examples

### 6.1 Beginner example

Fill the missing monthly_spend values with the column mean so every customer has a number.

```python
spend = df["monthly_spend"].fillna(df["monthly_spend"].mean())
print(spend.tolist())
# [1200.0, 800.0, 850.0, 450.0, 950.0]
```

### 6.2 Intermediate example

Drop rows that are missing the critical customer_id and fill the optional columns with different rules in one fillna call: a label for city and the median for age. The median is safer than the mean when a few extreme values could pull the average.

```python
partly_clean = (
    df.dropna(subset=["customer_id"])
      .fillna({"city": "Unknown", "age": df["age"].median()})
)
print(partly_clean.isna().sum().tolist())
# [0, 0, 0, 0]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An online store fills a missing shipping weight with the median weight of other products in the same category while dropping any order record that has no customer identifier because nothing useful can be done with an order that belongs to nobody. Filling by group like this uses groupby and transform which you will learn in the Data Manipulation module.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete cleaning function that applies a different rule to each column and keeps a flag for the imputed ages.

```python
import pandas as pd


def handle_missing_values(df):
    df = df.dropna(subset=["customer_id"]).copy()
    df["age_was_missing"] = df["age"].isna()
    df["age"] = df["age"].fillna(df["age"].median())
    df["city"] = df["city"].fillna("Unknown")
    df["customer_id"] = df["customer_id"].astype("int64")
    return df


if __name__ == "__main__":
    data = pd.DataFrame({
        "customer_id": [1, 2, None, 4, 5],
        "city": ["Pune", None, "Indore", "Pune", "Bhopal"],
        "age": [25, None, 40, 35, None],
        "monthly_spend": [1200.0, 800.0, None, 450.0, 950.0],
    })
    print("Missing before:", data.isna().sum().sum())

    cleaned = handle_missing_values(data)
    print(cleaned)
    print("Missing after:", cleaned.isna().sum().sum())

# Missing before: 5
#    customer_id     city   age  monthly_spend  age_was_missing
# 0            1     Pune  25.0         1200.0            False
# 1            2  Unknown  30.0          800.0             True
# 3            4     Pune  35.0          450.0            False
# 4            5   Bhopal  30.0          950.0             True
# Missing after: 0
```

### 7.2 Code explanation

- dropna(subset=['customer_id']) removes only the row missing the essential identifier. Its monthly_spend gap goes with it.
- .copy() gives the function its own DataFrame so later column assignments never touch the caller's data.
- age_was_missing records which ages were estimated before fillna overwrites the gaps.
- The median age is 30 here not the 33.3 mean from section 4.2 because it is computed after the Indore row was dropped. Order of steps changes fill values so keep it fixed.
- astype('int64') turns customer_id back into whole numbers once no gaps remain.

### 7.3 Best coding practices

- Choose deletion for essential fields where a missing value genuinely makes the row unusable.
- Choose imputation for less critical fields where a reasonable estimate is better than losing the whole row.
- Pass a dict to fillna so each column's rule is written in one visible place.
- Avoid inplace=True and chained calls like df['age'].fillna(..., inplace=True). Under pandas 3 copy on write the chained form does not change df at all. Assign the result back instead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing isna dropna fillna ffill bfill and interpolate as the core tools.
- scikit-learn providing SimpleImputer for mean median most frequent or constant filling inside a model pipeline and KNNImputer for filling from similar rows.

### 8.2 Frameworks

scikit-learn's Pipeline lets you put an imputer in front of a model so the fill values learned on training data are applied automatically to test data and to live predictions.

### 8.3 Tools

Quick checks such as df.isna().sum() and df.info() cover most needs. For a visual overview a heatmap of df.isna() with seaborn shows whether gaps cluster in certain rows or time periods.

### 8.4 When to use each

Use plain pandas for exploration and one off cleaning. Use a scikit-learn imputer when the cleaned data feeds a model so training and prediction share exactly the same rules.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handling missing values prevents gaps from silently breaking downstream analysis or models.
- A written per column strategy makes the cleaning transparent and easy for a reviewer to check.

### 9.2 Drawbacks

- Imputation can introduce bias if the estimated values do not reflect reality. Mean filling also shrinks the spread of a column.
- Deletion can lose valuable data if applied too aggressively and can bias the sample if the rows with gaps are a particular kind of customer.

### 9.3 Trade-offs

Deletion keeps every remaining value real but loses rows. Imputation keeps every row but some values are guesses. Flagging alongside imputation gives you both: full rows plus a record of which values were guessed.

### 9.4 Common mistakes

- Filling numbers with 0 when 0 is a real value with meaning such as zero spend.
- Calling dropna() with no subset and losing most of the dataset.
- Comparing with == np.nan instead of using isna().
- Computing fill values on the full dataset before a train test split which leaks information from the test rows.

---

## 10. Best Practices

### 10.1 Industry standards

Choose a documented strategy per column rather than one blanket rule applied everywhere and keep the reason next to the code.

### 10.2 Optimization techniques

Use group based filling such as the median per city or nearest neighbour imputation when one overall average clearly would not capture the column's real pattern.

### 10.3 Performance recommendations

Measure how many rows deletion would remove with len(df.dropna(subset=[...])) before choosing it. fillna and dropna are vectorised so avoid looping over rows to fill gaps.

---

## 11. Real Company Usage

### 11.1 E-commerce catalogues

Product listings often arrive from many sellers with fields like weight colour or size left blank. A common approach is to fill numeric fields from similar products in the same category and leave text attributes as an explicit Unknown so search filters do not show wrong values.

### 11.2 Ride hailing and food delivery

GPS pings drop out in tunnels and basements. Location and speed gaps in time ordered trip data are usually filled by interpolating between the neighbouring pings rather than with an overall average.

### 11.3 Streaming and music apps

A missing rating usually means the user never rated the item not that they rated it zero. Recommendation data therefore keeps those gaps as unknown instead of filling them with a number.

### 11.4 Payments and lending

In credit and fraud datasets the fact that a field is missing can itself carry signal. Teams often add a was_missing flag column next to the imputed value so the model can learn from both.

### 11.5 Sensors and IoT

Readings from meters and machines have short outages. Short gaps are forward filled or interpolated while long gaps are left missing and flagged so a fault is not hidden behind invented numbers.

### 11.6 Surveys and public data

Census style and survey data often use special codes such as -1 or 999 for not answered. These must be converted to NaN first with replace() or the na_values argument of read_csv before any of the tools in this lesson can see them.

### 11.7 Production architecture

A typical production setup applies a defined per column strategy automatically during data ingestion stores the fill values used and logs how many values were dropped or filled on every run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small cleaning script for a customer CSV that applies a different missing value rule to each column and prints a before and after report.

### 12.2 Step-by-step implementation

1. Load the CSV with read_csv and pass na_values=['NA', '-', ''] so placeholder text becomes NaN.
2. Print df.isna().sum() and the percentage of gaps per column.
3. Drop rows missing the essential identifier with dropna(subset=[...]).
4. Fill numeric columns with the median and text columns with Unknown using one fillna dict and add a was_missing flag for at least one column.
5. Print df.isna().sum() again and the number of rows dropped.

### 12.3 Production-ready approach

Wrap the steps in one function save the fill values to a small JSON file so the next run reuses them and fail loudly if a column's missing rate jumps far above its usual level.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

groupby drops rows whose group key is NaN by default. In our table the customer with no city vanishes from a per city total without any warning. Pass dropna=False to keep a NaN group.

```python
print(df.groupby("city", dropna=False)["monthly_spend"].sum())
# city
# Bhopal     950.0
# Indore       0.0
# Pune      1650.0
# NaN        800.0
# Name: monthly_spend, dtype: float64
```

Notice Indore shows 0.0 because the sum of only missing values is 0 not NaN. That is another way a gap can hide inside a normal looking number.

### 13.2 Debugging techniques

When a statistic looks off compare it with and without the imputed rows for example by filtering on the was_missing flag. A large difference means the fill values are steering the result.

### 13.3 Monitoring

Track the missing rate per column on every data load. A sudden jump usually means an upstream form a tracking event or a join broke rather than customers changing behaviour.

### 13.4 Logging

Log how many values were dropped or filled per column and the fill values used so a reviewer can trace any number in a report back to the cleaning step.

### 13.5 Security

Be careful when imputing sensitive personal fields such as gender income or health data. A guessed value can end up treated as a fact about a real person so prefer an explicit Unknown there.

### 13.6 Cost optimization

Collected data costs money. Prefer imputation plus a flag over deleting whole rows when only an optional field is missing so you keep the rest of each record.

---

## 14. Summary

### 14.1 Key takeaways

- Handling missing values means deliberately dropping filling or flagging gaps in a dataset.
- Find gaps with isna().sum() and never compare with == np.nan.
- dropna with subset and fillna with a dict let you apply a different rule to each column.

### 14.2 Important points to remember

- Use deletion for essential fields and imputation for less critical ones.
- mean and sum skip NaN silently and groupby drops NaN keys unless told otherwise.
- The next lesson covers removing duplicates catching entries that appear more than once.

### 14.3 Quick revision

Count the gaps per column choose a rule for each column apply it with dropna and fillna and count again. The next lesson covers removing duplicates catching entries that appear more than once.

