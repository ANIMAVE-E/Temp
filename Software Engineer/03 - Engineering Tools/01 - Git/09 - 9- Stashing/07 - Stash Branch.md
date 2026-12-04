# Stash Branch

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/stash-branch

`git stash branch` creates a branch from the commit the stash was made on and applies the stash there. It is the answer to a stash that will not apply.

---

## 1. What It Does

![A branch created from the original commit with the stash applied](../images/stash-branch/1785585472132-296900360.png)

```bash
git stash branch feature/recovered
# Switched to a new branch 'feature/recovered'
# the stash is applied and the entry dropped
```

Three steps in one: create the branch from the original base, apply the stash, drop the entry.

---

## 2. Why It Avoids Conflicts

```bash
git stash apply
# CONFLICT, main has moved on since

git stash branch feature/recovered
# no conflict, the base is exactly where the stash was made
```

The stash records which commit it was made on. Branching from that commit means the changes apply against the code they were written for.

---

## 3. A Real-Life Analogy

Unpacking a box back into the room it was packed in.

Everything fits, because the room has not been rearranged. Unpacking it into a room that has been redecorated is where the trouble starts.

---

## 4. Promoting Stashed Work

```bash
git stash list
# stash@{0}: On main: three days of experimental work

git stash branch experiment/new-parser stash@{0}
git commit -am "Experimental parser"
```

Work that turned out to be worth keeping should become a branch. This is the cleanest route from stash to branch.

---

## 5. Naming an Entry

```bash
git stash branch feature/recovered stash@{2}
```

Without an argument it uses `stash@{0}`. Naming an older entry works the same way.

---

## 6. It Needs a Clean Tree

```bash
git stash branch feature/recovered
# error: your local changes would be overwritten

git stash                       # stash the current work too
git stash branch feature/recovered stash@{1}
```

It has to switch branches, so uncommitted changes get in the way. Stash them first and the numbering shifts by one.

---

## 7. Merging the Result Back

```bash
git checkout main
git merge feature/recovered
# or rebase it first if main has moved a long way
```

The branch is based on an old commit, so it may need rebasing before it merges cleanly. That is the same conflict you avoided, deferred until you have committed the work.

---

