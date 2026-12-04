# cut

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/cut

`cut` pulls out columns. It does one narrow job and it does it faster and more clearly than awk when that job is all you need.

---

## 1. By Delimiter

![A delimited line reduced to one field](../images/cut/1785574688671-162931897.png)

```bash
cut -d: -f1 /etc/passwd            # usernames
cut -d, -f2,4 data.csv             # fields 2 and 4
cut -d, -f2- data.csv              # from field 2 to the end
```

`-d` sets the delimiter and `-f` selects the fields. The default delimiter is a tab, which surprises people using it on space separated output.

---

## 2. By Character

```bash
cut -c1-5 file.txt          # the first five characters
cut -c10- file.txt          # from character 10 onwards
cut -c1,5,9 file.txt        # three specific characters
```

Useful for fixed width output where fields always start in the same column.

---

## 3. A Real-Life Analogy

Cutting one column out of a printed table with scissors.

Every row loses the same section. Nothing is reordered and nothing is calculated.

---

## 4. Single Characters Only

```bash
cut -d' ' -f2 file.txt            # one space exactly
ps aux | cut -d' ' -f2            # often gives nothing useful
```

`cut` treats each delimiter as one field boundary, so two spaces make an empty field. Command output aligned with variable spacing needs `awk` instead.

```bash
ps aux | awk '{print $2}'         # handles any amount of whitespace
```

---

## 5. Squeeze the Spaces First

```bash
ps aux | tr -s ' ' | cut -d' ' -f2
```

`tr -s` collapses runs of spaces into one, which makes `cut` usable. Reaching for `awk` is usually simpler than this pipeline.

---

## 6. Fields Come Out in Order

```bash
cut -d, -f3,1 data.csv        # still prints field 1 then field 3
```

`cut` cannot reorder columns. If you need them swapped, that is an `awk` job.

---

## 7. Everything Except One Field

```bash
cut -d, -f2 --complement data.csv        # GNU only
awk -F, '{$2=""; print}' data.csv         # portable enough
```

`--complement` keeps the fields you did not select. It does not exist on macOS, which is worth knowing before a script travels.

---

