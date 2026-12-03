# Git Workflow

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-git-workflow

Vanya was a backend developer at a hyperlocal delivery startup in Hyderabad who had recently moved into the platform team. Fourteen developers worked on one dispatch API, and every one of them pushed straight to `main`. A GitHub Actions workflow deployed `main` to staging on every push, and a second workflow ran tests on every push to every branch.

In one bad week, three things happened. A half finished pricing change landed on `main` and broke staging for two days, so QA could not test anything else. Someone ran `git push --force` after a messy rebase and wiped three commits from a teammate. And the finance team asked why GitHub Actions minutes had crossed the monthly free quota by the 18th: the test workflow was running about 120 times a day, often on branches nobody would ever merge. The engineering manager asked Vanya to fix it by Monday.

The fix was not a new tool. It was a **git workflow**: a short, written agreement on how code moves from a laptop to `main`, and how each step lines up with the pipeline. This module is about version control and CI/CD together, and it starts here.

![Map of this topic. At the top is Git Workflow. Below it are six parts: what a workflow is, the team's agreed path. The daily loop, branch, commit, push, merge. Commits CI can use, small and clearly named. Wiring it to CI, events, triggers and ci.yml. Protecting main, required checks and reviews. And interview questions, what they really ask.](../images/ci-cd-git-workflow/1796033949992-352751371.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Git Workflow Is

> 💡 **In one line**
> 
> A git workflow is the agreed set of steps a team follows to branch, commit, review and merge code, and because every pipeline is triggered by a git event, it also decides when CI runs, what it checks and what gets deployed.

Git itself does not care how you use it. You can commit straight to `main`, keep branches for months or force push whenever you like. A workflow adds rules on top, such as:

- Where new work starts, usually a fresh branch from an up to date `main`.
- How branches are named, for example `feat/`, `fix/` and `chore/` prefixes.
- How commits are written: small, one idea each, with a clear message.
- How code reaches `main`: only through a pull request with green checks and a review.
- What happens after merge: the pipeline builds, tests and deploys.

The exact branching model, such as Git Flow or trunk based development, is covered in the next few topics. Here we focus on the everyday loop and how it plugs into CI/CD.

---

## 2. Why CI/CD Depends on Your Git Workflow

A pipeline never starts on its own. Something in git happens first, and the CI system reacts. That means your git habits directly shape cost, speed and safety.

| Git action | Event the CI system sees | What a sensible pipeline does |
|---|---|---|
| Push to a feature branch | push on that branch | Usually nothing, to save minutes |
| Open or update a pull request | pull_request (opened, synchronize) | Lint and test the change |
| Merge a pull request | push on main | Test again, then deploy to staging |
| Push a tag like v2.4.0 | push with a tag ref | Build a release and deploy to production |
| Force push to main | push that rewrites history | Should be blocked by branch protection |

In Vanya's old setup, every push on every branch ran the full test suite, and pushes to `main` deployed without any check. Both problems came from the workflow, not from GitHub Actions.

---

## 3. The Daily Loop, Step by Step

This is the loop Vanya wrote down for the team. Each developer follows it for every change, big or small.

![The daily git loop in two rows. First row: update main with git pull --ff-only. Create a branch with git switch -c. Commit small, one idea per commit, highlighted in yellow. Second row: push and open a PR with git push and gh pr create. Checks and review, lint, test and one approval, highlighted in yellow. Final outcome in black: merge to main, and staging deploys itself.](../images/ci-cd-git-workflow/1796033950940-83497586.png)

*The same six steps for every change. CI runs at the pull request and again after the merge.*

```bash
git switch main
git pull --ff-only
git switch -c feat/rider-eta
git add src/eta.js test/eta.test.js
git commit -m "feat: show rider ETA on the order page"
git push -u origin feat/rider-eta
```

*Start from the latest `main`, work on a named branch, then push it.*

- **git pull --ff-only:** updates `main` only if it can fast forward, so you never create an accidental merge commit on your local `main`.
- **git switch -c:** creates and switches to a new branch. It is the modern form of `git checkout -b`.
- **git add with paths:** stages only the files you mean to commit, instead of everything with `git add .`.
- **git push -u:** pushes the branch and sets its upstream, so later you can just type `git push`.

The push prints something like this; object counts and the repository name will differ.

```plaintext
Enumerating objects: 9, done.
Counting objects: 100% (9/9), done.
Delta compression using up to 8 threads
Compressing objects: 100% (5/5), done.
Writing objects: 100% (5/5), 1.02 KiB | 1.02 MiB/s, done.
Total 5 (delta 3), reused 0 (delta 0), pack-reused 0
remote: Resolving deltas: 100% (3/3), completed with 3 local objects.
remote:
remote: Create a pull request for 'feat/rider-eta' on GitHub by visiting:
remote:      https://github.com/your-org/dispatch-api/pull/new/feat/rider-eta
remote:
To github.com:your-org/dispatch-api.git
 * [new branch]      feat/rider-eta -> feat/rider-eta
branch 'feat/rider-eta' set up to track 'origin/feat/rider-eta'.
```

Next, open the pull request and wait for the checks, all from the terminal with the GitHub CLI.

```bash
gh pr create --base main --title "feat: show rider ETA on the order page" --body "Closes #412"
gh pr checks --watch
```

*`Closes #412` links the issue and closes it when the pull request merges. `--watch` waits until all checks finish.*

```plaintext
All checks were successful
0 cancelled, 0 failing, 2 successful, 0 skipped, and 0 pending checks

   NAME         DESCRIPTION  ELAPSED  URL
✓  ci/lint (pull_request)        38s      https://github.com/your-org/dispatch-api/actions/runs/13502288114/job/37725190031
✓  ci/test (pull_request)        2m11s    https://github.com/your-org/dispatch-api/actions/runs/13502288114/job/37725190107
```

After a teammate approves, the author merges and cleans up in one command.

```bash
gh pr merge --squash --delete-branch
```

*Squash merge turns the branch into one commit on `main` and deletes the branch locally and on GitHub.*

---

## 4. Writing Commits the Pipeline Can Use

Commits are not just a backup. They are what CI tests, what reviewers read and what you search during an incident. Vanya's team agreed on two rules: keep commits small, and start every message with a type.

| Prefix | Use it for | Example |
|---|---|---|
| feat: | A new feature for users | feat: show rider ETA on the order page |
| fix: | A bug fix | fix: retry rider location fetch on timeout |
| chore: | Tooling, dependencies, housekeeping | chore: bump express to 4.21.2 |
| docs: | Documentation only | docs: add local setup steps to README |
| test: | Adding or fixing tests | test: cover ETA when rider is offline |

These prefixes follow the **Conventional Commits** format. Later in the course, tools can read them to generate changelogs and version numbers. Here is `main` a week after the change:

```bash
git log --oneline -4
```

```plaintext
8c41f2e (HEAD -> main, origin/main) feat: show rider ETA on the order page (#415)
51ad903 fix: retry rider location fetch on timeout (#414)
e07b6c2 chore: bump express to 4.21.2 (#413)
b9f03d1 docs: add local setup steps to README (#411)
```

Every line is one reviewed pull request. If staging breaks after `8c41f2e`, the team knows exactly which change to look at and can undo it with `git revert 8c41f2e`.

---

## 5. Wiring the Workflow to the Pipeline

With the loop agreed, Vanya replaced the two old workflows with one file at `.github/workflows/ci.yml`. It passes `actionlint`.

```yaml
name: ci

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint

  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test

  deploy-staging:
    needs: [lint, test]
    if: github.event_name == 'push'
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh staging
```

*One workflow, three jobs. Feature branch pushes without a pull request trigger nothing.*

- **on.pull_request:** runs lint and test when a pull request targeting `main` is opened, updated with new commits or reopened.
- **on.push to main:** runs after a merge, because merging a pull request is a push to `main`.
- **concurrency:** groups runs by ref. For pull requests, a new push cancels the older run that is now out of date. On `main`, runs are never cancelled, so a deploy is not cut off halfway.
- **npm ci:** installs exactly what `package-lock.json` says, which makes builds repeatable.
- **deploy-staging:** runs only on the push to `main`, and only if both `lint` and `test` pass.

![How git events map to the pipeline. At the top in black is the git event, what just happened. A push to a feature branch, shown in grey, triggers no run and saves minutes. A pull request to main, in yellow, runs lint and test. That leads to branch protection, in yellow, which blocks the merge until checks are green. Then merge to main, which is a push event on main. Final outcome in black: staging deploy, only after lint and test pass.](../images/ci-cd-git-workflow/1796033953510-483959699.png)

*Each git event has one clear job in the pipeline. Nothing reaches staging without passing checks.*

---

## 6. Protecting main

A workflow written in a document is only a promise. Branch protection makes GitHub enforce it. Vanya saved these settings as `protection.json`.

```json
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["lint", "test"]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "dismiss_stale_reviews": true
  },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
```

*The check names `lint` and `test` are the job names from ci.yml.*

```bash
gh api -X PUT repos/your-org/dispatch-api/branches/main/protection --input protection.json
```

*Applies the rules through the GitHub REST API. It needs admin rights on the repository. The same options are in Settings, under Branches or Rulesets.*

- **strict: true:** the branch must be up to date with `main` before merging, so tests run against the latest code.
- **enforce_admins:** admins follow the same rules. No one can skip the checks in a hurry.
- **dismiss_stale_reviews:** a new push after approval needs a fresh review.
- **allow_force_pushes: false:** nobody can rewrite `main` history again.

> **Note**
> 
> Newer GitHub repositories can use **rulesets** instead of classic branch protection. They cover the same ideas, such as required checks, reviews and blocked force pushes, and can apply to many branches or repositories at once.

---

## 7. Vanya's Team, One Month Later

Vanya shared a one page workflow, applied the protection rules and walked the team through it in a 30 minute call. A month later the numbers looked very different.

|  | Before | After |
|---|---|---|
| CI runs per day | About 120 | About 35 |
| Actions minutes | Free quota crossed by the 18th | About 60% of the quota used |
| Staging broken by unfinished work | 2 days in one week | None in the month |
| Lost commits from force push | 3 in one week | Blocked by protection |
| Time to find a bad change | Hours of reading mixed commits | One squash commit per pull request |

1. Write the workflow on one page: branch names, commit style, pull request rules.
2. Trigger tests on pull requests and on `main`, not on every branch push.
3. Cancel outdated pull request runs with a concurrency group.
4. Protect `main` with required checks, one review and no force pushes.
5. Deploy to staging only from `main`, after checks pass.
6. Review the workflow every few months as the team grows.

> 💡 **What changed**
> 
> The code and the tools stayed the same. What changed was the agreement about how code moves, and GitHub enforcing it. Unfinished work stayed on branches, every change was tested before merge, and the pipeline ran only when there was something worth checking.

---

## 8. Common Myths

**✅ Pros**

- Reality: a small team gains a lot from a simple branch and pull request flow.
- Reality: branch protection is a safety net that also protects senior engineers from mistakes.
- Reality: short lived branches merged within a day or two keep conflicts small.
- Reality: running CI on pull requests and main covers what matters at lower cost.

**❌ Cons**

- Myth: git workflows are only for big teams.
- Myth: protecting main means the team does not trust its developers.
- Myth: feature branches always lead to painful merge conflicts.
- Myth: CI must run on every push to every branch to be safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pushing straight to main | Untested work deploys to staging | Merge only through a pull request with checks |
| Branching from an old main | Big conflicts and stale test results | Run git pull --ff-only before creating a branch |
| git add . before every commit | Logs, secrets or junk get committed | Stage specific files and keep a good .gitignore |
| Force pushing a shared branch | Teammates lose commits | Use git push --force-with-lease only on your own branch |
| Huge pull requests | Slow reviews and hard to find bugs | Keep each pull request to one change |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you connect everyday git habits to pipeline behaviour.

| Question | What a strong answer includes |
|---|---|
| What is a git workflow? | An agreed path for branching, committing, reviewing and merging, enforced by tooling |
| How does git trigger a pipeline? | Events such as push, pull_request and tags, filtered by branch |
| What is branch protection? | Required checks, required reviews, no force push, applied to main |
| Why not run CI on every branch push? | Wasted minutes; pull requests and main cover what will be merged |
| force vs force-with-lease? | force-with-lease refuses if the remote moved, so it will not overwrite others' work |

#### A weak answer and a strong one

> We create a branch, push it and merge it into main, and then Jenkins or GitHub Actions runs.

> Every change starts on a short lived branch from an up to date main. Opening a pull request runs lint and test, and branch protection blocks the merge until both are green and one reviewer approves. Merging is a push to main, which runs the checks again and deploys to staging. On my last team this cut CI runs from about 120 a day to 35 and stopped broken work reaching staging.

The strong answer names the events, explains what protects `main` and gives a real result.

---

## 11. Try This Today

Set up the whole loop on a free public GitHub repository in about 40 minutes.

- **Create a repo:** a small Node.js project with `npm run lint` and `npm test` scripts, even if each test is trivial.
- **Add ci.yml:** copy the workflow from this lesson, drop the deploy job and push it to `main`.
- **Protect main:** in Settings, add a rule or ruleset for `main` that requires the `lint` and `test` checks and blocks force pushes.
- **Run the loop:** create `feat/hello`, commit a change, push it, open a pull request with `gh pr create` and watch `gh pr checks --watch`.
- **Break it:** push a failing test to the same branch and confirm the merge button is blocked.

---

## 12. Key Takeaways

- A git workflow is the team's agreed path from branch to merge, and it decides when pipelines run.
- Start every change from an up to date main on a short lived, clearly named branch.
- Run CI on pull requests and on main, not on every push to every branch.
- Branch protection turns the written workflow into rules GitHub enforces.
- Small commits with clear prefixes make reviews, reverts and incidents easier.
- Next up is **Branching Strategy**, which compares the main ways teams organise branches and how to pick one for your team.
