# Writing a Decorator

*Python › Decorators*

Source: https://algorithmxlr8.io/languages/python/module-20-decorators/python-writing-a-decorator

The previous two topics genuinely built every real piece needed for this one, functions as plain values, and closures remembering an outer variable. A Coimbatore security agency genuinely adds a metal detector check before letting anyone into an event, the original event itself genuinely still happens exactly as planned, security is simply wrapped around it. A decorator is genuinely this exact same idea in code, @log_calls written directly above a function genuinely wraps it with extra behavior, logging, timing, or a security check, while the original function still genuinely runs underneath.

This topic covers writing your own decorator from scratch, combining the previous two topics' ideas into the one genuine pattern powering a huge amount of real Python code.

![at symbol before a function, wraps it with genuinely extra behavior, the original function still runs plus more](images/python-writing-a-decorator/1786106121556-663503815.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore security agency genuinely adds a metal detector check before letting anyone into a real event, the event itself genuinely still proceeds exactly as originally planned, security is simply wrapped around the entrance. @log_calls, written directly above def process_order(order_id):, genuinely wraps process_order with extra logging behavior the exact same way, process_order itself genuinely still runs exactly as written, logging just happens automatically around it.

### 1.2 The business problem

> **The business problem**
>
> Adding genuinely repeated behavior, logging, timing, or a security check, directly inside every single function that needs it means real duplication and a genuine risk of forgetting it somewhere.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A decorator genuinely wraps extra behavior around a function without touching its own real code at all, exactly the security agency's metal detector wrapped around an event that proceeds entirely unchanged.

---

## 2. Core Concepts

### 2.1 A decorator, genuinely a function that takes and returns a function

def log_calls(func): def wrapper(*args, **kwargs): ...; return wrapper genuinely accepts a function and returns a new, wrapped one, exactly the previous two topics' ideas combined directly.

### 2.2 @decorator_name, genuinely the shorthand syntax

Writing @log_calls directly above def process_order(...): is genuinely exact shorthand for process_order = log_calls(process_order), applied automatically.

### 2.3 *args and **kwargs, genuinely passing through any arguments

The inner wrapper function genuinely uses Module 7's *args and **kwargs, letting the decorator work correctly on any function, regardless of its own real parameters.

### 2.4 wrapper calling func, genuinely the original still runs

Inside wrapper, func(*args, **kwargs) genuinely calls the real, original function, the decorator genuinely adds behavior before and after that real call.

| Piece | Genuine Role |
|---|---|
| func | The genuine, original function being decorated |
| wrapper | The genuinely new function actually replacing it |
| @decorator_name | Genuine shorthand for func = decorator_name(func) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what a decorator genuinely does**
>
> Define log_calls(func), a genuine function accepting another function.Inside it, define wrapper(*args, **kwargs), which genuinely logs, then calls func(*args, **kwargs).log_calls genuinely returns wrapper.@log_calls above process_order genuinely replaces it with wrapper, calling process_order() now genuinely runs wrapper instead.

![at log calls above a function, Python genuinely passes the function into log calls, returns a wrapper that logs then calls the real original](images/python-writing-a-decorator/1786106123981-426054900.png)

---

## 4. Architecture & System Design

### 4.1 Cross-cutting behavior, genuinely applied cleanly

A decorator genuinely lets cross-cutting behavior, logging, timing, security, exactly this topic's security agency, be applied to many genuinely different functions without duplicating that same real logic inside every one of them.

---

## 5. Examples

### 5.1 A simple example

A minimal @shout decorator genuinely converting a function's real string result to uppercase.

### 5.2 A slightly bigger example

A @timer decorator genuinely measuring and printing how long a function actually took to run.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore security agency's order-processing system genuinely applies @log_calls above every real function handling a customer order, exactly this topic's real-life example, automatically logging every single call without touching each function's own real internal code at all.

---

## 6. Code Implementation

Here is the security agency's order logging decorator from this topic's production example, worked out fully in code.

```python
def log_calls(func):
    def wrapper(*args, **kwargs):
        print(f"Calling {func.__name__} with args={args}, kwargs={kwargs}")
        result = func(*args, **kwargs)
        print(f"{func.__name__} returned {result}")
        return result
    return wrapper

@log_calls
def process_order(order_id, discount_percent=0):
    final_price = 1000 * (1 - discount_percent / 100)
    return f"Order {order_id} processed, final price Rs {final_price}"

process_order(101)
process_order(102, discount_percent=15)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, decorator syntax is a core built-in Python feature.
- Module 20's previous two topics, first-class functions and closures, together genuinely form the entire real mechanism a decorator relies on.
- Module 20's upcoming functools.wraps topic fixes a genuine, subtle problem with this topic's wrapper approach.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Adds genuinely reusable behavior, exactly this topic's logging, to many functions without any real duplication.
- Keeps a function's own real, core logic, exactly process_order, completely untouched and clean.
- The @decorator_name syntax reads genuinely clearly, immediately signaling extra behavior is wrapped around a function.

### 8.2 Limitations

- A decorated function genuinely loses its own real __name__ and docstring unless the next topic's functools.wraps is used.
- Stacking too many decorators on one function can genuinely make the real order of execution harder to trace.

### 8.3 Alternatives to consider

For a genuinely one-off behavior needed in exactly one function, writing it directly inside that function remains simpler than a full, separate decorator.

---

## 9. Best Practices

- Always genuinely accept *args and **kwargs in wrapper, exactly this topic's log_calls, so the decorator works on any function.
- Keep a decorator genuinely focused on one cross-cutting concern, logging, timing, or validation, not several mixed together.
- Apply functools.wraps, the very next topic, to every genuinely real decorator written for production use.

---

## 10. Real Company Usage

Web frameworks at genuinely real companies, exactly FastAPI or Flask, use decorators extensively to register routes, require authentication, or validate genuine input, all without touching the actual handler function's own real code.

Logging, timing, and caching, exactly this topic's log_calls example, are genuinely the three most common real reasons a production team writes its own custom decorator.

---

## 11. Hands-on Project

Let us build a small @require_positive decorator, genuinely rejecting a function call if any real numeric argument is negative.

```python
def require_positive(func):
    def wrapper(*args, **kwargs):
        for value in args:
            if isinstance(value, (int, float)) and value < 0:
                return f"Rejected: {value} is negative, {func.__name__} needs positive values"
        return func(*args, **kwargs)
    return wrapper

@require_positive
def calculate_interest(principal, rate):
    return round(principal * rate / 100, 2)

print(calculate_interest(10000, 5))
print(calculate_interest(-500, 5))
```

Run this program and see @require_positive genuinely intercept the second call before calculate_interest's own real logic ever runs at all, exactly this topic's security-check idea, wrapped cleanly around a function that itself remains completely untouched.

---

## 12. Production Tips & Debugging

- A decorated function's __name__ genuinely showing "wrapper" instead of its own real name is expected until functools.wraps, the next topic, is applied.
- Test a decorator genuinely on its own, calling the wrapped function directly, before combining it with several others stacked together.
- Keep args and kwargs genuinely passed straight through, exactly this topic's func(*args, **kwargs), unless deliberately intercepting them.

> **Common mistake**
>
> Genuinely forgetting the decorator function itself must return wrapper, not call it, def log_calls(func): wrapper(); genuinely runs wrapper immediately at decoration time instead of returning it to be genuinely called later, breaking the entire pattern.

---

## 13. Summary

A decorator genuinely wraps extra behavior around a function without touching its own real code, exactly the Coimbatore security agency's metal detector wrapped around an event that itself proceeds entirely unchanged.

- A decorator is genuinely a function accepting a function and returning a new, wrapped one, built directly on the previous two topics' closures.
- @decorator_name is genuine shorthand for func = decorator_name(func), applied automatically at definition time.
- The next topic, decorators with arguments, covers a genuine decorator that itself accepts real configuration, like @retry(times=3).
