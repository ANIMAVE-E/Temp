# Continuous Integration

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-continuous-integration

Aanya was a senior developer at a health tech startup in Hyderabad that books doctor appointments for about 300 clinics. The team had 11 developers, and each feature lived on its own branch for two or three weeks. A Jenkins job ran the full test suite once a night and took 41 minutes, so most people never looked at it. Every second Friday was "merge Friday", when all the branches came back to main.

One sprint, the new slot booking feature had been on its branch for 19 days and touched 2,300 lines. Meanwhile another developer had refactored the clinic module. The merge conflicted in 34 files. Aanya and two others spent two full days resolving it, and when they finally pushed, main stayed broken for nine hours because two changes that each worked alone did not work together. QA was blocked and the release slipped by a week. The team had "CI" on paper. What they did not have was continuous integration.

![Map of this topic. A black header node reads Continuous Integration. It points to six parts in a dashed box. The CI loop, push, build, test, merge. Integration hell, why old branches hurt. Team habits, small daily merges. A real workflow, GitHub Actions ci.yml. CI at work, Aanya's merge Friday. And interview questions, what they really ask.](../images/ci-cd-continuous-integration/1796023972975-872443058.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Continuous Integration Really Is

> 💡 **In one line**
> 
> Continuous Integration is the team habit of merging small changes into a shared main branch at least once a day, with every change automatically built and tested so the main branch is always working.

The word that matters is **continuous**. CI has two halves, and you need both. The first is **frequency**: everyone integrates their work into main often, ideally every day. The second is **automation**: every push and every pull request triggers a build and a test run, and the result comes back quickly.

A team with automated tests that merges once every two weeks is doing automated testing, not CI. A team that merges daily without any automated checks is just breaking main more often. Aanya's team had the Jenkins job but not the habit, which is why it failed them.

> CI is not a server you install. It is a promise the team keeps: main always works.

---

## 2. Integration Hell and Why Old Branches Hurt

When a branch lives for weeks, two things grow quietly. The branch drifts further from main, and the number of other changes it has to fit with keeps going up. The cost of merging does not grow in a straight line. It grows faster, because every extra day adds conflicts on top of conflicts.

| Branch age | Typical changes on main meanwhile | What the merge feels like |
|---|---|---|
| A few hours | 2 to 5 small commits | Usually no conflicts, review in minutes |
| 1 to 2 days | 10 to 20 commits | A couple of easy conflicts |
| 1 week | 50 or more commits | Several conflicts, some need a call with the other author |
| 3 weeks | 150 or more commits, maybe a refactor | Merge hell: days of work, hidden bugs after it |

The worst bugs are not the conflicts Git shows you. They are the *semantic* conflicts: two changes that merge cleanly but break each other, like a renamed function that the other branch still calls through a string. Only building and testing the combined code catches those, which is exactly what CI does on every merge.

---

## 3. The CI Loop

Every change goes round the same short loop. The goal is to finish it in under ten minutes, so developers wait for the result instead of switching to something else.

![The CI loop in two rows. Top row from left to right: a short branch with a few hours of work. A pull request, where the push triggers CI. A CI runner that tests the merge result, highlighted yellow. Bottom row: status checks for lint, test and build, highlighted yellow. Merge to main after review. Main stays green, CI runs again, in black.](../images/ci-cd-continuous-integration/1796023975129-946450291.png)

*On a pull request, the runner tests what main would look like after the merge, not just the branch.*

- **Trigger:** a push or a pull request event starts the pipeline automatically. Nobody clicks a button.
- **Merge result:** for pull requests, GitHub Actions checks out a temporary merge commit (`refs/pull/N/merge`), so CI tests the branch combined with the latest main.
- **Status checks:** each job reports pass or fail back to the pull request.
- **Required checks:** a branch protection rule or ruleset on main blocks the merge button until the listed checks pass.
- **Main build:** after the merge, CI runs again on main, because another merge may have landed in between.

---

## 4. The Team Habits That Make CI Work

The tools are the easy part. These habits are what separate real CI from CI in name only.

1. **Merge at least once a day.** Break big features into small pieces that are safe to merge, even if they are not visible to users yet.
2. **Keep branches short lived.** Hours or one or two days, never weeks. This is the core of trunk based development.
3. **Hide unfinished work behind a feature flag** instead of keeping it on a branch.
4. **Every change brings its tests.** A new endpoint without tests weakens CI for everyone.
5. **Pull main often.** Rebase or merge main into your branch before you push, so surprises stay small.
6. **A red main is everyone's top priority.** Nobody merges on top of a broken build.

This is the daily rhythm Aanya now follows. It is plain Git plus the GitHub CLI.

```bash
git switch main
git pull --rebase origin main
git switch -c feat/slot-filter
git add -A
git commit -m "Filter doctor slots by clinic"
git pull --rebase origin main
git push -u origin feat/slot-filter
gh pr create --fill
```

*Start from a fresh main, commit a small change, rebase on the latest main again, push and open the pull request.*

> 💡 **Why small wins**
> 
> A pull request of 80 lines gets a real review in ten minutes, and if it breaks something, the cause is obvious. A pull request of 2,300 lines gets a tired "looks good" and hides its bugs until production.

---

## 5. A Real CI Workflow in GitHub Actions

Here is the workflow Aanya's team uses for their Node.js API. Lint and tests run in parallel, and the build runs only when both pass.

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

permissions:
  contents: read

jobs:
  lint:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 24
          cache: npm
      - run: npm ci
      - run: npm run lint

  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 24
          cache: npm
      - run: npm ci
      - run: npm test

  build:
    needs: [lint, test]
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 24
          cache: npm
      - run: npm ci
      - run: npm run build
```

*`.github/workflows/ci.yml`*

- **on:** runs on every pull request and on every push to main, so both the proposal and the result are checked.
- **concurrency:** if a developer pushes again to the same branch, the older run is cancelled. Runners stay free for the latest code.
- **cache: npm:** setup-node caches the npm download cache keyed on `package-lock.json`, which saves a minute or more per job.
- **npm ci:** installs exactly what the lock file says and fails if `package.json` and the lock file disagree. Never use `npm install` in CI.
- **needs:** the build waits for lint and test, so a failing test stops the pipeline early.

Once the jobs exist, add `lint`, `test` and `build` as required status checks on main under Settings, Rules (rulesets) or the older branch protection page. To see check results for a pull request from the terminal:

```bash
gh pr checks 482 --json name,bucket --jq '.[] | "\(.bucket)\t\(.name)"'
```

*The `bucket` field groups each check as pass, fail, pending, skipping or cancel.*

```plaintext
pass	lint
fail	test
skipping	build
```

Here the test job failed, so the build job never ran and was marked skipped. The merge button stays blocked until a new push turns `test` green.

---

## 6. Fast Feedback and a Broken Main

CI only works if people wait for it. If a run takes 40 minutes, developers merge without looking, and main breaks. Common ways to keep runs short:

| Technique | What it does | Typical saving |
|---|---|---|
| Dependency caching | Reuses downloaded packages between runs | 1 to 3 minutes per job |
| Parallel jobs | Lint, unit tests and type checks run side by side | Total time drops to the slowest job |
| Test splitting | A matrix runs the suite in several shards | Large suites drop from 30 to under 10 minutes |
| Cancel stale runs | concurrency with cancel-in-progress | Frees runners during busy hours |
| Fast tests first | Unit tests on every push, slow end to end tests later | Feedback in minutes, not after lunch |

Even with good habits, main will sometimes go red. The rule is simple: stop, then fix or revert quickly.

![What to do when main breaks, from top to bottom. CI fails on main, with an alert in the team channel, in black. Stop merging, broken main comes first, highlighted yellow. A yellow decision: can it be fixed in 10 minutes? If yes, fix forward with a small PR and CI green. If no, revert with git revert on the commit. Both paths lead to main green again, merging resumes, in black.](../images/ci-cd-continuous-integration/1796023977199-657535018.png)

*Reverting is not failure. It is the fastest way to give the whole team a working main back.*

```bash
git switch main
git pull origin main
git revert --no-edit 4e1d9ab
git push origin main
```

*Revert the breaking commit. On teams where main is protected, push the revert as a pull request instead.*

```plaintext
[main 7c2f0e1] Revert "Add appointment reminder SMS"
 2 files changed, 3 insertions(+), 41 deletions(-)
```

> **Note**
> 
> A revert creates a new commit that undoes the old one. History is kept, nothing is force pushed, and the author can fix the change on a fresh branch and merge it again.

---

## 7. Aanya's Team, Replayed Properly

Aanya proposed four changes in the retro after the failed merge, and the team tried them for one month.

1. **Branches under two days:** the slot booking rework was split into nine small pull requests behind a flag called `new_slot_engine`.
2. **CI on every pull request:** the nightly Jenkins job was replaced with the `ci.yml` above, running in about 8 minutes.
3. **Required checks:** a ruleset on main blocks merging until lint, test and build pass.
4. **Red main rule:** whoever broke main fixes it within 10 minutes or reverts.

By the end of the month, the team was merging 25 to 30 pull requests a week instead of 11 large ones a fortnight. Merge Friday disappeared because there was nothing left to merge on Friday. Main went red four times that month, and the longest it stayed red was 14 minutes. When the slot engine flag was finally switched on for all 300 clinics, there was no merge at all, just a config change.

---

## 8. Common Myths

**✅ Pros**

- Reality: CI is a habit of merging small changes daily; the server only checks them.
- Reality: feature flags let unfinished work merge safely without users seeing it.
- Reality: a fast, focused suite that people wait for beats a slow complete one nobody watches.
- Reality: a revert is a normal, safe tool that keeps main working for everyone.

**❌ Cons**

- Myth: setting up Jenkins or GitHub Actions means the team does CI.
- Myth: big features have to stay on a branch until they are finished.
- Myth: CI must run every possible test on every push.
- Myth: reverting a commit is embarrassing and should be avoided.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Long lived feature branches | Merge hell and hidden semantic conflicts | Merge small slices daily behind flags |
| npm install instead of npm ci | CI uses different versions than the lock file | Use npm ci, pip with pinned files, or mvn with locked versions |
| Merging while main is red | New changes pile on top of a broken build | Fix or revert first, then merge |
| CI runs only nightly | Problems are found hours after the cause | Run CI on every push and pull request |
| Ignoring flaky tests | People stop trusting red builds and merge anyway | Quarantine and fix flaky tests within days |

---

## 10. Interview Questions on This Topic

Interviewers use CI questions to see whether you understand the practice or only the tool.

| Question | What a strong answer includes |
|---|---|
| What is Continuous Integration? | Frequent merges to main plus automated build and test on every change |
| Why are long lived branches a problem? | Drift, merge conflicts, semantic conflicts found late |
| What does CI test on a pull request? | The merge result of the branch with the latest main |
| Main is broken. What do you do? | Stop merging, fix within minutes or revert, then resume |
| How do you keep CI fast? | Caching, parallel jobs, test splitting, cancelling stale runs |

#### A weak answer and a strong one

> CI means we use Jenkins to run our tests automatically whenever code is pushed.

> CI is the habit of merging small changes into main at least daily, with every push and pull request built and tested automatically so main always works. In my last team we kept branches under two days, used feature flags for bigger work, ran lint and tests in parallel in about 8 minutes, and made those checks required on main. If main went red, the author fixed it or reverted within ten minutes.

The strong answer covers both halves, frequency and automation, and gives numbers and rules the candidate actually followed.

---

## 11. Try This Today

Set up real CI on a free public GitHub repository in about 30 minutes.

- **Create:** a small Node.js project with `npm init -y`, one function and one test using the built in `node --test` runner.
- **Add the workflow:** copy the `ci.yml` above, keeping only the `test` job if you have no linter yet, and push it to main.
- **Protect main:** under Settings, Rules, add a ruleset for the default branch that requires a pull request and the `test` status check.
- **Break it on purpose:** open a pull request that makes the test fail and watch the merge button stay blocked.
- **Then fix it:** push a fix to the same branch, see the older run get cancelled and the new one pass, and merge.

---

## 12. Key Takeaways

- Continuous Integration is frequent merging plus automated checks; one without the other is not CI.
- Branch age is the biggest risk. Keep branches to hours or a day or two, and use feature flags for bigger work.
- On pull requests, CI tests the merge result, which catches semantic conflicts Git cannot see.
- Keep feedback under ten minutes with caching, parallel jobs and cancelled stale runs.
- A red main stops all merging until someone fixes it or reverts the change.
- Next up is **Continuous Delivery**, which takes every green build from CI and keeps it packaged, tested and ready to release at any time.
