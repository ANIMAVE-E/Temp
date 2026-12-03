# Container Logs

*Docker › Docker Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-container-logs

Kartik was a backend engineer at a quick commerce startup in Hyderabad. On a Friday at 7:40 PM, right in the dinner rush, the `payment-webhook` container on one EC2 host started restarting every 40 seconds. Payment confirmations from the gateway were bouncing, and orders piled up in a "payment pending" state. Kartik ran `docker logs payment-webhook` and saw the same single line again and again: `Server listening on port 3000`. No error, no stack trace, nothing.

While Kartik stared at that line, a teammate pulled a fresh image and ran `docker compose up -d`, hoping a new build would help. It did not. Worse, the old container was replaced, and with it went the only copy of the real error, which the Node.js app had been writing to `/app/logs/error.log` inside the container. It took 52 minutes to reproduce the crash by hand. By then 2,300 orders were stuck and support spent the weekend processing about ₹4.1 lakh in refunds. The bug was small. The real failure was that the logs were in the wrong place when they were needed most.

![Map of this topic. A black header node reads Container Logs and points to six parts in two rows inside a dashed box. Logs as evidence, the first debugging stop, in yellow. Empty logs, files, buffering and drivers, in yellow. Incident flags, --since, -t and 2>&1. Beyond one container, compose, events and the daemon. Crash loops, logs from earlier runs. Interview questions, what they really ask, in grey.](../images/docker-container-logs/1796028139969-875514871.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Logs as Your First Debugging Stop

> 💡 **In one line**
> 
> Container logs are the stdout and stderr output of a container's main process, captured by the Docker daemon's logging driver, and they are the first evidence you read whenever a container misbehaves, crashes or restarts.

You already know the basic `docker logs` command from earlier in this course. This module looks at logs the way an on call engineer does. The question is not "how do I print logs" but "why is the error not where I expected it, and how do I find it in two minutes instead of fifty".

Three facts drive everything in this topic. Docker only sees what the main process writes to stdout and stderr. Logs belong to a container, not to an image or a service name. And the default `json-file` driver keeps logs on the host disk until that exact container is removed.

> If the error never reached stdout or stderr, Docker cannot show it to you, no matter which flag you try.

---

## 2. Reading Logs Fast During an Incident

On a busy service, a plain `docker logs` dumps days of history. During an incident you want a narrow time window, real timestamps and both streams. The outputs below come from an Ubuntu 24.04 host running Docker Engine 27; your IDs and times will differ.

```bash
docker logs --since 15m --timestamps payment-webhook 2>&1 | grep -iE 'error|fatal|refused' | tail -n 20
```

*Last 15 minutes only, with timestamps, both streams merged so grep sees stderr too, and only the last 20 matching lines.*

```plaintext
2026-11-27T14:11:02.418734120Z Error: connect ECONNREFUSED 172.18.0.4:6379
2026-11-27T14:11:42.903311785Z Error: connect ECONNREFUSED 172.18.0.4:6379
2026-11-27T14:12:23.377082146Z Error: connect ECONNREFUSED 172.18.0.4:6379
```

The `2>&1` matters more than it looks. `docker logs` writes the container's stderr lines to your terminal's stderr, and a pipe only carries stdout. Without the redirect, `grep` never sees most error messages. Timestamps from `-t` are always in UTC, so 14:11 UTC is 7:41 PM in India.

| Flag | What it does | When to use it in an incident |
|---|---|---|
| --since 15m | Show lines newer than a duration or timestamp | Match the window of an alert |
| --until 2026-11-27T14:15:00 | Stop at a point in time | Look at the minutes before a crash |
| -t, --timestamps | Prefix each line with the capture time in UTC | Line up logs with metrics and alerts |
| -n, --tail 200 | Only the last N lines | Quick look without flooding the screen |
| -f, --follow | Keep streaming new lines | Watch a fix take effect live |
| --details | Show extra attributes added by log options | When labels or env are attached to logs |

---

## 3. Crash Loops: Logs From Earlier Runs

A container with `restart: unless-stopped` that keeps crashing is still the same container. Docker appends each run's output to the same log file, so `docker logs` shows every attempt, one after another. That is great news, because the very first crash is often the most honest one.

```bash
docker ps -a --filter name=payment-webhook
docker inspect --format 'restarts={{.RestartCount}} exit={{.State.ExitCode}} started={{.State.StartedAt}}' payment-webhook
```

```plaintext
CONTAINER ID   IMAGE                          COMMAND                  CREATED          STATUS                          PORTS     NAMES
4f2a9c1e7b3d   payments/webhook:2.7.1         "docker-entrypoint.s…"   38 minutes ago   Restarting (1) 9 seconds ago              payment-webhook
restarts=14 exit=1 started=2026-11-27T14:12:22.993120931Z
```

Fourteen restarts with exit code 1 tells you the app is failing on its own, not being killed. The next topic covers exit codes in depth. For now, notice that the evidence of all fourteen runs is still on disk, as long as nobody removes or recreates the container.

![Lifecycle of a container's log file from top to bottom. Container created, the log file starts empty. Crash and restart, highlighted in yellow, the same file keeps growing with lines appended. Container stopped, docker logs still works. At the bottom in black, docker rm or recreate, the file is deleted for good.](../images/docker-container-logs/1796028140813-32557200.png)

*Restarts keep the log file. Removing or recreating the container deletes it.*

This is exactly what hit Kartik. `docker compose up -d` with a new image does not restart the old container. It removes it and creates a new one with a new ID and a new, empty log file. The same happens with `docker run --rm` when the process exits.

---

## 4. When docker logs Shows Nothing Useful

Empty or useless logs almost always come from one of a few causes. Work through them in order.

![Decision flow for empty logs. A black start node reads docker logs is empty or missing the error. It leads to the question: is it the same container, check docker ps -a. If it was recreated, a grey node says the old logs are gone, ship logs off the host. If it is the same one, the next question is: does the app log to a file, check the app config. If yes, a yellow node says send it to stdout or symlink the file. If no, a yellow node says check buffering, PYTHONUNBUFFERED and flush.](../images/docker-container-logs/1796028141576-567399677.png)

*Three questions find the cause of most empty log problems.*

| Cause | What you see | Fix |
|---|---|---|
| App writes to a file inside the container | Only a startup banner in docker logs | Configure the app to log to stdout, or symlink the file to /dev/stdout |
| Output is buffered | Lines appear late in bursts, or vanish on a crash | PYTHONUNBUFFERED=1, python -u, or flush after each line |
| Wrong process is PID 1 | A wrapper script hides the app's output | Use exec in the entrypoint so the app inherits stdout |
| Remote driver with cache disabled | docker logs prints an error about the driver | Read the logs in the remote system, or keep the dual logging cache on |
| Container was recreated | Logs start a few minutes ago | Ship logs to a central place before you need them |

#### Pointing a log file at stdout

When you cannot change where an app writes, link its log file to the container's standard streams. The official nginx image uses this same trick for its access and error logs.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
RUN mkdir -p /app/logs \
    && ln -sf /dev/stdout /app/logs/app.log \
    && ln -sf /dev/stderr /app/logs/error.log
USER node
CMD ["node", "server.js"]
```

*Anything the app writes to app.log now lands on stdout, and error.log lands on stderr, so docker logs sees both.*

#### Buffered output

Python and some other runtimes buffer stdout when it is not a terminal, which is always the case in a detached container. Lines sit in memory in chunks of a few kilobytes. If the process is killed, that chunk is lost along with the clue you needed.

```dockerfile
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "worker.py"]
```

*PYTHONUNBUFFERED=1 makes Python write each line immediately, so the last line before a crash reaches docker logs.*

---

## 5. Looking Beyond One Container

Many failures only make sense when you see two services side by side, or when you see what Docker itself was doing.

#### All services in a Compose project

```bash
docker compose logs --since 20m --timestamps --tail 100 payment-webhook redis
```

*Logs from two services interleaved in time order, each line prefixed with the service name.*

```plaintext
redis-1            | 2026-11-27T14:10:58.201447391Z 1:signal-handler (1795788658) Received SIGTERM scheduling shutdown...
redis-1            | 2026-11-27T14:10:58.305119822Z 1:M 27 Nov 2026 14:10:58.305 # Redis is now ready to exit, bye bye...
payment-webhook-1  | 2026-11-27T14:11:02.418734120Z Error: connect ECONNREFUSED 172.18.0.4:6379
```

Now the story is clear: Redis shut down at 14:10:58 and the webhook started failing four seconds later. Neither log alone shows that.

#### What Docker itself saw

```bash
docker events --since 30m --filter container=payment-webhook --filter event=die
sudo journalctl -u docker.service --since "30 min ago" --no-pager | tail -n 5
```

*docker events lists lifecycle events like die and start. journalctl shows the Docker daemon's own log on systemd hosts.*

```plaintext
2026-11-27T19:42:22.871903114+05:30 container die 4f2a9c1e7b3d (execDuration=40, exitCode=1, image=payments/webhook:2.7.1, name=payment-webhook)
```

`docker events` prints times in the host's local time zone, here IST, while `docker logs -t` uses UTC. Keep that in mind when you line them up.

---

## 6. Keeping Logs Safe for the Next Incident

Local logs only help while the container and the host exist. Two settings make them dependable: rotation so the disk never fills, and a copy outside the host so recreating a container never erases evidence.

```yaml
services:
  payment-webhook:
    image: payments/webhook:2.7.2
    restart: unless-stopped
    environment:
      NODE_ENV: production
    logging:
      driver: json-file
      options:
        max-size: "20m"
        max-file: "5"
```

*Per service rotation in compose.yaml. Each container keeps at most five files of 20 MB.*

For a central copy, teams run a log shipper such as Fluent Bit or the CloudWatch agent that reads the container log files, or they switch the driver to `awslogs`, `gcplogs` or `fluentd`. Since Docker Engine 20.10, remote drivers also keep a small local cache, called dual logging, so `docker logs` keeps working unless someone sets `cache-disabled` to true.

> **Note**
> 
> Docker's documentation suggests the `local` driver for hosts that keep logs on disk. It rotates and compresses by default. The default is still `json-file` for backward compatibility.

---

## 7. Kartik's Incident, Replayed Properly

A week later Redis restarted again during a memory upgrade. This time the team had changed three things: the app logged to stdout in JSON, the Dockerfile linked the old log path to stdout, and Fluent Bit shipped every line to a central store.

1. **Scope it:** the alert fired at 7:41 PM, so Kartik ran `docker logs --since 10m -t payment-webhook 2>&1 | tail -n 50`.
2. **Read the first error:** `ECONNREFUSED 172.18.0.4:6379` pointed straight at Redis.
3. **Compare services:** `docker compose logs --since 10m -t redis` showed the planned shutdown four seconds earlier.
4. **Check Docker's view:** `docker events --filter event=die` confirmed exit code 1 on each restart, so nothing was killing the app.
5. **Fix the cause:** Redis came back, and the app's connection retry, added after the first incident, reconnected on its own.
6. **Leave no gap:** nobody ran compose up during the incident, and the central store kept a copy anyway.

> 💡 **What changed**
> 
> The commands were the same ones Kartik had a week earlier. What changed was that the error reached stdout, so it landed in docker logs and in the central store. The whole investigation took 6 minutes and no orders were lost.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker only captures stdout and stderr of the main process; files inside the container are invisible to docker logs.
- Reality: restarts keep the same log file, so earlier crash output is still there.
- Reality: remote drivers keep a local cache since Engine 20.10, so docker logs usually still works.
- Reality: timestamps from docker logs -t are UTC, not your server's local time.

**❌ Cons**

- Myth: docker logs reads every log file the app creates.
- Myth: a restarting container loses the logs of its earlier runs.
- Myth: switching to awslogs always breaks docker logs.
- Myth: log timestamps always match the host clock's time zone.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running compose up during an incident | The container is recreated and its logs vanish | Copy logs out first, or ship them centrally |
| Piping docker logs to grep without 2>&1 | Most error lines on stderr are missed | Always add 2>&1 before the pipe |
| Reading the whole log | Minutes lost scrolling through old lines | Use --since with the alert time |
| Logging to files inside the container | docker logs shows only a banner | Log to stdout or symlink the file |
| Using --rm for long running services | Logs disappear the moment the process exits | Keep --rm for one off commands only |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you have debugged a real container or only started one.

| Question | What a strong answer includes |
|---|---|
| Where does docker logs get its data? | stdout and stderr of PID 1, captured by the logging driver, json-file on the host by default |
| docker logs is empty but the app is logging. Why? | Logging to a file, buffered output, wrapper script, or a recreated container |
| Do logs survive a restart? | Yes for restarts; no after docker rm, --rm or compose recreating the container |
| How do you search errors in logs? | --since, -t, 2>&1 before grep, and compose logs across services |
| How do you keep logs for later? | Rotation with max-size and max-file, plus shipping to a central store |

#### A weak answer and a strong one

> I run docker logs on the container and look for the error.

> I start with docker logs --since around the alert time with -t and 2>&1 so stderr reaches grep. If the container is in a restart loop, I read the first crash, because restarts keep the same log file. If logs are empty I check whether the app writes to a file or buffers output. Once we lost evidence by running compose up mid incident, so now our services log to stdout and Fluent Bit ships everything off the host.

The strong answer shows a method, knows the edge cases and ends with a real lesson learned.

---

## 11. Try This Today

Recreate both failures from Kartik's story on your laptop with Docker Desktop or any Linux VM. It takes about 15 minutes and costs nothing.

- **Crash loop:** run `docker run -d --name loop --restart on-failure:3 alpine sh -c 'echo started; echo boom >&2; exit 1'`, wait 20 seconds, then run `docker logs loop` and count the runs.
- **Stderr trap:** compare `docker logs loop | grep boom` with `docker logs loop 2>&1 | grep boom`.
- **Recreate trap:** run `docker rm -f loop`, start it again with the same command and see that the old lines are gone.
- **Buffering:** run a Python container that prints one line per second and then sleeps forever, once with and once without `-e PYTHONUNBUFFERED=1`, and compare `docker logs` after 5 seconds.

---

## 12. Key Takeaways

- Docker shows only what the main process writes to stdout and stderr.
- Use --since, -t and 2>&1 to cut an incident down to the lines that matter.
- Restarts keep the same log file; docker rm, --rm and recreating a container delete it.
- Empty logs usually mean file logging, buffering or a recreated container.
- Rotate logs on the host and ship a copy off the host before you need it.
- Next up is **Exit Codes**, which explains what numbers like 1, 127 and 137 tell you about why a container stopped.
