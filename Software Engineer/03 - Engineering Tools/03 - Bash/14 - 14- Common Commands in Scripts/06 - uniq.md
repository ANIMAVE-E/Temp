# uniq

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/uniq

`uniq` removes repeated lines. It only sees adjacent ones, which is why it is nearly always preceded by `sort`.

---

## 1. Adjacent Only

![Sorted lines being collapsed with a count](../images/uniq/1785574688671-140208053.png)

```bash
sort file.txt | uniq
sort file.txt | uniq -c           # with counts
sort file.txt | uniq -d           # only the duplicated lines
sort file.txt | uniq -u           # only the lines appearing once
```

---

## 2. Without sort It Misses Things

```bash
printf 'a\nb\na\n' | uniq
# a
# b
# a

printf 'a\nb\na\n' | sort | uniq
# a
# b
```

The two a lines are not next to each other, so `uniq` does not see them as duplicates. This is the mistake almost everyone makes once.

---

## 3. A Real-Life Analogy

Checking a queue for two identical people standing together.

You only compare each person to the one in front. If the pair is at opposite ends of the queue, you will never notice.

---

## 4. sort -u Against sort and uniq

```bash
sort -u file.txt                  # deduplicate
sort file.txt | uniq              # the same result
sort file.txt | uniq -c           # -u cannot do this
```

Use `sort -u` when you only want unique lines. Keep the pipeline when you need counts or want just the duplicates.

---

## 5. Counting Occurrences

```bash
awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -10
```

Extract the field, sort so duplicates group, count, then sort by count. This one line answers which IP hit us most, which is worth memorising.

---

## 6. Ignoring Part of the Line

```bash
uniq -f 1 file.txt          # skip the first field
uniq -s 10 file.txt         # skip the first 10 characters
uniq -i file.txt            # ignore case
```

`-s` is useful on log lines that start with a timestamp, where two otherwise identical messages would never look equal.

---

## 7. Deduplicating Without Sorting

```bash
awk '!seen[$0]++' file.txt
```

This keeps the original order and removes later duplicates. It holds every distinct line in memory, so on a very large file `sort -u` is the safer choice.

---

