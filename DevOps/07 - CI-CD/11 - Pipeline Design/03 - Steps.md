# Steps

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-steps

Aarav joined a payroll software company in Chennai as its second DevOps engineer. The CI workflow for the payroll engine had been moved from Jenkins a year earlier by pasting the old shell script into GitHub Actions. The result was one step called `Build and test` with a 140 line `run:` block. It installed packages, created a test database on a shared PostgreSQL server, ran 600 tests, built a container and finally dropped the test database.

When anything failed, the log showed 18 minutes of mixed output ending in *Process completed with exit code 1*. Developers spent around 25 minutes per failure scrolling to find out what broke. Worse, the database cleanup sat at the bottom of the block, so every failed run left its test database behind. On the last working day of the month, payroll release day, 46 orphaned databases filled the 100 GB shared test server, and every pipeline in the company failed at the database step for three hours. Aarav's first real task was to take that one giant step apart.

![Map of this topic. At the top is Steps. Below it are six parts: the idea, the smallest unit in a job. Run and uses, commands or actions. Order and workspace, one runner and one folder. Passing data, GITHUB_ENV and outputs. Failure control, if, always and timeouts. And interview questions, what they really ask.](../images/ci-cd-steps/1796034347465-790309237.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Step Is

> 💡 **In one line**
> 
> A step is a single named action inside a job, either a shell command with `run` or a reusable action with `uses`, and the steps of a job run one after another on the same runner in the same workspace, so each one can be logged, timed, skipped or retried on its own.

The previous topics zoomed from stages down to jobs. Steps are the last level. A job gets a runner; steps are what happen on that runner, in order. Every command you have written in this course so far has lived inside a step.

Why does this matter? Because the step is the unit the CI system reports on. Each step gets its own collapsible log section, its own duration, its own pass or fail mark and its own condition. One giant step throws all of that away, which is exactly what hurt Aarav's team.

---

## 2. How Steps Run Inside a Job

![Steps of one job in two rows. At the top in black is the job test, with one runner and one workspace. First row from left to right: check out code using the checkout action, install with npm ci, create test DB with id db. Second row: run unit tests, which fails here, highlighted in yellow. Upload report, which runs unless the run was cancelled. Drop test DB with if always, shown in black.](../images/ci-cd-steps/1796034353343-44796323.png)

*Steps run in order on one runner. After a failure, only steps with a status condition still run.*

- **Order:** steps run top to bottom, one at a time. Running things in parallel happens at the job level, not the step level.
- **Shared workspace:** all steps see the same checked out folder, so `node_modules` from the install step is there for the test step.
- **New shell each time:** every `run` step starts a fresh shell process. Shell variables and `cd` do not carry over.
- **Stop on failure:** a step that exits non zero marks the job failed, and later steps are skipped unless their `if` says otherwise.
- **Strict shell by default:** on Linux runners GitHub runs `run` scripts with `bash --noprofile --norc -eo pipefail`, so any failing command, even inside a pipe, fails the step.

---

## 3. The Keys a Step Can Have

| Key | What it does | Example |
|---|---|---|
| `name` | Title shown in the log | `Run unit tests` |
| `run` | Shell commands to execute | `npm ci` |
| `uses` | A reusable action, pinned to a version | `actions/setup-node@v4` |
| `with` | Inputs for that action | `node-version: 22` |
| `id` | Name used to read the step's outputs | `db` |
| `env` | Variables for this step only | `DB_NAME: ...` |
| `if` | Condition to run the step | `always()` |
| `timeout-minutes` | Kill the step if it runs too long | `15` |
| `continue-on-error` | Let the job pass even if this step fails | `true` for an optional lint |
| `working-directory`, `shell` | Where and with which shell `run` executes | `services/api`, `bash` |

A step uses either `run` or `uses`, never both. Jenkins calls the same idea a step inside `steps { }`, such as `sh 'npm test'`. Azure Pipelines calls them steps too, with `script` and `task` playing the roles of run and uses.

---

## 4. Aarav's Job, Split Into Steps

Here is the new `.github/workflows/test.yml`. The same work, now in seven named steps.

```yaml
name: test

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  test:
    runs-on: ubuntu-24.04
    timeout-minutes: 30
    env:
      PGHOST: ${{ vars.TEST_PGHOST }}
      PGUSER: ci
      PGPASSWORD: ${{ secrets.TEST_PGPASSWORD }}
    steps:
      - name: Check out code
        uses: actions/checkout@v4

      - name: Set up Node 22
        uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm

      - name: Install dependencies
        run: npm ci

      - name: Create test database
        id: db
        run: |
          name="ci_${GITHUB_RUN_ID}_${GITHUB_RUN_ATTEMPT}"
          createdb "$name"
          echo "name=$name" >> "$GITHUB_OUTPUT"

      - name: Run unit tests
        timeout-minutes: 15
        env:
          DB_NAME: ${{ steps.db.outputs.name }}
        run: npm test -- --ci --reporters=default --reporters=jest-junit

      - name: Upload test report
        if: ${{ !cancelled() }}
        uses: actions/upload-artifact@v4
        with:
          name: junit-report
          path: junit.xml

      - name: Drop test database
        if: always() && steps.db.outputs.name != ''
        env:
          DB_NAME: ${{ steps.db.outputs.name }}
        run: dropdb --if-exists "$DB_NAME"
```

*Each step does one thing. The database name flows from step to step through an output, and cleanup runs no matter how the tests end.*

- **Two `uses` steps:** checkout and setup-node are actions maintained by GitHub. `with` passes their inputs, and `cache: npm` reuses downloaded packages between runs.
- **`id: db`:** gives the step a name, so later steps can read `steps.db.outputs.name`.
- **Unique database name:** `GITHUB_RUN_ID` plus `GITHUB_RUN_ATTEMPT` means a rerun never collides with the first attempt.
- **Step timeout:** a hung test is killed after 15 minutes instead of holding a runner for the job's whole limit.
- **Cleanup guard:** `always()` runs the step even after a failure, and the output check skips it if the database was never created.

---

## 5. Passing Data Between Steps

Because each `run` step is a new shell, `export` does not reach the next step. This small workflow proves it.

```yaml
name: env-demo
on: workflow_dispatch
jobs:
  demo:
    runs-on: ubuntu-24.04
    steps:
      - name: Try export
        run: export APP_VERSION=1.8.0

      - name: Read it back
        run: echo "after export, version is '${APP_VERSION:-}'"

      - name: Use GITHUB_ENV
        run: echo "APP_VERSION=1.8.0" >> "$GITHUB_ENV"

      - name: Read it again
        run: echo "after GITHUB_ENV, version is '$APP_VERSION'"
```

*Four steps, two ways of setting a variable.*

The logs of the second and fourth steps on a GitHub hosted Ubuntu runner show this.

```plaintext
after export, version is ''
after GITHUB_ENV, version is '1.8.0'
```

![How a value travels from one step to later steps, top to bottom. The step create test DB writes a line to GITHUB_OUTPUT. The runner reads that file after the step exits, highlighted in yellow. A dotted side branch shows that export DB_NAME, in grey, dies with that shell. From the runner the value becomes steps.db.outputs.name, for example ci_9876543210_1. Finally later steps, in black, get it through env.](../images/ci-cd-steps/1796034365903-246988176.png)

*The runner, not the shell, carries values from one step to the next.*

| You want | Write to | Read it as |
|---|---|---|
| An env variable for all later steps | `echo "KEY=value" >> "$GITHUB_ENV"` | `$KEY` |
| A named value from one step | `echo "key=value" >> "$GITHUB_OUTPUT"` | `steps.ID.outputs.key` |
| A tool on the PATH | `echo "$HOME/bin" >> "$GITHUB_PATH"` | The command by name |
| A file | Any path in the workspace | The same path in a later step |

> **Note**
> 
> Old tutorials use `::set-output` and `::set-env`. Both were deprecated years ago; use the files above.

---

## 6. Controlling What Runs After a Failure

By default a step only runs if everything before it succeeded. The status functions in `if` change that.

| Condition | Runs when | Typical use |
|---|---|---|
| `success()` (default) | All previous steps passed | Build, deploy |
| `failure()` | A previous step failed | Post a failure message, dump logs |
| `always()` | Always, even if cancelled | Release locks, drop temporary resources |
| `!cancelled()` | Passed or failed, but not cancelled | Upload test reports |

When the unit tests fail, `gh run view --log-failed` prints only the failing step's lines, each prefixed with the job and step name. Here is a trimmed example from the new workflow; your timestamps will differ.

```bash
gh run view 9876543210 --log-failed
```

*Show only the log of the steps that failed in run 9876543210.*

```plaintext
test	Run unit tests	2026-11-30T06:14:22.4817Z  FAIL  src/payslip/tax.test.ts
test	Run unit tests	2026-11-30T06:14:22.4821Z    ● new regime › applies the 75000 standard deduction
test	Run unit tests	2026-11-30T06:14:22.5109Z Tests:       1 failed, 611 passed, 612 total
test	Run unit tests	2026-11-30T06:14:22.6034Z ##[error]Process completed with exit code 1.
```

> 💡 **Why named steps save time**
> 
> With one giant step, a failure points at 140 lines. With named steps, the run page already says *Run unit tests* failed in 3 minutes 12 seconds, and the cleanup step next to it shows a green tick. The question "what broke" is answered before anyone opens a log.

---

## 7. Steps in GitLab CI

GitLab has no separate step objects in a job. Instead a job has three script sections that behave like fixed steps.

```yaml
unit_tests:
  stage: test
  image: node:22-bookworm
  before_script:
    - apt-get update && apt-get install -y --no-install-recommends postgresql-client
    - npm ci
    - export DB_NAME="ci_${CI_JOB_ID}"
    - createdb "$DB_NAME"
  script:
    - npm test -- --ci
  after_script:
    - dropdb --if-exists "ci_${CI_JOB_ID}"
```

*before_script and script share one shell. after_script runs in a new shell, even when the job fails.*

- **`before_script` and `script`:** run in the same shell, so the export of `DB_NAME` is visible to `script`.
- **`after_script`:** runs in a separate shell, so it rebuilds the name from `CI_JOB_ID` instead of relying on the export. It runs after failures too, which makes it GitLab's cleanup step.
- **Exit codes:** a failing command in `after_script` does not change the job result, so do not put real checks there.

---

## 8. Common Myths

**✅ Pros**

- Reality: steps share the workspace on disk but not shell variables.
- Reality: more small named steps cost nothing extra and make failures obvious.
- Reality: cleanup only runs after a failure if its condition says `always()`.
- Reality: an action tag like `@v4` can move, so pin critical third party actions to a commit SHA.

**❌ Cons**

- Myth: a variable exported in one step is available in the next.
- Myth: splitting a script into many steps makes the pipeline slower.
- Myth: the last step of a job always runs, so cleanup can go there.
- Myth: a version tag on an action means its code can never change.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One giant `run:` block | Failures point at the whole script, no per step timing | One step per logical action, each with a name |
| Cleanup as a normal last step | Skipped on failure, resources pile up like Aarav's 46 databases | Use `if: always()` or GitLab `after_script` |
| Using `export` to share values | The next step sees an empty variable | Write to `$GITHUB_ENV` or `$GITHUB_OUTPUT` |
| No step timeout | A hung test holds the runner until the job limit | Set `timeout-minutes` on slow steps |
| `continue-on-error` on real tests | Broken code shows a green pipeline | Use it only for optional checks |

---

## 10. Interview Questions on This Topic

Steps come up whenever an interviewer asks you to read or debug a workflow file.

| Question | What a strong answer includes |
|---|---|
| Job versus step? | Job gets a runner and can run in parallel; steps run in order inside it on the same runner |
| run versus uses? | Shell commands versus a reusable action with inputs through with |
| How do you pass a value between steps? | GITHUB_ENV, GITHUB_OUTPUT with an id, or a file in the workspace; export does not work |
| How do you guarantee cleanup? | `if: always()` with a guard, or after_script in GitLab |
| always() versus !cancelled()? | always() also runs when cancelled; !cancelled() skips on cancel, good for reports |

#### A weak answer and a strong one

> Steps are the commands in a job. They run one by one.

> A step is one named action in a job, either run for shell commands or uses for an action. Steps run in order on the same runner and share the workspace, but each run step is a new shell, so values move through GITHUB_ENV or step outputs. I give slow steps their own timeout and put cleanup behind if always. On my last team, splitting one 140 line step this way cut the time to find a failure from about 25 minutes to under two.

The strong answer explains the runtime behaviour, mentions the shell gotcha and closes with a measurable result.

---

## 11. Try This Today

Free on any public GitHub repository, about 20 minutes.

1. Add the `env-demo` workflow from section 5 and run it from the Actions tab. Confirm the first read is empty and the second shows `1.8.0`.
2. Add a step with `id: info` that writes `sha_short=$(git rev-parse --short HEAD)` to `$GITHUB_OUTPUT` after a checkout step, and print it from a later step through `env`.
3. Add a step that runs `exit 1`, then two more steps: one plain and one with `if: always()`.
4. Run it and check which steps were skipped, then view only the failure with `gh run view RUN_ID --log-failed`.

Aarav's version went live the week after the payroll day incident. Failed runs now point at a named step within seconds, the drop database step has run on every single attempt since, and the shared test server has stayed under 30 GB.

---

## 12. Key Takeaways

- A step is one named action in a job, either `run` for shell commands or `uses` for an action.
- Steps run in order on one runner and share the workspace, but every `run` step is a fresh shell.
- Move values with `$GITHUB_ENV`, `$GITHUB_OUTPUT` and step ids, never with `export`.
- Use `if: always()`, `!cancelled()` and `timeout-minutes` to control what runs after a failure and for how long.
- Small named steps turn a failure into an answer you can read from the run page.
- Next up is **Parallel Jobs**, which moves back up a level and shows how whole jobs can run at the same time to cut pipeline time.
