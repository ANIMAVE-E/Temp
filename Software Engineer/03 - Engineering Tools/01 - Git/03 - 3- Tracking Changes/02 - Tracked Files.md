# Tracked Files

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/tracked-files

A tracked file is one Git already knows about. That single fact decides how almost every command treats it.

---

## 1. What Makes a File Tracked

![A file becoming tracked once it is in a commit or the index](../images/tracked-files/1785573351793-720069426.png)

A file is tracked if it is in the last commit or in the index. Everything else is untracked.

```bash
git ls-files                 # every tracked file
git ls-files | wc -l         # how many
git ls-files --others        # untracked instead
```

---

## 2. Why It Matters

| Command | Tracked files | Untracked files |
|---|---|---|
| git commit -a | Included | Ignored |
| git stash | Stashed | Left behind |
| git checkout branch | Updated | Left alone |
| git clean -f | Untouched | Deleted |

The `git stash` row surprises people. Untracked work is not stashed unless you ask with `-u`, so it stays in your working directory.

---

## 3. A Real-Life Analogy

Items on the inventory against items in the room.

The inventory covers what the organisation knows about. Something in the room and not on the list is nobody's responsibility and may be thrown out.

---

## 4. Making a File Tracked

```bash
git add newfile.txt        # tracked from now on
git status
```

One `git add` is enough. Even before committing, the file is in the index and therefore tracked.

---

## 5. Untracking Without Deleting

```bash
git rm --cached secrets.env
echo "secrets.env" >> .gitignore
git commit -m "Stop tracking secrets.env"
```

This is the correct sequence after committing something by mistake. Adding it to `.gitignore` alone does nothing, because ignore rules do not apply to tracked files.

Note that the file remains in the history. Removing it from past commits is a separate and much larger operation.

---

## 6. Ignoring Local Changes to a Tracked File

```bash
git update-index --skip-worktree config.local.json
git update-index --no-skip-worktree config.local.json    # undo
```

Occasionally useful for a config file that must be in the repository and modified locally.

It is also a reliable way to confuse yourself in three months, because `git status` stays silent about a file you have changed. Use it sparingly and write it down.

---

## 7. Listing With Details

```bash
git ls-files --stage             # with blob hashes and modes
git ls-files --modified          # tracked and changed
git ls-files --deleted           # tracked and missing from disk
```

`--deleted` answers a real question. It lists files Git expects that are no longer on disk, which is what happens after deleting something outside Git.

---

