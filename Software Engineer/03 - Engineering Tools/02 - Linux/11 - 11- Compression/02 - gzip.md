# gzip

*Linux › 11: Compression*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/gzip

`gzip` compresses a single file. It is the default choice on Linux because it is fast and it is installed everywhere.

---

## 1. It Replaces the Original

![gzip replacing the original file with a compressed one](../images/gzip/1785568891787-907482624.png)

```bash
gzip notes.txt      # notes.txt is gone, notes.txt.gz exists
```

This catches people out. `gzip` does not produce a copy. The original file is removed and replaced.

```bash
gzip -k notes.txt   # keep the original
gzip -c notes.txt > notes.txt.gz   # same thing the older way
```

---

## 2. One File Only

```bash
gzip *.log      # compresses each one separately
```

Given ten files you get ten `.gz` files and not one archive. `gzip` has no concept of bundling, which is exactly why `tar` exists.

---

## 3. A Real-Life Analogy

A trash compactor for one item at a time.

It squashes whatever you put in. It does not gather things together first, and what comes out replaces what went in.

---

## 4. Compression Levels

```bash
gzip -1 big.log     # fastest, least compression
gzip -6 big.log     # the default
gzip -9 big.log     # slowest, best compression
```

The difference between 6 and 9 is usually a few percent of size for a lot more time. The difference between 1 and 6 is often worth it in the other direction when you are compressing something huge.

---

## 5. Reading Without Unpacking

```bash
zcat access.log.gz | head
zless access.log.gz
zgrep "ERROR" access.log.gz
```

These are genuinely useful on servers. Rotated logs are compressed, and you can search them directly without unpacking a gigabyte to disk first.

---

## 6. Checking a File

```bash
gzip -t archive.gz     # test integrity
gzip -l archive.gz     # show original and compressed sizes
```

`-t` is worth running on a backup you care about. A truncated download fails here rather than at the moment you need to restore from it.

---

## 7. What Compresses Well

Text compresses enormously. Logs, source code and JSON often shrink by ninety percent because they are full of repetition.

Anything already compressed does not. JPEGs, MP4s, PDFs and `.zip` files gain nothing and occasionally get slightly larger. Compressing a folder of photos is wasted time.

---

