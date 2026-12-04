# Checkout Previous Commit

*Git › 8: Undo & Recovery*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/checkout-previous-commit

Checking out an old commit lets you look at the project exactly as it was. Nothing is changed and nothing is lost.

---

## 1. Going Back to Look

![Checking out an old commit and returning to the branch](../images/checkout-previous-commit/1785585467105-830633933.png)

```bash
git log --oneline
git checkout abc1234
# You are in 'detached HEAD' state

# look around, run the tests
git checkout main        # back to where you were
```

---

## 2. Detached HEAD Is Expected

```bash
git switch --detach abc1234        # the explicit modern form
```

You are on a commit rather than a branch. That is fine for looking. Committing there creates work that no branch points at.

---

## 3. A Real-Life Analogy

Opening an old version of a document to check something.

Read it, close it, carry on with the current one. As long as you do not start typing, nothing can go wrong.

---

## 4. Just One File

```bash
git checkout abc1234 -- src/config.js
git restore --source=abc1234 src/config.js        # the same, clearer
```

This does not detach anything. It copies that file's old version into your working tree as an uncommitted change.

---

## 5. Checking Out a Tag

```bash
git checkout v2.1.0
npm install && npm test
git checkout main
```

Reproducing a bug reported against an old release usually starts here. The tag guarantees you are looking at exactly what shipped.

---

## 6. Working From an Old Point

```bash
git checkout -b hotfix/2.1.1 v2.1.0        # branch as you go

# or after the fact
git checkout -b keep-this
```

Creating a branch attaches `HEAD` and makes any commits safe. Do it before you start typing rather than after.

---

## 7. Uncommitted Changes Block It

```bash
git checkout abc1234
# error: Your local changes would be overwritten

git stash
git checkout abc1234
# later
git checkout main && git stash pop
```

Git refuses rather than overwriting your work. Stash, commit or discard first.

---

