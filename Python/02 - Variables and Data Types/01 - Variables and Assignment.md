# Variables and Assignment

*Python › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-variables-and-assignment

Module 1 built the foundation, installing Python, writing your first program, understanding indentation. This module goes deeper into the actual building blocks every program is made of, starting with variables, the way you store and refer to a piece of data throughout your program.

You already used variables briefly in Module 1's examples. This topic explains exactly what a variable is in Python, how assignment genuinely works, and a few Python-specific details that differ from other languages you may have seen.

![A variable, a name pointing to a value, assigned with the equals sign](images/python-variables-and-assignment/1786096625052-688642585.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A shopkeeper tracking daily sales manually kept rewriting the same total on paper every time a new sale came in, crossing out the old number each time. A variable in a program works exactly like that piece of paper, holding today's running total, except updating it is as simple as writing total = total + new_sale, with Python handling the actual bookkeeping instantly and without any crossed-out mess.

### 1.2 The business problem

> **The business problem**
>
> A program that only works with values written directly into the code itself, called hardcoding, cannot adapt to new input or changing data, exactly the flexibility a variable provides.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A variable gives you a name you can use to store, refer to, and update a piece of data throughout your program, instead of hardcoding a fixed value everywhere it is needed.

---

## 2. Core Concepts

### 2.1 Assignment with the equals sign

You create a variable by writing a name, an equals sign, and a value, like age = 25. This assigns the value 25 to the name age, ready to be used anywhere later in your program.

### 2.2 A variable is a name pointing to a value

In Python, a variable does not directly contain a value the way a box holds an object. Instead, it is a name that points to a value stored elsewhere in memory, a distinction that matters more once you reach mutable types later in this module.

### 2.3 Reassigning a variable

You can change what a variable points to at any time simply by assigning it a new value, exactly like updating that shopkeeper's running total from this topic's real-life example.

### 2.4 Multiple assignment

Python lets you assign several variables in one line, either giving them all the same value, or different values in one clean statement.

| Syntax | What It Does |
|---|---|
| x = 5 | Creates x pointing to the value 5 |
| x = y = 5 | Creates both x and y pointing to 5 |
| x, y = 5, 10 | Creates x pointing to 5 and y pointing to 10 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating and updating a variable**
>
> Choose a clear, descriptive name following the identifier rules from Module 1.Write the name, an equals sign, and the value you want to store.Use that name anywhere later in your program to refer to the stored value.Reassign the same name to a new value whenever you need to update it.

![x assigned 5, pointing to 5, then reassigned to 10, now pointing to 10](images/python-variables-and-assignment/1786096627183-860186587.png)

---

## 4. Architecture & System Design

### 4.1 Variables as the foundation of every program

Every concept in the rest of this course, functions, loops, classes, ultimately works by creating, reading, and updating variables, making this one of the single most foundational ideas in the entire language.

---

## 5. Examples

### 5.1 A simple example

Creating a variable to store a person's age and printing it.

### 5.2 A slightly bigger example

Reassigning a variable to accumulate a running total, exactly this topic's shopkeeper example.

### 5.3 A real-world production example

> **Real-world production example**
>
> An e-commerce checkout system uses variables to track a shopping cart's running total, updating it every single time a customer adds or removes an item, exactly the same reassignment pattern you just learned, just applied to a real, live shopping cart instead of a simple example.

---

## 6. Code Implementation

Here is a simple variable example, followed by one that accumulates a running total.

```python
age = 25
print("Age:", age)

total = 0
total = total + 100
total = total + 250
total = total + 75
print("Total:", total)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, variables are a core part of Python's own built-in syntax.
- The built-in id() function, which shows you the actual memory location a variable currently points to.
- The built-in type() function, covered more in the next topic, which shows what kind of value a variable currently holds.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets your program work with data that changes, rather than fixed, hardcoded values.
- Makes code genuinely more readable, using a name like total_price instead of a bare number.
- Multiple assignment lets you set up several related values in one clean line.

### 8.2 Limitations

- A poorly named variable, like x or temp, makes code genuinely harder to understand later.
- Reassigning a variable to a completely different type can make code confusing to follow if overused.

### 8.3 Alternatives to consider

There is no real alternative to variables, they are foundational to how Python and nearly every programming language work, the real skill is choosing clear names and using them thoughtfully.

---

## 9. Best Practices

- Choose descriptive names, exactly Module 1's identifier guidance, like total_price instead of tp.
- Initialize a variable, like total = 0, before accumulating values into it, exactly this topic's running total example.
- Avoid reassigning a variable to a completely unrelated type partway through your program, it makes code confusing to follow.

---

## 10. Real Company Usage

Every Python application at every company, from a small script to a massive production system, is fundamentally built on variables holding and updating data as the program runs.

Code review at professional companies commonly flags unclear variable names, since clear naming genuinely affects how quickly a team can understand and maintain shared code.

Financial and e-commerce systems specifically rely on careful variable handling for running totals, exactly this topic's core example, where an error in updating a value could mean real financial impact.

---

## 11. Hands-on Project

Let us build a small program tracking a shopping cart's running total as items are added one at a time, exactly the real-world pattern this topic introduces.

```python
cart_total = 0

item1_price = 250
cart_total = cart_total + item1_price
print("Added item 1. Cart total:", cart_total)

item2_price = 499
cart_total = cart_total + item2_price
print("Added item 2. Cart total:", cart_total)

item3_price = 150
cart_total = cart_total + item3_price
print("Added item 3. Cart total:", cart_total)

print("Final cart total:", cart_total)
```

Run this program and watch the cart_total variable update after each item is added, exactly the shopkeeper's running total from this topic's opening example, now genuinely implemented as working Python code you wrote yourself.

---

## 12. Production Tips & Debugging

- Always initialize a variable with a starting value before trying to update it, using an unassigned variable raises a NameError.
- Use print() statements to check a variable's current value while debugging a program that is not behaving as expected.
- Keep variable names consistent throughout a file, do not switch between total and grand_total for the same value.

> **Common mistake**
>
> Trying to use a variable before assigning it a value at all, like writing total = total + 5 without ever setting total = 0 first, which raises a NameError since Python has no idea what total currently refers to.

---

## 13. Summary

A variable gives you a name you can use to store, refer to, and update a piece of data throughout your program, instead of hardcoding a fixed value everywhere it is needed.

- Assignment with the equals sign creates or updates what a variable points to.
- Multiple assignment lets you set up several variables cleanly in one line.
- The next topic dives into numbers specifically, covering int, float, and complex, the numeric types Python variables can actually hold.
