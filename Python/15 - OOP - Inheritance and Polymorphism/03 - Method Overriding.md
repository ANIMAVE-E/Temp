# Method Overriding

*Python › OOP - Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-method-overriding

The previous topic's hands-on project already used method overriding briefly, describe() meant genuinely something different for ElectricVehicle than for Vehicle. This topic covers method overriding properly, letting a child class genuinely redefine a method it inherited, either extending it with super(), from the previous topic, or completely replacing it.

This is exactly how genuinely different types sharing the same conceptual behavior, like every vehicle being "describable," can each provide their own, genuinely correct version of exactly what that behavior means for them specifically.

![Method Overriding, a child redefines a parent method, genuinely different behavior, same method name](images/python-method-overriding/1786103828453-976106041.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer's Employee.calculate_pay() simply returned base_salary, but Manager, inheriting from it, genuinely needed a completely different calculation, base salary plus a bonus based on team size. Overriding calculate_pay() inside Manager, writing a genuinely new version with the same method name, let manager.calculate_pay() correctly use Manager's own logic, while a plain employee.calculate_pay() still correctly used Employee's original, simpler version.

### 1.2 The business problem

> **The business problem**
>
> A child class often genuinely needs different behavior than its parent for the exact same conceptual action, and without a way to redefine that specific method, the inherited version would incorrectly apply to every child too.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Method overriding lets a child class provide its own genuinely correct version of an inherited method, exactly the Manager pay calculation in this topic's real-life example, replacing the parent's version specifically for that child.

---

## 2. Core Concepts

### 2.1 Redefining a method with the exact same name

Defining a method in a child class using the exact same name as one in the parent, exactly calculate_pay() in this topic's example, genuinely overrides it, the child's version runs instead when called on a child object.

### 2.2 The parent's version still exists for the parent

Overriding does not genuinely change the parent class itself, a plain Employee object still correctly uses Employee's own original calculate_pay(), only Manager objects use the genuinely overridden version.

### 2.3 Extending versus completely replacing

Calling super().method_name() inside the override, exactly the previous topic, extends the parent's version, while omitting super() entirely completely replaces it with genuinely new logic.

### 2.4 Overriding respects the object's genuine actual type

Python always genuinely calls the correct, most specific overridden version based on an object's actual type, manager.calculate_pay() always uses Manager's version, even if referenced through a more general variable.

| Object Type | calculate_pay() Called |
|---|---|
| A plain Employee object | Employee's own original version |
| A Manager object | Manager's genuinely overridden version |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, overriding a method correctly**
>
> Identify a method the child class genuinely needs to behave differently for.Define a method with the exact same name inside the child class.Call super().method_name() if genuinely extending the parent's version, from the previous topic.Omit super() entirely if genuinely, completely replacing the parent's behavior instead.

![Overriding with super extending the parent version, overriding without super completely replacing it](images/python-method-overriding/1786103830856-261830534.png)

---

## 4. Architecture & System Design

### 4.1 Overriding as genuine, type-specific specialization

Method overriding is exactly what lets a shared conceptual action, like calculate_pay() or describe(), genuinely mean something correct and specific for each different, related type in an inheritance hierarchy.

---

## 5. Examples

### 5.1 A simple example

A child class completely replacing a parent's greet() method, with no super() call.

### 5.2 A slightly bigger example

The Manager pay calculation override from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Shape base class's calculate_area() method is genuinely meaningless on its own, and every specific shape, Circle, Rectangle, Triangle, overrides it completely with its own, genuinely correct area formula, exactly this topic's pattern applied to a real, classic object-oriented design.

---

## 6. Code Implementation

Here is the Manager pay calculation override example from this topic, worked out fully in code.

```python
class Employee:
    def __init__(self, name, base_salary):
        self.name = name
        self.base_salary = base_salary

    def calculate_pay(self):
        return self.base_salary

class Manager(Employee):
    def __init__(self, name, base_salary, team_size):
        super().__init__(name, base_salary)
        self.team_size = team_size

    def calculate_pay(self):
        bonus = self.team_size * 500
        return self.base_salary + bonus

employee = Employee("Rohan", 50000)
manager = Manager("Priya", 70000, 5)

print(f"{employee.name}: Rs. {employee.calculate_pay()}")
print(f"{manager.name}: Rs. {manager.calculate_pay()}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, method overriding is a core built-in Python feature.
- The previous topic's super(), for extending rather than completely replacing a parent's method.
- Abstract base classes, covered later in this module, which genuinely require every child to override a specific method.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets each type provide its own genuinely correct behavior for a shared conceptual action, exactly this topic's Shape example.
- Keeps the parent class's own original behavior intact and unaffected for objects genuinely of that parent type.
- Combined with super(), from the previous topic, offers genuine flexibility, extend or completely replace, as needed.

### 8.2 Limitations

- A genuinely inconsistent override, behaving in a completely unexpected way, can violate a caller's reasonable assumptions about the method.
- Forgetting whether an override genuinely extends or replaces parent behavior can cause real, confusing bugs.

### 8.3 Alternatives to consider

For a method that should genuinely never be overridden differently by any child, simply do not define it as something children are expected to redefine, keeping the parent's behavior consistently authoritative.

---

## 9. Best Practices

- Override a method specifically when a child genuinely needs different behavior for that same conceptual action.
- Keep an override's genuine behavior consistent with what a caller would reasonably expect from that method's name.
- Use super(), from the previous topic, when extending makes more sense than completely replacing the parent's logic.

---

## 10. Real Company Usage

Geometric and graphics software, exactly this topic's Shape example, relies on method overriding extensively for each specific shape to calculate its own genuinely correct area or perimeter.

HR and payroll systems, exactly this topic's Manager example, use method overriding to correctly calculate genuinely different pay structures for different employee types.

Code review at professional companies commonly verifies an override's behavior genuinely matches what callers would reasonably expect from the method's established name and purpose.

---

## 11. Hands-on Project

Let us build a small program modeling different notification types, using method overriding to give each its own genuinely correct sending behavior.

```python
class Notification:
    def __init__(self, message):
        self.message = message

    def send(self):
        print(f"Sending generic notification: {self.message}")

class EmailNotification(Notification):
    def __init__(self, message, email_address):
        super().__init__(message)
        self.email_address = email_address

    def send(self):
        print(f"Sending email to {self.email_address}: {self.message}")

class SMSNotification(Notification):
    def __init__(self, message, phone_number):
        super().__init__(message)
        self.phone_number = phone_number

    def send(self):
        print(f"Sending SMS to {self.phone_number}: {self.message}")

notifications = [
    EmailNotification("Your order has shipped", "priya@example.com"),
    SMSNotification("Your OTP is 4521", "9876543210"),
]

for notification in notifications:
    notification.send()
```

Run this program and see the exact same send() call, notification.send(), correctly triggering genuinely different, type-specific behavior for each notification type, exactly the flexible, correct specialization method overriding this topic's pattern enables across a real, everyday notification system.

---

## 12. Production Tips & Debugging

- Keep an override's behavior consistent with the method name's established, expected meaning.
- Decide deliberately between extending with super(), from the previous topic, or completely replacing, based on genuine need.
- Test each overridden version independently, confirming it genuinely behaves correctly for its own specific type.

> **Common mistake**
>
> Overriding a method with genuinely inconsistent behavior compared to the parent's version, like a child's send() method that silently does nothing at all when a caller reasonably expects every notification's send() to genuinely deliver the message somehow.

---

## 13. Summary

Method overriding lets a child class provide its own genuinely correct version of an inherited method, exactly the Manager pay calculation in this topic's real-life example, replacing the parent's version specifically for that child.

- A child method with the exact same name as the parent's genuinely overrides it for objects of that child type.
- super(), from the previous topic, extends the parent's version, omitting it completely replaces that behavior instead.
- The next topic covers multiple inheritance and MRO, exploring what happens when a class genuinely inherits from more than one parent at once.
