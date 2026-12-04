# Frequency Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/frequency-encoding

The previous lesson covered binary encoding a compact way to represent which category a row belongs to. This lesson takes a different approach and encodes a category by how often it appears.

![A category appearing forty percent of the time replaced with the value 0.40](../images/frequency-encoding/1785841652937-562953346.png)

*This is exactly what frequency encoding does: it replaces a category with how often it appears as a proportion.*

---

## 1. Introduction

### 1.1 What is it?

Frequency encoding replaces each category with the share of training rows that have that category. If 5 out of 8 orders come from Mumbai then every Mumbai row gets 0.625. The result is one numeric column whatever the number of categories.

### 1.2 Why does it exist?

Sometimes how common or rare a category is carries signal on its own. A rare merchant a rare device model or a rare pin code can behave differently from the common ones and frequency encoding hands that information to the model directly.

### 1.3 Why should you learn it?

Frequency encoding is one of the simplest ways to handle high-cardinality columns. It adds a single column instead of hundreds and it never looks at the target so it carries less leakage risk than target encoding.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A common surname like Sharma appears far more often in an Indian phone directory than a rare surname. Frequency encoding captures exactly this kind of commonness as a number between 0 and 1.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset has a city column where most orders come from a few metro cities and many small towns appear only rarely. Frequency encoding turns this pattern into a numeric feature that tells the model whether an order comes from a busy or a rare location.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without frequency encoding a model using binary or label codes has no direct way to know that a category is rare. That rarity is often useful signal in fraud returns and demand problems.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Frequency encoding | Replacing a category with the share of training rows that have that category |
| Rare category | A category that appears in only a small fraction of the data |
| Collision | Two different categories that get the same frequency and so look identical to the model |
| Fit on train only | Computing the frequency table from the training split and reusing it for validation test and production |

### 3.2 Fundamental principles

Frequency encoding ignores which category a row has and keeps only how common it is. The values add up to 1 across categories and every row of the same category gets the same number.

![The category New York appearing 500 times and the category Small Town appearing 5 times with New York getting a much higher encoded value after frequency encoding](../images/frequency-encoding/1785742600146-143765954.png)

*This is exactly how frequency encoding translates raw occurrence counts into a usable numeric feature.*

### 3.3 Important components

- The frequency table calculated once from the training data.
- The encoded value for each row which depends only on how common its category is.
- A fixed value usually 0 for categories that never appeared in training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Count how often each category appears in the training data.
> - Convert those counts into proportions of the total.
> - Replace each category with its corresponding proportion.
> - Save this mapping to apply consistently to new data.

### 4.2 Internal processing

![How common a category is being a useful signal on its own with rare categories often signaling risk as an example](../images/frequency-encoding/1785742601769-417643678.png)

*This is exactly why frequency encoding can add real predictive value beyond just representing category identity.*

### 4.3 Data flow

Raw categories are replaced with a single number for their share of the training data. The result is a compact numeric column that tree models and linear models can both use.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the relative proportion of occurrences. The next lesson covers a closely related idea: the raw count of occurrences called count encoding.

![This lesson covering relative proportion of occurrences with the next lesson covering raw count of occurrences](../images/frequency-encoding/1785742603199-457453398.png)

*Frequency and count encoding are nearly identical in spirit differing only in whether the values are expressed as proportions or raw counts.*

### 5.2 Component interaction

- Frequency encoding is often used for the high-cardinality columns discussed in the binary encoding lesson.
- It is a single column alternative that avoids the column explosion of one-hot encoding.
- The frequency table must be computed only from training data following the data leakage rule from Module 2.

### 5.3 Scalability considerations

Frequency encoding is cheap. It needs one pass to count categories and a dictionary lookup per row.

### 5.4 Where it fits in production

Production systems save the frequency table from training and apply it to every new record. Teams that retrain often refresh the table at the same time so it reflects current traffic.

---

## 6. Examples

### 6.1 Beginner example

Frequency encoding a small payment method column.

```python
import pandas as pd

payments = pd.Series(["UPI", "UPI", "Card", "UPI", "Cash", "Card"])

frequency = payments.value_counts(normalize=True).round(3)
print(frequency.to_dict())
print(payments.map(frequency).tolist())
```

Output:

```text
{'UPI': 0.5, 'Card': 0.333, 'Cash': 0.167}
[0.5, 0.5, 0.333, 0.5, 0.167, 0.333]
```

UPI appears in 3 of 6 rows so it becomes 0.5. Card appears twice and becomes 0.333.

### 6.2 Intermediate example

Seeing the main weakness of frequency encoding: two stores with the same frequency but very different return rates.

```python
import pandas as pd

orders = pd.DataFrame({
    "store": ["S1", "S1", "S2", "S2", "S3", "S3", "S3", "S3"],
    "returned": [0, 0, 1, 1, 0, 1, 0, 0],
})

orders["store_frequency"] = orders["store"].map(orders["store"].value_counts(normalize=True))
print(orders.groupby("store").agg(frequency=("store_frequency", "first"), return_rate=("returned", "mean")))
```

Output:

```text
       frequency  return_rate
store                        
S1          0.25         0.00
S2          0.25         1.00
S3          0.50         0.25
```

S1 and S2 both get 0.25 so the model cannot tell them apart even though one never has returns and the other always does. When identity matters you need target encoding or another encoding alongside frequency.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fraud detection systems often add frequency encoded versions of card merchant or device columns. An unusually rare merchant type or device model can itself be a useful risk signal.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that fits the frequency table on training data and applies it to test data with an unseen city.

