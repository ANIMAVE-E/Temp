# Test Failures

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-test-failures

Mira was the newest DevOps engineer at a meal subscription startup in Pune. Fourteen developers pushed to one Python monorepo, and every push ran a 16 minute GitHub Actions pipeline with about 1,900 tests. Roughly one run in four on main went red. People clicked *Re-run failed jobs*, waited another 16 minutes, and usually got green.

Then one Friday a test called `test_coupon_applied_once` failed. A developer reran it, it failed again, reran a third time, and it passed. Everyone shrugged and merged. Over the weekend about 600 customers got the SAVE50 coupon applied twice, and the company gave away nearly ₹1.2 lakh in extra discounts before anyone noticed. The test had been right all along. It failed only when it happened to run after another test that left a cart in the database.

On Monday the CTO asked Mira one question: when a test fails in CI, how do we know whether to trust it? This lesson is the answer.

![Map of this topic. A black header node, Test Failures, points to a dashed box of six parts. Four kinds of failure: bug, flaky, environment and test. Hunt flaky tests: repeat, shuffle and isolate. Read the log: the first failure, not the last. CI that helps debug: reports, quarantine and timeouts. Reproduce locally: same version, seed and time zone. Interview questions: what they really ask.](../images/ci-cd-test-failures/1796023181310-412049293.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Test Failure in CI Really Tells You

> 💡 **In one line**
> 
> A test failure in CI is a signal that something differs from what the test expected, and your job is to find out whether that something is the code, the test, the environment, or plain randomness, before anyone clicks rerun.

A red test is evidence, not a verdict. Sometimes it points to a real bug, like Mira's double coupon. Sometimes the test itself is badly written, or the CI runner differs from a laptop in some small way, such as the time zone or the Python version.

Guessing wrong costs in both directions. Treat a real bug as flaky and it reaches customers. Treat a flaky test as a real bug and a developer loses half a day. Good teams follow the same short process every time.

---

## 2. The Four Kinds of Test Failure

Almost every red test falls into one of four buckets. Naming the bucket tells you who fixes it.

| Kind | What it looks like | Typical cause | Who fixes it |
|---|---|---|---|
| Real bug | Fails every time on this commit, passes on the previous one | The code change broke behaviour | The author of the change, before merge |
| Flaky test | Fails sometimes on the same commit with no code change | Shared state, test order, timing, real network calls, sleeps | Test owner, tracked in a ticket |
| Environment difference | Always passes on laptops, always fails in CI | Time zone, locale, Python or Node version, missing env var, file path case | Whoever owns the pipeline config |
| Broken test | Fails consistently, but the code is actually correct | Test expects old behaviour or uses stale fixture data | The author of the change updates the test |

Two questions sort most failures. Did it pass on the previous commit? Does it fail every time on this one? New and consistent usually means a real bug or a broken test. Comes and goes means flaky or environment related.

---

## 3. Reading the Failure Log Properly

Before rerunning anything, open the job log and scroll to the first failure, not the last line. pytest prints a detailed report for each failed test and then a short summary at the end. This is what Mira's double coupon failure looked like in the GitHub Actions log of an `ubuntu-24.04` runner; your test names will differ.

```plaintext
============================= test session starts ==============================
platform linux -- Python 3.12.7, pytest-8.3.3, pluggy-1.5.0
Using --randomly-seed=3127790416
rootdir: /home/runner/work/meals/meals
plugins: randomly-3.15.0, repeat-0.9.3
collected 1912 items

...
=================================== FAILURES ===================================
__________________________ test_coupon_applied_once ___________________________

    def test_coupon_applied_once(cart_db):
        order = checkout(cart_db, user_id=42, coupon="SAVE50")
>       assert order.discount == 50
E       assert 100 == 50
E        +  where 100 = <Order id=9187>.discount

tests/test_checkout.py:58: AssertionError
=========================== short test summary info ============================
FAILED tests/test_checkout.py::test_coupon_applied_once - assert 100 == 50
1 failed, 1911 passed in 912.44s (0:15:12)
```

*The seed line, the file and line number, and the actual versus expected values are the three things to copy before you do anything else.*

- **The seed line:** printed by the pytest-randomly plugin, which shuffles test order. The seed replays the same order.
- **The `>` line:** the exact assertion that failed. Here the discount was 100 when the test expected 50.
- **The `E` lines:** pytest's explanation of where the wrong value came from.

> **Note**
> 
> If the job hit its timeout and was cancelled, no test failed. One hung, often on a network call or a lock. Check which test was running last.

---

## 4. Reproducing the Failure Locally

A failure you can reproduce is a failure you can fix. Recreate the runner's conditions: same commit, Python version, time zone and test order.

```bash
git fetch origin
git checkout 4f1c2ab
pytest "tests/test_checkout.py::test_coupon_applied_once" -p no:randomly
pytest --randomly-seed=3127790416 tests/test_checkout.py
```

*First run the test alone with shuffling turned off, then replay the CI order with the same seed.*

On Mira's laptop the test passed alone but failed with the CI seed, which pointed straight at test order. When local runs still pass, use the same kind of image the runner uses.

```bash
#!/usr/bin/env bash
set -euo pipefail
test_id="${1:?usage: repro.sh tests/file.py::test_name [seed]}"
seed="${2:-12345}"
docker run --rm -e TZ=UTC -e CI=true -v "$PWD":/app -w /app python:3.12-slim \
  bash -c "pip install -q -r requirements-dev.txt && pytest --randomly-seed=${seed} --count=30 '${test_id}'"
```

*repro.sh runs one test 30 times inside a clean python:3.12-slim container with UTC time, like a GitHub hosted runner. --count comes from the pytest-repeat plugin.*

![Triage flow from top to bottom. A black node, test fails in CI and the pipeline turns red. Then read the first failure: error, file and line. Then rerun on purpose with the same commit, seed and image. A yellow decision asks whether the result is the same every time. If yes, it is a real bug or a broken test, fixed before merge. If no, it is a flaky test, quarantined with an owner. Both paths end at a black node, a green build you can trust.](../images/ci-cd-test-failures/1796023182034-208173354.png)

*Every red test goes through the same short triage before anyone presses rerun.*

---

## 5. Hunting Flaky Tests

A flaky test passes and fails on the same code. There is almost always a specific cause behind it.

| Cause | How to spot it | Proper fix |
|---|---|---|
| Shared state between tests | Passes alone, fails with certain seeds | Each test creates and cleans its own data, or runs in a rolled back transaction |
| Time and time zone | Fails at certain hours, often 00:00 to 05:30 IST on UTC runners | Freeze time with freezegun or inject a clock |
| Fixed sleeps | Fails more on busy runners | Wait for a condition with a timeout instead of time.sleep(2) |
| Real network calls | Fails when a third party API is slow | Mock the HTTP call or use a local stub |

#### A time zone flake, caught red handed

One test failed only on the nightly 2 AM build. The invoice code used India time, but the test compared against `date.today()`, which uses the runner's clock. GitHub hosted runners use UTC, so between midnight and 5:30 AM IST the dates differ by a day.

```python
from datetime import date

from freezegun import freeze_time

from app.invoices import create_invoice


def test_invoice_date_is_today():
    invoice = create_invoice(order_id=17)
    assert invoice.date == date.today()


@freeze_time("2026-11-30 20:00:00")
def test_invoice_uses_ist_date_after_midnight():
    invoice = create_invoice(order_id=17)
    assert invoice.date == date(2026, 12, 1)
```

*The first test is flaky. The second freezes time at 20:00 UTC, which is 01:30 IST on 1 December, and checks the exact date the business rule expects.*

To measure how flaky a test really is, run it many times in a row. pytest-repeat makes this a one liner.

```bash
pytest --count=50 "tests/test_checkout.py::test_cart_total_after_reorder"
```

```plaintext
========================= 3 failed, 47 passed in 14.82s =========================
```

Three in fifty is a 6% flake rate. A handful of these turns one build in four red.

---

## 6. A CI Setup That Makes Failures Easy to Debug

A well set up pipeline does half the debugging. Mira rewrote the workflow with a fixed environment, useful reports, a hard timeout and a separate lane for quarantined tests.

```yaml
name: tests

on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    env:
      TZ: UTC
      PYTHONHASHSEED: "0"
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: pytest -m "not quarantine" --junitxml=reports/junit.xml --durations=10
      - name: Upload test report
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: junit-report
          path: reports/
          retention-days: 7

  quarantine:
    runs-on: ubuntu-24.04
    continue-on-error: true
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: pytest -m quarantine --count=5
```

*.github/workflows/tests.yml*

- **`runs-on: ubuntu-24.04`:** pins the runner image instead of `ubuntu-latest`, so the OS does not change under you overnight.
- **`timeout-minutes: 20`:** a hung test fails in 20 minutes instead of burning the default 6 hours.
- **`-m "not quarantine"`:** the main job skips tests marked as quarantined, so known flakes cannot block merges.
- **`--junitxml` and `--durations=10`:** write a report file and list the ten slowest tests.
- **`continue-on-error: true`:** the quarantine job still runs every quarantined test five times, but its result never blocks a merge.

![CI flow from top to bottom. A push or pull request starts the pipeline. Install pinned dependencies with Python 3.12 and TZ set to UTC. That leads to two jobs: the yellow pytest main job, running in random order and writing JUnit XML, and a grey quarantine job that runs but never blocks. When tests fail in the main job, upload the report with if: failure(), then a black node, merge blocked until tests are green.](../images/ci-cd-test-failures/1796023182701-204346466.png)

*Quarantined tests still run and report, but only the main job can block a merge.*

#### Quarantine without hiding bugs

Quarantine is a holding area, not a bin. Every quarantined test needs a ticket, an owner and a removal date, written in a custom marker.

```python
def pytest_configure(config):
    config.addinivalue_line("markers", "quarantine(reason): known flaky test with a ticket and an owner")
```

*conftest.py*

```python
import pytest


@pytest.mark.quarantine(reason="FLAKY-214 shared cart table, owner Mira, remove by 15 Dec")
def test_cart_total_after_reorder(cart_db):
    cart = cart_db.load(user_id=42)
    assert cart.total == 498
```

*tests/test_cart.py*

> 💡 **Why not just add retries?**
> 
> Plugins like pytest-rerunfailures can rerun a failing test automatically with `--reruns 2`. That hides the noise, but it also hides the signal. Mira's double coupon test would have passed on its second try. If you do use retries, report every rerun and treat a test that needed one as flaky until proven otherwise.

---

## 7. Mira's Pipeline, Fixed Properly

Three weeks after the coupon incident, the team followed one written process for every red test.

1. **Read first:** copy the seed, the test ID and the actual versus expected values.
2. **Check the previous commit:** if main was green on the parent commit and red now, assume a real bug.
3. **Replay the order:** run `pytest --randomly-seed=SEED` on the same commit to reproduce test order bugs.
4. **Replay the environment:** use `repro.sh` to run the test 30 times in the CI image with UTC time.
5. **Decide:** consistent means fix the code or test before merge. Intermittent means fix the root cause or quarantine with a ticket.
6. **Review weekly:** nothing stays in quarantine more than two weeks.

The double coupon bug got a proper fix: checkout now locks the cart row, and the test fixture rolls back its transaction after every test. Using seeds from old failed runs, Mira found eleven more order dependent tests and fixed nine. Red builds on main dropped from about 25% to under 3%, and reruns fell from around 40 a day to 4. Now, when a test goes red, people believe it.

---

## 8. Common Myths

**✅ Pros**

- Reality: a test that fails only sometimes can still be catching a real race condition or ordering bug.
- Reality: rerunning is fine as a diagnostic, as long as you record the result and act on it.
- Reality: most flaky tests have a specific cause like shared state, time, sleeps or network.
- Reality: quarantine with an owner and a deadline keeps the suite honest and the pipeline usable.

**❌ Cons**

- Myth: if it passes on rerun, the failure was just noise.
- Myth: you should never rerun a failed test.
- Myth: flaky tests are random and cannot really be fixed.
- Myth: skipping a flaky test with pytest.mark.skip is the same as quarantining it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Clicking rerun without reading the log | Real bugs slip through on a lucky green run | Read the first failure and copy the seed before any rerun |
| Reading only the last line of the log | You fix a knock on error, not the root cause | Start from the first FAILED or ERROR entry |
| Using date.today() or datetime.now() in assertions | Tests fail at certain hours on UTC runners | Freeze time or inject a clock |
| Skipping flaky tests forever | Coverage silently shrinks and bugs return | Quarantine with a ticket, owner and removal date |
| Using ubuntu-latest and unpinned tool versions | Tests break overnight with no code change | Pin the runner image and dependency versions |

---

## 10. Interview Questions on This Topic

Interviewers want to hear a process, not a list of tools.

| Question | What a strong answer includes |
|---|---|
| A test fails in CI but passes locally. What do you do? | Read the log, compare environment (versions, TZ, env vars), replay seed and image, then decide |
| How do you tell a flaky test from a real bug? | Rerun on the same commit, check the parent commit, repeat the test many times, look at order and timing |
| Should CI retry failing tests automatically? | Only with visibility; retries hide real race conditions if nobody tracks them |
| How do you handle a flaky test you cannot fix today? | Quarantine it with a marker, a ticket, an owner and a deadline, and keep running it in a non blocking job |

#### A weak answer and a strong one

> If a test is flaky I rerun the pipeline, and if it keeps failing I skip that test so the team is not blocked.

> First I read the first failure and note the seed. I check whether the parent commit was green, then replay the same seed and run the test 30 to 50 times in the CI image. If it fails consistently it is a real bug or a broken test and gets fixed before merge. If it is intermittent I look for shared state, time zone or sleep issues. If I cannot fix it the same day, I quarantine it with a ticket and owner, and it keeps running in a non blocking job.

The strong answer shows a process, names real causes and treats quarantine as temporary.

---

## 11. Try This Today

Build and catch a flaky test in about 20 minutes, using a free GitHub account and Python on your machine.

- **Set up:** create a folder with a tiny module and run `pip install pytest pytest-randomly pytest-repeat freezegun`.
- **Write a flaky test:** one test appends to a module level list, another asserts the list is empty.
- **Catch it:** run `pytest` a few times and note the `Using --randomly-seed` line when it fails. Replay that seed and watch it fail every time.
- **Fix it:** move the shared list into a pytest fixture so each test gets a fresh one, then run `pytest --count=50` to confirm.
- **Push it:** add the section 6 workflow to a public GitHub repo, break a test on purpose and find the JUnit report artifact.

---

## 12. Key Takeaways

- A red test is evidence. Decide whether it is a real bug, a flaky test, an environment difference or a broken test before rerunning.
- Read the first failure, and copy the seed, test ID and actual versus expected values.
- Reproduce with the same commit, seed, Python version and time zone, ideally in the CI image.
- Most flaky tests come from shared state, time, sleeps, network calls or unordered results, and all of these can be fixed.
- Pin the runner, set timeouts, upload reports on failure, and quarantine flaky tests with an owner and a deadline.
- Next up is **Dependency Issues**, which covers builds that break because a package version changed, a registry went down or a lockfile drifted.
