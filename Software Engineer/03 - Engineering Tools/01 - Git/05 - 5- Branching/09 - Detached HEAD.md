# Detached HEAD

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/detached-head

Detached `HEAD` means you are on a commit rather than a branch. It is not an error and it is easy to lose work in.

---

## 1. What It Means

![HEAD pointing directly at a commit instead of a branch](../images/detached-head/1785575213417-455513018.png)

```bash
cat .git/HEAD
# ref: refs/heads/main          <- attached

git checkout abc1234
cat .git/HEAD
# abc1234def...                 <- detached
```

Normally `HEAD` names a branch and the branch names a commit. Detached, `HEAD` names the commit directly and there is no branch to move.

---

## 2. How You Get There

```bash
git checkout abc1234              # a commit hash
git checkout v2.1.0                # a tag
git checkout origin/main           # a remote tracking branch
git rebase -i HEAD~3               # during a rebase
```

---

## 3. A Real-Life Analogy

Writing on a loose sheet instead of in the notebook.

The writing is real. Nothing is holding the sheet, so when you close the notebook and walk away it is not where you will look for it.

---

## 4. Why It Is Risky

```bash
git checkout abc1234
# work, commit
git checkout main
# Warning: you are leaving 1 commit behind
```

Commits made while detached belong to no branch. Switching away leaves them unreachable, and only the warning message and the reflog know they existed.

---

## 5. Keeping the Work

```bash
git checkout -b new-branch        # before switching away

# after switching away
git reflog
git checkout -b recovered abc1234
```

Creating a branch attaches `HEAD` to it and the commits are safe. Doing it before you leave is much easier than the reflog afterwards.

---

## 6. When It Is Useful

```bash
git checkout v2.1.0              # inspect an old release
npm test
git checkout main

git bisect start                  # bisect works detached throughout
```

Looking at a past state without creating a branch is exactly what detached `HEAD` is for. Just do not commit while you are there.

---

## 7. Getting Back

```bash
git checkout main                # discard, if you made no commits
git checkout -b keep-this         # keep, if you did
git switch -                      # back to the previous branch
```

`git switch` is the newer command and refuses to detach unless you pass `--detach`. That alone makes it worth using over `checkout`.

---

