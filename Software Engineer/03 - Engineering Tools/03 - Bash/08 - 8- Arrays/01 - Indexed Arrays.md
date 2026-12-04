# Indexed Arrays

*Bash › 8: Arrays*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/indexed-arrays

An array holds several values under one name. Bash arrays have awkward syntax and they solve a problem plain variables cannot.

---

## 1. Creating One

![An array with elements at numbered positions](../images/indexed-arrays/1785574093672-249528026.png)

```bash
fruits=("apple" "banana" "cherry")
fruits[3]="date"
fruits+=("elderberry")        # append

declare -a empty=()
```

Indexes start at zero. Assigning to an index beyond the end extends the array.

---

## 2. A Real-Life Analogy

A numbered row of pigeonholes.

One name for the whole rack and a number for each slot. Emptying slot three leaves it empty rather than shifting everything along.

---

## 3. Where They Are Genuinely Needed

```bash
args=()
args+=(--verbose)
[[ -n "$config" ]] && args+=(--config "$config")
[[ -n "$output" ]] && args+=(--output "$output")

mycommand "${args[@]}"
```

Building command arguments is the case where arrays are the correct answer. A plain string breaks as soon as a value contains a space, and quoting does not help because the parts must stay separate.

---

## 4. Filling From Command Output

```bash
mapfile -t files < <(find . -name '*.log')
readarray -t lines < input.txt

files=($(find . -name '*.log'))        # wrong, splits on every space
```

`mapfile` reads lines correctly, including filenames with spaces. The third line is a common mistake that works until someone has a space in a path.

---

## 5. Sparse Arrays

```bash
arr=(a b c d)
unset 'arr[1]'
echo "${arr[@]}"          # a c d
echo "${#arr[@]}"         # 3
echo "${!arr[@]}"         # 0 2 3
```

Removing an element leaves a hole rather than shifting the rest. `${!arr[@]}` lists the indexes that actually exist, which is the safe way to iterate a sparse array.

---

## 6. Associative Arrays

```bash
declare -A colours
colours[apple]="red"
colours[banana]="yellow"

echo "${colours[apple]}"
for k in "${!colours[@]}"; do
    echo "$k is ${colours[$k]}"
done
```

These are key value pairs and they need `declare -A` first. They require Bash 4, which means they do not work in the older Bash that ships with macOS.

---

## 7. Copying and Slicing

```bash
copy=("${original[@]}")            # a real copy
slice=("${arr[@]:1:3}")            # three elements from index 1
last="${arr[-1]}"                  # the last element
```

Note the quotes and the `[@]` when copying. Without them you get the first element only, which is a quiet and confusing bug.

---

