# Revert

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/revert

`git revert` creates a new commit that undoes an old one. It is the safe way to undo something everyone already has.

---

## 1. Undoing by Adding

![A new commit undoing an old one without rewriting history](../images/revert/1785585467105-584855360.png)

```bash
git revert abc1234
# creates: Revert "Add the feature that broke production"
```

The original commit stays in history. A new commit applies the inverse of its changes.

---

## 2. Revert Against Reset

|  | revert | reset |
|---|---|---|
| History | Grows | Rewritten |
| Safe when shared | Yes | No |
| Force push needed | No | Yes |
| Original visible | Yes | No |

On main, always revert. On your own unpushed branch, either works and reset is tidier.

---

## 3. A Real-Life Analogy

A correcting entry in an accounts ledger.

You do not tear the page out. You add a line that cancels the earlier one, and the audit trail shows both.

---

## 4. Reverting a Merge

```bash
git revert -m 1 <merge-commit>
```

A merge has two parents, so Git needs to know which side to keep. `-m 1` means keep the first parent, which is the branch you merged into.

> **Reverting a merge blocks re-merging**
> 
> Git now thinks those commits are present. To bring the branch back you have to revert the revert first.

---

## 5. Several at Once

```bash
git revert HEAD~3..HEAD                        # a range, newest first
git revert --no-commit abc1234 def5678
git commit -m "Revert the failed rollout"
```

`--no-commit` stages the reversals without committing, so several become one commit.

---

## 6. Conflicts

```bash
git revert abc1234
# CONFLICT in src/app.js

# fix it
git add src/app.js
git revert --continue
git revert --abort        # or give up
```

Reverting an old commit whose lines have since changed will conflict. That is Git telling you the undo is not mechanical.

---

## 7. Reverting a Revert

```bash
git revert <the-revert-commit>
```

Perfectly normal. It reapplies the original change, and it is how you bring back a feature that was reverted during an incident.

---

