# Nested Loops

*Python › Loops*

Source: https://algorithmxlr8.io/languages/python/module-6-loops/python-nested-loops

You already previewed a nested conditional back in Module 5, an if inside another if. Nested loops follow the exact same idea, but with loops, a for or while loop written genuinely inside another one, essential for working with data that has more than one dimension, like a grid or a table.

This topic covers exactly how nested loops execute, and a genuinely important detail, the inner loop runs completely for every single pass of the outer loop.

![Nested Loops, a loop genuinely inside another loop, for grids, tables, and multi-dimensional data](images/python-nested-loops/1786098735777-12662203.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A teacher wanted to print a seating chart for a classroom with 5 rows and 6 seats per row, needing to process every single seat in every single row. An outer loop iterating over each row, with an inner loop iterating over each seat within that row, correctly printed all thirty seats, exactly one row at a time, exactly the two-dimensional structure a nested loop naturally represents.

### 1.2 The business problem

> **The business problem**
>
> A single loop can only process one dimension of data at a time, but real data, like a grid, a table, or a seating chart, often genuinely has two dimensions, rows and columns, both needing to be processed together.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Nested loops let you process genuinely two-dimensional data, like the classroom seating chart in this topic's real-life example, with an inner loop running completely for every single pass of an outer loop.

---

## 2. Core Concepts

### 2.1 An inner loop inside an outer loop

A nested loop is simply a for or while loop written inside another loop's indented block, indented one further level, exactly Module 5's nested conditional pattern applied here to loops instead.

### 2.2 The inner loop completes fully each time

For every single pass of the outer loop, the entire inner loop runs completely from start to finish, exactly this topic's seating chart example processing every seat in a row before moving to the next row.

### 2.3 Total iterations multiply

The total number of times the innermost code actually runs is the outer loop's count multiplied by the inner loop's count, exactly 5 rows times 6 seats equals 30 total seats in this topic's example.

### 2.4 break and continue affect only their own loop

Exactly as noted in the earlier break topic, a break or continue inside the inner loop affects only that inner loop, the outer loop continues completely unaffected.

| Loop | Role |
|---|---|
| Outer loop | Controls each row, or the larger dimension |
| Inner loop | Controls each item within that row, the smaller dimension |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a nested loop**
>
> Write your outer for or while loop for the larger dimension.Indent one further level and write the inner loop for the smaller dimension.The inner loop runs completely for each single pass of the outer loop.Once the inner loop finishes, the outer loop advances to its next item.

![The outer loop on one row, the inner loop running completely, then the outer loop moving to the next row](images/python-nested-loops/1786098738034-276091308.png)

---

## 4. Architecture & System Design

### 4.1 Nested loops for genuinely multi-dimensional data

Nested loops appear naturally wherever data genuinely has more than one dimension, a spreadsheet's rows and columns, a game board's grid, or comparing every item in one list against every item in another.

---

## 5. Examples

### 5.1 A simple example

A nested loop printing a simple 3 by 3 grid of asterisks.

### 5.2 A slightly bigger example

The classroom seating chart from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A spreadsheet processing tool uses nested loops to read every cell in a table, an outer loop for each row and an inner loop for each column within that row, exactly this topic's seating chart pattern, applied to real, genuine tabular business data.

---

## 6. Code Implementation

Here is the classroom seating chart example from this topic, worked out fully in code.

```python
rows = 3
seats_per_row = 4

for row in range(1, rows + 1):
    for seat in range(1, seats_per_row + 1):
        print(f"Row {row}, Seat {seat}")
    print("---")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, nested loops use nothing beyond core built-in Python syntax.
- range(), from earlier in this module, often used for both the outer and inner loop in a nested structure.
- List comprehensions, covered in Module 8, which can express certain simple nested loop patterns more concisely.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Naturally represents genuinely two-dimensional data, exactly this topic's row-and-seat example.
- Handles comparing every item in one collection against every item in another, a genuinely common real need.
- Straightforward to read once you understand the inner-completes-fully-each-outer-pass rule.

### 8.2 Limitations

- Total iterations multiply, exactly this topic's core rule, meaning nested loops over large collections can genuinely take real time to complete.
- Nesting three or more loops deep becomes genuinely hard to read and maintain, a real sign to reconsider the approach.

### 8.3 Alternatives to consider

For a genuinely simple case building a new list from nested iteration, a nested list comprehension, covered in Module 8, can sometimes express the same logic more concisely than a full nested loop.

---

## 9. Best Practices

- Keep nesting to two levels where practical, restructuring or using functions, from the next module, once it grows deeper.
- Choose genuinely descriptive loop variable names for both the outer and inner loop, like row and seat, not i and j alone.
- Remember total iterations multiply, be mindful of performance with genuinely large nested collections.

---

## 10. Real Company Usage

Spreadsheet and tabular data processing tools, exactly this topic's production example, rely on nested loops constantly to read and process every cell in a real table.

Game development commonly uses nested loops to process every cell in a two-dimensional game board or grid.

Data matching and comparison tools use nested loops to compare every item in one dataset against every item in another, a genuinely common data reconciliation task.

---

## 11. Hands-on Project

Let us build a small program generating a multiplication table grid, using nested loops to process both dimensions, rows and columns, together.

```python
size = 5

print("Multiplication Table")
print("-" * 30)

for row in range(1, size + 1):
    line = ""
    for col in range(1, size + 1):
        product = row * col
        line += f"{product:4}"
    print(line)
```

Run this program to see a genuine, clean grid of multiplication results, built entirely from a nested loop, the outer loop controlling each row and the inner loop building up that entire row's values before moving to the next, exactly the two-dimensional structure this topic's pattern is built for.

---

## 12. Production Tips & Debugging

- Watch for performance concerns, since total iterations multiply, a nested loop over two genuinely large collections can be slow.
- Use clear, descriptive variable names for both loops, avoiding confusion between the outer and inner index.
- Print inside both loops while debugging, confirming each level runs exactly the number of times you expect.

> **Common mistake**
>
> Accidentally reusing the exact same loop variable name for both the outer and inner loop, like using i for both, causing the outer loop's counter to be silently overwritten by the inner loop and producing genuinely wrong, confusing results.

---

## 13. Summary

Nested loops let you process genuinely two-dimensional data, like the classroom seating chart in this topic's real-life example, with an inner loop running completely for every single pass of an outer loop.

- Total iterations multiply, the outer count times the inner count, worth watching for performance.
- Use clear, distinct variable names for the outer and inner loop, avoiding genuine confusion.
- The final topic in this module covers enumerate() and zip(), two genuinely convenient built-in functions that make certain loop patterns noticeably cleaner.
