# Comments in Python

*Python › Introduction to Python*

Source: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-comments-in-python

As your programs grow beyond a few lines, you and anyone else reading your code will need context about why certain decisions were made. Comments are lines in your code that Python completely ignores when running, existing purely to leave notes for humans.

This topic covers how to write comments in Python, and just as importantly, when a comment genuinely adds value versus when it just clutters your code.

![Comments, notes for humans, ignored by Python, explaining the why, not the what](images/python-comments-in-python/1786096499657-234326976.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer returned to a script they had written six months earlier and could not remember why a specific calculation subtracted a strange, seemingly arbitrary number. If they had left a single comment explaining that the number accounted for a known rounding issue in their data source, they would have understood their own code instantly instead of spending twenty minutes puzzling over it.

### 1.2 The business problem

> **The business problem**
>
> Code that works perfectly today can become genuinely confusing later, to you or to someone else, if the reasoning behind a specific decision is not written down anywhere.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Comments let you leave a note explaining why your code does something a certain way, information that is genuinely useful to a future reader but has no place in the code's actual logic.

---

## 2. Core Concepts

### 2.1 Single-line comments with #

Any text following a hash symbol, #, on a line is treated as a comment and completely ignored by Python when the program runs.

### 2.2 Multi-line comments with triple quotes

While Python has no true multi-line comment syntax, a string written with triple quotes and not assigned to anything is commonly used the same way, for a longer note spanning several lines.

### 2.3 Comments explain why, not what

A good comment explains the reasoning behind a piece of code, exactly this topic's real-life example, rather than simply restating what the code obviously already does.

### 2.4 Outdated comments are worse than none

A comment that no longer matches what the code actually does is genuinely misleading, always update or remove a comment when you change the code it describes.

| Comment Style | Syntax |
|---|---|
| Single line | # your comment here |
| Multi-line note | Triple-quoted string, not assigned to a variable |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a useful comment**
>
> Write your code as normal.Ask yourself if the reasoning behind this line is genuinely obvious just from reading it.If it is not obvious, add a # comment explaining the why.Keep comments updated whenever the code they describe changes.

![Single-line comments with a hash symbol for a quick note, triple quotes for a longer, multi-line note](images/python-comments-in-python/1786096501845-85847054.png)

---

## 4. Architecture & System Design

### 4.1 Comments in a real codebase

In a real project, comments typically appear near tricky calculations, unusual workarounds, or decisions that are not self-explanatory, rather than scattered on every single line.

---

## 5. Examples

### 5.1 A simple example

A single-line comment explaining a variable's purpose.

### 5.2 A slightly bigger example

A comment explaining a slightly unusual calculation, exactly this topic's real-life example.

### 5.3 A real-world production example

> **Real-world production example**
>
> Large open-source Python projects, like the Django web framework, use comments extensively throughout their codebase to explain non-obvious decisions, workarounds for specific bugs, and warnings about code that should not be changed without understanding the full context first.

---

## 6. Code Implementation

Here are both comment styles in use.

```python
# Calculate the discounted price for a loyal customer
original_price = 1000
discount_rate = 0.15  # 15 percent loyalty discount
final_price = original_price * (1 - discount_rate)

"""
This section handles the final price calculation.
The discount rate was agreed upon in the Q1 pricing review
and should not be changed without checking with the finance team.
"""
print("Final price:", final_price)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, comments are a built-in part of Python's own syntax.
- Most code editors automatically color comments differently from actual code, making them easy to spot visually.
- Docstrings, a related but distinct concept covered later in this course, document functions and classes in a more structured way.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely helps future readers, including yourself, understand the reasoning behind tricky code.
- Costs nothing at runtime, since Python simply skips over comments entirely.
- Makes a codebase easier for new team members to understand quickly.

### 8.2 Limitations

- An outdated comment that no longer matches the code can genuinely mislead a reader, worse than having no comment at all.
- Over-commenting every single obvious line clutters code rather than clarifying it.

### 8.3 Alternatives to consider

Sometimes the better fix is simply renaming a variable or function to be more descriptive, removing the need for a comment entirely, clear naming is often better than a comment explaining an unclear name.

---

## 9. Best Practices

- Write comments that explain why, not what, since the code itself already shows what is happening.
- Update or delete a comment the moment you change the code it describes.
- Avoid commenting every single line, reserve comments for genuinely non-obvious reasoning.

---

## 10. Real Company Usage

Professional code review processes commonly flag both missing comments on genuinely tricky logic and unnecessary comments cluttering obvious code, aiming for a genuine balance.

Teams working on shared codebases rely on comments to preserve institutional knowledge, especially around decisions made months or years earlier by someone who may have since left the team.

Many companies include "write clear, necessary comments" as part of their official code style guide, alongside PEP 8 from the previous topic.

---

## 11. Hands-on Project

Let us write a small program calculating a simple tax amount, with comments explaining the genuinely non-obvious parts.

```python
# Tax calculation for a small online store
# Tax rate is fixed at 8 percent per current government policy
income = 50000
tax_rate = 0.08

tax_amount = income * tax_rate  # Straightforward percentage calculation
net_income = income - tax_amount

print("Gross income:", income)
print("Tax amount:", tax_amount)
print("Net income after tax:", net_income)
```

Run this program and notice how the comments explain context, like where the tax rate comes from, information the code itself could never convey on its own, exactly the kind of genuinely useful comment this topic encourages.

---

## 12. Production Tips & Debugging

- Use a comment to temporarily disable a line of code while debugging, a common technique called commenting out.
- Search your codebase periodically for outdated comments that no longer match the code beneath them.
- Prefer clear variable and function names over relying on a comment to explain a poorly named one.

> **Common mistake**
>
> Writing a comment that simply restates the code, like # add 1 to x directly above x = x + 1, adding visual clutter without providing any genuinely new information a reader could not already see.

---

## 13. Summary

Comments let you leave a note explaining why your code does something a certain way, information that is genuinely useful to a future reader but has no place in the code's actual logic.

- Use # for a single line, and a triple-quoted string for a longer, multi-line note.
- Good comments explain why, not what, and are kept updated as the code changes.
- The final topic in this module covers Python keywords and identifiers, the actual vocabulary and naming rules of the language itself.
