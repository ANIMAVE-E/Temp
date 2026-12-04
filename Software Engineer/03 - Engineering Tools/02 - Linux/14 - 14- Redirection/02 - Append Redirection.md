# Append Redirection

*Linux › 14: Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/append-redirection

`>` replaces a file. `>>` adds to the end of it. One extra character and a completely different outcome.

---

## 1. The Difference

![One arrow replacing a file and two adding to it](../images/append-redirection/1785569350969-716801416.png)

```bash
echo "first" > log.txt      # log.txt now contains: first
echo "second" > log.txt     # log.txt now contains: second

echo "first" > log.txt      # log.txt: first
echo "second" >> log.txt    # log.txt: first, second
```

The first pair loses the earlier line. The second keeps both.

---

## 2. A Real-Life Analogy

Two ways to use a notebook.

One person tears out the page and writes fresh each time. The other turns to the next blank line and carries on. Both are writing in a notebook and only one of them has a history.

---

## 3. Where It Matters

```bash
#!/bin/bash
LOG=/var/log/backup.log
echo "$(date) starting backup" >> "$LOG"
tar czf backup.tar.gz /data 2>> "$LOG"
echo "$(date) finished" >> "$LOG"
```

A script that logs with `>` keeps only the last line it wrote. Every run erases the previous run's evidence, which is discovered at exactly the wrong moment.

Anything that accumulates over time wants `>>`.

---

## 4. Appending Errors Too

```bash
command >> out.log 2>> err.log     # separate files
command >> all.log 2>&1            # both into one file
```

`2>>` appends the error stream. Mixing `>` and `>>` in one command is legal and usually a mistake, since one file gets wiped and the other does not.

---

## 5. Creating If Missing

Both forms create the file when it does not exist. `>>` on a missing file behaves exactly like `>`, which is convenient for a log that starts empty.

```bash
echo "line" >> /var/log/new.log    # creates it if needed
```

Both also need write permission on the directory, which is why a script logging to `/var/log` usually needs its own file created and owned in advance.

---

## 6. Appending From a Command

```bash
cat header.txt >> report.txt
sort names.txt >> combined.txt
printf "%s\n" "$(date)" >> timestamps.txt
```

Any command's output can be appended, not just `echo`. This is how a script builds a report in pieces.

---

## 7. Appending Does Not Prevent Growth

A log opened with `>>` grows forever. That is the point and it is also a risk.

```bash
sudo nano /etc/logrotate.d/myapp
```

Any log a script writes should get a rotation rule, the same as system logs. Without one it eventually fills the disk, which is a failure that takes down everything else on the machine.

---

