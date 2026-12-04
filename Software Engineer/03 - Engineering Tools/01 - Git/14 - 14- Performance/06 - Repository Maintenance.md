# Repository Maintenance

*Git › 14: Performance*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/repository-maintenance

Git tidies itself up automatically, and on a busy repository the automatic schedule is not enough. Modern Git has a proper maintenance command.

---

## 1. Scheduled Maintenance

![Scheduled maintenance keeping the repository fast](../images/repository-maintenance/1785586505945-321679973.png)

```bash
git maintenance start
git maintenance run --task=gc
git maintenance register
```

This installs a background schedule that packs objects, writes the commit graph and prefetches from the remote. One command and the repository stays fast.

---

## 2. What gc Does

```bash
git gc
git gc --aggressive        # slow, occasionally worth it
git count-objects -vH      # before and after
```

It packs loose objects together, removes unreachable ones past their expiry and updates the indexes. It runs automatically when loose objects build up.

---

## 3. A Real-Life Analogy

Filing loose papers into folders.

Everything is still there and now it takes a fraction of the space and is much faster to search.

---

## 4. Pruning Stale Refs

```bash
git fetch --prune
git config --global fetch.prune true

git branch -vv | grep ": gone]" | awk '{print $1}' | xargs git branch -D
```

Refs for branches deleted on the server accumulate forever otherwise. That last line removes every local branch whose upstream is gone.

---

## 5. The Commit Graph

```bash
git commit-graph write --reachable
git config fetch.writeCommitGraph true
```

A cache of the commit history's shape. Anything that walks history, including `log --graph`, `merge-base` and `branch --contains`, gets much faster.

---

## 6. Checking Integrity

```bash
git fsck
git fsck --full --strict
```

Verifies every object's checksum and finds dangling ones. Worth running after a disk problem or an interrupted operation.

---

## 7. Be Careful With prune

```bash
git gc --prune=now        # deletes unreachable objects immediately
```

> **Not while recovering**
> 
> Unreachable objects are exactly what the reflog recovers from. Running this during a recovery deletes what you are looking for.

---

