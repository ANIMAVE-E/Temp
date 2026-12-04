# gunzip

*Linux › 11: Compression*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/gunzip

`gunzip` reverses `gzip`. It takes a `.gz` file and gives you the original back.

---

## 1. Unpacking

![gunzip restoring the original file](../images/gunzip/1785568891787-628598810.png)

```bash
gunzip notes.txt.gz     # notes.txt.gz gone, notes.txt back
gzip -d notes.txt.gz    # identical, gunzip is just a shortcut
```

Same behaviour as compressing. The `.gz` file is removed and the original takes its place.

```bash
gunzip -k notes.txt.gz  # keep the compressed file too
```

---

## 2. Reading Without Unpacking

```bash
zcat notes.txt.gz          # print the contents
gunzip -c notes.txt.gz     # exactly the same
```

This is the form you want most of the time. Nothing is written to disk, so you can inspect a compressed file on a machine with no free space.

---

## 3. A Real-Life Analogy

Opening a vacuum sealed bag.

What comes out is the same thing that went in. The bag is gone and the contents take up their full space again.

---

## 4. Watch the Disk Space

```bash
gzip -l huge.log.gz
compressed  uncompressed  ratio uncompressed_name
  84.2 MB      1.2 GB      93.0% huge.log
```

A ninety megabyte file can become more than a gigabyte. On a nearly full disk that unpacking fails halfway and leaves you worse off than before.

Check with `gzip -l` and `df -h` first when the file is large.

---

## 5. Handling Other Formats

```bash
gunzip file.gz     # gzip
bunzip2 file.bz2   # bzip2
unxz file.xz       # xz
unzip file.zip     # zip
```

Each compression tool has its own matching decompressor. `gunzip` only understands gzip, and pointing it at a `.bz2` file gives a not in gzip format error.

---

## 6. Extracting a tar.gz

```bash
tar -xzf archive.tar.gz            # one step

gunzip archive.tar.gz              # the long way
tar -xf archive.tar
```

Both work. The first is what everyone uses, because `tar` can call `gzip` itself and never write the intermediate file.

---

