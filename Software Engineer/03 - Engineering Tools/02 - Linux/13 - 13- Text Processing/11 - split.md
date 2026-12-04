# split

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/split

`split` breaks one large file into several smaller ones. It is the answer when something cannot handle a file as big as the one you have.

---

## 1. Splitting by Size or Lines

![One large file broken into numbered parts](../images/split/1785569134517-263473318.png)

```bash
split -b 100M huge.iso part_       # 100 megabyte chunks
split -l 10000 huge.csv chunk_     # ten thousand lines each
split -n 4 huge.log piece_         # exactly four pieces
```

The last argument is a prefix. You get `part_aa`, `part_ab` and so on, in order.

---

## 2. Putting It Back Together

```bash
cat part_* > huge.iso
md5sum huge.iso    # compare with the original
```

`cat` with a wildcard rejoins them, because the shell expands the names in alphabetical order and the suffixes were designed for exactly that.

Always checksum after rejoining something that matters. A missing chunk produces a file that is the wrong size and otherwise looks fine.

---

## 3. A Real-Life Analogy

Moving a long sofa through a narrow door in sections.

Nothing about the sofa changed. It was taken apart to get through the constraint and put back together on the other side.

---

## 4. Where It Is Needed

- An upload limit smaller than your file.
- A file system such as FAT32 that cannot store anything over four gigabytes.
- Processing a huge dataset in parallel, one chunk per worker.
- Emailing something that exceeds an attachment limit.

```bash
split -b 2G backup.tar.gz backup.part.
cat backup.part.* > backup.tar.gz
```

---

## 5. Keeping the Header

```bash
head -1 data.csv > header.csv
tail -n +2 data.csv | split -l 100000 - chunk_
for f in chunk_*; do cat header.csv "$f" > "$f.csv"; done
```

Splitting a CSV naively leaves only the first chunk with column names. This keeps the header, splits the rest and puts the header back on every piece.

---

## 6. Naming the Pieces

```bash
split -d -l 1000 data.txt part_        # numeric suffixes, part_00
split -d -a 3 -l 1000 data.txt part_  # three digits, part_000
split -l 1000 --additional-suffix=.csv data.csv chunk_
```

`-d` gives numbers instead of letters. `--additional-suffix` adds an extension, which matters when the next tool decides how to read a file from its name.

---

