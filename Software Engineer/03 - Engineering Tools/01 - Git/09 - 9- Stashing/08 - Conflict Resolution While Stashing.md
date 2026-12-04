# Conflict Resolution While Stashing

*Git › 9: Stashing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/conflict-resolution-while-stashing

A stash applies as a patch, so it can conflict just like a merge. Git handles that carefully and keeps the entry.

---

## 1. The Entry Is Kept

![A conflicting pop leaving the entry on the stack](../images/conflict-resolution-while-stashing/1785585472134-338865958.png)

```bash
git stash pop
# CONFLICT (content): Merge conflict in src/config.js
# The stash entry is kept in case you need it again

git stash list        # still there
```

A successful pop drops the entry. A conflicting one does not, so a failed pop can never lose your work.

---

## 2. Resolving

```bash
git status                     # which files
# edit them, remove the markers
git add src/config.js
git stash drop                  # only once you are happy
```

There is no `git stash --continue`. Once resolved, you are simply in a normal working tree, and dropping the entry is the last step.

---

## 3. A Real-Life Analogy

Putting papers back on a desk someone else has been using.

Some of them clash with what is there now. The drawer stays shut until you have sorted out which version of each page is correct.

---

## 4. Backing Out

```bash
git checkout -- .              # discard the half applied result
git stash list                  # the entry is still there

git reset --hard                # if the conflict markers got everywhere
```

Because the entry survived, you can reset the working tree and try a different approach without losing anything.

---

## 5. Branching Instead

```bash
git reset --hard
git stash branch feature/recovered
```

This applies the stash onto the commit it was made from, where it will not conflict at all. It is the better answer when the conflict is large.

---

## 6. Untracked File Collisions

```bash
git stash pop
# error: could not restore untracked files from stash

mv src/newfile.js src/newfile.js.bak
git stash pop
```

A stashed untracked file cannot be restored over a file that now exists. Git refuses rather than overwriting, and moving the existing one aside clears it.

---

## 7. Avoiding Them

```bash
git stash                       # keep it short lived
git stash pop                    # same day, same branch

git config --global rerere.enabled true
```

Nearly every stash conflict comes from an entry that sat for weeks while the branch moved on. Keeping stashes short lived removes the problem entirely.

---

