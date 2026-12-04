# Stash Drop

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/stash-drop

`git stash drop` removes an entry without applying it. `git stash clear` removes all of them.

---

## 1. Removing Entries

![One entry dropped against the whole stack cleared](../images/stash-drop/1785585471829-667706121.png)

```bash
git stash drop                 # the most recent
git stash drop stash@{2}       # a specific one
git stash clear                 # every entry, no confirmation
```

---

## 2. Look Before Dropping

```bash
git stash show -p stash@{2}
git stash list --date=relative
```

There is no prompt and no undo in the command itself. Ten seconds looking at the diff is worth it.

---

## 3. A Real-Life Analogy

Emptying a drawer into the bin.

Quick and final. Worth glancing inside first, because the drawer is exactly where people put things they meant to come back to.

---

## 4. clear Is Blunt

```bash
git stash clear
```

No confirmation and no report of what it removed. On a stack you have not looked at in weeks, that could be a day's work.

> **List before clearing**
> 
> git stash list costs nothing and is the only thing standing between you and deleting something you wanted.

---

## 5. Recovering a Dropped Entry

```bash
git stash drop
# Dropped stash@{0} (abc1234def...)

git stash apply abc1234def
```

Git prints the hash when it drops. If the terminal is still open, recovery is one command.

---

## 6. When You Did Not Note the Hash

```bash
git fsck --unreachable | grep commit | awk '{print $3}' | \
  xargs -I{} git log -1 --format="%h %ci %s" {} | grep WIP
```

Stash entries are commits whose messages start with WIP on or On. This finds unreachable ones, and the timestamp usually identifies the right entry.

---

## 7. Keeping the Stack Short

```bash
git stash list | wc -l
```

More than three or four entries usually means the stash is being used as long term storage. Anything worth keeping for more than a day belongs on a branch, where it is visible.

---

