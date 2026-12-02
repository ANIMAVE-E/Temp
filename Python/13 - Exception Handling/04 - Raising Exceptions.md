# Raising Exceptions

*Python › Exception Handling*

Source: https://algorithmxlr8.io/languages/python/module-13-exception-handling/python-raising-exceptions

Every exception this module has covered so far has been something Python itself raised automatically, a ValueError from int(), a KeyError from a missing dictionary key. This topic covers raise, letting your own code deliberately signal that something has genuinely gone wrong, on your own terms, rather than waiting for Python to eventually fail on its own.

This is exactly how you build genuinely robust functions that catch a real problem early and clearly, rather than letting invalid data silently propagate deeper into your program before eventually causing a genuinely confusing failure somewhere else entirely.

![raise, your code deliberately signals a genuine problem, not waiting for Python to fail first](images/python-raising-exceptions/1786102822997-201267307.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer's function calculating a discount accepted a genuinely negative discount percentage without any check at all, silently producing a nonsensical result, a genuinely higher final price instead of a lower one, with no error anywhere to signal something was wrong. Adding if discount_percent < 0: raise ValueError("Discount cannot be negative") caught the genuinely invalid input immediately and clearly, exactly where the actual mistake occurred, rather than letting a confusing, wrong result silently continue through the rest of the program.

### 1.2 The business problem

> **The business problem**
>
> A function that silently accepts genuinely invalid input and produces a nonsensical result, with no error raised anywhere, makes a real bug genuinely hard to trace back to its actual root cause.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> raise lets your own code deliberately signal that something is genuinely wrong, exactly the negative discount check in this topic's real-life example, catching a real problem immediately rather than letting it silently propagate.

---

## 2. Core Concepts

### 2.1 The raise keyword

raise ExceptionType("a genuinely clear message") immediately stops the current function and signals an error, exactly like any built-in exception Python itself might raise, from Module 3 or 4.

### 2.2 Choosing the right exception type

Python has many built-in exception types genuinely suited to different situations, ValueError for a genuinely invalid value, TypeError for a genuinely wrong type, choosing accurately helps whoever catches it respond appropriately.

### 2.3 A genuinely clear, helpful message

The message passed to raise should genuinely explain what specifically went wrong, exactly this topic's "Discount cannot be negative," helping whoever encounters the error understand and fix it quickly.

### 2.4 Re-raising an exception

A bare raise inside an except block, with no new exception specified, re-raises the genuinely original exception, useful when you want to log it but still let it propagate further up.

| Situation | Exception Type |
|---|---|
| A genuinely invalid value | ValueError |
| A genuinely wrong type | TypeError |
| A genuinely missing key | KeyError |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, raising an exception deliberately**
>
> Identify a genuinely invalid condition your function should never silently accept.Check for it explicitly with an if statement, from Module 5.Call raise with the most accurate exception type and a genuinely clear message.Trust that whoever calls your function will genuinely see and can handle this error.

![A function checking a condition, raising an error if genuinely invalid, continuing normally if genuinely valid](images/python-raising-exceptions/1786102825581-306843434.png)

---

## 4. Architecture & System Design

### 4.1 raise as genuine input validation

Raising exceptions deliberately at a function's boundary, exactly this topic's discount example, is a genuine form of input validation, catching a real problem at its true source rather than letting it silently corrupt data deeper in the program.

---

## 5. Examples

### 5.1 A simple example

A function raising a ValueError for a genuinely negative input.

### 5.2 A slightly bigger example

The negative discount check from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A banking withdrawal function raises a genuine InsufficientFundsError, covered as a custom exception in the next topic, the moment a requested withdrawal exceeds the actual account balance, stopping the transaction immediately and clearly rather than allowing a genuinely negative balance to silently occur.

---

## 6. Code Implementation

Here is the negative discount check example from this topic, worked out fully in code.

```python
def apply_discount(price, discount_percent):
    if discount_percent < 0:
        raise ValueError("Discount cannot be negative")
    if discount_percent > 100:
        raise ValueError("Discount cannot exceed 100 percent")

    return price * (1 - discount_percent / 100)

print(apply_discount(1000, 20))

try:
    apply_discount(1000, -10)
except ValueError as e:
    print(f"Error: {e}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, raise is a core built-in Python keyword.
- Module 13's earlier try-except topics, the standard way any code calling your function should genuinely handle a raised exception.
- Custom exceptions, covered in the next topic, letting you define your own genuinely specific exception types.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches genuinely invalid input immediately, exactly this topic's discount example, rather than letting it propagate.
- Gives a genuinely clear, specific error message pinpointing exactly what went wrong.
- Lets calling code decide how to genuinely respond, using try-except from earlier in this module.

### 8.2 Limitations

- Overusing raise for genuinely minor, recoverable situations can make a function feel overly strict.
- A genuinely unclear or vague error message defeats much of raise's real benefit.

### 8.3 Alternatives to consider

For a genuinely minor issue where a sensible default or a simple return value would suffice, raising an exception may be more disruptive than genuinely necessary, reserve it for real, meaningful problems.

---

## 9. Best Practices

- Validate input at a function's boundary, exactly this topic's discount check, catching problems at their true source.
- Choose the most accurate built-in exception type available, ValueError, TypeError, and so on.
- Write a genuinely clear, specific message explaining exactly what went wrong and why.

---

## 10. Real Company Usage

Financial systems, exactly this topic's banking example, raise exceptions deliberately and immediately the moment a genuinely invalid transaction is attempted.

API and library code across the Python ecosystem raises exceptions at genuine input validation boundaries, exactly this topic's discount check, giving callers clear, immediate feedback.

Code review at professional companies commonly checks that a function validates its genuinely important inputs and raises clear, appropriate exceptions rather than silently accepting bad data.

---

## 11. Hands-on Project

Let us build a small program validating and processing bank withdrawal requests, raising clear exceptions for genuinely invalid scenarios.

```python
def withdraw(balance, amount):
    if amount <= 0:
        raise ValueError("Withdrawal amount must be positive")
    if amount > balance:
        raise ValueError(f"Insufficient funds: balance is {balance}, requested {amount}")

    return balance - amount

account_balance = 5000

test_amounts = [1000, -50, 10000, 2500]

for amount in test_amounts:
    try:
        account_balance = withdraw(account_balance, amount)
        print(f"Withdrew {amount}. New balance: {account_balance}")
    except ValueError as e:
        print(f"Withdrawal of {amount} failed: {e}")
```

Run this program and see raise combined with try-except from earlier in this module working together completely, each genuinely invalid withdrawal attempt caught immediately with a clear, specific error message, while every genuinely valid one correctly updates the account balance, exactly the robust, defensive pattern this topic's raise keyword establishes.

---

## 12. Production Tips & Debugging

- Validate genuinely important inputs at a function's very start, raising immediately rather than letting bad data proceed.
- Choose the most accurate exception type, helping whoever catches it respond appropriately.
- Write error messages that genuinely explain both what went wrong and why, not just a generic failure notice.

> **Common mistake**
>
> Silently returning None or a sentinel value instead of raising a genuine exception when a function receives clearly invalid input, letting the actual problem surface much later and far less clearly, deep inside a completely different, unrelated part of the program.

---

## 13. Summary

raise lets your own code deliberately signal that something is genuinely wrong, exactly the negative discount check in this topic's real-life example, catching a real problem immediately rather than letting it silently propagate.

- raise ExceptionType("message") stops the function immediately with a genuinely clear signal.
- Validating input at a function's boundary catches real problems at their true source.
- The next topic covers custom exceptions, letting you define your own genuinely specific exception types beyond Python's built-in ones.
