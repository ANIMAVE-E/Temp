# Duck Typing

*Python › OOP - Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/python/module-15-oop-inheritance-and-polymorphism/python-duck-typing

Every topic in this module so far has used formal inheritance, a class genuinely declaring itself a child of another. Duck typing covers a genuinely different, distinctly Python approach, if an object genuinely has the method or behavior you need, Python simply uses it, with absolutely no formal inheritance relationship required at all.

The name comes from an old saying, if it walks like a duck and quacks like a duck, treat it like a duck, and this topic shows exactly how that idea plays out in real, genuinely flexible Python code.

![Duck Typing, if it behaves right it genuinely works, no inheritance relationship required](images/python-duck-typing/1786103951182-184854957.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer wrote a function to process anything with a .make_sound() method, genuinely working correctly on a Dog object, a Duck object, and even a Robot object, three completely unrelated classes with genuinely no shared parent class at all. Since every single one genuinely had a .make_sound() method, Python happily called it on each, with no inheritance relationship required whatsoever, exactly the flexible power duck typing genuinely provides.

### 1.2 The business problem

> **The business problem**
>
> Formal inheritance, from earlier in this module, sometimes feels like genuinely unnecessary ceremony when all you actually need is confirmation that an object has a specific method available, not a full, real "is-a" relationship.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Duck typing lets your code work with any object genuinely having the right method or behavior, exactly the make_sound() example in this topic's real-life example, without requiring a formal inheritance relationship at all.

---

## 2. Core Concepts

### 2.1 Behavior matters more than genuine type

Python genuinely does not check an object's exact type or inheritance chain before calling a method on it, it simply tries calling it, and if the object genuinely has that method, it works.

### 2.2 No shared parent class required

Exactly this topic's real-life example, Dog, Duck, and Robot can each define their own .make_sound() completely independently, with genuinely no common parent class connecting them at all.

### 2.3 A genuinely common Python idiom

"It is easier to ask forgiveness than permission," a well-known Python idiom, reflects duck typing directly, try calling the method and handle a genuine AttributeError, from Module 13, if it turns out not to actually exist.

### 2.4 Duck typing versus inheritance

Use inheritance, from earlier in this module, for a genuine, formal "is-a" relationship with shared data and behavior, use duck typing when you only genuinely care that an object can do one specific thing.

| Approach | Requirement |
|---|---|
| Inheritance, earlier in this module | A genuine, formal parent-child relationship |
| Duck typing, this topic | Genuinely just having the right method available |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing duck-typed code**
>
> Write a function expecting genuinely any object with a specific method, like .make_sound().Call that method directly, with no type checking beforehand.Pass in objects of genuinely any class, related or not, as long as they have that method.Optionally catch AttributeError, from Module 13, if an object might genuinely lack it.

![Inheritance requiring a genuine formal is-a relationship, versus duck typing needing just the right method genuinely present](images/python-duck-typing/1786103953266-660905618.png)

---

## 4. Architecture & System Design

### 4.1 Duck typing as genuinely flexible, Pythonic design

Duck typing is exactly why Python feels so genuinely flexible compared to some other languages, code can work with any object providing the right behavior, without needing a rigid, formal class hierarchy connecting everything together.

---

## 5. Examples

### 5.1 A simple example

A function calling .speak() on two genuinely unrelated objects, both happening to have that method.

### 5.2 A slightly bigger example

The Dog, Duck, and Robot make_sound() example from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> Python's own built-in for loop, from Module 6, works through duck typing, it does not genuinely check whether something is officially "iterable" through inheritance, it simply tries calling the right underlying method, letting genuinely any object supporting that behavior be looped over correctly.

---

## 6. Code Implementation

Here is the Dog, Duck, and Robot example from this topic, worked out fully in code.

```python
class Dog:
    def make_sound(self):
        return "Woof!"

class Duck:
    def make_sound(self):
        return "Quack!"

class Robot:
    def make_sound(self):
        return "Beep boop!"

def process_sound(thing):
    print(thing.make_sound())

for creature in [Dog(), Duck(), Robot()]:
    process_sound(creature)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, duck typing is a genuine, natural consequence of how Python itself works.
- Module 13's try and except, often paired with duck typing to handle an object genuinely lacking an expected method.
- Abstract base classes, covered in the next topic, offering a more formal, enforced alternative when genuinely needed.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely flexible, working with any object providing the right behavior, exactly this topic's make_sound() example.
- Avoids unnecessary, forced inheritance relationships between genuinely unrelated classes.
- Reflects Python's own genuinely idiomatic, widely embraced design philosophy.

### 8.2 Limitations

- No genuine, upfront guarantee an object has the expected method, an error only surfaces when it is actually called.
- Can make a codebase's genuine expected interfaces less explicit than formal inheritance, from earlier in this module.

### 8.3 Alternatives to consider

For genuinely needing an enforced guarantee that a class implements specific methods, abstract base classes, the next topic, provide that formal contract duck typing alone does not.

---

## 9. Best Practices

- Use duck typing when you genuinely only care about specific behavior, not a formal type relationship.
- Handle a genuinely missing method gracefully with try and except, from Module 13, when appropriate.
- Reach for abstract base classes, the next topic, when you genuinely need an enforced, formal contract instead.

---

## 10. Real Company Usage

Python's own core language features, exactly this topic's for loop example, rely on duck typing throughout their design.

Plugin and extension systems across many real applications use duck typing to accept genuinely any object providing the right expected methods, regardless of its actual class.

Testing frameworks commonly use duck typing to accept genuinely any "mock" object that behaves correctly, without requiring it to formally inherit from a specific base class.

---

## 11. Hands-on Project

Let us build a small program processing genuinely different payment methods, using duck typing to handle them uniformly despite having no shared parent class.

```python
class CreditCard:
    def pay(self, amount):
        print(f"Charged Rs. {amount} to credit card")

class UPI:
    def pay(self, amount):
        print(f"Paid Rs. {amount} via UPI")

class Cash:
    def pay(self, amount):
        print(f"Received Rs. {amount} in cash")

def process_payment(payment_method, amount):
    payment_method.pay(amount)

payment_methods = [CreditCard(), UPI(), Cash()]

for method in payment_methods:
    process_payment(method, 500)
```

Run this program and see process_payment() working correctly with three genuinely unrelated classes, none sharing any parent, exactly the flexible, behavior-focused design duck typing enables, letting real, everyday code stay genuinely simple without forcing an artificial, unnecessary inheritance hierarchy.

---

## 12. Production Tips & Debugging

- Rely on duck typing when only genuine behavior matters, not a formal, real type relationship.
- Wrap a call in try and except, from Module 13, when an object might genuinely lack the expected method.
- Document expected behavior clearly in a docstring, from Module 7, since duck typing offers no formal, enforced contract.

> **Common mistake**
>
> Assuming every object passed into a duck-typed function genuinely has the expected method, then getting a confusing AttributeError deep inside the function when an object that genuinely lacks it is passed in, with no upfront check having caught the mismatch earlier.

---

## 13. Summary

Duck typing lets your code work with any object genuinely having the right method or behavior, exactly the make_sound() example in this topic's real-life example, without requiring a formal inheritance relationship at all.

- Python checks for genuine behavior, not formal type or inheritance, before calling a method.
- It reflects Python's own idiomatic design philosophy, genuinely flexible compared to rigid, inheritance-only systems.
- The final topic in this module covers abstract base classes, offering a more formal, enforced contract when duck typing's flexibility alone is not genuinely enough.
