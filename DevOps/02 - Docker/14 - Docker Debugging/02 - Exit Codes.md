# Exit Codes

*Docker › Docker Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-exit-codes

Charvi was the DevOps engineer at an edtech company in Pune that ran tuition centres across Maharashtra. Every night at 1 AM, a cron job on one EC2 instance started a container called `report-cards`. It read the day's test scores, built PDF report cards for about 12,000 students and emailed them to parents by 6 AM. Early on a Tuesday in November, the job died at 1:23 AM. `docker ps -a` said `Exited (137)`.

The team's first guess was that someone's deploy script had run `docker stop` on the wrong container. Charvi started the job again at 2:10 AM. It died again at 2:33 AM with the same 137. A third run at 3:15 AM failed the same way. At 7:30 AM the parents' WhatsApp groups were full of complaints and the centre heads were calling the office. Four hours had gone into restarting a job when the answer was already sitting in one field of `docker inspect`.

![Map of this topic. A black header node reads Exit Codes and points to six parts in two rows inside a dashed box. What the number means, 0, 1 and above 128, in yellow. 137, OOM or a kill, OOMKilled and dmesg, in yellow. Reading exit codes, ps -a, inspect and wait. Restart policies and the silent exit 0. Docker's own codes, 125, 126 and 127. Interview questions, what they really ask, in grey.](../images/docker-exit-codes/1796028299667-952611848.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Exit Code Tells You

> 💡 **In one line**
> 
> A container's exit code is the number its main process returned when it ended, from 0 to 255, where 0 means success, small numbers usually mean the app reported an error, 125 to 127 mean Docker could not start the command, and numbers above 128 mean a signal such as SIGKILL ended the process.

Every Linux process ends with a number. A container is just a process, so when its main process ends, Docker records that number. It is the fastest clue you have, because it tells you which half of the problem to look at before you read a single log line.

- **0:** the process finished normally. Fine for a batch job, suspicious for a web server that should run forever.
- **1 to 124:** the app itself chose to exit with an error. The details are in the logs.
- **125 to 127:** Docker or the runtime could not even start what you asked for.
- **128 plus N:** the process was ended by signal number N. 137 is 128 plus 9 (SIGKILL) and 143 is 128 plus 15 (SIGTERM).

> Exit code first, logs second. The number tells you where to look.

---

## 2. Reading Exit Codes

The outputs below come from an Ubuntu 24.04 host with Docker Engine 27. IDs and times will differ on your machine.

```bash
docker ps -a --filter name=report-cards --format 'table {{.Names}}\t{{.Status}}'
docker inspect --format 'exit={{.State.ExitCode}} oom={{.State.OOMKilled}} finished={{.State.FinishedAt}}' report-cards
```

*docker ps -a shows the code inside the status. docker inspect gives the exact fields, including OOMKilled.*

```plaintext
NAMES          STATUS
report-cards   Exited (137) 6 hours ago
exit=137 oom=true finished=2026-11-23T19:53:41.208114503Z
```

Two more commands help in scripts and on busy hosts. `docker wait` blocks until a container stops and prints its exit code. The `exited` filter finds every container that ended with a given code.

```bash
docker wait report-cards
docker ps -a --filter exited=137 --format '{{.Names}} {{.Status}}'
```

```plaintext
137
report-cards Exited (137) 6 hours ago
image-resizer Exited (137) 2 days ago
```

When you start a container in the foreground with `docker run`, the command itself returns the container's exit code, so `echo $?` right after it shows the same number. CI pipelines rely on this to mark a step as failed.

---

## 3. The Exit Code Reference Table

| Code | Meaning | Typical cause | First thing to check |
|---|---|---|---|
| 0 | Normal exit | Job finished, or the main process ended early | Was this supposed to keep running? |
| 1 | General app error | Unhandled exception, bad config, failed connection | docker logs |
| 2 | Misuse or bad arguments | Shell syntax error, wrong CLI flags | CMD and ENTRYPOINT arguments |
| 125 | Docker run failed | Unknown flag, bad option, daemon error | The docker run command itself |
| 126 | Command cannot run | File not executable, permission denied | chmod +x and file permissions |
| 127 | Command not found | Typo, missing binary, wrong PATH | Image contents and PATH |
| 130 | SIGINT (128 + 2) | Ctrl+C in an attached terminal | Who interrupted it |
| 137 | SIGKILL (128 + 9) | OOM kill, docker kill, stop timeout | State.OOMKilled |
| 139 | SIGSEGV (128 + 11) | Segmentation fault in native code | Library versions, base image |
| 143 | SIGTERM (128 + 15) | Graceful stop by docker stop or an orchestrator | Usually expected |

#### Seeing 125, 126 and 127 for yourself

```bash
docker run --rm --bogus alpine; echo "exit=$?"
docker run --rm alpine /etc/passwd; echo "exit=$?"
docker run --rm alpine nosuchcmd; echo "exit=$?"
```

*Three broken commands, one for each code Docker reserves for itself.*

```plaintext
unknown flag: --bogus
See 'docker run --help'.
exit=125
docker: Error response from daemon: failed to create task for container: failed to create shim task: OCI runtime create failed: runc create failed: unable to start container process: error during container init: exec: "/etc/passwd": permission denied: unknown
exit=126
docker: Error response from daemon: failed to create task for container: failed to create shim task: OCI runtime create failed: runc create failed: unable to start container process: error during container init: exec: "nosuchcmd": executable file not found in $PATH: unknown
exit=127
```

Notice that none of these containers produced logs, because the main process never started. When `docker logs` is empty and the code is 126 or 127, look at the image and the command, not the app.

---

## 4. 128 Plus a Signal: 137 and 143

Signals are how Linux tells a process to stop. `docker stop` sends SIGTERM, waits, and then sends SIGKILL if the process is still alive. Which code you see depends on what PID 1 does with that first signal.

![How docker stop ends a container, from top to bottom. A black node, docker stop, sends SIGTERM to PID 1. A decision asks: does PID 1 handle SIGTERM? If yes, a yellow node says the app shuts down cleanly with exit 0 or 143. If no, the signal is ignored and Docker waits 10 seconds by default. Then a grey node: SIGKILL is sent, exit 137, with no cleanup.](../images/docker-exit-codes/1796028300866-656310157.png)

*A clean stop gives 0 or 143. A stop that runs out of time gives 137.*

The trap is PID 1. Linux does not apply the default "terminate" action of SIGTERM to the first process in a PID namespace. If the app has no handler, or if a shell is PID 1 because the Dockerfile used the shell form `CMD node server.js`, the signal is ignored. Docker then waits the full grace period and kills it, and every deploy shows 137.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
USER node
STOPSIGNAL SIGTERM
CMD ["node", "server.js"]
```

*Exec form makes node itself PID 1, so it receives SIGTERM directly. The app still needs a SIGTERM handler to close connections and exit.*

If you cannot add a handler, run the container with `--init`. Docker then starts a tiny init process (tini) as PID 1, which forwards signals to your app and reaps zombie processes. When the app exits on SIGTERM, the container usually reports 143.

```bash
docker run -d --init --name api -p 8080:3000 shop/api:3.4.0
docker stop -t 30 api
docker inspect --format '{{.State.ExitCode}}' api
```

*--init adds a signal forwarding PID 1. -t 30 gives the app 30 seconds instead of 10.*

```plaintext
api
143
```

---

## 5. 137: Out of Memory or a Kill?

Exit 137 only says that SIGKILL ended the process. Three very different things send SIGKILL, and the fix for each is different. This is exactly where Charvi lost four hours.

![Decision flow for exit code 137. A black start node says container exited 137, killed by SIGKILL. A decision asks: is State.OOMKilled true? If true, a yellow node says the memory limit was hit, raise the limit or use less memory. If false, a second decision asks: was it stopped or killed by a person? If it was docker stop, a yellow node says stop timeout, fix signal handling. If neither, a grey node says host level kill, check dmesg and the host OOM killer.](../images/docker-exit-codes/1796028302243-122956188.png)

*One field, OOMKilled, splits the three causes of 137.*

```bash
docker inspect --format '{{.State.OOMKilled}} {{.HostConfig.Memory}}' report-cards
sudo dmesg -T | grep -i 'out of memory' | tail -n 2
docker events --since 24h --filter event=oom --filter container=report-cards
```

*Check the flag and the limit, confirm with the kernel log, and see the oom event Docker recorded.*

```plaintext
true 536870912
[Tue Nov 24 01:23:41 2026] Memory cgroup out of memory: Killed process 48211 (python) total-vm:1893420kB, anon-rss:521488kB, file-rss:10240kB, shmem-rss:0kB, UID:1000 pgtables:1260kB oom_score_adj:0
2026-11-24T01:23:41.187339902+05:30 container oom 7c1d93a0e4b2 (image=edu/report-cards:5.2.0, name=report-cards)
```

The limit was 536870912 bytes, which is exactly 512 MiB. The kernel log names the process (python) and shows its resident memory at about 509 MiB when it was killed. That is a memory limit problem, not a person running `docker stop`.

> **Note**
> 
> `dmesg` times are in the host's local time and `FinishedAt` is in UTC. 01:23 IST and 19:53 UTC on the previous day are the same moment.

---

## 6. Exit Codes and Restart Policies

Restart policies read the exit code too. `on-failure` restarts only on a non zero code, so a job that exits 0 is never retried. `always` and `unless-stopped` restart on any exit, which can hide a real failure behind a container that always looks "Up".

| Policy | Restarts on exit 0? | Restarts on non zero? | Good for |
|---|---|---|---|
| no | No | No | One off jobs you watch yourself |
| on-failure[:N] | No | Yes, up to N times if set | Batch jobs that may fail for a moment |
| unless-stopped | Yes | Yes | Long running services |
| always | Yes | Yes | Services that must come back even after a manual stop and daemon restart |

A web container that keeps showing `Exited (0)` a second after starting usually has a main process that finishes immediately. A common cause is a script that starts the server in the background and then ends. The fix is to run the server in the foreground, ideally with `exec`.

```bash
#!/bin/sh
set -e
python manage.py migrate --noinput
exec gunicorn app.wsgi:application --bind 0.0.0.0:8000 --workers 3
```

*entrypoint.sh: run migrations, then replace the shell with gunicorn so it becomes PID 1 and keeps the container alive.*

---

## 7. Charvi's Night, Replayed Properly

The next morning Charvi went back through the night with a method instead of guesses.

1. **Read the number:** `docker ps -a` showed `Exited (137)`, so a SIGKILL ended the job.
2. **Split the cause:** `docker inspect` showed `OOMKilled` true with a 512 MiB limit.
3. **Confirm with the kernel:** `dmesg -T` showed the python process killed at about 509 MiB of memory.
4. **Find why now:** the scores CSV had grown to 900 MB after the November tests, and the script loaded it all at once with pandas.
5. **Fix the code:** read the file in chunks of 50,000 rows so memory stays flat.
6. **Fix the limit and the alert:** raise the limit to 1.5 GiB for headroom and alert on any non zero exit code from the cron wrapper.

```python
import pandas as pd

totals = {}
for chunk in pd.read_csv("scores.csv", chunksize=50_000, usecols=["student_id", "marks"]):
    for student_id, marks in chunk.groupby("student_id")["marks"].sum().items():
        totals[student_id] = totals.get(student_id, 0) + marks
print(f"students={len(totals)}")
```

*Reading in chunks keeps memory use roughly the size of one chunk instead of the whole file.*

```bash
docker run --rm --name report-cards --memory 1536m --init edu/report-cards:5.3.0
status=$?
if [ "$status" -ne 0 ]; then
  echo "report-cards failed with exit code $status" | logger -t report-cards
fi
```

*The cron wrapper now records the exit code, so a failure raises an alert instead of waiting for angry parents.*

> 💡 **What changed**
> 
> The next run peaked at about 380 MiB and finished at 2:40 AM. The fix itself took 20 minutes. The four lost hours came from treating 137 as "someone stopped it" without reading OOMKilled.

---

## 8. Common Myths

**✅ Pros**

- Reality: 137 means SIGKILL from any source; only OOMKilled true proves a memory problem.
- Reality: 143 after docker stop usually means a clean, expected shutdown.
- Reality: exit 0 on a web server is a bug, because the main process should never finish.
- Reality: 126 and 127 come from the runtime, so the app's logs will be empty.

**❌ Cons**

- Myth: exit 137 always means the container ran out of memory.
- Myth: any non zero exit code is an error to investigate.
- Myth: exit 0 always means everything is healthy.
- Myth: every exit code is explained somewhere in docker logs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting before reading the code | Same failure, hours lost | Run docker inspect for ExitCode and OOMKilled first |
| Shell form CMD | SIGTERM is ignored and every stop ends in 137 | Use exec form or --init |
| Using --rm without saving the code | The container and its state vanish | Capture $? in the wrapper script |
| Raising memory blindly | The leak or bad loop still grows | Check why usage grew, then add headroom |
| Ignoring exit 0 loops | Server appears to start and stop forever | Run the server in the foreground with exec |

---

## 10. Interview Questions on This Topic

Exit codes come up in Docker and Kubernetes interviews, because the same numbers appear in `kubectl describe pod` under Last State.

| Question | What a strong answer includes |
|---|---|
| What does exit code 137 mean? | 128 plus 9, SIGKILL, from OOM, docker kill or a stop timeout |
| How do you tell an OOM kill from a docker stop? | State.OOMKilled, dmesg, docker events oom |
| What do 126 and 127 mean? | Command not executable versus command not found, both before the app starts |
| Why does docker stop take 10 seconds? | PID 1 ignores SIGTERM, shell form CMD, grace period then SIGKILL |
| Why does a container exit 0 right away? | Main process finished, server backgrounded, missing exec |

#### A weak answer and a strong one

> 137 means the container ran out of memory, so I would increase the memory.

> 137 is 128 plus 9, so SIGKILL ended the process. That can be the OOM killer, a docker kill, or docker stop running out of its grace period. I check State.OOMKilled and dmesg first. If it was OOM, I find out why memory grew before raising the limit. If it was a stop timeout, I fix signal handling with exec form or --init. We once lost four hours on a nightly job by assuming the wrong one.

The strong answer explains the arithmetic, lists every cause and shows how to tell them apart.

---

## 11. Try This Today

Produce every important exit code on your own machine with Docker Desktop or a Linux VM. It takes about 15 minutes.

- **App codes:** `docker run --rm alpine sh -c 'exit 3'; echo $?` prints 3.
- **Docker's codes:** run the three broken commands from section 3 and match each to 125, 126 and 127.
- **Stop codes:** run `docker run -d --name s1 alpine sleep 300`, then `docker stop s1`, and time it. Repeat with `--init` as `s2` and compare the time and the exit code.
- **OOM:** run `docker run --name oom --memory 64m python:3.12-slim python -c "x = bytearray(200 * 1024 * 1024)"`, then check ExitCode and OOMKilled with docker inspect.

---

## 12. Key Takeaways

- Read the exit code before the logs; it tells you which half of the problem to look at.
- 125, 126 and 127 mean Docker could not start the command at all.
- Codes above 128 are signals: 137 is SIGKILL and 143 is SIGTERM.
- For 137, State.OOMKilled and dmesg separate a memory kill from a stop timeout.
- Use exec form or --init so containers stop cleanly instead of being killed.
- Next up is **Networking Issues**, which walks through why containers cannot reach each other or the outside world, and how to prove where the traffic stops.
