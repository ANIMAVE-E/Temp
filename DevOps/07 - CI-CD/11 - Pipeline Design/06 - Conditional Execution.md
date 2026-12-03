# Conditional Execution

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-conditional-execution

Yash looked after CI at a B2B HR software company in Pune with about 42 developers. All the code lived in one GitHub repository: the React app, the Node API and a `docs/` folder for the help centre. There was one GitHub Actions workflow, and it did the same thing on every push to every branch: install, unit tests, a 14 minute browser test suite, build, and deploy to staging. A full run took 26 minutes.

Two things went wrong in the same week. On Tuesday a support writer fixed a typo in a help article and waited 26 minutes for browser tests that had nothing to do with a Markdown file. Yash counted later: about 30% of all pull requests touched only docs. On Thursday at 4:40 PM an intern pushed a half finished feature branch, the workflow deployed it to staging, and the QA team lost three hours of release testing because the build under test had silently changed. The monthly Actions bill was around ₹92,000. Nothing in the pipeline was broken. It simply had no idea when *not* to run something.

![Map of this topic. In the centre is Conditional Execution. Around it are six parts: three levels, trigger, job and step. GitHub Actions if, with contexts and expressions. Status functions, failure, always and cancelled. Path based runs, to skip work for docs. GitLab and Jenkins, with rules and when blocks. And interview questions, what they really ask.](../images/ci-cd-conditional-execution/1796024584446-2371228.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Conditional Execution Means

> 💡 **In one line**
> 
> Conditional execution means attaching a rule to a pipeline, job or step so it runs only when the branch, event, changed files or earlier results say it should, and is skipped cleanly otherwise.

Every CI system has this idea under a different name. GitHub Actions uses `if:` expressions. GitLab CI uses `rules:`. Jenkins Declarative Pipeline uses `when { }` blocks and `post { }` conditions. The questions they answer are the same: which branch is this, what triggered it, which files changed, and did the earlier work pass?

Good conditions save two things. They save money, because runners are not burning minutes on work that cannot matter. More importantly, they protect environments, because a deploy job that only runs on `main` cannot be triggered by a random feature branch.

---

## 2. The Three Levels Where a Condition Can Live

Before writing any expression, decide where the check belongs. A condition placed too low wastes a runner. A condition placed too high hides jobs you wanted to see.

| Level | GitHub Actions | GitLab CI | Jenkins | When skipped |
|---|---|---|---|---|
| Whole pipeline | `on.push.branches`, `paths` | `workflow:rules` | Trigger and branch settings | No run is created at all |
| Job or stage | `jobs.<id>.if` | Job `rules:` | Stage `when { }` | Job shows as skipped, no runner used |
| Single step | `steps[*].if` | Shell `if` inside `script` | `post { }` or script logic | Runner is already booted, step is skipped |

A simple rule of thumb: decide as early as you can. If a job is not needed, skip it at job level so no virtual machine starts. Use step conditions for small things inside a job that has to run anyway, like sending an alert or uploading a report.

![How GitHub Actions decides what runs, top to bottom. An event arrives, a push or pull request. Workflow filters on branches and paths are checked, highlighted in yellow. If there is no match, there is no run at all and nothing is queued, shown in grey. If it matches, each job's if is checked using needs results and contexts. A false result means the job is skipped and its dependents skip too. A true result moves on to step if checks, each step on its own. The final outcome in black: only needed work runs, so a docs pull request is done in 2 minutes.](../images/ci-cd-conditional-execution/1796024585511-208809524.png)

*Conditions are checked from the outside in: workflow, then job, then step.*

---

## 3. Writing if Conditions in GitHub Actions

Here is the workflow Yash ended up with. Read it slowly, because almost every line that starts with `if:` is doing real work.

```yaml
name: ci

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read
  pull-requests: read

jobs:
  changes:
    runs-on: ubuntu-latest
    outputs:
      app: ${{ steps.filter.outputs.app }}
    steps:
      - uses: actions/checkout@v4
      - uses: dorny/paths-filter@v3
        id: filter
        with:
          filters: |
            app:
              - 'src/**'
              - 'package.json'
              - 'package-lock.json'

  test:
    needs: changes
    if: needs.changes.outputs.app == 'true'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: npm ci
      - run: npm test
      - name: Upload test report
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: junit
          path: reports/

  e2e:
    needs: [changes, test]
    if: github.event_name == 'pull_request' && !contains(github.event.pull_request.labels.*.name, 'skip-e2e')
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: npm ci
      - run: npm run e2e

  deploy-staging:
    needs: test
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh staging
      - name: Tell Slack about the failure
        if: failure()
        env:
          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
          SHA: ${{ github.sha }}
        run: |
          curl -sS -X POST -H 'Content-Type: application/json' \
            -d "{\"text\":\"Staging deploy failed for ${SHA}\"}" "$SLACK_WEBHOOK_URL"
```

*`.github/workflows/ci.yml`. It passes `actionlint` and `yamllint`.*

- **Workflow filter:** `push` only fires for `main`. Feature branches get CI through `pull_request` instead, so each change is tested once, not twice.
- **changes job:** the `dorny/paths-filter` action compares changed files with the patterns and sets the output `app` to `'true'` or `'false'`. Outputs are always strings, so compare with `'true'`, not `true`.
- **test job:** `needs.changes.outputs.app == 'true'` skips the whole job, with no runner, when only docs changed.
- **e2e job:** runs only for pull requests, and a reviewer can add the label `skip-e2e` for a pure copy change. It also needs `test`, so if `test` was skipped, `e2e` is skipped too.
- **deploy-staging job:** the line that would have saved QA on Thursday. It runs only for a push to `refs/heads/main`.

The `${{ }}` wrapper is optional inside `if:`, with one exception. If the expression starts with `!`, YAML treats `!` as a tag, so you must write `if: ${{ !cancelled() }}`.

> **Note**
> 
> You cannot reference `secrets` directly in an `if:`. Map the secret into a job level `env` variable and test the variable instead, for example `if: env.SLACK_WEBHOOK_URL != ''`.

---

## 4. Status Check Functions and the Hidden success()

Every job and step condition in GitHub Actions has an invisible `success() &&` in front of it unless you use a status function yourself. That one fact explains most "why did my job skip?" questions.

| Function | Is true when | Typical use |
|---|---|---|
| `success()` | Nothing before it failed or was cancelled | The default for every step and job |
| `failure()` | An earlier step, or any needed job, failed | Alerts, collecting debug logs |
| `always()` | Always, even after a cancel | Very small cleanup that must happen |
| `cancelled()` | The run was cancelled | Releasing a lock or a test database |
| `!cancelled()` | The run was not cancelled, pass or fail | Uploading reports, summary jobs |

![What happens after a test step fails. The failing test step, exit code 1, is highlighted in yellow. Three branches come out of it: plain steps with the hidden success() are skipped. A step with if failure() runs and sends the Slack alert. A step with if always() runs and uploads the report. All three lead to the final outcome in black: the job is marked failed, but the alert and report are still sent.](../images/ci-cd-conditional-execution/1796024586715-257276469.png)

*One failure, three different reactions, all decided by the status function.*

A summary job that should report on results, pass or fail, but not after someone pressed Cancel, looks like this:

```yaml
  report:
    needs: test
    if: ${{ !cancelled() }}
    runs-on: ubuntu-latest
    steps:
      - name: Show results
        env:
          TEST_RESULT: ${{ needs.test.result }}
        run: echo "test finished with ${TEST_RESULT}"
```

*`needs.test.result` is one of `success`, `failure`, `cancelled` or `skipped`.*

> 💡 **Why not always()?**
> 
> always() returns true even after a cancel, so a step that hangs can keep a cancelled run alive until it times out. GitHub's own docs recommend !cancelled() for anything that should run whether earlier work passed or failed. Never put always() on a deploy job: a failed test would no longer stop the deploy.

---

## 5. Running Jobs Only When Certain Files Change

Path conditions are where Yash got the biggest saving. There are two ways to do it in GitHub Actions, and they behave very differently.

- **Workflow level paths:** `on.pull_request.paths: ['src/**']`. If no file matches, the workflow does not run at all. Simple, but a required status check from that workflow then stays "Expected" forever and blocks the merge.
- **Job level outputs:** a small `changes` job decides, and other jobs use `if:`. Skipped jobs report as successful to branch protection, so required checks still pass.

If you prefer no third party action, a ten line script does the same job:

```bash
#!/usr/bin/env bash
set -euo pipefail

base="${1:-origin/main}"

if git diff --name-only "${base}...HEAD" | grep -qvE '^docs/|\.md$'; then
  echo "app=true" >> "$GITHUB_OUTPUT"
else
  echo "app=false" >> "$GITHUB_OUTPUT"
fi
```

*`scripts/detect-changes.sh`. Checks out with `fetch-depth: 0` so the base branch exists. Passes `shellcheck`.*

Run locally with `GITHUB_OUTPUT=/dev/stdout bash scripts/detect-changes.sh origin/main` on a branch that only touched `docs/faq.md` and `README.md`:

```plaintext
app=false
```

After the change, the checks list on a docs only pull request looks roughly like this in the GitHub UI:

```plaintext
ci / changes (pull_request)          Successful in 7s
ci / test (pull_request)             Skipped
ci / e2e (pull_request)              Skipped
```

---

## 6. Conditions in GitLab CI and Jenkins

#### GitLab CI rules

GitLab evaluates a job's `rules:` list from top to bottom and stops at the **first match**. If nothing matches, the job is not added to the pipeline. The older `only` and `except` keywords still work, but GitLab no longer develops them, so use `rules` in new code.

```yaml
stages: [test, deploy, notify]

unit-tests:
  stage: test
  image: node:22
  script:
    - npm ci
    - npm test
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
      changes:
        - src/**/*
        - package.json
        - package-lock.json
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

deploy-staging:
  stage: deploy
  image: alpine:3.20
  script:
    - ./scripts/deploy.sh staging
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

deploy-production:
  stage: deploy
  image: alpine:3.20
  script:
    - ./scripts/deploy.sh production
  rules:
    - if: $CI_COMMIT_TAG =~ /^v\d+\.\d+\.\d+$/
      when: manual

notify-failure:
  stage: notify
  image: curlimages/curl:8.10.1
  script:
    - 'curl -sS -X POST -H "Content-Type: application/json" -d "{\"text\":\"Pipeline failed on $CI_COMMIT_REF_NAME\"}" "$SLACK_WEBHOOK_URL"'
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: on_failure
```

*`.gitlab-ci.yml`. Validated with `yamllint`; check it in your project with the pipeline editor's Validate tab.*

- **unit-tests:** on merge requests, runs only if source or package files changed. On the default branch, it always runs.
- **deploy-production:** appears only for tags like `v2.4.1`, and even then waits for someone to press play because of `when: manual`.
- **notify-failure:** `when: on_failure` means it runs only if an earlier stage failed.

#### Jenkins when blocks

```groovy
pipeline {
  agent none
  stages {
    stage('Test') {
      agent { label 'linux' }
      steps {
        sh 'npm ci && npm test'
      }
    }
    stage('Deploy staging') {
      agent { label 'deploy' }
      when {
        beforeAgent true
        branch 'main'
      }
      steps {
        sh './scripts/deploy.sh staging'
      }
    }
    stage('Docs link check') {
      agent { label 'linux' }
      when {
        changeset 'docs/**'
      }
      steps {
        sh 'npx markdown-link-check docs/*.md'
      }
    }
  }
}
```

*A Declarative `Jenkinsfile`. `branch` works in Multibranch Pipeline jobs, where Jenkins knows the branch name.*

`beforeAgent true` makes Jenkins check the condition before allocating the deploy agent, so a feature branch never even reserves that machine. Jenkins also has `post { failure { } always { } }` blocks, which work like GitHub's status functions.

---

## 7. Yash's Pipeline, Fixed Properly

Here is the order Yash rolled the changes out, one small pull request at a time, over a single sprint.

1. **Stop double runs:** limit `push` to `main` and let `pull_request` cover branches.
2. **Lock the deploy:** add `if: github.event_name == 'push' && github.ref == 'refs/heads/main'` to the staging job and protect the `staging` environment.
3. **Add the changes job:** skip `test` and `e2e` when only docs changed.
4. **Fix reporting:** use `if: always()` on the report upload step and `!cancelled()` on the summary job.
5. **Alert only on trouble:** a `failure()` step posts to Slack for staging deploys.
6. **Check branch protection:** confirm required checks pass when jobs are skipped.

A month later the numbers were clear. Docs pull requests finished in about 2 minutes instead of 26. Staging changed only when `main` changed, so QA never lost a test cycle again. The Actions bill fell from about ₹92,000 to about ₹55,000, and nobody had to remove a single test.

---

## 8. Common Myths

**✅ Pros**

- Reality: skipping jobs that cannot be affected by a change is safe when the path rules are correct and reviewed.
- Reality: a job skipped by if counts as passed for required checks, so conditions and branch protection work together.
- Reality: conditions on deploy jobs are a security control, not just a speed trick.
- Reality: always() and !cancelled() differ, and the difference matters when people cancel runs.

**❌ Cons**

- Myth: skipping tests for some changes always means lower quality.
- Myth: any skipped job will block the pull request from merging.
- Myth: deploy jobs are safe as long as only senior engineers push code.
- Myth: always() is just a friendlier way to write !cancelled().

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Comparing an output with `true` | Outputs are strings, so the check never matches | Compare with `'true'` in quotes |
| Writing `if: !cancelled()` | YAML reads ! as a tag and the file fails | Wrap it: `${{ !cancelled() }}` |
| `always()` on a deploy job | Broken code deploys after failed tests | Keep the default success, or use explicit results |
| Workflow `paths` on a required check | Docs PRs wait forever on a check that never runs | Use a changes job and job level if |
| Testing `secrets.X` in if | The expression is rejected | Map it to env and test the env value |
| Path rules that miss shared files | A lockfile change skips tests that should run | Include lockfiles, CI config and shared libraries |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you deploy only from main? | A job condition on event and ref, plus a protected environment |
| Why was my job skipped after an earlier job was skipped? | Hidden success() in every if, needs results, how to override with !cancelled() |
| Difference between always() and !cancelled()? | always() runs even after cancel; !cancelled() respects it |
| How do you skip tests for docs changes safely? | Changes job or rules:changes, include shared files, required checks behaviour |
| How do GitLab rules decide? | Top to bottom, first match wins, no match means job not added |

#### A weak answer and a strong one

> I would put an if condition on the deploy job so it only runs on main.

> I would condition the deploy job on `github.event_name == 'push'` and `github.ref == 'refs/heads/main'`, and also protect the staging environment, because a condition alone can be edited in a pull request. For speed I use a changes job so docs only pull requests skip the test jobs at job level, and skipped jobs still count as passed for required checks. At my last company that cut docs pull requests from 26 minutes to 2.

The strong answer covers both the condition and the protection behind it, knows how skipped jobs interact with branch protection, and ends with a real result.

---

## 11. Try This Today

This takes about 30 minutes on a free public GitHub repository, where Actions minutes on standard runners are free.

- **Create:** a repository with a `src/` folder, a `docs/` folder and the workflow from section 3, with `npm test` replaced by `echo testing`.
- **Open two pull requests:** one that edits only `docs/` and one that edits `src/`. Compare which jobs ran and which were skipped.
- **Break it:** add `exit 1` to the test step and watch the `always()` upload still run while plain steps skip.
- **Check locally:** run `actionlint` on your workflow before every push.

---

## 12. Key Takeaways

- Conditional execution runs a workflow, job or step only when branch, event, files or earlier results say so.
- Decide as early as possible: workflow filters, then job conditions, then step conditions.
- In GitHub Actions every if hides a success() unless you use failure(), always(), cancelled() or !cancelled().
- GitLab rules match top to bottom and the first match wins; Jenkins uses when blocks and post conditions.
- A deploy condition plus a protected environment is what keeps feature branches out of staging and production.
- Next up is **Pipeline Dependencies**, which shows how jobs wait for each other with needs, pass outputs and artifacts, and turn a slow line of stages into a fast graph.
