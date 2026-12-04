# Append Redirection

*Bash › 11: Input/Output Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/append-redirection

`>>` adds to the end of a file instead of replacing it. One extra character and a completely different outcome.

---

## 1. The Difference

![One arrow replacing a file and two keeping what was there](../images/append-redirection/1785574688669-24998699.png)

```bash
echo "first" > log.txt        # log.txt: first
echo "second" > log.txt       # log.txt: second

echo "first" > log.txt        # log.txt: first
echo "second" >> log.txt      # log.txt: first, second
```

The first pair loses the earlier line. The second keeps both.

---

## 2. Where It Matters

```bash
#!/bin/bash
LOG=/var/log/backup.log
echo "$(date) starting" >> "$LOG"
tar czf backup.tar.gz /data 2>> "$LOG"
echo "$(date) finished" >> "$LOG"
```

A script that logs with `>` keeps only the last line it wrote. Every run erases the evidence from the previous one, which is discovered at exactly the wrong moment.

---

## 3. A Real-Life Analogy

Two ways to use a notebook.

One person tears out the page each time. The other turns to the next blank line. Both are writing in a notebook and only one has a history.

---

## 4. Appending Errors

```bash
command >> out.log 2>> err.log      # separate files
command >> all.log 2>&1             # both into one
command &>> all.log                  # Bash shorthand
```

Mixing `>` and `>>` in one command is legal and usually a mistake, since one file gets wiped and the other does not.

---

## 5. It Creates If Missing

```bash
echo "line" >> /var/log/new.log
```

Both forms create the file when it does not exist. `>>` on a missing file behaves exactly like `>`, which is convenient for a log that starts empty.

---

## 6. Concurrent Appends

```bash
echo "$(date) worker $$ done" >> shared.log
```

Short appends from several processes are generally safe, because the write is atomic below the pipe buffer size. Long lines can interleave.

For anything where that matters, use `flock` or have each process write its own file.

---

## 7. Logs Grow Forever

```bash
sudo nano /etc/logrotate.d/myapp
```

A log opened with `>>` never stops growing. Any log a script writes should get a rotation rule, or it eventually fills the disk and takes everything else with it.

---

