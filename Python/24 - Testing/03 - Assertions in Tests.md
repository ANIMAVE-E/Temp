# Assertions in Tests

*Python › Testing*

Source: https://algorithmxlr8.io/languages/python/module-24-testing/python-assertions-in-tests

Module 22's plain assert genuinely raised AssertionError with whatever message was manually typed, but the previous topic's pytest tests never seemed to need one at all. A Coimbatore textile mill's quality inspector genuinely does not just say "failed" when a bolt does not meet spec, they genuinely record the exact real measurement taken versus the exact real standard expected, side by side, for a fast, clear diagnosis. pytest genuinely does the same thing automatically, showing the real, actual value against the real, expected one the instant a test assert fails.

This topic looks closely at exactly how assertions genuinely behave inside pytest tests, building directly on both Module 22's assert and the previous topic's pytest foundation.

![a failing test assert, pytest genuinely shows both real values automatically, far more detail than Module 22 plain assert](images/python-assertions-in-tests/1786107501388-253822711.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore textile mill's quality inspector genuinely never just writes "failed" on a rejected bolt's tag, they record the exact real measurement taken, "weight 42kg", right alongside the exact real standard expected, "should be 45kg", giving anyone reviewing it later an immediate, real, clear diagnosis. assert final_amount(1000, 10) == 945.0 failing inside a pytest test genuinely does the exact same thing automatically, showing both the real, actual computed value and the real, expected one side by side.

### 1.2 The business problem

> **The business problem**
>
> A genuinely bare AssertionError with no real detail, exactly Module 22's plain assert without a message, forces a developer to manually add print() statements just to see what actually went wrong.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> pytest genuinely rewrites a failing assert to show both the real, actual and real, expected values automatically, exactly the textile mill inspector's side-by-side comparison, without needing a manually written message at all.

---

## 2. Core Concepts

### 2.1 assert automatically genuinely explained, pytest's own rewriting

pytest genuinely rewrites a plain assert a == b internally, so a failure automatically shows both real values, unlike Module 22's standalone assert, which shows nothing extra without a manual message.

### 2.2 Comparing collections, genuinely detailed real diffs

assert my_list == [1, 2, 3] genuinely produces a real, detailed diff showing exactly which real items differ, when comparing Module 8 lists or Module 10 dictionaries.

### 2.3 pytest.approx(), genuinely comparing real floating-point values

assert result == pytest.approx(0.3) genuinely handles Module 2's floating-point precision quirks correctly, avoiding a false failure from a tiny, real rounding difference.

### 2.4 A genuinely custom failure message, still supported

assert result == expected, "A genuinely clear, custom explanation" still genuinely works exactly like Module 22's assert, shown alongside pytest's own automatic detail.

| Assert Style | Genuine Real Detail On Failure |
|---|---|
| Module 22's plain assert, no message | Genuinely just AssertionError, no detail |
| pytest's assert a == b | Genuinely both real values shown automatically |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what a failing pytest assert genuinely shows**
>
> Write assert final_amount(1000, 10) == 945.0 inside a real test function.If the real function genuinely returns 950.0 instead, the assert genuinely fails.pytest genuinely shows "assert 950.0 == 945.0" directly in its output.The real, exact mismatch is immediately visible, no manual print() debugging needed.

![assert result equals expected fails, pytest genuinely rewrites it internally, shows the real actual left and right values side by side](images/python-assertions-in-tests/1786107504044-184155742.png)

---

## 4. Architecture & System Design

### 4.1 Diagnosis genuinely built directly into failure

pytest genuinely builds real diagnosis directly into every failed assert, exactly the textile mill inspector's side-by-side comparison, removing the real, extra step of manually adding debugging output after a test genuinely fails.

---

## 5. Examples

### 5.1 A simple example

A genuinely simple, deliberately failing assert, showing pytest's automatic, real detailed output directly.

### 5.2 A slightly bigger example

pytest.approx() genuinely used to correctly compare two real floating-point results that would otherwise falsely fail.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore textile mill's pricing tests from earlier in this module genuinely use pytest.approx() to correctly compare computed real tax amounts, exactly this topic's core lesson, avoiding a false test failure from Module 2's floating-point rounding quirks.

---

## 6. Code Implementation

Here is the textile mill's pricing tests, genuinely using pytest.approx() correctly, worked out fully in code.

```python
import pytest

def calculate_tax(amount, rate=0.18):
    return amount * rate

def test_tax_calculation_exact_match_fails():
    result = calculate_tax(299.99)
    assert result != 53.9982

def test_tax_calculation_with_approx():
    result = calculate_tax(299.99)
    assert result == pytest.approx(53.9982, rel=1e-3)

def test_bolt_measurements_list():
    measured_weights = [45.2, 46.1, 44.8]
    expected_weights = [45.2, 46.1, 44.9]
    assert measured_weights != expected_weights
```

---

## 7. Libraries & Ecosystem

- pytest, genuinely the same real package from the previous topic, installed via Module 17's pip.
- Module 22's assertions, this topic genuinely extends that exact same core idea inside pytest's own real, testing context.
- Module 2's floating-point numbers, pytest.approx() genuinely exists specifically to handle that real precision quirk correctly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely shows both real, actual and expected values automatically, no manual message required at all.
- Collection comparisons genuinely produce a real, detailed diff, exactly this topic's list example.
- pytest.approx() genuinely solves Module 2's real floating-point comparison problem cleanly.

### 8.2 Limitations

- This genuinely detailed rewriting is specific to pytest, the previous topic's unittest does not behave the exact same way by default.
- A genuinely very large collection's diff output can become long and harder to scan quickly.

### 8.3 Alternatives to consider

A genuinely custom, explicit message, exactly assert a == b, "explanation", remains useful for a case where pytest's automatic detail alone is not genuinely clear enough.

---

## 9. Best Practices

- Trust pytest's genuinely automatic detail for most everyday assert failures, a manual message is often unnecessary.
- Always use pytest.approx() when genuinely comparing floating-point results, exactly this topic's tax calculation example.
- Add a genuinely custom message only when pytest's automatic output alone would not be clear enough on its own.

---

## 10. Real Company Usage

Test suites at genuinely real companies rely heavily on pytest's automatic, real assert detail to speed up debugging a failing test immediately, without extra manual effort.

pytest.approx() is a genuinely common, real requirement in test suites for companies working with financial or scientific real calculations involving floating-point numbers.

---

## 11. Hands-on Project

Let us build a small genuine test suite deliberately including a few failures, to see pytest's real, automatic detail directly.

```python
import pytest

def average_marks(marks_list):
    return sum(marks_list) / len(marks_list)

def test_average_correct():
    assert average_marks([80, 90, 100]) == 90

def test_average_with_floats():
    result = average_marks([78.5, 85.3, 91.2])
    assert result == pytest.approx(85.0, rel=1e-2)

def test_average_deliberately_wrong():
    result = average_marks([60, 70, 80])
    assert result == 75

def test_marks_list_matches():
    result = [80, 90, 100]
    expected = [80, 90, 95]
    assert result == expected
```

Run pytest on this file and see the last two tests genuinely fail with pytest's own automatic, real detailed output, exactly this topic's core idea, showing precisely which real value or list item differs, without any manual print() debugging needed.

---

## 12. Production Tips & Debugging

- Read pytest's own automatic assert output first, exactly this topic's core habit, before reaching for a manual print() statement.
- Use pytest.approx() genuinely whenever a test compares a computed floating-point result, avoiding a false, precision-based failure.
- Run pytest -v for genuinely more detailed, per-test output when several tests fail at once.

> **Common mistake**
>
> Genuinely comparing two floating-point results with a plain == instead of pytest.approx(), exactly Module 2's dynamic typing gotcha resurfacing here, a test can genuinely fail due to a tiny, real rounding difference even when the underlying logic is entirely correct.

---

## 13. Summary

pytest genuinely rewrites a failing assert to show both the real, actual and real, expected values automatically, exactly the Coimbatore textile mill inspector's side-by-side measurement comparison, without needing a manually written message at all.

- A failing assert a == b genuinely shows both real values directly in pytest's own output.
- pytest.approx() genuinely handles Module 2's floating-point comparison correctly, avoiding a false failure.
- The next topic, mocking with unittest.mock, covers genuinely testing code that depends on something slow or external, like a real network call.
