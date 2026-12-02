# __eq__ and __hash__

*Python › OOP - Special Methods*

Source: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-eq-and-hash

Module 3's identity operators topic showed that == on two separate objects checks identity by default, genuinely the same object in memory, not equal content. This topic covers __eq__ and __hash__, letting your own class define exactly what genuine equality means for its objects, beyond Python's default.

This is exactly what lets two genuinely separate BankAccount objects, both representing the same real account, correctly compare as equal, something Python's default identity-based comparison could never achieve on its own.

![eq and hash, define what genuine equality means, beyond Module 3 default identity check](images/python-eq-and-hash/1786104161470-541398979.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer comparing two Product objects, both genuinely representing the exact same product loaded separately from a database, found product1 == product2 returned False, exactly Module 3's identity-based default, even though both had genuinely identical name and price. Defining __eq__ to compare self.name and self.price directly made product1 == product2 correctly return True whenever the actual, meaningful data genuinely matched.

### 1.2 The business problem

> **The business problem**
>
> Python's default == comparison, exactly Module 3's identity check, considers two genuinely separate objects unequal even if they represent the exact same real-world data, which is often not what your actual program logic genuinely needs.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> __eq__ lets you define genuine equality based on an object's actual data, exactly the Product comparison fix in this topic's real-life example, rather than Module 3's default identity-only comparison.

---

## 2. Core Concepts

### 2.1 __eq__ defines ==

__eq__(self, other) is called whenever you write object1 == object2, letting you return True or False based on whatever genuinely counts as equal for your class, exactly this topic's name-and-price comparison.

### 2.2 __hash__ for genuine dictionary and set compatibility

Exactly Module 9 and 11's hashability requirement, defining __eq__ without also defining __hash__ genuinely makes your objects unhashable, breaking their use as dictionary keys or set members, __hash__ must genuinely be defined too if needed.

### 2.3 Equal objects must genuinely have equal hashes

A real, strict rule, if two objects are genuinely equal via __eq__, they must genuinely produce the exact same __hash__ value, or dictionaries and sets, from Modules 10 and 11, will behave incorrectly.

### 2.4 A simple __hash__ implementation

return hash((self.name, self.price)), using a genuine tuple, from Module 9, of the same fields __eq__ compares, is a genuinely common, safe, correct pattern for __hash__.

| Method | Controls |
|---|---|
| __eq__ | What == genuinely means for your class |
| __hash__ | Whether objects work correctly as dictionary keys or set members |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, implementing genuine equality**
>
> Identify exactly which fields genuinely determine equality for your class.Define __eq__(self, other), comparing those genuine fields.Define __hash__ using the exact same fields, wrapped in a tuple from Module 9.Test that equal objects genuinely compare as == True and hash identically.

![Default equality checking only the same object in memory, custom eq checking genuinely equal meaningful data](images/python-eq-and-hash/1786104163777-749165304.png)

---

## 4. Architecture & System Design

### 4.1 Genuine equality as a deliberate design decision

Deciding exactly what "equal" genuinely means for your class, matching by ID, by every field, or by some specific subset, is a real, deliberate design choice with genuine consequences for how your objects behave in comparisons, dictionaries, and sets.

---

## 5. Examples

### 5.1 A simple example

Two objects comparing as unequal by default, then equal after defining __eq__.

### 5.2 A slightly bigger example

The Product comparison fix from this topic's real-life example, with both __eq__ and __hash__ defined correctly.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Point class representing a 2D coordinate defines __eq__ comparing x and y, and __hash__ matching, letting genuinely duplicate points be correctly removed using a set, from Module 11, or used reliably as dictionary keys, from Module 10, exactly this topic's pattern applied to real, everyday geometric data.

---

## 6. Code Implementation

Here is the Product comparison fix example from this topic, worked out fully in code.

```python
class Product:
    def __init__(self, name, price):
        self.name = name
        self.price = price

    def __eq__(self, other):
        if not isinstance(other, Product):
            return False
        return self.name == other.name and self.price == other.price

    def __hash__(self):
        return hash((self.name, self.price))

product1 = Product("Laptop", 55000)
product2 = Product("Laptop", 55000)

print("Default identity would say False, custom eq says:", product1 == product2)
print("Hashes match:", hash(product1) == hash(product2))

unique_products = {product1, product2}
print("Set correctly deduplicates:", len(unique_products))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, __eq__ and __hash__ are core built-in Python special methods.
- Module 3's identity operators, whose default behavior this topic's __eq__ genuinely overrides.
- Modules 10 and 11's dictionaries and sets, which genuinely rely on correct __eq__ and __hash__ together.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets == genuinely reflect meaningful, real-world equality, exactly this topic's Product example.
- Enables genuinely correct deduplication using a set, from Module 11, based on actual data.
- Makes objects genuinely usable as dictionary keys, from Module 10, based on their real content.

### 8.2 Limitations

- Forgetting __hash__ after defining __eq__ genuinely breaks set and dictionary usage entirely, a real, common mistake.
- Choosing the wrong fields for equality can produce genuinely surprising, unintended matches or mismatches.

### 8.3 Alternatives to consider

For a genuinely simple class where Python's default identity-based equality is actually correct and sufficient, skipping __eq__ and __hash__ entirely remains the simpler, appropriate choice.

---

## 9. Best Practices

- Always define __hash__ alongside __eq__, using the exact same fields, to avoid genuinely breaking set and dictionary usage.
- Check isinstance(other, YourClass) first inside __eq__, avoiding a genuine error comparing against an unrelated type.
- Choose equality fields deliberately, matching what genuinely represents "the same thing" for your specific class.

---

## 10. Real Company Usage

Geometric and spatial applications, exactly this topic's Point example, define __eq__ and __hash__ to correctly deduplicate and compare coordinate data.

E-commerce systems commonly define __eq__ on product or order classes to correctly identify genuinely duplicate records loaded from different, separate sources.

Code review at professional companies commonly checks that __hash__ is genuinely defined correctly alongside any custom __eq__, avoiding this topic's common mistake.

---

## 11. Hands-on Project

Let us build a small program deduplicating customer records, using __eq__ and __hash__ together to correctly identify genuinely matching customers.

```python
class Customer:
    def __init__(self, name, email):
        self.name = name
        self.email = email

    def __eq__(self, other):
        if not isinstance(other, Customer):
            return False
        return self.email == other.email

    def __hash__(self):
        return hash(self.email)

    def __repr__(self):
        return f"Customer({self.name!r}, {self.email!r})"

customer_records = [
    Customer("Priya Sharma", "priya@example.com"),
    Customer("P. Sharma", "priya@example.com"),
    Customer("Rohan Kumar", "rohan@example.com"),
]

unique_customers = set(customer_records)
print(f"Original records: {len(customer_records)}")
print(f"Unique customers: {len(unique_customers)}")
print(unique_customers)
```

Run this program and see two genuinely differently-named records, but sharing the exact same email address, correctly deduplicated down to one single Customer, exactly the real, meaningful equality this topic's __eq__ and __hash__ together establish, something Python's default identity comparison alone could never have achieved.

---

## 12. Production Tips & Debugging

- Always pair __eq__ with a matching __hash__, using the exact same fields for both.
- Check isinstance() first inside __eq__, avoiding a confusing error when comparing against a genuinely unrelated type.
- Test that equal objects genuinely deduplicate correctly in a set, from Module 11, confirming both methods work together.

> **Common mistake**
>
> Defining __eq__ but genuinely forgetting __hash__ entirely, which silently makes the class unhashable, causing a confusing TypeError the moment an object of that class is used in a set or as a dictionary key, since Python removes the default __hash__ automatically once __eq__ is overridden.

---

## 13. Summary

__eq__ lets you define genuine equality based on an object's actual data, exactly the Product comparison fix in this topic's real-life example, rather than Module 3's default identity-only comparison.

- __eq__ controls what == genuinely means, __hash__ must genuinely match for dictionary and set compatibility.
- Equal objects must genuinely produce equal hashes, a real, strict requirement.
- The next topic covers __len__ and other container methods, letting your own class support Python's built-in len() and indexing syntax naturally.
