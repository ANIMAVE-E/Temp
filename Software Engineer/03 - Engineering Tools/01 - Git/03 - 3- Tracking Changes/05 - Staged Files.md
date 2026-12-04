# Staged Files

*Git › 3: Tracking Changes*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/staged-files

A staged file is one whose current content will go into the next commit. Staging takes a snapshot at the moment you run `git add`.

---

## 1. It Is a Snapshot

![git add writing a blob at that moment](../images/staged-files/1785573351793-767934062.png)

```bash
git add file.txt        # a blob of the file as it is right now
```

The index stores a blob hash, not a reference to the file. Editing afterwards does not change what is staged.

---

## 2. Seeing What Is Staged

```bash
git diff --staged             # staged against the last commit
git diff --cached             # the same, older spelling
git status
git ls-files --stage
```

`git diff --staged` is the command to run before committing. It shows exactly what the commit will contain.

---

## 3. A Real-Life Analogy

A photocopy taken now.

Continuing to edit the original does not change the copy. Whatever you file is the copy, exactly as it was when you made it.

---

## 4. Unstaging

```bash
git restore --staged file.txt     # keep the changes, unstage them
git reset file.txt                 # the older spelling
git reset                          # unstage everything
```

None of these lose work. They only move the file from staged back to modified.

---

## 5. Staged and Modified at Once

```bash
git add file.txt
echo "more" >> file.txt
git status -s
MM file.txt
```

`MM` means modified in both columns. Committing takes the first version and leaves the second uncommitted.

```bash
git add file.txt        # stage the newer version too
```

---

## 6. Committing Only What Is Staged

```bash
git commit -m "Fix login timeout"     # only staged changes
git commit -a -m "..."                 # stage all tracked changes first
```

`-a` is convenient and gives up the point of staging. It also does not add untracked files, which catches people who expect it to commit everything.

---

## 7. Checking Before You Commit

```bash
git diff --staged --stat       # which files and how much
git diff --staged | grep -i -E 'password|secret|api_key|TODO'
```

That second line is worth putting in a pre-commit hook. Reviewing the staged diff catches debug code and credentials before they enter history, which is far easier than removing them afterwards.

---

