# Property Decorators

*Python › OOP - Special Methods*

Source: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-property-decorators

Module 14's BankAccount validated balance only inside __init__ and instance methods like deposit(). This topic covers the @property decorator, letting you add genuine validation directly to attribute access itself, account.balance = -100 can now be rejected automatically, with absolutely no change to the familiar, plain attribute syntax users already expect.

This is exactly how you get the best of both worlds, the genuinely simple, plain attribute syntax everyone already knows, combined with the real safety of a validated instance method, from Module 14, running behind the scenes.

![A property, validation on read or write hidden behind plain attribute access, looks like data, actually runs code](images/python-property-decorators/1786104412197-285130389.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer's BankAccount, from Module 14, correctly validated deposits and withdrawals through instance methods, but someone could still write account.balance = -5000 directly, completely bypassing every single validation check. Turning balance into a property with a genuine setter, checking the new value was not negative before genuinely storing it, meant account.balance = -5000 now raised a clear error immediately, with the exact same simple, plain attribute syntax still working correctly for every valid value.

### 1.2 The business problem

> **The business problem**
>
> A plain attribute, from Module 14, can genuinely be set directly to any value at all, completely bypassing whatever validation your instance methods carefully enforce elsewhere.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> @property lets you add genuine validation directly to attribute access itself, exactly the balance protection fix in this topic's real-life example, without changing the familiar, plain attribute syntax at all.

---

## 2. Core Concepts

### 2.1 @property, a genuine getter

A method decorated with @property runs automatically when the attribute is genuinely read, account.balance, letting you compute or validate on the way out, while looking exactly like plain attribute access.

### 2.2 @attribute.setter, a genuine setter

A matching method decorated with @balance.setter runs automatically when the attribute is genuinely assigned, account.balance = value, letting you validate the new value before actually storing it.

### 2.3 An internal, genuinely hidden attribute

The actual value is typically stored in a genuinely differently-named internal attribute, like self._balance, with the property itself controlling all read and write access to it.

### 2.4 A read-only property, genuinely no setter at all

Defining @property with no matching setter creates a genuinely read-only attribute, any attempt to assign to it raises an error, useful for a value that should genuinely never be changed directly.

| Decorator | Runs When |
|---|---|
| @property | The attribute is genuinely read |
| @attribute.setter | The attribute is genuinely assigned a new value |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, adding a validated property**
>
> Store the real value in a genuinely internal attribute, like self._balance.Define a method decorated with @property, returning that internal value.Define a matching method decorated with @balance.setter, validating before storing.Use plain attribute syntax, account.balance, both reading and writing work exactly as before.

![Assigning a new balance running the setter automatically, validating before genuinely storing it](images/python-property-decorators/1786104414406-621866741.png)

---

## 4. Architecture & System Design

### 4.1 Properties as a genuine safety layer, invisible to users

A property adds real, meaningful safety exactly at the point of attribute access itself, completely invisible to anyone using the class, they genuinely never know or need to know a method is actually running behind that simple, familiar dot notation.

---

## 5. Examples

### 5.1 A simple example

A read-only property computing a value from other attributes, with no setter at all.

### 5.2 A slightly bigger example

The balance protection fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A User class's email property genuinely validates the new value contains an @ symbol, exactly Module 12's string methods or regex, every single time user.email = new_value is assigned, guaranteeing no invalid email can ever be stored, even accidentally, while user.email continues to read exactly like a simple, plain attribute everywhere else in the codebase.

---

## 6. Code Implementation

Here is the balance protection fix example from this topic, worked out fully in code.

```python
class BankAccount:
    def __init__(self, owner_name, balance=0):
        self.owner_name = owner_name
        self._balance = balance

    @property
    def balance(self):
        return self._balance

    @balance.setter
    def balance(self, value):
        if value < 0:
            raise ValueError("Balance cannot be negative")
        self._balance = value

account = BankAccount("Priya", 5000)
print(account.balance)

account.balance = 6000
print(account.balance)

try:
    account.balance = -100
except ValueError as e:
    print(f"Rejected: {e}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, @property is a core built-in Python decorator.
- Module 20's decorators, which covers exactly what a decorator like @property fundamentally is and how it works.
- Module 13's raise, used consistently inside a setter to reject genuinely invalid values.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Guarantees genuine validation on every single attribute write, exactly the balance fix in this topic's real-life example.
- Keeps the familiar, simple plain attribute syntax, requiring no change for existing code using the class.
- Can compute a genuinely derived, read-only value transparently, exactly like a plain attribute.

### 8.2 Limitations

- Adds genuine implementation complexity compared to a plain attribute, worth using deliberately where validation genuinely matters.
- A genuinely expensive computation inside a property getter can surprise a caller expecting instant, simple attribute access.

### 8.3 Alternatives to consider

For an attribute genuinely never needing validation or computation, a plain attribute, from Module 14, remains simpler and entirely sufficient without the added property machinery.

---

## 9. Best Practices

- Use @property specifically for an attribute genuinely needing validation on write, exactly this topic's balance example.
- Store the real value in a genuinely differently-named internal attribute, like self._balance.
- Keep a property getter genuinely fast, avoiding expensive computation a caller would not expect from simple attribute access.

---

## 10. Real Company Usage

User account and validation systems, exactly this topic's production example, rely on properties to guarantee genuinely invalid data can never be stored, even accidentally.

Financial software, exactly this topic's balance protection example, uses properties extensively to enforce genuinely critical business rules on every single attribute write.

Code review at professional companies commonly recommends converting a plain attribute to a property specifically once genuine validation becomes necessary.

---

## 11. Hands-on Project

Let us build a small program with a Temperature class, using a property to validate genuinely realistic values and compute a derived Fahrenheit reading.

```python
class Temperature:
    def __init__(self, celsius):
        self._celsius = celsius

    @property
    def celsius(self):
        return self._celsius

    @celsius.setter
    def celsius(self, value):
        if value < -273.15:
            raise ValueError("Temperature cannot be below absolute zero")
        self._celsius = value

    @property
    def fahrenheit(self):
        return (self._celsius * 9 / 5) + 32

temp = Temperature(25)
print(f"{temp.celsius}C is {temp.fahrenheit}F")

temp.celsius = 30
print(f"{temp.celsius}C is {temp.fahrenheit}F")

try:
    temp.celsius = -300
except ValueError as e:
    print(f"Rejected: {e}")
```

Run this program and see two genuinely distinct property patterns working together, celsius validating every write against a real physical limit, and fahrenheit as a genuinely read-only, computed value with no setter at all, exactly the flexible, safe attribute access this topic's property decorators establish.

---

## 12. Production Tips & Debugging

- Use @property specifically where genuine validation or computed derivation is actually needed.
- Keep the internal attribute name genuinely distinct, like self._celsius, avoiding a naming collision with the property itself.
- Test that both reading and writing through the property genuinely behave correctly, including rejecting invalid values.

> **Common mistake**
>
> Naming the internal attribute the exact same as the property itself, like self.celsius = celsius inside a celsius property's own setter, causing genuinely infinite recursion, since assigning self.celsius calls the setter again, which assigns self.celsius again, and so on until Python raises a RecursionError.

---

## 13. Summary

@property lets you add genuine validation directly to attribute access itself, exactly the balance protection fix in this topic's real-life example, without changing the familiar, plain attribute syntax at all.

- @property defines a genuine getter, @attribute.setter defines a matching, validated setter.
- The real value is stored in a genuinely differently-named internal attribute, keeping the property itself in full control.
- The final topic in this module covers __new__ versus __init__, a genuinely deeper look at exactly how object creation itself actually works.
