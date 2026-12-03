# Volume vs Bind Mount

*Docker › Docker Volumes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-volume-vs-bind-mount

Samar was the only backend engineer at a small edtech startup in Pune that sold test series for engineering entrance exams. The staging server was a single 4 GB VM running Docker Compose: a Node.js API, Redis and Postgres. The Compose file had been written in a hurry two years earlier, and the Postgres data was stored with `./pgdata:/var/lib/postgresql/data`, right inside the project folder. Nobody thought about that line. It just worked.

One Thursday, Samar improved the deploy script so every release started from a clean checkout: `rm -rf /home/deploy/lms`, then `git clone`, then `docker compose up -d`. The deploy finished in 90 seconds. Ten minutes later the QA lead called. All 6 GB of staging data was gone: 1,200 test students, 300 mock papers and three days of manual QA work by a team of four. Postgres had started on an empty folder and quietly created a fresh database. The data had not been inside a container at all. It had been inside a folder that Samar's own script deleted.

Restoring from a two day old dump took the rest of the afternoon. That evening Samar finally sat down to understand the difference between a volume and a bind mount, which is exactly what this topic covers.

![Map of this topic. At the top is Volume vs Bind Mount. Below it are six parts: two kinds of mount and who owns the path, which one to use when with a simple decision, where the data lives in the Docker area versus your own folder, Samar's staging wipe and the proper fix, the flags and Compose syntax for -v, --mount and volumes, and the interview questions people really ask.](../images/docker-volume-vs-bind-mount/1796028094978-444757281.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Ways to Give a Container Storage

> 💡 **In one line**
> 
> A named volume is storage that Docker creates and manages for you under a name, while a bind mount maps a folder or file you already own on the host into the container at an exact path you choose.

Both make a directory appear inside the container, both survive `docker rm`, and both use the same `-v` flag. That is why beginners treat them as the same thing. The real difference is ownership. With a **named volume**, Docker decides where the bytes live and tracks the volume as an object you can list, inspect and remove. With a **bind mount**, you hand Docker a host path and Docker simply attaches it. Docker does not track it, back it up or protect it.

Docker decides which one you meant from the left side of `-v`. If it is a plain name like `pgdata`, you get a volume. If it is a path starting with `/`, you get a bind mount. Compose also treats a path starting with `./` as a bind mount.

> A volume belongs to Docker. A bind mount belongs to you, along with everything that can happen to your folders.

---

## 2. Where the Data Actually Lives

On a Linux host using the default `local` driver, every named volume is a folder under `/var/lib/docker/volumes/<name>/_data`. That area belongs to the Docker daemon. Your deploy scripts, `git clean` and teammates tidying up the home directory never go near it. A bind mount is wherever you pointed it: a project folder, `/etc/nginx`, a mounted EBS disk or even a single file.

![Two rows. Top row: a Postgres container path /var/lib/postgresql/data connects to a named volume called pgdata, highlighted in yellow, which lives in the Docker managed area under /var/lib/docker/volumes. Bottom row: an API container path /app/src connects to a bind mount, also yellow, which points to an exact host path, Samar's own folder /home/samar/lms/src.](../images/docker-volume-vs-bind-mount/1796028095718-267547387.png)

*Same container side, different owners on the host side.*

On Docker Desktop for Mac and Windows there is one more layer. Containers run inside a small Linux VM, so volumes live inside that VM and are fast. Bind mounts have to cross from your Mac or Windows file system into the VM through file sharing, which is slower for workloads with thousands of small files, such as `node_modules` or a Postgres data directory.

> **Note**
> 
> One more behaviour catches people out. When an *empty* named volume is mounted over a path that already has files in the image, Docker copies those files into the volume first. A bind mount never does this. It hides whatever the image had at that path and shows the host folder instead, even when the host folder is empty.

---

## 3. The Flags: -v and --mount

Both flags create either type. `-v` is short and common. `--mount` is longer but explicit, and it fails loudly when something is wrong.

```bash
docker volume create pgdata
docker run -d --name db -e POSTGRES_PASSWORD=devpass -v pgdata:/var/lib/postgresql/data postgres:16
docker run -d --name api -v "$(pwd)/src":/app/src:ro -p 3000:3000 lms-api:dev
```

*The first container uses a named volume. The second bind mounts the current project's src folder read only with `:ro`.*

```bash
docker run -d --name db2 -e POSTGRES_PASSWORD=devpass --mount type=volume,source=pgdata2,target=/var/lib/postgresql/data postgres:16
docker run -d --name api2 --mount type=bind,source="$(pwd)/src",target=/app/src,readonly lms-api:dev
```

*The same two mounts written with `--mount`. Every field is named, so there is no guessing.*

The important difference shows up when a host path is missing. With `-v /srv/missing:/data`, Docker silently creates `/srv/missing` as an empty directory owned by root and carries on. With `--mount type=bind`, Docker refuses to start the container:

```plaintext
docker: Error response from daemon: invalid mount config for type "bind": bind source path does not exist: /srv/missing
```

That silent creation is exactly what hurt Samar. After the folder was deleted, `./pgdata` was recreated empty and Postgres initialised a brand new database without complaint.

---

## 4. Seeing What a Container Actually Mounted

When you are unsure which type a running container uses, ask Docker instead of reading old Compose files.

```bash
docker inspect -f '{{range .Mounts}}{{.Type}} {{.Source}} -> {{.Destination}} rw={{.RW}}{{println}}{{end}}' db api
docker volume ls
docker volume inspect pgdata
```

On an Ubuntu 24.04 host running Docker Engine the output looks like this; your names and dates will differ.

```plaintext
volume /var/lib/docker/volumes/pgdata/_data -> /var/lib/postgresql/data rw=true

bind /home/samar/lms/src -> /app/src rw=false

DRIVER    VOLUME NAME
local     pgdata
local     pgdata2
[
    {
        "CreatedAt": "2026-11-28T10:14:03Z",
        "Driver": "local",
        "Labels": null,
        "Mountpoint": "/var/lib/docker/volumes/pgdata/_data",
        "Name": "pgdata",
        "Options": null,
        "Scope": "local"
    }
]
```

Notice that `docker volume ls` lists only volumes. The bind mount is invisible there, because Docker does not manage it. `docker inspect` is the one place where both show up side by side.

---

## 5. The Same Choice in Docker Compose

This is the Compose file Samar wrote after the incident. It mixes both types on purpose.

```yaml
services:
  api:
    build: .
    ports:
      - "3000:3000"
    volumes:
      - ./src:/app/src
      - type: bind
        source: ./config/app.env
        target: /app/.env
        read_only: true
    depends_on:
      - db
  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: devpass
    volumes:
      - pgdata:/var/lib/postgresql/data

volumes:
  pgdata:
```

*Source code and one config file are bind mounted. The database uses a named volume declared under the top level `volumes:` key.*

- **./src:/app/src:** a bind mount for live code reload on a laptop. Edit a file in VS Code and the running container sees it at once.
- **type: bind with read_only:** the long syntax, used here for a single config file the container should never change.
- **pgdata:/var/lib/postgresql/data:** a named volume. Compose creates it as `lms_pgdata`, prefixing the project name, and keeps it across `docker compose down`.
- **Top level volumes::** every named volume must be declared here, otherwise Compose stops with an error that the service refers to an undefined volume.

Only `docker compose down -v` deletes the named volumes. Plain `down` removes containers and networks and leaves the data alone.

---

## 6. Side by Side

|  | Named volume | Bind mount |
|---|---|---|
| Who picks the host path | Docker | You |
| Host location on Linux | /var/lib/docker/volumes/NAME/_data | Any path you give |
| Listed by docker volume ls | Yes | No |
| Missing source | Created automatically | -v creates an empty dir, --mount errors |
| Copies image files into it | Yes, if the volume is empty | No, it hides them |
| Speed on Docker Desktop | Fast, inside the VM | Slower for many small files |
| Portable across machines | Yes, only a name | Only if the same path exists |
| Best for | Databases, uploads, shared app data | Source code in dev, config files, host logs |

There is also a third type, `tmpfs`, which keeps files in memory and loses them when the container stops. It suits secrets or scratch files that should never touch disk.

---

## 7. Which One When

Most real decisions come down to two questions.

![Decision flow from top to bottom. The first question, in black, asks: do you edit these files on the host while the container runs? If yes, use a bind mount, for source code and local config. If no, the next question in yellow asks: must the data outlive the container? If yes, use a named volume, highlighted in yellow, for databases, uploads and caches. If no, use tmpfs or nothing, for scratch files in memory.](../images/docker-volume-vs-bind-mount/1796028096387-849850287.png)

*Edit on the host means bind mount. Keep it safe means named volume.*

- Use a **bind mount** when a human or a host tool works on the files: code during development, an nginx config you edit, or a host log directory a log shipper reads.
- Use a **named volume** when the application owns the data: Postgres, MySQL, MongoDB, Redis persistence, user uploads.
- In production, prefer volumes for data and bake code into the image. A production container should not depend on a git checkout on the host.

---

## 8. Samar's Fix, Done Properly

Here is how Samar rebuilt staging so the same script could never wipe the database again.

1. **Back up first:** `docker compose exec -T db pg_dumpall -U postgres > /srv/backups/before-move.sql`.
2. **Switch the mount:** change `./pgdata:/var/lib/postgresql/data` to `pgdata:/var/lib/postgresql/data` and declare `pgdata` under top level `volumes:`.
3. **Start fresh and restore:** `docker compose up -d db`, then load the dump with `psql`.
4. **Prove it survives:** run the full deploy script, including `rm -rf` of the project folder, and check the row counts again.
5. **Add nightly backups:** a cron job archives the volume to a backup folder.

```bash
#!/usr/bin/env bash
set -euo pipefail

volume="lms_pgdata"
backup_dir="/srv/backups"
stamp="$(date +%F)"

mkdir -p "$backup_dir"
docker run --rm \
  -v "$volume":/data:ro \
  -v "$backup_dir":/backup \
  alpine:3.20 \
  tar czf "/backup/pgdata-$stamp.tar.gz" -C /data .

find "$backup_dir" -name 'pgdata-*.tar.gz' -mtime +7 -delete
ls -lh "$backup_dir"
```

*A throwaway Alpine container mounts the volume read only and a bind mounted backup folder, then archives one into the other. Run it while Postgres is stopped, or rely on pg_dump for a consistent copy.*

```plaintext
total 1.9G
-rw-r--r-- 1 root root 1.9G Nov 30 02:00 pgdata-2026-11-30.tar.gz
```

The script uses both types together: the data stays in a volume, and the backup lands in a bind mounted folder that Samar's backup sync can pick up. The next week a teammate ran the old clean deploy twice in a row. Every test student was still there.

> 💡 **What changed**
> 
> The deploy script stayed exactly the same. What changed was that the database no longer lived in a folder the deploy owned. Data the app owns goes in a volume, files a human edits go in a bind mount.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: both types survive docker rm, but only a volume is safe from your own scripts.
- Reality: bind mounts are perfect for live code reload in development.
- Reality: -v can create either type, the source decides which.
- Reality: docker compose down keeps named volumes unless you add -v.

**❌ Cons**

- Myth: a bind mount loses data when the container is removed.
- Myth: bind mounts are bad and should never be used.
- Myth: -v always means a volume and --mount always means a bind mount.
- Myth: docker compose down deletes your database volume.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Database data in ./pgdata inside the repo | A clean checkout or git clean deletes it | Use a named volume for database files |
| Typo in a -v host path | Docker creates an empty root owned folder | Use --mount type=bind so it fails loudly |
| Bind mounting over /app in production | The image's code is hidden by the host folder | Bake code into the image, mount only data |
| Running docker compose down -v casually | Named volumes and their data are removed | Use plain down unless you want a reset |
| Bind mounting node_modules on a Mac | npm installs and file watching crawl | Keep node_modules in a volume or in the image |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Volume vs bind mount? | Docker owns volume paths; bind mounts use an exact host path you own |
| Where do volumes live? | /var/lib/docker/volumes/NAME/_data on Linux with the local driver |
| Which for a production database? | Named volume, plus real backups with pg_dump or a volume archive |
| -v vs --mount? | Same types; --mount is explicit and errors on a missing bind source |
| Why are bind mounts slow on a Mac? | Files cross from macOS into the Docker Desktop Linux VM |

#### A weak answer and a strong one

> A volume is for storing data and a bind mount is also for storing data but it uses a folder.

> A named volume is managed by Docker under /var/lib/docker/volumes and referenced only by name, so it is portable and safe from host cleanups. A bind mount maps an exact host path, which is great for live code in development or config files. I learned the difference the hard way when a deploy script deleted a Postgres bind mount, so now databases always get named volumes with nightly backups.

The strong answer names the ownership difference, gives a use case for each, and ends with a real story the interviewer can ask about.

---

## 11. Try This Today

This takes about 15 minutes on Docker Desktop or any Linux machine with Docker installed, and costs nothing.

- **Volume test:** run `docker run --rm -v demo:/data alpine sh -c 'echo hello > /data/a.txt'`, then `docker run --rm -v demo:/data alpine cat /data/a.txt`. The file survived a container that no longer exists.
- **Bind test:** make a folder `mkdir site`, run `docker run -d --name web -p 8080:80 -v "$(pwd)/site":/usr/share/nginx/html:ro nginx:alpine`, add an `index.html` and refresh `localhost:8080`.
- **Hide test:** notice that nginx's default welcome page vanished as soon as the bind mount covered the folder.
- **Inspect:** run `docker inspect web` and find the Mounts section, then clean up with `docker rm -f web` and `docker volume rm demo`.

---

## 12. Key Takeaways

- A named volume is owned and tracked by Docker; a bind mount is a host path you own.
- Volumes live under /var/lib/docker/volumes on Linux and are safe from host cleanups and deploy scripts.
- Bind mounts shine for live code and config in development, and they hide whatever the image had at that path.
- Prefer --mount for bind mounts so a missing path fails instead of creating an empty folder.
- Databases and uploads belong in named volumes with real backups.
- Next up is **Bridge Network**, which shows how containers on the same host find and talk to each other.
