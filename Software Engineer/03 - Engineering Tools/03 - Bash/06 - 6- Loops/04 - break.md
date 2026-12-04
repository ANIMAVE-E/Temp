# break

*Bash › 6: Loops*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/break

`break` leaves a loop immediately. It is how you stop early when you have found what you were looking for.

---

## 1. Leaving Early

![break leaving the loop and continue skipping an iteration](../images/break/1785573688374-565742409.png)

```bash
for f in *.log; do
    if grep -q "FATAL" "$f"; then
        echo "Found a fatal error in $f"
        break
    fi
done
```

Once the first match is found there is no reason to read the rest. `break` stops the loop there.

---

## 2. A Real-Life Analogy

Stopping the search once you have found the item.

Nobody keeps opening boxes after finding what they came for. Continuing would be correct and pointless.

---

## 3. In a while Loop

```bash
while true; do
    read -p "Command: " cmd
    if [[ "$cmd" == "quit" ]]; then
        break
    fi
    process "$cmd"
done
```

An infinite loop with a `break` is the standard shape for an interactive prompt.

---

## 4. Breaking Out of Nested Loops

```bash
for i in {1..3}; do
    for j in {1..3}; do
        if (( i * j > 4 )); then
            break 2        # leave both loops
        fi
        echo "$i x $j"
    done
done
```

`break 2` leaves two levels. Plain `break` would only leave the inner loop and the outer one would continue.

---

## 5. It Does Not Exit the Script

```bash
for f in *.txt; do
    [[ -r "$f" ]] || break
    process "$f"
done
echo "This still runs"
```

`break` ends the loop and execution continues afterwards. To leave the script entirely you need `exit`.

---

## 6. In a case Inside a Loop

```bash
while read -r line; do
    case "$line" in
        END) break ;;
        \#*) continue ;;
        *)   process "$line" ;;
    esac
done < input.txt
```

`break` inside a `case` breaks the loop, not the `case`. That is what you want and it is worth knowing explicitly.

---

## 7. A Search Loop

```bash
found=""
for dir in /usr/local/bin /usr/bin /bin; do
    if [[ -x "$dir/mytool" ]]; then
        found="$dir/mytool"
        break
    fi
done

[[ -n "$found" ]] || { echo "mytool not found" >&2; exit 1; }
```

Setting a variable then breaking, and checking the variable afterwards, is the standard way to report whether a search succeeded.

---

