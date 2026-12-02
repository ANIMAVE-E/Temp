# Creating Dictionaries

*Python › Dictionaries*

Source: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-creating-dictionaries

Lists and tuples, from the previous two modules, both organize data by position, item 0, item 1, and so on. This module introduces the dictionary, a genuinely different, arguably even more useful collection, organizing data by meaningful keys instead, letting you look up a value by what it actually represents.

The dictionary is one of Python's most powerful, most-used types, and understanding it well opens the door to representing genuinely real-world, structured data naturally, exactly like the product and student records you have already previewed briefly in earlier modules.

![A Dictionary, key-value pairs, not positions, look up by meaning not by index](images/python-creating-dictionaries/1786101423239-696493560.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer storing a user's profile as a list, ["Priya", "priya@example.com", 28], had to remember that position 0 was genuinely the name, position 1 the email, and position 2 the age, an easy detail to forget or misremember. Rewriting it as a dictionary, {"name": "Priya", "email": "priya@example.com", "age": 28}, let them write user["email"] directly, immediately clear about exactly what value it represented, with no need to remember any position at all.

### 1.2 The business problem

> **The business problem**
>
> Organizing real, structured data purely by position, exactly a list's approach, genuinely requires remembering what each position means, a real, common source of confusion and mistakes as data grows more complex.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A dictionary lets you look up a value by a genuinely meaningful key instead of an unclear position, exactly the user profile fix in this topic's real-life example, making structured data immediately self-explanatory.

---

## 2. Core Concepts

### 2.1 Creating a dictionary with curly braces

A dictionary is created with curly braces, {}, containing key-value pairs separated by colons, like {"name": "Priya", "age": 28}, each key genuinely mapping to its own value.

### 2.2 Keys must be genuinely hashable

A dictionary key must be an immutable, hashable type, exactly Module 9's tuple immutability topic explained, strings, numbers, and tuples all work, but a list genuinely cannot be a key.

### 2.3 Values can be genuinely anything

Unlike keys, a dictionary's values can be genuinely any type at all, a number, a string, even another list or dictionary, no restriction there whatsoever.

### 2.4 Accessing a value by its key

Square brackets with a key, like user["email"], retrieve exactly the value stored under that key, genuinely similar in spirit to a list's index but using a meaningful key instead of a position.

| Collection | Organized By |
|---|---|
| List, Module 8 | Position, 0, 1, 2... |
| Dictionary, this module | Key, a genuinely meaningful name |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating and using a dictionary**
>
> Identify data genuinely better represented by named fields than raw positions.Create it with curly braces, key colon value pairs separated by commas.Access a specific value with square brackets and the exact key.Use clear, descriptive keys, exactly this topic's name, email, age example.

![A list indexed by position meaning little on its own, versus a dictionary indexed by key being immediately clear](images/python-creating-dictionaries/1786101426455-210360367.png)

---

## 4. Architecture & System Design

### 4.1 Dictionaries as the foundation of real structured data

Nearly every real, structured record, a user profile, a product listing, an API response, is naturally represented as a dictionary, making this genuinely one of the most important, most-used types in all of real-world Python programming.

---

## 5. Examples

### 5.1 A simple example

Creating a small dictionary and accessing one value by its key.

### 5.2 A slightly bigger example

The user profile fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> Every response from a real web API, whether checking the weather or looking up a product, arrives as genuinely structured, key-value data that Python represents directly as a dictionary, exactly this topic's pattern, making API responses immediately readable by their actual field names.

---

## 6. Code Implementation

Here is the user profile fix example from this topic, worked out fully in code.

```python
user = {
    "name": "Priya",
    "email": "priya@example.com",
    "age": 28,
}

print("Name:", user["name"])
print("Email:", user["email"])
print("Age:", user["age"])

print("\nFull profile:", user)
print("Type:", type(user))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, the dictionary type is core built-in Python syntax.
- JSON, a widely used data format that maps directly onto Python dictionaries, especially common when working with web APIs.
- Dictionary methods, covered in an upcoming topic in this module, for safely accessing, updating, and removing key-value pairs.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely self-documenting, exactly the user profile fix in this topic's real-life example.
- Directly represents real, structured data with named fields, matching how people naturally think about records.
- Extremely fast lookups by key, regardless of how many key-value pairs the dictionary genuinely holds.

### 8.2 Limitations

- A key that genuinely does not exist raises a KeyError when accessed with square brackets, worth handling carefully.
- Dictionary keys must be immutable and hashable, exactly Module 9's restriction, a list cannot serve as a key.

### 8.3 Alternatives to consider

For genuinely simple, ordered data with no need for named fields, a list or tuple, from the previous two modules, remains a simpler, more appropriate choice than a dictionary.

---

## 9. Best Practices

- Use clear, descriptive keys, exactly this topic's name, email, age example, matching what each value genuinely represents.
- Choose a dictionary over a list or tuple whenever data genuinely has named, meaningful fields.
- Keep keys consistent in style, like all lowercase with underscores, throughout your entire program.

---

## 10. Real Company Usage

Every real web API response, exactly this topic's production example, is represented in Python as a dictionary, since JSON and Python dictionaries map onto each other so naturally.

User profile, product catalog, and configuration systems across nearly every real application rely on dictionaries as their fundamental way to represent structured records.

Database query results, once loaded into Python, are almost universally represented as dictionaries or lists of dictionaries, one per row of genuinely structured data.

---

## 11. Hands-on Project

Let us build a small program representing a product catalog entry as a dictionary, accessing and displaying its fields clearly.

```python
product = {
    "name": "Wireless Mouse",
    "brand": "TechGear",
    "price": 899,
    "in_stock": True,
    "rating": 4.5,
}

print(f"Product: {product['name']}")
print(f"Brand: {product['brand']}")
print(f"Price: Rs. {product['price']}")
print(f"In stock: {'Yes' if product['in_stock'] else 'No'}")
print(f"Rating: {product['rating']} stars")

discounted_price = product["price"] * 0.9
print(f"\nDiscounted price (10% off): Rs. {round(discounted_price, 2)}")
```

Run this program to see a genuinely realistic product record, with each field accessed clearly by its own meaningful key, exactly the readable, self-documenting structure this topic's dictionary pattern provides for real, structured data.

---

## 12. Production Tips & Debugging

- Use clear, consistent key names throughout a project, avoiding a mix of styles like "userName" and "user_email".
- Remember accessing a genuinely missing key with square brackets raises a KeyError, the next topic covers safer alternatives.
- Print a dictionary directly while debugging to see its full current structure at a glance.

> **Common mistake**
>
> Accessing a key that does not actually exist, like a phone key that was never added to the dictionary at all, raising a KeyError that immediately stops the program, a case the next topic's .get() method handles far more gracefully.

---

## 13. Summary

A dictionary lets you look up a value by a genuinely meaningful key instead of an unclear position, exactly the user profile fix in this topic's real-life example, making structured data immediately self-explanatory.

- Curly braces with key colon value pairs create it, square brackets with a key access a specific value.
- Keys must be immutable and hashable, values can genuinely be anything at all.
- The next topic covers accessing and modifying values in more depth, including safer ways to handle a genuinely missing key.
