# HEAD

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/head

HEAD is Git's answer to where am I. Almost every command uses it, usually without you naming it.

---

## 1. A Pointer to a Pointer

![HEAD naming a branch that names a commit](../images/head/1785572667962-639603003.png)

```bash
cat .git/HEAD
ref: refs/heads/main

cat .git/refs/heads/main
a3f9c2d8e1b4f7a6c9d2e5b8a1f4c7d0e3b6a9f2
```

Normally HEAD names a branch and the branch names a commit. Your working directory shows that commit's contents.

---

## 2. What It Controls

```bash
git commit          # the new commit's parent is HEAD
git diff            # compares against HEAD
git log             # starts at HEAD
git reset --hard    # resets to HEAD
```

Every one of those uses HEAD implicitly. Understanding it explains what those commands are actually doing.

---

## 3. A Real-Life Analogy

A bookmark in a book on a shelf.

The bookmark says which page you are on. The book says which shelf. Moving the bookmark moves you within the book, and taking the bookmark out and holding it against a loose page is detached HEAD.

---

## 4. Referring to Other Commits

```bash
HEAD          # the current commit
HEAD~1        # its parent
HEAD~3        # three commits back
HEAD^         # the first parent
HEAD^2        # the second parent, on a merge commit
```

```bash
git diff HEAD~1        # what the last commit changed
git reset --soft HEAD~1 # undo the last commit, keep the changes staged
```

`~` walks back through first parents. `^` chooses which parent, which only matters on merge commits.

---

## 5. Detached HEAD

```bash
git checkout a3f9c2d
You are in 'detached HEAD' state.
```

HEAD now points directly at a commit instead of at a branch. You can look around and even commit, and those commits belong to no branch.

Switching away leaves them unreachable, which is why Git prints a warning about losing them.

```bash
git checkout -b newbranch        # keep the work
git checkout main                # or abandon it
```

---

## 6. Finding Your Way Back

```bash
git reflog
a3f9c2d HEAD@{0}: checkout: moving from main to a3f9c2d
7b1e4a8 HEAD@{1}: commit: Fix login

git checkout HEAD@{1}
```

The reflog records every position HEAD has held. It is the reason almost nothing committed is ever truly lost.

---

## 7. ORIG_HEAD

```bash
git merge feature
# regret it
git reset --hard ORIG_HEAD
```

Before a merge, rebase or reset, Git saves the previous HEAD as `ORIG_HEAD`. It is a one step undo for exactly those operations.

---

