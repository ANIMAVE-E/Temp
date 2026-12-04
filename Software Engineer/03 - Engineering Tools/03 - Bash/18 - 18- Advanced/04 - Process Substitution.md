# Process Substitution

*Bash › 18: Advanced*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/process-substitution

Process substitution makes a command's output look like a file. It solves problems that pipes cannot, because a pipe only feeds one place.

---

## 1. A Command That Looks Like a File

![A command's output presented to another command as a file](../images/process-substitution/1785574694002-420170418.png)

```bash
diff <(ls dir1) <(ls dir2)
comm -12 <(sort a.txt) <(sort b.txt)
```

`diff` needs two filenames. You cannot pipe two things into it, and writing temporary files for something this small is noise.

---

## 2. What Bash Actually Does

```bash
echo <(ls)        # /dev/fd/63
```

Bash runs the command in the background and hands over a path to a file descriptor. The receiving command opens it like any other file and never knows the difference.

---

## 3. A Real-Life Analogy

Someone printing a page on demand and handing it over.

The recipient asked for a document and received one. That it was produced a second ago rather than pulled from a drawer changes nothing for them.

---

## 4. Keeping a Loop Out of a Subshell

```bash
count=0
find . -name '*.log' | while read -r f; do (( count++ )); done
echo $count        # 0

while read -r f; do (( count++ )); done < <(find . -name '*.log')
echo $count        # correct
```

This is the most useful everyday case. The space between `<` and `<(` is required, since `<<` would be a here document.

---

## 5. Writing Direction

```bash
command | tee >(gzip > out.gz) >(wc -l > count.txt) > raw.txt

make 2> >(grep -v warning > errors.log)
```

`>( )` sends output into a command instead of reading from one. It lets you send the same stream to several processors at once.

---

## 6. Against a Temporary File

```bash
ls dir1 > /tmp/a
ls dir2 > /tmp/b
diff /tmp/a /tmp/b
rm /tmp/a /tmp/b

diff <(ls dir1) <(ls dir2)
```

Four lines and cleanup against one line and none. There is also no temporary file to leave behind when the script is interrupted.

---

## 7. The Limitations

```bash
#!/bin/sh
diff <(ls a) <(ls b)        # not POSIX, fails under sh

sort <(cat file)             # cannot seek, some tools object
```

Process substitution is a Bash and Zsh feature, not POSIX. The file descriptor is also a pipe, so a command that needs to seek backwards through its input will refuse it.

---

