# Recursive Merge

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/recursive-merge

Sometimes two branches have more than one common ancestor. Recursive merge handles that by merging the ancestors first.

---

## 1. Multiple Merge Bases

![Two ancestors merged into a virtual base before the real merge](../images/recursive-merge/1785575616894-28639760.png)

```bash
git merge-base --all main feature
# 8b1e4f6...
# 2c9d3a1...        <- two of them
```

This happens after branches have been merged into each other before, which is common on any project running for a while.

---

## 2. What Git Does

It merges the two ancestors into a temporary commit that exists only in memory, then uses that as the base for a normal three way merge.

With three or more ancestors it repeats, which is where the name comes from.

---

## 3. A Real-Life Analogy

Two contracts that were both amended from the same original, then partly merged.

Before you can say who changed what, you have to work out what the agreed version was at the point they diverged. That is the reconstruction step.

---

## 4. It Is Mostly Invisible

```bash
git merge feature
# Merge made by the 'recursive' strategy.
# Merge made by the 'ort' strategy.
```

You do not ask for it and there is no decision to make. The only visible effect is the strategy name in the output.

---

## 5. ort Replaced It

```bash
git --version
# git version 2.34.0 or later uses ort by default
```

`ort` stands for ostensibly recursive's twin. It is a rewrite with the same semantics, much better rename detection and dramatically better performance on large repositories.

---

## 6. Useful Options

```bash
git merge -X ours feature           # prefer our side in conflicts
git merge -X theirs feature          # prefer their side
git merge -X ignore-space-change feature
git merge -X patience feature        # a different diff algorithm
```

Note that `-X ours` only affects conflicting hunks. It is not the same as `-s ours`, which discards their changes entirely.

---

## 7. Rename Detection

```bash
git merge -X find-renames=50% feature
git config merge.renameLimit 5000
```

If one side renames a file and the other edits it, the merge only works when Git spots the rename. `ort` is much better at this, which alone is a reason to be on a recent Git.

---

