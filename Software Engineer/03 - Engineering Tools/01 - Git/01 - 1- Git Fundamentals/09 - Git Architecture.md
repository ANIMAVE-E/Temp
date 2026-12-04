# Git Architecture

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-architecture

Underneath the commands, Git is a small content addressable database with a few files pointing into it. That is genuinely all it is.

---

## 1. Two Layers of Commands

![Porcelain commands built on plumbing commands over the object database](../images/git-architecture/1785572667422-919149368.png)

Git's own documentation splits its commands in two. Porcelain is what you type. Plumbing is what porcelain calls.

```bash
git commit          # porcelain
git hash-object     # plumbing
git cat-file        # plumbing
git update-ref      # plumbing
```

Plumbing commands are stable and scriptable. Porcelain is friendlier and its output may change between versions, which is why scripts should use plumbing.

---

## 2. What Is Inside .git

```bash
ls .git
HEAD  config  objects/  refs/  index  hooks/  logs/
```

| Thing | Holds |
|---|---|
| objects/ | Every blob tree commit and tag |
| refs/ | Branch and tag names pointing at commits |
| HEAD | Which branch you are on |
| index | The staging area |
| logs/ | The reflog where HEAD has been |

Delete `.git` and you have an ordinary folder. Everything Git knows is in there.

---

## 3. A Real-Life Analogy

A warehouse where every item is filed by a code derived from the item itself.

There is no catalogue of names in the warehouse. Names live on a separate board of labels, and each label points at a code.

---

## 4. Content Addressable Storage

```bash
echo "hello" | git hash-object --stdin
ce013625030ba8dba906f756967f9e9ca394464a
```

An object's name is a hash of its contents. Identical content always produces the same hash, so Git stores it once no matter how many times it appears.

This also means an object cannot be modified. Changing content produces a different hash, which is a different object.

---

## 5. Refs Are Just Files

```bash
cat .git/refs/heads/main
a3f9c2d8e1b4f7a6c9d2e5b8a1f4c7d0e3b6a9f2

cat .git/HEAD
ref: refs/heads/main
```

A branch is a file containing one commit hash. Creating a branch writes forty bytes. Deleting one removes a file.

That is why branching is instant, and it is the single most important thing to understand about Git's design.

---

## 6. Nothing Is Overwritten

Commits, trees and blobs are never modified. Operations that look like editing history actually create new objects and move a ref.

The old objects remain until garbage collection removes unreachable ones, which is exactly why the reflog can recover work that looked lost.

---

## 7. Looking Inside

```bash
git cat-file -t a3f9c2d      # what type of object
git cat-file -p a3f9c2d      # print its contents
git rev-parse HEAD           # which commit HEAD points at
git count-objects -vH        # how many objects and how large
```

These are worth running once on a real repository. Seeing a commit object printed as plain text makes the whole model concrete.

---

