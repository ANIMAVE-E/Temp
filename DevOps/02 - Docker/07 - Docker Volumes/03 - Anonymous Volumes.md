# Anonymous Volumes

*Docker › Docker Volumes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-anonymous-volumes

Aadhya was a full stack developer at a fintech startup in Chennai who had quietly become the team's Docker person. The loan dashboard ran locally with Docker Compose: a Node.js app with the source code bind mounted for live reload, plus Postgres and Redis. On a Monday morning a teammate added the `zod` validation library, rebuilt the image and ran `docker compose up`. The app crashed with *Cannot find module 'zod'*. The package was in `package.json`, it was in the image, and it was still missing in the container.

Six developers lost most of the morning deleting images, reinstalling Docker Desktop and blaming npm. While digging, Aadhya also noticed the laptop's Docker disk was at 58 GB, and `docker system df` listed 312 local volumes using 38 GB. Nobody on the team had ever created a volume on purpose. Both problems had the same cause: **anonymous volumes**, the volumes Docker creates for you without a name.

![Map of this topic. A black header node labelled Anonymous Volumes points to six parts. What they are, volumes with no name. How they appear, through -v, --mount and VOLUME. Finding them, with volume ls and inspect. When they vanish, with rm -v, --rm and down -v. The node_modules trick and its stale trap. And Aadhya's laptop, with 38 GB of volumes.](../images/docker-anonymous-volumes/1796028528150-247006263.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Anonymous Volume Is

> 💡 **In one line**
> 
> An anonymous volume is a Docker managed volume that you never named, so Docker gives it a random 64 character ID; it stores data outside the container's writable layer, but because nothing refers to it by name, it is easy to lose track of and hard to reuse.

In the previous topic you met named volumes like `shop-pgdata`, which you create once and attach to any container by name. An anonymous volume works the same way underneath. It uses the `local` driver, lives under `/var/lib/docker/volumes` on a Linux host, and survives a container restart. The only difference is the name, and that one difference changes how it behaves over time.

|  | Named volume | Anonymous volume | Bind mount |
|---|---|---|---|
| Name | Chosen by you, like shop-pgdata | Random 64 character ID | No volume, a host path |
| Created by | docker volume create or -v name:/path | -v /path, --mount without source, VOLUME | -v /host/path:/path |
| Reused by a new container | Yes, by name | Not automatically | Yes, same host path |
| Removed with the container | Never automatically | Only with rm -v, --rm or down -v | Never, host files stay |
| Typical use | Database data | Scratch data, protecting a folder | Source code in development |

---

## 2. Three Ways They Get Created

Most anonymous volumes are created by accident. There are three common ways.

![How an anonymous volume is created, from top to bottom. A first row shows three triggers: -v /data with only a container path, --mount with type=volume and no source, and a VOLUME /data line in the Dockerfile. All three lead to Docker creating a volume with a random 64 character name. Next, if the volume is empty, Docker copies the image's files at that path into it. Finally, shown in black, the container writes to /data, and the data is kept under /var/lib/docker.](../images/docker-anonymous-volumes/1796028529038-256000578.png)

*Any of the three creates a fresh volume, and an empty one is first filled from the image.*

```bash
docker run -d --name scratch-a -v /data alpine:3.20 sleep 3600
docker run -d --name scratch-b --mount type=volume,target=/data alpine:3.20 sleep 3600
docker run -d --name cache redis:7.4
```

*Line 1 and 2 ask for a volume with no name. Line 3 gets one silently, because the redis image declares VOLUME /data.*

The third case surprises people the most. Many official images declare a `VOLUME` in their Dockerfile, for example `postgres:16` at `/var/lib/postgresql/data`, `mysql:8.4` at `/var/lib/mysql` and `redis:7.4` at `/data`. If you run them without mounting your own volume there, Docker creates an anonymous one on every `docker run`.

> **Note**
> 
> The copy step in the diagram matters. When an empty volume is mounted over a path that already has files in the image, Docker copies those files into the volume first. It only happens when the volume is empty, and it never happens for bind mounts.

---

## 3. Finding and Inspecting Them

These outputs are from Docker Desktop on Aadhya's MacBook; your IDs will differ.

```bash
docker volume ls
```

```plaintext
DRIVER    VOLUME NAME
local     26bfdd2fa32f6c11ed62f564f56d8a017728a9f5648e2141c2de77b63c2ff77b
local     3ba93bfe2eea54800791fca476bc6987187c5421fa8cf779cb56b08d5892fc07
local     605ee698a8d8b23d70628b906c2385feb9df91139d9dfef300a0910854e8986b
local     loandash_pgdata
```

The long hex names are anonymous. To see which one belongs to a container, look at its mounts.

```bash
docker inspect -f '{{ json .Mounts }}' cache
```

```plaintext
[{"Type":"volume","Name":"605ee698a8d8b23d70628b906c2385feb9df91139d9dfef300a0910854e8986b","Source":"/var/lib/docker/volumes/605ee698a8d8b23d70628b906c2385feb9df91139d9dfef300a0910854e8986b/_data","Destination":"/data","Driver":"local","Mode":"","RW":true,"Propagation":""}]
```

- **docker volume ls -f dangling=true:** lists volumes not used by any container, running or stopped.
- **docker volume ls --filter label=com.docker.volume.anonymous:** lists volumes Docker marked as anonymous; Docker Engine 23 and later adds this label.
- **docker system df -v:** shows each volume's size and LINKS, the number of containers using it.

---

## 4. What Happens When the Container Goes

An anonymous volume does not die with its container unless you ask for it. This is the single most important behaviour to remember.

![What happens to an anonymous volume when its container is removed. The black top node asks which command removed the container. With rm -v, --rm or down -v, the volume is deleted too, shown in yellow. With a plain rm or compose down, the volume stays and becomes dangling. From there, docker volume prune removes unused ones, shown in yellow, or if nobody cleans up, the disk slowly fills, shown in grey.](../images/docker-anonymous-volumes/1796028529833-48074179.png)

*Removal of the container decides whether the volume goes with it.*

| Command | Container | Anonymous volumes | Named volumes |
|---|---|---|---|
| docker rm -f app | Removed | Left behind, dangling | Kept |
| docker rm -f -v app | Removed | Removed | Kept |
| docker run --rm ... | Removed on exit | Removed | Kept |
| docker compose down | Removed | Left behind | Kept |
| docker compose down -v | Removed | Removed | Removed if declared in the file |

Aadhya's 312 volumes came from months of `docker compose down` and test containers removed with `docker rm -f`. Each removal left a small Postgres or Redis volume behind.

---

## 5. The node_modules Pattern and Its Trap

This is the most useful anonymous volume in day to day development, and it caused the Monday morning crash.

```yaml
services:
  web:
    build: .
    command: npm run dev
    ports:
      - "3000:3000"
    volumes:
      - .:/app
      - /app/node_modules
  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: devonly
    volumes:
      - pgdata:/var/lib/postgresql/data
volumes:
  pgdata:
```

*compose.yaml for local development.*

- **.:/app:** a bind mount of the source code, so edits on the laptop show up in the container at once.
- **/app/node_modules:** an anonymous volume mounted over the bind mount. It hides the laptop's own node_modules, which may hold macOS builds of native packages, and keeps the Linux packages from the image instead.
- **pgdata:** a named volume for the database, so its data survives `down` and `up`.

Here is the trap. The first time, the anonymous volume is empty, so Docker copies the image's `node_modules` into it. When the image is rebuilt with `zod`, `docker compose up` recreates the container but keeps the data from the previous container's anonymous volumes. The volume is not empty any more, so nothing is copied, and the old `node_modules` without `zod` hides the new one.

```bash
docker compose up -d --build --renew-anon-volumes web
```

*--renew-anon-volumes, short form -V, creates fresh anonymous volumes instead of reusing the old data.*

---

## 6. Cleaning Up Safely

Since Docker Engine 23, `docker volume prune` removes only unused *anonymous* volumes by default. Named volumes need the `--all` flag, which is how the command protects your database data.

```bash
docker volume prune -f
```

```plaintext
Deleted Volumes:
26bfdd2fa32f6c11ed62f564f56d8a017728a9f5648e2141c2de77b63c2ff77b
3ba93bfe2eea54800791fca476bc6987187c5421fa8cf779cb56b08d5892fc07
c13afbbce8c2f10a72e0cf85d6cf36dfbd4f71007e2c7bba4919863057172fe5

Total reclaimed space: 38.2GB
```

The real output listed all 309 unused volumes; it is shortened here. Volumes still attached to a container, even a stopped one, are never pruned.

> **Note**
> 
> Be careful with docker volume prune --all. It also deletes unused named volumes, and a stopped database container's data volume is not in use if the container was removed. Check docker volume ls first.

---

## 7. Aadhya's Fix

1. **Fixed the crash:** ran `docker compose up -d --build -V web`, and the app started with `zod` loaded.
2. **Wrote it down:** added a line to the README saying to use `-V` after any change to `package.json`.
3. **Freed the disk:** ran `docker volume prune -f`, reclaiming 38.2 GB.
4. **Stopped new leaks:** used `docker run --rm` for throwaway containers and `down -v` when resetting test data.
5. **Named what matters:** gave Postgres a named volume so nobody could prune it by accident.

> 💡 **What changed**
> 
> The team still uses an anonymous volume for node_modules, because it is the right tool. What changed is that everyone now knows it outlives the container, gets filled from the image only when empty, and is cleaned up with -V, --rm and prune. A whole morning of confusion became a one flag fix.

---

## 8. Common Myths

**✅ Pros**

- Reality: an anonymous volume survives docker rm unless you add -v.
- Reality: anonymous volumes store data exactly like named ones; only the name differs.
- Reality: since Engine 23, plain volume prune skips named volumes.
- Reality: VOLUME in an image creates a volume even if you never typed -v.

**❌ Cons**

- Myth: removing a container always removes its volumes.
- Myth: anonymous volumes are temporary memory, not real disk storage.
- Myth: docker volume prune will wipe my database volume.
- Myth: no -v flag on docker run means no volumes at all.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running postgres:16 with no volume flag | Data lands in an anonymous volume that the next container will not reuse | Mount a named volume at /var/lib/postgresql/data |
| Removing test containers with docker rm -f | Dangling volumes pile up for months | Use --rm, or rm -v |
| Rebuilding after a package change without -V | Old node_modules hides the new packages | Run docker compose up --build -V |
| Using docker volume prune --all casually | Unused named volumes with real data are deleted | Plain prune first, and check docker volume ls |
| Using an anonymous volume for important data | Nobody knows which random ID holds it | Name every volume you want to keep |

---

## 10. Interview Questions on This Topic

This comes up as a short question that quickly turns into a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| What is an anonymous volume? | A Docker managed volume with a random ID instead of a name |
| How do they get created? | -v with only a container path, --mount without source, VOLUME in the image |
| Are they deleted with the container? | Only with rm -v, run --rm or compose down -v |
| Why mount /app/node_modules as a volume? | Keeps the image's Linux packages from being hidden by the bind mount |
| How do you clean them up? | docker volume prune, which skips named volumes since Engine 23 |

#### A weak answer and a strong one

> An anonymous volume is a temporary volume that Docker removes when the container stops.

> It is a normal Docker volume with a random 64 character name, created by -v with only a container path, by --mount without a source, or by a VOLUME line in the image. It outlives docker rm unless you pass -v or use --rm. In Compose I use one for node_modules, and after dependency changes I run up with -V so the volume is refilled from the new image.

The strong answer corrects the common myth, lists all three ways they appear and shows a real use with its trap.

---

## 11. Try This Today

About 20 minutes with Docker Desktop or Docker Engine on a free tier VM.

- **Create one by accident:** run `docker run -d --name r1 redis:7.4` and then `docker volume ls`. Find the new random name.
- **Trace it:** run `docker inspect -f '{{ json .Mounts }}' r1` and match the Name to the list.
- **Leave it behind:** run `docker rm -f r1` and check `docker volume ls -f dangling=true`.
- **Compare:** run `docker run -d --rm --name r2 redis:7.4`, stop it, and confirm its volume is gone.
- **Clean up:** run `docker volume prune` and read the list before typing y.

---

## 12. Key Takeaways

- An anonymous volume is a normal Docker volume with a random 64 character name.
- They come from -v with only a container path, --mount without a source, and VOLUME in an image.
- They outlive docker rm and compose down unless you use -v or --rm.
- An empty volume is filled from the image once; after that, old data wins, so use -V after dependency changes.
- docker volume prune removes unused anonymous volumes and skips named ones by default.
- Next up is **Bind Mounts**, which shows how to mount a folder from the host directly into a container and when that beats a volume.
