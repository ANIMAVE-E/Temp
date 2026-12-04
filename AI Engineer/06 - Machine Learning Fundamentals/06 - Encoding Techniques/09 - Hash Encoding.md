# Hash Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/hash-encoding

The previous lesson covered mean encoding which replaces each category with the average target value for that category. This final lesson of the module covers hash encoding. It needs no target and no stored list of categories. It simply runs each category through a hash function.

![Many unique categories mapped through a hash function into a fixed number of buckets](../images/hash-encoding/1785841665449-874156898.png)

*This is exactly what hash encoding does: it maps a potentially huge number of categories down into a fixed manageable number of buckets.*

---

## 1. Introduction

### 1.1 What is it?

Hash encoding also called the hashing trick passes each category value through a hash function and takes the result modulo a chosen number of buckets. The bucket number decides which output column gets the value. The number of output columns stays fixed no matter how many distinct categories exist.

### 1.2 Why does it exist?

One-hot encoding needs one column per category and a stored list of all categories. That breaks down when a column has millions of values such as user IDs or URLs or when new values appear every day. Hash encoding keeps the feature size fixed and handles new values without refitting.

### 1.3 Why should you learn it?

You will meet hash encoding in large scale systems such as ad click prediction and spam filtering and in streaming pipelines. Knowing its trade-off between memory and collisions helps you choose between it and the other encodings from this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a post office that sorts letters into 100 pigeonholes by the last two digits of the PIN code. It never needs a list of every PIN code in India and a brand new PIN code still goes somewhere. Occasionally two very different areas share a pigeonhole. Hash encoding works the same way with categories and buckets.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce site wants to use product ID as a feature in a click prediction model. There are millions of products and thousands of new ones are listed every day. One-hot encoding would need millions of columns and would break for every new product. Hash encoding into about a million buckets keeps the model a fixed size and handles new products immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without hashing a system with an unbounded set of categories must either keep growing its feature list or throw away rare values. Hashing gives a fixed size and accepts a small controlled amount of information loss through collisions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hash function | A function that turns any input into a number. The same input always gives the same number |
| Bucket | One of the fixed output columns. bucket equals hash modulo number of buckets |
| Hash collision | Two different categories landing in the same bucket |
| Hashing trick | Another name for hash encoding used in the ML literature |
| Signed hashing | A second hash decides whether to add plus 1 or minus 1 so collisions partly cancel out on average |
| n_features | The number of buckets in scikit-learn FeatureHasher. Usually a power of 2 |

### 3.2 Fundamental principles

Two properties make hashing work. It is deterministic so the same category always lands in the same bucket in training and in production. Its output range is fixed so the number of columns never changes. The price is collisions. With more categories than buckets some categories must share. With far more buckets than categories collisions become rare.

![A category product XYZ passing through a hash function to produce a fixed bucket number between 0 and N](../images/hash-encoding/1785742911466-499486483.png)

*This is the entire mechanism behind hash encoding a direct mathematical mapping with no need to know the full category list in advance.*

### 3.3 Important components

- A stable hash function such as MurmurHash or MD5 that gives the same result on every machine and every run.
- The number of buckets chosen in advance based on the expected number of categories.
- Optional signed hashing which reduces the bias that collisions add.
- A sparse output matrix since each row usually has only a few non zero buckets.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Estimate how many distinct categories the column has now and may have later.
> - Choose a number of buckets that is comfortably larger such as a power of 2.
> - Hash each category with a stable hash function.
> - Take the hash modulo the number of buckets to get a column index.
> - Set that column to 1 or to plus or minus 1 with signed hashing.
> - Use the same hasher settings in training and production.

### 4.2 Internal processing

![A fixed number of buckets being fast and memory efficient but two different categories sharing a bucket creating a small risk of information loss](../images/hash-encoding/1785742912849-676464588.png)

*This trade-off speed and fixed size in exchange for occasional collisions is the core design decision behind hash encoding.*

### 4.3 Data flow

