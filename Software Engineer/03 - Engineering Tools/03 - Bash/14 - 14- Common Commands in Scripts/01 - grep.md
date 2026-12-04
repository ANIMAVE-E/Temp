# grep

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/grep

`grep` prints the lines that match a pattern. It is the tool you will reach for more than any other.

---

## 1. Filtering Lines

![Lines going in and only matching lines coming out](../images/grep/1785574688671-221629039.png)

```bash
grep "ERROR" app.log
grep -i "error" app.log        # ignore case
grep -r "TODO" src/            # search a whole tree
grep -n "main" script.sh       # show line numbers
```

---

## 2. The Flags That Matter

| Flag | Does |
|---|---|
| -i | Ignore case |
| -v | Show lines that do not match |
| -c | Count matches instead of printing them |
| -l | List filenames only |
| -q | Print nothing just set the exit status |
| -r | Search directories recursively |
| -w | Match whole words only |

---

## 3. In an if

```bash
if grep -q "ERROR" app.log; then
    echo "Errors found" >&2
    exit 1
fi
```

`-q` is the right flag inside a condition. It stops at the first match and prints nothing, which is both faster and quieter.

---

## 4. A Real-Life Analogy

Running a finger down a page looking for one word.

Every line you pass is either kept or ignored. Nothing is rearranged and nothing is changed.

---

## 5. Context Around a Match

```bash
grep -A 3 "ERROR" app.log      # 3 lines after
grep -B 3 "ERROR" app.log      # 3 lines before
grep -C 3 "ERROR" app.log      # 3 either side
```

An error message is rarely useful on its own. `-C` is what you want when reading a stack trace out of a log.

---

## 6. Quote the Pattern

```bash
grep *.txt file.log            # the shell expands this first
grep "*.txt" file.log          # grep sees the pattern
```

An unquoted pattern with a glob character is expanded by the shell before `grep` ever runs. Quote every pattern by habit.

---

## 7. Basic Against Extended

```bash
grep -E "cat|dog" file.txt        # extended, alternation works
grep "cat\|dog" file.txt          # basic, needs escaping
grep -F "1.2.3" file.txt          # fixed string, no regex at all
```

Use `-E` whenever the pattern has anything beyond plain text, and `-F` when the text contains dots or brackets you want taken literally.

---

