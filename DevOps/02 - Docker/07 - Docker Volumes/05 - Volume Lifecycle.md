# Volume Lifecycle

*Docker › Docker Volumes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-volume-lifecycle

Esha was a platform engineer at a logistics company in Gurugram. The QA team of 14 used one shared staging server, a 200 GB cloud VM running about a dozen Docker Compose projects: the shipment tracker, the driver app API, a fake payments service and several half finished experiments. On a Monday morning the disk alert fired at 91%.

Nobody wanted to clean it. The week before, someone had run `docker compose down -v` to "reset" the tracker, and it wiped the Postgres volume holding three weeks of hand built QA test data. The testers lost two days rebuilding it. Now `docker volume ls` showed 186 volumes, most with random 64 character names, a few with names like `tracker_pgdata` and `test2`. Which ones were safe to delete? Esha realised the team did not have a disk problem. It had a lifecycle problem: nobody knew when a volume is born, what keeps it alive and what kills it.

![Map of this topic. A black header node labelled Volume Lifecycle points to six parts. Birth, three ways to create. First mount, an empty volume gets prefilled. In use and dangling, attached or waiting. Death, by rm, prune or down -v. Labels and filters, know what you own. Esha's staging server, 186 volumes at 91% disk.](../images/docker-volume-lifecycle/1796028296987-198461323.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Volume Lifecycle Is

> 💡 **In one line**
> 
> The volume lifecycle is the path every Docker volume follows: it is created, filled on its first mount, linked to one or more containers, left dangling when they go, and finally removed, and only that last step ever destroys the data.

A volume lives independently of any container. Stopping, restarting or even removing a container does not end a volume's life. That independence is the whole point of volumes, and it is also why they pile up. Docker never guesses that you are finished with your data. Something or someone must remove it on purpose.

![Lifecycle in two rows. First row from left to right: Created, by volume create, -v or compose. First mount, shown in yellow, where an empty volume gets prefilled with the image's files. In use, a container links it. When the last container is removed, the flow continues on the second row: Dangling, shown in yellow, where no container links the volume and it can still be mounted again and reused. Dangling leads to Removed, shown in black, where the data is gone for good.](../images/docker-volume-lifecycle/1796028298349-947716593.png)

*Every stage except the last one can be reversed. Removal cannot.*

> Containers are cattle. Volumes are the farm records. You can replace the cattle every day, but you burn the records only on purpose.

---

## 2. Birth: Three Ways a Volume Is Created

```bash
docker volume create --label env=staging --label owner=qa qa-pgdata
docker run -d --name cache -v cache-data:/data redis:7.4
docker run -d --name scratch -v /work alpine:3.20 sleep 3600
```

*Explicit, implicit by name, and anonymous. On the staging server the first command prints the volume name, qa-pgdata.*

- **Explicit:** `docker volume create` makes it up front. This is the only way to add labels, a driver or driver options before any container exists.
- **Implicit by name:** `-v cache-data:/data` creates `cache-data` if it does not exist and reuses it if it does. A typo in the name quietly creates a second, empty volume.
- **Anonymous:** `-v /work`, or a `VOLUME` line in the image, creates a volume with a random 64 character name.

Docker Compose creates volumes too. A volume called `pgdata` in a project named `tracker` becomes `tracker_pgdata`, and Compose adds labels such as `com.docker.compose.project=tracker`. That prefix is how Esha later worked out which project owned what.

```bash
docker volume inspect qa-pgdata
```

```plaintext
[
    {
        "CreatedAt": "2026-11-30T09:12:44Z",
        "Driver": "local",
        "Labels": {
            "env": "staging",
            "owner": "qa"
        },
        "Mountpoint": "/var/lib/docker/volumes/qa-pgdata/_data",
        "Name": "qa-pgdata",
        "Options": null,
        "Scope": "local"
    }
]
```

---

## 3. First Mount: Why a New Volume Is Not Empty

The first time an empty volume is mounted at a path where the image already has files, Docker copies those files into the volume before the container starts. That is how the postgres image hands its data folder, with the right owner and permissions, to a brand new volume.

This copy happens only once, and only while the volume is empty. If the volume already has data, the image's files at that path are hidden and the volume wins. So upgrading an image does not refresh files inside an existing volume, which surprises people who keep config or static assets in one.

```bash
docker run --rm --mount type=volume,source=empty-vol,target=/usr/share/nginx/html,volume-nocopy nginx:1.27 ls /usr/share/nginx/html
docker run --rm -v filled-vol:/usr/share/nginx/html nginx:1.27 ls /usr/share/nginx/html
```

*volume-nocopy turns the prefill off. Bind mounts never get this copy at all.*

```plaintext
50x.html
index.html
```

The first command prints nothing because the copy was skipped. The second shows the two files nginx ships, now living in `filled-vol`.

---

## 4. In Use, Stopped and Dangling

A volume is *in use* while any container, running or stopped, references it. A stopped container still holds its volumes. Only when the last container that references a volume is removed does the volume become *dangling*.

```bash
docker ps -a --filter volume=tracker_pgdata --format '{{.Names}}  {{.Status}}'
docker volume ls --filter dangling=true --quiet | wc -l
docker system df
```

*Who uses this volume, how many volumes nobody uses, and how much space they hold.*

```plaintext
tracker-db-1  Exited (0) 3 days ago
171
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          41        12        18.6GB    11.2GB (60%)
Containers      15        9         212MB     38MB (17%)
Local Volumes   186       15        63.4GB    41.2GB (64%)
Build Cache     0         0         0B        0B
```

That is real output shape from Docker Engine on Ubuntu 24.04; your numbers will differ. Notice the first line: `tracker_pgdata` is still linked to an exited container, so it is not dangling, and prune will not touch it.

> **Note**
> 
> Dangling does not mean garbage. A volume becomes dangling every time you run `docker compose down` without `-v`, and it is reused the next time you run `up`. Dangling just means waiting.

---

## 5. Death: The Commands That Remove Volumes

![Decision diagram from top to bottom. A black node asks which command ran. In yellow, docker volume rm with a name removes that one volume, only if no container uses it. In white, docker volume prune removes unused anonymous volumes only. In grey, docker compose down -v removes the project's volumes too. Below prune, a grey node says adding --all removes unused named ones too.](../images/docker-volume-lifecycle/1796028299708-441405736.png)

*Each command has a different reach. Know it before you press Enter.*

| Command | Removes | Leaves alone |
|---|---|---|
| docker volume rm qa-pgdata | That volume, if no container references it | Everything else; fails if in use |
| docker volume prune | Unused anonymous volumes (Engine 23 and later) | Named volumes, volumes in use |
| docker volume prune --all | All unused volumes, named included | Volumes linked to any container |
| docker rm -v container | That container's anonymous volumes | Its named volumes |
| docker compose down | Containers and networks | All volumes |
| docker compose down -v | Named volumes in the file and anonymous ones | Volumes marked external: true |

```bash
docker volume rm tracker_pgdata
```

*Docker protects volumes that a container still references, even a stopped one.*

```plaintext
Error response from daemon: remove tracker_pgdata: volume is in use - [7c1e9a4b2f60d3a8e5b1c9f0a2d4e6b8c0f1a3d5e7b9c2e4f6a8b0d2c4e6f8a1]
```

Older engines, before version 23, removed unused named volumes with a plain `docker volume prune`. If you maintain servers on old Docker versions, check with `docker version` before trusting the newer behaviour.

---

## 6. Labels: Know What You Own

Names tell you little after six months. Labels tell you who created a volume and why. Esha decided every long lived volume on staging must carry an owner and an environment label.

```bash
docker volume ls --filter label=owner=qa
docker volume ls --filter label=com.docker.compose.project=tracker
docker volume prune --all --force --filter label=com.docker.compose.project=exp
```

*The last line removes only unused volumes of the old exp Compose project, named or anonymous.*

```plaintext
DRIVER    VOLUME NAME
local     qa-pgdata
DRIVER    VOLUME NAME
local     tracker_pgdata
local     tracker_uploads
Deleted Volumes:
exp_kafka_data
exp_ml_cache

Total reclaimed space: 7.9GB
```

For data that must survive any Compose command, create the volume yourself and mark it `external` in the Compose file. Compose will then use it but never create or delete it.

```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password
    volumes:
      - qa-pgdata:/var/lib/postgresql/data
secrets:
  db_password:
    file: ./db_password.txt
volumes:
  qa-pgdata:
    external: true
```

*compose.yaml for the tracker. docker compose down -v cannot remove qa-pgdata now.*

---

## 7. Esha's Staging Server, Cleaned Up Properly

With the lifecycle clear, Esha cleaned the server in about 40 minutes without touching a single volume that mattered.

1. **Measure:** `docker system df` showed 41.2 GB of reclaimable volume space across 171 dangling volumes.
2. **List what is dangling, with owners:** run the report script below and share it in the QA channel.
3. **Protect the important ones:** recreate the QA database on `qa-pgdata` with labels and mark it `external: true`.
4. **Remove the safe group first:** `docker volume prune -f` cleared unused anonymous volumes.
5. **Remove named leftovers by project:** after owners confirmed, `docker volume rm` for each old experiment volume.
6. **Write the rule down:** no `down -v` on staging, and every new volume gets owner and env labels.

```bash
#!/usr/bin/env bash
set -euo pipefail

printf '%-45s %-22s %s\n' "VOLUME" "CREATED" "LABELS"
docker volume ls --filter dangling=true --format '{{.Name}}' | while read -r vol; do
  created="$(docker volume inspect --format '{{.CreatedAt}}' "$vol")"
  labels="$(docker volume inspect --format '{{json .Labels}}' "$vol")"
  printf '%-45s %-22s %s\n' "${vol:0:44}" "${created:0:20}" "$labels"
done
```

*dangling-report.sh lists every dangling volume with its creation time and labels, so owners can say keep or delete.*

```plaintext
VOLUME                                        CREATED                LABELS
0a91c3e7d2b84f6a9c1e5d7b3f2a8c4e6d0b9f1a3c58  2026-09-02T11:40:17Z   {"com.docker.volume.anonymous":""}
exp_kafka_data                                2026-08-14T06:22:51Z   {"com.docker.compose.project":"exp","com.docker.compose.volume":"kafka_data"}
test2                                         2026-07-30T13:05:09Z   null
```

After the cleanup the disk sat at 58%. More importantly, the next time someone typed `down -v` on the tracker by habit, the QA database stayed exactly where it was.

> 💡 **What changed**
> 
> Docker's rules did not change. Esha simply stopped treating volumes as side effects of containers and started managing them as objects with their own birth, owner and death. Labels answered who owns this, and external answered who is allowed to delete it.

---

## 8. Common Myths

**✅ Pros**

- Reality: stopping or removing a container never deletes a named volume.
- Reality: a dangling volume is often just waiting for the next compose up.
- Reality: on Engine 23 and later, plain volume prune skips named volumes.
- Reality: an existing volume keeps its data; a new image does not refresh it.

**❌ Cons**

- Myth: a volume dies when its container is removed.
- Myth: dangling volumes are always safe to delete.
- Myth: docker volume prune wipes every unused volume, named or not.
- Myth: pulling a newer image updates the files inside its volume.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running compose down -v to reset | Wipes the project's database volume | Use down, or mark important volumes external |
| Typo in a -v volume name | A new empty volume appears, app starts with no data | Create volumes explicitly and inspect before use |
| Pruning without looking | Data someone needed disappears | List dangling volumes with labels first |
| Expecting image upgrades to refresh a volume | Old files stay, new ones never appear | Ship such files in the image, not a volume |
| No labels on long lived volumes | Months later nobody knows the owner | Add owner and env labels at creation |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What stages does a volume go through? | Created, first mount prefill, in use, dangling, removed |
| Does docker rm delete volumes? | No; rm -v removes anonymous ones only; named need volume rm |
| What does dangling mean? | No container references it; not the same as unused data |
| What does docker volume prune remove? | Unused anonymous volumes on Engine 23+, --all for named |
| How do you protect a database volume in Compose? | Create it yourself and mark it external: true |

#### A weak answer and a strong one

> A volume is created with docker volume create and deleted with docker volume rm.

> A volume is created explicitly, implicitly by name in -v, or anonymously. On its first mount an empty volume gets the image's files. It stays in use while any container, even a stopped one, references it, then becomes dangling. Only volume rm, prune or compose down -v remove it, and since Engine 23 plain prune skips named volumes. On shared servers I label volumes and mark databases external.

The strong answer covers every stage, names the exact commands and adds an operational habit.

---

## 11. Try This Today

About 15 minutes on Docker Desktop or any free tier Linux VM.

- **Create:** `docker volume create --label owner=me lab`, then `docker volume inspect lab`.
- **Prefill:** `docker run --rm -v lab:/usr/share/nginx/html nginx:1.27 ls /usr/share/nginx/html` and see the nginx files appear.
- **Link and unlink:** start `docker run -d --name w -v lab:/data alpine:3.20 sleep 600`, stop it, try `docker volume rm lab`, read the error, then `docker rm w`.
- **Dangling:** run `docker volume ls --filter dangling=true` and find `lab`.
- **Remove:** run `docker volume prune -f`, confirm `lab` survives, then remove it with `docker volume rm lab`.

---

## 12. Key Takeaways

- A volume is created, prefilled on first mount if empty, used, left dangling, and finally removed.
- Stopped containers still hold their volumes; only removing the last one makes a volume dangling.
- Plain volume prune removes unused anonymous volumes; --all and compose down -v reach named ones.
- Labels and external volumes turn a pile of mystery volumes into data with clear owners.
- Next up is **Data Persistence**, which shows how to make sure the data your app writes really survives restarts, upgrades and host failures.
