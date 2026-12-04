# Support

*AI Engineer › Machine Learning Fundamentals › Association Rule Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/support

The previous lesson covered FP-Growth which finds frequent itemsets without generating candidates. Both Apriori and FP-Growth asked you for a min_support value. This lesson looks closely at Support itself: what the number means and how to calculate it by hand and how to pick a sensible threshold.

![An itemset appearing in 30 of 100 transactions giving a support value of 0.30](../images/support/1785842090219-925262995.png)

*This is exactly what support measures: how often an itemset actually appears across all transactions.*

---

## 1. Introduction

### 1.1 What is it?

Support is the share of all transactions that contain a given itemset. If 40 out of 100 bills contain both bread and butter then the support of {bread, butter} is 40 / 100 = 0.4 or 40 percent.

Written as a formula: support(X) = (number of transactions that contain every item of X) / (total number of transactions). The same idea can be stated as a raw count called the support count. Libraries such as mlxtend use the fraction while some textbooks and tools use the count.

### 1.2 Why does it exist?

Apriori and FP-Growth need one rule to decide which itemsets are worth keeping. Support is that rule. Any itemset whose support is below min_support is dropped together with everything built on top of it. Without this filter a shop with 2,000 products would have about two million possible pairs and far more triples to look at.

### 1.3 Why should you learn it?

Every association rule you will meet in this module starts with a support value. Confidence and Lift in the next two lessons are built from support values. If you understand support well the other two metrics become simple ratios of numbers you already know how to get.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A kirana store in Pune keeps 1,000 bills from last week. The owner counts 200 bills that contain both bread and butter. The support of {bread, butter} is 200 / 1,000 = 0.2. That one number can now be compared with any other pair in the shop such as {tea, sugar} or {Maggi, eggs}.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to launch a bread and butter combo offer. Before printing posters they ask how many customers already buy the two together. Support answers this directly. A pair bought by 0.5 percent of customers is rarely worth a shelf campaign while a pair in 20 percent of bills is.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Raw counts cannot be compared across stores or weeks because the number of bills differs. Support turns counts into fractions so a 0.2 in a small store and a 0.2 in a big store mean the same thing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Itemset | A set of one or more items such as {bread} or {bread, butter} |
| Support | The fraction of transactions that contain every item in the itemset |
| Support count | The raw number of transactions that contain the itemset |
| Minimum support threshold | The cutoff below which an itemset is not treated as frequent |
| Frequent itemset | An itemset whose support is at or above the threshold |

### 3.2 Fundamental principles

Support is calculated by counting how many transactions contain every item of the itemset and dividing by the total number of transactions. A bill with bread and butter and milk still counts for {bread, butter} because it contains both items. A bill with only bread does not.

Support has one property that makes Apriori work. Adding an item to an itemset can never raise its support. Every bill that contains {bread, butter, milk} also contains {bread, butter} so support({bread, butter, milk}) is at most support({bread, butter}). This is called the downward closure or anti-monotone property. It is why Apriori can skip all supersets of an itemset that already failed the threshold.

![Counting transactions containing the itemset dividing by the total number of transactions resulting in the support value](../images/support/1785748699778-759761663.png)

*This simple division is the entire formula behind the Support metric.*

### 3.3 Important components

- The itemset being measured such as {bread, butter}.
- The count of transactions that contain all of its items.
- The total number of transactions used as the denominator.
- The resulting support value which always lies between 0 and 1.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose the itemset to measure such as {bread, butter}.
> - Count the transactions that contain every item of that itemset.
> - Divide that count by the total number of transactions.
> - Compare the result with your min_support. Keep the itemset if it is equal or higher.

### 4.2 Internal processing

![High support meaning a very common pattern and low support meaning a rare possibly noise pattern together used for filtering which rules to keep](../images/support/1785748701292-885013575.png)

*This filtering role is exactly why Support serves as the core threshold parameter in both Apriori and FP-Growth.*

