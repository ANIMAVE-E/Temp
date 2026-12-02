# __new__ vs __init__

*Python › OOP - Special Methods*

Source: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-new-vs-init

A ticket booking counter in Bengaluru first genuinely creates a blank ticket, then genuinely fills in the passenger name, seat number, and fare. Point(2, 3), from every earlier topic in this module, looks like one single step, but Python genuinely performs it as exactly two, __new__ actually creates the object, then __init__ actually sets it up. This topic looks underneath that single call, at exactly how object creation truly works.

Most Python code, including everything written across Module 14 and this module so far, only ever needs __init__, understanding __new__ genuinely matters for the rarer cases where you need to control object creation itself, not merely its setup.

![new creates the object, init sets it up, two separate steps behind one call](images/python-new-vs-init/1786104655304-969520132.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A ticket booking counter in Bengaluru genuinely performs booking a ticket in two real steps, first a blank ticket is created, a physical or digital slot genuinely comes into existence, then the passenger details are filled onto it. Point(2, 3), used throughout this module, looks identical, but Python genuinely runs __new__ first, creating a blank Point instance, then __init__, filling in x and y onto that same instance.

### 1.2 The business problem

> **The business problem**
>
> __init__ alone, used everywhere since Module 14, can only ever configure an object that already genuinely exists, it cannot control whether a genuinely new object gets created at all, or what type it actually is.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Understanding __new__ and __init__ as genuinely separate steps explains exactly how a class like the Point used throughout this module truly comes into being, and unlocks rare but real patterns, like the singleton pattern, that only __new__ can actually implement.

---

## 2. Core Concepts

### 2.1 __new__, genuinely creating the object

__new__ is a static method, receiving the class itself as its first argument, cls, and it must genuinely return a new instance of that class, before __init__ ever runs at all.

### 2.2 __init__, genuinely setting up the object

__init__, used throughout Module 14 and this module, receives the already-created instance as self, and genuinely configures it, it never creates anything, nor does it return anything at all.

### 2.3 The genuine calling order

When Point(2, 3) runs, Python genuinely calls Point.__new__(Point) first, producing a blank instance, then genuinely calls that instance's __init__(2, 3), filling in x and y onto it.

### 2.4 Immutable types genuinely need __new__

A genuinely immutable type, like Module 9's tuple, must set its actual value inside __new__ itself, since by the time __init__ runs the value can genuinely no longer be changed at all.

| Method | Genuine Responsibility | Receives |
|---|---|---|
| __new__ | Creates the object | cls, the class itself |
| __init__ | Sets up the object | self, the already-created instance |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what Point(2, 3) genuinely does**
>
> Python genuinely calls Point.__new__(Point), object creation itself.A genuinely blank Point instance now exists, with no x or y yet.Python genuinely calls that instance's __init__(2, 3).__init__ genuinely sets self.x = 2 and self.y = 3 onto the already-existing instance.

![new returns a fresh instance, init runs on that instance, setting x and y](images/python-new-vs-init/1786104657356-234505278.png)

---

## 4. Architecture & System Design

### 4.1 A singleton, genuinely only __new__ can build it

A singleton, guaranteeing genuinely only one instance of a class can ever exist, overrides __new__ to return the same existing instance every single time, something __init__ alone can genuinely never achieve, since it never controls whether a new object gets created at all.

---

## 5. Examples

### 5.1 A simple example

Overriding __new__ purely to print when object creation genuinely happens, showing it runs before __init__.

### 5.2 A slightly bigger example

A genuinely immutable Point3D subclassing tuple, setting its coordinates inside __new__, since a tuple, from Module 9, can never genuinely be changed afterward.

### 5.3 A real-world production example

> **Real-world production example**
>
> A DatabaseConnection class genuinely uses __new__ to implement the singleton pattern, guaranteeing the entire application shares exactly one real connection object, no matter how many times DatabaseConnection() is genuinely called anywhere in the codebase.

---

## 6. Code Implementation

Here is the singleton pattern from this topic's production example, worked out fully in code.

```python
class DatabaseConnection:
    _instance = None

    def __new__(cls, *args, **kwargs):
        if cls._instance is None:
            print("Creating the one real connection")
            cls._instance = super().__new__(cls)
        return cls._instance

    def __init__(self, host="localhost"):
        self.host = host

conn1 = DatabaseConnection()
conn2 = DatabaseConnection()

print(conn1 is conn2)
print(f"Same host: {conn1.host}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, __new__ is a core built-in Python method, inherited by default from object.
- Module 9's tuple and named tuples, immutable types that genuinely rely on __new__ internally.
- Module 25's advanced Python, which covers further object-creation-level tools building on exactly this foundation.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Enables genuinely powerful patterns, like the singleton in this topic's production example, impossible with __init__ alone.
- Required for genuinely correct control over immutable types, exactly Module 9's tuple-based classes.
- Explains exactly how object creation truly works underneath every single class used since Module 14.

### 8.2 Limitations

- Genuinely unnecessary for the overwhelming majority of classes, adding real complexity for no real benefit.
- Forgetting to genuinely return the new instance from __new__ silently produces a broken object, with __init__ never even running on it.

### 8.3 Alternatives to consider

For a class genuinely only needing setup, not creation control, __init__ alone, exactly Module 14's approach, remains simpler and entirely sufficient.

---

## 9. Best Practices

- Override __new__ only for a genuinely real need, immutability or a singleton, exactly this topic's two examples.
- Always genuinely call super().__new__(cls) rather than object.__new__(cls) directly, respecting Module 15's inheritance chain.
- Keep __init__ genuinely focused on setup alone, leaving creation itself to __new__.

---

## 10. Real Company Usage

Database connection pools and configuration managers, exactly this topic's production example, commonly use the singleton pattern via __new__ to guarantee a genuinely single, shared resource across an application.

Frameworks implementing genuinely immutable value types, exactly Module 9's named tuples, rely on __new__ internally to set values that can never be changed afterward.

Interview questions at senior Python roles commonly ask about the genuine difference between __new__ and __init__ to test real understanding of object creation.

---

## 11. Hands-on Project

Let us build a small program with a genuinely immutable Coordinate class, subclassing tuple exactly like Module 9's approach, setting its values inside __new__.

```python
class Coordinate(tuple):
    def __new__(cls, x, y):
        return super().__new__(cls, (x, y))

    @property
    def x(self):
        return self[0]

    @property
    def y(self):
        return self[1]

    def __repr__(self):
        return f"Coordinate({self.x}, {self.y})"

point = Coordinate(12, 77)
print(point)
print(f"x is {point.x}, y is {point.y}")

try:
    point.x = 99
except AttributeError as e:
    print(f"Rejected: {e}")
```

Run this program and see a genuinely immutable Coordinate, its actual values set inside __new__ itself, exactly like Module 9's tuple, with property from this module's prior topic exposing x and y as genuinely read-only.

---

## 12. Production Tips & Debugging

- Reach for __new__ only for immutability or a singleton, exactly this topic's two real examples.
- Always genuinely return the created instance from __new__, a missing return silently skips __init__ entirely.
- Test a singleton by genuinely checking conn1 is conn2 returns True, exactly Module 14's identity operator from Module 3.

> **Common mistake**
>
> Overriding __new__ without genuinely returning super().__new__(cls), Python then never actually creates the instance, and __init__ silently never runs at all, since there is genuinely no object for it to run on.

---

## 13. Summary

Point(2, 3), used throughout this module, genuinely runs in two real steps, __new__ actually creates the object, then __init__ actually sets it up, exactly the ticket booking counter's two-step process in this topic's real-life example.

- __new__ creates the object and must genuinely return it, __init__ sets up the already-created instance.
- Immutable types, exactly Module 9's tuple, and the singleton pattern both genuinely require __new__.
- Module 16 is now complete, Module 17 moves on to modules and packages, genuinely organizing code across multiple files.
