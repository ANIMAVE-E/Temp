# Dictionary Comprehension

*Python › Dictionaries*

Source: https://algorithmxlr8.io/languages/python/module-10-dictionaries/python-dictionary-comprehension

Module 8 introduced list comprehension, a concise, one-line way to build a new list. Dictionary comprehension applies that exact same idea to dictionaries, letting you build a genuinely new dictionary from an existing collection in one clean, readable line.

If you are already comfortable with Module 8's list comprehension, this topic will feel genuinely familiar, the syntax and thinking transfer directly, just producing key-value pairs instead of plain values.

![Dictionary Comprehension, build a new dictionary in one line, the same idea as list comprehension](images/python-dictionary-comprehension/1786101594106-29481033.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer had a list of product names and needed to build a genuinely quick lookup dictionary mapping each product name to its length, useful for a search feature sorting by name length. Writing the full loop, creating an empty dictionary and looping to add each entry, took several lines. Rewriting it as {name: len(name) for name in product_names} expressed the exact same logic in one single, genuinely readable line.

### 1.2 The business problem

> **The business problem**
>
> The genuinely common pattern of building a new dictionary by transforming an existing list or dictionary takes several lines with a plain loop, adding real, repetitive ceremony for such a common task.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Dictionary comprehension lets you build a new dictionary from an existing collection in a single, readable line, exactly the product name lookup in this topic's real-life example, replacing a longer, manual loop.

---

## 2. Core Concepts

### 2.1 The basic comprehension syntax

{key_expression: value_expression for item in collection} builds a genuinely new dictionary, applying both expressions to every item, exactly this topic's product name length example.

### 2.2 Adding a condition, filtering

Adding if condition at the end, exactly Module 8's list comprehension pattern, includes only the items genuinely matching that condition in the resulting new dictionary.

### 2.3 Building from an existing dictionary's items

You can also build a genuinely new dictionary from an existing one's .items(), from the previous topic, like {k: v * 2 for k, v in prices.items()}, transforming every existing value.

### 2.4 Keep it genuinely readable

Exactly Module 8's guidance, a comprehension works best for a genuinely simple transformation, an overly complex one crammed into one line becomes hard to read, and a plain loop remains clearer at that point.

| Comprehension Type | Produces |
|---|---|
| List comprehension, Module 8 | [expression for item in collection] |
| Dictionary comprehension, this topic | {key: value for item in collection} |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a dictionary comprehension**
>
> Identify a genuinely simple loop pattern building a new dictionary entry by entry.Write {key_expression: value_expression for item in collection}.Add if condition at the end if you also genuinely need to filter items.The comprehension produces the exact same new dictionary the longer loop would have.

![List comprehension producing a new list, versus dictionary comprehension producing a new dictionary](images/python-dictionary-comprehension/1786101597070-639114354.png)

---

## 4. Architecture & System Design

### 4.1 Comprehensions throughout real data reshaping

Dictionary comprehensions appear constantly wherever real data needs to be reshaped into a genuinely fast lookup structure, converting a list into a dictionary keyed by some meaningful field, exactly this topic's product name lookup applied broadly.

---

## 5. Examples

### 5.1 A simple example

A comprehension squaring every number in a short list, keyed by the original number.

### 5.2 A slightly bigger example

The product name length lookup from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A user management system converts a list of user records into a genuinely fast lookup dictionary keyed by user ID, {user["id"]: user for user in users}, letting the application find any specific user instantly instead of searching through the entire list every single time.

---

## 6. Code Implementation

Here is the product name length lookup example from this topic, worked out fully in code.

```python
product_names = ["Laptop", "Mouse", "Keyboard", "Monitor"]

name_lengths = {name: len(name) for name in product_names}
print(name_lengths)

prices = {"Laptop": 55000, "Mouse": 500, "Keyboard": 1200}
discounted = {name: price * 0.9 for name, price in prices.items()}
print(discounted)

expensive_only = {name: price for name, price in prices.items() if price > 1000}
print(expensive_only)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, dictionary comprehension is core built-in Python syntax.
- Module 8's list comprehension, whose exact same underlying idea and syntax pattern this topic directly extends.
- .items(), from the previous topic, almost always used when building a new dictionary from an existing one.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely concise, expressing a multi-line loop pattern in one readable line, exactly this topic's lookup example.
- Converts a list into a genuinely fast lookup dictionary cleanly, exactly this topic's production example.
- Combines transformation and filtering cleanly in one single, compact expression.

### 8.2 Limitations

- An overly complex comprehension, crammed with too much logic, becomes genuinely hard to read, exactly Module 8's same warning.
- Genuinely unsuited to logic requiring multiple statements, a plain loop remains clearer there.

### 8.3 Alternatives to consider

For genuinely complex, multi-step logic that does not fit cleanly into one readable expression, a plain for loop building the dictionary manually remains the clearer, more appropriate choice.

---

## 9. Best Practices

- Use a comprehension for a genuinely simple transformation or filter, exactly this topic's lookup and discount examples.
- Switch to a plain loop the moment the logic grows complex enough to hurt one-line readability.
- Build a genuinely fast lookup dictionary from a list using this exact pattern whenever repeated searching would otherwise be slow.

---

## 10. Real Company Usage

User and record management systems, exactly this topic's production example, use dictionary comprehension constantly to build fast, ID-keyed lookup structures from a list.

Data transformation scripts commonly use dictionary comprehension for reshaping API responses or database results into a more genuinely convenient key-value structure.

Configuration processing code frequently uses dictionary comprehension to filter or transform settings cleanly in one readable line.

---

## 11. Hands-on Project

Let us build a small program converting a list of student records into a fast, ID-keyed lookup dictionary, using dictionary comprehension throughout.

```python
students = [
    {"id": 101, "name": "Aarav", "grade": 85},
    {"id": 102, "name": "Priya", "grade": 92},
    {"id": 103, "name": "Rohan", "grade": 68},
]

students_by_id = {student["id"]: student for student in students}
print("Lookup by ID 102:", students_by_id[102])

grade_by_name = {s["name"]: s["grade"] for s in students}
print("\nGrades by name:", grade_by_name)

passing_only = {s["name"]: s["grade"] for s in students if s["grade"] >= 70}
print("\nPassing students only:", passing_only)
```

Run this program and see three genuinely different, useful dictionaries built in three single lines, an ID-keyed lookup, a name-keyed grade mapping, and a filtered passing-only view, exactly the concise, powerful data reshaping this topic's dictionary comprehension pattern enables.

---

## 12. Production Tips & Debugging

- Use dictionary comprehension specifically to convert a list into a genuinely fast, key-based lookup structure.
- Break a comprehension back into a plain loop the moment it starts feeling hard to read at a glance.
- Test a comprehension's logic in the REPL, from Module 1, on a small sample before applying it to real, larger data.

> **Common mistake**
>
> Building a lookup dictionary with a key that is not actually genuinely unique, like keying by a customer's first name when two customers happen to share the same name, silently overwriting the first customer's entry with the second one's, since a dictionary key must be unique.

---

## 13. Summary

Dictionary comprehension lets you build a new dictionary from an existing collection in a single, readable line, exactly the product name lookup in this topic's real-life example, replacing a longer, manual loop.

- {key: value for item in collection if condition} covers transformation and filtering together cleanly.
- It excels at converting a list into a genuinely fast, key-based lookup dictionary.
- The next topic covers iterating over dictionaries in full depth, the standard patterns for looping through keys, values, and pairs together.
