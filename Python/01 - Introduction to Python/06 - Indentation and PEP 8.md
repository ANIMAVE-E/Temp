# Indentation and PEP 8

*Python › Introduction to Python*

Source: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-indentation-and-pep-8

In many languages, the spacing and indentation of your code is purely a matter of personal style. In Python, indentation is genuinely different, it is part of the language's actual syntax, telling Python exactly which lines of code belong together as a block.

This topic explains how indentation works in Python, and introduces PEP 8, Python's own official style guide, which sets clear, widely followed conventions for how Python code should be formatted.

![Indentation, defines which code belongs together, not just style, actual syntax](images/python-indentation-and-pep-8/1786096449844-225645392.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A beginner coming from a language like Java copied some Python code from an online tutorial into their own file, but their editor mixed tabs and spaces without them noticing. Python raised a confusing IndentationError, even though the code looked correctly aligned on screen. Once they configured their editor to always use spaces, exactly PEP 8's recommendation, the error disappeared completely.

### 1.2 The business problem

> **The business problem**
>
> Since indentation is part of Python's actual syntax, inconsistent or mixed indentation does not just look messy, it can genuinely break your program with a real error.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Indentation in Python defines which lines of code belong to the same block, making consistent indentation, exactly PEP 8's guidance, essential for your code to even run correctly, not just look nice.

---

## 2. Core Concepts

### 2.1 Indentation defines a block

Any lines indented at the same level, directly following a line ending in a colon, are treated as one connected block of code that runs together.

### 2.2 PEP 8, the official style guide

PEP 8 is Python's own official document recommending how code should be formatted, including using 4 spaces per indentation level, exactly the convention this entire course follows.

### 2.3 Spaces versus tabs

PEP 8 specifically recommends spaces over tabs, and Python will raise an error if you genuinely mix the two inconsistently within the same block, exactly this topic's real-life example.

### 2.4 Consistency matters more than the exact number

While 4 spaces is the recommended standard, what genuinely matters most is staying consistent throughout your entire file, mixing different indentation amounts within the same block will cause an error.

| Rule | What PEP 8 Recommends |
|---|---|
| Indentation size | 4 spaces per level |
| Tabs vs spaces | Always use spaces, never mix with tabs |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using indentation correctly**
>
> Write a line that ends with a colon, like an if statement.Press Enter and indent the next line by 4 spaces.Every line at that same indentation level belongs to that same block.Reduce the indentation back to end the block and return to the outer level.

![PEP 8, Python official style guide, recommending 4 spaces per indent level](images/python-indentation-and-pep-8/1786096451797-524963423.png)

---

## 4. Architecture & System Design

### 4.1 Why Python chose this approach

Python's creators deliberately made indentation meaningful, rather than optional, specifically to force code to stay visually organized and genuinely easier to read, a philosophy sometimes summarized as "readability counts."

---

## 5. Examples

### 5.1 A simple example

A correctly indented if statement with one line inside it.

### 5.2 A slightly bigger example

Nested indentation, a block inside another block, each level indented further.

### 5.3 A real-world production example

> **Real-world production example**
>
> Nearly every professional Python team enforces PEP 8 automatically using a tool called a linter, which checks code before it is even committed, catching indentation and style issues before they ever reach a real codebase.

---

## 6. Code Implementation

Here is correctly indented code, with a nested block inside another block.

```python
age = 20

if age >= 18:
    print("You are an adult")
    if age >= 65:
        print("You are also a senior citizen")
    else:
        print("You are not yet a senior citizen")
else:
    print("You are a minor")
```

---

## 7. Libraries & Ecosystem

- flake8, a popular tool that checks your code against PEP 8 and flags violations automatically.
- black, a code formatter that automatically reformats your code to follow consistent style rules.
- Most modern code editors, like VS Code, which can be configured to insert spaces automatically when you press Tab.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Forces every Python codebase to stay visually organized, since incorrect indentation genuinely breaks the code.
- Makes reading someone else's Python code easier, since indentation always reflects the actual code structure.
- PEP 8 gives every Python developer a shared, widely agreed-upon standard to follow.

### 8.2 Limitations

- Can be confusing for beginners coming from languages where indentation is purely cosmetic.
- Mixing tabs and spaces, exactly this topic's real-life example, can cause a genuinely confusing error.

### 8.3 Alternatives to consider

There is no real alternative within Python itself, indentation is a required part of the language's syntax, not an optional style choice you can turn off.

---

## 9. Best Practices

- Configure your editor to insert spaces, not literal tab characters, when you press the Tab key.
- Stick to 4 spaces per indentation level, exactly PEP 8's recommendation, throughout every file.
- Use a tool like flake8 to automatically catch style issues before they become a habit.

---

## 10. Real Company Usage

Nearly every professional Python team follows PEP 8 as a baseline standard, often enforced automatically through tools integrated into their development workflow.

Code review processes at most companies flag inconsistent indentation or style immediately, since it is considered a genuinely basic quality bar for any Python code.

Open-source Python projects on GitHub almost universally document that contributions must follow PEP 8 before being accepted.

---

## 11. Hands-on Project

Let us write a small program with two levels of nested indentation, checking a student's exam result.

```python
marks = 78

if marks >= 40:
    print("You passed the exam")
    if marks >= 90:
        print("Excellent performance!")
    elif marks >= 75:
        print("Great job!")
    else:
        print("Good effort, keep improving")
else:
    print("You did not pass this time")
```

Run this program and try changing the marks value to different numbers. Notice how the correctly nested indentation determines exactly which message gets printed, a direct, hands-on demonstration of how indentation controls your program's actual behavior, not just its appearance.

---

## 12. Production Tips & Debugging

- If you see IndentationError or TabError, check your editor settings to confirm it is inserting spaces, not tabs.
- Use your editor's "show whitespace" feature if available, making mixed tabs and spaces genuinely visible.
- Run a linter like flake8 regularly, catching style issues before they accumulate across a larger project.

> **Common mistake**
>
> Copying code from a website or PDF where the indentation used tabs, pasting it into an editor configured for spaces, and getting a confusing TabError even though the code appears perfectly aligned on screen.

---

## 13. Summary

Indentation in Python defines which lines of code belong to the same block, making consistent indentation, exactly PEP 8's guidance, essential for your code to even run correctly, not just look nice.

- Use 4 spaces per indentation level, and always spaces, never tabs.
- PEP 8 is Python's official style guide, followed almost universally across the professional Python community.
- The next topic covers comments, how to leave notes in your code that Python itself completely ignores when running.
