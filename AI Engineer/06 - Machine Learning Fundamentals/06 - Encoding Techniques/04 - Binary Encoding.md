# Binary Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/binary-encoding

The previous lesson covered one-hot encoding which creates one column per category. This lesson covers binary encoding a more compact alternative for categories with many unique values.

![A category converted into a compact binary code](../images/binary-encoding/1785841651371-722559535.png)

*This is exactly what binary encoding does: it represents a category as a compact binary number instead of many separate columns.*

---

## 1. Introduction

### 1.1 What is it?

Binary encoding gives each category an integer code and then writes that code in base 2. Each binary digit becomes its own 0 or 1 column. Code 5 is 101 in binary so it fills three columns with 1 0 and 1.

### 1.2 Why does it exist?

One-hot encoding creates one column per category which becomes impractical for columns with hundreds of unique values. Binary encoding needs only about log2 of the number of categories. That means 9 columns for 500 cities instead of 500.

### 1.3 Why should you learn it?

Binary encoding is a practical middle ground when a categorical feature has too many values for one-hot encoding but you still want each category to have its own pattern. It also introduces the idea of trading interpretability for compactness which comes back in hash encoding at the end of this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Binary numbers can represent a large range of values with few digits. With 10 binary digits you can write 1,024 different numbers. Binary encoding borrows this same efficiency for categorical data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset has a city column with 500 unique cities. One-hot encoding would create 500 new columns. Binary encoding needs only 9 because 9 bits can hold codes up to 511.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a compact option a high-cardinality category would add hundreds of mostly empty one-hot columns. That slows training and makes the model larger without adding much information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| High-cardinality category | A category with a very large number of unique values like city or product ID |
| Binary encoding | Writing each category's integer code in base 2 and putting each bit in its own column |
| Bit column | One column that holds a single binary digit |
| Reserved code 0 | A code kept aside for unknown or missing categories so they become all zeros |
| log2 | The number of times you can halve a number. It tells how many bits are needed for that many codes |

### 3.2 Fundamental principles

Every extra bit doubles the number of codes you can store. So the column count grows with log2 of the category count while one-hot grows one column per category. That is why the saving gets larger as cardinality grows.

![Assigning each category a number converting that number to binary and splitting the binary digits into columns](../images/binary-encoding/1785742519982-142484499.png)

*This three-step process is the entire mechanism behind binary encoding.*

### 3.3 Important components

- The category-to-integer mapping which works like label encoding.
- The base 2 conversion step that turns each integer into a fixed number of bits.
- The resulting bit columns which each hold a single binary digit.
- A reserved code for unknown categories so new values do not crash prediction.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Assign each unique category an integer similar to label encoding.
> - Convert each integer into its binary representation.
> - Split the binary digits into separate columns.
> - Save this mapping for consistent reuse on new data.

### 4.2 Internal processing

![One hundred categories needing one hundred columns with one-hot encoding but only about seven columns with binary encoding](../images/binary-encoding/1785742521463-751602255.png)

*This dramatic column savings is exactly why binary encoding is chosen for high-cardinality categorical features.*

### 4.3 Data flow

Raw categories are mapped to integers converted to binary and split into a small fixed set of columns. Together those columns identify the original category.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a compact numeric representation of category identity. The next lesson covers encoding based on how often a category appears called frequency encoding.

![This lesson covering a compact numeric representation of identity with the next lesson covering encoding based on how often a category appears](../images/binary-encoding/1785742523172-740495723.png)

*Binary encoding preserves pure identity in a compact form. The next lesson takes a completely different approach based on frequency instead.*

### 5.2 Component interaction

- Binary encoding addresses the column explosion of the one-hot encoding covered in the previous lesson.
- It reuses the category-to-integer mapping step from label encoding covered earlier in this module.
- Its arbitrary code order means unrelated categories can share bits which is a weaker version of the label encoding false order problem.

### 5.3 Scalability considerations

Binary encoding scales well. For n categories it adds about log2(n) columns so even 10,000 categories need only 14.

### 5.4 Where it fits in production

Production systems save the fitted category-to-code mapping and the number of bits. Every new record is encoded with that same mapping and unknown categories get the reserved all zeros pattern.

---

## 6. Examples

### 6.1 Beginner example

Writing five city codes in binary by hand to see where the bit columns come from.

```python
cities = ["Agra", "Bhopal", "Chennai", "Delhi", "Indore"]

for code, city in enumerate(cities, start=1):
    print(city, code, format(code, "03b"))
```

Output:

```text
Agra 1 001
Bhopal 2 010
Chennai 3 011
Delhi 4 100
Indore 5 101
```

