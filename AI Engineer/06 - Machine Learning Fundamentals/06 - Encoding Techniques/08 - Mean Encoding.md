# Mean Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/mean-encoding

The previous lesson covered the general idea of target encoding and why it can leak. This lesson looks closely at mean encoding which is the most common form of it. Here the statistic is the average target value per category and the focus is on how to compute it safely by hand.

![A category replaced with a statistical summary based on target statistics](../images/mean-encoding/1785841662497-11899772.png)

*This is exactly what mean encoding does: it replaces a category with a summary statistic derived from the target.*

---

## 1. Introduction

### 1.1 What is it?

Mean encoding replaces each category with the average target value of the training rows in that category. If 3 of 4 Basic plan customers churned the Basic plan gets 0.75. For a numeric target like spend it is the average spend.

### 1.2 Why does it exist?

The average is the simplest summary of how a category tends to behave. It is easy to explain and easy to compute with a group by. On its own though it is noisy for small categories and leaks the target so this lesson adds smoothing and out of fold computation.

### 1.3 Why should you learn it?

Mean encoding is what most people mean when they say target encoding in practice. Writing it yourself makes the smoothing formula and the out of fold trick concrete. It also helps you read what library encoders like scikit-learn's TargetEncoder do inside.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher's average result across all past students summarises their typical outcome in one number. A new teacher with only two students might have an average of 100 percent which says more about luck than skill. Mean encoding faces the same problem with small categories.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team calculates the purchase rate for each marketing channel. Mean encoding turns this rate into a numeric feature. Smoothing stops a new channel with two lucky purchases from looking like the best channel.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without smoothing and out of fold computation a mean encoded column can make a model look excellent in validation and then fail in production. This lesson shows exactly how to avoid that.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Mean encoding | Replacing a category with the average target value of its training rows |
| Overall mean | The average target value across the whole training set |
| Smoothing weight m | How many imaginary rows at the overall mean are added to each category |
| Smoothed mean | (n × category mean + m × overall mean) / (n + m) where n is the category's row count |
| Out of fold encoding | Encoding each training row with statistics from the other folds so its own target is not used |

### 3.2 Fundamental principles

A category with few rows produces an unreliable average. Smoothing fixes this with a weighted average. When n is small compared with m the result stays close to the overall mean. When n is large the category's own mean dominates.

![City A rows with target values 1 0 and 1 averaging to 0.67 resulting in city A being encoded as 0.67](../images/mean-encoding/1785742831084-581999158.png)

*This is exactly how mean encoding calculates its value for a specific category.*

### 3.3 Important components

- The per-category average target value which is the core of mean encoding.
- The smoothing weight m that pulls small categories toward the overall mean.
- Out of fold computation so training rows are encoded without their own target.
- The overall mean as the value for unknown categories.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the training data into folds.
> - For each fold group the other folds by category and compute the smoothed mean.
> - Encode the held-out fold with those values and unknown categories with the overall mean.
> - Fit the smoothed means once more on all training data to encode validation test and production rows.

### 4.2 Internal processing

![A rare category with just two rows being blended toward the overall average to produce a more reliable smoothed estimate](../images/mean-encoding/1785742832537-133611356.png)

*This smoothing step is exactly what prevents mean encoding from producing wild unreliable estimates for rare categories.*

### 4.3 Data flow

Training rows receive out of fold smoothed means. New rows receive the smoothed means from the full training set. The model therefore never sees a value that was computed from a row's own target.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers encoding based on average outcome. The next lesson covers a completely different hash-based approach to encoding called hash encoding.

![This lesson covering encoding based on average outcome with the next lesson covering a completely different hash-based approach](../images/mean-encoding/1785742833899-989981210.png)

*Having covered the most target-aware technique in this module the next lesson closes it out with a very different purely mathematical approach.*

### 5.2 Component interaction

- Mean encoding is the most common concrete form of the target encoding covered in the previous lesson.
- It has the same leakage risks so it needs the same fold based computation.
- The smoothing weight trades bias for variance. A larger m gives steadier but less specific values which is the bias and variance balance covered later in this course.

### 5.3 Scalability considerations

Mean encoding needs one group by per fold so it scales well. The fold loop adds a few passes over the data but no heavy computation.

### 5.4 Where it fits in production

Production systems save the final smoothed means computed on the training set and refresh them when the model is retrained.

---

## 6. Examples

### 6.1 Beginner example

Mean encoding a subscription plan column for a churn target.

```python
import pandas as pd

plans = pd.DataFrame({
    "plan": ["Basic", "Basic", "Basic", "Basic", "Premium", "Premium", "Family"],
    "churned": [1, 0, 1, 1, 0, 0, 1],
})

summary = plans.groupby("plan")["churned"].agg(["mean", "count"])
print(summary)
```

Output:

```text
         mean  count
plan                
Basic    0.75      4
Family   1.00      1
Premium  0.00      2
```

Family has a mean of 1.00 from a single customer. Without smoothing the model would treat Family as the plan most certain to churn.

### 6.2 Intermediate example

Seeing how the smoothing weight m changes a rare category with 2 rows and a large category with 200 rows. The overall mean is 0.4.

