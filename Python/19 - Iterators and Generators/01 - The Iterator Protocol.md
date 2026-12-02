# The Iterator Protocol

*Python › Iterators and Generators*

Source: https://algorithmxlr8.io/languages/python/module-19-iterators-and-generators/python-the-iterator-protocol

Module 18's for line in file: quietly pulled one real line at a time from disk without ever loading the whole file, and every single for loop since Module 6, over a Module 8 list, a Module 10 dictionary, a Module 18 file, has genuinely relied on the exact same real mechanism underneath. A Coimbatore bus conductor genuinely checks tickets one passenger at a time, never all at once, and genuinely knows to stop the instant the very last passenger has been checked. That is genuinely the iterator protocol, iter() and next(), the real machinery every for loop in this entire course has secretly been using all along.

This topic looks directly underneath for, at exactly how iter() and next() genuinely make looping work, the real foundation the rest of Module 19 builds on.

![iter and next, the real mechanism behind every for loop, StopIteration signals genuinely no more items](images/python-the-iterator-protocol/1786105645417-982877806.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore bus conductor genuinely checks one ticket at a time, moving to the next passenger only after finishing the current one, and genuinely knows to stop the instant no passenger remains. for line in file:, from Module 18, genuinely works the same way, next(file) fetches one real line, and Python genuinely knows to stop the moment StopIteration is raised, exactly the conductor reaching the last passenger.

### 1.2 The business problem

> **The business problem**
>
> Every for loop since Module 6 genuinely needed some real, consistent way to fetch one item at a time and know exactly when to stop, without that logic being rewritten separately for lists, dictionaries, and files each time.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> The iterator protocol genuinely gives every for loop one single, consistent real mechanism, iter() and next(), exactly the bus conductor's one-at-a-time ticket checking, working identically across lists, files, and any genuinely custom object too.

---

## 2. Core Concepts

### 2.1 iter(object), genuinely getting an iterator

iter([1, 2, 3]) genuinely returns an iterator object, a real, separate thing from the list itself, remembering exactly where it currently is in the sequence.

### 2.2 next(iterator), genuinely fetching one item

next(it) genuinely returns the current item and moves the iterator forward by one, exactly the conductor checking one ticket and moving to the next passenger.

### 2.3 StopIteration, genuinely no more items

Calling next() once genuinely nothing remains raises StopIteration, a real, built-in exception, Module 13's try/except could genuinely catch it, though for handles this automatically.

### 2.4 __iter__ and __next__, genuinely the real methods underneath

iter(obj) genuinely calls obj.__iter__(), next(it) genuinely calls it.__next__(), exactly Module 16's special methods pattern, a for loop is genuinely just these two calls happening automatically.

| Call | What It Genuinely Does |
|---|---|
| iter(iterable) | Returns a real iterator, calling __iter__() |
| next(iterator) | Returns the next item, calling __next__() |
| StopIteration | Raised genuinely once no items remain |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what for genuinely does underneath**
>
> for item in [10, 20, 30]: genuinely calls iter() on the list first.Python genuinely calls next() on that iterator repeatedly.Each call genuinely returns the next item, 10, then 20, then 30.The next call after 30 genuinely raises StopIteration, and for exits the loop cleanly.

![for line in file, Python genuinely calls iter then next repeatedly, StopIteration genuinely ends the loop cleanly](images/python-the-iterator-protocol/1786105650975-10507782.png)

---

## 4. Architecture & System Design

### 4.1 One protocol, genuinely every kind of sequence

The exact same iter() and next() protocol genuinely works identically across a Module 8 list, a Module 10 dictionary, a Module 18 file, and, as the next topic covers, a genuinely custom generator too, one real mechanism, many real sources.

---

## 5. Examples

### 5.1 A simple example

Manually calling iter() and next() on a small list, watching StopIteration happen directly.

### 5.2 A slightly bigger example

A genuinely custom class implementing __iter__ and __next__, making it usable directly in a for loop.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Coimbatore bus company's TicketChecker class genuinely implements __iter__ and __next__, letting for passenger in checker: work directly on a real, custom object, exactly this topic's core mechanism applied to the conductor's own real-life example.

---

## 6. Code Implementation

Here is the bus conductor's TicketChecker from this topic's production example, worked out fully in code.

```python
class TicketChecker:
    def __init__(self, passengers):
        self.passengers = passengers
        self.index = 0

    def __iter__(self):
        return self

    def __next__(self):
        if self.index >= len(self.passengers):
            raise StopIteration
        passenger = self.passengers[self.index]
        self.index += 1
        return passenger

checker = TicketChecker(["Arjun", "Divya", "Kiran"])

for passenger in checker:
    print(f"Checking ticket: {passenger}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, iter(), next(), and StopIteration are all core built-in Python tools.
- Module 19's next topic, generator functions and yield, genuinely builds __iter__ and __next__ automatically, without writing them by hand.
- Module 16's special methods, __eq__, __len__, and now __iter__/__next__ all follow the exact same real dunder-method pattern.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives every for loop, since Module 6, one genuinely single, consistent real mechanism to rely on.
- Lets a genuinely custom class, exactly this topic's TicketChecker, work directly with for, no special casing needed.
- Explains exactly why Module 18's for line in file: never needed to load an entire file into memory at once.

### 8.2 Limitations

- Implementing __iter__ and __next__ by hand, exactly this topic's TicketChecker, genuinely takes more code than the next topic's yield-based shortcut.
- Forgetting to genuinely raise StopIteration in a custom __next__ causes an infinite loop that never actually ends.

### 8.3 Alternatives to consider

For a genuinely simple case, the next topic's generator functions build this exact same protocol automatically, with far less real code to write by hand.

---

## 9. Best Practices

- Always genuinely raise StopIteration once a custom __next__ has nothing left to return.
- Prefer a generator function, the next topic, over hand-writing __iter__ and __next__ unless a genuinely real reason exists not to.
- Test a genuinely custom iterator directly with next() a few times before relying on it inside a real for loop.

---

## 10. Real Company Usage

Every genuinely real Python library exposing something loopable, exactly a database query result or an API response stream, implements this exact same iterator protocol underneath.

Understanding iter() and next() directly is a genuinely common real interview topic, testing whether a candidate truly understands how a for loop actually works, not merely how to write one.

---

## 11. Hands-on Project

Let us build a small custom Countdown iterator, counting genuinely down from a starting number to zero.

```python
class Countdown:
    def __init__(self, start):
        self.current = start

    def __iter__(self):
        return self

    def __next__(self):
        if self.current < 0:
            raise StopIteration
        value = self.current
        self.current -= 1
        return value

for number in Countdown(5):
    print(number)

print("Liftoff!")
```

Run this program and see for genuinely rely entirely on the Countdown class's own __iter__ and __next__ methods, exactly this topic's TicketChecker pattern, proving the iterator protocol works identically for any genuinely custom object.

---

## 12. Production Tips & Debugging

- A "TypeError: object is not iterable" genuinely means a class is missing __iter__ entirely.
- An infinite loop over a genuinely custom object almost always means __next__ never actually raises StopIteration.
- Test with next(iter(my_object)) directly in the interpreter from Module 1 to genuinely debug a custom iterator step by step.

> **Common mistake**
>
> Genuinely returning a new, fresh index-starting iterator every time __iter__ is called instead of self, causing a second for loop over the exact same object to silently behave unexpectedly if state was genuinely meant to persist.

---

## 13. Summary

iter() and next() are genuinely the real mechanism every for loop, since Module 6, has secretly relied on, exactly the Coimbatore bus conductor checking one ticket at a time and knowing exactly when to stop.

- __iter__ genuinely returns an iterator, __next__ genuinely returns the next item or raises StopIteration.
- Any genuinely custom class implementing both becomes directly usable in a real for loop, exactly this topic's Countdown.
- The next topic, generator functions and yield, covers a genuinely far shorter way to get this exact same real behavior.
