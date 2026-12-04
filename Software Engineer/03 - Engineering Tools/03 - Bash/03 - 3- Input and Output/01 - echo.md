# echo

*Bash › 3: Input and Output*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/echo

`echo` prints its arguments. It is the most used command in shell scripts and quoting changes what it prints.

---

## 1. Printing

```bash
echo "Hello"
echo Hello world
echo -n "No newline at the end"
echo -e "Line one\nLine two"
```

`-n` leaves off the trailing newline. `-e` interprets escape sequences such as `\n` and `\t`.

---

## 2. Quoting Decides Everything

![How the three quoting styles treat a variable](../images/echo/1785573687618-159439299.png)

```bash
name="Asha"
echo "$name"       # Asha
echo '$name'       # $name
echo $name         # Asha, and splits on whitespace
```

Double quotes expand variables. Single quotes are literal. No quotes expands and then splits, which is almost never what you wanted.

The shell does the expansion before `echo` runs. By then it only sees the final text.

---

## 3. A Real-Life Analogy

Reading out a card someone else filled in.

The reader cannot tell which parts were printed and which were written into the blanks. They just read what is in front of them.

---

## 4. Where It Is Inconsistent

```bash
echo -e "a\tb"        # works in bash
printf "a\tb\n"       # works everywhere
```

`echo` handles flags and escapes differently between shells and systems. For anything that must behave predictably, `printf` is safer.

```bash
printf "%-10s %5d\n" "Files" 42
```

---

## 5. Writing Files

```bash
echo "line one" > file.txt         # replace
echo "line two" >> file.txt        # append
echo "text" | sudo tee /etc/config  # write as root
```

The last form is the answer to `sudo echo > file` failing. The redirect is done by your shell, which is not root, so `tee` has to be the thing running under `sudo`.

---

## 6. Sending to stderr

```bash
echo "Config file missing" >&2

die() { echo "Error: $*" >&2; exit 1; }
[ -f config.yml ] || die "config.yml not found"
```

Errors belong on stderr so that someone piping your script's output does not get your error messages mixed into their data.

---

## 7. Debugging With It

```bash
echo "DEBUG: count is $count" >&2
set -x       # print every command as it runs
set +x       # stop
```

`set -x` is usually better than scattering `echo` lines. It shows every command with its variables already expanded.

---

