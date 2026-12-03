# Trunk-Based Development

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-trunk-based-development

Rohan was a senior developer at a payroll software company in Bengaluru. Eleven developers worked on one product, and each feature lived on its own branch for two or three weeks. The last week of every month was called *merge week*. Everybody merged into `develop`, fixed conflicts, then hoped the payroll run for 140 client companies would still work on the 1st.

In October, merge week went badly. Four big branches came together with 37 conflicts, and two engineers spent a day and a half resolving them. One wrong resolution silently dropped a change to the PF deduction rule. Nobody noticed until payslips for about 600 employees at one client showed the wrong take home amount, and the client's HR team spent a weekend sending corrections.

When the CTO asked how to stop this, Rohan's answer was not more careful merging. It was merging so often that there was nothing big left to merge. That idea has a name: trunk-based development.

![Map of this topic. A black header node, Trunk-Based Development, points to six parts. The core rules: merge to main daily. Feature flags: hide unfinished work. Fast CI gate: merge queue and short builds. Release from trunk: fix first, then cherry-pick. Versus Git Flow: Rohan's merge week. And interview questions, what they really ask.](../images/ci-cd-trunk-based-development/1796024149151-439873063.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Trunk-Based Development Actually Is

> 💡 **In one line**
> 
> Trunk-based development is a way of working where every developer integrates small changes into one shared branch, the trunk (usually `main`), at least once a day, and that branch is always kept in a releasable state.

The word *trunk* comes from older version control systems where the main line was literally called trunk. In Git it is simply `main`. There is no long lived `develop` branch and no feature branch that runs for weeks.

Most teams today do **scaled** trunk-based development: developers still open short lived branches and pull requests, but those branches last hours or a day or two, not weeks. Very small teams sometimes commit straight to `main`. Both count, as long as integration happens daily.

This is what continuous integration meant from the start. The DORA research programme lists trunk-based development as one of the capabilities linked to better software delivery, describing it as very few active branches that live for less than a day before merging.

---

## 2. The Rules That Make It Work

| Rule | Why it matters |
|---|---|
| Merge into `main` at least once a day | Conflicts stay small because nobody drifts far from main |
| Keep branches short, a day or two at most | Reviews stay quick and the diff stays readable |
| `main` must always build and pass tests | Anyone can release at any time |
| Unfinished features hide behind flags | You can merge code that is not ready for users |
| CI on every pull request finishes in about 10 minutes | Slow checks push people back to big batches |
| A broken `main` is fixed or reverted first | Everyone else is blocked until it is green |

> **Note**
> 
> The hardest rule is not technical. It is agreeing that "my feature is not finished" is no longer a reason to keep code on a branch. The flag handles unfinished work, not the branch.

---

## 3. A Day in Trunk-Based Development

![Daily flow in two rows. Top row: pull latest main to start the morning fresh, then a short branch with a few hours of work, then a pull request with a small diff where CI runs, highlighted in yellow. Bottom row: merge to main through the merge queue, in yellow, then deploy from main with the new code behind a flag, in black.](../images/ci-cd-trunk-based-development/1796024151781-857355713.png)

*Work leaves a developer's laptop within hours, not weeks.*

Here is Rohan's flow for one slice of a new payslip PDF feature. It uses Git and the GitHub CLI.

```bash
git switch main
git pull --rebase
git switch -c rohan/payslip-pdf-template
git add src/payslip/template.py tests/test_template.py
git commit -m "feat: add payslip PDF template behind flag"
git fetch origin
git rebase origin/main
git push -u origin rohan/payslip-pdf-template
gh pr create --base main --fill
```

*Start from fresh main, make one small change with its test, rebase on the latest main, push and open a pull request.*

`gh pr create --fill` uses the commit message as the pull request title and body. After review and green CI the branch is merged and deleted, usually the same day.

#### How long do your branches live?

A quick way to see whether a team really works on trunk is to look at branch age. This script lists remote branches older than a given number of days.

```bash
#!/usr/bin/env bash
set -euo pipefail

max_days="${1:-2}"
now=$(date +%s)

git fetch --prune --quiet origin
git for-each-ref --format='%(committerdate:unix) %(refname:short)' refs/remotes/origin |
  while read -r ts ref; do
    if [ "$ref" = "origin/main" ] || [ "$ref" = "origin" ]; then
      continue
    fi
    age=$(( (now - ts) / 86400 ))
    if [ "$age" -gt "$max_days" ]; then
      echo "STALE ${age}d $ref"
    fi
  done
```

*stale-branches.sh. `origin` on its own is how `refs/remotes/origin/HEAD` shows up, so it is skipped with `main`.*

Run on Rohan's repository before the change, it printed this; your branch names will differ.

```plaintext
$ ./stale-branches.sh 2
STALE 19d origin/feature/pf-rules-2026
STALE 16d origin/feature/bulk-payslip-export
STALE 12d origin/feature/tds-regime-switch
STALE 9d origin/feature/attendance-sync
```

---

## 4. Hiding Unfinished Work With Feature Flags

If code reaches `main` every day, some of it will belong to features that are not finished. A **feature flag** is a runtime switch that decides whether users see that code. The code is deployed but turned off.

```python
import os
import zlib


def flag_enabled(name: str, company_id: str, rollout_percent: int = 0) -> bool:
    override = os.environ.get(f"FLAG_{name.upper()}")
    if override == "on":
        return True
    if override == "off":
        return False
    bucket = zlib.crc32(f"{name}:{company_id}".encode()) % 100
    return bucket < rollout_percent


def render_payslip(company_id: str, data: dict) -> bytes:
    if flag_enabled("payslip_pdf_v2", company_id, rollout_percent=10):
        return render_v2(data)
    return render_v1(data)
```

*flags.py. An environment override for testing, and a stable 10% rollout by company. `render_v1` and `render_v2` live elsewhere in the app.*

- **Stable buckets:** `zlib.crc32` gives the same bucket for the same company on every server, so one company does not flip between old and new payslips. Python's built in `hash()` would not, because it changes between processes.
- **Kill switch:** setting `FLAG_PAYSLIP_PDF_V2=off` turns the feature off without a deploy of new code.
- **Clean up:** once the rollout reaches 100% and is stable, delete the flag and the old path. Old flags pile up into confusing code.

Many teams use a flag service such as LaunchDarkly, Unleash, Flagsmith or AWS AppConfig instead of hand written code. The idea is the same.

#### Branch by abstraction

For big internal changes, like replacing the PDF library, flags are combined with **branch by abstraction**: add an interface in front of the old code, build the new implementation behind the same interface in small merges, switch over with a flag, then delete the old implementation. Every step is a small, safe commit to `main`.

---

## 5. The CI Pipeline Trunk-Based Needs

When eleven people merge several times a day, two pull requests that each pass on their own can still break `main` together. GitHub's **merge queue** solves this by testing each pull request on top of the latest `main` plus the pull requests ahead of it, and merging only if that combination passes. The workflow listens for the `merge_group` event.

```yaml
name: trunk-ci

on:
  pull_request:
    branches: [main]
  merge_group:
  push:
    branches: [main]

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

jobs:
  test:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: python -m pytest -q -n auto

  deploy:
    needs: test
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh production
```

*.github/workflows/trunk-ci.yml*

- **merge_group:** runs the same tests inside the merge queue. Without this trigger the required check never reports and queued pull requests wait forever.
- **concurrency:** cancels older runs for the same pull request when a new commit is pushed, but never cancels runs on `main`.
- **timeout-minutes and -n auto:** keep the build short. `-n auto` comes from the pytest-xdist plugin and runs tests in parallel across CPU cores.
- **deploy:** runs only for pushes to `main`, so every merge is a release candidate that goes out automatically.

> 💡 **Speed is a feature**
> 
> If CI takes 45 minutes, people stop merging small changes and start batching. Keeping the pull request check near 10 minutes is what keeps trunk-based development alive.

---

## 6. Releasing From Trunk

Many web teams deploy every merge straight from `main`. Teams with a release train, like a weekly mobile build or a monthly payroll cut off, can still be trunk-based: they cut a short lived release branch from `main`. The rule that matters is that fixes go to `main` first and are copied to the release branch, never the other way round.

![Release from trunk, top to bottom. main, always releasable, in yellow, has two paths. One goes to release/2026.11.3, cut from main with no new work. The other goes to bug fixed on main first, with a test. Both lead to cherry-pick the fix with git cherry-pick -x, in yellow. The final black node is patched release ships, and main already has the fix.](../images/ci-cd-trunk-based-development/1796024152848-547961611.png)

*Fix on trunk, then copy to the release. The fix can never be forgotten in main.*

```bash
git switch -c release/2026.11.3 main
git push -u origin release/2026.11.3
git switch main
git pull --rebase
git log --oneline -1
git switch release/2026.11.3
git cherry-pick -x 4e1b2c7
git push origin release/2026.11.3
```

*Cut the release, land the fix on main through a normal pull request, then cherry-pick it. `-x` adds "cherry picked from commit" to the message so you can trace it.*

```plaintext
4e1b2c7 (HEAD -> main, origin/main) fix: round PF deduction to nearest rupee
[release/2026.11.3 a90d3f1] fix: round PF deduction to nearest rupee
 Date: Tue Nov 24 15:42:10 2026 +0530
 2 files changed, 18 insertions(+), 3 deletions(-)
```

The first line is from `git log --oneline -1` on `main`; the rest is what `git cherry-pick` prints. Release branches are deleted after the release is superseded, and nobody commits new features to them.

---

## 7. Trunk-Based Compared With Other Models

|  | Trunk-based | Git Flow | Long feature branches |
|---|---|---|---|
| Long lived branches | `main` only | `main` and `develop` | `main` plus one per feature |
| Branch life | Hours to a day or two | Days to weeks for features | Weeks to months |
| Unfinished work | Merged behind flags | Stays on feature branches | Stays on branches |
| Merge pain | Small and constant | Medium, at release time | Large, at the end |
| Release style | Any commit on main, or a short release branch | Release and hotfix branches | Whenever a branch lands |
| Needs | Fast CI, good tests, flags | Release management discipline | Luck |

**✅ Pros**

- Reality: pull requests and code review fit trunk-based work; the branches just stay short.
- Reality: flags let unfinished features sit in main safely, switched off for users.
- Reality: short release branches cut from main are a normal part of trunk-based work.
- Reality: small daily merges usually mean fewer and smaller production incidents.

**❌ Cons**

- Myth: trunk-based development means no code review because everyone pushes to main.
- Myth: you can only merge a feature once it is completely finished.
- Myth: trunk-based teams can never have release branches.
- Myth: merging every day makes production less stable.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling a two week branch trunk-based | Same merge pain with a new name | Split work so each branch merges within a day or two |
| Merging without fast, reliable tests | `main` breaks and blocks everyone | Required checks, about 10 minutes, flaky tests fixed or quarantined |
| Never removing old flags | Dead code paths and confusing behaviour | Give every flag an owner and a removal date |
| Fixing a bug only on the release branch | The bug comes back in the next release | Fix on main first, then cherry-pick |
| Leaving `main` red for hours | People pile changes on a broken base | Revert first, investigate after |
| Using `hash()` for rollout buckets in Python | Users flip between old and new behaviour | Use a stable hash like crc32 or a flag service |

---

## 9. Interview Questions on This Topic

Expect a comparison with Git Flow and at least one question on how unfinished work stays hidden.

| Question | What a strong answer includes |
|---|---|
| What is trunk-based development? | Everyone integrates into main at least daily, branches live hours to a day or two, main stays releasable |
| How do you merge a feature that is not finished? | Feature flags, branch by abstraction, small slices |
| How do you stop two green PRs breaking main together? | A merge queue that tests each PR on top of latest main |
| How do hotfixes work in trunk-based? | Fix on main with a test, cherry-pick to the release branch if one exists |
| What does a team need before switching? | Fast CI, good automated tests, a flag system, a revert first culture |

#### A weak answer and a strong one

> Trunk-based development means everybody pushes directly to the main branch.

> It means everyone integrates into main at least once a day, usually through short pull requests that live a few hours. Main must stay releasable, so unfinished features go behind flags and a merge queue tests each change on top of the latest main. Releases come straight from main or from a short release branch, and fixes land on main first and get cherry-picked. At my last team this cut merge conflicts from a full day a month to a few minutes.

The strong answer covers short branches, flags, the merge queue and the release rule, and ends with a measurable result.

---

## 10. Rohan's Team, Six Weeks Later

Rohan did not switch the whole team overnight. The change went in steps.

1. **Measure:** run `stale-branches.sh` every Monday and share the list in the team channel.
2. **Speed up CI:** parallel tests with pytest-xdist took the pull request check from 26 minutes to 9.
3. **Add flags:** the bulk payslip export and the new tax regime switch moved behind flags and merged in small pieces.
4. **Turn on the merge queue:** branch protection on `main` required the `test` check and the queue.
5. **Agree on a limit:** no branch older than two days without a reason in the stand up.
6. **Cut the payroll release from main:** one short release branch per month, fixes cherry-picked from main.

By December the team was merging about 30 pull requests a week, median branch life was 7 hours, and merge week no longer existed. The month end release took 20 minutes instead of a day and a half, and the PF rule change went live for all 140 clients behind a flag, turned on one company at a time.

---

## 11. Try This Today

Feel the difference on a free GitHub repository in about 30 minutes.

- **Set up:** create a repository with a tiny Python app and the `trunk-ci.yml` workflow above, then protect `main` with the `test` check required.
- **Flag:** add the `flag_enabled` function and put a new greeting behind `FLAG_NEW_GREETING`.
- **Small merges:** make three pull requests of under 50 lines each and merge them the same day.
- **Release:** cut `release/test` from main, fix a bug on main, then `git cherry-pick -x` it onto the release.
- **Measure:** run `stale-branches.sh 1` and confirm nothing is listed.

---

## 12. Key Takeaways

- Trunk-based development means integrating into `main` at least daily, with branches that live hours, not weeks.
- `main` must always be releasable, so CI must be fast and a broken build is fixed or reverted first.
- Feature flags and branch by abstraction let unfinished work merge safely.
- A merge queue stops two passing pull requests from breaking `main` together.
- Release from main directly or from a short release branch, with fixes on main first and cherry-picked across.
- Next up is **Pull Requests**, which covers how to open, review and merge the small changes this whole way of working depends on.
