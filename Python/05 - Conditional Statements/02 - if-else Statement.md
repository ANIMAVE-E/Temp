# if-else Statement

*Python › Conditional Statements*

Source: https://algorithmxlr8.io/languages/python/module-5-conditional-statements/python-if-else-statement

The previous topic's plain if statement only ever ran code when a condition was true, staying silent otherwise. if-else extends that directly, letting you specify a genuinely different block of code to run when the condition turns out to be false instead.

This is exactly the pattern behind every simple two-way decision your program needs to make, pass or fail, eligible or not eligible, in stock or out of stock.

![if-else, exactly one of two paths always runs, never both, never neither](images/python-if-else-statement/1786098066937-401498317.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> An online exam system needed to show "Congratulations, you passed!" when a student scored 40 or above, and "Unfortunately, you did not pass" otherwise, with every single student seeing exactly one of these two messages, never both, never neither. Writing if score >= 40: followed by else: captured this exact two-way decision cleanly in just a few lines.

### 1.2 The business problem

> **The business problem**
>
> A plain if statement alone leaves you with no clean way to handle the "otherwise" case, forcing you to write a second, separate if statement checking the exact opposite condition, which is genuinely more error-prone and repetitive.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> if-else lets your program run exactly one of two blocks, guaranteeing every single case is covered, exactly the pass-or-fail decision in this topic's exam system example.

---

## 2. Core Concepts

### 2.1 The else keyword

else, written on its own line with a colon at the same indentation as the matching if, defines the block that runs specifically when the if condition is false.

### 2.2 Exactly one path always runs

With if-else, Python guarantees exactly one of the two blocks runs, never both and never neither, exactly this topic's exam example where every student sees precisely one message.

### 2.3 else has no condition of its own

Unlike if, else takes no condition at all, it simply means "in every other case," catching whatever the if condition did not.

### 2.4 Comparing to two separate if statements

Writing two separate if statements checking opposite conditions technically works too, but if-else is genuinely clearer and guarantees the two branches can never accidentally both run.

| Structure | Guarantee |
|---|---|
| Two separate if statements | Both could run, or neither, if conditions are written incorrectly |
| if-else | Exactly one block always runs, guaranteed |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing an if-else statement**
>
> Write your if condition and its indented block exactly as before.Add else, at the same indentation as if, followed by a colon.Indent the block that should run specifically when the condition is false.Python runs exactly one of the two blocks, guaranteed, every single time.

![A condition checked, the if block running when true, the else block running instead when false](images/python-if-else-statement/1786098068989-478933395.png)

---

## 4. Architecture & System Design

### 4.1 Two-way decisions throughout real programs

if-else is genuinely the most common conditional pattern in real code, covering the enormous number of decisions in software that are fundamentally binary, allowed or denied, valid or invalid, success or failure.

---

## 5. Examples

### 5.1 A simple example

Checking whether a number is even or odd using if-else.

### 5.2 A slightly bigger example

The exam pass or fail example from this topic's real-life example.

### 5.3 A real-world production example

> **Real-world production example**
>
> A payment processing system uses if-else to determine whether a transaction succeeds or fails based on available balance, running entirely different code paths, confirming the purchase or displaying a decline message, exactly the same two-way decision pattern this topic teaches, handling something as important as a real financial transaction.

---

## 6. Code Implementation

Here is the exam pass or fail example from this topic, worked out in code.

```python
score = 65

if score >= 40:
    print("Congratulations, you passed!")
    print("Your score:", score)
else:
    print("Unfortunately, you did not pass")
    print("You needed at least 40, you scored:", score)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, if-else is core built-in Python syntax.
- elif, covered in the next topic, which extends if-else to handle more than two possible outcomes.
- The ternary conditional expression, covered later in this module, a compact alternative for simple if-else assignments.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Guarantees exactly one branch runs, removing any ambiguity about the "otherwise" case.
- Genuinely clearer and less error-prone than writing two separate if statements with opposite conditions.
- Directly matches how many real-world decisions are naturally structured, this or that.

### 8.2 Limitations

- Only handles exactly two outcomes, for three or more distinct cases, elif, the next topic, is needed instead.
- Nesting many if-else statements inside each other can become genuinely hard to follow without care.

### 8.3 Alternatives to consider

For a decision genuinely involving more than two possible outcomes, elif, the next topic, extends this exact pattern to handle several distinct branches cleanly.

---

## 9. Best Practices

- Use if-else specifically when a decision genuinely has exactly two outcomes.
- Keep both blocks reasonably similar in size and complexity where practical, for genuinely readable code.
- Avoid deeply nesting if-else statements, favor elif or restructuring the logic where it grows complex.

---

## 10. Real Company Usage

Payment and financial systems, exactly this topic's production example, rely on if-else constantly for success-or-failure decisions handling real money.

Access control systems use if-else to grant or deny a request, exactly the binary nature of most real permission checks.

Educational platforms and exam systems worldwide use exactly this topic's pass-or-fail pattern to evaluate student results at genuine scale.

---

## 11. Hands-on Project

Let us build a small program checking whether a customer qualifies for a loyalty discount, using if-else to handle both outcomes clearly.

```python
purchase_amount = 1200
loyalty_threshold = 1000

print(f"Purchase amount: Rs. {purchase_amount}")

if purchase_amount >= loyalty_threshold:
    discount = purchase_amount * 0.1
    final_amount = purchase_amount - discount
    print(f"Loyalty discount applied: Rs. {discount}")
    print(f"Final amount: Rs. {final_amount}")
else:
    shortfall = loyalty_threshold - purchase_amount
    print(f"No discount applied. Spend Rs. {shortfall} more to qualify next time.")
    print(f"Final amount: Rs. {purchase_amount}")
```

Run this program and try changing purchase_amount above and below the threshold, watching exactly one of the two branches run every single time, a direct, hands-on demonstration of the guaranteed, mutually exclusive behavior if-else provides.

---

## 12. Production Tips & Debugging

- When debugging unexpected behavior, print the condition's actual value right before the if-else to confirm which branch should genuinely run.
- Keep the if and else keywords at exactly the same indentation level, a mismatch causes a genuine IndentationError.
- Consider whether elif, the next topic, would genuinely simplify your logic if you find yourself nesting if-else statements deeply.

> **Common mistake**
>
> Writing two separate if statements instead of if-else when the conditions are genuinely meant to be opposites, like if score >= 40 followed by a separate if score < 40, which works correctly today but is more fragile than if-else if the threshold value is ever changed in only one of the two places.

---

## 13. Summary

if-else lets your program run exactly one of two blocks, guaranteeing every single case is covered, exactly the pass-or-fail decision in this topic's exam system example.

- else takes no condition of its own, simply catching whatever the if condition did not.
- It guarantees exactly one branch runs, genuinely safer than two separate, opposite if statements.
- The next topic covers the elif ladder, extending this same pattern to handle three or more distinct possible outcomes.
