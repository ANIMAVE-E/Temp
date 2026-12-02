# Comparison Operators

*Python › Operators*

Source: https://algorithmxlr8.io/languages/python/module-3-operators/python-comparison-operators

The previous topic covered arithmetic operators, which produce a number. This topic covers comparison operators, which compare two values and always produce a boolean, True or False, exactly the type covered back in Module 2.

These operators are what make an if statement, covered in the next module, actually able to make a decision, checking whether one value is equal to, greater than, or less than another.

![Comparison Operators, compare two values, always producing True or False](images/python-comparison-operators/1786097268904-323421237.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> An HR system needed to check whether an employee was eligible for a specific insurance plan, available only to employees between 18 and 60 years old. Writing age >= 18 and age < 60 produced two clear boolean checks that could be combined directly, giving an instant, accurate eligibility answer for any employee's age entered into the system.

### 1.2 The business problem

> **The business problem**
>
> A program constantly needs to compare values against each other, is this age old enough, is this price too high, and needs a clean, reliable way to get a genuine yes or no answer.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Comparison operators let your program compare two values and get a genuine True or False answer, exactly the eligibility check this topic's HR example relies on.

---

## 2. Core Concepts

### 2.1 Equality with double equals

The double equals sign checks whether two values are equal, genuinely different from a single equals sign, which assigns a value, a distinction worth remembering carefully.

### 2.2 Not equal, greater than, less than

!= checks if two values are not equal, while >, =, and <= check greater than, less than, and their equal-to variants, exactly this topic's age eligibility check.

### 2.3 Comparing different types

Comparing two numbers, or two strings, works naturally, but comparing genuinely unrelated types, like a number to a string directly, either raises an error or gives a result that may not mean what you expect.

### 2.4 Chaining comparisons

Python allows a genuinely convenient shorthand, writing 18 <= age < 60 directly, instead of needing two entirely separate comparisons joined together.

| Operator | Meaning |
|---|---|
| == | Equal to |
| != | Not equal to |
| >, =, <= | Greater than, less than, and their equal-to variants |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, comparing values correctly**
>
> Identify the two values you genuinely want to compare.Choose the correct comparison operator for the question you are asking.Python evaluates the comparison into True or False immediately.Use that boolean result directly in an if statement or store it in a variable.

![Age at least 18 and age less than 60, both true, meaning working age](images/python-comparison-operators/1786097274308-893854081.png)

---

## 4. Architecture & System Design

### 4.1 Comparisons as the foundation of decisions

Every conditional statement and loop covered in the next two modules relies directly on a comparison operator to decide what your program should do next.

---

## 5. Examples

### 5.1 A simple example

Comparing two numbers with several different operators.

### 5.2 A slightly bigger example

Checking age eligibility using chained comparison, exactly this topic's HR example.

### 5.3 A real-world production example

> **Real-world production example**
>
> An online exam system compares a student's score against a passing threshold using a simple comparison operator, score >= 40, and that single boolean result determines whether the student passes, exactly the same technique this topic teaches, deciding something genuinely important for a real student.

---

## 6. Code Implementation

Here is the insurance eligibility check from this topic, worked out in code.

```python
age = 35

is_at_least_18 = age >= 18
is_under_60 = age < 60
is_eligible = 18 <= age < 60

print("At least 18:", is_at_least_18)
print("Under 60:", is_under_60)
print("Eligible using chained comparison:", is_eligible)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, comparison operators are core built-in Python syntax.
- if statements, covered in the next module, which use comparison results directly to control program flow.
- The bool type, from Module 2, the actual type every comparison produces.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Provides a clean, direct way to ask a yes-or-no question about your data.
- Chained comparisons, exactly this topic's eligibility example, make range checks genuinely concise.
- Works naturally and predictably across numbers and strings.

### 8.2 Limitations

- Confusing a single equals sign with a double equals sign is a genuinely common beginner mistake.
- Comparing values of very different types can raise an error or give a result that is genuinely easy to misunderstand.

### 8.3 Alternatives to consider

There is no real alternative for comparing values, this is the standard, direct way every programming language handles it, the key skill is choosing the correct operator for the exact question being asked.

---

## 9. Best Practices

- Double check you are using == for comparison and = for assignment, they look similar but do genuinely different things.
- Use chained comparisons, like 18 <= age < 60, for a range check instead of two separate and-joined comparisons.
- Be careful comparing floats for exact equality, exactly Module 2's precision warning, due to potential tiny rounding differences.

---

## 10. Real Company Usage

Every eligibility check across real systems, insurance, loans, exams, exactly this topic's examples, relies on comparison operators to make the actual yes-or-no decision.

E-commerce platforms use comparisons constantly for discount thresholds, checking if a cart total genuinely exceeds a certain amount before applying free shipping.

Validation systems across nearly every application use comparisons to confirm input values, like an age or a price, fall within an expected, acceptable range.

---

## 11. Hands-on Project

Let us build a small program checking whether a person qualifies for a student discount, based on both their age and their student status.

```python
age = 21
is_student = True
ticket_price = 500

qualifies_by_age = age <= 25
qualifies_for_discount = qualifies_by_age and is_student

print("Qualifies by age:", qualifies_by_age)
print("Is a student:", is_student)
print("Qualifies for student discount:", qualifies_for_discount)

if qualifies_for_discount:
    final_price = ticket_price * 0.5
else:
    final_price = ticket_price

print("Final ticket price:", final_price)
```

This program uses the and keyword briefly, covered fully in the next topic, but you can already see how a comparison operator produces the exact boolean needed to make a real, meaningful decision about a ticket price.

---

## 12. Production Tips & Debugging

- If your if statement never behaves as expected, double check you used == and not a single =.
- Print the result of a comparison directly while debugging, confirming it evaluates to exactly what you expect.
- Use chained comparisons for range checks, they are both more concise and less error-prone than two separate comparisons.

> **Common mistake**
>
> Writing if age = 18 instead of if age == 18, which is actually a SyntaxError in Python, since a single equals sign is reserved for assignment and cannot appear directly inside an if statement's condition.

---

## 13. Summary

Comparison operators let your program compare two values and get a genuine True or False answer, exactly the eligibility check this topic's HR example relies on.

- ==, !=, >, =, and <= cover every common comparison need.
- Chained comparisons, like 18 <= age < 60, offer a genuinely concise way to check a range.
- The next topic covers logical operators, used to combine several comparisons together into one larger decision.
