# for Loop

*Python › Loops*

Source: https://algorithmxlr8.io/languages/python/module-6-loops/python-for-loop

Every program you have written so far runs each line exactly once, top to bottom. This module changes that entirely, starting with the for loop, which repeats a block of code once for every single item in a collection, without you ever writing that block out more than once.

This is genuinely one of the most transformative ideas in this entire course, letting a program process ten items, or ten million, using the exact same handful of lines of code.

![The for loop, repeats once per item in a collection, no manual repetition needed](images/python-for-loop/1786098415188-608630948.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A teacher needed to print a report card comment for every student in a class of thirty, and writing thirty nearly identical print() statements by hand felt genuinely absurd. A for loop let them write the exact printing logic once, then automatically run it for every single name in a list of students, producing all thirty comments from just a few lines of code.

### 1.2 The business problem

> **The business problem**
>
> Writing out the exact same operation repeatedly for every item in a collection, by hand, does not scale, it becomes genuinely impossible once the collection grows beyond a handful of items.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> The for loop lets you run the same block of code once for every item in a collection automatically, exactly the report card comment problem in this topic's classroom example, no matter how many items there genuinely are.

---

## 2. Core Concepts

### 2.1 The basic for loop syntax

for item in collection:, followed by an indented block, exactly Module 1's indentation rules, runs that block once for every single item in the collection, in order.

### 2.2 The loop variable

item, the name right after for, is a genuinely new variable that holds a different value from the collection on each pass through the loop, you choose its name freely.

### 2.3 Looping over different collection types

A for loop works over a list, a string, character by character, or any other iterable collection, covered more fully once you reach Modules 8 through 11.

### 2.4 The loop ends naturally

A for loop automatically stops once it has processed every single item, with no manual counting or stopping condition needed at all.

| Collection | What the Loop Variable Holds Each Time |
|---|---|
| A list of names | One individual name |
| A string | One individual character |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing your first for loop**
>
> Write for, a name for your loop variable, and in.Add the collection you want to loop over, and a colon.Indent the code that should run once per item.Python automatically repeats that block for every item, then continues after the loop.

![The next item existing, the block running for it, looping back until no more items remain, then the loop ending](images/python-for-loop/1786098417622-577734110.png)

---

## 4. Architecture & System Design

### 4.1 for loops as the foundation of processing data

Nearly every program that processes a real collection of data, orders, users, files, relies on a for loop at its core, making this genuinely one of the most important patterns in the entire course.

---

## 5. Examples

### 5.1 A simple example

Looping over a short list of fruits and printing each one.

### 5.2 A slightly bigger example

The report card comment example from this topic's real-life example.

### 5.3 A real-world production example

> **Real-world production example**
>
> An e-commerce system sending order confirmation emails loops over every item in a customer's order using a for loop, building a detailed receipt listing each product, exactly the same one-block-runs-many-times pattern this topic teaches, applied to a real, everyday online purchase.

---

## 6. Code Implementation

Here is the report card comment example from this topic, worked out fully in code.

```python
students = ["Aarav", "Priya", "Rohan", "Sneha"]

for student in students:
    print(f"{student}, great work this term, keep it up!")

print("All report cards generated")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, the for loop is core built-in Python syntax.
- range(), covered in an upcoming topic in this module, often used with for loops to repeat something a fixed number of times.
- Lists, covered fully in Module 8, the most commonly looped-over collection type.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Eliminates the need to write repetitive, nearly identical code by hand, exactly this topic's classroom example.
- Automatically handles collections of any size, from a handful of items to millions.
- Reads clearly, directly expressing "do this for every item" in genuinely readable Python.

### 8.2 Limitations

- A for loop over a genuinely massive collection can take real time to complete, a consideration for performance-sensitive code.
- Modifying a collection while looping over it directly can cause genuinely confusing, unexpected behavior.

### 8.3 Alternatives to consider

For repeating something a specific number of times without an existing collection, or repeating until a condition changes, the while loop, the next topic, offers a genuinely different, complementary looping style.

---

## 9. Best Practices

- Choose a genuinely descriptive loop variable name, like student rather than a single unclear letter, for readable code.
- Avoid modifying a list while directly looping over it, this can cause items to be skipped or processed twice.
- Use a for loop specifically when you are processing every item in an existing collection.

---

## 10. Real Company Usage

E-commerce order processing, exactly this topic's production example, relies on for loops constantly to handle every item in a customer's order.

Data analysis and reporting tools use for loops extensively to process every row of a dataset, building summaries and calculations from real, large-scale data.

Email and notification systems loop over every recipient in a list, sending a personalized message to each one using exactly this topic's pattern.

---

## 11. Hands-on Project

Let us build a small program calculating the total cost of a shopping list, using a for loop to process each item and accumulate a running total.

```python
shopping_list = [
    {"item": "Rice", "price": 120},
    {"item": "Milk", "price": 60},
    {"item": "Bread", "price": 40},
    {"item": "Eggs", "price": 90},
]

total_cost = 0

for product in shopping_list:
    print(f"{product['item']}: Rs. {product['price']}")
    total_cost += product['price']

print(f"\nTotal cost: Rs. {total_cost}")
```

This program previews a dictionary, covered fully in Module 10, but you can already see the for loop doing exactly its core job, processing every single item in the shopping list once, printing its details, and accumulating a running total using Module 3's assignment shortcut, exactly the kind of everyday data processing this topic's pattern is genuinely built for.

---

## 12. Production Tips & Debugging

- Print the loop variable inside the loop while debugging, confirming it holds exactly the value you expect on each pass.
- Never add or remove items from a list while directly looping over that same list.
- Consider whether you are processing an existing collection, for loop, or repeating until a condition changes, while loop, the next topic.

> **Common mistake**
>
> Accidentally reusing the loop variable name outside the loop for something unrelated, causing genuine confusion later in the program about what that variable currently holds, since it retains the value from the loop's very last iteration even after the loop itself has finished.

---

## 13. Summary

The for loop lets you run the same block of code once for every item in a collection automatically, exactly the report card comment problem in this topic's classroom example, no matter how many items there genuinely are.

- for item in collection: repeats its indented block once per item, ending automatically.
- It suits processing an existing collection, from a short list to millions of real records.
- The next topic covers the while loop, which repeats based on a condition rather than a fixed collection of items.
