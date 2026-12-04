# Read a File Line by Line

*Bash › 10: File Handling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/read-a-file-line-by-line

Reading a file line by line has one correct form. Almost every variation people write from memory has a subtle bug.

---

## 1. The Correct Loop

![A while read loop taking one line per iteration](../images/read-a-file-line-by-line/1785574094212-789711216.png)

```bash
while IFS= read -r line; do
    echo "Line: $line"
done < input.txt
```

Three details matter. `IFS=` stops leading and trailing whitespace being stripped. `-r` stops backslashes being interpreted. The redirect feeds the file in.

---

## 2. What Each Part Prevents

| Missing | Symptom |
|---|---|
| IFS= | Indentation is silently removed |
| -r | A path like C:\temp loses its backslash |
| Quotes on "$line" | Values split on spaces downstream |

---

## 3. Do Not Use for

```bash
for line in $(cat file.txt); do ... done
```

This splits on every space, not on newlines. A line with three words becomes three iterations, and an empty line disappears entirely.

It also reads the whole file into memory first, which matters on a large one.

---

## 4. A Real-Life Analogy

Reading a page one line at a time against tipping out a bag of words.

The line structure was the information. Losing it means every downstream step is working with the wrong units.

---

## 5. The Last Line Without a Newline

```bash
while IFS= read -r line || [[ -n "$line" ]]; do
    echo "$line"
done < input.txt
```

`read` returns non-zero at end of file, so a final line with no trailing newline is dropped. The extra condition catches it.

---

## 6. Reading Command Output

```bash
while IFS= read -r line; do
    echo "$line"
done < <(find . -name '*.log')

find . -name '*.log' | while read -r line; do ... done    # subshell
```

Process substitution keeps the loop in the current shell so variables set inside it survive. The pipe form runs the loop in a subshell and loses them.

---

## 7. Splitting Fields While Reading

```bash
while IFS=: read -r user _ uid _ _ home shell; do
    echo "$user has uid $uid and shell $shell"
done < /etc/passwd
```

Setting `IFS` to the delimiter splits each line into the named variables. The underscore is a conventional name for a field you are ignoring.

---

