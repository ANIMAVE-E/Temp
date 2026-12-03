# stdin, stdout, stderr

*Linux › I/O Redirection & Piping*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-stdin-stdout-stderr

Ravi was a DevOps engineer at a payments company in Pune. Every release went out through a Jenkins job that asked a small script, `list-hosts.sh`, for the list of 140 app servers. The script printed JSON, `jq` pulled out the IP addresses, and a loop deployed the new build to each one. It had worked for a year without anyone looking at it.

One Friday a teammate added a friendly line to the script: `echo "WARN: 2 hosts in maintenance"`. That evening the release carrying a fix for a UPI timeout bug went out. Jenkins showed green. But `jq` had choked on the word WARN at the top of the JSON, the host list came back empty, and the loop deployed to zero servers. For three hours the old buggy build kept running while support logged 2,300 complaints about failed payments. The fix was one character long, and it came down to knowing that a Linux program has two separate ways to talk: one for data and one for messages.

![Map of this topic. At the top is stdin, stdout, stderr. Below it are six parts in two rows. First row: three streams, input, output and errors. File descriptors, the numbers 0, 1 and 2. Watching them split, one command and two places. Second row: writing to stderr, keep data and noise apart. Buffering and servers, cron, systemd and Docker. And interview questions, what they really ask.](../images/linux-stdin-stdout-stderr/1796021866349-974210982.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What stdin, stdout and stderr Are

> 💡 **In one line**
> 
> Every Linux process starts with three open streams: stdin to read input, stdout to write normal results and stderr to write errors and warnings, so data and diagnostics can travel to different places.

When the shell starts a program, it hands over three channels that are already open. By default all three are connected to your terminal: you type into stdin, and both stdout and stderr print on the same screen.

- **stdin (standard input):** where a program reads data when you do not give it a file name. Your keyboard by default.
- **stdout (standard output):** where a program writes its real results: a file list, JSON, a report.
- **stderr (standard error):** where a program writes problems, warnings and progress messages.

The split exists for one reason. If output is data that another program or file will consume, the messages meant for humans must not get mixed into it. That is exactly the rule Ravi's teammate broke.

---

## 2. File Descriptors 0, 1 and 2

Inside the kernel, an open file, terminal or pipe is tracked with a small number called a **file descriptor**. The three standard streams always get the first three numbers.

| Stream | File descriptor | Default target | Typical content |
|---|---|---|---|
| stdin | 0 | Keyboard (the terminal) | Input data, typed text |
| stdout | 1 | Terminal screen | Results, JSON, CSV, file lists |
| stderr | 2 | Terminal screen | Errors, warnings, progress |
| Anything opened later | 3 and up | Whatever the program opened | Log files, sockets, database files |

You can see these numbers for your own shell. `$$` holds the shell's process ID, and `/proc/PID/fd` lists its open descriptors. The output below is from an SSH session on an Ubuntu 24.04 server; your dates will differ.

```bash
ls -l /proc/$$/fd
```

*Each entry is a symbolic link from a descriptor number to what it points at.*

```plaintext
total 0
lrwx------ 1 ravi ravi 64 Nov 30 10:02 0 -> /dev/pts/0
lrwx------ 1 ravi ravi 64 Nov 30 10:02 1 -> /dev/pts/0
lrwx------ 1 ravi ravi 64 Nov 30 10:02 2 -> /dev/pts/0
lrwx------ 1 ravi ravi 64 Nov 30 10:02 255 -> /dev/pts/0
```

All three point to `/dev/pts/0`, the pseudo terminal of this SSH login. Descriptor 255 is one bash keeps for itself. Linux also gives the streams friendly names under `/dev`, which are links back into `/proc/self/fd`.

```bash
ls -l /dev/stdin /dev/stdout /dev/stderr
```

```plaintext
lrwxrwxrwx 1 root root 15 Nov 28 06:14 /dev/stderr -> /proc/self/fd/2
lrwxrwxrwx 1 root root 15 Nov 28 06:14 /dev/stdin -> /proc/self/fd/0
lrwxrwxrwx 1 root root 15 Nov 28 06:14 /dev/stdout -> /proc/self/fd/1
```

![How a process is wired by default, from top to bottom: input comes from a keyboard, file or pipe into fd 0, stdin, where the program reads. The running process, for example ls, jq or your script, is in black. It writes to two yellow boxes: fd 1, stdout, for normal results, and fd 2, stderr, for errors and warnings. Both arrows end at your terminal, where the two streams look mixed.](../images/linux-stdin-stdout-stderr/1796021867407-709089575.png)

*Two separate outputs that only look like one because the terminal shows both.*

---

## 3. Watching the Streams Split

The easiest way to believe in two output streams is to make them go to different places. Ask `ls` about one file that exists and one that does not.

```bash
ls /etc/hostname /etc/nothing-here
echo "exit code: $?"
```

```plaintext
ls: cannot access '/etc/nothing-here': No such file or directory
/etc/hostname
exit code: 2
```

On screen it looks like one block of text. Now send only stdout to a file. A bare `>` means `1>`, so only descriptor 1 moves.

```bash
ls /etc/hostname /etc/nothing-here > found.txt
cat found.txt
```

*The error still appears on the terminal because stderr was not redirected.*

```plaintext
ls: cannot access '/etc/nothing-here': No such file or directory
/etc/hostname
```

The first line came straight to the screen through stderr. The second line was printed by `cat` from the file. Flip it around with `2>` and only the error moves.

```bash
ls /etc/hostname /etc/nothing-here 2> errors.txt
cat errors.txt
```

```plaintext
/etc/hostname
ls: cannot access '/etc/nothing-here': No such file or directory
```

#### Reading from stdin

Many tools read stdin when you give them no file name. Run `sort` on its own, type three words and press **Ctrl+D**, which tells the program the input has ended.

```bash
sort
```

```plaintext
banana
apple
cherry
apple
banana
cherry
```

*The first three lines are what you typed. The last three are the sorted output after Ctrl+D.*

`sort` never knows where its input came from, because it only reads descriptor 0. A single dash, as in `diff - old.txt`, is the common convention for "read this argument from stdin".

---

## 4. Sending Messages to the Right Stream

Your own scripts must follow the same rule. In bash, `>&2` after a command sends its output to stderr.

```bash
#!/usr/bin/env bash
set -u

log()  { printf '%s INFO  %s\n' "$(date '+%F %T')" "$*"; }
fail() { printf '%s ERROR %s\n' "$(date '+%F %T')" "$*" >&2; }

if [ ! -r /etc/app/config.yaml ]; then
  fail "cannot read /etc/app/config.yaml"
  exit 1
fi
log "config found, starting checks"
```

*check.sh: info lines go to stdout, error lines go to stderr.*

Run it on a server without the config file, first normally and then with stderr thrown away into `/dev/null`.

```bash
./check.sh
./check.sh 2>/dev/null; echo "exit code: $?"
```

```plaintext
2026-11-30 10:14:07 ERROR cannot read /etc/app/config.yaml
exit code: 1
```

The second run prints nothing except the exit code, which proves the error line really travelled on descriptor 2. Python works the same way: `print()` writes to `sys.stdout`, and you pass `file=sys.stderr` for messages.

```python
import sys

orders = [("A1001", 499), ("A1002", 1299)]
print("order_id,amount")
for order_id, amount in orders:
    print(f"{order_id},{amount}")
print("warning: 3 rows had no pincode", file=sys.stderr)
```

*export.py: run `python3 export.py > orders.csv` and the CSV stays clean while the warning shows on screen.*

---

## 5. Terminals, Pipes and Buffering

A program can check whether a stream is connected to a terminal. In bash, `[ -t 1 ]` is true when stdout is a terminal.

```bash
if [ -t 1 ]; then echo "stdout is a terminal"; else echo "stdout is not a terminal"; fi
if [ -t 1 ]; then echo "stdout is a terminal"; else echo "stdout is not a terminal"; fi > where.txt; cat where.txt
```

```plaintext
stdout is a terminal
stdout is not a terminal
```

Real tools use this check all the time. `ls` prints columns on a terminal but one name per line into a file or pipe. `grep --color=auto` adds colours only on a terminal, so colour codes never end up inside your log files.

The same check controls **buffering**. When stdout is a terminal, most programs flush it line by line. When stdout is a file or pipe, they collect output in a block of a few kilobytes and write it in one go. stderr is kept unbuffered or line buffered so errors show up straight away.

This causes one of the most common container puzzles. A Python worker prints progress lines, but `docker logs` shows nothing for minutes, because inside the container stdout is not a terminal and Python is holding the lines in its buffer. Setting `PYTHONUNBUFFERED=1` or running `python -u` fixes it.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
RUN useradd --create-home --uid 10001 app
COPY worker.py .
ENV PYTHONUNBUFFERED=1
USER 10001
CMD ["python", "worker.py"]
```

*With PYTHONUNBUFFERED set, every print reaches docker logs immediately.*

---

## 6. Where the Streams End Up on Servers

On a server there is usually no terminal. Whatever runs your program decides where descriptors 1 and 2 point.

| Runs under | Where stdout goes | Where stderr goes | How you read it |
|---|---|---|---|
| Your SSH session | Your terminal | Your terminal | On screen |
| cron | Mailed to MAILTO if a mail agent exists, else discarded | Same as stdout | Redirect both to a log file in the crontab line |
| systemd service | The journal (StandardOutput=journal by default) | The journal (StandardError inherits) | journalctl -u name |
| Docker container | The logging driver, json-file by default | Same driver, kept as a separate stream | docker logs name |
| Kubernetes pod | Log file on the node, each line tagged stdout | Same file, each line tagged stderr | kubectl logs pod |
| Jenkins or GitHub Actions step | The job console log | The job console log | The CI web page |

On Ubuntu without a mail agent, cron writes `(CRON) info (No MTA installed, discarding output)` to the system log, and every error message from your job is gone for good. That is why cron lines should always redirect both streams somewhere.

Docker keeps the two streams apart for containers without a TTY, so `docker logs api 2>/dev/null` shows only what the app wrote to stdout.

> 💡 **Why containers log to stdout**
> 
> The Twelve Factor App guidelines say an app should not manage log files at all. It writes its events to stdout and lets the platform collect them. Docker, Kubernetes and systemd are all built around that idea, so an app that writes to stdout and stderr gets log collection for free.

---

## 7. Ravi's Release, Fixed Properly

![The fixed flow from top to bottom: list-hosts.sh, in black, builds the host list. Its fd 1 arrow goes to a yellow box, JSON on stdout with 138 active hosts, which flows into jq, which parses clean JSON. Its fd 2 arrow goes to a white box, WARN on stderr about 2 hosts in maintenance, which flows to the Jenkins console log where people still see it. jq feeds the deploy loop, in black, where 138 servers are updated.](../images/linux-stdin-stdout-stderr/1796021868024-223981316.png)

*Data on descriptor 1 and messages on descriptor 2 never meet.*

On the Monday after the incident, Ravi reproduced the failure on a laptop in two minutes.

```bash
./list-hosts.sh | jq -r '.hosts[]'
echo "exit code: $?"
```

```plaintext
jq: parse error: Invalid numeric literal at line 1, column 5
exit code: 5
```

*With jq 1.7.1, as shipped on Ubuntu 24.04. The WARN line sat at the start of the JSON.*

Then Ravi fixed it in the right order.

1. **Move the message:** change the warning to `echo "WARN: 2 hosts in maintenance" >&2` so it leaves on stderr.
2. **Prove the data is clean:** run `./list-hosts.sh 2>/dev/null | jq .` and confirm valid JSON comes out.
3. **Check the warning still shows:** Jenkins captures stderr in the console log, so humans keep seeing it.
4. **Fail loudly:** make the Jenkins step stop when the host list is empty instead of looping over nothing.
5. **Write the rule down:** add a line to the team's script guide: data to stdout, everything else to stderr.

```bash
#!/usr/bin/env bash
set -euo pipefail

hosts=$(./list-hosts.sh | jq -r '.hosts[]')
if [ -z "$hosts" ]; then
  echo "ERROR: host list is empty, stopping the deploy" >&2
  exit 1
fi
count=$(printf '%s\n' "$hosts" | wc -l)
echo "deploying to $count hosts"
for h in $hosts; do
  ./deploy-one.sh "$h"
done
```

*deploy.sh, the new Jenkins step. Errors go to stderr and an empty list stops the job.*

```plaintext
WARN: 2 hosts in maintenance
deploying to 138 hosts
```

*The Jenkins console after the fix. The warning arrives on stderr, the count on stdout.*

The next release reached all 138 active servers in eleven minutes, and the warning was still right there in the log for anyone who needed it.

---

## 8. Common Myths

**✅ Pros**

- Reality: stdout and stderr are two different descriptors that only share a screen by default.
- Reality: stderr is for every message meant for humans, including warnings and progress bars.
- Reality: the exit code, not stderr, tells you whether a command failed.
- Reality: on servers the platform reads both streams, so stdout and stderr are your main logging tools.

**❌ Cons**

- Myth: output and errors are one stream because they appear together.
- Myth: stderr is only for fatal errors.
- Myth: if a command writes to stderr, it must have failed.
- Myth: stdout is only useful when someone is watching a terminal.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Printing warnings with plain echo | Messages get mixed into data that another tool parses | Use echo ... >&2 for anything that is not data |
| Treating any stderr output as failure | Tools like curl and git write progress to stderr and look broken | Check the exit code with $? |
| No redirection in crontab lines | Errors are mailed nowhere and discarded | Send both streams to a log file |
| Python app in Docker without unbuffered output | docker logs stays empty for minutes | Set PYTHONUNBUFFERED=1 or use python -u |
| Writing app logs to a file inside the container | Logs vanish with the container and kubectl logs is empty | Write to stdout and stderr and let the platform collect |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are stdin, stdout and stderr? | Three standard streams, file descriptors 0, 1 and 2, all on the terminal by default |
| Why have a separate stderr? | Keeps data clean for files and pipes while messages still reach humans |
| How do you write to stderr in bash? | echo message >&2, and printf for formatted lines |
| Why is docker logs empty for a Python app? | stdout is not a terminal, so output is block buffered; use PYTHONUNBUFFERED=1 |
| Where do cron job errors go? | Mailed to MAILTO, or discarded without a mail agent, so redirect them to a file |

#### A weak answer and a strong one

> stdin is input, stdout is output and stderr is for errors.

> Every process gets three open descriptors: 0 is stdin, 1 is stdout and 2 is stderr, and all three point at the terminal by default. stdout carries the data, stderr carries messages, so I can pipe or save the data without warnings breaking it. In my scripts I send messages with >&2. We once had a deploy go to zero servers because a warning landed inside JSON on stdout, and moving it to stderr fixed it.

The second answer names the numbers, explains the split and ends with a real fix.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance on AWS. It takes about 15 minutes.

- **Look at the descriptors:** run `ls -l /proc/$$/fd` and find 0, 1 and 2.
- **Split the streams:** run `ls /etc/hostname /nope > out.txt`, then `ls /etc/hostname /nope 2> err.txt`, and check both files with `cat`.
- **Fix a script:** write check.sh from section 4, run it with `2>/dev/null` and confirm the error disappears from the screen.
- **Spot the terminal:** run `ls /etc`, then `ls /etc > list.txt` and compare the layout of the two outputs.

---

## 12. Key Takeaways

- Every process starts with stdin, stdout and stderr on file descriptors 0, 1 and 2.
- stdout carries data; stderr carries errors, warnings and progress for humans.
- In bash, send messages to stderr with >&2 so pipes and files stay clean.
- Programs change behaviour and buffering when stdout is not a terminal.
- cron, systemd, Docker and Kubernetes each capture the two streams in their own way, so know where to look.
- Next up is **Redirection Operators (>, >>, <)**, which shows how to send any stream to a file, append to logs safely and feed files into commands.
