# Index File

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/index-file

The index is the staging area, and it is one binary file. Understanding what is actually in it removes a lot of confusion.

---

## 1. What It Holds

![The index listing paths with their blob hashes](../images/index-file/1785572947742-877676028.png)

```bash
git ls-files --stage
100644 3b18e51... 0    README.md
100755 a1c9f42... 0    build.sh
100644 7b1e4a8... 0    src/main.js
```

Mode, blob hash, stage number, path. It is a proposed tree for the next commit, stored flat.

---

## 2. It Is a Cache Too

```bash
ls -lh .git/index
stat .git/index
```

The index also stores each file's size and modification time. That is how `git status` can skip reading files that clearly have not changed.

On a large repository this is the difference between a status that takes a second and one that takes a minute.

---

## 3. A Real-Life Analogy

A packing list for a parcel that has not been sealed.

It says exactly what will be inside. You can add and remove items until you seal it, and sealing is the commit.

---

## 4. Stage Numbers

| Stage | Means |
|---|---|
| 0 | Normal no conflict |
| 1 | The common ancestor's version |
| 2 | Your version ours |
| 3 | Their version theirs |

```bash
git ls-files --unmerged
```

During a conflict, one path has three entries. That is exactly what a conflict is at the storage level, and resolving it means writing one stage zero entry.

---

## 5. Rebuilding It

```bash
rm .git/index
git reset          # rebuild from HEAD
```

The index can be deleted and regenerated. Doing so loses staged changes and nothing else, since every blob it referenced is already in the object database.

This is a genuine fix for a corrupt index, which is rare and does happen after a crash.

---

## 6. Commands That Touch It

```bash
git add file             # write a blob, update the entry
git rm --cached file     # remove the entry, keep the file
git reset file           # restore the entry from HEAD
git update-index --skip-worktree file   # ignore local changes
```

`--skip-worktree` is occasionally useful for a config file that must exist in the repository and be modified locally. It is also a good way to confuse yourself later.

---

## 7. Why Staged and Working Copies Diverge

```bash
git add file.txt
# edit file.txt again
git status          # the file appears in both sections
```

`git add` wrote a blob of the file as it was at that moment. Editing afterwards changes the working copy and not the index entry.

Committing records the staged blob. This is the mechanism behind the most common Git surprise.

---

