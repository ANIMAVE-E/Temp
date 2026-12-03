# HEALTHCHECK

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-healthcheck

Tejas ran the platform team of four at a grocery delivery startup in Pune. The order API was a Node.js service in Docker on two EC2 machines, started with Docker Compose. One Saturday evening, during the 7 PM rush, a bug in a payment SDK left the Node event loop stuck. The process did not crash. It simply stopped answering. `docker ps` on both machines said `Up 3 days`, the uptime dashboard was green, and for 18 minutes about 1,200 customers saw a spinning wheel at checkout.

Support raised the alarm before any monitor did. Tejas restarted both containers by hand and orders came back in under a minute. In the postmortem the question was simple: how can a container that is clearly broken look perfectly fine? The answer was that Docker only knew the process was alive. Nobody had told Docker how to check that the app was actually working. That is exactly what `HEALTHCHECK` is for.

![Map of this topic. A black header node reads HEALTHCHECK and points to six parts. Up is not healthy, running but broken. The instruction, CMD and options. Health states, the three states. Reading health with ps, inspect and events. Who acts on it, Compose, Swarm and K8s. Interview questions, what they really ask.](../images/docker-healthcheck/1796022467601-798465667.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What HEALTHCHECK Actually Does

> 💡 **In one line**
> 
> HEALTHCHECK is a Dockerfile instruction that tells Docker to run a small command inside the container on a schedule, and to mark the container healthy or unhealthy based on that command's exit code.

Without a health check, Docker tracks only one thing: is the main process running? If the process is alive but stuck in a deadlock, out of database connections or serving errors, Docker still reports it as up. A health check adds a second signal that comes from inside the app.

The check runs inside the container, in the same network namespace and file system as the app. So `http://127.0.0.1:3000` in the check means the app itself, not your host. It also means the tool you call, like `curl` or `wget`, must exist in the image.

> A running process tells you the app has not died. A passing health check tells you the app can still do its job.

---

## 2. The Syntax and Its Options

There are two forms. `HEALTHCHECK [OPTIONS] CMD command` sets a check, and `HEALTHCHECK NONE` turns off any check inherited from the base image. Only one health check counts per image. If you write several, the last one wins.

Here is the Dockerfile Tejas wrote for the order API. The Alpine based Node image has BusyBox `wget` built in, so no extra package is needed.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
USER node
EXPOSE 3000
HEALTHCHECK --interval=15s --timeout=3s --start-period=30s --start-interval=2s --retries=3 \
  CMD ["wget", "-qO-", "http://127.0.0.1:3000/healthz"]
CMD ["node", "server.js"]
```

*The check calls the app's own /healthz endpoint every 15 seconds.*

| Option | Default | What it controls |
|---|---|---|
| --interval | 30s | Time between checks once the container is running |
| --timeout | 30s | How long one check may take before it counts as a failure |
| --start-period | 0s | Warm up time when failures do not count towards retries |
| --start-interval | 5s | Time between checks during the start period (Docker Engine 25 and later) |
| --retries | 3 | Failures in a row needed to mark the container unhealthy |

#### Exit codes

The command's exit code is the whole answer. `0` means healthy and `1` means unhealthy. Docker's documentation reserves `2`, so do not use it. That is why shell form checks are usually written like `CMD curl -f http://127.0.0.1:3000/healthz || exit 1`: `curl -f` exits with 22 on an HTTP error, and `|| exit 1` turns any failure into a clean 1. The exec form used above runs `wget` directly without a shell, and any non zero exit still counts as a failure.

> **Note**
> 
> Use 127.0.0.1 instead of localhost in health checks. In some images localhost resolves to the IPv6 address ::1 first, and an app that listens only on IPv4 then fails a check while working fine for real traffic.

---

## 3. The Three Health States

A container with a health check is always in one of three states, and it moves between them in a fixed way.

![Health state flow from top to bottom. The container starts with status starting. During the start period failures do not count yet. Docker then runs the check every interval, highlighted in yellow, and exit 0 means pass. A pass marks it healthy and resets the failure streak to zero. Three failures in a row, where a timeout also counts as a failure, highlighted in yellow. The final black node reads unhealthy, an event is fired and the container keeps running.](../images/docker-healthcheck/1796022468607-693182290.png)

*Unhealthy is a label and an event. On its own, Docker does not stop or restart anything.*

- **starting:** the container has just started and no check has passed yet. Failures inside the start period are ignored. As soon as one check passes, the container becomes healthy, even if the start period has not ended.
- **healthy:** the last check passed. The failure streak is reset to zero.
- **unhealthy:** the check has failed `--retries` times in a row. One later pass flips it back to healthy.

With Tejas's settings, a frozen app is marked unhealthy after three failed checks, 15 seconds apart, each allowed 3 seconds. That is under a minute, compared with 18 minutes of waiting for support tickets.

---

## 4. Reading Health From the Command Line

Once the image has a health check, the status shows up in normal Docker commands. The outputs below are from an Ubuntu 24.04 EC2 machine running Docker Engine 27; your IDs and times will differ.

```bash
docker ps --filter name=orders-api
```

*The STATUS column now includes the health state in brackets.*

```plaintext
CONTAINER ID   IMAGE              COMMAND                  CREATED          STATUS                    PORTS                    NAMES
4b1f9c2d7e10   orders-api:1.4.2   "docker-entrypoint.s…"   12 minutes ago   Up 12 minutes (healthy)   0.0.0.0:3000->3000/tcp   orders-api
```

```bash
docker inspect --format '{{json .State.Health}}' orders-api | jq
```

*Docker keeps the last five check results, with exit code and output.*

```plaintext
{
  "Status": "unhealthy",
  "FailingStreak": 3,
  "Log": [
    {
      "Start": "2026-11-28T19:04:31.112843215Z",
      "End": "2026-11-28T19:04:34.113902114Z",
      "ExitCode": -1,
      "Output": "Health check exceeded timeout (3s)"
    }
  ]
}
```

The output above is trimmed to one log entry. An `ExitCode` of -1 with a timeout message is the classic sign of a hung app: the endpoint did not even answer. A fast exit code of 1 usually means the app answered with an error instead.

```bash
docker ps --filter health=unhealthy
docker events --filter event=health_status
```

*List only unhealthy containers, or stream every health change live.*

---

## 5. Setting or Overriding Checks Without Rebuilding

Sometimes you run an image you did not build, or you want to tune timings per environment. `docker run` has flags for that, and Compose has a `healthcheck` key.

```bash
docker run -d --name orders-api \
  --health-cmd 'wget -qO- http://127.0.0.1:3000/healthz || exit 1' \
  --health-interval 15s --health-timeout 3s --health-retries 3 \
  --health-start-period 30s \
  -p 3000:3000 orders-api:1.4.2
```

*Run time flags replace whatever HEALTHCHECK the image has. --no-healthcheck turns it off.*

In Compose, health checks also fix the classic startup race where the API boots before Postgres accepts connections. `depends_on` with `condition: service_healthy` makes Compose wait until the database check passes.

```yaml
services:
  db:
    image: postgres:17
    environment:
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres -d postgres"]
      interval: 10s
      timeout: 3s
      retries: 5
      start_period: 20s
  api:
    build: .
    depends_on:
      db:
        condition: service_healthy
    ports:
      - "3000:3000"
    restart: unless-stopped
```

*compose.yaml: CMD-SHELL runs the test through a shell, CMD runs it directly.*

---

## 6. Who Actually Reacts to Unhealthy

This is the part most people get wrong. Marking a container unhealthy does not restart it. What happens next depends on what is running the container.

![Decision flow. A black node reads container is unhealthy and points to a yellow question, is the image check used. If no, a grey node says Kubernetes and ECS use their own probes. If yes, a second yellow question asks which Docker tool is running it. Plain docker run only marks it and does not restart. Docker Compose blocks dependents that wait on service_healthy. Docker Swarm kills and replaces the task.](../images/docker-healthcheck/1796022469378-506227372.png)

*The health check is only a signal. Something else has to act on it.*

| Runtime | Uses the image HEALTHCHECK? | What happens when unhealthy |
|---|---|---|
| docker run with a restart policy | Yes | Marked unhealthy only. Restart policies react to exits, not health |
| Docker Compose | Yes | Marked unhealthy; dependents with service_healthy will not start |
| Docker Swarm | Yes | The task is stopped and a new one is scheduled |
| Kubernetes | No | Ignored; use livenessProbe, readinessProbe and startupProbe |
| Amazon ECS | No | Only the healthCheck in the task definition counts |
| Podman | Yes, with Docker format images | Can run a restart or kill action you configure |

So on Tejas's two plain EC2 machines, a health check alone would have produced a correct label and nothing else. The team needed a small watcher to act on it.

---

## 7. Tejas's Incident, Replayed Properly

Here is the setup the team shipped the week after the outage.

1. **Add a cheap endpoint:** `/healthz` in the Node app answers 200 only if the event loop responds within a second. It does not call the payment provider.
2. **Add the HEALTHCHECK** shown in section 2, so every environment gets the same check from the image.
3. **Fix the startup race:** Compose waits for Postgres with `service_healthy`.
4. **Act on the signal:** a systemd service runs a watcher that restarts any container that turns unhealthy and posts to the on call channel.
5. **Alert on repeats:** three restarts within an hour page a human instead of restarting again.

```bash
#!/usr/bin/env bash
set -euo pipefail

docker events --filter event=health_status --format '{{.Actor.Attributes.name}} {{.Action}}' |
  while read -r name action; do
    if [[ "$action" == *": unhealthy" ]]; then
      echo "$(date -Is) $name is unhealthy, restarting it"
      docker restart "$name"
    fi
  done
```

*health-watch.sh: health events arrive with an action like "health_status: unhealthy".*

```plaintext
2026-12-06T19:12:44+05:30 orders-api is unhealthy, restarting it
```

Two weeks later the same SDK bug froze one container at 8:40 PM. It was marked unhealthy 47 seconds later, restarted automatically, and was back to healthy in about 12 seconds. Total checkout impact was roughly one minute on one of two machines, and the load balancer sent most traffic to the other machine anyway.

> 💡 **Keep the check shallow**
> 
> A health check should answer one question: can this container serve requests? If it also checks the database or a third party API, one outside outage makes every container unhealthy at once, and automatic restarts turn a small problem into a full outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: unhealthy is a status and an event; Docker alone does not restart the container.
- Reality: Kubernetes ignores the image HEALTHCHECK and uses its own probes.
- Reality: a good check is fast and cheap, often a simple local HTTP call.
- Reality: the check runs inside the container, so the tool must exist in the image.

**❌ Cons**

- Myth: once a container is unhealthy, Docker restarts it for you.
- Myth: a HEALTHCHECK in the Dockerfile works the same on Kubernetes.
- Myth: the best check tests every dependency the app has.
- Myth: the check runs on the host, so curl on the host is enough.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using curl in an image that has no curl | Every check fails and the container is always unhealthy | Use wget on Alpine, or a small script in the app's own language |
| No start period for a slow starting app | A Java app taking 60s to boot is marked unhealthy and restarted forever | Set --start-period a little above the real boot time |
| Checking the database and payment APIs | One outside outage marks every container unhealthy | Keep the check to the container itself |
| Expecting restart: always to fix unhealthy | The broken container keeps running for hours | Use Swarm, an orchestrator probe or a watcher |
| A heavy check every 2 seconds | The check itself adds CPU load and noise | 15 to 30 seconds with a short timeout is enough for most apps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does HEALTHCHECK do? | Runs a command in the container on a schedule; exit 0 healthy, 1 unhealthy |
| What are the options and defaults? | interval 30s, timeout 30s, start period 0s, retries 3, start interval 5s |
| Does Docker restart an unhealthy container? | No on its own; Swarm replaces tasks, otherwise something must act on the event |
| How does Kubernetes treat it? | Ignores it; liveness, readiness and startup probes are defined in the pod spec |
| What makes a good health endpoint? | Fast, local, no deep dependency checks, honest about the app being stuck |

#### A weak answer and a strong one

> HEALTHCHECK checks if the container is healthy and restarts it if it is not.

> HEALTHCHECK runs a command inside the container every interval, and after the set number of failures in a row Docker marks it unhealthy. Docker itself does not restart it; Swarm replaces the task, Compose can gate dependents on it, and Kubernetes ignores it in favour of its own probes. On plain Docker hosts we watched health_status events and restarted containers that stayed stuck, which cut a checkout outage from 18 minutes to about one.

The strong answer corrects the restart myth, knows where the check is ignored and ends with a real result.

---

## 11. Try This Today

This takes about 15 minutes on any machine with Docker Desktop, or on a free tier Linux instance.

- **Start a checked container:** `docker run -d --name web --health-cmd 'wget -qO- http://127.0.0.1 || exit 1' --health-interval 5s nginx:alpine`
- **Watch it turn healthy:** run `docker ps` a few times and see *starting* change to *healthy*.
- **Break it:** `docker exec web rm /usr/share/nginx/html/index.html` makes nginx answer 403, so the check fails. After three failures, `docker ps` shows *unhealthy* while the container is still up.
- **Read the details:** `docker inspect --format '{{json .State.Health}}' web` and look at FailingStreak and the Output field.
- **Clean up:** `docker rm -f web`

---

## 12. Key Takeaways

- Up means the process is alive. Healthy means the app answered its check.
- HEALTHCHECK runs inside the container; exit 0 is healthy and 1 is unhealthy.
- Tune interval, timeout, start period and retries to your app, and use 127.0.0.1 in the check.
- Docker alone only labels a container unhealthy. Compose, Swarm or your own watcher must act on it, and Kubernetes uses its own probes.
- Keep checks shallow so one outside outage does not take down every container.
- Next up is **CMD vs ENTRYPOINT**, which explains how Docker decides what process runs in your container and how to pass arguments to it.
