# docker rm

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-rm

Parth looked after the build servers at a payments startup in Pune. Forty developers pushed code every day, and every push ran integration tests on a Jenkins agent. Each test run started a fresh Postgres and Redis container, ran for six minutes and exited. Nobody ever removed them. One Monday at 9:15 AM every build started failing with `no space left on device`. The 250 GB disk on the agent was full, and 168 GB of it was 2,140 exited test containers with their logs and writable layers.

Under pressure, Parth typed the first fix that came up in a search: `docker rm -f $(docker ps -aq)`. Disk space came back in seconds. Then the reporting team called. A shared Postgres container running on the same agent had also been killed and deleted, in the middle of a nightly report. For a long twenty minutes Parth thought a month of report data was gone. It was not, and the reason why is exactly what this lesson is about.

![Map of this topic. At the top is docker rm. Below it are six parts: what rm deletes and what it keeps, bulk cleanup with prune, filters and xargs, the force and volume flags -f and -v, Parth's full CI disk with 168 GB of dead containers, safe habits such as stopping first, --rm and labels, and interview questions, what they really ask.](../images/docker-docker-rm/1796022442222-602294254.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker rm Actually Does

> 💡 **In one line**
> 
> `docker rm` permanently deletes one or more stopped containers, removing their writable layer, logs and configuration while leaving the image and named volumes untouched.

A container is not just a running process. Even after it exits, Docker keeps its writable layer, its log file, its settings and its name. That is why you can run `docker start` on an exited container and it comes back with the same files. `docker rm` is the step that throws all of that away. There is no undo, no trash folder and no restart afterwards.

The full form is `docker container rm`, and `docker container remove` is also accepted. All three do the same thing. You can pass a name, a full ID or a short ID prefix, and you can pass several at once.

```bash
docker rm web
docker rm 3f2a9c api worker
```

*Remove one container by name, then three more by short ID and names. Docker prints each one it removed.*

```plaintext
web
3f2a9c
api
worker
```

---

## 2. What Gets Deleted and What Stays

This is the part Parth did not know at 9:15 AM, and it is the part that saved the report data.

![What docker rm web does. At the top, in black, is docker rm web, which needs the container to be stopped. On the left, highlighted in yellow, is what is deleted for good: the writable layer, the logs and the container config, and below it the network endpoint whose IP address is released. On the right is what is kept by default: the image and named volumes, and below it anonymous volumes, which are kept unless you pass -v.](../images/docker-docker-rm/1796022442974-999454497.png)

*rm deletes the container, not the image it came from and not its volumes.*

| Thing | Removed by docker rm? | Notes |
|---|---|---|
| Writable layer (files changed inside the container) | Yes | Anything written outside a volume is lost |
| Container logs (docker logs output) | Yes | Ship logs elsewhere if you need them later |
| Container name and settings | Yes | The name becomes free to reuse |
| Network endpoint and IP | Yes | The IP goes back to the network pool |
| Image | No | Use docker rmi or docker image prune |
| Named volumes (-v pgdata:/data) | No, never | Only docker volume rm removes them |
| Anonymous volumes | Only with -v | Otherwise they stay as dangling volumes |
| Bind mounts (-v /srv/app:/app) | No | These are just host folders |

The shared Postgres container had been started from `postgres:16`, whose image declares `VOLUME /var/lib/postgresql/data`. Nobody had passed a named volume, so Docker created an anonymous one. Parth's command used `-f` but not `-v`, so the container died and the volume survived.

---

## 3. Why rm Refuses a Running Container

By default `docker rm` only works on containers that are stopped, exited or only created. This is a safety check, not a bug. On a server with Docker 27 the error looks like this:

```bash
docker rm payments-db
```

```plaintext
Error response from daemon: cannot remove container "/payments-db": container is running: stop the container before removing or force remove
```

The clean way is to stop first and remove second. `docker stop` sends SIGTERM, waits 10 seconds by default, then sends SIGKILL. That gives Postgres, nginx or your Java app time to finish requests and flush data.

```bash
docker stop -t 30 payments-db
docker rm payments-db
```

*Give the database 30 seconds to shut down cleanly, then remove it.*

![Decision flow for removing a container. At the top, in black, is the container to remove, found with docker ps -a. A yellow decision asks whether it is still running. If yes, run docker stop name, which sends SIGTERM and then SIGKILL, and then move on. If no, go straight to the next yellow decision: do you need its volume data? If yes, run docker rm name and the volume stays behind. If no, run docker rm -v name and the anonymous volume is removed too.](../images/docker-docker-rm/1796022443791-956111021.png)

*Two questions before every removal: is it running, and do you need its data?*

---

## 4. The Flags That Matter: -f, -v and -l

| Flag | Long form | What it does | When to use it |
|---|---|---|---|
| -f | --force | Kills a running container with SIGKILL, then removes it | Stuck test containers, never databases |
| -v | --volumes | Also removes anonymous volumes attached to the container | Throwaway containers whose data you do not need |
| -l | --link | Removes a legacy --link between containers, not the container | Old setups only; links are deprecated |

`-f` is the dangerous one. It skips the graceful SIGTERM stage completely. A database killed this way may need crash recovery on its next start, and any request in flight fails. `-v` is the permanent one. Once the anonymous volume goes, the data in it goes too.

```bash
docker rm -f flaky-test-17
docker rm -v old-redis
```

*Force remove a hung test container. Remove an old Redis container together with its anonymous /data volume.*

> **Note**
> 
> Named volumes are never touched by docker rm, even with -v. This is deliberate. If you name a volume, Docker assumes you care about it.

---

## 5. Cleaning Up Many Containers at Once

You rarely remove containers one by one on a busy machine. First see what is there. The outputs below are from an Ubuntu 24.04 Jenkins agent running Docker 27; your numbers will differ.

```bash
docker system df
```

*Shows how much space images, containers, volumes and build cache use, and how much can be reclaimed.*

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          38        4         21.4GB    17.9GB (83%)
Containers      2143      3         168.2GB   168.1GB (99%)
Local Volumes   61        3         9.7GB     9.1GB (93%)
Build Cache     212       0         6.3GB     6.3GB
```

#### Option 1: prune all stopped containers

```bash
docker container prune --filter "until=24h"
```

*Removes stopped containers created more than 24 hours ago. It asks for confirmation unless you add --force.*

```plaintext
WARNING! This will remove all stopped containers.
Are you sure you want to continue? [y/N] y
Deleted Containers:
9b1e47c2d0a35f8e6c1b2a7d4e9f0c3b5a6d8e1f2c4b7a9d0e3f5c8b1a2d4e6f
4c7a2e9d1b0f3c6a8e5d2b9f1c4a7e0d3b6f9c2a5e8d1b4f7c0a3e6d9b2f5c8a

Total reclaimed space: 168.1GB
```

*Output shortened to the first two IDs; the real list had 2,140 lines.*

#### Option 2: pick containers with a filter

```bash
docker ps -aq --filter status=exited --filter label=job=integration-test | xargs -r docker rm
```

*`docker ps -aq` prints only IDs. `xargs -r` (GNU xargs on Linux) skips docker rm when the list is empty.*

Without `xargs -r`, the popular `docker rm $(docker ps -aq -f status=exited)` fails on a clean machine because nothing is passed in:

```plaintext
"docker rm" requires at least 1 argument.
See 'docker rm --help'.
```

The command Parth ran, `docker rm -f $(docker ps -aq)`, has no filter at all. `-a` lists running containers too, and `-f` kills them. That single line is why the reporting database went down.

---

## 6. Parth's Incident, Done Properly

Here is how the recovery went once Parth calmed down, and how the cleanup works now.

1. **Find the survivor:** `docker volume ls --filter dangling=true` lists volumes no container uses any more.
2. **Confirm it is the right one:** `docker volume inspect` shows its creation time, which matched the day the reporting database was set up.
3. **Bring the database back:** start a new `postgres:16` container that mounts the old volume at `/var/lib/postgresql/data`.
4. **Give it a real name:** copy the data into a named volume `reports-pgdata` so it is never anonymous again.
5. **Stop the pile up:** add `--rm` to every test container so it deletes itself on exit.
6. **Clean on a schedule:** a nightly script prunes stopped containers older than 24 hours, skipping anything labelled keep.

```bash
docker volume ls --filter dangling=true
docker run -d --name reports-db -e POSTGRES_PASSWORD=change-me -v 7d3e9a41c2b8f05e6a1d4c7b9e2f3a8c5d0b6e1f4a7c9d2b8e5f0a3c6d9b1e4f:/var/lib/postgresql/data postgres:16
```

*List dangling volumes, then mount the surviving one into a fresh container.*

```plaintext
DRIVER    VOLUME NAME
local     7d3e9a41c2b8f05e6a1d4c7b9e2f3a8c5d0b6e1f4a7c9d2b8e5f0a3c6d9b1e4f
5a8c1e3f7b9d2c4a6e0f8b1d3c5a7e9f2b4d6c8a0e1f3b5d7c9a2e4f6b8d0c1a
```

Postgres started, replayed its write ahead log and every report table was there. The only loss was the report that was running at the moment of the kill, and that was simply run again.

#### The nightly cleanup script

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Before cleanup:"
docker system df

docker container prune --force --filter "until=24h" --filter "label!=keep"

echo "After cleanup:"
docker system df
```

*Saved as /usr/local/bin/docker-cleanup.sh and run by cron at 2 AM. Containers labelled keep are never pruned.*

```plaintext
0 2 * * * /usr/local/bin/docker-cleanup.sh >> /var/log/docker-cleanup.log 2>&1
```

*The crontab line for root on the Jenkins agent.*

```bash
docker run --rm --label job=integration-test -e POSTGRES_PASSWORD=test postgres:16
```

*With --rm, Docker removes the container and its anonymous volumes as soon as it exits.*

> 💡 **The real lesson**
> 
> docker rm was never the problem. The problem was removing containers without knowing which ones were running and where their data lived. Stop before you remove, filter before you bulk remove, and keep data in named volumes.

---

## 7. Common Myths

**✅ Pros**

- Reality: rm deletes the container only; the image stays and can start new containers.
- Reality: named volumes survive every docker rm, with or without -v.
- Reality: exited containers keep their writable layer and logs on disk until removed.
- Reality: -f sends SIGKILL with no grace period, so use it only for throwaway containers.

**❌ Cons**

- Myth: docker rm also deletes the image, so you must pull again.
- Myth: removing a container always wipes its database data.
- Myth: stopped containers take no disk space, so leaving them is harmless.
- Myth: docker rm -f is just a faster docker stop plus rm.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running docker rm -f $(docker ps -aq) | Kills and deletes running services too | Filter with --filter status=exited or a label |
| Using -v on a database container | The anonymous data volume is deleted forever | Mount a named volume and leave -v off |
| Forgetting --rm on test and one off containers | Thousands of dead containers fill the disk | Add --rm to docker run in scripts and CI |
| Force removing instead of stopping | No graceful shutdown, possible crash recovery | docker stop first, then docker rm |
| Expecting rm to free image space | Disk stays full of old images | Also run docker image prune when needed |

---

## 9. Interview Questions on This Topic

docker rm comes up in almost every Docker round, usually with a follow up about data.

| Question | What a strong answer includes |
|---|---|
| What does docker rm remove? | Writable layer, logs, config and network endpoint; not the image or named volumes |
| Why can you not rm a running container? | Safety check; stop it first or use -f, which sends SIGKILL |
| What does -v do? | Removes anonymous volumes of that container; named volumes are never removed |
| How do you clean many containers? | docker container prune with until and label filters, or ps -aq with a filter piped to xargs -r |
| How do you stop the pile up in CI? | --rm on every run, labels, and scheduled prune |

#### A weak answer and a strong one

> docker rm deletes a container. If it is running you add -f.

> docker rm deletes a stopped container's writable layer, logs and settings, but keeps the image and named volumes. For a running one I stop it first so it gets SIGTERM; -f goes straight to SIGKILL. I only use -v on throwaway containers because it deletes anonymous volumes. On our CI agents we use --rm on every test container and a nightly prune with an until=24h filter, which cleared 168 GB on one agent.

The strong answer explains what survives, why force is risky and how the candidate prevented the problem, which is what an interviewer is really testing.

---

## 10. Try This Today

Use Docker on your laptop or a free tier Ubuntu instance on AWS. It takes about 15 minutes.

- **Make a mess:** run `for i in 1 2 3 4 5; do docker run --label lab=rm alpine echo hi; done` and check `docker ps -a`.
- **See the refusal:** start `docker run -d --name lab-web nginx:1.27` and try `docker rm lab-web`. Read the error.
- **Watch a volume survive:** run `docker run -d --name lab-db -e POSTGRES_PASSWORD=x postgres:16`, then `docker rm -f lab-db`, then `docker volume ls --filter dangling=true`.
- **Clean up properly:** run `docker container prune --filter label=lab=rm` and `docker volume prune`, then compare `docker system df` before and after.

---

## 11. Key Takeaways

- docker rm permanently deletes a container's writable layer, logs, settings and network endpoint.
- The image and named volumes always survive; anonymous volumes survive unless you pass -v.
- Stop running containers first; -f skips graceful shutdown and sends SIGKILL.
- Use prune or filtered lists for bulk cleanup, never an unfiltered docker ps -aq.
- --rm on short lived containers and a scheduled prune keep CI disks healthy.
- Next up is **Detached vs Interactive Mode**, which explains what -d, -i and -t really do and when to use each one.
