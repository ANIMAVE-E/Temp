# Octopus Merge

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/octopus-merge

An octopus merge combines more than two branches in one commit. It is rare, and knowing it exists explains a few odd looking histories.

---

## 1. Many Parents

![Three branches combined into a single merge commit](../images/octopus-merge/1785575616895-914701318.png)

```bash
git merge feature/a feature/b feature/c
# Trying simple merge with feature/a
# Trying simple merge with feature/b
# Trying simple merge with feature/c
# Merge made by the 'octopus' strategy.
```

The resulting commit has four parents. Git chooses the octopus strategy automatically when you name more than one branch.

---

## 2. It Refuses Conflicts

```bash
git merge feature/a feature/b
# error: Merge requires file-level merging
# Automatic merge failed; fix conflicts and then commit the result.
```

Octopus only works when every branch merges cleanly. The moment there is a conflict it gives up and you merge them one at a time.

---

## 3. A Real-Life Analogy

Signing three separate agreements in one meeting.

It works because none of them contradict each other. If two disagreed, you would have to settle that first, in its own conversation.

---

## 4. Where You Actually See It

```bash
git log --graph --oneline
# *---.   Merge branches 'a', 'b' and 'c'
```

The Linux kernel uses these when a maintainer pulls several independent topic branches at once. Most teams go years without making one.

---

## 5. Reading the History

```bash
git show --format="%P" HEAD        # every parent hash
git log --graph --oneline -20
```

A merge commit with four parents makes `git log --graph` considerably harder to read, and `git bisect` harder to reason about. That is the main argument against them.

---

## 6. Reverting One

```bash
git revert -m 1 <octopus-merge>        # which parent is mainline?
```

The `-m` flag names which parent to treat as the mainline, and with four parents that choice matters. Reverting an octopus merge is genuinely awkward.

---

## 7. Merge One at a Time

```bash
git merge feature/a
git merge feature/b
git merge feature/c
```

Three ordinary merge commits, each revertable on its own and each easy to read. Unless you are maintaining a kernel, this is the better choice.

---

