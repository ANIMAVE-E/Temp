# Three-Way Merge

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/three-way-merge

When both branches have moved, Git compares three points: the two tips and the commit they last had in common.

---

## 1. The Three Points

![Two branch tips and their common ancestor producing a merge commit](../images/three-way-merge/1785575616894-130271210.png)

```bash
git merge-base main feature/login
# 8b1e4f6...                    <- the common ancestor

git merge feature/login
# Merge made by the 'ort' strategy.
```

---

## 2. Why Three and Not Two

With only the two tips, Git sees two different files and cannot tell which change is new. With the ancestor, it can tell that one side changed a line and the other did not.

| Ancestor | Ours | Theirs | Result |
|---|---|---|---|
| A | A | A | A nothing changed |
| A | B | A | B we changed it |
| A | A | C | C they changed it |
| A | B | C | Conflict |

---

## 3. A Real-Life Analogy

Two people editing copies of the same contract.

Comparing the two copies alone tells you they differ. Comparing each against the original tells you who changed what, and that is the only way to combine them fairly.

---

## 4. The Merge Commit

```bash
git cat-file -p HEAD
# tree 7f3e9d1...
# parent 8b1e4f6...        <- main
# parent abc1234...        <- feature
# ...
#
# Merge branch 'feature/login'
```

Two parents is what makes a merge commit a merge commit. Everything else about it is an ordinary commit.

---

## 5. Seeing Both Sides

```bash
git log --merge -p             # commits from both sides touching conflicted files
git show :1:file.js            # the ancestor version
git show :2:file.js            # ours
git show :3:file.js            # theirs
```

Those numbered stages are how Git stores a conflict internally. Being able to pull out the ancestor version is genuinely useful in a hard conflict.

---

## 6. Changes That Do Not Conflict

```bash
# main changed src/api.js
# feature changed src/ui.js
git merge feature        # clean, both changes kept
```

Different files or different parts of the same file merge without asking. Conflicts only arise when both sides changed the same region.

---

## 7. A Clean Merge Can Still Be Wrong

```bash
# main renamed a function
# feature added a new caller of the old name
git merge feature        # merges cleanly, then fails to build
```

Git compares text and knows nothing about the code. A merge with no conflicts still needs the tests run, because a semantic conflict looks like nothing at all.

---

