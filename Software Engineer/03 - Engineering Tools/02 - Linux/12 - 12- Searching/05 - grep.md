# grep

*Linux › 12: Searching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/grep

`find` searches file names. `grep` searches inside files. It is one of the most used commands on any Unix system.

---

## 1. Searching Contents

![find matching names and grep matching contents](../images/grep/1785568892220-170212263.png)

```bash
grep "error" app.log
grep "error" *.log            # several files
grep -r "TODO" src/           # every file in a tree
```

With more than one file it prefixes each match with the filename, which is what makes the recursive form readable.

---

## 2. The Flags That Matter

![The four grep flags worth memorising](../images/grep/1785568892220-400933223.png)

| Flag | Does |
|---|---|
| -i | Ignore case |
| -r | Search a directory tree |
| -n | Show line numbers |
| -v | Show lines that do NOT match |
| -c | Count matches instead of printing them |
| -l | Print only the file names |

```bash
grep -rn "connect" src/       # with line numbers, ready to open
grep -c ERROR app.log         # how many, not which
grep -rl "apiKey" .           # which files mention it
```

`-rn` is the combination you will type most. It gives you file and line, which is enough to jump straight there in an editor.

---

## 3. Inverting the Match

```bash
grep -v "^#" /etc/ssh/sshd_config      # hide comments
grep -v "^#" file.conf | grep -v "^$"  # hide comments and blank lines
```

That second command is how you read a configuration file that is ninety percent explanation. What remains is the settings actually in effect.

---

## 4. A Real-Life Analogy

Reading every page with a highlighter against looking at the spines.

Finding the right book by its title is one job. Finding every mention of a phrase inside every book is a different one and takes a different tool.

---

## 5. Context Around a Match

```bash
grep -A 3 "ERROR" app.log     # three lines after
grep -B 3 "ERROR" app.log     # three lines before
grep -C 3 "ERROR" app.log     # three either side
```

An error message is rarely useful alone. The stack trace after it and the request before it are where the answer usually is.

---

## 6. Patterns

```bash
grep "^ERROR" app.log        # lines starting with ERROR
grep "failed$" app.log       # lines ending with failed
grep "user[0-9]" app.log     # user followed by a digit
grep -w "cat" file.txt       # the whole word cat, not concatenate
```

`-w` is underrated. Searching for a short word without it matches every longer word containing it.

---

## 7. In a Pipeline

```bash
ps aux | grep nginx
tail -f app.log | grep --line-buffered ERROR
dmesg | grep -i usb
```

`grep` spends most of its life in the middle of a pipe, filtering another command's output down to the part you care about.

---

