# Untracked Files

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/untracked-files

An untracked file exists on disk and Git has no record of it. It is the one category where Git offers no protection at all.

---

## 1. Git Does Not Look After Them

![The three ways untracked files behave differently](../images/untracked-files/1785573351793-183053341.png)

```bash
git status
Untracked files:
  (use "git add <file>..." to include in what will be committed)
        notes.txt
        build/output.bin
```

Git lists them and does nothing else. They are not committed, not stashed by default and not restored by any command.

---

## 2. The Danger

```bash
git clean -f          # deletes untracked files, permanently
git clean -fd         # including untracked directories
git clean -fdx        # including ignored files
```

There is no undo. Git never had a copy, so nothing can recover them.

```bash
git clean -n          # always run this first
git clean -nd
```

> **The habit that prevents the loss**
> 
> git clean -n lists exactly what would be deleted and changes nothing. Running it before every git clean -f takes two seconds and is the only safety net that exists.

---

## 3. A Real-Life Analogy

Something left on a desk that is not on any list.

The cleaner comes through and clears anything unlabelled. Nobody did anything wrong, and the item is gone.

---

## 4. Listing Them

```bash
git status --short | grep '^??'
git ls-files --others --exclude-standard
git ls-files --others --ignored --exclude-standard    # ignored ones
```

`--exclude-standard` applies your ignore rules, which is almost always what you want. Without it, every build artefact appears.

---

## 5. Stashing Them

```bash
git stash              # tracked files only
git stash -u           # include untracked
git stash -a           # include ignored files too
```

Plain `git stash` leaving untracked files behind is a common surprise. You stash, switch branch, and the new file is still sitting there.

---

## 6. They Survive Branch Switching

```bash
git checkout other-branch
# notes.txt is still here
```

Because Git does not track it, no branch has an opinion about it. That is occasionally convenient and occasionally the reason a stray file gets committed to the wrong branch.

---

## 7. Deciding What to Do With Them

- **Commit it** if it belongs in the project.
- **Ignore it** if it is generated or local, by adding it to `.gitignore`.
- **Delete it** if it was temporary.

Leaving them indefinitely is how repositories accumulate noise, and how a genuinely important untracked file eventually gets cleaned away.

---

