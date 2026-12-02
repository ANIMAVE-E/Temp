# Operator Precedence

*Python › Operators*

Source: https://algorithmxlr8.io/languages/python/module-3-operators/python-operator-precedence

This closing topic of Module 3 covers operator precedence, the rules determining which operator Python evaluates first when a single expression contains several of them together, exactly the kind of rule you likely remember as "multiplication before addition" from school math class.

Understanding precedence prevents a genuinely common category of bug, where an expression evaluates in an order you did not actually intend, silently producing a wrong result.

![Operator Precedence, which operator runs first, multiplication before addition, and more](images/python-operator-precedence/1786097654377-518313369.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer calculating a final bill wrote total = price + tax * discount_multiplier, expecting Python to add tax to the price first, then apply the discount to that entire sum. Instead, Python calculated tax * discount_multiplier first, because multiplication has higher precedence than addition, silently producing a genuinely wrong bill amount. Adding explicit parentheses, total = (price + tax) * discount_multiplier, fixed the calculation to match the actual intended order.

### 1.2 The business problem

> **The business problem**
>
> An expression with several operators can be evaluated in more than one possible order, and without clear rules, or explicit parentheses, the result can genuinely differ from what was actually intended.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Operator precedence defines exactly which operator Python evaluates first in a complex expression, and knowing these rules, or using parentheses deliberately, avoids the kind of silent calculation error in this topic's billing example.

---

## 2. Core Concepts

### 2.1 Multiplication and division before addition and subtraction

Exactly like school math, * and / are evaluated before + and -, meaning 2 + 3 * 4 gives 14, not 20, exactly this topic's billing example bug.

### 2.2 Parentheses override everything

Wrapping part of an expression in parentheses forces Python to evaluate that part first, regardless of any other precedence rule, exactly the fix in this topic's real-life example.

### 2.3 Comparison and logical operators come later

Arithmetic operators are evaluated before comparison operators, which are evaluated before logical operators, meaning an expression like x + 1 > 5 and y correctly computes the addition and comparison before combining with and.

### 2.4 When in doubt, use parentheses

You are never required to memorize every precedence rule perfectly, adding parentheses to make your intended order explicit is always a genuinely safe, readable choice.

| Roughly Highest to Lowest | Example |
|---|---|
| Parentheses | (2 + 3) |
| Exponentiation | 2 ** 3 |
| Multiplication, division | 3 * 4 |
| Addition, subtraction | 2 + 3 |
| Comparisons | 5 > 3 |
| Logical and, or | a and b |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, avoiding precedence mistakes**
>
> Write out your intended calculation clearly in your mind or on paper.Identify any part that genuinely needs to happen before another part.Wrap that part in parentheses explicitly, exactly this topic's billing fix.Test the expression with real numbers to confirm the actual result matches your intent.

![2 plus 3 times 4 without parentheses gives 14, while wrapping 2 plus 3 in parentheses first gives 20](images/python-operator-precedence/1786097656373-275797764.png)

---

## 4. Architecture & System Design

### 4.1 Precedence in real, complex expressions

As calculations grow more complex, especially in financial or scientific code, explicit parentheses become genuinely essential, not just for correctness but for making the intended order of operations immediately clear to anyone else reading the code.

---

## 5. Examples

### 5.1 A simple example

Comparing 2 + 3 * 4 with and without explicit parentheses.

### 5.2 A slightly bigger example

The full billing calculation from this topic's real-life example, fixed with correct parentheses.

### 5.3 A real-world production example

> **Real-world production example**
>
> A scientific calculation engine computing compound interest relies entirely on correct operator precedence, or explicit parentheses, since a misplaced calculation order in a formula like principal * (1 + rate) ** years could silently produce a genuinely wrong financial projection.

---

## 6. Code Implementation

Here is the billing calculation bug from this topic, shown both broken and fixed.

```python
price = 1000
tax = 100
discount_multiplier = 0.9

wrong_total = price + tax * discount_multiplier
print("Wrong total (no parentheses):", wrong_total)

correct_total = (price + tax) * discount_multiplier
print("Correct total (with parentheses):", correct_total)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, precedence rules are a core, built-in part of how Python parses expressions.
- The REPL, from Module 1, a genuinely useful tool for quickly testing a confusing expression's actual result.
- Python's official documentation, which lists the complete, precise operator precedence table for reference.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Follows familiar, predictable rules similar to standard school math conventions.
- Parentheses give you complete, explicit control whenever the default order is not what you actually want.
- Understanding this prevents an entire category of subtle, hard-to-spot calculation bugs.

### 8.2 Limitations

- A genuinely complex expression with many operators can still be hard to mentally evaluate correctly without care.
- Relying purely on memorized precedence rules, without parentheses, can make code harder for someone else to read quickly.

### 8.3 Alternatives to consider

There is no real alternative to understanding precedence, but liberally using parentheses, even when technically unnecessary, is always a completely safe and often genuinely clearer choice.

---

## 9. Best Practices

- Use parentheses to make your intended calculation order explicit, especially in any genuinely important calculation.
- Test a confusing expression directly in the REPL, from Module 1, to confirm its actual evaluated result.
- Never assume a complex, unparenthesized expression evaluates in the order you visually expect, verify it.

---

## 10. Real Company Usage

Financial and scientific computing systems, exactly this topic's production example, are especially careful about explicit parentheses in every formula, since a precedence mistake there has genuinely real consequences.

Code review at professional companies commonly flags a complex, unparenthesized expression, recommending explicit parentheses purely for clarity even when the default precedence would technically produce the correct result.

Automated testing, covered later in this course, routinely catches precedence-related calculation bugs by comparing a function's actual output against a known, correct expected value.

---

## 11. Hands-on Project

Let us build a small program calculating a final exam score, deliberately demonstrating both a precedence mistake and its correct, parenthesized fix.

```python
assignment_score = 80
exam_score = 90
assignment_weight = 0.4
exam_weight = 0.6

wrong_final_score = assignment_score * assignment_weight + exam_score * exam_weight
print("This actually happens to be correct already:", wrong_final_score)

bonus_points = 5
final_with_bonus_wrong = assignment_score * assignment_weight + exam_score * exam_weight + bonus_points * 2
print("Wrong intended calculation:", final_with_bonus_wrong)

final_with_bonus_correct = (assignment_score * assignment_weight + exam_score * exam_weight + bonus_points) * 2
print("If bonus should double the whole score:", final_with_bonus_correct)
```

Run this program and compare the two bonus calculations carefully, notice how a single set of parentheses completely changes what "doubling the score" actually means, exactly the kind of subtle, genuinely important precedence difference this entire topic has been building toward.

---

## 12. Production Tips & Debugging

- When a calculation produces an unexpected result, check whether operator precedence evaluated it in a different order than you intended.
- Add parentheses liberally in any genuinely important calculation, even where the default precedence happens to already be correct.
- Test a suspicious expression directly in the REPL, from Module 1, before trusting it inside a larger program.

> **Common mistake**
>
> Writing a condition like if age > 18 and income > 25000 or has_savings without parentheses, not realizing and is evaluated before or, potentially producing a genuinely different eligibility result than intended, especially once has_savings alone could incorrectly satisfy the entire condition.

---

## 13. Summary

Operator precedence defines exactly which operator Python evaluates first in a complex expression, and knowing these rules, or using parentheses deliberately, avoids the kind of silent calculation error in this topic's billing example.

- Multiplication and division run before addition and subtraction, and parentheses override every other rule.
- When in doubt, adding explicit parentheses is always a safe, genuinely readable choice.
- This closes out Module 3, having covered arithmetic, comparison, logical, assignment, bitwise, identity, membership, and now precedence, the complete toolkit for working with values in Python. The next module covers input and output, letting your programs interact with a real user.
