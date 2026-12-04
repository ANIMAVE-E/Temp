# Lift

*AI Engineer › Machine Learning Fundamentals › Association Rule Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/lift

The previous lesson covered Confidence which measures how often a rule holds but ignores how common the consequent already is. This lesson covers Lift which corrects for exactly that.

![How likely item B is with item A compared against an independent baseline](../images/lift/1785842093484-729088523.png)

*This is exactly what lift measures: whether two items appear together more than random chance would suggest.*

---

## 1. Introduction

### 1.1 What is it?

Lift tells you how many times more likely the consequent is when the antecedent is present compared with how likely it is in general. A lift of 1.67 for bread → butter means bread buyers take butter 1.67 times as often as the average customer does.

As a formula: lift(A → B) = confidence(A → B) / support(B) = support(A and B) / (support(A) × support(B)). The second form shows that lift compares how often A and B really appear together with how often they would appear together if they were independent.

### 1.2 Why does it exist?

A rule can have high confidence only because its consequent is common. In a shop where 70 percent of bills contain milk almost any rule ending in milk will show confidence near 0.7 even if the antecedent has nothing to do with milk. Lift divides out that baseline.

### 1.3 Why should you learn it?

Lift is the quickest way to separate real associations from coincidences caused by popular items. It is also symmetric which makes it a good number for ranking item pairs before you decide which direction to act on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Almost every customer at a dairy counter buys milk. A rule saying "people who buy bread also buy milk" sounds useful but if bread buyers take milk no more often than everyone else the rule tells the owner nothing new. Lift would come out close to 1 and reveal this.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team finds tea → milk with confidence 0.75 and plans a combo. Lift shows the value is only 1.07 because 70 percent of all bills have milk anyway. The combo would mostly give a discount to people who were already going to buy milk.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Lift teams could easily mistake a high confidence rule built on a popular item for a real insight and spend money promoting it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Lift | confidence(A → B) / support(B) which is how much A raises the chance of B |
| Lift above 1 | A and B appear together more often than independence would predict |
| Lift equal to 1 | A and B appear together exactly as often as chance would predict |
| Lift below 1 | A and B appear together less often than chance which is a negative association |
| Baseline rate | support(B) which is how common the consequent is on its own |

### 3.2 Fundamental principles

Lift divides a rule's confidence by the support of its consequent. If B appears in 40 percent of all bills but in 67 percent of bills that contain A then lift = 0.67 / 0.4 ≈ 1.67.

Because lift = support(A and B) / (support(A) × support(B)) the formula does not change if you swap A and B. So lift(bread → butter) always equals lift(butter → bread) even though their confidence values differ. Lift tells you how strongly two sides are linked and confidence tells you which direction is more reliable.

![Rule confidence divided by how common the consequent is on its own resulting in the lift value](../images/lift/1785748869025-673994956.png)

*This single division is exactly what makes Lift such a powerful complement to Confidence.*

### 3.3 Important components

- The rule's confidence from the previous lesson.
- The support of the consequent which is its baseline rate.
- The lift value itself which ranges from 0 upward with 1 meaning no association.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the confidence of a candidate rule.
> - Calculate the support of the consequent on its own.
> - Divide confidence by that support to get lift.
> - Read the result: above 1 is a positive link and close to 1 is no link and below 1 is a negative link.
> - Check the support of the rule before trusting a large lift.

### 4.2 Internal processing

![Lift above one meaning a genuine positive relationship lift around one meaning no real relationship and lift below one meaning a negative relationship](../images/lift/1785748870590-687200508.png)

*This straightforward interpretation scale is exactly what makes Lift so practically useful for judging rule quality.*

### 4.3 Data flow

Lift uses only support values that were already computed while mining frequent itemsets. association_rules computes it for every rule alongside support and confidence so no extra pass over the data is needed.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module has covered Apriori and FP-Growth for finding frequent itemsets and Support and Confidence and Lift for scoring rules. The next lesson applies these ideas to building simple recommendation systems.

![This module covering discovering hidden item relationships with the next lesson covering applying these ideas to recommendations directly](../images/lift/1785748872028-947643035.png)

*Having covered the full toolkit for discovering and evaluating rules the final lesson connects everything to real recommendation systems.*

### 5.2 Component interaction

- Lift is built from the support values and confidence covered in the previous two lessons.
- Support and Confidence and Lift together form the standard toolkit for judging an association rule.
- Recommendation Systems Basics in the next lesson uses this toolkit to suggest items to users.

### 5.3 Scalability considerations

