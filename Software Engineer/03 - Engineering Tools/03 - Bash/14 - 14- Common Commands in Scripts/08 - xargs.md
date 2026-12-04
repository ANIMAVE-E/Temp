# xargs

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/xargs

`xargs` turns lines of input into command arguments. It exists because most commands do not read stdin and pipes only carry stdin.

---

## 1. The Gap It Fills

![Lines on stdin becoming arguments to a command](../images/xargs/1785574693440-583089419.png)

```bash
ls *.tmp | rm              # does nothing, rm ignores stdin
ls *.tmp | xargs rm        # works

find . -name "*.log" | xargs gzip
```

`rm` takes filenames as arguments. `xargs` reads the lines and puts them there.

---

## 2. A Real-Life Analogy

Someone reading names off a list and handing over the matching files.

The person doing the work never sees the list. They only ever receive the items, which is exactly the translation xargs performs.

---

## 3. Spaces in Filenames

```bash
find . -name "*.log" | xargs rm                        # breaks on spaces
find . -name "*.log" -print0 | xargs -0 rm             # correct
```

By default `xargs` splits on whitespace, so `my notes.log` becomes two arguments. `-print0` and `-0` use a null byte instead, which cannot appear in a filename.

> **Make this a habit**
> 
> Any find piped into xargs should use -print0 and -0. It costs nothing and removes a whole class of failure.

---

## 4. Placing the Argument

```bash
ls *.txt | xargs -I {} mv {} {}.bak
cat servers.txt | xargs -I {} ssh {} uptime
```

By default arguments go at the end. `-I` lets you put them anywhere, which is what you need when the command takes a source and a destination.

---

## 5. Batching

```bash
find . -name "*.log" | xargs gzip            # a few calls, many files each
find . -name "*.log" -exec gzip {} \;        # one call per file
```

`xargs` packs as many arguments as the system allows into each call. On thousands of files that is the difference between seconds and minutes.

```bash
xargs -n 1 command           # one argument per call
xargs -n 10 command          # ten at a time
```

---

## 6. Running in Parallel

```bash
find . -name "*.jpg" -print0 | xargs -0 -P 4 -I {} convert {} {}.png
```

`-P` runs that many processes at once. On a four core machine an image conversion job finishes in roughly a quarter of the time.

---

## 7. Check Before Running

```bash
find . -name "*.tmp" -print0 | xargs -0 -p rm        # ask first
find . -name "*.tmp" -print0 | xargs -0 echo rm     # show the command
find . -name "*.tmp" | xargs --no-run-if-empty rm   # skip on empty input
```

With no input, some versions of `xargs` run the command with no arguments at all. `rm` handles that harmlessly and other commands do not.

---

