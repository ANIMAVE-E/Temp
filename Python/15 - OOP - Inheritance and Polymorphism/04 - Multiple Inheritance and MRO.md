# Multiple Inheritance and MRO

*Python › OOP - Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-multiple-inheritance-and-mro

Every inheritance example so far in this module has had exactly one parent. Python genuinely allows a class to inherit from several parents at once, called multiple inheritance, and this topic covers exactly how, along with MRO, Method Resolution Order, the real rule Python uses to decide which parent's version of a method genuinely wins if more than one defines it.

This is a genuinely more advanced pattern, useful but worth using carefully, and understanding MRO clearly prevents genuine confusion about exactly which version of a shared method actually runs.

![Multiple Inheritance, a class inherits from more than one parent, MRO decides which parent wins](images/python-multiple-inheritance-and-mro/1786103892282-829661936.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a company's internal tools needed a SalariedContractor class that was genuinely both a kind of Employee and a kind of Contractor, each with its own genuinely distinct behavior. Writing class SalariedContractor(Employee, Contractor): let it inherit from both parents at once, and Python's MRO correctly determined that if both parents happened to define a method with the exact same name, Employee's version, listed first, would genuinely take priority.

### 1.2 The business problem

> **The business problem**
>
> Some genuinely real-world things authentically belong to more than one category at once, and a class limited to exactly one parent cannot naturally represent that genuine, dual relationship.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Multiple inheritance lets a class genuinely inherit from more than one parent, exactly the SalariedContractor in this topic's real-life example, while MRO provides a clear, predictable rule for resolving any genuine conflict.

---

## 2. Core Concepts

### 2.1 Inheriting from several parents

class Child(ParentOne, ParentTwo): lets Child genuinely inherit attributes and methods from both parents at once, listed together separated by commas.

### 2.2 MRO, Method Resolution Order

MRO is the genuine, precise order Python checks each parent when looking for a method, generally left to right as listed in the class definition, exactly this topic's SalariedContractor example.

### 2.3 Checking a class's actual MRO

ClassName.__mro__ or ClassName.mro() shows you the genuine, exact order Python will check, a real, useful tool for confirming exactly which parent's method will actually run.

### 2.4 A real, practical caution

Multiple inheritance genuinely adds real complexity, use it deliberately and sparingly, reserving it for situations where a real, dual "is-a" relationship genuinely exists.

| Class Definition | MRO Priority |
|---|---|
| class Child(Employee, Contractor): | Employee checked first, genuinely |
| class Child(Contractor, Employee): | Contractor checked first instead |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using multiple inheritance safely**
>
> Confirm the class genuinely, authentically belongs to more than one real category.List parents in class Child(ParentOne, ParentTwo): in the genuine order of priority you intend.Check ClassName.__mro__ to confirm exactly which order Python will actually use.Test carefully if any parents genuinely define a method with the exact same name.

![Two parents both defining the same method, MRO checking left to right, the first match winning](images/python-multiple-inheritance-and-mro/1786103894329-730909633.png)

---

## 4. Architecture & System Design

### 4.1 Multiple inheritance for genuinely dual relationships

Multiple inheritance fits specifically when a real, dual "is-a" relationship genuinely exists, exactly this topic's SalariedContractor example, use it deliberately, not as a routine, default design choice.

---

## 5. Examples

### 5.1 A simple example

Two simple parent classes with distinct methods, combined in one child inheriting both.

### 5.2 A slightly bigger example

The SalariedContractor example from this topic's real-life example, worked out fully with MRO confirmed.

### 5.3 A real-world production example

> **Real-world production example**
>
> Python's own standard library uses multiple inheritance in a few genuinely well-designed cases, like mixing a JSON-serializable capability into several genuinely unrelated classes through a shared mixin class, a common, deliberate pattern for adding one specific, reusable capability across multiple, otherwise unrelated types.

---

## 6. Code Implementation

Here is the SalariedContractor example from this topic, worked out fully in code, with MRO confirmed.

```python
class Employee:
    def get_type(self):
        return "Employee"

class Contractor:
    def get_type(self):
        return "Contractor"

class SalariedContractor(Employee, Contractor):
    pass

worker = SalariedContractor()
print(worker.get_type())
print(SalariedContractor.__mro__)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, multiple inheritance and MRO are core built-in Python features.
- The previous topics' inheritance and method overriding, whose exact same principles apply here across several parents at once.
- Mixin classes, a common, deliberate pattern for using multiple inheritance to add one specific, reusable capability.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely represents a real, dual "is-a" relationship, exactly this topic's SalariedContractor example.
- MRO provides a clear, predictable, well-defined rule for resolving any genuine method name conflict.
- Enables the genuinely useful mixin pattern for adding one specific capability across otherwise unrelated classes.

### 8.2 Limitations

- Adds genuinely real complexity, worth using deliberately and sparingly, not as a routine default.
- A genuinely complex, deep multiple-inheritance hierarchy can become hard to trace and reason about correctly.

### 8.3 Alternatives to consider

For most genuinely everyday situations, single inheritance, from earlier in this module, or composition, remains simpler and clearer than reaching for multiple inheritance.

---

## 9. Best Practices

- Reserve multiple inheritance for a genuinely real, dual "is-a" relationship, not routine convenience.
- Check ClassName.__mro__ explicitly whenever more than one parent might genuinely define the same method name.
- Prefer the well-established mixin pattern for adding one specific, reusable capability across several classes.

---

## 10. Real Company Usage

Python's own standard library and popular frameworks, exactly this topic's production example, use multiple inheritance deliberately for the well-established mixin pattern.

HR and workforce management software, exactly this topic's SalariedContractor example, occasionally models genuinely dual employment categories using multiple inheritance.

Code review at professional companies commonly scrutinizes multiple inheritance carefully, confirming a genuine, real dual relationship justifies the added complexity.

---

## 11. Hands-on Project

Let us build a small program using the mixin pattern, adding a reusable logging capability to two otherwise unrelated classes.

```python
class LoggerMixin:
    def log(self, message):
        print(f"[LOG] {self.__class__.__name__}: {message}")

class Order(LoggerMixin):
    def __init__(self, order_id):
        self.order_id = order_id

    def process(self):
        self.log(f"Processing order {self.order_id}")

class User(LoggerMixin):
    def __init__(self, username):
        self.username = username

    def login(self):
        self.log(f"{self.username} logged in")

order = Order("ORD-101")
user = User("priya_k")

order.process()
user.login()
```

Run this program and see LoggerMixin's log() method genuinely available on two completely unrelated classes, Order and User, exactly the deliberate, well-established mixin pattern this topic's multiple inheritance enables, adding one specific, reusable capability without forcing an artificial, unrelated "is-a" relationship between Order and User themselves.

---

## 12. Production Tips & Debugging

- Check ClassName.__mro__ explicitly whenever multiple parents might genuinely define overlapping method names.
- Use the mixin pattern, exactly this topic's LoggerMixin example, for adding one specific capability across unrelated classes.
- Keep multiple inheritance genuinely simple, avoiding deeply layered, hard-to-trace hierarchies.

> **Common mistake**
>
> Listing parent classes in the wrong order in class Child(ParentOne, ParentTwo):, not realizing MRO checks ParentOne first, silently getting ParentOne's version of a shared method name when ParentTwo's version was actually the genuinely intended one.

---

## 13. Summary

Multiple inheritance lets a class genuinely inherit from more than one parent, exactly the SalariedContractor in this topic's real-life example, while MRO provides a clear, predictable rule for resolving any genuine conflict.

- MRO checks parents generally left to right, exactly as listed in the class definition.
- ClassName.__mro__ shows you the genuine, exact resolution order Python will use.
- The next topic covers duck typing, a genuinely different, flexible way Python handles related types without requiring inheritance at all.
