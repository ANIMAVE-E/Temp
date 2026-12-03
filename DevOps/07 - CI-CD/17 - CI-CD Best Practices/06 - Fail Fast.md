# Fail Fast

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-fail-fast

Ishaan ran the CI platform at an edtech company in Hyderabad with about 60 developers. Every pull request went through one long pipeline: build the Docker image, run integration tests, run browser tests, and only then run the linter. A full run took 38 minutes. Developers pushed around 120 times a day.

One afternoon a developer pushed a fix for a quiz scoring bug at 3:05 PM. At 3:43 PM the pipeline went red. The reason was an unused variable, the kind of error the linter finds in four seconds. The developer fixed it, pushed again and waited another 38 minutes. Ishaan pulled the numbers that week: about a third of all failures were lint or unit test errors, and each one was discovered after more than half an hour of paid runner time. The monthly runner bill was close to ₹1.6 lakh, and a big slice of it was spent building images that were already doomed.

![Map of this topic. In the centre is Fail Fast. Around it are six parts: order by cost, cheap checks first. GitHub Actions with needs, timeouts and cancel. GitLab CI with stages, needs and interruptible. Inside scripts, using pipefail, bail and minus x. When not to fail fast, for reports, matrices and flaky tests. And interview questions, what they really ask.](../images/ci-cd-fail-fast/1796023260106-624362047.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Fail Fast Means for a Pipeline

> 💡 **In one line**
> 
> Fail fast means designing a pipeline so the cheapest checks that catch the most common mistakes run first, and the moment something fails, everything that depends on it stops, so developers hear about the problem in minutes instead of half an hour.

It has three parts. **Order:** run quick, likely to fail checks before slow, expensive ones. **Stop:** when a step fails, do not start the stages that depend on it. **Bound:** give every job a timeout, so a hung test cannot eat an hour of runner time.

This is about pipeline structure. Test runners also have their own fail fast flags, which we use inside jobs, but the bigger win almost always comes from putting stages in the right order.

---

## 2. Order Stages by Cost and Failure Rate

Ask two questions about each stage: how long does it take, and how often does it catch a real problem? Cheap stages that fail often belong at the front.

| Stage | Typical time | What it catches | Where it goes |
|---|---|---|---|
| Format, lint, secret scan | Under 1 min | Typos, unused code, leaked keys | First |
| Type check and compile | 1 to 2 min | Wrong types, broken imports | First |
| Unit tests | 2 to 5 min | Logic bugs in single functions | Second |
| Build and image scan | 5 to 10 min | Dockerfile and dependency problems | Third |
| Integration and e2e tests | 15 to 30 min | Services not working together | Last, in parallel |

![Fail fast pipeline order in two rows. First row: lint and types, about 1 to 2 minutes, highlighted in yellow, then unit tests, about 3 to 5 minutes, then build image, about 8 minutes. Second row: integration and e2e tests, about 15 to 25 minutes, then deploy to staging, which happens only if all passed.](../images/ci-cd-fail-fast/1796023261179-456846919.png)

*Each stage is more expensive than the one before it, so a failure stops the pipeline as early as possible.*

The order matters because of probability. If a third of runs fail at lint, moving lint from minute 37 to minute 1 saves about 36 minutes on every one of those runs.

---

## 3. Fail Fast in GitHub Actions

GitHub Actions runs jobs in parallel unless you link them with `needs`. A job whose dependency failed is skipped. Here is Ishaan's new workflow for a TypeScript app.

```yaml
name: ci

on:
  pull_request:
  push:
    branches:
      - main

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  lint:
    runs-on: ubuntu-latest
    timeout-minutes: 5
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint
      - run: npx tsc --noEmit

  unit:
    needs: lint
    runs-on: ubuntu-latest
    timeout-minutes: 10
    strategy:
      fail-fast: true
      matrix:
        node: [22, 24]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node }}
          cache: npm
      - run: npm ci
      - run: npm test -- --bail

  build:
    needs: unit
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - run: docker build -t learn-app:${{ github.sha }} .

  e2e:
    needs: build
    runs-on: ubuntu-latest
    timeout-minutes: 25
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npx playwright install --with-deps
      - run: npx playwright test --max-failures=5
```

*.github/workflows/ci.yml*

- **needs:** `unit` waits for `lint`, `build` waits for `unit`. If lint fails, the other three jobs show as skipped and use no runner minutes.
- **timeout-minutes:** the default is 360 minutes. A five minute cap on lint means a stuck job dies quickly instead of burning six hours.
- **concurrency with cancel-in-progress:** a new push to the same branch cancels the older run, because nobody needs results for a commit that has already been replaced.
- **strategy.fail-fast:** on by default. If the Node 22 leg fails, GitHub cancels the Node 24 leg that is still running.
- **--bail and --max-failures:** Jest stops after the first failing test suite, and Playwright stops after five failed tests.

When lint fails, the job log on GitHub ends like this. The file path and rule come from ESLint with the TypeScript plugin.

```plaintext
/home/runner/work/learn-app/learn-app/src/quiz/score.ts
  42:7  error  'total' is assigned a value but never used  @typescript-eslint/no-unused-vars

✖ 1 problem (1 error, 0 warnings)

Error: Process completed with exit code 1.
```

---

## 4. Fail Fast in GitLab CI

GitLab runs stages in order, and a later stage does not start if an earlier one failed. Adding `needs` turns the pipeline into a graph, so each job starts as soon as its own dependencies pass.

```yaml
stages:
  - check
  - test
  - build
  - e2e

default:
  interruptible: true

lint:
  stage: check
  image: node:22
  timeout: 5 minutes
  script:
    - npm ci
    - npm run lint

unit:
  stage: test
  image: node:22
  needs: [lint]
  timeout: 10 minutes
  script:
    - npm ci
    - npm test -- --bail

build:
  stage: build
  image: docker:27
  services:
    - docker:27-dind
  variables:
    DOCKER_TLS_CERTDIR: "/certs"
  needs: [unit]
  script:
    - docker build -t "$CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA" .

e2e:
  stage: e2e
  image: mcr.microsoft.com/playwright:v1.49.0-noble
  needs: [build]
  timeout: 25 minutes
  script:
    - npm ci
    - npx playwright test --max-failures=5
```

*.gitlab-ci.yml*

`interruptible: true` lets GitLab cancel a running pipeline when a newer commit arrives on the same branch. It works together with the project setting *Auto-cancel redundant pipelines* under Settings, CI/CD, General pipelines.

---

## 5. Fail Fast Inside Scripts and Test Runners

A pipeline step is often a shell script. By default bash keeps going after a command fails, which can turn a real failure into a green job. Three options fix that.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "==> lint"
ruff check .

echo "==> type check"
mypy src

echo "==> unit tests"
pytest -x
```

*`-e` exits on the first failing command, `-u` fails on unset variables, and `pipefail` makes a pipeline fail if any part of it fails.*

On a Python project with one broken test, the last lines of the output look like this. Your test names and counts will differ.

```plaintext
==> lint
All checks passed!
==> type check
Success: no issues found in 24 source files
==> unit tests
FAILED tests/test_score.py::test_negative_marks - AssertionError: assert -1 == 0
!!!!!!!!!!!!!!!!!!!!!!!!!! stopping after 1 failures !!!!!!!!!!!!!!!!!!!!!!!!!!!
========================= 1 failed, 37 passed in 4.21s =========================
```

| Tool | Fail fast flag | Effect |
|---|---|---|
| pytest | -x or --maxfail=3 | Stop after the first failure, or after three |
| Jest | --bail | Stop after the first failing test suite |
| Go | go test -failfast | Do not start new tests after a failure |
| Playwright | --max-failures=5 or -x | Stop the run after five failures, or one |
| bash | set -euo pipefail | Exit on any failed command or unset variable |

> **Note**
> 
> Without `pipefail`, `pytest | tee report.txt` returns the exit code of `tee`, which is 0. The tests fail, the job passes, and broken code moves forward.

---

## 6. Shift Even Earlier, and What Happens on Failure

The fastest failure of all happens on the developer's laptop. A `pre-commit` hook runs the cheap checks before a commit is even created.

```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v5.0.0
    hooks:
      - id: check-yaml
      - id: check-merge-conflict
      - id: detect-private-key
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.8.4
    hooks:
      - id: ruff
      - id: ruff-format
```

*.pre-commit-config.yaml. Install once with `pip install pre-commit` and `pre-commit install`.*

Keep the same checks in CI anyway, because hooks can be skipped with `git commit --no-verify`. The hook is for speed, CI is for enforcement.

![What happens when a check fails. A check fails because its exit code is not zero, highlighted in yellow. Two things follow: later jobs are skipped because their needs are not met, and old runs are cancelled because they share the same concurrency group. Both lead to the final outcome: the developer is told within about 3 minutes.](../images/ci-cd-fail-fast/1796023262103-137402270.png)

*A failure stops dependent work, cancels stale runs and reaches the developer quickly.*

---

## 7. When Not to Fail Fast

Stopping early is not always right. Sometimes the full picture is worth the extra minutes.

- **Lint and type errors:** let the linter report every error in one go. Fail fast between stages, not inside a linter, or developers fix one error per push.
- **Compatibility matrices:** when testing a library on Node 22 and 24, set `fail-fast: false` so you learn every version that breaks, not just the first.
- **Nightly full runs:** a scheduled run should go through the whole suite and produce a complete report.
- **Flaky tests:** fail fast plus flaky tests means random red pipelines. Quarantine or fix the flaky test instead of retrying the whole run.

> 💡 **The balance**
> 
> Fail fast across stages so expensive work never starts on broken code. Report fully within a stage so one run tells the developer everything that stage can find.

---

## 8. Ishaan's Pipeline, Rebuilt

1. **Measure:** Ishaan exported a month of runs and listed which stage failed and how long it had taken to get there.
2. **Reorder:** lint, type check and secret scan moved to a two minute first job.
3. **Link:** unit tests got `needs: lint`, the image build got `needs: unit`, and e2e ran last.
4. **Bound:** every job got a `timeout-minutes` value about twice its normal duration.
5. **Cancel stale work:** a concurrency group cancelled older runs on the same pull request.
6. **Move left:** the team added pre-commit hooks so most lint errors never reached CI.

A month later the median time to a red result was 3 minutes instead of 38. The full green run took 31 minutes because integration and e2e tests no longer waited behind lint. Runner minutes dropped by about 40%, and the quiz team stopped joking that a one line fix needed a chai break.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: fail fast saves time on failing runs and does not make passing runs slower.
- Reality: cheap checks still need to run in CI, because local hooks can be skipped.
- Reality: within one stage, reporting every error at once is often better.
- Reality: timeouts are part of fail fast, because a hung job is a failure that has not been noticed yet.

**❌ Cons**

- Myth: ordering stages makes every pipeline run slower.
- Myth: if developers run the linter locally, CI does not need it.
- Myth: fail fast means stopping at the very first error everywhere.
- Myth: the default timeout is fine because jobs usually finish.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Lint after the image build | Typos are found after 30 minutes | Run lint and type checks first |
| Jobs with no needs | Everything starts in parallel and burns minutes on broken code | Link expensive jobs to cheap ones with needs |
| No pipefail in scripts | Piped failures look like success | Start scripts with set -euo pipefail |
| Leaving the 360 minute default | A hung test eats hours of runner time | Set a timeout per job |
| Cancelling deploy jobs on new pushes | A half finished deploy is cut off | Use cancel-in-progress only for test runs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does fail fast mean in CI/CD? | Cheap, likely to fail checks first, dependent stages stop on failure, timeouts |
| How do you implement it in GitHub Actions? | needs, timeout-minutes, concurrency cancel-in-progress, matrix fail-fast |
| Why use set -o pipefail? | Otherwise a failing command inside a pipe can return success |
| When would you turn fail fast off? | Compatibility matrices, nightly full runs, full lint reports |
| How would you speed up a 40 minute pipeline? | Measure where runs fail, reorder, parallelise slow tests, cache, cancel stale runs |

#### A weak answer and a strong one

> Fail fast means the pipeline stops when there is an error.

> Fail fast means ordering the pipeline by cost and failure rate. Lint and type checks run first in about two minutes, unit tests depend on them with needs, and slow e2e tests run last. Every job has a timeout, stale runs are cancelled by a concurrency group, and scripts use set -euo pipefail. On my last team this cut the median time to a red result from 38 minutes to 3.

The strong answer names the mechanism, the tools and a measured result.

---

## 11. Try This Today

On any free public GitHub repository, give yourself 30 minutes.

- **Measure:** open the Actions tab and note how long a failing run takes before it turns red.
- **Reorder:** split your workflow into lint, unit and build jobs linked with `needs`, and add `timeout-minutes` to each.
- **Break it on purpose:** push a commit with an unused variable and confirm unit and build show as skipped.
- **Cancel stale runs:** add the concurrency block, push twice quickly and watch the first run get cancelled.

---

## 12. Key Takeaways

- Order stages by cost and failure rate: lint and types first, e2e last.
- Use needs so expensive jobs never start on broken code.
- Give every job a timeout and cancel stale runs with a concurrency group.
- Start every pipeline script with set -euo pipefail.
- Fail fast between stages, but let one stage report all its errors.
- Next up is **Idempotent Deployments**, which makes sure a deploy step can be run again safely after a failure or a timeout.
