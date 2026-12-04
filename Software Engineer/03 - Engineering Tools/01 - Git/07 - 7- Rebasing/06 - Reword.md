# Reword

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/reword

`reword` changes a commit's message and leaves its changes alone. It is the safest thing you can do in an interactive rebase.

---

## 1. Editing the Message

![A message replaced while the changes stay the same](../images/reword/1785575617316-513790011.png)

```bash
git rebase -i HEAD~3

# pick   abc1234 Add login form
# reword def5678 wip
# pick   9012abc Add validation
```

Git replays the commits and pauses at the reworded one to open your editor. Save, quit, and the rebase carries on.

---

## 2. Why You Would

- A commit says wip or asdf
- The message has a typo you keep noticing
- The ticket number is wrong or missing
- The message describes what the change was going to be, not what it became

---

## 3. A Real-Life Analogy

Relabelling a box without unpacking it.

The contents are untouched. Only the writing on the outside changed, and that is what everyone reads.

---

## 4. The Last Commit Is Easier

```bash
git commit --amend             # just the last one
git rebase -i HEAD~5           # anything further back
```

No need for a rebase when the commit you want is the tip.

---

## 5. Rewording Several

```bash
git rebase -i HEAD~5
# reword three of the lines
```

Git stops at each in turn, oldest first. You get one editor per commit, which keeps them from being confused with each other.

---

## 6. The Hash Still Changes

```bash
git log --format="%h %s" -3        # before
git rebase -i HEAD~3
git log --format="%h %s" -3        # every hash from there down is new
```

A commit's hash covers its message, so rewording is a rewrite like any other. Every commit after it changes too, because their parent changed.

---

## 7. Do Not Reword Pushed Commits

```bash
git revert abc1234        # if it is already shared, add rather than rewrite
```

A better message is rarely worth forcing everyone else to reset their branch. On a personal branch before review, reword freely.

---

