# Atomic Commits

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/atomic-commits

An atomic commit does one thing. It is the habit that makes history readable, reverts safe and bisect useful.

---

## 1. One Change per Commit

![Unrelated changes split into separate commits](../images/atomic-commits/1785575212681-432676660.png)

```bash
# not atomic
git commit -m "Fix login, update deps, rename helper, add logging"

# atomic
git commit -m "Fix redirect loop on expired session"
git commit -m "Bump express to 4.19.2"
git commit -m "Rename formatDate to formatIsoDate"
git commit -m "Log failed login attempts"
```

---

## 2. The Test

Can you describe the commit in one sentence without using the word and? If not, it is doing more than one thing.

A message reading fix bug and refactor is telling you where the split should have been.

---

## 3. A Real-Life Analogy

Receipts for a work trip.

One receipt covering the hotel, the taxi and dinner is impossible to claim partially. Three receipts let you claim two and question the third.

---

## 4. What It Buys You

- `git revert` undoes exactly one thing and nothing else
- `git bisect` lands on a commit small enough to read
- A code review can approve most of a branch and question one commit
- `git log` reads like a changelog rather than a diary

---

## 5. Splitting What You Already Have

```bash
git add -p                      # stage selected hunks
git commit -m "First change"
git add -p
git commit -m "Second change"

git reset HEAD~                  # or unstage a whole commit first
```

`git add -p` walks through each hunk and asks. It is the single most useful command for keeping commits clean.

---

## 6. Atomic Is Not Tiny

```bash
# one commit, correctly
git commit -m "Rename User.email to User.emailAddress"
```

A rename touching forty files is still one change. Atomic means one logical idea, not one file or one line.

Splitting a rename across commits is worse, because the intermediate commits do not build.

---

## 7. Every Commit Should Build

```bash
git rebase -i --exec "npm test" main
```

This runs the tests after every commit in the branch. If one fails, that commit was not self contained and bisect would have been useless on it.

Worth running once before opening a pull request on anything with more than a few commits.

---

