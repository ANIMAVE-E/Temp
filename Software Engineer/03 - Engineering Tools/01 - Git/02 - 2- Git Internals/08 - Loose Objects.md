# Loose Objects

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/loose-objects

A loose object is one object stored as one file. It is how Git writes everything initially, before packing.

---

## 1. Where They Live

![An object's hash split into a directory and a filename](../images/loose-objects/1785572947301-905777686.png)

```bash
git hash-object -w file.txt
a3f9c2d8e1b4f7a6c9d2e5b8a1f4c7d0e3b6a9f2

ls .git/objects/a3/
f9c2d8e1b4f7a6c9d2e5b8a1f4c7d0e3b6a9f2
```

The first two characters become a directory name and the remaining thirty eight become the filename. That split keeps any single directory from holding hundreds of thousands of files.

---

## 2. What Is In the File

```bash
cat .git/objects/a3/f9c2d...     # binary, zlib compressed
git cat-file -p a3f9c2d          # decompressed and readable
```

Each object is zlib compressed and prefixed with its type and size. `cat` shows nothing useful and `git cat-file` is the way to read them.

---

## 3. A Real-Life Analogy

Filing each page in its own envelope.

Simple to add one. Wasteful once there are thousands, which is why they eventually get bound into volumes.

---

## 4. They Accumulate

```bash
git count-objects -vH
count: 8420
size: 42.10 MiB
```

A repository with heavy activity and no packing accumulates loose objects quickly. Every `git add` writes at least one.

A high `count` with a small `in-pack` means `gc` has not run recently.

---

## 5. Unreachable Loose Objects

```bash
git fsck --unreachable
unreachable commit a3f9c2d...
unreachable blob 7b1e4a8...
```

A discarded commit or an amended one leaves objects nothing points at. They stay as loose objects until `gc` expires them.

That delay is the safety net. It is why `git fsck --lost-found` can sometimes recover work that no reflog entry mentions.

---

## 6. Cleaning Them Up

```bash
git gc                            # pack and prune normally
git prune --dry-run               # what would be removed
git gc --prune=now                # remove unreachable objects immediately
```

The default keeps unreachable objects for two weeks. `--prune=now` removes that grace period, which is what you want after removing a secret and not otherwise.

---

## 7. Creating One by Hand

```bash
echo "test content" | git hash-object -w --stdin
git cat-file -p <hash>
git fsck --unreachable     # it appears here, nothing points at it
```

Doing this once makes the object database concrete. You have written an object that exists, is addressable and belongs to no commit.

---

