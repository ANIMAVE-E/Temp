# Force Push

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/force-push

A force push replaces the remote branch with yours, whatever was there. It is necessary after a rewrite and dangerous everywhere else.

---

## 1. What It Does

![The remote history replaced leaving orphans for anyone who pulled](../images/force-push/1785585819401-664653589.png)

```bash
git push
# ! [rejected] main -> main (non-fast-forward)

git push --force
```

A normal push is refused when it would remove commits from the remote. Force says do it anyway.

---

## 2. Why You Need It

```bash
git rebase origin/main
git commit --amend
git rebase -i main
```

Any rewrite changes hashes, so your branch no longer contains the commits the remote has. There is no way to publish it except by replacing the branch.

---

## 3. A Real-Life Analogy

Replacing the pages of a shared binder without telling anyone.

Your version is now the official one. Anyone who was reading the old pages is holding something that no longer exists.

---

## 4. What It Does to Colleagues

```bash
# on their machine
git pull
# merges the old and new versions
# every commit appears twice
```

Their local branch still has the original commits. Pulling merges two versions of the same work, and untangling that is genuinely unpleasant.

---

## 5. Use force-with-lease

```bash
git push --force-with-lease        # refuses if the remote moved
git push --force                    # never checks
```

`--force-with-lease` compares the remote against what you last fetched. If someone pushed since, it refuses instead of destroying their commit.

```bash
git config --global alias.pushf 'push --force-with-lease'
```

---

## 6. Never on Shared Branches

```bash
# branch protection: block force pushes on main and release/*
```

Force pushing main affects everyone who has cloned. Make it impossible rather than relying on care.

---

## 7. Recovering From One

```bash
git reflog                                  # if you did it
git reflog show origin/main                  # if someone else did
gh api repos/:owner/:repo/events              # the host recorded the old hash
```

The commits are still in someone's object database. Acting quickly matters, because garbage collection eventually removes them.

---

