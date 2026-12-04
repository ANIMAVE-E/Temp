# Loops

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/loops

Loops repeat work. Almost every useful script has one, usually running the same operation over a list of files.

---

## 1. Three Kinds

![for while and until and when each applies](../images/loops/1785569601816-319631675.png)

```bash
for f in *.txt; do echo "$f"; done

while [ $n -lt 5 ]; do echo $n; n=$((n+1)); done

until ping -c1 host &>/dev/null; do sleep 2; done
```

`for` when you know the list. `while` when you are waiting for something to stop being true. `until` when you are waiting for it to become true.

---

## 2. Looping Over Files

```bash
for f in *.log; do
    gzip "$f"
done
```

Quote the variable. A filename with a space breaks the loop otherwise, and it will do so on someone else's machine rather than yours.

```bash
shopt -s nullglob
for f in *.log; do ... done
```

Without `nullglob`, a pattern that matches nothing is passed through literally, and the loop runs once with `*.log` as the filename.

---

## 3. Looping Over Numbers

```bash
for i in {1..5}; do echo $i; done
for i in $(seq 1 5); do echo $i; done
for ((i=1; i<=5; i++)); do echo $i; done
```

The brace form is simplest. The C style form is the one to use when the bounds come from variables, since `{1..$n}` does not expand.

---

## 4. A Real-Life Analogy

A stack of envelopes to stamp.

You do not write separate instructions for each one. You describe the action once and apply it until the stack is empty.

---

## 5. Reading Lines Safely

```bash
while IFS= read -r line; do
    process "$line"
done < input.txt
```

Do not use `for line in $(cat file)`. That splits on spaces rather than newlines, so a line with two words becomes two iterations.

---

## 6. break and continue

```bash
for f in *.txt; do
    [ -s "$f" ] || continue     # skip empty files
    grep -q ERROR "$f" && break # stop at the first with errors
    process "$f"
done
```

`continue` skips to the next iteration. `break` leaves the loop entirely. Both make loops much easier to read than deeply nested conditions.

---

## 7. Loops and Pipes

```bash
count=0
cat file.txt | while read line; do count=$((count+1)); done
echo $count        # still 0
```

A loop on the right of a pipe runs in a subshell, so variables it sets are lost when it ends.

```bash
count=0
while read line; do count=$((count+1)); done < file.txt
echo $count        # correct
```

Redirecting instead of piping keeps the loop in the current shell. This bug is subtle and the symptom is a counter that is always zero.

---

