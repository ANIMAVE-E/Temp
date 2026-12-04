# sort

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/sort

`sort` orders lines. Its defaults are alphabetical, and that catches everyone the first time they sort numbers.

---

## 1. The Numeric Trap

![Alphabetical sorting putting 10 before 9](../images/sort/1785569134109-891264396.png)

```bash
sort sizes.txt        # 1, 10, 100, 2, 20, 3
sort -n sizes.txt     # 1, 2, 3, 10, 20, 100
```

Alphabetically, 10 comes before 9 because the character 1 comes before 9. That is correct string ordering and almost never what you wanted.

`-n` is the fix and you will type it constantly.

---

## 2. The Flags

| Flag | Does |
|---|---|
| -n | Sort numerically |
| -h | Sort human readable sizes such as 2K and 3G |
| -r | Reverse the order |
| -u | Remove duplicates |
| -k | Sort by a particular column |
| -t | Set the column delimiter |

```bash
du -sh /var/* | sort -h        # sizes in the right order
sort -rn scores.txt | head     # top ten
sort -u names.txt              # unique, sorted
```

`-h` is the one people miss. Sorting `du` output without it puts 900M after 2G.

---

## 3. Sorting by a Column

```bash
sort -t: -k3 -n /etc/passwd        # by user id
sort -t, -k2 -r data.csv           # by the second column, descending
sort -k2,2 -k1,1 data.txt          # second column, then first as a tiebreak
```

`-k2,2` means use only column two. Writing `-k2` means from column two to the end of the line, which is a different sort and a common surprise.

---

## 4. A Real-Life Analogy

Filing cards by hand.

Sorting by surname is one pass. Sorting by surname and then by first name within it is two rules applied in order. That is exactly what multiple `-k` flags do.

---

## 5. It Handles Files Bigger Than Memory

```bash
sort huge.log > sorted.log
sort -S 2G huge.log > sorted.log     # allow more memory
```

`sort` splits large input into chunks, sorts each on disk and merges them. A file larger than your RAM sorts fine, just more slowly.

---

## 6. The Counting Idiom

```bash
sort access.log | uniq -c | sort -rn | head
```

This appears in every log analysis. Sort so duplicates are adjacent, count them, then sort by the count with the biggest first.

Memorise this pipeline. It answers what happened most often for any kind of text data.

---

## 7. Locale Affects the Result

```bash
LC_ALL=C sort file.txt      # plain byte order, predictable
```

Your locale changes how sorting treats case and accented characters. That is fine interactively and a real problem in scripts whose output is compared across machines.

Setting `LC_ALL=C` gives byte order, which is consistent everywhere and also faster.

---

