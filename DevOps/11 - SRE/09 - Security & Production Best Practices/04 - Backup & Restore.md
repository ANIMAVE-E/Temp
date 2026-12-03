# Backup & Restore

*SRE › Security & Production Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-backup-restore

Anika was the only SRE at an edtech startup in Pune with about 2 lakh students on its platform. On a Tuesday at 4:41 PM, a developer ran a cleanup script that was meant for staging. It ran against production instead, and a single `DELETE` without a proper `WHERE` clause removed 1,82,000 rows from the `students` table. Logins started failing within a minute.

Anika was calm at first. A cron job had been taking a nightly `pg_dump` for eight months. Then Anika opened the backup folder. The last three dumps were 0 bytes, because a database password had been rotated and the cron job had failed silently every night since. The last good dump was 3 days old. Rebuilding the missing data from application logs and payment gateway records took 14 hours, and 2,300 new students had to sign up again. In the postmortem Anika wrote one line in bold: **we had backups, we never had restores**.

![Map of this topic. A black header node, Backup and Restore, points to six parts. The 3-2-1 rule: copies, media and locations. Logical backups with pg_dump and pg_restore. Point in time recovery with a full backup plus WAL. Cloud and Kubernetes backups with RDS, snapshots and Velero. Restore drills that prove the backup works. And interview questions, what they really ask.](../images/sre-backup-restore/1796027075608-679308103.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Backup and Restore Really Means

> 💡 **In one line**
> 
> A backup is a separate, protected copy of your data, and a restore is the tested process that turns that copy back into a working system within your RPO and RTO.

Most teams talk about backups. SREs care about restores. A backup file that nobody has restored is only a hope. The real questions are: how much data can we lose, how fast can we come back, and have we actually done it recently?

Two numbers drive every design decision here. **RPO** (recovery point objective) is how much data you can afford to lose, measured in time. **RTO** (recovery time objective) is how long the service can stay down while you restore. A nightly dump gives an RPO of up to 24 hours. Continuous WAL archiving brings it down to seconds.

> Nobody wants backups. Everybody wants restores.

---

## 2. The 3-2-1 Rule and the Types of Backup

The classic rule is simple: keep **3** copies of your data, on **2** different kinds of storage, with **1** copy in another location. Many teams now add one more idea: at least one copy that cannot be changed or deleted, so ransomware or a stolen admin key cannot wipe it. On AWS, S3 Object Lock gives you that.

![How the 3-2-1 rule looks for one PostgreSQL database. Copy 1 is the production database, PostgreSQL 16 with 38 GB of data. It feeds two yellow paths: a full backup taken by pgBackRest nightly at 1 AM, and a WAL archive that ships every change within seconds. Both land in copy 2, an encrypted S3 bucket in Mumbai, ap-south-1. That bucket replicates to copy 3, a black outcome node, an S3 bucket in Hyderabad with Object Lock turned on.](../images/sre-backup-restore/1796027076520-445581296.png)

*Three copies, two kinds of storage, one in another region, and the last one locked.*

| Type | What it copies | Good for | Watch out for |
|---|---|---|---|
| Full | Everything, every time | Simple restores | Slow and large for big databases |
| Incremental | Changes since the last backup of any kind | Small, fast nightly runs | Restore needs the whole chain |
| Differential | Changes since the last full backup | Faster restore than incremental | Grows each day until the next full |
| Logical (pg_dump, mysqldump) | SQL objects and rows | Moving data, restoring one table | Slow restores on large databases |
| Physical plus WAL | Data files and the write ahead log | Point in time recovery | Needs matching major version |
| Volume snapshot (EBS, disk) | A whole disk at one moment | Quick server recovery | Must be crash consistent for databases |

---

## 3. Logical Backups with pg_dump

A logical backup exports the database as SQL objects and rows. It is perfect for small databases, for moving data between versions and for pulling back one table. Use the custom format, because it is compressed and lets `pg_restore` run in parallel.

```bash
pg_dump -Fc -d learnhub -f /backup/pgdump/learnhub-$(date +%F).dump
ls -lh /backup/pgdump/ | tail -2
```

*`-Fc` is the custom format. The date in the file name makes old dumps easy to find and clean up.*

On an Ubuntu 24.04 server the listing looks like this; your sizes will differ. A sudden drop to 0 bytes is exactly the signal Anika's team missed.

```plaintext
-rw-r--r-- 1 postgres postgres 6.2G Nov 23 01:12 learnhub-2026-11-23.dump
-rw-r--r-- 1 postgres postgres 6.2G Nov 24 01:13 learnhub-2026-11-24.dump
```

#### Restoring into a fresh database

```bash
createdb learnhub_restore
pg_restore --no-owner -j 4 -d learnhub_restore /backup/pgdump/learnhub-2026-11-24.dump
psql -d learnhub_restore -tAc 'SELECT count(*) FROM students'
```

*`-j 4` restores with four parallel jobs. Always restore into a new database first, never straight over production.*

```plaintext
201847
```

You can also restore a single table with `pg_restore -t students`. That is often the fastest fix when only one table was damaged.

---

## 4. Point in Time Recovery with pgBackRest

A nightly dump cannot bring back the 16 hours of work between 1 AM and 4:41 PM. For that you need **point in time recovery** (PITR): a physical base backup plus every WAL file written since. PostgreSQL can replay the WAL up to any second you choose. pgBackRest is a widely used open source tool for this.

```plaintext
[global]
repo1-type=s3
repo1-s3-bucket=learnhub-db-backups
repo1-s3-endpoint=s3.ap-south-1.amazonaws.com
repo1-s3-region=ap-south-1
repo1-s3-key-type=auto
repo1-path=/pgbackrest
repo1-retention-full=4
repo1-cipher-type=aes-256-cbc
compress-type=zst
start-fast=y

[main]
pg1-path=/var/lib/postgresql/16/main
```

*`/etc/pgbackrest/pgbackrest.conf`. `key-type=auto` uses the server's IAM role, and the cipher password comes from the `PGBACKREST_REPO1_CIPHER_PASS` environment variable, not the file.*

```plaintext
wal_level = replica
archive_mode = on
archive_command = 'pgbackrest --stanza=main archive-push %p'
```

*In `postgresql.conf`. Changing `archive_mode` needs a PostgreSQL restart.*

```bash
sudo -u postgres pgbackrest --stanza=main stanza-create
sudo -u postgres pgbackrest --stanza=main check
sudo -u postgres pgbackrest --stanza=main --type=full backup
sudo -u postgres pgbackrest --stanza=main info
```

*Create the stanza, check that archiving works, take the first full backup and list what the repository holds.*

The `info` output looks roughly like this; exact layout varies a little between pgBackRest versions.

```plaintext
stanza: main
    status: ok
    cipher: aes-256-cbc

    db (current)
        wal archive min/max (16): 000000010000000A00000012/000000010000000B0000003F

        full backup: 20261123-010003F
            timestamp start/stop: 2026-11-23 01:00:03+05:30 / 2026-11-23 01:14:48+05:30
            database size: 38.2GB, database backup size: 38.2GB
            repo1: backup set size: 9.1GB, backup size: 9.1GB
```

#### Restoring to one exact moment

![Point in time restore in three steps down the page. First row: pick a target time, 16:39, just before the DELETE, in yellow, then restore the base backup, the last full plus differential. Second row: replay WAL and stop at the target time, in yellow, then verify on a copy with row counts and a smoke test. At the bottom, switch the app, shown as a black outcome node: data back and service healthy.](../images/sre-backup-restore/1796027077174-305350967.png)

*PITR restores the last base backup and then replays the WAL up to the second you choose.*

```bash
sudo systemctl stop postgresql
sudo -u postgres pgbackrest --stanza=main --delta \
  --type=time "--target=2026-11-24 16:39:00+05:30" \
  --target-action=promote restore
sudo systemctl start postgresql
```

*Run this on a new standby server, not on the damaged primary. `--delta` reuses files that already match, so it is much faster.*

---

## 5. Backups in the Cloud and in Kubernetes

Managed services do much of this for you, but you still own the restore. Amazon RDS keeps automated backups with PITR for a retention period you set, up to 35 days. AWS Backup can run policies across RDS, EBS, EFS and DynamoDB, and copy recovery points to another region.

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier learnhub-prod \
  --target-db-instance-identifier learnhub-restore-1639 \
  --restore-time 2026-11-24T11:09:00Z
```

*RDS always restores to a *new* instance. 16:39 IST is 11:09 UTC; get the time zone right.*

For Kubernetes, Velero backs up cluster objects and can snapshot persistent volumes. A schedule is just another resource:

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: daily-prod
  namespace: velero
spec:
  schedule: "0 1 * * *"
  template:
    includedNamespaces:
      - prod
    snapshotVolumes: true
    ttl: 720h0m0s
```

*Back up the prod namespace every night at 1 AM and keep each backup for 30 days.*

```bash
velero backup get
velero restore create --from-backup daily-prod-20261124010012 --namespace-mappings prod:prod-restore
```

> **Note**
> 
> A Velero backup of a running database volume is only crash consistent. For databases, keep a database native backup like pgBackRest or RDS PITR as well, and treat Velero as the backup for everything around it.

---

## 6. Restore Drills and Watching Your Backups

This is where Anika's story turns. After the incident, Anika set up pgBackRest with WAL archiving, cross region copies and, most importantly, a weekly restore drill. The script below restores the latest dump into a scratch database, checks that the data looks real and records the result for Prometheus.

```bash
#!/usr/bin/env bash
set -euo pipefail

DUMP_DIR=/backup/pgdump
SCRATCH_DB=restore_drill
MIN_ROWS=100000

latest=$(find "$DUMP_DIR" -name 'learnhub-*.dump' -mtime -1 | sort | tail -1)
if [[ -z "$latest" ]]; then
  echo "FAIL: no dump newer than 24 hours in $DUMP_DIR"
  exit 1
fi

dropdb --if-exists "$SCRATCH_DB"
createdb "$SCRATCH_DB"
start=$(date +%s)
pg_restore --no-owner -j 4 -d "$SCRATCH_DB" "$latest"
took=$(( $(date +%s) - start ))

rows=$(psql -d "$SCRATCH_DB" -tAc 'SELECT count(*) FROM students')
if (( rows < MIN_ROWS )); then
  echo "FAIL: only $rows students restored from $latest"
  exit 1
fi

echo "OK: $latest restored in ${took}s with $rows students"
cat <<METRIC > /var/lib/node_exporter/textfile/restore_drill.prom
backup_restore_drill_last_success_timestamp_seconds $(date +%s)
backup_restore_drill_duration_seconds $took
METRIC
```

*`restore-drill.sh`, run weekly from cron on a separate drill server. It fails loudly on a missing dump or suspiciously few rows.*

```plaintext
OK: /backup/pgdump/learnhub-2026-11-24.dump restored in 1260s with 201847 students
```

```yaml
groups:
  - name: backups
    rules:
      - alert: BackupTooOld
        expr: time() - backup_last_success_timestamp_seconds > 26 * 3600
        for: 15m
        labels:
          severity: page
      - alert: RestoreDrillMissed
        expr: time() - backup_restore_drill_last_success_timestamp_seconds > 8 * 86400
        labels:
          severity: ticket
```

*Prometheus alert rules. The backup wrapper writes `backup_last_success_timestamp_seconds` the same way the drill does.*

Six weeks later the same kind of mistake happened again: a bad migration dropped a column at 4:40 PM. This time Anika picked 16:39 as the target, ran the pgBackRest restore on a standby, checked row counts and switched the app over. Total time was 22 minutes, and no student lost a single answer.

> 💡 **What changed**
> 
> The database, the team and even the mistake were the same. What changed was that every backup was watched, every week a restore was proven, and PITR meant the RPO dropped from a day to seconds.

---

## 7. Common Myths

**✅ Pros**

- Reality: a backup counts only after a restore from it has been tested.
- Reality: replicas copy mistakes too, so a DELETE reaches every replica in seconds.
- Reality: managed services back up data, but you still choose retention and practise restores.
- Reality: an immutable copy in another region survives ransomware and a deleted account.

**❌ Cons**

- Myth: the cron job runs every night, so we are covered.
- Myth: we have a read replica, so we do not need backups.
- Myth: RDS handles backups, so there is nothing for us to do.
- Myth: one copy in the same bucket as production is enough.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never testing a restore | Empty or corrupt backups go unnoticed for weeks | Run an automated restore drill every week |
| No alert on backup age | Silent cron failures, like Anika's 0 byte dumps | Alert when the last success is older than 26 hours |
| Backups in the same account and region | One bad IAM key or region outage takes both | Copy to another region with Object Lock |
| Restoring over production | A bad restore destroys what was left | Restore to a new instance, verify, then switch |
| Only nightly dumps for busy databases | Up to 24 hours of data lost | Add WAL archiving or RDS PITR |
| Not storing the encryption key safely | Encrypted backups cannot be read | Keep keys in a secrets manager and test decryption |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you design backups for a database? | RPO and RTO first, base backup plus WAL, 3-2-1, encryption, retention |
| What is the difference between RPO and RTO? | Data you can lose versus time you can be down, with examples |
| Is a replica a backup? | No, it copies deletes and corruption; backups give history |
| How do you know your backups work? | Automated restore drills, row count checks, alerts on age and drill results |
| How would you recover from a DELETE at 4:41 PM? | PITR to 4:39 PM on a new server, verify, switch the app |

#### A weak answer and a strong one

> We take a daily backup of the database and store it in S3, so we can always restore if something goes wrong.

> I start from the RPO and RTO. For PostgreSQL I use pgBackRest with a nightly full backup and continuous WAL archiving to an encrypted S3 bucket, replicated to another region with Object Lock. A weekly job restores the latest backup into a scratch database, checks row counts and pushes a metric, and Prometheus pages us if a backup is older than 26 hours. When a bad DELETE hit production, we did PITR to a minute before it and were back in 22 minutes.

The strong answer starts from requirements, names real tools, proves restores are tested and ends with a real recovery the candidate can talk about.

---

## 10. Try This Today

Practise a full backup and restore on your laptop in about 30 minutes, for free.

1. Start PostgreSQL with `docker run -d --name pg -e POSTGRES_PASSWORD=dev -p 5432:5432 postgres:16`.
2. Create a table and insert 10,000 rows using `generate_series`.
3. Take a custom format dump with `pg_dump -Fc` and note its size.
4. Delete half the rows by mistake, on purpose.
5. Restore into a new database with `pg_restore` and compare the row counts.
6. Time the restore, and write down your RPO and RTO for this setup.

---

## 11. Key Takeaways

- A backup is only real once you have restored from it.
- RPO and RTO decide the design: nightly dumps for hours, WAL archiving or RDS PITR for seconds.
- Follow 3-2-1 and keep one immutable copy in another region.
- Always restore to a new server first, verify, then switch traffic.
- Alert on backup age and on weekly restore drill results, not just on job failures.
- Next up is **Production Readiness Checklist**, which shows how to check a service is truly ready for real traffic before it goes live.
