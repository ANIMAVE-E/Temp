# awk

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/awk

`awk` is a small programming language for text in columns. You do not need to learn the language to get most of the value from it.

---

## 1. Fields Are Numbered

![awk splitting each line into numbered fields](../images/awk/1785569134110-345032636.png)

```bash
awk '{print $1}' file.txt         # the first field
awk '{print $1, $3}' file.txt     # first and third
awk '{print $NF}' file.txt        # the last field
awk '{print NF}' file.txt         # how many fields
```

`awk` splits every line on whitespace by default and collapses runs of it. That is why it works on command output where `cut` fails.

---

## 2. The Everyday Uses

```bash
ps aux | awk '{print $2, $11}'                 # pid and command
df -h | awk '$5 > 80 {print $6, $5}'           # mounts over 80 percent
awk -F: '{print $1}' /etc/passwd               # a different delimiter
awk '{sum += $3} END {print sum}' data.txt     # add up a column
```

That third example is `cut` territory. The other three are things `cut` cannot do at all.

---

## 3. A Real-Life Analogy

A spreadsheet formula applied to every row.

You write one rule. It runs against each row in turn, can look at any column and can keep a running total. That is precisely what `awk` is.

---

## 4. Patterns Before Actions

```bash
awk '/ERROR/ {print $1}' app.log            # only matching lines
awk '$3 > 100 {print $1}' data.txt          # only where a column is large
awk 'NR > 1 {print}' data.csv               # skip the header row
awk 'NR % 2 == 0' file.txt                  # every second line
```

The pattern goes before the braces. With no pattern the action runs on every line, and with no action the matching line is printed.

---

## 5. BEGIN and END

```bash
awk 'BEGIN {print "Report"} {print $1} END {print NR " rows"}' data.txt
awk '{sum += $2} END {print "Total:", sum}' sales.txt
awk '{sum += $2} END {print "Average:", sum/NR}' sales.txt
```

`BEGIN` runs once before any input and `END` runs once after all of it. `NR` is the number of records read, so in `END` it is the line count.

---

## 6. Setting the Delimiter

```bash
awk -F, '{print $2}' data.csv          # comma
awk -F: '{print $1, $6}' /etc/passwd   # colon
awk -F'\t' '{print $1}' data.tsv       # tab
```

`-F` takes a single character or a regular expression, which means you can split on something like one or more commas if the data is untidy.

---

## 7. When to Use Which

| Task | Tool |
|---|---|
| Find lines containing text | grep |
| Replace text | sed |
| Take a column from clean data | cut |
| Take a column from spaced output | awk |
| Calculate from columns | awk |
| Anything with real logic | A script in Python |

The last row is worth taking seriously. A pipeline of six commands that nobody can read is worse than fifteen lines of Python that anyone can.

---

