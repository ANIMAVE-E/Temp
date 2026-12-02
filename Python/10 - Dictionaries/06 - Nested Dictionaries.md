# Nested Dictionaries

*Python › Dictionaries*

Source: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-nested-dictionaries

Module 8 covered nested lists, lists genuinely containing other lists. This topic applies the exact same idea to dictionaries, a nested dictionary genuinely contains other dictionaries as its values, letting you represent real-world data with genuine, multiple levels of structure.

This is exactly how a real API response, a user database record, or a genuinely complex configuration file is naturally represented, and you are now fully equipped, from Module 8 and this entire module, to work with it confidently.

![A Nested Dictionary, a dictionary genuinely containing other dictionaries, for deeply structured real-world data](images/python-nested-dictionaries/1786101707499-304225413.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed to store multiple users, each with their own genuinely structured profile of name, email, and address, where address itself was a further structured record of street, city, and postal code. A nested dictionary, users = {"priya": {"name": "Priya", "address": {"city": "Mumbai", "postal_code": "400001"}}}, represented this naturally, mirroring the genuine, real hierarchy of the actual data.

### 1.2 The business problem

> **The business problem**
>
> Real data often genuinely has more than one level of structure, a user with an address, an order with several line items, and a single flat dictionary cannot naturally represent that genuine hierarchy.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A nested dictionary lets you represent genuinely multi-level, real-world data naturally, exactly the user profile with a nested address in this topic's real-life example, mirroring the data's own real structure.

---

## 2. Core Concepts

### 2.1 A dictionary of dictionaries

A nested dictionary is genuinely just a regular dictionary where a value happens to be another dictionary, no new syntax is needed beyond what you already know from this entire module.

### 2.2 Accessing a nested value

Chaining two square-bracket accesses together, exactly like Module 8's nested list indexing, reaches a genuinely deep value, first getting the inner dictionary, then a specific key within it.

### 2.3 Safely accessing nested data with .get()

Chaining .get() calls, exactly this topic's .get("address", {}).get("city"), safely handles a genuinely missing nested key at any level without crashing, exactly this module's earlier safe-access lesson applied here.

### 2.4 Looping over nested structures

Processing every value in a nested dictionary typically combines this module's .items() with another nested loop, or another .items() call, for the inner dictionary's own contents.

| Access | Result |
|---|---|
| users at key priya | Priya's entire profile dictionary |
| That result, then at key address, then city | One specific nested field, deeply |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, working with a nested dictionary**
>
> Create a nested dictionary, mirroring the genuine, real hierarchy of your actual data.Access an entire inner dictionary with a single key, exactly like any dictionary.Chain accesses together to reach a specific, genuinely deep value.Use chained .get() calls for genuinely safe access at any level that might be missing.

![Users indexed at priya giving her entire profile, then indexed at email giving one specific field](images/python-nested-dictionaries/1786101709851-49440034.png)

---

## 4. Architecture & System Design

### 4.1 Nested dictionaries for genuinely hierarchical data

Nested dictionaries fit naturally wherever real data genuinely has multiple levels, a user database, an order with line items, or an API response with several genuinely related sub-objects, exactly this topic's user profile example applied broadly.

---

## 5. Examples

### 5.1 A simple example

A small nested dictionary, accessed with chained key access.

### 5.2 A slightly bigger example

The user profile with a nested address from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A real e-commerce order confirmation typically arrives as a genuinely nested dictionary, an order containing customer details, a list of line items, and a shipping address, all nested together, exactly the real, multi-level structure this topic's pattern is built to represent naturally.

---

## 6. Code Implementation

Here is the user profile with a nested address example from this topic, worked out fully in code.

```python
users = {
    "priya": {
        "name": "Priya",
        "email": "priya@example.com",
        "address": {
            "city": "Mumbai",
            "postal_code": "400001",
        },
    },
}

print("Name:", users["priya"]["name"])
print("City:", users["priya"]["address"]["city"])

phone = users["priya"].get("phone", "Not provided")
print("Phone:", phone)

country = users["priya"].get("address", {}).get("country", "Unknown")
print("Country:", country)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, nested dictionaries use nothing beyond the plain dictionary type.
- JSON, from earlier in this module, which maps directly onto nested dictionaries when parsing genuinely real-world API data.
- Module 8's nested lists, the exact same underlying nesting idea applied to a different collection type.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Naturally represents genuinely multi-level, hierarchical real-world data, exactly this topic's user profile example.
- Uses nothing beyond the familiar dictionary type and syntax you already fully understand.
- Chained .get() calls handle genuinely missing nested data safely at any level.

### 8.2 Limitations

- Genuinely deep nesting, several levels down, can become harder to read and access directly.
- A missing intermediate key without .get() protection raises a genuine KeyError at whatever level it occurs.

### 8.3 Alternatives to consider

For genuinely deep, complex, and frequently accessed nested data, defining a proper class, covered in Module 14, can offer clearer, more structured access than deeply chained dictionary lookups.

---

## 9. Best Practices

- Mirror your genuine, real data hierarchy directly in the nested dictionary's structure.
- Use chained .get() calls with sensible defaults for any genuinely optional nested field.
- Avoid excessive nesting depth, restructuring or moving to a proper class, from Module 14, if it grows too deep.

---

## 10. Real Company Usage

E-commerce order systems, exactly this topic's production example, represent orders as genuinely nested dictionaries with customer, item, and shipping details all together.

User database and profile systems commonly use nested dictionaries for genuinely structured, multi-part user data, exactly this topic's core example.

API integration code constantly works with nested dictionaries, since most real, external API responses arrive in exactly this genuinely hierarchical, JSON-based structure.

---

## 11. Hands-on Project

Let us build a small program processing a genuinely nested e-commerce order, using this module's complete toolkit to safely extract and display its details.

```python
order = {
    "order_id": "ORD-5521",
    "customer": {
        "name": "Rohan Verma",
        "email": "rohan@example.com",
    },
    "items": [
        {"name": "Laptop", "price": 55000, "quantity": 1},
        {"name": "Mouse", "price": 500, "quantity": 2},
    ],
    "shipping_address": {
        "city": "Delhi",
        "postal_code": "110001",
    },
}

print(f"Order: {order['order_id']}")
print(f"Customer: {order['customer']['name']} ({order['customer']['email']})")
print(f"Shipping to: {order['shipping_address']['city']}")

print("\nItems:")
total = 0
for item in order["items"]:
    subtotal = item["price"] * item["quantity"]
    total += subtotal
    print(f"  {item['name']} x{item['quantity']}: Rs. {subtotal}")

print(f"\nOrder total: Rs. {total}")
```

Run this program and see a genuinely realistic, deeply nested order processed cleanly, combining nested dictionary access with Module 8's list iteration for the items array, exactly the kind of real, multi-level data structure a real e-commerce system would actually work with every single day.

---

## 12. Production Tips & Debugging

- Print an intermediate level first while debugging, before drilling into deeper chained access.
- Use chained .get() calls with sensible defaults for any genuinely optional nested field.
- Consider a proper class, covered in Module 14, once nesting grows deep enough to genuinely hurt readability.

> **Common mistake**
>
> Accessing a deeply nested key directly with chained square brackets, without any .get() protection, then having the entire program crash with a KeyError the moment one genuinely optional intermediate field, like address, happens to be missing from a specific record.

---

## 13. Summary

A nested dictionary lets you represent genuinely multi-level, real-world data naturally, exactly the user profile with a nested address in this topic's real-life example, mirroring the data's own real structure.

- Chained access, exactly Module 8's nested list pattern, reaches a specific, genuinely deep value.
- Chained .get() calls handle genuinely missing nested data safely at any level.
- The final topic in this module covers defaultdict and Counter, two genuinely powerful specialized dictionary tools from the collections module.
