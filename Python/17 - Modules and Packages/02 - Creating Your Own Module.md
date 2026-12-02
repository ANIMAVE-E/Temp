# Creating Your Own Module

*Python › Modules and Packages*

Source: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-creating-your-own-module

The previous topic showed math and datetime being imported exactly like ingredients sourced from separate suppliers. A Coimbatore tailoring shop keeping its measurement charts in one separate notebook, reused across every single order, follows the exact same idea, a shared, focused file kept apart from the day-to-day billing register. Any .py file you write yourself, like pricing.py, can genuinely be imported by another file in exactly the same way as math, no special syntax needed at all.

This topic covers writing that file yourself, and importing it, turning the reusable pricing logic scattered across earlier billing examples into one genuinely shared module.

![pricing.py, a plain file, functions and values inside, import pricing works exactly like math](images/python-creating-your-own-module/1786104902633-490184459.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore tailoring shop genuinely keeps its standard measurement chart in one separate notebook, reused for every single customer order rather than rewritten each time. A pricing.py file, holding a shop's tax and discount calculations, genuinely works the same way, billing.py simply does import pricing and reuses that exact same logic, exactly like the previous topic's import math.

### 1.2 The business problem

> **The business problem**
>
> Pricing logic copied directly into every single billing script, exactly the repeated calculations scattered across this module's previous topic, genuinely means a tax rate change requires editing many separate files instead of one.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Writing your own module lets genuinely shared logic, exactly the Coimbatore shop's measurement chart, live in one file and be reused everywhere, updated in exactly one place when it genuinely needs to change.

---

## 2. Core Concepts

### 2.1 Any .py file is genuinely already a module

There is genuinely no special syntax for creating a module, pricing.py is already one, exactly like math.py from the previous topic, the moment another file imports it.

### 2.2 Importing a sibling file

A file in the exact same folder is genuinely imported by its name alone, import pricing finds pricing.py sitting right next to the importing file, with no extra setup.

### 2.3 Functions and values become genuinely accessible

Every function and value defined at the top level of pricing.py becomes genuinely accessible as pricing.function_name, exactly the same pattern as math.sqrt from the previous topic.

### 2.4 A private name with a leading underscore

A name genuinely starting with a single underscore, like _internal_helper, signals it is meant for internal use within the module itself, a real convention, not an enforced restriction.

| File | Role | Imported As |
|---|---|---|
| pricing.py | Reusable tax and discount logic | import pricing |
| billing.py | Uses pricing to generate an invoice | The importing script |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, building and using pricing.py**
>
> Create pricing.py, genuinely defining functions like calculate_tax and calculate_discount.Create billing.py in the exact same folder.Write import pricing at the top of billing.py.Call pricing.calculate_tax(amount), exactly like calling any function from Module 7.

![billing.py imports pricing, Python finds pricing.py in the same folder, runs it once, functions become billing dot pricing dot something](images/python-creating-your-own-module/1786104904825-528124500.png)

---

## 4. Architecture & System Design

### 4.1 A folder as a genuinely small system

A folder containing pricing.py and billing.py together forms a genuinely small system, each file focused on one real responsibility, exactly the separation the next topic's packages formalize at a larger scale.

---

## 5. Examples

### 5.1 A simple example

A tiny greetings.py with one function, imported and called from another file.

### 5.2 A slightly bigger example

pricing.py with two genuinely separate functions, calculate_tax and calculate_discount.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Coimbatore tailoring shop's billing.py genuinely imports its own pricing.py, exactly this topic's real-life example, reusing the exact same tax and discount logic across every single invoice the shop generates.

---

## 6. Code Implementation

Here is the tailoring shop's pricing module and its use from this topic's production example, worked out fully in code.

```python
# pricing.py
TAX_RATE = 0.05

def calculate_tax(amount):
    return round(amount * TAX_RATE, 2)

def calculate_discount(amount, percent):
    return round(amount * percent / 100, 2)

def final_amount(amount, discount_percent=0):
    discount = calculate_discount(amount, discount_percent)
    taxed_amount = amount - discount
    tax = calculate_tax(taxed_amount)
    return round(taxed_amount + tax, 2)
```

```python
# billing.py
import pricing

stitching_charge = 1200
final = pricing.final_amount(stitching_charge, discount_percent=10)

print(f"Stitching charge: Rs {stitching_charge}")
print(f"Final amount after discount and tax: Rs {final}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, this reuses exactly the import mechanism from the previous topic, applied to your own file.
- Module 17's next topic, __name__ == "__main__", covers making a module like pricing.py genuinely runnable directly too.
- Module 17's packages and __init__.py, which groups many related modules like pricing.py into one folder.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A tax rate change genuinely needs editing exactly one file, pricing.py, rather than every script that uses it.
- Keeps billing.py genuinely focused and short, reading almost like plain English, exactly this topic's billing example.
- The exact same pricing.py can genuinely be imported by many different scripts across a real project.

### 8.2 Limitations

- A module genuinely needs to sit somewhere Python can find it, either the same folder or a location on sys.path from the previous topic.
- Splitting a genuinely tiny, one-off script into multiple files adds real overhead with little benefit.

### 8.3 Alternatives to consider

For a program genuinely small enough that nothing is reused elsewhere, keeping everything in one file, exactly most exercises through Module 16, remains simpler.

---

## 9. Best Practices

- Give a module a genuinely clear, focused name describing exactly what it contains, pricing.py, not utils.py.
- Keep genuinely related functions together in one module, exactly calculate_tax and calculate_discount both living in pricing.py.
- Prefix a genuinely internal-only helper with a single underscore, signalling it is not meant for outside use.

---

## 10. Real Company Usage

Every genuinely real Python project organizes its code across many small, focused modules, exactly this topic's pricing.py and billing.py, rather than one enormous file.

A shared pricing or tax-calculation module, exactly this topic's example, is commonly one of the very first pieces of shared logic a real team extracts out of a growing codebase.

---

## 11. Hands-on Project

Let us build a small two-file project, a validators.py module and a script that genuinely uses it to check order data.

```python
# validators.py
def is_valid_pincode(pincode):
    return len(pincode) == 6 and pincode.isdigit()

def is_valid_phone(phone):
    return len(phone) == 10 and phone.isdigit()

def validate_order(pincode, phone):
    errors = []
    if not is_valid_pincode(pincode):
        errors.append("Invalid pincode")
    if not is_valid_phone(phone):
        errors.append("Invalid phone number")
    return errors
```

```python
# check_order.py
import validators

orders = [
    {"pincode": "641001", "phone": "9876543210"},
    {"pincode": "64100", "phone": "98765"},
]

for order in orders:
    errors = validators.validate_order(order["pincode"], order["phone"])
    if errors:
        print(f"Order {order} rejected: {errors}")
    else:
        print(f"Order {order} accepted")
```

Run check_order.py and see validators.py genuinely reused as a shared module, exactly this topic's pricing.py pattern, checking real order data cleanly from a separate, focused file.

---

## 12. Production Tips & Debugging

- A ModuleNotFoundError for your own file genuinely means it is not sitting in the same folder, or not on sys.path from the previous topic.
- Keep a module genuinely free of code that runs immediately on import, the next topic's __name__ == "__main__" covers this properly.
- Test a module directly by importing it in the interpreter from Module 1 and calling its functions there first.

> **Common mistake**
>
> Naming your own file the exact same as a standard library module, like random.py or math.py, genuinely shadowing the real one, exactly the mistake flagged in the previous topic's import system coverage.

---

## 13. Summary

Any .py file, exactly pricing.py in this topic's Coimbatore tailoring shop example, is genuinely already a module the moment another file imports it, no special syntax needed at all.

- A sibling file in the same folder is genuinely imported by its plain filename, import pricing.
- Splitting genuinely shared logic into its own module means a change happens in exactly one place.
- The next topic, __name__ == "__main__", covers making a module like pricing.py genuinely runnable directly, without breaking its use as an import.
