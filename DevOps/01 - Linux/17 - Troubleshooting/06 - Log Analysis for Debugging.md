# Log Analysis for Debugging

*Linux › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-log-analysis-for-debugging

Aadhya was a site reliability engineer at an event ticketing startup in Pune. At 7:40 PM on a Friday, tickets for a big Mumbai concert went on sale. Within two minutes the booking page started showing "Something went wrong" to some buyers. Not all of them, roughly one in eighteen. Four app servers sat behind an nginx load balancer, every graph was green, and CPU on all four servers was under 30%.

Aadhya and two teammates opened the logs with `less` and started scrolling. Each server wrote about 3 GB of logs a day, and the error lines were buried between thousands of normal ones. After 35 minutes someone restarted all four app servers "just in case". The errors stopped, then came back on the next deploy. By the end of the night about 1,900 bookings had failed, which the finance team later counted as nearly ₹14 lakh of lost sales.

The cause had been written in the logs from the very first minute. What the team lacked was not data but a method for reading it. This last topic of the Linux course is about that method.

![Map of this topic. A black header node reads Log Analysis for Debugging and points into a dashed box of six parts. Where logs live, /var/log and the journal. Narrow the time window, with --since and timestamps. Filter and count, with grep, awk, uniq and jq. Correlate sources, using request IDs, servers and the kernel. Aadhya's 502 storm, the ticket sale incident. Interview questions, what they really ask.](../images/linux-log-analysis-for-debugging/1796022469708-775826509.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Analysis Really Means

> 💡 **In one line**
> 
> Log analysis for debugging is the habit of turning millions of log lines into a few lines of evidence, by narrowing to the right time window, filtering for the right events, counting them and lining them up across sources until the root cause is proved.

Reading logs and analysing logs are different skills. Reading means scrolling and hoping a line jumps out. Analysing means asking a question first, such as "which upstream server returned the errors?", and then using tools to answer it in seconds.

On a Linux server you already have everything you need: `journalctl`, `grep`, `awk`, `sort`, `uniq`, `tail` and, for JSON logs, `jq`. Central platforms such as the ELK stack, Grafana Loki or CloudWatch Logs do the same job across many servers, but the thinking is identical. If you can debug with a pipe on one server, you can debug in any log platform.

---

## 2. Where Logs Live on a Linux Server

Before you search, you need to know where to search. The paths below are the defaults on current Ubuntu and RHEL family systems.

| What you need | Ubuntu and Debian | RHEL, Rocky, Amazon Linux | How to read it |
|---|---|---|---|
| General system messages | /var/log/syslog | /var/log/messages (if rsyslog is installed) | journalctl, or tail and grep on the file |
| Logins, sudo, SSH | /var/log/auth.log | /var/log/secure | grep sshd, journalctl -u ssh or -u sshd |
| Kernel: OOM kills, disk errors | The journal, kern.log | The journal | journalctl -k, dmesg -T |
| systemd services | The journal | The journal | journalctl -u name |
| nginx | /var/log/nginx/access.log and error.log | Same paths | awk, grep, tail -F |
| Your own app | Often /var/log/appname or stdout | Same | Depends: file or journal |

Two quick checks save guessing: `systemctl cat checkout` shows how a service starts and where its output goes, and `sudo ls -lt /var/log | head` lists the most recently written log files.

> **Note**
> 
> Rotated logs are part of the story too. logrotate renames access.log to access.log.1 and compresses older copies to access.log.2.gz and so on. If an incident started before the last rotation, search the old files with zgrep or zcat.

---

## 3. A Debugging Workflow That Works Every Time

Good engineers follow roughly the same loop on every incident. It stops you from jumping to conclusions and it keeps the evidence intact.

![Debugging workflow in two rows. First row from left to right: Symptom, what broke and when. Sources, the proxy, the app and the system. Time window, about 10 minutes, highlighted in yellow. Second row: Filter and count, find the spike, highlighted in yellow. Correlate, check other logs. Root cause, proved by log lines, shown as the black final outcome.](../images/linux-log-analysis-for-debugging/1796022470482-752907136.png)

*Each step shrinks the haystack before you look for the needle.*

1. **Write down the symptom:** what fails, for whom, and the first time anyone saw it. "502 on POST /api/booking since about 19:42" is a usable symptom.
2. **Pick sources from the outside in:** load balancer or proxy first, then the app, then the system and kernel.
3. **Narrow by time:** start with a window of about ten minutes around the first error.
4. **Filter and count:** count status codes, error messages, servers and endpoints instead of reading lines one by one.
5. **Correlate:** take the exact timestamp of the spike and look at what else happened at that second on other servers and in the journal.
6. **Prove it:** a root cause is only real when specific log lines support it, and the errors stop after the fix.

---

## 4. Narrowing by Time

The journal makes time filtering easy. For plain text files, you filter on the timestamp text itself.

#### The journal

```bash
journalctl -u checkout --since "2026-11-28 19:35" --until "2026-11-28 19:50" -o short-iso
journalctl -p err -b
journalctl -k --since "1 hour ago" -g "Out of memory"
```

*`-u` picks one unit, `-o short-iso` prints full ISO timestamps, `-p err` shows only error priority and worse, `-b` limits to the current boot, `-k` shows kernel messages and `-g` filters by a pattern.*

#### Text files with sortable timestamps

```bash
awk '$1" "$2 >= "2026-11-28 19:40" && $1" "$2 < "2026-11-28 19:50"' /var/log/checkout/app.log
```

*When an app writes timestamps like 2026-11-28 19:41:07, plain string comparison in awk works, because that format sorts in time order.*

#### nginx access logs

```bash
grep -F '28/Nov/2026:19:4' /var/log/nginx/access.log | wc -l
```

*nginx's default timestamp looks like [28/Nov/2026:19:41:07 +0530]. Matching the text 19:4 picks every line from 19:40 to 19:49.*

```plaintext
47031
```

---

## 5. Filtering and Counting

Most log questions are really counting questions: how many, which kind, from where, and when did the number jump. A few pipes answer all of them. The examples use nginx's default `combined` format, where field 4 is the time, field 7 is the path and field 9 is the status code.

#### Which status codes are we returning?

```bash
grep -F '28/Nov/2026:19:4' /var/log/nginx/access.log | awk '{print $9}' | sort | uniq -c | sort -rn
```

```plaintext
  43872 200
   2614 502
    388 499
    120 304
     37 404
```

#### When exactly did the errors start?

```bash
grep -F '28/Nov/2026:19:4' /var/log/nginx/access.log | awk '$9 >= 500 {print substr($4, 14, 5)}' | uniq -c
```

*`substr($4, 14, 5)` cuts the hour and minute out of [28/Nov/2026:19:41:07. `uniq -c` then counts errors per minute.*

```plaintext
      2 19:41
    312 19:42
    341 19:43
    330 19:44
    327 19:45
    324 19:46
    329 19:47
    322 19:48
    327 19:49
```

Look at the jump: two errors at 19:41, then more than 300 a minute from 19:42 onwards. These counts add up to the 2,614 errors above. Something changed in that one minute, and that minute is now the anchor for every other log you check.

#### Which upstream server failed?

```bash
sudo grep 'upstream timed out' /var/log/nginx/error.log | grep -o 'upstream: "[^"]*"' | sort | uniq -c | sort -rn
```

*`grep -o` prints only the matching part, here the upstream address nginx was talking to.*

```plaintext
   2598 upstream: "http://10.0.2.14:8080/api/booking"
     16 upstream: "http://10.0.2.11:8080/api/booking"
```

Three healthy servers and one sick one. That single command would have saved Aadhya's team half an hour.

| Tool | Best for | Example |
|---|---|---|
| grep, zgrep | Finding lines by text, including in .gz files | grep -c ' 502 ' access.log |
| grep -A, -B, -C | Seeing lines around a match, like a stack trace | grep -A 20 Exception app.log |
| awk | Picking fields and filtering on values | awk '$9 >= 500' access.log |
| sort, uniq -c | Counting and ranking | sort \| uniq -c \| sort -rn |
| jq | JSON logs | jq 'select(.level == "ERROR")' |
| tail -F, journalctl -f | Watching live, even across rotation | tail -F error.log |

---

## 6. Correlating Across Sources

A single log shows one side of a problem. The root cause appears when you take the exact time of the spike and look at every other source at that moment.

#### JSON logs with jq

Many teams now write logs as one JSON object per line, which tools like jq can query directly.

```bash
jq -r 'select(.level == "ERROR") | .message' /var/log/checkout/app.json | sort | uniq -c | sort -rn | head -3
jq -c 'select(.request_id == "b7e2c91f")' /var/log/checkout/app.json
```

*The first command ranks error messages. The second follows one request through every line it produced, which is why request IDs are worth adding to every log line.*

```plaintext
   1874 Timed out waiting for a database connection
     42 Payment gateway returned 504
      3 Seat lock expired before payment
```

#### The kernel and systemd

When a process dies without leaving its own error, the kernel often knows why. The out of memory killer logs every kill.

```bash
journalctl -k -g 'Killed process' --since today
sudo dmesg -T | grep -i 'oom'
```

*`dmesg -T` prints kernel messages with human readable times. On many distributions it needs sudo.*

```plaintext
Nov 28 19:41:09 app-2 kernel: Out of memory: Killed process 23140 (java) total-vm:6215332kB, anon-rss:3687420kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:7920kB oom_score_adj:0
```

That sample line is from another night; yours will differ. If your app vanished at 19:41:09, a kernel line at the same second is your answer.

![Correlation chain from top to bottom. nginx access log, 2,614 responses with 502. nginx error log, timeouts to 10.0.2.14 only, highlighted in yellow. journalctl on app-3, a restart at 19:41:55. App warning on app-3, the pool is full with 5 of 5 connections busy, highlighted in yellow. Root cause, pool size 5 instead of 20, shown in black.](../images/linux-log-analysis-for-debugging/1796022471292-438389117.png)

*Each log answers one question and points to the next one.*

---

## 7. Aadhya's Incident, Replayed Properly

Here is the same Friday with a method. The commands run on the nginx box first, then on the server it points to. The outputs below are from Ubuntu 24.04 servers; your numbers will differ.

First, a small triage script Aadhya now keeps on every load balancer. It answers the first three questions in one go.

```bash
#!/usr/bin/env bash
set -euo pipefail

log="${1:-/var/log/nginx/access.log}"
window="${2:-$(date +%d/%b/%Y:%H:%M | cut -c1-16)}"

echo "Status codes for ${window}"
grep -F "$window" "$log" | awk '{print $9}' | sort | uniq -c | sort -rn

echo "5xx per minute"
grep -F "$window" "$log" | awk '$9 >= 500 {print substr($4, 14, 5)}' | uniq -c

echo "Top paths with 5xx"
grep -F "$window" "$log" | awk '$9 >= 500 {print $7}' | sort | uniq -c | sort -rn | head -5
```

*log-triage.sh. Run it as `sudo ./log-triage.sh /var/log/nginx/access.log 28/Nov/2026:19:4`. With no window it uses the current ten minute block.*

The script showed 502s starting at 19:42, all on `/api/booking`. The error log pointed at 10.0.2.14, the server named app-3. On app-3, Aadhya checked the journal for that window.

```bash
journalctl -u checkout --since "2026-11-28 19:40" --until "2026-11-28 19:44" -o short-iso | head -6
```

```plaintext
2026-11-28T19:41:52+05:30 app-3 systemd[1]: Stopping checkout.service - Checkout API...
2026-11-28T19:41:55+05:30 app-3 systemd[1]: checkout.service: Deactivated successfully.
2026-11-28T19:41:55+05:30 app-3 systemd[1]: Stopped checkout.service - Checkout API.
2026-11-28T19:41:55+05:30 app-3 systemd[1]: Started checkout.service - Checkout API.
2026-11-28T19:42:31+05:30 app-3 java[48211]: WARN HikariPool-1 - Connection is not available, request timed out after 30000ms (total=5, active=5, idle=0, waiting=37)
2026-11-28T19:42:33+05:30 app-3 java[48211]: WARN HikariPool-1 - Connection is not available, request timed out after 30000ms (total=5, active=5, idle=0, waiting=41)
```

A restart at 19:41:55, the first errors at 19:42, and a database pool of only 5 connections with 37 requests waiting. A quick diff of the config showed why: a config change rolled out only to app-3 had set `maximum-pool-size` to 5, while the other servers used 20.

```bash
grep -n 'maximum-pool-size' /opt/checkout/application.yml
```

```plaintext
14:      maximum-pool-size: 5
```

Aadhya took app-3 out of the nginx upstream, fixed the value, restarted the service and put it back. The per minute 502 count dropped from over 300 to 0 within two minutes. Total time from the first alert: 11 minutes.

> 💡 **What changed**
> 
> The logs were the same on both nights. On the first night the team read lines. On the second, Aadhya asked questions in order: which status, since when, which server, what happened on that server at that second. Each answer was one command.

---

## 8. Common Myths

**✅ Pros**

- Reality: a handful of commands, grep, awk, sort, uniq, jq and journalctl, solve most log questions.
- Reality: counting and grouping lines beats reading them, even on a single server.
- Reality: central log platforms help, but you still need to know what question to ask.
- Reality: the first error is usually more useful than the last thousand repeats of it.

**❌ Cons**

- Myth: log analysis needs an expensive platform before it is useful.
- Myth: careful scrolling in less will eventually find the problem.
- Myth: once logs are shipped to ELK or Loki, command line skills stop mattering.
- Myth: the most frequent error is always the root cause.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scrolling logs without a question | You burn 30 minutes and miss the pattern | Write the symptom and time window first |
| Restarting or rebooting before looking | Evidence in memory and in volatile logs is lost | Capture logs and the time first, then restart |
| Searching only today's file | The start of the incident is in a rotated .gz file | Use zgrep or zcat on access.log.2.gz and older |
| Using tail -f on a rotating log | The stream stops silently after rotation | Use tail -F, which follows the new file |
| Ignoring time zones | App logs in UTC and nginx in IST look 5.5 hours apart | Check the offset in each source before correlating |
| Logging without request IDs | You cannot follow one request across services | Add a request ID to every log line |

---

## 10. Interview Questions on This Topic

Troubleshooting rounds almost always include a log question, often as a live scenario.

| Question | What a strong answer includes |
|---|---|
| Users see 502s. How do you start? | Proxy logs first, count statuses, find the first minute, then the upstream server |
| How do you find the top error in a big log? | grep or jq to filter, then sort \| uniq -c \| sort -rn |
| A process vanished with no app error. Where do you look? | journalctl -k or dmesg for OOM kills, and the unit's journal |
| Why use tail -F instead of tail -f? | -F reopens the file after logrotate renames it |
| How do you follow one request across services? | Request or trace IDs in every log line, searched in each source |

#### A weak answer and a strong one

> I would open the log files and look for errors, then restart the service if needed.

> I first pin the symptom and the first bad minute. On the load balancer I count status codes and errors per minute with awk, sort and uniq, then check the nginx error log for which upstream failed. On that server I read journalctl for the same window, including the kernel for OOM kills. In one incident this showed a restart at 19:41:55 and a connection pool of 5 instead of 20, and the errors stopped once we fixed it.

The strong answer has an order, names real commands and proves the cause with evidence.

---

## 11. Try This Today

Build your own small incident in about 30 minutes, on WSL, Multipass or a free tier Ubuntu instance.

- **Install nginx:** `sudo apt update && sudo apt install -y nginx`, then confirm with `curl -I localhost`.
- **Create traffic:** run `for i in $(seq 1 200); do curl -s -o /dev/null localhost/; curl -s -o /dev/null localhost/missing; done` to mix 200s and 404s.
- **Count it:** `sudo awk '{print $9}' /var/log/nginx/access.log | sort | uniq -c | sort -rn` and check it shows about 200 of each.
- **Add a system event:** `logger -t lab "booking failed order=42"`, then find it with `journalctl -t lab --since "5 min ago"`.
- **Practise correlation:** note the time of the logger line and find the nginx lines from the same minute.

---

## 12. Key Takeaways

- Log analysis means asking a question first, then filtering and counting, never scrolling.
- Know your sources: the journal, /var/log/syslog or messages, auth logs, nginx logs and the kernel.
- Narrow to a time window, count with awk, sort and uniq, and find the minute where numbers jump.
- Correlate the same second across the proxy, the app, systemd and the kernel to prove the root cause.
- Capture evidence before restarting, follow rotated files with tail -F and zgrep, and add request IDs.
- This completes the **Linux** course. You can now move around a server, manage users, processes, services and packages, and debug real incidents from the logs.
