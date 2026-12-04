# Confidence

*AI Engineer › Machine Learning Fundamentals › Association Rule Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/confidence

The previous lesson covered Support which measures how often an itemset appears across all transactions. This lesson covers Confidence which measures how reliable a directional rule such as "if bread then butter" actually is.

![When item A is present how often item B also appears giving the confidence of A leads to B](../images/confidence/1785842091726-530778232.png)

*This is exactly what confidence measures: how reliably one item's presence predicts another's.*

---

## 1. Introduction

### 1.1 What is it?

Confidence measures how often a rule holds among the transactions where its "if" part is already present. For the rule bread → butter it answers this question: of all bills that contain bread how many also contain butter?

As a formula: confidence(A → B) = support(A and B) / support(A). It is the conditional probability P(B | A) estimated from your transactions. If 60 bills have bread and 40 of them also have butter then confidence(bread → butter) = 40 / 60 ≈ 0.67.

### 1.2 Why does it exist?

Support tells you that bread and butter appear together in 40 percent of bills. It does not tell you what a shopkeeper actually wants to know: if a customer picks up bread how likely is it that they will also want butter? Confidence answers that directional question.

### 1.3 Why should you learn it?

Confidence is the number most often used to turn frequent itemsets into rules. mlxtend's association_rules uses it as its default metric. You will also use it to understand why the next lesson's Lift is needed.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A tea stall owner notices that out of 100 customers who order chai 80 also order a biscuit. The confidence of chai → biscuit is 80 / 100 = 0.8. That is a far more useful statement than "chai and biscuits are popular" because it tells him what to offer the next chai customer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An electronics shop wants to know whether to show a screen protector to every customer who buys a phone case. If confidence(phone case → screen protector) is 0.65 then roughly two out of three phone case buyers also took a protector. That is strong enough to justify a prompt at the billing counter.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Confidence teams would only know that two items appear together often. They would not know which item to use as the trigger or how often the suggestion would be right.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rule | A statement of the form A → B read as if A then B |
| Antecedent | The "if" part of a rule (A) |
| Consequent | The "then" part of a rule (B) |
| Confidence | support(A and B) / support(A) which is the share of A transactions that also contain B |
| min_threshold | The cutoff used by association_rules to keep only rules above a chosen confidence |

### 3.2 Fundamental principles

Confidence divides the support of the whole rule by the support of the antecedent alone. The denominator changes with direction. So confidence(bread → butter) and confidence(butter → bread) share the same numerator but can be very different numbers.

![Counting transactions with both bread and butter dividing by transactions containing bread alone resulting in the confidence value](../images/confidence/1785748785025-957004435.png)

*This conditional calculation is exactly how Confidence measures the specific reliability of a directional rule.*

### 3.3 Important components

- The antecedent which is the "if" condition of the rule.
- The consequent which is the "then" outcome of the rule.
- The joint support of both together which is the numerator.
- The support of the antecedent alone which is the denominator.
- The resulting confidence value which always lies between 0 and 1.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a candidate rule such as bread → butter.
> - Count the transactions that contain both bread and butter.
> - Count the transactions that contain bread.
> - Divide the first count by the second to get confidence.
> - Repeat for the reverse rule butter → bread since the answer can differ.

### 4.2 Internal processing

![Bread leading to butter giving one confidence value and butter leading to bread giving a different value since direction changes the result](../images/confidence/1785748786470-779703567.png)

*This directional sensitivity is an important detail to remember since a rule and its reverse can have very different confidence values.*

### 4.3 Data flow

Rule generation starts from frequent itemsets. For each frequent itemset every split into an antecedent and a consequent is a candidate rule. Its confidence is computed from support values that were already found during mining and rules below min_threshold are dropped.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson measures reliability but ignores how common the consequent already is. The next lesson covers Lift which compares confidence with that baseline.

![This lesson covering reliability without accounting for baseline rates with the next lesson covering a metric that does account for them](../images/confidence/1785748787856-601765950.png)

*Confidence has a subtle limitation the next lesson directly addresses related to how common an item already is regardless of the rule.*

### 5.2 Component interaction

- Confidence is a ratio of two support values from the previous lesson.
- Apriori and FP-Growth only find frequent itemsets. Rules and their confidence come from a separate step such as mlxtend's association_rules whose default metric is confidence with min_threshold=0.8.
- Lift in the next lesson divides confidence by the support of the consequent to fix a weakness of confidence.

### 5.3 Scalability considerations

Confidence needs no new pass over the data. Every subset of a frequent itemset is also frequent so its support is already known. The cost grows with the number of rules since an itemset of k items gives 2^k − 2 possible rules.

