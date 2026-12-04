# Maintaining Clean History

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/maintaining-clean-history

A clean history is not tidiness for its own sake. It is what makes `bisect`, `revert` and `blame` actually useful.

---

## 1. What It Takes

![Atomic commits good messages and tidying before merge](../images/maintaining-clean-history/1785586812192-89801411.png)

- One logical change per commit
- Messages that explain why
- Every commit builds and passes tests
- Tidy the branch before merging, not after

---

## 2. Tidy Before Merging

```bash
git rebase -i origin/main
# squash the wip commits, reword the vague ones
git push --force-with-lease
```

Local commits are free and disposable. What lands on main is the thing that will be read for years, so spending ten minutes on it is proportionate.

---

## 3. A Real-Life Analogy

The published paper against the lab notebook.

The notebook is messy and essential while working. Nobody wants it bound and put on the shelf.

---

## 4. Check Every Commit Builds

```bash
git rebase -i --exec "npm test" origin/main
```

This runs the tests after each commit and stops at the first failure. If a commit does not build, bisect will never land usefully on it.

---

## 5. Pick a Merge Style and Keep It

| Style | Gives |
|---|---|
| Squash and merge | One commit per pull request very linear |
| Rebase and merge | Every commit on main still linear |
| Merge commit | Branch structure preserved |

Any of them produces a readable history. Mixing all three does not.

---

## 6. Keep Noise Out

```bash
# .gitignore
node_modules/
dist/
.env
.DS_Store

git config --global core.excludesfile ~/.gitignore_global
```

Committed build output produces conflicts on every merge and enormous diffs that hide the real change.

---

## 7. Separate Formatting From Logic

```bash
git commit -m "style: run prettier across src"
git blame --ignore-rev abc1234 src/app.js

# .git-blame-ignore-revs
abc1234
```

A reformatting commit mixed with a logic change makes review impossible and destroys `blame`. Keeping them separate and listing the formatting commits in `.git-blame-ignore-revs` fixes both.

---

