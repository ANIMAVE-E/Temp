# Substring

*Bash › 9: Strings*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/substring

Bash can take a slice of a string without calling `cut` or `awk`. The syntax is compact and worth memorising.

---

## 1. Offset and Length

![Taking a slice with an offset and an optional length](../images/substring/1785574094210-831035048.png)

```bash
s="hello world"
echo ${s:0:5}        # hello
echo ${s:6}          # world
echo ${s:6:3}        # wor
```

The first number is where to start, counting from zero. The second is how many characters, and leaving it out means to the end.

---

## 2. From the End

```bash
echo ${s: -5}         # world, note the space
echo ${s:(-5)}        # the same, using parentheses
echo ${s: -5:3}       # wor
```

The space before a negative offset is required. Without it Bash reads `:-` as the default value operator and returns something entirely different.

---

## 3. A Real-Life Analogy

Cutting a section from a strip of paper.

You say where to start and how long. Everything else stays where it was, because the original is untouched.

---

## 4. It Beats External Tools

```bash
echo "$s" | cut -c1-5        # starts a process
echo ${s:0:5}                 # built in
```

Inside a loop over a large file, the difference between built in expansion and a pipeline is minutes rather than seconds.

---

## 5. Practical Uses

```bash
hash="a3f9c2d8e1b4f7a6"
short="${hash:0:7}"              # a3f9c2d

date="2026-08-01"
year="${date:0:4}"               # 2026
month="${date:5:2}"              # 08

line="ERROR: something failed"
level="${line:0:5}"              # ERROR
```

---

## 6. On Arrays

```bash
arr=(a b c d e)
echo "${arr[@]:1:3}"       # b c d, elements not characters
echo "${arr[1]:0:1}"       # b, first character of element 1
```

The same syntax slices an array when applied to `[@]` and slices a string when applied to one element. Which one you get depends on the subscript.

---

## 7. Truncating for Display

```bash
truncate() {
    local s="$1" max="${2:-40}"
    if (( ${#s} > max )); then
        echo "${s:0:max-3}..."
    else
        echo "$s"
    fi
}
```

A small helper like this keeps table output aligned. Note that `max-3` works inside the expansion without `$(( ))`.

---

