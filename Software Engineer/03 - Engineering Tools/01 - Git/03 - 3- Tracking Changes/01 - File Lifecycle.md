# File Lifecycle

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/file-lifecycle

Every file Git knows about is in one of four states. Learning the cycle removes most of the confusion around `git status`.

---

## 1. The Four States

![A file moving between untracked staged unmodified and modified](../images/file-lifecycle/1785573351791-186856213.png)

| State | Means |
|---|---|
| Untracked | Git has never seen this file |
| Staged | Ready to go into the next commit |
| Unmodified | Matches the last commit |
| Modified | Differs from the last commit |

---

## 2. Reading git status

```bash
git status
Changes to be committed:
  modified:   src/login.js        # staged

Changes not staged for commit:
  modified:   src/styles.css      # modified

Untracked files:
  notes.txt                        # untracked
```

Three sections, three states. Unmodified files are not listed at all, which is why a clean repository prints almost nothing.

---

## 3. A Real-Life Analogy

Paper moving across a desk.

A new sheet nobody has filed is untracked. A sheet in the outgoing pile is staged. A filed copy is unmodified, and a filed copy you have written on is modified.

---

## 4. Moving Between Them

```bash
git add file.txt              # untracked or modified -> staged
git commit                    # staged -> unmodified
# editing a file               # unmodified -> modified
git restore --staged file.txt # staged -> modified
git restore file.txt          # modified -> unmodified, discards work
```

That last one is the only transition that loses anything, because it throws away changes Git never recorded.

---

## 5. A File Can Be in Two States

```bash
git add file.txt
# edit file.txt again
git status
  Changes to be committed:   modified: file.txt
  Changes not staged:        modified: file.txt
```

The staged snapshot and the working copy differ. Committing takes the staged version and leaves the newer edits behind.

---

## 6. Short Status

```bash
git status -s
M  src/login.js       # staged
 M src/styles.css     # modified
MM src/auth.js        # both
?? notes.txt          # untracked
A  newfile.js         # added
```

Two columns. The first is the staging area and the second is the working directory. Once you can read it, `-s` is much faster than the full output.

---

## 7. Removing and Renaming

```bash
git rm file.txt              # delete and stage the deletion
git rm --cached file.txt     # stop tracking, keep the file
git mv old.txt new.txt       # rename and stage it
```

`git rm --cached` is what you want after accidentally committing something that should have been ignored. It removes it from Git and leaves it on disk.

---

