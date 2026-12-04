# tail

*Linux › 4: Viewing File Contents*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/tail

`tail` shows the end of a file. On a server it is probably the command you will run most, because logs grow downward and the newest problem is always at the bottom.

---

## 1. The Last Ten Lines

```bash
tail app.log
tail -n 50 app.log     # last fifty
tail -50 app.log       # same thing
```

When something breaks, the error is at the end of the log. `tail` takes you straight there without reading anything before it.

---

## 2. Following a Live File

![tail -f staying open and printing new lines as they arrive](../images/tail/1785567066474-313524953.png)

```bash
tail -f /var/log/syslog
```

This is the flag that matters. `-f` keeps the file open and prints new lines as they are written.

The workflow it enables is simple and very effective. Start following the log, trigger the thing that fails in another window, and watch the reason appear as it happens.

> **Use -F on rotating logs**
> 
> tail -f follows the open file. When logrotate renames it you end up watching a file nothing writes to anymore. tail -F follows the name instead and reopens the new file automatically.

---

## 3. A Real-Life Analogy

Standing at the end of a printer as it works.

You are not interested in the pages already stacked. You want the sheet coming out now, because that is the one telling you whether the job is going wrong.

---

## 4. Starting From a Line

```bash
tail -n +100 file.txt    # everything from line 100 onward
tail -n +2 data.csv      # skip the header row
```

The plus sign changes the meaning from last N to from line N. Skipping a CSV header is the everyday use.

---

## 5. Watching Several Files

```bash
tail -f app.log error.log
```

It prints a header whenever the output switches file, so you can follow a service and its error log together and see how the two line up in time.

---

## 6. Filtering While Following

```bash
tail -f app.log | grep -i error
tail -f app.log | grep --line-buffered ERROR
```

A busy log scrolls too fast to read. Piping into `grep` shows only what you care about.

Add `--line-buffered` if output seems to stall. Without it `grep` holds lines in a buffer and you see nothing until the buffer fills, which looks exactly like a hung command.

---

