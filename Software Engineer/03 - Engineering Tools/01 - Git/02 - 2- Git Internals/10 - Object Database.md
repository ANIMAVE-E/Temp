# Object Database

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/object-database

The object database is everything under `.git/objects`. It is where all four object types are stored and it is append only in practice.

---

## 1. Content Addressed

![The layout of the objects directory](../images/object-database/1785572947301-905777686.png)

```bash
ls .git/objects
00/  a3/  7b/  info/  pack/
```

Two character directories hold loose objects. `pack/` holds pack files. `info/` holds metadata about alternates and packs.

---

## 2. Objects Are Immutable

Nothing in the object database is ever modified. An object's name is derived from its content, so changing content produces a different object.

Every operation that looks like editing history is actually writing new objects and moving a ref to point at them.

---

## 3. A Real-Life Analogy

An archive where nothing is ever amended.

A correction is filed as a new document and the index is updated to point at it. The original is still there and can still be retrieved.

---

## 4. Checking Integrity

```bash
git fsck
git fsck --full --strict
git fsck --lost-found
```

`fsck` verifies that every object's content matches its hash and that all references resolve. Corruption is rare and this is how you confirm it.

`--lost-found` writes unreachable objects into a directory where you can inspect them, which is a genuine last resort for recovering work.

---

## 5. Alternates

```bash
cat .git/objects/info/alternates
/shared/repos/project.git/objects
```

A repository can borrow objects from another. That is how `git clone --shared` avoids duplicating a large object database.

It is also a hazard. Deleting the source repository breaks every clone that borrowed from it, and the failure appears long afterwards.

---

## 6. Size

```bash
git count-objects -vH
du -sh .git/objects
git gc && du -sh .git/objects     # compare before and after
```

Running `gc` on a repository that has never been packed often reduces it dramatically. That is the most common answer to why is my `.git` so large.

---

## 7. Removing Something Permanently

```bash
git filter-repo --path secrets.txt --invert-paths
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

Deleting a file in a new commit does not remove it from the database. Every commit that contained it still points at the blob.

Genuine removal means rewriting history, expiring the reflog and pruning. Everyone else then has to reclone, because their copies still have the object.

---

