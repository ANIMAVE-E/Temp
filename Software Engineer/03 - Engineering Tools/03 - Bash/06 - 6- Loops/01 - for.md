# for

*Bash › 6: Loops*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/for

`for` repeats a block once per item in a list. It is the loop you will write most often.

---

## 1. Over a List

![A for loop running once per item](../images/for/1785573688098-474223702.png)

```bash
for name in Asha Ravi Priya; do
    echo "Hello, $name"
done

for f in *.txt; do
    echo "$f"
done
```

Quote the variable inside the loop. A filename with a space breaks everything downstream otherwise.

---

## 2. Over Numbers

```bash
for i in {1..5}; do echo $i; done
for i in {0..20..5}; do echo $i; done     # step of 5
for ((i=0; i<5; i++)); do echo $i; done   # C style
```

Brace expansion is simplest. Use the C style form when the bounds come from variables, because `{1..$n}` does not expand.

---

## 3. A Real-Life Analogy

A stack of envelopes to stamp.

You describe the action once and apply it until the stack is empty. Nobody writes separate instructions per envelope.

---

## 4. The Glob That Matches Nothing

```bash
for f in *.log; do echo "$f"; done
# with no .log files, prints the literal *.log

shopt -s nullglob
for f in *.log; do echo "$f"; done
# now the loop body does not run at all
```

Without `nullglob`, an unmatched pattern is passed through literally and the loop runs once with a filename that does not exist.

---

## 5. Do Not Loop Over cat

```bash
for line in $(cat file.txt); do ... done      # splits on spaces

while IFS= read -r line; do ... done < file.txt   # correct
```

The first form splits on every space, so a line with three words becomes three iterations. The `while read` form is the right way to read lines.

---

## 6. Over Command Output

```bash
for pid in $(pgrep nginx); do
    echo "nginx pid $pid"
done

for user in $(cut -d: -f1 /etc/passwd); do
    echo "$user"
done
```

This is safe when the output has no spaces in each item. For filenames, use a `while read` loop with `find -print0` instead.

---

## 7. Over Arguments

```bash
for arg in "$@"; do
    echo "Processing $arg"
done

for arg; do            # the same, $@ is the default
    echo "$arg"
done
```

Quoting `"$@"` is essential. Unquoted, an argument containing a space becomes two iterations.

---

