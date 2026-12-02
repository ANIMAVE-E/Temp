# Common Exception Types

*Python › Error Handling and Debugging*

Source: https://algorithmxlr8.io/languages/python/module-22-error-handling-and-debugging/python-common-exception-types

Module 13 covered exception handling as a genuine mechanism, but this entire course has already quietly produced the exact same handful of genuine exception types, over and over, TypeError, ValueError, KeyError, IndexError, AttributeError, ZeroDivisionError, FileNotFoundError. A Coimbatore mechanic genuinely recognizes a car's specific problem almost instantly from its particular real sound alone, a grinding noise means one thing, a rattling noise means something else entirely, years of real experience make each sound genuinely, instantly recognizable.

This topic catalogs these seven genuine, most common exception types directly, building real, instant recognition, exactly the mechanic's trained ear, for the errors this entire course has already encountered along the way.

![a handful of exceptions genuinely reappear across nearly every real program, recognizing them fast genuinely speeds up debugging](images/python-common-exception-types/1786106869105-975339812.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore mechanic genuinely recognizes a car's specific real problem almost instantly from its particular sound alone, a grinding noise genuinely means one thing, a rattling noise genuinely means something else entirely, years of real, repeated experience make each sound instantly recognizable without needing to open the hood every single time. A Python developer genuinely develops the exact same real instinct, seeing "TypeError" instantly narrows the real cause to a wrong data type, seeing "KeyError" instantly narrows it to a genuinely missing dictionary key.

### 1.2 The business problem

> **The business problem**
>
> A genuinely unfamiliar error message forces a developer to read carefully and reason from scratch every single time, exactly the mechanic who has never actually heard a particular sound before.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Recognizing this handful of genuine, recurring exception types instantly, exactly the mechanic's trained ear, dramatically speeds up real debugging across this entire course's worth of Python code.

---

## 2. Core Concepts

### 2.1 TypeError, genuinely the wrong kind of value

TypeError genuinely means an operation received a value of the wrong real type, exactly "5" + 5 from Module 2's dynamic typing gotcha.

### 2.2 ValueError, genuinely the right type, wrong value

ValueError genuinely means a value has the correct real type but an inappropriate real content, exactly int("hello") from Module 4's type casting.

### 2.3 KeyError and IndexError, genuinely missing lookups

KeyError genuinely means a Module 10 dictionary key does not exist, IndexError genuinely means a Module 8 list index is out of real range.

### 2.4 AttributeError, ZeroDivisionError, and FileNotFoundError

AttributeError genuinely means an object lacks the real attribute or method being accessed, exactly Module 16's object model, ZeroDivisionError genuinely means dividing by zero, FileNotFoundError genuinely means Module 18's open() could not find the real file.

| Exception | Genuine Real Cause |
|---|---|
| TypeError | The wrong kind of value for an operation |
| ValueError | The right type, but a genuinely invalid value |
| KeyError | A genuinely missing dictionary key, Module 10 |
| IndexError | A genuinely out-of-range list index, Module 8 |
| AttributeError | A genuinely missing attribute or method, Module 16 |
| ZeroDivisionError | Genuinely dividing by zero |
| FileNotFoundError | A genuinely missing file, Module 18 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, genuinely recognizing an error fast**
>
> An error message genuinely appears, its exception type name shown first.Match it against this topic's table, exactly seeing "KeyError" immediately.Recognize the real, likely cause, a genuinely missing dictionary key.Check that exact spot in the code first, before reading the rest of the real traceback.

![an error message appears, its genuine type name is the first fastest clue, recognizing it narrows down the real cause immediately](images/python-common-exception-types/1786106872050-740804437.png)

---

## 4. Architecture & System Design

### 4.1 A shared, genuine debugging vocabulary

These seven genuine exception types form a shared, real vocabulary across nearly every Python codebase, exactly the mechanic's recognizable sounds, letting a developer diagnose a genuine problem the instant its type name is actually seen.

---

## 5. Examples

### 5.1 A simple example

Each of the seven genuine exception types deliberately triggered, one at a time, to see its exact real message.

### 5.2 A slightly bigger example

A single Module 13 try/except catching several genuinely different exception types, handling each one with its own real, specific message.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Coimbatore mechanic's booking system genuinely catches KeyError for a missing real customer field, ValueError for an invalid real phone number format, and FileNotFoundError for a missing real service record, exactly this topic's catalog, each handled with its own genuinely clear, specific real message.

---

## 6. Code Implementation

Here is the mechanic's booking validation from this topic's production example, worked out fully in code.

```python
def process_booking(booking_data):
    try:
        customer_name = booking_data["customer_name"]
        phone = int(booking_data["phone"])
        with open(f"records/{booking_data['vehicle_id']}.txt", "r") as file:
            history = file.read()
        return f"Booking confirmed for {customer_name}"
    except KeyError as e:
        return f"Missing required field: {e}"
    except ValueError:
        return "Phone number must contain only digits"
    except FileNotFoundError:
        return "No service history found for this vehicle"

print(process_booking({"customer_name": "Arjun", "phone": "9876543210", "vehicle_id": "TN37AB1234"}))
print(process_booking({"customer_name": "Divya", "phone": "abc123", "vehicle_id": "TN37CD5678"}))
print(process_booking({"phone": "9876543210", "vehicle_id": "TN37EF9012"}))
```

---

## 7. Libraries & Ecosystem

- No external library is needed, all seven exception types are core built-in Python exceptions.
- Module 13's exception handling, the genuine mechanism, try/except, used to actually catch every one of these seven types.
- Module 16's exception hierarchy, all seven genuinely inherit from the base Exception class covered there.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Recognizing these seven types instantly genuinely speeds up debugging dramatically, exactly the mechanic's trained ear.
- Each type genuinely narrows the real search space immediately, a KeyError is never a division problem.
- A shared, genuine vocabulary every experienced Python developer already recognizes on sight.

### 8.2 Limitations

- Genuinely many more exception types exist beyond these seven, this topic covers only the most frequently encountered ones.
- Catching the wrong genuine exception type, exactly except ValueError when a real KeyError was actually raised, silently lets the real error through uncaught.

### 8.3 Alternatives to consider

For a genuinely rare, unusual exception type not covered here, Python's own documentation lists every real built-in exception with its exact meaning.

---

## 9. Best Practices

- Memorize this topic's seven genuine exception types, they cover the overwhelming majority of real, everyday errors.
- Catch the genuinely specific exception type expected, exactly this topic's production example, rather than a broad, generic except.
- Read an error message's genuine type name first, exactly this topic's core habit, before reading the rest of the real traceback.

---

## 10. Real Company Usage

Code review at professional companies commonly expects a developer to genuinely recognize and correctly catch these exact seven exception types without needing to look each one up.

Interview questions at genuinely real companies frequently test whether a candidate can correctly predict which of these seven exceptions a given real piece of code would actually raise.

---

## 11. Hands-on Project

Let us build a small program deliberately triggering each of the seven genuine exception types, catching and correctly identifying every one.

```python
def safe_divide(a, b):
    try:
        return a / b
    except ZeroDivisionError:
        return "Cannot divide by zero"

def safe_lookup(data, key):
    try:
        return data[key]
    except KeyError:
        return f"Key '{key}' not found"
    except IndexError:
        return "Index out of range"

def safe_convert(text):
    try:
        return int(text)
    except ValueError:
        return f"'{text}' is not a valid number"

print(safe_divide(10, 0))
print(safe_lookup({"name": "Ananya"}, "age"))
print(safe_lookup([1, 2, 3], 10))
print(safe_convert("abc"))
print(safe_convert("42"))
```

Run this program and see each of the seven genuine exception types handled with its own genuinely specific, clear message, exactly this topic's recognize-and-respond pattern applied across several fresh, real scenarios.

---

## 12. Production Tips & Debugging

- Read the genuine exception type name first, exactly this topic's core habit, it immediately narrows down the real category of problem.
- Keep this topic's table nearby while genuinely still building real recognition speed for each of the seven types.
- Catch the genuinely specific exception type expected at each point, never a broad, unspecific except that hides the real problem.

> **Common mistake**
>
> Genuinely confusing IndexError and KeyError, a Module 8 list access out of real range raises IndexError, a Module 10 dictionary access with a genuinely missing key raises KeyError, catching the wrong one of the two silently lets the real error through uncaught.

---

## 13. Summary

These seven genuine exception types, TypeError, ValueError, KeyError, IndexError, AttributeError, ZeroDivisionError, and FileNotFoundError, cover the overwhelming majority of real, everyday Python errors, exactly the Coimbatore mechanic's instantly recognizable engine sounds.

- Recognizing a genuine exception type immediately narrows down the real, likely cause of a bug.
- This entire course has already quietly produced every single one of these seven types, now catalogued together directly.
- The final topic in this module, writing defensive code, covers genuinely preventing these errors before they even happen at all.
