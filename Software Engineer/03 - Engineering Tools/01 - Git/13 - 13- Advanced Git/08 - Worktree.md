# Worktree

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/worktree

A worktree is a second directory with a different branch checked out, sharing the same repository. It means no more stashing to look at another branch.

---

## 1. Two Directories One Repository

![Two working directories backed by one object store](../images/worktree/1785586170958-670098177.png)

```bash
git worktree add ../app-hotfix hotfix/2.1.1
git worktree add -b feature/new ../app-feature
git worktree list
git worktree remove ../app-hotfix
```

Both directories share the object database, so a commit made in one is immediately visible from the other.

---

## 2. Why It Beats Stashing

```bash
# without worktrees
git stash && git checkout hotfix && npm install
# fix, then
git checkout feature && npm install && git stash pop

# with worktrees
cd ../app-hotfix        # everything is already there
```

The build artifacts, the installed dependencies and the running dev server all stay where they were. That is the real saving.

---

## 3. A Real-Life Analogy

A second desk in the same office.

You walk over, and everything you were doing at the first desk is untouched. The filing cabinet is shared, so both desks see the same records.

---

## 4. Everyday Uses

- An urgent fix while a feature is half built
- Reviewing a colleague's branch while running your own
- Comparing two versions side by side
- Running a long test suite on one branch while working on another

---

## 5. One Branch One Worktree

```bash
git worktree add ../app-2 main
# fatal: 'main' is already checked out at '/path/to/app'

git worktree add --detach ../app-2 main        # detached, allowed
```

Git refuses to have the same branch checked out twice, which prevents two directories fighting over one branch pointer.

---

## 6. Cleaning Up

```bash
git worktree remove ../app-hotfix
rm -rf ../app-hotfix && git worktree prune        # if you deleted it manually
```

Deleting the directory without `remove` leaves stale administrative files. `prune` tidies them.

---

## 7. What Is Not Shared

```bash
# shared: objects, refs, config, stash
# per worktree: HEAD, index, working files
```

Each worktree has its own staging area and its own `HEAD`. Untracked files and `node_modules` are per directory, so each one needs its own install.

---

