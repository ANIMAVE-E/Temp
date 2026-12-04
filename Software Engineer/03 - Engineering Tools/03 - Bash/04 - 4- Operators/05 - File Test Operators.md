# File Test Operators

*Bash › 4: Operators*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/file-test-operators

Before a script touches a file it should check the file is what it expects. Bash has a test for every question you might ask.

---

## 1. The Common Ones

![The file tests you will use most](../images/file-test-operators/1785573688097-633453814.png)

| Test | True when |
|---|---|
| -e path | It exists whatever it is |
| -f path | It exists and is a regular file |
| -d path | It exists and is a directory |
| -r path | You can read it |
| -w path | You can write to it |
| -x path | You can execute it |
| -s path | It exists and is not empty |
| -L path | It is a symbolic link |

---

## 2. Using Them

```bash
[ -f config.yml ] || die "config.yml not found"
[ -d "$dir" ] || mkdir -p "$dir"
[ -x "$script" ] || chmod +x "$script"
[ -s "$logfile" ] && echo "log has content"
```

Always quote the path. A variable containing a space breaks the test in a way that is hard to spot.

---

## 3. Exists Against Is a File

```bash
[ -e /tmp ]      # true, it exists
[ -f /tmp ]      # false, it is a directory
```

`-e` is true for directories, links and devices too. When you mean a regular file, `-f` is the right test.

---

## 4. A Real-Life Analogy

Checking a parcel before opening it.

Is it here. Is it the right shape. Can I actually open it. Three different questions, and skipping them is how you end up halfway through the wrong job.

---

## 5. Readable Is Not the Same as Exists

```bash
[ -e /etc/shadow ]      # true
[ -r /etc/shadow ]      # false unless you are root
```

A script that checks only `-e` and then fails to read the file has done the wrong check. `-r` answers the question you actually had.

---

## 6. Comparing Files

```bash
[ file1 -nt file2 ]      # newer than
[ file1 -ot file2 ]      # older than
[ file1 -ef file2 ]      # the same file, via a link
```

`-nt` is how a build script decides whether to rebuild. It is the same logic `make` uses.

---

## 7. A Realistic Check

```bash
#!/bin/bash
set -euo pipefail

config="${1:?Usage: $0 <config>}"

[[ -e "$config" ]] || { echo "$config does not exist" >&2; exit 1; }
[[ -f "$config" ]] || { echo "$config is not a regular file" >&2; exit 1; }
[[ -r "$config" ]] || { echo "$config is not readable" >&2; exit 1; }
[[ -s "$config" ]] || { echo "$config is empty" >&2; exit 1; }
```

Four checks and four distinct error messages. Whoever runs it knows exactly what is wrong, which is the whole point of checking separately.

---

