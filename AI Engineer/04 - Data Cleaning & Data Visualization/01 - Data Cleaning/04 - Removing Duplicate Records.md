# Removing Duplicate Records

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/removing-duplicate-records

The previous lesson covered handling missing values filling or removing gaps in the data. This lesson covers removing duplicate records catching entries that appear more than once and quietly skewing any count or average built on top of them.

![A dataset with the same record appearing more than once fixed by removing duplicate records finding and collapsing them resulting in each real entry represented exactly once](../images/removing-duplicate-records/1785920222977-308107717.png)

*This is exactly what removing duplicate records does: finding repeated entries and collapsing them so each real thing is represented exactly once.*

---

## 1. Introduction

### 1.1 What is it?

Removing duplicate records means finding rows in a dataset that represent the same real entity more than once and collapsing them down to a single row. The entity might be a customer an order a product or an event. The hard part is rarely the deleting. It is deciding what counts as the same thing.

### 1.2 Why does it exist?

Removing duplicates exists because a repeated record silently inflates counts skews averages and can double count the same real customer order or event. Duplicates creep in from forms submitted twice payment retries files loaded twice into the same table and the same person signing up with a slightly different email.

### 1.3 Why should you learn it?

The data quality assessment lesson showed you how to measure the duplicate rate. This lesson is about what to do once that number is not zero. It builds on handling missing values from the previous lesson and gives you one more core skill you will use on almost every real dataset.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mailing list with the same person entered twice sends them two copies of every letter. Removing duplicate records fixes a dataset the same way so each real entry only shows up once.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's customer count was inflated because the same customer had signed up twice under slightly different email capitalization and both records were counted as separate people. Removing duplicates fixed the count.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Handling missing values covered in the previous lesson fixes gaps. Removing duplicates instead fixes the opposite problem: the same real thing showing up more times than it actually should.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Exact duplicate | A row where every field matches another row identically |
| Partial duplicate | A row matching another on key fields even if other fields differ such as the same customer_id with an older address |
| Near duplicate | Rows for the same real entity that differ in formatting or small typos such as Asha@Mail.com and asha@mail.com |
| Deduplication key | The set of columns used to decide whether two rows are duplicates |
| Survivor | The one row you keep from each group of duplicates |

### 3.2 Fundamental principles

Exact duplicates have every field match identically across rows and pandas finds them directly. Near duplicates refer to the same thing but differ slightly so you must normalize them first or compare them with a similarity score. Two principles apply to both. Choose the key on purpose because two different people can share a name. And decide on purpose which row survives because the newest row is often the most correct.

![Exact duplicates having every field match identically across rows compared with near duplicates referring to the same thing but differing slightly](../images/removing-duplicate-records/1785920224949-802562216.png)

*This comparison shows exactly why duplicate detection needs care: not every duplicate looks identical on the surface.*

### 3.3 Important components

- A deduplication key the columns used to decide whether two rows are the same entity.
- Matching logic comparing rows against that key to find duplicates.
- A resolution step choosing which single row to keep from each matching group.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide which columns define a genuine duplicate.
> - Search the dataset for rows matching on those columns.
> - Keep one representative row from each matching group.
> - The remaining dataset has no duplicate records.

### 4.2 Internal processing

In pandas duplicated() walks the rows and marks a row True when its key values have already been seen. The keep argument controls which copy is spared. keep="first" marks every repeat after the first one keep="last" spares the final one and keep=False marks every copy which is handy for looking at all of them before deleting anything. drop_duplicates() is simply the rows where duplicated() is False and subset limits the comparison to the key columns.

![Deciding which columns define a genuine duplicate searching the dataset for rows matching on those columns keeping one representative row from each matching group remaining dataset having no duplicate records](../images/removing-duplicate-records/1785920226869-46788041.png)

*This flow is exactly the practical process behind removing duplicate records reliably.*

### 4.3 Data flow

Types of duplicates include exact duplicates where every field matches identically partial duplicates where the key fields match but others differ and near duplicates where the same real entity is written with slightly different formatting. Exact duplicates are found with a plain drop_duplicates. Partial duplicates need a subset and a rule for which row to keep. Near duplicates need normalization such as lowercasing and trimming or a fuzzy similarity score.

