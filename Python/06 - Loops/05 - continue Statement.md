# continue Statement

*Python › Loops*

Source: https://algorithmxlr8.io/languages/python/module-6-loops/python-continue-statement

break, from the previous topic, exits a loop entirely. continue does something genuinely different, skipping just the rest of the current pass and moving directly to the next item, with the loop itself continuing normally afterward.

This is exactly the tool for "skip this one specific item, but keep processing everything else," a genuinely common need when filtering out certain items during a loop.

![continue, skips just the current item, the loop itself keeps going](images/python-continue-statement/1786098628735-833358807.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A system processing a list of orders needed to skip any order that had already been cancelled, without stopping the processing of every other, genuinely valid order in the list. Using continue the moment a cancelled order was detected skipped straight to the next order immediately, while every other valid order in the entire list still got processed normally.

### 1.2 The business problem

> **The business problem**
>
> Sometimes a specific item in a loop should genuinely be skipped, not because the entire loop should stop, but because that one particular item does not need, or should not receive, the usual processing.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> continue lets you skip the rest of the current loop pass and move directly to the next item, exactly the cancelled order skip in this topic's real-life example, without stopping the entire loop.

---

## 2. Core Concepts

### 2.1 continue skips to the next iteration

The moment Python reaches continue, it immediately jumps to the next item in the loop, skipping any remaining code in the current pass entirely.

### 2.2 continue versus break

break, from the previous topic, exits the entire loop, while continue only skips the current single item, the loop itself keeps running normally afterward, a genuinely important distinction.

### 2.3 continue is usually inside an if statement

Exactly like break, continue is almost always placed inside an if statement, skipping only under a specific, genuine condition rather than on every single pass.

### 2.4 continue works in both for and while loops

continue behaves identically whether used inside a for loop or a while loop, always skipping to the next iteration check in either kind.

| Keyword | Effect |
|---|---|
| break, previous topic | Exits the entire loop immediately |
| continue, this topic | Skips only the current item, loop continues |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, skipping an item with continue**
>
> Write your for or while loop normally.Inside it, check the specific condition that means this item should genuinely be skipped.Call continue inside that if statement.Python immediately moves to the next item, skipping any remaining code in the current pass.

![break exiting the entire loop versus continue skipping one item while the loop keeps going](images/python-continue-statement/1786098630902-474806992.png)

---

## 4. Architecture & System Design

### 4.1 continue for genuine filtering during a loop

continue fits naturally into any loop that needs to filter out certain items while still processing everything else normally, exactly this topic's cancelled order example applied broadly across real data processing.

---

## 5. Examples

### 5.1 A simple example

Looping through numbers and skipping any even ones with continue.

### 5.2 A slightly bigger example

The cancelled order skip from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> An email sending system looping through a mailing list uses continue to skip any address flagged as unsubscribed, while still sending the email normally to every other, genuinely subscribed recipient in the exact same loop.

---

## 6. Code Implementation

Here is the cancelled order skip example from this topic, worked out fully in code.

```python
orders = [
    {"id": 101, "status": "confirmed", "amount": 500},
    {"id": 102, "status": "cancelled", "amount": 300},
    {"id": 103, "status": "confirmed", "amount": 750},
    {"id": 104, "status": "cancelled", "amount": 200},
]

total_revenue = 0

for order in orders:
    if order["status"] == "cancelled":
        print(f"Skipping cancelled order {order['id']}")
        continue
    print(f"Processing order {order['id']}")
    total_revenue += order["amount"]

print(f"\nTotal revenue from confirmed orders: Rs. {total_revenue}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, continue is a core built-in Python keyword.
- break, from the previous topic, the related keyword for exiting a loop entirely instead of skipping one item.
- List comprehensions with a filtering condition, covered in Module 8, often achieve the same filtering goal even more concisely.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Cleanly skips specific items without needing to wrap the rest of the loop's body in a large if block.
- Makes "skip this, keep the rest" logic direct and readable, exactly this topic's cancelled order example.
- Works identically and predictably in both for and while loops.

### 8.2 Limitations

- Overusing continue with several different skip conditions can make a loop's logic genuinely harder to follow.
- For a genuinely simple filter, a list comprehension, covered in Module 8, may express the same idea more concisely.

### 8.3 Alternatives to consider

For exiting the loop entirely rather than skipping one item, break, from the previous topic, is the correct tool instead of continue.

---

## 9. Best Practices

- Use continue specifically to skip an item that genuinely should not receive the loop's usual processing.
- Keep the skip condition itself clear and simple, avoiding several confusing continue statements stacked together.
- Consider a list comprehension, covered in Module 8, for a genuinely simple filtering case instead of continue.

---

## 10. Real Company Usage

Order and transaction processing systems, exactly this topic's real-life example, use continue constantly to skip cancelled, invalid, or irrelevant records while processing everything else normally.

Email and messaging systems, exactly this topic's production example, use continue to skip unsubscribed or invalid recipients within a larger sending loop.

Data cleaning scripts commonly use continue to skip malformed or incomplete records while still processing every other genuinely valid one in a dataset.

---

## 11. Hands-on Project

Let us build a small program processing a list of exam scores, using continue to skip any invalid entries while calculating a genuine average from the valid ones.

```python
raw_scores = [85, -1, 92, 150, 78, -5, 88, 95]

valid_scores = []

for score in raw_scores:
    if score < 0 or score > 100:
        print(f"Skipping invalid score: {score}")
        continue
    valid_scores.append(score)

if valid_scores:
    average = sum(valid_scores) / len(valid_scores)
    print(f"\nValid scores: {valid_scores}")
    print(f"Average of valid scores: {round(average, 2)}")
```

This program previews list.append() and sum(), covered fully in the next module, but you can already see continue doing exactly its job, cleanly filtering out any genuinely invalid score, below 0 or above 100, while every valid score is still collected and averaged normally.

---

## 12. Production Tips & Debugging

- Use continue specifically for genuine filtering, keeping the skip condition clear and well-commented if not obvious.
- Print a message when skipping an item during debugging, confirming exactly which items were filtered out and why.
- Consider whether break, from the previous topic, or a list comprehension, from Module 8, might express the same intent more clearly.

> **Common mistake**
>
> Confusing continue with break, using continue when the intent was actually to stop the loop entirely, causing the loop to keep running and processing every remaining item instead of exiting immediately as genuinely intended.

---

## 13. Summary

continue lets you skip the rest of the current loop pass and move directly to the next item, exactly the cancelled order skip in this topic's real-life example, without stopping the entire loop.

- Unlike break, from the previous topic, the loop itself keeps running normally after a continue.
- It is almost always placed inside an if statement, skipping only under a specific, genuine condition.
- The next topic covers the else clause on loops, a genuinely lesser-known Python feature that interacts directly with break.
