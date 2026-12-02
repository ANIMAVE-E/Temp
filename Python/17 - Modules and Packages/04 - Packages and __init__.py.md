# Packages and __init__.py

*Python › Modules and Packages*

Source: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-packages-and-init-py

The tailoring shop from two topics ago eventually outgrows one pricing.py and one billing.py, it genuinely needs a whole folder, measurements.py, invoices.py, customers.py, all related, all belonging together. A package is genuinely just that, a folder full of modules, marked with one small file, __init__.py, so Python recognizes it as a single importable unit, shop.pricing, shop.billing, exactly like a shop's different counters organized under one real storefront.

This topic covers turning a growing folder of related modules into a genuine package, the natural next step once a project outgrows the previous topic's single pricing.py file.

![shop folder, init dot py marks it a package, import shop dot pricing works](images/python-packages-and-init-py/1786105024811-38403107.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A growing Coimbatore tailoring shop, from an earlier topic, eventually needs genuinely separate sections, one counter for measurements, one for billing, one for customer records, all still operating under one real storefront name. A shop package, containing pricing.py and billing.py inside a shop folder with an __init__.py, genuinely mirrors this, import shop.pricing brings in exactly the pricing counter, kept organized under one real package name.

### 1.2 The business problem

> **The business problem**
>
> A project with many genuinely related modules, exactly pricing.py, billing.py, and customers.py all scattered loosely in one folder, becomes genuinely hard to navigate without any real grouping at all.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A package genuinely groups related modules under one real folder and name, exactly the tailoring shop's separate counters under one storefront, keeping a growing project organized as it scales past a single file.

---

## 2. Core Concepts

### 2.1 A package, genuinely a folder of modules

A package is genuinely just a folder containing Python files, plus one special file, __init__.py, marking that folder as importable as a single unit.

### 2.2 __init__.py, genuinely the marker file

__init__.py can genuinely be entirely empty, its mere presence is what tells Python this folder is a package, not merely a plain folder of unrelated files.

### 2.3 Dotted import, genuinely reaching inside a package

import shop.pricing genuinely reaches inside the shop package for its pricing module, exactly the same dot notation already familiar from Module 14's attribute access.

### 2.4 Sub-packages, genuinely a package inside a package

A folder inside a package, itself containing its own __init__.py, genuinely becomes a sub-package, letting a real project organize modules many levels deep when it truly needs to.

| Item | What It Genuinely Is |
|---|---|
| pricing.py | A single module, from an earlier topic |
| shop/ folder with __init__.py | A package, grouping related modules |
| shop/counters/ with its own __init__.py | A sub-package, nested one level deeper |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, turning a folder into the shop package**
>
> Create a folder genuinely named shop.Move pricing.py and billing.py inside it.Add an empty __init__.py inside the exact same folder.From outside the folder, import shop.pricing genuinely works.

![shop folder with pricing.py and billing.py, init dot py sits alongside them, import shop dot pricing genuinely works](images/python-packages-and-init-py/1786105027000-830695369.png)

---

## 4. Architecture & System Design

### 4.1 A package tree, genuinely organizing a real project

A genuinely real project commonly organizes itself as a small tree of packages and sub-packages, exactly the tailoring shop's separate counters under one storefront, each folder focused on one real area of responsibility.

---

## 5. Examples

### 5.1 A simple example

A minimal greetings package with one hello.py module inside, imported with a dotted name.

### 5.2 A slightly bigger example

The shop package, containing pricing.py from an earlier topic and a new billing.py, both imported with dotted names.

### 5.3 A real-world production example

> **Real-world production example**
>
> A growing e-commerce backend genuinely organizes itself as a store package, containing separate inventory.py, orders.py, and payments.py modules, exactly the tailoring shop's grown-up, multi-counter version of this topic's real-life example.

---

## 6. Code Implementation

Here is the shop package from this topic's real-life example, worked out fully in code.

```python
# shop/__init__.py
# Genuinely empty, its presence alone marks this folder as a package
```

```python
# shop/pricing.py
TAX_RATE = 0.05

def final_amount(amount, discount_percent=0):
    discount = round(amount * discount_percent / 100, 2)
    taxed_amount = amount - discount
    tax = round(taxed_amount * TAX_RATE, 2)
    return round(taxed_amount + tax, 2)
```

```python
# shop/billing.py
from shop import pricing

def generate_invoice(item, amount, discount_percent=0):
    final = pricing.final_amount(amount, discount_percent)
    return f"{item}: Rs {final}"
```

```python
# main.py
from shop import billing

print(billing.generate_invoice("Stitching charge", 1200, discount_percent=10))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, packages are a core built-in Python organizational tool.
- Every genuinely real installed library, including ones from Module 17's upcoming pip topic, is itself organized as exactly this kind of package.
- The previous two topics, creating your own module and the main guard, apply exactly the same inside a package's individual files.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Groups genuinely related modules under one real, meaningful folder name, exactly the shop package.
- Scales naturally into sub-packages as a real project genuinely grows deeper and larger.
- A dotted import, shop.pricing, genuinely tells a reader exactly where a module lives at a glance.

### 8.2 Limitations

- Adds genuinely real folder structure a tiny script does not need at all.
- A missing __init__.py in an older Python version could silently prevent a folder from being recognized as a package, though modern Python largely relaxed this requirement.

### 8.3 Alternatives to consider

For a project genuinely small enough to fit in a handful of loose modules, exactly the previous topic's pricing.py and billing.py, skipping packages entirely remains simpler.

---

## 9. Best Practices

- Name a package after the genuinely real domain it represents, shop, not utils or misc.
- Keep __init__.py genuinely minimal, an empty file is entirely fine for most packages.
- Group modules into a package only once a project genuinely has enough related files to justify it.

---

## 10. Real Company Usage

Nearly every genuinely real Python backend, exactly this topic's growing e-commerce example, organizes its own code as a tree of packages, one per real business area, inventory, orders, payments.

Every widely used installed library, from the standard library through anything installed via pip, is itself distributed and organized as exactly this same package structure.

---

## 11. Hands-on Project

Let us build a small library package, with two modules genuinely organized together, catalog.py and members.py.

```python
# library/__init__.py
# Genuinely empty
```

```python
# library/catalog.py
books = {
    "python-basics": {"title": "Python Basics", "available": True},
    "data-structures": {"title": "Data Structures", "available": False},
}

def is_available(book_id):
    return books.get(book_id, {}).get("available", False)
```

```python
# library/members.py
from library import catalog

def borrow_book(member_name, book_id):
    if catalog.is_available(book_id):
        catalog.books[book_id]["available"] = False
        return f"{member_name} borrowed {catalog.books[book_id]['title']}"
    return f"{catalog.books[book_id]['title']} is not available"
```

```python
# main.py
from library import members

print(members.borrow_book("Ananya", "python-basics"))
print(members.borrow_book("Kiran", "python-basics"))
```

Run main.py and see the library package genuinely organizing catalog.py and members.py together under one real, meaningful folder name, exactly this topic's shop package pattern applied to a fresh, real domain.

---

## 12. Production Tips & Debugging

- An ImportError mentioning a package genuinely means either a missing __init__.py or an incorrect dotted path.
- Keep a package's __init__.py genuinely minimal unless a real reason exists to add setup code there.
- Run a package's script from genuinely the correct folder, dotted imports depend on the real working directory Python was started from.

> **Common mistake**
>
> Genuinely forgetting the __init__.py file entirely in an older Python setup, or nesting modules without a clear reason, turning a genuinely simple package into a confusing folder tree nobody can navigate.

---

## 13. Summary

A package is genuinely just a folder of related modules, marked with __init__.py, exactly the tailoring shop's separate counters organized under one real storefront name.

- A dotted import, shop.pricing, genuinely reaches a module living inside a package.
- A sub-package is genuinely a package nested inside another, for a project that truly needs deeper organization.
- The next topic, pip and PyPI, covers installing genuinely real packages other developers around the world have already published.
