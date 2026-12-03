# Small Commits

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-small-commits

Riya was a backend developer at a grocery delivery startup in Gurugram. For three weeks Riya built *slots v2*, a new way to show delivery slots with live rider capacity. It went up as one pull request: 31 files, about 2,800 changed lines, and a single commit called `slots v2 + fixes`. Two reviewers looked at it for six days, left a few comments on naming, and approved it.

It was merged and deployed on a Thursday at 6:15 PM, just before the evening rush. By 7 PM the app was marking evening slots as full while riders were sitting free. About 2,300 orders were lost in 90 minutes. The obvious move was to revert, but the same commit also carried a GST fix on packaging charges that finance needed live that day. So the team spent the evening reading a 2,800 line diff looking for one wrong line.

The bug turned out to be a single `- 1` in the capacity calculation. In the retro, nobody blamed Riya. Everyone agreed the size of the change was the real problem. This lesson is about the habit that fixes it.

![Map of this topic. A black header node, Small Commits, points to six parts. What small means: one change that keeps the build green. Shaping commits: git add -p and the staged diff. Commit messages: Conventional Commits. Splitting a feature: flags and small PRs. Revert and bisect: Riya's slot bug. And interview questions, what they really ask.](../images/ci-cd-small-commits/1796023529722-236898259.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Small Commit Really Means

> 💡 **In one line**
> 
> A small commit is one logical change that you can describe in a single sentence, that builds and passes tests on its own, and that you could revert without undoing anything unrelated.

Small is about **scope**, not line count. Renaming a function across 40 files can be one good commit, because it is one idea. A 30 line commit that changes a tax rule and also tweaks a slot query is two commits squeezed together.

This topic opens the CI/CD best practices module for a reason. Every pipeline you have built so far works better when the changes going into it are small: builds are quicker to read, failures point at one cause, deploy reports list clear changes, and rollbacks are surgical.

---

## 2. Why Size Changes Everything in CI/CD

| Situation | One big commit | Several small commits |
|---|---|---|
| Code review | Reviewers skim and approve | Each change is read properly |
| CI fails | Any of 31 files could be the cause | The failing commit names the cause |
| Bug found after deploy | Read the whole diff | `git bisect` finds the commit |
| Rollback | Revert removes good fixes too | `git revert` removes only the bad change |
| Merge conflicts | Large and painful | Rare and small |
| Deployment report | "slots v2 + fixes" | A clear list of what changed |

Teams that integrate many small changes into `main` every day are doing what continuous integration actually means. A branch that lives for three weeks and lands as one giant commit is the opposite, even if a CI server runs on it.

---

## 3. Shaping Commits While You Work

Nobody writes perfect small commits by accident. You shape them at staging time. Riya's most useful new habit was `git add -p`, which shows each change in a file and asks whether to stage it.

```bash
git add -p slots/api.py
```

*`-p` means patch mode. Press `s` to split a hunk, `y` to stage a part, `n` to leave it for a later commit.*

```plaintext
@@ -2,7 +2,7 @@ from slots.service import remaining
 
 
 def get_slots(rows):
-    return [r for r in rows if r["active"]]
+    return [r for r in rows if r["active"] and r["window"]]
 
 
 def to_json(slot):
(1/2) Stage this hunk [y,n,q,a,d,k,K,j,J,g,/,e,p,P,?]? n
@@ -6,4 +6,5 @@
 
 
 def to_json(slot):
-    return {"window": slot["window"], "capacity": slot["capacity"]}
+    left = remaining(slot["capacity"], slot["booked"])
+    return {"window": slot["window"], "capacity": slot["capacity"], "left": left}
(2/2) Stage this hunk [y,n,q,a,d,K,J,g,/,e,p,P,?]? y
```

*From Git 2.54 after pressing s to split the hunk. The list of keys in the prompt varies a little between Git versions.*

Before committing, check what is actually staged:

```bash
git diff --staged --stat
git commit -m "feat(slots): return remaining capacity in slot JSON"
```

```plaintext
 slots/api.py | 3 ++-
 1 file changed, 2 insertions(+), 1 deletion(-)
```

The filter change on `get_slots` stays unstaged and becomes its own commit a minute later. Two ideas, two commits, each easy to review and easy to revert.

---

## 4. Commit Messages That Help the Pipeline

A small commit deserves a clear message. Many teams use **Conventional Commits**: a type, an optional scope, and a short summary in the imperative mood.

```plaintext
fix(invoice): apply 18% GST on packaging charge

Packaging was billed with no GST since the March pricing change.
Finance flagged the gap in the November reconciliation.

Refs: FIN-482
```

*Subject line first, a blank line, then a body that explains why. The what is already in the diff.*

| Type | Use it for | Example subject |
|---|---|---|
| feat | A new capability | feat(slots): add slots_v2 flag, off by default |
| fix | A bug fix | fix(invoice): apply 18% GST on packaging charge |
| refactor | Code change with no behaviour change | refactor(slots): extract slot window parser |
| test | Adding or fixing tests only | test(slots): cover zero capacity windows |
| ci | Pipeline and workflow changes | ci: run unit tests on every pull request |

To enforce the format, commitlint checks messages in CI or a Git hook. This config extends the conventional preset and tightens two rules:

```yaml
extends:
  - "@commitlint/config-conventional"
rules:
  header-max-length: [2, always, 72]
  scope-enum: [2, always, [slots, invoice, orders, ci]]
```

*Saved as `.commitlintrc.yml`. The conventional preset allows 100 characters in the header; this team chose 72.*

In the pipeline, `npx commitlint --from origin/main --to HEAD` checks every commit on the branch. Clear messages also make the deployment reports from the previous topic readable without opening each commit.

---

## 5. Splitting a Big Feature Into Small Pieces

The fair objection is: slots v2 really was a big feature. The answer is not to make the feature smaller. It is to make each step that lands on `main` small and safe, and hide unfinished behaviour behind a **feature flag**.

![How a big feature is split. A black node, Slots v2 feature, 2,800 lines if done at once, leads to a first row of three small pull requests, left to right: PR 1, the migration that adds a capacity column. PR 2, the service with capacity logic and tests. PR 3, the API behind the slots_v2 flag. A second row continues: PR 4, the app UI, also behind the flag. Then PR 5, flip the flag, for 10% of users and then all, highlighted in yellow.](../images/ci-cd-small-commits/1796023530478-696032532.png)

*Each pull request is small, merges in a day, and leaves main deployable.*

1. **Land the data change first:** a migration that only adds a nullable column breaks nothing.
2. **Add logic with tests:** the capacity calculation and its unit tests, not yet called by the API.
3. **Wire the API behind a flag:** `slots_v2` stays off in production, so users see no change.
4. **Build the UI behind the same flag:** testers turn it on for their own accounts.
5. **Flip the flag gradually:** 10% of users first, watch errors and orders, then everyone.

> 💡 **Small commits, not small ambitions**
> 
> Feature flags and backward compatible steps let a three week feature reach main as twenty small commits across five pull requests, each one deployable, reviewable in under an hour and easy to undo.

---

## 6. Keeping Changes Small With the Pipeline

Habits slip under deadline pressure, so Riya's team added a guard in CI. This workflow fails any pull request that changes more than 400 lines, excluding lock files, and runs the tests on every push.

```yaml
name: pr-checks

on:
  pull_request:
    branches: [main]

jobs:
  size:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - name: Fail if the pull request is too large
        env:
          BASE_REF: ${{ github.base_ref }}
          MAX_LINES: 400
        run: |
          changed=$(git diff --numstat "origin/${BASE_REF}...HEAD" -- . ':(exclude)package-lock.json' \
            | awk '{ total += $1 + $2 } END { print total + 0 }')
          echo "Lines changed: ${changed} (limit ${MAX_LINES})"
          if [ "$changed" -gt "$MAX_LINES" ]; then
            echo "::error::This PR changes ${changed} lines. Split it into smaller PRs."
            exit 1
          fi

  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v5
        with:
          python-version: "3.13"
      - run: python -m unittest discover -s tests -v
```

*Three dots in `origin/main...HEAD` compare against the merge base, so only this branch's own changes are counted.*

```plaintext
Lines changed: 2841 (limit 400)
Error: This PR changes 2841 lines. Split it into smaller PRs.
Error: Process completed with exit code 1.
```

*What the size job prints for a PR like the original slots v2. A small PR prints only the first line and passes.*

> **Note**
> 
> Keep an escape hatch. Generated code, large renames and vendored files can be legitimate big diffs. Exclude those paths, or let a tech lead approve with a label instead of silently raising the limit for everyone.

---

## 7. When Something Breaks: Revert and Bisect

Small commits pay off most on a bad evening. Here is Riya's slot bug replayed with the same code split into small commits.

```bash
git bisect start HEAD v1.4.0
git bisect run python3 -m unittest -q tests.test_slots
```

*`git bisect run` checks out commits between good and bad, runs the test each time, and halves the search.*

```plaintext
running 'python3' '-m' 'unittest' '-q' 'tests.test_slots'
FAIL: test_remaining (tests.test_slots.TestSlots)
AssertionError: 27 != 28
033f701387a32bee3bb229bdae6ac76d49830155 is the first bad commit
commit 033f701387a32bee3bb229bdae6ac76d49830155
Author: Riya Sharma <riya@example.com>

    feat(slots): never return negative remaining capacity

 slots/service.py | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
bisect found first bad commit
```

*Trimmed output from Git 2.54 on a test repository. Your SHAs will differ.*

![How git bisect finds a bad commit. Two white nodes, known good at tag v1.4.0 and known bad at the current HEAD, both lead to a yellow node: test the middle commit with git bisect run. If the test passes, search the newer half. If the test fails, search the older half. Both paths repeat until reaching the black outcome node: first bad commit 033f701, a one line change.](../images/ci-cd-small-commits/1796023533507-854076782.png)

*Each test halves the remaining commits, so even 1,000 commits need only about 10 tests.*

```bash
git bisect reset
git revert --no-edit 033f701
```

```plaintext
[main 5d1e8a2] Revert "feat(slots): never return negative remaining capacity"
 1 file changed, 1 insertion(+), 1 deletion(-)
```

The revert touches one line. The GST fix, the parser refactor and the flag stay exactly where they are. Riya's team now does this for real: when a capacity bug slipped through again a month later, bisect named the commit in under a minute and the revert was live in production within 15 minutes, with no lost evening orders.

---

## 8. Common Myths

**✅ Pros**

- Reality: small is about one idea per commit, not a line limit.
- Reality: flags and backward compatible steps let big features land in small pieces.
- Reality: small commits make history more useful, because bisect and revert work on them.
- Reality: a few minutes with git add -p saves hours of review and debugging.

**❌ Cons**

- Myth: a small commit must be under 10 lines.
- Myth: big features cannot be split, so they need one big PR.
- Myth: many small commits just clutter the history.
- Myth: shaping commits is a waste of developer time.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| `git add .` then one commit for the day | Unrelated changes are glued together | Stage with `git add -p` per idea |
| Commits that break the build | Bisect stops at broken steps and CI goes red | Every commit should build and pass tests |
| Messages like "fixes" or "wip" | History and reports say nothing | Type, scope and a clear summary |
| Long lived feature branches | Huge merges and late conflicts | Merge small steps daily behind a flag |
| Mixing formatting with logic | Real changes hide inside noise | Commit reformatting on its own |
| Squashing a large PR into one commit | Bisect and revert lose their precision | Keep PRs small so a squash stays one idea |

---

## 10. Interview Questions on This Topic

This shows up in developer and DevOps interviews as a question about working habits, often after a question on CI.

| Question | What a strong answer includes |
|---|---|
| What makes a good commit? | One logical change, builds and passes tests, clear message explaining why |
| Why do small commits matter for CI/CD? | Faster review, clear failures, precise revert, bisect, fewer conflicts |
| How do you ship a big feature in small commits? | Backward compatible steps, feature flags, several small PRs merged often |
| How do you find which commit caused a bug? | `git bisect run` with a test between a good tag and HEAD |
| How do you undo one bad change in production? | `git revert` that commit, redeploy, keep other fixes |

#### A weak answer and a strong one

> I try to commit often so that my work is saved and I do not lose anything.

> I keep each commit to one logical change that builds and passes tests, and I shape them with git add -p. Big features land as several small PRs behind a feature flag. That keeps reviews real and CI failures obvious, and when something breaks, git bisect run finds the commit and git revert removes only that change. We also have a CI check that flags PRs over 400 lines.

The weak answer is about saving work. The strong answer is about what small commits do for review, the pipeline and incidents.

---

## 11. Try This Today

Practise the whole loop on your own machine in about 30 minutes. It needs only Git and Python.

- **Create a tiny repository:** with one function and one unittest, commit it and tag it `v1.0.0`.
- **Make five small commits:** using Conventional Commit messages, and slip an off by one bug into the third.
- **Practise patch staging:** change two places in one file and commit them separately with `git add -p`.
- **Find the bug:** with `git bisect start HEAD v1.0.0` and `git bisect run` on your test.
- **Undo it cleanly:** run `git bisect reset`, then `git revert` the bad commit and confirm the other four remain.

---

## 12. Key Takeaways

- A small commit is one logical change that builds, passes tests and can be reverted on its own.
- Shape commits with `git add -p` and check them with `git diff --staged`.
- Clear Conventional Commit messages make history, CI output and deployment reports readable.
- Big features land as small pull requests behind feature flags, keeping main deployable.
- Small commits make `git bisect` and `git revert` precise when production breaks.
- Next up is **Fast Builds**, which covers making the pipeline give feedback on each of these small changes in minutes, not half an hour.
