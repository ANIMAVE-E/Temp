# References (Refs)

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/references-refs

A ref is a human readable name for a commit hash. Branches and tags are both refs, and they are both just files.

---

## 1. Where They Live

![The three kinds of ref under the refs directory](../images/references-refs/1785572947301-431311008.png)

```bash
find .git/refs -type f
.git/refs/heads/main
.git/refs/heads/feature/login
.git/refs/tags/v1.0.0
.git/refs/remotes/origin/main

cat .git/refs/heads/main
a3f9c2d8e1b4f7a6c9d2e5b8a1f4c7d0e3b6a9f2
```

Forty characters and a newline. That is a branch.

---

## 2. The Three Namespaces

| Path | Holds |
|---|---|
| refs/heads/ | Local branches |
| refs/tags/ | Tags |
| refs/remotes/ | Your record of remote branches |

`refs/remotes/origin/main` is not the remote's branch. It is your local note of where it was when you last fetched.

---

## 3. A Real-Life Analogy

Labels on a shelf of unlabelled boxes.

Every box has a code stamped on it. The labels are separate and say which box is current, which was the release, and which one the other office had last time you checked.

---

## 4. Why Branching Is Instant

```bash
time git branch experiment
real    0m0.008s
```

Creating a branch writes one small file. Deleting one removes it. Nothing is copied and no history is duplicated.

That single design decision is why modern Git workflows are built around branches, and why SVN workflows were not.

---

## 5. Packed Refs

```bash
cat .git/packed-refs
# pack-refs with: peeled fully-peeled sorted
a3f9c2d... refs/heads/main
7b1e4a8... refs/tags/v1.0.0
```

With many refs, Git collects them into one file rather than thousands of tiny ones. Both forms are read transparently.

A ref can exist in only one of the two places, so do not be surprised when `.git/refs/heads` looks nearly empty on a large repository.

---

## 6. Working With Them

```bash
git show-ref                     # every ref and its hash
git for-each-ref --sort=-committerdate refs/heads
git update-ref refs/heads/main abc1234
git symbolic-ref HEAD
```

`for-each-ref` sorted by date is the tidiest way to see which branches were worked on recently.

---

## 7. Refs Keep Objects Alive

Garbage collection removes objects that no ref can reach. A commit with no branch, tag or reflog entry pointing at it is eventually deleted.

That is the whole rule. Deleting a branch does not delete its commits immediately, it removes the thing that was keeping them reachable.

---

