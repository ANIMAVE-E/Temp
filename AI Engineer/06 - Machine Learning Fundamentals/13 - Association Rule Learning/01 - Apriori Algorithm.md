# Apriori Algorithm

*AI Engineer › Machine Learning Fundamentals › Association Rule Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/apriori-algorithm

The previous module covered grouping data points into clusters. This module moves to a different unsupervised task: finding items that tend to appear together in transactions. It starts with the Apriori Algorithm which is the classic method for this job.

![All possible itemsets built up level by level pruning infrequent ones until frequent itemsets remain](../images/apriori-algorithm/1785842086502-552220324.png)

*This is what the Apriori algorithm does: it builds up frequent itemsets level by level pruning away infrequent ones early.*

---

## 1. Introduction

### 1.1 What is it?

The Apriori Algorithm finds frequent itemsets in transaction data. An itemset is frequent when it appears in at least a minimum share of all transactions. Apriori then turns those itemsets into rules of the form if a basket has bread then it also tends to have butter.

It was published by Rakesh Agrawal and Ramakrishnan Srikant of IBM Research at the VLDB conference in 1994. It is still the first algorithm taught for market basket analysis.

### 1.2 Why does it exist?

A shop with only 100 products has 2 to the power 100 possible itemsets which is far more than any computer can count. Apriori exists to search this huge space smartly. It only counts itemsets that still have a chance of being frequent and skips the rest without looking at them.

### 1.3 Why should you learn it?

Apriori introduces the vocabulary of this whole module: itemsets, support, confidence and rules. Its pruning idea also shows up in other places such as frequent sequence mining. Once you understand Apriori the next lessons on FP Growth and on the three rule metrics become easy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A kirana store owner notices that most customers who buy Maggi also pick up a packet of eggs or bread. Keeping these items close together saves customers time and sells more. Apriori finds such pairs and triples automatically from the store's billing data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A supermarket chain has a year of bills with thousands of products. It wants to know which combinations sell together to plan combo offers and shelf placement. Checking every combination by hand is impossible. Apriori lists only the combinations that pass a minimum frequency and turns them into rules ranked by strength.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Counting every possible combination grows exponentially with the number of products. Without a pruning rule even a small catalogue would make the search impossible. Apriori's pruning is what made association rule mining practical in the first place.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transaction | One basket or bill. A set of items bought together |
| Itemset | A set of one or more items such as {bread, butter} |
| k-itemset | An itemset with exactly k items |
| Support | The share of transactions that contain an itemset |
| Frequent itemset | An itemset whose support is at least the minimum support |
| Association rule | A rule A then B where A and B are disjoint itemsets |
| Confidence | Among baskets that contain A the share that also contain B |

### 3.2 Fundamental principles

Apriori rests on one property. Every subset of a frequent itemset must also be frequent. Put the other way round: if {butter, eggs} is rare then {bread, butter, eggs} must be rare too because every basket with all three also has butter and eggs. So Apriori never counts a k-itemset unless all of its (k minus 1) item subsets were frequent at the previous level.

Support and confidence are introduced here only as much as you need to run the algorithm. The next lessons look at Support and Confidence and Lift in detail.

![Scanning all transactions finding items that appear together often building larger frequent item combinations and turning those into useful rules](../images/apriori-algorithm/1785748525906-60567254.png)

*This step-by-step process is how Apriori builds up from simple item pairs to useful association rules.*

### 3.3 Important components

- Candidate generation which joins frequent (k minus 1) itemsets to form k-itemset candidates.
- Pruning which drops any candidate that has an infrequent subset.
- Support counting which scans the transactions to count the surviving candidates.
- Rule generation which splits each frequent itemset into an if part and a then part and keeps rules above a minimum confidence.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scan the data and count every single item. Keep items with support at or above the minimum.
> - Join the frequent items into pairs to make candidates.
> - Prune any candidate that has a subset which was not frequent.
> - Scan the data again to count the remaining candidates and keep the frequent ones.
> - Repeat for triples and larger sets until no new frequent itemset appears.
> - Turn each frequent itemset into rules and keep rules that pass the minimum confidence.

### 4.2 Internal processing

![If a small item combo is rare any larger combo containing it must also be rare so it gets skipped entirely](../images/apriori-algorithm/1785748527321-84712864.png)

