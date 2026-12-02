# Arithmetic Operators

*Python › Operators*

Source: https://algorithmxlr8.io/languages/python/module-3-operators/python-arithmetic-operators

Module 2 covered the different types of data Python can store. Module 3 covers operators, the symbols that actually do something with that data. This first topic covers arithmetic operators, the ones performing basic math, addition, subtraction, multiplication, division, and a few Python-specific ones.

You have already used + a few times in earlier modules. This topic covers every arithmetic operator Python offers, including two, floor division and the modulus operator, that are genuinely useful but less familiar if you are new to programming.

![Arithmetic Operators, plus minus times divide and more, the math your program actually does](images/python-arithmetic-operators/1786097211920-330608334.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A teacher wanted to split 23 students into groups of 5 for a project, and needed to know both how many full groups of 5 she could make, and how many students would be left over needing to join an existing group. Using floor division, 23 // 5, gave her 4 full groups, and the modulus operator, 23 % 5, gave her exactly 3 leftover students, both answers computed instantly with two simple operators.

### 1.2 The business problem

> **The business problem**
>
> Real calculations often need more than just basic addition and subtraction, splitting items into groups, calculating a remainder, or raising a number to a power, all genuinely common needs in real programs.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Arithmetic operators let your program perform the actual math it needs, from simple addition to floor division and modulus, exactly the tools needed for this topic's group-splitting example.

---

## 2. Core Concepts

### 2.1 The basic four, plus and minus, times and divide

+, -, *, and / perform addition, subtraction, multiplication, and true division, with / always producing a float result, even when dividing two whole numbers evenly.

### 2.2 Floor division with //

// divides two numbers and rounds down to the nearest whole number, exactly this topic's example of finding 4 full groups from 23 students divided by 5.

### 2.3 Modulus with %

% gives you the remainder left over after division, exactly this topic's example finding 3 leftover students.

### 2.4 Exponentiation with **

** raises a number to a power, like 2 ** 3, which equals 8, genuinely useful for calculations involving growth, area, or compound interest.

| Operator | Meaning | Example Result |
|---|---|---|
| +, * | Add, multiply | 5 + 3 is 8 |
| / | True division, always a float | 7 / 2 is 3.5 |
| //, % | Floor division, remainder | 7 // 2 is 3, 7 % 2 is 1 |
| ** | Exponentiation | 2 ** 3 is 8 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, choosing the right arithmetic operator**
>
> Use the basic plus, minus, and star symbols for straightforward addition, subtraction, and multiplication.Use the single slash when you genuinely need a precise decimal result.Use double slash when you only need the whole number of groups, discarding any remainder.Use percent specifically when you need that leftover remainder itself.

![7 divided by 2 using true division gives 3.5, while floor division gives 3](images/python-arithmetic-operators/1786097215949-557604178.png)

---

## 4. Architecture & System Design

### 4.1 Where these operators show up in real code

Floor division and modulus specifically appear constantly in real programs, pagination logic, splitting data into batches, and checking whether a number is even or odd, exactly this topic's group-splitting scenario applied broadly.

---

## 5. Examples

### 5.1 A simple example

Basic addition, subtraction, and multiplication on two numbers.

### 5.2 A slightly bigger example

Using floor division and modulus together, exactly this topic's group-splitting example.

### 5.3 A real-world production example

> **Real-world production example**
>
> A website showing 100 products with 10 per page uses floor division and modulus together to calculate exactly how many pages are needed and whether the last page is genuinely full or partially filled, the same two operators from this topic's classroom example, just applied to web pagination instead of student groups.

---

## 6. Code Implementation

Here is the classroom grouping example from this topic, worked out in code.

```python
total_students = 23
group_size = 5

full_groups = total_students // group_size
leftover_students = total_students % group_size

print("Full groups of 5:", full_groups)
print("Leftover students:", leftover_students)

power_example = 2 ** 10
print("2 to the power of 10 is:", power_example)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, arithmetic operators are core built-in Python syntax.
- The math module, covered later in this course, for more advanced operations like square roots and logarithms.
- The round() function, from Module 2, often used alongside division to control decimal precision.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Covers every common mathematical need directly, with no extra imports required for basic operations.
- Floor division and modulus give you exactly the two pieces of information needed when splitting a total into groups.
- Exponentiation with ** is genuinely simpler to write than a separate power function.

### 8.2 Limitations

- / always returns a float, even when dividing evenly, something to remember if you specifically expect a whole number.
- Dividing by zero with any of these operators raises a ZeroDivisionError, a genuine case worth handling carefully.

### 8.3 Alternatives to consider

For more advanced math, like square roots or trigonometry, the built-in math module, covered later in this course, extends well beyond what these basic operators alone can do.

---

## 9. Best Practices

- Use // specifically when you need a whole number of groups, not / followed by manually discarding the decimal.
- Remember % is genuinely useful for checking if a number is even, number % 2 == 0.
- Watch for division by zero, especially when a divisor comes from user input or an external data source.

---

## 10. Real Company Usage

E-commerce websites use floor division and modulus constantly for pagination, exactly this topic's production example, splitting large product catalogs across multiple pages.

Financial applications rely heavily on precise arithmetic operators, often paired with the decimal module from Module 2, for calculating interest, taxes, and totals correctly.

Scheduling and batch-processing systems use modulus specifically to distribute work evenly, like assigning every third task to a different worker.

---

## 11. Hands-on Project

Let us build a small program that distributes a set of tasks evenly among a team, using floor division and modulus together, exactly this topic's core pattern.

```python
total_tasks = 47
team_members = 6

tasks_per_person = total_tasks // team_members
extra_tasks = total_tasks % team_members

print("Each team member gets at least:", tasks_per_person, "tasks")
print("Extra tasks to distribute one by one:", extra_tasks)

total_check = (tasks_per_person * team_members) + extra_tasks
print("Verification, total tasks accounted for:", total_check)
```

Run this program and see exactly how floor division and modulus, working together, correctly split an uneven number of tasks among a team, with the final verification line confirming every single task is genuinely accounted for.

---

## 12. Production Tips & Debugging

- Always check a divisor is not zero before dividing, especially when it comes from a variable rather than a fixed number.
- Remember // rounds toward negative infinity for negative numbers, a subtle detail worth testing if your numbers can be negative.
- Use parentheses to make the order of operations explicit in a complex calculation, even where not strictly required.

> **Common mistake**
>
> Using / when // was actually intended, like calculating pages_needed = total_items / items_per_page and getting a confusing float like 4.7 instead of the expected whole number of pages, when total_items // items_per_page, possibly adjusted for a partial last page, was the actually correct approach.

---

## 13. Summary

Arithmetic operators let your program perform the actual math it needs, from simple addition to floor division and modulus, exactly the tools needed for this topic's group-splitting example.

- Plus, minus, star, and slash handle the basics, while double slash and percent handle whole groups and remainders specifically.
- ** handles exponentiation cleanly, without needing a separate function.
- The next topic covers comparison operators, used to compare two values and produce a boolean result.
