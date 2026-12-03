# top

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-top

Myra was an SRE at an edtech company in Pune. Every year on board results day, the results API got its biggest spike: about 40,000 students refreshing the page at 10 AM sharp. The API ran on two AWS `t3.large` instances with 2 vCPUs each, and the team had load tested it the week before. At 10:06 AM response times jumped from 180 ms to over 6 seconds, and the support inbox started filling with screenshots of spinning loaders.

Myra opened `top` on the first server. Load average 5.12. The Java process sat at the top of the list, so the obvious move was to restart it. Myra restarted it twice, and each restart made things worse while the JVM warmed up again. Thirty five minutes later a senior engineer joined the call, looked at one line of the same `top` screen and found the real cause in ten seconds. That line is the third one from the top, and this lesson teaches you to read it.

![Map of this topic. A black header node labelled top points to a dashed box with six parts. Top row: what top does, a live view every 3 seconds. The summary area, load, CPU states and memory. The process list, RES, S, %CPU and TIME+. Bottom row: keys and batch mode, P, M, 1, k and b. Myra's results day, 58% steal on 2 vCPUs. And interview questions, what they really ask.](../images/linux-top/1796021368990-10684968.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What top Actually Does

> 💡 **In one line**
> 
> `top` is a live, refreshing view of a Linux system that shows load, CPU states and memory at the top, and a sorted list of processes below, updated every 3 seconds by default.

Like `ps`, `top` comes from the procps-ng package and reads `/proc`. The difference is time. `ps` takes one snapshot. `top` takes a sample, waits, takes another, and shows what changed in between. That is why its %CPU numbers describe the last few seconds, not the whole life of a process.

![How top refreshes, in two rows. First row, left to right: sample 1, read the /proc counters. Wait, 3 seconds by default. Sample 2, read them again. Second row, left to right: subtract, the CPU ticks used in between, highlighted in yellow. Sort and draw the summary and tasks. Live screen, shown in black, which repeats until you press q.](../images/linux-top/1796021369869-644929358.png)

*Every number on the top screen is a difference between two samples, so it describes the last interval.*

|  | ps | top | htop |
|---|---|---|---|
| Output | One snapshot, then exits | Live, refreshes | Live, refreshes |
| %CPU means | Lifetime average | Last interval | Last interval |
| Installed by default | Yes | Yes | Often not |
| Good in scripts | Yes | Yes, with -b | No |
| Best for | Who and where from | What is busy right now | Same, with mouse and colour |

---

## 2. Reading the Summary Area

This is the screen Myra saw. The output is from Ubuntu 24.04 with procps-ng 4.0.4 on a `t3.large`; your numbers will differ.

```bash
top
```

```plaintext
top - 10:12:31 up 6 days,  3:42,  1 user,  load average: 5.12, 4.37, 2.21
Tasks: 138 total,   4 running, 134 sleeping,   0 stopped,   0 zombie
%Cpu(s): 31.0 us,  6.0 sy,  0.0 ni,  4.0 id,  0.4 wa,  0.0 hi,  0.6 si, 58.0 st
MiB Mem :   7839.3 total,    912.4 free,   3139.8 used,   3787.1 buff/cache
MiB Swap:      0.0 total,      0.0 free,      0.0 used.   4428.5 avail Mem

    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   1874 app       20   0 3612400   1.2g  31744 S  61.3  15.7 412:08.55 java
    905 root      20   0 1874232  58316  40412 S   2.0   0.7  18:31.02 containerd
    612 root      20   0  289748  27648  17920 S   0.7   0.3   3:12.44 amazon-ssm-agen
```

#### Line 1: uptime and load average

The three load numbers are averages over 1, 5 and 15 minutes of how many tasks were running, waiting for a CPU, or stuck in uninterruptible I/O. Compare them with the CPU count from `nproc`. A load of 5.12 on 2 vCPUs means about three tasks were always waiting. Rising numbers from right to left, like 2.21 to 4.37 to 5.12, mean things are getting worse.

#### Line 2: tasks

Totals by state. A growing zombie count or many stopped tasks deserves a look; everything else here is usually normal.

#### Line 3: CPU states, the line that matters most

| Field | Meaning | High value usually means |
|---|---|---|
| us | User space code | Your apps are doing real work |
| sy | Kernel code | Heavy system calls, networking or context switching |
| ni | Niced user processes | Low priority batch jobs running |
| id | Idle | Spare CPU |
| wa | Idle while waiting on I/O | Slow or overloaded disk |
| hi / si | Hardware and software interrupts | Very high packet rates |
| st | Steal, time the hypervisor gave to others | Noisy neighbours, or a throttled burstable instance |

#### Lines 4 and 5: memory

Values are in MiB. As with `free`, look at **avail Mem**, not **free**. Here 4428.5 MiB is available, so memory was fine. Press `E` to change the units to GiB.

---

## 3. Reading the Process List

| Column | Meaning | Notes |
|---|---|---|
| PR / NI | Kernel priority and nice value | NI from -20 (highest) to 19 (lowest) |
| VIRT | Virtual memory, in KiB unless scaled | Mostly reserved space, not a problem alone |
| RES | Resident memory in RAM | The real memory figure, like RSS in ps |
| SHR | Shared part of RES | Shared libraries and shared memory |
| S | State: R, S, D, Z, T, I | Same letters as ps STAT |
| %CPU | Share of one CPU in the last interval | Can go above 100% for multithreaded apps |
| TIME+ | Total CPU time, to hundredths of a second | 412:08.55 is 412 minutes of CPU |
| COMMAND | Program name | Press c for the full command line |

> **Note**
> 
> By default a process's %CPU is a share of one core, so a Java app using two full cores shows 200%. The %Cpu(s) line, on the other hand, is averaged across all cores. Press `1` to see one line per CPU.

---

## 4. Keys You Use Every Day

top is interactive. Type these keys while it is running; they are case sensitive.

| Key | What it does |
|---|---|
| P / M / T | Sort by CPU, by memory, by total CPU time |
| 1 | Show each CPU on its own line |
| c | Show full command lines instead of names |
| u | Show only one user's processes |
| o | Add a filter, for example COMMAND=java or %CPU>5.0 |
| H | Show threads instead of processes |
| k | Send a signal to a PID, SIGTERM by default |
| r | Renice a PID to change its priority |
| d | Change the refresh delay |
| V | Forest view, children under parents |
| W | Save the current layout to your toprc file |
| q | Quit |

The `k` and `r` keys act on real processes, so check the PID twice. As a normal user you can only signal or lower the priority of your own processes; raising priority needs root.

---

## 5. Starting top With the Right Options

The same settings can be given on the command line, which is handy when you already know what you are looking for.

```bash
top -u app
top -p 1874,905
top -H -p 1874
top -o %MEM
top -d 1 -c
```

*Only the app user. Only two PIDs. Threads of one process. Sort by memory. Refresh every second with full command lines.*

`top -H -p 1874` is a classic Java move. It shows which thread inside the JVM is burning CPU. Convert that thread ID to hex and you can find the same thread in a `jstack` dump.

```bash
printf '%x\n' 1903
```

*Thread 1903 is nid=0x76f in a Java thread dump.*

```plaintext
76f
```

---

## 6. Batch Mode for Scripts and Evidence

The interactive screen is lost the moment you quit. `-b` (batch mode) prints plain text that you can save, grep or attach to an incident ticket. `-n` sets how many refreshes to take.

```bash
top -b -n 1 -o %CPU | head -12
```

*One refresh, sorted by CPU, first 12 lines. The summary is always the first 5 lines.*

During an incident, record a full minute of samples before anyone restarts anything. This small script is what Myra's team now runs first.

```bash
#!/usr/bin/env bash
set -eu

out="/var/tmp/top-$(hostname)-$(date +%Y%m%d-%H%M).log"
top -b -d 5 -n 12 -o %CPU -w 200 > "$out"
echo "Saved one minute of top samples to $out"
```

*top-capture.sh: 12 samples, 5 seconds apart, sorted by CPU, 200 columns wide so long commands are not cut. Passed shellcheck with no warnings.*

```bash
grep '^%Cpu' /var/tmp/top-results-api-1-20261130-1012.log | head -3
```

*Pull out the CPU line from each sample to see the trend.*

```plaintext
%Cpu(s): 30.4 us,  5.8 sy,  0.0 ni,  5.1 id,  0.3 wa,  0.0 hi,  0.5 si, 57.9 st
%Cpu(s): 31.2 us,  6.1 sy,  0.0 ni,  3.6 id,  0.4 wa,  0.0 hi,  0.7 si, 58.0 st
%Cpu(s): 30.9 us,  6.0 sy,  0.0 ni,  4.4 id,  0.5 wa,  0.0 hi,  0.6 si, 57.6 st
```

---

## 7. Myra's Results Day, Replayed Properly

Here is the same 10:06 AM alert, read correctly from the same screen.

![A decision tree. At the top, in black: load average is high, read the %Cpu(s) line. It branches into three yellow nodes: us is high, apps busy on CPU. wa is high, waiting on disk I/O. st is high, the hypervisor taking CPU. Under each is a white action node: press P to find and profile the app. Check the disk with iostat and look for D state tasks. Check the instance, its CPU credits or a bigger type.](../images/linux-top/1796021370501-748666774.png)

*The %Cpu(s) line tells you which kind of busy you are dealing with before you touch any process.*

1. **Compare load with CPUs:** load 5.12 on 2 vCPUs. The server really is overloaded.
2. **Read the CPU line:** us 31.0 and st 58.0. The app is getting less than half of the CPU, and the hypervisor is taking the rest.
3. **Rule out the app:** Java uses 61.3% of one CPU. Restarting it cannot fix time the server never receives.
4. **Check the instance:** the `t3.large` was in *standard* credit mode. In CloudWatch, `CPUCreditBalance` had hit zero at 10:04 AM, so AWS was holding the instance to its baseline, which shows up inside Linux as steal.
5. **Fix it now:** switch both instances to *unlimited* credit mode, which takes effect without a reboot. Within two minutes st falls below 1% and responses return to about 200 ms.
6. **Fix it for next year:** move results day traffic to non burstable `m7i.large` instances and alert on `CPUCreditBalance` for every T family instance.

> 💡 **What changed**
> 
> Myra's first reading of top was the process list: Java is on top, so Java is the problem. The better reading starts at the summary. Load says how busy, the CPU line says what kind of busy, and only then does the process list tell you who.

---

## 8. Common Myths

**✅ Pros**

- Reality: the process at the top is only the busiest process, not always the cause.
- Reality: a process above 100% is using more than one core, which is normal for multithreaded apps.
- Reality: low free memory is normal; avail Mem is the number to watch.
- Reality: load average counts tasks in D state too, so disk trouble raises it.

**❌ Cons**

- Myth: whatever is first in top is the thing to restart.
- Myth: %CPU above 100% means top is broken.
- Myth: free memory near zero means the server is about to crash.
- Myth: load average is a percentage of CPU use.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the summary area | You chase a process when the cause is disk or steal | Read load and the %Cpu(s) line first |
| Reading load without nproc | 4.0 is fine on 8 CPUs and bad on 2 | Compare load with the CPU count |
| Restarting before capturing | The evidence is gone | Run top -b -n 12 into a file first |
| Sorting by VIRT for leaks | JVMs always look huge | Sort by RES with M |
| Using k on the wrong PID | A healthy process gets killed | Check the PID twice, prefer SIGTERM |
| Ignoring st on cloud servers | You tune code that is not the problem | Check instance type and CPU credits |

---

## 10. Interview Questions on This Topic

top questions are usually scenarios: here is a screen, what do you see?

| Question | What a strong answer includes |
|---|---|
| What is load average? | Running, runnable and D state tasks over 1, 5, 15 minutes, compared with CPU count |
| What do us, sy, wa and st mean? | App code, kernel code, waiting on I/O, time stolen by the hypervisor |
| Why is %CPU 250% for one process? | Per core accounting, a multithreaded app using about 2.5 cores |
| How do you save top output? | Batch mode: top -b -n with -d, redirected to a file |
| Why can ps and top disagree on CPU? | ps is a lifetime average, top is the last interval |

#### A weak answer and a strong one

> I open top, see which process is using the most CPU and restart it.

> I read top from the top down. First load against nproc, then the CPU line to see if it is us, sy, wa or st, then memory using avail Mem, and only then the process list with P or M. Before changing anything I save a minute of top -b output. Once that showed 58% steal on a burstable instance, so the fix was the instance, not the app.

The second answer has an order, preserves evidence and shows it can tell application load from infrastructure load.

---

## 11. Try This Today

About 20 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Read the summary:** run `nproc`, then `top`, and write down load, us, id, wa, st and avail Mem.
- **Create CPU load:** in a second terminal run `timeout 60 yes > /dev/null &` twice. Watch us rise, press `1` to see each core, then `P`.
- **Try keys:** press `c`, then `o` and type `COMMAND=yes`, then `=` to clear the filter.
- **Capture evidence:** run `top -b -d 2 -n 5 -o %CPU > top.log` and `grep '^%Cpu' top.log`.
- **Clean up:** the `timeout` ends both loads after 60 seconds; confirm with `pgrep -c yes`.

---

## 12. Key Takeaways

- top shows a live view built from two samples of /proc, so its numbers describe the last few seconds.
- Read the summary first: load against nproc, then the %Cpu(s) line, then avail Mem.
- us, sy, wa and st point to different problems: the app, the kernel, the disk or the hypervisor.
- P, M, 1, c, H and o answer most questions; k and r act on real processes, so use them carefully.
- top -b -n saves evidence before anyone restarts anything.
- Next up is **htop**, which shows the same data with colour bars, mouse support and a tree view that many engineers find faster to read.
