# Partial Stash

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/partial-stash

You do not have to stash everything. Git can stash selected files or selected hunks and leave the rest alone.

---

## 1. Choosing Hunks

![Selected hunks stashed with the rest left in the working tree](../images/partial-stash/1785585471828-55270409.png)

```bash
git stash push -p
# Stash this hunk [y,n,q,a,d,e,?]?
```

Same interface as `git add -p`. Answer `y` to stash a hunk and `n` to keep it in your working tree.

---

## 2. By Path

```bash
git stash push src/config.js
git stash push src/ui/ src/api/
git stash push -m "config only" src/config.js
```

Simpler than hunk selection when the split falls along file lines.

---

## 3. A Real-Life Analogy

Clearing half the desk.

The paperwork for the other job goes in the drawer. What you are working on right now stays exactly where it is.

---

## 4. Keeping the Index

```bash
git add src/ready.js
git stash push --keep-index

npm test                    # tests exactly what is staged
git commit
git stash pop
```

This is the proper way to check that a commit works in isolation before making it. The unstaged noise is out of the way and comes back afterwards.

---

## 5. Stashing Untracked Files Selectively

```bash
git stash push -u src/newfile.js
git stash push -u -m "new files only" src/new/
```

Without `-u`, naming an untracked path does nothing, because the stash only considers tracked files by default.

---

## 6. Splitting Work in Progress

```bash
git stash push -p -m "the refactor"
git commit -am "Fix the bug"        # commit what is left
git stash pop                        # bring the refactor back
```

A good way to get one clean commit out of a session where two things got mixed together.

---

## 7. Check What Remains

```bash
git status
git diff
git stash show -p stash@{0}
```

After a partial stash it is easy to be wrong about what is where. Two diffs settle it in a few seconds.

---

