# Named Tuples

*Python › Tuples*

Source: https://algorithmxlr8.io/languages/python/module-9-tuples/python-named-tuples

The previous topic showed how unpacking gives a tuple's items temporary, local names. Named tuples take this further, genuinely attaching permanent field names directly to the tuple itself, so you can write point.x instead of a positional index, readable from wherever the tuple is used, not just right after unpacking it.

This is a genuinely elegant middle ground between a plain tuple's lightweight immutability and a full class's named fields, covered later in this course, without needing the more involved syntax a class requires.

![A Named Tuple, a tuple with named fields, accessed by name, not just position](images/python-named-tuples/1786101235017-787742945.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer working with plain coordinate tuples, exactly this module's earlier examples, kept writing positional access throughout a genuinely large codebase, and new team members constantly had to remember which position meant latitude and which meant longitude. Switching to a named tuple, Point = namedtuple("Point", ["latitude", "longitude"]), let everyone write point.latitude and point.longitude directly, immediately clear no matter where in the code it was read.

### 1.2 The business problem

> **The business problem**
>
> A plain tuple's positional access genuinely requires remembering what each position means, and that knowledge is easy to lose or misremember once the tuple is used in many different places.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A named tuple attaches permanent, readable field names directly to a tuple, exactly the latitude and longitude fix in this topic's real-life example, making it self-documenting everywhere it is genuinely used.

---

## 2. Core Concepts

### 2.1 Creating a named tuple type

collections.namedtuple("TypeName", ["field1", "field2"]) creates a genuinely new tuple type with named fields, which you then use exactly like a regular class to create instances.

### 2.2 Accessing fields by name

Once created, an instance genuinely supports both point.latitude, exactly like an attribute, and its original positional access, since it is still fundamentally a real tuple underneath.

### 2.3 Still genuinely immutable

A named tuple remains exactly as immutable as a plain tuple, from earlier in this module, you genuinely cannot change point.latitude after creation, the same protection carries over completely.

### 2.4 Named tuples versus a plain class

A named tuple is genuinely lighter weight than a full class, covered later in this course, ideal for a simple, fixed, immutable group of related values that does not need methods or genuinely complex behavior.

| Access Style | Example |
|---|---|
| Plain tuple, previous topics | Access by numeric position |
| Named tuple, this topic | point.latitude, or still by position |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, creating and using a named tuple**
>
> Import namedtuple from the collections module.Define a new named tuple type with a name and a list of field names.Create instances exactly like calling a function, Point(19.0760, 72.8777).Access fields by name, point.latitude, immediately clear wherever it is read.

![A plain tuple accessed by unclear position, versus a named tuple accessed by an immediately clear field name](images/python-named-tuples/1786101238780-724938369.png)

---

## 4. Architecture & System Design

### 4.1 Named tuples as lightweight, immutable records

A named tuple fits naturally for a genuinely simple, fixed record, a point, a color, a date, anywhere a plain tuple's positional access would otherwise hurt readability throughout a real codebase.

---

## 5. Examples

### 5.1 A simple example

Creating a simple Point named tuple and accessing its fields by name.

### 5.2 A slightly bigger example

The latitude and longitude fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> Python's own built-in tools, like the result of os.stat() or a database query row from many libraries, commonly return a named tuple specifically so the returned values are genuinely readable by name, like result.st_size, rather than forcing every caller to remember positional indices.

---

## 6. Code Implementation

Here is the latitude and longitude fix from this topic, worked out fully in code.

```python
from collections import namedtuple

Point = namedtuple("Point", ["latitude", "longitude"])

mumbai = Point(19.0760, 72.8777)

print(f"Latitude: {mumbai.latitude}")
print(f"Longitude: {mumbai.longitude}")
print(f"Still works like a tuple: {mumbai[0]}, {mumbai[1]}")

print(type(mumbai))
print(mumbai)
```

---

## 7. Libraries & Ecosystem

- collections.namedtuple, the standard library function for creating a named tuple type.
- typing.NamedTuple, a more modern, class-based alternative syntax with optional type hints.
- dataclasses, covered later in this course, a genuinely more powerful, mutable alternative when named tuples are not quite enough.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely self-documenting, exactly the latitude and longitude fix in this topic's real-life example.
- Retains a plain tuple's full immutability and lightweight performance.
- Still supports positional access for genuine backward compatibility where needed.

### 8.2 Limitations

- Genuinely immutable, unsuited to any record that needs to change after creation.
- Less powerful than a full class, covered later in this course, if you genuinely need methods or more complex behavior.

### 8.3 Alternatives to consider

For a genuinely mutable record, or one needing real methods and more complex behavior, a full class, covered later in this course, or a dataclass, is the more appropriate, capable choice over a named tuple.

---

## 9. Best Practices

- Use a named tuple for a genuinely simple, fixed, immutable record needing readable field access.
- Prefer field-name access, point.latitude, over positional indexing wherever genuinely possible for clarity.
- Reach for a full class or dataclass, covered later in this course, once you need mutability or real methods.

---

## 10. Real Company Usage

Python's own standard library, exactly this topic's production example, uses named tuples extensively for returning genuinely readable, multi-field results from built-in functions.

Data processing and geographic applications commonly use named tuples for coordinates, colors, and similar genuinely fixed, simple records.

Teams migrating from plain, positionally-accessed tuples to named tuples commonly cite genuine, measurable improvements in code readability and reduced confusion for new developers.

---

## 11. Hands-on Project

Let us build a small program managing product records using named tuples, demonstrating genuinely readable field access throughout.

```python
from collections import namedtuple

Product = namedtuple("Product", ["name", "price", "stock"])

inventory = [
    Product("Laptop", 55000, 12),
    Product("Mouse", 500, 150),
    Product("Keyboard", 1200, 80),
]

print("Inventory Report")
print("-" * 40)
for item in inventory:
    total_value = item.price * item.stock
    print(f"{item.name}: {item.stock} units @ Rs. {item.price} = Rs. {total_value}")

low_stock = [item for item in inventory if item.stock < 100]
print(f"\nLow stock items: {[item.name for item in low_stock]}")
```

Run this program and notice how every single field, item.name, item.price, item.stock, reads clearly wherever it appears, exactly the self-documenting benefit this topic's named tuple pattern provides, genuinely more readable than the equivalent plain tuples with positional access would have been.

---

## 12. Production Tips & Debugging

- Use namedtuple whenever a plain tuple's positional access would genuinely hurt readability.
- Remember named tuples remain fully immutable, use a dataclass or class instead if mutability is genuinely needed.
- Take advantage of both name-based and position-based access, whichever genuinely reads more clearly in context.

> **Common mistake**
>
> Trying to modify a named tuple's field directly, like mumbai.latitude = 20.0, which raises an AttributeError, since a named tuple is still genuinely, fully immutable underneath its readable field names, exactly the same restriction plain tuples have from earlier in this module.

---

## 13. Summary

A named tuple attaches permanent, readable field names directly to a tuple, exactly the latitude and longitude fix in this topic's real-life example, making it self-documenting everywhere it is genuinely used.

- collections.namedtuple creates a new tuple type with named fields, accessed with dot notation.
- It remains fully immutable, retaining every safety guarantee a plain tuple already provides.
- The final topic in this module compares tuples and lists directly, helping you confidently choose the right one for a given situation.
