# Editing Commit History

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/editing-commit-history

Git can rewrite anything in its history. The question is never whether you can, only who else already has the version you are about to replace.

---

## 1. Rewriting Creates New Commits

![Rewritten history producing new hashes](../images/editing-commit-history/1785575213114-454337003.png)

```bash
git log --oneline
# abc1234 Third
# def5678 Second
# 9012abc First

git rebase -i HEAD~3        # after any change
# 7f3e9d1 Third        <- different hash
# 2b8c4a6 Second       <- different hash
# 9012abc First
```

Nothing is edited in place. New commits are built and the branch is moved, leaving the originals unreferenced.

---

## 2. The Tools

| Command | Reaches |
|---|---|
| git commit --amend | The last commit only |
| git rebase -i | Any range of recent commits |
| git filter-repo | The entire history every branch |
| git reset | Moves the branch pointer |

---

## 3. A Real-Life Analogy

Reprinting a book after it has already shipped.

The new edition is correct. Every copy already on a shelf still says the old thing, and reconciling them is now someone else's problem.

---

## 4. The Golden Rule

Do not rewrite history that others have pulled. On a personal branch, rewrite freely. On main or a shared branch, use `git revert` instead.

```bash
git revert abc1234        # a new commit that undoes an old one
```

A revert adds to history rather than replacing it, so nobody else has to do anything.

---

## 5. Rewriting the Whole History

```bash
pip install git-filter-repo

git filter-repo --path secrets.env --invert-paths
git filter-repo --email-callback '
  return email.replace(b"old@example.com", b"new@example.com")
'
```

This is what you use to remove a committed secret or fix an email across every commit. It rewrites every branch and tag, so every clone becomes invalid.

`git filter-branch` does the same thing and is deprecated because it is slow and easy to get wrong.

---

## 6. What Everyone Else Must Do

```bash
git fetch origin
git reset --hard origin/main        # discards local commits

# safer, if they have work to keep
git rebase --onto origin/main old-base
```

After a force push, a plain `git pull` creates a merge that reintroduces the old commits. Tell people exactly what to run, because the wrong recovery undoes the rewrite.

---

## 7. Nothing Is Gone Immediately

```bash
git reflog
git reset --hard HEAD@{3}

git gc --prune=now        # this is what actually deletes
```

Rewritten commits stay in the object database for about 90 days. Until garbage collection prunes them, any mistake is recoverable through the reflog.

---

