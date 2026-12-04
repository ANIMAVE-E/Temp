# Garbage Collection

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/garbage-collection

`git gc` packs loose objects and deletes unreachable ones. It runs automatically and it is worth knowing what it actually does.

---

## 1. Three Jobs

![Packing expiring reflogs and deleting unreachable objects](../images/garbage-collection/1785572947744-468231150.png)

- Pack loose objects into pack files.
- Expire old reflog entries.
- Delete objects that are no longer reachable.

The order matters. Reflog entries are references, so expiring them is what makes objects unreachable in the first place.

---

## 2. It Runs on Its Own

```bash
git gc --auto                          # what Git runs internally
git config gc.auto 6700                # loose object threshold
git config gc.autoDetach false         # run in the foreground
```

Various commands trigger `gc --auto`, which does nothing unless there is enough loose material to justify it.

---

## 3. A Real-Life Analogy

A stocktake that bins anything no longer on any list.

Nothing is thrown away the moment it is delisted. There is a grace period, and then it goes.

---

## 4. The Grace Period

```bash
git config gc.reflogExpire 90.days
git config gc.reflogExpireUnreachable 30.days
git config gc.pruneExpire 2.weeks
```

Unreachable objects are kept for two weeks by default. Reflog entries live ninety days for reachable commits and thirty for unreachable ones.

Those defaults are why `git reflog` can rescue something from last month.

---

## 5. Forcing a Full Clean

```bash
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

This is the sequence after removing a secret from history. It is also irreversible, so take a copy of the repository first.

> **Aggressive is rarely worth it**
> 
> --aggressive throws away all existing delta chains and recomputes them. On a large repository this takes hours and typically saves a few percent. Run it once after a major history rewrite and not on a schedule.

---

## 6. Operationally

```bash
git count-objects -vH        # before
git gc
git count-objects -vH        # after
```

On a busy repository that has not been packed, this often reduces the size by an order of magnitude and makes `git status` noticeably faster.

---

## 7. When It Refuses

```bash
git gc
warning: There are too many unreachable loose objects; run 'git prune'

error: gc is already running on machine 'host' pid 4821
```

A stale lock file at `.git/gc.pid` after a crash blocks future runs. Removing it is safe once you have confirmed no `gc` is actually running.

---

