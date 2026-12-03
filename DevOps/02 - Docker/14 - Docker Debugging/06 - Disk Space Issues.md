# Disk Space Issues

*Docker › Docker Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-disk-space-issues

Aadhya looked after the build servers at an edtech company in Noida. One EC2 machine with a 200 GB disk ran Jenkins agents that built about 120 Docker images a day for nine microservices. It had worked quietly for five months. Then, at 3:40 PM on the day board exam results were due, every pipeline started failing with the same three words: *no space left on device*. Twenty six builds were stuck in the queue, including the release of the results page that two lakh students would open that evening.

A senior engineer suggested the quick way out: attach another 200 GB and move on, for about ₹1,600 more each month. Aadhya asked for fifteen minutes first. A disk that fills up in five months will fill a bigger disk too, just a little later. The real questions were what Docker had been storing, which of it was safe to delete, and how to stop it coming back.

![Map of this topic. At the top is Disk Space Issues. Below it are six parts: where bytes go, images, build cache and logs. Safe pruning, with filters, until and -a. Measure first, with df, du and docker system df. Volumes with care, back up before you delete. Container logs, rotation in daemon.json. And interview questions, what they really ask.](../images/docker-disk-space-issues/1796028545688-990316582.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Docker Disk Space Issue Is

> 💡 **In one line**
> 
> A Docker disk space issue happens when images, build cache, stopped containers, container logs or volumes slowly fill the disk under /var/lib/docker, until builds, pulls and even running apps fail with no space left on device.

Docker almost never deletes anything on its own. A rebuilt tag leaves the old image behind as a dangling image. A stopped container keeps its writable layer. Every build leaves cache layers so the next build is faster. Container logs grow for as long as the container writes to stdout. Each habit is reasonable alone, but together they only move in one direction.

The symptoms vary. Builds fail, `docker pull` fails half way, databases inside containers refuse writes, and sometimes the whole host misbehaves because the same disk holds the operating system.

---

## 2. Where Docker Puts the Bytes

On a Linux host with the default overlay2 storage driver, almost everything lives under one folder. Knowing the layout tells you what each cleanup command touches.

![Diagram of Docker storage on one disk. At the top, in black, is /var/lib/docker, one disk with many fillers. Under it are three folders side by side. containers holds the JSON log file of each container, which grows without limit until max-size is set. overlay2, in yellow, is the layer storage that holds images, build cache and the writable layers of containers. volumes holds named and anonymous volumes, which are real data, so prune them last and with care.](../images/docker-disk-space-issues/1796028546352-563072987.png)

*Images, build cache and writable layers share overlay2. Logs and volumes sit in their own folders.*

| Category | What fills it | Cleanup command | Risk |
|---|---|---|---|
| Images | Old tags and dangling images after rebuilds | docker image prune -a | Low, they can be pulled or rebuilt |
| Build cache | Layers kept to speed up builds | docker builder prune -a | Low, next build is slower |
| Stopped containers | Writable layers of exited containers | docker container prune | Low, unless someone needs their files |
| Container logs | stdout and stderr in *-json.log files | Log rotation, or truncate | Low, but old logs are lost |
| Volumes | Databases and app data | docker volume prune | High, this is real data |

> **Note**
> 
> Hosts that use the containerd image store, the default on Docker Desktop and on many newer Docker Engine installs, keep image content under `/var/lib/containerd` instead. The Docker commands in this lesson work the same either way.

---

## 3. Measure Before You Delete

Aadhya started with three commands. The outputs below are from that Ubuntu 24.04 build server; your sizes will differ.

#### Which disk is full?

```bash
df -h /
```

```plaintext
Filesystem       Size  Used Avail Use% Mounted on
/dev/nvme0n1p1   194G  194G     0 100% /
```

#### Is Docker the one using it?

```bash
sudo du -sh /var/lib/docker/* 2>/dev/null | sort -h | tail -4
```

*`du` adds up real file sizes per folder, and `sort -h` puts the biggest last.*

```plaintext
2.3G	/var/lib/docker/image
9.3G	/var/lib/docker/volumes
11G	/var/lib/docker/containers
174G	/var/lib/docker/overlay2
```

#### Which kind of Docker data?

```bash
docker system df
```

*Docker's own summary. RECLAIMABLE is what is not used by any container right now.*

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          214       6         112.4GB   97.8GB (87%)
Containers      38        4         2.1GB     1.9GB (90%)
Local Volumes   27        3         9.3GB     7.6GB (81%)
Build Cache     1893      0         61.2GB    61.2GB
```

The picture was clear in under a minute. 214 images of which only 6 were in use, 61 GB of build cache, and an 11 GB `containers` folder, which is almost always logs. Add `-v` to `docker system df` to see the size of every image, container and volume.

---

## 4. Container Logs, the Silent Filler

With the default `json-file` log driver, everything a container prints goes into one file under `/var/lib/docker/containers/ID/`, and by default that file has no size limit.

```bash
sudo find /var/lib/docker/containers -name '*-json.log' -size +1G -exec du -h {} +
```

*Find every container log bigger than 1 GB.*

```plaintext
11G	/var/lib/docker/containers/4c1e9a7b2d3f5e6a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a/4c1e9a7b2d3f5e6a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a-json.log
```

```bash
docker ps -a --filter id=4c1e9a7b2d3f --format '{{.Names}} {{.Status}}'
```

```plaintext
mock-payments Up 5 months
```

A mock payment server, started for a demo five months earlier, had been printing debug logs ever since. To free the space at once without stopping the container, empty the file in place. Do not `rm` it: the container still holds the file open, so the space is not freed until the container restarts.

```bash
sudo truncate -s 0 "$(docker inspect -f '{{.LogPath}}' mock-payments)"
```

*`LogPath` gives the exact log file, and `truncate -s 0` empties it while the process keeps writing.*

The lasting fix is a default size limit for every container, set once in `/etc/docker/daemon.json`.

```json
{
  "log-driver": "local",
  "log-opts": {
    "max-size": "20m",
    "max-file": "5"
  }
}
```

*The local driver stores logs compactly and rotates them. Each container now keeps at most five files of 20 MB.*

Restart the daemon with `sudo systemctl restart docker` to apply it. The new settings apply only to containers created afterwards, so recreate long running containers to pick them up. `docker logs` keeps working with the local driver.

---

## 5. Pruning Safely

Every prune command deletes permanently, so know exactly what each one removes before you run it.

| Command | What it removes | What it keeps |
|---|---|---|
| docker container prune | All stopped containers | Running containers |
| docker image prune | Dangling images only | Every tagged image |
| docker image prune -a | Every image not used by a container | Images of existing containers |
| docker builder prune | Dangling build cache | Other unused cache, unless you add -a |
| docker volume prune | Unused anonymous volumes | Named volumes, unless you add -a |
| docker system prune | Stopped containers, unused networks, dangling images, unused build cache | Volumes, unless you add --volumes |

The `until` filter is what makes pruning safe on a busy server. It removes only things older than the time you give, so images that a running pipeline just built are left alone.

```bash
docker container prune -f --filter until=24h | tail -1
docker image prune -a -f --filter until=72h | tail -1
docker builder prune -a -f --filter until=72h | tail -1
```

*`-f` skips the confirmation prompt, `-a` widens images and cache from dangling to all unused, and `tail -1` keeps only the total line.*

```plaintext
Total reclaimed space: 1.9GB
Total reclaimed space: 89.6GB
Total:	58.9GB
```

---

## 6. Volumes Deserve Extra Care

Volumes are the one category where a careless prune destroys real data. Since Docker Engine 23, `docker volume prune` removes only anonymous volumes; named volumes need `-a`. Check before you add it.

```bash
docker volume ls -f dangling=true
docker volume inspect -f '{{.Name}} {{.CreatedAt}} {{index .Labels "com.docker.compose.project"}}' ci-postgres-data
```

*`dangling=true` lists volumes no container uses. Inspect any named one before deciding.*

```plaintext
DRIVER    VOLUME NAME
local     ci-postgres-data
local     5b8e2c41f0a9d7e3b6c1a4f8e2d9b7c5a3e1f6d4b2c8a0e9f7d5b3c1a8e6f4d2
ci-postgres-data 2026-07-02T06:15:31Z ci
```

Unused does not mean unwanted. A database volume for a stopped staging stack looks exactly like rubbish to `docker volume prune -a`. Aadhya left the named volumes alone and removed only the anonymous ones, which were throwaway test databases.

---

## 7. Aadhya's Fix, Done Properly

The whole cleanup followed one order: measure, logs, prune with filters, then prevent.

![Cleanup flow in two rows. First row, left to right: df -h shows which disk is full, then docker system df, in yellow, shows which category, then logs first, find and truncate big log files. Second row: prune with filters such as until=72h, in yellow, then prevent it, with log limits, a cleanup timer and a disk alert, shown in black as the final step.](../images/docker-disk-space-issues/1796028546983-820062128.png)

*Measure, clean the biggest safe category, then make sure it cannot happen again.*

1. Measured with `df -h`, `du` and `docker system df`.
2. Truncated the 11 GB mock payments log and set log limits in daemon.json.
3. Pruned containers older than 24 hours, and images and build cache older than 72 hours.
4. Left named volumes alone and removed only anonymous test volumes.
5. Added a nightly cleanup job and a disk alert at 80 percent.

```bash
#!/bin/bash
set -euo pipefail

docker container prune -f --filter "until=24h"
docker image prune -a -f --filter "until=72h"
docker builder prune -a -f --filter "until=72h"
df -h /var/lib/docker | tail -1
```

*/usr/local/bin/docker-cleanup.sh, run every night at 3 AM by the cron file below.*

```plaintext
0 3 * * * root /usr/local/bin/docker-cleanup.sh >> /var/log/docker-cleanup.log 2>&1
```

*/etc/cron.d/docker-cleanup. Files in cron.d need the user name before the command.*

```yaml
groups:
  - name: docker-hosts
    rules:
      - alert: DockerHostDiskFilling
        expr: (1 - node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"}) * 100 > 80
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Disk on {{ $labels.instance }} is above 80 percent"
```

*A Prometheus alert rule using node_exporter metrics, so the team hears about it weeks before the disk is full.*

```plaintext
Filesystem       Size  Used Avail Use% Mounted on
/dev/nvme0n1p1   194G   33G  161G  17% /
```

*df -h / after the cleanup.*

The queued builds went green by 4:05 PM and the results page shipped on time. No extra disk was bought.

> 💡 **What changed**
> 
> Aadhya did not find a bigger disk. Aadhya found out what was on the disk, deleted the safe categories in a safe order, and put limits and a nightly job in place. The same server has stayed under 40 percent since.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker keeps old images, cache, stopped containers and logs until you remove them.
- Reality: deleting a log file a container still has open frees nothing until it restarts.
- Reality: since Docker 23, volume prune skips named volumes unless you add -a.
- Reality: a bigger disk only delays the outage; limits and scheduled cleanup prevent it.

**❌ Cons**

- Myth: Docker cleans up after itself automatically.
- Myth: rm on the big log file is the quickest fix.
- Myth: docker volume prune wipes every database volume on the host.
- Myth: the real fix for a full disk is always a bigger disk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running system prune -a --volumes in panic | Named volumes with real data can be lost | Prune category by category, volumes last |
| Deleting files inside /var/lib/docker by hand | Docker's metadata breaks and images corrupt | Use docker prune commands only |
| Leaving the json-file driver unlimited | One chatty container fills the disk | Set max-size and max-file in daemon.json |
| Pruning without filters on CI | Images a running build needs disappear | Use --filter until=72h |
| Ignoring inodes | No space left even though df -h shows free space | Check df -i as well |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A Docker host is at 100% disk. What do you do? | df, du on /var/lib/docker, docker system df, logs, filtered prunes |
| What is the difference between image prune and image prune -a? | Dangling only versus every image not used by a container |
| How do you stop container logs filling the disk? | max-size and max-file, local driver, recreate containers |
| Why did deleting a log not free space? | The file is still open; truncate or restart instead |
| How do you keep CI build hosts clean? | Nightly prune with until filters, build cache limits, disk alerts |

#### A weak answer and a strong one

> I would run docker system prune -a and if that does not help I would increase the disk size.

> First I confirm it is Docker with df and du on /var/lib/docker, then docker system df tells me which category is big. Logs come first: I truncate huge json logs and set max-size in daemon.json. Then I prune containers, images and build cache with an until filter so running builds are safe, and I touch volumes last. On our CI host this freed 160 GB, and a nightly job plus an 80 percent alert kept it from coming back.

---

## 11. Try This Today

Inspect and clean your own machine in about 15 minutes. Docker Desktop or any Linux host with Docker works.

- **Measure:** run `docker system df` and `docker system df -v` and note the reclaimable sizes.
- **Make a mess:** build any small image three times after changing one line, then run `docker images -f dangling=true`.
- **Watch a log grow:** run `docker run -d --name noisy alpine:3.20 sh -c 'while true; do date; done'` for a minute, then check its size with `docker inspect -f '{{.LogPath}}' noisy` and `du -h` on that path.
- **Clean up:** remove the noisy container, then run `docker image prune` and `docker builder prune --filter until=1h` and compare `docker system df` before and after.

---

## 12. Key Takeaways

- Docker keeps images, build cache, stopped containers, logs and volumes until something removes them.
- Measure with df, du and docker system df before deleting anything.
- Set max-size and max-file for container logs; truncate a huge log instead of deleting it.
- Prune with until filters on busy hosts, and treat volumes last and with care.
- A nightly cleanup job and an 80 percent disk alert stop the problem from coming back.
- This completes the **Docker** course. You can now build, run, network, store and debug containers, which is the base for everything you will do with Kubernetes and CI/CD pipelines.
