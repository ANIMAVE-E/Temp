# Class Methods and Static Methods

*Python › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/python/module-14-oop-classes-and-objects/python-class-methods-and-static-methods

The previous topic covered instance methods, working with self, one specific object's own data. This topic covers two genuinely different kinds of method, the class method, working with cls, the class itself, and the static method, needing neither self nor cls at all.

Understanding when each genuinely fits completes your understanding of methods, letting you choose deliberately between operating on one object, the whole class, or genuinely neither.

![A classmethod works with the class itself using cls, a staticmethod genuinely needs no object or class at all](images/python-class-methods-and-static-methods/1786103372881-869215243.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer wanted a genuinely convenient way to create a Car object directly from a formatted string, "Toyota-Innova", without needing the caller to manually parse it first. A classmethod, Car.from_string("Toyota-Innova"), used cls to correctly create a genuine new instance of whichever class it was called on, and a genuinely separate staticmethod, Car.is_valid_format(text), simply checked the string's format without needing any object or class data at all.

### 1.2 The business problem

> **The business problem**
>
> Some genuinely useful behavior belongs conceptually to a class as a whole, like an alternative way to create an object, or is genuinely unrelated to any specific object or the class's own data entirely, and neither fits naturally as an instance method.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Class methods and static methods let you define behavior genuinely tied to the class itself, or genuinely tied to neither, exactly the alternative constructor and format checker in this topic's real-life example.

---

## 2. Core Concepts

### 2.1 @classmethod and cls

A method decorated with @classmethod, covered more fully in Module 20, takes cls, the class itself, as its first parameter instead of self, letting it work with the class rather than one specific object.

### 2.2 Alternative constructors, a genuinely common classmethod use

A classmethod is genuinely commonly used as an alternative constructor, exactly this topic's from_string() example, offering another convenient way to create an object beyond the standard __init__.

### 2.3 @staticmethod, genuinely no self or cls

A method decorated with @staticmethod takes neither self nor cls, it is genuinely just a regular function that happens to live inside the class for organizational purposes, exactly this topic's is_valid_format() example.

### 2.4 Choosing among the three method types

Use an instance method, from the previous topic, when you genuinely need self, a class method when you genuinely need cls, and a static method when you genuinely need neither.

| Method Type | First Parameter | Works With |
|---|---|---|
| Instance method, previous topic | self | One specific object's own data |
| Class method, this topic | cls | The class itself |
| Static method, this topic | Neither | Genuinely nothing class-related |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, choosing the right method type**
>
> Ask if this behavior genuinely needs one specific object's data, use an instance method.Ask if it genuinely needs the class itself, like creating a new instance, use @classmethod with cls.Ask if it genuinely needs neither, use @staticmethod.Call each the same way, through the class or an object, Python handles the distinction automatically.

![An instance method using self for one object data, a class method using cls for the class itself](images/python-class-methods-and-static-methods/1786103378065-592385650.png)

---

## 4. Architecture & System Design

### 4.1 Organizing related behavior inside the class

Class methods and static methods let genuinely related behavior, like alternative construction or a simple format check, live organized inside the class itself, rather than as separate, disconnected functions elsewhere in the codebase.

---

## 5. Examples

### 5.1 A simple example

A static method checking whether a number is genuinely even, needing no class or object data.

### 5.2 A slightly bigger example

The alternative constructor and format checker from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A DateHelper class commonly offers classmethods like DateHelper.from_timestamp() and DateHelper.today() as genuinely convenient alternative ways to create a date object, alongside static methods like DateHelper.is_weekend(date) that check something related to dates but need genuinely no date object of their own to operate on.

---

## 6. Code Implementation

Here is the alternative constructor and format checker example from this topic, worked out fully in code.

```python
class Car:
    def __init__(self, brand, model):
        self.brand = brand
        self.model = model

    @classmethod
    def from_string(cls, text):
        brand, model = text.split("-")
        return cls(brand, model)

    @staticmethod
    def is_valid_format(text):
        return "-" in text and len(text.split("-")) == 2

car1 = Car.from_string("Toyota-Innova")
print(f"{car1.brand} {car1.model}")

print(Car.is_valid_format("Honda-City"))
print(Car.is_valid_format("InvalidFormat"))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, @classmethod and @staticmethod are core built-in Python decorators.
- Module 20's decorators, which covers exactly what @classmethod and @staticmethod fundamentally are.
- The previous topic's instance methods, the exact contrast this topic's two new method types complete.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Class methods offer genuinely convenient alternative construction, exactly this topic's from_string() example.
- Static methods keep genuinely related helper behavior organized inside the class itself.
- Both are called the exact same way as instance methods, keeping a class's interface genuinely consistent.

### 8.2 Limitations

- Choosing the wrong method type for a given need can genuinely confuse a class's design and intent.
- A genuinely large number of static methods might signal they belong as plain functions, from Module 7, outside the class instead.

### 8.3 Alternatives to consider

For behavior genuinely unrelated to the class at all, a plain function, from Module 7, defined outside the class remains simpler than an unnecessary static method.

---

## 9. Best Practices

- Use @classmethod specifically for alternative constructors, exactly this topic's from_string() pattern.
- Use @staticmethod for genuinely related helper logic needing no class or object data at all.
- Move behavior genuinely unrelated to the class to a plain function, from Module 7, outside it instead.

---

## 10. Real Company Usage

Date and time handling classes, exactly this topic's production example, commonly offer several classmethod-based alternative constructors for genuinely different input formats.

Utility and helper classes across real codebases use static methods to organize genuinely related, class-independent logic in one clear, discoverable place.

Configuration and settings classes frequently use classmethods like from_file() or from_env() as genuinely convenient, alternative ways to construct a fully set-up configuration object.

---

## 11. Hands-on Project

Let us build a small program with a Temperature class, using a classmethod for an alternative constructor and a staticmethod for a genuinely independent validation check.

```python
class Temperature:
    def __init__(self, celsius):
        self.celsius = celsius

    @classmethod
    def from_fahrenheit(cls, fahrenheit):
        celsius = (fahrenheit - 32) * 5 / 9
        return cls(celsius)

    @staticmethod
    def is_freezing(celsius):
        return celsius <= 0

    def describe(self):
        status = "freezing" if Temperature.is_freezing(self.celsius) else "not freezing"
        print(f"{self.celsius:.1f}C is {status}")

temp1 = Temperature(25)
temp2 = Temperature.from_fahrenheit(32)

temp1.describe()
temp2.describe()
```

Run this program and see all three method types working together, __init__ and describe() as instance methods operating on self, from_fahrenheit() as a classmethod genuinely creating a new instance using cls, and is_freezing() as a staticmethod checking a value with no class or object data at all, exactly the complete, deliberate method toolkit this topic and the previous one together establish.

---

## 12. Production Tips & Debugging

- Use @classmethod for alternative construction, letting cls correctly handle subclasses too, from Module 15.
- Use @staticmethod only for genuinely class-related helper logic, moving truly unrelated code to a plain function instead.
- Call class methods and static methods through the class name for genuine clarity, exactly ClassName.method_name().

> **Common mistake**
>
> Using @staticmethod when the method actually needs to create a new instance of the class, then hardcoding the specific class name inside it instead of using cls from a genuine classmethod, breaking correctly for any subclass, from Module 15, that might later inherit from this class.

---

## 13. Summary

Class methods and static methods let you define behavior genuinely tied to the class itself, or genuinely tied to neither, exactly the alternative constructor and format checker in this topic's real-life example.

- @classmethod uses cls to work with the class itself, genuinely common for alternative constructors.
- @staticmethod uses neither self nor cls, genuinely just an organized, related helper function.
- The final topic in this module brings everything together into a genuinely complete, realistic class example, combining every concept from this entire module.
