# Commit Triggers

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-commit-triggers

Advik joined a payments startup in Hyderabad as its first platform engineer. The product lived in one GitHub monorepo with three folders: `services/payments-api`, `services/web` and `docs`. One GitHub Actions workflow ran on every push to every branch, and it always did everything: Java tests, frontend build, Docker images, a security scan. Each run took 22 minutes.

The team pushed about 140 times a day. That came to roughly 3,080 runner minutes a day, and the company was paying around ₹38,000 a month for minutes beyond its plan. Worse, a product manager fixing a typo in a README waited 22 minutes for a green tick, and a developer who pushed four small commits in ten minutes got four full runs fighting for runners. Advik's first task was clear: make sure the right commits start the right work, and nothing else.

![Map of this topic. A black header node says Commit Triggers and points to six parts in a dashed box. Top row: what a commit trigger is, rules checked on every push, in yellow. Branch and tag filters, main, release and v1.4.0. Path filters, build only what changed. Bottom row: skipping and cancelling, skip ci and concurrency, in yellow. GitLab rules, workflow rules and changes. Interview questions, what they really ask, in grey.](../images/ci-cd-commit-triggers/1796033957923-221156738.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Commit Trigger Is

> 💡 **In one line**
> 
> A commit trigger is the set of rules in your pipeline config that decides, for each push or pull request, whether a pipeline run should start at all, based on the branch or tag, the files changed and sometimes the commit message.

The previous topic showed how the event reaches the CI system. Commit triggers decide what to do with it. The git host sends a push event every time; your rules say "yes, run" or "no, ignore this one".

Three facts shape everything that follows:

- **One push, one event:** if you push five commits together, GitHub creates one push event and runs the workflow once, on the newest commit (the head).
- **Filters are ANDed:** when you set both a branch filter and a path filter, the push must match both.
- **Rules live in the repo:** trigger rules are part of the workflow file, so they are reviewed and versioned like code.

---

## 2. Branch and Tag Filters

The first question is where the commit landed. Advik wanted the payments pipeline on `main` and on release branches, plus pull requests into `main`. Releases would be cut by pushing a version tag, handled by a separate workflow.

```yaml
name: release

on:
  push:
    tags:
      - 'v*.*.*'

jobs:
  publish:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - run: echo "Releasing ${{ github.ref_name }} from ${{ github.sha }}"
```

*.github/workflows/release.yml: runs only when a tag like v1.4.0 is pushed. Branch pushes never start it.*

| Filter | Example | Runs when |
|---|---|---|
| branches | main, 'release/**' | A push lands on main or any branch under release/ |
| branches-ignore | 'dependabot/**' | Any branch except those listed |
| tags | 'v*.*.*' | A tag such as v1.4.0 is pushed |
| paths | 'services/payments-api/**' | At least one changed file matches |
| paths-ignore | 'docs/**', '**/*.md' | At least one changed file is outside the list |

Two rules from the GitHub Actions docs trip people up. You cannot use `branches` and `branches-ignore` for the same event; use `branches` with a `!` pattern instead. And if you define only `tags`, the workflow does not run for branch pushes, and the other way round.

---

## 3. Path Filters: Build Only What Changed

This is where Advik saved most of the money. Each service got its own workflow that only wakes up when its own folder changes:

```yaml
name: payments-api

on:
  push:
    branches:
      - main
      - 'release/**'
    paths:
      - 'services/payments-api/**'
      - '!services/payments-api/**/*.md'
      - '.github/workflows/payments-api.yml'
  pull_request:
    branches:
      - main
    paths:
      - 'services/payments-api/**'
      - '!services/payments-api/**/*.md'

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

jobs:
  test:
    runs-on: ubuntu-24.04
    defaults:
      run:
        working-directory: services/payments-api
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-java@v5
        with:
          distribution: temurin
          java-version: '21'
      - run: ./gradlew test
```

*.github/workflows/payments-api.yml. The `!` line excludes Markdown inside the service folder. The workflow file itself is listed so edits to the pipeline are tested too.*

- **paths:** the run starts if at least one changed file matches. Patterns are checked in order, and a later `!` pattern removes matches.
- **The workflow file path:** without it, a change to the pipeline itself would never be tested before merge.
- **Tags skip path checks:** path filters are not evaluated for tag pushes, so a tag always matches its tag filter.
- **300 file limit:** GitHub only looks at the first 300 changed files in the diff. A huge refactor can fail to match and quietly skip the workflow.

After the change, Advik checked recent runs with the GitHub CLI. In this repository the output looked like this; your titles and IDs will differ:

```bash
gh run list --workflow payments-api.yml --limit 4
```

```plaintext
STATUS  TITLE                          WORKFLOW      BRANCH          EVENT         ID           ELAPSED  AGE
✓       Add UPI refund retry           payments-api  main            push          12873450211  6m41s    about 1 hour ago
✓       Add UPI refund retry           payments-api  fix/upi-retry   pull_request  12873301988  6m55s    about 2 hours ago
X       Validate IFSC before payout    payments-api  feat/ifsc       pull_request  12872110457  4m03s    about 5 hours ago
✓       Bump Gradle to 8.14            payments-api  main            push          12870098312  7m10s    about 8 hours ago
```

Notice what is missing: the README fixes and the frontend commits from the same day. They never started this workflow, which is exactly the point. Splitting the work also cut each run from 22 minutes to about 7, because each workflow tests one service.

---

## 4. How GitHub Decides: The Order of Checks

![Decision flow from top to bottom. A push arrives as one event for the whole push. A yellow decision asks whether the branch or tag matches the filter; if no, a grey node says no run, wrong branch. If yes, a yellow decision asks whether the changed paths match the filter; if no, a grey node says no run, nothing relevant changed. If yes, a yellow decision asks whether the commit message says skip ci; if yes, a grey node says no run, skipped on purpose. If no, the black final node says the workflow run starts on the head commit.](../images/ci-cd-commit-triggers/1796033958671-394391956.png)

*Every filter must pass before a run is created. A skipped push creates no run at all.*

When nothing matches, GitHub does not create a failed or cancelled run. It creates nothing. That sounds harmless until a pull request needs that check, which section 6 covers.

---

## 5. Skipping and Cancelling Runs

#### Skipping with the commit message

Sometimes you know a commit needs no pipeline. GitHub Actions skips `push` and `pull_request` runs when the commit message contains `[skip ci]`, `[ci skip]`, `[no ci]`, `[skip actions]` or `[actions skip]`. GitLab honours `[skip ci]` and `[ci skip]`, and also a push option.

```bash
git commit -m "Fix typo in onboarding guide [skip ci]"
git push origin main

git push -o ci.skip origin feature/docs-cleanup
```

*The first two lines work on GitHub and GitLab. `-o ci.skip` is a GitLab push option that skips the pipeline without touching the message.*

#### Cancelling outdated runs

The four commits in ten minutes problem has a cleaner answer than asking people to push less. The `concurrency` block in the payments workflow puts all runs for one workflow and one branch into a group. When a new run joins the group, the older in progress run is cancelled.

![Concurrency in three rows of two. First row: at 10:01 a push of commit a1 on a feature branch, then run 1 starts testing a1. Second row: at 10:03 a push of commit b2 on the same branch, then both runs land in the same concurrency group made of the workflow name plus the branch ref, highlighted in yellow. Third row: run 1 is cancelled because a1 is already outdated, shown in grey. Run 2 tests b2, only the latest code, shown in black.](../images/ci-cd-commit-triggers/1796033959633-508559449.png)

*Only the newest commit on a branch is worth testing. Older runs make way.*

Advik set `cancel-in-progress` to true only for pull requests. On `main`, every merged commit still gets a full run, because a cancelled main build can hide which commit broke things.

> 💡 **Bot commits and GITHUB_TOKEN**
> 
> A release job that pushes a version bump using the built in `GITHUB_TOKEN` will not trigger another workflow run. GitHub does this on purpose to stop endless loops. Only `workflow_dispatch` and `repository_dispatch` are exceptions. If the bot commit really must start CI, push with a GitHub App token instead, and add a guard so it cannot loop.

---

## 6. The Required Check Trap

A week later a developer opened a pull request that only touched `services/web`. Branch protection required the *payments-api / test* check. Because the path filter skipped the workflow, that check sat at "Expected, waiting for status to be reported" forever, and the merge button stayed grey.

GitHub documents this: a workflow skipped by branch, path or commit message filters leaves its required checks pending. The usual fix is to always run a small workflow and skip the heavy job inside it. A job skipped by an `if` condition reports as successful, so the required check passes.

```yaml
name: pr-checks

on:
  pull_request:
    branches:
      - main

jobs:
  changes:
    runs-on: ubuntu-24.04
    outputs:
      payments: ${{ steps.filter.outputs.payments }}
    steps:
      - uses: actions/checkout@v5
      - uses: dorny/paths-filter@v3
        id: filter
        with:
          filters: |
            payments:
              - 'services/payments-api/**'

  payments-test:
    needs: changes
    if: needs.changes.outputs.payments == 'true'
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - run: ./gradlew test
        working-directory: services/payments-api
```

*.github/workflows/pr-checks.yml: the workflow always runs on pull requests; the job decides whether real work is needed. Make payments-test the required check.*

---

## 7. The Same Ideas in GitLab CI

GitLab uses `rules` instead of `on`. A top level `workflow` block decides whether a pipeline is created at all, and job level `rules: changes` decides which jobs join it.

```yaml
workflow:
  rules:
    - if: $CI_COMMIT_TAG
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

stages:
  - test

payments-test:
  stage: test
  image: eclipse-temurin:21-jdk
  script:
    - cd services/payments-api
    - ./gradlew test
  rules:
    - changes:
        - services/payments-api/**/*

web-test:
  stage: test
  image: node:22
  script:
    - cd services/web
    - npm ci
    - npm test
  rules:
    - changes:
        - services/web/**/*
```

*.gitlab-ci.yml: pipelines only for tags, merge requests and the default branch. Each test job runs only when its folder changed.*

- **workflow: rules:** the first matching `if` creates the pipeline. Pushes to other branches create no pipeline, which also avoids duplicate branch and merge request pipelines.
- **rules: changes:** in merge request pipelines it compares against the target branch. In branch pipelines it checks the files changed in the push.
- **New branches:** on the first push of a new branch there is no previous commit to compare, so `changes` evaluates to true and every job runs. `changes: compare_to` lets you compare against a fixed ref instead.

---

## 8. Common Myths

**✅ Pros**

- Reality: one push of many commits creates one run on the head commit.
- Reality: a skipped workflow creates no run, and a required check from it stays pending.
- Reality: commits pushed with GITHUB_TOKEN do not start new workflow runs.
- Reality: path filters cut cost only when each workflow tests a clear slice of the repo.

**❌ Cons**

- Myth: pushing five commits together starts five pipeline runs.
- Myth: a skipped workflow simply shows up as passed on the pull request.
- Myth: a bot commit from a workflow will always kick off CI again.
- Myth: adding paths-ignore for docs is enough to fix a slow monorepo pipeline.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No filters at all | Every typo fix runs the full 22 minute pipeline | Add branch and path filters per workflow |
| Leaving the workflow file out of paths | Pipeline edits are never tested before merge | List the workflow file in its own paths |
| Path filters on a required check | Pull requests blocked by a pending check | Skip jobs with if, not the whole workflow |
| cancel-in-progress on main | Hard to tell which merge broke the build | Cancel only on pull request refs |
| Using branches and branches-ignore together | Workflow file is rejected as invalid | Use branches with ! patterns |
| Relying on [skip ci] for real code | Broken code reaches main untested | Use it only for docs and chores |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you stop docs changes from running CI? | paths-ignore or per service paths, [skip ci] for one offs |
| Five commits pushed at once. How many runs? | One push event, one run on the head commit |
| A PR is stuck on a pending required check. Why? | Workflow skipped by filters; fix with a job level if |
| How do you avoid wasted runs on fast pushes? | concurrency group per branch with cancel-in-progress on PRs |
| Why did a bot version bump not trigger CI? | GITHUB_TOKEN events do not create new runs; use an App token |

#### A weak answer and a strong one

> I put on: push in the workflow so it runs whenever someone commits.

> I filter on the branch first, main, release branches and pull requests into main, and run releases only on v tags. In a monorepo each service has its own workflow with path filters that include the workflow file. A concurrency group per branch cancels outdated pull request runs. For required checks I always run the workflow and skip heavy jobs with an if, so pull requests never get stuck. On my last project this cut daily runner minutes by about 70%.

The strong answer covers what triggers, what does not, the cost result and the pending check trap that only someone who has run this in production knows.

---

## 11. Try This Today

This needs only a free GitHub account and a public repository, where hosted runner minutes are free.

1. Create a repo with two folders, `api` and `docs`, and a workflow that runs `echo testing api` on push with `paths: ['api/**']`.
2. Push a change to `docs/readme.md` and confirm under the Actions tab that no run appears.
3. Push a change under `api/` and confirm a run starts.
4. Push three commits at once with `git push` and count the runs. You should see one.
5. Add the `concurrency` block, add `sleep 60` to the job, push twice quickly on a branch with an open pull request, and watch the first run get cancelled.
6. Commit with `[skip ci]` in the message and confirm nothing runs.

For Advik, the result showed up on the next bill. Daily runner minutes fell from about 3,080 to about 900, the extra spend dropped to about ₹10,000 a month, and the README fixes merged in seconds. The four commits problem disappeared too, because only the newest commit on a pull request is ever tested.

---

## 12. Key Takeaways

- Commit triggers decide whether a push or pull request starts a run, using branch, tag, path and message rules.
- One push creates one run on the head commit, no matter how many commits it carries.
- Path filters per service give the biggest savings in a monorepo; always include the workflow file.
- A workflow skipped by filters leaves required checks pending; skip jobs with if instead.
- Use concurrency with cancel-in-progress for pull requests, and remember GITHUB_TOKEN pushes do not trigger runs.
- Next up is **Source Checkout**, which shows what happens once a run starts: how the runner fetches exactly the right commit, and how depth, submodules and credentials affect that step.
