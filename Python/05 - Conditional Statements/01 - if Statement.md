# if Statement

*Python › Conditional Statements*

Source: https://algorithmxlr8.io/languages/python/module-5-conditional-statements/python-if-statement

Every module so far has built toward this moment. You know how to store data in variables, compare values, and combine conditions with logical operators. The if statement is where all of that finally comes together, letting your program genuinely make a decision and run different code depending on the result.

This is arguably the single most important concept in this entire course, nearly everything from here on builds directly on the ability to say "do this, but only if that is true."

![The if statement, runs code only when a condition is true, your program first real decision](images/python-if-statement/1786098016357-353090061.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> An ATM machine needs to display a low balance warning only when a customer's account balance genuinely falls below a certain amount, not every single time someone checks their balance. Writing if balance < 1000: print("Low balance warning") captures exactly this logic, the warning message only ever runs when the condition is genuinely true, staying silent otherwise.

### 1.2 The business problem

> **The business problem**
>
> A program that always runs the exact same code regardless of the actual data it is working with cannot respond intelligently to different real situations.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> The if statement lets your program run a specific block of code only when a condition is genuinely true, exactly the low balance warning in this topic's ATM example.

---

## 2. Core Concepts

### 2.1 The basic if syntax

An if statement starts with the keyword if, followed by a condition, from Module 3's comparison operators, and a colon, with the code to run indented underneath it, exactly Module 1's indentation rules.

### 2.2 The condition must be a boolean

The condition after if is evaluated exactly as a boolean, True or False, from Module 2, using comparison and logical operators from Module 3.

### 2.3 The indented block runs conditionally

Only the indented lines directly beneath the if statement are conditional, any line back at the original indentation level runs regardless of the condition.

### 2.4 An if statement with no else runs nothing on False

If the condition is False and there is no else, covered in the next topic, Python simply skips the indented block entirely and continues with whatever comes after it.

| Condition Result | What Happens |
|---|---|
| True | The indented block runs |
| False | The indented block is skipped entirely |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing your first if statement**
>
> Write if, followed by a condition using comparison or logical operators.End the line with a colon.Indent the code that should run only when the condition is true.Any code after the indented block, back at the original level, always runs regardless.

![A condition checked, the block running if true, skipped entirely if false](images/python-if-statement/1786098018592-425668933.png)

---

## 4. Architecture & System Design

### 4.1 if statements as the foundation of program logic

Every meaningful decision a real program makes, whether to show a discount, whether to allow a login, whether to flag an error, is ultimately built from if statements, exactly the pattern this topic introduces.

---

## 5. Examples

### 5.1 A simple example

A basic if statement checking whether a number is positive.

### 5.2 A slightly bigger example

The ATM low balance warning from this topic's real-life example.

### 5.3 A real-world production example

> **Real-world production example**
>
> Every login system uses an if statement to check whether an entered password matches the stored one, running the "access granted" code only when that specific condition is genuinely true, exactly the same fundamental pattern this topic teaches, protecting something as important as a real user account.

---

## 6. Code Implementation

Here is the ATM low balance warning from this topic, worked out in code.

```python
balance = 750

if balance < 1000:
    print("Warning: your balance is low")
    print("Consider making a deposit soon")

print("Thank you for using our ATM")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, the if statement is core built-in Python syntax.
- Comparison and logical operators, from Module 3, which almost always form the condition of an if statement.
- if-else and elif, covered in the next two topics, which extend this same basic pattern.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives your program the ability to genuinely respond differently to different data.
- Simple, readable syntax directly reflecting the logic you are actually trying to express.
- Forms the direct foundation for every more advanced conditional pattern covered later in this module.

### 8.2 Limitations

- A plain if statement alone offers no built-in way to run different code when the condition is false, that needs else, the next topic.
- Many separate if statements checking related conditions can become genuinely repetitive without elif, covered soon.

### 8.3 Alternatives to consider

For genuinely running an alternative block when a condition is false, if-else, the next topic, extends this exact pattern directly.

---

## 9. Best Practices

- Keep the condition itself clear and readable, breaking a genuinely complex one into a named boolean variable first if needed.
- Indent consistently, exactly Module 1's guidance, using 4 spaces for the block beneath an if statement.
- Avoid deeply nested if statements where possible, favoring clearer, flatter logic when practical.

---

## 10. Real Company Usage

Every real software system, from a banking app to a website, relies on if statements constantly to make the countless small decisions that define its actual behavior.

Security and authentication systems, exactly this topic's login example, depend entirely on correctly written if statements to protect real user accounts.

Business rule engines across e-commerce, finance, and countless other industries are fundamentally built from layered if statements checking real, meaningful conditions.

---

## 11. Hands-on Project

Let us build a small program checking a delivery order against a free shipping threshold, using an if statement to display a message only when relevant.

```python
order_total = 850
free_shipping_threshold = 1000

print("Your order total is:", order_total)

if order_total < free_shipping_threshold:
    amount_needed = free_shipping_threshold - order_total
    print(f"Add Rs. {amount_needed} more to qualify for free shipping!")

print("Proceeding to checkout...")
```

Run this program and try changing order_total to a value above the threshold, you will see the free shipping message correctly disappear, exactly the conditional behavior this topic's if statement makes possible, running specific code only when it is genuinely relevant.

---

## 12. Production Tips & Debugging

- If your if block never seems to run, double check the condition itself by printing it directly before the if statement.
- Watch your indentation carefully, a misaligned line can silently fall outside the intended conditional block.
- Remember the colon at the end of the if line, forgetting it raises an immediate SyntaxError.

> **Common mistake**
>
> Forgetting the colon at the end of an if statement, writing if balance < 1000 without the trailing colon, which Python immediately rejects with a SyntaxError before the program can even run.

---

## 13. Summary

The if statement lets your program run a specific block of code only when a condition is genuinely true, exactly the low balance warning in this topic's ATM example.

- A condition, a colon, and an indented block form the complete, basic pattern.
- This is the direct foundation every more advanced conditional in this module builds on.
- The next topic covers if-else, letting your program run one block when a condition is true and a genuinely different one when it is false.