A raw category string goes into the hash function. The resulting integer is reduced modulo the bucket count. That index selects a column in a sparse row. There is no fit step so the hasher has no state apart from its settings.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered preparing categorical features for modeling through a range of encoding techniques. The next module shifts to a different challenge: handling datasets where one class is far rarer than another.

![This module covering preparing categorical features with the next module covering handling datasets with unequal class sizes](../images/hash-encoding/1785742914404-23624996.png)

*Having thoroughly covered categorical preparation the next module tackles a different but equally important data challenge.*

### 5.2 Component interaction

- One-hot encoding from earlier in this module is exact but grows with cardinality. Hash encoding is approximate but fixed in size.
- Binary encoding also reduces columns but still needs a stored mapping of categories. Hashing needs none.
- Target and mean encoding produce one column but need the target and careful leakage handling. Hashing does not use the target at all.
- The bucket count is a hyperparameter that you can tune with the methods in Module 19.

### 5.3 Scalability considerations

Hash encoding scales extremely well. There is no vocabulary to store and no fit step so it parallelises easily and works on streaming data. Memory depends only on the bucket count and the sparse matrix holds only non zero entries. Models such as logistic regression with a million hashed features are common in ad systems.

### 5.4 Where it fits in production

In production the hasher settings travel with the model. The hash function and the bucket count and the sign option must be identical. New categories need no update. The model itself still has to be retrained to learn useful weights for buckets that new categories land in.

---

## 6. Examples

### 6.1 Beginner example

Here is the idea by hand. MD5 is used because it gives the same result on every machine. Six cities go into four buckets so collisions are guaranteed.

```python
import hashlib

def bucket(value, n_buckets):
    digest = hashlib.md5(value.encode("utf-8")).hexdigest()
    return int(digest, 16) % n_buckets

cities = ["Mumbai", "Delhi", "Pune", "Indore", "Kochi", "Patna"]
for city in cities:
    print(f"{city:<7} -> bucket {bucket(city, 4)}")
print("New city Shillong -> bucket", bucket("Shillong", 4))
```

```text
Mumbai  -> bucket 1
Delhi   -> bucket 2
Pune    -> bucket 0
Indore  -> bucket 1
Kochi   -> bucket 0
Patna   -> bucket 1
New city Shillong -> bucket 0
```

Mumbai and Indore and Patna share bucket 1 while Pune and Kochi share bucket 0. Shillong was never seen before but still gets a bucket. With four buckets and six cities collisions cannot be avoided.

### 6.2 Intermediate example

Python's built-in hash function is not safe for this. String hashing is randomised per process for security so the same city lands in a different bucket on each run unless PYTHONHASHSEED is fixed. This script runs the same line under two seeds. The exact numbers depend on your Python version but they differ between seeds.

```python
import os
import subprocess
import sys

code = "print(hash('Mumbai') % 8)"
for seed in ["1", "2"]:
    env = dict(os.environ, PYTHONHASHSEED=seed)
    result = subprocess.run([sys.executable, "-c", code], env=env, capture_output=True, text=True)
    print(f"PYTHONHASHSEED={seed}: bucket {result.stdout.strip()}")
```

```text
PYTHONHASHSEED=1: bucket 1
PYTHONHASHSEED=2: bucket 7
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Large scale ad click prediction is the textbook use. In the Criteo display advertising competition on Kaggle the data had many very high cardinality categorical columns. Widely shared top solutions hashed these features into a fixed space before training factorization machine style models. Vowpal Wabbit an open source learning system first built at Yahoo Research uses the hashing trick for every feature by default.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using scikit-learn FeatureHasher. It encodes product IDs into 8 buckets then shows what happens with an unseen product and how the bucket count controls collisions.

```python
import numpy as np
from sklearn.feature_extraction import FeatureHasher

train_ids = [["prod_A123"], ["prod_B456"], ["prod_C789"], ["prod_A123"]]
hasher = FeatureHasher(n_features=8, input_type="string")
X_train = hasher.transform(train_ids)
print("Shape:", X_train.shape)
print(X_train.toarray().astype(int))

X_new = hasher.transform([["prod_Z999_new"]])
print("Unseen product row:", X_new.toarray().astype(int)[0])