### 4.3 Data flow

Transaction data is turned into a table with one row per bill and one True or False column per item. Support of an itemset is then the mean of a column (for one item) or the mean of the AND of several columns (for many items). The result decides whether the itemset moves to the next stage of rule mining.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson measures how often an itemset appears overall. The next lesson covers Confidence which measures how often a rule such as bread → butter holds when its first part is present.

![This lesson covering how often an itemset appears overall with the next lesson covering how reliable a specific rule is](../images/support/1785748702705-316004448.png)

*Support measures overall frequency. The next lesson introduces a metric measuring something more specific: rule reliability.*

### 5.2 Component interaction

- Support is the min_support parameter of both the Apriori Algorithm and FP-Growth covered earlier in this module.
- Confidence in the next lesson is a ratio of two support values: support(A and B) divided by support(A).
- Lift in the lesson after that also divides support values so all three metrics come from the same counts.

### 5.3 Scalability considerations

Computing the support of one itemset is a single pass over the data. The real cost lies in the number of itemsets. With n items there are 2^n possible itemsets so the min_support threshold is what keeps the search small. Halving min_support can multiply the number of frequent itemsets many times over on real retail data.

### 5.4 Where it fits in production

In production support is the first filter. Rules built on itemsets with very low support are based on a handful of bills and are usually noise. Teams often express the threshold as a minimum count such as at least 50 bills and then divide by the number of bills to get min_support.

---

## 6. Examples

### 6.1 Beginner example

Count the support of {bread, butter} in a small list of 10 bills using plain Python sets.

```python
baskets = [
    {"bread", "butter", "milk"},
    {"bread", "butter"},
    {"bread", "milk", "tea"},
    {"milk", "tea", "sugar"},
    {"bread", "butter", "eggs"},
    {"bread", "milk"},
    {"milk", "tea"},
    {"bread", "butter", "milk", "eggs"},
    {"tea", "sugar"},
    {"milk", "eggs"},
]

itemset = {"bread", "butter"}
count = sum(1 for basket in baskets if itemset <= basket)
support = count / len(baskets)

print("Bills with bread and butter:", count)
print("Total bills:", len(baskets))
print("Support:", support)
```

Output:

```text
Bills with bread and butter: 4
Total bills: 10
Support: 0.4
```

The check itemset <= basket asks whether every item of the itemset is inside the basket. Four of the ten bills pass so the support is 0.4.

### 6.2 Intermediate example

Rank every pair of items by support to find the most common combinations. The last two lines show downward closure in action.

```python
from itertools import combinations

baskets = [
    {"bread", "butter", "milk"},
    {"bread", "butter"},
    {"bread", "milk", "tea"},
    {"milk", "tea", "sugar"},
    {"bread", "butter", "eggs"},
    {"bread", "milk"},
    {"milk", "tea"},
    {"bread", "butter", "milk", "eggs"},
    {"tea", "sugar"},
    {"milk", "eggs"},
]

def support(itemset):
    return sum(1 for basket in baskets if itemset <= basket) / len(baskets)

items = sorted(set().union(*baskets))
pairs = [frozenset(p) for p in combinations(items, 2)]
ranked = sorted(pairs, key=lambda p: (-support(p), sorted(p)))

for pair in ranked:
    s = support(pair)
    if s > 0:
        print(f"{' + '.join(sorted(pair)):<14} support = {s:.1f}")

print("Support of bread alone:", support({"bread"}))
print("Support of bread + butter + milk:", support({"bread", "butter", "milk"}))
```

Output:

```text
bread + butter support = 0.4
bread + milk   support = 0.4
milk + tea     support = 0.3
bread + eggs   support = 0.2
butter + eggs  support = 0.2
butter + milk  support = 0.2
eggs + milk    support = 0.2
sugar + tea    support = 0.2
bread + tea    support = 0.1
milk + sugar   support = 0.1
Support of bread alone: 0.6
Support of bread + butter + milk: 0.2
```

