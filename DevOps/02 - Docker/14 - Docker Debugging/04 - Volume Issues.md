# Volume Issues

*Docker › Docker Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-volume-issues

Saanvi was the only DevOps engineer at a healthtech startup in Pune that built appointment software for small clinics. The staging stack ran on one EC2 machine with Docker Compose: a Node.js API, a Postgres 16 database and an nginx proxy. On a Monday morning a developer tidied up the repository and renamed the folder from `clinic-api` to `clinic-backend`. They pulled the latest code and ran `docker compose up -d`. Everything came up green.

By 10:30 AM the QA team of 14 testers was in a panic. All 3,200 test appointments were gone, the login for every test clinic failed, and uploading a prescription PDF returned a 500 error. Somebody posted "Did staging get wiped?" in the team channel, and two hours of testing stopped. Saanvi had a feeling that nothing was actually deleted. The data was sitting somewhere on that disk. The job was to find out where, and why the containers could no longer see it.

![Map of this topic. At the top is Volume Issues. Below it are six parts: where data lives, the writable layer, volumes and bind mounts. Permission denied, UIDs, ownership and SELinux. First look commands, docker inspect and docker volume ls. Hidden files, when mounts cover image paths. Data vanished, Compose project names and down -v. And interview questions, what they really ask.](../images/docker-volume-issues/1796028155364-953640721.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Volume Issue Really Is

> 💡 **In one line**
> 
> A volume issue is any problem where a container cannot find, keep, read or write the data it expects, and the cause is almost always which storage is mounted where, and who owns it, rather than damaged data.

When people say "Docker lost my data", Docker rarely lost anything. Usually a new empty volume got attached, the mount points at the wrong path, or the process is not allowed to touch its files. So first prove where the data is on the host, then prove what the container is mounting. The gap between those two answers is your bug.

---

## 2. Where Container Data Can Live

Before debugging, you need a clear picture of the storage options. A write inside a container lands in exactly one of these places.

![Diagram of where a write from a container goes. At the top, an app writes a file to /var/lib/postgresql/data. It can land in one of three places. The writable layer, in grey, when no mount is configured, which is lost on docker rm or a recreate. A named volume, in yellow, where Docker manages the folder under /var/lib/docker/volumes and keeps it until it is deleted. Or a bind mount, a host path you chose such as /srv/clinic/uploads, where the host owner rules apply.](../images/docker-volume-issues/1796028156076-769262024.png)

*The same path inside the container can point to very different places on the host.*

| Storage | Where it lives on the host | Survives docker rm? | Typical use |
|---|---|---|---|
| Writable layer | Inside the container's overlay2 directory | No | Temporary files only |
| Named volume | /var/lib/docker/volumes/NAME/_data | Yes | Databases, app state |
| Anonymous volume | Same place, with a random 64 character name | Yes, but easy to orphan | Created by VOLUME in a Dockerfile |
| Bind mount | Any host path you pass | Yes, it is just a host folder | Config files, uploads, source code in dev |
| tmpfs mount | Host memory only | No | Secrets or scratch data that must never hit disk |

Compose adds one twist that caused Saanvi's outage. A volume called `pgdata` in `compose.yaml` becomes `PROJECT_pgdata` on the host, and the project name defaults to the name of the folder that holds the Compose file.

---

## 3. First Look: What Is Mounted Right Now

Two commands answer most of the question. The outputs below are from Saanvi's staging server running Docker Engine on Ubuntu 24.04; your names will differ.

#### Which volumes exist on this host?

```bash
docker volume ls
```

*Lists every volume Docker knows about, named and anonymous.*

```plaintext
DRIVER    VOLUME NAME
local     clinic-api_pgdata
local     clinic-backend_pgdata
local     3f9c1a7e52d84b0e9a1c6d2f8b7e4a10c5d3e2f1a0b9c8d7e6f5a4b3c2d1e0f9
```

There it was. The old Postgres volume from the `clinic-api` project and a new one created that morning for `clinic-backend`. The long hex name is an orphaned anonymous volume.

#### What is this container actually mounting?

```bash
docker inspect -f '{{range .Mounts}}{{.Type}} {{.Name}} {{.Source}} -> {{.Destination}} rw={{.RW}}{{println}}{{end}}' clinic-backend-db-1
```

*A Go template that prints one line per mount: type, volume name, host path, container path and whether it is writable.*

```plaintext
volume clinic-backend_pgdata /var/lib/docker/volumes/clinic-backend_pgdata/_data -> /var/lib/postgresql/data rw=true
```

The database container is attached to the new, empty volume. Postgres found an empty data directory, ran its first time setup and started a fresh database with no tables. Nothing was deleted. The old data was simply not attached.

> **Note**
> 
> Always look at the Destination path, not only the volume name. A volume mounted at `/var/lib/postgres/data` instead of `/var/lib/postgresql/data` looks fine in Compose but the database writes into the writable layer, and the data disappears on the next recreate.

---

## 4. Data Disappeared After a Redeploy

When data seems to vanish after a deploy, check these causes in order. They cover nearly every case.

| Cause | How to confirm | Fix |
|---|---|---|
| Compose project name changed | Two volumes with the same suffix in docker volume ls | Pin the project with a top level name: in compose.yaml |
| No volume was ever configured | docker inspect shows no mount for the data path | Add a named volume for the data directory |
| Wrong container path | Destination differs from where the app writes | Mount at the exact path the image uses |
| Someone ran docker compose down -v | Volume is missing from docker volume ls | Restore from backup; remove -v from scripts |
| Anonymous volume replaced on recreate | New random volume name each time | Use a named volume instead of relying on VOLUME |

For Saanvi the fix was to stop depending on the folder name. A top level `name:` sets the Compose project name, so the volume name stays the same wherever the repository is checked out.

```yaml
name: clinic-api

services:
  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    volumes:
      - pgdata:/var/lib/postgresql/data
    secrets:
      - db_password

  api:
    image: clinic/api:2.4.1
    user: "1000:1000"
    volumes:
      - /srv/clinic/uploads:/app/uploads
    depends_on:
      - db

volumes:
  pgdata:

secrets:
  db_password:
    file: ./secrets/db_password.txt
```

*compose.yaml with a pinned project name. The volume is clinic-api_pgdata again, no matter what the folder is called.*

Remember the difference between the two shutdown commands. `docker compose down` removes containers and networks but keeps named volumes. `docker compose down -v` also deletes the named volumes declared in the file and any anonymous volumes. One extra flag in a cleanup script is enough to wipe a database.

---

## 5. Permission Denied on a Mount

The second symptom on Saanvi's list was the 500 error on file uploads. The API logs told the story.

```bash
docker compose logs --tail 3 api
```

```plaintext
api-1  | POST /v1/prescriptions 500 41ms
api-1  | Error: EACCES: permission denied, open '/app/uploads/rx-88213.pdf'
api-1  | at async open (node:internal/fs/promises:639:25)
```

Permissions use plain numbers, UIDs and GIDs, which mean the same thing inside the container and on the host. Compare who the process is with who owns the folder.

```bash
docker compose exec api id
docker compose exec api ls -ldn /app/uploads
```

*`-n` prints numeric owners, which is what really matters across the container boundary.*

```plaintext
uid=1000(node) gid=1000(node) groups=1000(node)
drwxr-xr-x 2 0 0 4096 Nov 30 04:41 /app/uploads
```

The API runs as UID 1000, but the host folder is owned by UID 0, root, with mode 755. Only root can write there. This happened because the folder did not exist, so Docker created `/srv/clinic/uploads` itself, as root, the moment the short `-v` style bind mount was used.

```bash
sudo chown -R 1000:1000 /srv/clinic/uploads
ls -ldn /srv/clinic/uploads
```

*Give the folder to the UID the container runs as. Never fix this with chmod 777.*

```plaintext
drwxr-xr-x 2 1000 1000 4096 Nov 30 04:41 /srv/clinic/uploads
```

- **SELinux hosts:** on RHEL, Rocky, Fedora and CentOS Stream, the UIDs can be right and you still get permission denied. Add `:z` (shared) or `:Z` (private to one container) to the bind mount so Docker relabels the files.
- **Read only mounts:** a mount with `:ro` gives *Read-only file system* errors on write. That is the mount doing its job, so check the flag before chasing owners.

---

## 6. When a Mount Hides Files From the Image

A mount does not merge with what is already in the image. It covers that path completely, like putting a sheet of paper over a page. Whatever the image had at that path becomes invisible while the mount is there.

The classic case is Node.js development: you bind mount your source folder over `/app`, and the `node_modules` folder that was installed during the build disappears, so the app crashes with *Cannot find module 'express'*.

| Mount type | Target folder has files in the image | What the container sees |
|---|---|---|
| Bind mount | Yes | Only the host folder. Image files are hidden |
| Empty named volume, first use | Yes | Docker copies the image files into the volume first |
| Named volume that already has data | Yes | Only the volume data. Image files are not copied again |
| Named volume with nocopy | Yes | An empty folder |

The third row bites teams during upgrades: a new image ships updated files, but the old volume still covers that path. Keep code out of volumes and use them only for real data.

---

## 7. Saanvi's Fix, Done Properly

Every volume ticket can follow the same five steps, and you change something only once you have proof.

![Debugging flow in two rows. First row, left to right: read the error with docker logs, then list the mounts with docker inspect, highlighted in yellow, then compare paths, the path the app uses against the mount Destination. Second row: check owners with id and ls -ln, highlighted in yellow, then fix and verify, by renaming the project, using chown or adding the :z label, shown in black as the final step.](../images/docker-volume-issues/1796028156836-6039523.png)

*Logs first, then mounts, then paths, then owners. Fix only after you have proof.*

1. **Read the error:** `docker logs` tells you whether it is an empty database, a missing file or EACCES.
2. **List the mounts:** `docker inspect` with the Mounts template shows the real volume and host path.
3. **Compare paths:** check the image docs or `docker image inspect` for the path the app really uses.
4. **Check owners:** `id` inside the container and `ls -ln` on the host folder.
5. **Fix and verify:** change one thing, recreate the container, and prove the data and writes are back.

On staging, with the cause proven, the repair took about ten minutes and nothing had to be restored from a backup.

- Saanvi took a safety copy of the old volume before touching anything.
- Added `name: clinic-api` at the top of `compose.yaml` and ran `docker compose up -d`. Compose recreated the db container on the old `clinic-api_pgdata` volume.
- Ran `sudo chown -R 1000:1000 /srv/clinic/uploads` and uploaded a test prescription.
- Checked the row count in the appointments table: 3,200, exactly as on Friday.
- Deleted the empty `clinic-backend_pgdata` volume only after the team confirmed staging looked right.

```bash
docker compose stop db
docker run --rm -v clinic-api_pgdata:/data:ro -v "$PWD":/backup alpine tar czf /backup/pgdata-2026-11-30.tgz -C /data .
ls -lh pgdata-2026-11-30.tgz
```

*A throwaway Alpine container mounts the volume read only and archives it into the current folder. Stop the database first so the files are consistent.*

```plaintext
-rw-r--r-- 1 root root 48M Nov 30 05:02 pgdata-2026-11-30.tgz
```

> 💡 **What changed**
> 
> Saanvi did not repair any data, because none was broken. The containers were pointed back at the right volume and given permission to write to the right folder. Proving where data lives before changing anything turned a possible restore into a ten minute fix.

---

## 8. Common Myths

**✅ Pros**

- Reality: docker compose down keeps named volumes; only down -v or a volume prune deletes them.
- Reality: a container process with UID 1000 is UID 1000 on the host, so host ownership rules apply.
- Reality: a bind mount hides the image folder; it never merges with it.
- Reality: since Docker 23, docker volume prune removes only anonymous volumes unless you add --all.

**❌ Cons**

- Myth: restarting or recreating a container always wipes its data.
- Myth: running as root inside the container avoids every permission problem.
- Myth: mounting a folder adds files to what the image already has.
- Myth: docker volume prune deletes every unused named volume by default.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on the folder name for the project | A rename attaches a new empty volume | Set name: in compose.yaml |
| Using chmod 777 on a mount | Any user or container can change your data | chown to the container's UID and GID |
| Adding -v to down in scripts | Database volumes get deleted on every deploy | Use plain down; delete volumes by hand |
| Mounting the wrong data path | Data lands in the writable layer and is lost | Read the image docs and check Destination |
| Deleting the extra volume first | The only good copy may be gone | Back up, fix, verify, then clean up |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Data disappeared after a redeploy. How do you debug it? | docker volume ls, inspect Mounts, project name, down -v, wrong path |
| Volume vs bind mount? | Who manages the path, portability, first use copy, typical uses |
| Why permission denied on a bind mount? | Numeric UID and GID mismatch, root created folder, SELinux labels |
| What does docker compose down -v remove? | Named volumes in the file and anonymous volumes, not just containers |
| How do you back up a named volume? | Throwaway container with the volume mounted and tar, or a database dump |

#### A weak answer and a strong one

> If the data is gone I would check the volumes and maybe restore from backup.

> I would not assume it is gone. I run docker volume ls to see if there is a second volume with the same suffix, then docker inspect on the container to see which volume and Destination path it really mounts. Last month a folder rename changed our Compose project name, so Postgres came up on a fresh empty volume. Pinning the project with name: in compose.yaml brought every row back without a restore.

---

## 11. Try This Today

Reproduce Saanvi's incident on any machine with Docker Desktop or Docker Engine. It takes about 15 minutes and costs nothing.

- **Create:** a folder named `lab-one` with a compose.yaml that runs `postgres:16` with a named volume `pgdata`. Run `docker compose up -d` and create a table with one row.
- **Break it:** run `docker compose down`, rename the folder to `lab-two` and run `docker compose up -d` again. The table is gone.
- **Investigate:** use `docker volume ls` and the Mounts template to prove both volumes exist.
- **Fix it:** add `name: lab-one` at the top of the file, bring the stack up again and see your row return.

---

## 12. Key Takeaways

- Data rarely vanishes. Usually the container is mounting a different volume or path than before.
- docker volume ls and the docker inspect Mounts template answer where data lives in seconds.
- Compose volume names include the project name, so pin it with name: in compose.yaml.
- Permission denied on a mount is a numeric UID and GID mismatch, or an SELinux label on RHEL family hosts.
- A bind mount hides the image folder; an empty named volume gets the image files copied in once.
- Next up is **Container Not Starting**, which shows how to find out why a container exits the moment you run it.
