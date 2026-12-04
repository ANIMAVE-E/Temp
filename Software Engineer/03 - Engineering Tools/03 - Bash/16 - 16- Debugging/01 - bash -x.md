# bash -x

*Bash › 16: Debugging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/bash-x

Running a script with `-x` makes Bash print every command before it runs it. It is the first thing to try when a script does something you did not expect.

---

## 1. Tracing a Whole Script

![Each line printed after expansion before it runs](../images/bash-x/1785574693442-615615849.png)

```bash
bash -x script.sh
bash -x script.sh arg1 arg2
```

You do not need to edit the script or add a single line. That matters when the script belongs to someone else or lives on a production box.

---

## 2. It Shows the Real Values

```bash
# script.sh
file="my report.txt"
rm $file

$ bash -x script.sh
+ file='my report.txt'
+ rm my report.txt
```

The trace shows two arguments where you meant one. Reading the source, that bug is invisible. Reading the trace, it is obvious.

---

## 3. A Real-Life Analogy

Someone reading each instruction aloud before carrying it out.

You hear the step as it will actually be performed, with every blank filled in. Most mistakes are audible the moment they are spoken.

---

## 4. The Plus Signs

```bash
+ echo hello              # top level
++ date                   # inside a substitution
+++ hostname              # one level deeper
```

The number of plus signs is the nesting depth. It comes from `PS4`, which you can make far more useful.

```bash
export PS4='+ ${BASH_SOURCE}:${LINENO}: '
bash -x script.sh
```

Now every traced line carries a file and line number, which is worth setting up permanently.

---

## 5. Only Checking the Syntax

```bash
bash -n script.sh          # parse, do not run
bash -nx script.sh         # parse and show what it would do
```

`-n` catches an unclosed quote or a missing `fi` without executing anything. Run it before deploying any script that touches data.

---

## 6. The Trace Goes to stderr

```bash
bash -x script.sh > out.log             # trace still on screen
bash -x script.sh > out.log 2> trace.log
bash -x script.sh &> everything.log
```

Keeping the trace separate from the output is usually what you want, since mixing them makes both harder to read.

---

## 7. When the Trace Is Too Much

On a script with a long loop, `-x` produces thousands of lines. Turning tracing on for one section with `set -x` is the better tool there.

```bash
bash -x script.sh 2>&1 | grep -A 5 "the interesting bit"
```

---

