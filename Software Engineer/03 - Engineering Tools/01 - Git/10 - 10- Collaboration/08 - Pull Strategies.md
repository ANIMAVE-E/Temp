# Pull Strategies

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/pull-strategies

`git pull` can merge, rebase or refuse. Which one it does depends on configuration most people never set.

---

## 1. The Three

![Merge rebase and fast forward only](../images/pull-strategies/1785585818763-319718963.png)

```bash
git pull                    # merge, the default
git pull --rebase           # replay your commits on top
git pull --ff-only          # only if it is a fast forward
```

---

## 2. What Each Leaves Behind

| Strategy | Result when you have diverged |
|---|---|
| merge | A merge commit with a generated message |
| rebase | Your commits replayed new hashes |
| ff-only | An error nothing happens |

---

## 3. A Real-Life Analogy

Three ways to handle two versions of a document arriving at once.

Staple them together, retype yours onto the new one, or refuse to accept it until someone decides. All three are reasonable in different situations.

---

## 4. The Merge Commit Problem

```bash
git log --oneline
# 7f3e9d1 Merge branch 'main' of github.com:company/app
# 2b8c4a6 Merge branch 'main' of github.com:company/app
# 8b1e4f6 Merge branch 'main' of github.com:company/app
```

A busy repository where everyone pulls with merge fills up with these. They carry no information and make the graph hard to read.

---

## 5. Rebase for Your Own Work

```bash
git config --global pull.rebase true
```

Your local commits get replayed on top of what came down, so history stays linear. It is the right default for a personal branch.

It rewrites your unpushed commits, which is fine because nobody else has them.

---

## 6. ff-only Is the Safest

```bash
git config --global pull.ff only

git pull
# fatal: Not possible to fast-forward, aborting.

git rebase origin/main        # then decide explicitly
```

It never does anything surprising. When your branch has diverged, it stops and lets you choose, which is the moment where the choice actually matters.

---

## 7. Autostash

```bash
git config --global rebase.autoStash true
git pull --rebase --autostash
```

Stashes your uncommitted work, rebases, then restores it. Without this, a pull with a dirty tree just refuses.

---

