# High CPU Usage

*Linux › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-high-cpu-usage

Saanvi worked on the platform team of a travel booking company in Jaipur. On the morning of a big holiday sale, at 11:05 AM, the checkout API slowed to a crawl. Normal p95 latency was 180 ms; now it was over 4 seconds, and about 9% of payments were timing out. The dashboard showed all four checkout servers at 100% CPU.

The first suggestion in the war room was simple: add ten more servers. That would have cost money every hour of the sale, and Saanvi had a feeling it would not help. Traffic was only 30% above a normal Saturday, and last Saturday the same four servers had sat at 40% CPU. Something had changed, and more servers would just give the problem more CPU to burn.

This lesson follows the path Saanvi took: from a scary graph to the exact line of code, in about 15 minutes.

![Map of this topic. A black header node, High CPU Usage, points to six parts. The first look with uptime, nproc and load, in yellow. Who is using it, with top, ps and pidstat. Which thread, with top -H and jstack. When it is not CPU, iowait and steal, in yellow. Fix and contain with renice, CPUQuota and a code fix. And interview questions about load versus CPU percent, in grey.](../images/linux-high-cpu-usage/1796028084573-184165369.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What High CPU Usage Means

> 💡 **In one line**
> 
> High CPU usage means the processors are busy running code most of the time, so new work has to wait in the run queue, and the job of troubleshooting is to find which process and which thread is doing that work and why.

High CPU is not always bad. A video encoder or a batch job at 100% is doing its job. It becomes a problem when it is **unexpected**, or when it makes user facing work wait. The questions are always the same: is it really CPU, who is using it, which part of the code, and what changed?

---

## 2. The First Look: Load Average and Cores

```bash
uptime
nproc
```

*`uptime` shows load averages over 1, 5 and 15 minutes. `nproc` shows how many CPUs the system can use.*

On one of Saanvi's checkout servers, a 2 vCPU instance running Ubuntu 24.04, the output looked like this; your numbers will differ.

```plaintext
 11:07:42 up 23 days,  4:12,  1 user,  load average: 7.92, 6.81, 4.10
2
```

**Load average** counts tasks that are running or waiting to run, plus tasks stuck in uninterruptible sleep (usually waiting on disk). Compare it with the core count. A load of 7.92 on 2 CPUs means about four tasks want every CPU. The rising trend from 4.10 to 7.92 says it is getting worse, not better.

| Load on a 2 CPU server | What it usually means |
|---|---|
| Below 2 | CPUs have spare time |
| Around 2 | Fully used, little queueing |
| 4 to 8 | Tasks are queueing; latency rises |
| High load but low CPU percent | Tasks are waiting on disk or network storage, not CPU |

---

## 3. Who Is Using the CPU

```bash
top
```

*Press `1` to see each CPU, `P` to sort by CPU, `H` to show threads and `q` to quit.*

```plaintext
top - 11:07:45 up 23 days,  4:12,  1 user,  load average: 7.92, 6.81, 4.10
Tasks: 142 total,   3 running, 139 sleeping,   0 stopped,   0 zombie
%Cpu(s): 93.8 us,  4.1 sy,  0.0 ni,  0.0 id,  0.0 wa,  0.0 hi,  1.2 si,  0.9 st
MiB Mem :   7834.6 total,    912.3 free,   4705.9 used,   2216.4 buff/cache
MiB Swap:      0.0 total,      0.0 free,      0.0 used.   2847.5 avail Mem

    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   3187 booking   20   0 5843216   2.9g  31264 S 196.7  38.1 412:18.07 java
    842 root      20   0 1802440  48212  21736 S   1.3   0.6  14:02.11 containerd
```

The `%Cpu(s)` line is the most useful line on the screen. Learn it once:

| Field | Meaning | If it is high |
|---|---|---|
| us | User space code, your apps | An app is busy; find the process and thread |
| sy | Kernel work for apps | Too many system calls, context switches or network packets |
| ni | Low priority (niced) user code | Background jobs running at lower priority; usually fine |
| wa | Idle while waiting for disk | Storage is the bottleneck, not CPU |
| si | Software interrupts | Heavy network traffic |
| st | Stolen by the hypervisor | Noisy neighbour or burstable credits used up |

Here `us` is 93.8%, so real application code is burning CPU. The java process shows 196.7%, because top counts 100% per core and this server has two cores. The same view as a one shot command is useful for scripts and tickets:

```bash
ps -eo pid,user,%cpu,%mem,etime,comm --sort=-%cpu | head -4
pidstat -u 1 3
```

*`ps` %CPU is an average over the process lifetime. `pidstat` from the sysstat package shows live per second values.*

```plaintext
    PID USER     %CPU %MEM     ELAPSED COMMAND
   3187 booking  14.3 38.1  1-23:58:40 java
    842 root      0.0  0.6 23-04:11:50 containerd
    611 root      0.0  0.3 23-04:11:52 systemd-journal
Linux 6.8.0-1021-aws (checkout-02) 	11/30/2026 	_x86_64_	(2 CPU)

11:08:02 AM   UID       PID    %usr %system  %guest   %wait    %CPU   CPU  Command
11:08:03 AM  1001      3187  191.00    5.00    0.00    0.00  196.00     1  java
```

*Trimmed to the first line of each command; pidstat prints a sample every second and an average at the end.*

> **Note**
> 
> ps showed only 14.3% for java because it averages over the two days since the last release. That number can hide a fresh spike. For what is happening now, trust top or pidstat.

---

## 4. Which Thread, Which Line of Code

Knowing it is java is not enough. A Java service has hundreds of threads. Saanvi needed the one burning the CPU.

![Thread hunt in two rows. Top row from left to right: top shows java PID 3187 at 196 percent. Then, in yellow, top -H -p 3187 shows thread 3412 at 99 percent. Then printf %x turns 3412 into d54. This leads to the bottom row: jstack 3187, in yellow, find nid=0xd54. Then the stack trace shows a regex in CouponValidator. Finally a black node: regex fixed, CPU back to 25 percent.](../images/linux-high-cpu-usage/1796028086257-768499307.png)

*From process to thread to line of code. The same idea works for any multithreaded app.*

```bash
top -H -b -n 1 -p 3187 | tail -n +7 | head -4
```

*`-H` shows threads, `-b -n 1` prints one batch snapshot, and `tail -n +7` skips the summary lines.*

```plaintext
    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   3412 booking   20   0 5843216   2.9g  31264 R  99.7  38.1  58:41.22 http-nio-8080-e
   3419 booking   20   0 5843216   2.9g  31264 R  95.4  38.1  51:09.87 http-nio-8080-e
   3190 booking   20   0 5843216   2.9g  31264 S   0.7  38.1   2:10.44 GC Thread#0
```

Two request threads are each eating a full core. Linux shows thread names cut to 15 characters, so `http-nio-8080-exec-14` appears as `http-nio-8080-e`. To find the thread in a Java thread dump, convert its ID to hex, because JDK 17 prints the native thread ID as `nid=0x...`.

```bash
printf '%x\n' 3412
sudo -u booking jstack 3187 | grep -A 5 'nid=0xd54'
```

*Run jstack as the same user that owns the JVM. It ships with the JDK, not the smaller JRE.*

```plaintext
d54
"http-nio-8080-exec-14" #58 daemon prio=5 os_prio=0 cpu=3521184.22ms elapsed=82011.40s tid=0x00007f3a2c01e800 nid=0xd54 runnable  [0x00007f39f15fd000]
   java.lang.Thread.State: RUNNABLE
	at java.util.regex.Pattern$Loop.match(java.base@17.0.13/Pattern.java:4785)
	at java.util.regex.Pattern$GroupTail.match(java.base@17.0.13/Pattern.java:4863)
	at java.util.regex.Pattern$BmpCharProperty.match(java.base@17.0.13/Pattern.java:3972)
	at java.util.regex.Pattern$GroupHead.match(java.base@17.0.13/Pattern.java:4804)
```

Further down the same stack was `CouponValidator.isValid`. A release two days earlier had changed the coupon check to a regex with a nested repeat, similar to `^([A-Z0-9]+)*$`. For most codes it was instant. For a long invalid code, which the sale banner encouraged people to type by hand, the regex engine tried millions of combinations. That is called **catastrophic backtracking**.

- **Python:** `sudo py-spy top --pid PID` shows the hottest functions live without restarting the app.
- **Node.js:** take a CPU profile with `node --cpu-prof` in staging, or use the inspector.
- **Native code and the kernel:** `sudo perf top -p PID` from the linux-tools package shows the hottest functions.

---

## 5. When It Is Not Really CPU: iowait and steal

![Decision flow from top to bottom. A black node, high CPU or load alert, app is slow, leads to a yellow node: read the top header, us, sy, wa and st. It splits three ways. High us or sy: find the process, then the thread. High wa: waiting on disk, tasks in D state. High st: the host or CPU credits. All three lead to a yellow node: fix the real cause, whether code, config or capacity.](../images/linux-high-cpu-usage/1796028085426-517230559.png)

*Read the CPU line before you blame an app. Each field points to a different fix.*

#### High wa: the disk is the bottleneck

If load is high but `us` is low and `wa` is high, processes are waiting for storage. Look for tasks in the `D` state, which means uninterruptible sleep, almost always disk or network storage.

```bash
ps -eo state,pid,comm | awk '$1 == "D"'
iostat -xz 1 3
```

*Tasks stuck on I/O, then per disk utilisation from sysstat. The next topics on memory and logs show other common causes.*

#### High st: someone else has your CPU

Steal time is CPU your virtual machine wanted but the hypervisor gave to someone else. On AWS burstable instances (T2, T3, T3a, T4g) it is often a sign of **CPU credits** running out. T2 instances default to standard mode and get throttled to their baseline. T3, T3a and T4g default to unlimited mode, so instead of slowing down you are charged extra. Check the `CPUCreditBalance` metric in CloudWatch, and move steady busy workloads to M or C family instances.

---

## 6. Fixing and Containing CPU Hogs

First stop the bleeding, then fix the cause. These tools buy time without touching code.

```bash
sudo renice -n 10 -p 5120
sudo systemctl set-property reports.service CPUQuota=50%
systemctl show reports.service -p CPUQuotaPerSecUSec
```

*Lower the priority of a batch process, then cap a systemd service at half of one CPU. set-property saves the change so it survives restarts.*

```plaintext
5120 (process ID) old priority 0, new priority 10
CPUQuotaPerSecUSec=500ms
```

| Tool | What it does | Use it when |
|---|---|---|
| renice | Changes priority; others get CPU first | A batch job competes with live traffic |
| CPUQuota= in systemd | Hard cap using cgroups | A service must never take more than a set share |
| kill -TERM | Asks a process to stop cleanly | A runaway job that should not be running at all |
| Scale out | Adds servers or pods | Real traffic growth, after you confirm nothing is broken |
| Code fix and rollback | Removes the cause | A release made the same work more expensive |

---

## 7. Saanvi's Fix, Step by Step

1. **Confirm it is CPU:** load 7.92 on 2 cores, `us` at 93.8%, `wa` and `st` near zero.
2. **Find the process:** top shows java PID 3187 at 196.7%.
3. **Find the threads:** `top -H -p 3187` shows two request threads at about 99% each.
4. **Find the code:** hex thread ID d54, then `jstack` points to regex matching inside CouponValidator.
5. **Stop the bleeding:** roll back the coupon release, which takes 6 minutes through the pipeline.
6. **Fix properly:** replace the regex with `^[A-Z0-9]{4,20}$` and reject codes longer than 20 characters before matching.

Within ten minutes of the rollback, CPU dropped to 25% and p95 latency was back to 190 ms. The ten extra servers were never needed. The team added a load test with long invalid coupon codes so the same mistake would fail in CI next time.

> 💡 **What changed**
> 
> Saanvi did not guess. Each step narrowed the search: is it CPU, which process, which thread, which line. Adding servers would have hidden the symptom while the bug kept burning money.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: 100% in top means one full core; a 4 core box can show 400%.
- Reality: load counts waiting tasks too, including those stuck on disk.
- Reality: more servers help real growth, not a bug that burns CPU per request.
- Reality: high CPU on a batch job can be perfectly healthy.

**❌ Cons**

- Myth: a process at 180% CPU means top is broken.
- Myth: load average is the same as CPU percent.
- Myth: when CPU is high, the answer is always to scale out.
- Myth: any CPU above 80% is an incident.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Killing the top process right away | You lose evidence and may kill the main app | Take top -H and a thread dump first |
| Trusting ps %CPU for a fresh spike | It averages over the whole process lifetime | Use top or pidstat for live numbers |
| Ignoring wa and st | You debug app code when the disk or host is the problem | Read the full CPU line in top |
| Comparing load without nproc | A load of 8 looks scary on 64 cores | Always divide load by the core count |
| Restarting and moving on | The bug returns on the next busy day | Find the code path and add a test |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A server is at 100% CPU. What do you do? | uptime and nproc, top header fields, process, threads, profile or thread dump, then fix |
| Load is 12 but CPU is 20%. Why? | Tasks waiting on I/O in D state; check wa, iostat |
| Why can a process show 300% CPU? | top counts per core; 300% means three cores busy |
| How do you find the hot thread in Java? | top -H -p PID, convert TID to hex, match nid in jstack |
| What is steal time? | CPU taken by the hypervisor; noisy neighbour or burstable credits |

#### A weak answer and a strong one

> I would check top, kill the process using the most CPU and restart the service.

> I would compare load average with nproc, then read the top CPU line to see whether it is us, sy, wa or st. If it is us, I find the process with top or pidstat, then the thread with top -H, and map it to code with a thread dump or py-spy. I would contain it with a rollback or CPUQuota, then fix the cause and add a test.

The strong answer separates real CPU from waiting, keeps evidence before killing anything, and ends with a lasting fix.

---

## 10. Try This Today

Use a free Ubuntu VM on Multipass, WSL or an AWS free tier instance. It takes about 20 minutes.

- **Create load:** `sudo apt install stress-ng sysstat`, then run `stress-ng --cpu 2 --timeout 300s &`.
- **Read it:** run `uptime`, `nproc` and `top`, press `1`, and note us, sy and the per core view.
- **Find threads:** run `top -H -p $(pgrep -n stress-ng)` and `pidstat -u 1 5`.
- **Contain it:** start a capped run with `sudo systemd-run --scope -p CPUQuota=50% stress-ng --cpu 1 --timeout 60s` and watch it stay near 50%.
- **See iowait:** run `stress-ng --hdd 1 --timeout 60s` and watch `wa` and `iostat -xz 1`.

---

## 11. Key Takeaways

- Compare load average with nproc; load counts waiting tasks, not just running ones.
- Read the top CPU line first: us and sy mean real work, wa means disk, st means the host or credits.
- In top, 100% is one core; use top or pidstat for live numbers, not ps.
- Go from process to thread to code with top -H, a hex thread ID and jstack, py-spy or perf.
- Contain with renice, CPUQuota or a rollback, then fix the cause and add a test.
- Next up is **High Memory Usage**, which shows how to read memory correctly, find leaks and deal with the OOM killer.
