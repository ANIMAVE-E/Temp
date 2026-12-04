# Drop

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/drop

`drop` removes a commit from history entirely. Deleting the line does the same thing.

---

## 1. Removing It

![A commit dropped and the risk of a following commit depending on it](../images/drop/1785575617317-384344572.png)

```bash
git rebase -i HEAD~3

# pick abc1234 Add login form
# drop def5678 Add debug logging
# pick 9012abc Add tests
```

Deleting the whole line has the same effect. `drop` is clearer in a diff of the todo file and harder to do by accident.

---

## 2. When to Use It

- Debug logging that was never meant to be committed
- An experiment that was abandoned
- A commit that belongs on a different branch
- A file committed by mistake

---

## 3. A Real-Life Analogy

Removing a paragraph from a document.

Easy, unless a later paragraph says as described above. Then removing it leaves a sentence pointing at nothing.

---

## 4. Later Commits May Depend On It

```bash
git rebase -i HEAD~3
# CONFLICT: the next commit changed a line that no longer exists
```

Dropping a commit that a later one builds on always conflicts. That is Git telling you the two commits were not independent.

```bash
git rebase --abort        # and reconsider
```

---

## 5. Moving It Instead

```bash
git log --format=%H -1 def5678        # note the hash first
git rebase -i HEAD~3                   # drop it
git checkout other-branch
git cherry-pick def5678
```

Note the hash before dropping. Afterwards the commit is unreachable and you have to go through the reflog to find it.

---

## 6. Dropping From a Pushed Branch

```bash
git push --force-with-lease

# or, if it is shared
git revert def5678
```

A revert is additive and safe on a shared branch. Dropping is cleaner and requires that nobody else has the commit.

---

## 7. Getting It Back

```bash
git reflog
# def5678 HEAD@{4}: commit: Add debug logging

git cherry-pick def5678
```

A dropped commit stays in the object database for around 30 days. The reflog is how you find its hash again.

---