```python
import pandas as pd

train = pd.DataFrame({
    "city": ["Mumbai", "Mumbai", "Mumbai", "Delhi", "Mumbai", "Delhi", "Pune", "Mumbai"]
})
test = pd.DataFrame({"city": ["Delhi", "Pune", "Nagpur"]})

frequency_map = train["city"].value_counts(normalize=True)
print(frequency_map)

train["city_frequency"] = train["city"].map(frequency_map)
test["city_frequency"] = test["city"].map(frequency_map).fillna(0.0)

print(train.head(3))
print(test)
```

Output:

```text
city
Mumbai    0.625
Delhi     0.250
Pune      0.125
Name: proportion, dtype: float64
     city  city_frequency
0  Mumbai           0.625
1  Mumbai           0.625
2  Mumbai           0.625
     city  city_frequency
0   Delhi           0.250
1    Pune           0.125
2  Nagpur           0.000
```

### 7.2 Code explanation

- value_counts with normalize=True returns the share of rows for each category.
- map replaces each category with its share. The same table is used for train and test.
- Nagpur never appeared in training so map returns NaN and fillna(0.0) turns it into 0.

### 7.3 Best coding practices

- Calculate the frequency table only from training data to avoid data leakage.
- Decide in advance what value new categories get. 0 is the usual choice because they were never seen.
- Keep the frequency column next to other encodings when category identity also matters.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas value_counts and map the core tools for frequency encoding.
- category_encoders CountEncoder with normalize=True which gives frequencies inside a scikit-learn Pipeline.

### 8.2 Frameworks

Through category_encoders or a small custom transformer with fit and transform methods frequency encoding can sit inside a scikit-learn Pipeline. Then the table is learned only during fit on the training data.

### 8.3 Tools

Feature stores can hold precomputed category frequencies so training and serving read the same numbers.

### 8.4 When to use each

Use frequency encoding when how common a category is carries signal on its own. The next lesson covers Count Encoding a closely related technique that uses raw counts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Compresses even a very high-cardinality category into a single numeric column.
- Captures useful signal about category rarity.
- Does not use the target so it carries little leakage risk when fitted on training data.

### 9.2 Drawbacks

- Different categories with the same frequency become indistinguishable to the model.
- Does not capture any relationship between a category and the target.
- Values drift when traffic patterns change so the table needs refreshing.

### 9.3 Trade-offs

Frequency encoding is compact and can carry real signal. It trades away the ability to tell apart categories that share the same frequency.

### 9.4 Common mistakes

- Calculating frequencies from the full dataset including test rows which leaks information about the test set.
- Assuming frequency always carries signal without checking its relationship to the target.
- Leaving unseen categories as NaN so the model fails or silently drops rows.

---

## 10. Best Practices

### 10.1 Industry standards

Always calculate the frequency table from training data only and save it with the model.

### 10.2 Optimization techniques

Combine frequency encoding with target encoding or one-hot encoding of the top categories when category identity also carries signal.

### 10.3 Performance recommendations

Decide in advance how a new category in production is handled such as assigning it a frequency of 0.

---

## 11. Real Company Usage

### 11.1 category_encoders

The category_encoders package provides CountEncoder. With normalize=True it returns frequencies instead of raw counts.

### 11.2 Kaggle fraud competitions

Popular public notebooks for the IEEE-CIS Fraud Detection competition on Kaggle used frequency encoding of card and address columns as features for gradient boosting.

### 11.3 Text search

Inverse document frequency in TF-IDF uses the same idea of how common a value is. Rare words get more weight because they say more about a document.

### 11.4 Fraud and risk

Fraud teams commonly use features for how often a merchant device or location is seen because rare values are worth a closer look.

### 11.5 Tree models

Gradient boosting models split on thresholds so they can separate rare categories from common ones with a frequency column in one split.

### 11.6 Feature stores

Feature store tools such as Feast are used to serve precomputed aggregates like category frequencies so training and serving read the same values.

### 11.7 Production architecture

Production pipelines precompute and store frequency tables and refresh them on a schedule as the data changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply frequency encoding to a high-cardinality categorical column in a real dataset.

### 12.2 Step-by-step implementation

1. Load a dataset with a high-cardinality categorical column and split it into train and test.
2. Calculate the frequency table from the training split only.
3. Apply the table to both splits and fill unseen categories with 0.
4. Plot the target rate against frequency to check whether rarity relates to the target.

### 12.3 Production-ready approach

A production-ready approach saves the frequency table with the model and defines one clear rule for categories that were not seen in training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is calculating frequencies from the full dataset including test data. The test rows then influence their own features.

### 13.2 Debugging techniques

If validation scores look too good compare the frequency table with one built from training data only.

### 13.3 Monitoring

Monitor whether category frequencies shift over time. If a small city suddenly becomes common the encoded values no longer mean what they meant in training.

### 13.4 Logging

Log the frequency table and the date range of data used to build it for each model version.

### 13.5 Security

A frequency table can reveal business volumes such as how many orders each seller gets. Store it with the same access controls as the training data.

### 13.6 Cost optimization

Frequency encoding is very cheap and adds negligible cost to a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Frequency encoding replaces a category with its share of the training rows.
- It compresses even a high-cardinality category into a single column.
- It cannot tell apart categories that share the same frequency.

### 14.2 Important points to remember

- Calculate frequencies from training data only.
- Give unseen categories a fixed value such as 0.
- Combine with other encodings when category identity also matters.

### 14.3 Quick revision

Frequency encoding replaces a category with how often it appears in the training data. It turns high-cardinality features into one useful column. The next lesson covers Count Encoding a closely related technique using raw counts.

