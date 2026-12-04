# paste

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/paste

`cat` joins files end to end. `paste` joins them side by side.

---

## 1. Columns From Separate Files

![paste combining two files into side by side columns](../images/paste/1785569134516-368186463.png)

```bash
paste names.txt scores.txt
Asha    92
Ravi    87
Priya   95
```

Line one of the first file is joined to line one of the second, separated by a tab.

---

## 2. Choosing the Separator

```bash
paste -d, names.txt scores.txt      # comma separated
paste -d: a.txt b.txt c.txt        # colon
paste -d',;' a.txt b.txt c.txt     # different separator per join
```

`-d` takes a list of characters that are used in turn, which is how you build something like a CSV from several sources.

---

## 3. A Real-Life Analogy

Laying two lists next to each other on a desk.

Neither list changed. You put them side by side so that row one of each lines up, and now you can read across.

---

## 4. Turning Lines Into One Row

```bash
paste -s names.txt              # all lines joined with tabs
paste -s -d, names.txt          # comma separated on one line
ls | paste -s -d,               # a comma separated file list
```

`-s` serialises a file, meaning it puts all its lines on one line. That is a quick way to build a comma separated argument for another command.

---

## 5. Grouping Lines

```bash
paste - - - < data.txt
```

Each dash means read one line from standard input. Three dashes takes three consecutive lines and puts them on one row.

That is useful for files where a record spans several lines, such as name on one line, email on the next and phone on the third.

---

## 6. Mismatched Lengths

If one file is shorter, `paste` leaves the missing fields empty rather than stopping.

```bash
wc -l names.txt scores.txt    # check first
```

Silent empty fields are worse than an error, because the output looks fine. Compare the line counts before pasting anything you care about.

---

