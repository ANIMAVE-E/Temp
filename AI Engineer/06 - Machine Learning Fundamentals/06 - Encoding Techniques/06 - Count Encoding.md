# Count Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/count-encoding

The previous lesson covered frequency encoding which uses the share of rows for each category. This lesson covers a closely related and even simpler idea: using the raw count of rows directly.

![A category appearing 120 times replaced with the raw count 120](../images/count-encoding/1785841654427-842713713.png)

*This is exactly what count encoding does: it replaces a category with its raw occurrence count.*

---

## 1. Introduction

### 1.1 What is it?

Count encoding replaces each category with the number of times it appears in the training data. If Mumbai appears 5 times every Mumbai row gets 5. Unlike frequency encoding the count is not divided by the number of rows.

### 1.2 Why does it exist?

Sometimes the raw count is the more natural number. Fifty past orders from a pin code or three reviews for a restaurant say something concrete and are easy to explain to a business team.

### 1.3 Why should you learn it?

Count encoding is simple and closely related to frequency encoding. Learning both shows why the scale of a feature matters and why the training window used to build a feature must stay fixed.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Saying "this restaurant has fifty reviews on Zomato" is a raw count. Saying "this restaurant has two percent of all reviews" is a proportion. Both describe popularity in related ways.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a feature for how many past purchases each product category has in the training data. Count encoding gives them that number directly and it is easy to check by hand.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without count encoding a team would be limited to proportions even where a raw count communicates the idea more naturally. Counts also work well with tree models that only care about the order of values.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Count encoding | Replacing a category with its number of occurrences in the training data |
| Frequency encoding | The proportional version where the count is divided by the number of rows |
| Training window | The period or sample of data the counts were built from |
| log1p | The function log(1 + x) often applied to counts to shrink very large values |

### 3.2 Fundamental principles

Count and frequency encoding carry the same ordering. Frequency is the count divided by the number of training rows. The difference is scale: counts grow when the training window grows while frequencies stay comparable.

![Count encoding using the raw number of rows and frequency encoding using count divided by total rows both describing commonness](../images/count-encoding/1785742670824-599912815.png)

*This close relationship is exactly why these two encoding techniques are covered right next to each other.*

### 3.3 Important components

- The count table calculated once from the training data.
- The encoded value expressed as a whole number rather than a proportion.
- A fixed value usually 0 for categories that never appeared in training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Count how many times each category appears in the training data.
> - Replace each category with its raw occurrence count.
> - Save this mapping to apply consistently to new data.
> - Decide on a consistent rule for handling any new unseen category.

### 4.2 Internal processing

![A small dataset where a count of 50 is high and a huge dataset where a count of 50 is tiny both meaning very different things](../images/count-encoding/1785742672348-725983280.png)

*This is an important limitation of raw counts. The same number can mean something completely different depending on the total dataset size.*

### 4.3 Data flow

Raw categories are replaced with their counts producing a numeric feature. Very skewed counts are often passed through log1p as covered in the log transformation lesson of Module 5.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers encoding based purely on occurrence. The next lesson introduces a fundamentally different approach: encoding based on a category's relationship to the target called target encoding.

![This lesson covering encoding based on occurrence alone with the next lesson covering encoding based on relationship to the target](../images/count-encoding/1785742673779-536507685.png)

*So far encoding techniques have ignored the target entirely. The next lesson changes that in an important way.*

### 5.2 Component interaction

- Count encoding is the unnormalised form of the frequency encoding covered in the previous lesson.
- Its values depend on the size of the training window so the window must stay the same between training and serving.
- Target encoding covered in the next lesson adds information about the target that counts alone do not capture.

### 5.3 Scalability considerations

Count encoding is cheap. It needs one pass to count categories and a lookup per row.

### 5.4 Where it fits in production

Production systems save the count table from training and apply it to every new record. If the table is refreshed it must be rebuilt over the same length of time as in training.

---

## 6. Examples

### 6.1 Beginner example

Count encoding a small restaurant column.

```python
import pandas as pd

restaurants = pd.Series(["Udupi Cafe", "Biryani House", "Udupi Cafe", "Chaat Corner", "Udupi Cafe"])

counts = restaurants.value_counts()
print(counts.to_dict())
print(restaurants.map(counts).tolist())
```

Output:

```text
{'Udupi Cafe': 3, 'Biryani House': 1, 'Chaat Corner': 1}
[3, 1, 3, 1, 3]
```

Udupi Cafe appears three times so all three of its rows get 3. Biryani House and Chaat Corner both appear once and both become 1 which is the same collision problem as frequency encoding.

### 6.2 Intermediate example

Comparing count frequency and log count when the same data covers one month or three months.

```python
import numpy as np
import pandas as pd

one_month = pd.Series(["Mumbai"] * 60 + ["Pune"] * 30 + ["Nagpur"] * 10)
three_months = pd.concat([one_month] * 3, ignore_index=True)

for name, data in [("1 month", one_month), ("3 months", three_months)]:
    counts = data.value_counts()
    frequency = data.value_counts(normalize=True)
    print(name, "count:", counts["Pune"], "frequency:", frequency["Pune"], "log count:", round(float(np.log1p(counts["Pune"])), 2))
```

Output:

```text
1 month count: 30 frequency: 0.3 log count: 3.43
3 months count: 90 frequency: 0.3 log count: 4.51
```

