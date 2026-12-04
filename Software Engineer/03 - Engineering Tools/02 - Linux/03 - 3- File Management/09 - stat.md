# stat

*Linux › 3: File Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/stat

`ls -l` shows you a summary of a file. `stat` shows you everything the file system knows about it.

---

## 1. The Full Record

![The categories of information stat reports](../images/stat/1785566879310-402335561.png)

```bash
stat notes.txt
```

You get the size in bytes and in blocks, the file type, the inode number, the link count, the owner and group, the permissions in both symbolic and numeric form, and three separate timestamps.

---

## 2. The Three Timestamps

![The three times Linux keeps for every file](../images/stat/1785566879311-775822971.png)

| Time | Changes when |
|---|---|
| atime | The file is read |
| mtime | The contents are modified |
| ctime | The metadata changes such as permissions or ownership |

The one people get wrong is `ctime`. It is not creation time. Running `chmod` on a file changes its `ctime` while leaving the contents and `mtime` untouched.

Linux traditionally does not record creation time at all. Some newer file systems keep a birth time and `stat` shows it when available.

---

## 3. A Real-Life Analogy

A library book has a title on the spine and a record card in the drawer.

The spine tells you the name. The card tells you who owns it, when it arrived, when it was last borrowed and where exactly it lives. `ls` reads the spine and `stat` reads the card.

---

## 4. The Inode Number

Every file has an inode, which is the actual record holding its metadata and the location of its data. The name in the directory is only a pointer to it.

```bash
stat -c '%i %n' *.txt    # print inode and name for each
```

This explains hard links. Two names pointing at the same inode are the same file, and deleting one name leaves the other perfectly intact.

---

## 5. Custom Output

```bash
stat -c '%s' file.txt      # just the size in bytes
stat -c '%U %G' file.txt   # owner and group
stat -c '%a' file.txt      # permissions as a number
```

This is what makes `stat` useful in scripts. Parsing `ls -l` output is fragile. Asking `stat` for exactly one field is not.

---

## 6. Where It Earns Its Place

You will reach for it when a file behaves oddly. A web server refusing to serve a page, a script that will not run, a backup that keeps copying a file that has not changed.

In each case the answer is in the metadata rather than the contents, and `stat` is how you read it.

---

