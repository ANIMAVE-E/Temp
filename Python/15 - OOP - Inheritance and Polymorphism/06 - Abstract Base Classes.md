# Abstract Base Classes

*Python › OOP - Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-abstract-base-classes

The previous topic's duck typing offered genuine flexibility with no enforced guarantee. This closing topic of Module 15 covers abstract base classes, the genuinely formal, enforced alternative, guaranteeing every child class implements specific methods, or Python itself refuses to let an incomplete object even be created.

This brings this module's two big ideas together, inheritance's formal structure and duck typing's behavior focus, into one genuinely powerful tool for designing a real, reliable contract that every related class must actually fulfill.

![An Abstract Base Class, a genuine enforced contract, every child must implement specific methods](images/python-abstract-base-classes/1786104010773-981974307.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer designing a Shape system, exactly the previous module's method overriding example, wanted to genuinely guarantee every single shape class implemented calculate_area(), but plain inheritance offered no real enforcement, a forgotten override would only fail much later, the actual moment someone genuinely called it. Using an abstract base class, defining calculate_area() as an abstract method, made Python itself immediately refuse to create any Shape subclass that genuinely forgot to implement it, catching the mistake the instant the class was defined.

### 1.2 The business problem

> **The business problem**
>
> Plain inheritance genuinely offers no guarantee a child class actually implements an expected method, a forgotten override only fails much later, at the exact moment it is actually called, far from where the real mistake happened.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> An abstract base class genuinely guarantees every child implements specific required methods, exactly the calculate_area() enforcement in this topic's real-life example, catching a missing implementation immediately rather than much later.

---

## 2. Core Concepts

### 2.1 ABC and abstractmethod

Importing ABC and abstractmethod from Python's built-in abc module, then inheriting from ABC and decorating a method with @abstractmethod, marks it as genuinely required for every child to implement.

### 2.2 An abstract class genuinely cannot be instantiated

Python genuinely refuses to let you create an object directly from a class containing an abstract method, Shape() itself would fail immediately, only a genuinely complete child class implementing every abstract method can be instantiated.

### 2.3 Missing an implementation fails immediately

Exactly this topic's real-life example, if a child class genuinely forgets to implement an abstract method, Python refuses to create that child's objects at all, catching the mistake immediately rather than only when the method is eventually called.

### 2.4 Combining with method overriding

Each child class still implements the abstract method exactly like the previous module's method overriding, providing its own, genuinely correct version, the abstract base class simply guarantees this actually happens.

| Approach | Guarantee |
|---|---|
| Plain inheritance, this module | No enforcement, a missing method fails only when called |
| Abstract base class, this topic | Genuinely enforced, fails immediately if incomplete |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, defining and using an abstract base class**
>
> Import ABC and abstractmethod from the abc module.Define a base class inheriting from ABC.Mark genuinely required methods with @abstractmethod, leaving their body empty or a pass.Every child must implement each one, or Python refuses to create its objects at all.

![A child implementing the required method succeeding, a child skipping it genuinely failing immediately](images/python-abstract-base-classes/1786104013527-781462325.png)

---

## 4. Architecture & System Design

### 4.1 Abstract base classes as a genuine design contract

An abstract base class genuinely formalizes the exact contract every related class must fulfill, combining inheritance's structure with duck typing's focus on required behavior, but with real, enforced guarantees neither alone genuinely provides.

---

## 5. Examples

### 5.1 A simple example

A minimal abstract class with one required method, confirming direct instantiation genuinely fails.

### 5.2 A slightly bigger example

The Shape system with enforced calculate_area() from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A payment processing system defines an abstract PaymentProcessor base class requiring every specific processor, StripeProcessor, PayPalProcessor, to genuinely implement process_payment() and refund(), guaranteeing no incomplete payment processor can ever accidentally reach production and silently fail at the exact worst possible moment, handling real customer money.

---

## 6. Code Implementation

Here is the Shape system with enforced calculate_area() example from this topic, worked out fully in code.

```python
from abc import ABC, abstractmethod

class Shape(ABC):
    @abstractmethod
    def calculate_area(self):
        pass

class Circle(Shape):
    def __init__(self, radius):
        self.radius = radius

    def calculate_area(self):
        return 3.14159 * self.radius ** 2

class Rectangle(Shape):
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def calculate_area(self):
        return self.width * self.height

circle = Circle(5)
rectangle = Rectangle(4, 6)

print(f"Circle area: {circle.calculate_area():.2f}")
print(f"Rectangle area: {rectangle.calculate_area()}")

try:
    shape = Shape()
except TypeError as e:
    print(f"Cannot create Shape directly: {e}")
```

---

## 7. Libraries & Ecosystem

- abc, Python's built-in module providing ABC and abstractmethod, no external installation needed.
- Method overriding, from earlier in this module, the exact mechanism every child still uses to implement each abstract method.
- Module 13's exceptions, since attempting to instantiate an incomplete class raises a genuine TypeError.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches a genuinely missing implementation immediately, exactly this topic's calculate_area() enforcement.
- Formalizes a real, clear contract every related class must fulfill, exactly this topic's Shape system.
- Prevents an incomplete, genuinely broken class from ever reaching real, production usage.

### 8.2 Limitations

- Adds genuinely more structure and ceremony than plain inheritance or duck typing, worth using deliberately.
- Can feel like genuine overkill for a small project or a rapidly changing prototype.

### 8.3 Alternatives to consider

For a genuinely small project or exploratory code where formal enforcement is not yet worth the added structure, plain inheritance or the previous topic's duck typing remains a lighter-weight, appropriate choice.

---

## 9. Best Practices

- Use an abstract base class specifically when every child genuinely must implement certain methods correctly.
- Reserve it for genuinely important contracts, exactly this topic's payment processing example, where a missing implementation would be a real, serious problem.
- Combine it with clear docstrings, from Module 7, documenting exactly what each abstract method should genuinely do.

---

## 10. Real Company Usage

Payment and financial systems, exactly this topic's production example, use abstract base classes to guarantee every processor genuinely implements critical, required methods correctly.

Plugin and extension architectures across real software commonly use abstract base classes to define exactly what a genuinely valid plugin must implement.

Large, professional codebases use abstract base classes deliberately for genuinely critical interfaces, while relying on simpler duck typing, from the previous topic, elsewhere.

---

## 11. Hands-on Project

Let us build a small program with an abstract DataExporter, guaranteeing every specific exporter genuinely implements the required export method correctly.

```python
from abc import ABC, abstractmethod

class DataExporter(ABC):
    @abstractmethod
    def export(self, data):
        pass

class CSVExporter(DataExporter):
    def export(self, data):
        return ",".join(str(item) for item in data)

class JSONExporter(DataExporter):
    def export(self, data):
        return "[" + ", ".join(str(item) for item in data) + "]"

exporters = [CSVExporter(), JSONExporter()]
sample_data = [1, 2, 3, 4]

for exporter in exporters:
    result = exporter.export(sample_data)
    print(f"{exporter.__class__.__name__}: {result}")
```

Run this program and see both exporters correctly implementing the genuinely required export() method, guaranteed by DataExporter's abstract base class, closing out Module 15's complete coverage of inheritance and polymorphism, from basic inheritance and super() through method overriding, multiple inheritance, duck typing, and now this genuinely enforced contract pattern.

---

## 12. Production Tips & Debugging

- Use @abstractmethod specifically for methods every child genuinely, critically must implement correctly.
- Test that attempting to instantiate the abstract base class directly genuinely raises a TypeError as expected.
- Document each abstract method's expected behavior clearly with a docstring, from Module 7.

> **Common mistake**
>
> Forgetting to inherit from ABC itself, writing class Shape: instead of class Shape(ABC):, which means @abstractmethod genuinely has no real enforcement effect at all, silently allowing an incomplete child class to be instantiated without any error, defeating this entire pattern's actual purpose.

---

## 13. Summary

An abstract base class genuinely guarantees every child implements specific required methods, exactly the calculate_area() enforcement in this topic's real-life example, catching a missing implementation immediately rather than much later.

- ABC and @abstractmethod, from Python's built-in abc module, mark a genuinely required method.
- A class with an unimplemented abstract method genuinely cannot be instantiated at all.
- This closes out Module 15 on Inheritance and Polymorphism, having covered inheritance basics, super(), method overriding, multiple inheritance and MRO, duck typing, and now abstract base classes. The next module covers special methods, letting your own classes support Python's built-in operators and functions naturally.
