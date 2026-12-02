# Nested Lists

*Python › Lists*

Source: https://algorithmxlr8.io/languages/python/module-8-lists/python-nested-lists

Every list so far in this module has held simple values, numbers or strings. A nested list takes this further, a list genuinely containing other lists as its items, letting you represent two-dimensional or grouped data naturally, exactly like Module 6's nested loops processed a genuinely two-dimensional structure.

This is exactly how you would represent a spreadsheet, a game board, or any data genuinely organized into rows and columns, directly using Python's own list type.

![A Nested List, a list genuinely containing other lists, for grids, tables, and grouped data](images/python-nested-lists/1786100811671-972054093.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A teacher needed to store exam scores for an entire class, organized by student, where each student genuinely had several separate scores across different subjects. A nested list, scores = [[85, 90, 78], [92, 88, 95], [70, 65, 80]], represented this naturally, each inner list holding one student's scores, with the outer list holding every student together.

### 1.2 The business problem

> **The business problem**
>
> Some real data genuinely has more than one dimension, students and their scores, rows and columns of a spreadsheet, and a single flat list cannot naturally represent that genuine structure.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A nested list lets you represent genuinely two-dimensional or grouped data naturally, exactly the class scores in this topic's real-life example, using Python's own familiar list type at every level.

---

## 2. Core Concepts

### 2.1 A list of lists

A nested list is genuinely just a regular list where each item happens to be another list, no new syntax is needed beyond what you already know.

### 2.2 Accessing an inner list

Indexing the outer list, exactly Module 8's indexing topic, gets you an entire inner list, like scores[0] getting the first student's complete list of scores.

### 2.3 Accessing a specific inner value

Chaining two indices together, like scores[0][1], first gets the inner list, then indexes into that specific inner list to get one exact value, exactly this topic's core access pattern.

### 2.4 Looping over a nested list

Processing every value in a nested list typically uses Module 6's nested loops, an outer loop over the outer list, an inner loop over each inner list.

| Access | Result |
|---|---|
| scores[0] | The first student's entire list of scores |
| scores[0][1] | The first student's second score specifically |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, working with a nested list**
>
> Create a nested list, with each inner list representing one genuine group or row.Access an entire inner list with a single index, exactly like any list.Chain two indices together to reach one specific value inside a specific inner list.Use Module 6's nested loops to process every single value across the entire structure.

![A grid indexed at row 1 giving the second inner list, then indexed at position 2 giving one specific cell](images/python-nested-lists/1786100813812-203146727.png)

---

## 4. Architecture & System Design

### 4.1 Nested lists for genuinely structured, grouped data

Nested lists fit naturally wherever real data genuinely groups into rows, categories, or a grid, a spreadsheet, a game board, or per-student records, exactly this topic's class scores example applied broadly.

---

## 5. Examples

### 5.1 A simple example

A small 2 by 2 nested list, accessed with chained indexing.

### 5.2 A slightly bigger example

The class scores example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A tic-tac-toe game represents its 3 by 3 board as a nested list, with each inner list representing one row, letting the game check any specific cell, or an entire row, column, or diagonal, directly using this topic's indexing patterns.

---

## 6. Code Implementation

Here is the class scores example from this topic, worked out fully in code.

```python
scores = [
    [85, 90, 78],
    [92, 88, 95],
    [70, 65, 80],
]

student_names = ["Aarav", "Priya", "Rohan"]

for i in range(len(scores)):
    student_average = sum(scores[i]) / len(scores[i])
    print(f"{student_names[i]}: {scores[i]}, Average: {round(student_average, 2)}")

print(f"\nAarav's second score: {scores[0][1]}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, nested lists use nothing beyond the plain list type.
- Module 6's nested loops, the standard way to process every value across a nested list.
- NumPy, a popular external library offering a genuinely more powerful, specialized array type for serious numerical grid data.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Naturally represents genuinely two-dimensional or grouped data, exactly this topic's class scores example.
- Uses nothing beyond the familiar list type and syntax you already fully understand.
- Chained indexing reaches any specific value directly and predictably.

### 8.2 Limitations

- Genuinely nested indexing, like scores[0][1], can become harder to read with several levels of depth.
- For genuinely serious, large-scale numerical grid data, a plain nested list is less efficient than a specialized tool like NumPy.

### 8.3 Alternatives to consider

For a genuinely large, purely numerical grid needing fast mathematical operations, the external NumPy library offers a specialized, far more efficient array type than a plain nested list.

---

## 9. Best Practices

- Keep inner lists genuinely consistent in length where the structure represents a real grid or table.
- Use clear, descriptive names, like scores and student_names, exactly this topic's pattern, to keep parallel structures easy to follow.
- Consider NumPy for genuinely large-scale, purely numerical grid data needing serious performance.

---

## 10. Real Company Usage

Game development, exactly this topic's tic-tac-toe example, commonly represents a game board directly as a nested list for its natural row-and-column structure.

Educational platforms use nested lists extensively to store per-student, per-subject data, exactly this topic's core example, at genuine scale across real classrooms.

Spreadsheet-processing tools frequently represent tabular data as a nested list before converting it to a more specialized format for further analysis.

---

## 11. Hands-on Project

Let us build a small program checking rows in a simple tic-tac-toe board, using nested list indexing to check for a winner in any row.

```python
board = [
    ["X", "X", "X"],
    ["O", "X", "O"],
    ["O", "O", "X"],
]

def print_board(b):
    for row in b:
        print(" | ".join(row))
    print("-" * 9)

print_board(board)

for i, row in enumerate(board):
    if row[0] == row[1] == row[2] and row[0] != "":
        print(f"Row {i} is a winning row for {row[0]}!")
        break
else:
    print("No winning row found")
```

This program previews enumerate() from Module 6 and the for-else pattern also from Module 6, but you can already see nested list indexing doing exactly its job, checking every single row of the game board directly, exactly the kind of grid-based logic this topic's nested list pattern is genuinely built for.

---

## 12. Production Tips & Debugging

- Print an entire inner list first while debugging, before drilling further into chained indexing.
- Keep inner list lengths genuinely consistent when representing a real grid, an uneven nested list is easy to misindex.
- Use Module 6's enumerate() when you genuinely need both the index and the inner list together while looping.

> **Common mistake**
>
> Confusing the order of chained indices, like writing scores[1][0] when scores[0][1] was actually intended, silently accessing a completely different student's or position's value with no error at all, since both indices are technically valid.

---

## 13. Summary

A nested list lets you represent genuinely two-dimensional or grouped data naturally, exactly the class scores in this topic's real-life example, using Python's own familiar list type at every level.

- Chained indexing, like scores[0][1], reaches a specific value across two levels of nesting.
- Module 6's nested loops remain the standard way to process every value across the entire structure.
- The next topic covers copying lists, an important, genuinely subtle topic given lists are mutable, exactly Module 2's mutability concept revisited here.