![Types of duplicates including exact duplicates every field matches identically partial duplicates key fields match but others differ and near duplicates same real entity with slightly different formatting](../images/removing-duplicate-records/1785920228523-508765491.png)

*Recognizing these types together is exactly what a developer needs to catch duplicates that a simple exact match would miss.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset at risk of skewed counts or statistics from repeated records has a duplicate definition chosen and applied. Matching rows are identified and collapsed to one representative leaving the dataset free of duplicate records with statistics no longer skewed.

![A dataset at risk of skewed counts or statistics from repeated records duplicate definition chosen and applied across the dataset matching rows identified and collapsed to one representative dataset free of duplicate records statistics no longer skewed](../images/removing-duplicate-records/1785920230069-795606048.png)

*This end-to-end view is exactly how removing duplicates fits into a real dataset at risk of skewed statistics.*

### 5.2 Component interaction

- The next lesson covers fixing inconsistent data standardizing values recorded in different formats.
- This builds directly on handling missing values covered in the previous lesson.
- It also connects to string cleaning covered later in this module since near-duplicate detection often depends on cleaning text first.

### 5.3 Scalability considerations

Exact duplicate detection scales easily to large datasets because pandas hashes the key values and checks each row once. Near duplicate detection is harder. Comparing every row with every other row grows with the square of the row count so a million rows would mean about half a trillion pairs. Real systems first group rows by a cheap blocking key such as the pincode and only compare rows inside the same group.

### 5.4 Where it fits in production

Production data pipelines run deduplication automatically on every ingestion preventing repeated records from ever reaching downstream systems.

---

## 6. Examples

### 6.1 Beginner example

Removing exact duplicate rows from a small orders table and seeing how much they inflated the total.

```python
import pandas as pd

orders = pd.DataFrame({
    "order_id": [501, 502, 502, 503, 504, 504],
    "amount": [799, 1499, 1499, 299, 999, 999],
})

print(orders[orders.duplicated(keep=False)])
print("exact duplicates:", orders.duplicated().sum())

clean = orders.drop_duplicates()
print(clean)
print("total before:", orders["amount"].sum(), "after:", clean["amount"].sum())

#    order_id  amount
# 1       502    1499
# 2       502    1499
# 4       504     999
# 5       504     999
# exact duplicates: 2
#    order_id  amount
# 0       501     799
# 1       502    1499
# 3       503     299
# 4       504     999
# total before: 6094 after: 3596
```

keep=False shows every copy so you can check them before deleting. Two orders had been loaded twice and they inflated the revenue total from 3596 to 6094. That is the kind of error that reaches a monthly report if nobody checks.

### 6.2 Intermediate example

Keeping only the latest version of each customer when the same customer_id appears several times with different cities. This is a partial duplicate. The rows are not identical but they describe the same customer.

```python
import pandas as pd

profiles = pd.DataFrame({
    "customer_id": [11, 12, 11, 13, 12],
    "city": ["Pune", "Delhi", "Mumbai", "Chennai", "Delhi"],
    "updated_at": pd.to_datetime(["2024-01-05", "2024-02-01", "2024-03-10", "2024-01-20", "2024-01-15"]),
})

latest = (
    profiles.sort_values("updated_at")
    .drop_duplicates(subset=["customer_id"], keep="last")
    .sort_values("customer_id")
)
print(latest)

#    customer_id     city updated_at
# 2           11   Mumbai 2024-03-10
# 1           12    Delhi 2024-02-01
# 3           13  Chennai 2024-01-20
```

Sorting by updated_at first and then using keep="last" makes the newest row the survivor for each customer. Customer 11 moved from Pune to Mumbai so the Mumbai row is kept. A plain drop_duplicates() with no subset would have kept both rows for customer 11 because their cities differ.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> CRM platforms such as Salesforce ship duplicate rules and matching rules that check every new lead or contact against existing records. A sign up with a slightly different name spelling or email formatting is flagged as a possible match before it inflates the customer count and a person reviews or merges it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example that removes near duplicate customers by normalizing the email before comparing.