Lift adds almost no cost because it reuses support values. The expensive part is still mining frequent itemsets and generating rules.

### 5.4 Where it fits in production

Production systems usually keep rules that pass a minimum support and a minimum confidence and have lift clearly above 1 such as 1.2 or more. The support filter matters because lift is unstable when it rests on a few transactions.

---

## 6. Examples

### 6.1 Beginner example

Calculate the lift of bread → butter on 10 bills step by step.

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

def support(itemset):
    return sum(1 for basket in baskets if itemset <= basket) / len(baskets)

confidence = support({"bread", "butter"}) / support({"bread"})
lift = confidence / support({"butter"})

print("Confidence(bread -> butter):", round(confidence, 3))
print("Support(butter):", support({"butter"}))
print("Lift(bread -> butter):", round(lift, 3))
```

Output:

```text
Confidence(bread -> butter): 0.667
Support(butter): 0.4
Lift(bread -> butter): 1.667
```

Butter appears in 40 percent of all bills but in 67 percent of bread bills. Bread raises the chance of butter by a factor of about 1.67 so this is a real positive association.

### 6.2 Intermediate example

Compare confidence and lift for three rules and confirm that lift is the same in both directions.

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

def support(itemset):
    return sum(1 for basket in baskets if itemset <= basket) / len(baskets)

def report(a, b):
    conf = support({a, b}) / support({a})
    lift = conf / support({b})
    reverse_lift = (support({a, b}) / support({b})) / support({a})
    print(f"{a} -> {b}: confidence {conf:.2f}  lift {lift:.2f}  reverse lift {reverse_lift:.2f}")

report("bread", "milk")
report("bread", "butter")
report("sugar", "tea")
```

Output:

```text
bread -> milk: confidence 0.67  lift 0.95  reverse lift 0.95
bread -> butter: confidence 0.67  lift 1.67  reverse lift 1.67
sugar -> tea: confidence 1.00  lift 2.50  reverse lift 2.50
```

Bread → milk and bread → butter have the same confidence of 0.67. Yet bread → milk has lift 0.95 because 70 percent of all bills contain milk anyway. Bread buyers are in fact slightly less likely than average to take milk. Sugar → tea has the highest lift of 2.50 but it rests on only 2 of the 10 bills so it needs more data before anyone acts on it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A promotions team might shortlist only rules with support of at least 0.01 and confidence of at least 0.5 and lift of at least 1.2. Rules with lift below 1 are also useful in their own way. They show pairs that compete such as two brands of the same product.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that generates all pair rules with mlxtend and ranks them by lift.

```python
import pandas as pd
from mlxtend.frequent_patterns import apriori, association_rules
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

itemsets = apriori(onehot, min_support=0.2, use_colnames=True, max_len=2)
rules = association_rules(itemsets, num_itemsets=len(onehot),
                          metric="confidence", min_threshold=0.6)

rules["if"] = rules["antecedents"].apply(lambda s: ", ".join(sorted(s)))
rules["then"] = rules["consequents"].apply(lambda s: ", ".join(sorted(s)))
table = rules[["if", "then", "support", "confidence", "lift"]].sort_values(
    ["lift", "if"], ascending=[False, True])
print(table.round(3).to_string(index=False))

useful = table[table["lift"] > 1.2]
print("Rules worth a closer look:", len(useful), "of", len(table))
```

Output:

```text
    if   then  support  confidence  lift
 sugar    tea      0.2       1.000 2.500
butter  bread      0.4       1.000 1.667
 bread butter      0.4       0.667 1.667
  eggs butter      0.2       0.667 1.667
  eggs  bread      0.2       0.667 1.111
   tea   milk      0.3       0.750 1.071
 bread   milk      0.4       0.667 0.952
  eggs   milk      0.2       0.667 0.952
Rules worth a closer look: 4 of 8
```

### 7.2 Code explanation

- max_len=2 limits itemsets to pairs so every rule has one item on each side and the table stays readable.
- association_rules returns support and confidence and lift for every rule that passes the confidence filter.
- bread → milk and eggs → milk pass the 0.6 confidence filter but have lift below 1 so they are dropped by the lift check.
- Four of the eight rules have lift above 1.2 and deserve a closer look.

### 7.3 Best coding practices

- Filter on support first and then on lift so that high lift rules from tiny counts do not reach the top.
- Treat lift near 1 as no association and lift below 1 as a negative one.
- Pass num_itemsets to association_rules for compatibility across mlxtend versions.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- mlxtend: association_rules reports lift along with leverage and conviction and other metrics.
- pandas: a boolean table makes manual lift checks a few lines of code.
- Spark MLlib: FPGrowth association rules include a lift column.
- R arules: interestMeasure computes lift and many related measures.

