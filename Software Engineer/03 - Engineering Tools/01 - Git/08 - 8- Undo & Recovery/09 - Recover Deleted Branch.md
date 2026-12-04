# Recover Deleted Branch

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/recover-deleted-branch

Deleting a branch removes a pointer. The commits are untouched and the reflog remembers where the pointer was.

---

## 1. Finding the Tip

![The deleted branch tip found in the reflog](../images/recover-deleted-branch/1785585467105-963589625.png)

```bash
git branch -D feature/login
# Deleted branch feature/login (was abc1234).

git branch feature/login abc1234
```

Git prints the hash when it deletes. If the terminal is still open, that line is all you need.

---

## 2. When You Did Not Note It

```bash
git reflog | grep "feature/login"
# abc1234 HEAD@{14}: checkout: moving from feature/login to main

git branch feature/login abc1234
```

Any checkout away from the branch recorded its tip. That entry survives the deletion.

---

## 3. A Real-Life Analogy

Deleting a shortcut on your desktop.

The file is exactly where it was. You only removed the thing that made it easy to find.

---

## 4. The Branch's Own Reflog

```bash
ls .git/logs/refs/heads/
cat .git/logs/refs/heads/feature/login        # gone after deletion
```

Each branch has its own reflog, and deleting the branch deletes it. That is why you fall back to `HEAD`'s reflog, which records every branch you visited.

---

## 5. If the Remote Still Has It

```bash
git fetch origin
git checkout -b feature/login origin/feature/login

git ls-remote origin | grep login
```

Deleting locally does not touch the remote. Check there before doing anything clever.

---

## 6. On the Host

```bash
gh api repos/:owner/:repo/events --jq '.[] | select(.type=="DeleteEvent")'
```

GitHub keeps deleted branches recoverable from a closed pull request for a while, and the events API records the hash. Support can also restore recently deleted refs.

---

## 7. Last Resort

```bash
git fsck --lost-found
git log --graph --oneline $(git fsck --lost-found | awk '/dangling commit/ {print $3}')
```

This finds the commits even without a reflog entry. Recognising which dangling commit is yours is the hard part, and `git show` on each one settles it.

---

