# Stash Apply

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/stash-apply

`git stash apply` is `pop` without the removal. The entry stays on the stack after being applied.

---

## 1. Apply and Keep

![An entry applied while remaining on the stack](../images/stash-apply/1785585471828-366949714.png)

```bash
git stash apply
git stash list                 # the entry is still there

git stash apply stash@{1}
```

---

## 2. When to Prefer It

- Applying the same changes to more than one branch
- Trying a stash that might not apply cleanly
- Anything where you want a safety copy until you are sure

Some people use `apply` always and `drop` explicitly, which is a reasonable habit.

---

## 3. A Real-Life Analogy

Photocopying from a file rather than removing the original.

You get what you need and the file is still complete. Tidying up is a separate decision made later.

---

## 4. Applying to Several Branches

```bash
git stash
git checkout branch-a && git stash apply
git commit -am "Apply the fix"

git checkout branch-b && git stash apply
git commit -am "Apply the fix"

git stash drop
```

`pop` would remove the entry after the first branch. Cherry-picking a commit is usually cleaner for this, and `apply` works when the change is not committed anywhere yet.

---

## 5. Restoring the Index

```bash
git stash apply --index
```

Puts back the staged and unstaged split exactly as it was. Without it, everything arrives unstaged.

---

## 6. Clean Up Afterwards

```bash
git stash list
git stash drop stash@{0}
git stash clear                 # everything
```

Applied entries stay until you drop them. A stack of twelve entries that are all already applied is the usual result of using `apply` without a habit of dropping.

---

## 7. Applying a Stash as a Commit

```bash
git stash list
git log --oneline stash@{0}
git cherry-pick -n stash@{0}
```

A stash entry is a real commit, so cherry-pick works on it. `-n` stages the changes without committing, which is closer to what `apply` does.

---