rng = np.random.default_rng(0)
ids = [[f"user_{i}"] for i in rng.choice(10_000_000, size=10_000, replace=False)]
for n in [2**10, 2**14, 2**18]:
    cols = FeatureHasher(n_features=n, input_type="string").transform(ids).indices
    shared = len(ids) - len(set(cols.tolist()))
    print(f"{n:>7} buckets: {shared} of 10000 ids land in an already used bucket")
```

```text
Shape: (4, 8)
[[0 0 0 0 1 0 0 0]
 [0 0 0 1 0 0 0 0]
 [0 0 0 0 0 1 0 0]
 [0 0 0 0 1 0 0 0]]
Unseen product row: [0 0 0 0 1 0 0 0]
   1024 buckets: 8976 of 10000 ids land in an already used bucket
  16384 buckets: 2509 of 10000 ids land in an already used bucket
 262144 buckets: 167 of 10000 ids land in an already used bucket
```

### 7.2 Code explanation

- FeatureHasher with input_type set to string takes a list of lists of strings. Each inner list holds the categories for one row.
- n_features is the number of buckets. The output is a sparse matrix with that many columns. toarray is used only to print this tiny example.
- The same product prod_A123 lands in column 4 both times. There is no fit step so transform works directly.
- The unseen product gets a valid row with no error. Here it collides with prod_A123 in column 4 which shows the cost of using too few buckets.
- FeatureHasher uses signed hashing by default so a value can be plus 1 or minus 1. All four here happen to be plus 1.
- With 10,000 IDs the collision count falls from 8,976 with 1,024 buckets to 167 with 262,144 buckets. More buckets mean fewer collisions but a wider sparse matrix.

### 7.3 Best coding practices

- Never use Python's built-in hash for features. Use FeatureHasher or a fixed algorithm such as MD5 or MurmurHash.
- Choose a bucket count several times larger than the expected number of categories when you can afford it.
- Prefix values with the column name such as city=Pune before hashing several columns into one space so equal strings in different columns do not collide by design.
- Keep the output sparse and pair it with models that handle sparse input well such as linear models.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn FeatureHasher for strings and dictionaries and HashingVectorizer for text.
- category_encoders HashingEncoder which hashes chosen DataFrame columns into n_components columns using MD5 by default.
- Keras Hashing layer for hashing inside a TensorFlow model.
- Spark MLlib FeatureHasher for distributed pipelines.

### 8.2 Frameworks

Vowpal Wabbit is built around the hashing trick and handles huge sparse feature spaces on a single machine. TensorFlow and PyTorch recommendation models often hash IDs into a fixed size embedding table which is the same idea applied to embeddings.

### 8.3 Tools

Streaming systems use hashing because the category set changes constantly and there is no time to rebuild a vocabulary. The same settings can run on every worker without sharing any state.

### 8.4 When to use each

| Situation | Good choice |
|---|---|
| Few categories and they rarely change | One-hot encoding |
| Many categories with a stable list | Frequency or target encoding or binary encoding |
| Millions of categories or unknown future values | Hash encoding |
| Need to explain which category drove a prediction | Avoid hashing or keep a lookup of top categories |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces a fixed-size feature regardless of how many unique categories exist.
- Handles entirely new previously unseen categories without any special handling.

### 9.2 Drawbacks

- Hash collisions can cause two genuinely different categories to be treated identically.
- The resulting encoded columns are not directly interpretable.

### 9.3 Trade-offs

Hashing gives fixed memory and zero maintenance for new categories. It gives up interpretability because you cannot read a bucket back into a category. It also gives up some accuracy through collisions. The bucket count is the dial between these two sides.

### 9.4 Common mistakes

- Using Python's built-in hash so training and production produce different buckets.
- Choosing far too few buckets for the cardinality which merges many unrelated categories.
- Hashing a low cardinality column such as gender where one-hot would be exact and just as small.
- Changing the bucket count without retraining the model.

---

## 10. Best Practices

### 10.1 Industry standards

Teams fix the hash function and bucket count in configuration and version them with the model. Powers of 2 such as 2 to the power 18 or 20 are common choices for high cardinality features.

### 10.2 Optimization techniques

Treat the bucket count as a hyperparameter. Try a few values and pick the smallest one where validation scores stop improving.

### 10.3 Performance recommendations

For a few very important frequent categories keep exact one-hot columns and hash only the long tail. This keeps the most valuable signals collision free.

---

## 11. Real Company Usage

### 11.1 Yahoo Research

The paper Feature Hashing for Large Scale Multitask Learning by Weinberger and colleagues at Yahoo in 2009 analysed the hashing trick and applied it to personalised spam filtering across many users.

### 11.2 Vowpal Wabbit

Vowpal Wabbit started at Yahoo Research and later moved to Microsoft Research. It hashes every feature into a fixed weight vector by default which is why it can train on huge sparse data quickly.

### 11.3 Criteo

Criteo released large click logs for research and the Kaggle Display Advertising Challenge. Hashing high cardinality categorical features was a standard step in the leading published solutions.

### 11.4 scikit-learn

scikit-learn includes FeatureHasher and HashingVectorizer which use MurmurHash3 with signed hashing. Its documentation recommends them for large or streaming datasets.

### 11.5 TensorFlow and Keras

Keras provides a Hashing preprocessing layer that maps strings into a fixed number of bins. It is used to feed high cardinality IDs into embedding layers inside a model.

### 11.6 Apache Spark

Spark MLlib provides FeatureHasher and HashingTF so the same technique runs across a cluster for very large datasets.

### 11.7 Production architecture

Production systems with open ended categories commonly hash them into a fixed space. The hasher has no state apart from its settings so every server produces the same features without sharing a vocabulary.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Hash encode a high cardinality column such as device ID or product ID and compare it with frequency encoding on a click or purchase prediction task.

### 12.2 Step-by-step implementation

1. Load a dataset with a column that has thousands of distinct values.
2. Split into train and test.
3. Encode the column with FeatureHasher using 2 to the power 10 and 14 and 18 buckets.
4. Count collisions for each setting.
5. Train logistic regression for each setting and compare validation scores.
6. Pick the smallest bucket count that gives close to the best score.

### 12.3 Production-ready approach

A production-ready approach stores the hasher settings next to the model and tests that a few known categories map to the same columns in training and serving code.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between training and serving. Training used FeatureHasher while the serving code reimplemented hashing with a different function or forgot alternate_sign. Every row then lands in different columns and predictions become random.

### 13.2 Debugging techniques

If a hashed feature underperforms count how many categories share each bucket. If the most crowded buckets hold several frequent categories increase the bucket count or keep those frequent categories as exact columns.

### 13.3 Monitoring

Monitor the number of distinct categories arriving in production. If it grows far beyond what the bucket count was chosen for collisions will rise and accuracy will slowly drop.

### 13.4 Logging

Log the hasher configuration with every model version. Include the hash function and the bucket count and the sign setting and any value prefixes.

### 13.5 Security

Hashing is not anonymisation. A hash of a phone number or email can be reversed by hashing every possible value and comparing. If identifiers are sensitive treat hashed values as personal data and apply the same access controls.

### 13.6 Cost optimization

Hash encoding keeps memory fixed. Choosing a bucket count that is larger than needed wastes memory in the model weights so tune it rather than picking the largest possible value.

---

## 14. Summary

### 14.1 Key takeaways

- Hash encoding maps categories into a fixed number of buckets with a hash function.
- It handles huge and unseen category sets without storing a vocabulary.
- Collisions are the price and the bucket count controls how often they happen.

### 14.2 Important points to remember

- Use a stable hash such as FeatureHasher and never Python's built-in hash.
- Choose the bucket count based on expected cardinality and tune it.
- Hash-encoded columns are not directly interpretable.

### 14.3 Quick revision

Hash encoding maps any number of categories into a fixed number of buckets trading some collision risk for scale and zero maintenance. This closes Module 6 on Encoding Techniques. The next module moves into Handling Imbalanced Data starting with under sampling.

