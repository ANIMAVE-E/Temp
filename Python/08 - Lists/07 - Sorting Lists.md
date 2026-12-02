# Sorting Lists

*Python › Lists*

Source: https://algorithmxlr8.io/languages/python/module-8-lists/python-sorting-lists

This closing topic of Module 8 covers sorting properly, both .sort() and sorted(), from earlier in this module, and genuinely powerful custom sorting using a key function, exactly the technique Module 7's lambda functions topic previewed with sorted(products, key=lambda p: p["price"]).

Sorting real data rarely means simply sorting plain numbers or strings, it usually means sorting genuinely structured data by one specific field, exactly what this topic makes you fully comfortable with.

![Sorting, sort changes in place, sorted returns a new list, custom order possible with a key function](images/python-sorting-lists/1786100926874-661179908.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> An online store needed to sort its products by price, from cheapest to most expensive, but each product was genuinely a dictionary with several fields, name, price, and stock, not just a plain number Python could sort directly. Using sorted(products, key=lambda p: p["price"]) told Python exactly which field to genuinely compare, sorting the full product records correctly by price while keeping every other field intact.

### 1.2 The business problem

> **The business problem**
>
> Real data is rarely just plain numbers or strings, it is usually genuinely structured records, and sorting that data correctly means telling Python exactly which specific field to compare, not comparing the whole record directly.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Sorting with a key function lets you order genuinely structured data by one specific field, exactly the price sort in this topic's real-life example, without needing the data itself to be directly comparable.

---

## 2. Core Concepts

### 2.1 .sort(), changes the list in place

.sort(), from earlier in this module, reorders the existing list itself and returns None, exactly the reminder from this module's earlier list methods topic.

### 2.2 sorted(), returns a genuinely new list

The built-in sorted() function returns a brand new, sorted list, leaving the original completely untouched, genuinely useful when you need to keep the original order intact elsewhere.

### 2.3 The key parameter

Both .sort() and sorted() accept a key parameter, a function, often a lambda from Module 7, telling Python exactly what value to genuinely compare for each item, exactly this topic's price example.

### 2.4 Reverse order and multiple sort criteria

reverse=True sorts in descending order instead of ascending, and a key function can return a genuinely combined value, like a tuple, for sorting by more than one field at once.

| Function | Effect |
|---|---|
| .sort() | Reorders the existing list, returns None |
| sorted() | Returns a genuinely new, sorted list |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, sorting structured data**
>
> Decide whether you want to sort in place, .sort(), or get a genuinely new list, sorted().Write a lambda function, from Module 7, that returns the exact field to compare.Pass it as the key parameter.Add reverse=True if you genuinely need descending order instead.

![A default sort comparing items directly, versus sorting with a key comparing whatever the key function returns instead](images/python-sorting-lists/1786100929488-456893842.png)

---

## 4. Architecture & System Design

### 4.1 Sorting structured data throughout real applications

Sorting by a specific field, exactly this topic's key function pattern, appears constantly across real applications, ranking products, ordering search results, and displaying leaderboards, all genuinely relying on this exact technique.

---

## 5. Examples

### 5.1 A simple example

Sorting a plain list of numbers with .sort() and sorted().

### 5.2 A slightly bigger example

The product price sorting example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A job listing website sorts postings by a combination of relevance score and posting date, using a key function returning a tuple of both values, letting the platform rank the genuinely most relevant, most recent listings at the very top for every search a user performs.

---

## 6. Code Implementation

Here is the product price sorting example from this topic, worked out fully in code.

```python
products = [
    {"name": "Laptop", "price": 55000},
    {"name": "Mouse", "price": 500},
    {"name": "Keyboard", "price": 1200},
]

sorted_by_price = sorted(products, key=lambda p: p["price"])
for product in sorted_by_price:
    print(f"{product['name']}: Rs. {product['price']}")

print()

sorted_descending = sorted(products, key=lambda p: p["price"], reverse=True)
for product in sorted_descending:
    print(f"{product['name']}: Rs. {product['price']}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, .sort(), sorted(), and key functions are core built-in Python features.
- Lambda functions, from Module 7, almost always used together with the key parameter.
- The operator module's itemgetter and attrgetter, a common, slightly more efficient alternative to a lambda for simple key functions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Sorts genuinely structured data by exactly the field that matters, exactly this topic's price example.
- sorted() preserves the original list, letting you keep both the original and sorted order available.
- reverse=True and combined tuple keys offer genuine flexibility for real, complex sorting needs.

### 8.2 Limitations

- Sorting a genuinely very large list repeatedly, with a complex key function, can have a real, measurable performance cost.
- A poorly chosen key function, comparing the wrong field, silently produces a genuinely wrong sort order.

### 8.3 Alternatives to consider

For a genuinely simple sort with no custom key needed, plain .sort() or sorted() without a key parameter remains sufficient and simpler.

---

## 9. Best Practices

- Use sorted() when you genuinely need to preserve the original list's order elsewhere, .sort() when you do not.
- Write a clear, focused lambda for the key parameter, exactly this topic's price example.
- Use a tuple as the key's return value when genuinely sorting by more than one field at once.

---

## 10. Real Company Usage

E-commerce platforms sort products by price, rating, or relevance constantly, exactly this topic's core example, using a key function to compare exactly the right field.

Job and search platforms, exactly this topic's production example, sort results by a combination of relevance and recency using a tuple-based key.

Reporting and analytics dashboards rely on sorted data constantly to display rankings, top performers, and ordered summaries clearly.

---

## 11. Hands-on Project

Let us build a small program ranking students by multiple criteria, combining everything this topic and this entire module have covered.

```python
students = [
    {"name": "Aarav", "score": 85, "attendance": 92},
    {"name": "Priya", "score": 92, "attendance": 88},
    {"name": "Rohan", "score": 92, "attendance": 95},
    {"name": "Sneha", "score": 78, "attendance": 99},
]

ranked = sorted(students, key=lambda s: (s["score"], s["attendance"]), reverse=True)

print("RANKINGS (by score, then attendance)")
print("-" * 45)
for rank, student in enumerate(ranked, start=1):
    print(f"{rank}. {student['name']} - Score: {student['score']}, Attendance: {student['attendance']}%")
```

Run this program and notice how Priya and Rohan, both scoring 92, are correctly ordered by their attendance as the genuine tiebreaker, exactly the multi-field sorting this topic's tuple-key technique enables, closing out Module 8's complete coverage of lists, creation, indexing, methods, comprehension, nesting, copying, and now sorting.

---

## 12. Production Tips & Debugging

- Double check the key function returns exactly the field you genuinely intend to sort by.
- Use a tuple as the key's return value for multi-field sorting, exactly this topic's score-then-attendance example.
- Prefer sorted() over .sort() whenever you genuinely need to keep the original, unsorted list available elsewhere.

> **Common mistake**
>
> Forgetting reverse=True when descending order was genuinely intended, sorting a leaderboard from lowest to highest score by default instead of the expected highest-to-lowest ranking, a simple, easy-to-miss detail with a genuinely confusing user-facing result.

---

## 13. Summary

Sorting with a key function lets you order genuinely structured data by one specific field, exactly the price sort in this topic's real-life example, without needing the data itself to be directly comparable.

- .sort() changes a list in place, sorted() returns a genuinely new one, both accept a key and reverse parameter.
- A tuple as the key's return value enables genuine, multi-field sorting with tiebreakers.
- This closes out Module 8 on Lists, having covered creation, indexing and slicing, methods, comprehension, nesting, copying, and now sorting, everything needed to work confidently with Python's most important collection type. The next module covers tuples, an immutable alternative to the list you have now mastered.
