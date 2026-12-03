# Database Backups

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-database-backups

Jiya was the only DevOps engineer at an edtech company in Jaipur that ran coaching centres for about 18,000 students. Fees, attendance and test scores lived in one Cloud SQL for MySQL instance called `fees-db`, about 120 GB. Automated backups were on, because the console turns them on by default. Everyone assumed that meant the data was safe.

On a Tuesday at 11:42 AM a developer ran a cleanup script against production instead of staging. A `DELETE` on the `fee_payments` table had a broken `WHERE` clause and removed 2.3 lakh rows in four seconds. Jiya opened the backups page and felt sick. Point in time recovery had never been enabled, so the newest recovery point was the automated backup from 2:10 AM. Restoring it meant losing nine and a half hours of data: 1,140 fee payments worth about ₹16 lakh. The team spent three days rebuilding those rows by hand from payment gateway reports and receipts on parents' phones. In the postmortem someone asked when anyone had last tested a restore. Nobody answered.

![Map of this topic. At the top is Database Backups. Below it are six parts: backup versus recovery, a copy you can restore. Four recovery copies: daily, on demand, logs and exports. Point in time recovery, back to one second. Exports and Terraform, copies outside the instance. Jiya's restore drill, 18 minutes and no data lost. And interview questions, what they really ask.](../images/gcp-database-backups/1796026768102-259266223.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Database Backup Really Means

> 💡 **In one line**
> 
> A database backup is a copy of your data, taken on a schedule or before a risky change, that you have proven you can restore within the time and data loss your business can accept.

Two numbers decide whether your backups are good enough. **RPO** (recovery point objective) is how much data you can afford to lose, measured in time. **RTO** (recovery time objective) is how long you can afford to be down while you restore. Jiya's setup had an RPO of up to 24 hours without anyone choosing that number. The business, it turned out, wanted an RPO of a few minutes.

A backup is also not a replica. A read replica or a high availability standby copies every change in near real time, including a bad `DELETE`. Replication protects you from a machine or zone failing. Backups protect you from people and bugs.

> Nobody cares about backups. Everybody cares about restores.

---

## 2. The Four Recovery Copies in Cloud SQL

Cloud SQL gives you four kinds of recovery copies. Each one answers a different question.

![Recovery copies of a Cloud SQL instance. At the top, in black, the fees-db instance running MySQL 8.0. It produces three things: daily backups in a window at 2 AM IST, binary logs that record every change for 7 days, highlighted in yellow, and SQL export files in your own bucket. Below each one is how you use it: daily backups restore to the backup time, binary logs let you clone the instance to any second, also yellow, and exports can be imported anywhere, even in other projects.](../images/gcp-database-backups/1796026769390-575071577.png)

*Daily backups give you a point. Transaction logs give you every second in between. Exports give you a copy outside the instance.*

| Copy | When it is made | How long it is kept | Best for |
|---|---|---|---|
| Automated backup | Daily, in a backup window you choose | Last 7 by default, configurable up to 365 | Losing the whole instance or a bad day |
| On demand backup | Whenever you run it | Until you delete it | Right before a migration or risky script |
| Point in time recovery | Continuous, from binary logs (MySQL) or WAL (PostgreSQL) | Up to 7 days on Enterprise, up to 35 on Enterprise Plus | Undoing a mistake to the exact second |
| Export to Cloud Storage | When you run or schedule it | As long as your bucket keeps it | Long term copies, other projects, other engines |

Backups after the first one are incremental, so daily backups of a 120 GB database do not cost 120 GB each. By default Cloud SQL stores them in a multi region near the instance; you can pin them to a region of your choice instead.

---

## 3. Turning On Backups and Point in Time Recovery

After the incident Jiya changed four settings on the instance with one command. The backup start time is in UTC, so `20:30` means 2:00 AM IST, when almost no student is paying fees.

```bash
gcloud sql instances patch fees-db \
  --backup-start-time=20:30 \
  --backup-location=asia-south2 \
  --retained-backups-count=14 \
  --enable-bin-log \
  --retained-transaction-log-days=7 \
  --deletion-protection
```

*`--enable-bin-log` turns on point in time recovery for MySQL. For PostgreSQL the flag is `--enable-point-in-time-recovery`. Backups go to Delhi (asia-south2) while the instance runs in Mumbai.*

```bash
gcloud sql instances describe fees-db --format="yaml(settings.backupConfiguration)"
```

*Always read the settings back instead of trusting the patch.*

On Jiya's instance the relevant part of the output looked like this:

```plaintext
settings:
  backupConfiguration:
    backupRetentionSettings:
      retainedBackups: 14
      retentionUnit: COUNT
    binaryLogEnabled: true
    enabled: true
    kind: sql#backupConfiguration
    location: asia-south2
    startTime: '20:30'
    transactionLogRetentionDays: 7
```

#### An on demand backup before every risky change

```bash
gcloud sql backups create --instance=fees-db \
  --description="before fee cleanup migration"

gcloud sql backups list --instance=fees-db --limit=3 \
  --format="table(id, windowStartTime, type, status)"
```

*The team now runs this as the first step of every production migration.*

```plaintext
ID             WINDOW_START_TIME              TYPE       STATUS
1764483120000  2026-11-30T06:12:00.000+00:00  ON_DEMAND  SUCCESSFUL
1764448200000  2026-11-29T20:30:00.000+00:00  AUTOMATED  SUCCESSFUL
1764361800000  2026-11-28T20:30:00.000+00:00  AUTOMATED  SUCCESSFUL
```

> **Note**
> 
> Restoring a backup with `gcloud sql backups restore` overwrites every database on the target instance. To recover one table, restore or clone into a new instance and copy only what you need.

---

## 4. Recovering to the Second Before a Mistake

Point in time recovery in Cloud SQL works by cloning. You name a timestamp, and Cloud SQL builds a brand new instance from the nearest backup plus the transaction logs up to that second. Production keeps running untouched.

![Point in time recovery flow. Top row, left to right: a bad DELETE at 11:42 AM IST, in grey. Then find the time, the last good second being 11:41:59. Then clone to that second, a new instance built from logs, highlighted in yellow. Bottom row: copy rows back, one table, checked first, also yellow. Then data restored, shown in black, with production kept running.](../images/gcp-database-backups/1796026770686-727657248.png)

*You never roll production back in place. You clone to a point and copy back only what was lost.*

```bash
gcloud sql instances clone fees-db fees-db-recover \
  --point-in-time="2026-11-30T06:11:59Z"
```

*The timestamp is in UTC. 11:41:59 AM IST is 06:11:59 UTC. Getting this wrong by five and a half hours is a classic mistake.*

```bash
mysqldump -h 10.40.0.9 -u admin -p --single-transaction \
  fees fee_payments > fee_payments_recovered.sql

mysql -h 10.40.0.3 -u admin -p fees_recovery < fee_payments_recovered.sql
```

*Dump the table from the clone and load it into a separate schema on production. Compare, then insert only the missing rows into the live table.*

Once the rows are back and checked, delete the clone with `gcloud sql instances delete fees-db-recover`. It is a full instance and bills like one.

---

## 5. Exports: A Copy Outside the Instance

Automated backups belong to the instance. Cloud SQL can keep backups after an instance is deleted if you choose that option, but a careless project deletion or a compromised admin account can still take a lot down at once. An export in a bucket in a different project is the copy that survives almost anything.

```bash
gcloud storage buckets create gs://jaipur-edu-db-exports \
  --project=edu-backups --location=asia-south2 \
  --uniform-bucket-level-access --retention-period=30d

SA=$(gcloud sql instances describe fees-db --format="value(serviceAccountEmailAddress)")

gcloud storage buckets add-iam-policy-binding gs://jaipur-edu-db-exports \
  --member="serviceAccount:$SA" --role=roles/storage.objectAdmin

gcloud sql export sql fees-db \
  gs://jaipur-edu-db-exports/fees-2026-11-30.sql.gz \
  --database=fees --offload
```

*The retention period means no object can be deleted for 30 days, even by an admin. `--offload` runs the export on a temporary instance so production does not slow down.*

Jiya scheduled this export weekly with Cloud Scheduler calling a small Cloud Run job, and added a lifecycle rule to move exports older than 30 days to Coldline storage.

---

## 6. Backups as Code with Terraform

Settings changed by hand drift. Jiya moved the instance into Terraform so nobody could quietly turn binary logging off.

```hcl
resource "google_sql_database_instance" "fees" {
  name                = "fees-db"
  database_version    = "MYSQL_8_0"
  region              = "asia-south1"
  deletion_protection = true

  settings {
    tier                        = "db-custom-4-15360"
    edition                     = "ENTERPRISE"
    deletion_protection_enabled = true

    backup_configuration {
      enabled                        = true
      binary_log_enabled             = true
      start_time                     = "20:30"
      location                       = "asia-south2"
      transaction_log_retention_days = 7

      backup_retention_settings {
        retained_backups = 14
        retention_unit   = "COUNT"
      }
    }
  }
}
```

*`deletion_protection` stops Terraform from destroying the instance; `deletion_protection_enabled` stops anyone deleting it through the API or console.*

---

## 7. Backups on Other Google Cloud Databases

The ideas are the same everywhere: scheduled copies, continuous logs for point in time recovery, and restores that create something new.

| Database | Scheduled backups | Point in time recovery | How a restore works |
|---|---|---|---|
| Cloud SQL | Daily automated plus on demand | Binary logs or WAL, up to 7 or 35 days | Clone to a new instance or restore a backup |
| AlloyDB | Automated backup schedules plus on demand | Continuous backup, 14 days by default | Restore into a new cluster |
| Spanner | Backup schedules plus on demand | Version retention up to 7 days | Restore a backup into a new database |
| Firestore | Daily or weekly scheduled backups | PITR window of 7 days when enabled | Restore into a new database |

```bash
gcloud alloydb clusters restore billing-recover \
  --source-cluster=billing-cluster --region=asia-south1 \
  --point-in-time="2026-11-30T06:11:59Z"
```

*AlloyDB follows the same pattern: point in time recovery creates a new cluster.*

---

## 8. Jiya's Restore Drill

Jiya's real fix was a habit. On the first Monday of every month a script clones production to one hour ago, counts rows in key tables and deletes the clone. The run time goes into a shared sheet, so the team knows its real RTO instead of guessing.

```bash
#!/usr/bin/env bash
set -euo pipefail

SRC="fees-db"
DRILL="fees-drill-$(date +%Y%m%d)"
POINT=$(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%SZ)

start=$(date +%s)
gcloud sql instances clone "$SRC" "$DRILL" --point-in-time="$POINT"
IP=$(gcloud sql instances describe "$DRILL" --format="value(ipAddresses[0].ipAddress)")

MYSQL_PWD="$DRILL_DB_PASSWORD" mysql -h "$IP" -u drill -N \
  -e "SELECT COUNT(*) FROM fees.fee_payments;"

echo "Restore drill took $(( $(date +%s) - start )) seconds"
gcloud sql instances delete "$DRILL" --quiet
```

*Run it from Cloud Shell or a Linux CI runner; `date -d` is the GNU form. The password comes from an environment variable, never the command line.*

Two months later the drill paid off. At 3:15 PM on a Thursday a bad deploy overwrote 4,000 attendance rows. This time Jiya worked through a checklist instead of panicking.

1. **Stop the damage:** rolled back the deploy so no more rows were overwritten.
2. **Find the time:** the deploy log showed the release went out at 3:14:40 PM, so 3:14:30 PM IST was the last good point.
3. **Clone:** ran `gcloud sql instances clone` to 09:44:30 UTC.
4. **Compare:** dumped the attendance table from the clone and diffed it against production.
5. **Repair:** updated only the 4,000 changed rows inside one transaction.
6. **Clean up:** deleted the clone and wrote a short incident note.

The whole recovery took 18 minutes. Zero rows were lost, students saw correct attendance by 3:40 PM, and nobody spent a weekend typing data back in.

> 💡 **What changed**
> 
> Backups were already turned on before the first incident. What changed was choosing an RPO on purpose, enabling transaction logs to meet it, keeping a copy outside the instance, and practising the restore until it was boring.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: daily backups alone can lose up to a day of data; transaction logs close that gap.
- Reality: a replica copies a bad DELETE within seconds; only a backup can undo it.
- Reality: a backup you have never restored is a hope, not a plan.
- Reality: an export in another project survives mistakes that hit the instance itself.

**❌ Cons**

- Myth: automated backups are on, so we are safe.
- Myth: we have a high availability standby, so we do not need backups.
- Myth: if the backup job says SUCCESSFUL, the restore will work.
- Myth: backups inside the instance are all the copies we need.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving point in time recovery off | You can only go back to last night | Enable binary logs or WAL archiving |
| Restoring a backup onto production | Every database on it is overwritten | Clone or restore to a new instance |
| Using IST in the clone timestamp | You land five and a half hours off | Convert to UTC and add the Z |
| Never testing restores | You learn the RTO during an outage | Run a monthly restore drill |
| Keeping exports in the same project | One deletion takes everything | Use a separate project with a retention policy |

---

## 10. Interview Questions on This Topic

Backup questions are common in SRE and DevOps rounds, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| RPO versus RTO? | Data loss window versus downtime window, and how each is set |
| How does PITR work in Cloud SQL? | Backup plus binary logs or WAL, clone to a new instance at a UTC timestamp |
| Someone deleted rows ten minutes ago. What do you do? | Stop the damage, find the last good second, clone, copy back only lost rows |
| Why are replicas not backups? | They replicate mistakes instantly; backups capture past states |
| How do you know backups work? | Scheduled restore drills with measured time and row checks |

#### A weak answer and a strong one

> We enable automated backups in Cloud SQL, so if something goes wrong we restore the latest backup.

> I start from RPO and RTO. For a payments database I enable daily backups plus binary logs with 7 days of retention, keep weekly exports in a separate project with a retention lock, and take an on demand backup before migrations. To undo a bad DELETE I clone to the last good second in UTC, then copy only the lost rows back, so production never stops. A monthly drill tells us our real restore time, which is about 18 minutes.

The strong answer names the business numbers first, explains the mechanism and shows that restores are tested, not assumed.

---

## 11. Try This Today

Practise a real point in time recovery in under an hour. Use the smallest shared core tier and delete everything at the end; new Google Cloud accounts get free trial credit that covers this easily.

- **Create:** a small Cloud SQL for MySQL instance with `--enable-bin-log` and backups on.
- **Load:** a table with a few hundred rows, wait two minutes and note the UTC time with `date -u`.
- **Break it:** delete half the rows on purpose.
- **Recover:** clone to the time you noted, connect to the clone and confirm the rows are there.
- **Measure and clean up:** write down how long the clone took, then delete both instances.

---

## 12. Key Takeaways

- Pick RPO and RTO first; they decide which backup features you need.
- Daily backups give recovery points; binary logs or WAL let you clone to any second.
- Restores create new instances. Never roll production back in place.
- Keep exports in a separate project with a retention policy, and manage settings in Terraform.
- A restore drill is the only proof your backups work.
- Next up is **Read Replicas**, which shows how to scale reads with Cloud SQL replicas, watch replication lag and promote a replica when needed.
