# tar

*Linux › 11: Compression*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/tar

`tar` bundles many files into one. That is all it does. It does not compress anything, which surprises people who have only ever seen it used with a `z` flag.

---

## 1. Bundling Is Not Compressing

![tar bundling files and gzip shrinking one file](../images/tar/1785568891784-370418838.png)

`tar` takes a directory of two hundred files and produces one file containing all of them, with their permissions and timestamps intact.

`gzip` makes a single file smaller. Put them together and you get the familiar `.tar.gz`.

---

## 2. The Flags

![The five tar flags worth memorising](../images/tar/1785568891786-282597598.png)

```bash
tar -czf backup.tar.gz project/    # create
tar -xzf backup.tar.gz             # extract
tar -tzf backup.tar.gz             # list without extracting
```

Read them as words. `c` create, `x` extract, `t` list. `z` for gzip. `f` means the next argument is the file name, and it always goes last.

Add `v` for verbose when you want to watch what is happening.

---

## 3. Always List Before Extracting

```bash
tar -tzf mystery.tar.gz | head
```

A well made archive contains one folder. A badly made one dumps two hundred files straight into your current directory.

Listing first costs one command and tells you which kind you have. This is the same habit as running `ls` before `rm`.

---

## 4. A Real-Life Analogy

Packing a box against vacuum sealing it.

The box holds everything together so it can be carried as one item. Vacuum sealing makes it smaller. They are separate jobs and you often want both.

---

## 5. Extracting Somewhere Specific

```bash
mkdir extracted && tar -xzf archive.tar.gz -C extracted/
tar -xzf archive.tar.gz --strip-components=1
```

`-C` extracts into a directory you choose. `--strip-components=1` removes the top level folder, which is handy when an archive wraps everything in a version numbered directory you do not want.

---

## 6. Excluding Things

```bash
tar -czf backup.tar.gz project/ --exclude='*.log' --exclude='node_modules'
```

Backing up a project without its dependencies and logs often turns a two gigabyte archive into fifty megabytes. Worth doing every time.

---

## 7. Which Compression

```bash
tar -czf archive.tar.gz dir/    # gzip, fast
tar -cjf archive.tar.bz2 dir/   # bzip2, smaller
tar -cJf archive.tar.xz dir/    # xz, smallest
tar -caf archive.tar.zst dir/   # pick from the extension
```

`-a` is the modern convenience. It reads the file name you gave and chooses the matching compression, so you only have to remember the extension.

---

