# Aggregation Features

*AI Engineer › Machine Learning Fundamentals › Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/aggregation-features

The previous lesson covered features built from individual text values. This final lesson of the module covers a different idea: building features by summarizing groups of related rows together.

![A group of records aggregated by sum average or count into a single summary feature](../images/aggregation-features/1785841532366-368130629.png)

*This is exactly what an aggregation feature is: one number summarizing a whole group of related records.*

---

## 1. Introduction

### 1.1 What is it?

An aggregation feature summarises many related rows into one number per entity. All of a customer's orders become total spend and order count and days since the last order. All transactions on a card in the last hour become a count of recent transactions. The entity is whatever one row of your model represents such as a customer or a store or a device.

### 1.2 Why does it exist?

Raw business data is usually stored as events. One row per order or click or payment. Models usually predict something about an entity such as will this customer churn. Aggregation bridges the two by turning an event history into features at the entity level.

### 1.3 Why should you learn it?

Aggregation features are often among the strongest features in tabular ML. They are also where some of the most damaging leakage bugs happen because it is easy to include events from after the moment of prediction. Learning to build them with a clear cutoff date is a core industry skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single test mark tells you little about a student. The average across the semester and the number of tests missed and the trend over the last month tell you much more. Each of these is an aggregation of many rows into one number per student.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A grocery delivery app in Mumbai wants to predict which customers will stop ordering next month. It has one row per order. The model needs one row per customer. Features such as number of orders in the last 30 days and days since the last order and average basket value per customer turn the order log into a customer table.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without aggregation the model would be built at the wrong level with one row per order instead of one row per customer. With careless aggregation it would see orders from the very month it is trying to predict and look far better in testing than it ever will in production.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Entity | The thing one model row describes such as a customer or a store |
| Group by | Splitting rows into groups that share a key such as customer_id |
| Aggregation function | A calculation applied to each group such as sum or mean or count or max or nunique |
| Cutoff date | The moment of prediction. Only events before it may be aggregated |
| Time window | A period before the cutoff such as the last 7 or 30 or 90 days |
| RFM | Recency and frequency and monetary value. A classic trio of customer aggregation features |
| Group transform | Computing a group statistic and attaching it back to every row of the group |

### 3.2 Fundamental principles

Two rules guide every aggregation feature. First aggregate to the level the model predicts at. Second aggregate only events that happened before the cutoff for that row. A third useful idea is to compute the same statistic over several windows such as 7 and 30 and 90 days so the model can see trends as well as totals.

![Many individual purchase rows grouped by customer becoming one summary row per customer](../images/aggregation-features/1785741551382-679444323.png)

*This is exactly the transformation aggregation features perform condensing detailed history into one usable row.*

### 3.3 Important components

- Volume statistics such as count and sum.
- Typical value statistics such as mean and median.
- Extremes and spread such as max and min and standard deviation.
- Variety such as nunique for distinct categories or stores.
- Recency such as days since the last event.
- Ratios such as 30 day spend divided by 90 day spend which show a rising or falling trend.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide the entity and the target such as one row per customer with churn next month as the label.
> - Fix the cutoff date for each row.
> - Filter the event table to events strictly before the cutoff.
> - Group by the entity and apply aggregation functions.
> - Repeat for a few time windows.
> - Left join the features onto the label table and fill counts for entities with no events.

### 4.2 Internal processing

![Sum and average count and frequency and min max and recency as common aggregation statistics](../images/aggregation-features/1785741553042-105105758.png)

*These statistics together cover most of the useful summaries you can build from grouped data.*

### 4.3 Data flow

Event rows are filtered by the cutoff. They are grouped by the entity key. Each group is reduced to a row of statistics. Those rows are joined to the label table. Entities with no history get a count of zero and a missing average which you decide how to handle.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered building useful new features from raw data. The next module covers scaling those features properly so most algorithms can use them effectively.

![This module covering building useful new features with the next module covering scaling those features for modeling](../images/aggregation-features/1785741554630-242301886.png)

*Many features built in this module such as sums and counts sit on very different scales. The next module covers scaling methods that help distance based and linear models use them well.*

