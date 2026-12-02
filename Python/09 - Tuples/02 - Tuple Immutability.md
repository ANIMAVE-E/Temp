# Tuple Immutability

*Python › Tuples*

Source: https://algorithmxlr8.io/languages/python/module-9-tuples/python-tuple-immutability

The previous topic introduced tuples and briefly showed that modifying one raises an error. This topic explores tuple immutability properly, exactly why this restriction is a genuine, deliberate feature, and one specific, powerful consequence it unlocks, a tuple can be used as a dictionary key, covered fully in Module 10, while a list genuinely cannot.

Understanding immutability deeply here also reinforces Module 2's original mutability concept, seeing it applied to a genuinely different, purpose-built type.

![Immutability, no item can genuinely be changed, a real, enforced guarantee](images/python-tuple-immutability/1786101067062-822302942.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A caching system needed to use a genuinely unique combination of two coordinates as a lookup key to quickly find previously calculated results. Using a tuple, (x, y), as the dictionary key worked perfectly, exactly because tuples are immutable and therefore genuinely hashable, while trying the exact same thing with a list would have raised an immediate TypeError, since a list can never safely serve as a dictionary key.

### 1.2 The business problem

> **The business problem**
>
> Some genuine use cases, like a dictionary key or an item in a set, require a value that can never change after creation, since Python needs to rely on that value staying genuinely constant to work correctly.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Tuple immutability is a genuine, deliberate feature enabling a tuple to serve as a dictionary key or set member, exactly the coordinate-based cache key in this topic's real-life example, something a mutable list can never safely do.

---

## 2. Core Concepts

### 2.1 No item can be changed, added, or removed

Once a tuple is created, you genuinely cannot change any of its items, add a new one, or remove an existing one, any attempt raises a TypeError immediately.

### 2.2 Hashability, the real, practical benefit

Because a tuple genuinely cannot change, Python can compute a reliable hash value for it, making it hashable, and therefore genuinely usable as a dictionary key or a set member, covered fully in Modules 10 and 11.

### 2.3 A tuple containing a mutable item is still risky

If a tuple genuinely contains a mutable item, like a list, that inner list can still be changed, the tuple itself just cannot be reassigned to hold a genuinely different item at that position.

### 2.4 Immutability as a genuine correctness guarantee

Passing a tuple into a function, covered in Module 7, guarantees the function genuinely cannot accidentally modify your original data, a real, meaningful safety property a list cannot offer.

| Type | Can Be a Dictionary Key |
|---|---|
| Tuple, this module | Yes, since it is genuinely immutable and hashable |
| List, Module 8 | No, mutable types cannot be hashed |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using tuple immutability correctly**
>
> Identify data that is genuinely fixed, and could benefit from being used as a dictionary key.Store it as a tuple rather than a list.Use it directly as a dictionary key, exactly this topic's coordinate cache example.Remember a tuple containing a mutable item still allows that inner item to change.

![A tuple, immutable, usable as a dictionary key, versus a list, mutable, which cannot be used as one](images/python-tuple-immutability/1786101069632-253249728.png)

---

## 4. Architecture & System Design

### 4.1 Immutability enabling reliable, safe caching

Caching systems, coordinate lookups, and any scenario needing a genuinely composite, multi-part key rely directly on tuple immutability, exactly this topic's real-life example, to work correctly and reliably.

---

## 5. Examples

### 5.1 A simple example

Attempting to modify a tuple directly and catching the resulting error.

### 5.2 A slightly bigger example

The coordinate-based cache key example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> A chess engine caching previously evaluated board positions uses a tuple representing the board's exact state as the dictionary key, relying entirely on tuple immutability and hashability to avoid recalculating an identical position it has genuinely already evaluated before.

---

## 6. Code Implementation

Here is the coordinate-based cache key example from this topic, worked out fully in code.

```python
cache = {}

def expensive_calculation(x, y):
    key = (x, y)
    if key in cache:
        print(f"Cache hit for {key}")
        return cache[key]

    print(f"Calculating for {key}...")
    result = x ** 2 + y ** 2
    cache[key] = result
    return result

print(expensive_calculation(3, 4))
print(expensive_calculation(3, 4))
print(expensive_calculation(5, 12))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, tuple immutability and hashability are core built-in Python behaviors.
- Dictionaries, covered fully in Module 10, the most common place tuples are used as keys.
- functools.lru_cache, a built-in decorator relying on exactly this same tuple-as-key caching technique internally.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Enables genuinely reliable use as a dictionary key or set member, exactly this topic's caching example.
- Guarantees a function cannot accidentally modify data passed into it as a tuple.
- Communicates clear intent that a collection is genuinely meant to stay fixed.

### 8.2 Limitations

- A tuple containing a mutable item, like a list, is still not genuinely fully safe or hashable, a real, subtle caveat.
- Completely unsuited to any data that genuinely needs to grow, shrink, or change after creation.

### 8.3 Alternatives to consider

For a genuinely mutable collection that never needs to serve as a dictionary key, a list, from Module 8, remains the simpler, more appropriate choice.

---

## 9. Best Practices

- Use a tuple specifically when you need a genuinely composite dictionary key, exactly this topic's coordinate example.
- Avoid putting a mutable item, like a list, inside a tuple you intend to use as a dictionary key.
- Rely on tuple immutability deliberately when passing data into a function you want genuinely protected from modification.

---

## 10. Real Company Usage

Caching systems across countless real applications, exactly this topic's chess engine example, rely directly on tuple immutability for reliable, composite cache keys.

Geographic and mapping applications commonly use coordinate tuples as dictionary keys for fast location-based lookups.

Scientific computing and simulation tools frequently cache expensive calculation results keyed by a tuple of their exact input parameters, avoiding genuinely redundant recalculation.

---

## 11. Hands-on Project

Let us build a small program using tuples as dictionary keys to track visits to specific grid locations on a game map.

```python
visited_locations = {}

def visit(x, y):
    location = (x, y)
    if location in visited_locations:
        visited_locations[location] += 1
    else:
        visited_locations[location] = 1
    print(f"Visited {location}, total visits: {visited_locations[location]}")

visit(0, 0)
visit(1, 2)
visit(0, 0)
visit(1, 2)
visit(1, 2)

print("\nAll visited locations:")
for location, count in visited_locations.items():
    print(f"{location}: {count} visit(s)")
```

This program previews Module 10's dictionary methods, but you can already see tuple immutability doing exactly its core job, letting each (x, y) location serve reliably as a genuine dictionary key, tracking visit counts correctly, exactly the kind of composite key this topic's immutability makes possible.

---

## 12. Production Tips & Debugging

- Use a tuple whenever you genuinely need a multi-part, composite dictionary key.
- Avoid nesting a mutable list inside a tuple you plan to use as a key, it defeats the actual safety guarantee.
- Remember passing a tuple into a function genuinely protects your original data from accidental modification.

> **Common mistake**
>
> Trying to use a list, instead of a tuple, as a dictionary key, like cache[[x, y]] = result, which raises a TypeError immediately, since Python cannot compute a reliable hash for a genuinely mutable object.

---

## 13. Summary

Tuple immutability is a genuine, deliberate feature enabling a tuple to serve as a dictionary key or set member, exactly the coordinate-based cache key in this topic's real-life example, something a mutable list can never safely do.

- No item can be changed, added, or removed after a tuple is created.
- This immutability makes a tuple hashable, genuinely usable as a dictionary key, unlike a list.
- The next topic covers tuple unpacking, a genuinely convenient way to assign each item in a tuple to its own separate variable in one line.
