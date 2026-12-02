# Inheritance Basics

*Python › OOP - Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-inheritance-basics

Module 14's closing topic hinted that a SavingsAccount would need everything BankAccount already has, plus interest calculation. This module covers exactly how, inheritance, letting a genuinely new class build directly on an existing one, automatically gaining all of its data and behavior without copying a single line of code.

This is exactly the tool for representing genuinely related, specialized types, a SavingsAccount is genuinely still a BankAccount, just with something extra, and inheritance expresses that real relationship directly in your code's own structure.

![Inheritance, a new class genuinely builds on an existing one, no duplicated code needed](images/python-inheritance-basics/1786103563155-863398297.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer needed a SavingsAccount, genuinely identical to Module 14's BankAccount in every way, owner, balance, deposit, withdraw, but additionally earning interest. Copying and pasting BankAccount's entire class and adding one new method would have created two genuinely separate, duplicated classes, doubling future maintenance work. Writing class SavingsAccount(BankAccount): instead let SavingsAccount automatically inherit every single thing BankAccount already had, needing only the genuinely new interest logic written once.

### 1.2 The business problem

> **The business problem**
>
> Copying and pasting an existing class to create a genuinely related, slightly different one duplicates code, and any future fix or change to the original now genuinely needs to be repeated in every single copy separately.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Inheritance lets a genuinely new class build directly on an existing one, exactly the SavingsAccount extending BankAccount in this topic's real-life example, automatically gaining everything without copying a single line.

---

## 2. Core Concepts

### 2.1 The parent and child class

BankAccount, the genuinely original class, is called the parent, or base class, and SavingsAccount, the genuinely new one building on it, is called the child, or derived class.

### 2.2 Inheritance syntax

class ChildClass(ParentClass): directly in the class definition tells Python the child genuinely inherits every attribute and method the parent already has.

### 2.3 A child automatically has everything the parent has

Without writing any additional code at all, a SavingsAccount object genuinely already has .deposit(), .withdraw(), and every other piece of BankAccount, exactly this topic's core benefit.

### 2.4 Adding genuinely new behavior

The child class can add genuinely new methods or attributes of its own, exactly interest calculation for SavingsAccount, on top of everything it already inherited.

| Class | Role |
|---|---|
| BankAccount | The parent, or base class |
| SavingsAccount | The child, or derived class, inheriting from it |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating an inherited class**
>
> Identify a genuinely new class that is "a kind of" an existing one.Write class ChildClass(ParentClass): to inherit everything automatically.Add genuinely new methods or attributes specific to the child.Create and use child objects exactly like parent objects, with the genuinely new behavior available too.

![BankAccount as the parent, SavingsAccount inheriting everything plus its own genuinely new behavior](images/python-inheritance-basics/1786103565211-724699673.png)

---

## 4. Architecture & System Design

### 4.1 Inheritance as a genuine "is-a" relationship

Inheritance genuinely fits when a real "is-a" relationship exists, a SavingsAccount genuinely is a BankAccount, use it deliberately for that kind of real relationship, not simply to reuse unrelated code.

---

## 5. Examples

### 5.1 A simple example

A minimal Animal parent and a Dog child inheriting from it, with no new behavior yet.

### 5.2 A slightly bigger example

The SavingsAccount extending BankAccount example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A content management system defines a base Content class with genuinely shared fields like title and author, and separate Article and VideoPost child classes inheriting from it, each adding its own genuinely specific fields, exactly this topic's inheritance pattern applied to real, everyday web publishing software.

---

## 6. Code Implementation

Here is the SavingsAccount extending BankAccount example from this topic, worked out fully in code.

```python
class BankAccount:
    def __init__(self, owner_name, balance=0):
        self.owner_name = owner_name
        self.balance = balance

    def deposit(self, amount):
        self.balance += amount

class SavingsAccount(BankAccount):
    def add_interest(self, rate):
        interest = self.balance * rate
        self.balance += interest
        return interest

account = SavingsAccount("Priya", 10000)
account.deposit(2000)
interest_earned = account.add_interest(0.05)

print(f"Balance: Rs. {account.balance}")
print(f"Interest earned: Rs. {interest_earned}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, inheritance is a core built-in Python feature.
- The super() function, covered in the next topic, for genuinely calling the parent's own __init__ or methods correctly.
- Method overriding, covered soon in this module, for genuinely changing inherited behavior rather than just adding to it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Eliminates genuinely duplicated code, exactly the SavingsAccount example in this topic's real-life example.
- A fix to the parent class automatically benefits every single child class inheriting from it.
- Directly expresses a genuine "is-a" real-world relationship in the code's own structure.

### 8.2 Limitations

- Overusing inheritance for classes without a genuine "is-a" relationship creates confusing, misleading code.
- A genuinely deep inheritance chain, many levels, can become hard to trace and understand.

### 8.3 Alternatives to consider

For classes genuinely sharing behavior without a real "is-a" relationship, composition, having one class hold an instance of another as an attribute, is often a more appropriate design than forcing inheritance.

---

## 9. Best Practices

- Use inheritance specifically for a genuine "is-a" relationship, exactly SavingsAccount genuinely being a BankAccount.
- Keep inheritance chains genuinely shallow, one or two levels, for real clarity and maintainability.
- Add only genuinely new, specific behavior in a child class, letting the parent handle everything shared.

---

## 10. Real Company Usage

Content management and publishing platforms, exactly this topic's production example, use inheritance extensively to share common fields across genuinely related content types.

Financial software commonly models different account types, exactly this topic's SavingsAccount example, as child classes inheriting from a genuinely shared base account.

Code review at professional companies commonly checks that inheritance is used specifically for a real "is-a" relationship, not merely to reuse unrelated code conveniently.

---

## 11. Hands-on Project

Let us build a small program modeling different employee types, using inheritance to share genuinely common data and behavior.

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

regular_employee = Employee("Rohan", 50000)
manager = Manager("Priya", 70000, 5)

print(f"{regular_employee.name}: Rs. {regular_employee.calculate_pay()}")
print(f"{manager.name}: Rs. {manager.calculate_pay()}")
```

This program previews the next topic's super() function, but you can already see Manager genuinely inheriting from Employee, gaining its data automatically while adding its own genuinely new team_size attribute and overriding calculate_pay() with additional, specific logic, exactly the real, practical inheritance pattern this topic establishes.

---

## 12. Production Tips & Debugging

- Confirm a genuine "is-a" relationship exists before reaching for inheritance, avoiding a confusing, forced design.
- Keep inheritance chains shallow, one or two levels, for real, ongoing maintainability.
- Use isinstance(object, ParentClass) to confirm an object genuinely belongs to an expected class or its children.

> **Common mistake**
>
> Using inheritance purely to reuse unrelated code, like making a Payment class inherit from Customer simply because a payment happens to reference a customer, when there is genuinely no real "is-a" relationship between the two, composition would have been the correct, clearer design instead.

---

## 13. Summary

Inheritance lets a genuinely new class build directly on an existing one, exactly the SavingsAccount extending BankAccount in this topic's real-life example, automatically gaining everything without copying a single line.

- class ChildClass(ParentClass): inherits every attribute and method automatically.
- Use it specifically for a genuine "is-a" relationship, keeping chains shallow for clarity.
- The next topic covers the super() function properly, letting a child class correctly call its parent's own __init__ or methods.