Five codes fit in three bits because three bits can count from 0 to 7. Code 0 is not used here so it can stand for unknown cities.

### 6.2 Intermediate example

Comparing how many columns one-hot and binary encoding need as the number of categories grows.

```python
import math

for n_categories in [3, 8, 50, 500, 10000]:
    binary_columns = math.ceil(math.log2(n_categories + 1))
    print(f"{n_categories:>6} categories  one-hot: {n_categories:>6}  binary: {binary_columns:>2}")
```

Output:

```text
     3 categories  one-hot:      3  binary:  2
     8 categories  one-hot:      8  binary:  4
    50 categories  one-hot:     50  binary:  6
   500 categories  one-hot:    500  binary:  9
 10000 categories  one-hot:  10000  binary: 14
```

The formula adds 1 to the category count because code 0 is reserved for unknown values. With 8 categories that makes 4 bits not 3.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> E-commerce and marketplace datasets with thousands of product categories or seller IDs sometimes use binary encoding to keep a tabular feature set small. Very large production systems more often use learned embeddings or hashing for such columns.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of binary encoding written as a small scikit-learn style transformer. It needs only numpy pandas and scikit-learn.

```python
import numpy as np
import pandas as pd
from sklearn.base import BaseEstimator, TransformerMixin


class SimpleBinaryEncoder(BaseEstimator, TransformerMixin):
    def fit(self, X, y=None):
        values = pd.Series(np.asarray(X).ravel())
        self.categories_ = sorted(values.dropna().unique())
        self.codes_ = {category: i + 1 for i, category in enumerate(self.categories_)}
        self.n_bits_ = int(np.ceil(np.log2(len(self.categories_) + 1)))
        return self

    def transform(self, X):
        values = pd.Series(np.asarray(X).ravel())
        numbers = values.map(self.codes_).fillna(0).astype(int).to_numpy()
        shifts = np.arange(self.n_bits_ - 1, -1, -1)
        return (numbers[:, None] >> shifts) & 1


train = pd.DataFrame({"city": ["Agra", "Bhopal", "Chennai", "Delhi", "Indore", "Jaipur", "Kochi", "Lucknow"]})
encoder = SimpleBinaryEncoder().fit(train[["city"]])
print("Bits needed:", encoder.n_bits_)

columns = [f"city_bit{i}" for i in range(encoder.n_bits_)]
encoded = pd.DataFrame(encoder.transform(train[["city"]]), columns=columns)
print(pd.concat([train, encoded], axis=1))

new_rows = pd.DataFrame({"city": ["Kochi", "Mysuru"]})
print(encoder.transform(new_rows))
```

Output:

```text
Bits needed: 4
      city  city_bit0  city_bit1  city_bit2  city_bit3
0     Agra          0          0          0          1
1   Bhopal          0          0          1          0
2  Chennai          0          0          1          1
3    Delhi          0          1          0          0
4   Indore          0          1          0          1
5   Jaipur          0          1          1          0
6    Kochi          0          1          1          1
7  Lucknow          1          0          0          0
[[0 1 1 1]
 [0 0 0 0]]
```

### 7.2 Code explanation

- fit sorts the categories and gives them codes starting from 1 so that 0 can mean unknown.
- n_bits_ is the number of bits needed for all codes plus the reserved 0. Eight cities need 4 bits.
- transform shifts each code right by 3 2 1 and 0 places and keeps the last bit to get each column.
- Mysuru was not seen during fit so it becomes 0 0 0 0 instead of raising an error.

### 7.3 Best coding practices

- Use binary encoding for categories with many unique values and keep one-hot for small ones.
- Reserve a code for unknown values and save the fitted encoder with the model.
- If you use a library check its numbering. The category_encoders BinaryEncoder also starts codes at 1 so its column counts can be one more than a naive log2 estimate.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- category_encoders a scikit-learn-contrib project with BinaryEncoder and the more general BaseNEncoder.
- pandas for checking cardinality with nunique before choosing an encoding.
- numpy bit shifting for writing a small encoder yourself as shown above.

### 8.2 Frameworks

Both a custom transformer like the one above and category_encoders.BinaryEncoder follow the fit and transform API so they can sit inside a scikit-learn Pipeline or ColumnTransformer.

### 8.3 Tools

Before choosing binary encoding run data[column].nunique() on each categorical column. Columns with a handful of values go to one-hot encoding and columns with hundreds or thousands are candidates for binary target or hash encoding.

### 8.4 When to use each

