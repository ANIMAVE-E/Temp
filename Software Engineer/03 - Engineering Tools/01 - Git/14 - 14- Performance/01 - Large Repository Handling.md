# Large Repository Handling

*Git › 14: Performance*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/large-repository-handling

Git slows down in specific ways as a repository grows. Each one has a fix, and knowing which is which saves a lot of guessing.

---

## 1. The Three Levers

![Partial clone sparse checkout and fsmonitor making a large repository workable](../images/large-repository-handling/1785586505943-861693689.png)

| Problem | Fix |
|---|---|
| Clone takes forever | Partial clone |
| status and checkout are slow | Sparse checkout |
| status is slow anyway | fsmonitor and untracked cache |
| log and blame are slow | Commit graph |

---

## 2. Measure First

```bash
git count-objects -vH
# size-pack: 4.20 GiB
# count: 2841923

time git status
GIT_TRACE_PERFORMANCE=1 git status
```

The fix depends on whether the problem is object count, working tree size or the network. Guessing usually leads to the wrong lever.

---

## 3. A Real-Life Analogy

A warehouse that has outgrown its layout.

Some problems are the aisles, some are the index and some are the loading bay. Reorganising the wrong one changes nothing.

---

## 4. Faster Clones

```bash
git clone --filter=blob:none <url>
git clone --filter=blob:none --sparse <url>
git clone --depth 1 <url>                   # CI only
```

Partial clone keeps the full history and skips file contents until needed. It is the right default on any repository over a gigabyte.

---

## 5. Faster Status

```bash
git config core.fsmonitor true
git config core.untrackedCache true
git config feature.manyFiles true
```

`fsmonitor` uses the operating system's file watcher instead of scanning the tree. On a large working copy it turns a ten second `git status` into an instant one.

---

## 6. Faster History

```bash
git commit-graph write --reachable
git config fetch.writeCommitGraph true
git config core.commitGraph true
```

The commit graph is a cache of the history's shape. `git log --graph` and merge base calculations get dramatically faster.

---

## 7. Keep Binaries Out

```bash
git rev-list --objects --all |
  git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' |
  awk '$1=="blob"' | sort -k2 -nr | head -20
```

Large binaries in history are permanent and affect every clone forever. Git LFS is the fix going forward, and removing existing ones means rewriting history.

---

