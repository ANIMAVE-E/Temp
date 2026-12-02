# Decorators with Arguments

*Python › Decorators*

Source: https://algorithmxlr8.io/languages/python/module-20-decorators/python-decorators-with-arguments

The previous topic's @log_calls genuinely worked exactly the same way on every function it decorated, but what if a decorator itself genuinely needed configuring, retry exactly 3 times, or exactly 5? A Coimbatore courier service genuinely offers a "redeliver up to N times" policy, where N itself is a genuine, configurable setting chosen per customer, not a fixed, hardcoded number baked into the policy itself. @retry(times=3) genuinely needs one more real layer of function wrapping than the previous topic's simpler decorators.

This topic covers writing a decorator that itself accepts real arguments, exactly @retry(times=3), building one genuine extra layer on top of the previous topic's pattern.

![at retry of times equals 3, a genuine third outer layer of function, configures the decorator before it wraps anything](images/python-decorators-with-arguments/1786106180923-4242325.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore courier service genuinely offers a redelivery policy where the real number of retry attempts is itself configurable, a premium customer might genuinely get 5 attempts, a standard customer genuinely gets 2, the same underlying redelivery logic, just configured differently per real case. @retry(times=3) genuinely works the same way, times is a genuine, configurable setting, chosen freshly for each function it decorates, unlike the previous topic's fixed @log_calls.

### 1.2 The business problem

> **The business problem**
>
> The previous topic's decorator pattern genuinely has no real way to accept a configuration value, exactly how many retry attempts, directly in the @decorator_name line itself.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> A decorator accepting its own genuine arguments, exactly @retry(times=3), lets the courier service's configurable redelivery policy be expressed directly and cleanly at the point of use.

---

## 2. Core Concepts

### 2.1 A genuine third layer, a decorator factory

def retry(times): def decorator(func): def wrapper(*args, **kwargs): ...; return wrapper; return decorator; return retry genuinely adds one more outer function, retry itself, which returns the actual decorator.

### 2.2 @retry(times=3), genuinely two real calls happening

@retry(times=3) genuinely calls retry(times=3) first, producing the real decorator, which is then genuinely applied to the function underneath it, exactly like the previous topic's plain decorator.

### 2.3 The genuine configuration value, remembered via closure

times is genuinely remembered inside wrapper through the exact same closure mechanism from two topics ago, letting the inner retry logic know exactly how many attempts to actually make.

### 2.4 A decorator with genuinely no arguments needed

The previous topic's @log_calls genuinely still works fine without this extra layer, this pattern is needed genuinely only when the decorator itself needs configuring.

| Decorator Style | Genuine Real Layers Of Function |
|---|---|
| @log_calls | Two, decorator(func) and wrapper(*args, **kwargs) |
| @retry(times=3) | Three, retry(times), decorator(func), wrapper(*args, **kwargs) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what retry with times genuinely does**
>
> @retry(times=3) genuinely calls retry(3) first, which returns decorator.decorator is genuinely then applied to the function underneath, exactly like the previous topic.decorator returns wrapper, which genuinely remembers both func and times via closure.Calling the decorated function genuinely runs wrapper, retrying up to times attempts as configured.

![retry of times equals 3 genuinely runs first, returns the real decorator configured with 3, that decorator then genuinely wraps the target function](images/python-decorators-with-arguments/1786106183125-98678451.png)

---

## 4. Architecture & System Design

### 4.1 Configuration at the point of use

@retry(times=3) genuinely lets a decorator's real configuration live directly at the point it is applied, exactly the courier service choosing a genuinely different retry count per customer, without editing the decorator's own real internal code at all.

---

## 5. Examples

### 5.1 A simple example

A minimal @repeat(n=3) decorator genuinely calling the wrapped function n times in a row.

### 5.2 A slightly bigger example

@retry(times=3) genuinely applied to a function that randomly fails, retrying until it succeeds or attempts run out.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore courier service's delivery-attempt function genuinely uses @retry(times=3) exactly matching this topic's real-life example, automatically retrying a failed delivery attempt up to 3 real times before finally giving up and flagging it for manual review.

---

## 6. Code Implementation

Here is the courier service's configurable retry decorator from this topic's production example, worked out fully in code.

```python
import random

def retry(times):
    def decorator(func):
        def wrapper(*args, **kwargs):
            for attempt in range(1, times + 1):
                result = func(*args, **kwargs)
                if result["success"]:
                    print(f"Attempt {attempt}: succeeded")
                    return result
                print(f"Attempt {attempt}: failed, retrying")
            return {"success": False, "message": "All attempts exhausted"}
        return wrapper
    return decorator

@retry(times=3)
def attempt_delivery(parcel_id):
    succeeded = random.random() > 0.5
    return {"success": succeeded, "parcel_id": parcel_id}

random.seed(4)
final_result = attempt_delivery("PCL4001")
print(final_result)
```

---

## 7. Libraries & Ecosystem

- No external library is needed, this pattern is a core built-in Python decorator technique.
- Module 20's previous topic, writing a decorator, this topic genuinely adds one more outer layer directly on top of it.
- Module 20's next topic, functools.wraps, genuinely applies the exact same way to this topic's configurable decorators too.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a decorator's real behavior be genuinely configured per use, exactly the courier service's per-customer retry count.
- Keeps the genuinely configurable value readable directly at the @retry(times=3) call site.
- Reuses the exact same closure mechanism from two topics ago, no genuinely new core concept, just one extra layer.

### 8.2 Limitations

- Three genuinely nested function layers can feel harder to read at first than the previous topic's simpler, two-layer decorator.
- Forgetting the parentheses, @retry instead of @retry(times=3), genuinely passes the function itself as times, breaking immediately.

### 8.3 Alternatives to consider

For a decorator genuinely never needing configuration, exactly the previous topic's @log_calls, the simpler, two-layer pattern remains entirely sufficient.

---

## 9. Best Practices

- Reach for this three-layer pattern genuinely only once a decorator truly needs its own configuration value.
- Give the outer configuring function, exactly retry, a genuinely clear parameter name describing what it actually configures.
- Test the decorator genuinely with a few different real configuration values before relying on it broadly.

---

## 10. Real Company Usage

Retry logic for genuinely unreliable operations, exactly network calls or the courier service's delivery attempts, commonly uses exactly this configurable decorator pattern in real production systems.

Rate limiting and caching decorators at genuinely real companies frequently accept configuration too, exactly @cache(ttl_seconds=60), following this exact same three-layer real pattern.

---

## 11. Hands-on Project

Let us build a small @minimum_delay(seconds) decorator, genuinely simulating a rate limit between repeated calls.

```python
import time

def minimum_delay(seconds):
    def decorator(func):
        last_called = [0]
        def wrapper(*args, **kwargs):
            elapsed = time.time() - last_called[0]
            if elapsed < seconds:
                print(f"Rate limited, please wait {round(seconds - elapsed, 2)} more seconds")
                return None
            last_called[0] = time.time()
            return func(*args, **kwargs)
        return wrapper
    return decorator

@minimum_delay(seconds=2)
def send_otp(phone_number):
    return f"OTP sent to {phone_number}"

print(send_otp("9876543210"))
print(send_otp("9876543210"))
time.sleep(2)
print(send_otp("9876543210"))
```

Run this program and see @minimum_delay(seconds=2) genuinely block the second, too-soon call while allowing the third one after actually waiting, exactly this topic's configurable decorator pattern applied to a fresh, real rate-limiting problem.

---

## 12. Production Tips & Debugging

- A "TypeError: decorator() missing 1 required positional argument" genuinely means @retry was used without its required parentheses and argument.
- Trace through the genuine three real layers slowly when debugging, retry(times) first, then decorator(func), then wrapper(*args, **kwargs).
- Test the outer configuring function directly, calling retry(3)(some_function), before relying on the full @ syntax.

> **Common mistake**
>
> Genuinely writing @retry without the parentheses, times + 1 then genuinely receives the actual decorated function itself instead of a real number, raising a confusing TypeError deep inside the retry loop.

---

## 13. Summary

A decorator accepting its own genuine arguments, exactly @retry(times=3), needs one extra outer layer of function beyond the previous topic's pattern, exactly the Coimbatore courier service's configurable, per-customer redelivery policy.

- retry(times) genuinely returns the real decorator, which then wraps the target function exactly like before.
- The configuration value, times, is genuinely remembered inside wrapper through the same closure mechanism from two topics ago.
- The next topic, functools.wraps, fixes a genuine, subtle problem shared by every decorator written across this entire module so far.
