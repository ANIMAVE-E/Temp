# Fixup

*Git › 7: Rebasing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/fixup

`fixup` is squash without the editor. It is the right choice for the small corrections that make up most of a messy branch.

---

## 1. Discarding the Message

![A commit folded in with its message thrown away](../images/fixup/1785575617316-220360037.png)

```bash
git rebase -i HEAD~3

# pick  abc1234 Add login form
# fixup def5678 fix typo
# fixup 9012abc actually fix it
```

All three become one commit with the first message. No editor opens, which on a branch with eight fixups saves a real amount of time.

---

## 2. The Automatic Workflow

```bash
git commit --fixup=abc1234
# creates a commit titled: fixup! Add login form

git rebase -i --autosquash main
# Git has already reordered it and marked it fixup
```

This is the pattern worth learning. While reviewing, make fixup commits pointing at the commit each one corrects, then autosquash at the end.

---

## 3. A Real-Life Analogy

A correction slip stapled to a document.

The correction gets applied and the slip is thrown away. Nobody needs a record that a comma was once in the wrong place.

---

## 4. Turning It On Permanently

```bash
git config --global rebase.autoSquash true
git config --global rebase.autoStash true
```

With both set, `git rebase -i main` handles fixups automatically and stashes any uncommitted work first. Two settings that remove most of the friction.

---

## 5. Finding the Right Target

```bash
git log --oneline -10
git commit --fixup=$(git log --format=%H -1 --  src/auth.js)
```

That second form targets the last commit that touched the file you just fixed, which is usually the one you want.

---

## 6. Responding to Review Comments

```bash
git commit --fixup=abc1234 -m "address review comment"
git push
```

Pushing the fixup commits separately means the reviewer can see exactly what changed since their comment. Autosquash them just before merging.

Force pushing during review destroys the reviewer's ability to see what moved.

---

## 7. Fixup With a New Message

```bash
git commit --fixup=reword:abc1234 -m "A better message"
```

Available from Git 2.32. It replaces the target's message rather than keeping it, which is `reword` done non interactively.

---

