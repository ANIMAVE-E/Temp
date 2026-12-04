# ORIG_HEAD

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/orig-head

`ORIG_HEAD` is a bookmark Git leaves before any operation that moves `HEAD` a long way. It is the quickest undo available.

---

## 1. Set Automatically

![ORIG_HEAD recording the tip before a big move](../images/orig-head/1785585471827-549930145.png)

```bash
git merge feature
git reset --hard ORIG_HEAD        # undo the merge

git reset --hard HEAD~5
git reset --hard ORIG_HEAD        # undo the reset
```

Merge, reset, rebase and pull all set it before they start. It always points at where the branch was.

---

## 2. A Real-Life Analogy

A finger kept in a book before flicking ahead.

One movement takes you straight back. It only marks the last place, so a second flick loses the first mark.

---

## 3. Only the Last One

```bash
git merge feature-a        # ORIG_HEAD set
git merge feature-b        # ORIG_HEAD overwritten

git reflog                  # this remembers both
```

`ORIG_HEAD` holds one value. The reflog holds the whole history, so use `ORIG_HEAD` for an immediate undo and the reflog for anything older.

---

## 4. Undoing a Pull

```bash
git pull
# merged something you did not want
git reset --hard ORIG_HEAD
```

This is the single most useful application. A pull that created an unwanted merge is undone in one command.

---

## 5. Seeing What Changed

```bash
git diff ORIG_HEAD                  # what the operation brought in
git log ORIG_HEAD..HEAD --oneline    # which commits arrived
git diff ORIG_HEAD HEAD --stat
```

Running this straight after a pull is a good habit. It shows exactly what landed in your branch.

---

## 6. Where It Lives

```bash
cat .git/ORIG_HEAD
git rev-parse ORIG_HEAD
```

A plain file holding one hash. It is not set by an ordinary commit or checkout, only by the operations that move things significantly.

---

## 7. Related Refs

| Ref | Points at |
|---|---|
| HEAD | The current commit |
| ORIG_HEAD | The tip before the last big move |
| FETCH_HEAD | What the last fetch retrieved |
| MERGE_HEAD | The other side during a merge |
| CHERRY_PICK_HEAD | The commit being cherry-picked |

`MERGE_HEAD` only exists while a merge is in progress, which is one way a script can tell it is in the middle of one.

---

