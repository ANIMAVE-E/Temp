# Git Object Model

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-object-model

Git stores everything as one of four object types. Once you know them, most of Git's behaviour follows logically.

---

## 1. Four Types

![A commit pointing to a tree that points to blobs and other trees](../images/git-object-model/1785572667422-900762518.png)

| Type | Represents |
|---|---|
| blob | The contents of a file |
| tree | A directory listing |
| commit | A snapshot plus metadata |
| tag | An annotated pointer to a commit |

---

## 2. Blobs Hold Content Only

A blob contains a file's bytes and nothing else. No filename, no permissions, no path.

That is why moving a file costs nothing. The blob is unchanged and only the tree that names it differs.

```bash
git cat-file -p HEAD:README.md    # the blob's contents
```

---

## 3. Trees Hold Names

```bash
git cat-file -p HEAD^{tree}
100644 blob a3f9c2d...    README.md
040000 tree 7b1e4a8...    src
```

A tree lists names with their modes and the hash of what they point at. Directories are trees pointing at other trees.

This is exactly a file system, expressed as immutable objects.

---

## 4. Commits Point at a Tree

```bash
git cat-file -p HEAD
tree 9c4e2f1...
parent 7b1e4a8...
author Asha <asha@example.com> 1785492130 +0530
committer Asha <asha@example.com> 1785492130 +0530

Fix login timeout
```

A commit names one tree, which is the entire project at that moment, plus its parent commits and the metadata.

The parent link is what makes history a chain. Following parents backwards walks the whole project's past.

---

## 5. A Real-Life Analogy

A photograph album.

Each photo is a blob. A page listing which photos are on it is a tree. A dated note saying this is how the album looked, and here is the previous version, is a commit.

---

## 6. Snapshots Not Diffs

This is the most common misconception. Git does not store what changed. Each commit points at a complete tree of the project.

Files that did not change point at the same blobs as before, so nothing is duplicated. Diffs are calculated when you ask for them, not stored.

---

## 7. Why This Design Is Fast

Checking out an old commit means reading one tree and writing the files it names. There is no chain of patches to apply.

Comparing two commits means comparing two trees, and identical subtrees have identical hashes, so whole directories can be skipped in one comparison.

---

