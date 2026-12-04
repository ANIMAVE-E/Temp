# touch

*Linux › 3: File Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/touch

`touch` is the quickest way to make a file that does not exist yet. It is also the command that quietly does something else nobody expects.

---

## 1. Two Jobs in One Command

![touch creating a file or updating its timestamp depending on whether it exists](../images/touch/1785566878608-910147622.png)

```bash
touch notes.txt    # creates it empty, or updates its time if it is there
```

If the file is missing you get a new empty file. If it already exists nothing about the contents changes. Only the timestamp moves to now.

That second behaviour is the original purpose. Creating files was the side effect that everyone ended up using.

---

## 2. Making Several at Once

```bash
touch a.txt b.txt c.txt
touch file{1..5}.txt      # the shell expands this to file1 through file5
```

The braces are a shell feature and not part of `touch`. The same trick works with almost any command.

---

## 3. A Real-Life Analogy

Signing a visitor book.

If your name is not on the page you add it. If it is already there you write today's date next to it. Either way the book now says you were here recently.

---

## 4. Why Timestamps Matter

Build tools decide what to rebuild by comparing times. `make` rebuilds a program only if the source is newer than the output.

That is why `touch` shows up in build instructions. Touching a source file forces a rebuild without changing a single character in it.

```bash
touch main.c && make    # force a rebuild
```

---

## 5. Setting a Specific Time

```bash
touch -t 202401011200 report.txt    # set it to 1 Jan 2024 at 12:00
touch -r other.txt report.txt      # copy the time from another file
```

These are rare but useful when testing anything that behaves differently for old and new files.

---

## 6. Creating Without Creating

Sometimes you only want to update a file that exists and never accidentally make a new one.

```bash
touch -c missing.txt    # does nothing if the file is not there
```

This matters in scripts. Without `-c` a typo in the filename silently creates an empty file that nothing will ever read.

---

