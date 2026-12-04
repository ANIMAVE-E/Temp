# Pipes

*Bash › 11: Input/Output Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/pipes

A pipe sends one command's output into another command's input. It is the idea the whole Unix toolset is built around.

---

## 1. Chaining

![Several commands chained into a pipeline](../images/pipes/1785574094213-881244805.png)

```bash
grep ERROR app.log | sort | uniq -c | sort -rn | head
```

Each stage receives what the previous one produced. No temporary files and nothing touches the disk.

---

## 2. Why This Design Works

Each command does one thing. `grep` filters, `sort` orders, `uniq` counts. None of them knows about the others.

Because they all read text from stdin and write text to stdout, any of them can connect to any other. A small number of tools produce a very large number of useful combinations.

---

## 3. Order Changes Speed

```bash
sort huge.log | grep ERROR      # sorts everything, then filters
grep ERROR huge.log | sort      # filters first, sorts less
```

Same output, very different cost. Put the most aggressive filter first so later stages handle less data.

---

## 4. A Real-Life Analogy

A production line.

Each station does one operation and hands the piece along. Rearranging the stations gives a different product from the same machines.

---

## 5. Commands That Ignore stdin

```bash
ls | rm                  # does nothing
ls | xargs rm            # works

find . -name '*.tmp' -print0 | xargs -0 rm
```

`rm` takes filenames as arguments and does not read stdin. `xargs` bridges the gap.

Use `-print0` and `-0` whenever filenames might contain spaces, or one file becomes two arguments.

---

## 6. The Subshell Problem

```bash
count=0
cat file.txt | while read -r line; do (( count++ )); done
echo $count        # still 0
```

The right side of a pipe runs in a subshell, so variables it sets are lost. Redirecting instead keeps the loop in the current shell.

```bash
while read -r line; do (( count++ )); done < file.txt
```

---

## 7. Failures in the Middle

```bash
set -o pipefail
false | true
echo $?        # 1 with pipefail, 0 without
```

A pipeline's exit status is normally that of the last command, so a failure in the middle is invisible.

`set -o pipefail` makes the pipeline fail if any stage does. Any serious script should set it alongside `set -e` and `set -u`.

---

