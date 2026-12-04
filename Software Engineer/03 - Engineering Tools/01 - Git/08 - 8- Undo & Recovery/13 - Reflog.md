# Reflog

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/reflog

The reflog records every position `HEAD` has held. It is the reason almost nothing in Git is truly lost.

---

## 1. A Log of Moves

![The reflog recording every position HEAD has held](../images/reflog/1785585471827-262040934.png)

```bash
git reflog
# 7f3e9d1 HEAD@{0}: rebase finished: returning to refs/heads/main
# abc1234 HEAD@{1}: commit: Add validation
# def5678 HEAD@{2}: checkout: moving from feature to main
# 9012abc HEAD@{3}: reset: moving to HEAD~2
```

Every commit, checkout, reset, merge, rebase and pull adds an entry. `HEAD@{0}` is now and the numbers count backwards.

---

## 2. It Is Local and Private

```bash
cat .git/logs/HEAD
```

The reflog is not pushed, not fetched and not shared. Your colleague's reflog knows nothing about your resets.

A fresh clone starts with an empty reflog, which is why recovery has to happen in the clone where the mistake was made.

---

## 3. A Real-Life Analogy

Browser history.

The pages you visited are recorded even when you closed the tabs. It is on your machine only, and it expires eventually.

---

## 4. Time Based References

```bash
git reflog --date=iso
git show HEAD@{yesterday}
git show HEAD@{2.hours.ago}
git diff HEAD@{'1 week ago'} HEAD
```

Very useful for what did this file look like on Monday, without needing to know any hashes.

---

## 5. Per Branch

```bash
git reflog show main
git reflog show feature/login
git reflog show origin/main        # how the remote tracking ref moved
```

`origin/main`'s reflog shows what each fetch brought in, which is how you find commits that a force push removed from the remote.

---

## 6. The Standard Recoveries

```bash
git reset --hard HEAD@{1}                    # undo the last destructive move
git branch recovered HEAD@{5}                # branch from an old position
git cherry-pick $(git reflog --format=%H | sed -n 3p)
```

---

## 7. Expiry

```bash
git config gc.reflogExpire "90 days"
git config gc.reflogExpireUnreachable "30 days"

git reflog expire --expire=now --all        # clear it, rarely a good idea
```

Reachable entries last about 90 days and unreachable ones about 30. That window is your recovery time, so act sooner rather than later.

---

