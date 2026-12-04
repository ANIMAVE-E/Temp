# Interactive Patch

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/interactive-patch

`git add -p` walks through your changes hunk by hunk and asks about each one. It is the tool that makes atomic commits possible.

---

## 1. Hunk by Hunk

![Each hunk offered for staging individually](../images/interactive-patch/1785586170956-497136418.png)

```bash
git add -p
# Stage this hunk [y,n,q,a,d,s,e,?]?
```

| Key | Does |
|---|---|
| y | Stage this hunk |
| n | Do not stage it |
| s | Split it into smaller hunks |
| e | Edit the hunk manually |
| q | Quit |
| a | Stage this and all remaining in the file |
| d | Skip this and all remaining in the file |

---

## 2. A Real-Life Analogy

Sorting post into piles as you open it.

You look at each item once and decide where it goes. The alternative is one pile that has to be sorted later, by which point you have forgotten half of it.

---

## 3. Splitting a Session's Work

```bash
git add -p
git commit -m "Fix the session expiry bug"
git add -p
git commit -m "Rename formatDate to formatIsoDate"
git status                                     # what is left
```

Two unrelated changes made in the same hour become two commits. That is what makes the history revertable and bisectable.

---

## 4. When s Cannot Split Far Enough

```bash
# press e to edit the hunk
# lines starting with - are removals, + are additions
# delete a + line to leave it unstaged
# change a - to a space to keep that line
```

Manual editing is fiddly and it is the escape hatch when two changes are on adjacent lines.

---

## 5. The Same Interface Elsewhere

```bash
git add -p            # stage selectively
git reset -p           # unstage selectively
git checkout -p        # discard selectively
git stash push -p      # stash selectively
git restore -p         # restore selectively
```

Learning the keys once gives you all five. `git checkout -p` is particularly good for removing debug logging.

---

## 6. Review While You Stage

Because `-p` shows you every line you are about to commit, it doubles as a self review. A surprising number of stray console statements get caught here.

---

## 7. Check Before Committing

```bash
git diff --staged        # exactly what will be committed
git diff                  # what is left behind
git stash --keep-index && npm test && git stash pop
```

That last line tests only the staged changes, which is the proper way to be sure a partial commit stands on its own.

---

