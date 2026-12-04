# awk

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/awk

`awk` splits each line into fields and lets you work with them. For anything column shaped it beats a loop by a long way.

---

## 1. Fields Are Numbered

![A line split into numbered fields](../images/awk/1785574688671-957147903.png)

```bash
echo "asha 92 pass" | awk '{print $2}'        # 92
awk '{print $1, $3}' scores.txt
awk '{print NF}' file.txt                      # fields per line
awk 'END {print NR}' file.txt                  # total lines
```

`$0` is the whole line. `NF` is the number of fields and `NR` is the current line number.

---

## 2. Pattern and Action

```bash
awk '$2 > 90 {print $1}' scores.txt
awk '/ERROR/ {print $0}' app.log
awk 'NR > 1 {print}' data.csv        # skip a header row
```

The pattern before the braces decides which lines the action runs on. Leaving out the pattern means every line, and leaving out the action means print the line.

---

## 3. A Real-Life Analogy

Reading a spreadsheet column by column.

Each row has the same shape, so you can say the third column without looking at the rest. That is exactly what awk assumes.

---

## 4. A Different Separator

```bash
awk -F: '{print $1}' /etc/passwd
awk -F, '{print $2}' data.csv
awk -F'\t' '{print $1}' data.tsv
```

`-F` sets the input separator. Without it, awk splits on any run of whitespace, which is usually right for command output and wrong for CSV.

---

## 5. Adding Things Up

```bash
awk '{sum += $2} END {print sum}' scores.txt
awk '{sum += $2} END {print sum/NR}' scores.txt
du -s * | awk '{total += $1} END {print total " KB"}'
```

Variables need no declaration and start at zero. `END` runs once after the last line, which is where a total belongs.

---

## 6. It Replaces a Loop

```bash
while read -r name score; do
    if (( score > 90 )); then echo "$name"; fi
done < scores.txt

awk '$2 > 90 {print $1}' scores.txt
```

One line instead of four, and on a large file it finishes in a fraction of the time because there is no per-line process.

---

## 7. Formatting Output

```bash
awk '{printf "%-20s %5d\n", $1, $2}' scores.txt
awk 'BEGIN {print "Name  Score"} {print $1, $2}' scores.txt
```

`printf` inside awk works like the C function and is how you get aligned columns. `BEGIN` runs before the first line, which is where a header goes.

---

