# Commit Lifecycle

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-lifecycle

A change goes through three places before it becomes history. Understanding those three is what makes the rest of Git make sense.

---

## 1. The Three Areas

![A change moving from the working tree to the staging area to the repository](../images/commit-lifecycle/1785575212679-125917380.png)

```bash
# working tree, you edit a file
vim app.js

# staging area, you choose what goes in
git add app.js

# repository, it becomes permanent
git commit -m "Fix the login redirect"
```

---

## 2. Why the Middle Step Exists

Most version control systems commit whatever you changed. Git makes you choose, which sounds like extra work until the day you have three unrelated fixes in one file.

```bash
git add -p app.js        # pick individual hunks
```

The staging area is what lets you commit one of them now and leave the other two for later.

---

## 3. A Real-Life Analogy

A desk, a tray and a filing cabinet.

Work happens on the desk. Things ready to be filed go in the tray. When the tray looks right, everything in it goes into the cabinet together as one record.

---

## 4. Seeing Where Things Are

```bash
git status                 # a summary of all three
git diff                   # working tree against staging
git diff --staged          # staging against the last commit
git diff HEAD              # working tree against the last commit
```

Those three diffs answer three different questions. Knowing which one you want saves a lot of confusion about why a change is not showing.

---

## 5. What a Commit Actually Contains

```bash
git cat-file -p HEAD

# tree a3f9c2d...
# parent 8b1e4f6...
# author Asha <asha@example.com> 1754006400 +0100
# committer Asha <asha@example.com> 1754006400 +0100
#
# Fix the login redirect
```

A commit is a snapshot, not a diff. It points at a tree, which is the complete state of the project, plus one or more parents.

The diffs you see are calculated by comparing a commit to its parent. They are not stored.

---

## 6. Undoing at Each Stage

| Where the change is | How to undo it |
|---|---|
| Working tree | git restore file.txt |
| Staged | git restore --staged file.txt |
| Committed not pushed | git reset --soft HEAD~1 |
| Committed and pushed | git revert HEAD |

The further along a change is, the more careful the undo has to be. Once it is pushed, rewriting affects everyone else.

---

## 7. Skipping the Staging Area

```bash
git commit -am "Fix the login redirect"
```

`-a` stages every tracked file that changed. It is convenient and it is also how unrelated changes end up in the same commit.

It does not add new files, which catches people out when a file they created never makes it in.

---

