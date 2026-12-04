# FP Growth

*AI Engineer › Machine Learning Fundamentals › Association Rule Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/fp-growth

The previous lesson covered Apriori the classic association rule algorithm. This lesson covers FP-Growth. It finds exactly the same frequent itemsets as Apriori but without generating candidate itemsets and with only two passes over the data.

![Transaction data compressed into a compact FP tree mining frequent patterns without extra candidates](../images/fp-growth/1785842088666-930215438.png)

*This is exactly what FP Growth does: it compresses transactions into a compact tree avoiding the costly candidate generation Apriori needs.*

---

## 1. Introduction

### 1.1 What is it?

FP-Growth is short for Frequent Pattern Growth. It was published by Jiawei Han and Jian Pei and Yiwen Yin in 2000. It first compresses all transactions into a prefix tree called an FP-Tree in which baskets that start with the same items share a path. It then mines frequent itemsets from the tree by looking at one item at a time.

### 1.2 Why does it exist?

Apriori builds candidate itemsets level by level (all pairs then all triples and so on) and scans the data again at every level to count them. With many items and a low support threshold the number of candidates explodes. FP-Growth avoids candidates completely. It grows patterns directly from the compressed tree.

### 1.3 Why should you learn it?

FP-Growth is the algorithm offered by large scale tools such as Apache Spark MLlib so it is what you will usually meet in production market basket analysis. Understanding the FP-Tree also shows a general idea used across data engineering: compress the data once then answer many questions from the compressed form.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Compressing a long book down into a well-organized outline lets you find key themes quickly without rereading the entire book many times. FP-Growth compresses transaction data into a similarly efficient structure.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A supermarket chain in Pune has crores of bills and thousands of products. It wants every itemset bought together in at least 0.1 percent of bills so it can plan shelf placement and combo offers. With so many items and such a low threshold Apriori would generate a huge number of candidate pairs and triples. FP-Growth mines the same itemsets from one compressed tree.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The useful patterns in retail data are often rare ones such as a specific brand of ghee with a specific atta. Finding them needs a low support threshold which is exactly where candidate generation becomes expensive.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Support | The share of transactions that contain an itemset. Covered in detail in the Support lesson |
| Minimum support | The threshold below which itemsets are ignored |
| FP-Tree | A prefix tree of all transactions where each node stores an item and a count |
| Header table | A list of frequent items with links to every node of that item in the tree |
| Conditional pattern base | For one item the set of tree paths that lead to it with their counts |
| Conditional FP-Tree | A small FP-Tree built from a conditional pattern base and mined recursively |

### 3.2 Fundamental principles

FP-Growth first drops infrequent items and sorts the items inside every transaction by overall frequency. Baskets then share prefixes (most baskets start with the popular items) so the tree is much smaller than the raw data. To mine it FP-Growth picks each item in turn and collects the paths that lead to it. Those paths form a smaller dataset of only the baskets containing that item. It builds a small tree from them and repeats. This divide and conquer step is the pattern growth.

![All transactions being compressed into a compact FP-tree structure then frequent patterns being mined directly from the tree](../images/fp-growth/1785748612720-298388072.png)

*This tree-based compression is exactly what allows FP-Growth to avoid the repeated rescanning that makes Apriori slower.*

### 3.3 Important components

- The FP-Tree that stores all transactions in compressed form.
- The header table that links all nodes of the same item.
- Conditional pattern bases that give the baskets containing a chosen item.
- Recursive mining of conditional FP-Trees which grows itemsets one item at a time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scan the transactions once to count each item and drop items below minimum support.
> - Sort the items in every transaction by their count from highest to lowest.
> - Scan the transactions a second time and insert each sorted transaction into the FP-Tree increasing counts on shared prefixes.
> - For each item starting from the least frequent collect its conditional pattern base and mine it recursively.
> - Turn the frequent itemsets into association rules with confidence and lift.

### 4.2 Internal processing

Here is a small example by hand. Five bills with minimum support count 2 (support 0.4):

| Bill | Items |
|---|---|
| T1 | bread milk butter |
| T2 | bread butter |
| T3 | milk tea |
| T4 | bread milk butter |
| T5 | bread milk tea |

- Pass 1 counts: bread 4 and milk 4 and butter 3 and tea 2. All are frequent. The order is bread then milk then butter then tea.
- Pass 2 builds the tree. T1 creates root → bread:1 → milk:1 → butter:1. T2 adds bread:2 and a new branch bread → butter:1. T3 has no bread so it creates root → milk:1 → tea:1. T4 raises the first path to bread:3 → milk:2 → butter:2. T5 raises bread:4 and milk:3 and adds tea:1 under that milk.
- The final tree has 7 nodes for 13 item occurrences because shared prefixes are stored once.
- Mining butter: its paths are bread → milk (count 2) and bread (count 1). Inside these bread appears 3 times and milk 2 times. So {bread butter} has support count 3 and {milk butter} 2 and {bread milk butter} 2.
- Mining tea: its paths are bread → milk (count 1) and milk (count 1). milk appears 2 times and bread only 1 time. So {milk tea} is frequent with count 2 and {bread tea} is not.

