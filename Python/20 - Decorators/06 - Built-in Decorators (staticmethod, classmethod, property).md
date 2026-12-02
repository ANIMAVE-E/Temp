# Built-in Decorators (staticmethod, classmethod, property)

*Python › Decorators*

Source: https://algorithmxlr8.io/languages/python/module-20-decorators/python-built-in-decorators-staticmethod-classmethod-property

Module 14's class methods and static methods, and Module 16's property decorators, were both already genuinely using decorators all along, @classmethod, @staticmethod, and @property, without this module's deeper mechanics ever being explained yet. Now that this entire module has covered exactly how a decorator genuinely works, closures, wrapping, functools.wraps, these three genuinely ready-made, built-in decorators finally make complete sense as exactly what they are, real, working examples of this module's own pattern.

This final topic in Module 20 revisits @staticmethod, @classmethod, and @property directly through this module's lens, closing the loop between the theory just learned and the real decorators already used earlier in the course.

![staticmethod classmethod property, ready-made decorators no custom wrapper needed, Module 14 and 16 already used two of these](images/python-built-in-decorators-staticmethod-classmethod-property/1786106296267-112270905.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore courier company genuinely has three distinctly different real roles at its office, a clerk who works with one specific parcel, a supervisor who works with company-wide policy regardless of any one parcel, and a genuinely fixed reference chart on the wall useful to anyone at all. @classmethod, seen already in Module 14, genuinely plays the supervisor's role, cls instead of self, working with the class itself, @staticmethod genuinely plays the reference chart's role, needing neither self nor cls at all.

### 1.2 The business problem

> **The business problem**
>
> Module 14 and Module 16 genuinely used @classmethod, @staticmethod, and @property already, without this module's explanation of exactly how a decorator, closures, and wrapping actually work underneath.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Understanding @staticmethod, @classmethod, and @property as genuinely real, working decorators, exactly this module's own pattern, closes the loop between Module 14 and 16's earlier, practical use and this module's deeper, real mechanics.

---

## 2. Core Concepts

### 2.1 @classmethod, genuinely revisited

@classmethod, from Module 14, genuinely receives cls instead of self as its first parameter, exactly a decorator changing how a function is genuinely called, this module's own core idea.

### 2.2 @staticmethod, genuinely revisited

@staticmethod, from Module 14, genuinely receives neither self nor cls at all, it lives inside a class purely for genuine organization, exactly a decorator adjusting a function's real calling convention.

### 2.3 @property, genuinely revisited

@property, from Module 16, genuinely turns a method into something accessed like a plain attribute, exactly this module's wrapper pattern, but wrapping attribute access itself rather than a genuine function call.

### 2.4 All three, genuinely the exact same underlying mechanism

@classmethod, @staticmethod, and @property are all genuinely built-in decorators, functions that take a function and return something new, exactly this module's own @log_calls and @retry, just written by Python's own core team.

| Decorator | Genuine First Parameter | Already Seen In |
|---|---|---|
| @classmethod | cls, the class itself | Module 14 |
| @staticmethod | Neither self nor cls | Module 14 |
| @property | self, but accessed like an attribute | Module 16 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, building an alternate constructor with classmethod**
>
> Define a class, exactly Module 14's BankAccount, with a normal __init__.Add @classmethod above a from_string(cls, data) method, an alternate way to genuinely build an instance.cls inside it genuinely refers to the class itself, letting cls(...) build a real instance correctly.Call BankAccount.from_string(...) directly on the class, exactly like Module 14's original usage.

![at classmethod above from string, cls genuinely replaces self as the first parameter, builds a new instance from genuinely different input](images/python-built-in-decorators-staticmethod-classmethod-property/1786106298413-907994724.png)

---

## 4. Architecture & System Design

### 4.1 Python's own decorators, genuinely no different from custom ones

@classmethod, @staticmethod, and @property are genuinely implemented internally using the exact same real mechanism this entire module covered, closures and wrapping, they simply ship as ready-made, built-in tools rather than something written by hand.

---

## 5. Examples

### 5.1 A simple example

A small class with all three decorators side by side, @staticmethod, @classmethod, and @property, each genuinely doing something distinctly different.

### 5.2 A slightly bigger example

@classmethod genuinely used as an alternate constructor, from_csv_row(cls, row), building an instance from Module 18's CSV-style data.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore courier company's Parcel class genuinely uses @classmethod for from_json(cls, data), building a Parcel from Module 18's JSON records, @staticmethod for a genuine weight-to-cost lookup needing no instance at all, and @property for a genuinely validated weight_kg attribute, exactly this topic's three roles working together.

---

## 6. Code Implementation

Here is the courier company's Parcel class from this topic's production example, worked out fully in code.

```python
class Parcel:
    def __init__(self, tracking_id, weight_kg):
        self.tracking_id = tracking_id
        self._weight_kg = weight_kg

    @property
    def weight_kg(self):
        return self._weight_kg

    @weight_kg.setter
    def weight_kg(self, value):
        if value <= 0:
            raise ValueError("Weight must be positive")
        self._weight_kg = value

    @staticmethod
    def estimate_cost(weight_kg):
        return round(weight_kg * 45, 2)

    @classmethod
    def from_json(cls, data):
        return cls(data["tracking_id"], data["weight_kg"])

parcel_data = {"tracking_id": "PCL5001", "weight_kg": 3.5}
parcel = Parcel.from_json(parcel_data)

print(f"Tracking: {parcel.tracking_id}, Weight: {parcel.weight_kg}kg")
print(f"Estimated cost: Rs {Parcel.estimate_cost(parcel.weight_kg)}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, staticmethod, classmethod, and property are all core built-in Python decorators.
- Module 14's class methods and static methods, and Module 16's property decorators, both genuinely introduced these three, now revisited with full mechanical understanding.
- Module 20's own writing a decorator topic, the exact same real pattern these three built-in tools follow underneath.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Ready-made, genuinely no need to write a custom decorator for these extremely common real patterns.
- Understanding them as genuinely real decorators, not special syntax, makes Module 14 and Module 16 make complete sense in hindsight.
- Widely recognized by any experienced Python developer, a genuinely standard, shared vocabulary.

### 8.2 Limitations

- Genuinely easy to reach for @staticmethod when a plain, standalone function outside the class would actually be clearer.
- Overusing @classmethod for every constructor variant can genuinely clutter a class that a few well-named plain functions would serve better.

### 8.3 Alternatives to consider

For logic genuinely unrelated to a specific class at all, exactly @staticmethod's weaker use cases, a plain, standalone module-level function, from Module 17, often reads more clearly.

---

## 9. Best Practices

- Use @classmethod genuinely for alternate constructors, exactly Parcel.from_json(), building an instance in a genuinely different way.
- Use @staticmethod genuinely only when a function truly belongs conceptually inside the class but needs neither self nor cls.
- Use @property genuinely for validated or computed attribute access, exactly Module 16's original coverage.

---

## 10. Real Company Usage

Alternate constructors, exactly this topic's Parcel.from_json(), are genuinely one of the most common real uses of @classmethod across production Python codebases.

Now that this entire module's mechanics are understood, recognizing @classmethod, @staticmethod, and @property as genuinely real decorators, not special-cased language syntax, is a common real marker of solid, professional Python understanding.

---

## 11. Hands-on Project

Let us build a small Student class combining all three built-in decorators, revisiting Module 14 and 16 with this module's full understanding.

```python
class Student:
    passing_marks = 40

    def __init__(self, name, marks):
        self.name = name
        self._marks = marks

    @property
    def marks(self):
        return self._marks

    @marks.setter
    def marks(self, value):
        if not 0 <= value <= 100:
            raise ValueError("Marks must be between 0 and 100")
        self._marks = value

    @staticmethod
    def grade_for(marks):
        if marks >= 90:
            return "A"
        elif marks >= 75:
            return "B"
        elif marks >= Student.passing_marks:
            return "C"
        return "Fail"

    @classmethod
    def from_percentage_string(cls, name, percentage_text):
        marks = float(percentage_text.strip("%"))
        return cls(name, marks)

student = Student.from_percentage_string("Ananya", "88%")
print(f"{student.name}: {student.marks} marks, grade {Student.grade_for(student.marks)}")
```

Run this program and see @property, @staticmethod, and @classmethod genuinely working together on one class, exactly this topic's three-role idea, all now understood as real, ready-made examples of this entire module's own decorator pattern.

---

## 12. Production Tips & Debugging

- A "TypeError: missing 1 required positional argument: self" genuinely means a method meant to be @staticmethod is still receiving self by mistake.
- Check whether a method genuinely needs self, cls, or neither, choosing the correct one of these three decorators accordingly.
- Revisit Module 14 and Module 16 directly if any part of these three decorators genuinely still feels unclear after this module's full explanation.

> **Common mistake**
>
> Genuinely calling cls() inside a @classmethod on a subclass that has overridden __init__ in an incompatible way, silently breaking, using cls() rather than hardcoding the base class name is exactly what makes a classmethod genuinely work correctly across Module 15's inheritance too.

---

## 13. Summary

@classmethod, @staticmethod, and @property, first genuinely used back in Module 14 and Module 16, are all real, working decorators, exactly this entire module's own @log_calls and @retry pattern, just written by Python's own core team.

- @classmethod receives cls, @staticmethod receives neither self nor cls, @property wraps attribute access itself.
- All three genuinely rely on the exact same closures-and-wrapping mechanism this module explained from first principles.
- Module 20 is now complete, Module 21 moves on to functional programming tools, map(), filter(), and reduce(), building directly on this module's first-class-functions foundation.
