# Merge Performance

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/merge-performance

Merges are normally instant. When one takes minutes, there is usually a specific cause worth finding.

---

## 1. What Makes It Slow

![The usual causes of a slow merge](../images/merge-performance/1785575617313-912608615.png)

- A very large working tree, so checking out the result takes time
- A merge base far in the past, meaning a huge diff on both sides
- Many renames, since rename detection is quadratic in the worst case
- Large binary files, which cannot be merged and must be copied

---

## 2. Upgrade Git First

```bash
git --version
```

The `ort` strategy in Git 2.34 and later is often an order of magnitude faster than the old recursive one, especially on repositories with many files.

On a large monorepo this is the single biggest improvement available.

---

## 3. A Real-Life Analogy

Merging two versions of a filing system.

A few folders takes minutes. Ten thousand folders where half have been renamed takes a day, and most of that day is spent working out which folder is which.

---

## 4. Rename Detection Limits

```bash
git config merge.renameLimit 10000
git config diff.renameLimit 10000

git merge --no-renames feature        # skip it entirely
```

Git gives up on rename detection past a limit and warns you. Raising the limit is slower but correct, and turning renames off produces a much worse merge.

---

## 5. Keep the Merge Base Close

```bash
git merge-base --is-ancestor origin/main HEAD || git rebase origin/main
```

Merging daily means the base is a day old and the diff is small. Merging after three months means comparing three months of changes on both sides.

---

## 6. Big Files Do Not Belong Here

```bash
git count-objects -vH
git rev-list --objects --all | git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' | sort -k2 -n -r | head
```

Binary assets make every merge and checkout slower. Git LFS keeps a pointer in the repository and the file elsewhere, which fixes it properly.

---

## 7. Measuring

```bash
GIT_TRACE_PERFORMANCE=1 git merge feature
GIT_TRACE2_PERF=1 git merge feature
```

These print timings for each internal phase. If most of the time is in rename detection, that tells you exactly which knob to turn.

---

