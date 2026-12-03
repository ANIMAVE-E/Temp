# System Monitoring Tools (top, vmstat, iostat)

*Linux › Logging & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-system-monitoring-tools-top-vmstat-iostat

Krishna was the only DevOps engineer at a stock broking startup in Mumbai. Every trading day at 9:15 AM, when the market opened, the order history API slowed from about 80 ms to 2.4 seconds. It lasted around 15 minutes, then quietly recovered. About 60,000 users opened the app in that window, and support received a few hundred complaints a week about frozen screens.

The developers checked the CloudWatch CPU graph for the PostgreSQL server, saw it sitting near 17%, and declared the database innocent. They added two more API servers, which cost ₹38,000 a month and changed nothing. Krishna had a feeling the CPU graph was hiding something. The real story was in three small commands that ship with almost every Linux server: `top`, `vmstat` and `iostat`.

![Map of this topic. A black header node labelled System Monitoring Tools, top, vmstat, iostat, points to a dashed box with six parts in two rows. The numbers, /proc counters. top, load and CPU states. vmstat, queue, swap and wa. iostat, per disk latency. Krishna at work, 9:15 AM slowdown. Interview questions, what they ask, shown in grey.](../images/linux-system-monitoring-tools-top-vmstat-iostat/1796022646801-343122459.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What These Tools Are For

> 💡 **In one line**
> 
> top, vmstat and iostat are command line tools that sample kernel counters at a fixed interval and show, in plain numbers, whether the CPU, memory or disks of a Linux server are the bottleneck right now.

Each tool answers a different question. `top` shows the whole system and the busiest processes. `vmstat` prints one compact line per interval covering CPU, memory, swap and I/O, which makes trends easy to spot. `iostat` zooms into each disk and tells you how many requests it handles and how long each one waits.

`top` and `vmstat` come from the procps-ng package and are installed by default. `iostat` comes from the **sysstat** package, which also brings `mpstat`, `pidstat` and `sar`.

```bash
sudo apt install sysstat
sudo dnf install sysstat
```

*Use apt on Ubuntu and Debian, dnf on RHEL, Rocky, Fedora and Amazon Linux 2023.*

---

## 2. Where the Numbers Come From

None of these tools measure anything themselves. The kernel keeps running counters in `/proc`: CPU time per state, memory pages, disk requests completed. A tool reads the counters, waits, reads them again and divides the difference by the time in between.

![How the tools produce numbers. Three white nodes at the top: /proc/stat with CPU time counters, /proc/meminfo with memory and swap, and /proc/diskstats with I/O counters per disk. All three feed a yellow node, tool reads twice N seconds apart, which leads to a yellow node, difference over interval becomes a rate per second. The last node, in black, says top, vmstat and iostat print the last interval.](../images/linux-system-monitoring-tools-top-vmstat-iostat/1796022648709-979932670.png)

*Every rate you see is a difference between two readings of kernel counters.*

> **Note**
> 
> Without an interval, vmstat and iostat print averages since boot, which hide short spikes. The first line of `vmstat 2 5` and the first report of `iostat -x 2` are also since boot. Ignore them, or use `iostat -y` to skip that first report.

---

## 3. top: The First Look

You met `top` in its own lesson, so here is only what matters for triage. This is the summary Krishna captured at 9:17 AM on the database server, an `r6i.xlarge` with 4 vCPUs and 32 GiB of RAM running Ubuntu 22.04. Your numbers will differ.

```bash
top -b -n 1 | head -5
```

*`-b` is batch mode and `-n 1` takes one update, handy for saving evidence.*

```plaintext
top - 09:17:42 up 41 days,  3:12,  1 user,  load average: 17.84, 12.31, 6.02
Tasks: 212 total,   2 running, 210 sleeping,   0 stopped,   0 zombie
%Cpu(s): 11.8 us,  4.6 sy,  0.0 ni, 21.5 id, 61.7 wa,  0.0 hi,  0.4 si,  0.0 st
MiB Mem :  31808.6 total,    776.2 free,   6890.4 used,  24142.0 buff/cache
MiB Swap:      0.0 total,      0.0 free,      0.0 used.  24918.2 avail Mem
```

Two things jump out. The load average is 17.84 on only 4 CPUs, yet the CPU is mostly idle or waiting. And **wa**, time the CPU sat idle waiting for I/O, is 61.7%. On Linux, load average counts tasks stuck in uninterruptible disk waits (state D) as well as running ones. High load with low CPU use points at storage, not compute.

---

## 4. vmstat: One Line per Interval

```bash
vmstat 2 5
```

*Print a report every 2 seconds, 5 times. Add `-w` for wider columns or `-S M` for megabytes.*

```plaintext
procs -----------memory---------- ---swap-- -----io---- -system-- ------cpu-----
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st
 2  0      0 812344  91232 24310112    0    0   310   420  980 1650  9  3 86  2  0
 1 14      0 798120  91240 24318804    0    0 23880  1840 6120 9870 12  5 22 61  0
 2 16      0 796552  91240 24320410    0    0 24012  1912 6230 9944 11  5 21 63  0
 1 15      0 795904  91248 24321388    0    0 23944  1760 6088 9811 12  4 22 62  0
 3 13      0 795112  91248 24322100    0    0 24100  1880 6175 9902 12  5 21 62  0
```

*The first line is the average since boot. The real story starts on line two.*

| Column | Meaning | Worry when |
|---|---|---|
| r | Tasks running or waiting for a CPU | Often above the vCPU count |
| b | Tasks blocked in uninterruptible I/O | Above 0 for many intervals |
| swpd, si, so | Swap used, swapped in and out per second | si and so keep showing non zero values |
| free, buff, cache | Memory in KiB | Rarely alone; check avail in free -h |
| bi, bo | Blocks read from and written to disks per second (1 KiB each) | Flat at one value while latency rises |
| in, cs | Interrupts and context switches per second | Sudden jumps compared to normal |
| us, sy, id, wa, st | CPU time split, same as top | wa high means disks, st high means a busy host |

Krishna's vmstat tells a clear story: `b` jumps from 0 to about 15, `wa` sits above 60, swap is unused, and reads (`bi`) stay oddly flat near 24,000 KiB per second. Fifteen queries are stuck waiting on the disk, and the disk refuses to go faster.

---

## 5. iostat: Per Disk Detail

```bash
iostat -dxy nvme1n1 5 1
```

*`-d` disk report only, `-x` extended columns, `-y` skip the since boot report, then device, interval and count.*

```plaintext
Linux 5.15.0-1072-aws (db-prod-1) 	11/28/2026 	_x86_64_	(4 CPU)

Device            r/s     rkB/s   rrqm/s  %rrqm r_await rareq-sz     w/s     wkB/s   wrqm/s  %wrqm w_await wareq-sz     d/s     dkB/s   drqm/s  %drqm d_await dareq-sz     f/s f_await  aqu-sz  %util
nvme1n1       1496.20  23939.20     0.00   0.00   38.41    16.00   41.40   1872.00     6.20  13.02   12.85    45.22    0.00      0.00     0.00   0.00    0.00     0.00    3.80    1.05   58.02  99.84
```

*Output from sysstat 12.5 on Ubuntu 22.04. Older versions show fewer columns.*

| Column | What it tells you | Krishna's value |
|---|---|---|
| r/s, w/s | Read and write requests per second (IOPS) | 1496 reads, stuck near 1500 |
| rkB/s, wkB/s | Throughput in KiB per second | About 23 MiB/s of reads |
| r_await, w_await | Average time per request in ms, including queueing | 38 ms per read |
| aqu-sz | Average number of requests waiting in the queue | 58 |
| %util | Share of time the device had at least one request | 99.84 |

A healthy EBS SSD volume usually answers reads in about a millisecond. Here every read waits 38 ms because 58 requests queue behind a limit of roughly 1,500 IOPS. That number was not random. The data volume was a 500 GB **gp2** volume, whose baseline is 3 IOPS per GB, so 1,500 IOPS. At market open, its burst credits ran out and the volume dropped back to baseline.

> 💡 **Read %util carefully**
> 
> %util near 100 means the disk was busy all the time, not that it was full. SSDs and cloud volumes serve many requests in parallel, so a device can show 100% and still have room. Always judge a disk by await and aqu-sz together with %util.

---

## 6. Which Tool for Which Question

| Question | Tool | Command |
|---|---|---|
| Which process is eating CPU or memory? | top | top, then P or M to sort |
| Is the system CPU bound, I/O bound or swapping? | vmstat | vmstat 2 5 |
| Which disk is slow, and how slow? | iostat | iostat -xz 2 |
| Is one CPU core pegged while others idle? | mpstat | mpstat -P ALL 2 |
| Which process is doing the disk I/O? | pidstat | pidstat -d 2 |
| What happened at 3 AM yesterday? | sar | sar -d -f /var/log/sysstat/saDD |

For `sar` history, the sysstat collector must be enabled. On Ubuntu, set `ENABLED="true"` in `/etc/default/sysstat` and start `sysstat.service`; data then lands in `/var/log/sysstat` (RHEL uses `/var/log/sa`).

![Triage order. A black node, server feels slow, check top first, leads to vmstat 2 5, looking at r, b, si, so and wa. From there three outcomes branch out. High us or sy means CPU bound, so find the process. High wa and high b, highlighted in yellow, means go to iostat minus xz for each disk. si and so above zero means memory pressure and swapping.](../images/linux-system-monitoring-tools-top-vmstat-iostat/1796022649508-361801498.png)

*vmstat decides which direction to dig in next.*

---

## 7. Krishna's Morning, Replayed Properly

Here is how the investigation goes with the right tools, and how the fix stuck.

1. **Save evidence:** at 9:16 AM run a snapshot script so the numbers survive after the spike ends.
2. **Read top:** load 17.84 on 4 vCPUs, wa at 61.7%, plenty of available memory. Not CPU, not RAM.
3. **Confirm with vmstat:** `b` near 15 and no swapping. Tasks are blocked on disk.
4. **Find the disk:** `iostat -xz` shows nvme1n1 flat at 1,500 reads per second with 38 ms r_await.
5. **Find the cause:** the 500 GB gp2 volume has a 1,500 IOPS baseline, and its CloudWatch BurstBalance hit zero at 9:15.
6. **Fix it:** change the volume to gp3 with 6,000 provisioned IOPS using Elastic Volumes, with no downtime, and remove the two extra API servers.

```bash
#!/usr/bin/env bash
set -euo pipefail

out="/var/tmp/perf-$(date +%Y%m%d-%H%M%S).txt"

{
  echo "== uptime =="
  uptime
  echo "== top =="
  top -b -n 1 | head -20
  echo "== vmstat =="
  vmstat 2 5
  echo "== iostat =="
  iostat -xzy 2 3
} > "$out" 2>&1

echo "saved $out"
```

*perf-snapshot.sh: about 10 seconds of evidence in one file, safe to run during an incident.*

```bash
iostat -dxy nvme1n1 5 1
```

*The same check the next morning at 9:17 AM, after the move to gp3.*

```plaintext
Device            r/s     rkB/s   rrqm/s  %rrqm r_await rareq-sz     w/s     wkB/s   wrqm/s  %wrqm w_await wareq-sz     d/s     dkB/s   drqm/s  %drqm d_await dareq-sz     f/s f_await  aqu-sz  %util
nvme1n1       4212.60  67401.60     0.00   0.00    0.92    16.00   44.80   2016.00     6.40  12.50    1.31    45.00    0.00      0.00     0.00   0.00    0.00     0.00    4.00    0.85    3.94  71.20
```

Reads per second nearly tripled and each one now takes under a millisecond. The order history API stayed near 90 ms through market open, the complaints stopped, and removing the two unneeded API servers saved the ₹38,000 a month. gp3 also costs less per GB than gp2, so the database disk got cheaper as well.

---

## 8. Common Myths

**✅ Pros**

- Reality: low CPU use with high load usually means tasks are blocked on I/O.
- Reality: wa is idle time spent waiting on disks, so it points at storage, not CPU.
- Reality: on SSDs and cloud volumes, await and queue size matter more than %util.
- Reality: the first vmstat line is a since boot average and must be ignored in a spike.

**❌ Cons**

- Myth: if CPU is at 17%, the server cannot be the bottleneck.
- Myth: a high wa means the CPU is overloaded.
- Myth: 100% util means the disk cannot do any more work.
- Myth: vmstat with no arguments shows what is happening now.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running iostat or vmstat with no interval | You see averages since boot that hide the spike | Always pass an interval, like vmstat 2 5 |
| Trusting the CPU graph alone | Disk and memory bottlenecks look like a healthy server | Check wa, b and iostat await too |
| Scaling app servers for a slow database disk | Money spent, nothing improves | Find the bottleneck before adding capacity |
| Collecting numbers after the spike ends | No evidence for the root cause | Run a snapshot script during the incident |
| Leaving sysstat collection off | No history for last night's problem | Enable sysstat so sar can look back |

---

## 10. Interview Questions on This Topic

Performance triage questions are common in SRE and DevOps rounds, often as a live scenario.

| Question | What a strong answer includes |
|---|---|
| Load average is 18 on a 4 CPU box but CPU is mostly idle. Why? | Load counts D state tasks waiting on I/O; check wa, vmstat b and iostat |
| What does wa mean in top or vmstat? | CPU idle while I/O is outstanding, a storage signal |
| How do you tell if a server is swapping? | vmstat si and so non zero over several intervals |
| Which iostat columns show a slow disk? | r_await and w_await, aqu-sz, IOPS against the volume limit |
| Why is the first vmstat line misleading? | It is the average since boot, not the current interval |

#### A weak answer and a strong one

> I would check CPU and memory in top, and if they are fine the server is fine.

> I start with top for load and the CPU split. If load is high but CPU is idle, I run vmstat 2 5 and look at b and wa, then iostat -xz for r_await, aqu-sz and IOPS. Once a database disk was stuck at 1,500 IOPS with 38 ms reads because a gp2 volume ran out of burst credits. Moving it to gp3 with provisioned IOPS fixed it.

The strong answer has an order of tools, the exact columns and a real case with numbers.

---

## 11. Try This Today

Use a free lab: WSL, Multipass or a free tier Ubuntu instance. Do not run load tests on shared servers.

- **Install:** `sudo apt install sysstat` to get iostat, mpstat and pidstat.
- **Baseline:** run `vmstat 2 5` and `iostat -xz 2 3` on an idle machine and note r, b, wa and r_await.
- **Create disk load:** in a second terminal run `dd if=/dev/zero of=/var/tmp/test.img bs=1M count=2048 oflag=direct`.
- **Watch it:** rerun vmstat and iostat while dd runs. Watch bo, wa, w/s and w_await rise.
- **Clean up:** delete the file with `rm /var/tmp/test.img` and confirm the numbers settle.

---

## 12. Key Takeaways

- top, vmstat and iostat read kernel counters in /proc and report the change over an interval.
- Always pass an interval; the first report is a since boot average.
- High load with idle CPU and high wa points at storage, not compute.
- vmstat b, si and so tell you if tasks are blocked or memory is swapping.
- iostat r_await, w_await and aqu-sz show how slow a disk really is; %util alone can mislead.
- Next up is **Firewall Basics (iptables/ufw)**, which moves from watching a server to protecting it by controlling which traffic can reach it.
