# Container Lifecycle

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-container-lifecycle

Rishi was the only DevOps engineer at a logistics startup in Pune. The team ran its nightly integration tests on a single Jenkins server on AWS with a 100 GB disk. Every test run started about 60 containers: Postgres, Redis, a mock SMS service and dozens of short lived test workers. It had worked for months, so nobody looked at it.

At 6:40 one Monday morning the disk hit 100% and every build failed. Nine developers sat waiting for two hours. Rishi ran `docker ps` and saw only four containers, which looked normal. Then Rishi ran `docker ps -a` and the list scrolled for a long time: 2,317 containers, almost all of them *Exited*, together holding 61 GB of writable layers and logs. One of the four, the mock SMS service, showed *Restarting (1)* and had restarted 47 times since midnight. The teardown step was slow too: stopping 12 containers took two full minutes, because each one waited exactly 10 seconds before dying.

None of this was a Docker bug. Every container had followed its lifecycle perfectly; Rishi simply did not know that lifecycle yet.

![Map of this topic. A black header node reads Container Lifecycle and points to six parts. The states, from created to removed. Moving between states with start, stop, pause and rm. What docker stop does, SIGTERM then wait then SIGKILL. Restart policies, no, on-failure and always. Cleaning up with --rm and prune. Interview questions on exit codes and states.](../images/docker-container-lifecycle/1796022544966-88667602.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Container Lifecycle Is

> 💡 **In one line**
> 
> The container lifecycle is the set of states a container moves through, created, running, paused, exited and removed, along with the Docker commands and events that move it from one state to the next.

An image is a read only template. A **container** is one instance of that image with its own writable layer, its own network settings and one main process, called PID 1 inside the container. The lifecycle is really the story of that main process.

The key idea is this: **a container that has stopped is not gone**. It keeps its writable layer, its logs, its exit code and its configuration until someone removes it. That is exactly why Rishi's disk filled up.

---

## 2. The States, One by One

Docker reports seven possible states. Five of them you will see every day, and two are rare.

![State diagram of a container. A black image node, nginx:1.27 on disk, goes through docker create to Created, where the layer is ready but no process runs. Created goes through docker start to Running, shown in yellow, where PID 1 is alive. Running goes through pause to Paused, frozen by the cgroup freezer, and unpause brings it back to Running. Running goes to Exited through a stop or a crash, and the exit code is saved. Exited can go back to Running with start, or go through docker rm to the black Removed node, where the layer and metadata are gone.](../images/docker-container-lifecycle/1796022545790-187800705.png)

*A container only leaves the disk when it reaches Removed. Every other state still uses space.*

| State | What it means | How you get there | Shown in docker ps -a as |
|---|---|---|---|
| created | Container exists, process never started | docker create | Created |
| running | Main process is alive | docker start, docker run | Up 5 minutes |
| paused | Every process is frozen in memory | docker pause | Up 5 minutes (Paused) |
| restarting | Docker is restarting it under a restart policy | Process exits while a policy applies | Restarting (1) 8 seconds ago |
| exited | Main process ended, record kept | docker stop, docker kill, process exit | Exited (0) 3 minutes ago |
| removing | Removal is in progress | docker rm on a large container | Removal In Progress |
| dead | Removal failed halfway, often a busy mount | A failed docker rm | Dead |

Paused is not stopped. The cgroup freezer holds every process in memory, and they resume exactly where they were.

---

## 3. The Commands That Move a Container

Here is the whole lifecycle driven by hand. The outputs below come from Docker Engine on an Ubuntu 24.04 server; your IDs and times will differ.

```bash
docker create --name web -p 8080:80 nginx:1.27
docker ps -a --filter name=web --format '{{.Names}}  {{.Status}}'
docker start web
docker pause web
docker ps --filter name=web --format '{{.Names}}  {{.Status}}'
docker unpause web
docker stop web
docker ps -a --filter name=web --format '{{.Names}}  {{.Status}}'
```

*`docker create` prints a 64 character ID. `docker start`, `pause`, `unpause` and `stop` each print the container name when they succeed.*

```plaintext
3f2a1c9e8b7d6a5f4e3d2c1b0a9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4c3b2a1f
web  Created
web
web
web  Up 12 seconds (Paused)
web
web
web  Exited (0) 1 second ago
```

nginx exited with code 0 because its image sets `STOPSIGNAL SIGQUIT`, which nginx treats as a graceful shutdown. Now remove it. A running container cannot be removed without force.

```bash
docker rm web
docker rm -f web-old
docker rm -v web-test
```

*`rm` removes a stopped container. `-f` kills a running one first with SIGKILL. `-v` also deletes anonymous volumes that belonged to it.*

- **docker restart:** is a stop followed by a start, so it respects the same timeout.
- **docker kill:** sends SIGKILL by default, or any signal you pass with `-s`, such as `docker kill -s HUP web` to make nginx reload its config.

---

## 4. What Really Happens on docker stop

`docker stop` is polite first and forceful later, which explains Rishi's slow teardown.

![Flow of docker stop from top to bottom. You run docker stop web. Docker sends SIGTERM to PID 1, or the signal set by STOPSIGNAL in the image, shown in yellow. A decision asks whether the process exited within 10 seconds. If yes, the result is a clean exit with code 0 or 143. If no, Docker sends SIGKILL, shown in yellow, which the process cannot refuse, and the result is a forced exit with code 137.](../images/docker-container-lifecycle/1796022546973-702032635.png)

*If the stop takes exactly 10 seconds and ends in 137, the app never saw the signal.*

Inside a container, PID 1 is special. The Linux kernel does not apply the default action for SIGTERM to PID 1, so if the program has no handler for it, the signal is simply ignored. Docker waits the full 10 seconds and then sends SIGKILL. Rishi's mock SMS service was a Node.js app with no SIGTERM handler, started with a shell form `CMD node server.js`. In shell form, PID 1 can be `/bin/sh`, which does not pass the signal on to the app.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
USER 1000:1000
STOPSIGNAL SIGTERM
CMD ["node", "server.js"]
```

*Exec form `CMD ["node", "server.js"]` makes node itself PID 1, so the signal reaches the app. UID 1000 is the `node` user in the official image. The app should still listen for SIGTERM and close connections.*

```bash
docker run -d --init --name mock-sms --stop-timeout 20 mock-sms:1.5
docker stop -t 5 ci-worker-7
```

*`--init` runs a tiny init process as PID 1 that forwards signals and reaps zombies. `--stop-timeout` sets the default wait for this container, and `-t` overrides it for one stop.*

| Exit code | Usual meaning | What to check |
|---|---|---|
| 0 | Process finished normally | Nothing, this is healthy |
| 1 | The app reported an error | docker logs for a stack trace |
| 125 | docker run itself failed | A wrong flag or name already in use |
| 126 or 127 | Command found but not runnable, or not found | The CMD or ENTRYPOINT path |
| 137 | Killed with SIGKILL (128 + 9) | OOMKilled in docker inspect, or a stop timeout |
| 143 | Ended by SIGTERM (128 + 15) | Usually a normal stop |

---

## 5. Restart Policies and the Restarting State

A restart policy tells Docker what to do when the main process exits. You set it on `docker run` or change it later with `docker update`.

| Policy | When Docker restarts it | After you stop it by hand |
|---|---|---|
| no (default) | Never | Stays stopped |
| on-failure[:N] | Only after a non zero exit, at most N times if N is set | Stays stopped |
| always | After any exit, even code 0 | Stays stopped until the daemon or server restarts, then starts again |
| unless-stopped | After any exit, even code 0 | Stays stopped, even after the daemon or server restarts |

The difference between `always` and `unless-stopped` only shows up after a reboot or a Docker daemon restart. That makes `unless-stopped` the usual choice for long running services on a single server.

Docker does not restart instantly forever. It waits 100 milliseconds before the first restart and doubles the delay each time, up to about a minute. The delay resets once the container stays up for at least 10 seconds. That is why Rishi's mock SMS container showed *Restarting (1)*: it crashed on startup because a config file was missing, and `--restart always` kept trying all night.

```bash
docker inspect -f '{{.State.Status}} exit={{.State.ExitCode}} oom={{.State.OOMKilled}} restarts={{.RestartCount}}' mock-sms
docker update --restart on-failure:5 mock-sms
```

*Read the state, last exit code, OOM flag and restart count, then cap the retries at five.*

```plaintext
restarting exit=1 oom=false restarts=47
mock-sms
```

> **Note**
> 
> A HEALTHCHECK only marks a container healthy or unhealthy. Plain Docker never restarts a container for being unhealthy; restart policies react only to the process exiting. Swarm and Kubernetes are the ones that act on health.

---

## 6. Watching the Lifecycle: ps, inspect and events

```bash
docker ps -a --filter status=exited --format '{{.Names}}\t{{.Status}}' | head -3
docker ps -aq --filter status=exited | wc -l
```

*Filter by any state: created, restarting, running, removing, paused, exited or dead. `-q` prints only IDs, which is handy for counting.*

```plaintext
ci-worker-58	Exited (0) 9 hours ago
ci-worker-57	Exited (0) 9 hours ago
ci-worker-56	Exited (137) 9 hours ago
2313
```

`docker events` streams every lifecycle change as it happens.

```bash
docker events --filter container=web --format '{{.Time}} {{.Action}}'
```

```plaintext
1796018102 create
1796018102 start
1796018131 pause
1796018140 unpause
1796018155 kill
1796018155 die
1796018155 stop
1796018160 destroy
```

Notice that a stop shows up as *kill*, then *die*, then *stop*. The kill event is Docker sending SIGTERM, and die is the moment the process actually ended. If a container dies by itself you see *die* without *stop*, and an out of memory kill adds an *oom* event first.

---

## 7. Cleaning Up: --rm and prune

Every `docker run` in Rishi's pipeline left an exited container behind with its writable layer and JSON log file.

```bash
docker system df
```

*Shows how much space images, containers, volumes and build cache use, and how much is reclaimable.*

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          38        3         14.2GB    9.8GB (69%)
Containers      2317      4         61.3GB    61.1GB (99%)
Local Volumes   12        2         2.1GB     1.6GB (76%)
Build Cache     214       0         6.5GB     6.5GB
```

Here is how Rishi fixed it properly, in order.

1. **Free space now:** `docker container prune -f` removed every stopped container and reclaimed 61.1 GB in under a minute.
2. **Stop the leak:** every short lived test container in the pipeline now uses `docker run --rm`, so Docker removes it the moment it exits.
3. **Fix the crash loop:** the mock SMS service got its missing config mounted and a restart policy of `on-failure:5` instead of `always`.
4. **Fix the slow stops:** exec form CMD and a SIGTERM handler brought each stop from 10 seconds to under one.
5. **Add a safety net:** a nightly cleanup script removes anything stopped for more than 24 hours.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Before cleanup:"
docker system df

docker container prune --force --filter "until=24h"

echo "After cleanup:"
docker system df
```

*Saved as /usr/local/bin/docker-cleanup.sh and run from cron at 2 AM. The `until=24h` filter leaves recent containers alone so failed runs can still be debugged in the morning.*

```plaintext
Deleted Containers:
9a7c3e1f0b2d4c6e8a0b1c3d5e7f9a1b3c5d7e9f1a3b5c7d9e1f3a5b7c9d1e3f
2b4d6f8a0c2e4a6c8e0a2c4e6a8c0e2a4c6e8a0c2e4a6c8e0a2c4e6a8c0e2a4c

Total reclaimed space: 412.6MB
```

> 💡 **What changed**
> 
> Rishi did not buy a bigger disk. The teardown went from two minutes to about ten seconds, the disk has stayed under 40% for months, and the developers stopped losing their Monday mornings. All of it came from knowing which state each container ends up in and who is responsible for removing it.

---

## 8. Common Myths

**✅ Pros**

- Reality: a stopped container keeps its writable layer, logs and config until you remove it.
- Reality: docker stop sends SIGTERM first and only kills after the timeout.
- Reality: a paused container still holds its memory; only stopping frees it.
- Reality: plain Docker restarts on process exit, not on a failed health check.

**❌ Cons**

- Myth: stopping a container deletes it and frees the disk.
- Myth: docker stop and docker kill are the same thing.
- Myth: pausing a container is a cheap way to save RAM.
- Myth: an unhealthy container is restarted automatically by Docker.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running test containers without --rm | Thousands of exited containers fill the disk | Use --rm for one off and CI containers |
| Using restart always on a broken app | It crash loops all night and hides the real error | Use on-failure with a retry cap and read the logs |
| Shell form CMD with no signal handling | Every stop waits 10 seconds and ends in 137 | Use exec form, handle SIGTERM or add --init |
| Treating 137 as a normal stop | Real out of memory kills go unnoticed | Check OOMKilled in docker inspect |
| Using docker rm -f as a habit | Apps never get a chance to close cleanly | Run docker stop first, then docker rm |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What states can a container be in? | created, running, paused, restarting, exited, removing, dead, and that exited still uses disk |
| Difference between docker stop and docker kill? | SIGTERM, a 10 second grace period, then SIGKILL, versus SIGKILL straight away |
| A container exits with 137. What happened? | Killed by SIGKILL; check OOMKilled first, then a stop timeout |
| Explain restart policies. | no, on-failure with a count, always, unless-stopped, and the backoff delay |
| Why does docker stop take exactly 10 seconds? | PID 1 ignores SIGTERM, often shell form CMD; fix with exec form, a handler or --init |

#### A weak answer and a strong one

> A container can be running or stopped. You use docker stop to stop it and docker rm to delete it.

> A container moves from created to running, can be paused, and ends up exited when its main process ends. Exited containers still keep their writable layer and logs, so in CI I use --rm and a nightly prune with an until filter. docker stop sends SIGTERM and waits 10 seconds before SIGKILL, so a stop that always takes 10 seconds and ends in 137 tells me PID 1 is ignoring the signal. I fixed exactly that on a Jenkins server by switching to exec form CMD.

---

## 11. Try This Today

This takes about 15 minutes on Docker Desktop, a Linux VM or the free Play with Docker lab.

- **Walk the states:** run `docker create --name lab nginx:1.27`, then start, pause, unpause and stop it, checking `docker ps -a` after each step.
- **Watch the events:** keep `docker events --filter container=lab` open in a second terminal while you do it.
- **See the 10 second wait:** run `docker run -d --name sleeper alpine:3.20 sleep 600`, then `time docker stop sleeper`. It takes about 10 seconds and the exit code is 137, because sleep as PID 1 ignores SIGTERM. Repeat with `--init` and compare.
- **Clean up:** run `docker system df`, then `docker container prune`, and see how much space comes back.

---

## 12. Key Takeaways

- A container moves through created, running, paused, restarting and exited, and only leaves the disk when it is removed.
- docker stop sends SIGTERM, waits 10 seconds by default, then sends SIGKILL; docker kill skips the wait.
- Exit code 137 means SIGKILL, so check OOMKilled; 143 means the app ended on SIGTERM.
- Restart policies react to the process exiting, with a growing delay, and never to a health check on plain Docker.
- Use --rm for short lived containers and a filtered prune as a safety net.
- Next up is **docker run**, which covers the flags that decide how a container starts, from ports and volumes to memory limits and restart policies.
