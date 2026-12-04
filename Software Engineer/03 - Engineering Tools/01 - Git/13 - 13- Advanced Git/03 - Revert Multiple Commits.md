# Revert Multiple Commits

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/revert-multiple-commits

Reverting several commits works the same way as one, with a choice about whether you want one revert commit or many.

---

## 1. As One Commit

![A range reverted together into a single commit](../images/revert-multiple-commits/1785586170955-838898143.png)

```bash
git revert --no-commit abc1234 def5678 9012abc
git commit -m "Revert the failed checkout rollout"

git revert -n HEAD~3..HEAD
git commit -m "Revert the last three commits"
```

`--no-commit` stages each reversal without committing, so they end up as one.

---

## 2. As Separate Commits

```bash
git revert HEAD~3..HEAD
# three revert commits, newest reverted first
```

Useful when you might want to un-revert one of them later. One commit is tidier when the whole change is being backed out.

---

## 3. Order Matters

```bash
git revert abc1234 def5678        # oldest first, likely to conflict
git revert def5678 abc1234        # newest first, applies cleanly
```

Revert in reverse chronological order. Undoing an old change before a newer one that built on it will conflict.

A range like `HEAD~3..HEAD` already does this for you.

---

## 4. A Real-Life Analogy

Unpacking a suitcase.

Take out what you put in last. Reaching for the bottom item first means everything above it falls out.

---

## 5. Reverting a Merge Instead

```bash
git revert -m 1 <merge-commit>
```

If the commits arrived through one merge, reverting that merge is one command instead of ten. It is almost always the better route.

---

## 6. Range Boundaries

```bash
git revert abc1234..def5678        # excludes abc1234
git revert abc1234^..def5678       # includes it
```

Ranges in Git are exclusive of the first commit. The caret is how you include it, and forgetting it is why one commit is sometimes left behind.

---

## 7. Verify Afterwards

```bash
git diff abc1234^ HEAD        # should be empty if you reverted everything
npm test
```

Diffing against the commit before the first reverted one is the quickest check that the revert was complete.

---

