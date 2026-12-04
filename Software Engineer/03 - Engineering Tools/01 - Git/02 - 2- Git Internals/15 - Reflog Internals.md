# Reflog Internals

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/reflog-internals

The reflog records every position a reference has held. It is local, it is not shared, and it is the reason almost nothing committed is ever truly lost.

---

## 1. What It Records

![The reflog still naming commits that nothing else reaches](../images/reflog-internals/1785572947744-339067669.png)

```bash
git reflog
a3f9c2d HEAD@{0}: commit: Fix login timeout
7b1e4a8 HEAD@{1}: reset: moving to HEAD~1
9c4e2f1 HEAD@{2}: checkout: moving from feature to main
```

Every entry has the resulting hash, a position and a description of what moved it.

---

## 2. It Is Files

```bash
cat .git/logs/HEAD
ls .git/logs/refs/heads/
```

There is one log for HEAD and one per branch. Each line has the old hash, the new hash, who did it, when and why.

---

## 3. A Real-Life Analogy

A sign in book at a door.

It does not stop anyone moving. It records where they went, so afterwards you can retrace the path exactly.

---

## 4. Recovering With It

```bash
git reset --hard HEAD~3        # regret this immediately
git reflog
git reset --hard HEAD@{1}      # back to before the reset
```

This is the single most valuable thing to know about Git. A destructive command is almost always undoable through the reflog.

```bash
git reflog show feature        # a specific branch's history
git checkout -b rescue HEAD@{5}
```

---

## 5. It Is Purely Local

Reflogs are not cloned, fetched or pushed. Your reflog describes what you did on your machine.

A fresh clone has an almost empty reflog. Recovering someone else's lost commit means asking them to look in theirs.

---

## 6. Time Based References

```bash
git show HEAD@{yesterday}
git diff HEAD@{2.days.ago} HEAD
git show main@{1.week.ago}
```

These resolve through the reflog, so they only work as far back as its entries go and only on the machine that made them.

---

## 7. Expiry

```bash
git reflog expire --expire=90.days --all
git reflog delete HEAD@{2}
git reflog expire --expire=now --all      # clear it entirely
```

Reachable entries default to ninety days and unreachable ones to thirty. After that, `gc` can collect what they were protecting.

Clearing the reflog is a deliberate act with one common reason, which is making sure a removed secret is genuinely gone.

---

