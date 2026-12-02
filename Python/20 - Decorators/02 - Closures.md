# Closures

*Python › Decorators*

Source: https://algorithmxlr8.io/languages/python/module-20-decorators/python-closures

The previous topic showed a function returning another function, but does that returned function genuinely forget everything about where it came from? A Coimbatore textile shop owner genuinely gives a trusted employee a discount authorization card, "10 percent off, always", the employee genuinely carries that real number with them all day, applying it to every sale, long after the owner who set it walked away. A closure is genuinely this exact same idea, an inner function that remembers a real variable from its outer function's scope, even after that outer function has already finished running.

This topic covers closures directly, the genuine mechanism letting a returned function carry real, remembered state with it, the essential foundation the very next topic's decorators depend on completely.

![inner function, genuinely remembers a variable from its outer scope, even after the outer function has already returned](images/python-closures/1786106060259-744805395.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile shop owner genuinely hands an employee a discount authorization card reading "10 percent off", the employee genuinely carries that real number around all day and applies it correctly to every single sale, long after the owner who originally set it has left the shop entirely. A make_discount function that defines and returns a nested apply function genuinely does the same thing, apply genuinely remembers the discount percent even after make_discount itself has already finished running.

### 1.2 The business problem

> **The business problem**
>
> A returned function, exactly the previous topic's pattern, genuinely needs some real way to remember a value from where it was created, without that value being passed in fresh on every single call.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A closure genuinely lets an inner function carry real, remembered state with it, exactly the textile shop employee's discount card, without needing a genuinely full Module 14 class just to hold one number.

---

## 2. Core Concepts

### 2.1 An enclosing scope, genuinely the outer function's variables

A variable defined in an outer function, exactly percent in make_discount, genuinely lives in what Module 7's LEGB rule called the enclosing scope.

### 2.2 A closure, genuinely an inner function plus its remembered scope

The inner function apply, returned from make_discount, genuinely carries a real reference to percent along with it, this pairing is genuinely called a closure.

### 2.3 __closure__, genuinely inspecting the remembered value

apply.__closure__ genuinely reveals the actual remembered cell holding percent, confirming the value truly travels with the function, not merely a coincidence.

### 2.4 nonlocal, genuinely modifying an enclosing variable

nonlocal count, used inside an inner function, genuinely lets it modify a variable from the enclosing scope directly, rather than merely reading it, exactly Module 7's global keyword but one scope level closer.

| Term | Genuine Meaning |
|---|---|
| Enclosing scope | The outer function's own variables |
| Closure | An inner function genuinely remembering the enclosing scope |
| nonlocal | Genuinely allows modifying, not just reading, an enclosing variable |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, the textile shop's discount card**
>
> Call make_discount(10), percent is genuinely set to 10 inside it.make_discount defines and returns apply, without genuinely calling it yet.make_discount itself genuinely finishes running and would normally lose all its local variables.apply(500) genuinely still works correctly, percent = 10 genuinely survived as part of the real closure.

![make discount of 10 percent returns a real inner function remembering 10, calling it later genuinely still knows 10](images/python-closures/1786106062267-445811542.png)

---

## 4. Architecture & System Design

### 4.1 State without a genuine class

A closure genuinely gives a function real, private state, exactly the discount card's remembered percentage, without needing a full Module 14 class with __init__ just to hold one or two simple values.

---

## 5. Examples

### 5.1 A simple example

make_discount(10) and make_discount(25), two genuinely separate closures each remembering their own distinct percent.

### 5.2 A slightly bigger example

A genuine counter closure using nonlocal to increment a remembered count across multiple real calls.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile shop genuinely creates a separate discount closure for each real festival campaign, festival_10 = make_discount(10), festival_25 = make_discount(25), exactly this topic's real-life example, each one correctly remembering its own distinct percentage independently.

---

## 6. Code Implementation

Here is the textile shop's festival discount closures from this topic's production example, worked out fully in code.

```python
def make_discount(percent):
    def apply(price):
        return round(price * (1 - percent / 100), 2)
    return apply

festival_10 = make_discount(10)
festival_25 = make_discount(25)

print(f"Rs 1000 with 10% off: Rs {festival_10(1000)}")
print(f"Rs 1000 with 25% off: Rs {festival_25(1000)}")
print(f"Rs 500 with 10% off: Rs {festival_10(500)}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, closures are a core built-in behavior of Python functions.
- Module 7's LEGB scope rule, closures genuinely extend that exact same scoping idea across function boundaries.
- Module 20's very next topic, writing a decorator, is genuinely built entirely on top of this exact closure mechanism.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives a function genuine, private remembered state, exactly the discount card, without a full Module 14 class.
- Each closure genuinely remembers its own separate, independent value, exactly festival_10 and festival_25.
- The genuine, direct foundation for how a Python decorator actually works underneath.

### 8.2 Limitations

- Genuinely modifying an enclosing variable requires the explicit nonlocal keyword, forgetting it silently creates a new, separate local variable instead.
- Several genuinely nested closures can become harder to trace than a straightforward Module 14 class with clear attributes.

### 8.3 Alternatives to consider

For state genuinely needing several related values and methods together, exactly Module 14's classes, a real class remains clearer than a closure trying to hold too much.

---

## 9. Best Practices

- Reach for a closure specifically for a genuinely small amount of remembered state, exactly one discount percentage.
- Always use nonlocal explicitly when an inner function genuinely needs to modify, not merely read, an enclosing variable.
- Prefer a Module 14 class once a closure's remembered state genuinely grows beyond one or two simple values.

---

## 10. Real Company Usage

Configuration-generating functions at genuinely real companies, exactly this topic's make_discount(percent), commonly use closures to produce several genuinely customized functions from one shared real template.

The entire concept of decorators, covered starting the very next topic, and used extensively across genuinely real production Python code, relies completely on this exact closure mechanism.

---

## 11. Hands-on Project

Let us build a small genuine order-counter closure, tracking how many times each of several shop counters has been used.

```python
def make_counter(counter_name):
    count = 0
    def record_sale():
        nonlocal count
        count += 1
        return f"{counter_name}: {count} sales so far today"
    return record_sale

billing_counter = make_counter("Billing Counter")
returns_counter = make_counter("Returns Counter")

print(billing_counter())
print(billing_counter())
print(billing_counter())
print(returns_counter())
print(billing_counter())
```

Run this program and see billing_counter and returns_counter genuinely track two entirely separate, independent counts, exactly this topic's core idea, each closure remembering its own real, private count variable via nonlocal.

---

## 12. Production Tips & Debugging

- An UnboundLocalError inside an inner function genuinely means it tried modifying an enclosing variable without the required nonlocal keyword.
- Print inner_function.__closure__ directly to genuinely confirm what a closure actually remembers, while debugging.
- Keep closure state genuinely small and focused, switching to a Module 14 class once it grows beyond that.

> **Common mistake**
>
> Genuinely forgetting nonlocal inside an inner function that tries to modify an enclosing variable, incrementing count without nonlocal genuinely creates a brand new local count instead, raising an UnboundLocalError the very first time it runs.

---

## 13. Summary

A closure genuinely lets an inner function remember a variable from its outer function's scope, exactly the Coimbatore textile shop employee carrying a discount card's real percentage long after the owner who set it has left.

- A returned inner function genuinely keeps access to its enclosing scope's variables, even after the outer function has finished.
- nonlocal genuinely allows modifying, not just reading, an enclosing variable from inside an inner function.
- The next topic, writing a decorator, applies this exact closure mechanism to wrap and extend any function's real behavior.
