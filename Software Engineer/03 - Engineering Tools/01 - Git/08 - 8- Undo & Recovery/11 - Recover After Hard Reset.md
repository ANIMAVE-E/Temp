# Recover After Hard Reset

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/recover-after-hard-reset

A hard reset destroys uncommitted work and only hides committed work. Which of those you lost decides whether recovery is possible.

---

## 1. The Dividing Line

![Recovery depending on whether the work was committed](../images/recover-after-hard-reset/1785585471826-307780361.png)

```bash
git reset --hard HEAD~3

git reflog
# abc1234 HEAD@{1}: commit: The three commits you just removed
git reset --hard HEAD@{1}
```

Committed work is one command away. Uncommitted work was never written to the object database and cannot be recovered.

---

## 2. The Fastest Route

```bash
git reset --hard ORIG_HEAD
```

`ORIG_HEAD` is set to the previous tip by reset, merge and rebase. If the hard reset was the last thing you did, this is the whole recovery.

---

## 3. A Real-Life Analogy

A photograph taken before rearranging a room.

Anything visible in the photo can be put back. Anything that was only in your head at the time cannot.

---

## 4. Staged But Not Committed

```bash
git fsck --lost-found
# dangling blob abc1234...

git show abc1234 > recovered-file.js
```

`git add` writes the file into the object database as a blob, even without a commit. Staged work destroyed by a hard reset is often recoverable this way.

You get the content without a filename, so you have to recognise it.

---

## 5. Never Staged

There is nothing in Git to recover from. Try your editor's local history, which VS Code and the JetBrains editors both keep, or a filesystem snapshot if the machine has one.

```bash
ls ~/Library/Application\ Support/Code/User/History/        # VS Code on macOS
```

---

## 6. Confirming What You Lost

```bash
git reflog --date=iso
git show HEAD@{1} --stat
git diff HEAD HEAD@{1}
```

Before resetting back, look at what the old tip contained. It saves resetting to the wrong entry and having to work it out twice.

---

## 7. Making It Unlikely

```bash
git config --global alias.save '!git add -A && git commit -m "wip"'
git config --global rebase.autoStash true
```

Committing often, even with a message of wip, means a hard reset can never take more than a few minutes of work. The commits can be squashed later.

---

