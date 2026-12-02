# Creating Sets

*Python › Sets*

Source: https://algorithmxlr8.io/languages/python/module-11-sets/python-creating-sets

You have now mastered three collection types, the ordered, mutable list, the ordered, immutable tuple, and the key-value dictionary. This module introduces the set, a genuinely different kind of collection, unordered, and guaranteeing every item inside it is genuinely unique, with no duplicates possible at all.

Sets exist specifically for two genuinely common needs, removing duplicates from data, and extremely fast membership testing, both covered thoroughly across this module.

![A Set, an unordered collection of unique items, duplicates genuinely removed automatically](images/python-creating-sets/1786101864311-773659278.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer collecting email addresses from several different marketing campaigns found the combined list genuinely full of duplicates, the same person having signed up through multiple campaigns. Converting the entire list into a set, unique_emails = set(all_emails), removed every single duplicate automatically and instantly, with no manual checking or looping needed at all.

### 1.2 The business problem

> **The business problem**
>
> Real data collected from multiple sources genuinely often contains duplicates, and manually checking for and removing them with a list requires real, repetitive, error-prone code.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A set automatically guarantees every item inside it is genuinely unique, exactly the duplicate email cleanup in this topic's real-life example, with zero manual checking required.

---

## 2. Core Concepts

### 2.1 Creating a set with curly braces

A set is created with curly braces, {}, containing values separated by commas, like fruits = {"apple", "banana", "cherry"}, genuinely similar to a dictionary's syntax but without the colon-separated values.

### 2.2 An empty set needs set(), not {}

Writing {} alone genuinely creates an empty dictionary, not an empty set, you must use set() explicitly to create a genuinely empty set, a real, easy-to-miss detail worth remembering.

### 2.3 Converting a list to a set

set(some_list) converts an existing list into a set directly, automatically removing every duplicate, exactly this topic's email cleanup example.

### 2.4 Sets are genuinely unordered

Unlike a list or tuple, a set genuinely has no guaranteed order, you cannot rely on items appearing in the same sequence you added them, and indexing with square brackets does not work on a set at all.

| Collection | Duplicates Allowed | Ordered |
|---|---|---|
| List, Module 8 | Yes | Yes |
| Set, this module | No, genuinely unique only | No |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating and using a set**
>
> Identify data that genuinely needs to guarantee uniqueness, no duplicates.Create it directly with curly braces, or convert an existing list with set().Use set() explicitly for a genuinely empty set, never plain curly braces.Remember a set has no genuine order and cannot be indexed with square brackets.

![A list with duplicates converted to a set, every duplicate genuinely gone](images/python-creating-sets/1786101867667-671814342.png)

---

## 4. Architecture & System Design

### 4.1 Sets as a genuine uniqueness guarantee

Choosing a set is itself a meaningful design decision, directly communicating to anyone reading the code that duplicates are genuinely impossible in this specific collection, exactly like choosing a tuple communicates immutability.

---

## 5. Examples

### 5.1 A simple example

Creating a set directly with duplicate values and observing they are genuinely removed.

### 5.2 A slightly bigger example

The duplicate email cleanup example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A website tracking unique visitor IDs for the day uses a set to automatically ensure the exact same visitor is genuinely only counted once, no matter how many times they refresh the page, exactly this topic's automatic uniqueness guarantee applied to real, live website analytics.

---

## 6. Code Implementation

Here is the duplicate email cleanup example from this topic, worked out fully in code.

```python
all_emails = ["a@example.com", "b@example.com", "a@example.com", "c@example.com", "b@example.com"]

unique_emails = set(all_emails)
print("Original count:", len(all_emails))
print("Unique count:", len(unique_emails))
print("Unique emails:", unique_emails)

empty_set = set()
print(type(empty_set))

not_a_set = {}
print(type(not_a_set))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, the set type is core built-in Python syntax.
- Set operations, covered in the next topic, for combining and comparing sets mathematically.
- The in operator, from Module 3, extremely fast to check on a set compared to a genuinely large list.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Automatically guarantees uniqueness, exactly the duplicate email cleanup in this topic's real-life example.
- Extremely fast membership testing, in, from Module 3, genuinely faster than a list for a large collection.
- A genuinely simple, single call, set(), removes duplicates from any existing list instantly.

### 8.2 Limitations

- No genuine order guarantee, unsuited to any task needing items in a specific, reliable sequence.
- Cannot be indexed with square brackets, genuinely no direct positional access at all.

### 8.3 Alternatives to consider

For data genuinely needing to preserve order or allow duplicates, a list, from Module 8, remains the right, appropriate choice over a set.

---

## 9. Best Practices

- Use set() explicitly for an empty set, never plain curly braces, which genuinely creates a dictionary instead.
- Choose a set specifically when uniqueness genuinely matters and order does not.
- Convert a list to a set with set(some_list) for a genuinely quick, reliable way to remove duplicates.

---

## 10. Real Company Usage

Website analytics platforms, exactly this topic's production example, use sets constantly for genuinely accurate unique visitor and unique event counting.

Data cleaning pipelines rely on sets extensively for quickly removing duplicate records from a genuinely large, messy dataset.

Marketing and email systems, exactly this topic's core example, use sets to deduplicate contact lists gathered from multiple, overlapping sources.

---

## 11. Hands-on Project

Let us build a small program tracking unique daily website visitors, using a set to guarantee genuinely accurate counting throughout the day.

```python
daily_visitor_ids = []

def record_visit(visitor_id):
    daily_visitor_ids.append(visitor_id)

record_visit("user_101")
record_visit("user_102")
record_visit("user_101")
record_visit("user_103")
record_visit("user_102")
record_visit("user_101")

unique_visitors = set(daily_visitor_ids)

print(f"Total page views: {len(daily_visitor_ids)}")
print(f"Unique visitors: {len(unique_visitors)}")
print(f"Unique visitor IDs: {unique_visitors}")
```

Run this program and see how the raw daily_visitor_ids list genuinely counts every single page view, including repeats, while the set derived from it correctly identifies exactly how many genuinely distinct visitors actually showed up, exactly the real, practical analytics use case this topic's set type is built for.

---

## 12. Production Tips & Debugging

- Always use set() for an empty set, plain curly braces genuinely create an empty dictionary instead.
- Convert to a set specifically when you need fast membership testing or genuine uniqueness, not as a default habit.
- Remember a set has no guaranteed order, never rely on the sequence items happen to print in.

> **Common mistake**
>
> Writing empty_collection = {} intending to create an empty set, then being confused why type(empty_collection) reports dict instead, when set() was genuinely the correct way to create an empty set, since plain curly braces are reserved for dictionaries.

---

## 13. Summary

A set automatically guarantees every item inside it is genuinely unique, exactly the duplicate email cleanup in this topic's real-life example, with zero manual checking required.

- Created with curly braces, or set() for a genuinely empty one, never plain {}.
- Guarantees uniqueness but offers no genuine order, and cannot be indexed with square brackets.
- The next topic covers set operations, the genuine mathematical operations, union, intersection, and difference, that make sets uniquely powerful.
