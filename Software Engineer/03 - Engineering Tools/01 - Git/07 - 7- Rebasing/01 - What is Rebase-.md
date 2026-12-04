# What is Rebase?

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-rebase

Rebase takes your commits and replays them somewhere else. The changes are the same and the commits are new.

---

## 1. Moving the Base

![Commits replayed onto a new base with new hashes](../images/what-is-rebase/1785575617314-476825846.png)

```bash
git checkout feature/login
git rebase main

# before: feature branched from an old main
# after:  feature sits on top of the current main
```

Git works out the patch each of your commits introduced, then applies those patches one by one on top of the new base.

---

## 2. New Commits Not Moved Ones

```bash
git log --oneline
# abc1234 Add login form        <- before rebase

git rebase main
git log --oneline
# 7f3e9d1 Add login form        <- same change, different commit
```

A commit's hash covers its parent, so changing the parent must change the hash. The old commits still exist and nothing points at them.

---

## 3. A Real-Life Analogy

Rewriting your notes onto a fresh page that already has the latest agenda on it.

The content is yours and unchanged. The page it sits on is different, so it is physically a new document.

---

## 4. Why Bother

```bash
git log --oneline --graph main
# with merges
# *   Merge branch 'feature/login'
# |\
# | * Add login form
# |/
# * Previous work

# after rebasing
# * Add login form
# * Previous work
```

A linear history is easier to read, easier to bisect and easier to revert commit by commit. That readability is the whole argument.

---

## 5. Conflicts Come One at a Time

```bash
git rebase main
# CONFLICT in src/config.js
# fix it
git add src/config.js
git rebase --continue
```

A merge presents every conflict at once. A rebase presents them per commit, with the message of the commit that caused it, which is usually easier to reason about.

The cost is that you may resolve the same conflict several times, which `rerere` fixes.

---

## 6. Abort Is Always Safe

```bash
git rebase --abort           # back to exactly where you started
git rebase --skip             # drop the commit being applied
git rebase --continue         # after resolving
```

Until the rebase finishes, `--abort` restores everything. Even after it finishes, the reflog has the original tip.

---

## 7. Only on Your Own Branch

```bash
git rebase main               # your feature branch, fine
git push --force-with-lease

# never rebase main itself while others use it
```

Rebasing changes hashes, so anyone who pulled the old commits now has history that no longer exists upstream. On a personal branch that affects nobody.

---

