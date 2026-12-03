# Test Fail Fast

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-test-fail-fast

Navya moved from QA into the platform team at a logistics company in Pune that plans delivery routes for about 900 trucks a day. The route planner had 3,214 pytest tests, and a green run took 22 minutes. About 1,900 of those tests talked to PostgreSQL through a service container in CI.

One Monday someone changed the PostgreSQL image tag in the workflow to one that did not exist on the runner's mirror. The database never came up. Every database test then waited out a 5 second connection timeout before erroring, one after another. The run took 41 minutes, printed a 60 MB log and reported 1,904 errors that all said the same thing. Fifteen developers pushed that morning, and each of them waited 41 minutes to learn one fact: the database was down. Navya did the maths at lunch. That morning alone cost about ten hours of waiting and around 600 runner minutes.

![Map of this topic. In the centre is Test Fail Fast. Around it are six parts: runner flags such as minus x, maxfail and bail. Health checks that stop before test one. Smoke first, for a one minute verdict. Shards and matrices, where you cancel the siblings. When not to fail fast, on main, nightly and release runs. And interview questions, what they really ask.](../images/ci-cd-test-fail-fast/1796024739794-335282365.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Test Fail Fast Means

> 💡 **In one line**
> 
> Test fail fast means telling the test runner, and the CI jobs around it, to stop as soon as the failures seen so far already decide the result, so a broken change is reported in a minute or two instead of after the whole suite has run.

Once one test has failed on a pull request, the build is red. Running the other 3,000 tests will not turn it green. They might show more failures, which is useful sometimes, but often they only repeat the same root cause hundreds of times.

Fail fast works at three levels. Inside the runner, a flag stops the session after N failures. Before the runner, a health check refuses to start when a dependency is down. Around the runner, CI cancels sibling shards once one has failed. This lesson covers all three, and the cases where you should switch it off.

---

## 2. The Flag in Every Test Runner

Every common runner has a stop early option. The names differ, and so does what they count.

| Runner | Flag | What it counts |
|---|---|---|
| pytest | -x or --maxfail=N | Failed and errored tests |
| Jest | --bail or --bail=N | Failing test files, called test suites |
| Go | go test -failfast | Stops starting new tests after the first failure |
| Gradle | gradle test --fail-fast | Stops the test task after the first failure |
| Maven Surefire | -Dsurefire.skipAfterFailureCount=N | Skips the remaining tests after N failures |
| Playwright | -x or --max-failures=N | Failed tests across all workers |

```bash
pytest -x
pytest --maxfail=10
npx jest --ci --bail=3
go test -failfast ./...
mvn -B test -Dsurefire.skipAfterFailureCount=1
npx playwright test --max-failures=5
```

*`-x` is the same as `--maxfail=1`. Jest counts files, not tests, so `--bail=3` stops after three failing test files.*

> **Note**
> 
> Go's -failfast only affects tests inside one package run. Packages that are already running in parallel finish anyway, so you may still see a few extra failures.

---

## 3. pytest -x and --maxfail in Practice

Navya chose `--maxfail=10` rather than `-x`. One failure can be a fluke. Ten failures usually show the pattern, and the report still names more than one broken test if two things are wrong at once.

![How maxfail works, top to bottom. Run tests in order, 3,214 collected. When a test fails or errors, highlighted in yellow, the counter goes up by 1. Two branches follow. If the counter is under 10, pytest keeps running tests. If the counter reaches 10, shown in black, pytest stops the session. Below that, the summary is printed: 212 passed, 10 errors.](../images/ci-cd-test-fail-fast/1796024740551-663566515.png)

*pytest keeps one counter for failures and errors and ends the session when it reaches the limit.*

On a GitHub hosted Ubuntu runner with the database container down, the run now ends like this. The paths and timings are from Navya's project; yours will differ.

```plaintext
collected 3214 items

tests/test_auth.py ..................................................... [  1%]
tests/test_routes_math.py .............................................. [  6%]
tests/test_shipments.py EEEEEEEEEE

=========================== short test summary info ============================
ERROR tests/test_shipments.py::test_create_shipment - django.db.utils.OperationalError: connection timeout expired
ERROR tests/test_shipments.py::test_assign_truck - django.db.utils.OperationalError: connection timeout expired
...
!!!!!!!!!!!!!!!!!!!!!!!!!! stopping after 10 failures !!!!!!!!!!!!!!!!!!!!!!!!!!!
================== 212 passed, 10 errors in 68.40s (0:01:08) ===================
```

Ten errors at 5 seconds each plus the quick unit tests gives about 68 seconds. The message is the same ten times, which already tells the developer it is an environment problem, not their code.

For local work, pytest also remembers failures in `.pytest_cache`. `pytest --lf` reruns only the last failures and `pytest --ff` runs them first, then the rest. On a laptop this is the fastest way to confirm a fix.

---

## 4. Smoke Checks and Health Checks First

A counter still spends time on ten slow errors. Two cheaper guards come before it.

#### A health check before the first test

```python
import os

import psycopg
import pytest


def pytest_sessionstart(session):
    try:
        psycopg.connect(os.environ["DATABASE_URL"], connect_timeout=3).close()
    except psycopg.OperationalError as exc:
        pytest.exit(f"database not reachable: {exc}", returncode=3)
```

*conftest.py. If PostgreSQL is not reachable within 3 seconds, the whole session ends with exit code 3 before any test runs.*

Exit code 3 is different from the normal test failure code 1, so a pipeline can tell "the environment is broken" apart from "your code broke a test".

#### A smoke subset before the full suite

```bash
pytest -m smoke -x
npx jest --ci --bail --changedSince=origin/main
```

*Mark 30 to 50 critical tests with `@pytest.mark.smoke` and run them first. Jest can run only tests related to files changed since main.*

Register the marker in `pytest.ini` under `markers`, otherwise pytest warns about an unknown mark. Navya's smoke set had 42 tests and finished in about 50 seconds including install.

---

## 5. Fail Fast Across Shards and Matrices

If the suite is split across four runners, a failure in shard 2 says nothing to shards 1, 3 and 4. They keep running unless CI cancels them. GitHub Actions does this by default for a matrix: `strategy.fail-fast` is `true` unless you set it.

```yaml
name: tests

on:
  pull_request:
  push:
    branches: [main]

jobs:
  smoke:
    runs-on: ubuntu-latest
    timeout-minutes: 5
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: pytest -m smoke -x

  full:
    needs: smoke
    runs-on: ubuntu-latest
    timeout-minutes: 30
    strategy:
      fail-fast: ${{ github.event_name == 'pull_request' }}
      matrix:
        group: [1, 2, 3, 4]
    env:
      MAXFAIL: ${{ github.event_name == 'pull_request' && '10' || '0' }}
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: >-
          pytest --splits 4 --group ${{ matrix.group }}
          --maxfail="$MAXFAIL"
          --junitxml=reports/junit-${{ matrix.group }}.xml
      - if: ${{ !cancelled() }}
        uses: actions/upload-artifact@v4
        with:
          name: junit-${{ matrix.group }}
          path: reports/
```

*.github/workflows/tests.yml. Checked with actionlint and yamllint.*

- **needs: smoke:** the four full shards start only if the smoke job passed, so a broken environment costs one small job.
- **fail-fast expression:** on pull requests one failed shard cancels the others; on pushes to main every shard runs to the end.
- **MAXFAIL:** is 10 on pull requests and 0 on main. In pytest, `--maxfail=0` means no limit.
- **timeout-minutes:** is fail fast for hangs. A stuck test cannot hold a runner for the default 360 minutes.

GitLab does not cancel sibling jobs by default. Since GitLab 16.10 you can ask it to cancel the rest of the pipeline when any job fails.

```yaml
workflow:
  auto_cancel:
    on_job_failure: all

test:
  stage: test
  image: python:3.12-slim
  parallel: 4
  script:
    - pip install -r requirements.txt
    - pytest --splits "$CI_NODE_TOTAL" --group "$CI_NODE_INDEX" --maxfail=10 --junitxml=reports/junit.xml
  artifacts:
    when: always
    reports:
      junit: reports/junit.xml
```

*.gitlab-ci.yml. Checked with yamllint. When any job fails, GitLab cancels the rest of the pipeline, including the other parallel shards.*

---

## 6. When Not to Fail Fast

Fail fast trades completeness for speed. That is the right trade on a pull request, where one developer is waiting. It is the wrong trade where the goal is the full picture.

![Decision diagram. At the top, in black: which run is this? Three branches. Pull request, highlighted in yellow: maxfail 10 and cancel shards, which leads to the developer hearing back fast, in about 1 minute when broken. Push to main: every test and every shard. Nightly or release: full picture, no bail. Both main and nightly lead to a full report with all failures and real history.](../images/ci-cd-test-fail-fast/1796024741490-312378371.png)

*Stop early where a person is waiting; run everything where the record matters.*

| Run type | Fail fast? | Why |
|---|---|---|
| Pull request | Yes, maxfail and matrix cancel | A developer is waiting and the build is already red |
| Push to main | No | Full reports feed failure history and flaky test tracking |
| Nightly full run | No | The goal is to see every broken test at once |
| Release candidate | No | Sign off needs a complete, auditable report |
| Debugging a known big break | Off for one run | You want the whole list of what a refactor broke |

There is one more cost. A cancelled shard has no full report, so its tests show as not run, not as passed. Anyone reading the check should know that red with cancelled shards means "stopped early", not "only one test broke".

---

## 7. Navya's Pipeline, Fixed Properly

1. **Health check:** a `pytest_sessionstart` hook exits with code 3 if PostgreSQL is unreachable in 3 seconds.
2. **Smoke job:** 42 tests marked `smoke` run first with `-x`, in about 50 seconds.
3. **Limit on pull requests:** the full shards run with `--maxfail=10` and matrix fail fast.
4. **Full runs on main:** no limit, no cancel, full JUnit reports kept for history.
5. **Timeouts everywhere:** 5 minutes for smoke, 30 for each shard.
6. **Explain it:** a short note in the repo README says what exit code 3 and cancelled shards mean.

Two weeks later a bad Redis image tag broke CI again. This time a matching Redis check in the same hook stopped the run in 19 seconds with one clear message. A green run still took about 22 minutes, because fail fast does nothing for passing builds; it only shortens broken ones. But broken runs, about a quarter of all runs, now ended in one to three minutes instead of 22 to 41.

> 💡 **What changed**
> 
> Nothing in the tests themselves. Navya decided, for each kind of run, how much information was worth waiting for, and set the runner flags, health checks and matrix settings to match that decision.

---

## 8. Common Myths

**✅ Pros**

- Reality: fail fast only shortens failing runs; green runs take just as long.
- Reality: a limit like maxfail 10 keeps speed and still shows the pattern.
- Reality: main, nightly and release runs need the full report.
- Reality: a cancelled shard means not run, so the true count of failures is unknown.

**❌ Cons**

- Myth: turning on fail fast makes the whole pipeline faster.
- Myth: you must choose between -x and seeing everything.
- Myth: if it is good for pull requests, it is good for every run.
- Myth: a red build with cancelled shards means only one test broke.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using -x on main and nightly | Failure history has gaps and flaky tests hide | Fail fast on pull requests only |
| Thinking Jest --bail counts tests | Many tests fail before it stops | Remember it counts failing test files |
| No health check for services | Hundreds of slow identical errors | Check dependencies in a session start hook |
| No job timeouts | A hung test holds a runner for hours | Set timeout-minutes or GitLab timeout |
| Reading cancelled shards as passed | Real failures are missed in review | Treat cancelled as not run |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you think about trade offs, not just flags.

| Question | What a strong answer includes |
|---|---|
| What does pytest -x do? | Stops after the first failure or error; same as --maxfail=1 |
| Would you enable fail fast everywhere? | Pull requests yes; main, nightly and release no, with reasons |
| What does strategy.fail-fast do in GitHub Actions? | Cancels other matrix jobs when one fails; true by default |
| How do you avoid 1,900 identical errors? | Health check that exits early, smoke subset first |
| Does fail fast speed up CI? | Only failing runs; green runs are unchanged |

#### A weak answer and a strong one

> I add -x to the test command so the pipeline stops at the first failure and saves time.

> On pull requests I run a smoke subset with -x, then the full suite with --maxfail=10 and matrix fail fast, plus a session start health check that exits with its own code when the database is down. On main and nightly I turn all of that off so we get full reports for history. It cut our broken runs from up to 41 minutes to under 2, while green runs stayed at 22.

The strong answer separates run types, uses more than one guard, and is honest that green runs do not get faster.

---

## 11. Try This Today

Free on any public GitHub repository, about 30 minutes.

- **Create:** 20 pytest tests where 8 call a helper that raises an exception, to act as a broken dependency.
- **Compare:** run `pytest`, `pytest -x` and `pytest --maxfail=3`, and write down the time and summary line of each.
- **Guard:** add a `pytest_sessionstart` hook that calls `pytest.exit` when an environment variable is missing, then check `echo $?` prints 3.
- **Matrix:** add a two job matrix where one job fails, and watch the other get cancelled; then set `fail-fast: false` and compare.

---

## 12. Key Takeaways

- Test fail fast stops a run once the result is decided: -x, --maxfail, --bail, -failfast and friends.
- Health checks and smoke subsets stop broken environments before the main suite starts.
- Matrix fail fast cancels sibling shards; GitHub does it by default, GitLab needs auto_cancel on_job_failure.
- Use fail fast on pull requests and full runs on main, nightly and release.
- Fail fast shortens broken runs only, and cancelled shards mean not run.
- Next up is **Artifact Repositories**, which starts a new module on where your builds go once the tests pass and how teams store and version them.