*This pruning shortcut is what makes Apriori practical avoiding an otherwise overwhelming number of combinations to check.*

Apriori makes one full pass over the data for each itemset size. If the longest frequent itemset has 5 items it reads the data about 5 times. With a low minimum support the number of candidates at level 2 can also explode. 10,000 frequent single items give about 50 million candidate pairs. These two costs are why the faster FP Growth method was created.

### 4.3 Data flow

Raw bills become a one hot table with one column per item and True or False in each cell. Apriori reads that table level by level and returns frequent itemsets with their support. A rule step reads the itemsets and returns rules with support and confidence and other scores.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the classic foundational association rule algorithm. The next lesson covers FP-Growth a faster more modern alternative.

![This lesson covering the classic foundational algorithm with the next lesson covering a faster modern alternative](../images/apriori-algorithm/1785748528675-700175245.png)

*Apriori established the foundational approach. The next lesson introduces a more efficient way to achieve the same goal.*

### 5.2 Component interaction

- Support and Confidence and Lift covered later in this module are the scores used to judge each rule that Apriori produces.
- FP Growth covered next finds the same frequent itemsets for the same minimum support but without candidate generation.
- Recommendation Systems Basics at the end of this module uses these rules for simple product suggestions.

### 5.3 Scalability considerations

Apriori is fine for thousands to a few hundred thousand transactions with a sensible minimum support. On very large data or with a very low minimum support the repeated scans and the candidate explosion make it slow and memory hungry. Use FP Growth or a distributed implementation in that case.

### 5.4 Where it fits in production

Teams usually run it as a scheduled batch job for example every night or every week on recent bills. The resulting rules are stored in a table and read by the website or the store planning team.

---

## 6. Examples

### 6.1 Beginner example

This small version written in plain Python shows the level by level search and the pruning step. A minimum count of 2 means an itemset must appear in at least 2 of the 6 baskets.

```python
from itertools import combinations

baskets = [
    {"bread", "butter", "milk"},
    {"bread", "butter"},
    {"bread", "milk", "eggs"},
    {"milk", "eggs"},
    {"bread", "butter", "eggs"},
    {"bread", "milk"},
]
min_count = 2

def count(itemset):
    return sum(1 for basket in baskets if itemset <= basket)

items = sorted({item for basket in baskets for item in basket})
level = [frozenset([item]) for item in items if count(frozenset([item])) >= min_count]
k = 1
while level:
    print(f"Frequent {k}-itemsets:", [(sorted(s), count(s)) for s in level])
    candidates = sorted({a | b for a in level for b in level if len(a | b) == k + 1}, key=sorted)
    kept, skipped = [], []
    for c in candidates:
        if all(frozenset(sub) in level for sub in combinations(c, k)):
            kept.append(c)
        else:
            skipped.append(sorted(c))
    if skipped:
        print("Pruned without counting:", skipped)
    print("Counted:", [(sorted(c), count(c)) for c in kept])
    level = [c for c in kept if count(c) >= min_count]
    k += 1
print(f"No frequent {k}-itemsets. Apriori stops.")

# Output:
# Frequent 1-itemsets: [(['bread'], 5), (['butter'], 3), (['eggs'], 3), (['milk'], 4)]
# Counted: [(['bread', 'butter'], 3), (['bread', 'eggs'], 2), (['bread', 'milk'], 3), (['butter', 'eggs'], 1), (['butter', 'milk'], 1), (['eggs', 'milk'], 2)]
# Frequent 2-itemsets: [(['bread', 'butter'], 3), (['bread', 'eggs'], 2), (['bread', 'milk'], 3), (['eggs', 'milk'], 2)]
# Pruned without counting: [['bread', 'butter', 'eggs'], ['bread', 'butter', 'milk']]
# Counted: [(['bread', 'eggs', 'milk'], 1)]
# No frequent 3-itemsets. Apriori stops.
```

At level 3 Apriori never counts {bread, butter, eggs} or {bread, butter, milk}. Each of them has a subset that was rare at level 2 so Apriori knows they cannot be frequent. Only {bread, eggs, milk} is counted and it appears in just one basket so the search stops.

### 6.2 Intermediate example

Real data arrives as lists of items per bill. mlxtend's TransactionEncoder turns those lists into the one hot True or False table that apriori expects. The loop shows how much the minimum support changes the output.