```python
import pandas as pd

overall_mean = 0.4
rare_city_mean, rare_city_rows = 1.0, 2
big_city_mean, big_city_rows = 0.7, 200

for m in [0, 5, 20, 100]:
    rare = (rare_city_mean * rare_city_rows + overall_mean * m) / (rare_city_rows + m)
    big = (big_city_mean * big_city_rows + overall_mean * m) / (big_city_rows + m)
    print(f"m={m:<4} rare city: {rare:.3f}  big city: {big:.3f}")
```

Output:

```text
m=0    rare city: 1.000  big city: 0.700
m=5    rare city: 0.571  big city: 0.693
m=20   rare city: 0.455  big city: 0.673
m=100  rare city: 0.412  big city: 0.600
```

With m=5 the rare city drops from 1.0 to 0.571 while the big city barely moves. With m=100 even the big city is pulled toward 0.4. Values between 5 and 20 are a common starting point and the best value is chosen on a validation split.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Churn prediction models sometimes mean encode the subscription plan or the acquisition channel. Smoothing keeps a newly launched plan with few customers from getting an extreme churn rate.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying mean encoding with manual smoothing. It shows the formula on a tiny dataset.

```python
import pandas as pd

data = pd.DataFrame({
    "city": ["A", "A", "A", "B", "B", "C"],
    "purchased": [1, 0, 1, 1, 1, 0]
})

overall_mean = data["purchased"].mean()
category_means = data.groupby("city")["purchased"].mean()
category_counts = data.groupby("city")["purchased"].count()

smoothing_weight = 5
smoothed_means = (category_means * category_counts + overall_mean * smoothing_weight) / (category_counts + smoothing_weight)

data["city_mean_encoded"] = data["city"].map(smoothed_means).round(3)
print("Overall mean:", round(overall_mean, 3))
print(data)
```

Output:

```text
Overall mean: 0.667
  city  purchased  city_mean_encoded
0    A          1              0.667
1    A          0              0.667
2    A          1              0.667
3    B          1              0.762
4    B          1              0.762
5    C          0              0.556
```

City A has a raw mean of 0.667 equal to the overall mean so smoothing does not change it. City B is pulled down from 1.0 to 0.762 and city C is pulled up from 0.0 to 0.556. This example still uses every row's own target so it is only for learning the formula. The out of fold version below is what you train on.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import KFold


def smoothed_mean_map(frame, column, target, m):
    overall = frame[target].mean()
    stats = frame.groupby(column)[target].agg(["mean", "count"])
    return (stats["mean"] * stats["count"] + overall * m) / (stats["count"] + m), overall


def out_of_fold_mean_encode(frame, column, target, m=5, n_splits=5):
    encoded = np.zeros(len(frame))
    folds = KFold(n_splits=n_splits, shuffle=True, random_state=0)
    for fit_idx, encode_idx in folds.split(frame):
        mapping, overall = smoothed_mean_map(frame.iloc[fit_idx], column, target, m)
        encoded[encode_idx] = frame.iloc[encode_idx][column].map(mapping).fillna(overall).to_numpy()
    return encoded


rng = np.random.default_rng(1)
train = pd.DataFrame({"channel": rng.choice(["email", "sms", "ads", "referral"], 200)})
train["purchased"] = (rng.random(200) < train["channel"].map({"email": 0.3, "sms": 0.1, "ads": 0.2, "referral": 0.6})).astype(int)

train["channel_oof"] = out_of_fold_mean_encode(train, "channel", "purchased")
final_map, overall = smoothed_mean_map(train, "channel", "purchased", m=5)

print(train.head(4).round(3))
print("Final map for test data:", final_map.round(3).to_dict())
print("Unknown channel value:", round(overall, 3))
```

Output:

```text
    channel  purchased  channel_oof
0       sms          0        0.094
1       ads          0        0.219
2  referral          0        0.577
3  referral          0        0.581
Final map for test data: {'ads': 0.22, 'email': 0.295, 'referral': 0.584, 'sms': 0.11}
Unknown channel value: 0.315
```

The two referral rows in the output get slightly different values because they were encoded from different folds. Test and production rows use the final map and an unknown channel gets the overall mean of 0.315.

### 7.2 Code explanation

- category_means and category_counts give the raw mean and n for each city.
- The smoothing formula adds m imaginary rows at the overall mean to each category.
- out_of_fold_mean_encode computes the map on four folds and applies it to the fifth so no row sees its own target.
- The final map is fitted on all training rows and is used only for new data.

### 7.3 Best coding practices

- Always apply smoothing especially for categories with few rows.
- Encode training rows out of fold and new rows with the full training map.
- Fill unknown categories with the overall training mean.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas groupby and map for computing and applying category means by hand.
- scikit-learn TargetEncoder which uses the same smoothed mean formula and does the out of fold step for you.
- category_encoders TargetEncoder and MEstimateEncoder which apply smoothing but leave the fold step to you.

### 8.2 Frameworks

The manual formula and scikit-learn agree. With smooth=5 TargetEncoder learns the same values as the hand written code above.

```python
import pandas as pd
from sklearn.preprocessing import TargetEncoder

