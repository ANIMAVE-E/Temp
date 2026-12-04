# Label Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/label-encoding

The previous module covered preparing numeric features for modeling. This module moves to categorical features. These are columns that hold labels like a city name or a product colour instead of numbers. Label encoding is the first and simplest way to turn such labels into numbers.

![Categories like red green and blue mapped to arbitrary integers zero one and two](../images/label-encoding/1785841643306-40708606.png)

*This is exactly what label encoding does: it assigns an arbitrary integer to each category.*

---

## 1. Introduction

### 1.1 What is it?

Label encoding converts each category in a column into a unique whole number. With three colours the result is simply 0 1 and 2. In scikit-learn the LabelEncoder class sorts the categories alphabetically and then numbers them from zero so blue becomes 0 green becomes 1 and red becomes 2.

### 1.2 Why does it exist?

Most machine learning algorithms do arithmetic on their inputs. They cannot multiply or compare the word "red" so every text category must become a number first. Label encoding is the most direct bridge between the two. Each label gets one code and the column stays a single column.

### 1.3 Why should you learn it?

Every later encoding in this module starts from the same question: how do I give a model numbers for labels without misleading it? Label encoding is where that question first appears. Seeing exactly where it goes wrong makes it clear why ordinal one-hot and target encoding exist.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sports jerseys are often numbered simply to identify each player not to rank them by skill. Label encoding assigns numbers to categories in a similarly simple identifying way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset has a column of product colors like red green and blue. A model cannot use this text directly so label encoding converts each color into a simple number.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without some form of encoding a column like city or payment method cannot be fed to linear models SVMs or neural networks at all. Label encoding solves this in one line. But the numbers it produces carry an order that the original labels never had and that is the trade-off this lesson is about.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Categorical feature | A feature that takes a limited set of distinct label values like city or colour |
| Label encoding | Assigning a unique whole number to each category |
| Nominal category | A category with no natural order like a colour or a city name |
| Target variable | The column the model is trained to predict such as spam or not spam |
| classes_ | The LabelEncoder attribute that stores the sorted categories so code i means classes_[i] |

### 3.2 Fundamental principles

Label encoding gives each category a number but the numbers mean nothing beyond identity. A model that does arithmetic does not know that. It sees red as 2 and blue as 0 and may conclude that red is "twice" green or that green lies between blue and red. That false order is the one thing to remember about this technique.

![The categories red green and blue each assigned a unique number resulting in red equals 0 green equals 1 and blue equals 2](../images/label-encoding/1785742281814-203898069.png)

*This is the entire mechanism behind label encoding a simple direct assignment of numbers to categories.*

### 3.3 Important components

- The category-to-number mapping learned from the training data and stored in classes_.
- The LabelEncoder class in scikit-learn which is designed for the target column y.
- The inverse mapping that turns predicted codes back into readable labels.
- The risk of implying a false order between unrelated categories.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the unique categories present in a column.
> - Assign each unique category a distinct whole number.
> - Replace every occurrence of a category with its assigned number.
> - Save this mapping so it can be applied consistently to new data.

### 4.2 Internal processing

![Red equals 0 green equals 1 and blue equals 2 leading a model to wrongly assume blue is greater than red](../images/label-encoding/1785742283404-541357963.png)

*This is the single biggest risk with label encoding and exactly why it should be used carefully.*

### 4.3 Data flow

Raw text categories are replaced with their numeric codes producing a single integer column. After prediction the same mapping runs in reverse so the user sees labels like spam instead of 1.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a simple encoding with a real risk of implying a false order. The next lesson covers a related technique specifically meant for categories that do have a genuine order.

![This lesson covering simple encoding with a false order risk with the next lesson covering encoding for categories with a genuine order](../images/label-encoding/1785742284815-135347677.png)

*The next lesson addresses exactly the kind of category like small medium and large where an order exists and should be preserved.*

### 5.2 Component interaction

- Label encoding is a common choice for the target variable in the classification problems covered in Module 11.
- For input features without an order the one-hot encoding covered later in this module is usually safer for linear models and neural networks.
- Tree models like decision trees and random forests can still work with integer codes because they split on thresholds and can isolate a category with several splits.
- The fitted encoder must be saved and reused in the same way as the scalers covered in Module 5.

### 5.3 Scalability considerations

Label encoding is very cheap. It needs one pass to find the unique values and stores one small integer per row. Memory use stays the same however many categories exist because the column count never grows.

### 5.4 Where it fits in production

Production systems save the fitted mapping with the model. Every incoming record is encoded with that same mapping and a rule decides what happens to a category the model never saw in training such as a new city.

---

## 6. Examples

### 6.1 Beginner example

Label encoding a column of Indian cities. The code below also turns codes back into names and shows what happens when an unseen city arrives.

