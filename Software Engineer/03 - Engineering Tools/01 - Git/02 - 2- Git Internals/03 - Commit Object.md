# Commit Object

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-object

A commit ties a tree to a moment in history. It is a small text object and it is the whole basis of Git's history.

---

## 1. What It Contains

![Commits linked by parent pointers each naming a tree](../images/commit-object/1785572947300-28703076.png)

```bash
git cat-file -p HEAD
tree 9c4e2f1a8b3d6e5f2a7c4b9d1e8f3a6c5b2d7e4f
parent 7b1e4a8c2f5d9e3b6a1c4f7d0e3b6a9f2c5d8e1b
author Asha <asha@example.com> 1785492130 +0530
committer Asha <asha@example.com> 1785492130 +0530

Fix login timeout on slow connections
```

Five things. One tree, zero or more parents, an author, a committer and a message.

---

## 2. Author and Committer

These are usually the same person and they differ after a rebase or a cherry-pick.

The author is whoever originally wrote the change. The committer is whoever created this particular commit object. Rebasing preserves the author and updates the committer.

```bash
git log --format='%an authored, %cn committed' -3
```

---

## 3. A Real-Life Analogy

A dated note attached to a photograph of the whole desk.

The note says what changed, who did it and which note came before. The photograph is the tree.

---

## 4. Parents Define the Shape

| Parents | Means |
|---|---|
| Zero | The first commit in the repository |
| One | An ordinary commit |
| Two | A merge of two branches |
| Three or more | An octopus merge |

```bash
git log --graph --oneline
git cat-file -p HEAD | grep parent | wc -l
```

---

## 5. The Hash Covers Everything

A commit's hash is computed over its tree, its parents, the author and committer lines and the message.

Change any one of those and you get a different commit. Amending a message produces a new commit object, not an edited one.

---

## 6. Why Rewriting Cascades

```bash
git rebase -i HEAD~5
# all five commits get new hashes
```

A commit includes its parent's hash. Change one commit and its child's hash changes, and so on to the tip.

This is the mechanical reason rewriting shared history causes trouble, and it is worth understanding rather than memorising.

---

## 7. Commits Are Snapshots

A commit names a complete tree. It does not store a diff against its parent.

Diffs are computed on demand by comparing two trees. That is why `git show` is doing work each time and why it is still fast, since unchanged subtrees are skipped by hash.

---

