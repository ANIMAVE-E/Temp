# Looping Through Arrays

*Bash › 8: Arrays*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/looping-through-arrays

Iterating an array is straightforward and there is exactly one correct form. The variations all have subtle bugs.

---

## 1. The Right Way

![A quoted expansion keeping elements separate](../images/looping-through-arrays/1785574093672-583656077.png)

```bash
for f in "${files[@]}"; do
    echo "$f"
done
```

Quotes and `[@]`. Without the quotes, an element containing a space becomes two iterations.

---

## 2. What Goes Wrong Without Quotes

```bash
files=("my notes.txt" "report.pdf")

for f in ${files[@]}; do echo "[$f]"; done
# [my]
# [notes.txt]
# [report.pdf]
```

Three iterations from two elements. Every command in the loop then operates on a filename that does not exist.

---

## 3. A Real-Life Analogy

Reading a list where some entries contain commas.

Splitting on every comma turns one entry into two. The list was correct and the way it was read was not.

---

## 4. Looping by Index

```bash
for i in "${!files[@]}"; do
    echo "$i: ${files[$i]}"
done

for (( i=0; i<${#files[@]}; i++ )); do
    echo "${files[$i]}"
done
```

`${!files[@]}` gives the indexes that actually exist. The C style loop assumes indexes are contiguous, which is wrong for a sparse array.

---

## 5. Two Arrays Together

```bash
names=("Asha" "Ravi")
scores=(92 87)

for i in "${!names[@]}"; do
    echo "${names[$i]}: ${scores[$i]}"
done
```

Bash has no zip. Looping by index over one array and reading the same index from the other is the usual approach.

---

## 6. Associative Arrays

```bash
declare -A config=([host]="localhost" [port]="8080")

for key in "${!config[@]}"; do
    echo "$key = ${config[$key]}"
done
```

The order is not the insertion order and is not sorted. If order matters, pipe the keys through `sort`.

---

## 7. Empty Arrays

```bash
empty=()
for x in "${empty[@]}"; do echo "never runs"; done

set -u
for x in "${empty[@]}"; do :; done     # error in older Bash
for x in "${empty[@]:-}"; do :; done   # safe
```

With `set -u`, expanding an empty array raised an error before Bash 4.4. Adding `:-` makes it safe on older systems.

---

