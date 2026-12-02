# Creating Lists

*Python › Lists*

Source: https://algorithmxlr8.io/languages/python/module-8-lists/python-creating-lists

Every variable so far in this course has held exactly one value, one number, one string, one boolean. This module introduces the list, Python's first genuinely flexible container, holding many values together in one single, ordered, changeable collection.

This is a genuine turning point in this course, real programs constantly work with collections of things, a shopping cart's items, a class's students, a week's sales figures, and the list is exactly the tool for that.

![A List, an ordered mutable collection, your first real container for many values](images/python-creating-lists/1786100586510-901836537.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a to-do app needed to store a genuinely growing collection of tasks, adding new ones, removing completed ones, and reordering them as priorities shifted. Using separate variables like task1, task2, task3 could never scale to a genuinely unknown, changing number of tasks. A single list, tasks = [], held every task together, growing and shrinking freely as the user actually interacted with the app.

### 1.2 The business problem

> **The business problem**
>
> Storing several related values in separate variables genuinely does not scale, especially when the exact number of items is not known in advance or changes constantly while the program runs.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A list holds many values together in one single, ordered, changeable collection, exactly the growing to-do list in this topic's real-life example, scaling naturally regardless of how many items are genuinely stored.

---

## 2. Core Concepts

### 2.1 Creating a list with square brackets

A list is created with square brackets, [], containing values separated by commas, like fruits = ["apple", "banana", "cherry"].

### 2.2 A list can hold any type, even mixed types

A list can hold numbers, strings, or even other lists together, and technically different types can genuinely mix in the same list, though keeping one list to one consistent type is usually clearer.

### 2.3 Lists are ordered

Items in a list genuinely keep the exact order you added them in, the first item you add stays first, unless you deliberately reorder or sort the list later.

### 2.4 Lists are mutable

Exactly Module 2's mutability topic, a list is mutable, meaning you can genuinely add, remove, or change its items after creation, without creating an entirely new list each time.

| Feature | What It Means |
|---|---|
| Ordered | Items genuinely keep the order they were added in |
| Mutable | Items can be added, removed, or changed after creation |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating and growing a list**
>
> Create a list with square brackets, empty or with some starting values.Use .append() to add a new item to the end whenever needed.Loop over the list, exactly Module 6's for loop, to process every item.The same list keeps growing or shrinking as your program actually runs.

![A list created, items added removed and changed, the same list genuinely modified in place](images/python-creating-lists/1786100589939-617714220.png)

---

## 4. Architecture & System Design

### 4.1 Lists as the foundation of real data handling

Nearly every real program that processes more than one piece of data relies on a list at its core, making this genuinely one of the most important, most-used types in the entire language.

---

## 5. Examples

### 5.1 A simple example

Creating a list of fruits and printing it directly.

### 5.2 A slightly bigger example

The growing to-do list from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A shopping cart on any real e-commerce website is fundamentally a list of items, growing as a customer adds products and shrinking as they remove them, exactly the same genuinely dynamic, ordered collection this topic's list introduces.

---

## 6. Code Implementation

Here is the to-do list example from this topic, worked out fully in code.

```python
tasks = []

tasks.append("Buy groceries")
tasks.append("Finish report")
tasks.append("Call the dentist")

print("Current tasks:", tasks)
print("Number of tasks:", len(tasks))

tasks.remove("Finish report")
print("After completing a task:", tasks)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, the list type is core built-in Python syntax.
- The built-in len() function, giving you the number of items currently in any list.
- The for loop, from Module 6, the standard way to process every item in a list.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Scales naturally to any number of items, exactly the growing to-do list in this topic's real-life example.
- Mutable, letting you add, remove, and change items without recreating the entire collection.
- Keeps genuine order, letting you rely on the sequence items were added in.

### 8.2 Limitations

- Searching for a specific item in a genuinely large list can be slower than a set, covered in Module 11, for that specific purpose.
- Mixing many different types in one list can make code genuinely harder to reason about.

### 8.3 Alternatives to consider

For a collection that genuinely should never change after creation, a tuple, covered in Module 9, offers an immutable alternative to a list.

---

## 9. Best Practices

- Keep a list to one consistent type where reasonably possible, for genuinely clearer, more predictable code.
- Use .append() to grow a list one item at a time, rather than manually rebuilding it.
- Give a list a genuinely descriptive, plural name, like tasks or fruits, clearly signaling it holds many items.

---

## 10. Real Company Usage

Shopping cart systems across every real e-commerce platform, exactly this topic's production example, are fundamentally built on a list of items.

Task and project management tools rely on lists constantly to represent a genuinely growing, changing collection of items.

Data collection and analysis scripts commonly use a list to gather results one item at a time before processing them together.

---

## 11. Hands-on Project

Let us build a small program managing a simple grocery shopping list, adding, removing, and displaying items exactly like a real app would.

```python
grocery_list = ["Rice", "Milk", "Bread"]
print("Starting list:", grocery_list)

grocery_list.append("Eggs")
print("After adding eggs:", grocery_list)

grocery_list.remove("Milk")
print("After removing milk:", grocery_list)

grocery_list.insert(0, "Sugar")
print("After adding sugar at the start:", grocery_list)

print(f"\nTotal items to buy: {len(grocery_list)}")
for item in grocery_list:
    print(f"- {item}")
```

Run this program and watch the exact same list genuinely change through several operations, adding, removing, and inserting items, exactly the flexible, mutable behavior this topic's list type is built for, a foundation the rest of this module builds directly on.

---

## 12. Production Tips & Debugging

- Use len() to confirm exactly how many items a list currently holds while debugging.
- Print a list directly to see its full current contents at any point in your program.
- Remember a list is mutable, changes to it are genuinely permanent unless you explicitly undo them.

> **Common mistake**
>
> Trying to remove an item that is not actually in the list, like calling .remove("Butter") when "Butter" was never added, which raises a ValueError since Python has no matching item to remove.

---

## 13. Summary

A list holds many values together in one single, ordered, changeable collection, exactly the growing to-do list in this topic's real-life example, scaling naturally regardless of how many items are genuinely stored.

- Square brackets create a list, which stays ordered and genuinely mutable after creation.
- It is one of the most foundational, most-used types across the entire Python language.
- The next topic covers indexing and slicing, letting you access a specific item, or a genuine range of items, from within a list.
