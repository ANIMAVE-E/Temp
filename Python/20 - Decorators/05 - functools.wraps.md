# functools.wraps

*Python › Decorators*

Source: https://algorithmxlr8.io/languages/python/module-20-decorators/python-functools-wraps

Every decorator written across the past two topics quietly had a genuine, hidden flaw, calling process_order.__name__ after applying @log_calls genuinely printed "wrapper", not "process_order" at all. A Coimbatore courier company genuinely issues a real employee ID badge to a substitute driver covering someone's shift, so the badge scanner still correctly identifies exactly who is genuinely driving, rather than showing "temporary substitute" every single time. functools.wraps genuinely does the same thing for a decorated function, restoring its real, original identity.

This topic covers functools.wraps, the genuine, standard fix every real, production decorator needs, applied directly on top of every pattern from the previous two topics.

![wrapper hides the real function, functools dot wraps genuinely restores its identity, name docstring and metadata stay intact](images/python-functools-wraps/1786106235562-7237205.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore courier company genuinely issues a real, correctly-named employee ID badge to a substitute driver covering someone's shift, so a badge scanner still correctly identifies exactly who is genuinely driving, rather than showing a generic "substitute" label every single time. @functools.wraps(func), applied directly above wrapper inside a decorator, genuinely does the same thing, process_order.__name__ correctly reads "process_order" again, not "wrapper", after decoration.

### 1.2 The business problem

> **The business problem**
>
> Every decorator written across the previous two topics genuinely replaced the original function with wrapper, silently losing that function's real __name__, docstring, and other genuine metadata in the process.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> functools.wraps genuinely restores a decorated function's real identity, exactly the courier company's correctly-labeled substitute driver badge, keeping debugging tools and documentation genuinely accurate.

---

## 2. Core Concepts

### 2.1 The genuine problem, __name__ becomes "wrapper"

Without functools.wraps, a decorated function's __name__ genuinely becomes "wrapper" for every single decorator applied, exactly the previous two topics' log_calls and retry examples.

### 2.2 @functools.wraps(func), genuinely the fix

Adding @functools.wraps(func) directly above the inner wrapper definition genuinely copies func's real __name__, __doc__, and other metadata onto wrapper automatically.

### 2.3 A decorator on a decorator, genuinely itself

functools.wraps is itself genuinely a decorator, applied to wrapper, exactly the same @ syntax from the previous two topics, just used here to fix the decorator pattern itself.

### 2.4 __wrapped__, genuinely accessing the real original

functools.wraps also genuinely adds a __wrapped__ attribute, letting code reach the real, original undecorated function directly if genuinely needed.

| Without functools.wraps | With functools.wraps |
|---|---|
| process_order.__name__ genuinely reads "wrapper" | process_order.__name__ genuinely reads "process_order" |
| Docstring genuinely lost | Docstring genuinely preserved |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, fixing the previous topic's log_calls**
>
> import functools at the top of the file.Inside log_calls(func), add @functools.wraps(func) directly above def wrapper(...).wrapper genuinely now carries func's real __name__ and __doc__ automatically.process_order.__name__ genuinely reads "process_order" correctly again, after decoration.

![at functools dot wraps of func applied directly above wrapper, wrapper dot __name__ genuinely becomes func dot __name__](images/python-functools-wraps/1786106237619-306300633.png)

---

## 4. Architecture & System Design

### 4.1 Metadata integrity across a real decorated codebase

functools.wraps genuinely matters most at real scale, a codebase using decorators, exactly logging or authentication checks, across hundreds of functions, genuinely needs accurate __name__ values for debugging, documentation tools, and error messages to stay meaningful.

---

## 5. Examples

### 5.1 A simple example

The previous topic's @log_calls, printing __name__ before and after adding functools.wraps, showing the real difference directly.

### 5.2 A slightly bigger example

@retry(times=3) from two topics ago, now genuinely fixed with functools.wraps applied correctly inside its three-layer structure.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore courier company's order-processing system genuinely applies functools.wraps to every single one of its decorators, exactly log_calls and retry from earlier topics, keeping every decorated function's real name accurate in production logs and error tracebacks.

---

## 6. Code Implementation

Here is the previous topic's log_calls decorator, now genuinely fixed with functools.wraps, worked out fully in code.

```python
import functools

def log_calls(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        print(f"Calling {func.__name__}")
        result = func(*args, **kwargs)
        print(f"{func.__name__} returned {result}")
        return result
    return wrapper

@log_calls
def process_order(order_id):
    """Processes a single customer order and returns a confirmation."""
    return f"Order {order_id} confirmed"

process_order(101)

print(f"Function name: {process_order.__name__}")
print(f"Docstring: {process_order.__doc__}")
```

---

## 7. Libraries & Ecosystem

- functools, genuinely part of Python's own standard library, providing wraps() and several other genuinely useful decorator tools.
- Module 20's previous two topics, writing a decorator and decorators with arguments, both genuinely need this exact fix applied.
- Module 20's next and final topic, built-in decorators, functools itself also genuinely provides several ready-made ones.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Restores a decorated function's genuine, real identity, exactly the courier company's correctly-labeled substitute badge.
- Keeps debugging, documentation, and error tracebacks genuinely accurate across a real, decorated codebase.
- Genuinely a one-line fix, @functools.wraps(func), added directly above any decorator's wrapper.

### 8.2 Limitations

- Genuinely easy to forget, since a decorator without it still technically works, just with the metadata quietly wrong.
- Does not genuinely fix every possible introspection edge case, though it covers the vast majority of real, practical needs.

### 8.3 Alternatives to consider

For a genuinely quick, throwaway script where __name__ accuracy truly does not matter, skipping functools.wraps causes no real harm, though it costs nothing to include either way.

---

## 9. Best Practices

- Always genuinely add @functools.wraps(func) to every decorator written from now on, treating it as a real, standard requirement.
- Check a new decorator's __name__ behavior genuinely once, confirming functools.wraps was applied correctly.
- Import functools once at the top of a file rather than genuinely re-importing it inside each decorator.

---

## 10. Real Company Usage

Nearly every genuinely real, production-quality Python decorator, including ones inside popular frameworks and libraries, uses functools.wraps as an absolute, standard requirement.

Code review at professional companies commonly flags a genuinely new decorator missing functools.wraps, requesting it be added before merging.

---

## 11. Hands-on Project

Let us rebuild the previous topic's @minimum_delay(seconds) rate-limiting decorator, now genuinely fixed with functools.wraps.

```python
import functools
import time

def minimum_delay(seconds):
    def decorator(func):
        last_called = [0]
        @functools.wraps(func)
        def wrapper(*args, **kwargs):
            elapsed = time.time() - last_called[0]
            if elapsed < seconds:
                print(f"Rate limited on {func.__name__}, please wait")
                return None
            last_called[0] = time.time()
            return func(*args, **kwargs)
        return wrapper
    return decorator

@minimum_delay(seconds=2)
def send_otp(phone_number):
    """Sends a one-time password to the given phone number."""
    return f"OTP sent to {phone_number}"

send_otp("9876543210")

print(f"Function name: {send_otp.__name__}")
print(f"Docstring: {send_otp.__doc__}")
```

Run this program and see send_otp.__name__ genuinely read "send_otp" correctly, not "wrapper", exactly this topic's core fix applied on top of the previous topic's three-layer configurable decorator pattern.

---

## 12. Production Tips & Debugging

- A confusing "wrapper" showing up in an error traceback or log almost always means functools.wraps was genuinely left off a decorator.
- Check my_function.__name__ directly right after writing any genuinely new decorator, as a quick, real sanity check.
- Use my_function.__wrapped__ to genuinely reach the real, undecorated original function when truly needed for debugging.

> **Common mistake**
>
> Genuinely placing @functools.wraps(func) on the outer decorator function itself instead of directly above the inner wrapper function, it must genuinely decorate wrapper specifically, since wrapper is the real function actually replacing the original.

---

## 13. Summary

functools.wraps genuinely restores a decorated function's real identity, exactly the Coimbatore courier company issuing a correctly-labeled badge to a substitute driver, fixing a genuine, hidden flaw shared by every decorator from the previous two topics.

- @functools.wraps(func), applied directly above wrapper, genuinely copies over __name__, __doc__, and other real metadata.
- Every genuinely real, production decorator should include this as an absolute, standard requirement.
- The final topic in this module, built-in decorators, covers staticmethod, classmethod, and property, all decorators Python itself already genuinely provides.
