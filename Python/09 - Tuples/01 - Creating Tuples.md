# Creating Tuples

*Python › Tuples*

Source: https://algorithmxlr8.io/languages/python/module-9-tuples/python-creating-tuples

Module 8 gave you the list, a genuinely flexible, mutable collection. This module introduces the tuple, ordered exactly like a list, but immutable, exactly Module 2's mutability concept, once created, a tuple genuinely cannot be changed at all.

This might sound like a limitation, but it is genuinely a deliberate feature, a tuple communicates directly, "this collection of values is fixed and should never change," a real, meaningful guarantee a list simply cannot offer.

![A Tuple, an ordered immutable collection, created with parentheses](images/python-creating-tuples/1786101008211-966609897.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a mapping application needed to store a city's fixed geographic coordinates, latitude and longitude, values that genuinely should never accidentally change once set. Using a tuple, coordinates = (19.0760, 72.8777), made this guarantee explicit in the code itself, any accidental attempt to modify it would raise an immediate error, exactly the safety a plain list could not offer.

### 1.2 The business problem

> **The business problem**
>
> Some genuinely fixed collections of values, like a coordinate pair or a date's year, month, and day, should never accidentally change, and a mutable list offers no protection against that kind of unintended modification.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A tuple gives you an ordered collection that genuinely cannot be changed after creation, exactly the fixed coordinates in this topic's real-life example, offering a real safety guarantee a list cannot.

---

## 2. Core Concepts

### 2.1 Creating a tuple with parentheses

A tuple is created with parentheses, (), containing values separated by commas, like coordinates = (19.0760, 72.8777), genuinely similar to a list's syntax but with parentheses instead of square brackets.

### 2.2 A single-item tuple needs a trailing comma

Writing (5) alone is genuinely just the number 5 in parentheses, not a tuple at all, you need a trailing comma, (5,), to genuinely create a one-item tuple, a real, common gotcha worth remembering.

### 2.3 Tuples can technically skip the parentheses

Python technically lets you create a tuple with just commas, like coordinates = 19.0760, 72.8777, but including the parentheses explicitly is genuinely clearer and the recommended style.

### 2.4 Indexing and slicing work identically

Exactly Module 8's indexing and slicing syntax works identically on a tuple, coordinates[0] and coordinates[0:1] both behave exactly as they would on a list.

| Collection | Syntax | Mutable |
|---|---|---|
| List, Module 8 | [1, 2, 3] | Yes |
| Tuple, this module | (1, 2, 3) | No |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating and using a tuple**
>
> Identify a genuinely fixed collection of values that should never change.Create it with parentheses, exactly like a list but with () instead of [].Access items with indexing and slicing, exactly Module 8's familiar syntax.Remember a single-item tuple genuinely needs a trailing comma to be recognized correctly.

![A list, square brackets, mutable and changeable, versus a tuple, parentheses, immutable and fixed once created](images/python-creating-tuples/1786101012459-84390279.png)

---

## 4. Architecture & System Design

### 4.1 Tuples as a genuine "this will not change" signal

Choosing a tuple over a list is itself a meaningful design decision, directly communicating to anyone reading the code that this specific collection is genuinely fixed and never meant to be modified.

---

## 5. Examples

### 5.1 A simple example

Creating a small tuple and accessing its items with indexing.

### 5.2 A slightly bigger example

The fixed geographic coordinates from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A function returning multiple genuinely related values, like a database query returning both a status code and a message, commonly returns them together as a tuple, exactly (200, "Success"), a pattern the next topic's tuple unpacking makes genuinely convenient to work with.

---

## 6. Code Implementation

Here is the fixed geographic coordinates example from this topic, worked out fully in code.

```python
mumbai_coordinates = (19.0760, 72.8777)

print("Latitude:", mumbai_coordinates[0])
print("Longitude:", mumbai_coordinates[1])
print("Full coordinates:", mumbai_coordinates)

single_item_tuple = (42,)
not_a_tuple = (42)

print(type(single_item_tuple))
print(type(not_a_tuple))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, the tuple type is core built-in Python syntax.
- Module 7's *args, which internally collects arguments into exactly a tuple.
- Named tuples, covered later in this module, adding genuinely readable, named fields to a plain tuple.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Provides a genuine, enforced guarantee that a collection will never accidentally change, exactly this topic's coordinates example.
- Slightly faster and more memory-efficient than a list for a genuinely fixed collection.
- Communicates clear, deliberate intent to anyone reading the code.

### 8.2 Limitations

- Cannot be modified after creation at all, genuinely unsuited to any collection that needs to grow or change.
- The single-item trailing comma requirement, exactly this topic's gotcha, is a real, easy mistake to make.

### 8.3 Alternatives to consider

For any collection genuinely needing to grow, shrink, or change after creation, the list, from Module 8, remains the right, appropriate choice over a tuple.

---

## 9. Best Practices

- Choose a tuple deliberately when a collection genuinely should never change, exactly this topic's coordinates example.
- Always include the trailing comma for a single-item tuple, avoiding this topic's common gotcha.
- Use a tuple for a function returning several genuinely related values together, a pattern the next topic builds on.

---

## 10. Real Company Usage

Mapping and location-based applications, exactly this topic's coordinates example, commonly use tuples for genuinely fixed geographic data.

Database and API client libraries frequently return multiple related values as a tuple, exactly this topic's production example, letting the caller unpack them cleanly.

Configuration systems use tuples for genuinely fixed sets of values, like allowed options, that should never be accidentally modified at runtime.

---

## 11. Hands-on Project

Let us build a small program storing fixed product information as tuples, demonstrating exactly why immutability genuinely matters here.

```python
product_info = ("Laptop", "SKU-4521", 55000)

print(f"Product: {product_info[0]}")
print(f"SKU: {product_info[1]}")
print(f"Price: Rs. {product_info[2]}")

try:
    product_info[2] = 60000
except TypeError as e:
    print(f"\nCannot modify tuple: {e}")

print("\nOriginal data remains genuinely safe:", product_info)
```

This program previews Module 13's exception handling, but you can already see the tuple genuinely protecting the product's fixed data, rejecting the attempted modification outright, exactly the real, enforced safety guarantee this topic's immutability provides that a plain list simply could not.

---

## 12. Production Tips & Debugging

- Always include the trailing comma for a genuine single-item tuple, a real, common source of confusion otherwise.
- Choose a tuple deliberately for any collection that should genuinely never change after creation.
- Remember indexing and slicing, from Module 8, work identically on tuples, no new syntax needed there.

> **Common mistake**
>
> Writing (5) expecting a one-item tuple, then being confused why type((5)) reports int instead of tuple, when the trailing comma, (5,), was genuinely required to signal a tuple, since plain parentheses alone are simply grouping, not tuple creation.

---

## 13. Summary

A tuple gives you an ordered collection that genuinely cannot be changed after creation, exactly the fixed coordinates in this topic's real-life example, offering a real safety guarantee a list cannot.

- Created with parentheses, indexed and sliced exactly like a list from Module 8.
- A single-item tuple genuinely needs a trailing comma to be recognized correctly.
- The next topic covers tuple immutability in more depth, exactly why this restriction is genuinely a feature, not a limitation.
