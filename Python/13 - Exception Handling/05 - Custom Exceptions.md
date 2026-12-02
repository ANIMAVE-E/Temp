# Custom Exceptions

*Python › Exception Handling*

Source: https://algorithmxlr8.io/languages/python/module-13-exception-handling/python-custom-exceptions

The previous topic used raise ValueError(...) for a genuinely invalid discount. But ValueError is genuinely generic, it could mean nearly anything went wrong. This topic covers custom exceptions, letting you define your own, genuinely specific exception type, exactly like InsufficientFundsError, briefly previewed in the previous topic.

This is a genuinely small step in code, using Module 14's class syntax briefly ahead of that module's full coverage, but it produces real, meaningful clarity for anyone reading or catching your errors.

![A Custom Exception, your own genuinely specific error type, beyond Python built-in generic ones](images/python-custom-exceptions/1786102883305-455235926.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A banking application's withdraw() function, from the previous topic, raised a generic ValueError for both a genuinely negative amount and genuinely insufficient funds, making it genuinely impossible for calling code to distinguish and respond differently to each specific problem. Defining class InsufficientFundsError(Exception): and raising that specifically for the funds case let calling code catch except InsufficientFundsError: separately from a genuinely different, generic except ValueError:, responding to each precisely.

### 1.2 The business problem

> **The business problem**
>
> Using Python's generic built-in exception types for every genuinely different kind of application-specific problem makes it genuinely hard for calling code to distinguish and respond to each one differently.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A custom exception gives you your own genuinely specific, named error type, exactly the InsufficientFundsError fix in this topic's real-life example, letting calling code distinguish and respond to it precisely.

---

## 2. Core Concepts

### 2.1 Defining a custom exception class

class InsufficientFundsError(Exception): pass creates a genuinely new exception type, inheriting from Python's base Exception class, a brief preview of Module 14's class and inheritance concepts covered fully soon.

### 2.2 Raising and catching it by name

raise InsufficientFundsError("message") and except InsufficientFundsError: both work exactly like any built-in exception, since your custom class genuinely is a real exception type once defined.

### 2.3 A clear naming convention

Python convention genuinely names exception classes ending in Error, exactly InsufficientFundsError, making them immediately recognizable as exception types wherever they appear in code.

### 2.4 Adding genuinely custom data

A custom exception class can store genuinely extra information, like the exact shortfall amount, accessible later when the exception is caught, something a plain built-in exception cannot offer.

| Approach | Specificity |
|---|---|
| Generic ValueError, previous topic | Could mean genuinely anything went wrong |
| Custom InsufficientFundsError, this topic | Genuinely precise, immediately clear meaning |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating and using a custom exception**
>
> Identify a genuinely application-specific problem that deserves its own, distinct name.Define a class inheriting from Exception, a brief preview of Module 14.Raise it exactly like any built-in exception, from earlier in this module.Catch it specifically by name, letting calling code respond to exactly that problem.

![A custom InsufficientFundsError class inheriting from Exception, genuinely catchable by its own specific name](images/python-custom-exceptions/1786102885898-371055360.png)

---

## 4. Architecture & System Design

### 4.1 Custom exceptions as a genuine application vocabulary

A well-designed set of custom exceptions genuinely forms a real, meaningful vocabulary for your specific application's failure modes, letting error handling read almost like plain English describing exactly what went wrong.

---

## 5. Examples

### 5.1 A simple example

Defining and raising a simple custom exception with no extra data.

### 5.2 A slightly bigger example

The InsufficientFundsError fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A web application defines custom exceptions like UserNotFoundError and InvalidTokenError, letting its API layer catch each one specifically and return a genuinely correct, distinct HTTP status code and message for exactly that situation, rather than a single generic error response for every possible failure.

---

## 6. Code Implementation

Here is the InsufficientFundsError fix example from this topic, worked out fully in code.

```python
class InsufficientFundsError(Exception):
    pass

def withdraw(balance, amount):
    if amount <= 0:
        raise ValueError("Withdrawal amount must be positive")
    if amount > balance:
        raise InsufficientFundsError(f"Cannot withdraw {amount}, balance is only {balance}")
    return balance - amount

try:
    withdraw(1000, 5000)
except InsufficientFundsError as e:
    print(f"Insufficient funds: {e}")
except ValueError as e:
    print(f"Invalid amount: {e}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, custom exceptions use Module 14's basic class syntax, briefly previewed here.
- Python's built-in Exception class, the genuine base every custom exception inherits from.
- The exception hierarchy, covered in the next topic, explaining exactly how custom and built-in exceptions genuinely relate.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives calling code a genuinely precise way to distinguish and respond to a specific problem, exactly this topic's core fix.
- Makes error-handling code read almost like plain English, exactly this topic's architecture point.
- Can carry genuinely custom data relevant to the specific failure, beyond a plain built-in exception.

### 8.2 Limitations

- Defining a genuinely new exception class for every minor variation can add real, unnecessary complexity.
- Requires Module 14's class syntax, a brief preview here before that module's full, proper coverage.

### 8.3 Alternatives to consider

For a genuinely simple, one-off error that will never need distinct handling, a built-in exception type, from earlier in this module, remains sufficient without needing a custom class.

---

## 9. Best Practices

- Define a custom exception specifically when calling code genuinely needs to distinguish and respond to it separately.
- Follow the Error naming convention, exactly this topic's InsufficientFundsError, for immediate recognizability.
- Keep a custom exception's definition simple, adding genuinely custom data only when it will actually be used.

---

## 10. Real Company Usage

Web applications and APIs, exactly this topic's production example, define custom exceptions extensively to map cleanly onto distinct, specific HTTP error responses.

Financial systems, exactly this topic's core banking example, use custom exceptions like InsufficientFundsError to make error handling genuinely precise and unambiguous.

Large codebases commonly maintain a small, well-organized hierarchy of custom exceptions specific to their own application domain and genuine failure modes.

---

## 11. Hands-on Project

Let us build a small program validating a product order, using two genuinely distinct custom exceptions for two genuinely different problems.

```python
class OutOfStockError(Exception):
    pass

class InvalidQuantityError(Exception):
    pass

inventory = {"Laptop": 5, "Mouse": 0, "Keyboard": 12}

def place_order(product, quantity):
    if quantity <= 0:
        raise InvalidQuantityError(f"Quantity must be positive, got {quantity}")
    available = inventory.get(product, 0)
    if quantity > available:
        raise OutOfStockError(f"Only {available} units of {product} available, requested {quantity}")
    inventory[product] -= quantity
    return f"Order placed: {quantity} x {product}"

orders = [("Laptop", 2), ("Mouse", 1), ("Keyboard", -3)]

for product, quantity in orders:
    try:
        result = place_order(product, quantity)
        print(result)
    except OutOfStockError as e:
        print(f"Out of stock: {e}")
    except InvalidQuantityError as e:
        print(f"Invalid quantity: {e}")
```

Run this program and see two genuinely distinct custom exceptions, OutOfStockError and InvalidQuantityError, each caught and handled with its own specific, accurate message, exactly the clear, precise error vocabulary this topic's custom exceptions establish for a real, meaningful application scenario.

---

## 12. Production Tips & Debugging

- Define a custom exception only when calling code genuinely benefits from distinguishing it from other errors.
- Follow the Error naming suffix convention consistently, exactly this topic's two examples.
- Keep related custom exceptions organized together, the next topic covers structuring them into a genuine hierarchy.

> **Common mistake**
>
> Defining too many, overly granular custom exception classes for genuinely minor variations of the same underlying problem, adding real complexity without any calling code actually needing to distinguish between them separately.

---

## 13. Summary

A custom exception gives you your own genuinely specific, named error type, exactly the InsufficientFundsError fix in this topic's real-life example, letting calling code distinguish and respond to it precisely.

- Defined with class YourError(Exception): pass, a brief preview of Module 14's class syntax.
- Raised and caught exactly like any built-in exception, once defined.
- The next topic covers the exception hierarchy, explaining exactly how Python's built-in exceptions, and your own custom ones, genuinely relate to each other.
