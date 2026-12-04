# Performance Bottlenecks

*Git › 14: Performance*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/performance-bottlenecks

A slow Git command has a specific cause. Finding it takes one trace and is much faster than trying settings at random.

---

## 1. Three Places It Can Be

![Working tree size object count and network](../images/performance-bottlenecks/1785586505945-130084015.png)

| Symptom | Usually |
|---|---|
| status is slow | Working tree size |
| log and blame are slow | Object count no commit graph |
| clone and fetch are slow | Network and repository size |
| checkout is slow | Working tree size or LFS smudging |
| merge is slow | Rename detection |

---

## 2. Tracing

```bash
GIT_TRACE_PERFORMANCE=1 git status
GIT_TRACE2_PERF=1 git log --oneline -100
GIT_TRACE_PACKET=1 git fetch
```

These print timings for each internal phase. The line taking most of the time tells you which lever to pull.

---

## 3. A Real-Life Analogy

A slow checkout queue.

It could be the till, the number of items, or the card machine. Watching once tells you which, and everything else is guessing.

---

## 4. Working Tree Size

```bash
git ls-files | wc -l
git config core.fsmonitor true
git config core.untrackedCache true
git sparse-checkout set app packages/shared
```

Above about 100,000 files, `git status` spends its time stat-ing the tree. The filesystem monitor is the fix and sparse checkout is the bigger one.

---

## 5. Object Count

```bash
git count-objects -vH
git commit-graph write --reachable
git gc
git multi-pack-index write
```

Millions of loose objects make everything slow. Packing and the commit graph together usually solve it.

---

## 6. Network

```bash
git config --global protocol.version 2
git clone --filter=blob:none <url>
git config --global http.postBuffer 524288000
```

Protocol v2 fetches only the refs you asked about instead of the whole list, which matters enormously on a repository with thousands of branches.

---

## 7. LFS and Hooks

```bash
GIT_LFS_SKIP_SMUDGE=1 git clone <url>
git config core.hooksPath /dev/null        # temporarily, to test
```

A slow checkout is sometimes an LFS smudge filter or a pre-checkout hook rather than Git at all. Disabling each one briefly identifies it.

---

