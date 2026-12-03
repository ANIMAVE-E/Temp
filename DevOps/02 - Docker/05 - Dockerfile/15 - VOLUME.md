# VOLUME

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-volume

Sia was the only DevOps engineer at a healthtech startup in Chennai. The analytics team ran a PostgreSQL 16 database in a Docker container on a single VM, holding three weeks of processed lab reports, about 18 GB. One Monday a developer wanted to restart it with more shared memory, so they ran `docker rm -f analytics-db` and started a fresh container with the same name and image. Postgres came up empty. Every table was gone, and 40 people had a dashboard showing zero.

Sia was called in at 11 AM with the VM disk also at 92%. The interesting part: nobody had deleted any data. The old database was still sitting on that disk, along with 61 GB of other forgotten data, all inside volumes created by one Dockerfile instruction most people never read. This topic explains what `VOLUME` does, why the data seemed to vanish, and how Sia got all 18 GB back before lunch.

![Map of this topic. A black header node labelled VOLUME points to six parts. What it declares, a path outside the container layer. Syntax and examples, from postgres, redis and mysql. What docker run does, anonymous or named volumes. Orphaned volumes, where lost data hides. Sia's missing database, 18 GB found again. Interview questions, what they really ask.](../images/docker-volume/1796022762450-831248035.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VOLUME Actually Does

> 💡 **In one line**
> 
> VOLUME is a Dockerfile instruction that marks a path inside the image as a mount point, so that every container started from the image stores that path in a Docker volume outside its own writable layer, creating an anonymous volume automatically if you do not supply one.

A container normally writes into its own thin writable layer. When the container is removed, that layer is removed with it. A path declared with `VOLUME` is different: Docker always mounts a volume there, so writes skip the container layer and land in a directory managed by Docker, usually under `/var/lib/docker/volumes/` on Linux.

The important detail is what happens when you *do not* pass `-v` for that path. Docker still creates a volume, gives it a random 64 character name, and attaches it. That volume outlives the container. A new container does not get it back automatically, so the data looks lost even though it is still on disk.

> VOLUME does not decide where data is kept. It guarantees that data at that path is never kept inside the container.

---

## 2. Syntax and Where You Already Meet It

There are two forms, and both can list several paths.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
RUN groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid app --no-create-home app
COPY --chown=app:app . .
RUN mkdir -p /app/reports && chown app:app /app/reports
VOLUME ["/app/reports"]
USER 10001:10001
CMD ["python", "worker.py"]
```

*The report worker Sia later rewrote. The folder is created and owned by the app user before VOLUME, so a new empty volume starts with the same ownership.*

- **JSON form:** `VOLUME ["/data", "/logs"]`. Preferred, because paths with spaces work.
- **Plain form:** `VOLUME /data /logs`. Same result for simple paths.
- **No host path:** you cannot write a host directory in a Dockerfile. Where the data really goes is decided at `docker run`, which keeps images portable.

Many official database images already declare volumes. You can read them straight from the image config. The output is from Docker Engine 27 on Ubuntu 24.04.

```bash
docker image inspect postgres:16 --format '{{json .Config.Volumes}}'
docker image inspect redis:7.4 --format '{{json .Config.Volumes}}'
docker image inspect mysql:8.4 --format '{{json .Config.Volumes}}'
```

```plaintext
{"/var/lib/postgresql/data":{}}
{"/data":{}}
{"/var/lib/mysql":{}}
```

That first line explains Sia's incident. The analytics database was started without `-v`, so its data went into an anonymous volume.

---

## 3. What Happens at docker run

![Flow from top to bottom. In black, the image says VOLUME /var/lib/postgresql/data. Then docker run checks whether -v was given for that path. If yes, a named volume such as -v pgdata:/var/lib/postgresql/data is used, shown in yellow. If no, an anonymous volume with a random 64 character name is created, shown in grey. Both paths lead to a check: if the volume is empty, Docker first copies the image's files at that path into it. Finally, in black, the container writes and the data lives in the volume.](../images/docker-volume/1796022763187-189691167.png)

*Every container gets a volume at that path. The only question is whether you named it.*

Docker copies the image's existing files at that path into the volume only when the volume is new and empty. A bind mount (`-v /host/dir:/path`) never gets this copy; the host directory simply hides whatever the image had there.

```bash
docker run -d --name analytics-db -e POSTGRES_PASSWORD=change-me postgres:16
docker inspect analytics-db --format '{{json .Mounts}}'
```

*Started the way the developer did it, with no -v.*

```plaintext
[{"Type":"volume","Name":"d33a4fb592aaaaaee78f4697b61a313a4229327608aa5d8748d9688b3b3f2223","Source":"/var/lib/docker/volumes/d33a4fb592aaaaaee78f4697b61a313a4229327608aa5d8748d9688b3b3f2223/_data","Destination":"/var/lib/postgresql/data","Driver":"local","Mode":"","RW":true,"Propagation":""}]
```

---

## 4. Anonymous, Named and Bind Mounts

| Type | How you get it | Name | Survives docker rm? | Good for |
|---|---|---|---|---|
| Anonymous volume | VOLUME with no -v, or -v /path | Random 64 hex characters | Yes, but orphaned | Scratch data you do not care about |
| Named volume | -v pgdata:/var/lib/postgresql/data | One you choose | Yes, and easy to reattach | Databases and app state |
| Bind mount | -v /srv/reports:/app/reports | A host path | Yes, it is a host folder | Config files, local development |

In Docker Compose you get named volumes by declaring them at the top level. Compose prefixes them with the project name, so this one becomes `analytics_pgdata` for a project called analytics.

```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    volumes:
      - pgdata:/var/lib/postgresql/data
    secrets:
      - db_password
volumes:
  pgdata:
secrets:
  db_password:
    file: ./db_password.txt
```

*`docker compose down` keeps pgdata. `docker compose down -v` deletes it, so treat that flag with care.*

Kubernetes does not rely on the image's VOLUME line to keep data. You declare volumes and PersistentVolumeClaims in the pod spec, and that is what decides where data lives.

---

## 5. Orphaned Volumes: Where Lost Data Hides

How a container is removed decides what happens to its anonymous volumes.

| Command | Anonymous volumes | Named volumes |
|---|---|---|
| docker rm -f app | Kept, now orphaned | Kept |
| docker rm -f -v app | Deleted | Kept |
| docker run --rm ... | Deleted when the container exits | Kept |
| docker volume prune | Unused ones deleted | Kept, unless you add --all |

On Sia's VM, CI jobs had been running `redis` and `postgres` test containers for months without `--rm`. Each run left an anonymous volume behind. This is the disk view Sia saw.

```bash
docker system df
docker volume ls -f dangling=true | head -4
```

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          23        6         7.41GB    4.92GB (66%)
Containers      6         6         212MB     0B (0%)
Local Volumes   48        2         79.6GB    79.2GB (99%)
Build Cache     114       0         3.06GB    3.06GB

DRIVER    VOLUME NAME
local     1f96415ef925864a03612a6d4b7e1cbd5542fd41dcca796612adec1cf713433f
local     42c8e655257af573b6f01796618994c46d977a2392ff89fdfdb05e7e3b2c0c36
local     d33a4fb592aaaaaee78f4697b61a313a4229327608aa5d8748d9688b3b3f2223
```

> **Note**
> 
> Never run `docker volume prune` while you are hunting for lost data. Since Docker Engine 23 it removes only unused anonymous volumes by default, and those are exactly the ones holding your orphaned database.

---

## 6. Build Time Gotchas

- **Changes after VOLUME:** with the legacy builder, any RUN that changed files under a declared path after the VOLUME line was silently thrown away. BuildKit, the default builder since Docker Engine 23, keeps those changes. Prepare the folder before VOLUME and the Dockerfile behaves the same with either builder.
- **No way to undo it:** a child image cannot remove a VOLUME declared by its base image. If you build on `postgres:16`, that path is always a volume.
- **Ownership is copied:** a new empty volume takes the ownership and permissions of the image folder, which is why the worker Dockerfile chowns `/app/reports` before VOLUME.
- **Every run makes one:** declaring VOLUME on a cache or temp folder fills disks with anonymous volumes. Declare it only for data that truly must survive.

Many teams skip VOLUME in their own app images and decide storage at run time with named volumes or Kubernetes PVCs. That is a fine choice. VOLUME earns its place in images like databases, where forgetting a volume would hurt performance and safety.

---

## 7. Sia's Missing Database, Recovered Properly

![Recovery flow from top to bottom. List dangling volumes with docker volume ls -f dangling=true. Check sizes with docker system df -v. Find the 18 GB one by looking inside with an alpine container, highlighted in yellow. Copy it into a named volume with cp -a into pgdata, highlighted in yellow. Then, in black, start postgres on pgdata, and the log says Skipping initialization.](../images/docker-volume/1796022763920-94003794.png)

*Nothing was deleted. The data only needed to be found and attached by name.*

1. **Stop the empty container:** `docker stop analytics-db`, so nothing new writes over anything.
2. **List candidates:** `docker system df -v` showed one dangling volume of 18.2 GB; the rest were small CI leftovers.
3. **Look before trusting:** `docker run --rm -v d33a4fb5...:/old alpine:3.20 ls /old` showed `PG_VERSION` and `base`.
4. **Copy into a named volume:** create `pgdata` and copy with `cp -a` so ownership is kept.
5. **Start Postgres on the named volume:** the log confirmed it found the existing database.
6. **Clean up after checking:** only once dashboards showed real numbers did Sia remove the old container and prune CI leftovers, freeing 61 GB.

```bash
docker volume create pgdata
docker run --rm \
  -v d33a4fb592aaaaaee78f4697b61a313a4229327608aa5d8748d9688b3b3f2223:/from:ro \
  -v pgdata:/to \
  alpine:3.20 sh -c 'cp -a /from/. /to/'
docker rm analytics-db
docker run -d --name analytics-db --shm-size=1g \
  -e POSTGRES_PASSWORD=change-me \
  -v pgdata:/var/lib/postgresql/data postgres:16
docker logs analytics-db | head -3
```

*The old anonymous volume is mounted read only, so a mistake cannot damage it.*

```plaintext

PostgreSQL Database directory appears to contain a database; Skipping initialization

```

Sia then added a nightly `pg_dump` to object storage and a CI rule that every test container uses `--rm`. A named volume is safer than an anonymous one, but it is still not a backup.

> 💡 **What changed**
> 
> Sia stopped trusting a container to remember its data. The rule became: every stateful path gets a named volume chosen at run time, and every throwaway container is started with --rm.

---

## 8. Common Myths

**✅ Pros**

- Reality: removing a container keeps its anonymous volumes unless you use -v or --rm.
- Reality: VOLUME only marks a path; the data location is chosen at docker run.
- Reality: a named volume survives container removal, but you still need real backups.
- Reality: BuildKit keeps changes made after VOLUME, but preparing the folder first is still the safe habit.

**❌ Cons**

- Myth: docker rm deletes the container's data for good.
- Myth: VOLUME in a Dockerfile can point to a folder on the host.
- Myth: once data is in a volume, it is backed up.
- Myth: files written after VOLUME in a Dockerfile are always lost.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running databases without -v | Data lands in an anonymous volume and looks lost | Always pass a named volume for the data path |
| Test containers without --rm | Thousands of anonymous volumes fill the disk | Use --rm for anything short lived |
| Pruning during an incident | The only copy of lost data is deleted | Inspect dangling volumes before pruning |
| VOLUME on cache or temp folders | Every run leaves a volume behind | Declare VOLUME only for real state |
| docker compose down -v by habit | Named database volumes are wiped | Use plain down unless you mean to reset |

---

## 10. Interview Questions on This Topic

VOLUME questions test whether you understand container lifecycle, not just syntax.

| Question | What a strong answer includes |
|---|---|
| What does VOLUME do? | Marks a mount point; an anonymous volume is created if none is given |
| Why can't VOLUME name a host path? | Portability; host location is chosen at run time |
| Data vanished after recreating a container. Why? | Old anonymous volume orphaned; find it and reattach by name |
| Anonymous vs named vs bind? | Who names it, how it is reattached, image data copy rules |
| How do you stop volume sprawl? | --rm for short lived containers, rm -v, careful prune |

#### A weak answer and a strong one

> VOLUME is used to store data permanently so that it is not lost when the container stops.

> VOLUME marks a path, like /var/lib/postgresql/data in the postgres image, as a mount point. If I do not pass -v, Docker creates an anonymous volume, which survives docker rm but is not reattached to a new container, so the data looks lost. I always run stateful containers with a named volume and short lived ones with --rm. I once recovered an 18 GB Postgres database from an orphaned anonymous volume by copying it into a named one.

The weak answer confuses stopping with removing and never mentions anonymous volumes. The strong one explains the lifecycle and proves it with a real recovery.

---

## 11. Try This Today

About 20 minutes on Docker Desktop, Docker in WSL or a free tier Ubuntu instance.

- **Read the declaration:** run `docker image inspect redis:7.4 --format '{{json .Config.Volumes}}'`.
- **Create an orphan:** start `docker run -d --name r1 redis:7.4`, write a key with `docker exec r1 redis-cli set city Chennai`, run `docker exec r1 redis-cli save`, then `docker rm -f r1`.
- **Find it:** run `docker volume ls -f dangling=true` and note the long name.
- **Bring it back:** start `docker run -d --name r2 -v NAME:/data redis:7.4` and run `docker exec r2 redis-cli get city`.
- **Do it the right way:** repeat with `-v redisdata:/data` and see how easy reattaching becomes.
- **Clean up:** `docker rm -f r2`, then remove the volumes you created by name.

---

## 12. Key Takeaways

- VOLUME marks a path so its data always lives in a Docker volume, never in the container layer.
- Without -v, Docker creates an anonymous volume that survives docker rm but is not reattached to new containers.
- A new empty volume gets a copy of the image's files at that path, including ownership.
- Use named volumes for state, --rm for throwaway containers, and inspect dangling volumes before any prune.
- A volume is not a backup; dump databases to separate storage on a schedule.
- Next up is **HEALTHCHECK**, which teaches Docker to tell a running container from a healthy one.
