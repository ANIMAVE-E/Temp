# tail

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-tail

Pooja had joined the platform team of a movie ticketing company in Gurugram three months earlier. On release Fridays the booking service handled about 9,000 bookings an hour across six Linux servers, and every deploy happened at 11:30 PM, after the last evening shows sold out. Pooja's job on deploy night was simple: roll the new version to one server, watch its log for errors for ten minutes, then approve the rest.

That Friday Pooja opened `tail -f /var/log/booking/app.log` on the first server at 11:25 PM, deployed at 11:30 and watched. Not a single ERROR line scrolled past. So at 11:40 PM the rollout went to all six servers. At 12:00 AM the support team called: payments were going through but tickets were not being issued. In twenty minutes, 340 customers had paid about ₹1.9 lakh for tickets they never received. Pooja looked at the terminal again. It was still perfectly quiet, because the hourly logrotate job had rotated the log at 11:31 PM, and tail had been watching the old file ever since.

The bug was in the new release. The reason nobody saw it was a one letter difference in how `tail` was started. This lesson explains that letter and everything else `tail` can do.

![Map of this topic. A black header node reads tail and points into a dashed box of six parts. Read the end, with -n and -c. Start from line N, with -n +2 to skip a header. Many files and filters, with headers, grep and --pid. Follow live logs, with -f and -F. The rotation trap, Pooja's silent screen. Interview questions, what they really ask.](../images/linux-tail/1796021807767-779222232.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What tail Actually Does

> 💡 **In one line**
> 
> tail prints the last part of a file or of its input, 10 lines by default, and with -f or -F it keeps the file open and prints new lines as they are written, which makes it the quickest way to watch a log live.

`tail` is part of GNU coreutils, so it is already installed on every Ubuntu, Debian, RHEL, Rocky Linux and Amazon Linux server you will touch. Its partner `head` prints the start of a file. Together they let you look at the two ends of a file without opening the whole thing.

Log files grow at the bottom, so the newest and most useful lines are always at the end. A busy application log can reach several gigabytes a day, and `tail` reads only the part you ask for.

---

## 2. Reading the End of a File

The outputs below are from an Ubuntu 24.04 server running nginx; your lines will differ.

#### The last 10 lines, then the last 3

```bash
tail /var/log/nginx/access.log
tail -n 3 /var/log/nginx/access.log
```

*With no option tail prints 10 lines. `-n 3` asks for exactly 3.*

```plaintext
10.0.1.18 - - [27/Nov/2026:23:41:02 +0530] "POST /api/bookings HTTP/1.1" 201 512 "-" "okhttp/4.12.0"
10.0.1.18 - - [27/Nov/2026:23:41:02 +0530] "GET /api/shows/8812/seats HTTP/1.1" 200 4310 "-" "okhttp/4.12.0"
10.0.1.22 - - [27/Nov/2026:23:41:03 +0530] "GET /health HTTP/1.1" 200 2 "-" "ELB-HealthChecker/2.0"
```

#### Start from a line number instead

A plus sign changes the meaning. `-n 5` means the last 5 lines, but `-n +5` means everything from line 5 to the end. The most common use is skipping the header row of a CSV export.

```bash
head -n 3 bookings.csv
tail -n +2 bookings.csv | head -n 2
```

*`tail -n +2` starts at line 2, so the header line is dropped.*

```plaintext
booking_id,show_id,amount,status
B10231,8812,450,ISSUED
B10232,8812,900,PAID
B10231,8812,450,ISSUED
B10232,8812,900,PAID
```

#### Bytes instead of lines

```bash
tail -c 200 /var/log/booking/app.log
```

*`-c` counts bytes. It is useful on files with very long lines, such as one line JSON logs, where 10 lines could be megabytes.*

You can also combine `head` and `tail` to cut out a slice. `head -n 120 app.log | tail -n 21` prints lines 100 to 120.

---

## 3. Why tail Is Fast on Huge Files

Pooja's booking log was 2.4 GB by Friday night. `cat` would push all 2.4 GB through the terminal. `tail` does something smarter for a normal file: it jumps straight to the end and reads backwards.

![How tail reads the last lines of a big file, in two rows. First row: you run tail -n 20 app.log, then tail seeks to the end, skipping the whole 2.4 GB, highlighted in yellow, then it reads one block backwards from the end. Second row: it counts newlines until 20 are found, highlighted in yellow, and finally prints 20 lines in well under a second, shown in black.](../images/linux-tail/1796021809207-550762628.png)

*tail never reads the part of the file you did not ask for.*

Because it only reads a few kilobytes, `tail -n 20` on a 2.4 GB file is as quick as on a 2 KB file. The one exception is `-n +N`: to start at line N, tail has to read from the beginning and count, so that form takes longer on big files.

---

## 4. Following a Log Live with -f and -F

Follow mode is where tail earns its place in every incident. After printing the last lines, it waits and prints each new line the moment the application writes it. Press `Ctrl+C` to stop.

```bash
tail -f /var/log/booking/app.log
```

*`-f` follows the open file. On Linux, GNU tail uses inotify, so new lines show up almost instantly.*

```plaintext
2026-11-27 23:52:10.114 INFO  BookingController booking=B10388 seats=2 status=PAID
2026-11-27 23:52:10.391 INFO  TicketIssuer booking=B10388 tickets=2 status=ISSUED
2026-11-27 23:52:11.007 INFO  BookingController booking=B10389 seats=1 status=PAID
```

There are two ways to follow, and the difference is exactly what burned Pooja.

- **-f (same as --follow=descriptor):** tail opens the file once and keeps reading that open file. If the file is renamed, tail follows the renamed file.
- **-F (same as --follow=name --retry):** tail follows the *name*. If the file is renamed, deleted or recreated, tail notices and reopens whatever file now has that name. If it does not exist yet, tail keeps retrying.

Now add logrotate, which runs at least daily on almost every server. Pooja's team ran it every hour with a size limit, because the booking log grew so fast. Its default way of rotating is to rename `app.log` to `app.log.1` and create a fresh empty `app.log`. The application writes to the new file. A `tail -f` started before the rotation is still attached to the old one.

![What happens to tail when logrotate runs. At the top, in black, logrotate runs and renames app.log to app.log.1. Then a new empty app.log is created and the app now writes there. Two branches follow. On the left, tail -f, in grey, still holds the old file, which leads to a silent screen where new errors never appear. On the right, tail -F, in yellow, reopens the file by name, which leads to live again, in black, where new lines keep streaming.](../images/linux-tail/1796021808553-503965958.png)

*tail -f follows the file you opened. tail -F follows the name, which is what you almost always want for logs.*

#### What -F prints when the file changes

```bash
tail -n 0 -F /var/log/booking/app.log
```

*`-n 0` skips old lines and shows only what is written from now on.*

```plaintext
tail: '/var/log/booking/app.log' has been replaced;  following new file
2026-11-27 23:31:00.442 INFO  BookingController booking=B10411 seats=3 status=PAID
```

That message goes to stderr, so it does not pollute a pipe. When logrotate uses `copytruncate` instead, the file is emptied in place, and tail prints `file truncated` and carries on from the start of the file in both modes.

---

## 5. Many Files, Filters and Stopping on Time

#### Watch several logs at once

```bash
tail -n 1 -F /var/log/nginx/error.log /var/log/booking/app.log
```

*With more than one file, tail prints a header line before each file's output.*

```plaintext
==> /var/log/nginx/error.log <==
2026/11/27 23:40:12 [error] 1187#1187: *90211 upstream timed out (110: Connection timed out) while reading response header from upstream

==> /var/log/booking/app.log <==
2026-11-27 23:52:11.007 INFO  BookingController booking=B10389 seats=1 status=PAID
```

`-q` hides the headers and `-v` forces a header even for one file.

#### Show only the lines you care about

```bash
tail -n 0 -F /var/log/booking/app.log | grep --line-buffered -E 'ERROR|WARN'
```

*Without `--line-buffered`, grep holds its output in a buffer when writing to a pipe, and lines can arrive in bursts much later.*

#### Stop when the process dies

```bash
tail -f --pid=4127 /var/log/booking/migrate.log
```

*`--pid` makes tail exit by itself once process 4127 ends, handy when watching a one off migration job.*

---

## 6. Option Reference and Related Tools

| Command | What it does | Typical use |
|---|---|---|
| tail file | Last 10 lines | Quick look at a log |
| tail -n 50 file | Last 50 lines | More context before an error |
| tail -n +2 file | From line 2 to the end | Drop a CSV header |
| tail -c 500 file | Last 500 bytes | Files with huge single lines |
| tail -f file | Follow the open file | Short live checks on files that do not rotate |
| tail -F file | Follow the name, retry, survive rotation | Watching application and web server logs |
| tail -n 0 -F file | Only new lines from now | Watching a deploy |
| tail -f --pid=N file | Exit when process N ends | Watching a batch job |
| tail -q a.log b.log | No file headers | Merging lines from several files |

Not every log is a file. Containers and systemd services keep their own logs, and each tool has its own tail like flags.

| Where the log lives | Show recent lines and follow | Notes |
|---|---|---|
| Plain file | tail -n 100 -F app.log | Survives logrotate |
| systemd service | journalctl -u booking -n 100 -f | Reads the journal, not a file |
| Docker container | docker logs --tail 100 -f booking | Reads the container's stdout and stderr |
| Kubernetes pod | kubectl logs -f --tail=100 deploy/booking | Add -c to pick a container |

---

## 7. Pooja's Deploy Night, Replayed Properly

Here is how Pooja watches a canary deploy now.

1. **Deploy to one server** and note the exact time, 11:30 PM.
2. **Start a fresh follow:** `tail -n 0 -F /var/log/booking/app.log`, so rotation can never leave the screen silent.
3. **Look for the good signal too:** a healthy booking writes both `status=PAID` and `status=ISSUED`. A quiet screen is not proof of health.
4. **Count instead of eyeballing,** using the small script below for two minutes of traffic.
5. **Compare with the old servers** by running the same count on one of them.
6. **Only then approve** the rest of the rollout.

```bash
#!/usr/bin/env bash
set -euo pipefail

log="/var/log/booking/app.log"
seconds="${1:-120}"

errors=$(timeout "$seconds" tail -n 0 -F "$log" | grep -c "ERROR" || true)
issued=$(grep -c "status=ISSUED" <(tail -n 2000 "$log") || true)

echo "ERROR lines in the last ${seconds}s: ${errors}"
echo "ISSUED lines in the last 2000 lines: ${issued}"

if [ "$errors" -gt 5 ] || [ "$issued" -eq 0 ]; then
  echo "Stop the rollout"
  exit 1
fi
echo "Looks healthy, continue the rollout"
```

*canary-check.sh: `timeout` ends the follow after two minutes, and the second check catches the silent failure Pooja missed.*

On the night of the bad release, this script prints the following on the first server; it would have stopped the rollout at 11:32 PM, before a single other server got the bad release.

```plaintext
ERROR lines in the last 120s: 41
ISSUED lines in the last 2000 lines: 0
Stop the rollout
```

> 💡 **What changed**
> 
> The release still had a bug, and the first server still failed. But the failure stayed on one server for four minutes instead of six servers for twenty, and 340 angry customers became about 12, refunded the same night.

---

## 8. Common Myths

**✅ Pros**

- Reality: tail -f follows the open file and can go silent after rotation; tail -F follows the name.
- Reality: tail -n 20 reads only the end, so file size barely matters.
- Reality: a silent tail can mean a rotated, wrong or idle file, so check for good lines too.
- Reality: containers and services often log to stdout, so use docker logs, kubectl logs or journalctl.

**❌ Cons**

- Myth: tail -f and tail -F are the same thing.
- Myth: tail is slow on multi gigabyte logs.
- Myth: no new errors on screen means the deploy is healthy.
- Myth: every application log is a file under /var/log.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using tail -f on logs that rotate | Screen goes quiet after the next rotation | Use tail -F |
| Piping tail -f into grep without buffering flags | Matches show up late or in bursts | Add grep --line-buffered |
| Confusing -n 5 with -n +5 | You get the whole file instead of 5 lines | Plus means from line N |
| Running cat on a 3 GB log | Terminal floods and the SSH session lags | Use tail -n or less |
| Leaving tail -f running in scripts | The script never finishes | Wrap it in timeout or use --pid |

---

## 10. Interview Questions on This Topic

tail looks basic, so interviewers use it to check whether you have really handled production logs.

| Question | What a strong answer includes |
|---|---|
| How do you watch a log live? | tail -F, Ctrl+C to stop, -n 0 for only new lines |
| Difference between -f and -F? | Descriptor versus name, behaviour during logrotate, --retry |
| Print a file without its first line? | tail -n +2 file |
| Show lines 100 to 120? | head -n 120 file \| tail -n 21, or sed -n '100,120p' file |
| Why does tail -f \| grep look delayed? | grep buffers output to a pipe; use --line-buffered |
| How do you follow container logs? | docker logs -f --tail, kubectl logs -f, journalctl -f for services |

#### A weak answer and a strong one

> tail shows the end of a file, and tail -f shows it live.

> tail prints the last 10 lines by default, and -n changes that, with -n +2 meaning from line 2. For live logs I use tail -F rather than -f, because -f follows the open file descriptor and goes silent after logrotate renames the file, while -F follows the name and reopens it. When I filter I add grep --line-buffered. We once missed failures on a canary because of exactly this, so now our check counts errors with timeout and tail -F and also looks for a success line.

The strong answer explains the mechanism behind the flags and shows the candidate has seen it break.

---

## 11. Try This Today

You can recreate Pooja's trap in ten minutes on WSL, a free tier Ubuntu instance or any Linux VM.

- **Make a growing log:** in one terminal run `while true; do date >> /tmp/demo.log; sleep 1; done`.
- **Follow it twice:** in a second terminal run `tail -f /tmp/demo.log`, and in a third run `tail -F /tmp/demo.log`.
- **Rotate by hand:** in a fourth terminal run `mv /tmp/demo.log /tmp/demo.log.1`. The loop recreates the file on the next write.
- **Watch the difference:** the -f terminal goes quiet, the -F terminal prints `has appeared` or `has been replaced` and keeps going.
- **Then practise:** `tail -n +2` on any CSV, and `tail -n 0 -F /tmp/demo.log | grep --line-buffered 5`.

---

## 12. Key Takeaways

- tail prints the last 10 lines by default; -n N changes the count and -n +N starts from line N.
- tail seeks to the end of a regular file, so it stays fast on multi gigabyte logs.
- -f follows the open file and can go silent after logrotate; -F follows the name and survives rotation.
- Use -n 0 -F to see only new lines, and grep --line-buffered when filtering a live follow.
- A quiet log is not proof of health, so check for success lines as well as errors.
- Next up is **grep**, which shows how to search those logs for exactly the lines you need, with context, counts and regular expressions.