The tree was built from two scans and every later count came from the tree. Apriori would have generated all candidate pairs from the four items and scanned the bills again to count them and then done the same for triples.

![Apriori rescanning the full data many times but FP-Growth scanning the data just twice comparing scanning approaches](../images/fp-growth/1785748614090-235083663.png)

*This dramatic reduction in data scanning is exactly why FP-Growth scales so much better than Apriori.*

### 4.3 Data flow

Raw transaction data is compressed into a compact tree structure in just two passes after which frequent patterns are mined efficiently without touching the original data again.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers finding frequent itemsets efficiently. The next lesson covers Support precisely measuring exactly how frequent a discovered itemset actually is.

![This lesson covering finding frequent itemsets efficiently with the next lesson covering measuring exactly how frequent they are](../images/fp-growth/1785748615507-19955213.png)

*Having covered two ways to discover frequent itemsets the next lesson introduces the precise metric used to quantify that frequency.*

### 5.2 Component interaction

- FP-Growth solves exactly the same problem as Apriori from the previous lesson and returns the same itemsets for the same minimum support.
- Its output feeds into the Support and Confidence and Lift lessons that come next in this module.
- Support covered next is the measure that both algorithms use to decide what is frequent.

### 5.3 Scalability considerations

FP-Growth avoids candidate generation and needs only two scans so it handles many items and low support thresholds well. The tree must fit in memory. With very diverse baskets few prefixes are shared and the tree can become large. Spark MLlib uses a parallel version (PFP) that splits the mining across a cluster.

### 5.4 Where it fits in production

Production market basket systems commonly run FP-Growth as a scheduled batch job. Spark MLlib offers FPGrowth for association rules and does not include Apriori which is one reason FP-Growth is the usual choice at scale.

---

## 6. Examples

### 6.1 Beginner example

Run FP-Growth and Apriori on the five bills from section 4.2 and confirm they find the same itemsets.

```python
import pandas as pd
from mlxtend.preprocessing import TransactionEncoder
from mlxtend.frequent_patterns import apriori, fpgrowth

transactions = [
    ["bread", "milk", "butter"],
    ["bread", "butter"],
    ["milk", "tea"],
    ["bread", "milk", "butter"],
    ["bread", "milk", "tea"],
]

encoder = TransactionEncoder()
basket = pd.DataFrame(encoder.fit_transform(transactions), columns=encoder.columns_)

fp = fpgrowth(basket, min_support=0.4, use_colnames=True)
ap = apriori(basket, min_support=0.4, use_colnames=True)

fp["itemsets"] = fp["itemsets"].apply(lambda s: ", ".join(sorted(s)))
ap["itemsets"] = ap["itemsets"].apply(lambda s: ", ".join(sorted(s)))
print(fp.sort_values(["support", "itemsets"], ascending=[False, True]).to_string(index=False))
print("Same itemsets as Apriori:", set(fp["itemsets"]) == set(ap["itemsets"]))
```

Output:

```text
 support            itemsets
     0.8               bread
     0.8                milk
     0.6       bread, butter
     0.6         bread, milk
     0.6              butter
     0.4 bread, butter, milk
     0.4        butter, milk
     0.4           milk, tea
     0.4                 tea
Same itemsets as Apriori: True
```

The supports match the hand worked counts divided by 5. For example {bread butter} has count 3 so support 0.6. TransactionEncoder turns lists of items into the True and False table that mlxtend expects. The mlxtend package is installed with pip install mlxtend.

### 6.2 Intermediate example

Compare running time on 50000 synthetic baskets with 200 products and a low minimum support of 0.0005 (at least 25 baskets).

```python
import time
import numpy as np
import pandas as pd
from mlxtend.frequent_patterns import apriori, fpgrowth

rng = np.random.default_rng(0)
n_transactions, n_items = 50000, 200
popularity = rng.uniform(0.001, 0.03, n_items)
basket = pd.DataFrame(rng.random((n_transactions, n_items)) < popularity,
                      columns=[f"item_{i}" for i in range(n_items)])
print("Average items per basket:", round(basket.sum(axis=1).mean(), 2))

runs = [
    ("fpgrowth", lambda: fpgrowth(basket, min_support=0.0005, use_colnames=True)),
    ("apriori", lambda: apriori(basket, min_support=0.0005, use_colnames=True, low_memory=True)),
]
for name, run in runs:
    start = time.perf_counter()
    itemsets = run()
    print(f"{name:8s}: {len(itemsets)} itemsets in {time.perf_counter() - start:.1f} s")
```

