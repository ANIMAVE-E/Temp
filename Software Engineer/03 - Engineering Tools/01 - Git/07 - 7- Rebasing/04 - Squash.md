# Squash

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/squash

`squash` in a rebase folds a commit into the one before it and lets you write a combined message.

---

## 1. Marking It

![Two commits combined with the editor opening for the message](../images/squash/1785575617315-269245782.png)

```bash
git rebase -i HEAD~2

# pick   abc1234 Add login form
# squash def5678 Add validation to the login form
```

The squashed commit joins the one above it. Git then opens an editor containing both messages so you can write one.

---

## 2. The Combined Message

```bash
# This is a combination of 2 commits.
# The first commit's message is:
Add login form

# This is the 2nd commit message:
Add validation to the login form
```

Delete both and write one clear message. Leaving the default produces a commit whose message is a list of the commits that no longer exist.

---

## 3. A Real-Life Analogy

Combining two paragraphs into one.

You do not just glue them together. You reread both and write the sentence that says what they were both getting at.

---

## 4. squash Against fixup

```bash
# squash: keeps both messages, opens the editor
# fixup:  keeps the first message, no editor
```

Use `squash` when the second commit's message adds information. Use `fixup` for the fix typo commits, which is most of them.

---

## 5. Squashing a Whole Branch

```bash
git rebase -i main
# pick   the first commit
# squash everything below

# or, much faster
git reset --soft $(git merge-base HEAD main)
git commit -m "Add login flow"
```

The `reset --soft` version does the same thing in two commands with no editor. It is worth remembering.

---

## 6. The First Line Cannot Be Squashed

```bash
# squash abc1234 First
# error: cannot 'squash' without a previous commit
```

There has to be something above to squash into. To fold the first commit of a branch into its base, rebase from one commit earlier.

---

## 7. It Rewrites History

```bash
git push --force-with-lease
```

Squashing changes hashes for every commit from that point on. On a pushed branch that needs a force push, and on a shared branch it should not be done at all.

---

