# Process Monitoring

*Scripting › Linux Process Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-process-monitoring

Advik was the only SRE at a food delivery startup in Gurugram. The orders API was a Node.js service on two EC2 instances behind a load balancer. One Friday a new coupon feature went live at 5 PM. Nobody noticed that the service was now keeping every coupon lookup in memory forever.

Over the next nine hours the process grew from 400 MB to 3.6 GB. At 2:31 AM the Linux OOM killer stepped in and killed it on the first server, then on the second a few minutes later. The service had been started by hand with `nohup`, so nothing brought it back. For 47 minutes every order failed, about 2,100 of them, until a delivery partner called the support line and someone woke Advik up. The worst part was that the warning signs had been visible for hours. Nobody was looking.

![Map of this topic. At the top is a black header node, Process Monitoring. Below it, inside a dashed box, are six parts in two rows of three. Top row: live views, top and htop. Point checks, ps, proc and open files. What to watch, alive, memory and health. Bottom row: why a process died, journal and OOM killer. Advik's monitor, timer, checks and alerts. Interview questions, what they really ask.](../images/scripting-process-monitoring/1796034463005-355541568.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Process Monitoring Actually Is

> 💡 **In one line**
> 
> Process monitoring is checking, again and again, that the processes you care about are running, healthy and within their CPU, memory and file limits, and raising an alert when they are not.

Process management, the previous topic, is about acting on a process: starting, stopping, changing priority. Monitoring is about *watching* it. Watching has two forms. You look at a live view when you are already debugging, and a script or agent checks on a schedule while you sleep.

Every tool in this lesson reads the same source. The kernel keeps details for each process under `/proc/<PID>/`, and ps, top and your own scripts all read from there.

![Two rows. Top row from left to right: the kernel, a black node, tracks every process. Then proc slash PID, a yellow node, holding status, fd and limits. Then tools read it: ps, top and pidstat. This flows to the bottom row from left to right: your script reads the same files. Then a yellow node, compare to limits, RSS and open files. Then a black node, alert or log, to Slack or the journal.](../images/scripting-process-monitoring/1796034463701-177969694.png)

*ps, top and a monitoring script all read the same kernel data. Only the schedule and the action differ.*

---

## 2. Live Views: top and htop

`top` ships with every distribution as part of procps. It refreshes every few seconds and shows the whole machine on one screen.

```bash
top -b -n 1 -o %MEM | head -8
```

*`-b` is batch mode for scripts and logs, `-n 1` takes one snapshot, `-o %MEM` sorts by memory.*

```plaintext
top - 02:14:07 up 41 days,  3:22,  1 user,  load average: 2.41, 2.18, 1.97
Tasks: 142 total,   2 running, 140 sleeping,   0 stopped,   0 zombie
%Cpu(s): 38.2 us,  4.1 sy,  0.0 ni, 56.9 id,  0.4 wa,  0.0 hi,  0.4 si,  0.0 st
MiB Mem :   7840.8 total,    212.4 free,   6930.1 used,    698.3 buff/cache
MiB Swap:      0.0 total,      0.0 free,      0.0 used.    910.7 avail Mem

    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
  21877 orders    20   0   12.1g   3.4g  41200 R  96.7  44.4 512:08.41 node
```

That is what the first server looked like 17 minutes before the crash, rebuilt from Advik's notes. RES is resident memory, the RAM the process really holds, and 3.4 GB on a 7.8 GB box with no swap was a loud warning.

| Key in top | What it does | Key in htop |
|---|---|---|
| `P` | Sort by CPU | F6 then pick PERCENT_CPU |
| `M` | Sort by memory | F6 then pick PERCENT_MEM |
| `c` | Show full command lines | On by default |
| `1` | Show each CPU core | Shown as bars at the top |
| `u` | Filter by user | `u` |
| `q` | Quit | F10 or `q` |

`htop` is friendlier, with colours, a tree view on F5 and mouse support. It is usually installed with `sudo apt install htop` or `sudo dnf install htop`.

---

## 3. Point Checks a Script Can Use

A live view needs a human. Scripts need one number at a time. These are the checks that matter most.

```bash
pgrep -o -f 'node /srv/orders/server.js'
grep -E '^(VmRSS|VmHWM|Threads):' /proc/21877/status
sudo find /proc/21877/fd -mindepth 1 -maxdepth 1 | wc -l
grep 'open files' /proc/21877/limits
```

*Find the PID, read current and peak memory, count open file descriptors, then read the limit.*

```plaintext
21877
VmRSS:	 3561240 kB
VmHWM:	 3561240 kB
Threads:	      11
18342
Max open files            65535                65535                files
```

- **VmRSS:** resident memory right now. This is the number that triggers the OOM killer.
- **VmHWM:** the high water mark, the peak RSS since the process started.
- **Open files:** sockets, log files and pipes. A count that only ever goes up is a leak.

> **Note**
> 
> The %CPU column in ps is CPU time divided by how long the process has lived, so it is an average over its whole life. For CPU right now, use top in batch mode or `pidstat -u -p PID 5` from the sysstat package.

#### Watching a trend

```bash
watch -n 5 'ps -o pid,rss,etime,args -p 21877'
```

*Rerun the check every five seconds and watch RSS change. Press Ctrl+C to stop.*

---

## 4. What to Watch and When to Worry

| Signal | How to check | Worry when |
|---|---|---|
| Is it running? | `pgrep -f` or `systemctl is-active` | No PID, or the PID keeps changing |
| Is it healthy? | `curl -fsS -m 5 /health` | Timeouts or non 2xx responses |
| Memory | VmRSS in `/proc/PID/status` | Climbs steadily and never drops back |
| CPU | `top -b -n 1`, pidstat | Pinned near 100% per core for minutes |
| Open files | Count of `/proc/PID/fd` | Grows towards the Max open files limit |
| Restarts | `systemctl show -p NRestarts` | More than a couple in an hour |
| State | STAT column in ps | Stuck in D or many Z children |

A process can be running and still useless. That is why the health endpoint matters: it proves the app can actually answer a request, not only that a PID exists.

---

## 5. Finding Out Why a Process Died

When a process vanishes, the kernel and systemd usually leave a note. That night the kernel log gave Advik the answer in seconds. Once the service ran under systemd, `systemctl status` showed the same story.

```bash
journalctl -k --since '02:00' | grep -i 'out of memory'
systemctl status orders-api --no-pager | sed -n '3,4p'
```

```plaintext
Nov 29 02:31:44 orders-01 kernel: Out of memory: Killed process 21877 (node) total-vm:13012340kB, anon-rss:3712004kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:8120kB oom_score_adj:0
     Active: failed (Result: oom-kill) since Sat 2026-11-29 02:31:44 IST; 6min ago
   Main PID: 21877 (code=killed, signal=KILL)
```

These lines are from an Ubuntu 24.04 host; the systemctl part is from a later OOM kill after the move to systemd, and exact wording varies a little between versions. `dmesg -T | grep -i oom` gives the same kernel message. If there is no OOM line, check the app's own logs with `journalctl -u orders-api -n 50` for a crash or a stack trace.

---

## 6. Advik's Monitor Script

Advik's rule after the incident: a machine should notice a problem before a customer does. The fix had two parts. First, the service moved to systemd with `Restart=on-failure`, so a crash restarts it in seconds. Second, a small script now checks it every minute.

![Two rows. Top row from left to right: a black node, systemd timer, every minute. Then process-monitor.sh, which runs as the orders user. Then a yellow node, process found, using pgrep minus o minus f. This flows to the bottom row from left to right: a yellow node, limits and health, RSS, open files and the health endpoint. Then problem, alert through a Slack webhook. Then the black result node, leak caught early.](../images/scripting-process-monitoring/1796034464340-779386722.png)

*A timer runs the checks; the script only speaks up when something is wrong.*

```bash
#!/usr/bin/env bash
set -euo pipefail

name="orders-api"
pattern="node /srv/orders/server.js"
health_url="http://127.0.0.1:3000/health"
max_rss_mb=2048
max_fds=50000
webhook="${SLACK_WEBHOOK_URL:?set SLACK_WEBHOOK_URL}"
host=$(hostname -s)

alert() {
  local msg="[$host] $name: $1"
  echo "$(date -Is) ALERT $msg"
  curl -fsS -m 10 -X POST -H 'Content-Type: application/json' \
    -d "{\"text\":\"$msg\"}" "$webhook" > /dev/null || true
}

pid=$(pgrep -o -f "$pattern" || true)
if [ -z "$pid" ]; then
  alert "process not running"
  exit 2
fi

rss_kb=$(awk '/^VmRSS:/ {print $2}' "/proc/$pid/status")
rss_mb=$((rss_kb / 1024))
fds=$(find "/proc/$pid/fd" -mindepth 1 -maxdepth 1 | wc -l)

if [ "$rss_mb" -gt "$max_rss_mb" ]; then
  alert "RSS ${rss_mb} MB is above ${max_rss_mb} MB"
fi
if [ "$fds" -gt "$max_fds" ]; then
  alert "${fds} open files is above ${max_fds}"
fi
if ! curl -fsS -m 5 -o /dev/null "$health_url"; then
  alert "health check failed on $health_url"
fi

echo "$(date -Is) checked pid=$pid rss_mb=$rss_mb fds=$fds"
```

*/usr/local/bin/process-monitor.sh. It passes shellcheck.*

The webhook URL lives in `/etc/process-monitor.env`, readable only by root and the orders user, never inside the script. Two small units run it every minute.

```plaintext
[Unit]
Description=Check orders-api process health

[Service]
Type=oneshot
User=orders
EnvironmentFile=/etc/process-monitor.env
ExecStart=/usr/local/bin/process-monitor.sh
```

*/etc/systemd/system/process-monitor.service*

```plaintext
[Unit]
Description=Run process-monitor every minute

[Timer]
OnCalendar=minutely

[Install]
WantedBy=timers.target
```

*/etc/systemd/system/process-monitor.timer*

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now process-monitor.timer
journalctl -u process-monitor -n 3 --output=cat
```

```plaintext
2026-11-30T06:51:00+05:30 checked pid=30412 rss_mb=2039 fds=231
2026-11-30T06:52:00+05:30 ALERT [orders-01] orders-api: RSS 2061 MB is above 2048 MB
2026-11-30T06:52:00+05:30 checked pid=30412 rss_mb=2061 fds=231
```

1. **Find the process:** `pgrep -o -f` picks the oldest match, so a short lived child does not confuse the check.
2. **Read real numbers:** RSS from `/proc/PID/status` and the open file count from `/proc/PID/fd`.
3. **Prove it answers:** `curl -fsS -m 5` fails on a timeout or an HTTP error.
4. **Alert, never crash:** `|| true` keeps a Slack outage from breaking the check.
5. **Leave a trail:** every run prints one line, so the journal becomes a cheap memory graph.

> 💡 **What changed**
> 
> When a later release leaked again, the alert fired at 6:52 AM with RSS at 2 GB, hours before the OOM killer would have acted. Advik captured a heap snapshot, the team found the cache and fixed it, and not a single order failed. Same server, same bug type. The difference was that something was watching.

---

## 7. Choosing the Right Tool

| Tool | Best for | Limits |
|---|---|---|
| top, htop | Live debugging on one box | Needs a human looking at it |
| ps, /proc, watch | Quick checks and scripts | No history unless you log it |
| pidstat (sysstat) | Per process CPU, memory and I/O over intervals | Usually needs installing |
| Script plus systemd timer | Small fleets, custom checks, alerts | You maintain thresholds and code |
| Prometheus with node_exporter and process-exporter | Graphs, history, alert rules across many hosts | More moving parts to run |
| CloudWatch agent or Azure Monitor agent | Teams already on that cloud | Cost per metric and vendor lock in |

Most teams end up with both: a metrics stack for history and dashboards, and a few sharp scripts for checks that are specific to one app.

---

## 8. Common Myths

**✅ Pros**

- Reality: a running PID can still be hung; a health check proves it answers.
- Reality: ps %CPU is a lifetime average, so use top or pidstat for current load.
- Reality: a steady climb in RSS matters more than one high reading.
- Reality: alerts must reach a person, or the check is only a log line.

**❌ Cons**

- Myth: if pgrep finds the process, everything is fine.
- Myth: ps shows how much CPU a process is using right now.
- Myth: high memory at one moment means a leak.
- Myth: writing problems to a log file counts as monitoring.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Watching only whether the PID exists | A deadlocked app looks healthy | Add an HTTP or TCP health check |
| Using `pgrep node` | Matches every Node process on the host | Match the full command with `pgrep -f` |
| Putting the webhook URL in the script | The secret ends up in Git | Load it from an env file with tight permissions |
| Alerting on every single spike | People start ignoring alerts | Alert on sustained breaches or clear limits |
| Starting services with nohup | A crash or OOM kill is never recovered | Run them as systemd units with Restart= |

---

## 10. Interview Questions on This Topic

Monitoring questions in SRE and DevOps rounds usually start simple and then turn into an incident story.

| Question | What a strong answer includes |
|---|---|
| How do you find which process uses the most memory? | `top` then M, or `ps aux --sort=-rss \| head`, and reading RES or RSS |
| A service died overnight. How do you find out why? | systemctl status, journalctl -u, kernel log for OOM kills |
| What is the difference between VIRT and RES? | VIRT is mapped address space; RES is physical RAM actually used |
| How do you detect a file descriptor leak? | Count `/proc/PID/fd` over time and compare with the limit |
| Script checks or Prometheus? | Scripts for small or custom checks, a metrics stack for history and fleets |

#### A weak answer and a strong one

> I check the server with top when there is a problem.

> Live debugging uses top or htop, but monitoring means checks that run without me. I watch liveness, a health endpoint, RSS trend and open files, and alert on sustained breaches. After an OOM kill took our orders API down for 47 minutes, I moved it to systemd with Restart=on-failure and added a one minute timer check that later caught the same kind of leak at 2 GB.

The strong answer separates debugging from monitoring, lists concrete signals and shows how an incident changed the setup.

---

## 11. Try This Today

About 25 minutes on WSL, Multipass or a free tier Ubuntu instance.

- **Start a target:** `python3 -m http.server 8000 &` and note the PID.
- **Read its numbers:** `grep VmRSS /proc/PID/status` and count `/proc/PID/fd`.
- **Watch it live:** `top -p PID`, then press M and c.
- **Adapt the script:** point the pattern at `http.server`, the health URL at port 8000, and use a free webhook test site or just echo instead of curl for alerts.
- **Break it:** `kill PID` and run the script again to see the not running alert.

---

## 12. Key Takeaways

- Monitoring means repeated checks that alert a person, not occasional looks at top.
- Every tool reads the same `/proc/PID` data: status for memory, fd for open files, limits for ceilings.
- A PID existing is not health; add a real health check.
- When a process dies, check systemctl status, journalctl and the kernel log for OOM kills.
- A short script on a systemd timer catches leaks hours before users feel them.
- Next up is **Background Jobs**, which covers running commands in the background with &, jobs, fg and bg, and keeping them alive after you log out.
