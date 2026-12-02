# Python Keywords and Identifiers

*Python › Introduction to Python*

Source: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-python-keywords-and-identifiers

You have already used words like if, print, and import without thinking too much about them. This closing topic of Module 1 formally introduces keywords, words with a fixed, special meaning in Python, and identifiers, the names you choose yourself for variables, functions, and more.

Understanding the difference, and Python's actual rules for valid identifiers, prevents a whole category of confusing errors as you write more complex programs throughout the rest of this course.

![Keywords, reserved words with meaning fixed by Python, versus identifiers, names you choose yourself](images/python-python-keywords-and-identifiers/1786096549668-938723042.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A beginner tried to name a variable class to store which class a student belonged to, and got a confusing SyntaxError with no obvious explanation. It turned out class is a reserved keyword in Python, used for defining classes, a concept covered much later in this course, and cannot be used as a variable name. Renaming it to student_class fixed the error immediately.

### 1.2 The business problem

> **The business problem**
>
> Without knowing which words Python has reserved for its own use, you can accidentally try to use one as a variable name and hit a confusing error with no obvious cause.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Knowing Python's reserved keywords, and the actual rules for valid identifiers, prevents confusing naming errors and helps you choose clear, valid names for everything you create in your programs.

---

## 2. Core Concepts

### 2.1 Keywords have a fixed meaning

Keywords like if, else, for, while, def, and class are reserved by Python itself and always mean the same thing, you genuinely cannot use them as a variable name.

### 2.2 Identifiers are names you choose

An identifier is any name you give to a variable, function, or other piece of code, like total_price or calculate_discount, as long as it follows Python's naming rules.

### 2.3 Rules for valid identifiers

An identifier must start with a letter or an underscore, can contain letters, digits, and underscores after that, and cannot be one of Python's reserved keywords.

### 2.4 Case sensitivity

Python treats uppercase and lowercase letters as genuinely different, meaning total and Total are two completely separate identifiers.

| Term | Example | Can You Choose It |
|---|---|---|
| Keyword | if, for, class, def | No, reserved by Python |
| Identifier | total_price, my_function | Yes, you choose it |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, choosing a valid identifier**
>
> Start your name with a letter or an underscore, never a digit.Use only letters, digits, and underscores for the rest of the name.Check it is not one of Python's reserved keywords.Choose a name that clearly describes what it represents.

![An identifier starting with a letter or underscore, containing only letters digits and underscores, and not a reserved keyword](images/python-python-keywords-and-identifiers/1786096551653-486606566.png)

---

## 4. Architecture & System Design

### 4.1 Where this matters in a real project

Every single variable, function, and class name across an entire Python project must follow these identifier rules, making this small topic a genuine foundation for everything else you write.

---

## 5. Examples

### 5.1 A simple example

Checking which of several candidate names are valid Python identifiers.

### 5.2 A slightly bigger example

Listing Python's reserved keywords using the built-in keyword module.

### 5.3 A real-world production example

> **Real-world production example**
>
> Professional Python style guides commonly recommend descriptive, lowercase identifiers with underscores between words, like calculate_monthly_total, rather than short, unclear names like x or cmt, precisely because clear identifiers make a large, real codebase genuinely easier for a whole team to navigate.

---

## 6. Code Implementation

You can see every one of Python's reserved keywords directly using the built-in keyword module.

```python
import keyword

print(keyword.kwlist)
print("Is 'class' a keyword?", keyword.iskeyword("class"))
print("Is 'total' a keyword?", keyword.iskeyword("total"))
```

---

## 7. Libraries & Ecosystem

- keyword, Python's built-in module for checking and listing every reserved keyword.
- Most code editors automatically highlight keywords in a different color, making them easy to spot in your code.
- PEP 8, from earlier in this module, which also recommends specific naming conventions for identifiers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clear rules prevent naming conflicts with Python's own reserved words.
- Descriptive identifiers make code genuinely easier to read and understand months later.
- Case sensitivity gives you more flexibility in choosing distinct, meaningful names.

### 8.2 Limitations

- The list of reserved keywords must simply be memorized or checked, exactly this topic's real-life example's class mistake.
- Overly short or unclear identifiers, while technically valid, hurt code readability even if Python accepts them.

### 8.3 Alternatives to consider

There is no alternative to following these rules, they are a fixed part of Python's syntax, but choosing clear, descriptive names within those rules is always a good practice worth actively pursuing.

---

## 9. Best Practices

- Use lowercase words separated by underscores for variable and function names, like total_price.
- Choose descriptive names over short, unclear ones, favoring readability over brevity.
- Check keyword.iskeyword() if you are ever unsure whether a word is reserved.

---

## 10. Real Company Usage

Every professional Python codebase follows consistent identifier naming conventions, typically enforced through code review and automated style checking tools.

Teams commonly maintain internal style guides specifically addressing naming, building on PEP 8's baseline recommendations with company-specific conventions.

New developers joining a Python team are usually pointed to the existing codebase's naming patterns as the standard to follow for consistency.

---

## 11. Hands-on Project

Let us write a small program that checks whether several candidate names are valid Python identifiers, and whether they are reserved keywords.

```python
import keyword

candidate_names = ["total_price", "class", "2fast", "my-variable", "student_class", "for"]

for name in candidate_names:
    is_keyword = keyword.iskeyword(name)
    is_valid_identifier = name.isidentifier()
    print(f"{name}: valid identifier = {is_valid_identifier}, is keyword = {is_keyword}")
```

Running this program shows exactly why each candidate name is or is not usable, class and for are rejected as keywords, 2fast and my-variable fail Python's identifier rules, while total_price and student_class pass both checks cleanly, exactly the kind of practical validation this topic's concepts make possible.

---

## 12. Production Tips & Debugging

- If you get a confusing SyntaxError right after a variable name, check whether that name is actually a reserved keyword.
- Use str.isidentifier() to programmatically check if a string would make a valid Python identifier.
- Favor clear, descriptive identifiers from the very start, it is much easier than renaming things later across a large file.

> **Common mistake**
>
> Trying to use a word like list, type, or str as a variable name, these are not reserved keywords but are built-in function and type names, and using them as a variable name silently shadows the real built-in, causing confusing errors much later in the same program.

---

## 13. Summary

Knowing Python's reserved keywords, and the actual rules for valid identifiers, prevents confusing naming errors and helps you choose clear, valid names for everything you create in your programs.

- Keywords like if, class, and for have a fixed meaning and cannot be used as variable names.
- A valid identifier starts with a letter or underscore, and contains only letters, digits, and underscores after that.
- This closes out Module 1, having covered what Python is, installing it, the REPL, how it works internally, writing your first program, indentation, comments, and now keywords and identifiers, the complete foundation the rest of this course builds on.
