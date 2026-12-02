# __len__ and Container Methods

*Python › OOP - Special Methods*

Source: https://algorithmxlr8.io/languages/python/module-16-oop-special-methods/python-len-and-container-methods

You have called len() on lists, strings, and dictionaries constantly throughout this course, without genuinely thinking about how it actually works. This topic covers __len__, __getitem__, and __contains__, the special methods letting your own class support Python's built-in len(), square-bracket indexing, and the in operator, exactly like Module 8's lists do naturally.

This is exactly how you make a genuinely custom class feel like a natural, built-in Python collection, letting anyone use it with the exact same familiar syntax they already know from this entire course.

![len and container methods, your class behaves like a list, len indexing and in all just work](images/python-len-and-container-methods/1786104224742-724288785.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a ShoppingCart class had been exposing an internal .items list directly, requiring users to write cart.items.append(...) and len(cart.items), genuinely clunky compared to how a real list feels. Defining __len__ and __getitem__ let len(cart) and cart[0] work directly on the cart object itself, exactly like a genuine Module 8 list, hiding the internal implementation completely.

### 1.2 The business problem

> **The business problem**
>
> Forcing users of your class to reach into an internal attribute, like cart.items, just to use familiar operations like len() or indexing, is genuinely clunkier and less natural than letting the object itself support that syntax directly.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> __len__ and related container methods let your own class support len(), indexing, and in directly, exactly the ShoppingCart fix in this topic's real-life example, feeling genuinely natural to anyone already familiar with Module 8's lists.

---

## 2. Core Concepts

### 2.1 __len__ powers len()

Defining __len__(self) returning a genuine integer lets Python's built-in len() function work directly on your object, exactly len(cart) instead of len(cart.items).

### 2.2 __getitem__ powers indexing

Defining __getitem__(self, index) lets your object support square-bracket access, exactly cart[0], with index being whatever value was genuinely placed inside the brackets.

### 2.3 __contains__ powers in

Defining __contains__(self, item) lets Module 3's in operator work directly on your object, exactly item in cart, returning True or False based on your own genuine logic.

### 2.4 Together, these make a class genuinely feel built-in

Implementing all three, exactly this topic's ShoppingCart fix, makes your custom class support the exact same familiar syntax as Module 8's lists, feeling genuinely natural to any Python developer.

| Special Method | Enables |
|---|---|
| __len__ | len(your_object) |
| __getitem__ | your_object[index] |
| __contains__ | item in your_object |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, making a class behave like a container**
>
> Identify a class genuinely wrapping an internal collection, like a list.Define __len__ delegating to the internal collection's own length.Define __getitem__ delegating to the internal collection's own indexing.Define __contains__ delegating to the internal collection's own membership check.

![The len method powering the built-in len function, the getitem method powering square-bracket indexing](images/python-len-and-container-methods/1786104226776-798407037.png)

---

## 4. Architecture & System Design

### 4.1 Wrapping an internal collection cleanly

This pattern genuinely fits any class internally managing a collection of items, letting users interact with the wrapper class using Python's own familiar, built-in syntax, without ever needing to know or care about the internal implementation detail.

---

## 5. Examples

### 5.1 A simple example

A minimal class with only __len__, letting len() work directly on it.

### 5.2 A slightly bigger example

The ShoppingCart fix from this topic's real-life example, with all three container methods implemented.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Playlist class in a music application implements __len__, __getitem__, and __contains__, letting code check len(playlist), access playlist[0] for the first song, and check "Song Name" in playlist, all feeling exactly like working with a genuine Module 8 list, while the Playlist class itself might genuinely track additional data like play counts internally.

---

## 6. Code Implementation

Here is the ShoppingCart fix example from this topic, worked out fully in code.

```python
class ShoppingCart:
    def __init__(self):
        self.items = []

    def add(self, item):
        self.items.append(item)

    def __len__(self):
        return len(self.items)

    def __getitem__(self, index):
        return self.items[index]

    def __contains__(self, item):
        return item in self.items

cart = ShoppingCart()
cart.add("Laptop")
cart.add("Mouse")

print(f"Cart has {len(cart)} items")
print(f"First item: {cart[0]}")
print(f"Mouse in cart: {'Mouse' in cart}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, __len__, __getitem__, and __contains__ are core built-in Python special methods.
- Module 8's lists, whose exact behavior these container methods let your own class genuinely mimic.
- The collections.abc module, offering formal abstract base classes, from Module 15, for building fully-featured container types.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes a custom class feel genuinely natural and familiar, exactly this topic's ShoppingCart fix.
- Hides internal implementation details, letting users interact with the object using Python's own standard syntax.
- Enables Module 6's for loop to work directly, since a for loop genuinely relies on __getitem__ or a related mechanism.

### 8.2 Limitations

- Implementing container methods for a class that is not genuinely collection-like can feel forced and confusing.
- Genuinely full iteration support needs Module 19's iterator protocol for the most robust, complete implementation.

### 8.3 Alternatives to consider

For a class that is not genuinely a collection of items, implementing these container methods would be a genuinely confusing, forced fit, reserve them specifically for classes that authentically wrap or represent a collection.

---

## 9. Best Practices

- Implement __len__, __getitem__, and __contains__ together for a class genuinely wrapping a collection.
- Delegate to an internal list or similar structure rather than reimplementing indexing logic manually.
- Reserve these methods specifically for classes that authentically represent a genuine collection of items.

---

## 10. Real Company Usage

Music and media applications, exactly this topic's Playlist example, commonly implement container methods letting their custom classes feel exactly like genuine Python lists.

Data processing libraries frequently implement these methods on custom collection classes, letting users apply familiar, standard Python syntax directly.

Framework and library authors implement container methods deliberately to make their own custom types feel genuinely native and intuitive to any Python developer.

---

## 11. Hands-on Project

Let us build a small program with a Playlist class, implementing container methods to make it feel genuinely like a native Python list.

```python
class Playlist:
    def __init__(self, name):
        self.name = name
        self.songs = []

    def add_song(self, song):
        self.songs.append(song)

    def __len__(self):
        return len(self.songs)

    def __getitem__(self, index):
        return self.songs[index]

    def __contains__(self, song):
        return song in self.songs

playlist = Playlist("Road Trip Mix")
playlist.add_song("Song A")
playlist.add_song("Song B")
playlist.add_song("Song C")

print(f"{playlist.name} has {len(playlist)} songs")
print(f"First song: {playlist[0]}")
print(f"Last song: {playlist[-1]}")
print(f"'Song B' in playlist: {'Song B' in playlist}")

for i in range(len(playlist)):
    print(f"  {i + 1}. {playlist[i]}")
```

Run this program and see the Playlist object genuinely behaving exactly like a native Python list, len(), indexing including negative indices, from Module 8, and the in operator, from Module 3, all working directly on the playlist itself, exactly the natural, integrated feel this topic's container methods establish.

---

## 12. Production Tips & Debugging

- Implement __len__, __getitem__, and __contains__ together, rather than just one in isolation, for genuinely complete container behavior.
- Delegate to an internal list's own methods rather than reimplementing indexing logic manually.
- Test negative indexing and slicing, from Module 8, work correctly if __getitem__ delegates to a genuine list internally.

> **Common mistake**
>
> Implementing __len__ but forgetting __getitem__, then being confused why for song in playlist: still fails with a TypeError, since Python's for loop genuinely relies on __getitem__, or the more complete Module 19 iterator protocol, not on __len__ alone.

---

## 13. Summary

__len__ and related container methods let your own class support len(), indexing, and in directly, exactly the ShoppingCart fix in this topic's real-life example, feeling genuinely natural to anyone already familiar with Module 8's lists.

- __len__ powers len(), __getitem__ powers indexing, __contains__ powers Module 3's in operator.
- Together they let a custom class feel genuinely native and familiar, exactly like a built-in Python collection.
- The next topic covers operator overloading, letting your own class support +, -, and other genuine mathematical operators too.