Bread alone has support 0.6. Adding butter drops it to 0.4 and adding milk as well drops it to 0.2. Support can only stay the same or fall as an itemset grows.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A supermarket chain with 50,000 bills a day might set min_support at 0.001 which means at least 50 bills. That is low enough to catch regional favourites like poha with sev but high enough to ignore a pair bought together twice by chance.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that encodes bills with mlxtend's TransactionEncoder and checks a manual support value against the support column that apriori reports.

```python
import pandas as pd
from mlxtend.frequent_patterns import apriori
from mlxtend.preprocessing import TransactionEncoder

baskets = [
    ["bread", "butter", "milk"],
    ["bread", "butter"],
    ["bread", "milk", "tea"],
    ["milk", "tea", "sugar"],
    ["bread", "butter", "eggs"],
    ["bread", "milk"],
    ["milk", "tea"],
    ["bread", "butter", "milk", "eggs"],
    ["tea", "sugar"],
    ["milk", "eggs"],
]

encoder = TransactionEncoder()
onehot = pd.DataFrame(encoder.fit(baskets).transform(baskets), columns=encoder.columns_)

manual_support = (onehot["bread"] & onehot["butter"]).mean()
print("Manual support of bread + butter:", manual_support)

itemsets = apriori(onehot, min_support=0.3, use_colnames=True)
itemsets["itemset"] = itemsets["itemsets"].apply(lambda s: " + ".join(sorted(s)))
table = itemsets.sort_values(["support", "itemset"], ascending=[False, True])
print(table[["itemset", "support"]].to_string(index=False))
```

Output:

```text
Manual support of bread + butter: 0.4
       itemset  support
          milk      0.7
         bread      0.6
bread + butter      0.4
  bread + milk      0.4
        butter      0.4
           tea      0.4
          eggs      0.3
    milk + tea      0.3
```

### 7.2 Code explanation

- TransactionEncoder turns lists of items into a True or False table with one column per item.
- onehot["bread"] & onehot["butter"] marks bills with both items and .mean() turns that into a fraction which is exactly support.
- apriori with min_support=0.3 keeps only itemsets in at least 3 of the 10 bills. Its support column matches the manual value of 0.4.
- Using boolean columns avoids the DeprecationWarning that mlxtend raises for 0 and 1 integer tables.

### 7.3 Best coding practices

- Check one or two support values by hand before trusting a library run on millions of rows.
- Think of min_support as a minimum number of transactions and convert it to a fraction for the library.
- Count each item once per bill. Three packets of bread in one bill still count as one bill that contains bread.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- mlxtend: apriori and fpgrowth return a support column for every frequent itemset.
- pandas: a boolean table makes manual support checks a one line .mean().
- Spark MLlib: FPGrowth takes a minSupport parameter for data that does not fit on one machine.
- R arules: apriori takes support inside its parameter list.

### 8.2 Frameworks

Every association rule tool uses the same definition of support. The only difference to watch is whether the tool expects a fraction such as 0.01 or a count such as 100.

### 8.3 Tools

Business dashboards usually show support as a percentage of bills next to the raw count. Showing both helps readers see that 0.5 percent of a million bills is still 5,000 bills.

### 8.4 When to use each

Use support to decide which itemsets are common enough to study. Use the next lesson's Confidence to judge whether a rule built from them is reliable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple to compute and easy to explain to non technical teams.
- Its downward closure property lets Apriori prune huge parts of the search space.
- It is the shared building block of Confidence and Lift.

### 9.2 Drawbacks

- High support says nothing about direction. It cannot tell you whether bread leads to butter or butter leads to bread.
- Items that are common on their own such as milk produce high support pairs with almost everything.
- A high threshold can hide rare but valuable pairs such as a premium phone with an extended warranty.

### 9.3 Trade-offs

