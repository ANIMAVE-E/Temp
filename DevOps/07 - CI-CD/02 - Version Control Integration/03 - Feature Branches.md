# Feature Branches

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-feature-branches

Charvi was a backend developer at a food delivery company in Kolkata that handled about 40,000 orders a day. The product team wanted *group ordering*, where friends add dishes to one shared cart. Charvi created a branch called `group-order` in the first week of August and started building.

Six weeks later the branch held 37 commits and changed 64 files. In the same six weeks, `main` had moved ahead by 210 commits, including a rewrite of the coupon code. When Charvi finally opened the pull request, Git reported 41 conflicts. Two developers spent two days resolving them, and the reviewer approved a 2,300 line diff after skimming it, because nobody can truly review that much code. It was merged on a Friday evening. Coupons stopped applying at checkout for 25 minutes, and about 1,100 orders failed before the team rolled back.

Nothing was wrong with the idea of a branch. The branch was simply too big and too old. This lesson is about using feature branches the way they work best: small, short lived and checked by CI before they touch `main`.

![Map of this topic. A black header node, Feature Branches, points to six parts. What one is: short, one change. The lifecycle, from create to delete. Staying current: rebase or merge main. CI on branches: checks before merge. Splitting big work with slices and flags. And interview questions, what they really ask.](../images/ci-cd-feature-branches/1796034328284-887243916.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Feature Branch Actually Is

> 💡 **In one line**
> 
> A feature branch is a short lived branch created from main to hold one focused change, such as a feature slice or a bug fix, which runs through CI and review in a pull request and is merged back and deleted, ideally within a day or two.

The branch gives you a private place to work. You can commit half finished code, push it to back it up and let CI test it, all without touching the branch the rest of the team deploys from.

Feature branches are not a strategy on their own. Trunk-based development, GitHub Flow and Git Flow all use them. What changes between strategies is where the branch starts and how long it is allowed to live. The previous topic covered choosing that strategy. This one is about the branch itself.

> The cost of a branch grows with its age. A one day branch is cheap. A six week branch is a project of its own.

---

## 2. The Lifecycle of a Feature Branch

Every healthy feature branch follows the same six steps, and the whole loop should fit inside one or two working days.

![Lifecycle of a feature branch in two rows. Top row: branch from main after a fresh pull, make small commits and push early, then open a pull request where CI checks run, highlighted in yellow. Bottom row: review with green checks and an approval, merge to main within two days, highlighted in yellow, and finally delete the branch so nothing is left behind, shown in black.](../images/ci-cd-feature-branches/1796034329283-723651989.png)

*Short loops keep conflicts small and reviews honest.*

The two numbers that matter most are **age** and **size**. You can measure both for any branch.

```bash
git fetch origin
git rev-list --left-right --count origin/main...group-order
git diff --shortstat origin/main...group-order
```

*The first command counts commits on main that the branch lacks (left) and commits on the branch (right). The second sizes the change since the branch split from main.*

On Charvi's old branch it printed this; your numbers will differ.

```plaintext
210	37
 64 files changed, 2311 insertions(+), 418 deletions(-)
```

Main was 210 commits ahead, and the branch carried 37 commits and about 2,700 changed lines. Either number alone is a warning. Together they explain the 41 conflicts.

---

## 3. Creating and Naming a Branch

Always start from a fresh `main`. Branching from a stale copy means your branch begins life already behind.

```bash
git switch main
git pull --ff-only
git switch -c feature/ORD-412-group-cart-table
git push -u origin feature/ORD-412-group-cart-table
```

*`--ff-only` refuses to create a surprise merge commit on your local main. `-u` links the local branch to the remote one, so later pushes need no arguments.*

```plaintext
Switched to a new branch 'feature/ORD-412-group-cart-table'
To github.com:dishdash/order-service.git
 * [new branch]      feature/ORD-412-group-cart-table -> feature/ORD-412-group-cart-table
branch 'feature/ORD-412-group-cart-table' set up to track 'origin/feature/ORD-412-group-cart-table'.
```

`git switch` has been the recommended way to change branches since Git 2.23. You will still see `git checkout -b` in older guides, and it does the same job.

A naming convention makes branches easy to filter in CI, in the GitHub branch list and in chat. Most teams use a type prefix, a ticket ID and a few words.

| Prefix | Used for | Example |
|---|---|---|
| `feature/` | New behaviour or a slice of it | `feature/ORD-412-group-cart-table` |
| `fix/` | A bug fix | `fix/ORD-398-tip-rounding` |
| `chore/` | Tooling, dependencies, CI changes | `chore/bump-python-3.12` |
| `docs/` | Documentation only | `docs/runbook-refunds` |
| `spike/` | Throwaway experiments, never merged | `spike/redis-cart-cache` |

Keep names lowercase with hyphens and no spaces. Including the ticket ID lets tools like Jira link the branch to the ticket automatically.

---

## 4. Keeping a Branch Up to Date

While you work, `main` keeps moving. Pulling those changes into your branch every day turns one big conflict at the end into small ones you can fix in a minute. There are two ways to do it.

```bash
git fetch origin
git rebase origin/main
git push --force-with-lease
```

*Rebase replays your commits on top of the latest main. Because the commit IDs change, the push must be forced, and `--force-with-lease` refuses if someone else pushed to the branch in the meantime.*

```plaintext
Successfully rebased and updated refs/heads/feature/ORD-412-group-cart-table.
To github.com:dishdash/order-service.git
 + bdc7466...bc1ba77 feature/ORD-412-group-cart-table -> feature/ORD-412-group-cart-table (forced update)
```

|  | Rebase onto main | Merge main into the branch |
|---|---|---|
| Command | `git rebase origin/main` | `git merge origin/main` |
| History | Straight line, as if you started today | Extra merge commits in the branch |
| Push afterwards | Needs `--force-with-lease` | Normal push |
| Safe on a shared branch | Only if everyone agrees | Yes |
| Conflicts | Resolved commit by commit | Resolved once |

A simple rule works for most teams: rebase branches only you push to, and merge `main` into branches that several people share. Never rebase `main` itself.

---

## 5. CI on Feature Branches

A feature branch is only useful if CI tells you it is safe before you merge. Charvi's team runs a fast check on every pull request into `main`.

```yaml
name: pr-checks

on:
  pull_request:
    branches:
      - main

concurrency:
  group: pr-${{ github.event.pull_request.number }}
  cancel-in-progress: true

jobs:
  checks:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: ruff check .
      - run: pytest -q
```

*Saved as `.github/workflows/pr-checks.yml`.*

- **`pull_request`:** runs on the merge result of the branch and `main`, so the tests see the code as it will look after merging.
- **`concurrency` with `cancel-in-progress`:** if you push three times in five minutes, only the newest run continues. This saves runner minutes on busy branches.
- **`timeout-minutes: 15`:** a stuck test cannot hold a runner for the default six hours.
- **No deploy job:** feature branches are checked, not deployed to shared environments. Deployment happens after merge.

> **Note**
> 
> Some teams also spin up a short lived preview environment per pull request, for example with Vercel previews or a temporary Kubernetes namespace. That is useful for UI review, but the merge gate should still be the automated checks.

---

## 6. Splitting Big Work: Charvi's Group Order, Replayed

Group ordering could never be finished in two days. The answer is not one long branch. It is several short branches, each one safe to merge, with unfinished parts hidden behind a **feature flag**.

![Splitting a big feature, from top to bottom. A black node, group order feature of about 2,300 lines, leads to slice 1, the table and the flag, switched off. Then slice 2, the cart API behind the flag. Then slice 3, the app screens behind the flag. Then a yellow step, flag on for 5% of users while watching errors. Finally a black node, flag on for everyone, with no big merge day.](../images/ci-cd-feature-branches/1796034330332-562368730.png)

*Each slice is its own feature branch, merged within a day or two, while the flag keeps users from seeing half built work.*

The flag itself can be very simple. This is the first version Charvi merged in slice 1.

```python
import os


def group_order_enabled(user_id: int) -> bool:
    if os.environ.get("GROUP_ORDER_ENABLED") != "true":
        return False
    rollout = int(os.environ.get("GROUP_ORDER_PERCENT", "0"))
    return user_id % 100 < rollout
```

*Off by default. Setting the percentage turns it on for a slice of users without a deploy of new code.*

1. **Slice 1, day 1 and 2:** the `group_carts` table and the flag, off for everyone. Diff of about 180 lines.
2. **Slice 2, day 3 and 4:** the cart API, only reachable when the flag is on. About 400 lines with tests.
3. **Slice 3, day 5 to 7:** the app screens, split into two branches of about 300 lines each.
4. **Rollout:** set `GROUP_ORDER_PERCENT=5`, watch error rates and checkout success for a day, then raise it step by step.
5. **Clean up:** once at 100%, remove the flag in one last small branch.

> 💡 **What changed**
> 
> The feature was the same size, about 2,300 lines. But it reached main in six pull requests of 150 to 400 lines, each reviewed properly and each tested against the latest coupon code. There was never a day with 41 conflicts, and when a bug in the cart API appeared at 5%, the fix was a one line branch merged in 40 minutes.

---

## 7. Cleaning Up Merged Branches

Old branches clutter the branch list, confuse CI filters and make it hard to see what is still in progress. Turn on automatic deletion on GitHub first.

```bash
gh repo edit dishdash/order-service --delete-branch-on-merge
```

*After this, GitHub deletes the remote branch as soon as its pull request is merged.*

Your laptop still keeps the local copies. This script removes local branches whose remote branch is gone. It uses `-D` because squash merged branches never look merged to `git branch --merged`.

```bash
#!/usr/bin/env bash
set -euo pipefail

git switch main
git pull --ff-only
git fetch --prune

git branch -vv | awk '/: gone]/{print $1}' | while read -r branch; do
  git branch -D "$branch"
done
```

*Saved as `cleanup-branches.sh`. It only deletes branches whose upstream was removed on the remote.*

```plaintext
Already on 'main'
Your branch is up to date with 'origin/main'.
Already up to date.
Deleted branch feature/ORD-412-group-cart-table (was bc1ba77).
Deleted branch fix/ORD-398-tip-rounding (was 72e9987).
```

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: a branch should hold a slice that can merge in a day or two, not a whole feature.
- Reality: feature flags let unfinished work sit safely in main.
- Reality: daily rebasing or merging of main keeps conflicts tiny.
- Reality: CI on the pull request catches problems before they reach main.

**❌ Cons**

- Myth: one feature means one branch, however long it takes.
- Myth: code on main must always be finished and visible to users.
- Myth: you should sync with main only once, just before merging.
- Myth: tests on main after merging are enough.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Branching from a stale local main | The branch starts behind and conflicts early | Run `git pull --ff-only` on main first |
| Keeping a branch open for weeks | Huge conflicts and a diff nobody can review | Split into slices of a day or two behind a flag |
| Using `git push --force` after a rebase | Can wipe a teammate's commits on the branch | Use `--force-with-lease` |
| Mixing unrelated changes in one branch | Review is slow and revert removes too much | One focused change per branch |
| Never deleting merged branches | Hundreds of stale branches confuse everyone | Enable delete on merge and prune locally |

---

## 10. Interview Questions on This Topic

These come up when interviewers want to see whether you understand integration, not just Git commands.

| Question | What a strong answer includes |
|---|---|
| What is a feature branch? | Short lived branch from main for one change, checked by CI in a pull request, merged and deleted |
| How long should one live? | Ideally a day or two; age and size both raise merge risk |
| Rebase or merge main into your branch? | Rebase for solo branches with force with lease, merge for shared ones |
| How do you ship a feature that takes weeks? | Slices behind a feature flag, gradual rollout, remove the flag after |
| What runs in CI for a feature branch? | Lint, unit tests, maybe a preview; no shared deploy until merge |

#### A weak answer and a strong one

> A feature branch is where you build a feature. When the feature is done you merge it into main.

> A feature branch is a short lived branch from main for one focused change. CI runs on its pull request, and it merges within a day or two. Big features go in as slices behind a flag. On my last team, a six week branch hit 41 conflicts and broke checkout, so we moved to small slices and rolled out at 5% first.

The weak answer is not wrong. It just ignores age, size and CI, which are exactly what the interviewer is testing.

---

## 11. Try This Today

Practise the full loop in about 30 minutes on a free GitHub repository.

- **Set up:** create a small Python repository with one function, one pytest test and the `pr-checks` workflow from section 5.
- **Branch:** create `feature/add-discount` from a fresh main and add a function behind an environment variable flag.
- **Move main:** on GitHub, edit a different file directly on main to simulate a teammate.
- **Sync:** run `git fetch origin` and `git rebase origin/main`, then push with `--force-with-lease`.
- **Finish:** open a pull request, wait for green checks, merge it, then run the cleanup script and confirm the branch is gone.

---

## 12. Key Takeaways

- A feature branch holds one focused change and should merge within a day or two.
- Measure branch health with commits behind main and lines changed.
- Sync with main daily: rebase solo branches, merge main into shared ones.
- CI checks every pull request before merge; feature branches are not deployed to shared environments.
- Big features ship as small slices behind a feature flag.
- Next up is **Git Flow**, which shows a structured model built around develop, release and hotfix branches for teams that ship versioned releases.
