# Events

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-events

Esha was the only DevOps engineer at a digital lending startup in Hyderabad. The product handled about 18,000 EMI auto debits every morning, and a GitHub Actions workflow ran a nightly reconciliation that matched bank files against the loan ledger. Esha had set its schedule to `0 2 * * *`, expecting 2 AM. One Monday the database slowed to a crawl at 7:30 AM, right in the middle of the auto debit window, and 600 customers saw a spinning loader on the repayment screen for 25 minutes.

The reconciliation was the culprit. GitHub reads cron schedules in UTC, so `0 2 * * *` meant 7:30 AM in India. That was not the only event problem. About 45 pull requests a day each ran the full 22 minute test suite, including the 13 or so that only touched documentation. And production deploys still happened from one engineer's laptop, because nobody knew how to add a Run button to a workflow.

All three problems lived in the same few lines at the top of each workflow file: the `on` key. This lesson is about **events**, the things that start a workflow, and how to make them start exactly the runs you want.

![Map of this topic. A black header node reads Events and points to six parts. What an event is, the on key and the payload. Event families, git, time, people and systems. Filters and types, branches, paths and activity types. Manual and external triggers, dispatch with inputs. Events and security, forks and tokens. Interview questions, what they really ask.](../images/ci-cd-events/1796034172264-96542182.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Event Is

> 💡 **In one line**
> 
> An event is a specific occurrence, such as a push, a pull request being opened, a cron time or a manual click, that GitHub matches against the on key of every workflow to decide which ones should run.

Every event has a **name** such as `push` or `pull_request`. Many events also have **activity types**, like `opened` or `closed`, that say what exactly happened. And every event carries a **payload**, a JSON document with details such as the branch, the commit SHA, the pull request number and who triggered it. Inside the workflow, that payload is available as `github.event`.

A workflow can listen to one event, a list of events or a map of events with filters. The more precise the `on` block, the fewer wasted runs you pay for.

---

## 2. The Main Families of Events

GitHub Actions supports dozens of events, but a working engineer uses a small set again and again. They fall into five families.

![Sources of events inside one dashed box. Git activity, push and pull_request. Time, schedule with cron. People, workflow_dispatch, highlighted in yellow. Other systems, repository_dispatch. Other workflows, workflow_run. The dashed box points down to a black node, your workflow, which starts when the on key matches.](../images/ci-cd-events/1796034178743-116089051.png)

*Events come from code changes, the clock, people, outside systems and other workflows.*

| Event | Fires when | Typical use |
|---|---|---|
| push | Commits or tags are pushed | CI on main, deploy on a version tag |
| pull_request | A PR is opened, updated or reopened (default types) | Tests and checks before merge |
| pull_request_target | Same PR activity, but runs in the base repo context | Labelling or commenting on fork PRs, carefully |
| schedule | A cron time in UTC is reached | Nightly jobs, cleanups, reports |
| workflow_dispatch | Someone clicks Run or calls the API | Manual deploys and one off tasks |
| repository_dispatch | An external system calls the GitHub API | Trigger CI from another tool or repo |
| workflow_run | Another workflow is requested or completes | Deploy after CI finishes |
| workflow_call | Another workflow calls this one | Reusable workflows |
| release | A release is published, created and so on | Publish packages or binaries |

---

## 3. Filters and Activity Types

Listing an event is only the first gate. Filters narrow it down so the workflow runs only for the changes that matter. Here is the test workflow Esha wrote for the lending API:

```yaml
name: tests

on:
  pull_request:
    branches: [main]
    types: [opened, synchronize, reopened, ready_for_review]
  push:
    branches: [main]
    paths-ignore:
      - "docs/**"
      - "**.md"

jobs:
  changes:
    runs-on: ubuntu-latest
    outputs:
      code: ${{ steps.diff.outputs.code }}
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - id: diff
        env:
          BASE: ${{ github.event.pull_request.base.sha || github.event.before }}
        run: |
          if git diff --name-only "$BASE" "$GITHUB_SHA" | grep -qvE '^docs/|\.md$'; then
            echo "code=true" >> "$GITHUB_OUTPUT"
          else
            echo "code=false" >> "$GITHUB_OUTPUT"
          fi

  test:
    needs: changes
    if: needs.changes.outputs.code == 'true' && github.event.pull_request.draft != true
    runs-on: ubuntu-latest
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v5
      - run: npm ci
      - run: npm test
```

*.github/workflows/tests.yml, checked with actionlint*

- **branches:** for `pull_request` this is the *base* branch the PR targets. For `push` it is the branch being pushed.
- **paths and paths-ignore:** run the workflow only when matching files change. Here pushes to main that touch only docs are ignored.
- **types:** `pull_request` defaults to `opened`, `synchronize` and `reopened`. Adding `ready_for_review` makes tests run when a draft is marked ready.
- **Job level if:** the `changes` job lists changed files with `git diff`, and `test` runs only when code changed and the PR is not a draft.

![Decision flow for one event. A black node, an event arrives, for example pull_request opened. A yellow decision asks whether the event is listed under on; if no, a grey node says no run, workflow ignored. If yes, a yellow decision asks whether the activity type is allowed by the types list or the defaults; if no, no run. If yes, a yellow decision asks whether branch and path filters pass; if no, no run. If yes, a black node says the workflow run starts with the payload in github.event.](../images/ci-cd-events/1796034177894-558020615.png)

*Every event passes three gates before a run starts.*

> **Note**
> 
> You cannot use branches and branches-ignore for the same event, and the same goes for paths and paths-ignore. Use one, with a leading ! pattern if you need an exception. Also, if a push trigger lists only tags, plain branch pushes will not start it.

---

## 4. Schedule and the UTC Trap

The `schedule` event uses five field cron syntax: minute, hour, day of month, month, day of week. GitHub reads it in UTC. India is UTC plus 5:30, so 2:00 AM IST is 20:30 UTC the previous day.

```yaml
name: nightly-reconcile

on:
  schedule:
    - cron: "30 20 * * *"
  workflow_dispatch:

jobs:
  reconcile:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v5
      - run: ./scripts/reconcile.sh --date "$(date -u +%F)"
```

*Runs at 20:30 UTC, which is 2:00 AM IST, and can also be started by hand*

- Scheduled workflows only run from the file on the default branch.
- The shortest interval is every 5 minutes, and runs can start late when GitHub is busy, especially at the top of the hour. Pick an odd minute like 17 or 43 for anything time sensitive.
- In a public repository, scheduled workflows are disabled after 60 days without repository activity.

To confirm the new schedule, Esha checked the last two scheduled runs. On the lending repository it looked like this; your IDs and ages will differ.

```bash
gh run list --workflow nightly-reconcile.yml --event schedule --limit 2
```

```plaintext
STATUS  TITLE              WORKFLOW           BRANCH  EVENT     ID           ELAPSED  AGE
✓       nightly-reconcile  nightly-reconcile  main    schedule  19844210385  11m02s   about 5 hours ago
✓       nightly-reconcile  nightly-reconcile  main    schedule  19811873420  10m47s   about 1 day ago
```

---

## 5. Manual and External Triggers

`workflow_dispatch` adds a Run workflow button to the Actions tab, with a form built from the inputs you declare. This replaced the laptop deploy.

```yaml
name: deploy

on:
  push:
    tags: ["v*.*.*"]
  workflow_dispatch:
    inputs:
      environment:
        description: Where to deploy
        type: choice
        options: [staging, production]
        default: staging
      version:
        description: Git tag to deploy, for example v2.4.1
        type: string
        required: true

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: ${{ inputs.environment || 'production' }}
    steps:
      - uses: actions/checkout@v5
        with:
          ref: ${{ inputs.version || github.ref }}
      - name: Show what started this run
        run: echo "event=${{ github.event_name }} actor=${{ github.actor }} ref=${{ github.ref }}"
      - run: ./scripts/deploy.sh "${{ inputs.environment || 'production' }}"
```

*.github/workflows/deploy.yml, deploys on a version tag or by hand*

Inputs can be `string`, `choice`, `boolean`, `number` or `environment`, and are read with the `inputs` context. On a tag push the inputs are empty, so the `||` fallback picks production and the pushed tag. The same workflow can be started from a terminal:

```bash
gh workflow run deploy.yml -f environment=staging -f version=v2.4.1
```

```plaintext
✓ Created workflow_dispatch event for deploy.yml at main

To see runs for this workflow, try: gh run list --workflow="deploy.yml"
```

`repository_dispatch` is the version for machines. Another system sends a POST to the repository's `dispatches` API with an `event_type` and a JSON `client_payload`, and workflows that list that type start. `workflow_run` chains workflows, for example deploying only after the CI workflow completes on main.

---

## 6. Reading the Event Payload

The payload is what makes a workflow context aware. This small workflow prints a few fields from a pull request event:

```yaml
name: payload

on:
  pull_request:

jobs:
  show:
    runs-on: ubuntu-latest
    steps:
      - name: Print parts of the event payload
        env:
          PR_TITLE: ${{ github.event.pull_request.title }}
        run: |
          echo "Event: ${{ github.event_name }} / ${{ github.event.action }}"
          echo "PR #${{ github.event.pull_request.number }}: $PR_TITLE"
          jq '.pull_request.head.ref, .pull_request.base.ref' "$GITHUB_EVENT_PATH"
```

For an opened pull request on the lending API, the step log showed this; your values will differ.

```plaintext
Event: pull_request / opened
PR #418: Fix EMI rounding for 7 day loans
"fix-emi-rounding"
"main"
```

Notice the title goes through an environment variable instead of being placed straight into the script. A pull request title is text anyone can write, and pasting it directly into `run` is a classic script injection risk.

---

## 7. Events and Security

- **Fork pull requests:** with `pull_request`, a fork's run gets a read only token and no repository secrets. That is deliberate.
- **pull_request_target:** runs with the base repository's token and secrets. Never check out and run the fork's code in it.
- **GITHUB_TOKEN loops:** events created by the built in token, such as a push from a workflow, do not start new runs, except `workflow_dispatch` and `repository_dispatch`. This prevents endless loops.

> 💡 **Path filters and required checks**
> 
> Why not put paths on pull_request too? Because test is a required check. A workflow skipped by a path filter never reports, so a docs PR would wait forever. A job skipped by an if condition reports success, so the PR side uses the changes job instead.

---

## 8. Esha's Fix, Start to Finish

1. **Fix the clock:** change the cron to `30 20 * * *` so reconciliation runs at 2:00 AM IST.
2. **Add a safety valve:** add `workflow_dispatch` to the same file so a failed night can be rerun by hand.
3. **Stop docs runs:** `paths-ignore` on pushes to main, and a `changes` job that skips tests on docs only PRs.
4. **Keep the gate:** skip drafts with `if` so the required test check still reports success.
5. **Replace the laptop:** deploy on `v*.*.*` tags, with a dispatch form for staging and rollbacks.
6. **Verify:** check `gh run list --event schedule` the next morning.

The next Monday the auto debit window was quiet, and reconciliation finished by 2:11 AM. Test runs dropped from about 45 to 32 a day. Every production deploy now had a name, a version and a log in the Actions tab.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: cron in GitHub Actions is read as UTC, so convert from IST.
- Reality: pull_request only reacts to opened, synchronize and reopened unless you add types.
- Reality: scheduled runs can start several minutes late on a busy platform.
- Reality: a push made with GITHUB_TOKEN does not start other workflows.

**❌ Cons**

- Myth: cron runs in the time zone of the team or the repository.
- Myth: pull_request fires on every single PR activity, including labels.
- Myth: schedule is precise to the second, like a server crontab.
- Myth: a workflow that pushes a commit will trigger CI on that commit.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing cron in IST | Jobs run 5.5 hours off | Convert to UTC and note the IST time in the name |
| Bare on: push for deploys | Every branch push deploys | Use tags or push to main with branch filters |
| Path filter on a required check | Docs PRs stay pending forever | Skip the job with if instead |
| Running fork code in pull_request_target | Fork code gets your secrets | Use pull_request for untrusted code |
| Putting PR titles directly in run | Script injection | Pass them through env variables |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What triggers a GitHub Actions workflow? | Events under on, activity types, filters, payload in github.event |
| pull_request vs pull_request_target? | Merge commit with limited token vs base context with secrets, and the risk |
| Why did my scheduled job run at the wrong time? | UTC cron, default branch only, possible delays |
| How do you add a manual deploy button? | workflow_dispatch with typed inputs, gh workflow run |
| Why did a push from my workflow not trigger CI? | GITHUB_TOKEN events do not start new runs; use a GitHub App token if needed |

#### A weak answer and a strong one

> Workflows are triggered by events like push and pull request, which we write in the on section.

> Events like push, pull_request, schedule and workflow_dispatch go under on, and I narrow them with branches, paths and activity types so we only pay for runs that matter. I remember that cron is UTC, that fork PRs get no secrets, and that pull_request_target must never run untrusted code. At a lending startup I moved a cron from 7:30 AM to 2 AM IST and cut docs only test runs with path filters.

The strong answer covers filters, time zones and security, then proves it with a real fix.

---

## 11. Try This Today

A free GitHub account and a public repository are enough.

- **Add a schedule:** with `cron: "*/15 * * * *"` and watch when runs actually start compared with the clock.
- **Add workflow_dispatch:** with a choice input, then run it from the Actions tab and with `gh workflow run`.
- **Try path filters:** open one PR that changes only a Markdown file and one that changes code, and compare.
- **Print the payload:** add `cat "$GITHUB_EVENT_PATH"` as a step and read the JSON for a push and a pull request.
- **Clean up:** remove the every 15 minutes schedule when you are done so it stops using minutes.

---

## 12. Key Takeaways

- Events under the on key decide when a workflow runs; each carries a payload in github.event.
- Branches, tags, paths and activity types filter events so you only run what matters.
- Cron schedules are UTC, run from the default branch and can start late.
- workflow_dispatch gives a manual Run button with typed inputs; repository_dispatch lets other systems trigger runs.
- Fork PRs get no secrets, pull_request_target needs great care and GITHUB_TOKEN pushes do not start new runs.
- Next up is **Runners**, which explains the machines that pick up these runs, GitHub hosted or self hosted, and how to choose between them.