### 5.2 Component interaction

- Aggregation features often summarise the event tables from the data sources covered in Module 2.
- A badly designed aggregation causes the data leakage covered in Module 2 when it uses events after the cutoff.
- Ratios between windows are a kind of interaction feature from earlier in this module.
- Sums and counts are usually right skewed so the log transformation in Module 5 often helps linear models.

### 5.3 Scalability considerations

Grouping is parallel by nature so Spark and SQL warehouses handle billions of events. The harder problem is time. If each training row has its own cutoff the aggregation must be computed per row as of that date. Feature stores and point in time joins exist largely to solve this.

### 5.4 Where it fits in production

In production aggregation features are usually precomputed in batch every night or updated by streaming jobs for very fresh windows such as the last hour. Feature stores such as Feast serve the latest values at prediction time and provide point in time correct values for building training sets.

---

## 6. Examples

### 6.1 Beginner example

Start with total and average and count per customer from a list of purchases.

```python
import pandas as pd

purchases = pd.DataFrame({
    "customer_id": [1, 1, 2, 2, 2, 3],
    "amount": [100, 150, 50, 60, 40, 200],
})

features = purchases.groupby("customer_id")["amount"].agg(
    total_spend="sum",
    average_spend="mean",
    purchase_count="count",
    max_spend="max",
).reset_index()
print(features.to_string(index=False))
```

```text
 customer_id  total_spend  average_spend  purchase_count  max_spend
           1          250          125.0               2        150
           2          150           50.0               3         60
           3          200          200.0               1        200
```

### 6.2 Intermediate example

RFM features describe each customer with recency and frequency and monetary value. They are computed relative to a snapshot date.

```python
import pandas as pd

orders = pd.DataFrame({
    "customer_id": [1, 1, 1, 2, 2, 3],
    "order_date": pd.to_datetime([
        "2026-03-02", "2026-05-20", "2026-06-25", "2026-01-15", "2026-02-10", "2026-06-01"
    ]),
    "amount": [450, 300, 520, 1200, 800, 150],
})
snapshot = pd.Timestamp("2026-07-01")

rfm = orders.groupby("customer_id").agg(
    last_order=("order_date", "max"),
    frequency=("order_date", "count"),
    monetary=("amount", "sum"),
)
rfm["recency_days"] = (snapshot - rfm["last_order"]).dt.days
print(rfm.drop(columns="last_order").reset_index().to_string(index=False))
```

```text
 customer_id  frequency  monetary  recency_days
           1          3      1270             6
           2          2      2000           141
           3          1       150            30
```

Customer 1 ordered 6 days ago and often. Customer 2 spent the most but has not ordered for 141 days. That customer is a likely churn risk even though their monetary value is highest.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Card fraud detection relies heavily on velocity features. These are aggregations such as the number of transactions on a card in the last hour or the amount spent in the last day compared with the card's usual average. A sudden burst of transactions far above the card's normal pattern is a classic fraud signal. Such features must be computed in near real time so they are usually built with streaming systems.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example builds a churn training table as of 1 July 2026. It computes all time and last 30 day features from transactions strictly before the cutoff. It also shows a group transform that compares each transaction with the customer's own average.

```python
import pandas as pd

txns = pd.DataFrame({
    "customer_id": [1, 1, 1, 1, 2, 2, 2, 3],
    "txn_date": pd.to_datetime([
        "2026-04-05", "2026-05-18", "2026-06-10", "2026-07-12",
        "2026-02-01", "2026-06-20", "2026-06-28", "2026-07-05",
    ]),
    "amount": [500, 700, 650, 900, 2000, 300, 250, 400],
})
labels = pd.DataFrame({"customer_id": [1, 2, 3], "churned_in_july": [0, 1, 0]})
cutoff = pd.Timestamp("2026-07-01")

history = txns[txns["txn_date"] < cutoff]

all_time = history.groupby("customer_id").agg(
    txn_count=("amount", "count"),
    total_amount=("amount", "sum"),
    avg_amount=("amount", "mean"),
    last_txn=("txn_date", "max"),
)
all_time["days_since_last"] = (cutoff - all_time["last_txn"]).dt.days

recent = history[history["txn_date"] >= cutoff - pd.Timedelta(days=30)]
last_30 = recent.groupby("customer_id")["amount"].agg(
    txn_count_30d="count", amount_30d="sum"
)

features = (
    labels.merge(all_time.drop(columns="last_txn"), on="customer_id", how="left")
    .merge(last_30, on="customer_id", how="left")
)
count_cols = ["txn_count", "total_amount", "txn_count_30d", "amount_30d"]
features[count_cols] = features[count_cols].fillna(0).astype(int)
print(features.round(1).to_string(index=False))

history = history.copy()
history["amount_vs_own_avg"] = (
    history["amount"] / history.groupby("customer_id")["amount"].transform("mean")
).round(2)
print()
print(history.to_string(index=False))
```

