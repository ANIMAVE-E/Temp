# Fast Forward Merge

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/fast-forward-merge

When a branch has not moved since you branched off it, merging is just moving a pointer. Git calls that a fast forward.

---

## 1. Nothing to Combine

![The main pointer moving forward to the feature tip](../images/fast-forward-merge/1785575616892-567506107.png)

```bash
git checkout main
git merge feature/login
# Updating 8b1e4f6..abc1234
# Fast-forward
```

Your branch already contains every commit on main, so there is nothing to reconcile. Git moves the `main` pointer forward and stops.

---

## 2. A Real-Life Analogy

A bookmark moved further into a book nobody else has written in.

There is no reconciliation because there is nothing to reconcile. The pages between are already there.

---

## 3. No Merge Commit

```bash
git log --oneline --graph
# * abc1234 Add login form
# * def5678 Add login route
# * 8b1e4f6 Previous work on main
```

The history is a straight line and there is no record that a branch ever existed. That is either clean or a loss of information, depending on who you ask.

---

## 4. Forcing a Merge Commit

```bash
git merge --no-ff feature/login
```

`--no-ff` creates a merge commit even when a fast forward is possible. The branch structure stays visible, which makes reverting the whole feature a single operation.

```bash
git revert -m 1 <merge-commit>        # undo the entire feature at once
```

---

## 5. Requiring One or the Other

```bash
git config --global merge.ff false          # always create a merge commit
git config --global merge.ff only            # refuse anything but a fast forward
git config --global pull.ff only             # for pulls
```

`merge.ff only` on pull is a useful setting. It stops `git pull` from silently creating merge commits when your branch has diverged.

---

## 6. When It Stops Being Possible

```bash
git merge feature/login
# Merge made by the 'ort' strategy.
```

As soon as someone else pushes to main, a fast forward is no longer possible and Git does a real merge. That is why the same command behaves differently on different days.

---

## 7. Rebase to Get One Back

```bash
git checkout feature/login
git rebase main
git checkout main
git merge feature/login        # now a fast forward
```

Rebasing replays your commits on top of the current main, which makes a fast forward possible again. This is the pattern behind rebase and merge on most hosts.

---

