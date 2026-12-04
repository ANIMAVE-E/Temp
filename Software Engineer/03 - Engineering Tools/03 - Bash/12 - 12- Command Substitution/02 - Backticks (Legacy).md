# Backticks (Legacy)

*Bash › 12: Command Substitution*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/backticks-legacy

Backticks are the older form of command substitution. They still work everywhere and there is no reason to write new ones.

---

## 1. The Old Form

```bash
today=`date +%F`         # old
today=$(date +%F)        # current
```

Both run the command and substitute its output. The behaviour is the same for simple cases.

---

## 2. Nesting Is the Problem

![Nesting cleanly with parentheses and needing escapes with backticks](../images/backticks-legacy/1785574094540-291890560.png)

```bash
outer=$(echo $(date))                # clean
outer=`echo \`date\``                # escaping required
```

Backticks have no distinct opening and closing character, so a nested pair must be escaped. A second level needs escaped escapes.

---

## 3. A Real-Life Analogy

Quotation marks that look the same at both ends.

A quote inside a quote becomes ambiguous. Different opening and closing marks make the nesting obvious to anyone reading.

---

## 4. Escaping Differs

```bash
echo "$(echo \\)"        # prints a backslash
echo "`echo \\`"          # prints nothing
```

Backslash handling inside backticks is inconsistent and differs between shells. Inside `$( )` the contents are parsed as ordinary shell code.

---

## 5. Readability

```bash
result=`command1 | command2 | command3`
result=$(command1 | command2 | command3)
```

At a glance, a backtick is easy to confuse with a single quote, especially in a proportional font or a code review diff.

---

## 6. Where You Will Meet Them

Older scripts, older tutorials and Makefiles. They keep working, so there is no urgency to change them.

```bash
grep -rn '`' script.sh        # find them
```

If you are already editing a line that contains one, converting it costs nothing. Rewriting a working script only for this is not worth the risk.

---

## 7. What to Write Today

```bash
value=$(command)
```

Every current style guide says the same thing. `$( )` nests, escapes predictably and is easier to read, and the only argument for backticks is very old shells that nobody runs.

---