```python
import pandas as pd


def remove_duplicates(df):
    key = df["email"].str.strip().str.lower()
    return df[~key.duplicated(keep="first")]


if __name__ == "__main__":
    data = pd.DataFrame({
        "customer_id": [1, 2, 3, 4],
        "email": ["asha@mail.com", " Asha@Mail.com", "ravi@mail.com", "meena@mail.com"],
    })
    print("Before deduplication:")
    print(data)

    deduped = remove_duplicates(data)
    print("\nAfter deduplication:")
    print(deduped)

# Before deduplication:
#    customer_id           email
# 0            1   asha@mail.com
# 1            2   Asha@Mail.com
# 2            3   ravi@mail.com
# 3            4  meena@mail.com
#
# After deduplication:
#    customer_id           email
# 0            1   asha@mail.com
# 2            3   ravi@mail.com
# 3            4  meena@mail.com
```

### 7.2 Code explanation

- The normalized key is built as a separate Series so the function never adds a helper column to the caller's DataFrame.
- str.strip() removes the stray leading space and str.lower() makes the case consistent so asha@mail.com and Asha@Mail.com become the same key.
- key.duplicated(keep="first") marks every repeat after the first one and the ~ keeps only the rows that are not repeats.
- The original email text is left untouched in the output. Only the comparison used the normalized form.

### 7.3 Best coding practices

- Normalize fields like lowercasing and trimming text before comparing for duplicates catching more real matches.
- Look at duplicated(keep=False) before you delete anything so you know what will disappear.
- Decide deliberately which duplicate to keep when a matching group has meaningfully different data like a more recent timestamp.
- Never change the input DataFrame inside a cleaning function. Return a new one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing duplicated and drop_duplicates as the core tools for exact and key based deduplication.
- Python's built in difflib and libraries such as RapidFuzz for similarity scores between strings.
- recordlinkage and dedupe for full record linkage with blocking and scoring on larger datasets.

### 8.2 Frameworks

Data pipeline frameworks commonly include a deduplication stage as part of standard data ingestion. In SQL based warehouses this is often a ROW_NUMBER() window over the key ordered by a timestamp keeping only row number 1 which is the same idea as sort then keep last in pandas.

### 8.3 Tools

Entity resolution tools are used for more sophisticated near duplicate detection across large datasets. They combine blocking similarity scoring on several fields and a review queue for uncertain matches.

### 8.4 When to use each

Use simple exact-match deduplication for clean data and fuzzy or normalized matching when near duplicates are a genuine concern.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removing duplicates prevents inflated counts and skewed statistics.
- It ensures each real entity is represented accurately exactly once.

### 9.2 Drawbacks

- Overly aggressive matching can incorrectly merge two genuinely different records.
- Near-duplicate detection can be computationally expensive on very large datasets.

### 9.3 Trade-offs

Removing duplicates trades some risk of incorrectly merging genuinely different records for meaningfully more accurate counts and statistics.

### 9.4 Common mistakes

- Only checking for exact duplicates missing near duplicates caused by formatting differences.
- Choosing a deduplication key too broad incorrectly merging genuinely distinct records.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice normalizes key fields before deduplicating and deliberately decides which representative row to keep from each matching group.

### 10.2 Optimization techniques

Use a well-chosen deduplication key that matches genuine duplicates without accidentally merging distinct records.

### 10.3 Performance recommendations

Test deduplication logic against known duplicate and non-duplicate pairs confirming it behaves correctly before applying it broadly.

---

## 11. Where Deduplication Is Used in Practice

### 11.1 E-commerce catalogues

Marketplaces receive the same product from many sellers with slightly different titles. Matching them into one listing keeps search results clean and lets prices be compared.

### 11.2 Salesforce and other CRMs

Salesforce provides built in duplicate rules and matching rules for finding and merging duplicate leads contacts and accounts in its CRM.

### 11.3 Banking and KYC

Banks match customers across branches and apps using PAN mobile number and date of birth so one person does not end up with several customer ids.

### 11.4 Payments and event streams

