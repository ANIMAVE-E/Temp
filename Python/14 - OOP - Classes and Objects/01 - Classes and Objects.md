# Classes and Objects

*Python › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/python/module-14-oop-classes-and-objects/python-classes-and-objects

Every single topic in this entire course so far has used data types Python already provided, numbers, strings, lists, dictionaries. This module begins object-oriented programming, starting with classes and objects, letting you design your own genuinely custom type, combining data and behavior together exactly as your own real problem actually needs.

This is a genuine shift in how you think about organizing code, and it is exactly the foundation professional, large-scale Python applications are built on, letting related data and the functions that work on it live together as one coherent, reusable unit.

![A Class, a blueprint you design once, an object, a genuine instance built from it](images/python-classes-and-objects/1786103134433-22202051.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a car rental system needed to represent many genuinely different cars, each with its own brand, model, and current rental status, and had been juggling separate dictionaries for every single car, error-prone and genuinely hard to keep consistent. Defining a Car class once, exactly a blueprint, then creating a genuinely separate object from it for every real car, my_car = Car("Toyota", "Innova"), gave every car object the exact same reliable structure and behavior automatically.

### 1.2 The business problem

> **The business problem**
>
> Representing many genuinely similar, related things, each with their own data and behavior, using separate dictionaries or variables becomes genuinely inconsistent and hard to maintain as a real program grows.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A class lets you design your own genuine blueprint once, then create as many consistent, reliable objects from it as needed, exactly the car rental system in this topic's real-life example.

---

## 2. Core Concepts

### 2.1 A class is a blueprint

class ClassName: defines a genuine blueprint describing what data and behavior every object created from it will genuinely have, similar in spirit to how a function, from Module 7, defines reusable behavior.

### 2.2 An object is a genuine instance

Calling a class like a function, ClassName(), creates an object, a genuine, real instance built from that blueprint, each one genuinely independent of every other instance.

### 2.3 Attributes hold an object's data

An attribute is a genuine piece of data belonging to a specific object, accessed with dot notation, exactly my_car.brand, similar in spirit to a dictionary's key-based access from Module 10.

### 2.4 Every object from the same class shares its structure

Every single object created from the same class genuinely shares the same structure and available behavior, exactly this topic's real-life example, even though each one holds its own genuinely independent data.

| Concept | Analogy |
|---|---|
| Class | A genuine blueprint or template |
| Object | One real, specific thing built from that blueprint |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, defining and using a class**
>
> Write class ClassName: followed by an indented block, exactly Module 1's indentation rules.Define the data and behavior every object should genuinely have.Create an object by calling the class like a function, ClassName().Access an object's data with dot notation, exactly object.attribute_name.

![The Car class as the blueprint, producing one Car object and another genuinely separate Car object](images/python-classes-and-objects/1786103136886-908474689.png)

---

## 4. Architecture & System Design

### 4.1 Classes as the foundation of organized, real programs

Nearly every large, professional Python application is organized around classes representing its genuine, real-world concepts, a User, an Order, a Product, exactly the foundation this module builds toward for the remainder of this course.

---

## 5. Examples

### 5.1 A simple example

A minimal class with no data at all, just to see object creation directly.

### 5.2 A slightly bigger example

The car rental system's Car class from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> Every real web application genuinely represents its core concepts as classes, a User class for account data, a Product class for catalog items, exactly this topic's pattern, forming the real, organized foundation the rest of the application is built on.

---

## 6. Code Implementation

Here is the car rental system's Car class from this topic, worked out fully in code.

```python
class Car:
    def __init__(self, brand, model):
        self.brand = brand
        self.model = model
        self.is_rented = False

car1 = Car("Toyota", "Innova")
car2 = Car("Honda", "City")

print(f"Car 1: {car1.brand} {car1.model}")
print(f"Car 2: {car2.brand} {car2.model}")

car1.is_rented = True
print(f"Car 1 rented: {car1.is_rented}")
print(f"Car 2 rented: {car2.is_rented}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, classes are a core built-in Python feature.
- The __init__ constructor, covered in the next topic, for genuinely setting up an object's initial data.
- Instance methods, covered soon in this module, for defining an object's own genuine behavior.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Guarantees every object built from the same class shares a genuinely consistent, reliable structure.
- Keeps related data and behavior together in one coherent, reusable unit.
- Scales naturally to representing many genuinely similar, related real-world things, exactly this topic's car example.

### 8.2 Limitations

- Genuinely overkill for a simple, one-off piece of data, a plain dictionary from Module 10 often remains simpler.
- Requires real, deliberate design thinking about what data and behavior genuinely belong together.

### 8.3 Alternatives to consider

For genuinely simple, fixed data with no real behavior attached, a dictionary, from Module 10, or a named tuple, from Module 9, often remains simpler than defining a full class.

---

## 9. Best Practices

- Use a class specifically when data and genuinely related behavior naturally belong together.
- Give a class a genuinely descriptive, singular noun name, like Car, following standard Python convention.
- Keep a class focused on one clear, real-world concept, avoiding combining genuinely unrelated responsibilities.

---

## 10. Real Company Usage

Every real, professional Python application, exactly this topic's production example, is organized around classes representing its genuine, core business concepts.

E-commerce and rental platforms, exactly this topic's car rental example, use classes to represent products, orders, and inventory consistently across an entire real application.

Code review at professional companies commonly evaluates whether a new class genuinely represents one clear, well-defined real-world concept.

---

## 11. Hands-on Project

Let us build a small program representing library books as objects, creating several and working with their genuinely independent data.

```python
class Book:
    def __init__(self, title, author):
        self.title = title
        self.author = author
        self.is_checked_out = False

book1 = Book("The Alchemist", "Paulo Coelho")
book2 = Book("Sapiens", "Yuval Noah Harari")
book3 = Book("Atomic Habits", "James Clear")

library = [book1, book2, book3]

book2.is_checked_out = True

print("Library catalog:")
for book in library:
    status = "Checked out" if book.is_checked_out else "Available"
    print(f"  {book.title} by {book.author} - {status}")
```

Run this program and see three genuinely independent Book objects, all built from the exact same class blueprint, each holding its own real, separate data, exactly the reliable, consistent structure this topic's classes and objects establish, and a foundation the rest of this course builds directly on.

---

## 12. Production Tips & Debugging

- Print type(object) while debugging to confirm exactly which class an object was genuinely built from.
- Give class names a genuinely descriptive, singular noun, following standard Python convention, like Car or Book.
- Keep a class focused on one clear, real-world concept, splitting it if it genuinely grows to cover unrelated responsibilities.

> **Common mistake**
>
> Confusing the class itself with an object built from it, like trying to access Car.brand directly instead of car1.brand, since brand genuinely belongs to a specific object instance, not the class blueprint itself.

---

## 13. Summary

A class lets you design your own genuine blueprint once, then create as many consistent, reliable objects from it as needed, exactly the car rental system in this topic's real-life example.

- A class defines structure and behavior, an object is a genuine, independent instance built from it.
- Every object shares its class's structure while holding its own, genuinely separate data.
- The next topic covers the __init__ constructor properly, the special method genuinely responsible for setting up a new object's initial data.