```python
from sklearn.preprocessing import LabelEncoder

encoder = LabelEncoder()
codes = encoder.fit_transform(["Mumbai", "Delhi", "Pune", "Delhi", "Chennai"])

print("Classes:", encoder.classes_.tolist())
print("Codes:", codes.tolist())
print("Back to text:", encoder.inverse_transform([3, 0]).tolist())

try:
    encoder.transform(["Indore"])
except ValueError as error:
    print("Error:", error)
```

Output:

```text
Classes: ['Chennai', 'Delhi', 'Mumbai', 'Pune']
Codes: [2, 1, 3, 1, 0]
Back to text: ['Pune', 'Chennai']
Error: y contains previously unseen labels: np.str_('Indore')
```

The cities are sorted alphabetically so Chennai is 0 and Pune is 3. inverse_transform reverses the mapping. A city that was not in the training data makes transform raise a ValueError which is the most common production failure with this encoder.

### 6.2 Intermediate example

Label encoding a spam or not spam target before training a classifier and decoding the predictions back to labels.

```python
import numpy as np
from sklearn.preprocessing import LabelEncoder
from sklearn.linear_model import LogisticRegression

messages_length = np.array([[12], [250], [15], [300], [20], [280]])
labels = np.array(["not spam", "spam", "not spam", "spam", "not spam", "spam"])

label_encoder = LabelEncoder()
y = label_encoder.fit_transform(labels)
print("Target mapping:", dict(zip(label_encoder.classes_.tolist(), range(len(label_encoder.classes_)))))
print("Encoded target:", y.tolist())

model = LogisticRegression().fit(messages_length, y)
predicted_codes = model.predict([[18], [260]])
print("Predicted codes:", predicted_codes.tolist())
print("Predicted labels:", label_encoder.inverse_transform(predicted_codes).tolist())
```

Output:

```text
Target mapping: {'not spam': 0, 'spam': 1}
Encoded target: [0, 1, 0, 1, 0, 1]
Predicted codes: [0, 1]
Predicted labels: ['not spam', 'spam']
```

scikit-learn classifiers accept string targets directly and do this encoding internally. Explicit label encoding of the target matters when a library needs integer classes from 0 to n minus 1. XGBoost's XGBClassifier is the common example because it no longer encodes string labels for you.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Medical classification datasets often store the outcome as text such as "benign" and "malignant". Teams label encode this target into 0 and 1 so that libraries like XGBoost can train on it and so that metrics such as precision and recall know which class is positive. The input features are handled separately with encoders designed for them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying label encoding with scikit-learn and printing the learned mapping.

```python
import pandas as pd
from sklearn.preprocessing import LabelEncoder

data = pd.DataFrame({
    "color": ["red", "green", "blue", "green", "red"]
})

encoder = LabelEncoder()
data["color_encoded"] = encoder.fit_transform(data["color"])

print(data)
print("Mapping:", {c: int(i) for c, i in zip(encoder.classes_, encoder.transform(encoder.classes_))})
```

Output:

```text
   color  color_encoded
0    red              2
1  green              1
2   blue              0
3  green              1
4    red              2
Mapping: {'blue': 0, 'green': 1, 'red': 2}
```

### 7.2 Code explanation

- fit_transform learns the unique categories and assigns each one a number in one step.
- classes_ holds the categories in sorted order so blue green and red get 0 1 and 2.
- The mapping is printed with plain int values so it can be saved to a JSON file or logged.

### 7.3 Best coding practices

- Use LabelEncoder for the target column. For input features use OrdinalEncoder which works on 2D data and fits inside a ColumnTransformer.
- Avoid integer codes for unordered input features in linear models and neural networks. Prefer one-hot encoding there.
- Save the fitted encoder with joblib alongside the model so training and serving use the same mapping.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn LabelEncoder the standard tool for encoding a target column in Python.
- pandas factorize which numbers values in order of first appearance instead of alphabetical order.
- pandas category dtype whose cat.codes attribute gives the same kind of integer codes.

```python
import pandas as pd

cities = pd.Series(["Pune", "Delhi", "Pune", "Chennai"])
codes, uniques = pd.factorize(cities)
print(codes.tolist())
print(uniques.tolist())
```

Output:

```text
[0, 1, 0, 2]
['Pune', 'Delhi', 'Chennai']
```

### 8.2 Frameworks

LabelEncoder cannot be placed inside a scikit-learn Pipeline or ColumnTransformer for features because its fit and transform methods take only one 1D argument meant for y. For feature columns use OrdinalEncoder inside a ColumnTransformer. For the target either let the classifier handle string labels or encode y yourself before calling fit.

### 8.3 Tools

Gradient boosting libraries accept label encoded or pandas category columns directly. LightGBM takes integer codes through its categorical_feature option and CatBoost takes the raw strings and encodes them internally.

### 8.4 When to use each

Use label encoding mainly for target variables and for tree models that can handle integer codes. Be careful with it for input features of linear models. The next lesson covers Ordinal Encoding for categories that do have a real order.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely simple and computationally cheap to apply.
- Does not increase the number of columns in a dataset.

