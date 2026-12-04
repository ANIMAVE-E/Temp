# Public vs Private Rebase

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/public-vs-private-rebase

The only question that decides whether a rebase is safe is whether anyone else already has those commits.

---

## 1. The Test

![Whether anyone else has pulled the commits deciding the answer](../images/public-vs-private-rebase/1785575617544-482425979.png)

```bash
git log origin/feature/login..HEAD        # unpushed, definitely private
git branch -r --contains abc1234           # which remote branches have it
```

Unpushed commits are private by definition. Pushed to a branch only you use is effectively private. Pushed to main is public.

---

## 2. What Goes Wrong

```bash
# you rebase and force push
# a colleague runs git pull
# Git merges the old and new versions
# every commit now appears twice
```

Their local branch still has the original commits, so a pull merges two versions of the same work. The duplicates are then extremely awkward to untangle.

---

## 3. A Real-Life Analogy

Editing a document before or after circulating it.

Before, you just save. After, everyone has a copy of the old version and reconciling them is now a group effort.

---

## 4. Public History Uses Revert

```bash
git revert abc1234                    # one commit
git revert -m 1 <merge-commit>        # a merged branch
git revert --no-commit abc1234 def5678 && git commit
```

A revert adds a new commit that undoes an old one. History grows rather than changing, so nobody else has to do anything.

---

## 5. If You Must Rewrite Public History

```bash
# 1. tell everyone first, and agree a time
# 2. everyone pushes their work
# 3. do the rewrite and force push
# 4. everyone runs:
git fetch origin
git reset --hard origin/main
```

This is what you do after committing a secret. It is a coordinated operation, not something to do quietly on a Friday afternoon.

---

## 6. Protect main

```bash
# branch protection: block force pushes on main
```

Making the mistake impossible is better than a convention. Turn it on for main and any release branch.

---

## 7. Grey Areas

```bash
git branch -r --contains abc1234
gh pr view --json headRefName,reviews
```

A pushed feature branch under review is technically public. In practice rebasing it is fine if you tell the reviewer, and a fixup commit is usually kinder.

When in doubt, ask. A message costs less than an hour of someone else's recovery.

---

