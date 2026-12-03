# Code Coverage

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-code-coverage

Nakul was a backend engineer at a health insurance startup in Chennai. The policy service was written in Python, and the CTO had set one rule a year earlier: line coverage must stay above 90 percent or the pull request cannot merge. The dashboard had been green for months at 91 percent, and everyone felt safe.

Then a developer changed the refund rule for cancelled policies. Customers who cancel within 15 days get a full refund, and after that they get half. The change accidentally made day 15 itself count as late. For three weeks, 1,140 customers who cancelled on exactly day 15 got half the refund they were owed. Fixing it cost about ₹6.2 lakh in corrections and a week of support calls. Coverage never dropped below 91 percent during any of it.

When Nakul opened the test file, the reason was sitting in plain sight. The test for refunds called the function and asserted nothing. Every line ran, so the coverage tool counted every line as covered. This lesson is about what code coverage really measures, how to use it as a CI gate, and how Nakul rebuilt the gate so it could not be fooled like that again.

![Map of this topic. A black header node reads Code Coverage and points to six parts. What coverage is, the code the tests actually ran. Coverage as a CI gate, thresholds that fail builds. Line versus branch, why 100 percent can lie. Diff coverage, gating only the new code. Tools per stack, pytest-cov, Jest and JaCoCo. Interview questions, what they really ask.](../images/ci-cd-code-coverage/1796024444120-865640847.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Code Coverage Is

> 💡 **In one line**
> 
> Code coverage is the percentage of your code that actually executed while the test suite ran, measured per line, branch or function, and in CI it is used to spot untested code and to fail builds that drop below an agreed level.

Coverage answers one narrow question: *which parts of the code did the tests run?* It does not answer whether the tests checked the right results. A test with no assertion at all still produces coverage, which is exactly what bit Nakul's team.

Used well, coverage is a map of blind spots. A file at 30 percent tells you where nobody has written tests. Used badly, it becomes a target that people game, and a high number starts to hide risk instead of showing it.

> Coverage tells you what your tests did not touch. It cannot tell you whether what they touched is correct.

---

## 2. The Types of Coverage

| Type | What counts as covered | What it misses |
|---|---|---|
| Line coverage | Each line that ran at least once | An if that was only ever true or only ever false |
| Statement coverage | Each statement that ran; close to line coverage | Same gaps as line coverage |
| Branch coverage | Each possible path out of a decision, true and false | Combinations of several conditions |
| Function coverage | Each function called at least once | Almost everything inside the function |
| Condition coverage | Each boolean part of a condition seen as true and false | Rarely reported by default tools |

Branch coverage is the one that matters most in practice. Here is the refund function from Nakul's story.

```python
def refund_amount(paid, days_since_start):
    refund = paid
    if days_since_start > 15:
        refund = paid * 0.5
    return round(refund, 2)
```

*app/refunds.py: five statements and one decision with two paths.*

```python
from app.refunds import refund_amount


def test_refund_late_cancel():
    refund_amount(10000, 20)
```

*tests/test_refunds.py: runs every line and checks nothing.*

With `days_since_start` set to 20, the `if` is true, so all five lines run and line coverage is 100 percent. But the false path, where the refund stays at the full amount, never ran. Branch coverage catches that. And neither number notices that the test has no `assert`.

---

## 3. How Coverage Tools Work

Coverage tools watch the code while tests run. Python's coverage.py uses the interpreter's trace and monitoring hooks. Istanbul, used by Jest and nyc, rewrites JavaScript to add counters. JaCoCo adds probes to Java bytecode through a Java agent. Go's compiler inserts counters when you pass `-cover`.

![Flow of a coverage run from top to bottom. A black node, test run starts, with pytest, jest or go test. Then, in yellow, instrumented code records every line and branch hit. Then raw coverage data files such as .coverage, coverage.out or lcov. Then reports for the terminal, HTML and XML for other tools. Then a yellow threshold check asking whether the total is below the floor. If yes, the build fails with a non zero exit code. If no, a black node shows the build continues and the report is saved as an artifact.](../images/ci-cd-code-coverage/1796024445495-70624735.png)

*Every tool follows the same path: record hits, write raw data, report, then compare with a threshold.*

The XML and lcov formats matter in CI. Cobertura style XML and lcov files are what services like Codecov, SonarQube and GitLab's coverage visualisation read, so most pipelines produce one of them alongside the human readable report.

---

## 4. Measuring Coverage in Python

Nakul's service uses pytest with the pytest-cov plugin, which wraps coverage.py. First the plain line coverage run, as the team had been doing.

```bash
pip install pytest pytest-cov
pytest --cov=app --cov-report=term-missing
```

*`--cov=app` measures only your package, not libraries. `term-missing` lists the line numbers that never ran.*

Next, the same suite with branch coverage and a failing threshold. This output is from a GitHub Actions Ubuntu runner with Python 3.12; your numbers will differ.

```bash
pytest --cov=app --cov-branch --cov-report=term-missing --cov-fail-under=80
```

```plaintext
_______________ coverage: platform linux, python 3.12.7-final-0 ________________

Name              Stmts   Miss Branch BrPart  Cover   Missing
-------------------------------------------------------------
app/__init__.py       0      0      0      0   100%
app/premium.py       13      6      8      2    43%   6, 13-17
app/refunds.py        5      0      2      1    86%   3->5
-------------------------------------------------------------
TOTAL                18      6     10      3    54%
FAIL Required test coverage of 80% not reached. Total coverage: 53.57%
3 passed in 0.04s
```

- **Branch and BrPart:** the number of possible paths, and how many decision lines had at least one path that never ran.
- **3->5:** the jump from line 3 straight to line 5, the false path of the refund `if`, never happened. In the line only run, refunds.py showed 100 percent.
- **FAIL Required test coverage:** pytest-cov makes the command exit non zero, so the CI step fails even though all 3 tests passed.

---

## 5. Coverage in JavaScript, Java and Go

#### Jest

```json
{
  "scripts": {
    "test": "jest"
  },
  "jest": {
    "collectCoverage": true,
    "collectCoverageFrom": ["src/**/*.js"],
    "coverageReporters": ["text", "lcov", "cobertura"],
    "coverageThreshold": {
      "global": {
        "branches": 70,
        "functions": 80,
        "lines": 80,
        "statements": 80
      }
    }
  }
}
```

*package.json: `collectCoverageFrom` also counts files no test imports, which otherwise stay invisible.*

```plaintext
----------|---------|----------|---------|---------|-------------------
File      | % Stmts | % Branch | % Funcs | % Lines | Uncovered Line #s
----------|---------|----------|---------|---------|-------------------
All files |   82.35 |    64.28 |   85.71 |   81.25 |
 quote.js |   82.35 |    64.28 |   85.71 |   81.25 | 14,31,40
----------|---------|----------|---------|---------|-------------------
Jest: "global" coverage threshold for branches (70%) not met: 64.28%
```

#### Go

```bash
go test -coverprofile=coverage.out ./...
go tool cover -func=coverage.out
go tool cover -html=coverage.out -o coverage.html
```

```plaintext
ok  	example.com/claims	0.473s	coverage: 33.3% of statements
example.com/claims/claims.go:3:		Payout		60.0%
example.com/claims/claims.go:13:	Status		0.0%
total:					(statements)	33.3%
```

#### Java

Java teams use the **JaCoCo** plugin. With Maven, `mvn verify` runs the tests with the JaCoCo agent and writes `target/site/jacoco/index.html` and `jacoco.xml`; the plugin's `check` goal fails the build below a set ratio. Gradle has `jacocoTestReport` and `jacocoTestCoverageVerification` tasks for the same jobs.

---

## 6. Coverage as a CI Gate

Nakul's new workflow does three things on every pull request: a total floor, a stricter rule for changed lines, and a saved report.

```yaml
name: tests

on:
  pull_request:

jobs:
  test:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - name: Tests with coverage
        run: pytest --cov=app --cov-branch --cov-report=xml --cov-report=term-missing --cov-fail-under=75
      - name: Coverage on changed lines
        run: diff-cover coverage.xml --compare-branch=origin/main --fail-under=85
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: coverage-report
          path: coverage.xml
          retention-days: 14
```

*.github/workflows/tests.yml*

- **fetch-depth: 0:** fetches full history so `origin/main` exists and diff-cover can compute the diff.
- **--cov-fail-under=75:** a floor set at the current branch coverage, so the total can only hold or rise.
- **diff-cover ... --fail-under=85:** a higher bar only for lines this pull request added or changed.
- **if: always():** uploads the report even when tests fail, which is when you need it most.

---

## 7. Diff Coverage: Gate the New Code

Demanding 90 percent across an old codebase pushes people to write junk tests for code nobody is touching. Gating only the changed lines is fairer and works better. SonarQube's default quality gate, Sonar way, checks coverage on new code, and Codecov reports a patch status for the same reason.

![Diff coverage in two rows. First row: the pull request diff, only the changed lines. Then coverage.xml, which lines the tests ran. Then, in yellow, diff-cover matches the two. Second row: a yellow node, the score for new code, 3 of 4 lines, 75 percent. Then a black node, below the 85 percent floor, the step fails and names line 22.](../images/ci-cd-code-coverage/1796024451707-780916456.png)

*Diff coverage scores only the lines a pull request touches.*

On a pull request that added a senior citizen loading function with one test for a 30 year old, the output looks like this on a CI runner:

```plaintext
Failure. Coverage is below 85%.
-------------
Diff Coverage
Diff: origin/main...HEAD, staged and unstaged changes
-------------
app/premium.py (75.0%): Missing lines 22
-------------
Total:   4 lines
Missing: 1 line
Coverage: 75%
-------------
```

Line 22 is the `return round(base * 1.2, 2)` path for customers aged 60 and above. The author adds one more test and the step turns green.

---

## 8. What Coverage Cannot Tell You

Coverage proves code ran. It does not prove anything was checked. To measure whether tests actually catch bugs, teams use **mutation testing**: a tool makes small changes to the code, such as turning `>` into `>=`, and reruns the tests. If the tests still pass, that mutant survived, and you have found a weak test. Common tools are PIT for Java, Stryker for JavaScript, TypeScript and C#, and mutmut for Python. Mutation runs are slow, so most teams run them nightly or weekly, not on every pull request.

1. **Switch to branch coverage:** add `--cov-branch`; the total fell from 91 to 74 percent, which was the honest number.
2. **Set the floor at today's value:** `--cov-fail-under=75` after one small fix, so it can only go up.
3. **Gate new code harder:** diff-cover at 85 percent on changed lines.
4. **Review assertions, not just numbers:** the pull request template asks what each new test asserts.
5. **Run mutmut weekly:** the first run found 23 surviving mutants, including the day 15 boundary.
6. **Fix the boundary test:** tests now assert refunds for day 14, 15 and 16.

> 💡 **What changed for Nakul's team**
> 
> The dashboard number went down, from 91 percent line coverage to 76 percent branch coverage, and the team got safer. Two months later a pull request touched the cancellation window again. The new day 15 test failed in CI within four minutes, before any customer saw a wrong refund.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: high coverage only shows code ran; assertions decide whether bugs are caught.
- Reality: branch coverage is a stricter and more honest measure than line coverage.
- Reality: gating changed lines works on old codebases without a rewrite.
- Reality: the right target depends on the code; payment and pricing logic deserves more than glue code.

**❌ Cons**

- Myth: 90 percent coverage means the code is well tested.
- Myth: line coverage and branch coverage tell the same story.
- Myth: you need high coverage everywhere before adding a gate.
- Myth: 100 percent coverage should be the goal for every service.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Gating only on line coverage | Untested else paths look covered | Turn on branch coverage |
| Setting a big target on old code overnight | People write junk tests to hit the number | Floor at today's value, stricter diff coverage |
| Not measuring files with no tests | Untouched files never appear in the report | Use --cov=package or collectCoverageFrom |
| Shallow clone with diff-cover | origin/main is missing and the step errors | Use fetch-depth: 0 in checkout |
| Counting tests and generated code | The percentage is inflated | Omit tests, migrations and generated files |
| Treating the number as the goal | Assertion free tests pass review | Review what tests assert; try mutation testing |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Line vs branch coverage? | Branch counts both paths of each decision; 100% lines can hide an untested else |
| Is 100% coverage enough? | No; coverage shows execution, not assertions; mention mutation testing |
| How would you add a coverage gate to a legacy repo? | Floor at current value, diff coverage on new code, raise over time |
| Which tools have you used? | pytest-cov or coverage.py, Jest with Istanbul, JaCoCo, go test -cover, Codecov or SonarQube |
| Coverage dropped 5% on a PR with no logic change. Why? | New untested files counted, or include and omit paths changed |

#### A weak answer and a strong one

> We keep coverage above 90 percent, so our code is well tested.

> We gate on branch coverage, not lines. The total has a floor at the current value, and changed lines must hit 85 percent through diff-cover. Coverage only proves code ran, so reviewers check what tests assert, and we run mutation testing weekly. That combination caught a refund boundary bug that our old 91 percent line coverage had missed.

The strong answer shows the candidate knows the limits of the number and has a practical way to use it anyway.

---

## 11. Try This Today

About 20 minutes on your laptop and a free GitHub repository.

- **Copy the refund example:** save `app/refunds.py`, an empty `app/__init__.py` and the assertion free test from section 2.
- **Run line coverage:** `pytest --cov=app --cov-report=term-missing` and see 100 percent for refunds.py.
- **Run branch coverage:** add `--cov-branch` and find the `3->5` gap.
- **Fix it properly:** add asserts for days 14, 15 and 16 and watch the bug from the story appear if you change `>` to `>=`.
- **Gate it:** push the workflow from section 6 and open a pull request that adds an untested function.

---

## 12. Key Takeaways

- Coverage measures what code ran during tests, not whether results were checked.
- Branch coverage is more honest than line coverage and should be the default in CI.
- Use a floor at today's value plus a stricter diff coverage rule for new code.
- Save coverage XML or lcov as a CI artifact so tools and people can read it.
- Mutation testing and assertion reviews find the weak tests coverage cannot see.
- Next up is **Build Artifacts**, which covers what a pipeline should produce once code passes its checks and why you build it once and deploy that same file everywhere.
