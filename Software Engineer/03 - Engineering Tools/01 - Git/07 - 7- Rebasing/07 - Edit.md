# Edit

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/edit

`edit` pauses the rebase with a commit checked out so you can change anything about it.

---

## 1. Stopping There

![The rebase pausing so the commit can be changed](../images/edit/1785575617316-84789119.png)

```bash
git rebase -i HEAD~3

# pick abc1234 Add login form
# edit def5678 Add validation
# pick 9012abc Add tests
```

Git applies commits up to and including the marked one, then stops and hands you the working tree.

---

## 2. What You Can Do There

```bash
# change files, then
git add .
git commit --amend

# or add a new commit
git commit -m "An extra step"

# or split it
git reset HEAD~

git rebase --continue
```

Anything is allowed. You are on a normal detached `HEAD` with the commit already applied.

---

## 3. A Real-Life Analogy

Pausing an assembly line at one station.

Everything up to that point is built. You adjust that one part and press the button to carry on.

---

## 4. Splitting a Commit

```bash
# at the edit pause
git reset HEAD~                    # unstage it, keep the files
git add -p
git commit -m "First part"
git add -p
git commit -m "Second part"
git rebase --continue
```

This is the main reason people use `edit`. `git reset HEAD~` removes the commit and leaves its changes in the working tree.

---

## 5. Removing a File From an Old Commit

```bash
# at the edit pause
git rm --cached secrets.env
git commit --amend
git rebase --continue
```

This works for one commit. If the file exists in many commits, `git filter-repo` is the right tool.

---

## 6. Checking Where You Are

```bash
git status
# interactive rebase in progress; onto 8b1e4f6
# Last command done: edit def5678

git rebase --edit-todo        # change the remaining plan
```

`git status` during a rebase tells you what has been done and what is left. `--edit-todo` lets you change your mind about the rest.

---

## 7. Do Not Forget to Continue

```bash
git rebase --continue
git rebase --abort           # if you have changed your mind entirely
```

A rebase left paused is easy to walk away from. The branch is in a detached state until you continue or abort, and a later `git checkout` will complain.

---

