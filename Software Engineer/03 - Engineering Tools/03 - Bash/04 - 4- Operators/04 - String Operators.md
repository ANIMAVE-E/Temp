# String Operators

*Bash › 4: Operators*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/string-operators

Comparing and testing strings has its own set of operators, and a few features that only exist inside double brackets.

---

## 1. The Tests

![The common string tests](../images/string-operators/1785573688097-951178336.png)

```bash
[[ -z "$s" ]]           # empty
[[ -n "$s" ]]           # not empty
[[ "$a" == "$b" ]]      # equal
[[ "$a" != "$b" ]]      # not equal
[[ "$a" < "$b" ]]       # alphabetically before
```

---

## 2. Pattern Matching

```bash
[[ "$file" == *.txt ]]         # ends in .txt
[[ "$name" == asha* ]]         # starts with asha
[[ "$path" == */src/* ]]       # contains /src/
```

The pattern goes on the right and must not be quoted. Quoting it makes it a literal string, which is a common and silent mistake.

```bash
[[ "$file" == "*.txt" ]]       # only matches the literal *.txt
```

---

## 3. Regular Expressions

```bash
[[ "$email" =~ ^[^@]+@[^@]+\.[a-z]+$ ]]
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]

if [[ "$s" =~ ([0-9]{4})-([0-9]{2}) ]]; then
    echo "year ${BASH_REMATCH[1]} month ${BASH_REMATCH[2]}"
fi
```

`BASH_REMATCH` holds the captured groups after a successful match. Element zero is the whole match.

---

## 4. A Real-Life Analogy

Checking a form field against a rule.

Is it filled in. Does it look like an email address. Does it start with the right prefix. Each is a different kind of question about the same text.

---

## 5. Length and Substrings

```bash
s="hello world"
echo ${#s}              # 11
echo ${s:0:5}           # hello
echo ${s:6}             # world
echo ${s: -5}           # world, note the space before -5
```

The space before a negative offset is required. Without it Bash reads `:-` as the default value operator.

---

## 6. Removing Parts

```bash
path="/home/asha/notes.txt"
echo ${path##*/}        # notes.txt, the filename
echo ${path%/*}         # /home/asha, the directory
echo ${path%.txt}       # strip the extension
```

`#` removes from the front and `%` from the back. Doubling the character makes it greedy.

These are faster than calling `basename` and `dirname`, because no external process is started.

---

## 7. Replacing

```bash
s="hello world"
echo ${s/world/there}      # first match
echo ${s//o/0}             # every match
echo ${s^^}                # uppercase
echo ${s,,}                # lowercase
```

All of this is built into Bash. For simple substitution it avoids piping through `sed`, which matters inside a loop.

---

