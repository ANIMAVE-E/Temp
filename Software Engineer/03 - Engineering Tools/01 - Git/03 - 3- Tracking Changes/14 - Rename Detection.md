# Rename Detection

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/rename-detection

Git does not record renames. It works them out afterwards by comparing content, and knowing that explains several odd behaviours.

---

## 1. Nothing Is Recorded

![A delete and an add recognised as a rename by content similarity](../images/rename-detection/1785573352334-299054395.png)

```bash
git mv old.js new.js
git status
        renamed:    old.js -> new.js
```

`git mv` is a convenience. It performs a normal rename on disk and stages a deletion and an addition. Git detects the rename when it displays the result.

---

## 2. Why It Works This Way

A blob holds content and no name. Renaming a file leaves the blob untouched and changes only the tree that names it.

So there is nothing to record. The rename is a property of the difference between two trees, not of the file.

---

## 3. A Real-Life Analogy

Recognising a colleague who changed their name.

Nothing in the record says the two names are the same person. You conclude it because everything else about them matches.

---

## 4. The Similarity Threshold

```bash
git diff -M              # detect renames, the default in most commands
git diff -M50%           # at least 50 percent similar
git diff -C              # also detect copies
git log --follow -- file # follow renames through history
```

The default is fifty percent. Rename a file and rewrite most of it in the same commit and Git will report a delete and an add, because the content no longer matches.

---

## 5. Rename and Edit Separately

```bash
git mv old.js new.js
git commit -m "Rename login handler"
# now edit it
git commit -m "Rewrite login handler"
```

Two commits make the rename obvious in history and keep the diff readable. Doing both in one commit produces a diff that looks like a deletion and a completely new file.

---

## 6. When Detection Costs Too Much

```bash
git config diff.renameLimit 1000
git diff --no-renames
```

Detection compares every added file against every deleted one. On a commit that moved a thousand files, that is a million comparisons and Git gives up with a warning.

Raising the limit fixes it at the cost of a slower diff.

---

## 7. Following History Across a Rename

```bash
git log --follow -p -- src/auth/login.js
git log --all --full-history -- '*login*'
```

`--follow` works on one path at a time and is the usual answer. The second form is a broader search when you are not sure what the file used to be called.

---

