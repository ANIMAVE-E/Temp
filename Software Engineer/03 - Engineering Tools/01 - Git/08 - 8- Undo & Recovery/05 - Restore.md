# Restore

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/restore

`git restore` was added to do one job clearly, because `git checkout` was doing too many.

---

## 1. The Forms

![Restoring the working tree the staging area or from an old commit](../images/restore/1785585467104-204504080.png)

```bash
git restore file.txt                        # discard working tree changes
git restore --staged file.txt                # unstage
git restore --staged --worktree file.txt     # both
git restore --source=HEAD~2 file.txt         # from an older commit
```

---

## 2. Why It Exists

```bash
git checkout file.txt          # discard changes
git checkout branch            # switch branches
git checkout abc1234           # detach HEAD
```

One command doing three unrelated things is how people delete work by accident. Git 2.23 split it into `git restore` for files and `git switch` for branches.

---

## 3. A Real-Life Analogy

An undo button rather than a menu that also opens and closes documents.

Same underlying capability, far less chance of pressing the wrong thing in a hurry.

---

## 4. Discarding Changes

```bash
git restore file.txt          # this file
git restore .                  # everything in the current directory
git restore src/               # a directory
```

This overwrites the file from `HEAD` with no confirmation. Uncommitted changes in it are gone, exactly like a hard reset on that one path.

---

## 5. Getting an Old Version

```bash
git restore --source=HEAD~3 config.json
git restore --source=abc1234 src/auth.js
git restore --source=main src/api.js        # from another branch
```

The file arrives in your working tree as an uncommitted change. Nothing about the branch moves.

---

## 6. Interactive

```bash
git restore -p file.txt        # choose which hunks to discard
```

When only part of your changes are wrong, this discards just those parts. Much better than reverting the whole file and redoing the good bits.

---

## 7. It Is Still Destructive

```bash
git stash                       # if you might want it back
git restore file.txt

git diff file.txt               # look before you discard
```

There is no reflog for the working tree. Once `git restore` overwrites a file, only your editor's local history can help.

---

