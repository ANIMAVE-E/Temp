# Splitting Commits

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/splitting-commits

Sometimes a commit turns out to be doing three things. Splitting it is fiddly the first time and straightforward once you have done it twice.

---

## 1. The Sequence

![A commit marked for edit reset then committed in parts](../images/splitting-commits/1785575212682-298602557.png)

```bash
git rebase -i HEAD~3
# change pick to edit on the commit you want to split

git reset HEAD~                    # unstage its changes, keep the files
git add -p                          # stage the first part
git commit -m "First change"
git add -p
git commit -m "Second change"

git rebase --continue
```

---

## 2. What Each Step Does

`edit` stops the rebase with that commit applied and checked out. `git reset HEAD~` then removes the commit but leaves all its changes in the working tree.

From there you are simply making new commits, and `--continue` replays everything that came after.

---

## 3. A Real-Life Analogy

Unpacking a box that was packed too quickly.

Everything comes out, then goes back into three labelled boxes. The contents are unchanged and now each box can be moved on its own.

---

## 4. Splitting by File

```bash
git reset HEAD~
git add src/auth.js
git commit -m "Fix session expiry"
git add src/ui.js
git commit -m "Update the login form layout"
```

When the split is along file boundaries this is much simpler than hunk by hunk. Check `git status` at the end to be sure nothing was left behind.

---

## 5. Splitting Within a File

```bash
git add -p src/app.js
# y  stage this hunk
# n  skip it
# s  split this hunk into smaller ones
# e  edit the hunk manually
```

`s` splits a hunk when two unrelated changes are adjacent. `e` lets you edit the staged version line by line, which is the escape hatch when `s` cannot split far enough.

---

## 6. Check Each Part Builds

```bash
git stash                # put the unstaged remainder aside
npm test                 # test what is committed so far
git stash pop
```

A split that leaves the first commit broken defeats the purpose. Stashing the remainder is how you test each piece in isolation.

---

## 7. If It Goes Wrong

```bash
git rebase --abort        # back to where you started
git reflog                 # if you already finished
```

`--abort` during a rebase is completely safe and returns the branch to its original state. Nothing is lost until you force push.

---

