# tail

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-tail

Samar was an SRE at a food delivery startup in Gurugram. On a Friday night around 11:50 PM, the team shipped a fix to the order service, and Samar stayed on a call watching the logs with `tail -f /var/log/orders/app.log`. The first ten minutes looked healthy. Then, just after midnight, the screen went quiet. No errors, no warnings, nothing. Samar read the silence as good news and told the team the deploy looked clean.

It was not clean. At 12:00 AM, logrotate had renamed `app.log` to `app.log.1` and created a fresh `app.log`. The service was writing errors into the new file, about 140 failed orders a minute, while Samar's terminal kept staring at the old one. A support lead noticed the complaints 25 minutes later. By then about 3,400 orders worth roughly ₹13 lakh had failed. The fix for the watching part was one capital letter, and this lesson explains why.

![Map of this topic. A black header node named tail points to a dashed box with six parts in two rows of three. Top row: the last lines with -n, -c and +N, in yellow, following live with -f and -F, in white, and log rotation and why -f goes silent, in white. Bottom row: live filters with grep --line-buffered, in yellow, scripts that wait using timeout and --pid, in white, and Samar's fix and interviews, in grey.](../images/scripting-tail/1796026181504-119164806.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What tail Does

> 💡 **In one line**
> 
> `tail` prints the end of a file or stream, the last 10 lines by default, and with `-f` or `-F` it keeps the file open and prints new lines the moment they are written.

It is the mirror of `head`, and like head it comes from GNU coreutils on Ubuntu, Debian, RHEL, Rocky Linux and Amazon Linux. Alpine containers use the BusyBox version and macOS uses a BSD version. The basic options behave the same everywhere; the follow options have small differences, covered below.

For a regular file, GNU tail does not read from the top. It jumps near the end of the file and reads backwards until it has found enough lines. That is why `tail` on a 30 GB log returns instantly. When the input is a pipe, it cannot jump, so it has to read everything and keep the last lines in memory.

```bash
tail -n 3 /var/log/syslog
```

*The last three lines of the system log.*

On an Ubuntu 24.04 server the output looks like this; your lines will differ:

```plaintext
2026-11-29T23:58:02.114205+05:30 orders-prod-2 systemd[1]: Started sysstat-collect.service - system activity accounting tool.
2026-11-29T23:58:41.902117+05:30 orders-prod-2 kernel: [UFW BLOCK] IN=ens5 OUT= SRC=185.220.101.4 DST=10.0.2.14 PROTO=TCP DPT=22
2026-11-30T00:00:01.007233+05:30 orders-prod-2 systemd[1]: Starting logrotate.service - Rotate log files...
```

---

## 2. Counting From the End, and From the Start

The options look like head's, with one extra twist: a plus sign.

| Command | What it prints | Typical use |
|---|---|---|
| tail file | Last 10 lines | Quick look at a log |
| tail -n 200 file | Last 200 lines | Context before an error |
| tail -n +2 file | Everything from line 2 onward | Skip a CSV header |
| tail -c 1 file | The last byte | Check that a file ends with a newline |
| tail -c +1025 file | Everything from byte 1025 onward | Skip a fixed size binary header |
| tail -n 0 -F file | Nothing old, only new lines | Watch from now on |
| head -n 50 file \| tail -n 10 | Lines 41 to 50 | Print a slice of a file |

The plus form trips people up because it counts from the start, and it is inclusive. `tail -n +2` starts at line 2, so it removes exactly one line, the header. Here it is with a small orders file:

```bash
cat orders.csv
echo ---
tail -n +2 orders.csv
```

```plaintext
order_id,city,amount
GGN-1001,Gurugram,349
GGN-1002,Gurugram,512
---
GGN-1001,Gurugram,349
GGN-1002,Gurugram,512
```

This is the standard way to strip the header before counting or importing rows, for example `tail -n +2 orders.csv | wc -l` gives the real number of orders.

---

## 3. Following a File Live With -f and -F

Add `-f` and tail does not exit after printing. It waits, and every time the file grows it prints the new lines. On Linux, GNU tail uses the kernel's inotify feature to be told about changes instead of checking again and again. Press `Ctrl+C` to stop.

```bash
tail -n 50 -f /var/log/orders/app.log
tail -F /var/log/nginx/access.log /var/log/nginx/error.log
```

*The first prints the last 50 lines and keeps following. The second follows two files and prints a ==> name <== header whenever output switches between them.*

The difference between the two follow modes is the heart of Samar's story.

- **-f, follow the descriptor:** tail opens the file once and keeps reading that same open file, whatever name it has now. This is GNU's default for `-f`, the same as `--follow=descriptor`.
- **-F, follow the name:** the same as `--follow=name --retry`. tail keeps checking the path itself. If the file is renamed, deleted or recreated, tail opens whatever file now has that name, and if it does not exist yet, tail waits for it.

---

## 4. Why tail -f Goes Silent After Log Rotation

Most servers rotate logs with logrotate. Its default behaviour is `create` mode: rename the current file to `app.log.1`, create a new empty `app.log`, then signal or restart the app so it writes to the new file. Renaming does not change the file itself, only its name, so a process that already has it open keeps the old one.

![Flow starting from a black node: logrotate at midnight renames app.log to app.log.1. It splits into two paths. Left path: tail -f follows the open file, then stays on app.log.1, an old file nobody writes, shown in grey, then ends at a silent screen where errors go unseen. Right path, in yellow: tail -F follows the name, then notices the new app.log and reopens it by name, then ends in black with new lines that keep coming and errors that show up live.](../images/scripting-tail/1796026182302-494175355.png)

*Same rotation, two follow modes. Only -F moves to the new file.*

When tail -F notices the swap, GNU tail tells you so on standard error:

```plaintext
tail: 'app.log' has been replaced;  following new file
```

Some logrotate rules use `copytruncate` instead, which copies the file and then cuts the original to zero bytes. The name and the open file stay the same, so both `-f` and `-F` keep working, and GNU tail prints `tail: app.log: file truncated`. The table sums it up.

| What happens to the file | tail -f | tail -F |
|---|---|---|
| Grows normally | Shows new lines | Shows new lines |
| Truncated in place (copytruncate) | Starts again from the top | Starts again from the top |
| Renamed and recreated (create) | Stuck on the old file | Switches to the new file |
| Deleted, then recreated later | Stuck on the deleted file | Waits, then follows the new file |
| Does not exist yet | Exits with an error | Waits until it appears |

> 💡 **The rule Samar now teaches**
> 
> If a file can be rotated, follow the name, not the file. Use `tail -F` for any log you watch for more than a few minutes, and especially across midnight, when most rotation jobs run.

---

## 5. Filtering a Live Stream

Watching every line of a busy log is not useful. You usually want only errors, so you pipe tail into grep. There is one catch. When grep writes to a terminal it prints each line at once, but when its output goes into another pipe or a file it collects output in blocks of a few kilobytes first. Your second filter then sees nothing for a long time.

```bash
tail -n 0 -F /var/log/orders/app.log | grep --line-buffered ' ERROR ' | cut -d' ' -f1,2,5-
```

*`--line-buffered` makes grep pass each matching line on immediately, so `cut` can print it in real time.*

```plaintext
2026-11-30 00:00:04 PaymentGatewayTimeout order=GGN-88412 gateway=upi latency_ms=30000
2026-11-30 00:00:04 PaymentGatewayTimeout order=GGN-88415 gateway=upi latency_ms=30000
```

The same follow idea exists in every platform you will use. You will rarely run tail on a container's files directly; instead you use the platform's own command, which works the same way.

| Where the logs are | Last 100 lines and follow |
|---|---|
| A plain file on a VM | tail -n 100 -F /var/log/app.log |
| A systemd service | journalctl -u orders -n 100 -f |
| A Docker container | docker logs --tail 100 -f orders |
| A Kubernetes pod | kubectl logs deploy/orders --tail=100 -f |

---

## 6. Samar's Deploy Check, Done Properly

After the incident, Samar did two things. The watching command became `tail -F`. And the deploy script stopped relying on a human staring at a screen: it now waits for the service's startup line and fails the deploy if the line does not appear within 120 seconds.

```bash
#!/usr/bin/env bash
set -euo pipefail

log=/var/log/orders/app.log
ready="Started OrderService"

sudo systemctl restart orders

if timeout 120 grep -q -m 1 -- "$ready" <(tail -n 0 -F --pid=$$ -- "$log"); then
  echo "orders is up"
else
  echo "no '$ready' line within 120 seconds" >&2
  exit 1
fi
```

*wait_for_ready.sh. tail starts right after the restart, which is fine for an app that takes a few seconds to boot.*

- **tail -n 0 -F:** ignore old lines, so yesterday's startup message cannot fool the check, and survive a rotation.
- **grep -q -m 1:** stop at the first match and print nothing, only the exit status matters.
- **timeout 120:** kill grep after 120 seconds. timeout then exits with status 124, which sends the script to the else branch.
- **--pid=$$:** tell tail to exit soon after the script's own shell ends, so no tail process is left running in the background.

![Flow from top to bottom. In black, deploy starts with systemctl restart orders. Then, in yellow, tail -n 0 -F streams only new lines, and grep -q -m 1 waits for the ready line. It splits two ways. On a match: line found, grep exits 0 and the deploy passes, in white. When 120 seconds pass: no line in time, timeout exits 124 and the deploy fails, in grey. Both paths end in black: the script ends and --pid stops tail too.](../images/scripting-tail/1796026183124-467832457.png)

*The script waits for proof instead of a person watching a screen.*

The next Friday deploy failed this check in 41 seconds: a missing environment variable stopped the app at boot. The pipeline rolled back automatically, and nobody had to read a single log line at midnight.

---

## 7. Common Myths

**✅ Pros**

- Reality: GNU tail jumps to the end of a regular file, so it is instant even on huge logs.
- Reality: tail -f follows the open file; after a rename it can be stuck on an old file.
- Reality: tail -n +2 counts from the start and keeps everything from line 2.
- Reality: grep in the middle of a pipe buffers output unless you add --line-buffered.

**❌ Cons**

- Myth: tail has to read a whole 30 GB file to find the last lines.
- Myth: tail -f always shows the latest lines of a log, whatever happens to it.
- Myth: tail -n +2 prints the last two lines.
- Myth: if a live filter shows nothing, nothing is matching.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Watching a rotated log with tail -f | Screen goes quiet after rotation | Use tail -F |
| tail -f \| grep \| another command | Lines arrive late in big bursts | Add grep --line-buffered |
| Checking a ready line with plain tail -F | An old startup line matches at once | Use tail -n 0 -F |
| Using tail -n 1 to drop a header | You keep only the last row | Use tail -n +2 |
| cat huge.log \| tail | tail must read the whole pipe | Give tail the file directly |
| Leaving tail running in a script | Stray processes pile up | Use --pid or kill it on exit |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Difference between tail -f and tail -F? | Descriptor versus name, --retry, behaviour after log rotation |
| How do you skip a CSV header? | tail -n +2, and that the plus form counts from the start |
| Why is tail fast on a large file? | It seeks near the end of a regular file instead of reading it all |
| Your live grep filter prints nothing for minutes. Why? | Block buffering when output goes to a pipe; use --line-buffered |
| How do you follow logs in Kubernetes? | kubectl logs with -f and --tail, not tail inside the pod |
| How would a script wait for an app to be ready? | timeout plus grep -m 1 on tail -n 0 -F, with a clear failure path |

#### A weak answer and a strong one

> tail shows the end of a file, and tail -f lets you watch the log.

> tail prints the last 10 lines by default, -n +N prints from line N onward, and for regular files it seeks to the end so it is fast on any size. For live logs I use tail -F, which follows the name and retries, because tail -f stays on the old file after logrotate renames it. I learnt that after we missed 25 minutes of payment errors. In deploy scripts I wait for the ready line with timeout and grep -m 1 on tail -n 0 -F.

The strong answer separates the two follow modes, explains the rotation problem from experience and shows how to automate the check.

---

## 10. Try This Today

This works in any Linux shell: WSL, Multipass or a free tier Ubuntu instance. Use two terminals and about 15 minutes.

1. In terminal 1, start a fake log: `while true; do date >> demo.log; sleep 1; done`.
2. In terminal 2, run `tail -f demo.log` and watch the lines arrive.
3. In a third terminal, simulate rotation: `mv demo.log demo.log.1`. Terminal 2 goes silent, because the loop now writes to a new demo.log.
4. Stop terminal 2 and run `tail -F demo.log` instead, then rotate again with `mv demo.log demo.log.2`. Read the message and watch it keep going.
5. Try `tail -n +2 demo.log.1 | wc -l` and compare it with `wc -l demo.log.1`.
6. Stop everything with `Ctrl+C` and remove the demo files.

---

## 11. Key Takeaways

- tail prints the last 10 lines by default; -n and -c count from the end, and +N counts from the start.
- For regular files tail jumps near the end, so it stays fast on huge logs.
- tail -f follows the open file; tail -F follows the name and survives log rotation.
- Add grep --line-buffered when a live filter feeds another command.
- In scripts, combine tail -n 0 -F, grep -m 1 and timeout to wait for a ready line.
- Next up is **find**, which searches whole directory trees for files by name, size, age and type, and acts on what it finds.