```python
import pandas as pd
from mlxtend.frequent_patterns import apriori, association_rules
from mlxtend.preprocessing import TransactionEncoder

baskets = [
    ["bread", "butter", "milk"],
    ["bread", "butter"],
    ["bread", "milk", "eggs"],
    ["milk", "eggs"],
    ["bread", "butter", "eggs"],
    ["bread", "milk"],
]

encoder = TransactionEncoder()
onehot = pd.DataFrame(encoder.fit(baskets).transform(baskets), columns=encoder.columns_)

for min_support in [0.5, 0.3, 0.1]:
    itemsets = apriori(onehot, min_support=min_support, use_colnames=True)
    rules = association_rules(itemsets, num_itemsets=len(onehot),
                              metric="confidence", min_threshold=0.5)
    print(f"min_support={min_support}: {len(itemsets)} itemsets, {len(rules)} rules")

# Output:
# min_support=0.5: 6 itemsets, 4 rules
# min_support=0.3: 8 itemsets, 7 rules
# min_support=0.1: 13 itemsets, 12 rules
```

Lowering the minimum support from 0.5 to 0.1 more than doubles the itemsets and triples the rules even on six baskets. On real data with thousands of products the growth is far steeper so start high and lower it slowly.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Retail market basket analysis is the classic use. The results feed decisions on shelf placement and combo packs and the products to show next to each other in an online cart. In practice the rule list is reviewed by category managers because a statistically strong rule is not always a useful one.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example with mlxtend. The table uses True and False values because mlxtend warns that integer 0 and 1 tables are slower and may stop being supported.

```python
import pandas as pd
from mlxtend.frequent_patterns import apriori, association_rules

transactions = pd.DataFrame({
    "bread": [True, True, False, True, True],
    "butter": [True, True, False, True, False],
    "milk": [False, True, True, True, True]
})

frequent_itemsets = apriori(transactions, min_support=0.4, use_colnames=True)
rules = association_rules(
    frequent_itemsets,
    num_itemsets=len(transactions),
    metric="confidence",
    min_threshold=0.6,
)

rules["if"] = rules["antecedents"].apply(lambda s: ", ".join(sorted(s)))
rules["then"] = rules["consequents"].apply(lambda s: ", ".join(sorted(s)))
table = rules[["if", "then", "support", "confidence"]].sort_values(["if", "then"])
print(table.round(3).to_string(index=False))

# Output:
#            if        then  support  confidence
#         bread      butter      0.6       0.750
#         bread        milk      0.6       0.750
# bread, butter        milk      0.4       0.667
#   bread, milk      butter      0.4       0.667
#        butter       bread      0.6       1.000
#        butter bread, milk      0.4       0.667
#        butter        milk      0.4       0.667
#  butter, milk       bread      0.4       1.000
#          milk       bread      0.6       0.750
```

### 7.2 Code explanation

- apriori returns every itemset with support of at least 0.4 which means it appears in at least 2 of the 5 baskets.
- association_rules splits each frequent itemset into an if part and a then part and keeps rules with confidence of at least 0.6.
- num_itemsets is the number of transactions. mlxtend 0.23.2 and 0.23.3 require it and later releases accept it so passing it keeps the code working on all of them.
- The antecedents and consequents columns hold frozensets. Joining them as sorted strings gives stable readable output because set print order can change between runs.
- butter then bread has confidence 1.0 because every basket with butter also has bread.

### 7.3 Best coding practices

- Use a boolean one hot table built with TransactionEncoder or pandas get_dummies.
- Start with a high min_support and lower it step by step while watching the itemset count.
- Set max_len to limit itemset size when you only need pairs or triples.
- Sort the final rules by lift or confidence and review the top ones by hand.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- mlxtend provides apriori and fpgrowth and association_rules and TransactionEncoder.
- pandas prepares the one hot transaction table.
- Apache Spark MLlib provides a distributed FPGrowth for data too large for one machine.

### 8.2 Frameworks

For data that fits on one machine mlxtend with pandas is enough. For billions of rows teams use Spark MLlib which implements FP Growth and not Apriori because FP Growth parallelises better.

### 8.3 Tools

A simple scatter plot of rules with support on one axis and confidence on the other and lift as colour helps stakeholders see which rules are both common and strong.

### 8.4 When to use each

