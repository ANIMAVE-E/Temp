# cut

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/cut

`cut` pulls columns out of each line. It is the simplest way to get one field from structured text.

---

## 1. Splitting on a Delimiter

![cut taking one field from a delimited line](../images/cut/1785569134109-236874764.png)

```bash
cut -d: -f1 /etc/passwd          # every username
cut -d, -f2,4 data.csv           # the second and fourth columns
cut -d, -f2- data.csv            # from the second column onward
```

`-d` sets the delimiter and `-f` picks the fields. Both are required for anything other than tabs.

---

## 2. Tabs Are the Default

```bash
cut -f1 data.tsv        # works, tab is assumed
cut -f1 data.csv        # prints whole lines, there are no tabs
```

Forgetting `-d` on a comma separated file produces the entire line rather than an error. It looks like the command did nothing, which is a confusing failure.

---

## 3. A Real-Life Analogy

Cutting one column out of a printed table with scissors.

You are not reading or reordering anything. You are taking the same vertical slice from every row.

---

## 4. Cutting by Character

```bash
cut -c1-10 file.txt      # the first ten characters of each line
cut -c5- file.txt        # from the fifth character onward
```

Useful for fixed width output such as older report formats, where columns line up by position rather than by any separator.

---

## 5. Where It Falls Short

```bash
ps aux | cut -d' ' -f1      # does not work as expected
```

`cut` treats each delimiter as significant, so runs of spaces create empty fields. Command output aligned with variable spacing defeats it entirely.

```bash
ps aux | awk '{print $1}'       # awk collapses whitespace
ps aux | tr -s ' ' | cut -d' ' -f1
```

`awk` is the right tool for whitespace separated data. Squeezing repeats with `tr -s` first is the workaround if you want to stay with `cut`.

---

## 6. When cut Is the Right Choice

Clean single character delimiters. `/etc/passwd`, a well formed CSV without quoted commas, tab separated exports.

It is faster than `awk` and much easier to read. For anything more complicated, reach for `awk`.

> **CSV is not as simple as it looks**
> 
> A field containing a quoted comma breaks cut and awk both. For real CSV work use a proper parser such as csvkit or a few lines of Python. Splitting on commas is only safe when you know the data has none inside fields.

---

