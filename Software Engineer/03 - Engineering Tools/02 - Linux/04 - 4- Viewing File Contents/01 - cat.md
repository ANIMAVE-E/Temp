# cat

*Linux › 4: Viewing File Contents*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/cat

`cat` prints a file to the screen. It is the first command most people learn for looking at a file and it is the wrong one surprisingly often.

---

## 1. It Prints Everything

![cat printing an entire file at once](../images/cat/1785567066471-681270410.png)

```bash
cat notes.txt
cat a.txt b.txt      # both, one after the other
```

There is no paging and no stopping. A twenty line file is perfect. A twenty thousand line log scrolls past and leaves you looking at the last screen.

---

## 2. The Name Is Short for Concatenate

![cat joining two files into one stream](../images/cat/1785567066473-381442164.png)

Printing one file was never the point. The command exists to join files together, and printing to the screen is just what happens when you do not send the result anywhere.

```bash
cat part1.txt part2.txt > whole.txt
```

---

## 3. A Real-Life Analogy

Tipping a folder of paper onto a desk.

For five sheets that is fine and you can see them all. For five hundred you have made a mess and you still cannot read the first page.

---

## 4. When Not to Use It

![Choosing cat for small files and less for large ones](../images/cat/1785567066473-796055676.png)

If you do not know how big a file is, do not `cat` it. Check first or use a pager.

```bash
wc -l bigfile.log    # how many lines before you commit
less bigfile.log     # safe at any size
```

Running `cat` on a binary file is worse. Your terminal fills with control characters and can end up unusable until you run `reset`.

---

## 5. Useful Flags

| Flag | Does |
|---|---|
| -n | Number every line |
| -b | Number only non-empty lines |
| -A | Show tabs and line endings and other invisible characters |
| -s | Collapse repeated blank lines |

```bash
cat -A config.txt    # reveals trailing spaces and CRLF endings
```

`-A` is the one that solves real problems. Invisible whitespace breaks config files and you cannot see it any other way.

---

## 6. Writing With It

```bash
cat > note.txt      # type lines, then press Ctrl-D to finish
cat >> note.txt     # append instead of replacing
```

Handy for a couple of lines when opening an editor feels like too much. Note that `>` replaces the file entirely.

---

## 7. The Habit People Mock

```bash
cat file.txt | grep error     # works, but wasteful
grep error file.txt           # grep can open the file itself
```

Piping `cat` into another command is so common it has a name, the useless use of cat. It is not wrong and it costs almost nothing. It is just an extra process doing a job the next command already does.

---

