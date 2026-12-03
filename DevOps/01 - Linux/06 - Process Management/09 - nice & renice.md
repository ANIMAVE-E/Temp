# nice & renice

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-nice-renice

Yash was the only SRE at a logistics startup in Pune. The order tracking API ran on a single 4 vCPU server, and around 3,200 delivery riders refreshed it all day. In March the finance team asked for fresh invoice reports every afternoon instead of every night, so a developer moved the Python export job from 1 AM to 1 PM. Nobody thought twice about it.

The next afternoon the support channel lit up. Riders saw spinners, the API p95 latency jumped from 180 ms to 2.4 seconds, and it stayed that way for 35 minutes. Yash logged in and ran `top`. Four `python3` workers were eating close to 100% of every CPU, and the Java API was fighting them for scraps. The job was not wrong and the API was not wrong. They simply had the same priority, and the kernel was sharing the CPU equally between them. The fix took one word, and this lesson is about that word.

![Map of this topic. A black header node reads nice and renice. It points to a dashed box with six parts: the nice scale from -20 to 19 and its weights, starting with nice using nice -n 19 command, changing with renice using -p, -u, -g and top, who can change what covering users, root and limits, making it permanent with systemd Nice= and ionice, and interview questions, what they really ask.](../images/linux-nice-renice/1796021273971-815181590.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What nice and renice Actually Do

> 💡 **In one line**
> 
> `nice` starts a program with a chosen niceness, and `renice` changes the niceness of a process that is already running, so the Linux scheduler gives it a bigger or smaller share of CPU time when the CPU is busy.

Every normal Linux process has a **nice value** between **-20** and **19**. The default is **0**. A higher number means the process is "nicer" to others: it steps back and lets them use the CPU first. A lower number means it is greedier and gets more CPU time.

Two details matter from day one. First, nice only changes anything when processes are *competing* for CPU. On an idle server a nice 19 job runs at full speed. Second, nice is about CPU time. It does not limit memory, and on most servers it does very little for disk reads and writes.

> Nice does not make a job slower. It makes the job wait politely when someone more important needs the CPU.

---

## 2. The Nice Scale and How the Scheduler Uses It

The Linux scheduler for normal processes (CFS for many years, replaced by EEVDF in kernel 6.6) turns each nice value into a **weight**. When processes compete for one CPU, each gets CPU time in proportion to its weight. Each step on the scale changes the weight by about 1.25 times, which works out to roughly 10% more or less CPU per step.

![How nice decides CPU share, top to bottom. Two busy processes both want the same CPU. The scheduler reads their nice values, the API at 0 and the report job at 10. The nice value becomes a weight, highlighted in yellow: 1024 versus 110. CPU time is shared in proportion to weight. The result, in a black box, is about 90% and 10%.](../images/linux-nice-renice/1796021274683-504390837.png)

*Nice values are converted to weights, and weights decide the split of a busy CPU.*

| Nice value | Kernel weight | Share against one nice 0 process on a busy CPU |
|---|---|---|
| -20 | 88761 | about 99% |
| -5 | 3121 | about 75% |
| 0 (default) | 1024 | 50% |
| 5 | 335 | about 25% |
| 10 | 110 | about 10% |
| 19 | 15 | about 1.4% |

Read the last row carefully. A nice 19 process competing with a nice 0 process on the same CPU gets only about 1.4% of it. When the nice 0 process goes idle, the nice 19 process gets the whole CPU again. That is exactly the behaviour Yash wanted: the API first, the report whenever the CPU is free.

You will also see a **PR** column in `top`. For normal processes it is simply **20 plus the nice value**, so nice 0 shows PR 20 and nice 19 shows PR 39. Real time processes, set with `chrt`, show `rt` instead and are not controlled by nice at all.

---

## 3. Starting a Process With nice

Run `nice` with no arguments to see the niceness of your current shell. Run it with `-n` to start a command at a chosen value. If you leave out `-n`, nice adds 10.

```bash
nice
nice -n 5 nice
nice -n 19 python3 /opt/invoice/invoice_export.py --workers 4 &
ps -o pid,ni,comm -p "$!"
```

*The first line prints the current niceness. The second starts nice itself at 5, so it prints 5. The third starts the export job at 19 in the background, and the last line checks the value.*

On an Ubuntu 24.04 server the output looks like this; your PID will differ.

```plaintext
0
5
[1] 5120
    PID  NI COMMAND
   5120  19 python3
```

Child processes inherit the nice value of their parent. Yash's job used four worker processes created by Python's `multiprocessing`, and all four started at 19 because the parent did. That is the cleanest way to lower the priority of a whole job: set it once at the start.

```bash
ps -eo pid,ppid,ni,pcpu,comm --sort=-pcpu | head -6
```

*List the busiest processes with their parent PID, nice value and CPU usage.*

```plaintext
    PID    PPID  NI %CPU COMMAND
   5121    5120  19 96.2 python3
   5122    5120  19 95.8 python3
   5123    5120  19 95.1 python3
   5124    5120  19 94.7 python3
   1432       1   0 41.3 java
```

The workers still show high CPU here because the API was quiet at that moment. When requests arrive, the Java process at nice 0 wins every time it needs a CPU.

---

## 4. Changing a Running Process With renice

When a job is already running and hurting production, you do not have to kill it. `renice` changes its nice value in place. On Linux, `renice` comes from util-linux, and `-n` sets the new value directly.

```bash
renice -n 19 -p 5120
sudo renice -n 10 -u reports
sudo renice -n 15 -g 5120
```

*`-p` targets process IDs, `-u` every process of a user, and `-g` a process group.*

```plaintext
5120 (process ID) old priority 0, new priority 19
1002 (user ID) old priority 0, new priority 10
5120 (process group ID) old priority 19, new priority 15
```

There is a catch with `-p`. Already running children keep their old value, because renice changes only the IDs you give it. Find the children and renice them too, for example with `pgrep`.

```bash
pgrep -f invoice_export.py | xargs -r renice -n 19 -p
```

*`pgrep -f` matches the full command line. `xargs -r` skips renice when nothing matches.*

#### Threads have their own nice value

On Linux the nice value is really stored per thread. `renice -p` on a multi threaded program such as a JVM changes the thread whose ID equals the PID, and the other existing threads keep their value. You can see it with `ps -L`.

```bash
ps -L -o tid,ni,comm -p 1432 | head -4
```

```plaintext
    TID  NI COMMAND
   1432  10 java
   1433   0 java
   1434   0 java
```

For multi threaded services, set the value before they start: use `nice` on the command or `Nice=` in the systemd unit, so every thread is created with it.

#### Renice from top

Inside `top`, press `r`, type the PID, press Enter, then type the new nice value. The **NI** column changes immediately and **PR** follows it.

```plaintext
    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   1432 app       20   0 3125440   1.2g  31204 S  88.1  31.2  12:04.51 java
   5121 reports   39  19  412860  98304  12288 R   3.0   2.5   0:41.22 python3
```

---

## 5. Who Is Allowed to Change What

Linux makes it easy to be nicer and hard to be greedier. Any user can raise the nice value of their own processes. Lowering it, even back to where it was, needs root or the `CAP_SYS_NICE` capability.

![Permission decision for changing a nice value. A black header reads change a nice value. A yellow decision asks: is the new number higher than now? If yes, nicer, any user can do it on their own processes. If no, greedier, it needs root or CAP_SYS_NICE. A grey box below adds: or a nice limit in limits.conf.](../images/linux-nice-renice/1796021275424-809008553.png)

*Being nicer is free. Being greedier needs privilege.*

```bash
renice -n 19 -p 5120
renice -n 0 -p 5120
```

*As the normal user that owns the process.*

```plaintext
5120 (process ID) old priority 0, new priority 19
renice: failed to set priority for 5120 (process ID): Permission denied
```

If a team genuinely needs to raise priority without full sudo, an admin can allow it with the `nice` item in `/etc/security/limits.conf`, for example `@dbadmins hard nice -5`, which lets that group go down to -5. Use this rarely. Handing out negative nice values is how a server ends up with five "most important" processes.

---

## 6. Making It Permanent: systemd and ionice

Typing `nice` by hand works once. For a scheduled job, put the priority in the systemd unit so it applies every run, to every process and thread the job creates.

```bash
sudo tee /etc/systemd/system/invoice-export.service > /dev/null <<'EOF'
[Unit]
Description=Afternoon invoice export

[Service]
Type=oneshot
User=reports
Nice=19
IOSchedulingClass=idle
ExecStart=/usr/bin/python3 /opt/invoice/invoice_export.py --workers 4
EOF
sudo systemctl daemon-reload
sudo systemctl start invoice-export.service
systemctl show -p Nice invoice-export.service
```

*`Nice=19` sets the CPU niceness. `IOSchedulingClass=idle` asks for disk time only when nobody else wants it.*

```plaintext
Nice=19
```

#### CPU priority is not disk priority

If a job hammers the disk rather than the CPU, nice alone will not help much. `ionice` sets the I/O class: `-c3` is idle, `-c2 -n7` is the lowest best effort level. You can combine both on one command.

```bash
nice -n 19 ionice -c3 tar -czf /backup/uploads.tar.gz /srv/uploads
ionice -p 5120
```

```plaintext
idle
```

I/O priorities only have a strong effect when the disk uses a scheduler that honours them, such as BFQ. Many cloud NVMe disks use `none` or `mq-deadline`, so check `cat /sys/block/nvme0n1/queue/scheduler` before you count on it.

> **Note**
> 
> On systemd machines, services also live in cgroups. If someone has set `CPUWeight=` on services, the cgroup weights decide the split between those services first, and nice decides the split between processes inside the same group.

---

## 7. Yash's Afternoon, Replayed Properly

Here is how Yash fixed the 1 PM slowdown for good, without moving the job back to the night.

1. **Confirm the cause:** `top` showed four `python3` workers near 100% CPU and the API at PR 20, NI 0.
2. **Stop the bleeding:** `pgrep -f invoice_export.py | xargs -r renice -n 19 -p` pushed the running job behind the API. Latency dropped within seconds.
3. **Check the disk too:** `iostat -x 5` showed the disk mostly idle, so the problem really was CPU.
4. **Make it permanent:** wrote the unit above with `Nice=19` and `IOSchedulingClass=idle`, and a timer for 13:00.
5. **Verify the next day:** `ps -eo pid,ni,comm | grep python3` showed all workers at 19 from the start.
6. **Measure:** the API p95 stayed at 210 ms during the run, and the job took 41 minutes instead of 35.

> 💡 **Why six extra minutes is a win**
> 
> The report job lost six minutes because it now waits whenever the API needs a CPU. In exchange, 3,200 riders never noticed it was running. Priority is a trade: you decide which work is allowed to wait, instead of letting the kernel treat everything as equal.

---

## 8. Common Myths

**✅ Pros**

- Reality: nice only matters when CPUs are busy; an idle server runs a nice 19 job at full speed.
- Reality: a higher nice number means a lower priority, and 19 is the lowest.
- Reality: nice shares CPU time; memory and network are untouched.
- Reality: any user can make their own processes nicer without sudo.

**❌ Cons**

- Myth: nice 19 always makes a job run slower.
- Myth: a bigger nice number means more important.
- Myth: nice limits how much RAM a process can use.
- Myth: you always need root to use nice or renice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renicing only the parent PID | Running worker processes keep nice 0 | Renice all of them with pgrep and xargs, or start the job with nice |
| Renicing a JVM with -p | Only one thread changes, the rest stay at 0 | Set Nice= in the unit and restart the service |
| Using nice for a disk heavy backup | The disk is still saturated and the app still lags | Add ionice -c3 or IOSchedulingClass=idle |
| Giving the app nice -20 instead | System daemons like sshd can starve during a spike | Make the background job nicer and leave the app at 0 |
| Expecting nice to fix a memory leak | The process still gets killed by the OOM killer | Use memory limits such as MemoryMax= and fix the leak |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a nice value? | Range -20 to 19, default 0, higher means lower priority, only matters under CPU contention |
| nice vs renice? | nice sets it at start, renice changes a running process by PID, user or group |
| Why can't a normal user lower nice? | Lowering needs root or CAP_SYS_NICE, raising is allowed, limits.conf can grant a range |
| What is PR in top? | For normal processes PR is 20 plus NI, real time tasks show rt |
| A backup slows the app. What do you do? | Check CPU vs disk, use nice and ionice, then make it permanent in the unit file |

#### A weak answer and a strong one

> nice makes a process slower so other processes are faster. You use renice to change it.

> nice sets a process's niceness from -20 to 19 at start, and renice changes it on a running process. The scheduler turns niceness into a weight, so a nice 19 job gets about 1.4% of a CPU against a nice 0 app, but the full CPU when the app is idle. I once moved a 1 PM export job to nice 19 with ionice idle through Nice= and IOSchedulingClass= in its systemd unit, and the API p95 stayed near 200 ms during the run.

The strong answer explains that nice is about sharing, not slowing, shows the permission rule indirectly, and ends with a real change and a measured result.

---

## 11. Try This Today

This works on any Linux VM, WSL or a free tier cloud instance and takes about 10 minutes. It pins two busy loops to one CPU so you can watch the weights at work.

```bash
taskset -c 0 yes > /dev/null &
taskset -c 0 nice -n 10 yes > /dev/null &
sleep 30
ps -o pid,ni,pcpu,comm -C yes
pkill yes
```

*`taskset -c 0` forces both onto CPU 0 so they must compete. `pkill yes` cleans up at the end.*

```plaintext
    PID  NI %CPU COMMAND
   7310   0 90.1 yes
   7311  10  9.7 yes
```

- **Then:** repeat with `nice -n 19` and check that the share drops to about 1 to 2%.
- **Then:** run one `yes` alone at nice 19 and confirm it gets nearly 100% because nothing competes.
- **Finally:** try `renice -n 0 -p` on your nice 19 loop as a normal user and read the permission error.

---

## 12. Key Takeaways

- Nice values go from -20 (greediest) to 19 (nicest), and the default is 0.
- The scheduler turns nice into weights; nice 19 against nice 0 gets about 1.4% of a busy CPU.
- nice sets the value at start and children inherit it; renice changes running processes by PID, user or group.
- Any user can be nicer; being greedier needs root, CAP_SYS_NICE or a limits.conf nice entry.
- For scheduled jobs, use Nice= and IOSchedulingClass= in the systemd unit, and remember nice does not touch disk or memory.
- Next up is **Zombie & Orphan Processes**, which shows what happens when a process finishes but its parent never collects it, and how to clean that up.