The share of Pune orders is 0.3 in both windows but the count triples. A model trained on one month of counts will misread three month counts. log1p reduces the gap but does not remove it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Recommendation and ads systems often use counts such as how many times an item was viewed or how many clicks an app or device has. These counts are easy to understand and work well as features for tree models.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that builds the count table on training data and applies it to test data with an unseen city.

```python
import pandas as pd

train = pd.DataFrame({
    "city": ["Mumbai", "Mumbai", "Mumbai", "Delhi", "Mumbai", "Delhi", "Pune", "Mumbai"]
})
test = pd.DataFrame({"city": ["Delhi", "Pune", "Nagpur"]})

count_map = train["city"].value_counts()
print(count_map.to_dict())

train["city_count"] = train["city"].map(count_map)
test["city_count"] = test["city"].map(count_map).fillna(0).astype(int)

print(test)
```

Output:

```text
{'Mumbai': 5, 'Delhi': 2, 'Pune': 1}
     city  city_count
0   Delhi           2
1    Pune           1
2  Nagpur           0
```

### 7.2 Code explanation

- value_counts without normalize returns the raw count for each category.
- map replaces each category with its count using the training table for both splits.
- Nagpur was never seen in training so it gets 0 through fillna.

### 7.3 Best coding practices

- Calculate the count table only from training data to avoid data leakage.
- Keep the training window fixed. Counts from a longer period are not comparable.
- Apply log1p to very skewed counts when using linear models.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas value_counts and map the core tools for count encoding.
- category_encoders CountEncoder which returns counts inside a scikit-learn Pipeline and can return frequencies with normalize=True.

### 8.2 Frameworks

With category_encoders or a small custom transformer count encoding can sit inside a scikit-learn Pipeline so counts are learned only from training data during fit.

### 8.3 Tools

Feature stores and data warehouses often compute counts with SQL GROUP BY over a fixed time window so the same definition is used for training and serving.

### 8.4 When to use each

Use count encoding when a raw count is more natural than a proportion and the training window is stable. The next lesson covers Target Encoding which uses the target variable directly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple and directly interpretable as an occurrence count.
- Compresses even a high-cardinality category into a single column.
- Does not use the target so it carries little leakage risk when fitted on training data.

### 9.2 Drawbacks

- The same count can mean very different things for datasets of different sizes.
- Categories with the same count become indistinguishable.
- Does not capture any relationship between a category and the target.

### 9.3 Trade-offs

Count encoding is simple and interpretable. It trades away the cross dataset comparability that frequency encoding provides.

### 9.4 Common mistakes

- Comparing raw counts across datasets of very different sizes without adjusting for scale.
- Calculating counts from the full dataset including test rows.
- Refreshing the count table in production over a longer window than in training.

---

## 10. Best Practices

### 10.1 Industry standards

Always calculate the count table using training data only and record the window it covers.

### 10.2 Optimization techniques

Prefer frequency encoding when the amount of data changes between training and serving.

### 10.3 Performance recommendations

Decide in advance how a new category in production is handled such as assigning it a count of 0.

---

## 11. Real Company Usage

### 11.1 category_encoders

category_encoders provides CountEncoder with options for unknown values and for grouping small categories through min_group_size.

### 11.2 Azure Machine Learning Studio classic

Microsoft's Azure Machine Learning Studio classic shipped a Learning with Counts module that built count based features for high-cardinality categorical data.

### 11.3 Click fraud competitions

In the TalkingData AdTracking Fraud Detection competition on Kaggle many public solutions relied on counts of IP address app and device combinations.

### 11.4 Recommendation systems

Item popularity counts such as views or purchases are a standard baseline feature in recommendation systems.

### 11.5 SQL feature pipelines

Count features are usually defined in SQL with GROUP BY over a fixed time window which keeps their meaning stable across retraining.

### 11.6 Tree models

Gradient boosting libraries handle count features well because they split on order and are not affected by the large range of raw counts.

### 11.7 Production architecture

Production pipelines precompute count tables over a fixed window and refresh them on a schedule.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply count encoding to a categorical column in a real dataset and compare it with frequency encoding.

### 12.2 Step-by-step implementation

1. Load a dataset with a categorical column and split it into train and test.
2. Calculate counts using the training split only.
3. Apply the count table to both splits and fill unseen categories with 0.
4. Build the frequency encoded version of the same column and compare model results.

### 12.3 Production-ready approach

A production-ready approach saves the count table with the model records the training window and uses one rule for unseen categories.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is calculating counts from the full dataset including test data which leaks information about the test rows.

### 13.2 Debugging techniques

If validation scores look too good check whether the count table was built from data outside the training set.

### 13.3 Monitoring

Monitor how category counts shift over time and whether the refreshed table covers the same window as training.

### 13.4 Logging

Log the count table and its date range for each model version.

### 13.5 Security

Count tables reveal business volumes such as orders per seller. Store them with the same access controls as the training data.

### 13.6 Cost optimization

Count encoding is very cheap and adds negligible cost to a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Count encoding replaces a category with its occurrence count in the training data.
- Frequency is the count divided by the number of training rows.
- Raw counts change meaning when the size of the training window changes.

### 14.2 Important points to remember

- Calculate counts using training data only.
- Keep the training window fixed or use frequency encoding.
- Give unseen categories a fixed value such as 0.

### 14.3 Quick revision

Count encoding replaces a category with its raw occurrence count. It is closely related to frequency encoding but depends on the size of the data. The next lesson covers Target Encoding which uses the target variable directly.

