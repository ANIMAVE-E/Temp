# RPO

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-rpo

Rehan was the only SRE at an online pharmacy in Indore that delivered medicines to about 9,000 customers a day. Orders, prescriptions and payments lived in one PostgreSQL 16 database on an EC2 instance in Mumbai. A cron job ran `pg_dump` every night at 2 AM and copied the file to S3. The architecture document said, in a neat table, **RPO: 15 minutes**.

On a Tuesday at 5:50 PM, a cleanup script meant for the staging database ran against production and wiped the orders table. The team restored the 2 AM dump within an hour. Then the real pain started. Every order placed in the 15 hours and 50 minutes since that dump was gone: about 6,200 orders worth roughly ₹41 lakh. For three days the support team rebuilt them by hand from payment gateway reports and pharmacist notes. The 15 minute RPO had never been more than a number in a table. The real RPO was up to 24 hours.

![Map of this topic. A black header node reads RPO and points to six parts. What RPO means, data you can afford to lose. Setting the number, data tiers and cost. Techniques, from dumps to sync replicas. WAL archiving, point in time recovery. Watching it live, archive age and replica lag. And interview questions, what they really ask.](../images/sre-rpo/1796026731230-593650296.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RPO Actually Means

> 💡 **In one line**
> 
> RPO, recovery point objective, is the maximum amount of data, measured as time before a disruption, that the business can afford to lose, agreed in advance and used to decide how often data must be copied somewhere safe.

RTO, from the previous topic, looks forward from the disaster: how long until users are served again. RPO looks backward: how far back in time is the newest copy of the data you can recover. If the newest safe copy is from 10 minutes before the failure, you lose 10 minutes of writes.

- **RPO:** how much data you can lose, as time. A target per system, set by the business.
- **RTO:** how long you can be down. Also a target, set in advance.
- **Actual data loss:** what really happened in an incident or drill. Compare it with the RPO.

RPO only matters for systems that store state: databases, object storage, queues and file shares. A stateless web tier has no RPO; you just rebuild it.

---

## 2. Setting the Number: Data Tiers

Not all data deserves the same protection. A lost order is lost money and an angry customer. A lost analytics event is a slightly wrong chart. Teams group data into tiers and pay for protection where it hurts most.

| Data | Example | Typical RPO | Typical technique |
|---|---|---|---|
| Money and orders | Payments, orders, ledgers | Zero to 1 minute | Synchronous replica or WAL archiving |
| Customer records | Profiles, prescriptions, KYC files | 5 to 15 minutes | WAL archiving, versioned object storage |
| Internal tools | Admin notes, ticket comments | 1 to 4 hours | Hourly snapshots |
| Derived data | Analytics, search indexes, caches | 24 hours or rebuild | Nightly backup or rebuild from source |

These are starting points, not rules. Ask the data owners: if we lost the last N minutes of this data, what would it cost and how would we rebuild it? Regulators can also set a floor.

Rehan put the orders and prescriptions database in the top tier with an RPO of 5 minutes, and accepted 24 hours for the analytics copy, which could be rebuilt from orders anyway.

---

## 3. How Backup Frequency Sets Your Real RPO

Your real RPO is the gap between the newest recoverable copy and the moment of failure, in the worst case. With a nightly dump, a failure just before the next dump loses almost a full day.

![Two rows showing how data is lost. Top row from left to right: last good copy, the nightly dump at 02:00. Writes keep coming, orders all day. Disaster at 17:50, the orders table is wiped, in yellow. An arrow drops to the second row: restore the dump, data back to 02:00. Then a black node: the lost window, 15 hours 50 minutes.](../images/sre-rpo/1796026732007-864456299.png)

*Everything written between the last good copy and the failure is lost.*

```plaintext
Worst case data loss = time between copies + time to finish and ship one copy

Nightly pg_dump at 02:00, takes 25 min:   up to 24 h 25 min
Hourly EBS snapshot:                      up to about 1 h
WAL archiving with archive_timeout = 60: up to about 1 min plus upload time
Synchronous replica:                      zero for committed transactions
```

*Rough worst case loss for each approach. A copy only counts once it has finished and left the machine.*

Two details catch teams out. A copy only counts once it is complete and stored away from the failing system. And the clock runs from the last *good* copy: if last night's dump silently failed, you lose two days, not one.

---

## 4. Techniques and the RPO They Buy

Each step down this ladder shrinks the RPO and adds cost or complexity.

![Two rows showing a ladder of techniques. Top row: nightly dump, RPO up to 24 hours. Then hourly snapshots, RPO up to 1 hour. An arrow drops to the second row: WAL archiving, RPO about 1 minute, in yellow. Then a black node: synchronous replica, RPO near zero.](../images/sre-rpo/1796026732733-492505336.png)

*Pick the cheapest technique that still meets the RPO, and remember that one technique rarely covers every kind of disaster.*

| Technique | RPO it gives | Protects against | Does not protect against |
|---|---|---|---|
| Nightly logical dump | Up to 24 hours | Most failures, slowly | Losing a whole day of writes |
| Volume snapshots | Snapshot interval | Disk and instance loss | Anything written since the last snapshot |
| WAL archiving and PITR | About a minute | Disk loss, bad deletes, bad migrations | Very fast regional failover on its own |
| Async streaming replica | Seconds of lag | Instance and zone loss | Bad deletes, which replicate instantly |
| Synchronous replica | Zero for committed data | Instance loss | Bad deletes, and it adds write latency |

> **Note**
> 
> Replicas copy mistakes as faithfully as good data. A DELETE without a WHERE clause reaches the replica in milliseconds. Only point in time recovery protects against that, so most teams need both: a replica for hardware loss and PITR for human error.

---

## 5. Point in Time Recovery With WAL Archiving

PostgreSQL writes every change to its write ahead log, the WAL, before changing data files. If you keep a full base backup plus every WAL file since, you can replay changes up to any second you choose. Rehan used pgBackRest, a widely used open source backup tool for PostgreSQL, to push WAL files to S3 as they fill.

```plaintext
wal_level = replica
archive_mode = on
archive_command = 'pgbackrest --stanza=orders archive-push %p'
archive_timeout = 60
```

*Lines added to postgresql.conf. Changing archive_mode needs a PostgreSQL restart.*

- **wal_level = replica:** enough WAL detail for archiving and replicas, and the default today.
- **archive_mode = on:** hands every completed WAL segment to the archive command.
- **archive_command:** runs for each segment; `%p` becomes the file path.
- **archive_timeout = 60:** forces a new WAL segment at least every 60 seconds, so quiet periods do not leave changes unarchived. This keeps the RPO near one minute.

```plaintext
[global]
repo1-type=s3
repo1-s3-bucket=pharmacy-db-backups
repo1-s3-endpoint=s3.ap-south-1.amazonaws.com
repo1-s3-region=ap-south-1
repo1-s3-key-type=auto
repo1-path=/pgbackrest
repo1-retention-full=2
compress-type=zst
archive-async=y
start-fast=y

[orders]
pg1-path=/var/lib/postgresql/16/main
```

*/etc/pgbackrest/pgbackrest.conf. key-type auto uses the EC2 instance role, so no access keys live on the server.*

```bash
sudo -u postgres pgbackrest --stanza=orders stanza-create
sudo -u postgres pgbackrest --stanza=orders check
sudo -u postgres pgbackrest --stanza=orders --type=full backup
sudo -u postgres pgbackrest --stanza=orders info
```

*Create the repository, check archiving end to end, take a full backup and list what is stored.*

```plaintext
stanza: orders
    status: ok
    cipher: none

    db (current)
        wal archive min/max (16): 000000010000001200000040/0000000100000012000000B7

        full backup: 20261020-013001F
            timestamp start/stop: 2026-10-20 01:30:01+05:30 / 2026-10-20 01:52:44+05:30
            wal start/stop: 000000010000001200000040 / 000000010000001200000041
            database size: 42.6GB, database backup size: 42.6GB
            repo1: backup set size: 9.8GB, backup size: 9.8GB
```

*Output on Rehan's server a few hours after the first full backup; your names and sizes will differ.*

Restoring to a moment just before a mistake is one command on a stopped PostgreSQL server:

```bash
sudo systemctl stop postgresql
sudo -u postgres pgbackrest --stanza=orders --delta --type=time "--target=2026-10-14 17:49:00+05:30" --target-action=promote restore
sudo systemctl start postgresql
```

*`--type=time` with `--target` replays WAL up to that second. `--delta` reuses files already on disk to save time. `--target-action=promote` opens the database for writes once it reaches the target.*

Managed databases do this for you. Amazon RDS automated backups restore to any second in the retention period, usually up to about the last five minutes, with `aws rds restore-db-instance-to-point-in-time`. Azure Database for PostgreSQL and Cloud SQL offer point in time restore too.

---

## 6. Replication Lag Is Your Live RPO

For losing a whole server or region, Rehan also added an asynchronous streaming replica in Hyderabad, ap-south-2. Asynchronous means the primary does not wait for the replica, so anything the replica has not received yet is lost if the primary disappears. The lag at that moment is your actual data loss.

```bash
sudo -u postgres psql -c "SELECT now() - pg_last_xact_replay_timestamp() AS replica_lag;"
```

*Run on the replica. It shows how long ago the last replayed transaction was committed on the primary.*

```plaintext
  replica_lag
-----------------
 00:00:00.84312
(1 row)
```

*Output on the Hyderabad replica on a busy afternoon. On a quiet database it grows even when nothing is wrong.*

A synchronous replica, set with `synchronous_standby_names` on the primary, makes each commit wait until the replica confirms it. That gives zero loss for committed data, but every write now pays the network round trip. Between Mumbai and Hyderabad that adds several milliseconds or more to each commit, which is why most teams keep cross region replicas asynchronous and use synchronous replication only between nearby zones.

---

## 7. Watching the RPO, Not Hoping

Backups that worked in October can quietly stop in November. Rehan exported the age of the last archived WAL file as a metric, using the node exporter textfile collector.

```bash
#!/usr/bin/env bash
set -euo pipefail

out="/var/lib/node_exporter/textfile/wal_archive.prom"
query="SELECT COALESCE(EXTRACT(EPOCH FROM now() - last_archived_time)::int, -1), failed_count FROM pg_stat_archiver;"

read -r age failed < <(psql -U postgres -At -F ' ' -c "$query")

printf 'pg_wal_archive_age_seconds %s\npg_wal_archive_failed_total %s\n' "$age" "$failed" > "${out}.tmp"
mv "${out}.tmp" "$out"
```

*wal_archive_metrics.sh, run every minute by a systemd timer as the postgres user. The rename stops Prometheus reading half a file.*

```yaml
groups:
  - name: rpo
    rules:
      - alert: WalArchiveStale
        expr: pg_wal_archive_age_seconds{instance="orders-db-1"} > 300
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "Last WAL archive is {{ $value }}s old, the 5 minute RPO is at risk"
      - alert: WalArchiveFailing
        expr: increase(pg_wal_archive_failed_total{instance="orders-db-1"}[10m]) > 0
        labels:
          severity: ticket
        annotations:
          summary: "WAL archiving failed at least once in the last 10 minutes"
      - alert: ReplicaLagHigh
        expr: pg_replication_lag_seconds{instance="orders-db-hyd"} > 60
        for: 10m
        labels:
          severity: ticket
        annotations:
          summary: "Hyderabad replica is {{ $value }}s behind"
```

*rpo-alerts.yml, a Prometheus alerting rules file. pg_replication_lag_seconds comes from postgres_exporter running next to the replica.*

With `archive_timeout = 60`, archive age should stay near a minute. Five minutes means archiving has stopped.

---

## 8. Rehan's Recovery, Done Properly

In February the same kind of accident happened. A data fix meant for 40 rows ran without a `WHERE` clause at 4:12 PM and set the delivery address of every open order to one customer's address. This time it went differently.

1. **Stop the damage:** the order dispatch job was paused within 3 minutes so no wrong deliveries went out.
2. **Pick the point:** the database log showed the bad UPDATE committed at 16:12:07, so the target was 16:12:00.
3. **Restore to the side:** pgBackRest restored a spare instance to 16:12:00 in 26 minutes.
4. **Copy back only what broke:** correct addresses for the 3,140 open orders went from the restored copy to production.
5. **Keep new work:** orders placed after 16:12 stayed untouched on production.
6. **Record it:** zero orders lost against a 5 minute RPO.

> 💡 **What changed**
> 
> The tools were not exotic: WAL archiving, a replica and two alerts. The RPO stopped being a line in a document and became something designed, monitored every minute and proven in a monthly restore drill. A bad query cost 40 minutes of work instead of three days and ₹41 lakh of rebuilding.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a replica copies bad deletes instantly; you also need point in time recovery.
- Reality: your real RPO is the gap since the last good, complete, off machine copy.
- Reality: different data deserves different RPOs, and paying zero RPO for everything wastes money.
- Reality: a backup is only proven when you have restored it and checked the data.

**❌ Cons**

- Myth: we have a replica, so we cannot lose data.
- Myth: we take backups every night, so our RPO is whatever the document says.
- Myth: every system should have an RPO of zero.
- Myth: if the backup job exits with code 0, the backup is good.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing an RPO without checking the schedule | The document says 15 minutes, reality is 24 hours | Derive the RPO from the actual copy frequency |
| Keeping backups on the same disk or account | The disaster takes the backups with it | Ship copies to another account or region |
| No alert on backup or archive age | Archiving stops silently for weeks | Export archive age and page on it |
| Never restoring | The first restore attempt happens during the real incident | Run a timed restore drill every month |
| Restoring over production to undo a mistake | Good writes made after the mistake are lost | Restore to a side instance and copy back only what broke |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between RPO and RTO? | RPO is data loss measured back from the failure, RTO is downtime measured forward |
| How do you get an RPO of a few minutes on PostgreSQL? | Base backups plus continuous WAL archiving, archive_timeout, PITR |
| Does a read replica give you zero RPO? | No, async lag is lost, and replicas copy logical mistakes |
| How would you prove your RPO? | Monitor archive age and replica lag, run timed restore drills |
| Someone dropped a table an hour ago. What do you do? | Restore to a point just before, on a side instance, and copy the table back |

#### A weak answer and a strong one

> RPO is how much data we can lose. We keep it low by taking backups regularly and having a replica.

> RPO is the maximum data loss we accept, measured as time before the failure, and it should come from what that data costs to lose. For our orders database it is 5 minutes, so we run pgBackRest WAL archiving to S3 with archive_timeout at 60 seconds, plus an async replica in another region. A replica alone is not enough because it copies bad deletes. We alert when the last archived WAL is older than 5 minutes and restore to a side instance every month to prove it.

The strong answer names a number with a reason, admits the limit of replicas and shows how the RPO is checked.

---

## 11. Try This Today

You can see WAL archiving working on your laptop in about 15 minutes with Docker, for free.

```bash
docker run -d --name rpo-lab -e POSTGRES_PASSWORD=lab postgres:17 \
  -c archive_mode=on -c "archive_command=cp %p /tmp/%f" -c archive_timeout=60
docker exec rpo-lab psql -U postgres -c "CREATE TABLE orders (id serial PRIMARY KEY, placed_at timestamptz DEFAULT now());"
docker exec rpo-lab psql -U postgres -c "INSERT INTO orders DEFAULT VALUES;"
docker exec rpo-lab psql -U postgres -c "SELECT archived_count, last_archived_wal, last_archived_time, failed_count FROM pg_stat_archiver;"
```

- **Watch the clock:** run the last command again after two minutes and see `archived_count` rise. That is `archive_timeout` at work.
- **Break it:** set `archive_command` to `false` with `ALTER SYSTEM` and `SELECT pg_reload_conf();`, insert a row, and watch `failed_count` grow.
- **Clean up:** `docker rm -f rpo-lab` when you are done.

---

## 12. Key Takeaways

- RPO is the maximum data loss you accept, measured as time before the failure, set per system by what the data is worth.
- Your real RPO is the gap since the last complete, off machine copy, in the worst case, not what the document says.
- WAL archiving with point in time recovery gets a database to an RPO of about a minute and protects against human mistakes.
- Replicas cover hardware and region loss, but they copy bad deletes, so pair them with PITR.
- Monitor archive age and replica lag, and prove the RPO with regular timed restores.
- Next up is **SLI**, which starts the Service Level Objectives module by showing how to measure reliability the way users actually feel it.
