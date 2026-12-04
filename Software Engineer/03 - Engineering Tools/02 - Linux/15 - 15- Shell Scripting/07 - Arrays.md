# Arrays

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/arrays

An array holds several values under one name. Bash arrays have some awkward syntax and they solve a real problem that plain variables cannot.

---

## 1. Creating and Reading

![An array with its elements at numbered positions](../images/arrays/1785569601816-953181625.png)

```bash
fruits=("apple" "banana" "cherry")

echo "${fruits[0]}"      # apple, counting starts at zero
echo "${fruits[@]}"      # every element
echo "${#fruits[@]}"     # how many, 3
echo "${!fruits[@]}"     # the indexes
```

The braces are not optional here. `$fruits[0]` does not work and prints something confusing instead.

---

## 2. Looping Properly

```bash
for f in "${fruits[@]}"; do
    echo "$f"
done
```

Use `"${array[@]}"` with the quotes. Without them, an element containing a space splits into two iterations.

`${array[*]}` joins everything into one string, which is almost never what a loop wants.

---

## 3. Modifying

```bash
fruits+=("date")           # append
fruits[1]="blueberry"      # replace by index
unset 'fruits[0]'          # remove, leaving a gap in the indexes
```

Removing an element leaves a hole. The array becomes sparse rather than shifting down, which surprises people expecting list behaviour.

---

## 4. A Real-Life Analogy

A numbered row of pigeonholes.

One name for the whole rack and a number for each slot. Emptying slot three does not move slot four along, it just leaves three empty.

---

## 5. Where They Are Genuinely Needed

```bash
args=()
args+=(--verbose)
[ -n "$config" ] && args+=(--config "$config")
mycommand "${args[@]}"
```

Building command arguments is the case where arrays are the correct answer. A plain string breaks the moment a value contains a space, and quoting it does not help because you need the parts to stay separate.

---

## 6. Filling From Command Output

```bash
mapfile -t files < <(find . -name '*.log')
readarray -t lines < input.txt

echo "Found ${#files[@]} files"
```

`mapfile` reads lines into an array correctly, including names with spaces. Doing it with `files=($(find ...))` splits on every space and produces nonsense.

---

## 7. Associative Arrays

```bash
declare -A colours
colours[apple]="red"
colours[banana]="yellow"

echo "${colours[apple]}"
for k in "${!colours[@]}"; do
    echo "$k is ${colours[$k]}"
done
```

These are key value pairs and they need `declare -A` first. They require Bash 4 or newer, which means they do not work in the older Bash that ships with macOS.

---

