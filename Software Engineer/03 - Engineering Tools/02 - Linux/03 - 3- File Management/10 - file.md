# file

*Linux › 3: File Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/file

On Windows the extension decides what a file is. Rename something to `.txt` and the system treats it as text.

Linux does not work that way, and `file` is how you find out what something actually is.

---

## 1. It Looks Inside

![file reading the beginning of a file to identify it regardless of the name](../images/file/1785566879311-220446538.png)

```bash
file report.txt
report.txt: PDF document, version 1.7
```

The name says text. The contents say PDF. `file` believes the contents, because the name was only ever a label.

---

## 2. How It Knows

Most formats begin with a few fixed bytes that identify them. These are called magic numbers.

A PDF starts with `%PDF`. A PNG starts with bytes that spell `PNG`. A shell script starts with `#!`. `file` reads the first chunk and compares it against a large database of these signatures.

---

## 3. A Real-Life Analogy

A parcel with the wrong label.

The label says books. You open it and it is glassware. The label was a claim and the contents are the fact. Anyone shipping it should go by what is inside.

---

## 4. Where It Saves You

- A download finished but will not open. `file` often reveals it is an HTML error page rather than the archive you expected.
- A script fails with a strange syntax error. `file` may show it has Windows line endings.
- You inherit a folder of files with no extensions and need to know what they are.
- Something claims to be an image and you want to be sure before opening it.

```bash
file *              # identify everything here
file -i notes.txt   # print the MIME type instead
```

---

## 5. Text Files Get Detail

```bash
file script.sh
script.sh: Bourne-Again shell script, ASCII text executable, with CRLF line terminators
```

That last part is the answer to a very common problem. A script edited on Windows carries carriage returns that Linux does not expect, and it fails with an error that never mentions line endings.

```bash
dos2unix script.sh    # strip the carriage returns
```

---

## 6. Why Extensions Still Exist

Linux does not need extensions but people and programs still use them.

They are a convention that helps humans scan a folder and lets editors pick the right syntax highlighting. They are just not authoritative, and `file` is how you check the claim.

---

