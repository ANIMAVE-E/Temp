# Pipeline Status

*CI/CD › Monitoring & Notifications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-status

Avni worked on the platform team of a payroll SaaS company in Chennai. About 1,200 client companies used it, and the busiest day of every month was the 28th, when payroll previews went out. Thirty five engineers pushed to one repository, and GitHub Actions ran the tests on every pull request and on every push to `main`.

On the 26th, a change to the provident fund calculation broke an integration test, but only in the job that ran after merge to `main`. The pull request checks had passed, the merge button was green, and nobody looked at the Actions tab. Over the next two days, 14 more pull requests were merged on top of a red `main`. On the morning of the 28th, the release job refused to deploy, and nobody knew which of the 15 commits had caused it.

It took Avni and two others six hours of bisecting to find the culprit. Payroll previews went out late that evening. In the review, the question was not "why did a test fail?" Tests fail. It was "why did nobody know for two days?" This lesson is about making pipeline status impossible to ignore.

![Map of this topic. A black header node reads Pipeline Status and points to six parts. Run states, from queued to completed. Terminal checks with gh run and gh pr checks. States per tool across GitHub Actions, GitLab and Jenkins. Required checks using one gate job. Status on commits through checks and badges. Health of main, covering metrics and interview questions.](../images/ci-cd-pipeline-status/1796023551378-175355757.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pipeline Status Means

> 💡 **In one line**
> 
> Pipeline status is the state a CI/CD run reports back about a specific commit, such as queued, running, passed or failed, and it is what humans, merge rules and deploy jobs use to decide whether that commit is safe to build on.

Status lives at three levels. A **step** passes or fails. A **job** is a group of steps on one runner. A **run** or pipeline is all the jobs for one trigger. The status that matters most is the one attached to a commit, because that is what pull requests, branch rules and release jobs read.

Status only helps if someone, or something, acts on it. A red check nobody looks at is the same as no check at all, which is exactly what happened to Avni's team.

---

## 2. The Life of a Run

![Lifecycle of a pipeline run from top to bottom. Triggered by a push, PR or schedule. Queued, waiting for a runner. In progress, with jobs running, highlighted in yellow. Completed, where a conclusion is set, also yellow. From completed, two outcomes: success with a green check, shown in black, or failure, cancelled, timed_out or skipped, shown in grey.](../images/ci-cd-pipeline-status/1796023552560-936918026.png)

*GitHub separates the status of a run from its conclusion. The conclusion only exists once the run is completed.*

On GitHub Actions, `status` says where the run is in its life, and `conclusion` says how it ended. A run that is waiting for an environment approval has the status `waiting`. A run stuck in `queued` for a long time usually means no runner with matching labels is available, which is common with self hosted runners.

---

## 3. Status Names in Each Tool

| Meaning | GitHub Actions | GitLab CI | Jenkins |
|---|---|---|---|
| Waiting to start | queued, pending | created, pending | in the build queue |
| Running | in_progress | running | building |
| Passed | success | success | SUCCESS |
| Failed | failure, timed_out | failed | FAILURE |
| Passed with problems | neutral (rare, set by apps) | passed with warnings (allow_failure) | UNSTABLE, often failing tests |
| Stopped by a person | cancelled | canceled | ABORTED |
| Waiting for a human | waiting (environment approval) | manual | paused at an input step |
| Did not run | skipped | skipped | NOT_BUILT |

The names differ, but every tool has the same three questions behind them: has it finished, did it pass, and is anything waiting on a person. Jenkins `UNSTABLE` deserves extra care. It shows yellow, not red, so teams learn to live with it, and failing tests hide there for months.

---

## 4. Checking Status From the Terminal

The browser is fine for one run. For a quick health check, the GitHub CLI is faster. The outputs below are trimmed examples from a repository like Avni's; your IDs and titles will differ.

```bash
gh run list --branch main --workflow ci.yml --limit 4
```

*The latest runs of the ci workflow on main, newest first.*

```plaintext
STATUS  TITLE                              WORKFLOW  BRANCH  EVENT  ID           ELAPSED  AGE
*       Bump pdf renderer                  ci        main    push   19846877015  2m10s    about 3 minutes ago
X       Fix ESI rounding in preview        ci        main    push   19846593320  7m18s    about 1 day ago
X       Show leave balance on payslip      ci        main    push   19846411826  7m02s    about 2 days ago
X       Add PF ceiling for new wage code   ci        main    push   19846200114  7m41s    about 2 days ago
```

An `X` is a failed run and `*` is one still in progress. Three red runs in a row on `main` is the pattern Avni's team missed.

```bash
gh pr checks 482 --required
gh run watch 19846877015 --exit-status
```

*`gh pr checks` lists the checks on a pull request. `gh run watch` follows a run live and, with `--exit-status`, exits non zero if the run fails, which makes it useful in scripts.*

```plaintext
All checks were successful
0 cancelled, 0 failing, 1 successful, 0 skipped, and 0 pending checks

   NAME               DESCRIPTION  ELAPSED  URL
✓  ci / ci-ok (pull_request)          9s       https://github.com/example-hr/payroll/actions/runs/19846901234/job/56811200007
```

#### A one screen health report

Avni wrote a small script that the on call engineer runs every morning. It uses `gh run list --json` and `jq`, so it works on any machine where `gh` is logged in.

```bash
#!/usr/bin/env bash
set -euo pipefail

repo="${1:?usage: main-health.sh owner/repo}"
runs=$(gh run list --repo "$repo" --branch main --workflow ci.yml --limit 50 \
  --json conclusion,displayTitle,url)

finished=$(jq '[.[] | select(.conclusion != "")]' <<<"$runs")
total=$(jq 'length' <<<"$finished")
passed=$(jq '[.[] | select(.conclusion == "success")] | length' <<<"$finished")
latest=$(jq -r '.[0].conclusion // "none"' <<<"$finished")

echo "Repo: $repo"
echo "Last $total finished runs on main: $passed passed"
if [ "$total" -gt 0 ]; then
  echo "Success rate: $(( passed * 100 / total ))%"
fi
echo "Latest finished run: $latest"

if [ "$latest" = "failure" ]; then
  jq -r '.[0] | "Latest failing commit: \(.displayTitle)\n\(.url)"' <<<"$finished"
  exit 1
fi
```

*main-health.sh, checked with shellcheck. Runs still in progress have an empty conclusion, so the script leaves them out.*

```plaintext
Repo: example-hr/payroll
Last 48 finished runs on main: 41 passed
Success rate: 85%
Latest finished run: failure
Latest failing commit: Fix ESI rounding in preview
https://github.com/example-hr/payroll/actions/runs/19846593320
```

---

## 5. Status on Commits and Badges

When a job finishes, GitHub Actions posts a **check run** on the commit it ran for. That is why the same green tick appears on the commit, the pull request and the branch list. Older integrations use the simpler **commit status** API, which shows up the same way. GitLab and Jenkins can report back to GitHub or GitLab through their own integrations.

A status badge puts the latest result for a branch in your README.

```plaintext
![ci](https://github.com/example-hr/payroll/actions/workflows/ci.yml/badge.svg?branch=main)
![pipeline](https://gitlab.com/example-hr/payroll/badges/main/pipeline.svg)
```

*GitHub Actions badge for the ci workflow on main, and the GitLab pipeline badge for the main branch.*

> **Note**
> 
> A badge is information, not enforcement. It tells visitors the state of main, but it never stops a merge. Use required checks for that, and the next topic's notifications to tell people.

---

## 6. Required Checks With One Gate Job

The real fix is to make a red status block the merge button. In a branch ruleset on `main`, you turn on *Require status checks to pass* and pick check names. Picking every job by name gets painful: rename a job or add a matrix and the ruleset waits forever for a check that never comes. The common pattern is one gate job that depends on everything else.

![Required check flow in two rows. Top row from left to right: a push to a PR creates a new commit SHA, the workflow runs lint, unit and integration jobs, then the gate job ci-ok reads every result, in yellow. Bottom row: a check run is posted on that commit, the ruleset decides because ci-ok is required, in yellow, and finally merge is allowed only when green, shown in black.](../images/ci-cd-pipeline-status/1796023553298-427309951.png)

*Only ci-ok is listed in the ruleset, so jobs can change without touching repository settings.*

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

jobs:
  lint:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          persist-credentials: false
      - run: make lint

  unit:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          persist-credentials: false
      - run: make test-unit

  integration:
    runs-on: ubuntu-24.04
    timeout-minutes: 25
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          persist-credentials: false
      - run: make test-integration

  ci-ok:
    if: always()
    needs: [lint, unit, integration]
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    steps:
      - name: Check every required job
        env:
          RESULTS: ${{ join(needs.*.result, ' ') }}
        run: |
          echo "Results: $RESULTS"
          for r in $RESULTS; do
            if [ "$r" != "success" ] && [ "$r" != "skipped" ]; then
              echo "::error title=CI failed::a required job ended with $r"
              exit 1
            fi
          done
```

*.github/workflows/ci.yml, checked with actionlint and yamllint.*

- **if: always():** makes ci-ok run even when a needed job failed. Without it, ci-ok would be skipped, and GitHub treats a skipped required check as passing.
- **join(needs.*.result, ' '):** collects each needed job's result, such as `success failure success`, into one variable.
- **concurrency with cancel-in-progress:** cancels an older run on the same pull request when a new commit arrives, so the status always matches the latest commit. On main it is off, so every merge gets a full result.
- **timeout-minutes:** turns a hung job into a clear `timed_out` instead of a run that shows in progress for six hours.

The key insight from Avni's incident: the integration job also has to run on pull requests, not only after merge. A check that only runs on `main` can tell you something broke, but it can never stop it.

---

## 7. Measuring the Health of Main

| Metric | What it tells you | How to get it |
|---|---|---|
| Success rate on main | How often merged code actually works | gh run list --json conclusion, last 50 runs |
| Time to restore main | How long main stays red once it breaks | Time from first red run to next green run |
| Median run duration | Whether feedback is getting slower | Actions performance metrics or the API |
| Queue time | Whether you have enough runners | Gap between created and started time |
| Rerun rate | How flaky the pipeline is | Runs with more than one attempt |

Time to restore main matters more than the success rate. Every pipeline goes red sometimes. Avni's team was red for 2 days; a healthy team is red for minutes because someone owns it right away.

---

## 8. Avni's Fix, Step by Step

1. **Run every check on pull requests:** the integration job moved into the pull request workflow, so the provident fund bug would have been caught before merge.
2. **Add the ci-ok gate job** and make it the only required check in the `main` ruleset, with "require branches to be up to date" turned on.
3. **Agree a red main rule:** when `main` fails, the author of the breaking commit reverts first and fixes second. Nobody merges on top of red.
4. **Run main-health.sh at standup** and put the success rate and time to restore on the team dashboard.
5. **Add the badge** to the README, and plan alerts for red main, which the next topic covers.

> 💡 **Why this works**
> 
> Status becomes useful when it changes behaviour automatically. The ruleset makes a red pull request unmergeable without anyone needing to remember, and the red main rule gives a clear owner the moment something slips through.

The next month, a dependency bump broke `main` at 11:20 AM through a test that only failed on the latest commit. The health script and the red check on the commit made it obvious within 9 minutes, the author reverted at 11:41, and the 28th went out on time for all 1,200 clients.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a badge only informs; required checks enforce.
- Reality: skipped required checks count as passing, so gate jobs need if: always().
- Reality: a red main is normal; staying red for days is the real problem.
- Reality: UNSTABLE and allowed failures are failures that people stopped seeing.

**❌ Cons**

- Myth: a green badge in the README protects main.
- Myth: if a job does not run, the check cannot pass.
- Myth: a good team never breaks main.
- Myth: yellow builds are basically fine.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tests that run only after merge | Bugs reach main before anyone sees red | Run the same checks on pull requests |
| Requiring every job by name | Renamed or matrix jobs leave merges stuck waiting | Require one ci-ok gate job |
| Gate job without if: always() | It is skipped on failure and counts as passing | Always run the gate and check needs results |
| Merging on top of red main | Many commits mix together and bisecting takes hours | Revert the breaking commit first |
| No job timeouts | Hung runs look in progress for hours | Set timeout-minutes on every job |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Status vs conclusion in GitHub Actions? | Status is lifecycle, conclusion is the result once completed |
| How do you stop broken code reaching main? | Required checks in a ruleset, checks on PRs, up to date branches |
| Why use a single gate job? | Stable check name, matrix and path filters, if: always() and needs results |
| Main has been red for a day. What do you do? | Find the first red commit, revert first, then fix, then add the missing PR check |
| Which CI health metrics do you track? | Success rate, time to restore main, duration, queue time, rerun rate |

#### A weak answer and a strong one

> We have a green badge on the README, so we can see when the build breaks.

> A badge only shows the state. We enforce it with a ruleset on main that requires one gate job, ci-ok, which runs with if: always() and fails if any needed job failed. The same checks run on pull requests, and if main still goes red, the author reverts first. We track time to restore main, which we keep under an hour.

---

## 11. Try This Today

Free on any public GitHub repository. About 30 minutes.

- **Add a gate:** copy the ci-ok job into a workflow, push a pull request and confirm it shows as a check.
- **Require it:** in Settings, Rules, Rulesets, create a ruleset for main that requires the ci-ok check, then make a test fail and see the merge button blocked.
- **Check from the terminal:** run `gh run list --branch main` and `gh pr checks` on your pull request.
- **Measure:** run main-health.sh against your repository and note your success rate.

---

## 12. Key Takeaways

- Status is the lifecycle of a run; the conclusion is how it ended, and both attach to a commit.
- Each tool names states differently, but every one answers finished, passed and waiting on a person.
- Badges inform; required checks in a ruleset enforce.
- Use one gate job with if: always() as the only required check.
- Track time to restore main, and revert first when main goes red.
- Next up is **Notifications**, which shows how to send the right pipeline alerts to Slack, email or Teams so a red main reaches the right person in minutes.
