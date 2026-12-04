# head

*Linux › 4: Viewing File Contents*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/head

`head` shows the beginning of a file. It exists because a huge number of questions only need the first few lines.

---

## 1. The First Ten Lines

![head showing the top of a file and tail showing the bottom](../images/head/1785567066474-846005362.png)

```bash
head data.csv          # first ten lines
head -n 3 data.csv     # first three
head -5 data.csv       # same thing, shorter
```

Ten is the default because it is usually enough to see what kind of file you are dealing with.

---

## 2. Where It Earns Its Keep

A data file's first line is normally its column headers. A config file's first lines explain the format. A log's first lines show when the service started.

```bash
head -1 data.csv       # just the column names
head -20 /etc/ssh/sshd_config
```

None of these need the whole file and some of these files are enormous.

---

## 3. A Real-Life Analogy

Reading the first paragraph of an article.

You are deciding whether this is the right document at all. Reading all forty pages to answer that would be absurd.

---

## 4. Several Files at Once

```bash
head -3 *.log
```

Given more than one file it prints a header with each name before its lines. That makes it a fast way to see what a directory of similar files contains.

---

## 5. By Bytes Instead of Lines

```bash
head -c 100 file.bin    # first 100 bytes
```

Useful on files that have no line structure. It is also a safe way to peek at something binary without flooding your terminal.

---

## 6. Combining With Other Commands

```bash
ls -lt | head -5             # five most recently changed files
sort -rn sizes.txt | head    # ten largest values
ps aux --sort=-%mem | head   # top memory users
```

This is the pattern that makes `head` so common. Sort by something and take the top few. It answers what is the biggest or newest or worst in one line.

---