Use Apriori for learning and for small or medium data where its simple level by level output is easy to explain. Use FP Growth for large data. Both return the same itemsets. The next lesson covers FP Growth.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple to understand and explain with a clear level by level search.
- The pruning property safely skips huge parts of the search space.
- Returns the exact set of frequent itemsets for a given minimum support with no approximation.

### 9.2 Drawbacks

- Reads the full dataset once per level.
- Can generate a huge number of candidates when the minimum support is low.
- Works only on yes or no item presence and ignores quantity and price.

### 9.3 Trade-offs

Apriori is easy to follow and exact. It pays for that with repeated scans and candidate explosion which FP Growth avoids.

### 9.4 Common mistakes

- Setting min_support very low and getting millions of itemsets and rules or running out of memory.
- Passing integer counts like 2 bottles instead of True or False presence.
- Treating every rule as a cause. A rule only says items appear together and not that one causes the other.

---

## 10. Best Practices

### 10.1 Industry standards

Pick min_support from business sense. For example an itemset must appear in at least 100 bills a month to matter. Then convert that count to a fraction of total bills.

### 10.2 Optimization techniques

Remove items that appear in nearly every basket such as carry bags before mining because they add noise. Use max_len to cap itemset size and switch to fpgrowth when runs become slow.

### 10.3 Performance recommendations

Keep the one hot table boolean and drop very rare items first. Use low_memory=True in mlxtend's apriori when memory is tight at the cost of speed.

---

## 11. Real Company Usage

### 11.1 IBM Research

Agrawal and Imielinski and Swami introduced association rule mining at SIGMOD 1993 at IBM Almaden. Agrawal and Srikant published Apriori at VLDB 1994.

### 11.2 Retail analytics

Retailers use market basket analysis for shelf placement and combo offers. The famous beer and diapers story is widely retold but is mostly folklore so do not quote it as a real result.

### 11.3 Amazon recommendations

Amazon's published recommendation method is item to item collaborative filtering described by Linden and Smith and York in 2003. It is related in spirit to co-occurrence rules but it is not Apriori.

### 11.4 Open source tooling

mlxtend in Python and the arules package in R are the common tools for Apriori on a single machine.

### 11.5 Production architecture

A typical setup is a nightly batch job that reads recent bills and mines rules and writes the top rules to a table for the website or the planning team.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Mine rules from a public grocery basket dataset such as the Groceries data that ships with the R arules package or any export of your own bills.

### 12.2 Step-by-step implementation

1. Load the bills as a list of item lists.
2. Convert them to a boolean one hot table with TransactionEncoder.
3. Run apriori with min_support of 0.01 and check the itemset count.
4. Generate rules with association_rules and sort them by lift.
5. Write down three rules a store manager could act on and three that look useless.

### 12.3 Production-ready approach

Run the mining as a scheduled job. Store each run's thresholds and rule list with a date so changes can be compared over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The usual bugs are a MemoryError from a very low min_support and a DeprecationWarning from passing an integer table instead of a boolean one.

### 13.2 Debugging techniques

If you get too many rules raise min_support or set max_len. If you get none lower min_support or check that the one hot table really has True values in it.

### 13.3 Monitoring

Track the number of frequent itemsets and the top rules per run. Festive seasons like Diwali can change buying patterns sharply so compare like with like.

### 13.4 Logging

Log min_support and min_threshold and the number of transactions and the counts of itemsets and rules for each run.

### 13.5 Security

Bills can reveal sensitive facts about people such as medicines bought. Mine on anonymised data and never expose rules that point to small groups of identifiable customers.

### 13.6 Cost optimization

A sensible min_support and max_len keep the run small. For very large data FP Growth on Spark is usually cheaper than Apriori.

---

## 14. Summary

### 14.1 Key takeaways

- Apriori finds frequent itemsets level by level and turns them into if then rules.
- Its pruning rule says every subset of a frequent itemset must be frequent.
- It reads the data once per level and can create many candidates.

### 14.2 Important points to remember

- Feed mlxtend a boolean one hot table.
- Start with a high minimum support and lower it slowly.
- Rules show co-occurrence and not cause.

### 14.3 Quick revision

The Apriori Algorithm finds frequent itemsets with level by level search and subset pruning and then builds rules from them. The next lesson covers FP Growth which finds the same itemsets faster.

