# Test Reports

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-test-reports

Avni ran the build platform at a health insurance startup in Gurugram. Forty developers pushed to one repository that held a Python claims service and a React customer portal, with about 2,600 tests between them. When a pull request went red, the only clue was the raw job log, around 19,000 lines of pip output, warnings and test dots. Somewhere inside was the one line that mattered.

Avni timed it one week. A developer needed about 20 minutes on average just to find which test had failed and why. There were roughly 30 red builds a week, so the team was losing 10 hours every week to scrolling. Worse, one test called `test_cashless_limit_at_midnight` had failed 11 times that month. Every time, someone clicked re run, it passed, and nobody noticed the pattern. Nobody could see the pattern, because nothing remembered anything between runs.

![Map of this topic. In the centre is Test Reports. Around it are six parts: JUnit XML, the shared format. Runner flags for pytest, Jest, Maven and Go. Publishing in CI with GitHub Actions, GitLab and Jenkins. Job summaries you can read in ten seconds. Avni at work with 19,000 log lines. And interview questions, what they really ask.](../images/ci-cd-test-reports/1796024368549-639847052.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Test Report Is

> 💡 **In one line**
> 
> A test report is a machine readable file, usually JUnit XML, that your test runner writes during a CI run and that lists every test with its result, time and failure message, so the CI platform can show failures directly on the pull request instead of hiding them in the log.

The log tells you what happened in time order. The report tells you what the result was, test by test. Both are useful, but they answer different questions. When a build goes red, the first question is always *which test failed and with what message*, and the report answers it in one click.

A report also outlives the run. Because it is structured data, your CI platform can compare it with earlier runs, count how often a test fails, and show which tests are getting slower. A log cannot do any of that.

---

## 2. Inside a JUnit XML File

JUnit XML started with the Java JUnit tool and its Ant task, but today almost every runner in every language can write it. There is no single official schema, which is why small details differ between tools, yet the core shape is the same everywhere.

![Structure of a JUnit XML file from top to bottom. At the top is testsuites, the whole run, in black. Below it is testsuite, which holds counts and total time. Below that is testcase, highlighted in yellow, with classname, name and time. A testcase can contain one of three children: failure, meaning an assertion was wrong; error, meaning the test crashed or its setup broke; and skipped, in grey, meaning it was not run and a reason is given.](../images/ci-cd-test-reports/1796024370230-684661311.png)

*One testsuites root, one or more suites, and one testcase element per test.*

Here is a small report written by `pytest --junitxml=reports/junit.xml` on a GitHub hosted Ubuntu runner, trimmed to five tests. Real ones are longer but look exactly like this.

```plaintext
<?xml version="1.0" encoding="utf-8"?>
<testsuites name="pytest tests">
  <testsuite name="pytest" errors="1" failures="1" skipped="1" tests="5" time="2.481">
    <testcase classname="tests.test_claims" name="test_claim_within_sum_insured" time="0.004" />
    <testcase classname="tests.test_claims" name="test_cashless_limit_at_midnight" time="0.012">
      <failure message="AssertionError: assert 'REJECTED' == 'APPROVED'">tests/test_claims.py:48: AssertionError</failure>
    </testcase>
    <testcase classname="tests.test_hospitals" name="test_network_hospital_lookup" time="0.000">
      <error message="failed on setup with &quot;ConnectionRefusedError: [Errno 111] Connection refused&quot;">tests/conftest.py:22</error>
    </testcase>
    <testcase classname="tests.test_premium" name="test_gst_added_to_premium" time="0.002" />
    <testcase classname="tests.test_premium" name="test_senior_citizen_discount" time="0.000">
      <skipped type="pytest.skip" message="discount rules pending" />
    </testcase>
  </testsuite>
</testsuites>
```

*A JUnit XML report from pytest. The file is XML, shown here as plain text.*

- **testsuite attributes:** the totals: `tests`, `failures`, `errors`, `skipped` and `time` in seconds.
- **classname and name:** together they identify the test. CI tools use them to match the same test across runs.
- **failure versus error:** a failure means an assertion was false, so the code gave a wrong answer. An error means something blew up, often in a fixture or setup, so the test never got to check anything.
- **skipped:** the test was deliberately not run, with a reason you can audit later.

> **Note**
> 
> The difference between failure and error is a real debugging hint. Ten errors with the same ConnectionRefusedError usually means one broken service or fixture, not ten broken features.

---

## 3. Getting Every Test Runner to Write a Report

Most runners need one flag or one small plugin. This table covers the ones you will meet most in Indian product companies and service teams.

| Runner | How to get JUnit XML | Where the file lands |
|---|---|---|
| pytest | pytest --junitxml=reports/junit.xml | The path you pass |
| Jest | Install jest-junit, then add it with --reporters | junit.xml, or JEST_JUNIT_OUTPUT_DIR |
| Maven Surefire | Nothing extra, mvn test writes it | target/surefire-reports/TEST-*.xml |
| Gradle | Nothing extra, gradle test writes it | build/test-results/test/*.xml |
| Go | gotestsum --junitfile reports/junit.xml | The path you pass |
| Playwright | Add the junit reporter with an outputFile | The file set in playwright.config |

```bash
pytest --junitxml=reports/junit.xml
JEST_JUNIT_OUTPUT_DIR=reports npx jest --ci --reporters=default --reporters=jest-junit
gotestsum --junitfile reports/junit.xml -- ./...
```

*Three runners, one format. Keeping `--reporters=default` in Jest means the normal console output still appears in the log.*

Pick one folder, such as `reports/`, for every service in the repository. The publishing steps in the next sections then look the same everywhere, and nobody has to remember five different paths.

---

## 4. Publishing Reports in GitHub Actions

Writing the file is half the job. The CI platform must read it and show it. In GitHub Actions there is no built in JUnit viewer, so teams use a marketplace action that turns the XML into a check run with annotations, plus the native job summary and artifact upload.

```yaml
name: tests

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read
  checks: write

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: pip install -r requirements.txt
      - name: Run tests
        run: pytest --junitxml=reports/junit.xml
      - name: Publish test report
        if: ${{ !cancelled() }}
        uses: mikepenz/action-junit-report@v5
        with:
          report_paths: reports/junit.xml
          require_tests: true
      - name: Write job summary
        if: ${{ !cancelled() }}
        run: python scripts/test_summary.py reports/junit.xml
      - name: Keep the raw report
        if: ${{ !cancelled() }}
        uses: actions/upload-artifact@v4
        with:
          name: junit-report
          path: reports/
          retention-days: 14
```

*.github/workflows/tests.yml. Checked with actionlint and yamllint.*

- **if: ${{ !cancelled() }}:** the most important line. When tests fail, the test step exits with code 1 and every later step is skipped by default. This condition makes the report steps run after a failure, which is exactly when you need them.
- **checks: write:** the report action creates a check run on the commit. Without this permission it cannot. Pull requests from forks get a read only token, so those need a separate workflow if you accept outside contributions.
- **require_tests: true:** fails the step if the file has no tests. This catches the silent case where a wrong path or a crashed runner produces an empty report and the build looks green.
- **upload-artifact:** keeps the raw XML for 14 days, so anyone can download it later or feed it into another tool.

![Flow of a failing run in two rows. First row: run tests, where pytest writes junit.xml. Then tests fail and the step exits with 1. Then the report steps, highlighted in yellow, still run because the run was not cancelled. Second row: the PR check shows the failed test and its message. The job summary shows the counts in one table. And the artifact, in black, keeps the raw XML for 14 days.](../images/ci-cd-test-reports/1796024371592-980431433.png)

*A red test step should still produce a report, a summary and an artifact.*

---

## 5. The Same Idea in GitLab CI and Jenkins

GitLab and Jenkins both read JUnit XML natively, so you only point them at the file.

```yaml
unit-tests:
  stage: test
  image: python:3.12-slim
  script:
    - pip install -r requirements.txt
    - pytest --junitxml=reports/junit.xml
  artifacts:
    when: always
    expire_in: 14 days
    paths:
      - reports/
    reports:
      junit: reports/junit.xml
```

*A job in .gitlab-ci.yml. artifacts:reports:junit feeds the merge request test widget and the pipeline Tests tab.*

`when: always` plays the same role as `!cancelled()` in Actions. By default GitLab uploads artifacts only for successful jobs, which would throw away the report on exactly the runs you care about. Once the report is uploaded, the merge request widget lists new failures, and GitLab can show how often a failing test has failed recently on the default branch.

```groovy
pipeline {
  agent any
  stages {
    stage('Test') {
      steps {
        sh 'mvn -B test'
      }
    }
  }
  post {
    always {
      junit testResults: 'target/surefire-reports/*.xml', allowEmptyResults: false
    }
  }
}
```

*A declarative Jenkinsfile. The junit step comes from the JUnit plugin.*

In Jenkins, the `junit` step inside `post { always }` records results even when the stage fails. The build page then shows a Test Result link and, after a few builds, a Test Result Trend graph. Here a failing test makes `mvn` exit non zero, so the build is marked FAILURE. Some teams run `mvn -B test -Dmaven.test.failure.ignore=true` instead, and then the `junit` step marks the build UNSTABLE when tests fail, which keeps test failures separate from compile failures.

---

## 6. A Summary Your Team Reads in Ten Seconds

Check runs are great, but some people only open the workflow run page. GitHub Actions lets any step write Markdown to the file named in `$GITHUB_STEP_SUMMARY`, and it appears at the top of the run. This short script reads the JUnit file and writes a table plus the list of broken tests.

```python
import os
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
suites = [root] if root.tag == "testsuite" else root.findall("testsuite")

counts = {"passed": 0, "failed": 0, "errors": 0, "skipped": 0}
broken = []
seconds = 0.0
for suite in suites:
    seconds += float(suite.get("time", 0))
    for case in suite.findall("testcase"):
        name = case.get("classname") + "::" + case.get("name")
        failure = case.find("failure")
        error = case.find("error")
        if failure is not None:
            counts["failed"] += 1
            broken.append((name, failure.get("message", "")))
        elif error is not None:
            counts["errors"] += 1
            broken.append((name, error.get("message", "")))
        elif case.find("skipped") is not None:
            counts["skipped"] += 1
        else:
            counts["passed"] += 1

lines = [
    "| Passed | Failed | Errors | Skipped | Time |",
    "|---|---|---|---|---|",
    "| {passed} | {failed} | {errors} | {skipped} | ".format(**counts) + f"{seconds:.1f}s |",
    "",
]
for name, message in broken:
    lines.append(f"- **{name}**: `{message[:200]}`")

text = "\n".join(lines) + "\n"
summary = os.environ.get("GITHUB_STEP_SUMMARY")
if summary:
    with open(summary, "a", encoding="utf-8") as fh:
        fh.write(text)
print(text)
```

*scripts/test_summary.py. Checked with python3 -m py_compile and run against the sample report above.*

Run against the five test report from section 2, the script prints the following. In a workflow, the same text shows up as a rendered table on the run page.

```plaintext
| Passed | Failed | Errors | Skipped | Time |
|---|---|---|---|---|
| 2 | 1 | 1 | 1 | 2.5s |

- **tests.test_claims::test_cashless_limit_at_midnight**: `AssertionError: assert 'REJECTED' == 'APPROVED'`
- **tests.test_hospitals::test_network_hospital_lookup**: `failed on setup with "ConnectionRefusedError: [Errno 111] Connection refused"`
```

The time comes from the suite total, not the sum of test times, because fixtures and collection also take time and the suite number includes them.

---

## 7. Avni's Pipeline, Fixed Properly

Avni rolled this out over one sprint. No test was rewritten; only the way results were collected and shown changed.

1. **One folder:** every service writes JUnit XML into `reports/`, pytest with `--junitxml` and the portal with `jest-junit`.
2. **Run after failure:** every report step gets `if: ${{ !cancelled() }}`.
3. **Show it on the PR:** the report action adds a check with the failed test name, message and file line.
4. **Guard against empty reports:** `require_tests: true` turns a missing file into a red build.
5. **Keep history:** reports from `main` go into a small weekly job that counts failures per test name.
6. **Act on the numbers:** any test failing more than three times a week on `main` gets a ticket and an owner.

The weekly count found the problem in its first run. `test_cashless_limit_at_midnight` failed only when the job ran between 12:00 AM and 5:30 AM IST, because the test built dates in UTC while the code used IST. One line fixed it. Time to find a failing test dropped from about 20 minutes to under one, and the team got back most of those 10 hours a week.

> 💡 **What changed**
> 
> The tests were the same and the failures were the same. What changed was that every result became data with a name, a message and a history, so the team could see it in one click and spot patterns across weeks instead of guessing.

---

## 8. Common Myths

**✅ Pros**

- Reality: a report is mostly for the failing case, so it must be produced when tests fail.
- Reality: JUnit XML works for Python, JavaScript, Go, .NET and more, not only Java.
- Reality: an empty or missing report can make a broken build look green unless you guard against it.
- Reality: history across runs is where flaky and slow tests become visible.

**❌ Cons**

- Myth: if the tests pass, nobody needs the report anyway.
- Myth: JUnit XML is only for Java projects.
- Myth: if the report step is green, the tests ran fine.
- Myth: one report per run is enough; old runs do not matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Report step without a run after failure condition | Step is skipped on red builds, the only time it matters | Use if: ${{ !cancelled() }}, when: always or post always |
| Wrong path in the publish step | Nothing is published and the job may still pass | Use one reports folder and require_tests or allowEmptyResults: false |
| Only printing results to the console | People scroll thousands of lines to find one failure | Write JUnit XML and publish it as a check or widget |
| Missing checks: write permission | The report action fails with a permissions error | Grant checks: write at workflow or job level |
| Never reading report history | Flaky tests are re run for months without a fix | Count failures per test on main every week |

---

## 10. Interview Questions on This Topic

Test reporting comes up when interviewers ask how you make a pipeline easy to debug.

| Question | What a strong answer includes |
|---|---|
| What is a test report in CI? | Structured per test results, JUnit XML, shown on the PR instead of only in the log |
| Failure versus error in JUnit XML? | Wrong assertion versus a crash or broken setup, and why that guides debugging |
| Why does my report step not run on failures? | Later steps skip after a failure; use !cancelled(), when: always or post always |
| How do you find flaky tests? | Keep reports from main, count failures per test name, act on a threshold |
| How do you stop an empty report passing? | require_tests, allowEmptyResults: false, and fail when the file is missing |

#### A weak answer and a strong one

> We use JUnit reports so we can see which tests failed in the CI.

> Every runner in our repo writes JUnit XML to one folder. A step with if: !cancelled() publishes it as a check on the pull request and uploads it as an artifact, and require_tests stops an empty report passing. We also count failures per test on main each week. That is how we found a test that failed only after midnight IST because it mixed UTC and IST dates.

The strong answer names the format, the after failure condition, the empty report guard and a real result that came from the history.

---

## 11. Try This Today

Everything below is free on a public GitHub repository and takes about 30 minutes.

- **Create:** a small Python repo with three tests in `tests/`, one of which fails on purpose.
- **Run locally:** `pytest --junitxml=reports/junit.xml` and open the file to find the failure element.
- **Add the workflow:** from section 4, including the summary script from section 6, and push it.
- **Check:** the failed test appears as a check annotation and as a table on the run page, even though the test step is red.
- **Break it:** change the report path to a wrong one and confirm `require_tests` turns the build red.

---

## 12. Key Takeaways

- A test report lists every test with its result, time and message, usually as JUnit XML.
- A failure is a wrong assertion; an error is a crash or broken setup.
- Report steps must run after a failed test step: !cancelled() in Actions, when: always in GitLab, post always in Jenkins.
- Guard against empty or missing reports so a broken run cannot look green.
- Reports kept over time reveal flaky and slow tests that single logs never show.
- Next up is **Test Parallelization**, which shows how to split a slow suite across several runners and still get one clean report.
