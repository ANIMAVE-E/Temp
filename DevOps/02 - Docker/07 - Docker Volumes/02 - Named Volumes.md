# Named Volumes

*Docker › Docker Volumes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-named-volumes

Shaurya ran DevOps for a D2C spice brand in Jaipur that sells masalas and pickles online. The order system was a small API and a PostgreSQL 16 database, both running as Docker containers on one EC2 instance. The database container was started with a plain `docker run postgres:16`, no volume flag at all. It worked for a year.

On the first morning of a festive sale, Shaurya applied a minor Postgres update: remove the old container, start a new one with the newer image. The new database came up empty. The admin panel showed zero orders, the API started failing for customers checking order status, and the team stopped taking orders for 70 minutes. That window cost roughly 900 orders, close to ₹4 lakh in sales.

The data was not actually gone. The official Postgres image declares a `VOLUME`, so every past container had quietly created an anonymous volume. `docker volume ls` showed 41 of them, each with a 64 character random name, using 62 GB of a 100 GB disk. Finding the right one at 10 AM, with the phone ringing, was the hard part. Named volumes exist so that never happens again.

![Map of this topic. A black header node named Named Volumes points to six parts. Create and attach, -v versus --mount. List and inspect: labels, filters and Mountpoint. How a volume fills, by copying from the image. Named volumes in Compose: prefixes and external. Remove and prune, what really gets deleted. And Shaurya's lost orders, 41 volumes and one fix.](../images/docker-named-volumes/1796023306054-646603654.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Named Volume Is

> 💡 **In one line**
> 
> A named volume is a Docker volume with a name you choose, like orders-pgdata, so any new container can reattach to the same data by name, and humans can tell at a glance what each volume holds.

Technically a named volume and an anonymous volume are the same thing: a directory Docker manages, usually under `/var/lib/docker/volumes`. The only difference is the name. That small difference changes everything about how safely you can operate them.

|  | Named volume | Anonymous volume | Bind mount |
|---|---|---|---|
| Name | You choose it, such as orders-pgdata | Random 64 character hex string | No name, it is a host path |
| Created by | docker volume create, or first use by name | VOLUME in the image, or -v /path | You create the host folder |
| Reattach after docker rm | Yes, use the same name | Only if you dig out the ID | Yes, same host path |
| Removed by docker run --rm | No | Yes | No |
| Removed by plain docker volume prune | No, needs --all | Yes, when unused | Never |
| Best for | Databases and app data in production | Throwaway data | Local dev and config files |

---

## 2. Create and Attach a Named Volume

#### Create it

```bash
docker volume create --label app=orders --label env=prod orders-pgdata
```

*Labels are optional key value tags. They make filtering and cleanup much safer later.*

```plaintext
orders-pgdata
```

#### Attach it: two syntaxes, same result

```bash
docker run -d --name orders-db \
  -e POSTGRES_PASSWORD=changeme \
  -v orders-pgdata:/var/lib/postgresql/data \
  postgres:16
```

*The short -v form packs source and target into one string separated by a colon.*

```bash
docker run -d --name orders-db \
  -e POSTGRES_PASSWORD=changeme \
  --mount type=volume,source=orders-pgdata,target=/var/lib/postgresql/data \
  postgres:16
```

*The --mount form spells out every key. Docker's documentation recommends it because it is easier to read and review.*

- **-v name:/path:** if the part before the colon is a plain name, Docker treats it as a volume name. If it is an absolute host path like `/srv/data`, it becomes a bind mount instead.
- **--mount type=volume:** explicit keys: `source`, `target`, and options like `readonly` or `volume-nocopy`.
- **Read only:** add `:ro` to -v or `,readonly` to --mount when a container should only read the data.

> **Note**
> 
> A typo is dangerous. If you write -v order-pgdata instead of orders-pgdata, Docker does not complain. It silently creates a brand new empty volume, and Postgres initialises a fresh empty database in it. Always copy the name from docker volume ls or from a script.

Also check the path your image version expects. The official `postgres` images up to 17 keep data in `/var/lib/postgresql/data`, while the postgres:18 images moved it to a versioned folder under `/var/lib/postgresql`. Read the image page on Docker Hub before you upgrade a major version.

---

## 3. List and Inspect

```bash
docker volume ls --filter label=app=orders
docker volume inspect orders-pgdata
```

*Filter by label, then look at one volume in detail. The output below is from Docker Engine on Ubuntu 24.04.*

```plaintext
DRIVER    VOLUME NAME
local     orders-pgdata
[
    {
        "CreatedAt": "2026-11-30T04:44:07Z",
        "Driver": "local",
        "Labels": {
            "app": "orders",
            "env": "prod"
        },
        "Mountpoint": "/var/lib/docker/volumes/orders-pgdata/_data",
        "Name": "orders-pgdata",
        "Options": {},
        "Scope": "local"
    }
]
```

- **Driver:** `local` means a directory on this host. Plugins can provide other drivers.
- **Mountpoint:** where the files live on the host. Do not edit files here while a container uses them.
- **Scope:** `local` means the name only exists on this Docker host. Another server can have its own orders-pgdata with different data.

Two more checks are worth knowing. `docker volume ls --filter dangling=true` lists volumes no container references. `docker ps -a --filter volume=orders-pgdata` tells you which containers use a volume. For sizes, `docker system df -v` prints every volume with its size and link count.

---

## 4. How a New Named Volume Gets Filled

There is one behaviour that surprises people. When you mount an **empty** volume onto a path where the image already has files, Docker copies the image's files into the volume first. A non empty volume is mounted as it is and hides whatever the image had at that path.

![Decision flow when a container starts with a named volume. A white node, docker run with -v orders-pgdata, leads to a yellow question: does the volume exist? If no, a white node creates it, empty, with the local driver. Both paths lead to a second yellow question: is it empty and does the image have files at that path? If yes, a white node copies the image files into the volume once. If no, it goes straight to a black node: mount as it is, and the container starts. The copy step also leads to that black node.](../images/docker-named-volumes/1796023306812-129689176.png)

*The copy happens only once, into an empty volume. After that, the volume's content always wins.*

This is handy: an nginx image can seed a volume with its default config. It is also a trap: if an old volume is reattached to a new image version, the new image's files at that path are hidden. Use `volume-nocopy` in --mount when you want an empty volume to stay empty. Bind mounts never get this copy.

---

## 5. Named Volumes in Docker Compose

In Compose you declare volumes at the top level and reference them in each service. This is Shaurya's final `compose.yaml`.

```yaml
name: shop
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_DB: orders
      POSTGRES_USER: orders
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password
    volumes:
      - pgdata:/var/lib/postgresql/data
    restart: unless-stopped
  api:
    image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:3.4
    depends_on:
      - db
    ports:
      - "8080:8080"
volumes:
  pgdata:
    external: true
    name: orders-pgdata
secrets:
  db_password:
    file: ./db_password.txt
```

*pgdata is the key services use. name and external point it at the existing orders-pgdata volume.*

- **Project prefix:** without `name` and `external`, Compose creates the volume as `shop_pgdata`, prefixed with the project name.
- **external: true:** Compose expects the volume to exist already and never creates or deletes it. Good for data that outlives the stack.
- **docker compose down:** removes containers and networks but keeps volumes.
- **docker compose down -v:** also removes named volumes declared in the file and anonymous ones. External volumes are left alone, which is exactly why Shaurya marked the database volume external.

---

## 6. Remove and Prune Safely

```bash
docker volume rm orders-pgdata
```

*Docker refuses to remove a volume while any container, even a stopped one, still uses it.*

```plaintext
Error response from daemon: remove orders-pgdata: volume is in use - [5b4331df0eecbdca500fa173fdcdcbd9c0ab5d4ccc6b332e7138ef7e4ee8b330]
```

```bash
docker volume prune -f
docker volume prune --all --filter label!=app=orders -f
```

*Plain prune removes unused anonymous volumes only. --all includes unused named volumes, so filter carefully.*

| Command | What it removes | Risk |
|---|---|---|
| docker volume rm NAME | One volume not used by any container | Low, you named it |
| docker volume prune | Unused anonymous volumes | Medium, orphaned data goes |
| docker volume prune --all | Unused anonymous and named volumes | High, stopped databases lose data |
| docker system prune --volumes | Containers, networks, images and anonymous volumes | High on shared hosts |
| docker compose down -v | Volumes declared in the Compose file, except external ones | High if run on production |

Since Docker Engine 23, plain `docker volume prune` no longer touches named volumes. That change made named volumes a lot safer, but `--all` brings the old behaviour back.

---

## 7. Shaurya's Database, Fixed Properly

Here is how Shaurya recovered the orders and made sure it could not repeat.

1. **Stop the bleeding:** stop the new empty database so nothing writes to the wrong place.
2. **Find the real data:** size every dangling volume and pick the biggest one with a Postgres 16 data folder.
3. **Copy it into a named volume:** `cp -a` keeps file owners and permissions that Postgres needs.
4. **Start Postgres on the named volume** and check row counts against the last known numbers.
5. **Move to Compose** with the volume marked external, and add a nightly `pg_dump` to Amazon S3.
6. **Archive, then prune** the other 40 orphaned volumes to free about 55 GB.

```bash
#!/usr/bin/env bash
set -euo pipefail
for v in $(docker volume ls -q --filter dangling=true); do
  size=$(docker run --rm -v "$v":/v:ro alpine:3.22 du -sh /v | cut -f1)
  echo "$size $v"
done | sort -h | tail -3
```

*find.sh: mount each dangling volume read only in a throwaway container and print its size.*

```plaintext
212M 7ec296c0c05ed1cedfe58fcade86bac7139952cc09fefe11775c5a0e42b7854a
1.9G 4c2bf3760adf1e33fe329c90a80acd6a189b481d414ce5a59b2983183c4d9cb8
6.8G 237f12d17b7b776852f51e3f96389a72621986788694a75552c08cb4825d720b
```

```bash
#!/usr/bin/env bash
set -euo pipefail
OLD="$1"
docker volume create --label app=orders --label env=prod orders-pgdata
docker run --rm \
  -v "$OLD":/from:ro \
  -v orders-pgdata:/to \
  alpine:3.22 cp -a /from/. /to/
docker run -d --name orders-db \
  --restart unless-stopped \
  -e POSTGRES_PASSWORD_FILE=/run/secrets/db_password \
  -v /srv/secrets/db_password:/run/secrets/db_password:ro \
  -v orders-pgdata:/var/lib/postgresql/data \
  postgres:16
```

*migrate.sh: run with the 6.8 GB volume's ID. The old volume is only read, so it stays as a fallback.*

![Recovery flow in two rows. First row: a grey node, 41 orphaned volumes with 64 character names, then a white node, size each with du, the biggest is 6.8 GB, then a yellow node, cp -a into orders-pgdata. An arrow goes down to the second row: a white node, postgres:16 with -v orders-pgdata, then a black node, orders are back, prune the other 40.](../images/docker-named-volumes/1796023307580-370369893.png)

*Recovery took 25 minutes once the right volume was found. With a name, it would have taken none.*

All 38,400 orders were back. The next Postgres update was a non event: stop, remove, run the new image with `orders-pgdata`, done in under a minute.

> 💡 **Why the name matters**
> 
> Docker never lost a byte. The data sat on disk the whole time. What was missing was a way for a tired human to find it. A name, plus a label, turns a 70 minute hunt into a one line command.

---

## 8. Common Myths

**✅ Pros**

- Reality: named and anonymous volumes store data the same way; only the name and cleanup rules differ.
- Reality: since Engine 23, plain docker volume prune skips named volumes.
- Reality: volume names are local to one Docker host, not global.
- Reality: Docker refuses to remove a volume any container still references.

**❌ Cons**

- Myth: named volumes are faster or more durable than anonymous ones.
- Myth: docker volume prune will wipe your production database volume.
- Myth: two servers using orders-pgdata share the same data.
- Myth: docker volume rm can delete a volume from under a running database.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a database with no volume flag | Data lands in anonymous volumes that get orphaned | Always pass a named volume for the data path |
| A typo in the volume name | A new empty volume and an empty database appear | Use scripts or Compose, never retype names |
| Running docker compose down -v on production | Declared named volumes are deleted | Mark critical volumes external: true |
| Using prune --all without a filter | Volumes of stopped services vanish | Filter by label and check docker volume ls first |
| Treating the volume as the backup | Disk loss or rm means data loss | pg_dump or archive to S3 on a schedule |

---

## 10. Interview Questions on This Topic

Expect these in any interview that touches containers running stateful services.

| Question | What a strong answer includes |
|---|---|
| Named vs anonymous volume? | Same storage; name allows reattach, safer prune rules |
| -v or --mount? | Same result; --mount is explicit and recommended; leading slash means bind mount |
| What happens if the volume name has a typo? | Docker creates a new empty volume silently |
| How do volumes behave in Compose? | Project prefix, external, down -v deletes declared volumes |
| How do you back up a named volume? | Throwaway container with tar, or app level dumps like pg_dump |

#### A weak answer and a strong one

> A named volume is a volume with a name. You create it with docker volume create.

> A named volume is the same Docker managed storage as an anonymous one, but the name lets any new container reattach to the data, and plain prune leaves it alone. I attach it with --mount for clarity, label it, and in Compose I mark database volumes external so down -v cannot delete them. We once had 41 anonymous Postgres volumes and an empty database after an upgrade; moving to orders-pgdata made upgrades a one minute job.

The strong answer covers behaviour, safety and a real operational story.

---

## 11. Try This Today

Free, about 20 minutes, with Docker Desktop or a free tier Linux VM.

- **Create:** run `docker volume create --label lab=yes practice-pg`.
- **Use it:** start `postgres:16` with `--mount type=volume,source=practice-pg,target=/var/lib/postgresql/data`, create a table and insert a row with `docker exec -it` and `psql`.
- **Replace the container:** remove it with `docker rm -f`, start a new one with the same mount and confirm the row is still there.
- **Try the typo:** start one with `practise-pg` and see the new empty volume in `docker volume ls`.
- **Clean up:** remove both containers, then run `docker volume prune --all --filter label=lab=yes`.

---

## 12. Key Takeaways

- A named volume is Docker managed storage with a name you choose, so new containers reattach to the same data.
- Attach with -v name:/path or the clearer --mount type=volume; a typo silently creates a new empty volume.
- An empty volume is seeded from the image once; after that, the volume's content always wins.
- In Compose, volumes get a project prefix unless named, and external volumes survive docker compose down -v.
- Plain docker volume prune skips named volumes; --all does not, so filter by label.
- Next up is **Anonymous Volumes**, which explains where those random 64 character volumes come from and how to stop them piling up.
