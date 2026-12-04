# Mixed Reset

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/mixed-reset

`--mixed` is the default. It moves the branch and clears the staging area, leaving your files alone.

---

## 1. What It Does

![The branch moving back and the staging area cleared](../images/mixed-reset/1785585467104-253762859.png)

```bash
git reset HEAD~1
git status
# Changes not staged for commit:
#   modified: src/app.js
```

The changes are still in your files and are no longer staged. You choose what to add back.

---

## 2. Unstaging

```bash
git add .                     # staged too much
git reset                     # unstage everything
git reset file.txt            # unstage just one

git restore --staged file.txt  # the modern equivalent
```

Reset with no commit named means reset to `HEAD`, which just unstages. This is the most common use by a long way.

---

## 3. A Real-Life Analogy

Taking items back out of a shopping basket.

They are still in the shop and still in your hands. You have simply not committed to buying them yet.

---

## 4. Redoing the Last Few Commits

```bash
git reset HEAD~3
git status                     # every change from all three, unstaged
git add -p
git commit -m "A cleaner first commit"
```

Useful when the last three commits were split badly and you want to redraw the boundaries from scratch.

---

## 5. Soft Against Mixed

```bash
git reset --soft HEAD~1        # changes staged
git reset HEAD~1                # changes unstaged
```

Soft when you intend to recommit the same thing. Mixed when you want to reselect what goes in.

---

## 6. It Does Not Touch Your Files

```bash
git reset HEAD~10
git diff                        # everything from ten commits, uncommitted
```

No matter how far back you go, the files on disk stay as they are. Only the branch pointer and the staging area move.

---

## 7. Undoing It

```bash
git reset --hard ORIG_HEAD
git reflog
```

As with soft reset, the commits are still in the object database. `ORIG_HEAD` points at the tip you moved away from.

---