### 8.2 Frameworks

Every association rule tool uses the same lift formula. Related measures you will see next to it are leverage which is support(A and B) − support(A) × support(B) and conviction which also looks at how often the rule fails.

### 8.3 Tools

Dashboards usually show support and confidence and lift in one table. A good habit is to colour or sort by lift while hiding rules below a support floor.

### 8.4 When to use each

Use lift as the check that a rule beats chance. The next lesson covers Recommendation Systems Basics where this toolkit is used to suggest items.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Corrects for consequents that are common on their own.
- Has a clear reference point: 1 means no association.
- Is symmetric so it measures the strength of a link regardless of direction.

### 9.2 Drawbacks

- Very unstable for rare items. Two bills out of ten can give a large lift by luck.
- Says nothing about how common the pattern is so it must be read with support.
- Is not a test of statistical significance. A chi square or Fisher test is needed for that.

### 9.3 Trade-offs

Lift shows whether a link is stronger than chance but trades away any sense of how often it happens. That is why it is always read together with support and confidence.

### 9.4 Common mistakes

- Trusting a rule with high lift but very low support.
- Reading lift alone without support and confidence.
- Expecting lift to differ between A → B and B → A. It never does so use confidence to choose the direction.

---

## 10. Best Practices

### 10.1 Industry standards

Evaluate each candidate rule with support and confidence and lift together and never with one metric alone.

### 10.2 Optimization techniques

Set a support floor before ranking by lift. Without it the top of the list fills with rare items that happened to appear together once or twice.

### 10.3 Performance recommendations

Look at rules with lift below 1 as well. They can show substitute products that customers rarely buy together.

---

## 11. Real Company Usage

### 11.1 Research origin

Lift was popularised for market basket analysis by Brin and Motwani and Ullman and Tsur in their SIGMOD 1997 paper on dynamic itemset counting where it appears under the name interest.

### 11.2 Retail analytics

Retailers use lift to separate real product links from pairs that only look strong because one item is popular such as milk or bread.

### 11.3 Open source tooling

mlxtend and R arules and Spark MLlib all report lift for each rule so it is easy to add to any rule mining job.

### 11.4 Production architecture

A batch job mines rules and applies support and confidence and lift thresholds and stores the survivors for dashboards or simple recommendation widgets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate support and confidence and lift for rules in a real bill or order dataset and identify which rules are both common and genuinely linked.

### 12.2 Step-by-step implementation

1. Load the transactions and encode them into a boolean table.
2. Generate rules with apriori and association_rules.
3. Sort by lift and look at the support of the top rules.
4. Add a support floor and see how the top of the list changes.
5. Pick three rules worth acting on and one rule with lift below 1 and explain each.

### 12.3 Production-ready approach

A production ready approach applies all three thresholds and stores them with each run so that changes in the rule list can be traced to data and not to settings.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is ranking rules by lift without a support floor. The top results are then rare items that happened to share one or two bills.

### 13.2 Debugging techniques

If a rule looks too good to be true check its support count. If the count is tiny the lift is probably luck.

### 13.3 Monitoring

Track the lift of important rules over time. A rule that drifts toward 1 is losing its link and may no longer justify a combo or a placement.

### 13.4 Logging

Log support and confidence and lift and the support count for every reported rule along with the date range of the data.

### 13.5 Security

High lift rules can reveal sensitive links such as items that hint at health or family situations. Review rules in sensitive categories before they are used for targeting.

### 13.6 Cost optimization

Lift costs nothing extra to compute. Keep rule mining affordable with sensible min_support and max_len values.

---

## 14. Summary

### 14.1 Key takeaways

- Lift = confidence(A → B) / support(B) = support(A and B) / (support(A) × support(B)).
- Above 1 means a positive link and 1 means none and below 1 means a negative link.
- Lift is symmetric so A → B and B → A have the same lift.
- It must be read with support because rare items give unstable lift.

### 14.2 Important points to remember

- Set a support floor before ranking by lift.
- Use confidence to choose the direction and lift to judge the strength.
- Lift is not a significance test.

### 14.3 Quick revision

Lift compares how often items appear together with how often chance alone would put them together. It fixes the blind spot of confidence but needs a support floor. The next lesson covers Recommendation Systems Basics which puts this toolkit to work.

