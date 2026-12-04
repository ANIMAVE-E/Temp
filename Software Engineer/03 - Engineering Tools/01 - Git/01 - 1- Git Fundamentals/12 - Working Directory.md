# Working Directory

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/working-directory

The working directory is the files you actually see and edit. It is the only part of a repository that is not managed by Git.

---

## 1. What It Is

![Working directory files compared against the last commit](../images/working-directory/1785572667422-636432451.png)

Every file in the folder except `.git` is your working directory. Git checks them against what the current commit says they should be.

```bash
git status
modified:   src/login.js
untracked:  notes.txt
```

---

## 2. Three Possible States

| State | Means |
|---|---|
| Unmodified | Matches the current commit |
| Modified | Differs from the current commit |
| Untracked | Git has never seen this file |

An untracked file is invisible to Git in every way. It is not committed, not stashed by default and not removed when you switch branches.

---

## 3. A Real-Life Analogy

The desk in front of you.

Whatever is on it right now is your working directory. The filing cabinet has the versions you filed. What is on the desk and not yet filed exists nowhere else.

---

## 4. This Is the Only Place Work Can Be Lost

Committed work is recoverable, even after a bad reset, because Git keeps objects and the reflog.

Uncommitted changes in the working directory are not stored anywhere. `git restore`, `git checkout .` and `git reset --hard` all discard them permanently.

```bash
git stash        # save uncommitted work before anything risky
```

> **The habit worth building**
> 
> Before any command with --hard or --force in it run git stash or git commit. It takes two seconds and it is the difference between an experiment and a loss.

---

## 5. Seeing What Changed

```bash
git diff                  # unstaged changes
git diff --stat           # a summary
git status --short        # a compact status
git clean -n              # what git clean would remove
```

`git clean -n` is worth knowing. It lists untracked files that `git clean -f` would delete, and running it first has saved a lot of work.

---

## 6. Discarding Changes

```bash
git restore file.txt         # discard changes to one file
git restore .                # discard everything, no undo
git checkout -- file.txt     # the older spelling, same effect
```

These are not recoverable. Git never had a copy of what you are throwing away.

---

## 7. Switching Branches

```bash
git checkout other-branch
error: Your local changes would be overwritten
```

Git refuses to switch when uncommitted changes would be lost. That refusal is protecting you.

```bash
git stash && git checkout other-branch && git stash pop
git switch -c newbranch      # or take the changes with you
```

Changes to files that differ between the branches block the switch. Changes to files that are identical in both come along without complaint.

---

