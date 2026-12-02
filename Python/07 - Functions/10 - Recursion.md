# Recursion

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-recursion

This closing topic of Module 7 covers recursion, a genuinely different way of thinking about repetition, where a function solves a problem by calling itself with a smaller version of that same problem, until it reaches a case simple enough to answer directly.

Recursion can feel genuinely unfamiliar at first, but certain problems, especially ones with a naturally repeating, self-similar structure, become remarkably clean to express once you understand this pattern.

![Recursion, a function that genuinely calls itself, with a base case that stops it](images/python-recursion/1786100478160-619374270.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed to calculate a factorial, 5 factorial being 5 times 4 times 3 times 2 times 1, and noticed that 5 factorial is genuinely just 5 times 4 factorial, and 4 factorial is genuinely just 4 times 3 factorial, the exact same smaller problem repeating. Writing a function that called itself with a smaller number each time, stopping at 1, captured this genuinely self-similar structure directly and elegantly, without needing a manual loop at all.

### 1.2 The business problem

> **The business problem**
>
> Some problems are genuinely defined in terms of a smaller version of themselves, and forcing that kind of naturally self-similar structure into a manual loop can sometimes feel genuinely less direct than the problem's own natural definition.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Recursion lets a function solve a problem by calling itself with a smaller version of it, exactly the factorial calculation in this topic's real-life example, matching a naturally self-similar problem's own structure directly.

---

## 2. Core Concepts

### 2.1 A function calling itself

A recursive function genuinely calls itself, directly by its own name, from somewhere inside its own body, exactly this topic's factorial function calling itself with a smaller number.

### 2.2 The base case, where recursion stops

Every recursive function needs a base case, a genuinely simple condition where it returns a direct answer without calling itself again, exactly like this topic's factorial stopping at 1, preventing infinite recursion.

### 2.3 The recursive case, calling itself with a smaller problem

The recursive case is where the function genuinely calls itself again, but with a smaller, simpler version of the original problem, gradually working its way toward the base case.

### 2.4 The call stack

Each recursive call genuinely waits on the Python call stack for the ones after it to finish, meaning a genuinely very deep recursion can eventually exhaust that stack, a real, practical limit worth knowing about.

| Case | What Happens |
|---|---|
| Base case | Returns a direct answer, no further recursive call |
| Recursive case | Calls itself again with a smaller version of the problem |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a recursive function safely**
>
> Identify a genuine base case, the simplest version of the problem, answerable directly.Write that base case first, returning its direct answer with no further recursive call.Write the recursive case, calling the function itself with a genuinely smaller version of the problem.Confirm every recursive call genuinely moves closer to the base case, never further away.

![The base case reached, stopping and returning directly, versus the recursive case calling itself with a smaller problem](images/python-recursion/1786100481103-133796442.png)

---

## 4. Architecture & System Design

### 4.1 Where recursion genuinely fits

Recursion fits naturally for genuinely self-similar problems, factorial and Fibonacci calculations, navigating a tree-shaped folder structure, or exploring a genuinely nested data structure, all problems with a naturally recursive, self-referencing definition.

---

## 5. Examples

### 5.1 A simple example

A recursive function counting down from a number to zero.

### 5.2 A slightly bigger example

The factorial calculation from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> File system tools that need to calculate the total size of a folder, including every file inside every nested subfolder, commonly use recursion directly, since a folder's total size is genuinely defined as the sum of its files plus the total size of each subfolder, exactly the same self-similar structure this topic's factorial example demonstrates.

---

## 6. Code Implementation

Here is the factorial calculation from this topic, worked out fully in code.

```python
def factorial(n):
    if n == 1:
        return 1  # Base case
    return n * factorial(n - 1)  # Recursive case

print(factorial(5))
print(factorial(1))
print(factorial(7))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, recursion uses nothing beyond a function calling itself.
- The while loop and for loop, from Module 6, an alternative, often more common approach to genuine repetition.
- sys.setrecursionlimit(), a built-in tool for adjusting Python's default recursion depth limit, used rarely and carefully.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Matches a genuinely self-similar problem's own natural definition directly, exactly this topic's factorial example.
- Can express certain problems, like exploring a nested tree structure, more cleanly than an equivalent loop.
- A genuinely elegant technique once you become comfortable identifying the base and recursive cases.

### 8.2 Limitations

- Genuinely deep recursion can exhaust Python's call stack, raising a RecursionError.
- Often less efficient than an equivalent loop, from Module 6, due to the real overhead of repeated function calls.

### 8.3 Alternatives to consider

For most genuinely straightforward repetition, a for loop or while loop, from Module 6, remains simpler and more efficient than recursion, reserve recursion for problems with a genuinely self-similar, recursive structure.

---

## 9. Best Practices

- Always define a genuine base case first, preventing infinite recursion and an eventual RecursionError.
- Confirm every recursive call genuinely moves closer to the base case, never staying the same or moving further away.
- Prefer a loop, from Module 6, for genuinely simple repetition, reserving recursion for naturally self-similar problems.

---

## 10. Real Company Usage

File system and directory traversal tools, exactly this topic's production example, commonly use recursion for their naturally nested, tree-shaped structure.

Parsing tools working with genuinely nested data, like deeply nested JSON, often use recursion to process each level cleanly.

Technical interviews frequently test recursion specifically, since it reveals whether a candidate can identify a base case and a genuinely shrinking recursive case correctly.

---

## 11. Hands-on Project

Let us build a small program calculating the sum of all numbers in a genuinely nested list structure, using recursion to handle any depth of nesting cleanly.

```python
def sum_nested_list(data):
    total = 0
    for item in data:
        if isinstance(item, list):
            total += sum_nested_list(item)  # Recursive case
        else:
            total += item  # Base case, a plain number
    return total

nested_numbers = [1, 2, [3, 4, [5, 6]], 7, [8, [9, 10]]]
result = sum_nested_list(nested_numbers)
print(f"Sum of all numbers, at any depth: {result}")
```

Run this program to see recursion cleanly handle a genuinely unpredictable, arbitrarily nested list structure, calling itself deeper into each nested list until it reaches a plain number, exactly the self-similar problem structure this topic's technique is built for, something a simple loop alone could not handle nearly as elegantly.

---

## 12. Production Tips & Debugging

- Always verify a genuine base case exists and is actually reachable, or your function will recurse until Python raises a RecursionError.
- Trace through a small example by hand while debugging, following exactly how each recursive call shrinks the problem.
- Consider whether a genuinely simpler loop, from Module 6, might solve the same problem more efficiently before reaching for recursion.

> **Common mistake**
>
> Writing a recursive function with no genuine base case, or one that is never actually reachable, like a countdown function that keeps calling itself with one less than the current number but never actually checks for reaching zero, causing Python to recurse indefinitely until it hits its recursion limit and raises a RecursionError.

---

## 13. Summary

Recursion lets a function solve a problem by calling itself with a smaller version of it, exactly the factorial calculation in this topic's real-life example, matching a naturally self-similar problem's own structure directly.

- A genuine base case stops the recursion, a recursive case calls the function again with a smaller problem.
- It suits naturally self-similar problems, like nested structures, while a loop remains simpler for straightforward repetition.
- This closes out Module 7, having covered defining functions, parameters, default and keyword arguments, args and kwargs, return values, docstrings, scope, lambda functions, and now recursion, everything needed to write genuinely reusable, well-organized code. The next module covers lists, Python's first mutable collection type, and the natural next step after everything this module has built.