A high min_support gives fewer and more trustworthy itemsets but misses rare patterns. A low min_support finds more patterns but runs slower and returns more noise. Most teams start high and lower the threshold until the number of itemsets becomes useful.

### 9.4 Common mistakes

- Relying on support alone without also checking confidence and lift.
- Setting one global threshold for a catalogue that mixes daily items like milk with rare items like televisions.
- Counting the same item twice when a bill has two rows for it.

---

## 10. Best Practices

### 10.1 Industry standards

Report support together with confidence and lift for every rule and state whether support is a fraction or a count.

### 10.2 Optimization techniques

If rare but valuable items matter run rule mining separately for each category or price band so that each one gets its own sensible threshold.

### 10.3 Performance recommendations

Remove items that appear in almost every bill such as carry bags before mining. They add many itemsets with high support and no useful meaning.

---

## 11. Real Company Usage

### 11.1 IBM Research

Support was defined in the paper that introduced association rule mining by Agrawal and Imielinski and Swami at SIGMOD 1993 at IBM Almaden. Apriori followed in 1994 and used support as its pruning rule.

### 11.2 Retail analytics

Grocery and pharmacy chains run market basket analysis on bill data. Support decides which product pairs are common enough to consider for shelf placement or combo offers.

### 11.3 Open source tooling

mlxtend in Python and arules in R both expose support directly. Apache Spark MLlib FPGrowth uses minSupport for large data sets spread over many machines.

### 11.4 Production architecture

A typical setup is a nightly batch job that reads the last few weeks of bills and computes frequent itemsets with a fixed min_support and writes them to a table that dashboards and later rule mining read from.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate support values for itemsets in a real bill or order dataset such as a public online retail dataset or your own sample of bills.

### 12.2 Step-by-step implementation

1. Load the transactions and group rows into one list of items per bill.
2. Encode the lists with TransactionEncoder into a boolean table.
3. Calculate support by hand for three itemsets and confirm them with apriori.
4. Run apriori at min_support values of 0.05 and 0.02 and 0.01 and note how many itemsets each returns.
5. Rank the pairs by support and write a short note on which ones look useful and which are just common items.

### 12.3 Production-ready approach

A production ready approach stores the chosen threshold both as a fraction and as a bill count along with the date range of the data so that results from different weeks can be compared fairly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is counting rows instead of bills. If the raw data has one row per item then grouping by bill ID must happen before support is computed or a bill with two packets of bread will count twice.

### 13.2 Debugging techniques

If support values look wrong pick one itemset and count it by hand on the first 20 bills. Then check that the denominator is the number of bills and not the number of rows.

### 13.3 Monitoring

Track the support of your top itemsets week by week. Festival seasons such as Diwali shift buying patterns and a sudden drop can also mean a product went out of stock.

### 13.4 Logging

Log the date range and the number of bills and the threshold used for every run so that any support value can be traced back to its data.

### 13.5 Security

Bills can reveal sensitive facts such as medicines or baby products. Mine on anonymised customer IDs and avoid reporting itemsets with very small counts that could point to a single person.

### 13.6 Cost optimization

Support itself is cheap. The cost comes from low thresholds which create huge numbers of itemsets so raise min_support or use max_len before adding more machines.

---

## 14. Summary

### 14.1 Key takeaways

- Support is the fraction of transactions that contain every item of an itemset.
- It is the min_support threshold used by Apriori and FP-Growth.
- Adding items to an itemset can never increase its support.
- It does not tell you whether a rule is reliable.

### 14.2 Important points to remember

- Count bills and not rows.
- Convert min_support to a bill count to judge whether it makes sense.
- Pair support with confidence and lift before acting on a pattern.

### 14.3 Quick revision

Support is the share of transactions that contain an itemset. It is the frequency filter of association rule mining and the building block for the other metrics. The next lesson covers Confidence which measures how reliable a rule such as bread → butter actually is.

