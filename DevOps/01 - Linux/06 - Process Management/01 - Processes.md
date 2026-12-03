# Processes

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-processes

Dev worked as the only DevOps engineer at an edtech startup in Hyderabad. The company's mock test platform ran on a single 4 vCPU, 8 GB Ubuntu server on AWS, with a Node.js API that usually answered in about 120 ms. On a Sunday at 9 PM, 18,000 students started a national level mock test. By 9:06 PM the API was taking 6 seconds per request and the support inbox had 400 angry emails.

Dev restarted the Node API twice. Each restart bought about 30 seconds of relief and then the slowness came back. `uptime` showed a load average of 38 on a machine with 4 CPUs. Something was eating the server, but Dev was looking only at the one program everybody cared about. The real answer was in a list Dev had never read carefully: the list of every process running on the box.

![Map of this topic. In the centre is Processes. Around it are six parts: program vs process, a file on disk vs a running copy. What the kernel tracks, PID, owner, memory and files. Birth and death with fork, exec, exit and wait. Process states R, S, D, T and Z. Finding the culprit with ps, pgrep and pkill. And interview questions, what they really ask.](../images/linux-processes/1796021391850-173100413.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Process Actually Is

> 💡 **In one line**
> 
> A process is a running instance of a program: the program's code loaded into memory, plus its own process ID, owner, memory, open files and state, all managed by the Linux kernel.

A **program** is just a file on disk, like `/usr/sbin/nginx` or `/usr/bin/python3`. It does nothing by itself. A **process** is what you get when the kernel loads that file into memory and starts running it. One program can become many processes at the same time. A single nginx install on a busy server usually runs one master process and one worker process per CPU core, all from the same file.

Every command you type becomes a process too. When you run `ls`, a process is created, it prints the listing and it ends, usually in a few milliseconds. Long running processes such as web servers, databases and agents keep running for days and are called **daemons** or **services**.

> A program is a recipe card. A process is someone actually cooking from it, using the stove, the counter and the ingredients right now.

---

## 2. What the Kernel Tracks for Every Process

For each process the kernel keeps a record of everything it needs to run and to be controlled.

| What is tracked | Example | Why you care |
|---|---|---|
| PID | 2210 | The number you use to inspect or stop it |
| PPID | 1 | Which process started it |
| Owner (UID) | node, reports, root | Decides what files it can touch |
| State | R running, S sleeping | Tells you if it is busy, waiting or stuck |
| Memory | 336 MB resident | Spots leaks and memory hogs |
| Open files and sockets | 87 file descriptors | Log files, network connections, too many open files errors |
| Working directory and environment | /opt/api, NODE_ENV=production | Explains relative paths and config |

Linux shows all of this as files under `/proc/<PID>/`. Nothing there is stored on disk; the kernel builds the content when you read it. The outputs below are from an Ubuntu 24.04 server; your PIDs and numbers will differ.

```bash
grep -E '^(Name|State|Pid|PPid|Uid|VmRSS|Threads)' /proc/2210/status
```

*Read key fields for PID 2210 straight from the kernel.*

```plaintext
Name:	node
State:	S (sleeping)
Pid:	2210
PPid:	1
Uid:	998	998	998	998
VmRSS:	  336112 kB
Threads:	11
```

```bash
ls -l /proc/2210/cwd
sudo ls /proc/2210/fd | wc -l
```

*`cwd` is a link to the working directory, and `fd` holds one entry per open file or socket.*

```plaintext
lrwxrwxrwx 1 node node 0 Nov 29 09:02 /proc/2210/cwd -> /opt/api
87
```

A parent PID of 1 means systemd started it. The four Uid numbers are the real, effective, saved and file system UIDs, all 998 here because the service runs as the `node` user.

---

## 3. How a Process Is Born and Dies

Linux creates new processes in two steps. First a parent calls `fork()`, and the kernel makes a near exact copy of it with a new PID. Then the copy calls `exec()` to replace its code with a different program. When you type `python3 report.py`, your bash shell forks, and the child execs python3.

![Process lifecycle in two rows. Top row: a parent process such as bash or cron, then yellow fork, where the kernel makes a copy, then yellow exec, where the copy loads a new program. Bottom row: running, using CPU, memory and files, then exit, where it stays a zombie until reaped, then the black final box, the parent calls wait and the entry is removed.](../images/linux-processes/1796021392621-298428731.png)

*Every process except the very first is created by fork and exec.*

When the program finishes it calls `exit()` with an exit code. The kernel frees its memory, but keeps a tiny entry until the parent reads that exit code with `wait()`. In between, the process is a **zombie**. Zombies use no CPU or memory, only a slot in the process table, and a later topic covers them in detail.

The first process, PID 1, is started directly by the kernel at boot. On almost every modern distribution that is `systemd`, and every other process on the system descends from it.

---

## 4. Process States

At any moment a process is in one state. You see it as a letter in the `STAT` column of `ps` or the `S` column of `top`.

| Letter | State | What it usually means |
|---|---|---|
| R | Running or runnable | Using a CPU or waiting in line for one |
| S | Interruptible sleep | Waiting for something, like a network request; most processes are here |
| D | Uninterruptible sleep | Waiting on disk or NFS I/O; cannot be killed until the I/O returns |
| T | Stopped | Paused by Ctrl+Z or a SIGSTOP signal |
| Z | Zombie | Finished, waiting for the parent to collect its exit code |
| I | Idle kernel thread | Kernel worker with nothing to do; harmless |

```bash
ps -eo stat= | cut -c1 | sort | uniq -c
```

*Count processes by state using the first letter of STAT.*

```plaintext
     41 I
     38 R
    152 S
```

This was Dev's server during the incident. On a healthy 4 CPU machine you rarely see more than a handful of processes in R at once. Thirty eight runnable processes fighting for 4 CPUs is exactly why the load average was 38 and every request had to wait in line.

---

## 5. Finding Processes on a Busy Server

You will meet `ps`, `top` and `kill` in depth in the coming topics. For now, here are the four commands that answer "what is eating this server?".

#### Sort everything by CPU

```bash
ps aux --sort=-%cpu | head -5
```

*All processes from all users, highest CPU first.*

```plaintext
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
node        2210 31.4  4.1 1294820 336112 ?      Rsl  09:02 229:50 node /opt/api/server.js
reports    39812 10.4  1.9 912344 158220 ?       R    18:10  19:08 /usr/bin/python3 /opt/reports/make_scorecards.py
reports    40177 10.3  1.9 911876 157964 ?       R    18:15  18:26 /usr/bin/python3 /opt/reports/make_scorecards.py
reports    40533 10.3  1.9 912100 158032 ?       R    18:20  17:55 /usr/bin/python3 /opt/reports/make_scorecards.py
```

The Node API looked like the top consumer, so Dev kept restarting it. But `%CPU` in `ps` is averaged over each process's lifetime, and the rows below it were the same script again and again.

#### Count and list copies of a program

```bash
pgrep -c -u reports python3
pgrep -a -u reports python3 | head -3
```

*`-c` counts matches, `-a` shows the full command line, `-u` filters by owner.*

```plaintext
37
39812 /usr/bin/python3 /opt/reports/make_scorecards.py
40177 /usr/bin/python3 /opt/reports/make_scorecards.py
40533 /usr/bin/python3 /opt/reports/make_scorecards.py
```

#### Stop them politely

```bash
sudo pkill -TERM -u reports python3
pgrep -c -u reports python3
```

*`SIGTERM` asks each process to finish cleanly. Use `-KILL` only if they ignore it.*

```plaintext
0
```

> **Note**
> 
> pgrep prints 0 and exits with status 1 when nothing matches. That is not an error, it is the answer you wanted.

---

## 6. Programs, Processes, Threads and Services

These four words get mixed up all the time, including in interviews.

| Term | What it is | Example | How to see it |
|---|---|---|---|
| Program | An executable file on disk | /usr/bin/python3 | ls -l, file |
| Process | A running program with its own PID and memory | PID 39812 running a script | ps, pgrep, /proc |
| Thread | A unit of work inside a process, sharing its memory | 11 threads inside the Node API | ps -eLf, top -H |
| Service | A long running process managed by systemd | nginx.service, ssh.service | systemctl status |

Threads of one process share memory, so they are cheap to create and talk to each other quickly, but a bad write can corrupt the whole process. Separate processes are isolated from each other's memory. That is why browsers and web servers often split work across several processes for safety.

---

## 7. Dev's Exam Night, Fixed Properly

The culprit was a cron job that generated PDF scorecards every 5 minutes. On normal days a run took 2 minutes. During the exam rush each run took longer than 5 minutes, so cron started a new copy before the old one finished. Every copy made the next one slower, and by 9 PM 37 copies were running and holding 5.6 GB of RAM.

1. **Look at the whole box:** `uptime`, then `ps aux --sort=-%cpu | head` instead of staring at one service.
2. **Count the copies:** `pgrep -c -u reports python3` showed 37.
3. **Stop the pile up:** `sudo pkill -TERM -u reports python3`, then confirm the count is 0.
4. **Watch recovery:** within 2 minutes the load average fell below 4 and API latency returned to about 130 ms.
5. **Fix the cause:** wrap the cron job in `flock -n` so a new run exits if the old one is still going.
6. **Add a guard:** a small check script that warns when more than one copy is running.

```plaintext
*/5 * * * * flock -n /run/lock/scorecards.lock /usr/bin/python3 /opt/reports/make_scorecards.py >> /var/log/scorecards/run.log 2>&1
```

*The new crontab line for the `reports` user. `flock -n` gives up at once if the lock is held.*

![Decision flow for the fixed cron job. Cron fires every 5 minutes. A yellow decision box asks flock -n, is the lock free? If yes, the black box says run the report, and the lock is released at exit. If no, a white box says exit at once because the previous run is still going, which leads to the result: never more than one copy.](../images/linux-processes/1796021393251-443272241.png)

*flock turns an unlimited pile of copies into at most one.*

```bash
#!/usr/bin/env bash
set -euo pipefail

user="reports"
name="python3"
count=$(pgrep -c -u "$user" "$name" || true)
echo "running copies: ${count}"
if [ "${count}" -gt 1 ]; then
  echo "WARNING: ${count} copies of ${name} running as ${user}"
  pgrep -a -u "$user" "$name"
fi
```

*`check-copies.sh`: run it from monitoring or by hand during an incident.*

```plaintext
running copies: 1
```

The next mock test had 22,000 students. The scorecard job ran slowly again, but flock skipped the overlapping runs, the load average stayed under 3 and nobody emailed support.

> 💡 **What changed**
> 
> Dev stopped treating the server as one application and started treating it as a list of processes competing for the same 4 CPUs and 8 GB of RAM. The first question in any slowdown is now: which processes are running, how many, and who started them?

---

## 8. Common Myths

**✅ Pros**

- Reality: one program can run as many processes, each with its own PID.
- Reality: zombies use no CPU or memory, only a process table slot.
- Reality: high load can come from many small processes, not one big one.
- Reality: a process in D state cannot be killed until its I/O finishes.

**❌ Cons**

- Myth: a program and a process are the same thing.
- Myth: zombie processes eat RAM and must be killed right away.
- Myth: the slow app is always the process using the most CPU.
- Myth: kill -9 can stop absolutely any process instantly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting the main app first | The real culprit keeps running | Check the whole process list before restarting anything |
| Reading %CPU in ps as live usage | Old processes look quiet or busy wrongly | Use top for live CPU, ps for a snapshot |
| Jumping straight to kill -9 | No cleanup, half written files and locks | Send SIGTERM first, KILL only if ignored |
| Cron jobs with no overlap guard | Slow runs pile up into dozens of copies | Wrap jobs in flock -n or use a systemd timer |
| Using pgrep -f with a loose pattern | Matches shells and unrelated commands | Match by process name and owner with -u |

---

## 10. Interview Questions on This Topic

Process questions usually come as "the server is slow, what do you do?".

| Question | What a strong answer includes |
|---|---|
| Program vs process? | File on disk vs running instance with PID, memory and state |
| How is a new process created? | fork copies the parent, exec loads the new program |
| What are the main process states? | R, S, D, T, Z, and what D and Z mean in practice |
| Process vs thread? | Threads share memory inside one process; processes are isolated |
| Load average is 38 on 4 CPUs. What next? | uptime, ps sorted by CPU, count runnable processes, find the parent or scheduler |

#### A weak answer and a strong one

> A process is a program that is running. I check it with top and kill it if it is using too much CPU.

> A process is a running instance of a program with its own PID, owner, memory and open files, which the kernel exposes under /proc. It is created by fork and exec and ends with exit, staying a zombie until the parent calls wait. Once a server of ours hit load 38 on 4 CPUs; ps and pgrep showed 37 overlapping cron copies, so I stopped them with SIGTERM and added flock so it could not happen again.

The strong answer defines the term, explains the lifecycle and shows a real debugging habit with a lasting fix.

---

## 11. Try This Today

Use WSL, a local VM or a free tier Ubuntu instance. About 15 minutes.

- **Make processes:** run `sleep 600 &` three times, then `pgrep -a sleep` to see three PIDs from one program.
- **Read /proc:** pick one PID and run `grep -E '^(Name|State|PPid|VmRSS)' /proc/PID/status`.
- **Count states:** run `ps -eo stat= | cut -c1 | sort | uniq -c` and explain each letter you see.
- **Clean up:** run `pkill -TERM sleep` and confirm with `pgrep -c sleep` that the answer is 0.

---

## 12. Key Takeaways

- A program is a file; a process is a running instance of it with its own PID, owner, memory and open files.
- Processes are born with fork and exec and end with exit and the parent's wait.
- The STAT letters R, S, D, T and Z tell you whether a process is busy, waiting, stuck, paused or finished.
- /proc/PID shows what the kernel knows about any process.
- In a slowdown, look at the whole process list and count copies before restarting anything.
- Next up is **PID & PPID**, which explains how process IDs are assigned and how every process is linked to the parent that started it.
