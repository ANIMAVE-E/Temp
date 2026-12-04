# Commit Recovery

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-recovery

Almost nothing in Git is actually deleted. A commit that seems gone is usually still there with nothing pointing at it.

---

## 1. The Reflog Knows

![Finding a lost commit in the reflog and restoring it](../images/commit-recovery/1785575213115-611355642.png)

```bash
git reflog
# abc1234 HEAD@{0}: reset: moving to HEAD~3
# def5678 HEAD@{1}: commit: The work you thought you lost
# 9012abc HEAD@{2}: commit: Earlier work

git reset --hard def5678
```

The reflog records every position `HEAD` has held, including ones no branch points at any more.

---

## 2. A Real-Life Analogy

A document deleted from a folder but still in the recycle bin.

It is not where you left it and it has not been destroyed. You need to know where to look and that the bin has not been emptied.

---

## 3. After a Hard Reset

```bash
git reset --hard HEAD~3        # oh no

git reflog
git reset --hard HEAD@{1}       # back to before the reset
```

`HEAD@{1}` is always where you were one move ago. This is the single most useful recovery command in Git.

---

## 4. After a Deleted Branch

```bash
git branch -D feature/login

git reflog | grep "feature/login"
git checkout -b feature/login abc1234
```

Deleting a branch only removes the pointer. The commits remain and the reflog holds the tip hash it was last at.

---

## 5. When the Reflog Has Nothing

```bash
git fsck --lost-found
# dangling commit abc1234...

git show abc1234
git merge abc1234
```

`git fsck` finds objects nothing references at all. It is the fallback when the reflog was cleared or the commit was made in a different clone.

---

## 6. Recovering a File Rather Than a Commit

```bash
git log --diff-filter=D -- path/to/file.js        # find the deleting commit
git checkout abc1234^ -- path/to/file.js
```

The caret means the commit before the deletion, which is where the file still existed. This works for a file removed years ago.

---

## 7. Act Sooner Rather Than Later

```bash
git config gc.reflogExpire "90 days"
git config gc.reflogExpireUnreachable "30 days"
```

Unreachable commits are pruned after about 30 days by default. Everything is recoverable within that window and nothing is guaranteed after it.

> **Do not run gc while recovering**
> 
> git gc --prune=now permanently deletes exactly the objects you are trying to find. Recover first tidy up afterwards.

---

