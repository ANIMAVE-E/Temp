# Data Persistence

*Docker › Docker Volumes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-data-persistence

Harsh ran tech for a D2C brand in Jaipur that sold handloom sarees online. Everything lived on one AWS EC2 instance: a Node.js shop app and MySQL 8.4, both in Docker Compose. It had worked for six weeks, through about 3,400 orders worth roughly ₹18 lakh. One evening Harsh changed an environment variable, ran `docker compose down` and then `docker compose up -d`, and opened the admin panel. Zero orders. Zero customers. The shop showed the setup wizard as if it had just been installed.

The support phone started ringing within ten minutes, because customers who logged in to track parcels found no account. The Compose file clearly had a volume: `dbdata:/data`. So why was the data gone? The answer took Harsh 25 panicked minutes to find, and it taught the most important lesson about Docker storage. A volume only protects the data written under the exact path where it is mounted. MySQL never wrote a single byte to `/data`.

![Map of this topic. A black header node labelled Data Persistence points to six parts. What persists, it depends on the path. The right mount path, read the image docs. Finding stray writes, with docker diff. Backups, dump, copy and restore test. Host failure, local volumes die too. Harsh's empty shop, 3,400 orders missing.](../images/docker-data-persistence/1796028461167-979235775.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Data Persistence Means in Docker

> 💡 **In one line**
> 
> Data persistence in Docker means the files your app writes survive container removal, recreation and image upgrades, which happens only when the app writes them under a path backed by a volume or bind mount, and survives host failure only when you also keep copies somewhere else.

Containers are designed to be thrown away. Every container gets a thin writable layer on top of its image, and that layer is deleted with the container. Compose recreates containers when you change config, pull a new image or run `down` and `up`. If your data lives in the writable layer, each of those normal actions deletes it.

So the real question is never "is this container persistent?" It is "for every path my app writes to, what backs that path?"

![Decision diagram from top to bottom. A black node says the app writes a file and asks where it lands. Three branches. In yellow, under a volume or bind mount such as /var/lib/mysql, which survives rm and upgrades until the disk dies. In white, under a tmpfs mount such as /tmp/cache in RAM, which is gone when the container stops and never touches disk. In grey, anywhere else such as /app/uploads in the writable layer, which is gone with docker rm and every recreate.](../images/docker-data-persistence/1796028461923-27932499.png)

*Persistence is decided per path, not per container.*

---

## 2. What Survives Which Event

| Event | Writable layer | Named volume | Bind mount | tmpfs |
|---|---|---|---|---|
| docker restart or stop and start | Survives | Survives | Survives | Lost |
| docker rm, then a new container | Lost | Survives | Survives | Lost |
| Compose recreate after a config or image change | Lost | Survives | Survives | Lost |
| docker compose down -v | Lost | Lost if declared in the file | Survives | Lost |
| VM terminated or disk fails | Lost | Lost | Lost | Lost |

Two rows deserve attention. The middle row is why stopping and starting a container in testing can fool you: data seems to persist until the first real recreate. The last row is why volumes alone are not a backup strategy. A local volume lives on the same disk as everything else.

---

## 3. The Mount Path Must Match Where the App Writes

Harsh's Compose file looked fine at a glance.

```yaml
services:
  db:
    image: mysql:8.4
    env_file: db.env
    volumes:
      - dbdata:/data
volumes:
  dbdata:
```

*The broken version. MySQL stores its data in /var/lib/mysql, so the volume at /data stayed empty.*

The `dbdata` volume was real and healthy. It was also completely empty. MySQL's data directory is `/var/lib/mysql`. The official image declares `VOLUME /var/lib/mysql`, so Docker had silently given that path an *anonymous* volume. When `docker compose down` removed the container, the next `up` created a new container with a brand new anonymous volume. MySQL found an empty directory and initialised a fresh database.

- **MySQL and MariaDB:** `/var/lib/mysql`
- **PostgreSQL 17 and older images:** `/var/lib/postgresql/data`. From the 18 image onwards the image keeps data in a version specific folder and its docs recommend mounting `/var/lib/postgresql`.
- **MongoDB:** `/data/db`
- **Redis:** `/data`, and only if persistence such as AOF or RDB snapshots is turned on

> **Note**
> 
> Never guess a data path. Read the image's page on Docker Hub, or run `docker image inspect -f '{{json .Config.Volumes}}' mysql:8.4`, which prints {"/var/lib/mysql":{}}. A declared VOLUME is a strong hint of where the important data lives.

---

## 4. Finding Writes That Are Not Persisted

The database was not Harsh's only gap. `docker diff` lists every file a container added (A), changed (C) or deleted (D) in its writable layer. Anything important in that list is not persisted.

```bash
docker diff shop-app-1
```

```plaintext
C /app
A /app/uploads
A /app/uploads/invoices
A /app/uploads/invoices/INV-10231.pdf
A /app/uploads/invoices/INV-10232.pdf
C /tmp
A /tmp/sess-4f1c9a
```

That output is from the shop container on the EC2 host; your paths will differ. Every GST invoice PDF the shop generated was in the writable layer. Paths under volumes or bind mounts never appear in `docker diff`, which makes it the quickest audit you can run on any container.

```bash
docker inspect -f '{{range .Mounts}}{{.Type}} {{.Name}} -> {{.Destination}}{{println}}{{end}}' shop-db-1
```

*Shows what actually backs each mounted path in the database container.*

```plaintext
volume shop_dbdata -> /data
volume 5e0b7a1c94d2f38e6a0c7b9d2e4f1a3c5b7d9e0f2a4c6e8b1d3f5a7c9e2b4d6f -> /var/lib/mysql
```

There it was in one line: a named volume on the wrong path, and an anonymous volume holding the real data.

---

## 5. Harsh's Data, Recovered

The old anonymous volume had not been deleted. `docker compose down` removes containers and networks but keeps volumes, so the six weeks of orders were sitting in a dangling volume.

```bash
docker volume ls --filter dangling=true --format '{{.Name}}' | xargs docker volume inspect --format '{{.CreatedAt}}  {{.Name}}'
```

*Lists dangling volumes with their creation time. The oldest was created on the day the shop launched.*

```plaintext
2026-10-14T05:31:22Z  91c7d3e5a2b04f6e8c1a3d5b7f9e2c4a6b8d0f1e3a5c7b9d2f4e6a8c0b1d3e5f
2026-11-28T14:02:09Z  5e0b7a1c94d2f38e6a0c7b9d2e4f1a3c5b7d9e0f2a4c6e8b1d3f5a7c9e2b4d6f
```

1. **Stop writes:** `docker compose stop db app` so nothing touches the data while it is copied.
2. **Rescue the invoices:** `docker cp` the PDFs out of the stopped app container before it is ever recreated.
3. **Fix the Compose file:** mount `mysql-data` at `/var/lib/mysql` and add an `uploads` volume.
4. **Create without starting:** `docker compose create` makes the new containers and the empty named volumes.
5. **Copy the data in:** use a throwaway alpine container to copy the old volume and the PDFs, keeping owners and permissions.
6. **Start and check:** `docker compose up -d`, then count orders in MySQL.

```bash
docker compose stop db app
docker cp shop-app-1:/app/uploads ./uploads-rescue
docker compose create db app
docker run --rm \
  -v 91c7d3e5a2b04f6e8c1a3d5b7f9e2c4a6b8d0f1e3a5c7b9d2f4e6a8c0b1d3e5f:/from:ro \
  -v shop_mysql-data:/to \
  alpine:3.20 sh -c 'cp -a /from/. /to/'
docker run --rm -v "$PWD/uploads-rescue":/from:ro -v shop_uploads:/to alpine:3.20 sh -c 'cp -a /from/. /to/'
docker compose up -d
```

*Run after editing compose.yaml. cp -a keeps ownership, so MySQL's files stay owned by the mysql user inside the image.*

```yaml
name: shop
services:
  db:
    image: mysql:8.4
    env_file: db.env
    restart: unless-stopped
    volumes:
      - mysql-data:/var/lib/mysql
  app:
    build: .
    env_file: app.env
    restart: unless-stopped
    ports:
      - "80:3000"
    volumes:
      - uploads:/app/uploads
    depends_on:
      - db
volumes:
  mysql-data:
  uploads:
```

*The fixed compose.yaml. With name: shop, Compose names the volumes shop_mysql-data and shop_uploads.*

Forty minutes after the empty admin panel appeared, all 3,400 orders were back. Harsh got lucky. If anyone had run `docker volume prune` that evening, the orders would have been gone for good.

---

## 6. Volumes Are Not Backups

A volume protects data from container churn. It does nothing if the EC2 instance is terminated, the disk fails or someone runs `DROP TABLE`. For that you need copies, stored somewhere else, that you have actually restored once.

![Backup pipeline in two rows. First row from left to right: nightly mysqldump, consistent with a single transaction. gzip on the host into /var/backups/shop. Copy off the VM to an S3 bucket kept for 30 days, shown in yellow. Second row: a weekly restore test, shown in yellow, loads the dump into a scratch database. In black, the result is a backup you can trust because row counts match.](../images/docker-data-persistence/1796028462760-665961187.png)

*A backup that has never been restored is only a hope.*

| Method | How | Good for | Watch out for |
|---|---|---|---|
| Logical dump | mysqldump or pg_dump | Databases while running | Slower to restore on large data |
| Volume file copy | tar the volume from a helper container | Uploads, files, stopped databases | Copying a running database can corrupt it |
| Disk snapshot | EBS snapshots, Data Lifecycle Manager | Whole server recovery | Crash consistent only unless writes are paused |
| Managed service | Amazon RDS automated backups | Teams without a DBA | Costs more than one VM |

```bash
#!/usr/bin/env bash
set -euo pipefail

cd /opt/shop
stamp="$(date +%F-%H%M)"
dir=/var/backups/shop
mkdir -p "$dir"

docker compose exec -T db sh -c "exec mysqldump --single-transaction --routines --triggers -uroot -p\"\$MYSQL_ROOT_PASSWORD\" shop" \
  | gzip > "$dir/shop-$stamp.sql.gz"

docker run --rm -v shop_uploads:/data:ro -v "$dir":/backup alpine:3.20 \
  tar czf "/backup/uploads-$stamp.tgz" -C /data .

aws s3 cp "$dir/" s3://shop-db-backups-jaipur/daily/ --recursive --exclude '*' --include "*-$stamp.*" --only-show-errors
find "$dir" -type f -mtime +7 -delete
```

*backup.sh, run nightly at 2 AM by cron. --single-transaction gives a consistent InnoDB dump without locking tables, and pipefail makes a failed dump fail the script.*

```plaintext
$ ls -lh /var/backups/shop
-rw-r--r-- 1 root root 9.8M Nov 30 02:00 shop-2026-11-30-0200.sql.gz
-rw-r--r-- 1 root root 412M Nov 30 02:01 uploads-2026-11-30-0200.tgz
```

The S3 bucket has a lifecycle rule that expires objects after 30 days. The instance uses an IAM role with permission to write only to that bucket, so no access keys sit on the server.

---

## 7. Common Myths

**✅ Pros**

- Reality: only paths backed by a mount persist; the rest of the container is temporary.
- Reality: a volume on the wrong path is empty, and the app writes elsewhere.
- Reality: local volumes share the VM's disk, so copies must live somewhere else.
- Reality: stop and start keeps the writable layer, which hides the problem until a recreate.

**❌ Cons**

- Myth: if a Compose file has a volume, the service's data is safe.
- Myth: any volume in the service protects the database.
- Myth: named volumes are a backup.
- Myth: if data survives a restart, it is persisted.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mounting a volume on a guessed path | Database writes to an anonymous volume or the layer | Check the image docs and its declared VOLUME |
| Testing persistence with restart only | The writable layer survives, so the bug hides | Test with docker compose down then up |
| Storing uploads inside the app folder | User files vanish on every deploy | Mount a volume or use object storage like S3 |
| tar of a running database volume | Backup restores as a corrupt database | Use mysqldump or pg_dump, or stop the database first |
| Backups on the same VM | Disk loss takes data and backups together | Copy backups to S3 or another region |
| Never testing a restore | The backup is broken on the day you need it | Restore into a scratch database every week |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Is data in a container persistent? | Writable layer is lost on rm; only mounted paths persist |
| How do you check if a container writes outside volumes? | docker diff, and docker inspect for Mounts |
| App data vanished after compose down and up. Why? | Wrong mount path, data in an anonymous volume or the layer |
| Volume or backup, what is the difference? | Volumes survive container churn; backups survive disk loss and mistakes |
| How do you back up a database in Docker? | Logical dump with exec, copy off host, regular restore tests |

#### A weak answer and a strong one

> To persist data in Docker you use a volume, then the data is saved.

> Only paths backed by a volume or bind mount survive container removal, so I mount the exact directory the app writes to, like /var/lib/mysql, and audit with docker diff. I test persistence with down and up, not restart. Volumes still live on one disk, so I take nightly mysqldump backups, copy them to S3 and restore them weekly to prove they work.

The strong answer goes from the mechanism to the audit to the backup plan, which is exactly the order an incident follows.

---

## 10. Try This Today

About 20 minutes on Docker Desktop or a free tier Linux VM.

- **Break it:** run `docker run -d --name db -e MYSQL_ROOT_PASSWORD=pass -v wrongpath:/data mysql:8.4`, create a database, remove the container and start a new one. The database is gone.
- **Investigate:** run `docker volume ls --filter dangling=true` and find the anonymous volume that still holds it.
- **Fix it:** start again with `-v lab-mysql:/var/lib/mysql`, create the database, then remove and recreate the container. It survives.
- **Audit:** run `docker diff` on any container you use and look for files that should not be there.
- **Back up and restore:** dump with `docker exec` and mysqldump, drop the database, and restore it from the dump.

---

## 11. Key Takeaways

- Only paths backed by a volume or bind mount survive docker rm, recreates and image upgrades.
- The mount must sit on the exact path the app writes to; read the image docs and its VOLUME.
- docker diff shows every write that lands in the temporary writable layer.
- Volumes protect against container churn, not disk loss; keep tested backups off the host.
- Next up is **Volume vs Bind Mount**, which compares the two side by side so you can pick the right one for databases, code and config.