data = pd.DataFrame({
    "city": ["A", "A", "A", "B", "B", "C"],
    "purchased": [1, 0, 1, 1, 1, 0]
})

encoder = TargetEncoder(smooth=5, target_type="binary", cv=2)
encoder.fit(data[["city"]], data["purchased"])
print(dict(zip(encoder.categories_[0].tolist(), encoder.encodings_[0].round(3).tolist())))
```

Output:

```text
{'A': 0.667, 'B': 0.762, 'C': 0.556}
```

In a Pipeline TargetEncoder runs its fold step automatically during fit so it is the safer choice for real projects.

### 8.3 Tools

The KFold splitter used above is one of the cross-validation tools covered in Module 18.

### 8.4 When to use each

Use mean encoding with smoothing and out of fold computation for high-cardinality categories with a real target relationship. The next lesson covers Hash Encoding which needs no stored mapping at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures a category's average relationship with the target in one column.
- Smoothing makes it reliable for rare categories.
- Easy to explain because each value is an adjusted average outcome.

### 9.2 Drawbacks

- Leaks the target without out of fold computation.
- Adds complexity compared with one-hot or frequency encoding.
- Needs a smoothing weight that must be tuned.

### 9.3 Trade-offs

Mean encoding is powerful and captures target relationships directly. It trades away the simplicity and low risk of the encodings covered earlier in this module.

### 9.4 Common mistakes

- Skipping smoothing so rare categories get extreme values like 0 or 1.
- Computing means on all training rows and training on those same rows.
- Using the out of fold values for test data instead of the final map.

---

## 10. Best Practices

### 10.1 Industry standards

Always apply smoothing when categories have very different numbers of rows.

### 10.2 Optimization techniques

Tune the smoothing weight on a validation split or use scikit-learn's smooth="auto" which picks it from the data.

### 10.3 Performance recommendations

Reserve mean encoding for categories with a real relationship with the target and check its benefit against simpler encodings.

---

## 11. Real Company Usage

### 11.1 The smoothing formula

The blend of category mean and overall mean used in this lesson follows the approach in Micci-Barreca's 2001 paper on high-cardinality categorical attributes.

### 11.2 M-estimate

The m-estimate from probability estimation adds m pseudo rows at a prior value. category_encoders exposes it as MEstimateEncoder and it is the same formula as the smoothed mean here.

### 11.3 scikit-learn

scikit-learn's TargetEncoder computes smoothed means and encodes training rows with cross fitting. Its smooth parameter accepts a number or "auto".

### 11.4 CatBoost

CatBoost computes running mean statistics with a prior for each categorical value using an ordered scheme so each row only sees earlier rows.

### 11.5 Tabular competitions

Out of fold mean encoding with smoothing is a widely used technique in Kaggle tabular competitions with high-cardinality columns.

### 11.6 Churn and marketing analytics

Smoothed average outcome per plan channel or region is a common feature in churn and marketing models because it is easy to explain to business teams.

### 11.7 Production architecture

Production pipelines save the final smoothed means with the model and compare test scores with cross-validation scores to catch leakage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply smoothed out of fold mean encoding to a categorical column in a real dataset.

### 12.2 Step-by-step implementation

1. Load a dataset with a categorical column and a binary target and split it into train and test.
2. Compute raw per-category means and counts on the training split.
3. Apply the smoothing formula and compare raw and smoothed values for the rarest categories.
4. Encode training rows out of fold and test rows with the final map.
5. Check that your values match scikit-learn's TargetEncoder with the same smooth value.

### 12.3 Production-ready approach

A production-ready approach uses scikit-learn's TargetEncoder inside a Pipeline and keeps the hand written version only for learning and checking.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a validation score far above the production score because the means were computed on the same rows the model trained on.

### 13.2 Debugging techniques

If a model performs suspiciously well compare its training and test scores and check that training rows were encoded out of fold.

### 13.3 Monitoring

Monitor production performance against validation performance. A large gap can indicate hidden leakage or a category whose outcome rate has changed.

### 13.4 Logging

Log the smoothing weight the number of folds and the final map for each model version.

### 13.5 Security

Mean encoded values reveal outcome rates per group such as churn rate by region. Store them with care and check that they do not act as a proxy for protected attributes.

### 13.6 Cost optimization

A properly validated mean encoding avoids costly retraining caused by discovering leakage after deployment.

---

## 14. Summary

### 14.1 Key takeaways

- Mean encoding replaces a category with its average target value.
- Smoothing blends small category averages toward the overall mean.
- Training rows must be encoded out of fold to avoid leakage.

### 14.2 Important points to remember

- Smoothed mean = (n × category mean + m × overall mean) / (n + m).
- Use the final map for new data and the overall mean for unknown categories.
- scikit-learn's TargetEncoder implements the same formula with cross fitting.

### 14.3 Quick revision

Mean encoding replaces a category with its smoothed average target value and is the most common form of target encoding. Compute it out of fold for training rows. The next lesson covers Hash Encoding which needs no stored mapping at all.

