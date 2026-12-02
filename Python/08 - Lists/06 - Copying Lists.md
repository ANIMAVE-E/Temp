# Copying Lists

*Python › Lists*

Source: https://algorithmxlr8.io/languages/python/module-8-lists/python-copying-lists

Module 3's identity operators topic warned that two variables can point to the exact same list object, meaning a change through one affects the other. This topic addresses that directly, covering how to genuinely copy a list, creating an independent second list rather than just another name for the same one.

This is exactly the kind of subtle, easy-to-miss bug that catches even experienced developers, and understanding it clearly now will save you real debugging time later in this course.

![Copying Lists, a genuine second list, not the same one, avoiding Module 3 identity confusion](images/python-copying-lists/1786100869755-322223982.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer wanted to keep a backup of a shopping cart before letting the user make changes, writing backup_cart = original_cart, expecting an independent snapshot. When the user later removed an item from original_cart, they were genuinely shocked to see backup_cart had also lost that same item, since both names had actually been pointing to the exact same underlying list the entire time, exactly Module 3's identity warning in action.

### 1.2 The business problem

> **The business problem**
>
> Simply assigning one variable to another, exactly variable_two = variable_one, does not create a genuine, independent copy of a mutable list, it only creates a second name pointing to that exact same list.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Genuinely copying a list creates an independent second list, exactly what the backup cart in this topic's real-life example actually needed, avoiding Module 3's identity confusion between two names sharing one object.

---

## 2. Core Concepts

### 2.1 Plain assignment does not copy

list_two = list_one creates a genuinely second name pointing to the exact same list, exactly Module 3's is check would confirm, changes through either name affect the same, single underlying list.

### 2.2 The .copy() method or slicing

list_one.copy(), or the equivalent list_one[:], creates a genuinely new, independent list containing the same items, exactly the backup this topic's real-life example actually needed.

### 2.3 Shallow copy versus deep copy

.copy() performs a shallow copy, genuinely new at the outer level, but a nested list inside it is still shared, a deep copy, using the copy module's deepcopy(), copies genuinely every level independently.

### 2.4 When a shallow copy is genuinely enough

For a genuinely flat list with no nested lists inside it, a shallow copy is completely sufficient, deep copying only matters once nested lists, from the previous topic, are genuinely involved.

| Approach | Result |
|---|---|
| list_two = list_one | Same list, two names, no genuine copy |
| list_two = list_one.copy() | A genuinely new, independent list |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, genuinely copying a list**
>
> Recognize when you genuinely need an independent backup, not just another name for the same list.Use .copy() or [:] for a genuinely flat list with no nesting.Use copy.deepcopy() from the copy module for a nested list needing genuine independence at every level.Verify with is, from Module 3, that the two lists are genuinely separate objects if you are ever unsure.

![A shallow copy creating a new outer list with shared inner ones, a deep copy genuinely independent at every level](images/python-copying-lists/1786100872014-860184801.png)

---

## 4. Architecture & System Design

### 4.1 Copying as a genuine safety boundary

Genuinely copying data before letting it be modified, exactly this topic's backup cart example, is a real, common defensive pattern, protecting an original piece of data from unintended changes made somewhere else.

---

## 5. Examples

### 5.1 A simple example

Demonstrating plain assignment sharing one list, then fixing it with .copy().

### 5.2 A slightly bigger example

The backup shopping cart scenario from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> An undo feature in a real document editing application relies on genuinely copying the document's current state before each edit, using deep copying specifically since a document's structure commonly involves nested data, ensuring each saved undo step remains genuinely independent and unaffected by later edits.

---

## 6. Code Implementation

Here is the backup shopping cart scenario from this topic, shown broken and then fixed correctly.

```python
original_cart = ["Laptop", "Mouse", "Keyboard"]

# Broken, backup_cart is just another name for the same list
backup_cart_broken = original_cart
original_cart.remove("Mouse")
print("Broken backup:", backup_cart_broken)  # Also lost Mouse

original_cart_2 = ["Laptop", "Mouse", "Keyboard"]

# Fixed, backup_cart is a genuinely independent list
backup_cart_fixed = original_cart_2.copy()
original_cart_2.remove("Mouse")
print("Fixed backup:", backup_cart_fixed)  # Still has all three items
```

---

## 7. Libraries & Ecosystem

- The built-in .copy() method and slice syntax [:], both creating a shallow copy directly.
- The copy module's deepcopy() function, for a genuinely independent copy at every level of nesting.
- The is operator, from Module 3, your direct tool for verifying whether two lists are genuinely the same object.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Prevents genuinely unintended changes to an original list from a separate, supposedly independent copy.
- A shallow copy is fast and completely sufficient for a genuinely flat list.
- deepcopy() handles even genuinely deeply nested structures correctly and safely.

### 8.2 Limitations

- A shallow copy still genuinely shares any nested lists inside it, a real, easy-to-miss gotcha.
- deepcopy() is genuinely slower than a shallow copy, worth reserving specifically for when nesting actually matters.

### 8.3 Alternatives to consider

For a genuinely flat list with no nesting at all, .copy() or [:] remains simpler and faster than deepcopy(), reserve deep copying specifically for when nested lists, from the previous topic, are genuinely involved.

---

## 9. Best Practices

- Use .copy() explicitly whenever you genuinely need an independent backup, never rely on plain assignment for that.
- Reach for copy.deepcopy() specifically when the list genuinely contains nested lists needing full independence.
- Verify with is, from Module 3, when you are ever unsure whether two variables genuinely share the same list.

---

## 10. Real Company Usage

Document editing and undo-history features, exactly this topic's production example, rely on genuine copying, often deep copying, to keep each saved state truly independent.

Testing frameworks commonly copy test data before running a test, ensuring one test's modifications never accidentally affect another test's genuinely independent starting data.

Configuration management systems copy default settings before applying user-specific overrides, ensuring the genuine, original defaults remain untouched and reusable.

---

## 11. Hands-on Project

Let us build a small program simulating an undo feature for a text editor, using .copy() to keep each saved state genuinely independent.

```python
document_lines = ["Hello, world!", "This is a test document."]
history = [document_lines.copy()]

document_lines.append("A new line was added.")
history.append(document_lines.copy())

document_lines[0] = "Hello, everyone!"
history.append(document_lines.copy())

print("Current document:", document_lines)
print(f"\nHistory has {len(history)} saved states:")
for i, state in enumerate(history):
    print(f"State {i}: {state}")

print(f"\nOriginal state 0 is genuinely unaffected: {history[0]}")
```

Run this program and notice how every single saved state in history remains genuinely, permanently unchanged even as document_lines continues to change afterward, exactly the safe, independent copying this topic's pattern provides, something plain assignment could never have achieved correctly.

---

## 12. Production Tips & Debugging

- Use .copy() explicitly any time you need a genuinely independent snapshot, never rely on plain assignment.
- Check whether nested lists are involved before choosing between a shallow copy and copy.deepcopy().
- If a "copy" seems to change unexpectedly alongside the original, verify with is, from Module 3, whether it is genuinely a separate object.

> **Common mistake**
>
> Using .copy() on a list containing nested lists, assuming it created a fully independent copy, then being surprised when modifying a nested list inside the "copy" also changes the corresponding nested list in the original, since a shallow copy only creates a new outer list while genuinely still sharing every inner one.

---

## 13. Summary

Genuinely copying a list creates an independent second list, exactly what the backup cart in this topic's real-life example actually needed, avoiding Module 3's identity confusion between two names sharing one object.

- .copy() or [:] creates a shallow copy, sufficient for a genuinely flat list.
- copy.deepcopy() creates a fully independent copy at every level, necessary once nested lists are genuinely involved.
- The final topic in this module covers sorting lists in depth, including custom sort orders using exactly the kind of key functions Module 6's enumerate and zip topic briefly previewed.
