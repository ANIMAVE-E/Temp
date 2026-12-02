# Instance Methods

*Python › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/python/module-14-oop-classes-and-objects/python-instance-methods

You have defined __init__ as a genuine method already, but treated it as special setup logic. This topic covers instance methods properly, ordinary functions defined inside a class that operate on one specific object's own data, exactly the behavior half of a class, complementing the data half this module has already covered.

This is exactly what turns a class from a passive data container into something that can genuinely do things, exactly like a real car that can be rented, or a real bank account that can accept a deposit.

![An Instance Method, a function genuinely belonging to a class, operating on one specific object own data](images/python-instance-methods/1786103311428-501291851.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer's Car class could store is_rented as data, but had no genuine way for the object itself to handle the actual act of renting, the developer kept writing car1.is_rented = True directly everywhere a rental happened, genuinely error-prone and scattered across the codebase. Defining a rent() instance method, letting car1.rent() handle the entire logic, including checking it was not already rented, kept this genuinely important behavior in one clear, reliable place.

### 1.2 The business problem

> **The business problem**
>
> Manipulating an object's data directly from many genuinely different places in a program, rather than through the object's own defined behavior, makes it genuinely hard to guarantee that behavior stays consistent and correct everywhere.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> An instance method lets an object's own genuine behavior live directly on the class itself, exactly the rent() method fix in this topic's real-life example, keeping important logic consistent and reliable everywhere it is used.

---

## 2. Core Concepts

### 2.1 An instance method takes self first

Exactly like __init__, an instance method's genuinely first parameter is always self, referring to the specific object the method was called on.

### 2.2 Calling an instance method

You call an instance method with dot notation directly on an object, car1.rent(), Python automatically passes car1 in as self, you genuinely never pass self yourself.

### 2.3 Reading and modifying an object's own data

Inside an instance method, self.attribute reads or modifies exactly that specific object's own data, exactly this topic's rent() method updating self.is_rented for the specific car it was called on.

### 2.4 Methods can call other methods

An instance method can genuinely call another instance method on the same object using self.other_method(), letting behavior build on other behavior cleanly, similar in spirit to Module 7's function composition.

| Call | self Refers To |
|---|---|
| car1.rent() | car1, specifically |
| car2.rent() | car2, specifically, genuinely separate |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, defining and calling an instance method**
>
> Define def method_name(self, ...): inside the class body, exactly like __init__.Use self.attribute to read or modify the specific object's own data.Call it on a specific object with dot notation, object.method_name().Trust self genuinely refers to exactly that object, never any other.

![car1 dot rent called, self referring to car1 specifically, only car1 data changing](images/python-instance-methods/1786103314176-685799850.png)

---

## 4. Architecture & System Design

### 4.1 Instance methods as an object's genuine public behavior

Instance methods form a class's genuinely public, intended behavior, exactly the way outside code is meant to interact with an object, rather than reaching in and directly modifying its data from many, genuinely scattered places.

---

## 5. Examples

### 5.1 A simple example

A simple greet() instance method returning a personalized message.

### 5.2 A slightly bigger example

The rent() method fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A BankAccount class's deposit() and withdraw() instance methods, genuinely building on Module 13's validation and exceptions, are the only intended way to change an account's balance, ensuring every single change goes through genuinely consistent, correct validation logic, rather than code elsewhere directly modifying account.balance carelessly.

---

## 6. Code Implementation

Here is the rent() method fix example from this topic, worked out fully in code.

```python
class Car:
    def __init__(self, brand, model):
        self.brand = brand
        self.model = model
        self.is_rented = False

    def rent(self):
        if self.is_rented:
            print(f"{self.brand} {self.model} is already rented")
        else:
            self.is_rented = True
            print(f"{self.brand} {self.model} has been rented")

    def return_car(self):
        self.is_rented = False
        print(f"{self.brand} {self.model} has been returned")

car1 = Car("Toyota", "Innova")
car1.rent()
car1.rent()
car1.return_car()
```

---

## 7. Libraries & Ecosystem

- No external library is needed, instance methods are a core built-in Python feature.
- Module 7's functions, whose exact same parameter and return value concepts apply directly inside a method.
- Class methods and static methods, covered in the next topic, two genuinely different, related kinds of method.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps genuinely important behavior consistent everywhere it is used, exactly this topic's rent() method example.
- Lets an object's own logic validate and control changes to its own data, exactly this topic's production example.
- Reads directly and naturally, car1.rent(), matching how a real person would describe the action.

### 8.2 Limitations

- Forgetting self as the first parameter is a genuinely common early mistake, causing a real, confusing TypeError.
- A class with too many genuinely unrelated instance methods can lose focus and clarity over time.

### 8.3 Alternatives to consider

For behavior genuinely unrelated to any specific object's own data, a plain function, from Module 7, outside the class remains the simpler, more appropriate choice.

---

## 9. Best Practices

- Define instance methods for behavior genuinely belonging to and operating on a specific object's own data.
- Route data changes through instance methods rather than direct external attribute modification, exactly this topic's production example.
- Give methods genuinely clear, verb-based names, like rent() and return_car(), matching Module 7's function naming guidance.

---

## 10. Real Company Usage

Financial systems, exactly this topic's production example, route every balance change through validated instance methods like deposit() and withdraw(), never direct attribute modification.

E-commerce and rental platforms, exactly this topic's core car example, use instance methods to keep genuinely important state changes consistent and correct everywhere they occur.

Code review at professional companies commonly flags direct external modification of an object's attribute where a proper instance method should genuinely have been used instead.

---

## 11. Hands-on Project

Let us build a small program with a BankAccount class, combining instance methods with Module 13's validation for genuinely safe, consistent behavior.

```python
class BankAccount:
    def __init__(self, owner_name, balance=0):
        self.owner_name = owner_name
        self.balance = balance

    def deposit(self, amount):
        if amount <= 0:
            raise ValueError("Deposit amount must be positive")
        self.balance += amount
        print(f"Deposited Rs. {amount}. New balance: Rs. {self.balance}")

    def withdraw(self, amount):
        if amount > self.balance:
            raise ValueError("Insufficient funds")
        self.balance -= amount
        print(f"Withdrew Rs. {amount}. New balance: Rs. {self.balance}")

account = BankAccount("Priya", 1000)
account.deposit(500)
account.withdraw(300)

try:
    account.withdraw(10000)
except ValueError as e:
    print(f"Withdrawal failed: {e}")
```

Run this program and see instance methods combined with Module 13's raise doing exactly their job, keeping every single balance change genuinely validated and consistent, with no way for outside code to bypass these rules and directly corrupt account.balance, exactly the reliable, controlled behavior this topic's instance methods establish.

---

## 12. Production Tips & Debugging

- Always include self as an instance method's genuine first parameter.
- Route important data changes through instance methods, never direct external attribute modification.
- Combine instance methods with Module 13's raise for genuinely safe, validated behavior.

> **Common mistake**
>
> Forgetting self entirely, writing def rent(): instead of def rent(self):, then getting a genuinely confusing TypeError about too many arguments the moment car1.rent() is called, since Python automatically passes car1 as the first argument regardless of whether self was actually declared to receive it.

---

## 13. Summary

An instance method lets an object's own genuine behavior live directly on the class itself, exactly the rent() method fix in this topic's real-life example, keeping important logic consistent and reliable everywhere it is used.

- It always takes self first, referring to exactly the specific object it was called on.
- It should be the genuine, intended way outside code interacts with and changes an object's data.
- The next topic covers class methods and static methods, two genuinely different kinds of method not tied to one specific object's own data.
