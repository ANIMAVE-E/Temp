# The super() Function

*Python › OOP - Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-the-super-function

The previous topic's hands-on project used super().__init__(name, base_salary) without genuinely explaining it. This topic covers super() properly, letting a child class call its genuine parent's own version of a method, exactly __init__, rather than needing to rewrite that same logic all over again.

This is exactly what lets you extend a parent's behavior instead of replacing it entirely, keeping the parent's already-correct logic intact while adding genuinely new, additional setup specific to the child.

![super, calls the parent class own version, no need to rewrite what it already does](images/python-the-super-function/1786103748223-206878049.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer's Manager class, inheriting from Employee, needed its own __init__ to accept a genuinely new team_size parameter, but also still needed to set up name and base_salary exactly like Employee already did. Instead of copying Employee's __init__ logic into Manager, super().__init__(name, base_salary) called Employee's own, already-correct __init__ directly, then Manager's __init__ simply added the genuinely new self.team_size = team_size line afterward.

### 1.2 The business problem

> **The business problem**
>
> A child class overriding __init__, from Module 14, to add genuinely new setup would otherwise need to duplicate the parent's existing setup logic too, exactly the code duplication inheritance itself was meant to prevent.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> super() lets a child class call its genuine parent's own method, exactly Employee's __init__ in this topic's real-life example, extending it with new behavior instead of duplicating what the parent already does correctly.

---

## 2. Core Concepts

### 2.1 super() refers to the parent class

Inside a child class, super() gives you genuine access to the parent class's own methods, letting you call them directly rather than reimplementing their logic.

### 2.2 super().__init__() in a child's constructor

Calling super().__init__(...) inside a child's own __init__, exactly this topic's Manager example, runs the parent's __init__ first, correctly setting up everything it already handles.

### 2.3 Adding to, not replacing, the parent's setup

After calling super().__init__(...), the child's __init__ can genuinely add its own additional setup, exactly self.team_size = team_size, on top of what the parent already correctly established.

### 2.4 super() works with any method, not just __init__

While __init__ is genuinely the most common use, super() can call any parent method this way, useful whenever a child needs to extend rather than fully replace inherited behavior.

| Without super() | With super(), this topic |
|---|---|
| Duplicating the parent's setup logic manually | Calling the parent's own, already-correct setup directly |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using super() correctly in a child class**
>
> Define the child's own __init__, accepting both inherited and genuinely new parameters.Call super().__init__(...) first, passing along the parameters the parent genuinely needs.Add the child's own genuinely new setup afterward.Trust the parent's original logic ran correctly, with no duplication needed.

![Manager init calling super to run Employee init first, then adding its own genuinely new setup](images/python-the-super-function/1786103751161-414275060.png)

---

## 4. Architecture & System Design

### 4.1 super() as genuine extension, not replacement

super() embodies exactly the right way to extend inherited behavior, building on top of the parent's existing, correct logic rather than either duplicating it or accidentally skipping it entirely.

---

## 5. Examples

### 5.1 A simple example

A child class calling super().__init__() with no additional parameters of its own.

### 5.2 A slightly bigger example

The Manager extending Employee example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A PremiumUser class inheriting from a base User class uses super().__init__(username, email) to correctly set up the standard user fields, then adds its own genuinely new subscription_tier attribute afterward, exactly this topic's pattern applied to a real, everyday user account system.

---

## 6. Code Implementation

Here is the Manager extending Employee example from this topic, worked out fully in code.

```python
class Employee:
    def __init__(self, name, base_salary):
        self.name = name
        self.base_salary = base_salary
        print(f"Employee {name} created")

class Manager(Employee):
    def __init__(self, name, base_salary, team_size):
        super().__init__(name, base_salary)
        self.team_size = team_size
        print(f"Manager {name} now manages a team of {team_size}")

manager = Manager("Priya", 70000, 5)
print(f"\n{manager.name}, salary: Rs. {manager.base_salary}, team: {manager.team_size}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, super() is a core built-in Python function.
- The previous topic's inheritance basics, the exact foundation super() genuinely builds directly on.
- Method overriding, covered in the next topic, often used together with super() to extend rather than fully replace behavior.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Eliminates genuinely duplicated setup logic, exactly the Manager and Employee example in this topic's real-life example.
- Keeps a fix to the parent's __init__ automatically benefiting every child that correctly uses super().
- Works with any inherited method, not just __init__, offering genuinely broad flexibility.

### 8.2 Limitations

- Forgetting to call super().__init__() entirely leaves the parent's own setup genuinely incomplete.
- Genuinely complex multiple inheritance, covered later in this module, can make super()'s exact behavior less immediately obvious.

### 8.3 Alternatives to consider

For a child class needing to completely, deliberately replace a parent's behavior rather than extend it, method overriding, the next topic, without calling super() at all, is the appropriate alternative approach.

---

## 9. Best Practices

- Call super().__init__() as the genuinely first line in a child's own __init__, before adding new setup.
- Use super() consistently whenever extending, rather than completely replacing, inherited behavior.
- Pass along exactly the parameters the parent's own method genuinely needs, nothing more, nothing less.

---

## 10. Real Company Usage

User account systems, exactly this topic's production example, commonly use super() to extend a shared base User class with genuinely specialized subtypes.

HR and payroll software, exactly this topic's Manager example, relies on super() to build specialized employee types without duplicating shared setup logic.

Code review at professional companies commonly checks that a child class's __init__ correctly calls super().__init__() rather than reimplementing the parent's setup manually.

---

## 11. Hands-on Project

Let us build a small program modeling different vehicle types, using super() to extend shared setup across a genuine inheritance hierarchy.

```python
class Vehicle:
    def __init__(self, brand, model):
        self.brand = brand
        self.model = model

    def describe(self):
        return f"{self.brand} {self.model}"

class ElectricVehicle(Vehicle):
    def __init__(self, brand, model, battery_capacity):
        super().__init__(brand, model)
        self.battery_capacity = battery_capacity

    def describe(self):
        base_description = super().describe()
        return f"{base_description} with a {self.battery_capacity} kWh battery"

ev = ElectricVehicle("Tata", "Nexon EV", 40)
print(ev.describe())
```

Run this program and see super() used twice, once in __init__ to extend Vehicle's setup with a genuinely new battery attribute, and once inside describe() itself to extend the parent's own description with additional, specific detail, exactly the flexible, genuine extension pattern this topic's super() function fully enables.

---

## 12. Production Tips & Debugging

- Always call super().__init__() first in a child's constructor, before adding any new setup of its own.
- Use super() inside any overridden method genuinely needing to build on, rather than completely replace, the parent's version.
- Trace through a child class's __init__ carefully while debugging, confirming super() genuinely ran and set up the expected inherited attributes.

> **Common mistake**
>
> Forgetting to call super().__init__() entirely inside a child class's own __init__, leaving genuinely important inherited attributes, like self.name from Employee, completely unset, causing a confusing AttributeError the very first time inherited behavior tries to use that missing data.

---

## 13. Summary

super() lets a child class call its genuine parent's own method, exactly Employee's __init__ in this topic's real-life example, extending it with new behavior instead of duplicating what the parent already does correctly.

- super().__init__(...) runs the parent's constructor first, before the child adds its own new setup.
- It works with any inherited method, letting a child genuinely extend rather than fully rewrite parent behavior.
- The next topic covers method overriding properly, including when to completely replace a parent's behavior rather than extend it with super().
