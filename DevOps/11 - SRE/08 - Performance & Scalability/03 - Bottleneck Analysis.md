# Bottleneck Analysis

*SRE › Performance & Scalability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-bottleneck-analysis

Pihu was an SRE at an online test prep company in Pune. Every Sunday at 10 AM the platform ran a full length mock JEE paper for about 1.5 lakh students. Each time a student picked an answer, the app autosaved it, and in the last 20 minutes of the paper those saves peaked at about 5,200 per second.

One Sunday the autosave API slowed to a crawl at 12:40 PM. The p99 latency went from 300 ms to more than 6 seconds, and students saw a spinning wheel on every click. On the call, the API dashboards showed CPU at 30% and plenty of free memory. Someone said the database server was obviously too small, so the team doubled it from an r6i.2xlarge to an r6i.4xlarge EC2 instance the following week, adding about ₹32,000 a month to the bill.

The next Sunday the exact same thing happened at the exact same minute. The team had spent money on a guess. Pihu decided that the next fix would come from evidence, using a method called **bottleneck analysis**.

![Map of this topic. At the top is Bottleneck Analysis, pointing to six parts. One constraint rules, the slowest stage wins. The USE method, utilisation, saturation and errors. The first 60 seconds, ten Linux commands. Reading the numbers, vmstat, iostat and await. Pihu's mock test, 6 second submits. And interview questions, what they really ask.](../images/sre-bottleneck-analysis/1796025535848-870480041.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Bottleneck Analysis Is

> 💡 **In one line**
> 
> Bottleneck analysis is the systematic search for the single resource or stage that limits a system's throughput or causes its latency, proven with measurements before anything is changed.

A bottleneck is the narrowest part of a pipe. In the previous topic you saw that throughput is decided by the slowest shared stage. Bottleneck analysis is the practical side of that idea: how to find that stage quickly on real servers and services.

The word that matters is *proven*. Most slow systems have several things that look suspicious. Only one of them is the constraint right now, and only fixing that one makes users happier.

---

## 2. Why One Constraint Rules the System

Eliyahu Goldratt's Theory of Constraints, first written for factories, says a chain of work can only move as fast as its slowest step. Improving any other step does nothing for total output. Pihu's system worked exactly like that.

![Theory of constraints applied to the mock test platform. First row: nginx can handle 20,000 requests per second, the app pods 9,000 per second, and the database volume only 3,000 writes per second, highlighted in yellow. The database volume leads to the second row: the system delivers about 3,000 saves per second, shown in black, and next to it faster app pods give zero extra saves, shown in grey.](../images/sre-bottleneck-analysis/1796025537362-108896338.png)

*The slowest stage sets output for the whole chain. Speeding up any other stage changes nothing.*

This is why the bigger instance failed. The new r6i.4xlarge had twice the CPU and memory, but the database data still lived on the same EBS volume. The limit was never the CPU, so doubling it bought nothing.

Two more rules are worth remembering:

- **The bottleneck moves:** once you fix one constraint, the next slowest stage becomes the new one. Analysis never really ends; it repeats at each new scale.
- **Latency piles up before the bottleneck:** requests queue in front of the constraint, so upstream services look slow too. The service that shouts loudest is often not the guilty one.

---

## 3. The USE Method

Brendan Gregg's **USE method** gives you a checklist so you do not have to guess. For every resource, ask three questions:

- **Utilisation:** how busy is it, as a percentage of time or capacity?
- **Saturation:** is work waiting in a queue because the resource is full?
- **Errors:** is it reporting failures, retries or drops?

Saturation is usually the most telling signal. A resource can be 90% utilised and still fine, but a growing queue means requests are waiting right now.

| Resource | Utilisation | Saturation | Errors |
|---|---|---|---|
| CPU | mpstat %usr plus %sys | vmstat r above CPU count, load average | Rare; check dmesg for machine check errors |
| Memory | free -m used versus available | vmstat si and so, swapping, PSI memory | OOM killer lines in dmesg |
| Disk | iostat r/s and w/s against volume limits | iostat aqu-sz and r_await, w_await | I/O errors in dmesg |
| Network | sar -n DEV rxkB/s and txkB/s against link speed | Drops, sar -n TCP,ETCP retransmits | sar -n EDEV errors |
| Software pools | Active threads or connections | Requests waiting for a slot | Pool timeout errors in app logs |

> **Note**
> 
> On SSDs and cloud volumes, iostat %util can show 100% while the device still has room, because these devices serve many requests in parallel. Trust await, queue size and the volume's provisioned IOPS more than %util alone.

---

## 4. The First 60 Seconds on a Slow Linux Host

Gregg also published a famous list of ten commands to run in the first minute on a slow Linux server. Pihu wrapped them in a small script so anyone on call runs the same checks in the same order. It needs the `sysstat` package for mpstat, pidstat, iostat and sar.

```bash
#!/usr/bin/env bash
set -u

run() {
  echo "===== $* ====="
  "$@" 2>&1 | tail -n 30
  echo
}

run uptime
run dmesg -T --level=err,warn
run vmstat 1 5
run mpstat -P ALL 1 1
run pidstat 1 1
run iostat -xz 1 3
run free -m
run sar -n DEV 1 1
run sar -n TCP,ETCP 1 1
run top -b -n 1
```

*first60.sh: run it with sudo and paste the output into the incident channel.*

| Command | What you look for |
|---|---|
| uptime | Load averages rising or falling over 1, 5 and 15 minutes |
| dmesg -T | OOM kills, disk errors, dropped packets, throttling |
| vmstat 1 | r for CPU queue, b for blocked tasks, si and so for swap, wa for I/O wait |
| mpstat -P ALL 1 | One CPU at 100% while others idle means a single threaded hot spot |
| pidstat 1 | Which process is using the CPU |
| iostat -xz 1 | Per disk IOPS, await, queue size |
| free -m | Available memory, not free |
| sar -n DEV 1 | Network throughput per interface |
| sar -n TCP,ETCP 1 | New connections and retransmits |
| top | A final overall check of the busiest processes |

---

## 5. Reading the Numbers on Pihu's Database Host

At 12:41 PM the next Sunday, Pihu ran the script on the database server. These outputs are from that Amazon Linux 2023 host; your numbers will differ.

#### vmstat: CPU is idle but tasks are blocked

```plaintext
procs -----------memory---------- ---swap-- -----io---- -system-- ------cpu-----
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st
 2 14      0 71824344  98212 24918320    0    0   410 47968 18210 31244 22  8 31 39  0
 1 15      0 71820120  98212 24921884    0    0   392 47712 18054 30987 21  8 32 39  0
 2 13      0 71817512  98212 24925090    0    0   405 48104 18377 31502 22  7 31 40  0
```

- **r is 2 on a 16 vCPU machine:** the CPU run queue is nearly empty, so CPU is not the constraint.
- **b is 13 to 15:** that many tasks are blocked, almost always waiting on disk I/O.
- **wa is about 39%:** CPUs are idle because they are waiting for the disk to answer.
- **bo is about 48,000:** the host is writing roughly 48 MB per second to disk.

#### iostat: the volume is pinned at its limit

```plaintext
avg-cpu:  %user   %nice %system %iowait  %steal   %idle
          22.14    0.00    7.88   38.92    0.00   31.06

Device            r/s     rkB/s r_await     w/s     wkB/s w_await  aqu-sz  %util
nvme0n1          0.00      0.00    0.00    4.00     36.00    0.75    0.00   0.40
nvme1n1         25.00    410.00    1.12 2998.00  47968.00   47.85  143.49 100.00
```

*Columns trimmed for width. nvme1n1 is the 500 GB gp3 data volume.*

This is the smoking gun. The data volume is doing almost exactly 3,000 operations per second, and gp3 volumes come with a baseline of 3,000 IOPS and 125 MiB/s unless you provision more. Writes that normally finish in about 1 ms now wait 48 ms, and 143 requests sit in the queue. Demand was about 5,200 saves per second, so the volume could never keep up.

![Drill down from symptom to proof in two rows. First row: the symptom, p99 at 6 seconds, shown in black. Then trace requests to see where time goes. Then the stage is found, the database insert taking 5.4 seconds. Second row: run USE on the database host across CPU, RAM, disk and network, highlighted in yellow. The disk is saturated with a queue of 143, highlighted in yellow. Finally test one change, raise IOPS, shown in black.](../images/sre-bottleneck-analysis/1796025536599-455446085.png)

*Start from what users feel, follow the time, then check each resource on the guilty host.*

---

## 6. Bottlenecks That Are Not Hardware

Many real constraints are software limits that never show up on a CPU graph. If every machine looks healthy but latency is high, check these next.

| Software limit | How it shows up | How to check |
|---|---|---|
| Connection pool too small | Requests wait for a free connection | Pool metrics, PgBouncer SHOW POOLS |
| Thread pool exhausted | Busy threads at max, queue growing | App server metrics, thread dumps |
| Lock contention | CPU low, throughput flat, queries waiting | pg_stat_activity wait_event, thread dumps |
| File descriptor limit | Too many open files errors | cat /proc/PID/limits and ls /proc/PID/fd |
| Single threaded process | One core at 100%, others idle | mpstat -P ALL and top with per thread view |
| Upstream rate limit | HTTP 429 from a partner API | Response codes on outbound calls |

To watch disk saturation continuously instead of waiting for Sunday, Pihu added two recording rules on top of node_exporter metrics:

```yaml
groups:
  - name: disk-saturation
    rules:
      - record: instance_device:disk_io_busy:ratio_rate1m
        expr: rate(node_disk_io_time_seconds_total{device=~"nvme.*"}[1m])
      - record: instance_device:disk_queue_depth:rate1m
        expr: rate(node_disk_io_time_weighted_seconds_total{device=~"nvme.*"}[1m])
      - alert: DiskQueueBuilding
        expr: instance_device:disk_queue_depth:rate1m > 20
        for: 3m
        labels:
          severity: ticket
        annotations:
          summary: "Disk queue on {{ $labels.instance }} {{ $labels.device }} is building"
```

*disk-rules.yml: busy time and average queue depth per disk, with a ticket when the queue keeps growing.*

---

## 7. Pihu's Fix, Step by Step

1. **Start from the symptom:** autosave p99 above 6 seconds from 12:38 PM, while every API pod had spare CPU.
2. **Follow the time:** traces for slow requests showed 5.4 of the 6 seconds inside the database insert.
3. **Run USE on that host:** CPU, memory and network were fine; the disk showed 3,000 writes per second, 48 ms await and a queue of 143.
4. **Match it to a known limit:** the gp3 volume still had its default 3,000 IOPS and 125 MiB/s.
5. **Change one thing:** raise the volume's IOPS and throughput online, with no downtime.
6. **Measure again under the same load:** replay the peak with a load test on staging, then confirm on the next Sunday paper.
7. **Undo the guess:** move the database back to the r6i.2xlarge once the data showed CPU was never the issue.

```bash
aws ec2 modify-volume --volume-id vol-0a1b2c3d4e5f67890 --iops 8000 --throughput 250
```

*Raise a gp3 volume to 8,000 IOPS and 250 MiB/s. The change applies online.*

```plaintext
{
    "VolumeModification": {
        "VolumeId": "vol-0a1b2c3d4e5f67890",
        "ModificationState": "modifying",
        "TargetSize": 500,
        "TargetIops": 8000,
        "TargetVolumeType": "gp3",
        "TargetThroughput": 250,
        "OriginalSize": 500,
        "OriginalIops": 3000,
        "OriginalVolumeType": "gp3",
        "OriginalThroughput": 125,
        "Progress": 0,
        "StartTime": "2026-11-24T05:12:40.000Z"
    }
}
```

The next Sunday, saves peaked at 5,350 per second. iostat showed about 5,300 writes per second with a 1.4 ms await and a queue under 10. The autosave p99 stayed at 280 ms for the whole paper. The extra IOPS and throughput cost about ₹3,000 a month, and moving back to the smaller instance saved about ₹32,000 a month.

> 💡 **The habit that mattered**
> 
> Pihu never argued about which component felt slow. The team followed the time of real requests to one host, then checked every resource on that host with the same checklist. The evidence chose the fix, and the fix was cheap.

---

## 8. Common Myths

**✅ Pros**

- Reality: low CPU with high latency usually means waiting on disk, network, locks or pools.
- Reality: a bigger instance only helps if the constraint lives inside that instance.
- Reality: once fixed, the bottleneck moves to the next slowest stage.
- Reality: the slowest looking service is often just queueing behind the real constraint.

**❌ Cons**

- Myth: if CPU is low, the server cannot be the problem.
- Myth: when in doubt, scale up to a bigger machine.
- Myth: fix the bottleneck once and you are done for good.
- Myth: the service with the worst latency is the one to fix.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling before measuring | Money spent, problem unchanged | Find the constraint with data first |
| Watching only utilisation | Queues and waits stay invisible | Check saturation: queues, await, blocked tasks |
| Trusting %util on SSDs and EBS | False alarms or missed limits | Compare IOPS to the provisioned limit and check await |
| Changing several things at once | You cannot tell which change helped | Change one thing, then measure again |
| Testing at low load | The bottleneck only appears at peak | Reproduce peak load on staging |

---

## 10. Interview Questions on This Topic

Interviewers love the scenario where CPU is low and the service is still slow.

| Question | What a strong answer includes |
|---|---|
| Latency is high but CPU is 30%. What do you check? | I/O wait, blocked tasks, disk await, pools, locks, downstream calls |
| What is the USE method? | Utilisation, saturation and errors checked for every resource |
| How do you know a disk is the bottleneck? | IOPS at the provisioned limit, rising await, large queue, high iowait |
| Why did a bigger instance not help? | The constraint lived outside the CPU and memory, such as the volume |
| What happens after you fix a bottleneck? | It moves; you measure again and find the next one |

#### A weak answer and a strong one

> I would check the CPU and memory, and if they are high I would add more servers or a bigger instance.

> I start from the user symptom and follow where the time goes using traces, which points to one stage. Then I run the USE method on that host: utilisation, saturation and errors for CPU, memory, disk and network. In one case CPU was only 30% but vmstat showed 14 blocked tasks and iostat showed a gp3 volume stuck at 3,000 IOPS with 48 ms await. Raising IOPS fixed it for about ₹3,000 a month, and we rolled back a bigger instance that never helped.

The strong answer has an order, names the method, quotes real tool output and shows that the fix was proven.

---

## 11. Try This Today

Create a bottleneck on purpose and find it with the same tools, for free, in about 20 minutes. Use a Linux VM with Multipass, WSL or a free tier EC2 instance.

- **Install tools:** `sudo apt install -y sysstat stress-ng` on Ubuntu.
- **Take a baseline:** run `vmstat 1 5` and `iostat -xz 1 3` and note r, b, wa and await.
- **Load the disk:** run `stress-ng --hdd 2 --timeout 60s` and repeat the commands in another terminal.
- **Load the CPU:** run `stress-ng --cpu 2 --timeout 60s` and watch r and us change instead.
- **Write it down:** for each test, fill a small USE table and note which column told you the truth first.

---

## 12. Key Takeaways

- A system moves only as fast as its slowest stage, so find that stage before changing anything.
- The USE method checks utilisation, saturation and errors for every resource, and saturation tells the most.
- Low CPU with high latency usually means waiting on disk, network, locks or pools.
- Run the same first 60 seconds of Linux commands every time, so evidence is quick and comparable.
- Change one thing, measure again under real load, and expect the bottleneck to move.
- Next up is **Capacity Planning**, which uses these limits to decide how much capacity you need before the next big peak arrives.
