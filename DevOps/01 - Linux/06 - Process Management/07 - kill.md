# kill

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-kill

Kian was an SRE at a food delivery startup in Hyderabad. Every night at 11 PM a Python worker paid the day's earnings to about 4,800 delivery riders. One night the worker got stuck at 100% CPU on a single server. Kian found its PID and ran the only command they had ever used for this: `kill -9 41872`. The process vanished in a blink, and Kian went to bed.

The worker had a lock file at `/run/payout/payout.lock` to stop two runs overlapping. It removed that file when it exited, but `kill -9` gives a process no chance to do anything. The lock stayed. The hourly retries at midnight, 1 AM and 2 AM all printed "another payout run holds the lock" and quit. Riders woke up unpaid, and support got over 600 tickets before Kian deleted the file at 9 AM.

![Map of this topic. A black header node, kill, points to six parts in two rows. What kill really does, it sends signals. Graceful shutdown, TERM, wait, then KILL. Signals that matter, TERM, KILL, HUP and STOP. Containers and systemd, docker stop, pods and units. Finding the PID, pgrep, ss and jobs. Interview questions, what they really ask.](../images/linux-kill/1796021410166-412303055.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kill Actually Does

> 💡 **In one line**
> 
> kill sends a signal to a process by PID or job number, and the default signal is SIGTERM, a polite request to shut down that the process can catch and handle, not an order to die.

The name is misleading. `kill` is a messenger. A **signal** is a small numbered notice that the kernel delivers to a process. For most signals, the process can run its own *handler* code, ignore the signal, or let the default action happen, which is often to exit.

Two signals are special. **SIGKILL** and **SIGSTOP** cannot be caught, blocked or ignored. The kernel acts on them directly. That is exactly why SIGKILL always works, and exactly why it is dangerous.

There are two versions of the command. Bash has a `kill` builtin, which also understands job specs like `%1`. There is also `/usr/bin/kill` from the procps package. In an interactive shell you get the builtin.

---

## 2. The Signals You Will Actually Use

```bash
kill -l | head -4
kill -l 15
```

*`kill -l` lists signal names and numbers. Given a number, it prints the name.*

```plaintext
 1) SIGHUP	 2) SIGINT	 3) SIGQUIT	 4) SIGILL	 5) SIGTRAP
 6) SIGABRT	 7) SIGBUS	 8) SIGFPE	 9) SIGKILL	10) SIGUSR1
11) SIGSEGV	12) SIGUSR2	13) SIGPIPE	14) SIGALRM	15) SIGTERM
16) SIGSTKFLT	17) SIGCHLD	18) SIGCONT	19) SIGSTOP	20) SIGTSTP
TERM
```

| Signal | Number on x86 Linux | Can be caught? | Typical use |
|---|---|---|---|
| SIGTERM | 15 | Yes | Default for kill; ask a process to shut down cleanly |
| SIGKILL | 9 | No | Last resort when a process ignores SIGTERM |
| SIGHUP | 1 | Yes | Terminal closed; many daemons reload config on it |
| SIGINT | 2 | Yes | What Ctrl+C sends |
| SIGSTOP / SIGCONT | 19 / 18 | STOP no, CONT yes | Pause and resume a process |
| SIGUSR1 | 10 | Yes | App specific; nginx reopens its log files on it |

Signal numbers can differ between CPU architectures, so names are safer in scripts. `kill -TERM`, `kill -SIGTERM`, `kill -s TERM` and `kill -15` all send the same signal.

---

## 3. Finding the Right PID First

kill needs a target. Sending a signal to the wrong PID is worse than doing nothing, so look before you act. The outputs below are from an Ubuntu 24.04 server; your PIDs will differ.

```bash
pgrep -af payout
sudo ss -ltnp 'sport = :8080'
ps -o pid,stat,etime,%cpu,cmd -p 41872
```

*`pgrep -a` shows the PID and full command line. `ss -ltnp` shows which process owns a listening port. `ps -p` confirms details for one PID.*

```plaintext
41872 python3 /opt/payout/worker.py --date 2026-11-29
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      128          0.0.0.0:8080      0.0.0.0:*    users:(("python3",pid=41872,fd=7))
    PID STAT     ELAPSED %CPU CMD
  41872 R          41:07 99.6 python3 /opt/payout/worker.py --date 2026-11-29
```

#### Sending the signal

```bash
kill 41872
kill -TERM 41872 41873
kill %1
kill -0 41872 && echo running
```

*Plain `kill` sends SIGTERM. You can pass several PIDs, or a job spec. `kill -0` sends nothing and only checks whether the process exists and you may signal it.*

```plaintext
bash: kill: (41872) - No such process
```

That error after `kill -0` means the process is already gone. If you try to signal another user's process without sudo you see `Operation not permitted` instead. A normal user can only signal their own processes; root can signal any process.

---

## 4. SIGTERM vs SIGKILL

This is the heart of the topic, and the whole reason Kian's night went wrong.

![Two paths side by side. Left path: kill -TERM 41872, a polite request, leads to the handler running in yellow, which finishes work and closes files, then to a black node, clean exit, lock removed and data safe. Right path: kill -KILL 41872, no request, just force, leads to a grey node where the kernel ends it with no handler and no cleanup, then to a grey node, leftovers such as lock files and half writes.](../images/linux-kill/1796021410842-148432716.png)

*SIGTERM lets the program clean up. SIGKILL skips every line of cleanup code.*

|  | SIGTERM (15) | SIGKILL (9) |
|---|---|---|
| Who acts | The process, through its handler | The kernel, directly |
| Cleanup code runs | Yes, if the app handles it | Never |
| Can be ignored | Yes | No |
| Child processes | App can stop them properly | Often left behind as orphans |
| When to use | Always first | Only after SIGTERM and a wait |

> **Note**
> 
> Even SIGKILL has limits. A process in state `D` (uninterruptible sleep, usually stuck on disk or NFS I/O) dies only after that I/O returns. A zombie, state `Z`, is already dead, so no signal removes it; its parent must reap it.

---

## 5. The Graceful Shutdown Pattern

Real operators follow one rule: ask first, wait, then force. Here is that rule as a small script you can keep in `/usr/local/bin`.

```bash
#!/usr/bin/env bash
set -euo pipefail

pid="$1"
timeout="${2:-30}"

kill -TERM "$pid"
for ((i = 0; i < timeout; i++)); do
  if ! kill -0 "$pid" 2>/dev/null; then
    echo "process $pid stopped after ${i}s"
    exit 0
  fi
  sleep 1
done

echo "process $pid ignored SIGTERM for ${timeout}s, sending SIGKILL"
kill -KILL "$pid"
```

*Usage: `graceful-stop 41872 30`. It sends SIGTERM, checks once a second with kill -0, and only uses SIGKILL after the timeout.*

```plaintext
process 41872 stopped after 3s
```

![Decision flow from top to bottom. A black node, send SIGTERM with kill PID. Then wait and check with kill -0 PID every second. Then a yellow question, still running after 30 seconds? If no, a black node: done, clean exit. If yes, send SIGKILL with kill -9 PID, then clean up by hand, such as locks and temp files.](../images/linux-kill/1796021411433-904518326.png)

*Ask, wait, then force. Most well written services stop within a few seconds.*

---

## 6. Making Your Own Programs Handle SIGTERM

The pattern only helps if the program listens. This is a trimmed version of the handler Kian added to the payout worker. It finishes the rider it is paying, then exits and removes the lock.

```python
import os
import signal
import sys
from pathlib import Path

LOCK = Path("/run/payout/payout.lock")
stopping = False


def handle_term(signum, frame):
    global stopping
    stopping = True


def pay(rider_id):
    print(f"paid rider {rider_id}", flush=True)


def main():
    if LOCK.exists():
        sys.exit("another payout run holds the lock")
    LOCK.write_text(str(os.getpid()))
    signal.signal(signal.SIGTERM, handle_term)
    try:
        for line in open("/var/lib/payout/queue.txt"):
            if stopping:
                print("SIGTERM received, stopping after current rider", flush=True)
                break
            pay(line.strip())
    finally:
        LOCK.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
```

*The handler only sets a flag. The loop checks it between riders, and the finally block always removes the lock on a normal exit or a handled SIGTERM.*

In bash scripts the same idea is `trap cleanup EXIT` plus `trap 'exit 143' TERM`. Exit code 143 is 128 plus 15, the usual code for a process ended by SIGTERM. You will see 137 (128 plus 9) for SIGKILL, which is also what an out of memory kill in a container reports.

---

## 7. Other Signals, Containers and systemd

- **Reload without restart:** `sudo kill -HUP $(cat /run/nginx.pid)` makes the nginx master reread its config. Check each daemon's docs, because not every program reloads on SIGHUP.
- **Pause and resume:** `kill -STOP 41872` freezes a process and `kill -CONT 41872` resumes it, handy to take load off a busy box for a minute.
- **Whole process group:** `kill -TERM -- -41870` with a minus sign before the number signals every process in group 41870, such as a script and all its children.

| Tool | What stop does | Default grace period |
|---|---|---|
| docker stop | SIGTERM to the container's main process, then SIGKILL | 10 seconds, change with -t |
| Kubernetes pod delete | SIGTERM to containers, then SIGKILL | terminationGracePeriodSeconds, 30 seconds |
| systemctl stop | SIGTERM to the unit's processes, then SIGKILL | TimeoutStopSec, 90 seconds by default |

One container trap: your app often runs as PID 1 inside the container. The kernel does not apply default signal actions to PID 1, so an app with no SIGTERM handler simply ignores `docker stop` and gets killed after 10 seconds. Add a handler, or run with `docker run --init` so a tiny init process forwards signals.

---

## 8. Kian's Payout Night, Done Properly

A month later the worker hung again, this time on a slow bank API. Kian followed the new runbook.

1. **Identify:** `pgrep -af payout` shows PID 41872 and its date argument.
2. **Look:** `ps -o pid,stat,etime,%cpu,cmd -p 41872` shows state S, waiting, not stuck in D.
3. **Ask politely:** `graceful-stop 41872 30` sends SIGTERM.
4. **Watch the log:** "SIGTERM received, stopping after current rider" appears after 3 seconds.
5. **Verify:** `ls /run/payout/` shows no lock file, and the queue holds the 1,140 unpaid riders.
6. **Rerun:** the next hourly run starts on time and pays everyone by 12:20 AM.

> 💡 **What changed**
> 
> The command was still kill. The difference was the signal and the wait. SIGTERM gave the worker three seconds to finish one payment and remove its lock, which SIGKILL had never allowed. Zero tickets the next morning.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: kill only sends a signal; the default SIGTERM can be caught and handled.
- Reality: kill -9 skips cleanup, so locks, temp files and half writes stay behind.
- Reality: zombies and processes in D state do not respond even to SIGKILL.
- Reality: kill -0 is a safe way to check if a PID exists.

**❌ Cons**

- Myth: kill always ends a process immediately.
- Myth: kill -9 is the normal way to stop a stuck service.
- Myth: SIGKILL can remove any process, including zombies.
- Myth: kill -0 sends signal zero and may harm the process.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting with kill -9 | No cleanup, stale locks and corrupt files | Send SIGTERM, wait, then SIGKILL |
| Killing a PID from old notes | PIDs get reused, you hit another process | Check with pgrep -a or ps -p first |
| kill -9 -1 as root | Signals every process you can, almost everything | Never use -1 on a server |
| Killing systemd services by PID | systemd may restart it or mark it failed | Use systemctl stop or restart |
| App with no SIGTERM handler in Docker | Every stop waits 10 seconds and then SIGKILL | Handle SIGTERM or use --init |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does kill do by default? | Sends SIGTERM (15), which the process can catch |
| kill vs kill -9? | TERM allows cleanup; KILL is handled by the kernel, cannot be caught, no cleanup |
| Why won't kill -9 remove a process? | Zombie needs its parent to reap it; D state waits on I/O |
| What does exit code 137 mean in a pod? | 128 plus 9, killed by SIGKILL, often OOMKilled or grace period over |
| How do you stop a service safely? | systemctl stop, or TERM, wait with kill -0, then KILL |

#### A weak answer and a strong one

> kill is used to kill a process. If it does not die, use kill -9, which kills it forcefully.

> kill sends a signal, SIGTERM by default, which lets the app finish work and clean up. SIGKILL is handled by the kernel and skips all cleanup, so I use it only after SIGTERM and a timeout. I once caused a payout outage with kill -9 because a lock file stayed behind. Now I check the PID with pgrep, send TERM, wait with kill -0, and only then force it. In Kubernetes the same thing happens with the grace period, and exit code 137 tells me it was SIGKILL.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Ignore TERM:** run `bash -c 'trap "echo got TERM" TERM; while true; do sleep 1; done' &`, then `kill %1` and see it survive.
- **Force it:** run `kill -9 %1` and then `jobs` to see it marked Killed.
- **Check existence:** start `sleep 100 &`, run `kill -0 $!; echo $?`, kill it, and run the check again.
- **Exit codes:** run `sleep 100 &`, then `kill $!; wait $!; echo $?` and confirm you see 143.

---

## 12. Key Takeaways

- kill sends signals; the default is SIGTERM, a polite request the process can handle.
- SIGKILL and SIGSTOP cannot be caught, so SIGKILL always works but skips all cleanup.
- Find the PID carefully with pgrep -a, ss -ltnp or ps -p before you send anything.
- The safe pattern is SIGTERM, wait while checking with kill -0, then SIGKILL.
- Exit code 143 means SIGTERM and 137 means SIGKILL, in shells and in containers.
- docker stop, Kubernetes and systemctl stop all follow TERM, grace period, then KILL.
- Next up is **killall**, which signals processes by name instead of PID, and shows why that convenience needs care.
