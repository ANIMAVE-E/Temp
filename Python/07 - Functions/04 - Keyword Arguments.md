# Keyword Arguments

*Python › Functions*

Source: https://algorithmxlr8.io/languages/python/module-7-functions/python-keyword-arguments

Module 7's earlier topic on parameters and arguments warned that swapping the order of positional arguments by mistake can silently produce a wrong result. Keyword arguments solve this genuinely well, letting you pass each argument by its parameter's name directly, removing any dependence on order at all.

You have actually already used keyword arguments a few times in this course without it being named explicitly, this topic makes the concept formal and shows exactly why it is worth using deliberately.

![Keyword Arguments, pass arguments by name, order no longer matters](images/python-keyword-arguments/1786099040299-527013392.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A function booking a flight, def book_flight(origin, destination, passengers):, was called as book_flight("Mumbai", "Delhi", 2) in one part of a codebase, and a new developer, genuinely unfamiliar with the exact parameter order, accidentally called it as book_flight("Delhi", "Mumbai", 2) elsewhere, silently booking the flight in reverse. Using keyword arguments instead, book_flight(origin="Mumbai", destination="Delhi", passengers=2), would have made the mistake immediately obvious just by reading the call.

### 1.2 The business problem

> **The business problem**
>
> Relying purely on positional order for a function with several similar-looking parameters, exactly this topic's origin-and-destination example, creates a genuine, easy-to-make mistake that produces no error at all, just a silently wrong result.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Keyword arguments let you pass each argument by its parameter's actual name, exactly the flight booking fix in this topic's real-life example, removing any risk of a silent, order-based mistake.

---

## 2. Core Concepts

### 2.1 Naming an argument explicitly

Writing parameter_name=value when calling a function, instead of just the bare value, explicitly names which parameter that value is genuinely intended for.

### 2.2 Order no longer matters with keyword arguments

Since each value is explicitly named, keyword arguments can genuinely be passed in any order, book_flight(destination="Delhi", origin="Mumbai", passengers=2) works identically to any other ordering.

### 2.3 Mixing positional and keyword arguments

You can genuinely mix both styles in one call, but every positional argument must come before any keyword argument, book_flight("Mumbai", destination="Delhi", passengers=2) is valid, the reverse order is not.

### 2.4 Keyword arguments improve genuine call-site clarity

Even when order would technically be correct, keyword arguments make a function call genuinely self-documenting, a reader immediately understands each value's role without checking the function's definition.

| Style | Example |
|---|---|
| Positional | book_flight("Mumbai", "Delhi", 2) |
| Keyword | book_flight(origin="Mumbai", destination="Delhi", passengers=2) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, using keyword arguments**
>
> Identify a function call where the argument order might genuinely be confusing or error-prone.Write parameter_name=value for each argument instead of a bare value.Arrange them in whatever order genuinely reads clearest, order no longer matters.Mix with positional arguments if needed, keeping every positional one before any keyword one.

![Positional arguments where order matters and swapping is easy, versus keyword arguments that are clear and safe in any order](images/python-keyword-arguments/1786099044620-342236832.png)

---

## 4. Architecture & System Design

### 4.1 Keyword arguments in real function calls

Real, professional Python code uses keyword arguments constantly, especially for any function with several parameters of a genuinely similar type, exactly this topic's origin-and-destination example, where positional order alone is genuinely risky.

---

## 5. Examples

### 5.1 A simple example

Calling a simple function with two keyword arguments in a genuinely different order than defined.

### 5.2 A slightly bigger example

The flight booking fix from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> Configuration functions across real applications, setting up a database connection with host, port, username, and password parameters, are almost always called using keyword arguments specifically, since several of these parameters are strings that could otherwise be silently swapped by mistake with genuinely serious consequences.

---

## 6. Code Implementation

Here is the flight booking example from this topic, worked out fully in code, both ways.

```python
def book_flight(origin, destination, passengers):
    print(f"Booking flight from {origin} to {destination} for {passengers} passenger(s)")

# Positional, genuinely risky if order is misremembered
book_flight("Mumbai", "Delhi", 2)

# Keyword, genuinely clear and safe regardless of order
book_flight(destination="Delhi", origin="Mumbai", passengers=2)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, keyword arguments are core built-in Python syntax.
- Default arguments, from the previous topic, almost always used together with keyword arguments in practice.
- **kwargs, covered in the next topic, for accepting a genuinely flexible, unknown number of keyword arguments.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes any genuine risk of a silent, order-based mistake, exactly this topic's flight booking fix.
- Makes a function call genuinely self-documenting, clear even without checking the definition.
- Works especially well for functions with several parameters of a genuinely similar type or purpose.

### 8.2 Limitations

- Slightly more typing than a plain positional call for a genuinely simple, obvious function.
- Every positional argument must still come before any keyword argument, a real syntax rule to remember.

### 8.3 Alternatives to consider

For a genuinely simple, single-parameter function where confusion is not realistically possible, a plain positional call remains perfectly fine, reserve deliberate keyword arguments for calls where clarity or safety genuinely matters.

---

## 9. Best Practices

- Use keyword arguments for any function call with several parameters of a genuinely similar type, exactly this topic's origin-and-destination example.
- Prefer keyword arguments for genuinely important or high-stakes function calls, even when positional order happens to be correct.
- Keep positional arguments before any keyword arguments in the same call, following Python's required order.

---

## 10. Real Company Usage

Configuration and setup functions across real, professional systems, exactly this topic's database connection example, are almost universally called with keyword arguments for genuine safety and clarity.

Code review at professional companies frequently recommends switching a positional call to keyword arguments specifically when a function has several parameters of a similar type.

Library documentation across the Python ecosystem commonly demonstrates keyword argument usage explicitly, since it is considered the clearer, more professional default for any non-trivial function call.

---

## 11. Hands-on Project

Let us build a small program creating user account records, using keyword arguments throughout to keep every call genuinely clear and safe.

```python
def create_account(username, email, is_admin=False, is_verified=False):
    print(f"Creating account for {username}")
    print(f"Email: {email}")
    print(f"Admin: {is_admin}, Verified: {is_verified}")
    print("-" * 30)

create_account(username="rohan_k", email="rohan@example.com")
create_account(username="admin_user", email="admin@example.com", is_admin=True, is_verified=True)
create_account(email="priya@example.com", username="priya_s", is_verified=True)
```

Run this program and notice how every single call reads genuinely clearly, exactly which value goes where, regardless of the order the keyword arguments were actually written in, exactly the safety and clarity this topic's pattern provides for a real, production-style function.

---

## 12. Production Tips & Debugging

- Use keyword arguments deliberately for any function with several parameters of a genuinely similar type or purpose.
- Remember positional arguments must come before keyword arguments in the same call, a genuine syntax requirement.
- When reviewing or debugging someone else's code, keyword arguments make it genuinely faster to confirm each value's intended role.

> **Common mistake**
>
> Writing a positional argument after a keyword argument in the same call, like book_flight(origin="Mumbai", "Delhi", 2), which Python immediately rejects with a SyntaxError, since every positional argument must genuinely come first.

---

## 13. Summary

Keyword arguments let you pass each argument by its parameter's actual name, exactly the flight booking fix in this topic's real-life example, removing any risk of a silent, order-based mistake.

- They can be passed in any order, since each value is explicitly named rather than relying on position.
- They are especially valuable for functions with several parameters of a genuinely similar type.
- The next topic covers *args and **kwargs, letting a function accept a genuinely flexible, unknown number of arguments altogether.
