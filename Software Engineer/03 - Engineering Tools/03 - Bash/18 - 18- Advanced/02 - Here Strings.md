# Here Strings

*Bash › 18: Advanced*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/here-strings

A here string feeds one string into a command as input. It replaces an `echo` and a pipe with three characters.

---

## 1. Three Angle Brackets

![A single string fed straight into a command](../images/here-strings/1785574694001-893377255.png)

```bash
grep "error" <<< "$logline"
tr ':' '\n' <<< "$PATH"
wc -w <<< "$sentence"

echo "$logline" | grep "error"        # the same thing
```

Both work. The here string starts one process instead of two and reads more directly.

---

## 2. Reading Into Variables

```bash
read -r first last <<< "Asha Kumar"
echo "$last, $first"        # Kumar, Asha

IFS=: read -r user pass uid <<< "asha:x:1001"
```

This is the neatest way to split a string into named parts. With a pipe, `read` runs in a subshell and the variables are gone afterwards.

---

## 3. A Real-Life Analogy

Handing over a single sheet instead of a folder.

The recipient does the same job either way. You just did not need to assemble a folder for one page.

---

## 4. It Adds a Newline

```bash
wc -c <<< "abc"         # 4, not 3
printf 'abc' | wc -c     # 3
```

A here string appends a trailing newline. That is usually harmless and occasionally matters when checksumming or measuring exactly.

---

## 5. Avoiding the Subshell

```bash
count=0
echo "$data" | while read -r line; do (( count++ )); done
echo $count        # 0

while read -r line; do (( count++ )); done <<< "$data"
echo $count        # correct
```

The right side of a pipe is a subshell. A here string is a redirect, so the loop stays in the current shell and its variables survive.

---

## 6. Against a Here Document

```bash
grep pattern <<< "$one_line"

grep pattern << EOF
line one
line two
EOF
```

One string against a block. Reach for the here string whenever the content is already in a variable.

---

## 7. Quote It

```bash
text="hello   world"
cat <<< $text          # hello world, spacing lost
cat <<< "$text"        # hello   world
```

The same rule as everywhere else. Unquoted, the value is word split before it reaches the command.

---

