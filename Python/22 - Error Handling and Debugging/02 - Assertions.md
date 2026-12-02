# Assertions

*Python › Error Handling and Debugging*

Source: https://algorithmxlr8.io/languages/python/module-22-error-handling-and-debugging/python-assertions

The previous topic's logging genuinely records what happened, but a genuine bug can still silently produce a wrong real result long before anyone actually notices the logged warning. A Coimbatore textile mill's quality control station genuinely has a real, hard rule, if a bolt's measured weight is not genuinely positive, stop the line immediately, right there, rather than letting a genuinely broken bolt continue further down the real production process. assert weight > 0 genuinely does exactly this in code, an immediate real check, crashing loudly the instant something impossible is actually detected.

This topic covers assert, Python's own built-in tool for catching a genuinely impossible condition immediately, right where it actually happens, rather than letting a real bug travel further downstream.

![assert condition, genuinely crashes immediately if the condition is False, catches a real bug at the exact point it happens](images/python-assertions/1786106749977-887165450.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill's quality control station genuinely has a real, hard rule, a bolt's measured weight must genuinely be positive, if it is not, the line stops immediately right there, rather than letting a genuinely broken measurement travel further down the real production process undetected. assert weight_kg > 0, "Weight must be positive" genuinely does the exact same thing in code, halting the program immediately the instant an impossible real value is actually detected, exactly at the point it happened.

### 1.2 The business problem

> **The business problem**
>
> A genuinely impossible value, exactly a negative weight, can silently flow deep into a real program before finally causing a confusing, hard-to-trace failure somewhere else entirely.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> assert genuinely stops a program immediately at the exact point an impossible condition is detected, exactly the textile mill's quality control station halting the line right there, rather than letting a real bug travel further downstream.

---

## 2. Core Concepts

### 2.1 assert condition, genuinely the basic form

assert weight_kg > 0 genuinely does nothing at all if the condition is True, and genuinely raises AssertionError immediately if it is False.

### 2.2 assert condition, message, genuinely a real, helpful reason

assert weight_kg > 0, "Weight must be positive" genuinely includes a real, helpful message shown alongside the AssertionError, explaining exactly what went wrong.

### 2.3 assert versus Module 13's raise, genuinely a different real intent

assert genuinely checks for something that should be impossible if the code is correct, Module 13's raise genuinely handles a real, expected failure case, like invalid real user input.

### 2.4 Assertions genuinely can be disabled

Running Python with the -O flag genuinely strips out every assert statement entirely, real production code should genuinely never rely on assert for actual, required validation.

| Tool | Genuine Real Use |
|---|---|
| assert | Catching a genuinely impossible internal condition, mainly during development |
| Module 13's raise | Handling a real, expected failure case, like bad user input |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what assert genuinely does**
>
> assert weight_kg > 0, "Weight must be positive" genuinely evaluates the condition first.If genuinely True, execution genuinely continues to the very next line, completely silently.If genuinely False, Python genuinely raises AssertionError immediately, right there.The real message, if given, genuinely appears alongside that error for a fast, clear diagnosis.

![assert weight greater than 0, True genuinely lets the program continue silently, False genuinely raises AssertionError right there](images/python-assertions/1786106752377-548431595.png)

---

## 4. Architecture & System Design

### 4.1 A genuine safety net during development

assert genuinely acts as an internal safety net during development, exactly the textile mill's quality control station, catching a genuinely impossible internal state immediately, before real, silent, wrong output travels any further downstream.

---

## 5. Examples

### 5.1 A simple example

A genuinely simple assert directly checking a function's own real input before proceeding.

### 5.2 A slightly bigger example

assert genuinely used inside a function to verify its own real internal calculation before returning a result.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile mill's quality control script genuinely uses assert to check a measured bolt weight is positive before it is ever recorded, exactly this topic's real-life example, catching a genuinely impossible sensor reading right at the source.

---

## 6. Code Implementation

Here is the textile mill's quality control check from this topic's production example, worked out fully in code.

```python
def record_bolt_weight(bolt_id, weight_kg):
    assert weight_kg > 0, f"Bolt {bolt_id}: weight must be positive, got {weight_kg}"
    assert weight_kg < 500, f"Bolt {bolt_id}: weight {weight_kg}kg is impossibly heavy"
    print(f"Bolt {bolt_id}: recorded weight {weight_kg}kg")

record_bolt_weight("B101", 45.5)
record_bolt_weight("B102", 60.2)

try:
    record_bolt_weight("B103", -5)
except AssertionError as e:
    print(f"Quality control caught a problem: {e}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, assert is a core built-in Python keyword.
- Module 13's exception handling, AssertionError is genuinely catchable with try/except exactly like any other real exception.
- Module 24's testing, where assert genuinely forms the entire real foundation of how test correctness gets actually verified.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches a genuinely impossible internal condition immediately, exactly the textile mill's quality control station stopping the line right there.
- A real, optional message, exactly this topic's weight check, gives a genuinely fast, clear diagnosis.
- Genuinely quick and simple to write, one single real line for a critical, internal sanity check.

### 8.2 Limitations

- Genuinely disabled entirely when Python runs with -O, never rely on assert for real, required validation in production.
- Overusing assert for genuinely expected, real user-facing errors, exactly bad input, is the wrong real tool, Module 13's raise fits that case instead.

### 8.3 Alternatives to consider

For a genuinely expected, real failure case that user-facing code must handle gracefully, Module 13's raise with a proper real exception remains the correct, more suitable tool.

---

## 9. Best Practices

- Use assert genuinely only for conditions that should be impossible if the code itself is correct.
- Always include a genuine, helpful message, exactly this topic's weight check, explaining precisely what went wrong.
- Never rely on assert for real, required validation of external, real user input, use Module 13's raise there instead.

---

## 10. Real Company Usage

Development and testing environments at genuinely real companies rely heavily on assert to catch a genuinely impossible internal state early, before it ever reaches real, production traffic.

Module 24's testing frameworks, covered soon, are genuinely built almost entirely on top of assert, checking that real, expected results actually match.

---

## 11. Hands-on Project

Let us build a small program using assert to genuinely validate student marks before recording them.

```python
def record_marks(student_name, marks):
    assert isinstance(marks, (int, float)), f"{student_name}: marks must be a number"
    assert 0 <= marks <= 100, f"{student_name}: marks {marks} must be between 0 and 100"
    print(f"{student_name}: {marks} marks recorded")

record_marks("Ananya", 88)
record_marks("Ravi", 72)

try:
    record_marks("Meera", 150)
except AssertionError as e:
    print(f"Validation failed: {e}")

try:
    record_marks("Kiran", -10)
except AssertionError as e:
    print(f"Validation failed: {e}")
```

Run this program and see assert genuinely catch two distinctly impossible mark values immediately, exactly this topic's quality control idea, each with a genuinely clear, specific real message explaining exactly what went wrong.

---

## 12. Production Tips & Debugging

- An AssertionError with no genuine message almost always means the assert statement itself needs a clearer, second string argument added.
- Never rely on assert alone to genuinely validate real, external user input in production, exactly Module 13's raise for that purpose instead.
- Use assert freely and generously during development to catch a genuinely impossible internal state as early as possible.

> **Common mistake**
>
> Genuinely using assert to validate real, external user input in production code, running Python with the -O flag entirely strips out every assert statement, silently removing that validation altogether and letting genuinely invalid data through untouched.

---

## 13. Summary

assert genuinely stops a program immediately at the exact point an impossible condition is detected, exactly the Coimbatore textile mill's quality control station halting the line right there, rather than letting a real bug travel further downstream.

- assert condition, message genuinely raises AssertionError immediately if condition is False.
- Reserve assert genuinely for internal sanity checks, not real, external user input validation, that remains Module 13's raise.
- The next topic, debugging with pdb, covers genuinely stepping through a program interactively once a real bug has actually been detected.
