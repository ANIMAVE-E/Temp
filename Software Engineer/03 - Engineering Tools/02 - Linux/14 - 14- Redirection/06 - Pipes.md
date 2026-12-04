# Pipes

*Linux › 14: Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/pipes

A pipe sends one command's output into another command's input. It is the idea the whole Unix toolset is built around.

---

## 1. Chaining Commands

![Four commands chained with pipes](../images/pipes/1785569350970-824110587.png)

```bash
cat access.log | grep ERROR | sort | uniq -c | sort -rn | head
```

Each stage receives what the previous one produced. No temporary files are created and nothing touches the disk.

---

## 2. Why This Design Won

Each command does one thing. `grep` filters. `sort` orders. `uniq` counts. None of them knows about the others.

Because they all read text from stdin and write text to stdout, any of them can be connected to any other. A small number of tools produce a very large number of useful combinations.

---

## 3. A Real-Life Analogy

A production line.

Each station does one operation and hands the piece along. Nobody builds the whole product. Rearranging the stations gives you a different product from the same machines.

---

## 4. Pipes Against Redirects

![A pipe feeding another command and a redirect writing a file](../images/pipes/1785569350970-36734463.png)

```bash
ls | grep .txt        # send output to a command
ls > files.txt        # send output to a file
```

Both take stdout somewhere else. One destination is a program and the other is a file. Mixing them up gives a confusing error, since `ls | files.txt` tries to run the file as a command.

---

## 5. Order Changes Speed

```bash
sort huge.log | grep ERROR      # sorts everything, then filters
grep ERROR huge.log | sort      # filters first, sorts less
```

Same output and very different cost. Put the most aggressive filter first so that later stages handle less data.

---

## 6. Commands That Ignore stdin

```bash
ls | rm              # does nothing useful
ls | xargs rm        # this works
```

`rm` takes filenames as arguments and does not read stdin. `xargs` bridges the gap by turning input lines into arguments.

```bash
find . -name '*.tmp' | xargs rm
find . -name '*.tmp' -print0 | xargs -0 rm    # safe with spaces in names
```

Use `-print0` and `-0` whenever filenames might contain spaces. Without them a file called `my notes.txt` becomes two arguments.

---

## 7. Errors in the Middle

```bash
set -o pipefail
false | true
echo $?      # 1 with pipefail, 0 without
```

A pipeline's exit status is normally that of the last command. A failure in the middle is invisible.

`set -o pipefail` makes the pipeline fail if any stage does. Any serious script should set it, alongside `set -e` and `set -u`.

---

