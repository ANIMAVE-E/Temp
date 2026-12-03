# Pipeline Triggers

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-triggers

Arjun was a DevOps engineer at a digital lending fintech in Mumbai with about 55 engineers. Most services built on GitHub Actions, while the old core loan service still deployed through a Jenkins server everyone was slightly afraid of. The GitHub Actions bill had crept up to about ₹1.2 lakh a month, and the finance team wanted to know why.

Arjun spent a Saturday reading run history and found three problems. Every workflow listened to `push` on all branches *and* to `pull_request`, so each commit on an open pull request ran the full 18 minute suite twice. Jenkins was polling GitHub every minute for 38 jobs, which caused GitHub API rate limit errors and builds that started three or four minutes late. And the QA team, who needed the regression suite on demand, had learnt to push empty commits named "retrigger", about 25 a week, each one starting yet another double run. The pipelines themselves were fine. The way they *started* was the problem.

![Map of this topic. In the centre is Pipeline Triggers. Around it are six parts: trigger types, code, human, time and API. Webhooks versus polling, how events arrive. Push and pull request, filters and duplicates. Manual and API runs, dispatch with inputs. GitLab and Jenkins, pipeline source and githubPush. And interview questions, what they really ask.](../images/ci-cd-pipeline-triggers/1796025200481-642913614.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pipeline Trigger Is

> 💡 **In one line**
> 
> A pipeline trigger is the event that starts a pipeline run, such as a push, a pull request, a button click, a schedule or an API call, together with the filters that decide which of those events count.

Every CI system waits for something to happen. The trigger is that something. Getting it right decides three things: how fast developers get feedback, how much runner time you pay for, and who or what is allowed to start a deployment.

A trigger has two parts. The **event** is what happened, for example a push. The **filter** narrows it down, for example only pushes to `main` or only changes outside `docs/`.

---

## 2. The Main Kinds of Triggers

| Trigger | Started by | GitHub Actions | GitLab CI | Typical use |
|---|---|---|---|---|
| Code push | A git push | `push` | Source `push` | Build and deploy main |
| Pull or merge request | Opening or updating a PR or MR | `pull_request` | `merge_request_event` | Tests before merge |
| Tag or release | Pushing a tag, publishing a release | `push.tags`, `release` | `$CI_COMMIT_TAG` | Versioned builds |
| Manual | A person clicking Run | `workflow_dispatch` | Source `web` | Regression runs, hotfix deploys |
| API or webhook | Another system | `repository_dispatch` | Source `trigger` or `api` | Cross tool automation |
| Another pipeline | An upstream pipeline | `workflow_run` | Source `pipeline` | Chained workflows |
| Schedule | A clock | `schedule` | Source `schedule` | Nightly scans |

Schedules get their own topic next, so this lesson focuses on the rest.

---

## 3. How an Event Reaches a Runner: Webhooks Versus Polling

There are two ways a CI system learns about a new commit. With a **webhook**, the Git host sends an HTTP POST with a JSON payload the moment something happens. With **polling**, the CI server asks the Git host every few minutes whether anything changed.

![How a push becomes a running job, in two rows. First row: a developer pushes with git push origin feature, then the Git host sends a webhook event as JSON, highlighted in yellow, then trigger filters check the event, branch and paths, also in yellow. Second row: the pipeline is queued and jobs wait for runners, then a runner picks the job and it starts in seconds, shown in black.](../images/ci-cd-pipeline-triggers/1796025201563-146856889.png)

*With webhooks, the whole path from push to running job takes seconds.*

|  | Webhook | Polling |
|---|---|---|
| Delay after a push | Seconds | Up to the polling interval |
| Load on the Git host | One request per event | Constant requests, even when nothing changed |
| Network needs | Git host must reach your CI server | CI server only needs outbound access |
| When to use it | Almost always | CI server sits behind a firewall with no inbound access |

GitHub Actions and GitLab CI handle events internally, so you never configure webhooks for them. Self hosted Jenkins is where the choice is yours.

---

## 4. Push and Pull Request Triggers in GitHub Actions

This is Arjun's new main workflow. It fixes the double runs and stops wasting time on drafts and docs.

```yaml
name: ci

on:
  push:
    branches: [main, 'release/**']
    tags: ['v*']
  pull_request:
    types: [opened, synchronize, reopened, ready_for_review]
    paths-ignore:
      - 'docs/**'

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

permissions:
  contents: read

jobs:
  test:
    if: github.event_name != 'pull_request' || !github.event.pull_request.draft
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '21'
      - run: ./mvnw -B verify
```

*`.github/workflows/ci.yml`. Passes `actionlint` and `yamllint`.*

- **push with branches:** only `main` and `release/**` trigger on push. Feature branches are covered by `pull_request`, so one commit means one run.
- **tags: ['v*']:** pushing a tag like `v3.8.0` also runs the workflow, ready for a release build.
- **pull_request types:** the default types are `opened`, `synchronize` and `reopened`. Adding `ready_for_review` starts a run when a draft is marked ready, and the job `if` skips drafts until then.
- **paths-ignore:** pull requests that only touch `docs/` do not start this workflow. Be careful if this workflow is a required check, because a skipped workflow leaves the check waiting.
- **concurrency:** a new push to the same pull request cancels the older run. On `main` runs are queued instead, so no build on main is thrown away.

> **Note**
> 
> Two quiet rules catch many teams. A commit message containing `[skip ci]` skips push and pull_request workflows for that commit. And events caused by the built in `GITHUB_TOKEN`, such as a bot pushing a commit, do not start new workflow runs, except `workflow_dispatch` and `repository_dispatch`. This stops workflows from triggering each other forever.

---

## 5. Manual and API Triggers

The QA team's empty commits were really a request for a button. `workflow_dispatch` gives them one, with a small form, and `repository_dispatch` lets another system start the same workflow over the API.

```yaml
name: regression

on:
  workflow_dispatch:
    inputs:
      environment:
        description: Where to run the suite
        type: choice
        options: [qa, staging]
        default: qa
      suite:
        description: Which tests to run
        type: string
        default: smoke
      record_video:
        description: Save browser videos
        type: boolean
        default: false
  repository_dispatch:
    types: [loan-service-deployed]

run-name: regression on ${{ inputs.environment || github.event.client_payload.environment }}

permissions:
  contents: read

jobs:
  run:
    runs-on: ubuntu-latest
    env:
      TARGET_ENV: ${{ inputs.environment || github.event.client_payload.environment }}
      SUITE: ${{ inputs.suite || 'full' }}
      RECORD: ${{ inputs.record_video }}
    steps:
      - uses: actions/checkout@v4
      - run: npm ci
      - run: npx playwright install --with-deps chromium
      - run: npm run test:regression -- --env "$TARGET_ENV" --suite "$SUITE" --video "$RECORD"
```

*`.github/workflows/regression.yml` in the QA suite repository. Passes `actionlint`.*

- **inputs:** appear as a form in the Actions tab after you click Run workflow. `choice`, `string` and `boolean` are the common types; there are also `number` and `environment`.
- **run-name:** gives each run a readable title, so the history shows where it ran.
- **env mapping:** inputs go through environment variables into the shell, which avoids script injection from text typed into the form.

The workflow file must be on the default branch before the Run workflow button appears. From a terminal, the GitHub CLI does the same thing:

```bash
gh workflow run regression.yml --ref main -f environment=staging -f suite=loans
gh run list --workflow regression.yml --limit 2
```

*Needs the GitHub CLI logged in with `gh auth login`.*

The list output looks roughly like this; the star marks a run still in progress, and your IDs will differ:

```plaintext
STATUS  TITLE                  WORKFLOW    BRANCH  EVENT                ID           ELAPSED  AGE
*       regression on staging  regression  main    workflow_dispatch    12051988231  41s      about 1 minute ago
✓       regression on staging  regression  main    repository_dispatch  12049310872  6m12s    about 2 hours ago
```

The Jenkins deploy job for the loan service calls the dispatch API after each staging deploy, so regression runs start on their own:

```bash
#!/usr/bin/env bash
set -euo pipefail

curl --fail --silent --show-error --request POST \
  --header "Accept: application/vnd.github+json" \
  --header "Authorization: Bearer ${GH_TOKEN}" \
  "https://api.github.com/repos/example-org/qa-suite/dispatches" \
  --data '{"event_type":"loan-service-deployed","client_payload":{"environment":"staging"}}'
```

*Needs a token with write access to the target repository in `GH_TOKEN`. Passes `shellcheck`. GitHub replies with HTTP 204 and an empty body.*

---

## 6. Pull Requests From Forks: A Trigger With Security Weight

Which trigger you choose also decides what code runs with which permissions. This matters most for public repositories that accept pull requests from forks.

![Two triggers for a pull request from a fork, which contains code you did not write. On the left, pull_request runs the fork's code with no secrets, leading to the safe default in black, a read only token. On the right, pull_request_target, highlighted in yellow, runs the base branch workflow and has secrets. If that workflow checks out the pull request code, untrusted code meets secrets, shown in grey as the danger case.](../images/ci-cd-pipeline-triggers/1796025202569-475804563.png)

*pull_request_target is powerful, and dangerous when it runs code from the pull request.*

> 💡 **The rule to remember**
> 
> Use pull_request for anything that builds or tests the contributor's code. Use pull_request_target only for jobs like labelling or commenting that never check out or run code from the pull request.

---

## 7. Triggers in GitLab CI and Jenkins

#### GitLab: pipeline source and workflow rules

GitLab sets `$CI_PIPELINE_SOURCE` to say why a pipeline started: `push`, `merge_request_event`, `web` for the Run pipeline button, `schedule`, `trigger` for trigger tokens, `api`, `pipeline` for multi project and `parent_pipeline` for child pipelines. Top level `workflow:rules` decide whether a pipeline is created at all.

```yaml
workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS
      when: never
    - if: $CI_COMMIT_BRANCH
    - if: $CI_COMMIT_TAG

stages: [test, regression]

unit-tests:
  stage: test
  image: maven:3.9-eclipse-temurin-21
  script:
    - mvn -B verify
  rules:
    - if: $CI_PIPELINE_SOURCE != "trigger"

regression:
  stage: regression
  image: mcr.microsoft.com/playwright:v1.48.2-noble
  script:
    - npm ci
    - npm run test:regression -- --suite "$RUN_SUITE"
  rules:
    - if: $CI_PIPELINE_SOURCE == "trigger" || $CI_PIPELINE_SOURCE == "web"
```

*`.gitlab-ci.yml`. The first four lines under `workflow` are GitLab's documented pattern for avoiding duplicate branch and merge request pipelines.*

Another system can start this pipeline with a pipeline trigger token, created under Settings, CI/CD, Pipeline trigger tokens:

```bash
#!/usr/bin/env bash
set -euo pipefail

curl --fail --silent --show-error --request POST \
  --form "token=${GITLAB_TRIGGER_TOKEN}" \
  --form "ref=main" \
  --form "variables[RUN_SUITE]=regression" \
  "https://gitlab.com/api/v4/projects/48213907/trigger/pipeline"
```

*Passes `shellcheck`. Keep the token in your secret store, never in the repository.*

The API answers with the new pipeline, trimmed here:

```plaintext
{"id":1529874412,"iid":2318,"project_id":48213907,"sha":"9f3c2e1a7b","ref":"main","status":"created","source":"trigger","web_url":"https://gitlab.com/example-org/qa-suite/-/pipelines/1529874412"}
```

#### Jenkins: replace polling with a webhook

```groovy
pipeline {
  agent any
  triggers {
    githubPush()
  }
  stages {
    stage('Build and test') {
      steps {
        sh './mvnw -B verify'
      }
    }
  }
}
```

*`githubPush()` comes from the GitHub plugin. In the GitHub repository, add a webhook to `https://jenkins.example.in/github-webhook/` for push events.*

The old Jenkinsfile had `pollSCM('* * * * *')`. If polling is truly unavoidable, use a hashed spread like `pollSCM('H/5 * * * *')` so 38 jobs do not all hit GitHub in the same second.

---

## 8. Arjun's Triggers, Fixed Properly

1. **Measure first:** group last month's runs by event with `gh run list --json event` and count the duplicates.
2. **One run per commit:** restrict `push` to `main`, `release/**` and tags, and let `pull_request` cover the rest.
3. **Cancel stale runs:** add a concurrency group that cancels older pull request runs only.
4. **Give QA a button:** ship the `workflow_dispatch` regression workflow and ban empty retrigger commits.
5. **Chain systems by API:** Jenkins calls `repository_dispatch` after each staging deploy.
6. **Move Jenkins to webhooks:** replace `pollSCM` with `githubPush()` and a repository webhook.

The next month's Actions bill came in at about ₹74,000. Jenkins builds started within seconds of a push and the rate limit errors stopped. QA ran the regression suite 31 times that month from the Run workflow form, and the git history no longer had a single "retrigger" commit.

---

## 9. Common Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: push on main plus pull_request on branches tests every change once.
- Reality: webhooks are faster and cheaper than polling whenever the Git host can reach your server.
- Reality: a manual trigger with inputs is cleaner and auditable compared with empty commits.
- Reality: pull_request_target is safe only when it never runs code from the pull request.

**❌ Cons**

- Myth: listening to every event on every branch is the safest setup.
- Myth: polling is more reliable, so it is the better default for Jenkins.
- Myth: an empty commit is the normal way to rerun a pipeline.
- Myth: pull_request_target is just pull_request with secrets switched on.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| push and pull_request on all branches | Every PR commit runs twice | push on main only, pull_request for branches |
| Expecting a bot commit to start CI | Nothing runs, because GITHUB_TOKEN events are ignored | Use a GitHub App token or workflow_dispatch |
| workflow_dispatch only on a feature branch | The Run workflow button never appears | Merge the workflow file to the default branch |
| Inputs pasted straight into run scripts | Script injection from form text | Pass inputs through env variables |
| No workflow:rules in GitLab | Branch and MR pipelines both run | Use the documented workflow rules pattern |
| pollSCM every minute on many jobs | Rate limits and late builds | Webhook with githubPush() |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Webhooks versus polling? | Push versus pull, delay, load on the Git host, when firewalls force polling |
| Why does each PR commit run twice? | push and pull_request both match; restrict push to main |
| pull_request versus pull_request_target? | Fork code without secrets versus base workflow with secrets, and the checkout risk |
| How do you let another system start a workflow? | repository_dispatch, workflow_dispatch API, GitLab trigger tokens |
| Why did a bot's commit not start CI? | GITHUB_TOKEN events do not create new runs, to avoid loops |

#### A weak answer and a strong one

> Pipelines are triggered when someone pushes code to the repository.

> A push is only one trigger. I use pull_request for branch testing and push only for main and tags, so each commit runs once, with a concurrency group to cancel stale PR runs. QA gets workflow_dispatch with inputs, other systems use repository_dispatch, and Jenkins listens to a webhook instead of polling. Cleaning this up at my last company cut the Actions bill from about 1.2 lakh to 74,000 rupees a month.

The strong answer names several trigger types, explains why each is used, and ends with a measurable result.

---

## 11. Try This Today

About 30 minutes on a free public GitHub repository.

- **Create:** a workflow with `on: [push, pull_request]` and a single `echo` step. Open a pull request from a branch and push one commit. Count the runs.
- **Fix it:** change `push` to `branches: [main]`, push again and confirm only one run starts.
- **Add a button:** copy the `workflow_dispatch` block from section 5, merge it to `main`, and run it from the Actions tab with different inputs.
- **Use the CLI:** run `gh workflow run` with `-f` inputs, then `gh run list` to see the event column.

---

## 12. Key Takeaways

- A trigger is the event that starts a pipeline plus the filters that decide which events count.
- Use push for main, release branches and tags, and pull_request for feature branches, so each commit runs once.
- workflow_dispatch gives people a form with inputs; repository_dispatch and GitLab trigger tokens let other systems start pipelines.
- Prefer webhooks over polling, and treat pull_request_target with great care.
- In GitLab, CI_PIPELINE_SOURCE and workflow:rules control which events create pipelines.
- Next up is **Scheduled Pipelines**, which shows how to run nightly builds, scans and cleanups on a cron schedule, and the time zone traps that come with them.
