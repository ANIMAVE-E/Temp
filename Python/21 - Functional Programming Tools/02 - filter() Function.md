# filter() Function

*Python › Functional Programming Tools*

Source: https://algorithmxlr8.io/languages/python/module-21-functional-programming-tools/python-filter-function

The previous topic's map() genuinely transformed every single item, but a Coimbatore textile mill's quality inspector genuinely does something different, they check every bolt of cloth and keep genuinely only the ones passing inspection, rejecting the rest entirely. filter(function, iterable) genuinely does exactly this to data, keeping only the items where a real function returns True, exactly the inspector's pass-or-reject decision applied item by item.

This topic covers filter(), the genuine sibling of the previous topic's map(), selecting rather than transforming, directly building on the exact same Module 20 foundation.

![filter of func and iterable, keeps genuinely only items where func returns True, also lazy exactly like the previous topic map](images/python-filter-function/1786106454228-457376178.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill's quality inspector genuinely checks every single bolt of cloth passing by, keeping only the ones that genuinely pass inspection and rejecting the rest entirely, never transforming the cloth itself, purely deciding keep or reject. filter(passes_inspection, bolts) genuinely does the exact same thing, passes_inspection is genuinely called once per bolt, and only the ones where it returns True genuinely survive into the real result.

### 1.2 The business problem

> **The business problem**
>
> Writing a full Module 6 for loop with an explicit if check and a genuine append() call just to select certain items from a real sequence feels like unnecessary ceremony for such a straightforward decision.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> filter() genuinely selects items matching a real condition in one compact expression, exactly the textile mill inspector's pass-or-reject decision, relying on the exact same Module 20 functions-as-values foundation as the previous topic.

---

## 2. Core Concepts

### 2.1 filter(function, iterable), genuinely the core signature

filter(passes_inspection, bolts) genuinely calls passes_inspection once per item in bolts, keeping genuinely only the ones where it returns a real, truthy value.

### 2.2 A lazy filter object, genuinely like the previous topic's map

filter() genuinely returns a lazy filter object, computing nothing until actually consumed, exactly the previous topic's map object and Module 19's generators.

### 2.3 list(filter(...)), genuinely materializing the real results

Wrapping a filter object in list() genuinely forces every item to actually be tested immediately, producing a real, complete Module 8 list of the survivors.

### 2.4 filter(None, iterable), genuinely a special real shortcut

filter(None, items) genuinely keeps only the items that are already truthy on their own, exactly Module 5's truthy and falsy values, a real, common shortcut for removing empty or zero-ish entries.

| Approach | Genuine Syntax |
|---|---|
| Module 6 for loop | for b in bolts: if passes_inspection(b): results.append(b) |
| filter() | list(filter(passes_inspection, bolts)) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what filter genuinely does**
>
> filter(passes_inspection, bolts) genuinely creates a lazy filter object, computing nothing yet.Wrapping it in list() genuinely triggers testing.passes_inspection is genuinely called once per item, in real order.Only items where it genuinely returned True are collected into the final result.

![filter of is heavy bolt bolts, each bolt genuinely tested one at a time, only genuinely True ones survive into the result](images/python-filter-function/1786106457190-14672047.png)

---

## 4. Architecture & System Design

### 4.1 A selection stage, genuinely distinct from transformation

filter() genuinely represents a real selection stage in a data pipeline, exactly the textile mill's quality inspector, distinctly different from the previous topic's map(), which genuinely transforms rather than selects.

---

## 5. Examples

### 5.1 A simple example

filter() genuinely keeping only the even numbers from a small Module 8 list, compared side by side with the equivalent Module 8 list comprehension.

### 5.2 A slightly bigger example

filter() and the previous topic's map() genuinely chained together, selecting first, then transforming what remains.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Coimbatore textile mill's inventory script genuinely uses filter() to select only bolts below a real minimum stock threshold, exactly this topic's quality inspector idea, flagging them for a fresh, real reorder.

---

## 6. Code Implementation

Here is the textile mill's low-stock filtering from this topic's production example, worked out fully in code.

```python
bolts = [
    {"color": "Red", "meters_left": 12},
    {"color": "Blue", "meters_left": 45},
    {"color": "Green", "meters_left": 8},
    {"color": "White", "meters_left": 60},
    {"color": "Black", "meters_left": 5},
]

def needs_reorder(bolt):
    return bolt["meters_left"] < 15

low_stock = list(filter(needs_reorder, bolts))

print("Bolts needing reorder:")
for bolt in low_stock:
    print(f"  {bolt['color']}: only {bolt['meters_left']}m left")

print(f"Total colors to reorder: {len(low_stock)}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, filter() is a core built-in Python function.
- The previous topic's map(), often genuinely chained directly with filter() in a real data-processing pipeline.
- Module 21's next topic, reduce(), completes the classic three-function set alongside map() and filter().

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely more compact than writing out a full Module 6 for loop with an explicit if and append().
- Stays genuinely lazy until wrapped in list() or otherwise consumed, exactly the previous topic's map().
- Reads clearly once familiar, exactly this topic's needs_reorder selection in one direct line.

### 8.2 Limitations

- A genuinely complex selection condition with multiple real checks often reads more clearly as a plain Module 6 for loop instead.
- filter() genuinely produces a single-use object, consumed once and then empty, exactly the previous topic's map().

### 8.3 Alternatives to consider

Module 8's list comprehension with an if clause, [x for x in items if condition(x)], genuinely achieves the exact same result and is widely considered more Pythonic for most real, everyday cases.

---

## 9. Best Practices

- Prefer a Module 8 list comprehension with if for most genuinely everyday filtering needs.
- Reach for filter() specifically when an existing, already-named condition function, exactly needs_reorder, is being reused directly.
- Chain filter() and map() together, exactly the bigger example, when a real pipeline genuinely needs both selecting and transforming.

---

## 10. Real Company Usage

Inventory and monitoring systems at genuinely real companies commonly use filter() to select records crossing a real threshold, exactly this topic's low-stock reorder example.

Data cleaning pipelines frequently use filter(None, items), exactly this topic's special shortcut, to remove empty or missing values before genuinely real further processing.

---

## 11. Hands-on Project

Let us build a small program filtering genuine student records to find who qualifies for a scholarship.

```python
students = [
    {"name": "Ananya", "marks": 92, "attendance": 95},
    {"name": "Ravi", "marks": 78, "attendance": 60},
    {"name": "Meera", "marks": 88, "attendance": 91},
    {"name": "Kiran", "marks": 65, "attendance": 88},
]

def qualifies_for_scholarship(student):
    return student["marks"] >= 85 and student["attendance"] >= 90

eligible = list(filter(qualifies_for_scholarship, students))

print("Scholarship eligible students:")
for student in eligible:
    print(f"  {student['name']}: {student['marks']} marks, {student['attendance']}% attendance")

print(f"Total eligible: {len(eligible)} out of {len(students)}")
```

Run this program and see filter() genuinely apply a real, two-condition check across every student record, exactly this topic's quality inspector idea, keeping only the ones genuinely meeting both real requirements.

---

## 12. Production Tips & Debugging

- A "" printed directly almost always means list() was genuinely forgotten around a filter() call.
- Test the condition function genuinely on its own, on one sample item, before wrapping it in filter() at all.
- Prefer a list comprehension with if when the filter() expression genuinely starts feeling harder to read than a plain loop would.

> **Common mistake**
>
> Genuinely passing a function that returns None instead of explicitly True or False, exactly forgetting a return statement on one code path, filter() genuinely treats None as falsy and silently drops that item, even when the real intent was to keep it.

---

## 13. Summary

filter() genuinely selects only the items matching a real condition, exactly the Coimbatore textile mill's quality inspector keeping only bolts that genuinely pass inspection, relying on the exact same Module 20 foundation as the previous topic's map().

- filter(function, iterable) genuinely returns a lazy object, list() genuinely materializes the real survivors.
- A Module 8 list comprehension with if often reads more clearly for the exact same selection.
- The next topic, reduce(), covers genuinely combining every item in a sequence down into one single, final value.
