# Recover Lost Commits

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/recover-lost-commits

A commit that no branch points at is unreachable, not deleted. Getting it back is a matter of finding its hash.

---

## 1. Two Ways to Find It

![Finding an unreachable commit and making it reachable again](../images/recover-lost-commits/1785585467105-506854147.png)

```bash
git reflog                       # every position HEAD has held
git fsck --lost-found            # every object nothing references
```

The reflog is the first place to look and covers almost every case. `fsck` is the fallback when the reflog has been cleared.

---

## 2. Reading the Reflog

```bash
git reflog
# 7f3e9d1 HEAD@{0}: reset: moving to HEAD~3
# abc1234 HEAD@{1}: commit: The work you want back
# def5678 HEAD@{2}: commit: Earlier work

git show abc1234        # confirm it is the right one
```

---

## 3. A Real-Life Analogy

A book removed from the catalogue but still on the shelf.

Nobody can find it by searching. It is exactly where it always was, and if you know the shelf number you can walk straight to it.

---

## 4. Bringing It Back

```bash
git branch recovered abc1234        # safest, creates a branch
git cherry-pick abc1234              # apply it to the current branch
git reset --hard abc1234             # move the branch to it
```

Creating a branch is the least destructive option and gives you time to look before deciding.

---

## 5. When the Reflog Has Nothing

```bash
git fsck --lost-found
# dangling commit abc1234...
# dangling blob def5678...

git show abc1234
ls .git/lost-found/commit/
```

`fsck` finds commits made in a different clone, or ones whose reflog entries expired. It lists everything unreferenced, so there may be a lot of noise.

---

## 6. Searching by Content

```bash
git log --all --oneline -S "the function name"
git fsck --lost-found | awk '{print $3}' | xargs -I{} git show --stat {} | grep -B5 "filename"
```

When you cannot recognise the commit from its message, searching for a string you know it introduced usually finds it.

---

## 7. Act Before gc Runs

```bash
git config gc.reflogExpireUnreachable "90 days"

# do not run this while recovering
git gc --prune=now
```

Unreachable objects are pruned after about 30 days by default. Until then everything is recoverable, and `gc --prune=now` is what actually deletes them.

---

