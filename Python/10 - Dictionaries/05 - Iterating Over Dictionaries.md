# Iterating Over Dictionaries

*Python › Dictionaries*

Source: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-iterating-over-dictionaries

You have already previewed for key, value in dictionary.items(): a few times across this module. This topic covers dictionary iteration properly, all three genuinely common patterns, looping over keys alone, values alone, or both together.

Choosing the right pattern for what you actually need keeps your loop genuinely clean and directly expresses your intent, rather than accessing values you never even use.

![Iterating, looping through keys, values, or both, three genuinely different, common patterns](images/python-iterating-over-dictionaries/1786101650980-837761055.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed to print a genuinely formatted inventory report, showing every product name alongside its current stock count together, and had been writing for product in inventory: print(product, inventory[product]), an extra, genuinely unnecessary lookup on every single pass. Switching to for product, stock in inventory.items(): got both values directly in one clean step, with no repeated lookup needed at all.

### 1.2 The business problem

> **The business problem**
>
> Looping over just a dictionary's keys and then separately looking up each value inside the loop, exactly this topic's inventory example, adds a genuinely unnecessary, repeated lookup for every single item.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Choosing the right iteration pattern, exactly the .items() fix in this topic's real-life example, gets you exactly the data you genuinely need in each loop pass, without unnecessary repeated lookups.

---

## 2. Core Concepts

### 2.1 Looping over keys, the default

for key in dictionary: loops over the dictionary's keys directly, exactly the same as writing dictionary.keys(), genuinely the default behavior when looping over a dictionary directly.

### 2.2 Looping over values with .values()

for value in dictionary.values(): loops over just the values, genuinely useful when you do not care about the keys at all.

### 2.3 Looping over both with .items()

for key, value in dictionary.items(): unpacks, exactly Module 9's unpacking topic, both the key and value together on every pass, exactly this topic's inventory fix.

### 2.4 Choosing the right pattern deliberately

Use plain keys when you only genuinely need the names, .values() when you only genuinely need the data, and .items() whenever you genuinely need both together.

| Pattern | Use When |
|---|---|
| for key in dictionary | You only genuinely need the keys |
| for value in dictionary.values() | You only genuinely need the values |
| for key, value in dictionary.items() | You genuinely need both together |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, choosing the right iteration pattern**
>
> Ask what you genuinely need on each pass, just the key, just the value, or both.Use plain for key in dictionary: for keys alone.Use for value in dictionary.values(): for values alone.Use for key, value in dictionary.items(): whenever you genuinely need both together.

![Looping over keys alone as the default, versus looping over key and value together with items](images/python-iterating-over-dictionaries/1786101653446-554777771.png)

---

## 4. Architecture & System Design

### 4.1 Iteration patterns throughout real reporting code

This exact iteration pattern appears constantly across real reporting, logging, and data display code, exactly this topic's inventory report example, genuinely one of the most common loop shapes in real-world Python.

---

## 5. Examples

### 5.1 A simple example

Looping over just the keys of a small dictionary and printing each one.

### 5.2 A slightly bigger example

The inventory report fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A sales dashboard looping through a dictionary of monthly revenue figures uses for month, revenue in monthly_data.items(): to build a genuinely formatted report, exactly this topic's core pattern, showing every month alongside its actual revenue figure cleanly.

---

## 6. Code Implementation

Here is the inventory report fix from this topic, worked out fully in code.

```python
inventory = {"Laptop": 12, "Mouse": 150, "Keyboard": 80}

print("Product names only:")
for product in inventory:
    print(f"- {product}")

print("\nStock counts only:")
for stock in inventory.values():
    print(stock)

print("\nFull inventory report:")
for product, stock in inventory.items():
    print(f"{product}: {stock} units")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, dictionary iteration is core built-in Python functionality.
- Module 9's tuple unpacking, the exact mechanism that lets key, value both be assigned in one line.
- sorted(), often combined with .items() to loop through a dictionary in a genuinely specific, deliberate order.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes genuinely unnecessary repeated lookups, exactly this topic's inventory report fix.
- Directly expresses exactly what data your loop genuinely needs, keys, values, or both.
- Works consistently and predictably across dictionaries of any real size.

### 8.2 Limitations

- Modern Python dictionaries preserve insertion order, but relying on a genuinely specific sort order still needs sorted() explicitly.
- Modifying a dictionary's keys while directly looping over it causes a genuine RuntimeError.

### 8.3 Alternatives to consider

For a genuinely specific display order, like alphabetical or by value, wrap .items() in sorted() with an appropriate key function, exactly Module 8's sorting technique applied here.

---

## 9. Best Practices

- Use .items() whenever your loop genuinely needs both the key and the value.
- Never add or remove keys while directly looping over a dictionary, it causes a genuine RuntimeError.
- Use sorted(dictionary.items()) when a genuinely specific, deliberate display order matters.

---

## 10. Real Company Usage

Reporting and dashboard tools, exactly this topic's revenue example, use .items() constantly as the standard way to display every key-value pair in a dataset.

Inventory and stock management systems, exactly this topic's core example, rely on this exact pattern for generating readable reports.

Configuration display and debugging tools commonly loop through settings dictionaries using .items() to show every current setting clearly.

---

## 11. Hands-on Project

Let us build a small program generating a sorted sales report, combining .items() with sorted() for a genuinely deliberate display order.

```python
monthly_sales = {
    "March": 45000,
    "January": 62000,
    "February": 38000,
}

print("Sales report, sorted by revenue, highest first:")
for month, revenue in sorted(monthly_sales.items(), key=lambda item: item[1], reverse=True):
    print(f"{month}: Rs. {revenue}")

total_revenue = sum(monthly_sales.values())
print(f"\nTotal revenue: Rs. {total_revenue}")

best_month = max(monthly_sales, key=monthly_sales.get)
print(f"Best month: {best_month}")
```

This program combines Module 8's sorted() and lambda from Module 7, but you can already see .items() genuinely at the center of it all, letting the report iterate through every month and revenue figure together, sorted in a deliberate, meaningful order rather than the dictionary's original, arbitrary insertion order.

---

## 12. Production Tips & Debugging

- Use .items() as your default choice whenever a loop genuinely needs both key and value.
- Wrap .items() in sorted() with a key function for any genuinely deliberate display order.
- Never modify a dictionary's structure, adding or removing keys, while directly looping over it.

> **Common mistake**
>
> Trying to remove a key from a dictionary while directly looping over it with for key in dictionary:, which raises a RuntimeError since Python detects the dictionary changed size mid-iteration, the correct fix is looping over a copy of the keys, like list(dictionary.keys()), instead.

---

## 13. Summary

Choosing the right iteration pattern, exactly the .items() fix in this topic's real-life example, gets you exactly the data you genuinely need in each loop pass, without unnecessary repeated lookups.

- Plain iteration gives keys, .values() gives values alone, .items() gives both together.
- sorted() combined with .items() provides a genuinely deliberate display order when needed.
- The next topic covers nested dictionaries, dictionaries genuinely containing other dictionaries, for representing even more deeply structured, real-world data.
