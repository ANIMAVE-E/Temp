# Process Management

*Scripting › Linux Process Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-process-management

Saanvi was a DevOps engineer at an edtech company in Hyderabad. One EC2 instance ran two Java programs: the quiz API that students hit during live tests, and a Kafka consumer that saved their answers to the database. Deploys were done by a Bash script that a former colleague had written. Its stop step was one line: `kill -9 $(pgrep java)`.

On a Sunday mock test with 12,000 students, Saanvi pushed a small API fix at 11:05 AM. The script killed both Java processes, not just the API. The consumer died in the middle of a batch, and because `-9` gives a process no chance to clean up, it never committed its last offsets or flushed its buffer. Students saw a spinning wheel for 25 minutes while Saanvi worked out why answers were missing, then replayed 3,800 submissions by hand. The API fix itself was two lines. The process handling around it was the real bug.

![Map of this topic. At the top is a black header node, Process Management. Below it, inside a dashed box, are six parts in two rows of three. Top row: what a process is, PID, PPID, owner and state. Finding processes, ps, pgrep and ss. Life cycle and states, R, S, D, T and Z. Bottom row: stopping and priority, kill, pkill, nice and renice. Saanvi's restart script, PID file, TERM, then KILL. Interview questions, what they really ask.](../images/scripting-process-management/1796034296124-63212868.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Process Actually Is

> 💡 **In one line**
> 
> A process is a running instance of a program, with its own PID, parent, owner, memory and state, and process management is finding, controlling, prioritising and safely stopping those processes.

A program is a file on disk, like `/usr/bin/java`. When you run it, the kernel creates a process for it. Two copies of the same program are two separate processes with two different PIDs. That is exactly why `pgrep java` found both of Saanvi's apps.

- **PID:** the process ID, a number the kernel assigns. PID 1 is the init system, which is systemd on most modern distributions.
- **PPID:** the parent's PID. Every process except PID 1 has a parent that started it.
- **Owner:** the user the process runs as. It decides which files it can touch and who can signal it.
- **State:** running, sleeping, stopped or zombie, shown as a letter in ps.

Everything the kernel knows about a process is also visible as files under `/proc/<PID>/`, which is where tools like ps get their data.

---

## 2. Finding Processes: ps, pgrep and ss

#### ps with the columns you need

```bash
ps -eo pid,ppid,user,stat,%cpu,%mem,etime,args --sort=-%mem | head -4
```

*`-e` means every process, `-o` picks columns, `--sort=-%mem` puts the biggest memory users first.*

```plaintext
    PID    PPID USER     STAT %CPU %MEM     ELAPSED COMMAND
  48213       1 quiz     Sl   23.4 27.8  3-04:12:55 java -Xms512m -Xmx1g -jar /opt/quiz-api/quiz-api.jar
  48390       1 quiz     Sl    6.1 14.2  3-04:11:02 java -jar /opt/quiz-consumer/consumer.jar
    812       1 root     Ssl   0.8  1.1 12-19:40:17 /usr/bin/containerd
```

That output is from Saanvi's Ubuntu 24.04 server; your PIDs and numbers will differ. `ps -ef` and `ps aux` are the two quick forms you will see in most runbooks, and `ps -ef --forest` or `pstree -p` show who started whom.

#### pgrep: match by name, command line or user

```bash
pgrep java
pgrep -a java
pgrep -f quiz-api.jar
pgrep -u quiz -l
```

```plaintext
48213
48390
48213 java -Xms512m -Xmx1g -jar /opt/quiz-api/quiz-api.jar
48390 java -jar /opt/quiz-consumer/consumer.jar
48213
48213 java
48390 java
```

By default pgrep matches only the process name, which is cut to 15 characters. `-f` matches the full command line, `-a` prints it, `-x` demands an exact name match and `-u` filters by user. That `-f quiz-api.jar` line is the one Saanvi needed.

#### Which process owns a port?

```bash
sudo ss -ltnp 'sport = :8080'
```

```plaintext
State  Recv-Q Send-Q Local Address:Port Peer Address:Port Process
LISTEN 0      100                *:8080            *:*     users:(("java",pid=48213,fd=45))
```

---

## 3. Process Life Cycle and States

On Linux a new process is born when a parent calls `fork()`, which makes a copy, and the child then calls `exec()` to load a different program. When it ends, it stays as a zombie until the parent collects its exit status.

![Two rows. Top row from left to right: parent, such as bash or systemd. Then fork, where the child gets a PID, in yellow. Then exec, where the child loads a program such as java, in yellow. This flows to the bottom row from left to right: runs and sleeps, states R and S. Then exit, a grey node where the process stays a zombie until reaped. Then the black node, reaped, where the PID is free again.](../images/scripting-process-management/1796034296816-440425685.png)

*Every command you type follows this path, from fork to reaped.*

| STAT letter | Meaning | What it tells you |
|---|---|---|
| R | Running or ready to run | Using or waiting for CPU |
| S | Interruptible sleep | Waiting for input, a timer or the network. Most processes sit here |
| D | Uninterruptible sleep | Stuck in disk or NFS I/O. Even kill -9 waits until it returns |
| T | Stopped | Paused by Ctrl+Z or SIGSTOP |
| Z | Zombie | Finished, but the parent has not read its exit status yet |
| s, l, +, N, < | Extra flags | Session leader, multi threaded, foreground, low priority, high priority |

> **Note**
> 
> A zombie uses no CPU or memory beyond a slot in the process table, and you cannot kill it because it is already dead. Fix the parent, or stop the parent so PID 1 adopts and reaps the zombie.

---

## 4. Stopping Processes: kill and pkill

`kill` sends a signal to a PID. The default is SIGTERM (15), which politely asks the process to finish its work and exit. SIGKILL (9) is removed by the kernel straight away, with no cleanup. The Signals topic covers the full list; for process management you mostly need these.

```bash
kill 48213
kill -0 48213 && echo alive
kill -9 48213
pkill -f quiz-api.jar
pkill -u intern
```

*Graceful stop, check if a PID exists, force kill, stop by full command line, stop everything a user runs.*

`kill -0` sends no signal at all. It only checks that the PID exists and that you are allowed to signal it, which makes it perfect inside scripts. Always try TERM first, wait, and only then use KILL.

> kill -9 is the fire extinguisher, not the light switch.

---

## 5. Priority: nice and renice

Every process has a nice value from -20 to 19. The default is 0. A higher nice value means the process is nicer to others and gets less CPU when the machine is busy. Only root can lower a nice value.

```bash
nice -n 10 tar -czf /backup/uploads-$(date +%F).tar.gz /srv/uploads
sudo renice -n 5 -p 48390
ps -o pid,ni,args -p 48390
```

*Start a backup at low priority, push the consumer slightly down, then confirm.*

```plaintext
48390 (process ID) old priority 0, new priority 5
    PID  NI COMMAND
  48390   5 java -jar /opt/quiz-consumer/consumer.jar
```

For disk heavy jobs, `ionice -c3` puts a process in the idle I/O class so it only reads and writes when nobody else needs the disk. nice changes the CPU share, not memory, so it will not save a box that is running out of RAM.

---

## 6. Saanvi's Safe Restart Script

After the mock test, Saanvi rewrote the stop step around one rule: only ever touch the exact process this script started.

![Two rows. Top row from left to right: a black node, read the PID file quiz-api.pid. Then alive, checked with kill minus 0; if not, clear the stale file. Then a yellow node, right program, checked against the command line; if not, refuse and exit 1. This flows to the bottom row from left to right: a yellow node, send TERM and wait up to 30 seconds. Then a grey node, still alive, then send KILL. Then the black final node, start the app and save the new PID.](../images/scripting-process-management/1796034297486-673966264.png)

*The script checks identity before it sends any signal, and uses KILL only as a last resort.*

```bash
#!/usr/bin/env bash
set -euo pipefail

app_dir=/opt/quiz-api
pid_file="$app_dir/quiz-api.pid"
jar="$app_dir/quiz-api.jar"
log="$app_dir/logs/quiz-api.log"

stop_app() {
  if [ ! -f "$pid_file" ]; then
    echo "no pid file, nothing to stop"
    return 0
  fi
  pid=$(cat "$pid_file")
  if ! kill -0 "$pid" 2>/dev/null; then
    echo "stale pid file for $pid, removing"
    rm -f "$pid_file"
    return 0
  fi
  if ! ps -p "$pid" -o args= | grep -qF "$jar"; then
    echo "pid $pid is not quiz-api, refusing to kill" >&2
    exit 1
  fi
  echo "sending TERM to $pid"
  kill -TERM "$pid"
  for _ in $(seq 1 30); do
    kill -0 "$pid" 2>/dev/null || break
    sleep 1
  done
  if kill -0 "$pid" 2>/dev/null; then
    echo "still running after 30s, sending KILL"
    kill -KILL "$pid"
  fi
  rm -f "$pid_file"
}

start_app() {
  nohup java -Xms512m -Xmx1g -jar "$jar" >> "$log" 2>&1 &
  echo $! > "$pid_file"
  echo "started quiz-api with pid $(cat "$pid_file")"
}

stop_app
start_app
```

*restart-quiz-api.sh, run as the quiz user. It passes shellcheck.*

```plaintext
sending TERM to 48213
started quiz-api with pid 49107
```

1. **Remember the PID:** `$!` holds the PID of the last background command, saved to a PID file.
2. **Check it is alive:** `kill -0` catches a stale PID file left by a crash.
3. **Check it is the right program:** PIDs get reused, so compare the command line before signalling.
4. **Stop gracefully:** SIGTERM lets the app finish requests and close connections.
5. **Escalate only on timeout:** SIGKILL after 30 seconds, never first.

> 💡 **What changed**
> 
> The next Sunday test had 14,500 students and three deploys during it. The consumer never restarted, because the script could no longer reach it. A process you did not start is not yours to kill.

---

## 7. Letting systemd Manage It

A PID file script works, but on a modern server the cleaner answer is to let systemd own the process. It tracks the PID for you, restarts on failure and stops services with TERM before KILL.

```plaintext
[Unit]
Description=Quiz API
After=network.target

[Service]
User=quiz
WorkingDirectory=/opt/quiz-api
ExecStart=/usr/bin/java -Xms512m -Xmx1g -jar /opt/quiz-api/quiz-api.jar
Restart=on-failure
KillSignal=SIGTERM
TimeoutStopSec=30

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/quiz-api.service*

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now quiz-api
systemctl status quiz-api --no-pager | head -4
```

```plaintext
● quiz-api.service - Quiz API
     Loaded: loaded (/etc/systemd/system/quiz-api.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-11-29 10:02:11 IST; 4min ago
   Main PID: 49107 (java)
```

| Approach | Survives reboot | Restarts on crash | Good for |
|---|---|---|---|
| `nohup cmd &` | No | No | Quick one off jobs |
| Script with PID file | Only with extra work | No | Legacy boxes, learning |
| systemd service | Yes | Yes, with `Restart=` | Long running services on VMs |
| Container on Kubernetes | Yes | Yes, by the kubelet | Apps already in containers |

---

## 8. Common Myths

**✅ Pros**

- Reality: SIGTERM first gives apps time to save work; SIGKILL is the last step.
- Reality: a zombie is already dead; only its parent can clear it.
- Reality: pgrep java matches every Java process on the box.
- Reality: renice often fixes a noisy job without stopping anything.

**❌ Cons**

- Myth: kill -9 is the normal way to stop a process.
- Myth: kill -9 removes a zombie process.
- Myth: pgrep java finds just my application.
- Myth: a CPU hungry process must always be killed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| `kill -9 $(pgrep java)` | Every Java process dies with no cleanup | Target one PID and send TERM first |
| Trusting an old PID file | The PID may now belong to another process | Check with kill -0 and ps -o args= |
| `ps aux \| grep app \| kill` style pipelines | grep matches itself and wrong lines | Use pgrep -f or pkill -f with a specific pattern |
| Starting services with nohup on a server | Nothing restarts them after a crash or reboot | Write a systemd unit |
| Using killall on a shared box | Matches by name across all users | Filter by user with pkill -u or use PIDs |

---

## 10. Interview Questions on This Topic

Process questions are a favourite in Linux and SRE rounds because they show how careful you are in production.

| Question | What a strong answer includes |
|---|---|
| Process vs program vs thread? | Program is a file, a process is a running instance with a PID, threads share one process's memory |
| What is a zombie and an orphan? | Zombie waits for the parent to reap it; an orphan is adopted by PID 1 |
| SIGTERM vs SIGKILL? | TERM can be handled for cleanup; KILL cannot be caught and skips cleanup |
| How do you find what uses port 8080? | `ss -ltnp` or `lsof -i :8080` |
| How do you lower a job's priority? | `nice` at start, `renice` later, `ionice` for disk |

#### A weak answer and a strong one

> To restart an app I find it with ps aux | grep and run kill -9 on the PID.

> I find the exact process with pgrep -f or the PID file, confirm its command line, send SIGTERM and wait for a timeout before SIGKILL. On servers I prefer a systemd unit with Restart=on-failure. I learnt this after a pgrep java pattern killed a Kafka consumer next to our API during a live test.

The strong answer shows a careful order of steps, names the better long term tool and gives a real reason the candidate cares.

---

## 11. Try This Today

About 20 minutes on WSL, Multipass or a free tier Ubuntu instance.

- **Start two sleepers:** `sleep 1000 &` and `sleep 2000 &`, then `pgrep -a sleep`.
- **Target one:** `pkill -f 'sleep 2000'` and confirm only one remains.
- **Check states:** `ps -o pid,stat,ni,args -p $(pgrep -d, sleep)` and find the S in the STAT column.
- **Play with priority:** `renice -n 10 -p $(pgrep sleep)` and check the NI column.
- **Write a unit:** turn `python3 -m http.server 8000` into a systemd service and stop it with `systemctl stop`.

---

## 12. Key Takeaways

- A process is a running program with a PID, a parent, an owner and a state.
- ps shows the details, pgrep finds PIDs precisely, and ss shows who owns a port.
- Stop with SIGTERM, wait, and use SIGKILL only on timeout.
- Check a PID's command line before you signal it, because PIDs get reused.
- nice, renice and ionice change priority without stopping anything, and systemd is the right owner for long running services.
- Next up is **Process Monitoring**, which shows how to watch CPU, memory and health of processes over time and alert before users notice.