Output from one run (your times will differ):

```text
Average items per basket: 3.33
fpgrowth: 3997 itemsets in 0.3 s
apriori : 3997 itemsets in 0.4 s
```

Both find exactly the same 3997 itemsets. The result on time is more nuanced than textbooks suggest. mlxtend's Apriori is vectorised with NumPy and with low_memory=True it is close to FP-Growth at this size. Without low_memory the same Apriori call took about 13 seconds and over 5 GB of memory on our machine because it builds large candidate arrays. FP-Growth stayed fast and small in both cases. Its advantage grows as items increase and support falls. On 100000 baskets with 250 products FP-Growth took 1.5 seconds while default Apriori took 76 seconds.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google researchers published PFP: Parallel FP-Growth for Query Recommendation at RecSys 2008. They ran FP-Growth in parallel with MapReduce over search query logs to find queries that often occur together. Spark MLlib's FPGrowth is based on this parallel design.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on 2000 synthetic kirana bills with three planted habits: bread with butter and tea with sugar and rice with dal. FP-Growth finds the frequent itemsets and association_rules keeps rules with confidence of at least 0.5 and lift above 1.5.

```python
import numpy as np
import pandas as pd
from mlxtend.preprocessing import TransactionEncoder
from mlxtend.frequent_patterns import fpgrowth, association_rules

rng = np.random.default_rng(42)
items = ["bread", "butter", "milk", "tea", "sugar", "rice", "dal", "eggs", "maggi", "biscuits"]
transactions = []
for _ in range(2000):
    basket = set(rng.choice(items, size=rng.integers(1, 4), replace=False))
    if "bread" in basket and rng.random() < 0.6:
        basket.add("butter")
    if "tea" in basket and rng.random() < 0.7:
        basket.add("sugar")
    if "rice" in basket and rng.random() < 0.5:
        basket.add("dal")
    transactions.append(sorted(basket))

encoder = TransactionEncoder()
onehot = pd.DataFrame(encoder.fit_transform(transactions), columns=encoder.columns_)

frequent_itemsets = fpgrowth(onehot, min_support=0.03, use_colnames=True)
rules = association_rules(frequent_itemsets, metric="confidence", min_threshold=0.5)
rules = rules[rules["lift"] > 1.5]
rules["rule"] = rules["antecedents"].apply(lambda s: ", ".join(sorted(s))) + " -> " + rules["consequents"].apply(lambda s: ", ".join(sorted(s)))

print("Frequent itemsets:", len(frequent_itemsets))
print(rules.sort_values("lift", ascending=False)[["rule", "support", "confidence", "lift"]].round(3).to_string(index=False))
```

Output:

```text
Frequent itemsets: 46
                  rule  support  confidence  lift
          tea -> sugar    0.164       0.781 2.309
bread, sugar -> butter    0.033       0.680 2.306
  butter, tea -> sugar    0.039       0.757 2.237
       bread -> butter    0.126       0.634 2.149
     dal, tea -> sugar    0.038       0.714 2.110
           rice -> dal    0.108       0.575 2.021
```

All three planted habits appear (tea → sugar and bread → butter and rice → dal) with lift around 2. That means the pair is bought together about twice as often as chance would predict. The longer rules are mostly combinations of the same habits.

### 7.2 Code explanation

- TransactionEncoder converts lists of items into a one hot True and False DataFrame. fpgrowth needs this format.
- fpgrowth(onehot, min_support=0.03, use_colnames=True) returns each frequent itemset with its support. use_colnames=True shows item names instead of column numbers.
- association_rules turns itemsets into rules and adds support and confidence and lift and more. It works the same whichever algorithm produced the itemsets.
- In mlxtend 0.23.2 and 0.23.3 association_rules needed an extra num_itemsets argument. From 0.23.4 it is optional again so upgrade if you see that error.
- max_len in fpgrowth limits itemset size which keeps the output manageable.

### 7.3 Best coding practices

- Prefer FP-Growth for large transaction datasets or low support thresholds.
- Start with a support threshold that gives a few hundred itemsets and lower it gradually.
- Filter rules by both confidence and lift. High confidence alone can just mean the consequent is a popular item.
- Use max_len to stop very long itemsets when you only need pairs and triples.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- mlxtend provides fpgrowth and apriori and fpmax and association_rules under one interface.
- Apache Spark MLlib provides a distributed FPGrowth in pyspark.ml.fpm.
- pandas prepares transaction data in the one hot format.

### 8.2 Frameworks

Apache Spark's pyspark.ml.fpm.FPGrowth runs FP-Growth across a cluster for crores of transactions and also produces association rules.

