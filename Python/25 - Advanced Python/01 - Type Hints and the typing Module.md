# Type Hints and the typing Module

*Python › Advanced Python*

Source: https://algorithmxlr8.io/languages/python/module-25-advanced-python/python-type-hints-and-the-typing-module

Module 2's dynamic typing let any variable genuinely hold any type at all, wonderfully flexible, but a function's real, intended input type has been left unstated across every single one of this course's 24 modules so far. A Coimbatore courier company genuinely writes a real, expected weight range directly on every parcel intake form, "expected: 1-50kg", a genuine, helpful real guide for the staff member filling it in, even though nothing physically stops them from writing something else entirely. def calculate_tax(amount: float) -> float: genuinely does the same thing for code.

This topic covers type hints, the first topic of this course's final module, adding genuine, optional documentation about expected types directly into function signatures, building on Module 2's dynamic typing foundation.

![def with colon annotations, genuinely documents expected types directly, Python itself never enforces them at runtime](images/python-type-hints-and-the-typing-module/1786107710387-321588151.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore courier company genuinely writes an expected weight range directly on every parcel intake form, "expected: 1 to 50kg", a genuinely helpful, real guide for the staff member filling it in, even though nothing physically stops someone from writing a wildly different, invalid real number there instead. def calculate_tax(amount: float) -> float: genuinely does the same thing, documenting that amount is expected to genuinely be a float, and the real result will genuinely be one too, purely as guidance.

### 1.2 The business problem

> **The business problem**
>
> Every function written across this entire course so far genuinely left its real, expected argument and return types unstated, forcing a reader to genuinely guess or trace through the actual code to understand them.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Type hints genuinely document a function's expected types directly in its own signature, exactly the courier company's weight range guide, making real intent immediately clear without changing Module 2's dynamic typing at all.

---

## 2. Core Concepts

### 2.1 Parameter hints, genuinely name: type

def calculate_tax(amount: float): genuinely documents that amount is expected to be a float, exactly Module 2's type, written directly after a colon.

### 2.2 Return hints, genuinely -> type

def calculate_tax(amount: float) -> float: genuinely documents the real, expected return type too, written after an arrow following the closing parenthesis.

### 2.3 typing.List, typing.Dict, genuinely hinting collections

from typing import List genuinely lets a hint express a Module 8 list's real content type, def process_orders(orders: List[dict]) -> None:, documenting a list of dictionaries specifically.

### 2.4 Optional[type], genuinely allowing None too

Optional[str] genuinely means the real value could be a string or Module 2's None, exactly a function parameter with a genuinely optional, real default.

| Hint | Genuine Real Meaning |
|---|---|
| amount: float | amount is genuinely expected to be a float |
| -> float | The function genuinely returns a float |
| List[dict] | A genuine list containing dictionaries |
| Optional[str] | Genuinely a string, or None |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what a type hint genuinely does**
>
> Write def calculate_tax(amount: float) -> float:, genuinely documenting the expected types.Python itself genuinely runs the function completely normally, hints are never checked at runtime at all.An IDE or a real tool like mypy genuinely reads the hints and flags a mismatch before the code even runs.A reader genuinely understands the real, intended types immediately, without tracing through the actual logic.

![a tool like an IDE reads the hints, flags a genuine mismatch before the code even runs, Python itself genuinely still runs regardless](images/python-type-hints-and-the-typing-module/1786107713123-103268888.png)

---

## 4. Architecture & System Design

### 4.1 Documentation genuinely checked by tools, not Python itself

Type hints genuinely function as real, structured documentation that external tools, an IDE or mypy, genuinely check, Python's own interpreter itself genuinely ignores them entirely at runtime, exactly the courier form's weight guide, a real, helpful signal, not a physical, enforced restriction.

---

## 5. Examples

### 5.1 A simple example

A genuinely simple function with parameter and return hints, called correctly and then genuinely incorrectly, showing Python still runs both regardless.

### 5.2 A slightly bigger example

List[dict] and Optional[str] genuinely used together on a function processing real, structured order data.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore courier company's dispatch function genuinely gains type hints directly, def dispatch_parcel(parcel_id: str, weight_kg: float, destination: Optional[str] = None) -> str:, exactly this topic's real-life example, making its real, intended usage immediately clear to any developer reading it.

---

## 6. Code Implementation

Here is the courier company's dispatch function with type hints from this topic's production example, worked out fully in code.

```python
from typing import List, Optional, Dict

def dispatch_parcel(parcel_id: str, weight_kg: float, destination: Optional[str] = None) -> str:
    dest = destination if destination else "Unassigned"
    return f"Parcel {parcel_id} ({weight_kg}kg) dispatched to {dest}"

def summarize_parcels(parcels: List[Dict[str, float]]) -> float:
    return sum(p["weight_kg"] for p in parcels)

print(dispatch_parcel("PCL6001", 3.5, "Chennai"))
print(dispatch_parcel("PCL6002", 1.2))

total = summarize_parcels([{"weight_kg": 3.5}, {"weight_kg": 1.2}, {"weight_kg": 4.8}])
print(f"Total weight: {total}kg")
```

---

## 7. Libraries & Ecosystem

- typing, genuinely part of Python's own standard library, providing List, Dict, and Optional used here.
- mypy, a genuinely popular, third-party tool installed via Module 17's pip, that actually checks type hints for real mismatches.
- Module 25's next topic, dataclasses, uses type hints as a genuinely core, required part of its own syntax.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes a function's genuinely intended types immediately clear, exactly the courier company's weight guide.
- An IDE genuinely uses hints for real, helpful autocomplete and early error detection, before code even runs.
- A separate tool, exactly mypy, can genuinely catch a real type mismatch as a static check, without running the code at all.

### 8.2 Limitations

- Python itself genuinely never enforces hints at runtime, exactly this topic's core lesson, a wrong type still runs without error unless a separate tool checks it.
- Adding hints genuinely everywhere in a small, simple script can feel like unnecessary, real extra ceremony.

### 8.3 Alternatives to consider

For a genuinely small, throwaway script, exactly most hands-on projects earlier in this course, skipping type hints entirely remains perfectly fine, Module 2's dynamic typing works well without them.

---

## 9. Best Practices

- Add type hints genuinely to any function that will be used by other real developers or across multiple, real files.
- Use Optional[type] genuinely whenever None is a real, valid possibility, exactly a genuinely optional parameter.
- Run mypy periodically on a genuinely real project to catch a type mismatch before it ever reaches production.

---

## 10. Real Company Usage

Nearly every genuinely large, real Python codebase at a professional company uses type hints extensively, exactly this topic's dispatch_parcel example, to keep a large, real team aligned on expected types.

mypy or a genuinely similar type-checking tool is commonly wired directly into a real CI pipeline, catching a type mismatch automatically before code merges.

---

## 11. Hands-on Project

Let us build a small, genuinely type-hinted student grading system, documenting every function's real, expected types clearly.

```python
from typing import List, Optional

def calculate_average(marks: List[float]) -> float:
    return round(sum(marks) / len(marks), 2)

def grade_for_average(average: float) -> str:
    if average >= 90:
        return "A"
    elif average >= 75:
        return "B"
    elif average >= 40:
        return "C"
    return "Fail"

def student_report(name: str, marks: List[float], remarks: Optional[str] = None) -> str:
    average = calculate_average(marks)
    grade = grade_for_average(average)
    remark_text = f", Remarks: {remarks}" if remarks else ""
    return f"{name}: Average {average}, Grade {grade}{remark_text}"

print(student_report("Ananya", [88.0, 92.0, 79.0]))
print(student_report("Ravi", [55.0, 60.0, 48.0], remarks="Needs improvement"))
```

Run this program and see every function's genuine, expected types documented directly in its own signature, exactly this topic's core idea, Python itself still runs the exact same way it always would, the hints exist purely as real, helpful documentation for developers and tools.

---

## 12. Production Tips & Debugging

- Remember type hints genuinely never cause a runtime error on their own, a real bug still needs Module 13's exception handling or Module 22's defensive checks.
- Run mypy directly on a real project to genuinely catch a type mismatch statically, before ever executing the code.
- Use Optional[type] deliberately, exactly this topic's dispatch_parcel example, wherever None is genuinely a real, valid input.

> **Common mistake**
>
> Genuinely assuming a type hint like amount: float actually prevents calling the function with a real string instead, Python itself completely ignores the hint at runtime, only a genuinely separate tool like mypy, or Module 22's defensive assert, actually catches that real mismatch.

---

## 13. Summary

Type hints genuinely document a function's expected types directly in its own signature, exactly the Coimbatore courier company's weight range guide on every parcel form, without changing Module 2's dynamic typing behavior at all.

- name: type and -> type genuinely document parameter and return types, List, Dict, and Optional cover common real collection cases.
- Python itself genuinely never enforces hints at runtime, a separate tool like mypy is needed to actually check them.
- The next topic, dataclasses, covers a genuinely powerful, real use of type hints for defining clean, structured classes with far less boilerplate.
