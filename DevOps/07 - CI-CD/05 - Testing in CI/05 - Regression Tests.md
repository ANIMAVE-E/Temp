# Regression Tests

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-regression-tests

Aadhya was a DevOps engineer at a grocery delivery startup in Hyderabad. In March the team found a bug in the `FLAT200` coupon, which was meant to give ₹200 off orders of ₹999 or more. The app was applying it to smaller orders too. A developer added a one line check, the ticket `PAY-1482` was closed in a day, and everyone moved on. Nobody wrote a test for it.

In August another developer cleaned up the pricing code and merged three coupon functions into one helper. The new helper looked neat, passed review and passed all 412 existing tests. It also quietly dropped the minimum order check. Over the Independence Day long weekend, 2,140 orders below ₹999 got ₹200 off. That was ₹4.28 lakh gone, and finance only spotted it on Monday morning.

The painful part was not the bug. It was that the team had already found and fixed this exact bug five months earlier. Aadhya was asked one question in the post incident review: how do we make sure a bug we fix stays fixed? The answer is **regression tests**.

![Map of this topic. A black header node reads Regression Tests and points to six parts in a dashed box. What they are, pin a fixed bug forever. A real pytest example, red first, then green. Why bugs come back, refactors, merges and reverts. Regression in CI, on pull requests, nightly and with git bisect. From bug to test, reproduce before fixing. And interview questions, what they really ask.](../images/ci-cd-regression-tests/1796033983687-700306515.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Regression Test Is

> 💡 **In one line**
> 
> A regression test is an automated test that pins down behaviour that once broke, or once worked, so that if a later change breaks it again the pipeline fails before users notice.

A **regression** is something that used to work and now does not. You will hear the word used in two related ways, and both matter in CI.

- **A regression test:** one specific test written for one specific bug, usually named after the ticket. It reproduces the exact case that failed.
- **A regression suite:** the whole set of tests you re run after any change to prove nothing that worked before is broken now. Unit, integration and end to end tests all become part of it.

In practice the two meet: every bug you fix adds a test, and that test joins the suite. Over time the suite becomes a record of every mistake the team has made, and a guard against making it twice.

---

## 2. Why Fixed Bugs Come Back

Bugs rarely come back because someone types the same mistake. They come back because the fix was a single line that nobody understood or protected.

| How it happens | Real example | What would have caught it |
|---|---|---|
| Refactoring | Three coupon functions merged into one, the minimum check lost | A test calling the helper with ₹899 |
| Merge conflict resolved wrongly | The fix lines are dropped while resolving a conflict | Any test that exercises the fixed path |
| Reverting a commit | A revert of a bigger change also removes a small fix inside it | The bug's own test fails on the revert PR |
| Copy and paste | Old buggy code copied into a new service | Shared tests or a shared library with tests |
| Dependency upgrade | A library changes rounding or date parsing | A test with the exact values that broke before |

> **Note**
> 
> A fix without a test is only a fix for today. The next person to touch that code has no way of knowing the line matters.

---

## 3. From Bug to Test: Reproduce Before You Fix

The order matters. Write the test first, watch it fail for the same reason users saw, then fix the code. A test you only ever saw pass might not test the bug at all.

![Flow from top to bottom. Bug reported, ticket PAY-1482. In yellow, write a failing test that reproduces the exact case. Fix the code with the smallest change that works. The test turns green, the same test with no edits. A black final node: it joins the regression suite and runs on every pull request.](../images/ci-cd-regression-tests/1796033984579-28562480.png)

*Red first, then green. The failing run is the proof that the test really covers the bug.*

- **Use the exact values:** ₹899 against a ₹999 minimum, not a made up round number. Exact inputs from the ticket are what broke.
- **Test the edges too:** ₹999 exactly should get the discount. Off by one mistakes hide at the boundary.
- **Name it after the ticket:** `test_pay_1482_...` lets anyone find the story behind the test in seconds.
- **Test at the lowest level that shows the bug:** a unit test if the logic broke, an integration test if a query or schema broke.

---

## 4. A Real Regression Test With pytest

Here is the coupon logic after the fix, in `app/pricing.py`. Amounts are whole rupees to keep the example small.

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Coupon:
    code: str
    flat_off: int
    min_order: int


def apply_coupon(cart_total: int, coupon: Coupon) -> int:
    if cart_total < coupon.min_order:
        return cart_total
    return max(cart_total - coupon.flat_off, 0)
```

*If the cart is below the coupon's minimum, the total is returned unchanged. The total can never go below zero.*

The regression tests live in `tests/regression/test_coupon_bugs.py`. Each one carries the `regression` marker and the ticket number.

```python
import pytest

from app.pricing import Coupon, apply_coupon

FLAT200 = Coupon(code="FLAT200", flat_off=200, min_order=999)


@pytest.mark.regression
def test_pay_1482_flat200_ignored_below_min_order():
    assert apply_coupon(899, FLAT200) == 899


@pytest.mark.regression
def test_pay_1482_flat200_applies_at_exact_min_order():
    assert apply_coupon(999, FLAT200) == 799


@pytest.mark.regression
def test_pay_1517_total_never_goes_negative():
    tiny = Coupon(code="WELCOME500", flat_off=500, min_order=0)
    assert apply_coupon(349, tiny) == 0
```

*Three tests: the exact bug from PAY-1482, its boundary, and an older bug PAY-1517 where totals went negative.*

Markers must be registered, or a typo like `@pytest.mark.regresion` silently creates a new marker that nothing selects. `--strict-markers` turns that typo into an error.

```plaintext
[pytest]
markers =
    regression: pins a bug that was fixed once and must stay fixed
    slow: takes more than a few seconds, runs nightly
addopts = --strict-markers
```

*pytest.ini at the repository root, written in plain INI format.*

To prove the test catches the August bug, Aadhya put the refactored helper back for a moment. Its body was just `return max(cart_total - coupon.flat_off, 0)`. This is the real output of `python -m pytest -m regression -q` against it:

```plaintext
F..                                                                      [100%]
=================================== FAILURES ===================================
________________ test_pay_1482_flat200_ignored_below_min_order _________________

    @pytest.mark.regression
    def test_pay_1482_flat200_ignored_below_min_order():
>       assert apply_coupon(899, FLAT200) == 899
E       AssertionError: assert 699 == 899
E        +  where 699 = apply_coupon(899, Coupon(code='FLAT200', flat_off=200, min_order=999))

tests/regression/test_coupon_bugs.py:10: AssertionError
=========================== short test summary info ============================
FAILED tests/regression/test_coupon_bugs.py::test_pay_1482_flat200_ignored_below_min_order
1 failed, 2 passed in 0.02s
```

The failure says exactly what went wrong: an ₹899 cart was charged ₹699. With the minimum check restored, the same command prints `3 passed in 0.01s`.

---

## 5. Organising a Regression Suite

Thousands of tests cannot all run on every pull request without slowing everyone down. Teams split the suite by speed and run each part at the right moment.

| When | What runs | Time budget | Fails what |
|---|---|---|---|
| Every pull request | Unit tests plus fast regression tests | Under 5 minutes | Blocks the merge |
| Every merge to main | Same, plus integration tests | Under 15 minutes | Blocks the deploy |
| Nightly | Full regression suite including slow tests | Up to an hour | Opens a ticket, pings the owner |
| Before a big release | Full suite plus end to end journeys | Hours if needed | Blocks the release |

![When the regression suite runs, in two rows. Top row, left to right: in yellow, every pull request runs the fast regression tests in about two minutes, then merge to main once the required check has passed. Bottom row: nightly at 2 AM the full suite runs including slow tests, then a black final node, before a release the full suite runs plus end to end tests.](../images/ci-cd-regression-tests/1796033985238-447183820.png)

*Fast tests guard every change. Slow tests still run every night, so nothing stays hidden for long.*

Mark slow regression tests with `@pytest.mark.slow` as well, and pick them with marker expressions: `-m "regression and not slow"` on pull requests and `-m regression` at night.

---

## 6. Regression Tests in CI, and Finding the Guilty Commit

Aadhya's workflow runs the fast set on pull requests and the full set every night at 20:30 UTC, which is 2 AM IST. It can also be started by hand before a release.

```yaml
name: regression
on:
  pull_request:
  schedule:
    - cron: "30 20 * * *"
  workflow_dispatch:

jobs:
  regression:
    runs-on: ubuntu-24.04
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - name: Fast regression tests
        if: github.event_name == 'pull_request'
        run: python -m pytest -m "regression and not slow" -q --junitxml=reports/regression.xml
      - name: Full regression suite
        if: github.event_name != 'pull_request'
        run: python -m pytest -m regression -q --junitxml=reports/regression.xml
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: regression-report
          path: reports/regression.xml
```

*.github/workflows/regression.yml. The JUnit XML report is uploaded even when tests fail, so the results stay readable.*

- **schedule cron:** GitHub Actions cron is always in UTC, so 30 20 * * * means 2:00 AM in India.
- **if: github.event_name:** chooses the fast or full set depending on what started the run.
- **--junitxml:** writes a report that CI tools can show as a test summary. The next topic covers this in detail.
- **if: always():** uploads the report even when a test failed, which is exactly when you need it.

#### Which commit brought the bug back?

When a nightly run fails and 40 commits landed that day, `git bisect` finds the guilty one by binary search. Copy the test outside the repository first, because older commits do not have it.

```bash
cp tests/regression/test_coupon_bugs.py /tmp/test_coupon_bugs.py
git bisect start
git bisect bad HEAD
git bisect good v4.12.0
git bisect run python -m pytest /tmp/test_coupon_bugs.py -q -p no:warnings
git bisect reset
```

*git bisect run treats exit code 0 as good and most non zero codes as bad, which is exactly how pytest exits.*

```plaintext
Bisecting: 23 revisions left to test after this (roughly 5 steps)
...
9c41e7a2d58b0f3e6a1c7d24b8e5f90a13c6d7e2 is the first bad commit
commit 9c41e7a2d58b0f3e6a1c7d24b8e5f90a13c6d7e2
...
    Merge coupon helpers into a single apply_coupon
```

That output is trimmed and the hashes will differ in your repository. Five test runs found one commit out of 47, in under a minute.

---

## 7. Aadhya's Coupon Bug, Fixed Properly

1. **Reproduce:** write `test_pay_1482_flat200_ignored_below_min_order` and watch it fail with 699 instead of 899.
2. **Find the cause:** `git bisect run` points at the August refactor commit in five steps.
3. **Fix:** restore the minimum order check inside the single helper and see all three tests pass.
4. **Backfill:** go through the last 20 closed bug tickets and add a regression test for every one that still had none.
5. **Wire it in:** the regression workflow becomes a required check on pull requests, with a nightly full run.
6. **Change the rule:** the pull request template now asks, for every bug fix, "Which test fails without this change?"

> 💡 **What changed**
> 
> In October a developer upgraded the pricing library and a rounding change broke the 2023 GST calculation fix. The regression test for that old ticket went red on the pull request, 4 minutes after it was opened. The fix took 20 minutes, and not a single rupee was lost.

---

## 8. Common Myths

**✅ Pros**

- Reality: every bug fix should come with a test that fails without the fix.
- Reality: regression tests are ordinary unit, integration or E2E tests with a clear reason to exist.
- Reality: fast regression tests run on every pull request; only slow ones wait for night.
- Reality: old tests are cheap insurance; delete one only when the feature itself is gone.

**❌ Cons**

- Myth: the fix is enough, the bug will not come back.
- Myth: regression testing is a separate manual phase before release.
- Myth: the regression suite is too slow to run on pull requests.
- Myth: tests for bugs from years ago are clutter and can be deleted.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing the test after the fix and only seeing it pass | The test may never have covered the bug | Run it against the broken code first and see it fail |
| Using vague values | The exact failing input is never exercised | Copy the real inputs from the ticket |
| No ticket in the test name | Nobody knows why the test exists and it gets deleted | Name tests after the ticket, like test_pay_1482 |
| Marking flaky regression tests as skipped | The guard silently disappears | Fix the flakiness or quarantine with an owner and date |
| Running everything on every PR | Pipelines slow down and people bypass them | Fast set on PRs, full set nightly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is regression testing? | Re running tests after changes so working behaviour stays working; plus one test per fixed bug |
| How do you write a regression test for a bug? | Reproduce with exact inputs, see it fail, fix, see it pass, name it after the ticket |
| How do you keep a big regression suite fast? | Markers, fast set on PRs, slow set nightly, parallel runs |
| A nightly run failed. How do you find the cause? | Read the report, then git bisect run with the failing test |
| Regression test vs smoke test? | Regression proves old behaviour still works before release; smoke proves a deploy is alive after it |

#### A weak answer and a strong one

> Regression testing means running all the tests again before a release to check nothing broke.

> For every bug fix I first write a test with the exact inputs from the ticket and watch it fail, then fix the code. The test is named after the ticket and carries a regression marker. Fast regression tests run on every pull request as a required check, and the full suite with slow tests runs nightly. When a nightly run fails, I use git bisect run with that test to find the commit. In my last team this caught a coupon bug that had already cost us ₹4 lakh once.

---

## 11. Try This Today

You need Python 3.10 or newer and a free GitHub account. It takes about 30 minutes.

- **Build:** create `app/pricing.py`, the test file and `pytest.ini` from section 4, then `pip install pytest`.
- **Run:** `python -m pytest -m regression -v` and see three tests pass.
- **Break it:** remove the minimum order check and run again. Read the assertion message until it makes sense.
- **Typo test:** change one marker to `regresion` and see `--strict-markers` stop the run.
- **Push:** the workflow from section 6 to a public repository, open a pull request and watch the fast set run.

---

## 12. Key Takeaways

- A regression is something that used to work and now does not; regression tests stop that from reaching users.
- Every bug fix gets a test with the exact failing inputs, written and seen failing before the fix.
- Name tests after tickets and register markers with --strict-markers so the suite stays readable and selectable.
- Run fast regression tests on every pull request and the full suite nightly and before releases.
- When a regression slips in, git bisect run with the failing test finds the guilty commit in minutes.
- Next up is **Test Reports**, which turns all these test results into reports your team can read, trend and act on.
