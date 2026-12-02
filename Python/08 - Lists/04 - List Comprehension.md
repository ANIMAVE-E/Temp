# List Comprehension

*Python › Lists*

Source: https://algorithmxlr8.io/languages/python/module-8-lists/python-list-comprehension

You have written the pattern of creating an empty list, looping over something, and calling .append() inside the loop several times already in this module. List comprehension is Python's genuinely elegant, compact way to express exactly that same pattern in a single line.

This is one of the most distinctly "Pythonic" features in the entire language, once you understand it, you will genuinely reach for it constantly instead of the longer, four-line loop-and-append pattern.

![List Comprehension, build a new list in one line, replacing a genuine for-loop-and-append pattern](images/python-list-comprehension/1786100753557-254235788.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed to convert a list of prices in rupees into a genuinely new list with a 10 percent discount applied to each one. Writing the full loop, creating an empty list, looping over the original, calculating the discount, and appending the result, took four separate lines. Rewriting it as discounted = [price * 0.9 for price in prices] expressed the exact same logic in one single, genuinely readable line.

### 1.2 The business problem

> **The business problem**
>
> The genuinely common pattern of building a new list by transforming or filtering every item in an existing one takes four separate lines with a plain loop, adding real, repetitive ceremony for such a common task.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> List comprehension lets you build a new list from an existing one in a single, readable line, exactly the discount calculation in this topic's real-life example, replacing the longer loop-and-append pattern.

---

## 2. Core Concepts

### 2.1 The basic comprehension syntax

[expression for item in collection] builds a genuinely new list, applying expression to every single item in collection, exactly this topic's discount example.

### 2.2 Adding a condition, filtering

Adding if condition at the end, like [item for item in collection if item > 0], includes only the items genuinely matching that condition in the resulting new list.

### 2.3 Comprehension versus a plain loop

A list comprehension and the equivalent for-loop-and-append pattern produce exactly the same result, comprehension is purely a more compact, often more readable way to write it for this specific, common case.

### 2.4 Keep it genuinely readable

A comprehension works best for a genuinely simple transformation or filter, an overly complex one crammed into one line becomes hard to read, and a plain loop remains the clearer choice at that point.

| Style | Example |
|---|---|
| Plain loop, four lines | Create empty list, loop, calculate, append |
| List comprehension, one line | [price * 0.9 for price in prices] |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a list comprehension**
>
> Identify a genuinely simple loop-and-append pattern in your code.Write [expression for item in collection], applying your transformation to each item.Add if condition at the end if you also genuinely need to filter items.The comprehension produces the exact same new list the longer loop would have.

![A for loop with append taking four lines, a list comprehension producing the same result in one line](images/python-list-comprehension/1786100755794-298097084.png)

---

## 4. Architecture & System Design

### 4.1 Comprehensions throughout real, idiomatic Python

List comprehensions appear constantly across real, professional Python code, transforming, filtering, and building new collections cleanly, genuinely considered a hallmark of comfortable, idiomatic Python style.

---

## 5. Examples

### 5.1 A simple example

A comprehension squaring every number in a short list.

### 5.2 A slightly bigger example

The discount calculation from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A data cleaning script processing a large list of user-submitted email addresses uses a list comprehension with a filtering condition to build a genuinely new list containing only the properly formatted, valid ones, cleanly combining transformation and filtering in one readable line.

---

## 6. Code Implementation

Here is the discount calculation example from this topic, shown both the long way and the comprehension way.

```python
prices = [500, 1200, 750, 300]

# The long way, four lines
discounted_long = []
for price in prices:
    discounted_long.append(price * 0.9)
print(discounted_long)

# The list comprehension way, one line
discounted_short = [price * 0.9 for price in prices]
print(discounted_short)

# With a filtering condition
expensive_items = [price for price in prices if price > 500]
print(expensive_items)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, list comprehension is core built-in Python syntax.
- Dictionary and set comprehensions, covered in Modules 10 and 11, applying this exact same idea to those collection types.
- map() and filter(), covered in Module 21, an alternative, older approach to similar transformation and filtering tasks.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely concise, expressing a common four-line pattern in one readable line, exactly this topic's discount example.
- Often considered more idiomatic and immediately recognizable to experienced Python developers than an equivalent loop.
- Combines transformation and filtering cleanly in one single, compact expression.

### 8.2 Limitations

- An overly complex comprehension, crammed with too much logic, becomes genuinely hard to read.
- Genuinely unsuited to logic requiring multiple statements or several lines, a plain loop remains clearer there.

### 8.3 Alternatives to consider

For genuinely complex, multi-step logic that does not fit cleanly into one readable expression, a plain for loop, from Module 6, remains the clearer, more appropriate choice over a comprehension.

---

## 9. Best Practices

- Use a comprehension for a genuinely simple transformation or filter, exactly this topic's discount and filtering examples.
- Switch to a plain loop the moment the logic grows complex enough to hurt one-line readability.
- Combine transformation and filtering in one comprehension only when both genuinely stay simple and clear.

---

## 10. Real Company Usage

Data cleaning and transformation scripts, exactly this topic's production example, use list comprehensions constantly for building filtered, transformed datasets cleanly.

Code review at professional Python companies commonly recommends converting a genuinely simple loop-and-append pattern into a comprehension for improved readability.

API and data processing layers across real applications use list comprehensions extensively for quick, readable data reshaping between formats.

---

## 11. Hands-on Project

Let us build a small program processing a list of student scores, using list comprehensions for several genuinely different transformations and filters.

```python
scores = [45, 88, 92, 38, 67, 55, 100, 29]

passing_scores = [score for score in scores if score >= 40]
print("Passing scores:", passing_scores)

grades = ["A" if s >= 90 else "B" if s >= 75 else "C" if s >= 40 else "F" for s in scores]
print("Grades:", grades)

bonus_applied = [min(score + 5, 100) for score in scores]
print("Scores with bonus (capped at 100):", bonus_applied)

failing_count = len([score for score in scores if score < 40])
print(f"\nNumber of failing scores: {failing_count}")
```

Run this program and see list comprehensions doing genuinely real, practical work, filtering passing scores, assigning grades using a nested ternary expression from Module 5, applying a capped bonus, and even counting failures, all in single, readable lines, exactly the concise, powerful pattern this topic establishes.

---

## 12. Production Tips & Debugging

- Keep each comprehension focused on one genuinely simple transformation or filter.
- Break a comprehension back into a plain loop the moment it starts feeling hard to read at a glance.
- Test a comprehension's logic in the REPL, from Module 1, on a small sample before applying it to real, larger data.

> **Common mistake**
>
> Nesting too much logic into one comprehension, like combining multiple conditions, transformations, and a nested loop all in a single line, producing code that is technically valid but genuinely much harder to read and debug than the equivalent plain loop would have been.

---

## 13. Summary

List comprehension lets you build a new list from an existing one in a single, readable line, exactly the discount calculation in this topic's real-life example, replacing the longer loop-and-append pattern.

- [expression for item in collection if condition] covers transformation and filtering together cleanly.
- It suits genuinely simple logic, a plain loop remains clearer once complexity grows.
- The next topic covers nested lists, lists genuinely containing other lists, for representing two-dimensional or hierarchical data.