Payment systems and event pipelines often deliver the same message more than once when a request is retried. Consumers deduplicate on a transaction or event id so a payment is not counted twice.

### 11.5 Machine learning datasets

Duplicate examples in training data can leak into the test set and inflate scores. Teams that build large text datasets remove exact and near duplicate documents before training.

### 11.6 Customer support tickets

When one customer opens several tickets for the same problem support tools let agents merge them so the issue is counted and answered once.

### 11.7 Production architecture

A typical production architecture normalizes key fields applies a well-tested deduplication key and logs which records were merged for later review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that finds near duplicate shop names using a similarity score and only compares shops that share a pincode.

### 12.2 Step-by-step implementation

1. Load a sample dataset with both exact and near duplicate rows.
2. Write a function normalizing a key field before comparison.
3. Write a function removing duplicates based on the normalized field.
4. Compare the dataset before and after deduplication.

```python
from difflib import SequenceMatcher

import pandas as pd

shops = pd.DataFrame({
    "shop_id": [1, 2, 3, 4, 5],
    "name": ["Sharma General Store", "Sharma Genral Store", "Gupta Medicals", "Sharma General Stores", "Gupta Electronics"],
    "pincode": ["110001", "110001", "110001", "400001", "110001"],
})


def normalize(text):
    return " ".join(text.lower().split())


def similarity(a, b):
    return SequenceMatcher(None, normalize(a), normalize(b)).ratio()


pairs = []
for i in range(len(shops)):
    for j in range(i + 1, len(shops)):
        a, b = shops.iloc[i], shops.iloc[j]
        if a["pincode"] != b["pincode"]:
            continue
        score = similarity(a["name"], b["name"])
        if score >= 0.9:
            pairs.append((int(a["shop_id"]), int(b["shop_id"]), round(score, 2)))

print("possible duplicates:", pairs)

to_drop = {later for _, later, _ in pairs}
deduped = shops[~shops["shop_id"].isin(to_drop)]
print(deduped)

# possible duplicates: [(1, 2, 0.97)]
#    shop_id                   name pincode
# 0        1   Sharma General Store  110001
# 2        3         Gupta Medicals  110001
# 3        4  Sharma General Stores  400001
# 4        5      Gupta Electronics  110001
```

Sharma General Store and Sharma Genral Store score 0.97 so the second is treated as a duplicate of the first. Sharma General Stores looks just as similar but sits in a different pincode so it is never compared and is kept. That pincode check is a simple blocking key. It saves comparisons and stops two different shops with similar names in different cities from being merged.

### 12.3 Production-ready approach

A production-ready approach normalizes key fields tests the deduplication key against known cases and logs which records were merged.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is two genuinely different records being incorrectly merged because the deduplication key was too broad. Deduplicating customers on name alone is a classic example since two different people called Rahul Sharma are very likely in any large Indian dataset.

### 13.2 Debugging techniques

When a record seems to have disappeared unexpectedly check whether it was incorrectly merged with a different similar-looking record.

### 13.3 Monitoring

Monitor how many records are removed as duplicates on each run watching for an unexpected spike that could indicate a data pipeline issue.

### 13.4 Logging

Log which specific records were merged as duplicates supporting review and reversal if a mistake is found.

### 13.5 Security

Ensure deduplication logic doesn't accidentally leak one customer's data into another's merged record.

### 13.6 Cost optimization

Removing duplicates early avoids paying to store and process the same data multiple times downstream.

---

## 14. Summary

### 14.1 Key takeaways

- Removing duplicate records collapses repeated entries down to one representative row.
- Exact partial and near duplicates each require slightly different detection approaches.
- A well-chosen deduplication key is essential for accurate results.

### 14.2 Important points to remember

- Normalize key fields before comparing for duplicates.
- Test deduplication logic against known cases before applying it broadly.
- The next lesson covers fixing inconsistent data standardizing values recorded in different formats.

### 14.3 Quick revision

Removing duplicate records finds entries representing the same real thing and collapses them to one preventing skewed counts and statistics. The next lesson covers fixing inconsistent data standardizing values recorded in different formats.

