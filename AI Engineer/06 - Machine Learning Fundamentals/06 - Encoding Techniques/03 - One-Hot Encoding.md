# One-Hot Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/one-hot-encoding

The previous lesson covered ordinal encoding for categories that have a real order. This lesson covers one-hot encoding which is the standard safe way to encode categories that have no order at all.

![A category turned into separate binary columns one flag per possible category](../images/one-hot-encoding/1785841649162-848058106.png)

*This is exactly what one hot encoding does: it turns a single category into a set of binary flag columns.*

---

## 1. Introduction

### 1.1 What is it?

One-hot encoding converts a categorical column into several new columns with one column per category. Each row has a 1 in the column for its own category and 0 everywhere else. A colour column with red green and blue becomes three columns called color_blue color_green and color_red.

### 1.2 Why does it exist?

For categories without an order like colours or cities one-hot encoding avoids the false order problem of label encoding. No category is bigger than another because each one lives in its own column.

### 1.3 Why should you learn it?

One-hot encoding is the default choice for unordered categories in linear models logistic regression and neural networks. Most tabular pipelines you will meet in real projects use it somewhere.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A light switch panel has a separate switch for each light rather than one dial trying to represent every light at once. One-hot encoding works the same way giving each category its own dedicated switch or column.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset has a column of product colors with no natural order. One-hot encoding creates a separate "is red" "is green" and "is blue" column avoiding any false ranking between them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> If an unordered category is stored as a single number a linear model learns one weight for it. That forces Pune to sit between Delhi and Mumbai in its effect on price. One-hot encoding gives each city its own weight so the model can learn the real effect of every city.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| One-hot encoding | Creating a separate 0 or 1 column for each category |
| Dummy variable | Another common name for a one-hot encoded column |
| Dummy variable trap | Perfect redundancy where the one-hot columns always add up to 1. It matters for unregularised linear regression and is fixed by dropping one column |
| Cardinality | The number of unique categories in a column |
| Sparse matrix | A storage format that keeps only the non-zero values which saves memory for one-hot data |

### 3.2 Fundamental principles

Each new column answers one yes or no question like "is this row red". Exactly one column is 1 in every row. Because the columns always add up to 1 one of them can be predicted from the others which is why some models drop one.

![A single color column becoming three separate columns after one-hot encoding: is red is green and is blue](../images/one-hot-encoding/1785742437623-260469562.png)

*This is exactly the transformation one-hot encoding performs replacing one categorical column with several safe binary ones.*

### 3.3 Important components

- One 0 or 1 column created per unique category seen during fitting.
- The OneHotEncoder class in scikit-learn or get_dummies in pandas to perform the transformation.
- An unknown category rule that decides what a new value becomes at prediction time.
- The option to drop one column to remove redundancy for linear models.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the unique categories present in a column.
> - Create one new binary column for each unique category.
> - Mark exactly one column as one for each row matching its actual category.
> - Optionally drop one column to avoid redundant duplicate information.

### 4.2 Internal processing

![A row that is green resulting in is red equals 0 is green equals 1 and is blue equals 0](../images/one-hot-encoding/1785742439593-25408552.png)

*This is exactly how a single categorical value gets represented across the newly created one-hot columns.*

### 4.3 Data flow

A single categorical column is expanded into several 0 or 1 columns. The number of new columns equals the cardinality of the column or one less if a column is dropped.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers creating one column per category. The next lesson covers a more compact technique for categories with many possible values called binary encoding.

![This lesson covering one column per category with the next lesson covering fewer columns for many categories](../images/one-hot-encoding/1785742441532-575620156.png)

*One-hot encoding works great with a small number of categories. The next lesson addresses what happens when there are many.*

### 5.2 Component interaction

- One-hot encoding fixes the false order risk introduced by label encoding covered earlier in this module.
- A category with too many unique values makes one-hot encoding impractical which leads to the binary encoding covered in the next lesson.
- One-hot encoded columns feed directly into the regression and classification algorithms covered in Modules 10 and 11.

### 5.3 Scalability considerations

One-hot encoding adds one column per category. A column with 10,000 product IDs becomes 10,000 columns. scikit-learn returns a sparse matrix by default so memory stays small but training time and model size still grow.

### 5.4 Where it fits in production

Production systems save the fitted encoder with its list of categories. Every new record gets exactly the same columns in the same order and unknown categories follow a fixed rule.

---

## 6. Examples

### 6.1 Beginner example

One-hot encoding three colours. The code also shows the default output type and the drop_first option.

```python
import pandas as pd

data = pd.DataFrame({"color": ["red", "green", "blue"]})

print(pd.get_dummies(data, columns=["color"]))
print(pd.get_dummies(data, columns=["color"], drop_first=True, dtype=int))
```

Output:

