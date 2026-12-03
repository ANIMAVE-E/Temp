# Shift Left Testing

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-shift-left-testing

Yash was the test automation lead at a digital lending startup in Gurugram. Thirty developers worked in two week sprints, and testing happened at the very end. Once a sprint closed, four testers spent five working days clicking through the staging app. Every cycle they logged around 120 bugs, the developers had already moved on to new work, and fixing a bug meant first remembering what the code even did.

Then came the Diwali sale. Marketing launched a *no cost EMI* offer, which simply meant a loan at 0% interest. The EMI function divided by `(1 + r)^n - 1`, which becomes zero when the rate is zero. At 7:40 PM on the busiest evening of the year, checkout started crashing. It took 2 hours and 10 minutes to find and fix, and about 4,200 loan applications failed. The bug had sat in the code for three weeks. When Yash went through the last cycle's 120 bugs, about 70 of them were the same kind of thing: an unhandled edge case, an unused import, a wrong field name. Each one could have been caught in seconds on the developer's own laptop.

![Map of this topic. In the centre is Shift Left Testing. Around it are six parts: what shift left means, test earlier, not less. Why late costs more, bugs grow with time. Pre-commit hooks, checks before the commit. Checks on every pull request, with tests, SAST and dependency scans. Where a check belongs, a simple rule. And interview questions, what they really ask.](../images/ci-cd-shift-left-testing/1796024083327-120282430.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Shift Left Means

> 💡 **In one line**
> 
> Shift left testing means moving tests and quality checks, including security checks, to the earliest point in the lifecycle where they can run, so problems are found by the person who wrote the code, minutes after writing it, instead of by testers or users days later.

Picture the CI/CD lifecycle from the previous topic drawn left to right: plan, code, build, test, release, deploy, monitor. Traditional testing sits on the right, just before release. Shifting left pulls checks toward the code stage: into the editor, into a hook that runs before each commit, and into the pull request.

It does not mean testing less. It means the cheap, fast checks run early and often, so the slower checks later find only the hard problems. Testers stop being a gate at the end and start designing test cases with developers at the start.

---

## 2. Why Late Bugs Cost More

The cost of a bug grows with the time between writing it and finding it. The exact multiplier varies a lot between teams, but the direction never changes.

| Where the bug is found | Who finds it | What fixing it involves |
|---|---|---|
| In the editor | The author, instantly | Change one line |
| Pre-commit hook | The author, in seconds | Fix and commit again |
| Pull request CI | The author, in minutes | Push one more commit |
| Manual QA on staging | A tester, days later | Reproduce, log a ticket, context switch, retest |
| Production | Customers | Incident call, hotfix, refunds, lost trust |

Yash's Diwali bug sat in the last row. It cost two hours of downtime, a war room of eight people and thousands of failed applications. In the first row, it would have cost a three line test.

---

## 3. The Layers of Early Checks

Shift left is not one tool. It is a set of layers, each one catching what is cheapest to catch at that point.

![Layers of checks in two rows. First row, all highlighted in yellow as the shifted left part: in the editor, with a linter and type hints. Then the pre-commit hook, running format, lint and secret checks. Then pull request CI, with unit tests, SAST and dependency scans. Second row: after merge, with integration tests and staging. Then production, shown in grey, with canary releases and monitoring.](../images/ci-cd-shift-left-testing/1796024084192-975968310.png)

*The yellow layers run before code is merged. The later layers still exist, but now catch far fewer problems.*

| Layer | Typical checks | Example tools |
|---|---|---|
| Editor | Lint, types, formatting | Ruff, ESLint, mypy, TypeScript |
| Pre-commit | Format, lint, private keys, secrets | pre-commit, Husky, gitleaks |
| Pull request | Unit tests, SAST, dependency audit | pytest, Jest, Semgrep, CodeQL, pip-audit, Trivy |
| After merge | Integration, contract, end to end tests | Testcontainers, Pact, Playwright |
| Production | Canary analysis, synthetic checks, alerts | Argo Rollouts, Prometheus, Grafana |

Security shifts left in the same way. **SAST** (static application security testing) reads source code for risky patterns like SQL built from strings. Dependency audits compare your libraries against known vulnerability databases. Secret scanners stop API keys from ever reaching Git history. Teams often call this *DevSecOps*.

---

## 4. Pre-commit Hooks on the Laptop

Git can run a script before every commit. The `pre-commit` framework makes that easy to share: you list hooks in a file in the repository, and every developer gets the same checks. This is the file Yash added at the root of the loans service.

```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v5.0.0
    hooks:
      - id: trailing-whitespace
      - id: check-yaml
      - id: detect-private-key
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.8.4
    hooks:
      - id: ruff
        args: [--fix]
      - id: ruff-format
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.21.2
    hooks:
      - id: gitleaks

```

*.pre-commit-config.yaml pins each hook repository to a version, so every laptop runs the same checks.*

- **pre-commit-hooks:** small built in checks: trailing spaces, valid YAML and accidental private keys.
- **ruff:** a fast Python linter. `--fix` repairs simple problems like unused imports automatically.
- **ruff-format:** formats code so reviews are about logic, not spacing.
- **gitleaks:** scans staged changes for secrets such as API keys and tokens.

```bash
pip install pre-commit
pre-commit install
pre-commit run --all-files
```

*Install the tool, register the Git hook once per clone, then run every hook against the whole repository.*

On the loans service, the first full run looked like this. Your hooks and files will differ.

```plaintext
trim trailing whitespace.................................................Passed
check yaml...............................................................Passed
detect private key.......................................................Passed
ruff.....................................................................Failed
- hook id: ruff
- files were modified by this hook

Found 1 error (1 fixed, 0 remaining).

ruff format..............................................................Passed
Detect hardcoded secrets.................................................Passed
```

Ruff found and removed an unused import, so the hook reports *Failed* because it changed a file. You stage the fix and commit again. After `pre-commit install`, the same checks run automatically on every `git commit`, and the commit is blocked until they pass. Run `pre-commit autoupdate` now and then to move the pinned versions forward.

> **Note**
> 
> Anyone can skip local hooks with git commit --no-verify. That is why every check in the pre-commit file must also run in CI. The hook gives fast feedback; CI is the guarantee.

---

## 5. Fast Checks on Every Pull Request

The Diwali bug needed a unit test, not a tester. Here is the EMI function after the fix, in `app/loans/emi.py`.

```python
from decimal import ROUND_HALF_UP, Decimal


def monthly_emi(principal: Decimal, annual_rate: Decimal, months: int) -> Decimal:
    if months <= 0:
        raise ValueError("months must be positive")
    if annual_rate == 0:
        return (principal / months).quantize(Decimal("0.01"), ROUND_HALF_UP)
    r = annual_rate / Decimal(1200)
    factor = (1 + r) ** months
    emi = principal * r * factor / (factor - 1)
    return emi.quantize(Decimal("0.01"), ROUND_HALF_UP)

```

*A zero rate now takes its own path instead of dividing by zero.*

```python
from decimal import Decimal

import pytest

from app.loans.emi import monthly_emi


def test_standard_loan():
    assert monthly_emi(Decimal("500000"), Decimal("10.5"), 60) == Decimal("10746.95")


def test_zero_interest_loan():
    assert monthly_emi(Decimal("120000"), Decimal("0"), 12) == Decimal("10000.00")


def test_rejects_zero_months():
    with pytest.raises(ValueError):
        monthly_emi(Decimal("100000"), Decimal("12"), 0)

```

*tests/unit/test_emi.py covers a normal loan, the no cost EMI case and bad input.*

The 0% test is the one that matters. It was written while the developer still had the code open, and it will fail forever if anyone reintroduces the bug. Then Yash added a workflow that runs on every pull request, saved as `.github/workflows/pr-checks.yml`.

```yaml
name: pr-checks

on:
  pull_request:

permissions:
  contents: read

jobs:
  fast-checks:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: ruff check --output-format concise .
      - run: pytest -q tests/unit
      - run: pip-audit -r requirements.txt

  sast:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    container:
      image: semgrep/semgrep
    steps:
      - uses: actions/checkout@v5
      - run: semgrep scan --config p/python --error

  integration-tests:
    needs: [fast-checks, sast]
    runs-on: ubuntu-24.04
    timeout-minutes: 25
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: test
        ports:
          - 5432:5432
        options: >-
          --health-cmd pg_isready
          --health-interval 5s
          --health-retries 10
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - run: pytest -q tests/integration
        env:
          DATABASE_URL: postgresql://postgres:test@localhost:5432/postgres

```

*Fast checks and SAST run in parallel; integration tests start only when both pass.*

- **fast-checks:** runs the same lint as the hook, then unit tests, then `pip-audit` to compare dependencies against known vulnerabilities.
- **sast:** runs Semgrep with its Python ruleset inside the official container. `--error` makes the job fail when it finds a problem.
- **integration-tests:** waits for both through `needs`, then runs slower tests against a real PostgreSQL 16 service container.
- **permissions:** gives the workflow token read access only, which is a good default for checks.

In the job log, a healthy unit test step looks like this:

```plaintext
........................................................................ [ 51%]
....................................................................     [100%]
140 passed in 7.84s
```

A week later `pip-audit` failed a pull request, and the output pointed straight at the problem:

```plaintext
Found 1 known vulnerability in 1 package
Name     Version ID                  Fix Versions
-------- ------- ------------------- ------------
requests 2.31.0  GHSA-9wx4-h78v-vm56 2.32.0
```

The developer bumped `requests` to 2.32.0 in the same pull request. Nobody had to file a security ticket, and nothing vulnerable reached staging.

---

## 6. Deciding Where a Check Belongs

Not every check can move all the way left. Put a slow check in a pre-commit hook and developers will skip it. Yash used one simple rule based on speed.

![Decision flow for placing a check. It starts with a new check, shown in black, asking where it should run. First question in yellow: does it run in under 10 seconds with no network? If yes, put it in a pre-commit hook and the editor. If no, second question in yellow: does it run in under 10 minutes on one runner? If yes, run it on every pull request so it blocks the merge. If no, run it after merge or nightly in a full environment, shown in grey.](../images/ci-cd-shift-left-testing/1796024084961-94209074.png)

*Speed decides the layer. The goal is to give each check the earliest place it can run without slowing people down.*

Lint, formatting and secret scans pass the first question. Unit tests, SAST and dependency audits pass the second. Full end to end suites, load tests and DAST scans against a running app usually land in the last box. That last box is not a failure of shift left; it is simply where those checks belong.

---

## 7. Yash's Next Release, Shifted Left

Over two sprints, Yash rolled the changes out in this order:

1. **Count the bugs:** sort the last QA cycle's 120 bugs by the earliest layer that could have caught them.
2. **Add pre-commit:** Ruff, formatting and gitleaks, with a one line setup in the README.
3. **Mirror it in CI:** the same lint on every pull request, so skipping hooks gains nothing.
4. **Write tests with the code:** testers pair with developers on edge cases like 0% interest before coding starts.
5. **Add security checks:** Semgrep and pip-audit on every pull request.
6. **Protect main:** branch protection makes the PR checks required before merge.
7. **Shrink manual QA:** testers focus on exploratory testing of new flows.

Two months later, the QA phase had shrunk from five days to about a day and a half. Bugs logged per cycle dropped from around 120 to 25, and most of those were genuine product questions rather than crashes. Pull request feedback arrived in about 6 minutes. The next festive offer, a 0% loan for 12 months, went live without a single error.

> 💡 **What changed**
> 
> The testers did not disappear and nobody wrote less code. The same checks simply ran at the point where they were cheapest: the editor, the commit and the pull request. The four testers now spent their time on the tricky scenarios no script could think of.

---

## 8. Common Myths

**✅ Pros**

- Reality: testers move earlier, designing test cases with developers instead of only checking at the end.
- Reality: shift right, like canaries and monitoring, still matters; the two work together.
- Reality: only fast checks belong on the laptop; slow ones go to CI or nightly runs.
- Reality: security scans, secret checks and dependency audits shift left too.

**❌ Cons**

- Myth: shift left means you no longer need a QA team.
- Myth: once you shift left, testing in production is pointless.
- Myth: every check should run in the pre-commit hook.
- Myth: shift left is only about unit tests.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Slow checks in pre-commit | Developers use --no-verify every time | Keep hooks under about 10 seconds |
| Hooks without CI | Skipped hooks let bad code merge | Run the same checks in the pull request |
| Turning on every SAST rule at once | Hundreds of false alarms, then everyone ignores them | Start with a small ruleset, tune, then grow |
| Tests only for the happy path | Edge cases like 0% or empty input reach users | Write edge case tests with the code |
| Unpinned hook versions | Checks change silently between laptops | Pin revs and update them on purpose |

---

## 10. Interview Questions on This Topic

Shift left often comes up when interviewers ask how you would speed up releases or improve quality.

| Question | What a strong answer includes |
|---|---|
| What is shift left testing? | Moving checks earlier in the lifecycle so the author finds problems in minutes |
| How would you shift security left? | Secret scanning in hooks, SAST and dependency audits on every pull request |
| Pre-commit hooks or CI checks? | Both: hooks for fast feedback, CI as the enforced guarantee |
| What should not run in a pre-commit hook? | Anything slow or network heavy, like integration or end to end suites |
| What is shift right? | Testing in production with canaries, feature flags and monitoring, which complements shift left |

#### A weak answer and a strong one

> Shift left means we test early so there are fewer bugs.

> Shift left means each check runs at the earliest layer it fits: lint and secret scans in pre-commit hooks, unit tests, Semgrep and pip-audit on every pull request, and slower integration suites after merge. CI repeats the hook checks because hooks can be skipped. On my last team this cut manual QA from five days to under two, and a 0% interest edge case that once caused an outage is now a unit test.

The strong answer names concrete layers and tools, explains why CI still matters and ends with a measured result.

---

## 11. Try This Today

Set up shift left checks on any Python repository in about 20 minutes. Everything here is free.

- **Install:** `pip install pre-commit` and copy the config above into `.pre-commit-config.yaml`.
- **Activate:** run `pre-commit install`, then `pre-commit run --all-files` and fix what it reports.
- **Test it:** add an unused import, try to commit and watch the hook stop you.
- **Mirror in CI:** add the `fast-checks` job to a public GitHub repository, where standard runners are free.
- **Write one edge case test:** find a function in your code that divides, parses or loops, and test its zero or empty input.

---

## 12. Key Takeaways

- Shift left means running checks as early as they can run, so the author finds problems in minutes.
- The cost of a bug grows the longer it lives, and production bugs cost the most.
- Layers: editor, pre-commit hook, pull request CI, after merge, then production monitoring.
- Pre-commit hooks give fast feedback, but CI must repeat them because hooks can be skipped.
- Security shifts left too: secret scanning, SAST and dependency audits on every pull request.
- Speed decides where a check belongs; slow suites still run after merge or nightly.
- Next up is **DevOps Pipeline Overview**, which zooms out to show how CI/CD fits into the full DevOps pipeline from planning to operations.
