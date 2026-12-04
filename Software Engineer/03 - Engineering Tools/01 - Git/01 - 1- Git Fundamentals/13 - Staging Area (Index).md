# Staging Area (Index)

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/staging-area-index

The staging area is the thing that makes Git different from most version control systems. It is also the part beginners find pointless until they need it.

---

## 1. What It Is For

![Choosing some changes from many to build one focused commit](../images/staging-area-index/1785572667961-918716351.png)

You changed ten files this afternoon for three unrelated reasons. Committing all of them together produces a commit nobody can review or revert cleanly.

Staging lets you build each commit deliberately from the pieces that belong together.

```bash
git add src/login.js src/auth.js
git commit -m "Fix session timeout on login"

git add src/styles.css
git commit -m "Correct header alignment"
```

---

## 2. It Is a File

```bash
ls -lh .git/index
git ls-files --stage | head
```

The index is a single binary file listing every path with its blob hash and mode. It is a proposed tree for the next commit.

Knowing it is a file explains why `git add` is instant. It writes a blob and updates one entry.

---

## 3. A Real-Life Analogy

A pile on the desk before it goes in the folder.

You gather the pages that belong to one document, check them, and only then file them together. Everything else stays on the desk for the next document.

---

## 4. Adding and Removing

```bash
git add file.txt              # stage one file
git add .                     # stage everything below here
git add -u                    # stage modifications, not new files
git restore --staged file.txt # unstage, keep the changes
```

`git add .` is convenient and it is how debug files and credentials get committed. `git status` before committing catches that.

---

## 5. Staging Part of a File

```bash
git add -p file.txt
```

This walks through each hunk of changes and asks whether to stage it. You can commit the bug fix and leave the debug logging unstaged.

It is the single most useful Git feature that people do not know about.

---

## 6. Staged and Working Copies Can Differ

```bash
git add file.txt        # stage the current version
# edit file.txt again
git status
  Changes to be committed:   modified: file.txt
  Changes not staged:        modified: file.txt
```

The same file appears twice. Git staged a snapshot at the moment you ran `add`, and you have since changed it further.

Committing now records the staged version and leaves the newer edits uncommitted. This surprises people the first time.

---

## 7. Skipping It

```bash
git commit -a -m "message"        # stage all tracked changes and commit
```

`-a` stages every tracked file that changed and commits in one step. It does not add untracked files.

Convenient for a small fix. It gives up the whole benefit of staging, so it is worth resisting as a habit.

---

