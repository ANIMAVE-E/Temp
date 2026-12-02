# Writing Defensive Code

*Python › Error Handling and Debugging*

Source: https://algorithmxlr8.io/languages/python/module-22-error-handling-and-debugging/python-writing-defensive-code

This module's four previous topics, logging, assertions, pdb, and common exception types, all genuinely help after something goes wrong, reacting to a real problem. A Coimbatore textile mill's quality control station genuinely does not wait for a defective bolt to reach a customer before acting, it genuinely checks every single measurement right at the entrance, before that bolt is allowed to proceed any further into the real production line at all. Defensive code genuinely does the same thing, checking real inputs before using them, preventing an error rather than merely reacting to one.

This final topic in Module 22 covers writing defensive code, genuinely combining Module 13's exceptions, this module's assert and common exception types, into one real, practical habit of code that expects things to genuinely go wrong and prepares for it in advance.

![check inputs before using them, genuinely prevents an error rather than reacting to one, combines everything this module has covered together](images/python-writing-defensive-code/1786106930099-903956108.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill's quality control station genuinely checks every single bolt's measurement right at the entrance of the production line, before it is ever allowed to proceed any further, rather than genuinely waiting for a defective bolt to reach an actual customer before anyone notices a real problem. def process_order(order): if "quantity" not in order or order["quantity"] <= 0: return "Invalid order" genuinely does the exact same thing, checking real input at the very front door, before the rest of the function ever trusts it.

### 1.2 The business problem

> **The business problem**
>
> A function genuinely trusting its real input without checking it first can crash deep inside its own logic, exactly this module's previous topic's common exception types, far from the actual real, root cause.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Defensive code genuinely checks real input before using it, exactly the textile mill's quality control station at the production line's entrance, preventing an error rather than merely reacting to one after it has already happened.

---

## 2. Core Concepts

### 2.1 Validate genuinely early, at the real front door

Checking a function's real inputs at the very top, before any real processing begins, genuinely catches a problem at its actual source, exactly the quality control station's entrance check.

### 2.2 Fail genuinely fast and clearly

Returning or raising immediately once genuinely invalid input is detected, exactly this module's previous topic's raise and assert, avoids letting bad data travel further into real, deeper logic.

### 2.3 Never genuinely trust external real input

Data from a real user, a file, from Module 18, or an API, from Module 17's pip topic, should genuinely always be validated, unlike data a function itself already computed internally.

### 2.4 Combine genuinely every tool from this module

Defensive code genuinely uses Module 13's raise for expected real failures, this module's assert for internal sanity checks, and logging to genuinely record what actually happened, all together.

| Defensive Habit | Genuine Tool From This Module Or Earlier |
|---|---|
| Reject invalid real user input | Module 13's raise with a clear exception |
| Catch a genuinely impossible internal state | This module's assert |
| Record what genuinely happened | This module's logging |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a genuinely defensive function**
>
> List every genuine assumption the function makes about its real input.Check each one explicitly at the very top, exactly the quality control station's entrance.Raise a clear, real exception, Module 13, or log a warning, this module's earlier topic, the instant something fails.Only genuinely proceed to the real core logic once every input has actually been validated.

![validate first then process, genuinely catches bad data at the real front door, the rest of the function trusts genuinely clean input](images/python-writing-defensive-code/1786106932308-905280010.png)

---

## 4. Architecture & System Design

### 4.1 A quality gate, genuinely at every real boundary

Defensive code genuinely places a real quality gate at every boundary where external, untrusted data enters a system, exactly the textile mill's entrance check, keeping the real, internal logic simple and trustworthy once past it.

---

## 5. Examples

### 5.1 A simple example

A genuinely non-defensive function crashing on bad input, then rewritten defensively to reject it cleanly instead.

### 5.2 A slightly bigger example

A function combining Module 13's raise for expected failures and this module's assert for a genuinely impossible internal state, side by side.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile mill's order-processing system genuinely validates every incoming order at the real front door, exactly this topic's core idea, rejecting a genuinely missing quantity or an invalid color before that order is ever allowed to reach the real production line.

---

## 6. Code Implementation

Here is the textile mill's defensive order processing from this topic's production example, worked out fully in code.

```python
import logging

logging.basicConfig(level=logging.WARNING, format="%(levelname)s - %(message)s")
logger = logging.getLogger(__name__)

VALID_COLORS = {"Red", "Blue", "Green", "White", "Black"}

def process_order(order):
    if "quantity" not in order:
        raise ValueError("Order must include a quantity")
    if not isinstance(order["quantity"], int) or order["quantity"] <= 0:
        raise ValueError(f"Quantity must be a positive integer, got {order.get('quantity')}")
    if order.get("color") not in VALID_COLORS:
        logger.warning(f"Unrecognized color: {order.get('color')}")
        raise ValueError(f"Color must be one of {VALID_COLORS}")

    assert order["quantity"] < 100000, "Quantity impossibly high, likely a data error"

    return f"Order confirmed: {order['quantity']} meters of {order['color']}"

print(process_order({"quantity": 50, "color": "Blue"}))

try:
    process_order({"quantity": -5, "color": "Blue"})
except ValueError as e:
    print(f"Rejected: {e}")

try:
    process_order({"quantity": 50, "color": "Purple"})
except ValueError as e:
    print(f"Rejected: {e}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, defensive coding is genuinely a practice, not a separate tool, built from features already covered.
- Module 13's exception handling, this module's logging, assertions, and common exception types, all combined here directly.
- Module 24's testing, defensively written code is genuinely far easier to test, since its real boundaries are already clearly defined.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches a genuinely invalid input at the real front door, exactly the textile mill's quality control station, rather than deep inside complex logic.
- Makes a function's genuine assumptions explicit and visible, rather than silently implied.
- Combines every tool from this module into one genuinely practical, real habit.

### 8.2 Limitations

- Genuinely adds extra code at the top of every function, worth balancing against how trusted the real input source actually is.
- Overly defensive checks on data already validated elsewhere can genuinely become real, unnecessary duplication.

### 8.3 Alternatives to consider

For a function genuinely only ever called internally with already-validated data, exactly a private helper, extensive defensive checks add real, unnecessary weight.

---

## 9. Best Practices

- Validate genuinely at every real boundary where external, untrusted data enters, exactly user input, a file, or an API response.
- Fail genuinely fast and clearly, exactly this topic's raise with a specific, helpful message.
- Trust already-validated internal real data, avoiding genuinely unnecessary, repeated defensive checks deep inside a system.

---

## 10. Real Company Usage

Every genuinely real, production API and service validates incoming real data at its own boundary, exactly this topic's order-processing example, before trusting it anywhere further inside the system.

Security incidents at genuinely real companies frequently trace back to a genuinely missing defensive check at exactly one, single real boundary that was trusted without validation.

---

## 11. Hands-on Project

Let us build a small, genuinely defensive student registration function, combining every tool from this module.

```python
import logging

logging.basicConfig(level=logging.WARNING, format="%(levelname)s - %(message)s")
logger = logging.getLogger(__name__)

def register_student(name, age, email):
    if not name or not isinstance(name, str):
        raise ValueError("Name must be a non-empty string")
    if not isinstance(age, int) or not (5 <= age <= 25):
        raise ValueError(f"Age must be between 5 and 25, got {age}")
    if "@" not in email:
        logger.warning(f"Suspicious email format: {email}")
        raise ValueError(f"Invalid email format: {email}")

    assert len(name) < 100, "Name impossibly long, likely a data error"

    return f"Registered {name}, age {age}, email {email}"

print(register_student("Ananya", 16, "ananya@example.com"))

try:
    register_student("", 16, "ananya@example.com")
except ValueError as e:
    print(f"Rejected: {e}")

try:
    register_student("Ravi", 30, "ravi@example.com")
except ValueError as e:
    print(f"Rejected: {e}")

try:
    register_student("Meera", 15, "meera-example.com")
except ValueError as e:
    print(f"Rejected: {e}")
```

Run this program and see every genuine input checked deliberately at the real front door, three distinctly different, real validation failures each caught cleanly, exactly this topic's core defensive idea proven live across several fresh scenarios.

---

## 12. Production Tips & Debugging

- A confusing, deep-inside error almost always signals a genuinely missing validation check at the function's own real entry point.
- List every real assumption a function makes about its input, then check each one explicitly, exactly this topic's core workflow.
- Log a warning, this module's earlier topic, for a genuinely suspicious but not yet fatal input, exactly the email format check above.

> **Common mistake**
>
> Genuinely validating input in one function but then passing that same, already-validated data through several more real functions that each re-validate it identically, creating needless, real duplication, validate once genuinely at the true boundary, then trust it internally afterward.

---

## 13. Summary

Defensive code genuinely checks real input before using it, exactly the Coimbatore textile mill's quality control station at the production line's entrance, preventing an error rather than merely reacting to one after it has already happened.

- Validate genuinely early, at the real boundary, fail fast and clearly once something is genuinely wrong.
- This topic combines Module 13's raise, this module's assert, logging, and common exception types into one real, practical habit.
- Module 22 is now complete, Module 23 moves on to concurrency, running genuinely multiple things at once.
