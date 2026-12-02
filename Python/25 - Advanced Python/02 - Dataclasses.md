# Dataclasses

*Python › Advanced Python*

Source: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-dataclasses

Module 14 through 16 genuinely hand-wrote __init__, __repr__, and __eq__ for every single class in this course, real, useful code, but genuinely repetitive boilerplate for a class that simply holds a few real, related values. A Coimbatore courier company genuinely has a pre-printed parcel intake form, tracking ID, weight, destination, blank lines waiting to be filled in, rather than a staff member handwriting the exact same real form structure from scratch for every single new parcel. @dataclass genuinely does the same thing for a Python class.

This topic covers dataclasses, genuinely combining the previous topic's type hints with Module 16's special methods to eliminate boilerplate for a simple, data-holding class.

![at dataclass above a class, genuinely auto-generates init repr and eq, the previous topic type hints define each field](images/python-dataclasses/1786107767548-11712201.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore courier company genuinely uses a pre-printed parcel intake form, tracking ID, weight, destination already laid out, blank lines simply waiting to be filled in, rather than a staff member handwriting that exact same real form structure by hand for every single new parcel that arrives. @dataclass class Parcel: tracking_id: str; weight_kg: float; destination: str genuinely does the same thing, Python automatically generates __init__, __repr__, and __eq__, exactly Module 16's hand-written work, from the previous topic's type-hinted fields alone.

### 1.2 The business problem

> **The business problem**
>
> Module 14 through 16 genuinely hand-wrote __init__, __repr__, and __eq__ for every single class, real, correct, but genuinely repetitive boilerplate for a class that simply holds a few related, real values together.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> @dataclass genuinely generates __init__, __repr__, and __eq__ automatically from the previous topic's type-hinted fields, exactly the courier company's pre-printed form, eliminating Module 16's hand-written boilerplate.

---

## 2. Core Concepts

### 2.1 @dataclass, genuinely a class decorator

@dataclass, exactly Module 20's decorator syntax, applied directly above a class, genuinely triggers Python to auto-generate several real special methods.

### 2.2 Typed fields, genuinely replacing __init__

tracking_id: str, written directly inside the class body, exactly the previous topic's type hints, genuinely becomes both a real field declaration and part of the auto-generated __init__.

### 2.3 Automatic __repr__ and __eq__, genuinely Module 16 for free

A dataclass genuinely generates a clean, real __repr__ showing every field, and __eq__ comparing all fields, exactly Module 16's manual work, entirely automatically.

### 2.4 Default values, genuinely just like Module 7

insured: bool = False, inside a dataclass, genuinely works exactly like Module 7's default arguments, no explicit __init__ needed to support it.

| Module 14-16, Manual Approach | This Topic, @dataclass |
|---|---|
| Hand-write __init__ | Genuinely auto-generated from typed fields |
| Hand-write __repr__ | Genuinely auto-generated, clean and complete |
| Hand-write __eq__ | Genuinely auto-generated, comparing all fields |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what dataclass genuinely does**
>
> Write @dataclass directly above a plain class definition.List each real field as name: type, exactly the previous topic's hints.Python genuinely generates __init__, __repr__, and __eq__ automatically behind the scenes.Parcel("PCL1", 3.5, "Chennai") genuinely works immediately, no manual __init__ ever written.

![class Parcel with typed fields, dataclass genuinely writes init automatically, repr and eq genuinely come free too Module 16 manual work skipped](images/python-dataclasses/1786107769551-528632639.png)

---

## 4. Architecture & System Design

### 4.1 Data-holding classes, genuinely a distinct real category

@dataclass genuinely suits a class whose real purpose is holding structured data, exactly the courier company's parcel form, distinctly different from a class with genuinely complex, custom behavior, where Module 14-16's manual approach remains more appropriate.

---

## 5. Examples

### 5.1 A simple example

A minimal @dataclass Point, comparing its auto-generated __repr__ and __eq__ against Module 16's hand-written Point from earlier in this course.

### 5.2 A slightly bigger example

A @dataclass with default values and a Module 8 list field, showing genuinely correct real usage of mutable defaults.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore courier company's Parcel class from this topic's real-life example is rewritten fully here as a @dataclass, exactly this topic's core idea, gaining a clean __repr__ and correct __eq__ automatically, with none of Module 16's manual boilerplate.

---

## 6. Code Implementation

Here is the courier company's Parcel dataclass from this topic's production example, worked out fully in code.

```python
from dataclasses import dataclass, field
from typing import List

@dataclass
class Parcel:
    tracking_id: str
    weight_kg: float
    destination: str
    insured: bool = False
    contents: List[str] = field(default_factory=list)

parcel1 = Parcel("PCL7001", 3.5, "Chennai", insured=True)
parcel2 = Parcel("PCL7001", 3.5, "Chennai", insured=True)

print(parcel1)
print(f"Are they equal? {parcel1 == parcel2}")

parcel1.contents.append("Books")
print(f"Contents: {parcel1.contents}")
print(f"Second parcel's contents unaffected: {parcel2.contents}")
```

---

## 7. Libraries & Ecosystem

- dataclasses, genuinely part of Python's own standard library, no separate installation needed at all.
- The previous topic's type hints, genuinely required as the core syntax defining every dataclass field.
- Module 16's special methods, __init__, __repr__, and __eq__, genuinely the exact methods a dataclass auto-generates.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Eliminates Module 16's repeated, manual __init__, __repr__, and __eq__ boilerplate, exactly this topic's core benefit.
- The previous topic's type hints genuinely double as real, self-documenting field declarations.
- field(default_factory=list) genuinely handles Module 8's mutable default gotcha correctly and safely.

### 8.2 Limitations

- A dataclass genuinely suits simple, data-holding classes, a class needing genuinely complex custom behavior still benefits from Module 14-16's manual approach.
- The auto-generated __eq__ genuinely compares every field, which is not always the genuinely desired real behavior for every class.

### 8.3 Alternatives to consider

For a class genuinely needing carefully custom __init__ logic, exactly Module 14's validated BankAccount, writing it manually remains the more genuinely suitable, direct approach.

---

## 9. Best Practices

- Reach for @dataclass genuinely for a class whose main real purpose is holding structured, related data.
- Always use field(default_factory=list) for a genuinely mutable default, never a bare = [] directly.
- Combine dataclasses with the previous topic's type hints consistently for genuinely clear, self-documenting fields.

---

## 10. Real Company Usage

Genuinely modern, real Python codebases use dataclasses extensively for representing structured data, exactly this topic's Parcel example, an API response, or a configuration object.

Code review at professional companies commonly suggests converting a genuinely simple, manually written data-holding class into a @dataclass for real, reduced boilerplate.

---

## 11. Hands-on Project

Let us build a small student record system using @dataclass, comparing it directly against Module 14's manual class approach.

```python
from dataclasses import dataclass, field
from typing import List

@dataclass
class Student:
    name: str
    marks: List[float] = field(default_factory=list)
    is_scholarship_holder: bool = False

    def average(self) -> float:
        return round(sum(self.marks) / len(self.marks), 2) if self.marks else 0.0

student1 = Student("Ananya", [88.0, 92.0, 79.0], is_scholarship_holder=True)
student2 = Student("Ananya", [88.0, 92.0, 79.0], is_scholarship_holder=True)

print(student1)
print(f"Average: {student1.average()}")
print(f"Are they equal? {student1 == student2}")

student1.marks.append(95.0)
print(f"Updated average: {student1.average()}")
```

Run this program and see Student gain a clean __repr__ and correct __eq__ entirely automatically, exactly this topic's core idea, while still supporting a genuine, custom method, average(), proving dataclasses genuinely combine reduced boilerplate with full, real class functionality.

---

## 12. Production Tips & Debugging

- A mutable default genuinely written as marks: list = [] instead of field(default_factory=list) raises a clear error, dataclasses genuinely catch Module 8's mutable default gotcha at definition time.
- Use @dataclass(frozen=True) for a genuinely immutable data-holding class, exactly Module 9's tuple-like behavior.
- Print a dataclass instance directly during debugging, its auto-generated __repr__ genuinely shows every field clearly.

> **Common mistake**
>
> Genuinely adding fields without type hints inside a @dataclass, exactly writing tracking_id = "" instead of tracking_id: str, this is genuinely treated as a real class attribute rather than an instance field, silently breaking the auto-generated __init__.

---

## 13. Summary

@dataclass genuinely generates __init__, __repr__, and __eq__ automatically from the previous topic's type-hinted fields, exactly the Coimbatore courier company's pre-printed parcel form, eliminating Module 16's hand-written boilerplate for a simple, data-holding class.

- Typed fields genuinely double as both declaration and auto-generated __init__ parameters.
- field(default_factory=list) genuinely handles a mutable default correctly, avoiding Module 8's shared-default gotcha.
- The next topic, context managers deep dive, revisits Module 18's with statement to show genuinely how to build a custom one.
