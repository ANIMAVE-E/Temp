# Dynamic Typing

*Python › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-dynamic-typing

You have now met int, float, str, bool, and None, and created variables holding each of them, without ever writing the type explicitly. This topic explains why, Python uses dynamic typing, deciding a variable's type automatically based on the value assigned to it.

This is one of the biggest differences between Python and languages like Java or C, where you must declare a variable's type up front. Understanding dynamic typing clearly helps you use it well, and avoid the mistakes it can quietly enable.

![Dynamic typing, a variable type decided at run time, and can even change later](images/python-dynamic-typing/1786096930656-305981062.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer coming from Java was surprised that Python let them write count = 5 and later, in the very same program, write count = "unknown", with no error at all. In Java this would require declaring an entirely new variable of a different type. In Python, the same variable name can point to a completely different type of value at different points, exactly the flexibility dynamic typing provides, though using it carelessly, like this example, can genuinely confuse readers of your code.

### 1.2 The business problem

> **The business problem**
>
> Requiring every variable's type to be explicitly declared up front, as some languages do, adds real ceremony to writing code, dynamic typing removes that friction, letting you focus on logic instead.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Dynamic typing lets Python figure out a variable's type automatically from its value, removing the need to declare types explicitly, while still letting you check a variable's current type any time with type().

---

## 2. Core Concepts

### 2.1 No type declaration needed

Unlike some languages requiring int count = 5, Python simply infers the type from count = 5, no separate declaration step needed anywhere in your code.

### 2.2 A variable's type can change

Since Python checks the type at run time, not ahead of time, the same variable name can be reassigned to a completely different type later, exactly this topic's real-life example, though this should be done deliberately, not by accident.

### 2.3 Duck typing, a related idea

Python often cares more about what a value can do than its exact declared type, an idea called duck typing, if it walks like a duck and quacks like a duck, treat it like a duck, a concept you will see more of later in this course.

### 2.4 Static versus dynamic typing

A statically typed language checks types before the program even runs, catching certain errors earlier. Python's dynamic typing checks types while the program runs, trading some of that early safety for genuine flexibility and speed of writing code.

| Typing Style | Example Languages |
|---|---|
| Static typing | Java, C, C++ |
| Dynamic typing | Python, JavaScript, Ruby |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, understanding dynamic typing in practice**
>
> Assign a value to a variable, with no type declaration needed anywhere.Python automatically determines the type from the value at that moment.Check the current type any time with type(variable_name).Reassign the same variable to a different type only when it is genuinely intentional.

![x holding 5 as an int, then reassigned to text, now a str](images/python-dynamic-typing/1786096932613-211266328.png)

---

## 4. Architecture & System Design

### 4.1 Where dynamic typing helps and where it hurts

Dynamic typing genuinely speeds up writing small scripts and prototypes, but in a large, real production codebase, teams often add type hints, covered later in this course, specifically to regain some of static typing's early error-catching benefits.

---

## 5. Examples

### 5.1 A simple example

Assigning a value and checking its inferred type with type().

### 5.2 A slightly bigger example

Reassigning the same variable to a different type, exactly this topic's real-life example, and checking the type both times.

### 5.3 A real-world production example

> **Real-world production example**
>
> Large Python codebases at companies like Dropbox and Instagram have added type hints, a related but separate feature covered later in this course, specifically to catch type-related bugs earlier, showing that dynamic typing's flexibility is genuinely a tradeoff professional teams manage deliberately, not something to avoid entirely.

---

## 6. Code Implementation

Here is the same variable holding two completely different types, exactly this topic's real-life example.

```python
count = 5
print(type(count))  # <class 'int'>

count = "unknown"
print(type(count))  # <class 'str'>

count = 5.5
print(type(count))  # <class 'float'>
```

---

## 7. Libraries & Ecosystem

- The built-in type() function, your main tool for checking a variable's current type.
- The typing module, covered later in this course, for adding optional type hints to Python code.
- mypy, a popular third-party tool that checks type hints for consistency without changing how Python actually runs your code.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes the ceremony of declaring types explicitly, letting you write code faster.
- Makes it genuinely easy to write flexible, general-purpose functions that work with several types.
- Reduces boilerplate code compared to statically typed languages.

### 8.2 Limitations

- A type-related mistake, exactly this topic's real-life example if done accidentally, is only caught when that specific line actually runs.
- Large codebases can become harder to reason about without some discipline or added type hints.

### 8.3 Alternatives to consider

For a large, team-maintained project, adding type hints, covered later in this course, gives you much of static typing's safety while keeping Python's underlying dynamic flexibility.

---

## 9. Best Practices

- Avoid reassigning a variable to a completely different, unrelated type unless it is genuinely intentional and clear from context.
- Use type() liberally while learning and debugging, to build a clear mental model of what your variables actually hold.
- Consider type hints, covered later in this course, once your project grows large enough that clarity genuinely matters.

---

## 10. Real Company Usage

Startups and small teams commonly lean into dynamic typing's speed for rapid prototyping, exactly the flexibility this topic describes.

Larger, more established companies frequently adopt type hints on top of Python's dynamic typing, balancing speed of development with the safety of catching type mistakes earlier.

Code review at professional companies commonly flags a variable that is reassigned to an unrelated type mid-function, since it genuinely hurts readability even though Python allows it.

---

## 11. Hands-on Project

Let us write a small program demonstrating dynamic typing clearly, showing the same variable name deliberately holding different types at different points, each checked explicitly.

```python
value = 42
print(f"Value: {value}, Type: {type(value)}")

value = 42.5
print(f"Value: {value}, Type: {type(value)}")

value = "forty-two"
print(f"Value: {value}, Type: {type(value)}")

value = True
print(f"Value: {value}, Type: {type(value)}")
```

Run this program and watch how the exact same variable name, value, holds four completely different types across the program, each one correctly identified by type(), a direct, hands-on demonstration of exactly what dynamic typing means in practice.

---

## 12. Production Tips & Debugging

- If a function behaves unexpectedly, print type() on its inputs to confirm they are genuinely the type you assumed.
- Avoid reusing the same variable name for unrelated purposes within one function, even though Python allows it.
- Consider adding type hints to function signatures once a project grows, covered later in this course, to document expected types clearly.

> **Common mistake**
>
> Accidentally reassigning a variable to a different, unrelated type partway through a long function, like using total for a running number sum early on, then later reusing the same name total for an unrelated string, causing a confusing TypeError much further down when the original numeric usage is expected again.

---

## 13. Summary

Dynamic typing lets Python figure out a variable's type automatically from its value, removing the need to declare types explicitly, while still letting you check a variable's current type any time with type().

- A variable's type is determined at run time and can change if reassigned to a different value.
- This trades some of static typing's early error-catching for genuine writing speed and flexibility.
- The next topic covers type casting, deliberately converting a value from one type to another when you genuinely need to.