### 9.2 Drawbacks

- Can mislead linear models and neural networks into assuming a numeric order between unrelated categories.
- The codes depend on alphabetical order so adding a new category can shift every code after it if the encoder is refitted.
- transform raises an error for categories not seen during fitting unless you handle them yourself.

### 9.3 Trade-offs

Label encoding is simple and compact. It keeps one column however many categories exist. The price is a fake numeric relationship which tree models mostly ignore but distance based and linear models take seriously.

### 9.4 Common mistakes

- Applying label encoding to an unordered input feature for a linear model and unintentionally implying an order.
- Fitting a fresh LabelEncoder on test data so the same city gets a different code than it had in training.
- Forgetting to handle a new category that appears in production but was not seen during training.

---

## 10. Best Practices

### 10.1 Industry standards

Reserve LabelEncoder for target variables in classification problems. Encode input features with OrdinalEncoder or OneHotEncoder so the encoding can live in a Pipeline.

### 10.2 Optimization techniques

For unordered input features prefer one-hot encoding covered later in this module unless the model is tree based and the column has many categories.

### 10.3 Performance recommendations

Plan for unseen categories before deployment. A simple rule is to map them to a reserved "unknown" code which OrdinalEncoder supports through handle_unknown="use_encoded_value" and unknown_value=-1.

---

## 11. Real Company Usage

### 11.1 scikit-learn guidance

The scikit-learn documentation describes LabelEncoder as a tool for encoding target labels and says it should be used on y and not on input features X. That is why it has a one argument API and no ColumnTransformer support.

### 11.2 XGBoost

XGBoost deprecated and later removed its old automatic label encoding which was controlled by the use_label_encoder option. XGBClassifier now expects class labels already encoded as integers from 0 to the number of classes minus 1 so teams run LabelEncoder on the target before training.

### 11.3 LightGBM

LightGBM is an open source gradient boosting library from Microsoft. Its native categorical support expects categories as non negative integer codes which is label encoding. It then searches for good groupings of those codes instead of treating them as ordered numbers.

### 11.4 CatBoost

CatBoost from Yandex accepts raw string categories and converts them internally. This shows that integer codes are often just a storage format and the real modelling decision is how the model uses them.

### 11.5 Kaggle style tabular work

In many public Kaggle notebooks label encoding with tree models is a quick first baseline for categorical columns. The same notebooks usually switch to one-hot or target encoding when they move to linear models.

### 11.6 Model serving

Serving systems store the classes_ list or an equivalent JSON mapping with each model version. This lets predictions be decoded back to readable labels and keeps codes stable across releases.

### 11.7 Production architecture

Production pipelines save the fitted label mapping with the model artifact and include explicit handling for any category that was not present during training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply label encoding to the target of a small classification dataset and check how a linear model reacts when the same encoding is used on an input feature.

### 12.2 Step-by-step implementation

1. Load a dataset with a text target such as loan status approved or rejected.
2. Apply LabelEncoder to the target and print the mapping from classes_.
3. Encode one unordered input feature such as city with integer codes and train a logistic regression.
4. Encode the same feature with one-hot encoding instead and compare the test accuracy and the learned coefficients.

### 12.3 Production-ready approach

A production-ready approach saves the fitted encoder with joblib and stores the mapping as JSON next to the model. It also maps any new category to a reserved unknown value and logs how often that happens.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a ValueError saying y contains previously unseen labels. It appears when production data contains a category the encoder never saw during training.

### 13.2 Debugging techniques

If encoding fails in production compare the incoming unique values with encoder.classes_. Also check for silent mismatches like "Delhi" versus "delhi " with a trailing space which look the same to a person but are different labels.

### 13.3 Monitoring

Monitor the share of incoming rows that fall into the unknown category. A sudden rise usually means a new product city or plan was launched upstream and the model needs retraining.

### 13.4 Logging

Log the exact category-to-number mapping and the encoder version used by each model release so a prediction can always be decoded later.

### 13.5 Security

The saved mapping lists every category value seen in training. If those values are sensitive such as customer names or hospital names store the mapping file with the same access controls as the model.

### 13.6 Cost optimization

Label encoding is very cheap and adds almost no cost to a production pipeline. It also keeps the feature matrix small compared with one-hot encoding.

---

## 14. Summary

### 14.1 Key takeaways

- Label encoding assigns a unique whole number to each category.
- LabelEncoder sorts categories alphabetically and is meant for the target column.
- It can imply a false numeric order between unrelated categories.

### 14.2 Important points to remember

- Avoid integer codes for unordered input features in linear models.
- Use OrdinalEncoder for feature columns inside a Pipeline.
- Plan for new unseen categories and save the fitted mapping.

### 14.3 Quick revision

Label encoding assigns a unique number to each category. It is the standard way to encode a classification target but it can mislead linear models when used on unordered input features. The next lesson covers Ordinal Encoding for categories with a real order.