```text
 customer_id  churned_in_july  txn_count  total_amount  avg_amount  days_since_last  txn_count_30d  amount_30d
           1                0          3          1850       616.7             21.0              1         650
           2                1          3          2550       850.0              3.0              2         550
           3                0          0             0         NaN              NaN              0           0

 customer_id   txn_date  amount  amount_vs_own_avg
           1 2026-04-05     500               0.81
           1 2026-05-18     700               1.14
           1 2026-06-10     650               1.05
           2 2026-02-01    2000               2.35
           2 2026-06-20     300               0.35
           2 2026-06-28     250               0.29
```

### 7.2 Code explanation

- history keeps only transactions before the cutoff. Customer 1 also has a transaction on 12 July which is dropped. Keeping it would leak the answer because a July purchase shows the customer did not churn.
- Named aggregation in agg creates clearly named columns such as txn_count and avg_amount in one step.
- The 30 day window keeps transactions from 1 June onwards. Comparing amount_30d with total_amount shows recent behaviour against the long run.
- The left join keeps customer 3 who had no transactions before July. Counts are filled with 0 but avg_amount and days_since_last stay NaN because they have no meaningful value. Handle them with the missing value methods you learned earlier.
- transform('mean') returns the customer's average on every one of their rows. Dividing gives amount_vs_own_avg. Customer 2's 2000 rupee transaction is 2.35 times their own average.

### 7.3 Best coding practices

- Filter events with the cutoff before grouping and never after.
- Use named aggregation so feature names describe both the statistic and the window.
- Fill counts and sums with 0 for entities with no events but think before filling means and recency.
- Keep the aggregation code in one function that takes the cutoff as an argument so training and production share it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for groupby with agg and transform and rolling windows on time indexed data.
- SQL GROUP BY and window functions such as SUM OVER with a RANGE frame in the warehouse.
- Featuretools which automates aggregation features across related tables with Deep Feature Synthesis.

### 8.2 Frameworks

Feature store platforms such as Feast and Tecton let teams define aggregation features once. They compute them for training with point in time correctness and serve fresh values online.

### 8.3 Tools

Apache Spark and warehouse SQL handle large batch aggregations. Streaming engines such as Apache Flink and Spark Structured Streaming maintain windowed counts in near real time for use cases like fraud.

### 8.4 When to use each

Use pandas for datasets that fit in memory. Use warehouse SQL or Spark for large event tables. Use a feature store when many models share the same aggregations or when features must be fresh at prediction time. This closes Module 4 on Feature Engineering and the next module moves into Feature Scaling.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Condenses detailed history into powerful easy-to-use summary features.
- Often produces some of the most predictive features in a real project.

### 9.2 Drawbacks

- Careless aggregation using future information can introduce serious data leakage.
- Aggregating too aggressively can lose important detail from the original data.

### 9.3 Trade-offs

Aggregation turns noisy event logs into stable entity features but it throws away order and detail. Two customers with the same monthly total can behave very differently week to week. Multiple windows and spread statistics recover some of that detail at the cost of more columns.

### 9.4 Common mistakes

- Aggregating events after the cutoff which leaks the outcome into the features.
- Using one global cutoff for training rows that should each have their own date.
- Filling the average of an entity with no history with 0 which tells the model they spend nothing.
- Relying on a single statistic such as mean when count or max would show the real pattern.