```text
   color_blue  color_green  color_red
0       False        False       True
1       False         True      False
2        True        False      False
   color_green  color_red
0            0          1
1            1          0
2            0          0
```

Since pandas 2.0 get_dummies returns True and False columns. Pass dtype=int to get 1 and 0. With drop_first=True the blue column is removed and blue is represented by zeros in both remaining columns.

### 6.2 Intermediate example

One-hot encoding a city column with scikit-learn and handling a city that was not present during training.

```python
import pandas as pd
from sklearn.preprocessing import OneHotEncoder

train = pd.DataFrame({"city": ["Delhi", "Mumbai", "Pune", "Delhi"]})
new_data = pd.DataFrame({"city": ["Pune", "Indore"]})

encoder = OneHotEncoder(handle_unknown="ignore", sparse_output=False)
encoder.fit(train)

print(encoder.get_feature_names_out().tolist())
print(encoder.transform(new_data))
```

Output:

```text
['city_Delhi', 'city_Mumbai', 'city_Pune']
[[0. 0. 1.]
 [0. 0. 0.]]
```

With handle_unknown="ignore" the unseen city Indore becomes a row of zeros instead of an error. The encoder keeps the training column order which get_dummies cannot guarantee.

For columns with a few common values and a long tail of rare ones min_frequency groups the rare values into one infrequent column.

```python
import pandas as pd
from sklearn.preprocessing import OneHotEncoder

cities = pd.DataFrame({"city": ["Delhi"] * 50 + ["Mumbai"] * 40 + ["Agra", "Kota", "Ooty"]})

encoder = OneHotEncoder(min_frequency=5, handle_unknown="infrequent_if_exist", sparse_output=False)
encoder.fit(cities)

print(encoder.get_feature_names_out().tolist())
print(encoder.transform(pd.DataFrame({"city": ["Kota", "Shimla", "Delhi"]})))
```

Output:

```text
['city_Delhi', 'city_Mumbai', 'city_infrequent_sklearn']
[[0. 0. 1.]
 [0. 0. 1.]
 [1. 0. 0.]]
```

Agra Kota and Ooty appear fewer than 5 times so they share city_infrequent_sklearn. The unseen city Shimla is also sent to that column because handle_unknown is set to infrequent_if_exist.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Click prediction systems often one-hot encode categorical signals like device type ad format and page section before a logistic regression. The Facebook paper Practical Lessons from Predicting Clicks on Ads at Facebook from 2014 described one-hot encoding the leaf indices of boosted trees and feeding them to a linear model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying one-hot encoding with pandas.

```python
import pandas as pd

data = pd.DataFrame({
    "color": ["red", "green", "blue", "green", "red"]
})

encoded = pd.get_dummies(data, columns=["color"], dtype=int)

print(encoded)
```

Output:

```text
   color_blue  color_green  color_red
0           0            0          1
1           0            1          0
2           1            0          0
3           0            1          0
4           0            0          1
```

### 7.2 Code explanation

- pd.get_dummies creates one new column per unique category named column_category.
- dtype=int makes the columns 1 and 0. Without it the columns are boolean.
- The columns are sorted alphabetically so blue comes before green and red.

### 7.3 Best coding practices

- Use get_dummies for quick analysis and OneHotEncoder for anything that must run again on new data.
- Set handle_unknown="ignore" or "infrequent_if_exist" so new categories do not crash prediction.
- Drop one column with drop_first or drop="first" only when using unregularised linear regression. Tree models and regularised models do not need it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas get_dummies a quick way to apply one-hot encoding to a DataFrame.
- scikit-learn OneHotEncoder which remembers categories handles unknown values and fits inside a Pipeline.
- Keras preprocessing layers StringLookup and CategoryEncoding which can output one-hot vectors inside a TensorFlow model.

### 8.2 Frameworks

scikit-learn Pipelines can bundle OneHotEncoder with a model through ColumnTransformer. This keeps the category list fitted only on training data and applies it the same way at prediction time. get_dummies cannot do this because it has no fit step.

### 8.3 Tools

When train and test are encoded separately with get_dummies the columns can differ. The fix is to reindex the test columns to the training columns.

```python
import pandas as pd

train = pd.DataFrame({"city": ["Delhi", "Mumbai", "Pune"]})
test = pd.DataFrame({"city": ["Delhi", "Delhi"]})

train_encoded = pd.get_dummies(train, columns=["city"], dtype=int)
test_encoded = pd.get_dummies(test, columns=["city"], dtype=int)
print("Train columns:", train_encoded.columns.tolist())
print("Test columns:", test_encoded.columns.tolist())

test_fixed = test_encoded.reindex(columns=train_encoded.columns, fill_value=0)
print(test_fixed)
```

Output:

```text
Train columns: ['city_Delhi', 'city_Mumbai', 'city_Pune']
Test columns: ['city_Delhi']
   city_Delhi  city_Mumbai  city_Pune
0           1            0          0
1           1            0          0
```

### 8.4 When to use each

Use one-hot encoding for unordered categories with a manageable number of unique values. As a rough guide it works well up to a few dozen categories and needs care beyond a few hundred. The next lesson covers Binary Encoding a more compact option for columns with many values.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Avoids implying any false order between unrelated categories.
- Lets a linear model learn a separate weight for every category.
- Supported by almost every machine learning tool and easy to interpret.

### 9.2 Drawbacks

- Creates a very large number of columns for categories with many unique values.
- Rare categories get columns that are almost always zero and carry little signal.
- Tree models need many splits to use a wide set of one-hot columns which can make them weaker than with other encodings.

### 9.3 Trade-offs

One-hot encoding is safe and interpretable. It trades away compactness when a category has many unique values.

### 9.4 Common mistakes

- Applying one-hot encoding to a column with thousands of unique values such as user ID.
- Encoding train and test separately with get_dummies so their columns do not match.
- Forgetting to handle a new category in production that was not seen during training.

---

## 10. Best Practices

### 10.1 Industry standards

Use one-hot encoding by default for unordered categorical features with a reasonable number of unique values in linear models and neural networks.

### 10.2 Optimization techniques

Group rare categories with min_frequency or max_categories so the encoder does not create hundreds of near empty columns.

### 10.3 Performance recommendations

Keep scikit-learn's sparse output for wide encodings and consider binary target or hash encoding covered later in this module for very high cardinality columns.

---

## 11. Real Company Usage

### 11.1 Facebook ads click prediction

The 2014 Facebook paper Practical Lessons from Predicting Clicks on Ads at Facebook combined boosted decision trees with a linear model. Each tree's leaf index was one-hot encoded to form the input for the logistic regression.

### 11.2 Google Wide and Deep

Google's 2016 Wide and Deep Learning paper for Google Play app recommendations used sparse one-hot style features and their cross products in the wide part of the model.

### 11.3 scikit-learn

scikit-learn's OneHotEncoder offers handle_unknown drop min_frequency and max_categories. These options cover most of the production problems discussed in this lesson.

### 11.4 pandas

pandas get_dummies is widely used for quick analysis and notebooks. Its pandas 2.0 change to boolean output is a common source of confusion for learners.

### 11.5 TensorFlow and Keras

Keras provides StringLookup and CategoryEncoding layers with a one_hot output mode so the encoding can be saved inside the model itself.

### 11.6 Statistical modelling

Statistics tools like statsmodels formulas create dummy variables automatically and drop a reference level. This is the classic fix for the dummy variable trap in regression.

### 11.7 Production architecture

Production pipelines save the fitted category set with the model and use one fixed rule for unknown categories so the column structure never changes between training and serving.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply one-hot encoding to an unordered categorical column in a real dataset and compare two ways of doing it.

### 12.2 Step-by-step implementation

1. Load a dataset with an unordered categorical column such as city or payment method.
2. Split it into train and test sets.
3. Encode both with pd.get_dummies and check whether the columns match.
4. Encode them again with OneHotEncoder fitted on train only and handle_unknown="ignore".
5. Train a logistic regression on each version and compare results.

### 12.3 Production-ready approach

A production-ready approach puts OneHotEncoder in a ColumnTransformer inside a Pipeline. The whole Pipeline is saved so the same categories and column order are used at serving time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a column mismatch between training and production. It happens when get_dummies is run on new data that is missing some categories or has extra ones.

### 13.2 Debugging techniques

If a model errors on new data compare the incoming column names with the training columns or with encoder.get_feature_names_out().

### 13.3 Monitoring

Monitor the share of rows that become all zeros or fall into the infrequent column. A sudden jump means new categories are arriving.

### 13.4 Logging

Log the category list and the get_feature_names_out output for each model version for easier debugging later.

### 13.5 Security

Column names built from raw values can expose sensitive information such as customer names in a saved feature list. Avoid one-hot encoding free text or personal identifiers.

### 13.6 Cost optimization

Grouping rare categories and keeping sparse output keeps memory and compute costs reasonable for wide one-hot encodings.

---

## 14. Summary

### 14.1 Key takeaways

- One-hot encoding creates one 0 or 1 column per category and avoids any false order.
- It works best for unordered categories with a manageable number of unique values.
- It becomes impractical for categories with a very large number of unique values.

### 14.2 Important points to remember

- Use OneHotEncoder in a Pipeline for anything that runs on new data.
- Drop one column only for unregularised linear regression.
- Plan for new unseen categories in production.

### 14.3 Quick revision

One-hot encoding creates a separate 0 or 1 column for each category and avoids any implied order. The next lesson covers Binary Encoding a more compact option for categories with many unique values.

