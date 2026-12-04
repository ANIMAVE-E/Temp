# Split Commit

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/split-commit

Splitting takes one commit and turns it into several. It uses `edit` plus a reset, and the sequence is worth memorising.

---

## 1. The Steps

![A commit reset and recommitted in parts](../images/split-commit/1785575617317-360756775.png)

```bash
git rebase -i HEAD~3
# mark the commit as edit

git reset HEAD~                    # remove the commit, keep the changes
git add -p                          # stage the first part
git commit -m "First change"
git add -p
git commit -m "Second change"

git rebase --continue
```

---

## 2. Why reset HEAD~ Works

A mixed reset moves the branch back one commit and unstages everything, leaving the files exactly as the commit left them.

From Git's point of view you now have uncommitted changes and are free to commit them however you like.

---

## 3. A Real-Life Analogy

Splitting a shopping receipt for two people.

Everything comes off the receipt, then goes onto two new ones. The total is identical and now each person has their own record.

---

## 4. Splitting by File

```bash
git reset HEAD~
git add src/auth.js && git commit -m "Fix session expiry"
git add src/ui.js && git commit -m "Update the login layout"
git status                                  # nothing should be left
```

Much simpler than splitting within a file. Check `git status` at the end, because a forgotten file silently ends up in the next commit.

---

## 5. Splitting Within a File

```bash
git add -p src/app.js
# y stage this hunk, n skip, s split it smaller, e edit it by hand
```

`s` splits a hunk when two changes are adjacent. `e` opens the hunk in an editor for the cases `s` cannot handle.

---

## 6. Test Each Part

```bash
git stash                # set the remainder aside
npm test
git stash pop
```

A split where the first commit does not build has not achieved anything, since bisect would still be useless on it.

---

## 7. Splitting the Last Commit

```bash
git reset HEAD~
# commit in parts, no rebase needed
```

When the commit you want to split is the tip, skip the rebase entirely. That is the case most of the time.

---

