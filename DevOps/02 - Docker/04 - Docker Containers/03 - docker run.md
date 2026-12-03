# docker run

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-run

Samar was a backend developer at an edtech startup in Hyderabad who had slowly become the person who looked after servers. The mock test platform ran on one 8 GB EC2 machine: an API container, a Postgres container and a Redis container, all started by hand with `docker run` commands copied from a README six months earlier. It worked, so nobody touched it.

One Sunday evening, 1,200 students sat a national mock test. At 7:12 PM a memory leak in the API pushed it to almost 7 GB. With no memory limit on any container, the whole server froze and Samar had to reboot the EC2 instance. None of the containers came back, because none had a restart policy. In a panic Samar ran `docker rm db` and started Postgres again with the README command. The database came up empty. Every student registration was gone, the test was cancelled and the support inbox filled with 400 angry emails.

The data was not actually lost. It was sitting in an anonymous volume with a 64 character random name that nobody knew about. Finding it took Samar three hours. Every part of that night came down to flags that were missing from a `docker run` command.

![Map of this topic. A black header node reads docker run and points to six parts. What it does, pull, create and start. Anatomy and flags, -d, -it, --rm and --name. Ports and data, -p, -v and --network. Memory and CPU limits, --memory and --cpus. Staying up, restart, health and logs. Interview questions on the flags they ask about.](../images/docker-docker-run/1796022716429-491436867.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker run Actually Does

> 💡 **In one line**
> 
> docker run creates a new container from an image and starts it in one step, pulling the image first if it is not on the host, and its flags decide the container's name, ports, storage, network, limits and restart behaviour.

Under the hood it is three operations joined together: `docker pull` if needed, `docker create` and `docker start`, plus attaching your terminal unless you ask for the background.

![Flow of docker run from top to bottom. You type docker run -d nginx:1.27 and the CLI sends an API call. The Docker daemon, dockerd, receives it. A decision asks whether the image is on this host. If no, Docker pulls the layers from the registry. If yes, or after the pull, Docker creates the container with its layer, network and mounts, shown in yellow. Then containerd and runc start PID 1, also yellow. The black result node says -d prints the ID, otherwise your terminal attaches.](../images/docker-docker-run/1796022717144-722034065.png)

*Every docker run makes a brand new container. It never reuses an old one.*

That last point matters. Running the same `docker run` twice gives you two containers, or an error if you used the same `--name`. To bring back an existing container you use `docker start`.

---

## 2. Anatomy of the Command and Everyday Flags

```bash
docker run [OPTIONS] IMAGE [COMMAND] [ARG...]
```

*Options go before the image. Anything after the image replaces the image's default command.*

```bash
docker run --rm alpine:3.20 echo hello
docker run --rm -it ubuntu:24.04 bash
docker run -d --name web nginx:1.27
```

*A one shot command, an interactive shell and a background service.*

The output below is from Docker Engine on an Ubuntu 24.04 server where nginx was not yet pulled; your IDs and digests will differ.

```plaintext
hello
root@4c1f8a2b9d3e:/# exit
Unable to find image 'nginx:1.27' locally
1.27: Pulling from library/nginx
2d429b9e73a6: Pull complete
9b1039c85176: Pull complete
Digest: sha256:6784fb0834aa7dbbe12e3d7471e69c290df3e6ba810dc38b34ae33d3c1c05f7d
Status: Downloaded newer image for nginx:1.27
8e5c0d7a1b4f2e9c6a3d0b8f5e2c9a6d3b0f7e4c1a8d5b2e9f6c3a0d7b4e1f8c
```

| Flag | What it does | When you use it |
|---|---|---|
| -d, --detach | Runs in the background and prints the ID | Any long running service |
| -i and -t (usually -it) | Keeps stdin open and gives you a terminal | Interactive shells and debugging |
| --rm | Removes the container when it exits | One off commands, tests, CI jobs |
| --name | Gives a fixed, readable name | Anything you will refer to later |
| -e, --env-file | Sets environment variables | Config such as DB_HOST or TZ |
| -u, --user | Runs as a given user or UID | Avoiding root inside the container |
| -w, --workdir | Sets the working directory | Running scripts from a project folder |
| --entrypoint | Replaces the image's ENTRYPOINT | Getting a shell in an image that runs an app |
| --pull always | Pulls the image even if it exists locally | Making sure a moving tag is fresh |

---

## 3. Ports: -p and -P

A container has its own network namespace, so nothing outside can reach its ports until you publish them. The format is `-p HOST_PORT:CONTAINER_PORT`, with an optional host IP in front.

```bash
docker run -d --name web -p 8080:80 nginx:1.27
docker run -d --name web2 -p 127.0.0.1:8081:80 nginx:1.27
docker run -d --name web3 -P nginx:1.27
docker port web3
```

*`-p 8080:80` listens on every host interface. Adding `127.0.0.1` keeps it local to the server. `-P` publishes every EXPOSEd port to a random high port.*

```plaintext
80/tcp -> 0.0.0.0:32768
80/tcp -> [::]:32768
```

> **Note**
> 
> Docker writes its own firewall rules for published ports. On many Ubuntu servers a port published as `-p 6379:6379` stays reachable from outside even when `ufw` says it is blocked. Publish databases and caches on 127.0.0.1, or do not publish them at all and use a Docker network.

---

## 4. Data: Volumes and Bind Mounts

This is the flag that cost Samar three hours. The `postgres` image declares a VOLUME for its data folder. If you do not mount anything there, Docker creates an **anonymous volume** with a random name. It survives a restart, but `docker run` after `docker rm` creates a fresh, empty one.

```bash
docker volume ls
```

*On Samar's server the old data was hiding in a volume like the first one.*

```plaintext
DRIVER    VOLUME NAME
local     3b9f1e0c7a5d2b8e4f6a1c9d0e7b3a5f2c8d6e4a1b9f0c7d5e3a2b8f6c4d1e0a
local     a71c0e4d9b2f5a8c3e6d1b0f7a4c9e2d5b8f1a3c6e0d4b7a2f9c5e8d1b6a3f0c
```

```bash
docker volume create pgdata
docker run -d --name db -v pgdata:/var/lib/postgresql/data --env-file /etc/exam/db.env postgres:16
docker run --rm -v "$PWD":/app -w /app node:22-alpine npm test
```

*A **named volume** such as `pgdata` is managed by Docker and outlives any container. A **bind mount** such as `"$PWD":/app` maps a host folder straight in.*

The longer `--mount` syntax does the same thing with clearer keys, for example `--mount type=volume,src=pgdata,dst=/var/lib/postgresql/data`. Unlike `-v`, it fails if a bind mount source folder does not exist instead of quietly creating it.

---

## 5. Limits: Memory, CPU and Processes

By default a container can use all of the host's memory and CPU. One leaky container can take the whole machine down with it, which is exactly what froze Samar's server.

```bash
docker run -d --name api --memory 1g --memory-swap 1g --cpus 1 --pids-limit 200 exam-api:2.8.1
docker stats --no-stream
```

*`--memory` is a hard cap. Setting `--memory-swap` to the same value means no extra swap. `--cpus 1` allows one CPU's worth of time. `--pids-limit` stops a fork bomb.*

```plaintext
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O           BLOCK I/O        PIDS
7b1d2e9f4c3a   api       12.41%    412.3MiB / 1GiB     40.26%    18.2MB / 22.7MB   0B / 0B          23
5e8c1a0d9b2f   db        3.08%     186.9MiB / 2GiB     9.13%     9.4MB / 15.1MB    41.2MB / 210MB   14
```

When a container hits its memory limit, the kernel kills a process inside *that* container only. `docker inspect` then shows `OOMKilled: true` and exit code 137, and every other container on the host keeps running.

---

## 6. Staying Up: Restart, Health and Logs

```bash
docker run -d --name api \
  --restart unless-stopped \
  --health-cmd "wget -qO- http://localhost:3000/health || exit 1" \
  --health-interval 30s --health-retries 3 \
  --log-opt max-size=10m --log-opt max-file=3 \
  --init \
  exam-api:2.8.1
```

*Restart after crashes and reboots, check health every 30 seconds, keep at most three 10 MB log files, and use a small init as PID 1 so signals reach the app.*

- **--restart:** `no`, `on-failure[:N]`, `always` or `unless-stopped`. It reacts to the process exiting.
- **--health-cmd:** runs inside the container. `docker ps` then shows *(healthy)* or *(unhealthy)* next to the status.
- **--log-opt:** caps the default json-file log driver. Without it, a chatty container's log grows until the disk is full.
- **--read-only with --tmpfs /tmp:** makes the root filesystem read only and gives the app a small in memory scratch folder.

---

## 7. Samar's Stack, Run Properly

After the incident Samar rewrote the README commands into one script and tested it on a staging VM before the next test weekend.

1. **Create a user defined network** so containers find each other by name, and nothing needs a published database port.
2. **Create a named volume** for Postgres, so `docker rm` can never take the data with it.
3. **Move config out of the command** into env files owned by root with mode 600.
4. **Cap memory and CPU** for every container, leaving headroom for the OS.
5. **Add restart policies, health checks and log limits** so a crash at 7 PM fixes itself.
6. **Publish the API on 127.0.0.1 only**, behind nginx on the host that handles HTTPS.

```bash
#!/usr/bin/env bash
set -euo pipefail

docker network create examnet 2>/dev/null || true
docker volume create pgdata >/dev/null

docker run -d --name db \
  --network examnet \
  --restart unless-stopped \
  --env-file /etc/exam/db.env \
  -v pgdata:/var/lib/postgresql/data \
  --memory 2g --cpus 1.5 \
  postgres:16

docker run -d --name api \
  --network examnet \
  --restart unless-stopped \
  -p 127.0.0.1:8080:3000 \
  --env-file /etc/exam/api.env \
  --memory 1g --memory-swap 1g --cpus 1 --pids-limit 200 \
  --init --read-only --tmpfs /tmp \
  --health-cmd "wget -qO- http://localhost:3000/health || exit 1" \
  --health-interval 30s --health-retries 3 \
  --log-opt max-size=10m --log-opt max-file=3 \
  exam-api:2.8.1
```

*run-stack.sh. Inside api.env the database URL uses the host name `db`, which Docker's DNS resolves on the examnet network.*

![How the flags connect Samar's stack, in two rows. Top row: students reach nginx on the host over HTTPS, nginx forwards to the published port -p 127.0.0.1:8080:3000 shown in yellow, which maps to the api container on port 3000 with a 1 GB limit. An edge labelled --network examnet goes from the api container to the bottom row. Bottom row: the db container, found by name on examnet, stores its data in the black pgdata volume, which survives docker rm.](../images/docker-docker-run/1796022717820-104591235.png)

*Only the API port is published, and only on localhost. The database is reachable by name inside examnet.*

At the next mock test the same leak appeared at 8:05 PM. This time the API hit its 1 GB limit, was OOM killed and restarted in four seconds. Postgres never noticed. Students saw one slow page, and Samar found out from the morning's `docker inspect` instead of from 400 emails.

> 💡 **Why it worked**
> 
> Nothing about the app changed that weekend. The fix was entirely in how the containers were started: a limit kept one failure inside one container, a named volume kept the data safe, and a restart policy turned a crash into a four second blip.

---

## 8. Common Myths

**✅ Pros**

- Reality: every docker run makes a new container; docker start brings back an old one.
- Reality: without a named volume or bind mount, data lives with that container's anonymous volume or layer.
- Reality: Docker's firewall rules can expose a published port even when ufw blocks it.
- Reality: with no limits, one container can use all the host's memory and CPU.

**❌ Cons**

- Myth: running the same docker run again restarts the old container.
- Myth: database data is always safe because containers persist.
- Myth: ufw protects every published container port.
- Myth: containers are isolated, so one cannot starve the others.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting flags after the image name | The flags are passed to the app, which errors or ignores them | Keep every option before the image |
| No volume for a database | docker rm plus a new run gives an empty database | Use a named volume such as pgdata |
| Publishing Redis or Postgres on 0.0.0.0 | The service is reachable from the internet | Use a Docker network or bind to 127.0.0.1 |
| No memory limit | One leak starves the whole host and every container on it | Set --memory on every service |
| Using the latest tag | A new major version arrives without warning | Pin a version such as postgres:16 |
| Passwords typed with -e | They land in shell history and docker inspect | Use an env file with mode 600 or a secrets manager |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does docker run do? | Pull if missing, create, start, attach unless -d; always a new container |
| Difference between -p 8080:80 and -P? | Explicit mapping versus all EXPOSEd ports to random host ports |
| How do you persist data? | Named volumes or bind mounts, and the anonymous volume trap |
| How do you stop one container hurting others? | --memory, --cpus, --pids-limit, and OOM kills staying inside the container |
| How do containers talk to each other? | A user defined network with DNS by container name |

#### A weak answer and a strong one

> docker run is used to run a container. You use -d for background and -p for ports.

> docker run pulls the image if needed, creates a new container and starts it. For a service I always set a name, a pinned image tag, a named volume for data, a user defined network instead of published database ports, memory and CPU limits, a restart policy, a health check and log rotation. I once lost a Postgres container's data to an anonymous volume, so the volume flag is the one I never skip.

---

## 11. Try This Today

Use Docker Desktop, a Linux VM or the free Play with Docker lab. It takes about 20 minutes.

- **See a new container each time:** run `docker run alpine:3.20 echo hi` three times, then count them with `docker ps -a`. Repeat with `--rm`.
- **Reproduce the volume trap:** start `postgres:16` without `-v`, create a table, remove the container, run it again and check. Then repeat with `-v pgdata:/var/lib/postgresql/data`.
- **Watch a memory limit work:** run `docker run --rm --memory 64m python:3.12-slim python -c "x = bytearray(200 * 1024 * 1024)"` and check the exit code with `echo $?`; it should be 137.
- **Find your ports:** run nginx with `-P` and read the mapping with `docker port`.

---

## 12. Key Takeaways

- docker run is pull if needed, create and start, and it always makes a new container.
- Options go before the image; anything after the image replaces the default command.
- Use named volumes for data, user defined networks for container to container traffic and 127.0.0.1 for local only ports.
- Set --memory and --cpus so one bad container cannot take the host down.
- Restart policies, health checks and log limits turn a 7 PM crash into a short blip.
- Next up is **docker exec**, which shows how to run commands inside a container that is already running, the main tool for debugging live containers.
