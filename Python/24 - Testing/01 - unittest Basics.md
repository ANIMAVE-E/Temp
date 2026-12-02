# unittest Basics

*Python › Testing*

Source: https://algorithmxlr8.io/languages/python/module-24-testing/python-unittest-basics

Module 22's writing defensive code genuinely checked input at the front door, but how does anyone genuinely know that entire function still works correctly after being changed six months later? A Coimbatore textile mill genuinely does not eyeball a finished bolt of cloth once and trust it forever, every single new production batch runs through the exact same, real, repeatable quality checks again. unittest.TestCase genuinely gives Python code that same real, repeatable checking, write the check once, and it genuinely re-verifies correctness every single time the code changes.

This topic covers unittest, Python's own built-in testing framework, genuinely part of the standard library, the first of two testing approaches this module covers.

![unittest dot TestCase, genuinely automated repeatable real checks, replaces manually re-running a script every time](images/python-unittest-basics/1786107384015-546499540.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill genuinely never eyeballs one finished bolt of cloth once and trusts every future batch forever, every single new production run genuinely goes through the exact same, real, repeatable quality checks again, weight, color, tensile strength, every single time. class TestPricing(unittest.TestCase): def test_discount_applies_correctly(self): genuinely does the same thing for code, a real, repeatable check that runs identically every single time, catching a genuine regression the instant it happens.

### 1.2 The business problem

> **The business problem**
>
> Manually running a script once to genuinely confirm it works, exactly how every hands-on project across this entire course was verified, provides genuinely no protection against a future change silently breaking that same code.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> unittest genuinely gives a real, repeatable way to verify correctness automatically, exactly the textile mill's repeated quality checks on every single new batch, rather than trusting one manual, one-time check forever.

---

## 2. Core Concepts

### 2.1 unittest.TestCase, genuinely a real test class

class TestPricing(unittest.TestCase): genuinely creates a real test class, exactly Module 15's inheritance, inheriting from TestCase to gain a whole real toolkit of checking methods.

### 2.2 A test method, genuinely starting with test_

def test_discount_applies_correctly(self): genuinely must start with test_, this real naming convention is exactly how unittest automatically discovers and runs it.

### 2.3 self.assertEqual(), genuinely checking a real expected result

self.assertEqual(calculate_discount(100, 10), 90) genuinely checks the real, actual result matches the real, expected one, failing loudly and clearly if it does not.

### 2.4 unittest.main(), genuinely running every real test

unittest.main(), called at the bottom of a test file, genuinely discovers and runs every test_ method automatically, reporting pass or fail for each one separately.

| unittest Method | Genuine Real Check |
|---|---|
| assertEqual(a, b) | a genuinely equals b |
| assertTrue(x) | x is genuinely truthy, Module 5 |
| assertRaises(Error) | The code genuinely raises Error, Module 13 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what unittest genuinely does**
>
> Write a class inheriting from unittest.TestCase.Add a real method starting with test_, checking one specific, genuine behavior.Use self.assertEqual() or similar to genuinely compare actual versus expected.Run the file, unittest.main() genuinely discovers and runs every test, reporting results.

![test file runs, every test method genuinely runs on its own, pass or fail genuinely reported for each one separately](images/python-unittest-basics/1786107386237-295679899.png)

---

## 4. Architecture & System Design

### 4.1 A genuine safety net for future changes

A real test suite genuinely acts as a safety net, exactly the textile mill's repeated quality checks, catching a genuine regression the moment a future change accidentally breaks something that used to work correctly.

---

## 5. Examples

### 5.1 A simple example

A minimal TestCase genuinely checking a simple add() function with a few different real inputs.

### 5.2 A slightly bigger example

assertRaises() genuinely used to confirm a function correctly raises Module 13's ValueError on genuinely invalid input.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile mill's pricing module from earlier in this course, exactly Module 17's pricing.py, genuinely gets a real TestPricing suite here, verifying calculate_tax() and final_amount() continue working correctly every single time that file is genuinely changed.

---

## 6. Code Implementation

Here is the textile mill's pricing test suite from this topic's production example, worked out fully in code.

```python
import unittest

def calculate_tax(amount):
    return round(amount * 0.05, 2)

def final_amount(amount, discount_percent=0):
    discount = round(amount * discount_percent / 100, 2)
    taxed_amount = amount - discount
    tax = calculate_tax(taxed_amount)
    return round(taxed_amount + tax, 2)

class TestPricing(unittest.TestCase):
    def test_calculate_tax(self):
        self.assertEqual(calculate_tax(1000), 50.0)

    def test_final_amount_no_discount(self):
        self.assertEqual(final_amount(1000), 1050.0)

    def test_final_amount_with_discount(self):
        self.assertEqual(final_amount(1000, discount_percent=10), 945.0)

if __name__ == "__main__":
    unittest.main()
```

---

## 7. Libraries & Ecosystem

- unittest, genuinely part of Python's own standard library, no separate installation needed at all.
- Module 15's inheritance, TestCase genuinely relies directly on that exact same real mechanism.
- Module 24's next topic, pytest, a genuinely popular, more concise real alternative to unittest.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely built into Python's own standard library, no external installation needed at all.
- Provides a genuinely rich toolkit of assert methods, exactly this topic's table, beyond plain Module 13 raise checks.
- Automatically genuinely discovers and runs every test_ method, no manual listing required.

### 8.2 Limitations

- The required class-based structure, exactly unittest.TestCase, genuinely feels more verbose than the next topic's pytest style.
- self.assertEqual(a, b) genuinely reads less naturally than a plain assert a == b for a quick, simple check.

### 8.3 Alternatives to consider

The very next topic, pytest, genuinely offers a more concise, widely favored real alternative for most modern Python testing.

---

## 9. Best Practices

- Name every genuine test method starting with test_, required for unittest to actually discover it.
- Write one genuine test method per specific behavior, exactly this topic's three separate pricing tests.
- Use assertRaises() to genuinely verify Module 13's exceptions are correctly raised on invalid input.

---

## 10. Real Company Usage

Legacy and enterprise Python codebases at genuinely real companies commonly still use unittest, its long real history in the standard library makes it a genuinely safe, dependency-free choice.

Understanding unittest's real, class-based structure remains a genuinely useful skill even at companies that have since moved to the next topic's pytest.

---

## 11. Hands-on Project

Let us build a small genuine test suite for a student grading function, using unittest throughout.

```python
import unittest

def grade_for_marks(marks):
    if marks >= 90:
        return "A"
    elif marks >= 75:
        return "B"
    elif marks >= 40:
        return "C"
    return "Fail"

class TestGrading(unittest.TestCase):
    def test_grade_a(self):
        self.assertEqual(grade_for_marks(95), "A")

    def test_grade_b(self):
        self.assertEqual(grade_for_marks(80), "B")

    def test_grade_c(self):
        self.assertEqual(grade_for_marks(50), "C")

    def test_grade_fail(self):
        self.assertEqual(grade_for_marks(20), "Fail")

    def test_boundary_case(self):
        self.assertEqual(grade_for_marks(90), "A")

if __name__ == "__main__":
    unittest.main()
```

Run this file directly and see unittest genuinely discover and run all five test methods automatically, exactly this topic's core idea, reporting each one's pass or fail status individually, a genuinely repeatable check on grade_for_marks() forever afterward.

---

## 12. Production Tips & Debugging

- A test genuinely not running at all almost always means its method name does not actually start with test_.
- Test genuine edge cases explicitly, exactly this topic's boundary case at exactly 90 marks.
- Run the entire test file after every genuine code change, catching a real regression immediately rather than much later.

> **Common mistake**
>
> Genuinely forgetting to inherit from unittest.TestCase, a plain class with test_ methods never actually gets discovered or run by unittest.main() at all, the tests silently never execute.

---

## 13. Summary

unittest genuinely gives Python code a real, repeatable way to verify correctness automatically, exactly the Coimbatore textile mill's repeated quality checks on every single new production batch.

- A class inheriting from unittest.TestCase, with methods starting with test_, forms the genuine, core structure.
- self.assertEqual(), assertTrue(), and assertRaises() cover the most common real checks needed.
- The next topic, pytest, covers a genuinely more concise, widely favored alternative testing approach.
