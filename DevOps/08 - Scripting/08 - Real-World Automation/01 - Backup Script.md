# Backup Script

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-backup-script

Jiya ran infrastructure for a small SaaS company in Indore that sold appointment software to 220 clinics. Everything lived on one Ubuntu server on AWS: a PostgreSQL database of about 6 GB and a folder of uploaded prescriptions and reports. There was a backup. Every night at 2 AM a cron job ran `tar czf /backup/db.tar.gz /var/lib/postgresql`, and a file appeared on the same disk. Nobody had ever restored it.

One Thursday at 4 PM a migration with a missing `WHERE` clause deleted 38,000 appointment rows across every clinic. Jiya stopped the app within six minutes and reached for the backup. PostgreSQL refused to start from it, because copying the data directory of a running database captures files halfway through being written. The last usable copy was a manual `pg_dump` from nine days earlier. Clinic staff spent the next week re-entering appointments from WhatsApp messages and paper registers.

The backup had existed. It had simply never been a backup. This lesson builds the script Jiya wrote that weekend, one that makes consistent copies, checks them, sends them off the server and proves they restore.

![Map of this topic. A black header node says Backup Script and points to a dashed box with six parts. Consistent dumps with pg_dump and tar, in yellow. Verify every backup with pg_restore, gzip and sha256sum, in yellow. Scheduling with cron or a systemd timer. Off the server: S3, retention and locking. Backups at work: Jiya's lost appointments. Interview questions, what they really ask, in grey.](../images/scripting-backup-script/1796026541971-506918707.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Backup Script Really Has to Do

> 💡 **In one line**
> 
> A backup script is a scheduled job that makes a consistent copy of important data, verifies that the copy is readable, stores it somewhere that survives the loss of the original server, removes old copies by a clear rule and logs every step, so that a restore is possible and proven.

The tools are ones you already know: `tar`, `find`, cron, the logging and validation from the previous module. What makes this a real world script is the list of jobs it must do in one run:

- **Consistent:** the copy reflects one moment in time, not files caught mid write.
- **Verified:** the script checks the archive opens before calling the run a success.
- **Off the server:** a copy lives somewhere a dead disk, a deleted instance or ransomware cannot reach.
- **Pruned:** old copies are removed by a rule, so the disk never fills.
- **Logged and locked:** every run leaves evidence, and two runs never overlap.

A common rule of thumb is **3-2-1**: three copies of the data, on two different kinds of storage, with one copy off site. For a single server, that means the live database, a local dump and a copy in object storage.

---

## 2. Taking a Consistent Database Dump

Never back up a running database by copying its data files. Use the database's own dump tool, which reads a consistent snapshot while the app keeps working.

```bash
#!/usr/bin/env bash
stamp=$(date +%F-%H%M)
runuser -u postgres -- pg_dump -Fc clinicdb > "/var/backups/clinic/clinic-db-${stamp}.dump"
tar -czf "/var/backups/clinic/clinic-uploads-${stamp}.tar.gz" -C /srv/clinic uploads
ls -lh /var/backups/clinic/
```

*`runuser` runs pg_dump as the postgres user, while the root shell writes the output file.*

- **pg_dump -Fc:** writes the custom format: compressed, and restorable one table at a time with `pg_restore`.
- **date +%F-%H%M:** gives `2026-11-28-0200`, so files sort by name and never overwrite each other.
- **tar -czf ... -C /srv/clinic uploads:** changes into `/srv/clinic` first, so the archive holds `uploads/...` instead of full absolute paths.

On Jiya's server the folder looks like this after one run; your sizes will differ.

```plaintext
total 4.5G
-rw-r--r-- 1 root root 1.4G Nov 28 02:03 clinic-db-2026-11-28-0200.dump
-rw-r--r-- 1 root root 3.1G Nov 28 02:09 clinic-uploads-2026-11-28-0200.tar.gz
```

| What you back up | Tool that gives a consistent copy | Avoid |
|---|---|---|
| PostgreSQL | `pg_dump -Fc`, or `pg_dumpall` for roles | Copying /var/lib/postgresql while it runs |
| MySQL or MariaDB (InnoDB) | `mysqldump --single-transaction` | Copying /var/lib/mysql while it runs |
| Uploaded files | `tar -czf` with `-C` | Absolute paths that restore to the wrong place |
| Server config | `tar` of /etc and your app's config | Forgetting secrets need an encrypted destination |
| Managed databases (RDS) | Automated snapshots plus your own dumps | Assuming snapshots cover deletion you notice late |

---

## 3. Verifying Every Backup

A backup that has not been checked is a hope. Three quick checks catch most broken archives the moment they are made.

```bash
pg_restore --list /var/backups/clinic/clinic-db-2026-11-28-0200.dump | head -4
gzip -t /var/backups/clinic/clinic-uploads-2026-11-28-0200.tar.gz && echo "gzip ok"
cd /var/backups/clinic && sha256sum clinic-db-2026-11-28-0200.dump clinic-uploads-2026-11-28-0200.tar.gz > clinic-2026-11-28-0200.sha256
```

*pg_restore reads the dump's table of contents, gzip tests the whole compressed stream, and sha256sum records fingerprints for later.*

On a PostgreSQL 16 server the output starts like this:

```plaintext
;
; Archive created at 2026-11-28 02:00:01 IST
;     dbname: clinicdb
;     TOC Entries: 214
gzip ok
```

- **pg_restore --list:** fails with an error on a truncated or corrupt dump, which `set -e` turns into a failed run.
- **gzip -t:** prints nothing and returns 0 when the archive is whole.
- **sha256sum:** lets you prove later, on another machine, that the file was not damaged in transit. Check with `sha256sum -c`.

> **Note**
> 
> These checks prove the file is readable. Only a real restore proves the data is usable, which is why the restore drill in section 7 matters.

---

## 4. Copying Backups Off the Server

A backup on the same disk dies with the disk. Jiya's script copies each night's files to an S3 bucket in the Mumbai region, using a separate IAM role that can write to the bucket but not delete from it.

```bash
aws s3 cp /var/backups/clinic/clinic-db-2026-11-28-0200.dump s3://clinic-backups-ap-south-1/nightly/2026-11-28-0200/ --storage-class STANDARD_IA --only-show-errors
```

*A trailing slash on the destination keeps the original file name inside that prefix.*

- **--storage-class STANDARD_IA:** Standard Infrequent Access is cheaper per GB for files you rarely read, with a 30 day minimum storage charge.
- **--only-show-errors:** keeps the log quiet on success but still prints failures.
- **Lifecycle rules:** on the bucket can expire nightly copies after 30 days, so retention in S3 is handled by S3 itself.
- **S3 Object Lock:** can make copies impossible to delete for a set period, which protects against ransomware and stolen keys.

![Nightly backup pipeline in two rows. First row, left to right: a yellow node, lock and validate with flock, tools and free space. A white node, create backups with pg_dump and tar. A yellow node, verify archives with pg_restore --list and gzip -t. Second row: a white node, write checksums to a sha256sum file. A white node, upload to S3, another place and ideally another account. A black final node, prune and log, keeping 7 days locally.](../images/scripting-backup-script/1796026542818-49890027.png)

*Each step runs only if the one before it succeeded, because the script uses set -e.*

---

## 5. Retention, Locking and Scheduling

#### Retention with find

```bash
find /var/backups/clinic -name 'clinic-*' -mtime +7 -delete
```

*Deletes local backups more than 7 full days old. Run it without `-delete` first to see what would go.*

Prune *after* the new backup is verified and uploaded. If tonight's run fails halfway, last week's copies are still there.

#### Locking with flock

If a backup takes longer than usual and the next one starts, two dumps fight for disk and CPU. `flock` holds a lock on a file for as long as the script runs.

```bash
exec 9>/run/lock/clinic-backup.lock
if ! flock -n 9; then
  echo "another backup is still running" >&2
  exit 1
fi
```

*File descriptor 9 stays open for the life of the script, so the lock is released automatically when it exits.*

#### Scheduling

|  | cron | systemd timer |
|---|---|---|
| Setup | One line in a crontab | A .service and a .timer unit |
| Missed runs while off | Skipped | Run at boot with Persistent=true |
| Logs | Whatever the script writes | Also in journalctl -u clinic-backup |
| Resource limits | Wrap with nice and ionice | Nice= and IOSchedulingClass= in the unit |
| Check next run | Read the crontab | systemctl list-timers |

Jiya moved from cron to a systemd timer so a server that was stopped overnight still takes its backup at boot.

```plaintext
[Unit]
Description=Nightly clinic database and uploads backup
Wants=network-online.target
After=network-online.target postgresql.service

[Service]
Type=oneshot
ExecStart=/opt/scripts/clinic-backup.sh
Nice=10
IOSchedulingClass=idle
```

*/etc/systemd/system/clinic-backup.service*

```plaintext
[Unit]
Description=Run clinic-backup every night at 2 AM

[Timer]
OnCalendar=*-*-* 02:00:00
Persistent=true

[Install]
WantedBy=timers.target
```

*/etc/systemd/system/clinic-backup.timer*

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now clinic-backup.timer
systemctl list-timers clinic-backup.timer
```

---

## 6. Jiya's Backup Script, Fixed Properly

Here is the full script. It reuses the logging and validation patterns from the last module and adds everything above.

```bash
#!/usr/bin/env bash
set -Eeuo pipefail

readonly DB="clinicdb"
readonly BACKUP_DIR="/var/backups/clinic"
readonly BUCKET="s3://clinic-backups-ap-south-1/nightly"
readonly KEEP_DAYS=7
readonly LOG_FILE="/var/log/clinic-backup.log"

log() {
  printf '%s %-5s %s\n' "$(date '+%Y-%m-%dT%H:%M:%S%z')" "$1" "$2" >&2
}
on_error() {
  log ERROR "line $2 exited $1: $3"
}
trap 'on_error $? $LINENO "$BASH_COMMAND"' ERR

exec > >(tee -a "$LOG_FILE") 2>&1
exec 9>/run/lock/clinic-backup.lock
if ! flock -n 9; then
  log ERROR "another backup is still running"
  exit 1
fi

for cmd in pg_dump pg_restore tar gzip sha256sum aws; do
  command -v "$cmd" >/dev/null || { log ERROR "missing command: $cmd"; exit 1; }
done
mkdir -p "$BACKUP_DIR"
avail_kb=$(df --output=avail "$BACKUP_DIR" | tail -1)
if (( avail_kb < 10485760 )); then
  log ERROR "need 10 GB free in $BACKUP_DIR, have $(( avail_kb / 1024 )) MB"
  exit 1
fi

stamp=$(date +%F-%H%M)
db_file="${BACKUP_DIR}/clinic-db-${stamp}.dump"
files_file="${BACKUP_DIR}/clinic-uploads-${stamp}.tar.gz"
sum_file="${BACKUP_DIR}/clinic-${stamp}.sha256"

log INFO "dumping ${DB}"
runuser -u postgres -- pg_dump -Fc "$DB" > "$db_file"
log INFO "archiving uploads"
tar -czf "$files_file" -C /srv/clinic uploads

log INFO "verifying"
pg_restore --list "$db_file" > /dev/null
gzip -t "$files_file"
(cd "$BACKUP_DIR" && sha256sum "${db_file##*/}" "${files_file##*/}" > "$sum_file")

log INFO "uploading to ${BUCKET}/${stamp}/"
for f in "$db_file" "$files_file" "$sum_file"; do
  aws s3 cp "$f" "${BUCKET}/${stamp}/" --storage-class STANDARD_IA --only-show-errors
done

find "$BACKUP_DIR" -name 'clinic-*' -mtime +"$KEEP_DAYS" -delete
log INFO "done db=$(du -h "$db_file" | cut -f1) uploads=$(du -h "$files_file" | cut -f1)"
```

*Lock, validate, dump, archive, verify, checksum, upload, prune and log, in that order.*

A normal night in `/var/log/clinic-backup.log` looks like this; your times and sizes will differ.

```plaintext
2026-11-28T02:00:01+0530 INFO  dumping clinicdb
2026-11-28T02:03:48+0530 INFO  archiving uploads
2026-11-28T02:09:15+0530 INFO  verifying
2026-11-28T02:09:41+0530 INFO  uploading to s3://clinic-backups-ap-south-1/nightly/2026-11-28-0200/
2026-11-28T02:11:02+0530 INFO  done db=1.4G uploads=3.1G
```

---

## 7. The Restore Drill

Once a month, Jiya restores last night's backup onto a separate test server. It takes about 15 minutes and is the only real proof the backups work.

![Restore drill from top to bottom. A white node, download last night's folder from S3. A yellow node, check checksums with sha256sum -c. A yellow node, restore into a scratch database with pg_restore -j 4. A white node, compare row counts against production. A black final node, drill passed, drop the scratch database.](../images/scripting-backup-script/1796026543583-759123243.png)

*A backup counts only after it has been restored at least once.*

```bash
#!/usr/bin/env bash
set -euo pipefail
stamp="2026-11-28-0200"
mkdir -p /tmp/drill && cd /tmp/drill
aws s3 cp "s3://clinic-backups-ap-south-1/nightly/${stamp}/" . --recursive --only-show-errors
sha256sum -c "clinic-${stamp}.sha256"
createdb -T template0 clinic_restore_test
pg_restore -d clinic_restore_test --no-owner -j 4 "clinic-db-${stamp}.dump"
psql -d clinic_restore_test -Atc "SELECT count(*) FROM appointments"
dropdb clinic_restore_test
```

*Run as a user that can create databases and read the bucket, never against the production database name.*

```plaintext
clinic-db-2026-11-28-0200.dump: OK
clinic-uploads-2026-11-28-0200.tar.gz: OK
412387
```

1. **Download** one night's folder from S3.
2. **Check** every file against the saved checksums.
3. **Restore** into a scratch database with parallel jobs.
4. **Compare** a few row counts with production at the time of the backup.
5. **Record** how long the restore took, because that is your real recovery time.
6. **Drop** the scratch database and note the result in the team channel.

> 💡 **What changed**
> 
> Three months later another bad query deleted 1,400 appointments for one clinic in Bhopal. This time Jiya restored last night's verified dump into a scratch database and exported that clinic's rows from the restored copy with `\copy` and loaded them back into production. It took 12 minutes, and the clinic only had to re-enter the six appointments booked that morning.

---

## 8. Common Myths

**✅ Pros**

- Reality: a backup is proven only by a successful restore.
- Reality: a copy on the same disk or instance shares its fate.
- Reality: database dump tools give a consistent copy while the app runs.
- Reality: snapshots help, but your own dumps let you restore a single table or row set.

**❌ Cons**

- Myth: if the cron job runs every night, backups are fine.
- Myth: a backup folder on the server is good enough.
- Myth: you must stop the database to back it up.
- Myth: cloud snapshots mean you never need a backup script.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a live database directory | The copy will not start or has corrupt pages | Use pg_dump or mysqldump --single-transaction |
| Same disk as the data | One disk failure loses both | Copy to S3 or another region |
| Fixed file name like db.tar.gz | Each night overwrites the last good copy | Date stamp every file |
| Pruning before the new backup works | A failed run leaves you with nothing | Prune last, after verify and upload |
| No verification | Corrupt archives go unnoticed for months | pg_restore --list, gzip -t, sha256sum |
| Never restoring | You discover problems during the incident | Run a monthly restore drill |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you back up a production PostgreSQL database? | pg_dump -Fc on a schedule, verified, off site copy, retention, restore drill |
| Why not just tar the data directory? | Files change mid copy, so the result is inconsistent |
| How do you know a backup is good? | Checks at creation, checksums, and regular test restores |
| What is the 3-2-1 rule? | Three copies, two kinds of storage, one off site |
| How do you stop two backup runs overlapping? | flock on a lock file, or a systemd oneshot service |

#### A weak answer and a strong one

> I would write a cron job that zips the database folder and keeps it on the server.

> I take a pg_dump in custom format every night from a systemd timer, archive uploaded files with tar, and verify both with pg_restore --list and gzip -t. I write sha256 checksums, upload everything to an S3 bucket the server cannot delete from, and prune local copies after a week. A lock stops overlapping runs, every step is logged, and once a month I restore into a scratch database to measure the real recovery time. That drill is what let me recover one clinic's deleted appointments in 12 minutes.

The strong answer covers consistency, verification, off site storage, retention, locking and restore testing, and ends with a measured result.

---

## 11. Try This Today

You can do this on a free tier Ubuntu instance, a Multipass VM or WSL in about 30 minutes.

- **Set up:** install PostgreSQL with `sudo apt install postgresql`, create a small database and add a table with a few rows.
- **Back up:** write a script that runs `pg_dump -Fc` and tars a folder of test files, with date stamped names.
- **Verify:** add `pg_restore --list`, `gzip -t` and a `sha256sum` file, and make the script fail if any check fails.
- **Restore:** create a new database, restore into it with `pg_restore -d`, and compare row counts. For an off site copy, use an S3 bucket within the AWS free tier.

---

## 12. Key Takeaways

- Use the database's dump tool for a consistent copy, never a copy of live data files.
- Verify every backup when it is made, and store checksums with it.
- Keep at least one copy off the server, ideally where the server cannot delete it.
- Prune old copies only after the new one is verified and uploaded.
- A restore drill is the only real proof that backups work, and it measures your recovery time.
- Next up is **Log Cleanup**, which shows how to keep log directories from filling disks with find, logrotate and safe truncation of files that are still open.
