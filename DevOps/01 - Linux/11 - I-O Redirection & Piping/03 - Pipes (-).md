# Pipes (|)

*Linux › I/O Redirection & Piping*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-pipes

Suresh was a site reliability engineer at a food delivery startup in Bengaluru. At 8:05 PM on a Saturday, right in the dinner rush, the order API slowed down badly. Response times jumped from 120 ms to 4 seconds and the error rate on the dashboard climbed past 6%. The question was simple: who was hammering the API? The answer was somewhere inside a 6 GB nginx access log on the load balancer box.

Suresh did what felt natural. The log was copied to a laptop, which took 12 minutes, and opened in Excel, which gave up after about a million rows. Forty five minutes in, orders were still failing. Then a senior engineer, Fatima, joined the call, typed one line of five small commands joined by a vertical bar, and had the answer in under a minute: one IP address from a partner's servers had sent 212,480 requests in an hour. That vertical bar is the pipe, and this topic is about it.

![Map of this topic. At the top is Pipes. Below it are six parts in two rows. First row: what a pipe is, stdout into stdin. Inside the kernel, a 64 KiB buffer. Building a pipeline, Suresh's 6 GB log. Second row: live streams and xargs, with tail -f, journalctl and kubectl. Exit codes and stderr, pipefail and the pipe ampersand shortcut. And interview questions, what they really ask.](../images/linux-pipes/1796022169611-244726200.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pipe Is

> 💡 **In one line**
> 
> A pipe, written |, connects the stdout of the command on its left to the stdin of the command on its right, so small tools can be chained into one pipeline without temporary files.

You already know that every process has stdin on descriptor 0 and stdout on descriptor 1, and that redirection can point them at files. A pipe points them at **each other**. In `ps aux | grep nginx`, whatever `ps` prints flows straight into `grep`, which keeps only the matching lines.

This is the Unix philosophy in action: each tool does one job well, reads text and writes text. `grep` does not need a feature for reading process lists, because `ps` already produces one. You get power by combining tools, not by finding one giant tool.

---

## 2. How the Kernel Runs a Pipeline

When bash sees `awk ... | sort`, it asks the kernel for a pipe, which is a small buffer in memory with a write end and a read end. Bash then starts **both commands at the same time**: the left one with stdout on the write end, the right one with stdin on the read end.

![How a pipe works. awk writes to its fd 1. The data goes into the pipe buffer in the kernel, 64 KiB by default, highlighted in yellow. sort reads from its fd 0. A dotted arrow labelled buffer full leads to a grey box: the writer waits until the reader catches up. A dotted arrow from sort labelled reader exits leads to a black box: the writer gets SIGPIPE and stops early.](../images/linux-pipes/1796022170310-287064416.png)

*Both commands run together; the kernel buffer keeps them in step.*

- **Concurrent:** the commands run in parallel. The second one starts working on the first lines while the first is still producing more.
- **Back pressure:** if the buffer fills up, the writer simply waits. Memory use stays small even for a 6 GB file.
- **SIGPIPE:** if the reader exits early, as `head` does after a few lines, the writer gets the SIGPIPE signal and stops instead of doing useless work.

You can see the pipe on a real system. This starts a harmless pipeline in the background and lists the open descriptors of its second command, `cat`. The output is from Ubuntu 24.04; your numbers will differ.

```bash
sleep 300 | cat &
ls -l /proc/$!/fd
```

*$! is the process ID of the last command in the background pipeline.*

```plaintext
[1] 48190
total 0
lr-x------ 1 suresh suresh 64 Nov 30 12:10 0 -> 'pipe:[482113]'
lrwx------ 1 suresh suresh 64 Nov 30 12:10 1 -> /dev/pts/0
lrwx------ 1 suresh suresh 64 Nov 30 12:10 2 -> /dev/pts/0
```

Descriptor 0 now points at an anonymous pipe instead of the terminal, while stdout and stderr still point at the terminal. Run `kill %1` to clean up.

---

## 3. Building a Pipeline Step by Step

Here is the line Fatima typed, built up one stage at a time the way you should build your own. nginx's default combined log format puts the client IP in the first field and the request path in the seventh.

```bash
awk '{print $1}' /var/log/nginx/access.log | head -3
```

*Stage 1: print only the first field of each line, and peek at the result.*

```plaintext
103.21.58.14
49.36.112.7
103.21.58.14
```

`uniq -c` counts repeated lines, but only when the repeats sit next to each other, so a `sort` must come first. A second `sort -rn` orders the counts as numbers, biggest first, and `head -5` keeps the top five.

```bash
awk '{print $1}' /var/log/nginx/access.log | sort | uniq -c | sort -rn | head -5
```

*The full pipeline. It ran in under a minute on the 6 GB file.*

```plaintext
 212480 13.233.84.19
  18342 49.36.112.7
  15077 103.21.58.14
   9921 157.48.22.201
   8810 106.51.73.90
```

![The pipeline from Suresh's incident. access.log, 6 GB and 25 million lines, in black, feeds the first row: awk keeps only the IP, then sort puts the same IPs side by side, then uniq -c counts each IP once, highlighted in yellow. The second row: sort -rn puts the biggest count first, then head -5 shows the top five callers, in black.](../images/linux-pipes/1796022170914-635573724.png)

*Each stage does one small job; together they answer the question.*

One more pipeline showed what that IP was calling. `cut -d'?' -f1` drops the query string so the same endpoint is counted as one.

```bash
awk '$1 == "13.233.84.19" {print $7}' /var/log/nginx/access.log | cut -d'?' -f1 | sort | uniq -c | sort -rn | head -3
```

```plaintext
 211902 /api/v2/menu
    412 /api/v2/restaurants
    166 /api/v2/health
```

---

## 4. The Everyday Pipe Toolkit

A handful of commands appear in almost every pipeline a DevOps engineer writes. Each one reads stdin when no file is given.

| Command | Job in a pipeline | Example |
|---|---|---|
| grep | Keep lines that match a pattern | grep ' 502 ' |
| awk | Pick fields, filter on them, do sums | awk '{print $1, $9}' |
| cut | Cut columns by a delimiter | cut -d: -f1 |
| sort | Order lines; -n numeric, -r reverse, -h sizes like 2G | sort -rn |
| uniq -c | Count adjacent repeated lines | sort \| uniq -c |
| wc -l | Count lines | grep error app.log \| wc -l |
| head and tail | Keep the first or last lines | head -5 |
| tr | Replace or delete characters | tr 'a-z' 'A-Z' |
| jq | Filter and reshape JSON | jq -r '.items[].metadata.name' |
| xargs | Turn input lines into arguments | xargs -r docker rm |

> **Note**
> 
> Build pipelines left to right and check each stage with head before adding the next. Five small, tested steps beat one clever line you cannot debug.

---

## 5. Pipes With Live Streams and xargs

Pipes work just as well on data that never ends. These are commands you will run during real incidents.

```bash
tail -f /var/log/nginx/access.log | grep --line-buffered ' 502 ' | awk '{print $1, $7}'
journalctl -u nginx -f | grep -i error
kubectl get pods -A | grep -v Running
```

*Watch 502 errors live, follow a service's errors, and list pods that are not Running.*

Notice `--line-buffered`. When grep writes into another pipe instead of a terminal, it buffers its output in blocks, so a live view would freeze. This flag makes it pass each line on at once.

#### xargs: when the next command wants arguments

Some commands, like `rm`, `gzip` or `docker rm`, ignore stdin and only take arguments. `xargs` reads lines from the pipe and turns them into arguments.

```bash
find /var/log/app -name '*.log' -mtime +7 -print0 | xargs -0 gzip
docker ps -q --filter status=exited | xargs -r docker rm
```

*-print0 and -0 handle file names with spaces safely. -r skips the command when the input is empty.*

---

## 6. Exit Codes and stderr in Pipelines

By default, a pipeline's exit code is the exit code of the **last** command. A failure earlier in the chain is hidden.

```bash
false | true; echo "exit: $?"
set -o pipefail
false | true; echo "exit: $?"
yes | head -2; echo "statuses: ${PIPESTATUS[*]}"
```

```plaintext
exit: 0
exit: 1
y
y
statuses: 141 0
```

*141 is 128 plus 13, the number of SIGPIPE: yes was stopped when head exited.*

Use `set -o pipefail` in scripts so a failure anywhere fails the pipeline, and `${PIPESTATUS[@]}` in bash when you need each command's status. The exit codes topic covers this in more depth.

#### Pipes carry stdout only

stderr skips the pipe and goes straight to the terminal. That is usually what you want, because errors stay visible and do not pollute the data. When you do want errors in the pipe, for example to grep a noisy build log, use `2>&1 |` or the bash shortcut `|&`.

```bash
make build 2>&1 | grep -i warning
make build |& grep -i warning
```

*Both lines send stdout and stderr of make into grep.*

---

## 7. Suresh's Saturday, Replayed

Two weeks later the same API slowed down again during the Friday lunch rush. This time Suresh stayed on the server.

1. **Confirm the symptom:** `tail -f access.log | grep --line-buffered ' 50[0-9] '` showed a stream of 503 responses.
2. **Find the top callers:** the five stage IP pipeline from section 3, on the last hour of the log only.
3. **See what they call:** filter by the top IP and count paths with `cut`, `sort` and `uniq -c`.
4. **Act:** a rate limit for that client in nginx, applied with `nginx -t` and a reload.
5. **Verify:** rerun the counting pipeline five minutes later and watch that IP's count stop growing.

> 💡 **What changed**
> 
> Suresh did not copy 6 GB anywhere. The data stayed on the server, and pipes moved it through small tools 64 KiB at a time. The fix took 7 minutes instead of 45, and the only new skill was the vertical bar.

---

## 8. Common Myths

**✅ Pros**

- Reality: all commands in a pipeline run at the same time, with a small kernel buffer between them.
- Reality: pipes stream data, so a 6 GB log needs only a few kilobytes of pipe buffer.
- Reality: only stdout goes through a pipe unless you add 2>&1 or |&.
- Reality: without pipefail, a failing command in the middle goes unnoticed.

**❌ Cons**

- Myth: the first command finishes, then its output is handed to the next one.
- Myth: piping a huge file needs as much memory as the file.
- Myth: errors flow through the pipe along with the output.
- Myth: if a pipeline returns 0, every command in it succeeded.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| uniq -c without sort | Repeats that are not adjacent get counted separately | sort \| uniq -c |
| Copying big logs to a laptop | Minutes lost, and tools like Excel cap out near a million rows | Run the pipeline on the server |
| grep in a live pipe without --line-buffered | Output appears in delayed bursts or not at all | Add --line-buffered |
| Setting a variable inside cmd \| while read | The loop runs in a subshell, so the value is lost after it | Use while read ... done < <(cmd) |
| Pipelines in scripts without pipefail | A failed first stage still exits 0 | set -o pipefail at the top |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a pipe do? | Connects stdout of one process to stdin of the next through a kernel buffer |
| Do the commands run one after another? | No, they run together; the writer blocks when the 64 KiB buffer is full |
| Top 10 IPs in an nginx log? | awk '{print $1}' \| sort \| uniq -c \| sort -rn \| head |
| What is the exit code of a pipeline? | The last command's, unless pipefail is set; PIPESTATUS holds all of them |
| How do you pipe stderr too? | 2>&1 \| or \|& in bash |

#### A weak answer and a strong one

> A pipe sends the output of one command to another command.

> A pipe connects stdout of the left process to stdin of the right one through a kernel buffer of 64 KiB by default. Both run at the same time, so I can stream a 6 GB log through awk, sort and uniq -c with almost no memory. Only stdout goes through, the exit code is the last command's unless pipefail is on, and I set pipefail in every script. I used exactly that pipeline to find one client making 212,000 requests during an outage.

The second answer explains the mechanism, mentions the two common traps and proves it with a real incident.

---

## 11. Try This Today

On WSL, a Multipass VM or a free tier Ubuntu instance, about 20 minutes.

- **Count login shells:** `awk -F: '{print $7}' /etc/passwd | sort | uniq -c | sort -rn`.
- **Find your top commands:** `history | awk '{print $2}' | sort | uniq -c | sort -rn | head`.
- **Watch SIGPIPE:** run `yes | head -3`, then `echo ${PIPESTATUS[@]}` and explain the 141.
- **Break and fix:** run `ls /nope | wc -l`, notice the error still prints, then try `ls /nope |& wc -l`.

---

## 12. Key Takeaways

- A pipe connects stdout of one command to stdin of the next through a small kernel buffer.
- All commands in a pipeline run at the same time, so pipes stream huge files with little memory.
- sort | uniq -c | sort -rn | head is the classic pattern for finding the top anything.
- Only stdout travels through a pipe; use 2>&1 | or |& to include stderr.
- A pipeline returns the last command's exit code, so use set -o pipefail in scripts.
- Next up is **tee**, which lets data flow on through a pipe while also saving a copy to a file, and solves the sudo redirect problem.