### 8.3 Tools

Visualization tools can help present discovered association rules clearly to business stakeholders regardless of which algorithm found them.

### 8.4 When to use each

Use FP-Growth for large or wide transaction datasets and low support thresholds. Apriori is fine for small datasets and for teaching. Both return the same itemsets. The next lesson covers Support which measures how frequent an itemset is.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No candidate generation so it handles many items and low support well.
- Only two passes over the original data.
- Returns exactly the same frequent itemsets as Apriori.
- Has a well known parallel version in Spark.

### 9.2 Drawbacks

- The FP-Tree must fit in memory and can grow large when baskets share few items.
- Harder to understand and implement than Apriori.
- On small datasets the speed gain over a vectorised Apriori can be small.

### 9.3 Trade-offs

FP-Growth offers superior scalability over Apriori. But it trades away some of Apriori's conceptual simplicity for a more sophisticated internal structure.

### 9.4 Common mistakes

- Expecting FP-Growth to find different or better rules than Apriori. Both are exact and give identical itemsets for the same minimum support.
- Setting min_support so low that millions of itemsets are produced.
- Passing raw item lists to fpgrowth instead of a one hot DataFrame.
- Ranking rules by confidence alone without checking lift.

---

## 10. Best Practices

### 10.1 Industry standards

Default to FP-Growth for large transaction datasets and keep the same support and confidence and lift thresholds you would use with Apriori.

### 10.2 Optimization techniques

Tune minimum support and confidence the same way as with Apriori since the resulting rules are identical. Use max_len to limit itemset size.

### 10.3 Performance recommendations

Monitor memory use when applying FP-Growth to extremely large or highly diverse transaction datasets.

---

## 11. Real Company Usage

### 11.1 SIGMOD 2000 paper

Jiawei Han and Jian Pei and Yiwen Yin introduced FP-Growth in Mining Frequent Patterns without Candidate Generation at the ACM SIGMOD conference in 2000. It is one of the most cited papers in data mining.

### 11.2 Google

Google researchers described PFP (Parallel FP-Growth) at RecSys 2008 and used it to mine related search queries at web scale with MapReduce.

### 11.3 Apache Spark MLlib

Spark MLlib provides FPGrowth based on PFP. It is the standard way to run market basket analysis on data spread across a cluster.

### 11.4 mlxtend

The mlxtend Python library provides fpgrowth and apriori and fpmax with a shared interface and is the common choice for single machine analysis.

### 11.5 Production architecture

Production systems run FP-Growth as a nightly or weekly batch job over recent transactions. They store the filtered rules in a table that recommendation and combo offer services read from.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply FP-Growth to a real transaction dataset and compare its runtime against Apriori.

### 12.2 Step-by-step implementation

1. Load a dataset of transactions such as a grocery store's purchase history.
2. Convert the item lists to a one hot table with TransactionEncoder.
3. Run apriori (with low_memory=True) and fpgrowth with the same minimum support and time both.
4. Confirm they produce identical frequent itemsets.
5. Lower the minimum support step by step and see how the time and itemset count change.
6. Generate rules and keep those with good confidence and lift.

### 12.3 Production-ready approach

A production-ready approach defaults to FP-Growth for scalability documenting thresholds clearly and refreshing rules periodically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is running out of memory when applying FP-Growth to an extremely large or highly diverse transaction dataset.

### 13.2 Debugging techniques

If FP-Growth runs out of memory consider raising the minimum support threshold to reduce the size of the resulting tree.

### 13.3 Monitoring

Monitor discovered rules over time since genuine purchasing patterns can shift with seasons or trends.

### 13.4 Logging

Log the minimum support and confidence thresholds used for each run along with the resulting rule count.

### 13.5 Security

Transaction histories show what individual customers buy which can reveal health or religious or financial details. Mine rules on anonymised data and use aggregated rules in products rather than individual histories.

### 13.6 Cost optimization

FP-Growth's efficiency directly reduces compute costs compared to Apriori for large-scale association rule mining.

---

## 14. Summary

### 14.1 Key takeaways

- FP-Growth finds the same frequent itemsets as Apriori without generating candidates.
- It compresses transactions into an FP-Tree using only two data scans and then mines it recursively.
- It scales better than Apriori for many items and low support and is the algorithm offered by Spark MLlib.

### 14.2 Important points to remember

- Default to FP-Growth over Apriori for larger datasets.
- Use the same threshold tuning practices as Apriori.
- Watch memory use for extremely large or diverse datasets.

### 14.3 Quick revision

FP-Growth discovers frequent itemsets far more efficiently than Apriori using a compact tree structure that avoids repeated data scanning. The next lesson covers Support precisely measuring itemset frequency.

