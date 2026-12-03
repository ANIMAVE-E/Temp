# Health Checks

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-health-checks

Yuvan was a DevOps engineer at a bus ticket booking company in Kolkata. About 18,000 tickets a day went through a Spring Boot API backed by Postgres and Redis. Every pull request ran integration tests in GitHub Actions: the job started the stack with `docker compose up -d`, then ran about 400 API tests against it.

Roughly one run in five failed in the first few seconds with `Connection refused`. The API took around 40 seconds to boot, but the tests started as soon as the containers were *Up*. Developers learned to click "Re-run jobs" and lost about 14 minutes each time. Someone added `sleep 60` before the tests. Every run got a minute slower, and on a busy shared runner the API sometimes needed 70 seconds, so the flakes never fully stopped.

A month later a different problem hit staging. The API's thread pool got stuck and every request hung, yet `docker compose ps` happily said *Up 3 hours*. Nobody noticed for 40 minutes. Both problems had the same root cause: Docker knew the process was running, but nobody had told it how to check that the app actually worked.

![Map of this topic. A black header node reads Health Checks and points to six parts. The healthcheck block with test, interval and retries. Writing the test with CMD, CMD-SHELL and the double dollar sign. The three states, starting, healthy and unhealthy. Making others wait with service_healthy and the --wait flag. What Compose skips, there is no restart on unhealthy. And interview questions, what they really ask.](../images/docker-health-checks/1796028471626-796604345.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Health Check Actually Is

> 💡 **In one line**
> 
> A health check is a command that Docker runs inside a container on a fixed schedule, and its exit code decides whether the container is marked healthy or unhealthy, which tells you and other services whether the app inside is really working and not just running.

Without a health check, Docker only knows whether the main process is alive. A Java process that is still loading, a database that is replaying its log, or an API stuck on a deadlock all look the same: *Up*. A health check adds a second signal that you define, such as "Postgres answers `pg_isready`" or "the health URL returns 200".

You can define the check in the Dockerfile with `HEALTHCHECK`, as covered in the Dockerfile module, or in Compose with the `healthcheck` key. The Compose version wins when both exist, which lets you add or tune checks for images you did not build, such as `postgres:16` or `redis:7`.

---

## 2. The healthcheck Block, Key by Key

Here is the check Yuvan added to Postgres in `compose.yaml`:

```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: busgo
      POSTGRES_PASSWORD: devpass
      POSTGRES_DB: bookings
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U $${POSTGRES_USER} -d $${POSTGRES_DB}"]
      interval: 5s
      timeout: 3s
      retries: 5
      start_period: 10s
      start_interval: 2s
```

*A health check on the official Postgres image. pg_isready ships inside the image, so nothing extra is needed.*

| Key | What it controls | Default if left out |
|---|---|---|
| test | The command to run; exit 0 means pass, 1 means fail | The image's HEALTHCHECK, if it has one |
| interval | Time between checks once the container is running | 30s |
| timeout | How long one check may take before it counts as failed | 30s |
| retries | Failures in a row needed to mark it unhealthy | 3 |
| start_period | Grace window after start when failures do not count | 0s |
| start_interval | Time between checks during start_period (Docker Engine 25 and later) | 5s |
| disable | true turns off a check inherited from the image | false |

Durations use units like `2s`, `1m30s` or `500ms`. The defaults are slow: with a 30 second interval and 3 retries, a broken container can look healthy for about a minute and a half. Most teams set shorter values for anything that other services wait on.

---

## 3. Writing the Test: CMD, CMD-SHELL and the Dollar Sign Trap

The `test` key has three forms:

- **["CMD", "redis-cli", "ping"]:** runs the program directly, without a shell. Fast and safe, but no pipes, `&&` or variables.
- **["CMD-SHELL", "..."] or a plain string:** runs the text with `/bin/sh -c`, so shell features and the container's environment variables work.
- **["NONE"]:** switches the check off, the same as `disable: true`.

Now the trap. Compose itself replaces `${VAR}` in the file with values from your shell or `.env` file before the container even exists. In the Postgres check above, Yuvan wanted the variables from *inside* the container, so each dollar sign is doubled. `$$` tells Compose to leave a single `$` for the container's shell.

```bash
docker compose config | grep pg_isready
```

*See what Compose will really pass to the container.*

On Yuvan's laptop the output was this; with a single `$` and no `POSTGRES_USER` in the shell, Compose would have printed a warning and left the user name empty.

```plaintext
        - pg_isready -U $${POSTGRES_USER} -d $${POSTGRES_DB}
```

#### Checks for common services

| Service | A reliable test | Note |
|---|---|---|
| Postgres | CMD-SHELL pg_isready -U $${POSTGRES_USER} -d $${POSTGRES_DB} | Ships in the official image |
| Redis | CMD redis-cli ping | Prints PONG and exits 0 |
| MySQL | CMD mysqladmin ping -h localhost | Ships in the official image |
| HTTP API with curl | CMD curl -fsS http://localhost:8080/health | -f makes HTTP errors exit non zero |
| Alpine image with BusyBox | CMD wget -q --spider http://localhost:8080/health | Use when curl is not installed |

> **Note**
> 
> The check runs **inside** the container. `localhost` there means the container itself, and the tool you call must exist in the image. Slim and distroless images often have no curl, so the check fails forever with "executable file not found".

---

## 4. The Three States and How to Read Them

A container with a health check is always in one of three states.

![Health state flow. A white node, container starts, process is running, leads to the yellow state health: starting, the start_period grace window. From starting, an arrow labelled a check passes goes to the black healthy state with exit code 0. Another arrow, labelled grace over and retries fail, goes to the grey unhealthy state, which needs retries failures in a row. From healthy, retries failures in a row lead to unhealthy, and from unhealthy, one check that passes leads back to healthy.](../images/docker-health-checks/1796028472398-641093983.png)

*One success makes a container healthy. Only several failures in a row make it unhealthy.*

Here is the API's check from the same file. Spring Boot exposes `/actuator/health` by default when the Actuator dependency is on the classpath, and the team's Dockerfile installs curl.

```yaml
services:
  api:
    build: ./api
    ports:
      - "8080:8080"
    healthcheck:
      test: ["CMD", "curl", "-fsS", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 3s
      retries: 3
      start_period: 90s
      start_interval: 2s
```

*The API gets a 90 second grace window because it boots in about 40 seconds on a slow runner.*

```bash
docker compose ps
docker inspect --format '{{json .State.Health}}' busgo-api-1
```

*ps shows the state in STATUS. inspect shows the recent check results, including their output.*

On an Ubuntu 24.04 VM the output looks like this, shortened; your times will differ.

```plaintext
NAME            IMAGE         COMMAND                  SERVICE   CREATED         STATUS                            PORTS
busgo-api-1     busgo-api     "java -jar app.jar"      api       2 minutes ago   Up 20 seconds (health: starting)  0.0.0.0:8080->8080/tcp
busgo-cache-1   redis:7       "docker-entrypoint.s…"   cache     2 minutes ago   Up 2 minutes (healthy)            6379/tcp
busgo-db-1      postgres:16   "docker-entrypoint.s…"   db        2 minutes ago   Up 2 minutes (healthy)            5432/tcp

{"Status":"starting","FailingStreak":4,"Log":[{"Start":"2026-11-30T09:41:12.508Z","End":"2026-11-30T09:41:12.561Z","ExitCode":7,"Output":"curl: (7) Failed to connect to localhost port 8080 after 0 ms: Couldn't connect to server\n"}]}
```

`FailingStreak` is 4, yet the state is still *starting*, because failures inside `start_period` do not count. The `Output` field is the first place to look when a check refuses to pass.

---

## 5. Making Other Services Wait

A health check becomes truly useful when something waits for it. Compose offers two ways.

```yaml
services:
  api:
    build: ./api
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_healthy
```

*The long depends_on syntax. Compose starts api only after db and cache report healthy.*

```bash
docker compose up -d --wait --wait-timeout 180
```

*--wait makes the command return only when every service is running and healthy, and fail if that takes longer than 180 seconds.*

![Start up order with health checks, in two rows. First row: db starts and runs pg_isready every 5 seconds, then db becomes healthy and is accepting connections, highlighted in yellow, then the api starts and Spring Boot boots. Second row: the api becomes healthy when the actuator says UP, highlighted in yellow, then docker compose up --wait returns with exit code 0, and finally the black node, tests run against a ready stack.](../images/docker-health-checks/1796028473085-88988599.png)

*service_healthy orders the start up. --wait tells your script when the whole stack is ready.*

If a service with `service_healthy` never becomes healthy, Compose stops and reports that the dependency failed to start, instead of starting the API against a broken database. If `--wait` times out, the command exits non zero, so a CI job fails loudly with a clear reason.

---

## 6. What Compose Does Not Do With Unhealthy

This surprises many people. In plain Docker and Docker Compose, an unhealthy container is **not** restarted. Restart policies such as `restart: unless-stopped` react only when the main process exits. A hung API with a running JVM stays unhealthy until someone acts.

| Platform | Reaction to a failing health check |
|---|---|
| Docker Compose | Marks it unhealthy and shows it in ps; nothing restarts |
| Docker Swarm | Replaces the task with a new container |
| Kubernetes | Uses its own liveness and readiness probes, not Docker's check |
| Amazon ECS | Container health checks in the task definition can make ECS replace the task |

On a single host you can still act on the signal. Docker emits an event every time the state changes, which a monitoring agent or a small script can watch:

```bash
docker events --filter event=health_status
```

*Stream health changes. An alert can fire on health_status: unhealthy.*

---

## 7. Yuvan's Pipeline, Fixed Properly

1. **Check the dependencies:** `pg_isready` for Postgres and `redis-cli ping` for Redis, every 5 seconds.
2. **Check the API itself:** curl on `/actuator/health` with a 90 second `start_period` and a 2 second `start_interval`.
3. **Order the start up:** `depends_on` with `condition: service_healthy` on the API.
4. **Remove the sleep:** the workflow runs `docker compose up -d --build --wait --wait-timeout 180` instead.
5. **Print logs on failure:** a step dumps `docker compose logs` when anything fails, so nobody has to guess.
6. **Watch staging:** the monitoring agent alerts on `health_status: unhealthy` events.

```yaml
name: integration

on:
  pull_request:

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Start the stack and wait until healthy
        run: docker compose up -d --build --wait --wait-timeout 180
      - name: Run integration tests
        run: ./gradlew integrationTest
      - name: Show logs on failure
        if: failure()
        run: docker compose logs --no-color
      - name: Tear down
        if: always()
        run: docker compose down -v
```

*.github/workflows/integration.yml*

Over the next 200 runs there was not a single `Connection refused`. The average job got about a minute shorter because the fixed 60 second sleep was gone, and the API was usually ready in 35 to 45 seconds. On staging, the next thread pool hang raised an alert within 30 seconds.

> 💡 **Running is not ready**
> 
> Docker can only see processes. A health check is how you teach it what working means for your app. Without one, every tool that waits on Docker, including depends_on and your CI job, is waiting on the wrong signal.

---

## 8. Common Myths

**✅ Pros**

- Reality: Compose only marks the container unhealthy; restarts happen only when the process exits.
- Reality: one passing check during start_period makes the container healthy straight away.
- Reality: the check runs inside the container, so the tool must exist in the image.
- Reality: plain depends_on waits only for the container to start; service_healthy waits for the check.

**❌ Cons**

- Myth: an unhealthy container is restarted automatically by its restart policy.
- Myth: start_period always delays the healthy state by its full length.
- Myth: the health check runs on the host, so curl on the laptop is enough.
- Myth: any depends_on waits for the database to be ready.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using curl in an image without curl | The check fails forever and dependants never start | Install the tool, or use wget or a built in binary |
| Single $ for container variables | Compose substitutes an empty value and the check fails | Write $$ for variables the container should expand |
| No start_period on slow apps | Boot time failures mark the app unhealthy too early | Set start_period above the worst boot time |
| A check that calls other services | A Redis blip marks every API container unhealthy | Check this container's own readiness only |
| Keeping sleep 60 in scripts | Slow pipelines that still fail on slow runners | Use up --wait with a timeout |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a container health check? | A command run inside the container; exit code sets healthy or unhealthy |
| Explain interval, timeout, retries, start_period | Schedule, per check limit, failures in a row, grace window, and the defaults |
| Does Docker restart unhealthy containers? | Not in plain Docker or Compose; Swarm replaces tasks, Kubernetes uses probes |
| How do you make the API wait for the database? | Healthcheck on db plus depends_on condition service_healthy |
| Why $$ in a Compose healthcheck? | Escapes Compose interpolation so the container's shell expands the variable |

#### A weak answer and a strong one

> A health check checks if the container is healthy, and Docker restarts it if it is not.

> A health check is a command Docker runs inside the container every interval; exit 0 is a pass. After retries failures in a row the container turns unhealthy, and start_period gives slow apps a grace window. Compose does not restart unhealthy containers, so I use the state for ordering with service_healthy, for CI with up --wait, and for alerts through docker events. That removed a sleep 60 and all the connection refused flakes from our pipeline.

The weak answer contains a common wrong belief about restarts. The strong one corrects it and shows three practical uses.

---

## 11. Try This Today

About 20 minutes on Docker Desktop or a free tier Linux VM with Docker Engine.

- **Write the file:** a `compose.yaml` with `db` on `postgres:16`, using the health check from section 2.
- **Watch it change:** run `docker compose up -d`, then `docker compose ps` a few times and see *health: starting* turn into *healthy*.
- **Read the log:** run `docker inspect --format '{{json .State.Health}}' $(docker compose ps -q db)`.
- **Break it:** change the test to use a user name that does not exist, recreate with `docker compose up -d` and watch it turn unhealthy.
- **Try --wait:** run `docker compose up -d --wait --wait-timeout 30` on the broken file and note the non zero exit code with `echo $?`.
- **Clean up:** run `docker compose down -v`.

---

## 12. Key Takeaways

- A health check is a command run inside the container; its exit code makes the container healthy or unhealthy.
- Tune interval, timeout, retries, start_period and start_interval; the defaults are slow.
- Use CMD for simple checks, CMD-SHELL for shell features, and $$ for variables the container should expand.
- depends_on with service_healthy and docker compose up --wait turn the signal into reliable start up and CI.
- Compose never restarts unhealthy containers; alert on health_status events or use an orchestrator.
- Next up is **Common Compose Commands**, which covers the commands you will run every day to start, inspect, debug and clean up a Compose project.
