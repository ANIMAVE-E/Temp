# Introduction to Regular Expressions

*Python › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/python/module-12-strings-deep-dive/python-introduction-to-regular-expressions

This closing topic of Module 12 introduces regular expressions, often called regex, a genuinely powerful, specialized language for describing patterns in text, going far beyond what this module's earlier string methods, like .startswith() or in, can express.

This is deliberately just an introduction, regex is a genuinely deep topic on its own, but this gives you real, practical fluency with the most common, everyday patterns you will actually encounter.

![Regular Expressions, pattern matching far beyond in and find, genuinely powerful text validation](images/python-introduction-to-regular-expressions/1786102540413-72496747.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer validating email addresses with this module's earlier .count("@") == 1 check found it genuinely accepted clearly invalid input like "@@invalid" or "test@" with nothing after the @ sign. Using a regular expression, re.match(r"^[\w.-]+@[\w.-]+\.\w+$", email), described the genuine shape of a valid email address precisely, correctly rejecting malformed input the earlier, simpler check could never catch.

### 1.2 The business problem

> **The business problem**
>
> This module's earlier string methods can check for simple, exact things, but genuinely cannot describe a more complex pattern, like "a valid email format" or "a valid phone number," which requires matching an entire genuine shape, not just one fixed piece of text.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Regular expressions let you describe and match a genuine pattern's shape, exactly the precise email validation in this topic's real-life example, something this module's simpler string methods alone cannot achieve.

---

## 2. Core Concepts

### 2.1 The re module

Python's built-in re module provides regular expression support, genuinely needing an import re before any of its functions can be used.

### 2.2 Basic pattern symbols

\d matches any digit, \w matches any letter, digit, or underscore, + means one or more of the preceding pattern, and * means zero or more, the genuine core building blocks of most patterns.

### 2.3 re.match() and re.search()

re.match() checks if a pattern matches from the genuine start of a string, re.search() finds a genuine match anywhere within it, both returning a match object if successful, or None if not.

### 2.4 Always use raw strings for patterns

Exactly the previous topic's lesson, a regex pattern should almost always be written as a raw string, r"...", since patterns genuinely use backslashes constantly for their own special meaning.

| Symbol | Matches |
|---|---|
| \d | Any single digit |
| \w | Any letter, digit, or underscore |
| + | One or more of the preceding pattern |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using regular expressions**
>
> Import the re module first.Write your pattern as a raw string, exactly the previous topic's guidance.Use re.match() or re.search() to test it against real input.Check if the result is genuinely None, meaning no match was found, or a real match object.

![A pattern describing the shape of valid text, checked against real input, resulting in a match or no match](images/python-introduction-to-regular-expressions/1786102543654-875612580.png)

---

## 4. Architecture & System Design

### 4.1 Regex as a genuine validation and extraction tool

Regular expressions fit naturally wherever real input needs to be validated against a genuine format, or where a specific piece needs to be extracted from text following a predictable, describable pattern.

---

## 5. Examples

### 5.1 A simple example

Matching a simple pattern of exactly three digits against several test strings.

### 5.2 A slightly bigger example

The precise email validation from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A form validation system checks whether a submitted Indian phone number matches the pattern r"^[6-9]\d{9}$", confirming it is exactly ten digits starting with 6 through 9, a genuinely precise validation rule this module's earlier .isdigit() check alone could never fully express.

---

## 6. Code Implementation

Here is the precise email validation example from this topic, worked out fully in code.

```python
import re

email_pattern = r"^[\w.-]+@[\w.-]+\.\w+$"

test_emails = ["priya@example.com", "invalid@", "@@invalid", "rohan.k@company.co.in"]

for email in test_emails:
    if re.match(email_pattern, email):
        print(f"Valid: {email}")
    else:
        print(f"Invalid: {email}")
```

---

## 7. Libraries & Ecosystem

- re, Python's built-in module for regular expression support, no external installation needed.
- Raw strings, from the previous topic, genuinely essential for writing correct regex patterns.
- Online regex testers, useful tools for genuinely visualizing and testing a pattern before using it in real code.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Describes and matches a genuine pattern's shape, exactly this topic's precise email validation example.
- Genuinely powerful and widely used across nearly every programming language, a transferable, valuable skill.
- Can both validate and extract specific pieces of text matching a described pattern.

### 8.2 Limitations

- Genuinely harder to read than this module's simpler string methods, a real learning curve worth investing in carefully.
- An overly complex pattern can become genuinely difficult to debug or modify later.

### 8.3 Alternatives to consider

For a genuinely simple check, like whether text starts with a specific word, this module's earlier string methods remain simpler and more readable than reaching for a full regex pattern.

---

## 9. Best Practices

- Always write regex patterns as raw strings, exactly the previous topic's guidance.
- Reserve regex for genuinely pattern-based validation, not simple, exact-text checks better handled by this module's string methods.
- Test a pattern against several genuinely varied real and invalid inputs before trusting it in production.

---

## 10. Real Company Usage

Form validation systems across nearly every real web application, exactly this topic's phone number example, rely on regex for precise, format-based input validation.

Log analysis and text processing tools use regex extensively to extract specific pieces of information from genuinely large, unstructured text files.

Data cleaning pipelines commonly use regex to identify and correct malformed entries that this module's simpler string methods alone could not reliably catch.

---

## 11. Hands-on Project

Let us build a small program validating Indian phone numbers and extracting all numbers found within a longer piece of text.

```python
import re

phone_pattern = r"^[6-9]\d{9}$"

test_numbers = ["9876543210", "1234567890", "98765432", "8123456789"]

print("Phone number validation:")
for number in test_numbers:
    status = "Valid" if re.match(phone_pattern, number) else "Invalid"
    print(f"{number}: {status}")

text = "Call Priya at 9876543210 or Rohan at 8123456789 for details."
found_numbers = re.findall(r"\b[6-9]\d{9}\b", text)
print(f"\nPhone numbers found in text: {found_numbers}")
```

Run this program to see regex doing exactly what this module's simpler methods could not, precisely validating a specific numeric format and extracting every genuinely matching phone number directly from a longer sentence, exactly the kind of practical, format-aware text processing this topic's introduction to regular expressions makes possible.

---

## 12. Production Tips & Debugging

- Always use raw strings for regex patterns, avoiding the previous topic's backslash-corruption issue entirely.
- Test a pattern against genuinely varied valid and invalid examples before trusting it in production code.
- Start with this module's simpler string methods, reaching for regex specifically once genuine pattern matching is needed.

> **Common mistake**
>
> Writing a regex pattern as a normal string instead of a raw string, causing Python's own escape character interpretation, from the previous topic, to silently corrupt special regex sequences like \d or \w before the re module ever even sees the intended pattern.

---

## 13. Summary

Regular expressions let you describe and match a genuine pattern's shape, exactly the precise email validation in this topic's real-life example, something this module's simpler string methods alone cannot achieve.

- The re module, combined with raw string patterns from the previous topic, is genuinely essential for correct regex usage.
- Reserve regex for genuine pattern-based validation, using this module's simpler string methods for exact, straightforward checks.
- This closes out Module 12 on Strings Deep Dive, having covered methods, slicing, split and join, formatting, escape characters, and now regular expressions. The next module covers exception handling, letting your programs respond gracefully to genuinely unexpected errors rather than crashing.
