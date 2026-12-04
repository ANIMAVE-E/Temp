# Soft Reset

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/soft-reset

`--soft` moves the branch and touches nothing else. Everything from the removed commits ends up staged and ready to recommit.

---

## 1. What It Does

![The branch moving back with the changes left staged](../images/soft-reset/1785585467103-568065471.png)

```bash
git reset --soft HEAD~1
git status
# Changes to be committed:
#   modified: src/app.js
```

The commit is gone from the branch and its changes are staged. You are exactly where you were just before running `git commit`.

---

## 2. Fixing the Last Commit

```bash
git reset --soft HEAD~1
git commit -m "A better message"

git commit --amend -m "A better message"        # the same thing, shorter
```

`--amend` is the usual way for the last commit. Soft reset is what you want when going back more than one.

---

## 3. A Real-Life Analogy

Taking a letter out of the postbox before collection.

It is back in your hand, still written, still in the envelope. You can change a line and post it again.

---

## 4. Squashing Without a Rebase

```bash
git reset --soft $(git merge-base HEAD main)
git commit -m "Add login flow"
```

Two commands instead of an interactive rebase. Every change on the branch is staged and one commit replaces the lot.

---

## 5. Splitting the Last Few Commits

```bash
git reset --soft HEAD~3
git reset                          # unstage, so you can pick
git add -p
git commit -m "First part"
git add -p
git commit -m "Second part"
```

The extra `git reset` moves everything from staged to unstaged so `git add -p` has something to work with.

---

## 6. It Never Loses Work

```bash
git reset --soft HEAD~5        # completely safe
git status                      # everything is staged
```

Nothing on disk changes. This is the reset you can run without thinking, unlike `--hard`.

---

## 7. Undoing It

```bash
git reset --hard ORIG_HEAD        # discards the staged changes too
git reflog && git reset --soft HEAD@{1}
```

`ORIG_HEAD` is set by the reset, so going back is one command. The soft version keeps the staging area as it was after the reset.

---

