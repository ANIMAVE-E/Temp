# Output Redirection

*Linux › 14: Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/output-redirection

Commands print to your screen by default. Redirection sends that output somewhere else instead, and it is the single most useful idea in shell work.

---

## 1. Three Streams

![The three standard streams every program has](../images/output-redirection/1785569350967-994568024.png)

Every program starts with three connections open.

| Stream | Number | Purpose |
|---|---|---|
| stdin | 0 | Input normally your keyboard |
| stdout | 1 | Normal output normally the screen |
| stderr | 2 | Error messages also the screen |

They are separate on purpose. That separation is what lets you save the results of a command while still seeing its errors.

---

## 2. Sending Output to a File

![The greater than sign emptying a file before writing to it](../images/output-redirection/1785569350969-367557071.png)

```bash
ls > files.txt              # write the listing to a file
date > timestamp.txt
df -h > diskreport.txt
```

Nothing appears on screen. The output went into the file instead.

The file is emptied first. If `files.txt` already had something in it, that content is gone before the new output is written.

---

## 3. A Real-Life Analogy

Redirecting a hosepipe.

The water was going onto the path. Point it at a bucket and the same water goes into the bucket. Nothing about the tap changed.

---

## 4. The Truncation Trap

```bash
sort file.txt > file.txt      # destroys file.txt
```

This is worth understanding properly. The shell opens and empties the output file before `sort` ever runs, so `sort` reads an empty file.

You end up with nothing. Use a temporary file or a tool with an in place option.

```bash
sort file.txt > tmp && mv tmp file.txt
sort -o file.txt file.txt      # sort has its own safe option
```

> **The habit that prevents it**
> 
> Never use the same filename on both sides of a redirect. It looks reasonable and it always destroys the file.

---

## 5. Discarding Output

```bash
./noisy-script.sh > /dev/null          # hide normal output
./script.sh > /dev/null 2>&1           # hide everything
```

`/dev/null` throws away whatever is written to it. This is how cron jobs stay quiet and how you run something for its effect rather than its output.

---

## 6. Redirecting Only Errors

```bash
find / -name config 2> /dev/null      # hide permission errors
make 2> errors.txt                     # keep errors for later
```

The `2` before the arrow names the stream. That first line is the one you will use constantly, because `find` as a normal user produces pages of permission denied.

---

## 7. In Scripts

```bash
#!/bin/bash
exec > /var/log/myscript.log 2>&1
echo "This goes to the log, not the terminal"
```

`exec` with a redirect and no command changes the redirection for the rest of the script. Everything printed after that line goes to the log without repeating the redirect on each command.

---

