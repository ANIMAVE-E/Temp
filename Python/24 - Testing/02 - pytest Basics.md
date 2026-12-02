# pytest Basics

*Python › Testing*

Source: https://algorithmxlr8.io/languages/python/module-24-testing/python-pytest-basics

The previous topic's unittest genuinely required a real class, self, and self.assertEqual() for even the simplest possible check. A Coimbatore textile mill genuinely trains a new quality inspector faster using a short, plain checklist rather than a thick, formal procedures manual, both genuinely verify the exact same real things, one is simply far quicker to actually write and read. pytest genuinely does the same thing for testing, def test_discount_applies_correctly(): with a plain assert inside, no class, no self, required at all.

This topic covers pytest, a genuinely popular, widely favored real alternative to the previous topic's unittest, installed via Module 17's pip.

![a plain function plus plain assert, no class no self genuinely required at all, pytest genuinely discovers it automatically](images/python-pytest-basics/1786107439247-805630391.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill genuinely trains a new quality inspector faster with a short, plain real checklist rather than a thick, formal procedures manual, both genuinely verify the exact same real things, weight, color, tensile strength, one simply takes far less effort to actually write and read every single day. def test_discount_applies_correctly(): assert calculate_discount(100, 10) == 90 genuinely achieves the exact same real verification as the previous topic's unittest class, in far fewer real lines.

### 1.2 The business problem

> **The business problem**
>
> The previous topic's unittest.TestCase, self.assertEqual(), and the required real class structure genuinely add noticeable ceremony for even the simplest, most straightforward possible check.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> pytest genuinely lets a test be written as a plain function with a plain assert, exactly the textile mill's quicker checklist, dramatically reducing the previous topic's real, required ceremony.

---

## 2. Core Concepts

### 2.1 pip install pytest, genuinely Module 17's pip in action

pytest genuinely is not part of the standard library, unlike the previous topic's unittest, it is installed with pip install pytest, exactly Module 17's pip and PyPI topic.

### 2.2 A plain function, genuinely no class needed

def test_discount_applies_correctly(): genuinely needs no surrounding class or self at all, a real, plain top-level function is entirely sufficient.

### 2.3 Plain assert, genuinely no special methods needed

assert calculate_discount(100, 10) == 90 genuinely uses Module 22's plain assert directly, pytest automatically genuinely produces a clear, detailed failure message if it fails.

### 2.4 pytest command, genuinely running from the terminal

Running pytest directly in the terminal genuinely discovers and runs every test_ function across every file matching test_*.py automatically.

| unittest, Previous Topic | pytest, This Topic |
|---|---|
| class TestX(unittest.TestCase): | A plain function, no class needed |
| self.assertEqual(a, b) | assert a == b |
| unittest.main() | The pytest terminal command |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what pytest genuinely does**
>
> pip install pytest, exactly Module 17's pip, one real, one-time setup step.Write def test_something(): with a plain assert inside, in a file genuinely named test_*.py.Run pytest in the terminal, no unittest.main() or class required at all.pytest genuinely discovers, runs, and clearly reports every matching test function.

![pytest command runs, genuinely finds every test underscore function, clear genuinely readable pass fail output per test](images/python-pytest-basics/1786107444205-70466585.png)

---

## 4. Architecture & System Design

### 4.1 Convention genuinely over required ceremony

pytest genuinely relies on real naming convention, test_*.py files and test_ functions, rather than the previous topic's required class structure, exactly the textile mill's quicker checklist replacing a thick, formal manual for the exact same real result.

---

## 5. Examples

### 5.1 A simple example

The previous topic's add() function, tested here with a genuinely plain pytest function instead of a full unittest class.

### 5.2 A slightly bigger example

pytest.raises(), genuinely pytest's own equivalent of the previous topic's assertRaises(), verifying Module 13's ValueError correctly.

### 5.3 A real-world production example

> **Real-world production example**
>
> The previous topic's TestPricing suite, testing Module 17's pricing.py, is genuinely rewritten here as plain pytest functions, exactly this topic's core comparison, achieving the exact same real verification with noticeably less code.

---

## 6. Code Implementation

Here is the previous topic's pricing test suite, genuinely rewritten with pytest, worked out fully in code.

```python
import pytest

def calculate_tax(amount):
    return round(amount * 0.05, 2)

def final_amount(amount, discount_percent=0):
    discount = round(amount * discount_percent / 100, 2)
    taxed_amount = amount - discount
    tax = calculate_tax(taxed_amount)
    return round(taxed_amount + tax, 2)

def test_calculate_tax():
    assert calculate_tax(1000) == 50.0

def test_final_amount_no_discount():
    assert final_amount(1000) == 1050.0

def test_final_amount_with_discount():
    assert final_amount(1000, discount_percent=10) == 945.0

def test_negative_amount_raises():
    with pytest.raises(TypeError):
        calculate_tax("not a number")
```

---

## 7. Libraries & Ecosystem

- pytest, genuinely installed via Module 17's pip, one of the most widely used third-party Python packages.
- The previous topic's unittest, both genuinely test the exact same code, pytest simply reads more concisely.
- Module 24's next topic, assertions in tests, covers pytest's real assert output in far more detail.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely far less boilerplate than the previous topic's unittest, exactly this topic's side-by-side comparison.
- Plain assert genuinely reads more naturally than self.assertEqual().
- A genuinely rich third-party ecosystem of pytest plugins extends it well beyond the standard library alone.

### 8.2 Limitations

- Requires a genuinely separate pip install, unlike the previous topic's unittest, which ships built into Python itself.
- A genuinely older, legacy codebase may already be built around unittest, switching entirely carries real, migration effort.

### 8.3 Alternatives to consider

For a genuinely small script needing zero external dependencies at all, the previous topic's unittest remains a perfectly valid, dependency-free choice.

---

## 9. Best Practices

- Prefer pytest for genuinely new projects, most of the modern, real Python ecosystem has converged on it.
- Name test files genuinely starting with test_, exactly test_pricing.py, for automatic discovery.
- Use pytest.raises() to genuinely verify Module 13's exceptions, exactly this topic's core example.

---

## 10. Real Company Usage

The overwhelming majority of genuinely modern, real Python projects and companies default to pytest over the previous topic's unittest for new, everyday test writing.

pytest's genuinely rich plugin ecosystem, covering everything from Module 23's async testing to coverage reporting, is a major, real reason for its widespread real adoption.

---

## 11. Hands-on Project

Let us rebuild the previous topic's student grading test suite, now genuinely using pytest instead of unittest.

```python
import pytest

def grade_for_marks(marks):
    if marks >= 90:
        return "A"
    elif marks >= 75:
        return "B"
    elif marks >= 40:
        return "C"
    return "Fail"

def test_grade_a():
    assert grade_for_marks(95) == "A"

def test_grade_b():
    assert grade_for_marks(80) == "B"

def test_grade_c():
    assert grade_for_marks(50) == "C"

def test_grade_fail():
    assert grade_for_marks(20) == "Fail"

def test_boundary_case():
    assert grade_for_marks(90) == "A"

def test_invalid_input_raises():
    with pytest.raises(TypeError):
        grade_for_marks("ninety")
```

Run pytest directly in the terminal on this file and see all six tests genuinely discovered and run automatically, exactly this topic's core idea, the exact same real verification as the previous topic's unittest version, written noticeably more concisely.

---

## 12. Production Tips & Debugging

- Run pytest -v in the terminal for genuinely more detailed, verbose output showing every individual test name.
- A genuinely failing plain assert automatically shows pytest's own detailed comparison, no extra message string strictly required.
- Keep test files genuinely named test_*.py or *_test.py, matching pytest's real, automatic discovery convention.

> **Common mistake**
>
> Genuinely forgetting the pip install pytest step before running the pytest command, resulting in a confusing "command not found" error, exactly Module 17's pip topic's core, standard setup requirement.

---

## 13. Summary

pytest genuinely lets a test be written as a plain function with a plain assert, exactly the Coimbatore textile mill's quicker checklist, dramatically reducing the previous topic's unittest ceremony while verifying the exact same real correctness.

- No class or self genuinely needed, a plain test_ function with assert is entirely sufficient.
- pytest.raises() genuinely mirrors the previous topic's assertRaises(), verifying Module 13's exceptions correctly.
- The next topic, assertions in tests, looks more closely at exactly how pytest's plain assert produces such genuinely helpful failure output.
