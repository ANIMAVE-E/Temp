# Operator Overloading

*Python › OOP - Special Methods*

Source: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-operator-overloading

You have used + on numbers throughout Module 3, and on strings and lists too. This topic covers operator overloading, letting your own class define exactly what + and other Module 3 operators genuinely mean for its objects, rather than raising an error since Python has no idea how to combine two custom objects by default.

This is exactly what lets a genuinely custom Money class, or a Vector class, use addition and subtraction naturally and intuitively, exactly like the built-in numeric types this entire course has used constantly.

![Operator Overloading, your class supports plus minus and more, math operators genuinely made meaningful](images/python-operator-overloading/1786104346852-16892670.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a genuinely simple 2D game needed to combine two Point objects, representing movement, into a new, combined Point, and writing point1 + point2 directly raised a genuine TypeError, since Python had no idea how to add two custom objects together. Defining __add__(self, other) to return a genuinely new Point with combined x and y coordinates let point1 + point2 work exactly as naturally and intuitively as adding two numbers.

### 1.2 The business problem

> **The business problem**
>
> Python genuinely has no idea how two custom objects should combine using +, or compare using <, unless your own class explicitly tells it, forcing a genuinely awkward method call instead of natural, familiar operator syntax.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Operator overloading lets your own class define exactly what + and other operators genuinely mean for its objects, exactly the Point addition fix in this topic's real-life example, using natural, familiar syntax.

---

## 2. Core Concepts

### 2.1 __add__ powers +

Defining __add__(self, other) lets object1 + object2 work directly, with your own genuine logic deciding exactly what "adding" two objects of your class actually means.

### 2.2 Other common operator methods

__sub__ powers subtraction, __mul__ powers multiplication, and __lt__ powers less-than comparison, each following the exact same pattern, letting Module 3's operators work meaningfully on your own custom class.

### 2.3 Returning a genuinely new object

Exactly like Module 2's immutable types, __add__ typically returns a genuinely new object representing the result, rather than modifying either original object in place.

### 2.4 Only overload an operator when it genuinely makes sense

Overload + specifically when "adding" two objects of your class genuinely has an intuitive, sensible meaning, exactly this topic's Point example, not simply because it is technically possible to do so.

| Special Method | Powers |
|---|---|
| __add__ | object1 + object2 |
| __sub__ | object1 minus object2 |
| __lt__ | object1 less than object2 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, overloading an operator meaningfully**
>
> Identify an operator with a genuinely intuitive, sensible meaning for your class, exactly this topic's Point addition.Define the matching special method, exactly __add__ for plus.Return a genuinely new object representing the correct result.Use the operator naturally, object1 plus object2, exactly like any built-in type.

![point1 plus point2 calling the add method, returning a genuinely new combined Point](images/python-operator-overloading/1786104352092-23171921.png)

---

## 4. Architecture & System Design

### 4.1 Operator overloading as genuine, intuitive expressiveness

Genuinely well-designed operator overloading makes code read almost like natural mathematical or logical notation, exactly total = price1 + price2, rather than a genuinely more verbose, less intuitive method call.

---

## 5. Examples

### 5.1 A simple example

A minimal class with only __add__, demonstrating + working directly on two objects.

### 5.2 A slightly bigger example

The Point addition fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Money class in a genuinely real financial application overloads __add__ and __sub__, letting code write total = price1 + price2 naturally, while internally guaranteeing genuinely correct decimal precision, exactly Module 2's money-handling lesson, hidden safely behind familiar, intuitive operator syntax.

---

## 6. Code Implementation

Here is the Point addition fix example from this topic, worked out fully in code.

```python
class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y

    def __add__(self, other):
        return Point(self.x + other.x, self.y + other.y)

    def __repr__(self):
        return f"Point({self.x}, {self.y})"

point1 = Point(2, 3)
point2 = Point(4, 1)

combined = point1 + point2
print(f"{point1} + {point2} = {combined}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, operator overloading uses core built-in Python special methods.
- Module 3's operators, whose exact symbols this topic lets your own class genuinely support.
- The previous topic's __repr__, commonly combined with operator overloading for genuinely readable output.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes code read genuinely naturally, exactly this topic's Point addition example, matching real mathematical intuition.
- Lets a custom class integrate seamlessly with familiar, standard Python operator syntax.
- Can hide genuinely important internal logic, exactly this topic's Money precision example, behind simple, intuitive syntax.

### 8.2 Limitations

- Overloading an operator with a genuinely unintuitive, surprising meaning confuses readers rather than helping them.
- Adds genuine implementation work for every operator you choose to support meaningfully.

### 8.3 Alternatives to consider

For an operation with genuinely no intuitive operator meaning, a clearly named instance method, from Module 14, remains clearer and more appropriate than forcing an unintuitive operator overload.

---

## 9. Best Practices

- Overload an operator only when it has a genuinely intuitive, sensible meaning for your specific class.
- Return a genuinely new object from __add__ and similar methods, rather than modifying an original in place.
- Combine operator overloading with the previous topic's __repr__ for genuinely clear, readable results.

---

## 10. Real Company Usage

Financial software, exactly this topic's Money example, commonly overloads arithmetic operators to let genuinely correct, precise calculations read naturally in code.

Scientific and data analysis libraries, like the widely used NumPy, rely heavily on operator overloading to let mathematical operations on their own custom array types read exactly like ordinary math.

Game development, exactly this topic's Point example, commonly overloads operators on vector and coordinate classes for genuinely natural movement and physics calculations.

---

## 11. Hands-on Project

Let us build a small program with a Money class, overloading several operators together for a genuinely natural, intuitive interface.

```python
class Money:
    def __init__(self, amount):
        self.amount = round(amount, 2)

    def __add__(self, other):
        return Money(self.amount + other.amount)

    def __sub__(self, other):
        return Money(self.amount - other.amount)

    def __lt__(self, other):
        return self.amount < other.amount

    def __repr__(self):
        return f"Rs. {self.amount}"

price1 = Money(499.99)
price2 = Money(299.50)

total = price1 + price2
difference = price1 - price2

print(f"Total: {total}")
print(f"Difference: {difference}")
print(f"price2 is less than price1: {price2 < price1}")
```

Run this program and see the Money class supporting addition, subtraction, and less-than comparison entirely naturally, exactly like a genuine built-in numeric type, with every operation combined with the previous topic's __repr__ for a genuinely clean, readable result, closing out a natural, intuitive interface this topic's operator overloading fully enables.

---

## 12. Production Tips & Debugging

- Overload an operator specifically when its meaning is genuinely intuitive for your class, not merely because it is possible.
- Return a genuinely new object rather than modifying either original operand in place.
- Combine with __repr__, from the previous topic, ensuring results genuinely display clearly when printed.

> **Common mistake**
>
> Overloading + with a genuinely surprising, unintuitive meaning, like making point1 + point2 return a boolean instead of a combined Point, producing code that technically runs but behaves in a way no reasonable reader would ever genuinely expect from a plus sign.

---

## 13. Summary

Operator overloading lets your own class define exactly what + and other operators genuinely mean for its objects, exactly the Point addition fix in this topic's real-life example, using natural, familiar syntax.

- __add__, __sub__, __lt__, and similar methods each power one specific Module 3 operator.
- Overload an operator only when its meaning is genuinely intuitive, returning a new object rather than mutating in place.
- The next topic covers property decorators, letting you control how an attribute is genuinely read and written, adding validation without changing how it is accessed.
