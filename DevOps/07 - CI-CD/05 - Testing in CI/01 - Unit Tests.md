# Unit Tests

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-unit-tests

Ayaan was a backend engineer at a food delivery startup in Kochi. On a Thursday evening a small refactor of the checkout code was merged. It tidied up how coupons were applied, and nobody noticed that the check for an already used coupon had moved to the wrong place. By Monday morning the welcome coupon had been applied again and again: 4,100 repeat orders, each with ₹100 off that should never have been given. About ₹4.1 lakh had gone out of the marketing budget in one weekend.

The repository did have tests. There were 12 of them, and every one talked to a shared staging database. The suite took 14 minutes and failed about one run in five for network reasons, so months earlier someone had marked the test step `continue-on-error`. The pipeline stayed green no matter what the tests said.

In the post incident review the CTO asked one question: why did a pure maths bug in one function need a database to be caught? Ayaan took the action item, and it started with proper **unit tests**.

![Map of this topic. A black header node reads Unit Tests and points to six parts in a dashed box. What a unit test is, small, fast and isolated. Fakes and mocks, no database and no network. Arrange, act, assert, one behaviour per test. Unit tests in CI, every push and fail fast. Running pytest, output and coverage. And interview questions, what they really ask.](../images/ci-cd-unit-tests/1796024526830-951457404.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Unit Test Is

> 💡 **In one line**
> 
> A unit test checks one small piece of logic, usually a single function or class, in isolation from databases, networks and clocks, so it runs in milliseconds and gives the same result every time.

The word *unit* means the smallest piece of behaviour that makes sense to test on its own. For Ayaan, that was `apply_coupon`: give it a subtotal, a coupon and the codes a customer has already used, and it returns the amount to pay.

Three properties make a test a good unit test:

- **Fast:** a few milliseconds each, so thousands can run on every push.
- **Isolated:** no real database, HTTP call, file system or system clock. Anything outside the function is replaced or passed in.
- **Deterministic:** the same code gives the same result every run, so a red test always means a real problem.

---

## 2. Unit Tests Compared With Other Tests

Unit tests are the base of the testing pyramid. You write many of them because they are cheap, then fewer of the slower kinds above.

|  | Unit tests | Integration tests | End to end tests |
|---|---|---|---|
| What it checks | One function or class | Your code with a real DB, queue or API | A full user journey through the app |
| Typical speed | Milliseconds each | Seconds each | Seconds to minutes each |
| Real dependencies | None | Some, often in containers | All of them |
| How many | Hundreds or thousands | Tens to hundreds | A handful of key flows |
| When it runs in CI | Every push, first | Every pull request | Before or after deploy |
| When it fails, you know | The exact line | Which boundary broke | That something is broken |

---

## 3. Arrange, Act, Assert

Almost every good unit test has the same three parts. **Arrange** sets up the inputs. **Act** calls the code once. **Assert** checks the result. Here is the function Ayaan tested, in `app/pricing.py`.

```python
from dataclasses import dataclass
from datetime import datetime


@dataclass(frozen=True)
class Coupon:
    code: str
    percent_off: int
    max_off: int


def apply_coupon(subtotal: int, coupon: Coupon, used_codes: set[str]) -> int:
    if subtotal <= 0:
        raise ValueError("subtotal must be positive")
    if coupon.code in used_codes:
        return subtotal
    discount = min(subtotal * coupon.percent_off // 100, coupon.max_off)
    return subtotal - discount


def is_happy_hour(now: datetime) -> bool:
    return 15 <= now.hour < 17


def notify_order_placed(order_id: str, phone: str, sms_client) -> None:
    sms_client.send(phone, f"Order {order_id} confirmed")
```

*Amounts are whole rupees. The coupon gives a percentage off, capped at max_off, and only once per customer.*

And the first tests, in `tests/unit/test_pricing.py`:

```python
import pytest

from app.pricing import Coupon, apply_coupon

WELCOME50 = Coupon(code="WELCOME50", percent_off=50, max_off=100)


def test_discount_is_capped_at_max_off():
    total = apply_coupon(600, WELCOME50, used_codes=set())
    assert total == 500


def test_coupon_cannot_be_applied_twice():
    total = apply_coupon(600, WELCOME50, used_codes={"WELCOME50"})
    assert total == 600


@pytest.mark.parametrize(
    ("subtotal", "expected"),
    [(100, 50), (199, 100), (200, 100), (1000, 900)],
)
def test_discount_edge_cases(subtotal, expected):
    assert apply_coupon(subtotal, WELCOME50, used_codes=set()) == expected


def test_rejects_zero_subtotal():
    with pytest.raises(ValueError, match="must be positive"):
        apply_coupon(0, WELCOME50, used_codes=set())
```

*Each test name says the behaviour it protects. parametrize runs one test body with four input pairs.*

![Shape of one unit test, top to bottom. A grey node, fakes and mocks, stands in for the database, SMS and clock and feeds the first step. Arrange, a white node, sets up the coupon, subtotal and used codes. Act, a yellow node, calls apply_coupon once. Assert, a white node, checks the total must equal 600. The black final node is the result in milliseconds, a pass or a clear failure.](../images/ci-cd-unit-tests/1796024528166-863434680.png)

*One behaviour, one call, one clear check.*

> **Note**
> 
> Test the boundaries, not only the happy path. 199 and 200 sit right where the ₹100 cap starts to matter. Bugs live at edges like zero, the cap and the limit.

---

## 4. Running pytest and Reading the Output

pytest is the standard test runner for Python. `python -m pytest` also puts the project root on the import path, so `from app.pricing import ...` works without extra config.

```bash
python -m pytest tests/unit -q
python -m pytest tests/unit -q -x
python -m pytest tests/unit -q -k coupon
python -m pytest tests/unit -q --cov=app --cov-report=term-missing --cov-fail-under=80
```

*-q is quiet output, -x stops at the first failure, -k runs tests whose names match, and the --cov flags come from the pytest-cov plugin.*

These outputs are from Ayaan's laptop, a Mac with Python 3.12 and pytest 9, running both test files from this lesson. First a clean run with coverage:

```plaintext
.........                                                                [100%]
================================ tests coverage ================================
______________ coverage: platform darwin, python 3.12.15-final-0 _______________

Name              Stmts   Miss  Cover   Missing
-----------------------------------------------
app/__init__.py       0      0   100%
app/pricing.py       18      0   100%
-----------------------------------------------
TOTAL                18      0   100%
Required test coverage of 80% reached. Total coverage: 100.00%
9 passed in 0.03s
```

Then Ayaan put the Thursday bug back on purpose, so the used coupon check was skipped:

```plaintext
.F.......                                                                [100%]
=================================== FAILURES ===================================
_____________________ test_coupon_cannot_be_applied_twice ______________________

    def test_coupon_cannot_be_applied_twice():
        total = apply_coupon(600, WELCOME50, used_codes={"WELCOME50"})
>       assert total == 600
E       assert 500 == 600

tests/unit/test_pricing.py:15: AssertionError
=========================== short test summary info ============================
FAILED tests/unit/test_pricing.py::test_coupon_cannot_be_applied_twice - asse...
1 failed, 8 passed in 0.04s
```

The failure names the test, shows the line, and prints the actual value (500) next to the expected one (600). The bug that cost ₹4.1 lakh is caught in 40 milliseconds.

---

## 5. Keeping Tests Isolated: Fakes, Mocks and Clocks

Real code talks to the outside world. The trick is to pass those things in, so a test can hand over a stand in.

```python
from datetime import datetime
from unittest.mock import Mock

from app.pricing import is_happy_hour, notify_order_placed


def test_happy_hour_uses_the_given_clock():
    assert is_happy_hour(datetime(2026, 11, 30, 15, 30)) is True
    assert is_happy_hour(datetime(2026, 11, 30, 17, 0)) is False


def test_sends_one_sms_with_order_id():
    sms = Mock()
    notify_order_placed("A1023", "+919800000000", sms)
    sms.send.assert_called_once_with("+919800000000", "Order A1023 confirmed")
```

*In tests/unit/test_side_effects.py. The clock is a parameter, so the test picks the time. The SMS client is a Mock, so no message is sent and the call can be checked.*

- **Pass the time in:** code that calls `datetime.now()` inside gives a different answer at 3 PM and at 6 PM. Taking `now` as an argument makes it testable.
- **Mock:** `unittest.mock.Mock` records every call. `assert_called_once_with` fails if the SMS was sent zero times, twice or with other text.
- **Fake:** a small working stand in, like an in memory dictionary used instead of a real repository class.

Mock only what you do not own or what is slow. If a test needs five mocks, the function is doing too much and is worth splitting.

---

## 6. Running Unit Tests in the Pipeline

Unit tests run on every push and pull request, before anything slower. This is the job Ayaan added.

```yaml
name: unit-tests
on:
  pull_request:
  push:
    branches: [main]

jobs:
  unit:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    strategy:
      matrix:
        python-version: ["3.11", "3.12"]
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: ${{ matrix.python-version }}
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: >-
          python -m pytest tests/unit -q
          --cov=app --cov-fail-under=80
          --junitxml=reports/unit.xml
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: unit-report-${{ matrix.python-version }}
          path: reports/unit.xml
```

*Two Python versions, pip caching, a coverage gate and a JUnit XML report kept even when tests fail.*

- **No continue-on-error:** a failing test must fail the job. A green pipeline has to mean something.
- **timeout-minutes:** a hung test cannot hold a runner for the default six hours.
- **--junitxml:** writes a report that CI tools and test report actions can display.
- **if: always():** uploads the report even when the test step failed, which is when you need it most.

![Where unit tests sit in a pipeline, in two rows. Top row, left to right: a pull request pushed to a branch, then lint taking about 20 seconds, then unit tests taking seconds with no services, highlighted in yellow. An arrow labelled pass leads to the bottom row: integration tests with a real database in a container, then a black final node, build and deploy, only if all pass.](../images/ci-cd-unit-tests/1796024529005-637672013.png)

*Cheap checks first. Slow tests only run once the fast ones are green.*

The branch protection rule on `main` marks the unit test job as a required check, so a pull request cannot be merged while it is red.

---

## 7. Ayaan's Fix, Replayed Properly

1. **Write the failing test first:** `test_coupon_cannot_be_applied_twice` reproduces the Thursday bug and goes red.
2. **Fix the code:** move the used coupon check back before the discount. The test goes green.
3. **Cover the edges:** add cases for zero, the cap and the limit with `parametrize`.
4. **Pull side effects out:** pass the clock and SMS client in, so every test runs offline.
5. **Gate the pipeline:** remove `continue-on-error`, add a coverage floor and make the job a required check.
6. **Move the old tests:** the 12 database tests become integration tests in their own job.

> 💡 **What changed**
> 
> The new unit suite runs in under a second on a laptop and about 40 seconds in CI including setup. Three weeks later another refactor broke the cap on the discount. The pull request went red in under a minute, and the bug never reached a customer.

---

## 8. Common Myths

**✅ Pros**

- Reality: good unit tests save time, because bugs are found in seconds instead of on call.
- Reality: high coverage only says lines ran; asserts on real behaviour are what catch bugs.
- Reality: a slow or flaky test is a broken test and should be fixed or moved.
- Reality: pure logic like prices, dates and limits is where unit tests pay off most.

**❌ Cons**

- Myth: unit tests slow the team down.
- Myth: 100% coverage means the code has no bugs.
- Myth: a test that fails sometimes is fine if a rerun passes.
- Myth: business logic is too simple to need tests.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hitting a real database in a unit test | Slow, flaky runs that people learn to ignore | Pass a fake in, and move DB checks to integration tests |
| Marking the test step continue-on-error | The pipeline is green even when tests fail | Fail the job and make it a required check |
| Testing many behaviours in one test | A failure does not say what broke | One behaviour per test with a clear name |
| Calling datetime.now() inside logic | Tests pass at noon and fail at night | Pass the time in as an argument |
| Asserting on nothing useful | Coverage goes up but no bug is caught | Assert on the exact output or call |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a unit test? | One small piece of logic, isolated, fast, deterministic |
| Unit vs integration test? | Unit has no real dependencies; integration checks real boundaries like a DB |
| Where do unit tests run in CI? | Every push, early, as a required check that blocks merge |
| What is a mock and when do you use one? | A stand in that records calls; for slow or external things, not for everything |
| Is coverage a good target? | Useful as a floor, not proof of quality; asserts matter more |

#### A weak answer and a strong one

> Unit tests test the code. We run them in Jenkins and try to keep coverage high.

> A unit test checks one behaviour of one function with no database or network, so it runs in milliseconds and never flakes. I structure them as arrange, act, assert, test the edges, and pass in things like the clock so they stay deterministic. In CI they run first on every pull request as a required check. In my last team a coupon test caught a refactor bug in under a minute that had earlier cost us ₹4 lakh in one weekend.

The strong answer defines the term, shows how tests are written, explains where they run and ends with a real result.

---

## 11. Try This Today

This needs Python 3.11 or newer and a free GitHub account. It takes about 30 minutes.

- **Create:** a folder with `app/__init__.py`, `app/pricing.py` and `tests/unit/test_pricing.py` from this lesson.
- **Install:** `pip install pytest pytest-cov` in a virtual environment and run `python -m pytest tests/unit -q`.
- **Break it:** delete the used coupon check and watch exactly one test fail. Put it back.
- **Add:** two tests of your own: a 0% coupon and a coupon whose cap is higher than the subtotal.
- **Push:** to a public repository with the workflow from section 6 and check the Actions tab for the report artifact.

---

## 12. Key Takeaways

- A unit test checks one behaviour of a small piece of code, isolated, fast and deterministic.
- Write tests as arrange, act, assert, with names that describe the behaviour.
- Test edges like zero, caps and limits, and pass in clocks and clients so tests stay offline.
- Run unit tests first on every push, fail the job when they fail, and never hide them with continue-on-error.
- Coverage is a floor, not a goal; real asserts are what catch bugs.
- Next up is **Integration Tests**, which checks that your code works with a real database, queue or API, running in containers inside the pipeline.
