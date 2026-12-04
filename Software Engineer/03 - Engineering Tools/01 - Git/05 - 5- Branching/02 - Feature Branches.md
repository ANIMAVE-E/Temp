# Feature Branches

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/feature-branches

A feature branch holds one piece of work until it is ready. It is the unit almost every modern workflow is built on.

---

## 1. The Loop

![A branch taken from main worked on and merged back](../images/feature-branches/1785575213115-723513578.png)

```bash
git checkout main
git pull
git checkout -b feature/password-reset

# work, commit
git push -u origin feature/password-reset
# open a pull request, review, merge

git checkout main && git branch -d feature/password-reset
```

---

## 2. Why Not Just Commit to main

Half finished work on main means main is not deployable. A branch lets the work be incomplete without blocking anyone else's release.

It also gives review something to point at, since a pull request needs two things to compare.

---

## 3. A Real-Life Analogy

A draft document in your own folder.

Nobody sees the half written version. When it is finished you put it in the shared folder, and that is the only version anyone else works from.

---

## 4. Start From an Updated main

```bash
git checkout main
git pull
git checkout -b feature/thing
```

Branching from a stale main means your branch is behind before you have written a line. The merge conflict at the end is entirely avoidable.

---

## 5. Keep It Short

A branch open for two days merges cleanly. One open for three weeks has diverged from main by hundreds of commits and the merge becomes its own project.

```bash
git fetch origin
git rebase origin/main        # bring in main's changes regularly
```

Rebasing onto main every day or so keeps the difference small. Conflicts resolved one at a time are much easier than fifty at once.

---

## 6. One Feature per Branch

```bash
git checkout -b feature/password-reset
git checkout -b fix/session-timeout        # a separate branch
```

A branch containing a feature and an unrelated fix cannot be merged partially. If the feature needs more work, the fix is stuck behind it.

---

## 7. Clean Up After Merging

```bash
git branch -d feature/password-reset
git push origin --delete feature/password-reset

git fetch --prune                              # tidy stale remote refs
git branch --merged main | grep -v main | xargs git branch -d
```

Merged branches left behind pile up until `git branch` prints two hundred lines. Most hosts can delete the remote branch automatically when a pull request merges.

---

