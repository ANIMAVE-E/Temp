# Multiple Except Blocks

*Python › Exception Handling*

Source: https://algorithmxlr8.io/languages/python/module-13-exception-handling/python-multiple-except-blocks

The previous topic's hands-on project briefly previewed catching two genuinely different error types separately. This topic covers that pattern properly, multiple except blocks, letting you respond to genuinely different kinds of failure in genuinely different, appropriate ways, all within one try statement.

A ValueError and a genuinely missing file are two completely different problems needing two completely different responses, and this topic gives you the real, structured way to handle exactly that.

![Multiple except, different responses for different failures, each error type handled appropriately](images/python-multiple-except-blocks/1786102699906-461721115.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A developer building a data import tool needed to handle three genuinely different possible failures separately, a malformed number in the file, a genuinely missing file entirely, and a permission problem reading it, each needing a completely different, specific response to the user. Writing three separate except blocks, one each for ValueError, FileNotFoundError, and PermissionError, let the program respond with a genuinely accurate, specific message for whichever problem actually occurred.

### 1.2 The business problem

> **The business problem**
>
> Different kinds of failure genuinely need different responses, a missing file needs a completely different fix and message than genuinely invalid data within an existing file, and treating them identically confuses the person trying to fix the actual problem.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Multiple except blocks let you respond to genuinely different kinds of failure appropriately and specifically, exactly the three distinct import errors in this topic's real-life example, rather than one generic response for everything.

---

## 2. Core Concepts

### 2.1 Stacking except blocks

You can write several except blocks in a row after one try, each genuinely catching a different, specific exception type, Python checks them in order and runs the very first one that genuinely matches.

### 2.2 Catching several types together

except (ValueError, TypeError): catches genuinely either type with the exact same response, useful when two genuinely different errors deserve an identical recovery action.

### 2.3 Accessing the actual error with as

except ValueError as e: captures the genuine error object itself in e, letting you access its actual message or details for a more genuinely informative response.

### 2.4 Order genuinely matters

Exactly like Module 5's elif ladder, except blocks are checked top to bottom, a more general exception type placed too early can accidentally catch what a genuinely more specific one below it was meant to handle.

| Exception Type | This Topic's Example Meaning |
|---|---|
| ValueError | A malformed number in the file |
| FileNotFoundError | The file genuinely does not exist |
| PermissionError | No genuine permission to read the file |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, handling several distinct error types**
>
> Identify every genuinely different kind of failure your risky code could produce.Write a separate except block for each, from most to least specific.Use as e to capture the genuine error's details when a more informative response is needed.Python runs only the very first matching except block for any given failure.

![An error occurring, Python checking each except block in order, the first matching type running](images/python-multiple-except-blocks/1786102704406-270330466.png)

---

## 4. Architecture & System Design

### 4.1 Genuinely specific error handling throughout real code

Real, professional error handling genuinely distinguishes between different failure types, exactly this topic's data import example, giving a user or developer a genuinely accurate, actionable response for whatever specifically went wrong.

---

## 5. Examples

### 5.1 A simple example

Catching ValueError and ZeroDivisionError separately in one try statement.

### 5.2 A slightly bigger example

The three-way data import error handling from this topic's real-life example, worked out fully.

### 5.3 A real-world production example

> **Real-world production example**
>
> An API client library catches ConnectionError, TimeoutError, and a genuine authentication failure separately, retrying automatically for a timeout, alerting immediately for an authentication problem, and logging a connection issue for later investigation, exactly this topic's pattern of genuinely distinct responses for distinct failure types.

---

## 6. Code Implementation

Here is the three-way data import error handling example from this topic, worked out fully in code.

```python
def process_record(record_text):
    try:
        value = int(record_text)
        result = 100 / value
        print(f"Processed value {value}, result: {result}")
    except ValueError:
        print(f"'{record_text}' is not a valid number")
    except ZeroDivisionError:
        print("Cannot process a zero value")

process_record("25")
process_record("abc")
process_record("0")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, multiple except blocks use nothing beyond core built-in Python syntax.
- The exception hierarchy, covered later in this module, explaining exactly how Python's built-in error types genuinely relate to each other.
- else and finally, covered in the next topic, extending this exact same error-handling structure further.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Responds to each genuinely different kind of failure with an appropriate, specific message or action.
- Keeps error-handling logic organized and genuinely readable, one clear block per failure type.
- as e gives you access to the actual error's details for a genuinely more informative response.

### 8.2 Limitations

- Genuinely many except blocks for every conceivable error can make a function harder to read at a glance.
- Incorrect ordering can cause a more general except block to accidentally catch what a specific one below it should have handled.

### 8.3 Alternatives to consider

For several genuinely different exception types needing the exact same response, catching them together with a tuple, except (TypeA, TypeB):, avoids genuinely repetitive, duplicated except blocks.

---

## 9. Best Practices

- Order except blocks from most specific to most general, exactly Module 5's elif ladder ordering lesson applied here.
- Use as e when the genuine error's specific details would help produce a more informative response.
- Group genuinely related exception types together with a tuple when they deserve an identical response.

---

## 10. Real Company Usage

API client libraries, exactly this topic's production example, distinguish between connection, timeout, and authentication failures, responding to each genuinely appropriately.

Data import and processing tools commonly catch several distinct error types separately, exactly this topic's core example, giving genuinely accurate feedback about what specifically went wrong.

Financial and payment systems are especially careful to distinguish between genuinely different failure types, since the correct response, retry, alert, or log, depends entirely on which one actually occurred.

---

## 11. Hands-on Project

Let us build a small program processing a batch of user records, handling several genuinely distinct kinds of malformed data separately.

```python
records = [
    {"name": "Priya", "age": "28"},
    {"name": "Rohan", "age": "not a number"},
    {"name": "Aarav"},
    {"name": "Sneha", "age": "-5"},
]

for record in records:
    try:
        name = record["name"]
        age = int(record["age"])
        if age < 0:
            raise ValueError("Age cannot be negative")
        print(f"{name}: {age} years old, processed successfully")
    except KeyError:
        print(f"{record.get('name', 'Unknown')}: missing age field")
    except ValueError as e:
        print(f"{record['name']}: invalid age, {e}")
```

This program previews the next topic's raising exceptions, but you can already see multiple except blocks correctly distinguishing between a genuinely missing field, KeyError, and a genuinely invalid value, ValueError, giving each record a specific, accurate response exactly matching what actually went wrong with its data.

---

## 12. Production Tips & Debugging

- Order except blocks from most specific to most general, avoiding a broader type accidentally catching a more specific one.
- Use as e to log or display the genuine error's actual message, especially helpful during debugging.
- Group exception types with a tuple when they genuinely deserve the exact same handling response.

> **Common mistake**
>
> Placing a more general except Exception: block before a more specific except ValueError: block, causing the general block to genuinely catch every error first, meaning the specific ValueError block below it never actually runs at all.

---

## 13. Summary

Multiple except blocks let you respond to genuinely different kinds of failure appropriately and specifically, exactly the three distinct import errors in this topic's real-life example, rather than one generic response for everything.

- Each except block catches a genuinely specific exception type, checked in order from top to bottom.
- as e gives you access to the actual error's details for a more informative response.
- The next topic covers else and finally, extending try-except with code that runs only on success, or genuinely always, regardless of outcome.
