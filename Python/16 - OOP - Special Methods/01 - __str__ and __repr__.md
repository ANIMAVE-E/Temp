# __str__ and __repr__

*Python › OOP - Special Methods*

Source: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-str-and-repr

You have printed many objects throughout Module 14 and 15, always seeing something like , a genuinely unhelpful, cryptic default. This module covers special methods, Python's naming convention for methods that plug directly into built-in features, starting here with __str__ and __repr__, controlling exactly how an object genuinely displays.

This is exactly how real, professional classes produce genuinely readable, useful output when printed or inspected, rather than the confusing default Python otherwise falls back to.

![str and repr, control how print shows an object, instead of a genuinely unreadable default](images/python-str-and-repr/1786104097452-524298300.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer debugging their BankAccount class from Module 14 kept printing account objects to check their state, but seeing only  told them genuinely nothing useful at all. Adding def __str__(self): return f"BankAccount({self.owner_name}, Rs. {self.balance})" made print(account) instantly show exactly the genuinely useful information they actually needed to see.

### 1.2 The business problem

> **The business problem**
>
> Python's default way of displaying an object, exactly the cryptic memory address shown by default, is genuinely useless for actually understanding what that object represents or currently contains.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> __str__ and __repr__ let you control exactly how an object genuinely displays, exactly the BankAccount fix in this topic's real-life example, replacing Python's cryptic default with real, useful information.

---

## 2. Core Concepts

### 2.1 __str__, for a genuine human reader

__str__ defines what print(object) and str(object) genuinely show, meant to be friendly and readable, exactly this topic's BankAccount example.

### 2.2 __repr__, for a genuine developer

__repr__ defines what the object shows in the REPL, from Module 1, or inside a list when printed, meant to be genuinely precise and unambiguous, ideally showing exactly how to recreate the object.

### 2.3 __repr__ as the genuine fallback

If __str__ is genuinely not defined, Python falls back to __repr__ for print() too, meaning defining __repr__ alone still improves basic display somewhat.

### 2.4 Both return a genuine string

Both methods must genuinely return a string, exactly like any function's return value from Module 7, an f-string, from Module 4, is the typical, natural way to build it.

| Method | Genuine Audience | Goal |
|---|---|---|
| __str__ | A human reader | Friendly, readable |
| __repr__ | A developer debugging | Precise, unambiguous |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, adding __str__ and __repr__**
>
> Define def __str__(self): returning a genuinely friendly, readable description.Define def __repr__(self): returning a genuinely precise, developer-focused description.print(object) and str(object) automatically use __str__.The REPL and lists automatically use __repr__ when displaying the object.

![str for a genuine human reader, friendly and readable, repr for a genuine developer, precise and unambiguous](images/python-str-and-repr/1786104099917-933981539.png)

---

## 4. Architecture & System Design

### 4.1 Special methods as genuine Python integration points

__str__ and __repr__ are the very first of many special methods this module covers, each one genuinely plugging your own class into a specific built-in Python feature, print() in this case, rather than requiring users to call a custom, differently-named method.

---

## 5. Examples

### 5.1 A simple example

A minimal class with only __str__ defined, comparing printed output before and after.

### 5.2 A slightly bigger example

The BankAccount fix from this topic's real-life example, with both __str__ and __repr__ defined.

### 5.3 A real-world production example

> **Real-world production example**
>
> Every well-designed Python library class, exactly like the ones you have used throughout this course, defines __repr__ so that when you print a list of objects, from Module 8, while debugging, you genuinely see meaningful information about each one instead of a list of cryptic memory addresses.

---

## 6. Code Implementation

Here is the BankAccount fix example from this topic, worked out fully in code.

```python
class BankAccount:
    def __init__(self, owner_name, balance=0):
        self.owner_name = owner_name
        self.balance = balance

    def __str__(self):
        return f"{self.owner_name}'s account: Rs. {self.balance}"

    def __repr__(self):
        return f"BankAccount(owner_name={self.owner_name!r}, balance={self.balance})"

account = BankAccount("Priya", 5000)
print(account)
print(str(account))
print(repr(account))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, __str__ and __repr__ are core built-in Python special methods.
- Module 4's f-strings, the natural, typical way to build the returned string inside each method.
- __eq__ and __hash__, covered in the next topic, more special methods completing this module's coverage.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Replaces Python's cryptic default display with genuinely useful, readable information, exactly this topic's fix.
- Makes debugging with print() genuinely faster and clearer throughout any real project.
- __repr__ following convention lets a developer see genuinely exactly how to recreate the object.

### 8.2 Limitations

- Forgetting either method leaves you back with Python's genuinely unhelpful default output.
- A genuinely overly complex __str__ or __repr__ can itself become confusing rather than helpful.

### 8.3 Alternatives to consider

For a genuinely quick, throwaway script where display quality does not matter, skipping these methods entirely remains acceptable, define them deliberately for any class meant to be genuinely reused or debugged.

---

## 9. Best Practices

- Define __str__ for genuinely any class whose objects will be printed or shown to a real user.
- Define __repr__ for genuinely any class you will debug, following the convention of showing how to recreate it.
- Keep both methods focused and genuinely concise, avoiding an overly long, cluttered display.

---

## 10. Real Company Usage

Every well-maintained Python library or internal codebase, exactly this topic's production example, defines __repr__ on its important classes for genuinely faster, clearer debugging.

User-facing applications rely on __str__ to display genuinely friendly summaries of internal objects wherever they are shown directly to a real person.

Code review at professional companies commonly checks that a new class defines at minimum __repr__, considered genuine baseline good practice.

---

## 11. Hands-on Project

Let us build a small program with a Product class, using __str__ and __repr__ together to demonstrate genuinely useful, distinct output for each audience.

```python
class Product:
    def __init__(self, name, price, stock):
        self.name = name
        self.price = price
        self.stock = stock

    def __str__(self):
        return f"{self.name} - Rs. {self.price} ({self.stock} in stock)"

    def __repr__(self):
        return f"Product(name={self.name!r}, price={self.price}, stock={self.stock})"

products = [
    Product("Laptop", 55000, 12),
    Product("Mouse", 500, 150),
]

print("Friendly display for a user:")
for product in products:
    print(product)

print("\nDeveloper-focused display, exactly what a list shows:")
print(products)
```

Run this program and see genuinely two distinct displays, __str__'s friendly summary when printing each product directly, and __repr__'s precise, developer-focused format automatically used when the entire list is printed, exactly the two-audience distinction this topic's special methods establish.

---

## 12. Production Tips & Debugging

- Define both __str__ and __repr__ on any class meant to be genuinely reused or debugged.
- Use !r inside an f-string, exactly this topic's __repr__ example, to correctly show a string value with its own quotes.
- Print a list of objects while debugging to see __repr__'s output automatically, no need to loop manually.

> **Common mistake**
>
> Defining only __str__ and never __repr__, then being confused why printing a list of these objects, from Module 8, still shows the cryptic default memory address format, since a list genuinely uses each item's __repr__, not its __str__, when displaying its own contents.

---

## 13. Summary

__str__ and __repr__ let you control exactly how an object genuinely displays, exactly the BankAccount fix in this topic's real-life example, replacing Python's cryptic default with real, useful information.

- __str__ targets a genuine human reader, __repr__ targets a genuine developer debugging.
- __repr__ genuinely serves as the fallback for print() too if __str__ is not defined.
- The next topic covers __eq__ and __hash__, controlling how your own objects are genuinely compared for equality and used as dictionary keys.
