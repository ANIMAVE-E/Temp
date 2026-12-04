# Pattern Matching

*Bash › 9: Strings*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/pattern-matching

Bash can strip and replace parts of a string using patterns. These are the expansions that replace most uses of `basename`, `dirname` and `sed`.

---

## 1. Stripping From Each End

![Stripping a prefix or a suffix with a pattern](../images/pattern-matching/1785574094211-597694026.png)

```bash
path="/home/asha/notes.txt"

echo ${path##*/}       # notes.txt, greedy from the front
echo ${path#*/}        # home/asha/notes.txt, shortest from the front
echo ${path%/*}        # /home/asha, shortest from the back
echo ${path%%.*}       # /home/asha/notes, greedy from the back
```

| Operator | Does |
|---|---|
| # | Remove the shortest match from the front |
| ## | Remove the longest match from the front |
| % | Remove the shortest match from the back |
| %% | Remove the longest match from the back |

---

## 2. Remembering Which Is Which

On a keyboard, `#` is to the left of `%`. `#` works from the left of the string and `%` from the right.

Doubling the character makes it greedy. That is the whole rule.

---

## 3. A Real-Life Analogy

Trimming an address down to what you need.

Take everything before the last slash to get the folder. Take everything after it to get the file. Same string, two different questions.

---

## 4. Replacing

```bash
s="hello world"
echo ${s/world/there}       # first match
echo ${s//o/0}              # every match
echo ${s/#hello/goodbye}    # only at the start
echo ${s/%world/there}      # only at the end
```

One slash replaces the first occurrence and two replaces all. For simple substitution this avoids piping through `sed`.

---

## 5. Case Conversion

```bash
s="Hello World"
echo ${s^^}          # HELLO WORLD
echo ${s,,}          # hello world
echo ${s^}           # Hello World, first character only
echo ${s,}           # hello World
```

Bash 4 and later. Useful for normalising a user's answer before comparing it.

---

## 6. Real Examples

```bash
for f in *.txt; do
    mv "$f" "${f%.txt}.md"        # change the extension
done

filename="${path##*/}"
basename="${filename%.*}"
extension="${filename##*.}"

url="https://example.com/path"
host="${url#*://}"
host="${host%%/*}"                 # example.com
```

---

## 7. It Is Globs Not Regex

```bash
echo ${s#h*o}          # glob, * means anything
echo ${s#[0-9]}        # a character class works
# there is no + or ? quantifier and no capture groups
```

These patterns are shell globs. For anything needing real regular expressions you want `[[ =~ ]]` or `sed`.

---

