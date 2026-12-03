# Volumes

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-volumes

Zara looked after infrastructure at an edtech startup in Jaipur that ran online quizzes for coaching institutes. The QA team had a staging server with a Compose stack: an nginx proxy, a Python API and PostgreSQL. Over two weeks they had built a realistic data set of 18,000 test students and 1.2 GB of uploaded answer sheet PDFs, so they could reproduce bugs that only appeared with real volumes of data.

One Monday morning it was all gone. The database was empty and the uploads folder had nothing in it. The culprit was a nightly cleanup script someone had copied from a blog: `docker compose down -v && docker compose up -d`. The `-v` flag had deleted the database volume, and the PDFs had never been in a volume at all, so every recreate had thrown them away. QA lost two working days rebuilding. Zara decided to understand exactly where Compose keeps data, and what deletes it.

![Map of this topic. A black header node, Compose Volumes, points to six parts. Named volumes, data Docker manages. down versus down -v, what survives and what goes. Bind mounts, host files in a container. Sharing and backups, external volumes and pg_dump. Short and long syntax, read only and nocopy. Interview questions, what they really ask.](../images/docker-volumes/1796023313434-112136899.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Compose Volume Is

> 💡 **In one line**
> 
> A Compose volume is storage that lives outside a container's writable layer, declared under the top level `volumes:` key and mounted into services, so data survives when containers are stopped, removed or recreated.

A container's own filesystem is disposable. Anything the app writes there lives in a thin writable layer that disappears when the container is removed. And Compose removes containers often: every time you change the image or the configuration, `docker compose up -d` replaces the old container with a new one.

So anything you care about, database files, uploads, caches you do not want to rebuild, must live in a **mount**. Compose gives you two main kinds: **named volumes**, which Docker creates and manages, and **bind mounts**, which map a folder or file from the host.

> If it is not in a volume or a bind mount, assume it will be deleted.

---

## 2. Named Volumes: Declare Once, Mount Anywhere

Here is the stack Zara rebuilt. Two named volumes, one bind mount.

```yaml
name: quizapp

services:
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: quiz
      POSTGRES_PASSWORD: quiz
      POSTGRES_DB: quiz
    volumes:
      - pgdata:/var/lib/postgresql/data

  api:
    build: ./api
    environment:
      DATABASE_URL: postgresql://quiz:quiz@db:5432/quiz
      UPLOAD_DIR: /app/uploads
    volumes:
      - uploads:/app/uploads

  proxy:
    image: nginx:1.27-alpine
    ports:
      - "80:80"
    volumes:
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro

volumes:
  pgdata:
  uploads:
```

*Named volumes are declared at the top level and mounted with volume_name:/path. The bind mount starts with ./ and ends with :ro for read only.*

Compose prefixes volume names with the project name, the same way it does for networks.

```bash
docker compose up -d
docker volume ls
docker volume inspect quizapp_pgdata
```

*List volumes, then look at one in detail.*

On an Ubuntu 24.04 server the output looks like this; dates will differ and you may see extra labels.

```plaintext
DRIVER    VOLUME NAME
local     quizapp_pgdata
local     quizapp_uploads
[
    {
        "CreatedAt": "2026-11-28T09:14:52Z",
        "Driver": "local",
        "Labels": {
            "com.docker.compose.project": "quizapp",
            "com.docker.compose.volume": "pgdata"
        },
        "Mountpoint": "/var/lib/docker/volumes/quizapp_pgdata/_data",
        "Name": "quizapp_pgdata",
        "Options": null,
        "Scope": "local"
    }
]
```

The `Mountpoint` shows where the files really sit on a Linux host. On Docker Desktop that path is inside Docker's own virtual machine, not on your Mac or Windows disk, which is why you manage named volumes through Docker commands rather than a file browser.

> **Note**
> 
> When an empty named volume is mounted over a folder that already has files in the image, Docker copies those files into the volume the first time. Bind mounts never do this; they simply hide whatever the image had at that path.

---

## 3. Bind Mounts and How They Compare

A bind mount maps a host path straight into the container. In Compose, any source that starts with `./`, `../` or `/` is a bind mount. Relative paths are resolved from the folder that holds the Compose file.

Bind mounts shine for two jobs. Config files you edit on the host, like Zara's nginx file, and source code during development, so the app reloads without rebuilding the image.

```yaml
services:
  api:
    build: ./api
    volumes:
      - ./api/src:/app/src
      - uploads:/app/uploads

volumes:
  uploads:
```

*A development override: live source code through a bind mount, uploads still in a named volume.*

![Where a container's data lives. A black node, container filesystem, what the app sees, points to three nodes. A yellow named volume at /var/lib/postgresql/data leads to quizapp_pgdata, kept until you delete it. A white bind mount at /etc/nginx/conf.d leads to ./nginx on the host, your own folder. A grey writable layer for everything else leads to thrown away when the container is recreated.](../images/docker-volumes/1796023314323-913708954.png)

*Only the two mounts outlive the container. The writable layer does not.*

|  | Named volume | Bind mount | Anonymous volume | tmpfs |
|---|---|---|---|---|
| Compose syntax | pgdata:/path | ./dir:/path | /path only | tmpfs: /path |
| Who manages it | Docker | You, on the host | Docker, random name | Memory only |
| Survives down | Yes | Yes, it is your folder | Left behind, not reused | No |
| Removed by down -v | Yes, unless external | Never | Yes | Not applicable |
| Best for | Databases, uploads | Config, live code | Avoid for real data | Secrets, scratch files |

---

## 4. Short Syntax and Long Syntax

Everything so far used the short syntax, `source:target:mode`. The long syntax says the same thing with named fields, which is easier to read and unlocks extra options.

```yaml
services:
  proxy:
    image: nginx:1.27-alpine
    volumes:
      - type: bind
        source: ./nginx/default.conf
        target: /etc/nginx/conf.d/default.conf
        read_only: true
      - type: volume
        source: static
        target: /usr/share/nginx/html
        volume:
          nocopy: true
      - type: tmpfs
        target: /var/cache/nginx

volumes:
  static:
```

*Long syntax: a read only bind, a named volume that skips the first time copy, and an in memory tmpfs mount.*

- **read_only: true:** same as `:ro`. The container cannot change the file, which protects config from a misbehaving app.
- **nocopy: true:** turns off the first time copy of image files into an empty named volume.
- **type: tmpfs:** keeps data in memory only. Fast, and gone when the container stops.

One short syntax trap is worth knowing. If `./nginx/default.conf` does not exist on the host when the container starts, Docker creates an empty *directory* with that name, and nginx then fails because it expected a file. Always create bind mounted files before the first `up`.

---

## 5. What down, down -v and Recreate Actually Delete

This is the section that would have saved Zara's QA team. Each Compose command treats data differently.

![What Compose commands do to data. A black node, a Compose command runs, points to three white nodes. up -d with a recreate makes a new container, which leads to a yellow node, volume reattached, data safe. down removes containers and networks, which leads to a yellow node, named volume kept, data safe. down -v also removes volumes, which leads to a black node, named volumes deleted, data gone.](../images/docker-volumes/1796023315044-436527920.png)

*Only down -v, or an explicit docker volume rm, deletes a named volume.*

| Command | Containers | Named volumes | Bind mounted files |
|---|---|---|---|
| docker compose up -d (after a change) | Recreated | Reattached, data kept | Untouched |
| docker compose stop | Stopped, kept | Kept | Untouched |
| docker compose down | Removed | Kept | Untouched |
| docker compose down -v | Removed | Deleted, unless external | Untouched |
| docker volume prune -a | Not touched | Unused volumes deleted | Untouched |

The old file had a second, quieter problem. The API wrote uploads to `/app/uploads` with no mount at all, so they lived in the writable layer. Every time the API image changed and Compose recreated the container, the PDFs vanished, long before anyone ran `down -v`.

> 💡 **Anonymous volumes look like safety, but are not**
> 
> The Postgres image declares a `VOLUME`, so without a named volume Docker still creates an anonymous one with a random name. Compose reuses it on a normal recreate, but after `down` and `up` the new container gets a fresh empty one and the old data sits orphaned. Always mount a named volume over a database's data path.

---

## 6. Sharing, External Volumes and Backups

#### External volumes

For data that must outlive the project itself, create the volume outside Compose and mark it `external: true`. Compose then uses it but never creates or deletes it, not even with `down -v`.

```bash
docker volume create quiz_pgdata_staging
```

*Run once on the server.*

```yaml
services:
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_PASSWORD: quiz
    volumes:
      - pgdata:/var/lib/postgresql/data

volumes:
  pgdata:
    name: quiz_pgdata_staging
    external: true
```

*The service still refers to pgdata. The name field points it at the existing volume.*

> **Note**
> 
> Image versions change data paths. The `postgres:18` and later images store data under `/var/lib/postgresql` rather than `/var/lib/postgresql/data`, so check the image documentation before you mount a volume for a new major version.

#### Backups

A volume protects data from container churn, not from mistakes or a dead disk. For a database, take a logical dump through the running service. For plain files, archive the volume with a throwaway container.

```bash
#!/usr/bin/env bash
set -euo pipefail

stamp=$(date +%F)
mkdir -p backups

docker compose exec -T db pg_dump -U quiz -d quiz | gzip > "backups/quiz-${stamp}.sql.gz"

docker run --rm \
  -v quizapp_uploads:/data:ro \
  -v "$PWD/backups":/backup \
  alpine:3.20 \
  tar czf "/backup/uploads-${stamp}.tar.gz" -C /data .

ls -lh backups
```

*backup.sh: a consistent Postgres dump plus a tar of the uploads volume, mounted read only.*

On Zara's staging server the last line prints something like this.

```plaintext
total 1.1G
-rw-r--r-- 1 ubuntu ubuntu 38M Nov 30 02:00 quiz-2026-11-30.sql.gz
-rw-r--r-- 1 root   root   1.1G Nov 30 02:01 uploads-2026-11-30.tar.gz
```

The tar file is owned by root because the Alpine container runs as root. That is normal for this pattern; change ownership afterwards if your backup job needs it.

---

## 7. Zara's Fix, Step by Step

1. **Find every path the app writes to:** Postgres data and `/app/uploads`. Nothing else mattered.
2. **Give each one a named volume:** `pgdata` and `uploads`, declared at the top level.
3. **Mount config read only:** the nginx file as a bind mount with `:ro`.
4. **Remove -v from the cleanup script:** nightly cleanup became `docker compose down && docker compose up -d`.
5. **Make staging data external:** the database volume became `quiz_pgdata_staging` with `external: true`.
6. **Back up every night:** `backup.sh` on a cron schedule, copied off the server.

Two weeks later someone ran `docker compose down -v` by hand while debugging. The containers went, the uploads volume went, and the 18,000 student records stayed exactly where they were, because the external volume was out of Compose's reach. The uploads came back from the previous night's tar file in four minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: plain docker compose down keeps named volumes; only -v deletes them.
- Reality: a recreated container loses its writable layer, so unmounted files are gone.
- Reality: volumes protect against container churn, but you still need backups.
- Reality: a missing bind mount source becomes an empty directory, not a file.

**❌ Cons**

- Myth: docker compose down wipes your database.
- Myth: files written inside a running container are safe until you delete the container yourself.
- Myth: data in a named volume is backed up automatically.
- Myth: Docker will complain loudly if a bind mounted file is missing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding -v to down in scripts | Every run deletes database and upload volumes | Use plain down; use -v only on purpose |
| Relying on the image's anonymous volume | Data orphaned after down and up | Mount a named volume on the data path |
| Writing uploads to an unmounted path | Files vanish on every recreate | Mount a named volume for every write path |
| Bind mounting a file that does not exist | Docker creates a directory and the app fails | Create the file before the first up |
| Mounting config read write | A buggy app can overwrite its own config | Add :ro or read_only: true |
| Copying a live database folder as backup | Backup may be inconsistent and fail to restore | Use pg_dump or the database's own tool |

---

## 10. Interview Questions on This Topic

Volume questions are popular because a wrong answer in real life means lost data.

| Question | What a strong answer includes |
|---|---|
| Named volume vs bind mount? | Docker managed vs host path; databases vs config and live code |
| Does docker compose down delete data? | Named volumes survive down; down -v deletes them unless external |
| What is an anonymous volume? | Unnamed volume from a VOLUME instruction; easy to orphan |
| How do you protect a volume from down -v? | Create it outside Compose and mark it external |
| How do you back up a Postgres volume? | pg_dump through exec, plus copying the dump off the host |

#### A weak answer and a strong one

> Volumes are used to store data permanently so it is not lost.

> A named volume is storage Docker manages outside the container's writable layer, so it survives recreate and plain down, but down -v deletes it. Bind mounts map host paths, which I use for read only config and live code. For a staging database I made the volume external so no Compose command could delete it, and ran a nightly pg_dump, which let us recover from an accidental down -v in minutes.

The strong answer knows exactly which command deletes what, and shows how the candidate protected real data.

---

## 11. Try This Today

Free with Docker Desktop or Docker Engine, about 20 minutes. You will lose data on purpose, safely.

- **Start Postgres with a named volume:** a `db` service on `postgres:16-alpine` with `POSTGRES_PASSWORD` set and `pgdata:/var/lib/postgresql/data` mounted.
- **Write a row:** `docker compose exec db psql -U postgres -c "create table t(x int); insert into t values (42);"`
- **Recreate:** `docker compose down` then `docker compose up -d`, and select from the table. The row is still there.
- **Destroy:** `docker compose down -v`, start again, and select. The table is gone.
- **Repeat with no volume:** remove the `volumes` line and run `docker volume ls` after each up to watch anonymous volumes pile up.

---

## 12. Key Takeaways

- Anything not in a volume or bind mount is lost when a container is recreated.
- Named volumes are Docker managed and named `project_volume`; bind mounts map host paths.
- `down` keeps named volumes; `down -v` deletes them unless they are external.
- Mount config read only, and create bind mounted files before the first up.
- Volumes are not backups; dump databases and copy the result off the host.
- Next up is **Environment Variables**, which covers how Compose passes settings and secrets into services through environment, env_file and .env.
