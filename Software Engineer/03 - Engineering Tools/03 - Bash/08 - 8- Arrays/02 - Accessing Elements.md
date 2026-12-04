# Accessing Elements

*Bash › 8: Arrays*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/accessing-elements

Reading from a Bash array needs braces and the right subscript. Getting the syntax slightly wrong gives an answer rather than an error.

---

## 1. The Forms

![Accessing one element all elements and the count](../images/accessing-elements/1785574093672-637921597.png)

```bash
fruits=("apple" "banana" "cherry")

echo "${fruits[0]}"        # apple
echo "${fruits[@]}"        # apple banana cherry
echo "${#fruits[@]}"       # 3
echo "${!fruits[@]}"       # 0 1 2
```

The braces are not optional. `$fruits[0]` expands `$fruits` to the first element and then prints a literal `[0]`.

---

## 2. The Bare Name Is Element Zero

```bash
echo "$fruits"          # apple
echo "${fruits[0]}"     # apple, the same
```

Using an array's name without a subscript gives the first element. That is why a mistyped array reference silently returns one item instead of failing.

---

## 3. A Real-Life Analogy

Asking for the drawer against asking for what is in drawer three.

Both are valid requests. Only one gives you what you meant, and the other gives you something plausible.

---

## 4. At Against Star

```bash
arr=("one two" "three")

for x in "${arr[@]}"; do echo "[$x]"; done
# [one two]
# [three]

for x in "${arr[*]}"; do echo "[$x]"; done
# [one two three]
```

`[@]` keeps elements separate. `[*]` joins them into one string. Almost always you want `[@]`.

---

## 5. Negative Indexes

```bash
echo "${arr[-1]}"        # the last element
echo "${arr[-2]}"        # the second from last
```

Available from Bash 4.3. Before that you needed `${arr[${#arr[@]}-1]}`, which is why you still see that written.

---

## 6. Slices

```bash
echo "${arr[@]:1:2}"       # two elements starting at index 1
echo "${arr[@]:2}"         # from index 2 to the end
subset=("${arr[@]:0:3}")   # the first three, as a new array
```

---

## 7. Checking Whether an Element Exists

```bash
if [[ -v arr[2] ]]; then echo "index 2 is set"; fi
if [[ -n "${arr[2]:-}" ]]; then echo "index 2 is non-empty"; fi
```

`-v` tests whether the index is set at all, which differs from whether it holds an empty string. In a sparse array that distinction matters.

---

