# Delta Compression

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/delta-compression

Git stores snapshots, not diffs. Inside a pack file it nonetheless stores many objects as differences, which is not a contradiction.

---

## 1. Two Different Levels

![One full object with later versions stored as deltas against it](../images/delta-compression/1785572947301-128973408.png)

The object model is snapshots. Every commit points at a complete tree.

The storage layer is free to be clever. Inside a pack, an object can be stored as a small difference against another object that resembles it.

---

## 2. It Is Transparent

```bash
git cat-file -p <hash>      # always the full content
```

You never see a delta. Git reconstructs the object when asked, and nothing above the storage layer knows or cares how it was kept.

---

## 3. A Real-Life Analogy

A publisher printing one full edition and then errata sheets.

A reader always gets the complete text. How the printer chose to store it in the warehouse is not their concern.

---

## 4. Deltas Are Not Chronological

Git often stores the newest version in full and older ones as deltas against it.

That is deliberate. Recent objects are read most often, so making them cheapest to reconstruct is the right trade.

```bash
git verify-pack -v .git/objects/pack/pack-*.idx | grep -c 'chain'
```

---

## 5. It Ignores File Boundaries

A delta can be computed against any object that looks similar, including one from a different file entirely.

Rename a file and commit. The new blob is nearly identical to the old one, so it is stored as a tiny delta even though Git has no record that a rename occurred.

---

## 6. Why Binaries Do Not Compress

Delta compression finds similar byte sequences. Two versions of a JPEG or a compiled binary usually share almost nothing at that level.

This is why committing a fifty megabyte binary twenty times adds a gigabyte to the repository. The same twenty edits to a source file might add a few kilobytes.

```bash
git config core.bigFileThreshold 512m     # do not attempt to delta above this
```

---

## 7. Tuning It

```bash
git repack -ad --depth=250 --window=250
```

`window` is how many nearby objects to consider as delta bases. `depth` is how long a delta chain may get.

Larger values give smaller packs and slower access, since reconstructing an object means walking the chain. The defaults are sensible and worth changing only on a repository where size is genuinely a problem.

---

