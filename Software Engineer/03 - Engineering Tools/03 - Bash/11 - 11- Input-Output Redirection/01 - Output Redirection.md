# Output Redirection

*Bash › 11: Input/Output Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/output-redirection

Redirection sends a command's output somewhere other than your screen. It is the most useful idea in shell work.

---

## 1. To a File

![One arrow replacing a file and two appending](../images/output-redirection/1785574094212-600488661.png)

```bash
ls > files.txt              # replace the file
ls >> files.txt             # append to it
date > /dev/null            # discard it
```

The file is emptied before the command runs. Anything that was in it is gone before a single byte is written.

---

## 2. The Truncation Trap

```bash
sort file.txt > file.txt        # destroys file.txt
```

The shell opens and empties the output file first, so `sort` reads an empty file. You end up with nothing.

```bash
sort file.txt > tmp && mv tmp file.txt
sort -o file.txt file.txt        # sort has a safe option
```

> **Never the same name on both sides**
> 
> Any command with the same file as input and output destroys it. It looks reasonable and it always fails the same way.

---

## 3. A Real-Life Analogy

Pointing a hose at a bucket instead of the path.

The same water comes out. Only the destination changed and the tap knows nothing about it.

---

## 4. In Scripts

```bash
#!/bin/bash
exec > /var/log/myscript.log 2>&1
echo "Everything from here goes to the log"
```

`exec` with a redirect and no command changes the destination for the rest of the script. It saves repeating the redirect on every line.

---

## 5. Discarding

```bash
./noisy.sh > /dev/null              # hide normal output
./script.sh > /dev/null 2>&1        # hide everything
find / -name x 2>/dev/null          # hide errors only
```

That last form is the everyday one. `find` as a normal user produces pages of permission errors that bury the results.

---

## 6. Writing as root

```bash
sudo echo "text" > /etc/config      # Permission denied
echo "text" | sudo tee /etc/config   # works
```

`sudo` applies to `echo`. The redirect is done by your shell, which is not root. `tee` is the thing that needs elevating.

---

## 7. Both Streams to One File

```bash
command > all.log 2>&1        # correct
command 2>&1 > all.log        # errors still on screen
command &> all.log             # Bash shorthand
```

Redirects apply left to right. Point stream 1 at the file first, then merge stream 2 into it. Reversing the order is the most common redirection mistake.

---