### 5.4 Where it fits in production

Production systems keep rules that pass both a minimum support and a minimum confidence. The confidence cutoff is often between 0.5 and 0.8 depending on how costly a wrong suggestion is.

---

## 6. Examples

### 6.1 Beginner example

Calculate the confidence of bread → butter on 10 bills by counting with plain Python sets.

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

def count(itemset):
    return sum(1 for basket in baskets if itemset <= basket)

both = count({"bread", "butter"})
bread = count({"bread"})

print("Bills with bread:", bread)
print("Bills with bread and butter:", both)
print("Confidence(bread -> butter):", round(both / bread, 3))
```

Output:

```text
Bills with bread: 6
Bills with bread and butter: 4
Confidence(bread -> butter): 0.667
```

Six bills contain bread and four of them also contain butter so the rule holds in two thirds of the cases where it applies.

### 6.2 Intermediate example

Compute confidence in both directions for a few pairs to see how much direction matters.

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

def confidence(antecedent, consequent):
    return support(antecedent | consequent) / support(antecedent)

pairs = [("bread", "butter"), ("bread", "milk"), ("tea", "sugar"), ("tea", "milk")]
for a, b in pairs:
    forward = confidence({a}, {b})
    backward = confidence({b}, {a})
    print(f"{a} -> {b}: {forward:.2f}   {b} -> {a}: {backward:.2f}")
```

Output:

```text
bread -> butter: 0.67   butter -> bread: 1.00
bread -> milk: 0.67   milk -> bread: 0.57
tea -> sugar: 0.50   sugar -> tea: 1.00
tea -> milk: 0.75   milk -> tea: 0.43
```

Every butter buyer took bread so butter → bread is 1.00 but only two thirds of bread buyers took butter. Sugar → tea is 1.00 while tea → sugar is only 0.50. Notice tea → milk at 0.75. It looks strong but 7 of the 10 bills have milk anyway. The next lesson shows how Lift catches exactly this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A retail promotions team might require confidence of at least 0.6 and support of at least 0.01 before a rule reaches the planning meeting. The exact numbers depend on the cost of a wrong suggestion. A free on screen suggestion can use a lower bar than a printed combo offer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that checks a manual confidence value and then generates every rule above a confidence of 0.6 with mlxtend.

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

both = (onehot["bread"] & onehot["butter"]).sum()
manual_confidence = both / onehot["bread"].sum()
print("Manual confidence bread -> butter:", round(manual_confidence, 3))

itemsets = apriori(onehot, min_support=0.2, use_colnames=True)
rules = association_rules(itemsets, num_itemsets=len(onehot),
                          metric="confidence", min_threshold=0.6)

rules["if"] = rules["antecedents"].apply(lambda s: ", ".join(sorted(s)))
rules["then"] = rules["consequents"].apply(lambda s: ", ".join(sorted(s)))
table = rules[["if", "then", "support", "confidence"]].sort_values(
    ["confidence", "if", "then"], ascending=[False, True, True])
print(table.round(3).to_string(index=False))
```

Output:

```text
Manual confidence bread -> butter: 0.667
          if          then  support  confidence
 bread, eggs        butter      0.2       1.000
      butter         bread      0.4       1.000
butter, eggs         bread      0.2       1.000
butter, milk         bread      0.2       1.000
       sugar           tea      0.2       1.000
         tea          milk      0.3       0.750
       bread        butter      0.4       0.667
       bread          milk      0.4       0.667
        eggs         bread      0.2       0.667
        eggs bread, butter      0.2       0.667
        eggs        butter      0.2       0.667
        eggs          milk      0.2       0.667
