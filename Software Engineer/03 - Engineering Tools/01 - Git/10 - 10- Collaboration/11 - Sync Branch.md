# Sync Branch

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/sync-branch

Keeping a feature branch current with main is the same choice as always: rebase or merge, decided by whether anyone else has the branch.

---

## 1. The Two Ways

![Rebase for a private branch merge for a shared one](../images/sync-branch/1785585819400-950710787.png)

```bash
git fetch origin

git rebase origin/main        # private branch, clean history
git merge origin/main          # shared branch, safe
```

---

## 2. Rebase for Your Own Branch

```bash
git checkout feature/login
git fetch origin
git rebase origin/main
git push --force-with-lease
```

Your commits end up on top of the current main. The pull request diff then shows only your changes, which makes review much easier.

---

## 3. A Real-Life Analogy

Updating your working copy against the latest plans.

Do it weekly and each change is small. Do it once at the end and you discover the foundations moved.

---

## 4. Merge When Others Are on It

```bash
git merge origin/main
# creates a merge commit, nobody has to reset
```

If a colleague has the branch checked out, rebasing forces them to recover. A merge commit is ugly and costs them nothing.

---

## 5. How Often

```bash
git fetch origin
git log --oneline HEAD..origin/main | wc -l        # how far behind
```

Daily on anything that lasts more than a day. Once the count is in the hundreds, syncing has become a project of its own.

---

## 6. Handling Conflicts

```bash
git rebase origin/main
# CONFLICT
# fix
git add .
git rebase --continue

git config --global rerere.enabled true
```

With `rerere` on, a conflict you resolved during yesterday's sync is resolved automatically today.

---

## 7. Checking Where You Are

```bash
git status
# Your branch and 'origin/main' have diverged

git rev-list --left-right --count origin/main...HEAD
# 12  3        <- main is 12 ahead, you have 3 commits
```

That count is the quickest way to see whether a sync is due.

---

