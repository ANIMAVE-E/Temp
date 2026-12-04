# Wrong Branch Commits

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/wrong-branch-commits

Committing to the wrong branch is easy to do and easy to fix. What you do depends on whether it has been pushed.

---

## 1. The Two Cases

![The fix depending on whether the commit was pushed](../images/wrong-branch-commits/1785586812191-29383384.png)

```bash
git log --oneline -3        # confirm what you committed
git status                   # confirm which branch you are on
```

---

## 2. Not Pushed

```bash
git log --oneline -1                     # note the hash
git checkout correct-branch
git cherry-pick abc1234

git checkout wrong-branch
git reset --hard HEAD~1
```

Copy it where it belongs, then remove it from where it does not. Note the hash before resetting or you are going through the reflog.

---

## 3. Several Commits

```bash
git checkout correct-branch
git cherry-pick abc1234..def5678

git checkout wrong-branch
git reset --hard abc1234
```

A range works the same way. Remember the first commit in a range is excluded, so `abc1234` is the last good commit.

---

## 4. A Real-Life Analogy

Filing a document in the wrong folder.

Move it to the right one and remove it from the wrong one. Straightforward, until you have already photocopied the wrong folder for everyone.

---

## 5. Already Pushed

```bash
git checkout correct-branch
git cherry-pick abc1234
git push

git checkout wrong-branch
git revert abc1234
git push
```

On a shared branch, revert rather than reset. It leaves the mistake visible in history and nobody else has to do anything.

---

## 6. Committed to main by Accident

```bash
git branch feature/thing            # save the work on a branch
git reset --hard origin/main         # put main back
git checkout feature/thing
```

Creating the branch first means the commits are safe before you move main. Branch protection is what stops this reaching the remote.

---

## 7. Preventing It

```bash
git config --global core.pager 'less -R'
# show the branch in your shell prompt
```

Almost every instance of this is not noticing which branch you were on. A branch name in the prompt fixes it permanently.

---

