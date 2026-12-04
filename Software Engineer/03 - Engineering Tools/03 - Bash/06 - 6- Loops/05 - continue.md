# continue

*Bash › 6: Loops*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/continue

`continue` skips the rest of the current iteration and moves to the next. It is how you filter inside a loop without nesting.

---

## 1. Skipping an Item

![An item being skipped and the loop moving on](../images/continue/1785574093669-900646842.png)

```bash
for f in *.txt; do
    [[ -s "$f" ]] || continue        # skip empty files
    process "$f"
done
```

Everything after the `continue` is skipped for that item. The loop moves straight to the next one.

---

## 2. It Flattens Nesting

```bash
# nested
for f in *.txt; do
    if [[ -s "$f" ]]; then
        if [[ -r "$f" ]]; then
            process "$f"
        fi
    fi
done

# flat
for f in *.txt; do
    [[ -s "$f" ]] || continue
    [[ -r "$f" ]] || continue
    process "$f"
done
```

The second version keeps the real work at the left margin. Each skip condition is stated once and read in order.

---

## 3. A Real-Life Analogy

Sorting post and putting some straight in the recycling.

You do not open it or file it. You move on to the next item without breaking your rhythm.

---

## 4. Skipping Comments and Blanks

```bash
while IFS= read -r line; do
    [[ -z "$line" ]] && continue          # skip blank lines
    [[ "$line" =~ ^# ]] && continue       # skip comments
    process "$line"
done < config.txt
```

This is the standard shape for reading a configuration file. Two lines handle everything that is not real content.

---

## 5. In Nested Loops

```bash
for i in {1..3}; do
    for j in {1..3}; do
        (( i == j )) && continue      # skip the inner iteration
        echo "$i $j"
    done
done

continue 2      # skip to the next iteration of the outer loop
```

A number after `continue` says how many levels to skip, exactly like `break`.

---

## 6. Be Careful in while Loops

```bash
count=0
while [[ $count -lt 5 ]]; do
    [[ $count -eq 2 ]] && continue      # infinite loop
    (( count++ ))
done
```

The increment is after the `continue`, so at 2 the counter never advances and the loop runs forever.

In a `while` loop, make sure whatever moves the condition forward happens before any `continue`.

---

## 7. Counting What You Skipped

```bash
processed=0
skipped=0
for f in *.txt; do
    if [[ ! -s "$f" ]]; then
        (( skipped++ ))
        continue
    fi
    process "$f"
    (( processed++ ))
done
echo "Processed $processed, skipped $skipped"
```

A script that reports what it skipped is much easier to trust than one that silently ignores things.

---

