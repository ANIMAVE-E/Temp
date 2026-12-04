# Hard Reset

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/hard-reset

`--hard` moves the branch, clears the staging area and overwrites your files. It is the only Git command that routinely destroys work.

---

## 1. It Overwrites the Working Tree

![A hard reset reaching all the way to the working tree](../images/hard-reset/1785585467104-981930157.png)

```bash
git reset --hard HEAD~1
git status
# nothing to commit, working tree clean
```

The commit is gone from the branch and so are its changes on disk. Uncommitted work in those files goes with it.

---

## 2. What Cannot Be Recovered

```bash
# edited a file, never committed, never stashed
git reset --hard
# that work is gone
```

Committed work survives, because the commits are still in the object database and the reflog knows their hashes. Uncommitted work was never stored anywhere.

> **Check before you run it**
> 
> git status and git stash take five seconds. A hard reset with uncommitted changes has no undo.

---

## 3. A Real-Life Analogy

Closing a document without saving.

Everything since the last save disappears. The last saved version is intact, which is exactly the line a commit draws.

---

## 4. Where It Is the Right Tool

```bash
git reset --hard                        # discard all local changes
git reset --hard origin/main             # match the remote exactly
git reset --hard abc1234                 # go back to a known good commit
```

Resetting to the remote is the standard recovery after a coordinated history rewrite.

---

## 5. Stash First

```bash
git stash
git reset --hard origin/main
git stash pop        # if you want the changes back
```

Stashing costs nothing and turns an irreversible command into a reversible one. Worth making a habit.

---

## 6. Recovering Committed Work

```bash
git reflog
# abc1234 HEAD@{1}: commit: The work you just deleted
git reset --hard HEAD@{1}
```

If it was committed, it is recoverable for about 30 days. This is the strongest argument for committing often, even messily.

---

## 7. It Does Not Remove Untracked Files

```bash
git reset --hard              # tracked files only
git clean -n                   # show what would be removed
git clean -fd                  # remove untracked files and directories
```

Untracked files survive a hard reset. `git clean` is the command that removes them, and it has no undo at all, so always run `-n` first.

---

