# String Length

*Bash › 9: Strings*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/string-length

Bash can measure a string without calling any external program. That matters more than it sounds inside a loop.

---

## 1. The Hash Prefix

![The parameter expansion that gives a string's length](../images/string-length/1785574093672-272753770.png)

```bash
s="hello"
echo ${#s}              # 5

name="Asha Kumar"
echo ${#name}           # 10, spaces count
```

No dollar sign before the variable name inside the braces. `${#$s}` is a syntax error.

---

## 2. Against External Tools

```bash
echo -n "$s" | wc -c        # starts a process
echo ${#s}                   # built in, instant
```

In a loop over ten thousand lines, the built in form finishes while the other is still starting processes.

---

## 3. A Real-Life Analogy

Measuring with a ruler you are already holding.

Both give the right answer. One of them does not involve walking to another room first.

---

## 4. Validating Input

```bash
read -sp "Password: " pass
echo
if (( ${#pass} < 12 )); then
    echo "Password must be at least 12 characters" >&2
    exit 1
fi
```

A length check is the most common use. Note `(( ))` for the numeric comparison, which reads better than `-lt`.

---

## 5. Related Counts

```bash
arr=(a b c)
echo ${#arr[@]}          # 3, number of elements
echo ${#arr[0]}          # 1, length of the first element
echo ${#arr}             # 1, length of element zero
```

The same syntax means different things depending on the subscript. `${#arr}` without a subscript is the length of the first element, not the array size, which surprises people.

---

## 6. Characters Against Bytes

```bash
s="café"
echo ${#s}                       # 4 characters
echo -n "$s" | wc -c             # 5 bytes in UTF-8
```

Bash counts characters when the locale is set correctly. That is usually what you want for validation and not what you want for a size limit.

---

## 7. Empty Against Unset

```bash
unset s
echo ${#s}              # 0
s=""
echo ${#s}              # 0

[[ -v s ]] && echo "set"    # distinguishes them
```

Length alone cannot tell an empty variable from one that does not exist. `-v` or `-z` with `${var+x}` is how you check that.

---

