# journalctl

*Linux › Logging & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-journalctl

Rohan worked as a DevOps engineer at a food delivery startup in Hyderabad. On a Friday at 9:40 PM, right in the dinner rush, the `order-api` service on one of its four EC2 servers started crashing every three minutes. systemd restarted it each time, so the dashboard showed it flickering between up and down, and about one in four orders failed with a 502.

Rohan logged in and went looking for a log file. There was nothing in `/var/log/order-api`, because that folder did not exist. The Node.js app wrote everything to stdout, and nobody on the team knew where stdout went. After 35 minutes of searching, a senior engineer rebooted the server to "clear it up". The crashes came back 20 minutes later, and now even the little evidence that existed was gone, because the server image kept logs only in memory. Roughly 2,100 orders failed that night.

The answer was sitting on that server the whole time. It just needed one tool: `journalctl`.

![Map of this topic. A black header node reads journalctl and points into a dashed box of six parts. What the journal is, one log store for everything. Filter by unit and time, with -u, --since and -f. Output formats such as short-iso, json and cat. Priorities and boots, with -p err and -b -1. Storage and disk limits, persistent storage and vacuum. Interview questions, what they really ask.](../images/linux-journalctl/1796021241604-380415076.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What journalctl Actually Is

> 💡 **In one line**
> 
> journalctl is the command that reads the systemd journal, the single structured log store where systemd-journald collects output from every service, the kernel and system tools, so you can filter it by service, time, priority and boot.

On any machine that boots with systemd (Ubuntu, Debian, RHEL, Rocky Linux, Amazon Linux 2023 and most others), a background service called **systemd-journald** catches log messages from many places and stores them in binary journal files. Every entry carries extra fields: which unit wrote it, the process ID, the user, the boot it belongs to and a priority level.

You never open those files directly. You ask `journalctl`, which knows how to search them. That is why Rohan found no log file: the app's stdout went to the journal, tagged with `_SYSTEMD_UNIT=order-api.service`.

> **Note**
> 
> Many distributions still run rsyslog next to journald, so you may also see text files such as /var/log/syslog. Those are copies forwarded from the journal. Service stdout is reliably found in the journal, so start there.

---

## 2. Where the Logs Come From

![Flow of log messages from top to bottom. Three sources sit in one row: service output on stdout and stderr, syslog() calls from programs like sshd, cron and sudo, and kernel messages such as OOM kills and disk errors. All three flow into systemd-journald, highlighted in yellow, which adds the unit, PID, boot and priority. journald writes to journal files in /var/log/journal or /run/log/journal. At the bottom, journalctl, in black, filters, formats and follows those files.](../images/linux-journalctl/1796021242277-750050476.png)

*Everything ends up in one place, which is why one command can answer most questions.*

- **Service stdout and stderr:** any unit started by systemd has its output captured by default. Your app needs no logging setup at all.
- **syslog() and the journal API:** classic daemons like sshd, cron and sudo log here.
- **Kernel messages:** the same lines you see in `dmesg`, such as the OOM killer and disk errors.
- **Audit and systemd itself:** systemd logs every start, stop, crash and restart of every unit.

---

## 3. Reading Logs for One Service

The flag you will type most is `-u`, short for unit. The outputs below are from an Ubuntu 24.04 server with systemd 255; your hostnames and numbers will differ.

```bash
journalctl -u order-api -n 20 --no-pager
```

*`-u` picks the unit, `-n 20` shows the last 20 lines and `--no-pager` prints straight to the terminal instead of opening less.*

```plaintext
Nov 30 21:41:02 ip-10-0-3-21 node[23817]: GET /orders/99120 200 41ms
Nov 30 21:41:05 ip-10-0-3-21 systemd[1]: order-api.service: A process of this unit has been killed by the OOM killer.
Nov 30 21:41:05 ip-10-0-3-21 systemd[1]: order-api.service: Main process exited, code=killed, status=9/KILL
Nov 30 21:41:05 ip-10-0-3-21 systemd[1]: order-api.service: Failed with result 'oom-kill'.
Nov 30 21:41:05 ip-10-0-3-21 systemd[1]: order-api.service: Consumed 2min 41.112s CPU time.
Nov 30 21:41:10 ip-10-0-3-21 systemd[1]: order-api.service: Scheduled restart job, restart counter is at 7.
Nov 30 21:41:10 ip-10-0-3-21 systemd[1]: Started order-api.service - Order API.
```

Notice that the lines from systemd about the unit appear next to the app's own lines. In five lines this output says the app did not crash by itself. The kernel killed it for using too much memory, and systemd has restarted it seven times.

#### Follow live, like tail -f

```bash
journalctl -u order-api -f
```

*`-f` keeps printing new lines as they arrive. Press Ctrl+C to stop.*

#### Jump to the end inside the pager

```bash
journalctl -u order-api -e
```

*`-e` opens the pager at the newest entries. Add `-r` instead if you want newest first.*

#### Several units at once

```bash
journalctl -u nginx -u order-api --since "10 min ago"
```

*Repeat `-u` to interleave logs from nginx and the app in time order.*

---

## 4. Filtering by Time, Priority and Boot

#### Time windows

```bash
journalctl -u order-api --since "2026-11-30 21:30" --until "2026-11-30 22:00"
journalctl -u order-api --since "1 hour ago"
journalctl --since today
```

*`--since` and `--until` accept full timestamps and phrases like yesterday, today and 1 hour ago.*

#### Priorities

Every entry has a syslog priority from 0 to 7. The `-p` flag shows the level you name and everything more serious.

| Number | Name | Typical example |
|---|---|---|
| 0 | emerg | System is unusable |
| 1 | alert | Action needed right now |
| 2 | crit | Critical hardware or software failure |
| 3 | err | A unit failed, an OOM kill |
| 4 | warning | Disk nearly full, retrying a connection |
| 5 | notice | Normal but worth noting |
| 6 | info | Routine messages, default for service stdout |
| 7 | debug | Very detailed developer output |

```bash
journalctl -p err -b --no-pager
```

*All errors and worse since the current boot, from every unit.*

One catch: plain stdout and stderr from a service land at priority 6 (info) by default. So `-u order-api -p err` may hide the app's own error lines unless it prefixes them with a level like `<3>` or logs through the journal API. The systemd lines about failures are logged at higher priorities, so they still show up.

#### Boots

```bash
journalctl --list-boots
journalctl -u order-api -b -1 -n 50
```

*`-b` alone means the current boot. `-b -1` means the boot before it, which is exactly what you need after someone reboots a broken server.*

```plaintext
IDX BOOT ID                          FIRST ENTRY                 LAST ENTRY
 -1 6c1f0a9e2b7d4c31a8e5f04b9d2e7a16 Fri 2026-11-27 10:02:44 IST Mon 2026-11-30 22:16:31 IST
  0 e4a93b07c58f4f6d9b1a2c3d4e5f6a70 Mon 2026-11-30 22:17:09 IST Mon 2026-11-30 22:41:58 IST
```

#### Kernel messages and grep

```bash
journalctl -k -b --no-pager | grep -i "out of memory"
journalctl -u order-api -g "timeout" --since today
```

*`-k` shows kernel messages only. `-g` filters by a pattern; an all lowercase pattern matches without caring about case.*

```plaintext
Nov 30 21:41:05 ip-10-0-3-21 kernel: Out of memory: Killed process 23817 (node) total-vm:22183052kB, anon-rss:3512340kB, file-rss:0kB, shmem-rss:0kB, UID:998 pgtables:8212kB oom_score_adj:0
```

---

## 5. Output Formats and Fields

The default format looks like classic syslog. For scripts and tickets, other formats work better.

| Flag | What you get | Use it when |
|---|---|---|
| -o short-iso | ISO 8601 timestamps with time zone | Comparing times across servers |
| -o cat | Only the message text | Piping clean lines into grep or a file |
| -o json | One JSON object per line | Feeding logs to jq or a script |
| -o json-pretty | Indented JSON with every field | Seeing which fields exist |
| -o verbose | Every field in key=value form | Debugging odd entries |
| -x | Adds help text from the message catalog | Reading unfamiliar systemd messages |

```bash
journalctl -u order-api -n 1 -o json-pretty
```

```plaintext
{
        "_SYSTEMD_UNIT" : "order-api.service",
        "PRIORITY" : "6",
        "_PID" : "23817",
        "_COMM" : "node",
        "_TRANSPORT" : "stdout",
        "_BOOT_ID" : "6c1f0a9e2b7d4c31a8e5f04b9d2e7a16",
        "_HOSTNAME" : "ip-10-0-3-21",
        "__REALTIME_TIMESTAMP" : "1796055062418233",
        "MESSAGE" : "GET /orders/99120 200 41ms"
}
```

*Trimmed output; the real entry has a few more fields.*

Those field names can be used as filters directly. `journalctl _PID=23817` shows one process, and `journalctl _COMM=sshd --since today` shows every sshd line today.

---

## 6. Storage, Disk Usage and Retention

This is what bit Rohan's team. journald stores logs in one of two places.

- **/run/log/journal:** lives in RAM. Fast, but everything vanishes on reboot. This is volatile storage.
- **/var/log/journal:** lives on disk and survives reboots. This is persistent storage.

The setting is `Storage=` in journald.conf. The default, `auto`, writes to disk only if `/var/log/journal` exists. Ubuntu creates that folder out of the box, but a custom golden image can easily remove it or set `Storage=volatile` to save space, which is what had happened at Rohan's company. Put your change in a drop-in file instead of editing the main file.

```plaintext
[Journal]
Storage=persistent
SystemMaxUse=2G
MaxRetentionSec=1month
```

*Save as /etc/systemd/journald.conf.d/50-persistent.conf. SystemMaxUse caps disk use; without it the default is 10% of the file system, capped at 4G.*

```bash
sudo systemctl restart systemd-journald
journalctl --disk-usage
sudo journalctl --vacuum-size=1G
```

*Restart journald to apply the change, check usage, then shrink old archived files down to 1G.*

```plaintext
Archived and active journals take up 3.6G in the file system.
Vacuuming done, freed 2.6G of archived journals from /var/log/journal/3f9c1d2e8a7b4c6d9e0f1a2b3c4d5e6f.
```

Vacuuming only removes archived files, never the one being written right now. Use `--vacuum-time=2weeks` to drop by age instead of size.

> **Note**
> 
> Reading the full journal needs sudo or membership in the systemd-journal group. On Ubuntu, members of adm can read it too. Without that, a normal user only sees their own entries.

---

## 7. Rohan's Incident, Replayed Properly

Two weeks later the same service misbehaved after a release. This time the team had persistent journals and a short runbook. The whole diagnosis took six minutes.

![Incident flow in two rows. First row, left to right: is it alive, checked with systemctl status. Then unit logs with journalctl -u app -b. Then only problems, add -p warning, highlighted in yellow. Second row: kernel side with journalctl -k, highlighted in yellow, leading to the root cause with timestamps as proof, in black.](../images/linux-journalctl/1796021242967-382097810.png)

*The order Rohan now follows on every service incident.*

1. **Check state:** `systemctl status order-api` shows the restart counter and the last 10 journal lines.
2. **Read the unit's story:** `journalctl -u order-api -b --since "30 min ago"` shows each start, kill and restart.
3. **Cut the noise:** add `-p warning` to see only the failures systemd logged.
4. **Ask the kernel:** `journalctl -k -b | grep -i "out of memory"` confirms OOM kills with the PID and memory size.
5. **Check older boots if needed:** `-b -1` still works because logs are on disk now.
6. **Fix and prove it:** roll back the release, then `journalctl -u order-api -f` shows clean requests and no new restarts.

Rohan also saved the checks as a small script so anyone on call can run them in one go.

```bash
#!/usr/bin/env bash
set -euo pipefail

unit="${1:?usage: crash-report.sh <unit> [since]}"
since="${2:-1 hour ago}"

echo "== Starts, stops and failures for ${unit} since ${since} =="
journalctl -u "$unit" --since "$since" --no-pager -o short-iso \
  | grep -Ei "started|stopped|failed|main process exited|oom" || true

echo "== Priority err and worse =="
journalctl -u "$unit" --since "$since" -p err --no-pager -o short-iso || true

echo "== Kernel OOM kills =="
journalctl -k --since "$since" --no-pager -o short-iso | grep -i "out of memory" || true
```

*crash-report.sh, run as `sudo ./crash-report.sh order-api "30 min ago"`. It passes shellcheck.*

> 💡 **What changed**
> 
> The server, the app and the bug were the same kind as before. What changed was that logs survived a reboot and the team knew to ask the journal by unit, by boot and by priority instead of hunting for a text file that never existed.

The memory leak came from a new image resizing feature. The team fixed it, added `MemoryMax=` to the unit so a leak cannot starve the whole server, and the next Friday dinner rush went through with zero failed orders.

---

## 8. Common Myths

**✅ Pros**

- Reality: service stdout goes to the journal automatically, so no log file is needed.
- Reality: journald caps its disk use, by default 10% of the file system up to 4G.
- Reality: logs survive reboots when storage is persistent, the default on Ubuntu.
- Reality: -o json and -o cat give clean text that grep and jq handle easily.

**❌ Cons**

- Myth: if an app has no log file, it has no logs.
- Myth: the journal will keep growing until it fills the disk.
- Myth: journal logs are always lost when the server reboots.
- Myth: binary journal files cannot be used with normal Linux tools.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebooting before reading logs | With volatile storage the evidence is gone | Read journalctl -u and -k first, then reboot if needed |
| Running journalctl with no filters | Millions of lines in a pager, nothing useful | Always add -u, --since or -b |
| Using -p err on app stdout only | App errors logged at info are hidden | Read the unit without -p, then narrow down |
| Deleting files in /var/log/journal by hand | journald can lose track of files and space | Use --vacuum-size or --vacuum-time |
| Forgetting sudo | You only see your own user's entries | Use sudo or join the systemd-journal group |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do logs of a systemd service go? | stdout and stderr are captured by journald, read with journalctl -u |
| How do you see logs from before a reboot? | Persistent storage in /var/log/journal, then journalctl -b -1 |
| How do you stop the journal filling the disk? | SystemMaxUse in a drop-in, --vacuum-size and --vacuum-time |
| How do you find why a service keeps restarting? | journalctl -u with --since, look for exit codes and OOM, check -k |
| How do you send journal logs to a tool? | -o json for scripts, or forward with rsyslog or an agent |

#### A weak answer and a strong one

> I use journalctl to see the logs of the system.

> journalctl reads the systemd journal, where journald collects service stdout, syslog messages and kernel logs with fields like unit, PID and boot ID. For a restarting service I run journalctl -u with --since, look at the exit status systemd logged, then check -k for OOM kills. I make storage persistent so -b -1 works after a reboot, and cap it with SystemMaxUse. That is how I found a memory leak behind a crash loop in six minutes.

The strong answer explains what the journal is, gives a real order of commands and ends with a result the interviewer can ask about.

---

## 11. Try This Today

You need any Ubuntu machine: WSL on Windows, a Multipass VM on a Mac or a free tier EC2 instance. It takes about 20 minutes.

- **Make a noisy service:** run `sudo systemd-run --unit=demo bash -c 'while true; do echo hello from demo; sleep 2; done'`.
- **Read it:** `journalctl -u demo -f`, then stop with Ctrl+C.
- **Try formats:** `journalctl -u demo -n 3 -o json-pretty` and `-o cat`.
- **Look at storage:** `journalctl --disk-usage` and `ls /var/log/journal`.
- **Check boots:** `journalctl --list-boots`, then reboot the VM and read `journalctl -b -1 -n 20`.
- **Clean up:** `sudo systemctl stop demo`.

---

## 12. Key Takeaways

- journalctl reads the systemd journal, which collects service output, syslog messages and kernel logs in one place.
- -u picks a unit, --since and --until pick a window, -f follows, -b picks a boot and -k shows the kernel.
- -p filters by priority, but plain service stdout is logged at info by default.
- Make storage persistent and cap it with SystemMaxUse so logs survive reboots without filling the disk.
- Read the logs before you reboot. A reboot is not a diagnosis.
- Next up is **Service States**, which explains what active, inactive, failed and activating really mean when systemctl reports them.
