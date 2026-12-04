# find

*Linux › 3: File Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/find

`find` searches the file system. It is the most capable command in this module and it has the most awkward syntax.

Learn the shape once and the rest is filling in blanks.

---

## 1. The Shape of Every find Command

![The three parts of a find command](../images/find/1785566878610-941637584.png)

```bash
find /var/log -name "*.log" -delete
#    ^where     ^what           ^do
```

Where to look. What to match. What to do with the matches. Every `find` command is those three parts and the last one is optional.

---

## 2. Matching by Name

```bash
find . -name "*.txt"        # case sensitive
find . -iname "*.TXT"       # case insensitive
find . -name "*.txt" -type f  # files only, not directories
```

Quote the pattern. Without quotes the shell expands `*.txt` before `find` runs, and you get results that make no sense.

---

## 3. Matching by Other Things

| Test | Finds |
|---|---|
| -type f | Regular files |
| -type d | Directories |
| -size +100M | Anything larger than 100 megabytes |
| -mtime -7 | Modified in the last seven days |
| -user asha | Owned by a particular user |
| -empty | Empty files and directories |

```bash
find /var/log -type f -size +100M          # the big log files
find . -type f -mtime -1                  # changed today
```

That first one is the command you reach for when a disk is full.

---

## 4. Doing Something With the Results

```bash
find . -name "*.tmp" -delete
find . -name "*.sh" -exec chmod +x {} \;
find . -name "*.log" -exec rm {} +
```

`{}` stands for each match. The `\;` runs the command once per file. The `+` batches them into as few runs as possible and is much faster on large sets.

> **Always dry run first**
> 
> Run the find without -delete or -exec and read the list. It costs one command and it is the difference between deleting the right files and deleting your project.

---

## 5. A Real-Life Analogy

Searching a warehouse by walking it.

You open every box and check the contents. Nothing is missed because nothing was assumed. It is thorough and it takes as long as the warehouse is big.

![find opening every directory to check every file](../images/find/1785566879309-166616640.png)

---

## 6. Controlling the Noise

Run `find /` as a normal user and half the output is permission errors.

```bash
find / -name "config.yml" 2>/dev/null     # hide the errors
find . -maxdepth 2 -name "*.md"          # do not go deeper than two levels
```

`-maxdepth` also makes a search dramatically faster when you know roughly where something is.

---

