# Reset

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/reset

`git reset` moves the current branch to a different commit. How much else it touches depends on one flag.

---

## 1. Three Modes

![The three reset modes and how far each one reaches](../images/reset/1785585467101-955649912.png)

| Mode | Branch | Staging area | Working tree |
|---|---|---|---|
| --soft | Moves | Untouched | Untouched |
| --mixed | Moves | Reset | Untouched |
| --hard | Moves | Reset | Overwritten |

`--mixed` is the default when you do not say. Only `--hard` can destroy uncommitted work.

---

## 2. A Real-Life Analogy

Rewinding a tape by three tracks.

The soft version rewinds the counter. The hard version also erases everything you had recorded since.

---

## 3. Everyday Uses

```bash
git reset --soft HEAD~1        # undo the commit, keep everything staged
git reset HEAD~1                # undo the commit, unstage
git reset --hard HEAD~1         # undo the commit and the changes
git reset file.txt              # unstage one file
```

---

## 4. Reset Against Revert

```bash
git reset --hard HEAD~1        # removes the commit from the branch
git revert HEAD                 # adds a commit that undoes it
```

Reset rewrites history and is for commits nobody else has. Revert adds history and is safe on anything shared.

---

## 5. Resetting a File

```bash
git reset HEAD file.txt                    # unstage
git restore --staged file.txt               # the newer, clearer command
git reset abc1234 -- file.txt               # stage that commit's version
```

Resetting a path never moves the branch. It only changes what is staged, which is why `--hard` is not allowed with a path.

---

## 6. Resetting to a Remote

```bash
git fetch origin
git reset --hard origin/main        # discard everything local
```

This is the standard recovery after someone force pushed a rewritten history. It throws away your local commits, so check `git log origin/main..HEAD` first.

---

## 7. Getting Back

```bash
git reflog
git reset --hard HEAD@{1}        # undo the reset
git reset --hard ORIG_HEAD        # the same, if it was the last big move
```

Committed work survives any reset, because the commits are still in the object database. Uncommitted work destroyed by `--hard` is genuinely gone.

---

