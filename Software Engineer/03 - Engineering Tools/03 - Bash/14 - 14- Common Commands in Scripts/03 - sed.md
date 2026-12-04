# sed

*Bash › 14: Common Commands in Scripts*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/sed

`sed` edits text as it flows past. It is the standard way to change a file from a script without opening an editor.

---

## 1. Substitution

![A line going through a substitution and coming out changed](../images/sed/1785574688671-75158580.png)

```bash
sed 's/old/new/' file.txt        # first match on each line
sed 's/old/new/g' file.txt       # every match
sed 's/old/new/gi' file.txt      # every match, case insensitive
```

`s` is substitute. The `g` at the end means global within the line, which people forget more often than any other flag.

---

## 2. It Prints It Does Not Save

```bash
sed 's/old/new/g' file.txt              # prints the result
sed -i 's/old/new/g' file.txt           # edits in place, GNU
sed -i '' 's/old/new/g' file.txt        # macOS needs the empty argument
```

Without `-i`, the original file is untouched. Always run it once without `-i` to look at the result first.

> **Take a backup**
> 
> sed -i.bak 's/old/new/g' file.txt writes file.txt.bak before changing anything. An in-place edit has no undo.

---

## 3. A Real-Life Analogy

A proofreader working through a manuscript one line at a time.

They never look back and never look ahead. Each line is corrected and passed on, which is why sed handles a huge file in constant memory.

---

## 4. Choose a Different Delimiter

```bash
sed 's/\/usr\/local/\/opt/g' file.txt        # unreadable
sed 's|/usr/local|/opt|g' file.txt            # much better
sed 's#/usr/local#/opt#g' file.txt
```

The character after `s` is the delimiter and it can be anything. Using a different one when the pattern contains slashes saves a lot of escaping.

---

## 5. Deleting and Selecting Lines

```bash
sed '3d' file.txt              # delete line 3
sed '/^#/d' file.txt           # delete comment lines
sed '/^$/d' file.txt           # delete blank lines
sed -n '10,20p' file.txt       # print lines 10 to 20 only
```

`-n` suppresses the automatic printing, so only lines you explicitly print with `p` come out.

---

## 6. Applying to Some Lines Only

```bash
sed '1,10 s/old/new/g' file.txt        # only in the first ten lines
sed '/ERROR/ s/foo/bar/' file.txt      # only on lines containing ERROR
sed '$ s/old/new/' file.txt            # only the last line
```

---

## 7. Groups and Backreferences

```bash
sed -E 's/([0-9]{4})-([0-9]{2})-([0-9]{2})/\3\/\2\/\1/' dates.txt
sed -E 's/^(\w+) (\w+)$/\2 \1/' names.txt
```

`-E` turns on extended regular expressions so groups do not need escaping. The parts are referred to as `\1`, `\2` and so on in the replacement.

---

