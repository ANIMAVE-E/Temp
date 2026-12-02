# Booleans

*Python › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-booleans

The previous topics covered numbers and strings. This topic covers booleans, a genuinely simple type with only two possible values, True or False, but one that becomes essential the moment your program needs to make a decision.

Booleans might look small, but they are the foundation behind every if statement, every loop condition, and every comparison you will write throughout the rest of this course.

![A boolean, only two values, True or False, driving every decision in your code](images/python-booleans/1786096780071-858160392.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> An online store needed to know whether a customer's order qualified for free shipping, based on whether the total was above a certain amount. Writing order_total > 500 produces a boolean, either True or False, that the rest of the program could then use directly to decide whether to apply free shipping, no complicated logic needed.

### 1.2 The business problem

> **The business problem**
>
> A program constantly needs to answer yes-or-no questions, is this order eligible, is this user logged in, and needs a clean, simple type to represent that answer.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A boolean gives your program a clean, simple way to represent a yes-or-no answer, forming the foundation for every decision your code will ever make.

---

## 2. Core Concepts

### 2.1 True and False, the only two values

Python's bool type has exactly two possible values, True and False, both written with a capital first letter, exactly as Python expects them.

### 2.2 Comparisons produce booleans

Comparing two values, like 5 > 3 or age == 18, produces a boolean result automatically, exactly this topic's free-shipping example.

### 2.3 Booleans are technically numbers too

Under the hood, True behaves like the number 1 and False behaves like 0, meaning you can even use them in math, though this is rarely done in everyday code.

### 2.4 Truthiness of other values

Python treats many non-boolean values as True or False in a boolean context, an empty string or the number 0 is treated as False, while most other values are treated as True.

| Comparison Operator | Meaning |
|---|---|
| == | Equal to |
| != | Not equal to |
| >, =, <= | Greater than, less than, and their equal variants |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, working with booleans**
>
> Write a comparison, like order_total > 500, to ask a yes-or-no question.Python evaluates it immediately into either True or False.Store that result in a variable, or use it directly in an if statement.Use the resulting boolean to control what your program does next.

![5 > 3 evaluated, resulting in True](images/python-booleans/1786096782250-306523128.png)

---

## 4. Architecture & System Design

### 4.1 Booleans as the foundation of decision-making

Every conditional statement and loop condition covered later in this course, in Modules 5 and 6, ultimately relies on a boolean value to decide what happens next in your program.

---

## 5. Examples

### 5.1 A simple example

Storing a plain True or False value directly in a variable.

### 5.2 A slightly bigger example

Using a comparison to determine free shipping eligibility, exactly this topic's real-life example.

### 5.3 A real-world production example

> **Real-world production example**
>
> A login system checks whether a user's entered password matches their stored password, producing a boolean that directly determines whether they are allowed into their account, exactly the same comparison-to-boolean pattern this topic teaches, applied to something as critical as account security.

---

## 6. Code Implementation

Here is the free shipping example from this topic, along with a plain boolean variable.

```python
is_available = True
print(is_available)

order_total = 650
qualifies_for_free_shipping = order_total > 500
print("Qualifies for free shipping:", qualifies_for_free_shipping)

age = 17
is_adult = age >= 18
print("Is adult:", is_adult)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, bool is a core built-in Python type.
- The built-in bool() function, which converts other values into their boolean truthiness.
- Comparison and logical operators, covered in the upcoming Module 3 on operators, which produce and combine boolean values.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives a genuinely simple, clean way to represent a yes-or-no answer in your code.
- Comparisons produce booleans automatically, with no extra conversion step needed.
- Forms the direct foundation for every conditional and loop you will write in this course.

### 8.2 Limitations

- Treating True and False as numbers, while technically valid, can make code confusing if overused.
- Python's truthiness rules for non-boolean values can surprise a beginner if not learned carefully.

### 8.3 Alternatives to consider

There is no real alternative to booleans for representing a yes-or-no answer, they are the standard, universally understood way to do it across nearly every programming language.

---

## 9. Best Practices

- Give a boolean variable a name that reads like a yes-or-no question, like is_adult or has_permission.
- Avoid comparing a boolean to True or False explicitly, like if is_adult == True, simply write if is_adult.
- Use comparisons directly in an if statement rather than always storing the result in a separate variable first.

---

## 10. Real Company Usage

Every login and authentication system, exactly this topic's real-world example, relies on a boolean to decide whether access is granted.

E-commerce platforms use boolean checks constantly, for shipping eligibility, discount eligibility, and stock availability, exactly this topic's free-shipping pattern applied across dozens of business rules.

Feature flag systems, used by many companies to gradually roll out new features, are fundamentally built on booleans deciding whether a given user sees the new feature or not.

---

## 11. Hands-on Project

Let us build a small program checking several eligibility conditions for a loan application, using booleans throughout.

```python
applicant_age = 28
monthly_income = 45000
has_existing_loan = False

is_age_eligible = applicant_age >= 21
has_sufficient_income = monthly_income >= 25000
no_existing_debt = has_existing_loan == False

print("Age eligible:", is_age_eligible)
print("Sufficient income:", has_sufficient_income)
print("No existing debt:", no_existing_debt)

fully_eligible = is_age_eligible and has_sufficient_income and no_existing_debt
print("Fully eligible for loan:", fully_eligible)
```

Run this program to see how several individual boolean checks combine into one final eligibility decision. The and keyword used here is covered in full detail in the next module, but you can already see how naturally booleans chain together to represent a real, multi-part decision.

---

## 12. Production Tips & Debugging

- Write comparisons directly rather than comparing a boolean to True or False, if is_valid reads more cleanly than if is_valid == True.
- Remember that 0, an empty string, and None are all treated as False in a boolean context, a detail worth testing carefully.
- Use bool() to explicitly check how Python would treat any value's truthiness if you are ever unsure.

> **Common mistake**
>
> Writing if is_logged_in == True instead of simply if is_logged_in, both work identically but the second is considered cleaner, more idiomatic Python that experienced developers immediately recognize and prefer.

---

## 13. Summary

A boolean gives your program a clean, simple way to represent a yes-or-no answer, forming the foundation for every decision your code will ever make.

- True and False are the only two boolean values, produced automatically by comparisons.
- Booleans drive every conditional statement and loop covered later in this course.
- The next topic covers None, Python's special type for representing the deliberate absence of a value.
