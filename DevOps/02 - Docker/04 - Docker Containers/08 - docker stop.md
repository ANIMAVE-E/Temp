# docker stop

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-stop

Ruhi was the only platform engineer at a cloud kitchen startup in Hyderabad. The company ran 14 kitchens, and every order passed through a small Python container called `order-worker`. It pulled orders from a queue, charged the customer and told the kitchen to start cooking. The team deployed six times a day, and every deploy began with the same line in the script: `docker stop order-worker`.

Every deploy also took exactly ten seconds longer than it should have, and nobody asked why. Then the support lead brought a spreadsheet to standup. On deploy days, about 35 orders were stuck in "payment pending". The money had left the customer's account, but the kitchen never got the ticket. That was close to 200 orders a week and roughly ₹90,000 of refunds and angry calls. Ruhi checked the stopped container and saw `Exited (137)`. The worker was not stopping. It was being killed in the middle of orders.

![Map of this topic. A black header node, docker stop, points to six parts in a dashed box. SIGTERM then SIGKILL, the grace period. Flags and exit codes, minus t, minus s, 0, 143 and 137. Stopping cleanly, with handlers and STOPSIGNAL. The PID 1 trap, why stops take 10 seconds. Ruhi's deploys, lost orders, fixed. And interview questions, what they really ask.](../images/docker-docker-stop/1796022504043-234402194.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker stop Actually Does

> 💡 **In one line**
> 
> `docker stop` asks a running container's main process to shut down by sending it a signal, waits a grace period (10 seconds by default) for it to exit, and force kills it with SIGKILL if it is still running when the time is up.

A container is just a Linux process with some isolation around it. The first process started inside the container, the one from `ENTRYPOINT` or `CMD`, gets PID 1 inside the container. When PID 1 exits, the container stops. So stopping a container really means getting that one process to exit.

`docker stop` does not delete anything. The container, its writable layer, its logs and its configuration all stay on disk, and `docker start` can bring it back.

```bash
docker stop order-worker
docker ps -a --filter name=order-worker
```

*Stop one container by name, then list it including stopped containers.*

On an Ubuntu 24.04 server with Docker Engine the output looks like this; your IDs and times will differ.

```plaintext
order-worker
CONTAINER ID   IMAGE                 COMMAND                CREATED       STATUS                        PORTS     NAMES
3f9c2a1b7d4e   orders/worker:2.4.1   "/app/entrypoint.sh"   2 hours ago   Exited (137) 4 seconds ago              order-worker
```

The command prints the name you gave it once the container has stopped. The number in brackets after *Exited* is the exit code, and it tells you how the stop went.

---

## 2. SIGTERM, the Grace Period and SIGKILL

A stop happens in two steps. First Docker sends **SIGTERM** (signal 15). This is a request. A well written program catches it, finishes the work in hand, closes connections and exits. Then Docker waits. If the process is still alive after the grace period, Docker sends **SIGKILL** (signal 9). SIGKILL cannot be caught or ignored. The kernel removes the process on the spot, and any half done work is lost.

![Flow of a docker stop from top to bottom. You run docker stop order-worker. Docker sends SIGTERM to PID 1, a polite request to exit, highlighted in yellow. A decision asks whether the process exited within the grace period. If yes, the result is a clean exit with exit code 0 or 143. If no and 10 seconds have passed, Docker sends SIGKILL and the kernel ends the process at once, which gives exit code 137 with no cleanup.](../images/docker-docker-stop/1796022504798-277465788.png)

*Every docker stop is a polite request first and a forced kill only if the request is ignored.*

You can watch both steps happen. Run this in a second terminal, then stop the container in the first one.

```bash
docker events --filter type=container --filter container=order-worker \
  --format '{{.Action}} {{index .Actor.Attributes "signal"}}{{index .Actor.Attributes "exitCode"}}'
```

*Stream container events and print the action with its signal or exit code.*

For Ruhi's old worker the stream showed the whole story in four lines:

```plaintext
kill 15
kill 9
die 137
stop
```

The first `kill 15` is SIGTERM. Ten seconds later comes `kill 9`, the SIGKILL. The container dies with 137. A healthy stop shows only `kill 15`, then `die` and `stop`, with no 9 in between.

---

## 3. Flags and Exit Codes

`docker stop` has only two flags, and both matter in production.

```bash
docker stop -t 30 order-worker
docker stop --signal SIGINT order-worker
docker stop web api worker
docker ps -q --filter label=team=orders | xargs -r docker stop
```

*Longer grace period, a different stop signal, several containers at once, and every container with a label.*

- **-t, --timeout:** seconds to wait before SIGKILL. The default is 10. A queue worker that needs 20 seconds to drain should get `-t 30`. `-t 0` skips the wait and kills straight away.
- **-s, --signal:** the signal to send instead of SIGTERM. Some programs shut down cleanly only on SIGINT or SIGQUIT.
- **Several names:** `docker stop` accepts many containers and stops them in parallel, printing each name as it finishes.

After the stop, read the exit code and the finish time from the container's state.

```bash
docker inspect --format '{{.State.ExitCode}} {{.State.OOMKilled}} {{.State.FinishedAt}}' order-worker
```

```plaintext
137 false 2026-11-30T04:11:17.701462031Z
```

| Exit code | What it means | Is it a clean stop? |
|---|---|---|
| 0 | The app caught the signal, cleaned up and exited normally | Yes, the best case |
| 143 | 128 + 15: the process ended because of SIGTERM with default handling | Usually yes, but no cleanup code ran |
| 137 | 128 + 9: the process was killed by SIGKILL | No, the grace period ran out or memory ran out |
| 130 | 128 + 2: the process ended because of SIGINT | Usually yes, if you sent SIGINT on purpose |
| 1 or other | The app itself exited with an error while shutting down | Check docker logs |

> **Note**
> 
> 137 can also mean the kernel's out of memory killer stepped in. If `OOMKilled` is `true`, the cause is memory, not your stop command.

---

## 4. The PID 1 Trap

Ruhi's worker had a SIGTERM handler in the Python code, so why was it still killed? The answer was the entrypoint script. It ran a migration first and then started the worker:

```bash
#!/bin/sh
set -e
python migrate.py
python worker.py
```

*The old entrypoint.sh. The shell stays alive as PID 1 and Python runs as its child.*

```bash
docker top order-worker
```

`docker top` shows the processes as the host sees them, so the PIDs are host PIDs. The parent and child link is what matters.

```plaintext
UID      PID     PPID    C    STIME   TTY   TIME       CMD
root     48211   48190   0    09:12   ?     00:00:00   /bin/sh /app/entrypoint.sh
root     48245   48211   1    09:12   ?     00:00:04   python worker.py
```

Docker sends SIGTERM to PID 1 only, which here is `/bin/sh`. The shell does not pass the signal on to its child. Worse, Linux treats PID 1 specially: signals that the process has no handler for are simply ignored. So the shell ignored SIGTERM, Python never heard about it, and ten seconds later SIGKILL took down both.

![Decision diagram. A black node says docker stop sends SIGTERM to PID 1. A yellow decision asks who is PID 1. If it is sh without exec, sh ignores SIGTERM and python never hears it, so SIGKILL arrives at 10 seconds with exit 137 and the work is lost, shown in grey. If exec or the init flag is used, python gets SIGTERM and its handler runs cleanup, ending in a clean exit with exit code 0 in about 2 seconds.](../images/docker-docker-stop/1796022505617-89216164.png)

*The signal only helps if the process that receives it is the one that knows how to shut down.*

There are three standard fixes, and they work well together:

- **exec in the script:** `exec python worker.py` replaces the shell with Python, so Python becomes PID 1 and receives SIGTERM directly.
- **Exec form in the Dockerfile:** write `ENTRYPOINT ["/app/entrypoint.sh"]` or `CMD ["python", "worker.py"]` as JSON arrays. The shell form wraps your command in `/bin/sh -c`.
- **--init:** `docker run --init` starts a tiny init program (tini) as PID 1. It forwards signals to your app and cleans up zombie processes.

---

## 5. Writing an App That Stops Cleanly

Making PID 1 the right process is half the job. The app also needs to react to SIGTERM. Here is the core of Ruhi's fixed worker:

```python
import signal
import sys
import time

running = True


def handle_sigterm(signum, frame):
    global running
    running = False


signal.signal(signal.SIGTERM, handle_sigterm)

while running:
    time.sleep(1)

print("SIGTERM received, finishing in flight orders", flush=True)
print("closing database pool", flush=True)
sys.exit(0)
```

*worker.py: the handler only flips a flag, and the main loop finishes the current order before exiting.*

And the fixed entrypoint and Dockerfile:

```bash
#!/bin/sh
set -e
python migrate.py
exec python worker.py
```

*entrypoint.sh with exec on the last line.*

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY migrate.py worker.py entrypoint.sh ./
RUN chmod +x entrypoint.sh
STOPSIGNAL SIGTERM
ENTRYPOINT ["/app/entrypoint.sh"]
```

*STOPSIGNAL sets the default stop signal for the image. SIGTERM is already the default, so this line mostly documents intent.*

The grace period can also live with the container instead of in every script, so nobody forgets `-t 30`:

```bash
docker run -d --name order-worker --init --stop-timeout 30 orders/worker:2.4.2
```

`--stop-timeout` sets the default grace period for that container, and `--stop-signal` overrides the image's STOPSIGNAL. A `-t` on the stop command still wins if you pass one.

---

## 6. docker stop Compared With Its Cousins

| Command | Signal sent | Waits? | Container kept? | Use it when |
|---|---|---|---|---|
| docker stop | SIGTERM, then SIGKILL | Yes, 10 s by default | Yes | Normal shutdowns and deploys |
| docker kill | SIGKILL by default | No | Yes | The app is hung and you accept losing work |
| docker kill -s HUP | Any signal you choose | No | Yes, keeps running | Asking an app like nginx to reload |
| docker rm -f | SIGKILL | No | No, deleted | Throwaway containers only |
| docker compose stop | SIGTERM, then SIGKILL per service | Yes, -t sets it | Yes | Stopping a whole Compose project |
| docker pause | None, freezes with cgroups | No | Yes, frozen in memory | Short freezes, not shutdowns |

---

## 7. Ruhi's Deploys, Fixed Properly

Ruhi spent one afternoon on the fix, and the next deploy told the story in one line: stop time down from 10.4 seconds to about 2.

1. **Confirm the symptom:** `docker inspect` showed exit code 137 with `OOMKilled` false, so the grace period was running out.
2. **Find PID 1:** `docker top order-worker` showed `/bin/sh` as the parent of the Python worker.
3. **Fix the entrypoint:** add `exec` before `python worker.py`.
4. **Make the app listen:** the SIGTERM handler stops pulling new orders and lets the current one finish.
5. **Give it room:** run the container with `--init --stop-timeout 30`, because the slowest payment call can take 15 seconds.
6. **Verify every deploy:** the deploy script now fails loudly if the old container's exit code is not 0.

```bash
time docker stop order-worker
docker inspect --format '{{.State.ExitCode}}' order-worker
```

```plaintext
order-worker

real	0m2.183s
user	0m0.028s
sys	0m0.019s
0
```

In the next month the "payment pending" spreadsheet stayed empty on deploy days. The fix was not a new tool. It was understanding what `docker stop` actually sends, and to whom.

> 💡 **What changed**
> 
> Nothing about the deploy script except one word and one flag. The worker now receives SIGTERM as PID 1, finishes the order in hand and exits with 0, so the forced kill never fires.

---

## 8. Common Myths

**✅ Pros**

- Reality: docker stop sends a request first, and only kills after the grace period.
- Reality: a stopped container keeps its files, logs and config until you remove it.
- Reality: a SIGTERM handler is useless if a shell without exec sits at PID 1.
- Reality: a longer timeout only helps an app that actually reacts to SIGTERM.

**❌ Cons**

- Myth: docker stop and docker kill are the same thing.
- Myth: stopping a container deletes its data.
- Myth: if my code handles SIGTERM, any Dockerfile will work.
- Myth: raising -t to 120 fixes every slow stop.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shell form CMD or a script without exec | The shell is PID 1 and swallows SIGTERM | Use exec form and exec the last command |
| Ignoring exit code 137 after deploys | Work is silently cut off on every stop | Check the exit code and fail the deploy if it is not 0 |
| Using docker kill or rm -f by habit | No cleanup, broken transactions | Use docker stop and give it a fair timeout |
| A grace period shorter than the slowest job | Long requests are killed halfway | Set --stop-timeout above your slowest operation |
| Expecting a stopped always container to stay down | It comes back when the Docker daemon restarts | Use unless-stopped or change the policy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does docker stop do? | SIGTERM to PID 1, 10 second default grace period, then SIGKILL |
| docker stop vs docker kill? | Graceful request with timeout versus immediate SIGKILL by default |
| Why does my container take exactly 10 seconds to stop? | PID 1 ignores SIGTERM, often a shell without exec, so SIGKILL fires at the timeout |
| What do exit codes 137 and 143 mean? | 128 plus the signal number: 9 for SIGKILL, 15 for SIGTERM; check OOMKilled for 137 |
| How do you change the stop signal or timeout? | STOPSIGNAL, --stop-signal, --stop-timeout and docker stop -t or -s |

#### A weak answer and a strong one

> docker stop stops the container. If it is slow you can use docker kill instead.

> docker stop sends SIGTERM to PID 1 in the container, waits 10 seconds by default and then sends SIGKILL. If a container always takes exactly 10 seconds and exits with 137, PID 1 is ignoring SIGTERM. Usually a shell is PID 1 without exec, so the app never hears the signal. I fixed that on a queue worker with exec in the entrypoint, a SIGTERM handler and --stop-timeout 30, and stops dropped to 2 seconds with exit code 0.

---

## 11. Try This Today

This takes about 15 minutes on any machine with Docker, or free on Play with Docker in the browser.

- **Start a container that ignores SIGTERM:** `docker run -d --name trap alpine:3.20 sh -c 'sleep 600 & wait'`, then `time docker stop trap`. It takes about 10 seconds.
- **Read the result:** `docker inspect --format '{{.State.ExitCode}}' trap` should print 137.
- **Try it with an init:** `docker run -d --name clean --init alpine:3.20 sleep 600`, then `time docker stop clean`. tini forwards SIGTERM to sleep, so it stops almost at once and shows 143.
- **Watch the events:** repeat both with `docker events` open in another terminal and spot the `kill 9` line.
- **Clean up:** `docker rm trap clean`.

---

## 12. Key Takeaways

- docker stop sends SIGTERM to PID 1, waits 10 seconds by default, then sends SIGKILL.
- Exit code 0 is a clean stop, 143 means SIGTERM ended it, 137 means it was killed.
- A shell without exec at PID 1 swallows SIGTERM; use exec, exec form or --init.
- Set the grace period with -t, or per container with --stop-timeout, above your slowest job.
- A stopped container keeps its files, logs and config until you remove it.
- Next up is **docker start**, which brings a stopped container back to life with everything it had before.
