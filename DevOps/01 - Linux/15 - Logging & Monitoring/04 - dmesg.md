# dmesg

*Linux › Logging & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-dmesg

Kiara was a platform engineer at a grocery delivery startup in Pune. The orders service, a Java app, ran on four EC2 servers with 16 GiB of RAM each. For two weeks it had been dying at random, usually between 8 PM and 10 PM, the busiest window of the day. systemd restarted it within 10 seconds, but each crash dropped around 180 checkouts. Finance put the loss at about ₹2.6 lakh a night.

The strange part was the application log. It simply stopped, sometimes in the middle of a line. No exception, no stack trace, no shutdown message. The developers blamed the network, then the database driver, then a library upgrade. Kiara spent evenings reading Java logs that had nothing to say, because the thing that killed the process was not Java at all. The answer was sitting in the kernel's own log, one command away.

![Map of this topic. A black header node labelled dmesg points to a dashed box with six parts in two rows. The ring buffer, where kernel messages live. Core flags, minus T, minus l, minus w and minus H. dmesg versus journalctl, which log to read. Messages that matter, OOM, segfault and I/O errors. Kiara at work, the silent Java crash. Interview questions, what they really ask, shown in grey.](../images/linux-dmesg/1796022470215-869015420.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What dmesg Actually Is

> 💡 **In one line**
> 
> dmesg prints the kernel's message buffer, the log where the Linux kernel itself writes what it sees: hardware found at boot, driver problems, disk errors, crashed programs and processes it killed to save memory.

Most logs you read are written by applications. nginx writes access logs, your Java service writes its own log, systemd collects service output. The kernel is different. It sits underneath everything, and when it has something to say, it writes into a small in memory area called the **kernel ring buffer**. The `dmesg` command, part of the util-linux package on every major distribution, reads that buffer and prints it.

Some events are only visible from the kernel's side. When the kernel kills your process for using too much memory, the process gets SIGKILL and cannot log anything. When a disk fails, your app sees a failed write but not the reason. dmesg shows those reasons.

---

## 2. How Kernel Messages Reach You

Inside the kernel, code calls a function named `printk()` to log a message, similar to how your app calls a logger. Every message carries a log level and a timestamp counted in seconds since boot.

![Flow of a kernel message. At the top, kernel code such as drivers, the OOM killer and ext4 calls printk, which writes one message into the ring buffer, highlighted in yellow, which has a fixed size and drops the oldest messages. From the ring buffer three readers branch out: dmesg, in black, reads it through /dev/kmsg. systemd-journald stores it so journalctl minus k can show it. rsyslog writes it to /var/log/kern.log.](../images/linux-dmesg/1796022471002-120609852.png)

*One buffer, three common ways to read it.*

- **Fixed size:** the buffer size is set when the kernel is built, commonly a few hundred kilobytes, and can be raised with the `log_buf_len` boot parameter. When it fills up, the oldest messages are overwritten.
- **In memory only:** the buffer starts empty on every boot. If you need messages from before a reboot, read them from the journal or `/var/log/kern.log`, not from dmesg.
- **Seconds since boot:** the number in square brackets, such as `[86311.552104]`, is time since the machine started, not the clock time.

---

## 3. The Flags You Use Every Day

Plain `dmesg` prints thousands of lines, most of them from boot. The flags below make it useful. The outputs in this section are from an Ubuntu 24.04 server on AWS; your numbers will differ.

#### Permission first

```bash
dmesg | tail -3
sysctl kernel.dmesg_restrict
```

*On Ubuntu and many other distributions, normal users cannot read the kernel buffer.*

```plaintext
dmesg: read kernel buffer failed: Operation not permitted
kernel.dmesg_restrict = 1
```

With `kernel.dmesg_restrict = 1`, reading the buffer needs root or the CAP_SYSLOG capability, so use `sudo dmesg`. Keep this setting on production servers, because kernel messages can reveal memory addresses that help attackers.

#### Human readable time

```bash
sudo dmesg -T | tail -3
```

*`-T` (or `--ctime`) converts seconds since boot into wall clock time.*

```plaintext
[Sat Nov 29 21:42:10 2026] ena 0000:00:05.0 ens5: Link is up
[Sat Nov 29 21:47:33 2026] audit: type=1400 audit(1795970253.418:91): apparmor="DENIED" operation="open" profile="snap.amazon-ssm-agent.amazon-ssm-agent" name="/proc/2201/environ" pid=1188 comm="ssm-agent-worke"
[Sat Nov 29 21:55:08 2026] Out of memory: Killed process 2314 (java) total-vm:21474836kB, anon-rss:15204712kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:31200kB oom_score_adj:0
```

> **Note**
> 
> The -T time is estimated from the boot time and can drift after suspend and resume. For exact ordering against other logs, `--time-format iso` prints full ISO timestamps.

#### Only the serious messages

```bash
sudo dmesg -T -l err,crit,alert,emerg
```

*`-l` (or `--level`) filters by log level. This hides the thousands of info lines from boot.*

#### Watch live

```bash
sudo dmesg -wT
```

*`-w` (or `--follow`) waits for new messages, like `tail -f`. Press Ctrl+C to stop.*

#### Show the level and facility

```bash
sudo dmesg -x | tail -2
```

*`-x` (or `--decode`) adds the facility and level to each line.*

```plaintext
kern  :info  : [ 4.913402] EXT4-fs (nvme1n1): mounted filesystem with ordered data mode. Quota mode: none.
kern  :err   : [86311.552104] Out of memory: Killed process 2314 (java) total-vm:21474836kB, anon-rss:15204712kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:31200kB oom_score_adj:0
```

| Flag | Long form | What it does |
|---|---|---|
| -T | --ctime | Wall clock timestamps instead of seconds since boot |
| -H | --human | Pager, colours and relative times for reading by eye |
| -w | --follow | Keep printing new messages as they arrive |
| -l err,warn | --level | Only show the listed log levels |
| -x | --decode | Print facility and level on every line |
| -k | --kernel | Only kernel messages, not ones written from user space |
| -c / -C | --read-clear / --clear | Read and then clear, or just clear the buffer (root only) |

---

## 4. Kernel Log Levels

Every kernel message has one of eight levels. Lower numbers are more serious.

| Level | Name | Typical example |
|---|---|---|
| 0 | emerg | System is unusable, kernel panic is close |
| 1 | alert | Action needed immediately |
| 2 | crit | Critical hardware or software failure |
| 3 | err | Disk I/O errors, OOM kills, file system errors |
| 4 | warn | Hung tasks, CPU soft lockups, driver warnings |
| 5 | notice | Normal but worth noting events |
| 6 | info | Link up, device found, file system mounted |
| 7 | debug | Very detailed driver output, usually hidden |

In an incident, start with `-l err,warn`. If that is quiet, widen to everything and use grep.

---

## 5. The Messages That Matter in Incidents

You do not need to understand every kernel line. You need to recognise a handful of patterns that explain production failures.

![Triage flow. A black node says the process died and the app log is silent. It points to searching kernel messages with sudo dmesg minus T piped to grep. That search leads to three outcomes: Killed process, highlighted in yellow, meaning an OOM kill so fix memory sizing. segfault at, meaning a bug in the app or a library. I/O error, meaning the disk or volume is failing.](../images/linux-dmesg/1796022471716-554451620.png)

*Three patterns explain most silent process deaths.*

#### The OOM killer

```plaintext
[Sat Nov 29 21:55:08 2026] java invoked oom-killer: gfp_mask=0x140cca(GFP_HIGHUSER_MOVABLE|__GFP_COMP), order=0, oom_score_adj=0
[Sat Nov 29 21:55:08 2026] oom-kill:constraint=CONSTRAINT_NONE,nodemask=(null),cpuset=/,mems_allowed=0,global_oom,task_memcg=/system.slice/orders.service,task=java,pid=2314,uid=1001
[Sat Nov 29 21:55:08 2026] Out of memory: Killed process 2314 (java) total-vm:21474836kB, anon-rss:15204712kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:31200kB oom_score_adj:0
```

*The whole server ran out of memory and the kernel chose java as the victim. anon-rss shows it held about 14.5 GiB.*

If a cgroup limit was hit instead, for example a container or a systemd unit with `MemoryMax`, the line starts with `Memory cgroup out of memory`. That tells you the server had free RAM but the service hit its own limit.

#### Segmentation faults

```plaintext
[Sat Nov 29 18:02:41 2026] python3[4122]: segfault at 0 ip 00007f3c9a2b1d40 sp 00007ffd6e1c9a08 error 4 in libc.so.6[7f3c9a228000+195000]
```

*A program read memory address 0. The library name points you to where the crash happened.*

#### Disk and file system trouble

```plaintext
[Sat Nov 29 03:14:22 2026] I/O error, dev nvme1n1, sector 41943552 op 0x1:(WRITE) flags 0x800 phys_seg 1 prio class 2
[Sat Nov 29 03:14:22 2026] EXT4-fs error (device nvme1n1): ext4_journal_check_start:83: comm java: Detected aborted journal
[Sat Nov 29 03:14:22 2026] EXT4-fs (nvme1n1): Remounting filesystem read-only
```

*When ext4 sees serious errors it often remounts the disk read only. Every write from your app then fails.*

#### Other lines worth knowing

| Pattern to grep | What it usually means |
|---|---|
| blocked for more than 120 seconds | A task is stuck waiting, often on slow or failing storage |
| nf_conntrack: table full, dropping packet | Connection tracking table is full, new connections are dropped |
| Link is Down | A network interface lost its link |
| soft lockup | A CPU was stuck in kernel code for many seconds |
| Memory cgroup out of memory | A container or service hit its own memory limit |

---

## 6. dmesg, journalctl -k and kern.log

The same kernel messages can be read in three places. Pick based on what you need.

|  | dmesg | journalctl -k | /var/log/kern.log |
|---|---|---|---|
| Source | Live ring buffer | systemd journal | Written by rsyslog |
| Survives reboot | No | Yes, if the journal is persistent | Yes, until log rotation |
| Previous boot | Not possible | journalctl -k -b -1 | Search by date |
| Time filtering | Basic | --since "1 hour ago" | grep on dates |
| Where you find it | Every Linux system | Every systemd distribution | Ubuntu and Debian; RHEL uses /var/log/messages |

A good habit: `sudo dmesg -T` for a fast live look, and `journalctl -k -b -1` when the server rebooted and you need to know why.

---

## 7. Kiara's Crash, Replayed Properly

Here is how the same evening goes once Kiara looks in the right place. It takes about ten minutes.

1. **Check the unit:** `systemctl status orders` shows *Failed with result 'oom-kill'* from the last crash.
2. **Confirm in the kernel log:** `sudo dmesg -T | grep -iE 'killed process|out of memory'` shows java killed at 21:55 with about 14.5 GiB resident.
3. **Find the cause:** the JVM ran with `-Xmx14g` on a 16 GiB server, and a log shipping agent grew to 1.5 GiB at peak. Together they exhausted RAM.
4. **Fix the sizing:** lower the heap to `-Xmx10g` and cap the agent with `MemoryMax=1G` in its systemd unit, so it alone is killed if it misbehaves.
5. **Alert on it:** add a small check that reports any OOM kill in the last hour to the monitoring system.
6. **Verify:** a week of peak hours with no restarts and no dropped checkouts.

```bash
sudo journalctl -u orders --since today --no-pager | tail -3
```

*The service log written by systemd for the crash.*

```plaintext
Nov 29 21:55:08 ip-10-0-3-21 systemd[1]: orders.service: A process of this unit has been killed by the OOM killer.
Nov 29 21:55:08 ip-10-0-3-21 systemd[1]: orders.service: Main process exited, code=killed, status=9/KILL
Nov 29 21:55:08 ip-10-0-3-21 systemd[1]: orders.service: Failed with result 'oom-kill'.
```

```bash
#!/usr/bin/env bash
set -euo pipefail

count=$(journalctl -k --since "1 hour ago" --no-pager | grep -c "Out of memory: Killed process" || true)

if [ "$count" -gt 0 ]; then
  echo "CRITICAL: $count OOM kills in the last hour on $(hostname)"
  exit 2
fi

echo "OK: no OOM kills in the last hour"
```

*check-oom.sh: exit code 2 means critical, which most monitoring agents understand. It reads the journal so it still works after the ring buffer wraps.*

> 💡 **What changed**
> 
> Kiara did not need a new tool. The kernel had been recording every kill for two weeks. The change was the habit: when a process dies with nothing in its own log, ask the kernel next.

The orders service has not been OOM killed since. The ₹2.6 lakh a night stopped leaking, and the check now runs on all four servers every five minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: dmesg is useful long after boot, because OOM kills, disk errors and crashes are logged at runtime.
- Reality: the ring buffer is cleared on every boot, so old messages live in the journal or kern.log.
- Reality: a process killed by the OOM killer gets SIGKILL and cannot write a last log line.
- Reality: -T times are estimates on machines that suspend, so use journal timestamps for exact ordering.

**❌ Cons**

- Myth: dmesg only shows boot messages and is useless later.
- Myth: dmesg shows everything since the server was built.
- Myth: if the app crashed, its own log will always say why.
- Myth: dmesg -T timestamps are always exact.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only the app log | Kernel kills and disk errors stay invisible | Check dmesg when a process dies silently |
| Running dmesg -c while debugging | The buffer is cleared and evidence is gone for everyone | Read with dmesg; never clear on shared servers |
| Setting dmesg_restrict to 0 | Any user can read kernel addresses and hardware details | Use sudo dmesg and keep the restriction |
| Using dmesg after a reboot | The messages you need are already gone | Use journalctl -k -b -1 or kern.log |
| Reading seconds since boot as clock time | Wrong correlation with app logs | Use -T or --time-format iso |

---

## 10. Interview Questions on This Topic

dmesg comes up in Linux and SRE rounds, usually inside a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| What does dmesg show? | The kernel ring buffer: boot, drivers, hardware, OOM kills, segfaults, I/O errors |
| A process vanished with no log. What do you check? | systemctl status, then dmesg or journalctl -k for OOM or segfault lines |
| How do you tell a cgroup OOM from a system OOM? | Memory cgroup out of memory versus Out of memory, plus the task_memcg field |
| Why does dmesg say Operation not permitted? | kernel.dmesg_restrict = 1, needs root or CAP_SYSLOG |
| How do you see kernel messages from before a reboot? | journalctl -k -b -1 with a persistent journal, or kern.log |

#### A weak answer and a strong one

> dmesg shows system logs. I use it to check errors.

> dmesg reads the kernel ring buffer, so it shows what the kernel saw: hardware, drivers, OOM kills, segfaults and disk errors. It is in memory and resets on boot, so for older events I use journalctl -k with -b -1. On one project a Java service kept dying with no stack trace, and dmesg -T showed the OOM killer taking it at peak. We fixed the heap size and added an alert on OOM kills.

The strong answer covers the source, the limits of the buffer, what to do after a reboot and a real case.

---

## 11. Try This Today

Use a free lab: WSL on Windows, Multipass on a Mac, or a free tier Ubuntu instance. Do not run this on a shared or production server.

- **Look around:** run `sudo dmesg -T | head -20` and find the kernel version line and your disk being detected.
- **Write your own message:** in one terminal run `sudo dmesg -wT`, in another run `echo "hello from my lab" | sudo tee /dev/kmsg` and watch it appear.
- **Cause a safe OOM kill:** run `sudo systemd-run --scope -p MemoryMax=100M -p MemorySwapMax=0 python3 -c 'a = b"x" * 300_000_000'`. The cgroup limit stops it, not the whole machine.
- **Find the evidence:** run `sudo dmesg -T | grep -i 'memory cgroup out of memory'` and read the line about python3.
- **Compare:** run `journalctl -k --since "10 minutes ago"` and confirm it shows the same message.

---

## 12. Key Takeaways

- dmesg reads the kernel ring buffer, the log the kernel itself writes.
- The buffer is small, in memory and reset on boot; use journalctl -k -b -1 for earlier boots.
- Use sudo dmesg -T for clock times, -l err,warn for serious lines and -w to follow.
- OOM kills, segfaults, I/O errors and read only remounts all show up here first.
- When a process dies with nothing in its own log, the kernel log is the next place to look.
- Next up is **System Monitoring Tools (top, vmstat, iostat)**, which shows how to watch CPU, memory and disk pressure live so you can catch trouble before the kernel has to step in.
