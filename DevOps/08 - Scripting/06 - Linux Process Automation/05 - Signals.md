# Signals

*Scripting › Linux Process Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-signals

Vanya was a platform engineer at a food delivery company in Hyderabad. A Python worker running in 40 Kubernetes pods paid restaurants their daily earnings in batches of 50. The team deployed it three times a day, and every deploy left a mess behind: about 60 payouts stuck in a `PROCESSING` state, half sent and half recorded, which the finance team then fixed by hand.

Two other things looked odd. Every single pod took exactly 30 seconds to stop, never 29 and never 31, so a full rollout dragged on for about 20 minutes. And the worker's logs never showed a shutdown message. Each pod simply went silent in the middle of a batch. After a week of this, a restaurant owner in Banjara Hills complained on social media about a payout of ₹42,000 that showed as sent but never arrived.

The code that paid restaurants was fine. The problem was in how the pods were being asked to stop, and whether anything was listening. That conversation between the system and a process happens through **signals**.

![Map of this topic. A black header node, Signals, points to six parts in a dashed box. What a signal is, a nudge from the kernel. Catching with trap, to clean up before exit. Signals you will use: TERM, INT, HUP and KILL. Signals at work, Vanya's stuck payouts. Sending signals with kill, pkill and Ctrl+C. And interview questions, what they really ask.](../images/scripting-signals/1796026212238-314808810.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Signal Is

> 💡 **In one line**
> 
> A signal is a small numbered message that the kernel delivers to a process to tell it something happened, such as "please stop", "stop now" or "reload your config", and the process either handles it with its own code or gets the default action.

A signal carries no data, just a number with a name, like 15 for **SIGTERM**. It can come from the kernel (a crash, a closed terminal), from you (Ctrl+C, the `kill` command) or from tools like systemd, Docker and Kubernetes when they stop a service.

For each signal a process can do one of three things: run the **default action** (usually terminate), **ignore** it, or **catch** it with a handler and run its own code, such as finishing the current job and closing files. Two signals cannot be caught or ignored: **SIGKILL** and **SIGSTOP**. The kernel acts on those directly.

---

## 2. The Signals You Will Actually Use

Linux has more than 30 standard signals, but daily DevOps work uses about eight. The numbers below are for Linux on x86 and ARM; some differ on other systems, which is one reason to use names instead of numbers.

| Signal | Number | Default action | Where you meet it |
|---|---|---|---|
| SIGHUP | 1 | Terminate | Terminal closed; nginx and many daemons reload config |
| SIGINT | 2 | Terminate | You press Ctrl+C |
| SIGQUIT | 3 | Terminate with core dump | You press Ctrl+\ |
| SIGKILL | 9 | Terminate, cannot be caught | kill -9, OOM killer, end of a grace period |
| SIGUSR1 | 10 | Terminate | App defined; nginx reopens its log files |
| SIGTERM | 15 | Terminate | kill with no option, systemctl stop, docker stop, Kubernetes |
| SIGCONT | 18 | Continue if stopped | bg and fg |
| SIGTSTP | 20 | Stop | You press Ctrl+Z |

```bash
kill -l TERM
kill -l 9
```

*`kill -l` converts between names and numbers. Run it with no argument to see the full list.*

```plaintext
15
KILL
```

---

## 3. Sending Signals: kill, pkill and Friends

Despite its name, `kill` just sends a signal. With no option it sends SIGTERM, the polite request to stop. The outputs here are from an Ubuntu 24.04 server; your PIDs will differ.

```bash
pgrep -af payout_worker
kill 48211
sleep 2
kill -0 48211 2>/dev/null; echo "still alive? exit $?"
```

*`pgrep -af` matches against the full command line, not just the process name, which here is `python3`. `kill -0` sends no signal at all; it only checks whether the PID exists and you may signal it.*

```plaintext
48211 python3 payout_worker.py
still alive? exit 1
```

The process exited after SIGTERM, so `kill -0` reports that it is gone and returns 1. Here are the other forms you will use often.

- **kill -TERM 48211:** same as plain `kill`, written out for clarity in scripts.
- **kill -KILL 48211:** the same as `kill -9`. The last resort, because the process gets no chance to clean up.
- **pkill -TERM -f payout_worker.py:** signal every process whose full command line matches. Check with `pgrep -af` first.
- **sudo kill -HUP "$(cat /run/nginx.pid)":** ask the nginx master process to reload its config without dropping connections. `nginx -s reload` does the same thing.
- **sudo kill -USR1 "$(cat /run/nginx.pid)":** ask nginx to reopen its log files, which is what logrotate does after rotating them.

> **Note**
> 
> A good habit when stopping anything by hand: send SIGTERM, wait a few seconds, check with `kill -0` or `pgrep`, and only then reach for SIGKILL.

---

## 4. Catching Signals in Bash With trap

`trap` lets a bash script run its own code when a signal arrives, or when the script exits for any reason. Here is an export script that must never leave a lock file or a half written temp folder behind.

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly LOCK=/tmp/orders-export.lock
if [[ -e "$LOCK" ]]; then
  echo "export already running as PID $(cat "$LOCK")" >&2
  exit 1
fi

workdir=$(mktemp -d)
echo "$$" > "$LOCK"

cleanup() {
  rm -rf "$workdir" "$LOCK"
  echo "cleaned up $workdir and $LOCK"
}
trap cleanup EXIT
trap 'echo "got SIGTERM, stopping"; exit 143' TERM
trap 'echo "got SIGINT, stopping"; exit 130' INT

for day in {1..30}; do
  echo "exporting day $day"
  sleep 2
  echo "day $day" >> "$workdir/orders.csv"
done
mv "$workdir/orders.csv" /data/exports/orders.csv
```

*export.sh: the EXIT trap always cleans up, and the TERM and INT traps exit with the usual 128 + n codes.*

- **trap cleanup EXIT:** runs `cleanup` whenever the script ends: success, a failed command under `set -e`, or an `exit` from another trap.
- **trap '...' TERM:** replaces the default action of SIGTERM with your own code. Exiting with 143 keeps the meaning "stopped by SIGTERM" for whoever reads the exit code.
- **The lock check comes first:** the traps are set only after this script owns the lock, so a second copy never deletes the first copy's lock.

Run it, then from another terminal send `kill` to its PID while it is on day 4.

```plaintext
exporting day 1
exporting day 2
exporting day 3
exporting day 4
got SIGTERM, stopping
cleaned up /tmp/tmp.Xk3dP9aQ2L and /tmp/orders-export.lock
```

One detail matters here. Bash runs a trap only after the current foreground command returns, so if the script is inside a long `sleep` or a 10 minute `pg_dump`, the trap waits for it. For long commands, start them in the background and `wait` on them, because a trapped signal interrupts `wait` straight away.

---

## 5. Signals in Containers and Kubernetes

Containers and orchestrators stop things with signals too, and this is where Vanya's payouts were going wrong.

![How Kubernetes stops a pod. The pod is deleted because of a rollout or a scale down. The kubelet sends SIGTERM to PID 1 in every container. Then a grace period runs, 30 seconds by default. If the process exited in time, it is a clean stop: work finished and exit 0. If it is still running, it gets SIGKILL with no cleanup and exit code 137.](../images/scripting-signals/1796026212916-803118944.png)

*SIGTERM is the request. SIGKILL at the end of the grace period is the deadline.*

If a `preStop` hook is defined, Kubernetes runs it first, inside the same grace period. Then comes SIGTERM, and SIGKILL if the container is still running when time is up. That explained the exact 30 seconds: nothing in Vanya's pods ever reacted to SIGTERM.

#### The PID 1 problem

Inside a container, the first process gets PID 1, and the kernel treats PID 1 specially: a signal whose action is still the default is simply not delivered to it. Vanya's image started the worker through a script:

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "starting payout worker on ${HOSTNAME}"
python payout_worker.py
```

*The old start.sh. bash is PID 1 and runs python as a child.*

![Why the payout pods ignored SIGTERM, in two rows. First row: SIGTERM arrives, sent by the kubelet. PID 1 in the container is bash running start.sh. bash has no TERM handler, so the kernel drops the signal. Second row: the Python worker never hears it and keeps processing payouts. At 30 seconds SIGKILL arrives and the batch is cut in half.](../images/scripting-signals/1796026213546-855409298.png)

*A shell in front of the app swallowed the one signal meant for it.*

Bash was PID 1 with no handler for SIGTERM, so the signal was dropped, and bash does not pass signals on to its children anyway. Python kept paying restaurants until SIGKILL cut it off mid batch. The fix has three parts.

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "starting payout worker on ${HOSTNAME}"
exec python payout_worker.py
```

*The new start.sh. `exec` replaces bash with python, so python becomes PID 1 and receives SIGTERM itself.*

```python
import signal
import sys
import time

stopping = False


def handle_term(signum, frame):
    global stopping
    stopping = True
    print("SIGTERM received, finishing current batch", flush=True)


signal.signal(signal.SIGTERM, handle_term)

while not stopping:
    print("processing payout batch", flush=True)
    time.sleep(5)

print("clean shutdown", flush=True)
sys.exit(0)
```

*payout_worker.py, cut down to the shutdown logic: the handler only sets a flag, and the loop finishes the batch it is on before exiting.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payout-worker
spec:
  replicas: 40
  selector:
    matchLabels:
      app: payout-worker
  template:
    metadata:
      labels:
        app: payout-worker
    spec:
      terminationGracePeriodSeconds: 60
      containers:
        - name: worker
          image: registry.example.com/payout-worker:2.14.0
          command: ["./start.sh"]
```

*deployment.yaml: a 60 second grace period, longer than the slowest batch. Kubernetes runs `command` directly, with no shell wrapped around it.*

In a Dockerfile the same rule applies: `CMD ["./start.sh"]` (exec form) runs the script directly, while `CMD ./start.sh` (shell form) wraps it in `/bin/sh -c`. If your app cannot handle being PID 1 at all, a tiny init such as `tini`, or `docker run --init`, forwards signals for it.

---

## 6. How Different Tools Stop a Process

| Tool | First signal | How long it waits | Then |
|---|---|---|---|
| Ctrl+C in a terminal | SIGINT | Does not wait | Nothing more |
| kill PID | SIGTERM | Does not wait | Nothing more |
| docker stop | SIGTERM, or the image's STOPSIGNAL | 10 seconds, change with -t | SIGKILL |
| Kubernetes pod delete | SIGTERM to PID 1, after any preStop hook | terminationGracePeriodSeconds, default 30 | SIGKILL |
| systemctl stop | KillSignal, SIGTERM by default | TimeoutStopSec, default 90 seconds | SIGKILL |
| OOM killer | SIGKILL | No warning | Process is gone, exit 137 |

> 💡 **The pattern to remember**
> 
> Every well behaved tool sends SIGTERM first and SIGKILL later. Your job is to make the time between them useful: catch SIGTERM, stop taking new work, finish or save what is in progress, and exit before the deadline.

---

## 7. Vanya's Fix, Step by Step

1. **Prove the theory:** `kubectl exec` into a pod and run `cat /proc/1/comm`. It printed `bash`, not `python`.
2. **Time the stop:** `time kubectl delete pod` on one pod took 31.4 seconds, the full grace period.
3. **Add exec:** change the last line of `start.sh` to `exec python payout_worker.py`.
4. **Handle SIGTERM in Python:** set a flag, finish the current batch of 50, then exit 0.
5. **Raise the grace period:** the slowest batch took about 40 seconds, so set `terminationGracePeriodSeconds: 60`.
6. **Verify:** delete one pod again and read `kubectl logs --previous` for the shutdown messages.

```plaintext
$ time kubectl delete pod payout-worker-6d8f7b9c4-2xkqp
pod "payout-worker-6d8f7b9c4-2xkqp" deleted

real    0m3.2s

$ kubectl logs payout-worker-6d8f7b9c4-2xkqp --previous | tail -3
processing payout batch
SIGTERM received, finishing current batch
clean shutdown
```

Pods now stopped in about 3 seconds instead of 30, a full rollout took about 5 minutes, and the next month of deploys left zero payouts stuck in `PROCESSING`. The finance team stopped their daily manual fix.

---

## 8. Common Myths

**✅ Pros**

- Reality: kill only sends a signal; plain kill sends SIGTERM, which a process can catch or ignore.
- Reality: SIGKILL gives no chance to clean up, so use it only after SIGTERM has had time.
- Reality: inside a container, PID 1 does not get default actions, so an unhandled SIGTERM is simply dropped.
- Reality: bash waits for the running foreground command before it runs a trap.

**❌ Cons**

- Myth: the kill command always kills the process.
- Myth: kill -9 is the normal way to stop a stuck service.
- Myth: a container always stops on SIGTERM like any other process.
- Myth: a trap fires instantly, even in the middle of a long command.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using kill -9 first | Temp files, locks and half writes are left behind | Send SIGTERM, wait, then SIGKILL if needed |
| Entrypoint script without exec | The shell is PID 1 and the app never gets SIGTERM | End the script with exec your-app |
| Shell form CMD in a Dockerfile | sh -c sits in front of the app as PID 1 | Use the exec form, CMD ["./start.sh"] |
| Heavy work inside a signal handler | Races and half finished state | Set a flag in the handler and act on it in the main loop |
| Grace period shorter than a job | Every stop ends in SIGKILL anyway | Set the grace period longer than the slowest unit of work |
| pkill with a loose pattern | It signals processes you did not mean | Check with pgrep -af before pkill -f |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| SIGTERM vs SIGKILL? | TERM can be caught for cleanup; KILL cannot be caught, ignored or delayed |
| How do you clean up in a bash script? | trap cleanup EXIT, plus TERM and INT traps that exit 143 and 130 |
| Why does my container take 30 seconds to stop? | PID 1 ignores SIGTERM: shell form CMD or no exec; fix with exec or an init |
| How do you reload nginx without downtime? | SIGHUP to the master, nginx -s reload or systemctl reload nginx |
| What happens when Kubernetes deletes a pod? | preStop, SIGTERM to PID 1, grace period, then SIGKILL |

#### A weak answer and a strong one

> SIGTERM stops a process and SIGKILL kills it, so if SIGTERM does not work you use kill -9.

> SIGTERM is a request a process can catch to finish work and clean up; SIGKILL is handled by the kernel and cannot be caught. Docker, systemd and Kubernetes all send SIGTERM first and SIGKILL after a timeout. In containers I make sure the app is PID 1 by using exec in the entrypoint, and it handles SIGTERM. That took our worker pods from a 30 second forced kill to a 3 second clean stop.

The strong answer explains the difference, ties it to real tools, names the PID 1 trap and ends with a measured result the interviewer can dig into.

---

## 11. Try This Today

About 20 minutes on any Linux machine or WSL. The container part needs Docker, which is free for personal use.

- **Trap practice:** save the export script with the last line changed to write into `/tmp`, run it, press Ctrl+C on day 3 and confirm the cleanup message and an exit code of 130.
- **kill from outside:** run it again and send `kill` from a second terminal. Check that `/tmp/orders-export.lock` is gone.
- **PID 1 test:** build an image whose start script runs `sleep 300` without `exec` and time `docker stop`. Add `exec`, rebuild, and time it again.
- **Names and numbers:** run `kill -l` and find SIGHUP, SIGTERM and SIGKILL in the list.

---

## 12. Key Takeaways

- A signal is a numbered message from the kernel; a process can take the default action, ignore it or catch it.
- SIGTERM is the polite stop and can be caught; SIGKILL and SIGSTOP cannot.
- Use trap cleanup EXIT in bash scripts, and exit 143 or 130 from TERM and INT traps.
- In containers, make the app PID 1 with exec or the exec form CMD, and handle SIGTERM within the grace period.
- Docker, systemd and Kubernetes all send SIGTERM first, then SIGKILL after a timeout.
- Next up is **Cron Jobs**, which shows how to run scripts on a schedule and make sure their output and exit codes reach you.