```

### 7.2 Code explanation

- The manual value divides the bills with both items by the bills with bread and gives 0.667.
- apriori finds itemsets with support of at least 0.2. association_rules then turns them into rules and keeps those with confidence of at least 0.6.
- num_itemsets=len(onehot) passes the number of transactions. Some mlxtend versions require it and passing it is safe in all recent versions.
- The bread → butter row shows the same 0.667 that was calculated by hand.

### 7.3 Best coding practices

- Always check both directions of a rule since their confidence values can differ a lot.
- Read the support column next to confidence. A confidence of 1.0 from just two bills is weak evidence.
- Sort rules by a stable key before printing so results are easy to compare across runs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- mlxtend: association_rules reports confidence for every rule with metric="confidence" as the default filter.
- pandas: boolean tables make manual checks of confidence simple.
- Spark MLlib: FPGrowth has a minConfidence parameter and an associationRules output.
- R arules: apriori takes confidence inside its parameter list.

### 8.2 Frameworks

Every association rule tool defines confidence the same way. The settings to check are the default threshold and whether rules with several items on the right side are generated.

### 8.3 Tools

Dashboards that show rules usually list antecedent and consequent and support and confidence and lift side by side so readers can judge both reliability and evidence.

### 8.4 When to use each

Use confidence to judge how often a directional rule is right. Use the next lesson's Lift to check whether that reliability is better than what you would get by chance.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly measures how often the consequent follows the antecedent.
- Easy to read as a percentage such as 67 percent of bread buyers also buy butter.
- Computed from support values that were already found during mining.

### 9.2 Drawbacks

- It can be high just because the consequent is common on its own. Any rule ending in milk looks good in a shop where 70 percent of bills have milk.
- It ignores the size of the evidence. A rule seen in two bills can have confidence 1.0.
- It is not symmetric so you must check each direction separately.

### 9.3 Trade-offs

Confidence answers how often a rule is right but not whether it is better than guessing. A higher min_threshold gives fewer and more reliable rules while a lower one finds more patterns but more of them are weak.

### 9.4 Common mistakes

- Trusting a high confidence rule without checking how common the consequent already is.
- Checking only one direction of a rule.
- Treating confidence as proof that the antecedent causes the consequent. It only measures co-occurrence.

---

## 10. Best Practices

### 10.1 Industry standards

Report support and confidence and lift together and never rank rules by confidence alone.

### 10.2 Optimization techniques

Set the confidence threshold from the cost of a wrong suggestion. A cheap website suggestion can accept 0.3 while a costly printed offer may need 0.7 or more.

### 10.3 Performance recommendations

Use max_len in apriori to limit itemset size. Rules with many items in the antecedent are rarely actionable and they multiply the number of rules.

---

## 11. Real Company Usage

### 11.1 IBM Research

Confidence was defined together with support in the original association rule mining paper by Agrawal and Imielinski and Swami at SIGMOD 1993 from IBM Almaden.

### 11.2 Retail analytics

Retailers use confidence in market basket analysis to choose which item should trigger a suggestion or a combo. It is usually read together with lift.

### 11.3 Open source tooling

mlxtend association_rules and R arules and Spark MLlib FPGrowth all report confidence for each rule and let you filter by a minimum value.

### 11.4 Production architecture

A batch job mines frequent itemsets and generates rules and filters them by support and confidence and lift. The surviving rules are stored in a table that the website or the planning team reads.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate confidence for candidate rules in a real bill or order dataset and study how direction changes the result.

### 12.2 Step-by-step implementation

1. Load the transactions and encode them into a boolean table.
2. Pick five item pairs and calculate confidence in both directions by hand.
3. Generate rules with apriori and association_rules and confirm your manual values.
4. Sort the rules by confidence and note which consequents are already very common.
5. Write down which rules you would act on and why.

### 12.3 Production-ready approach

A production ready approach stores the support and confidence thresholds with each run and keeps the antecedent and consequent as sorted lists so that rules can be compared across runs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is reading a rule backwards. In mlxtend the antecedents column is the "if" part and consequents is the "then" part. Swapping them reports butter → bread when you meant bread → butter.

### 13.2 Debugging techniques

If a confidence value looks surprising compute support(A and B) and support(A) by hand on a small sample and divide. This quickly shows whether the direction or the counting is wrong.

### 13.3 Monitoring

Track the confidence of important rules over time. A drop can mean that customer habits changed or that one of the products went out of stock.

### 13.4 Logging

Log each rule with its support count and confidence and the date range of the data so that any recommendation can be explained later.

### 13.5 Security

Rules can expose sensitive buying patterns such as medicines that hint at a health condition. Review rules that involve sensitive categories before they are shown to users or shared outside the analytics team.

### 13.6 Cost optimization

Rule generation grows quickly with itemset size. Limiting max_len and using a sensible min_support keeps the number of candidate rules and the compute cost under control.

---

## 14. Summary

### 14.1 Key takeaways

- Confidence(A → B) = support(A and B) / support(A).
- It estimates how often B appears when A is present.
- It depends on direction so A → B and B → A can differ.
- It can look high just because B is common on its own.

### 14.2 Important points to remember

- Check both directions of a rule.
- Read support next to confidence to judge the evidence.
- Use lift to check whether the confidence beats the baseline.

### 14.3 Quick revision

Confidence measures how often a rule holds given its antecedent. It is easy to read but it can mislead when the consequent is common anyway. The next lesson covers Lift which compares confidence with that baseline.

