# Pytest

*AI Engineer › FastAPI › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/pytest

Every earlier module checked endpoints by clicking through /docs. That works for one route but not for fifty routes before every release. This module replaces manual clicking with automated tests and pytest is the tool almost every Python project uses for that.

This topic covers pytest on plain Python functions. The next topics apply it to FastAPI endpoints with TestClient and then split tests into unit and integration tests.

![A test_ prefixed function pytest discovering it running automatically and reporting pass or fail](../images/pytest/1786061038658-403213008.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A Bengaluru team tested every endpoint by hand in /docs before each release. Under deadline pressure someone skipped the coupon checks and a bug that gave 25 percent off instead of 10 percent went live for a weekend. After that the team wrote pytest tests for every pricing rule. The full suite now runs in under a second on every pull request and nothing gets skipped.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Manual testing is slow and depends on someone remembering every case. The more features you add the more cases get skipped and the more bugs reach users.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> pytest finds your test functions by name and runs them all with one command and shows exactly which assertion failed and with what values. That makes checking the whole codebase cheap enough to do on every change.

---

## 2. Core Concepts

### 2.1 Test discovery

By default pytest collects files named test_*.py or *_test.py and inside them runs every function whose name starts with test_. You do not register tests anywhere. You run pytest from the project folder and it walks the folders to find them.

### 2.2 Plain assert statements

You write a normal Python assert. pytest rewrites assert statements while importing test files so a failure shows both sides of the comparison such as assert 800.0 == 750.0. For floating point results use pytest.approx because 29.9 * 0.93 gives 27.806999999999995 and not exactly 27.807.

### 2.3 Fixtures for shared setup

A fixture is a function decorated with @pytest.fixture. A test asks for it by naming it as a parameter and pytest calls the fixture and passes in the result. Code after a yield in the fixture runs as cleanup once the test finishes. Fixtures shared across many files live in a conftest.py file which pytest loads automatically.

### 2.4 Running the suite

pytest runs everything. pytest -q gives a short summary and pytest -v lists each test. pytest -k coupon runs only tests whose name contains coupon and pytest -x stops at the first failure. @pytest.mark.parametrize runs one test function with many input rows and pytest.raises checks that code raises the right exception.

| Approach | Speed and Reliability |
|---|---|
| Manual testing through /docs | Minutes per release and easy to skip a case |
| pytest suite | Seconds per run and every case runs every time |
| pytest in CI | Runs on every pull request with no one needing to remember |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing a basic pytest test**
> 
> - Write a function starting with test_ in a file named test_something.py.
> - Call the code under test with known inputs.
> - Check the result with a plain assert.
> - Run pytest and read the pass or fail report.
> - When a test fails fix the code or the test and run again.

![Manually clicking through slash docs being tedious a pytest suite running every case automatically every time](../images/pytest/1786061040737-861061558.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each test calls the function and asserts on the result. A passing assert gives a dot in the report. A failing one stops that test and pytest prints the expected and actual values. Other tests keep running.

![Calling the function asserting the result a pass or a clear failure message](../images/pytest/1786061042489-226635874.png)

---

## 5. Examples

### 5.1 A simple example

A GST helper and two tests. Save the file as test_gst.py and run pytest -q.

```python
def calculate_gst(amount: float, rate: float = 18) -> float:
    return round(amount * rate / 100, 2)

def test_gst_on_round_amount():
    assert calculate_gst(1000) == 180.0

def test_gst_with_custom_rate():
    assert calculate_gst(500, rate=5) == 25.0
```

The output ends with 2 passed. Each dot in the progress line is one passing test.

### 5.2 A slightly bigger example

A fixture builds a cart for each test and clears it afterwards. A parametrized test then checks three input rows with one function.

```python
import pytest

@pytest.fixture
def cart():
    items = [{"name": "Pen", "price": 20, "qty": 3}, {"name": "Notebook", "price": 60, "qty": 2}]
    yield items
    items.clear()

def cart_total(items):
    return sum(item["price"] * item["qty"] for item in items)

def test_cart_total(cart):
    assert cart_total(cart) == 180

def test_cart_has_two_lines(cart):
    assert len(cart) == 2

@pytest.mark.parametrize("price, qty, expected", [(10, 1, 10), (10, 0, 0), (2.5, 4, 10.0)])
def test_line_total(price, qty, expected):
    assert cart_total([{"price": price, "qty": qty}]) == expected
```

This file reports 5 passed. The parametrized test counts as three separate tests one per row. Each test gets a fresh cart because the fixture runs again for every test.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Open source projects such as FastAPI and pandas and requests run their pytest suites on every pull request through GitHub Actions. A change cannot be merged until the checks are green. Most product teams copy the same rule for their own repositories.

---

## 6. Code Implementation

A discount function tested four ways. An exact value check and a float check with pytest.approx and a fixture and a check that bad input raises ValueError.

```python
import pytest

def calculate_discount(price: float, percent: float) -> float:
    if not 0 <= percent <= 100:
        raise ValueError("percent must be between 0 and 100")
    return price * (1 - percent / 100)

def test_calculate_discount():
    assert calculate_discount(100, 10) == 90

def test_discount_with_float_price():
    assert calculate_discount(29.9, 7) == pytest.approx(27.807)

@pytest.fixture
def sample_prices():
    return [100, 200, 300]

def test_discount_on_multiple_prices(sample_prices):
    results = [calculate_discount(p, 10) for p in sample_prices]
    assert results == [90, 180, 270]

def test_invalid_percent_raises():
    with pytest.raises(ValueError, match="between 0 and 100"):
        calculate_discount(100, 150)
```

Running pytest -q on this file reports 4 passed.

---

## 7. Libraries & Ecosystem

- pytest itself which this whole module builds on.
- conftest.py for fixtures shared across many test files.
- pytest-cov for a coverage report showing which lines no test ever ran.
- pytest-xdist for running tests in parallel across CPU cores with pytest -n auto.
- GitHub Actions or GitLab CI for running the suite on every pull request.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No registration. Name a function test_something and pytest finds it.
- Plain assert statements with detailed failure output.
- Fixtures and parametrize remove repeated setup and repeated test bodies.

### 8.2 Limitations

- Good tests still need thought. pytest runs what you write and cannot tell you which cases you forgot.
- High coverage does not mean correct behaviour. A test can run a line without checking its result.
- A slow suite gets run less often so keep slow tests few and mark them.

### 8.3 Alternatives to consider

Python ships the unittest module with TestCase classes and methods such as assertEqual. pytest can run unittest style tests too so older code keeps working while new tests use plain functions.

---

## 9. Best Practices

- Write tests for business rules such as prices discounts and limits first since mistakes there cost money.
- Test one behaviour per test and give it a name that says what should happen.
- Always include boundary values such as 0 and the exact threshold where a rule changes.
- Run the full suite in CI before every merge.

---

## 10. Real Company Usage

pytest is the most widely used test runner in Python. The Python Developers Survey run by the PSF and JetBrains has listed it as the top testing framework for several years.

FastAPI and Django REST framework and many other open source libraries keep their test suites in pytest and run them on every pull request.

Branch protection rules on GitHub let a team block merging until the test job passes. This is a common setup in product companies.

---

## 11. Hands-on Project

A small pricing module and its test file. Save the first block as pricing.py and the second as test_pricing.py in the same folder.

```python
def apply_coupon(total: float, code: str) -> float:
    coupons = {"WELCOME10": 10, "FESTIVE25": 25}
    if code not in coupons:
        raise KeyError(f"unknown coupon {code}")
    discounted = total * (1 - coupons[code] / 100)
    return round(max(discounted, 0), 2)

def delivery_fee(total: float) -> int:
    return 0 if total >= 499 else 40
```

```python
import pytest
from pricing import apply_coupon, delivery_fee

@pytest.mark.parametrize("code, expected", [("WELCOME10", 900.0), ("FESTIVE25", 750.0)])
def test_known_coupons(code, expected):
    assert apply_coupon(1000, code) == expected

def test_unknown_coupon_raises():
    with pytest.raises(KeyError):
        apply_coupon(1000, "FREE100")

@pytest.mark.parametrize("total, fee", [(498.99, 40), (499, 0), (1200, 0)])
def test_delivery_fee_boundary(total, fee):
    assert delivery_fee(total) == fee
```

Run pytest -v and you will see six tests pass including both rows of the coupon test and all three delivery fee boundaries. Now change FESTIVE25 to 20 in pricing.py and run pytest -q again. The report shows 1 failed 5 passed and the failure line reads assert 800.0 == 750.0 so you know exactly which coupon broke and by how much.

---

## 12. Production Tips & Debugging

- Read the failure block from the bottom. The E lines show the actual and expected values.
- Use pytest -x to stop at the first failure and pytest -k name to rerun only the test you are fixing.
- If a test passes alone but fails in the full run it probably shares state with another test. Move that state into a fixture.

> **Common mistake**
> 
> Comparing float results with == and getting random looking failures. Use pytest.approx for any value produced by float arithmetic.

---

## 13. Summary

pytest finds test functions by name and runs them with one command and explains failures clearly. Fixtures and parametrize keep tests short and CI runs them on every change.

- Plain assert plus pytest.approx for floats and pytest.raises for errors.
- Fixtures handle setup and cleanup and parametrize covers many inputs.
- The next topic covers TestClient which applies pytest directly to FastAPI endpoints.

