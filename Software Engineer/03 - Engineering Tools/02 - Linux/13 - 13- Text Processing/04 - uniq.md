# uniq

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/uniq

`uniq` removes repeated lines. It has one requirement that trips up almost everyone.

---

## 1. It Only Sees Neighbours

![uniq only collapsing adjacent duplicates unless the input is sorted](../images/uniq/1785569134109-796547303.png)

```bash
uniq names.txt          # only removes duplicates that sit together
sort names.txt | uniq   # removes all duplicates
```

`uniq` compares each line with the one before it. A duplicate ten lines away is invisible to it.

Almost every use of `uniq` therefore starts with `sort`. If you forget, the output looks plausible and is quietly wrong.

---

## 2. Counting Is the Real Use

```bash
sort access.log | uniq -c | sort -rn | head
  4821 GET /api/users
  1203 GET /api/orders
   187 POST /api/login
```

`-c` prefixes each line with how many times it appeared. This is the single most useful thing `uniq` does.

---

## 3. Finding Duplicates and Uniques

```bash
sort file.txt | uniq -d      # only lines that appear more than once
sort file.txt | uniq -u      # only lines that appear exactly once
```

`-d` answers what is duplicated here. `-u` answers what appears only once, which is how you spot the odd entry in a list.

---

## 4. A Real-Life Analogy

Counting votes by stacking papers.

You sort them into piles first so identical ones sit together. Then counting each pile is trivial. Counting an unsorted heap by looking at neighbours would give nonsense.

---

## 5. Comparing Part of a Line

```bash
sort file.txt | uniq -f1        # ignore the first field
sort file.txt | uniq -s10       # ignore the first ten characters
sort file.txt | uniq -i         # ignore case
```

`-f` and `-s` are useful on log lines that begin with a timestamp. Two identical messages a minute apart are duplicates for your purposes, and skipping the timestamp lets `uniq` see that.

---

## 6. sort -u Against sort and uniq

```bash
sort -u file.txt           # unique lines
sort file.txt | uniq       # the same result
```

`sort -u` is faster and shorter when you only want deduplication.

Use the pipeline when you need `-c`, `-d` or `-u` from `uniq`, since `sort` cannot count or filter by frequency.

---

