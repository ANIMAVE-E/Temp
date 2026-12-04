# Blob Object

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/blob-object

A blob is the simplest Git object. It holds the contents of a file and absolutely nothing else.

---

## 1. Content With No Identity

![File contents hashed into a blob with no name attached](../images/blob-object/1785572947300-39834587.png)

```bash
echo "hello world" | git hash-object -w --stdin
3b18e512dba79e4c8300dd08aeb37f8e728b8dad

git cat-file -p 3b18e51
hello world
```

No filename, no path, no permissions, no timestamp. Just bytes and the hash derived from them.

---

## 2. Why That Matters

Two files with identical content anywhere in the repository share one blob. A file copied into twenty directories is stored once.

Renaming a file changes no blob at all. Only the tree that names it differs, which is why Git detects renames by comparing content rather than by recording them.

---

## 3. A Real-Life Analogy

A photograph filed by what it shows rather than by its caption.

The same photograph appearing in three albums is still one photograph. Only the album pages listing it differ.

---

## 4. Looking at Them

```bash
git cat-file -t HEAD:README.md      # blob
git cat-file -s HEAD:README.md      # size in bytes
git cat-file -p HEAD:README.md      # the contents
git rev-parse HEAD:README.md        # the blob hash
```

---

## 5. How the Hash Is Computed

```bash
printf 'blob 12\0hello world\n' | shasum
3b18e512dba79e4c8300dd08aeb37f8e728b8dad
```

Git prefixes the content with the type and length, then hashes the result. That prefix is why a blob and a tree with identical bytes get different hashes.

---

## 6. Blobs Are Never Modified

Editing a file and committing creates a new blob. The old one stays in the object database, referenced by every commit that used it.

This is why history is cheap to browse and why a repository grows even when files shrink.

---

## 7. Finding Large Blobs

```bash
git rev-list --objects --all |
  git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' |
  awk '$1=="blob"' | sort -k3 -n | tail -10
```

This finds the biggest blobs in the entire history. It is the first step when a repository has become unreasonably large, usually because somebody committed a binary.

---

