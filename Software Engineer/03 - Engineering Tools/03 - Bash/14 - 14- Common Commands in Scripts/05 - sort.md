# sort

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/sort

`sort` puts lines in order. Two flags cover almost everything you will need and one default catches people out constantly.

---

## 1. The Default Is Alphabetical

![The same lines sorted as text and as numbers](../images/sort/1785574688671-431252877.png)

```bash
sort names.txt
sort -r names.txt          # reverse
sort -n numbers.txt        # numeric
sort -u names.txt          # sorted and deduplicated
```

---

## 2. The Numeric Trap

```bash
printf '10\n9\n100\n' | sort
# 10
# 100
# 9

printf '10\n9\n100\n' | sort -n
# 9
# 10
# 100
```

As text, 100 comes before 9 because 1 comes before 9. Any sort of numbers needs `-n`.

---

## 3. A Real-Life Analogy

Filing by name against filing by house number.

Both are correct sorting. Which one you meant depends entirely on what is written on the folder, and the filing cabinet cannot tell.

---

## 4. Sorting by a Column

```bash
sort -k2 -n scores.txt              # by the second field, numerically
sort -t: -k3 -n /etc/passwd         # by uid
sort -k2,2 -k1,1 data.txt           # second field, then first
```

`-t` sets the separator and `-k` the field. Writing `-k2,2` restricts the key to that field only, which matters when a later field could break ties in a way you did not intend.

---

## 5. The Classic Pipeline

```bash
grep ERROR app.log | sort | uniq -c | sort -rn | head
```

Filter, sort so duplicates are adjacent, count them, sort by count descending, take the top few. This is the standard way to find the most common error in a log.

---

## 6. Human Readable Sizes

```bash
du -h | sort -h              # 1K before 1M before 1G
ls -lh | sort -k5 -h
```

`-h` understands K, M and G suffixes. Without it, 900K sorts after 2G because it is comparing text.

---

## 7. Locale and Large Files

```bash
LC_ALL=C sort file.txt              # byte order, faster and predictable
sort -S 2G huge.txt                 # more memory before spilling to disk
sort -T /var/tmp huge.txt           # somewhere with room for temporary files
```

Sorting order depends on the locale, so the same command can give different results on two machines. `LC_ALL=C` removes that variation, which matters if the output is compared later.

---

