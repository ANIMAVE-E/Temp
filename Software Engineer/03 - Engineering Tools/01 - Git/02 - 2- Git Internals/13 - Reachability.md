# Reachability

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/reachability

An object is reachable if you can get to it by following references. Everything Git keeps and everything it deletes comes down to this one idea.

---

## 1. The Rule

![Objects kept because a ref reaches them and collected when nothing does](../images/reachability/1785572947744-884861949.png)

Start from every branch, tag and reflog entry. Follow commits to their parents and their trees, and trees to their blobs.

Everything you touch is reachable and is kept. Everything else is eventually deleted.

---

## 2. What This Explains

- Deleting a branch does not immediately delete its commits.
- An amended commit still exists until the reflog expires.
- A hard reset can be undone, because the reflog still reaches the old commits.
- A repository shrinks after `gc`, because unreachable objects are finally removed.

---

## 3. A Real-Life Analogy

A warehouse that discards anything no index card mentions.

Removing a card does not empty the shelf that day. The next stocktake finds the item with no card and clears it.

---

## 4. Checking

```bash
git fsck --unreachable
git fsck --dangling
git rev-list --objects --all | wc -l     # reachable objects
```

`dangling` means an object nothing points at directly. It is often an amended commit or a discarded stash.

---

## 5. The Reflog Keeps Things Alive

```bash
git reflog
git reflog expire --expire=90.days --all
```

Every position HEAD and each branch has held is recorded with a timestamp. Those entries count as references.

This is why a commit you reset away is still recoverable for weeks. Expiring the reflog is what actually makes it collectable.

---

## 6. Deliberately Making Something Unreachable

```bash
git reflog expire --expire=now --all
git gc --prune=now
```

Both steps are needed. Rewriting history leaves the old commits reachable through the reflog, so a secret is still in the repository until the reflog is cleared.

---

## 7. Recovering Something Unreachable

```bash
git fsck --lost-found
ls .git/lost-found/commit/
git show <hash>
git branch recovered <hash>
```

As long as `gc` has not pruned it, an unreachable commit can be found and given a branch name, which makes it reachable again.

This works surprisingly often. The two week default grace period exists precisely so that it can.

---

