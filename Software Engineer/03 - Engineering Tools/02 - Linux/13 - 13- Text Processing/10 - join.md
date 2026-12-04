# join

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/join

`paste` matches lines by position. `join` matches them by a shared value, which is what a database does.

---

## 1. Joining on a Key

![join matching rows from two files on a shared field](../images/join/1785569134516-492436386.png)

```bash
cat users.txt
1 asha
2 ravi

cat orders.txt
1 250
2 180

join users.txt orders.txt
1 asha 250
2 ravi 180
```

It matches on the first field of each file by default and outputs the key followed by the remaining fields from both.

---

## 2. Both Files Must Be Sorted

```bash
sort -k1,1 users.txt > u.sorted
sort -k1,1 orders.txt > o.sorted
join u.sorted o.sorted
```

This is the requirement people hit immediately. `join` reads both files once in parallel, so unsorted input produces missing rows with no error at all.

Same trap as `uniq`. The output looks reasonable and is incomplete.

---

## 3. A Real-Life Analogy

Matching two lists by an employee number rather than by row order.

Position matching breaks the moment one list is missing an entry. Matching on the number stays correct whatever order the rows are in.

---

## 4. Choosing the Field

```bash
join -1 2 -2 1 file1.txt file2.txt     # field 2 of the first, field 1 of the second
join -t, -1 1 -2 1 a.csv b.csv         # comma delimited
```

`-1` and `-2` name the key field in each file. `-t` sets the delimiter, and without it `join` assumes whitespace.

---

## 5. Unmatched Rows

```bash
join -a1 users.txt orders.txt      # include users with no order
join -a1 -a2 a.txt b.txt           # include unmatched from both
join -v1 users.txt orders.txt      # only users with no order
```

By default `join` drops anything that does not match, which is an inner join. `-a` keeps unmatched rows and `-v` shows only them.

`-v1` is genuinely useful. It answers which entries in this list are missing from that one.

---

## 6. When to Stop Using It

`join` handles two sorted files with a clean key. Beyond that it gets awkward quickly.

Three files, quoted fields or a key that needs normalising are all signs to move to `sqlite3` or a short Python script. Both will be clearer than a chain of joins.

```bash
sqlite3 :memory: -cmd '.mode csv' '.import a.csv A' '.import b.csv B' \
  'SELECT * FROM A JOIN B ON A.id = B.id;'
```

---