Use binary encoding when a category has too many unique values for one-hot encoding and has no strong link to the target. The next lesson covers Frequency Encoding which encodes how often a category appears.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Uses far fewer columns than one-hot encoding. 500 categories need 9 columns instead of 500.
- Scales to thousands of unique values while keeping every category's pattern unique.
- Unknown values can share a reserved all zeros pattern.

### 9.2 Drawbacks

- The bit columns are hard to interpret because one column mixes many unrelated categories.
- Categories whose codes share bits look partly similar to the model even though the codes were assigned alphabetically.
- Adding new categories can increase the number of bits which changes the feature shape and needs retraining.

### 9.3 Trade-offs

Binary encoding is far more compact than one-hot encoding. It trades away interpretability and adds a small artificial similarity between categories with similar codes.

### 9.4 Common mistakes

- Using binary encoding on a column with very few values where one-hot encoding would be simpler and clearer.
- Refitting the encoder on new data so the same city gets a different code.
- Forgetting to handle a new category in production that was not seen during training.

---

## 10. Best Practices

### 10.1 Industry standards

Reserve binary encoding for high-cardinality categorical features and save the fitted mapping with the model.

### 10.2 Optimization techniques

Compare binary encoding with target encoding covered later in this module on the same validation split. For columns linked strongly to the target target encoding often wins.

### 10.3 Performance recommendations

Check category cardinality early in a project to decide between one-hot and binary encoding before building the rest of the pipeline.

---

## 11. Real Company Usage

### 11.1 category_encoders

The category_encoders package in the scikit-learn-contrib organisation provides BinaryEncoder. It is the most common way Python users apply binary encoding.

### 11.2 BaseNEncoder

The same package has BaseNEncoder. With base 1 it behaves like one-hot encoding and with base 2 it is binary encoding which shows that both methods sit on one scale of compactness.

### 11.3 Tabular competitions

Public Kaggle notebooks on categorical data often compare one-hot binary count and target encoding on the same model. Binary encoding is usually tried when one-hot creates too many columns.

### 11.4 Tree models

For gradient boosting libraries like LightGBM and CatBoost native categorical handling is often simpler than binary encoding. Binary encoding is more common with linear models and neural networks that need numeric input.

### 11.5 Embeddings at large scale

The 2016 paper Deep Neural Networks for YouTube Recommendations learned embeddings for video IDs instead of using fixed encodings. At that scale learned embeddings replace methods like binary encoding.

### 11.6 The hashing trick

Tools such as Vowpal Wabbit use feature hashing for very large category sets. Hash encoding is covered at the end of this module and solves a similar problem without storing a mapping.

### 11.7 Production architecture

Production pipelines that use binary encoding store the category-to-code mapping and the bit count with the model version and retrain when the category set grows past the available bits.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply binary encoding to a high-cardinality categorical column in a real dataset and compare it with one-hot encoding.

### 12.2 Step-by-step implementation

1. Load a dataset with a categorical column that has many unique values such as city or product category.
2. Print nunique for the column and count how many columns one-hot encoding would create.
3. Apply the SimpleBinaryEncoder from this lesson and count the resulting columns.
4. Train the same logistic regression on both versions and compare accuracy and training time.

### 12.3 Production-ready approach

A production-ready approach saves the fitted binary encoder inside the model Pipeline and maps unknown categories to the reserved all zeros pattern.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is refitting the encoder on new data. The codes are assigned by sorted order so a new city in the middle of the alphabet shifts the codes of every city after it.

### 13.2 Debugging techniques

If predictions change suddenly after a data refresh compare the saved category list with the one used at prediction time.

### 13.3 Monitoring

Monitor the share of rows encoded as all zeros. A rise means many unknown categories are arriving.

### 13.4 Logging

Log the category-to-code mapping and the number of bits used by each model version.

### 13.5 Security

Binary codes are not encryption. Anyone with the saved mapping can decode them back to the original categories so treat the mapping like the raw data.

### 13.6 Cost optimization

Binary encoding significantly reduces memory and compute cost compared to one-hot encoding on high-cardinality categorical features.

---

## 14. Summary

### 14.1 Key takeaways

- Binary encoding writes each category's integer code in base 2 across a few bit columns.
- It needs about log2 of the category count in columns so it scales far better than one-hot encoding.
- It trades away interpretability for compactness.

### 14.2 Important points to remember

- Use binary encoding for high-cardinality categorical features.
- Reserve a code for unknown values and save the fitted mapping.
- Do not refit the encoder on new data.

### 14.3 Quick revision

Binary encoding compresses a categorical feature into a small number of bit columns and scales far better than one-hot encoding for high-cardinality data. The next lesson covers Frequency Encoding which encodes how often a category appears.

