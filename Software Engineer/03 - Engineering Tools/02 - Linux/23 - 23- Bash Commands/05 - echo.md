# echo

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/echo

`echo` prints its arguments. It is the most used command in shell scripts and it has a few behaviours worth understanding.

---

## 1. Printing

```bash
echo "Hello"
echo Hello world
echo "Value: $name"
echo -n "No newline"
echo -e "Line1\nLine2"
```

`-n` leaves off the trailing newline and `-e` interprets escape sequences.

---

## 2. Quoting Changes Everything

![The shell expanding a variable before echo ever runs](../images/echo/1785570536914-84209392.png)

```bash
echo "$HOME"       # /home/asha
echo '$HOME'       # $HOME
echo $HOME         # /home/asha, and splits on spaces
```

Double quotes expand variables. Single quotes do not. No quotes expands and then splits on whitespace, which is rarely what you wanted.

It is the shell doing the expansion, not `echo`. By the time `echo` runs it just sees the final text.

---

## 3. A Real-Life Analogy

Reading out what is written on a card.

Someone else filled in the blanks before handing it over. The reader has no idea which parts were printed and which were written in.

---

## 4. Where echo Is Inconsistent

```bash
echo -e "a\tb"      # works in bash
printf "a\tb\n"     # works everywhere
```

`echo` handles `-e` and escapes differently between shells and between systems. For anything that must behave predictably, `printf` is the safer choice.

---

## 5. Writing Files

```bash
echo "line one" > file.txt      # replace
echo "line two" >> file.txt     # append
echo "text" | sudo tee /etc/config    # write as root
```

That last form is how you write to a file you do not own. `sudo echo > file` does not work, because the redirect is done by your shell rather than by `sudo`.

---

## 6. Debugging Scripts

```bash
echo "DEBUG: count is $count" >&2
set -x        # print every command as it runs
set +x        # stop
```

`set -x` is usually better than scattering `echo` lines. It shows every command with its variables already expanded.

---

## 7. Exit Status

```bash
echo $?           # status of the last command
echo $$           # this shell's process id
echo $0           # the script or shell name
echo $#           # how many arguments
echo "$@"         # every argument
```

These special variables come up constantly in scripts, and `echo` is how you look at them while working out what is going on.

---