---

## 10. Best Practices

### 10.1 Industry standards

Point in time correctness is the standard. Every aggregated value in a training row should equal what the system would have known at that row's cutoff.

### 10.2 Optimization techniques

Compute a small grid of statistics over a few windows such as count and sum and mean over 7 and 30 and 90 days. Then let feature selection in Module 8 drop the ones that do not help.

### 10.3 Performance recommendations

Precompute expensive aggregations on a schedule and serve them from a fast store rather than recomputing them for each prediction request.

---

## 11. Real Company Usage

### 11.1 Card fraud velocity checks

Card networks and payment companies widely use velocity checks such as the number of transactions per card in a short time window. These are aggregation features computed in real time.

### 11.2 RFM analysis

Recency frequency monetary analysis has been used in direct marketing for decades to rank customers. It remains a standard starting point for churn and customer value models.

### 11.3 Uber Michelangelo

Uber's engineering blog on Michelangelo gives examples such as the average meal preparation time of a restaurant over the last hour and over the last seven days. These are precomputed aggregation features stored in its shared feature store.

### 11.4 Home Credit on Kaggle

In the Kaggle Home Credit Default Risk competition applicants had many rows of past loans and payments in separate tables. Strong solutions aggregated those tables per applicant with counts and means and maxima over different periods.

### 11.5 Feast

Feast is an open source feature store. Its documentation centres on point in time joins that fetch feature values as they were at each training row's timestamp which is exactly the leakage problem described in this lesson.

### 11.6 Featuretools

Featuretools is an open source library that automatically creates aggregation features across related tables. It generates features such as the mean of a customer's transaction amounts using its Deep Feature Synthesis method.

### 11.7 Production architecture

A typical production setup runs batch jobs for long windows and streaming jobs for short windows. Both write to a feature store. Training sets are built with point in time joins and live predictions read the latest values.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a churn training table from a public transactions dataset such as the UCI Online Retail dataset using aggregation features as of a chosen cutoff date.

### 12.2 Step-by-step implementation

1. Load the transactions and parse the invoice date.
2. Pick a cutoff date and define churn as no purchase in the 90 days after it.
3. Filter transactions to those strictly before the cutoff.
4. Compute RFM features and counts and sums for the last 30 and 90 days per customer.
5. Join them to the label table and handle customers with no history.
6. Check that no feature uses any transaction on or after the cutoff.

### 12.3 Production-ready approach

A production-ready approach writes one function build_features(events, cutoff) and uses it for every training snapshot and for the nightly production job. Feature values are stored with the cutoff date so any training row can be traced and reproduced.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is forgetting the cutoff filter so features include future events. Another is a merge with an inner join that silently drops new customers who have no history. Both make offline results look better than reality.

### 13.2 Debugging techniques

If a model performs suspiciously well look at feature importances. An aggregation feature with unusually high importance is the first place to check for leakage. Recompute it for a few rows by hand using only past events.

### 13.3 Monitoring

Monitor aggregation feature values in production for unexpected shifts that can indicate an upstream data problem.

### 13.4 Logging

Log the exact time window and logic used for each aggregation feature making it easy to audit later.

### 13.5 Security

Be careful that aggregation features do not indirectly expose sensitive information about a small identifiable group.

### 13.6 Cost optimization

Precomputing and caching aggregation features avoids expensive repeated recalculation for every single prediction.

---

## 14. Summary

### 14.1 Key takeaways

- Aggregation features summarise many event rows into one feature per entity.
- Count and sum and mean and max and recency are the most common statistics.
- Every aggregation must use only events before the prediction cutoff.

### 14.2 Important points to remember

- Aggregate to the level the model predicts at.
- Use several time windows to capture trends.
- Fill counts with zero but treat missing averages and recency with care.
- Precompute aggregations for production and keep them point in time correct for training.

### 14.3 Quick revision

Aggregation features condense event history into one row per entity and often carry strong predictive signal. Always filter by a cutoff to avoid leakage. This closes Module 4 on Feature Engineering. The next module moves into Feature Scaling starting with standardization.

