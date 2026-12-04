# Tree Object

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/tree-object

A tree is a directory listing. It gives names and permissions to blobs and to other trees.

---

## 1. What Is In One

![A tree naming blobs and other trees](../images/tree-object/1785572947300-831733470.png)

```bash
git cat-file -p HEAD^{tree}
100644 blob 3b18e51...    README.md
100755 blob a1c9f42...    build.sh
040000 tree 7b1e4a8...    src
```

Four columns. Mode, type, hash, name. Directories are trees pointing at other trees, exactly like a real file system.

---

## 2. The Modes

| Mode | Means |
|---|---|
| 100644 | A normal file |
| 100755 | An executable file |
| 120000 | A symbolic link |
| 040000 | A directory meaning another tree |
| 160000 | A submodule commit |

Git records only whether a file is executable. It does not track the full Unix permission set, which is why cloning a repository gives you sensible defaults rather than the original modes.

---

## 3. A Real-Life Analogy

The index page of a folder.

It lists what is inside and where each thing can be found. The contents live elsewhere and the page only names them.

---

## 4. Identical Directories Share a Tree

A tree's hash is derived from its entries. Two directories with the same contents produce the same tree object.

Comparing two commits can therefore skip an entire directory in one comparison, because identical hashes mean identical content all the way down.

---

## 5. Git Does Not Track Empty Directories

```bash
mkdir emptydir
git status        # nothing to commit
```

A tree lists files. A directory with no files produces no entry, so it cannot be represented.

```bash
touch emptydir/.gitkeep
git add emptydir/.gitkeep
```

The convention is a placeholder file. `.gitkeep` is not a Git feature, it is just a filename people agreed on.

---

## 6. Building One by Hand

```bash
git write-tree              # a tree from the current index
git ls-tree HEAD            # the tree of the current commit
git ls-tree -r HEAD         # recursively, all files
```

`git ls-tree -r` is genuinely useful. It lists every tracked file with its blob hash, which is handy for scripting.

---

## 7. Why Checkout Is Fast

Checking out a commit means reading its tree and writing the files it names. There is no chain of diffs to apply.

Git also skips subtrees whose hash matches what is already on disk, so switching branches only touches files that actually differ.

---

