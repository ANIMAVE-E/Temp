# bzip2

*Linux › 11: Compression*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/bzip2

`bzip2` sits between `gzip` and `xz`. It compresses better than gzip and is slower, and these days it is mostly something you decompress rather than choose.

---

## 1. Using It

```bash
bzip2 bigfile.log        # bigfile.log.bz2
bunzip2 bigfile.log.bz2  # back again
bzip2 -k bigfile.log     # keep the original
```

The interface matches `gzip` exactly, including replacing the original file.

---

## 2. Reading Compressed Files

```bash
bzcat archive.log.bz2 | head
bzgrep ERROR archive.log.bz2
bzless archive.log.bz2
```

The same family of helpers as gzip, with a `bz` prefix instead of `z`.

---

## 3. A Real-Life Analogy

The middle option on a menu that nobody orders anymore.

It was the sensible compromise for years. Then something appeared that was better at the thing it was good at, and it kept its place mainly because old files still exist.

---

## 4. Why It Faded

`xz` compresses smaller and decompresses faster. `zstd` compresses nearly as well as `bzip2` at speeds close to `gzip`.

That leaves `bzip2` without a clear case. It is still everywhere in older archives, which is the reason to know it.

---

## 5. It Recovers From Damage

![bzip2recover salvaging the undamaged blocks of a corrupt archive](../images/bzip2/1785569134107-448496717.png)

```bash
bzip2recover broken.bz2
```

`bzip2` compresses in independent blocks, so a corrupted section does not ruin the whole file. `bzip2recover` extracts the blocks that survived.

`gzip` has no equivalent. A damaged gzip file is usually a total loss from the damage onward, which is one genuine argument for `bzip2` on archival storage.

---

## 6. With tar

```bash
tar -cjf archive.tar.bz2 project/    # lowercase j for bzip2
tar -xjf archive.tar.bz2
```

The flags are easy to mix up. Lowercase `j` is bzip2 and capital `J` is xz, with `z` for gzip. Using `-a` when creating and letting `tar` detect on extract avoids having to remember.

---

## 7. Which to Choose Today

- **gzip** for anything routine. Fast, universal, good enough.
- **xz** when the file is distributed widely and size matters.
- **zstd** if it is available. It largely replaces the other three.
- **bzip2** when you are handed a file that is already in it.

---

