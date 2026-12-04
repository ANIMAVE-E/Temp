# sed

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/sed

`sed` edits a stream of text. In practice, ninety percent of what people use it for is one thing, which is replacing text.

---

## 1. Substitution

![sed substituting text and leaving the original file untouched](../images/sed/1785569134110-578933371.png)

```bash
sed 's/old/new/' file.txt        # first match on each line
sed 's/old/new/g' file.txt       # every match
sed 's/old/new/gi' file.txt      # every match, ignoring case
```

Read `s/old/new/g` as substitute old with new globally. The `g` is easy to forget and without it only the first occurrence on each line changes.

---

## 2. It Prints It Does Not Edit

```bash
sed 's/old/new/g' file.txt              # prints the result, file unchanged
sed 's/old/new/g' file.txt > out.txt    # save it elsewhere
sed -i 's/old/new/g' file.txt           # edit the file in place
sed -i.bak 's/old/new/g' file.txt       # in place, keeping a backup
```

`-i` is the one to be careful with. It rewrites the file and there is no undo.

> **Always dry run**
> 
> Run the sed without -i first and read the output. Then add -i. A pattern that matches more than you expected rewrites a config file in a way that is very hard to reverse.

---

## 3. A Real-Life Analogy

A proofreader marking a photocopy.

The original stays in the drawer. You get a corrected copy back. Adding `-i` is telling them to write on the original instead.

---

## 4. Choosing a Different Separator

```bash
sed 's|/usr/local|/opt|g' config.txt
sed 's#/var/www#/srv/web#g' nginx.conf
```

The separator does not have to be a slash. When the text contains slashes, picking a different character avoids escaping every one of them.

---

## 5. Working on Specific Lines

```bash
sed '3d' file.txt                 # delete line 3
sed '2,5d' file.txt               # delete lines 2 to 5
sed '/^#/d' config.conf           # delete comment lines
sed -n '10,20p' file.txt          # print only lines 10 to 20
sed '$d' file.txt                 # delete the last line
```

`-n` suppresses the automatic printing, so `-n '10,20p'` prints only what you asked for. Without `-n` you would get the whole file with lines 10 to 20 twice.

---

## 6. Inserting and Appending

```bash
sed '1i\#!/bin/bash' script.sh         # insert before line 1
sed '$a\# end of file' script.sh       # append after the last line
sed '/^server/a\    timeout 30;' nginx.conf
```

That last form adds a line after every line starting with `server`, which is a common way to inject a setting into a config file from a script.

---

## 7. Several Commands at Once

```bash
sed -e 's/foo/bar/g' -e 's/baz/qux/g' file.txt
sed 's/foo/bar/g; s/baz/qux/g' file.txt
```

Both forms work. For anything longer, put the commands in a file and use `sed -f script.sed`, which stays readable.

---

