# Instance vs Class Attributes

*Python › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/python/module-14-oop-classes-and-objects/python-instance-vs-class-attributes

Every attribute you have set so far, exactly self.brand = brand inside __init__, is genuinely specific to one object. This topic introduces a genuinely different kind, the class attribute, defined directly on the class itself and automatically shared by every single object created from it.

Understanding this distinction clearly prevents a genuinely common, subtle bug, accidentally treating shared data as if it were separate for each object, or the exact opposite.

![An Instance Attribute belongs to one specific object, a Class Attribute is shared by every object of that class](images/python-instance-vs-class-attributes/1786103254154-905665902.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a Car class needed every single car to genuinely have its own separate brand and model, exactly this module's instance attributes, but also wanted to track a genuinely single, shared count of how many Car objects had ever been created in total, information that should not genuinely belong to any one specific car. A class attribute, total_cars_created = 0, defined directly on Car itself, tracked this shared count correctly across every single car object automatically.

### 1.2 The business problem

> **The business problem**
>
> Some data genuinely belongs to one specific object, like a car's own brand, while other data is genuinely shared across every object of that type, and treating one as the other produces subtly wrong, confusing behavior.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Distinguishing instance attributes from class attributes lets you correctly represent data that genuinely belongs to one object versus data genuinely shared across every object, exactly the total car count in this topic's real-life example.

---

## 2. Core Concepts

### 2.1 Instance attributes, set inside __init__

An instance attribute, exactly self.brand = brand from the previous topic, genuinely belongs to one specific object, each object holding its own, completely separate value.

### 2.2 Class attributes, defined directly on the class

A class attribute, written directly inside the class body but genuinely outside __init__, like total_cars_created = 0, is shared by every single object of that class automatically.

### 2.3 Accessing a class attribute

A class attribute can genuinely be accessed either through the class itself, Car.total_cars_created, or through any specific object, car1.total_cars_created, both reach the exact same, genuinely shared value.

### 2.4 A genuine gotcha, reassigning through an object

Assigning through a specific object, car1.total_cars_created = 5, genuinely creates a new instance attribute shadowing the class attribute for just that one object, rather than actually changing the genuinely shared value, a real, subtle distinction worth understanding carefully.

| Attribute Type | Set Where | Shared |
|---|---|---|
| Instance attribute | Inside __init__, using self | No, genuinely separate per object |
| Class attribute | Directly in the class body | Yes, genuinely shared by every object |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, choosing between instance and class attributes**
>
> Ask whether this data genuinely belongs to one specific object or is genuinely shared by all.Use self.attribute = value inside __init__ for genuinely per-object data.Define attribute = value directly in the class body for genuinely shared data.Access a class attribute through either the class or any object, both reach the same value.

![Each car having its own brand as an instance attribute, every car sharing wheel count as a class attribute](images/python-instance-vs-class-attributes/1786103256713-932475171.png)

---

## 4. Architecture & System Design

### 4.1 Choosing deliberately based on genuine data ownership

This distinction is a genuinely deliberate design decision, exactly matching whether a piece of data conceptually belongs to one specific real-world thing or is genuinely a property of the whole category.

---

## 5. Examples

### 5.1 A simple example

A class attribute shared by two objects, confirmed to hold the exact same value.

### 5.2 A slightly bigger example

The total car count example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Product class defines a class attribute like tax_rate = 0.05, genuinely shared and consistent across every single product, while each individual product genuinely has its own instance attributes for name and price, exactly this topic's core distinction applied to a real, everyday e-commerce system.

---

## 6. Code Implementation

Here is the total car count example from this topic, worked out fully in code.

```python
class Car:
    total_cars_created = 0

    def __init__(self, brand, model):
        self.brand = brand
        self.model = model
        Car.total_cars_created += 1

car1 = Car("Toyota", "Innova")
car2 = Car("Honda", "City")
car3 = Car("Maruti", "Swift")

print(f"Total cars created: {Car.total_cars_created}")
print(f"Accessed through an object: {car1.total_cars_created}")

print(f"\ncar1 brand: {car1.brand}")
print(f"car2 brand: {car2.brand}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, instance and class attributes are core built-in Python features.
- The previous topic's __init__, where every instance attribute is genuinely set.
- Class methods, covered in the next topic, which work specifically with class attributes rather than instance data.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Class attributes correctly represent genuinely shared data, exactly this topic's total car count example.
- Instance attributes correctly keep each object's own data genuinely separate and independent.
- Together they let a class model real-world data accurately, matching genuine ownership.

### 8.2 Limitations

- The reassignment gotcha, exactly this topic's warning, genuinely confuses many developers new to this distinction.
- A genuinely mutable class attribute, like a list, shared across every object can cause subtle, unintended bugs if modified carelessly.

### 8.3 Alternatives to consider

For data that should genuinely never be shared, always use an instance attribute inside __init__, from the previous topic, rather than a class attribute, avoiding any risk of unintended sharing.

---

## 9. Best Practices

- Use a class attribute specifically for data genuinely shared and consistent across every object.
- Update a class attribute through the class name itself, exactly Car.total_cars_created, avoiding the reassignment gotcha.
- Avoid a genuinely mutable class attribute, like a shared list, unless deliberately intended to be modified by every object together.

---

## 10. Real Company Usage

E-commerce platforms, exactly this topic's production example, commonly use class attributes for genuinely shared business rules like a standard tax rate applied consistently across every product.

Analytics and tracking systems use class attributes, exactly this topic's total car count example, to maintain a genuine, shared count or registry across every instance created.

Code review at professional companies commonly checks whether a new attribute genuinely belongs to one object or should correctly be shared as a class attribute instead.

---

## 11. Hands-on Project

Let us build a small program tracking employees, using a class attribute for a genuinely shared company name and instance attributes for each employee's own data.

```python
class Employee:
    company_name = "TechCorp"
    total_employees = 0

    def __init__(self, name, salary):
        self.name = name
        self.salary = salary
        Employee.total_employees += 1

emp1 = Employee("Priya", 65000)
emp2 = Employee("Rohan", 58000)
emp3 = Employee("Aarav", 72000)

print(f"Company: {Employee.company_name}")
print(f"Total employees: {Employee.total_employees}")

print("\nEmployee details:")
for emp in [emp1, emp2, emp3]:
    print(f"  {emp.name}: Rs. {emp.salary} at {emp.company_name}")
```

Run this program and see class attributes, company_name and total_employees, genuinely shared identically across every employee, while name and salary remain genuinely separate for each individual, exactly the correct, deliberate distinction this topic's two attribute types establish for real, everyday data modeling.

---

## 12. Production Tips & Debugging

- Update a class attribute through the class name, exactly ClassName.attribute, never through a specific instance.
- Print type(object).attribute_name versus object.attribute_name while debugging to confirm which one you are genuinely accessing.
- Avoid mutable class attributes, like a shared list, unless deliberately intended to be modified together by every object.

> **Common mistake**
>
> Assigning to an object instead of the class, like car1.total_cars_created = 100, expecting it to genuinely update the shared count for every car, when it actually creates a brand new instance attribute shadowing the class attribute for just car1 alone, leaving the genuinely shared value completely unaffected for every other car.

---

## 13. Summary

Distinguishing instance attributes from class attributes lets you correctly represent data that genuinely belongs to one object versus data genuinely shared across every object, exactly the total car count in this topic's real-life example.

- Instance attributes, set with self inside __init__, are genuinely separate per object.
- Class attributes, defined directly in the class body, are genuinely shared by every object.
- The next topic covers instance methods properly, the functions genuinely defined inside a class that operate on a specific object's own data.
