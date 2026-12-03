# Database Backups

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-database-backups

Vanya was the only DevOps engineer at a clinic booking startup in Pune. About 140 clinics used the product to manage appointments, and everything lived in one Amazon RDS for PostgreSQL instance called `bookings-db`. The console said automated backups were on. Nobody had ever restored one.

On a Tuesday at 3:20 PM, a developer ran a cleanup script against production. A `WHERE` clause was lost in a copy paste, and 2.3 lakh appointment rows disappeared from the `appointments` table. Vanya restored the newest snapshot, taken at 2 AM, onto a new instance. It took 70 minutes, and the restored data was 13 hours old. Around 3,100 bookings made that morning were simply gone, and receptionists spent two days rebuilding them from WhatsApp chats and call logs. The CTO asked two questions: why could we not go back to 3:19 PM, and what happens if someone deletes the whole database or the AWS account? This lesson is Vanya's answer.

![Map of this topic. A black header node, Database Backups on AWS, points to six parts in a dashed box. RPO and RTO: how much loss and how long. Point in time restore: any second, onto a new instance. Automated backups: snapshots plus logs. AWS Backup and DR: a locked vault in a second region. Manual snapshots: before risky changes. And interview questions, with Vanya's lost bookings.](../images/aws-database-backups/1796033580351-932419794.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Backups on AWS Really Are

> 💡 **In one line**
> 
> A database backup on AWS is a copy of your data, kept in storage separate from the running database, that lets you rebuild the database as it was at a chosen moment, either a snapshot time or any second inside a retention window when transaction logs are kept too.

Two numbers decide every backup design. **RPO**, the recovery point objective, is how much data you can afford to lose, measured in time. **RTO**, the recovery time objective, is how long you can afford to be down while you restore. Vanya's restore had an RPO of 13 hours and an RTO of 70 minutes. The business wanted minutes for both.

AWS gives you several layers, and each one covers a different failure:

| Option | What it captures | Kept for | Protects against |
|---|---|---|---|
| RDS automated backups | Daily snapshot plus transaction logs | 1 to 35 days | Bad deletes, bad deploys, corruption |
| RDS manual snapshots | One full point in time copy | Until you delete it | Risky migrations, long term keeps |
| Cross region snapshot copy | A copy in another region | Your choice | Region level outages |
| AWS Backup with Vault Lock | Scheduled and continuous backups in a vault | Policy driven, can be locked | Accidental or malicious deletion |
| DynamoDB point in time recovery | Continuous table changes | Up to 35 days | Bad writes to a table |
| Aurora MySQL Backtrack | Rewinds the same cluster in place | Up to 72 hours | Quick undo of a recent mistake |

> A backup you have never restored is a hope, not a backup.

---

## 2. How RDS Automated Backups Work

When automated backups are on, RDS does two things. Once a day, during the **backup window** you choose, it takes a storage snapshot of the whole instance. The first snapshot is full and later ones are incremental, so only changed blocks are stored. All day long, it also uploads the database transaction logs to Amazon S3, roughly every 5 minutes.

![How RDS automated backups work, in two rows. Top row: a daily snapshot taken in the backup window, then transaction logs shipped to S3 every 5 minutes, then the restore window of 1 to 35 days, highlighted in yellow. Bottom row: you pick a second such as 09:49:00 UTC, and RDS builds a new instance called bookings-db-pitr, shown in black.](../images/aws-database-backups/1796033581466-428120840.png)

*A snapshot plus the logs after it lets RDS rebuild the database at any second in the window.*

A point in time restore takes the last snapshot before that moment and replays logs up to the exact second, so the newest restorable time is usually about 5 minutes behind now.

- **Retention:** 0 to 35 days. Setting it to 0 turns automated backups off, and with it point in time restore and read replicas.
- **Backup window:** a 30 minute or longer slot in UTC. 20:30 to 21:00 UTC is 2:00 to 2:30 AM in India.
- **Free storage:** backup storage up to the total provisioned storage of your databases in that region costs nothing extra.
- **Performance:** on a Single AZ instance the snapshot can cause a short I/O pause. On Multi AZ instances of most engines it is taken from the standby.

> **Note**
> 
> Restores never overwrite the running database. Every RDS restore, from a snapshot or to a point in time, creates a brand new instance with a new endpoint.

---

## 3. Turning Backups On and Checking Them

An instance created through the CLI without a retention value gets only 1 day. Vanya raised it to 14 days.

```bash
aws rds modify-db-instance \
  --db-instance-identifier bookings-db \
  --backup-retention-period 14 \
  --preferred-backup-window 20:30-21:00 \
  --copy-tags-to-snapshot \
  --apply-immediately
```

*Changing retention between two non zero values does not cause downtime. Changing from 0 to a non zero value does trigger an outage on some engines, so plan that one.*

```bash
aws rds describe-db-instances \
  --db-instance-identifier bookings-db \
  --query 'DBInstances[0].{Retention:BackupRetentionPeriod,Window:PreferredBackupWindow,Latest:LatestRestorableTime,Encrypted:StorageEncrypted}'
```

*LatestRestorableTime is the newest second you can restore to right now.*

In the Mumbai region the output looks like this; your times will differ.

```plaintext
{
    "Retention": 14,
    "Window": "20:30-21:00",
    "Latest": "2026-11-24T09:58:41+00:00",
    "Encrypted": true
}
```

```bash
aws rds describe-db-snapshots \
  --db-instance-identifier bookings-db \
  --snapshot-type automated \
  --query 'DBSnapshots[-3:].[DBSnapshotIdentifier,SnapshotCreateTime,Status]' \
  --output text
```

*Automated snapshot names always start with rds:.*

```plaintext
rds:bookings-db-2026-11-21-20-31	2026-11-21T20:31:52.418000+00:00	available
rds:bookings-db-2026-11-22-20-31	2026-11-22T20:31:47.903000+00:00	available
rds:bookings-db-2026-11-23-20-31	2026-11-23T20:31:44.512000+00:00	available
```

In Terraform, the same settings sit on the instance itself. Pay attention to the last three lines, because they decide what survives if someone deletes the database.

```hcl
resource "aws_db_instance" "bookings" {
  identifier                  = "bookings-db"
  engine                      = "postgres"
  engine_version              = "17"
  instance_class              = "db.m7g.large"
  allocated_storage           = 100
  storage_type                = "gp3"
  storage_encrypted           = true
  db_name                     = "bookings"
  username                    = "dbadmin"
  manage_master_user_password = true
  backup_retention_period     = 14
  backup_window               = "20:30-21:00"
  copy_tags_to_snapshot       = true
  delete_automated_backups    = false
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "bookings-db-final"
}
```

*delete_automated_backups = false keeps automated backups for their retention period even after the instance is deleted.*

---

## 4. Point in Time Restore, Step by Step

This is the tool Vanya should have reached for. The steps are the same for MySQL, MariaDB, PostgreSQL, Oracle, SQL Server and Db2 on RDS.

1. **Find the moment:** check application or database logs for when the bad statement ran, and convert IST to UTC by subtracting 5 hours 30 minutes.
2. **Pick one minute earlier:** 3:20 PM IST is 09:50 UTC, so restore to 09:49:00 UTC.
3. **Restore to a new instance** in the same subnet group and security group, so the app servers can reach it.
4. **Copy back only what was lost** into production, instead of switching the whole app to the restored copy and losing every booking made after 3:20 PM.
5. **Verify counts** on both sides, then delete the temporary instance.

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier bookings-db \
  --target-db-instance-identifier bookings-db-pitr \
  --restore-time 2026-11-24T09:49:00Z \
  --db-instance-class db.m7g.large \
  --db-subnet-group-name bookings-private \
  --vpc-security-group-ids sg-0b7e4c1d2a3f56789 \
  --no-multi-az \
  --no-publicly-accessible
aws rds wait db-instance-available --db-instance-identifier bookings-db-pitr
```

*Use --use-latest-restorable-time instead of --restore-time when the database itself is lost and you want the newest data.*

```bash
psql "host=bookings-db-pitr.c4k9x1qzv7ab.ap-south-1.rds.amazonaws.com dbname=bookings user=dbadmin sslmode=require" \
  -c "\copy (SELECT * FROM appointments WHERE created_at < '2026-11-24 09:49:00+00') TO 'appointments_before.csv' WITH CSV"
psql "host=bookings-db.c4k9x1qzv7ab.ap-south-1.rds.amazonaws.com dbname=bookings user=dbadmin sslmode=require" \
  -c "\copy appointments FROM 'appointments_before.csv' WITH CSV"
```

*Export the lost rows from the restored copy, then load them into production. Run this from a host inside the VPC.*

```plaintext
COPY 231482
COPY 231482
```

The table had been emptied and new bookings had higher IDs, so the old rows went back in with no key conflicts. For partial deletes, load into a staging table and insert only the missing IDs.

```bash
aws rds delete-db-instance \
  --db-instance-identifier bookings-db-pitr \
  --skip-final-snapshot \
  --delete-automated-backups
```

*The temporary copy costs money every hour it runs. Delete it once the data is verified.*

---

## 5. Manual Snapshots, Copies and Exports

Automated backups expire with their retention period. A **manual snapshot** stays until you delete it, so use it before risky changes and for long term copies auditors ask for.

```bash
aws rds create-db-snapshot \
  --db-instance-identifier bookings-db \
  --db-snapshot-identifier bookings-db-before-v42-migration \
  --tags Key=reason,Value=pre-migration
aws rds wait db-snapshot-available --db-snapshot-identifier bookings-db-before-v42-migration
```

*Take one before every schema migration that deletes or rewrites data.*

Copy important snapshots to another region, such as Hyderabad (`ap-south-2`). An encrypted snapshot needs a KMS key that exists in the destination region.

```bash
aws rds copy-db-snapshot \
  --region ap-south-2 \
  --source-region ap-south-1 \
  --source-db-snapshot-identifier arn:aws:rds:ap-south-1:111122223333:snapshot:bookings-db-before-v42-migration \
  --target-db-snapshot-identifier bookings-db-before-v42-migration \
  --kms-key-id alias/rds-dr \
  --copy-tags
```

- **Restore from a snapshot:** `aws rds restore-db-instance-from-db-snapshot` builds a new instance exactly as it was when the snapshot was taken. No logs are replayed.
- **Share a snapshot:** you can share manual snapshots with another AWS account, which is the first step of a separate backup account.
- **Export to S3:** `aws rds start-export-task` writes snapshot data to your bucket as Apache Parquet, which Athena can query without a database.

---

## 6. AWS Backup: Plans, Locked Vaults and a Second Region

RDS settings do not stop someone with admin access from deleting the instance and its snapshots. **AWS Backup** covers that. It runs backup plans across RDS, Aurora, DynamoDB, EBS, EFS, S3 and more, stores recovery points in **backup vaults**, copies them to other regions or accounts, and with **Vault Lock** stops anyone, even the root user, from deleting them early.

![AWS Backup layout in two rows. Top row: bookings-db, an RDS instance in ap-south-1, feeds an AWS Backup plan with daily and continuous backups, highlighted in yellow, which stores recovery points in the main vault in Mumbai for 35 days. Bottom row: a copy job sends them to ap-south-2, into a locked DR vault in Hyderabad that keeps them for 90 days, shown in black.](../images/aws-database-backups/1796033582351-184619149.png)

*Backups in the same account and region are not enough. The locked copy elsewhere is what survives the worst day.*

This Terraform is what Vanya shipped. Continuous backup gives point in time restore for up to 35 days, and every recovery point is copied to a locked vault in Hyderabad.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "dr"
  region = "ap-south-2"
}

resource "aws_backup_vault" "main" {
  name = "db-main"
}

resource "aws_backup_vault" "dr" {
  provider = aws.dr
  name     = "db-dr"
}

resource "aws_backup_vault_lock_configuration" "dr" {
  provider            = aws.dr
  backup_vault_name   = aws_backup_vault.dr.name
  min_retention_days  = 30
  max_retention_days  = 120
  changeable_for_days = 3
}

resource "aws_backup_plan" "db" {
  name = "db-daily"

  rule {
    rule_name                = "pitr-35-days"
    target_vault_name        = aws_backup_vault.main.name
    schedule                 = "cron(30 20 * * ? *)"
    enable_continuous_backup = true

    lifecycle {
      delete_after = 35
    }

    copy_action {
      destination_vault_arn = aws_backup_vault.dr.arn

      lifecycle {
        delete_after = 90
      }
    }
  }
}

resource "aws_backup_selection" "db" {
  name         = "bookings-db"
  plan_id      = aws_backup_plan.db.id
  iam_role_arn = "arn:aws:iam::111122223333:role/service-role/AWSBackupDefaultServiceRole"
  resources    = ["arn:aws:rds:ap-south-1:111122223333:db:bookings-db"]
}
```

*changeable_for_days = 3 starts a 3 day grace period. After it ends the lock is in compliance mode and nobody can remove it or shorten retention.*

- **schedule:** AWS Backup cron is in UTC. 30 20 means 20:30 UTC, which is 2 AM IST.
- **enable_continuous_backup:** keeps transaction logs so you can restore to any second. Continuous backups can be kept for at most 35 days.
- **copy_action:** sends each recovery point to the DR vault, where it lives for 90 days.
- **Vault Lock:** min 30 and max 120 days means nobody can delete a recovery point younger than 30 days, and nothing can be kept longer than 120.

> 💡 **The rule Vanya now follows**
> 
> Keep at least one copy of the data in a different region, and ideally a different account, that the people who run production cannot delete. A leaked admin key and ransomware look the same to a database: someone with permission pressing delete.

---

## 7. Vanya's Afternoon, Replayed Properly

Two months later, a different script truncated the `clinic_slots` table at 11:05 AM. This time Vanya opened the runbook. The restore to 11:04 AM was ready in 22 minutes, the 48,000 missing rows were copied back in 4 more, and no receptionist had to rebuild anything.

The runbook also had a monthly drill: restore last night's recovery point from the Hyderabad vault into a test VPC, run a row count script, record the time, and delete it. The last drill took 31 minutes, an honest RTO the team could finally promise customers.

---

## 8. Common Myths

**✅ Pros**

- Reality: Multi AZ copies every write, including a bad DELETE, to the standby within milliseconds.
- Reality: automated backups give any second in the window, not just the daily snapshot time.
- Reality: a restore always builds a new instance; production is never overwritten.
- Reality: backups in the same account can be deleted by the same admin, unless a locked vault guards them.

**❌ Cons**

- Myth: Multi AZ is a backup, so snapshots are optional.
- Myth: RDS can only take you back to last night's snapshot.
- Myth: restoring will overwrite the live database, so it is too risky to try.
- Myth: if backups are switched on, nobody can ever lose them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never testing a restore | The first real restore is slow, confused and maybe broken | Run a monthly restore drill and time it |
| Restoring a snapshot when PITR was possible | Hours of data lost for no reason | Restore to one minute before the mistake |
| Pointing the app at the restored copy | Every write after the incident is lost | Copy back only the missing rows |
| Retention left at 1 day | A bug found on Monday from Saturday cannot be undone | Use 7 to 35 days based on how late problems are noticed |
| skip_final_snapshot = true in Terraform | terraform destroy deletes the database with no copy | Keep a final snapshot and deletion protection |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Automated backup vs manual snapshot? | Daily snapshot plus logs for 1 to 35 days versus a kept copy until deleted |
| How does point in time restore work? | Last snapshot plus replayed transaction logs, always onto a new instance |
| Is Multi AZ enough for backups? | No, it replicates mistakes; it covers hardware and AZ failure only |
| Someone dropped a table at 3:20 PM. Walk me through it. | PITR to 3:19 PM on a new instance, copy the table back, verify, delete the copy |
| How do you protect backups from ransomware? | AWS Backup Vault Lock, cross region and cross account copies, least privilege |

#### A weak answer and a strong one

> RDS takes backups automatically every day, so if something goes wrong we restore the latest snapshot.

> RDS keeps a daily snapshot plus transaction logs, so I can restore to any second in a retention window of up to 35 days. The restore always creates a new instance, so I restore to one minute before the bad statement and copy only the lost rows back. On top of that, I use AWS Backup to copy recovery points into a locked vault in another region, and we run a monthly restore drill so our RTO is a measured number, not a guess.

The strong answer separates snapshot and point in time restore, explains how data gets back into production and ends with real operating experience.

---

## 11. Try This Today

This takes about an hour and stays within the free tier if you use a micro instance and delete everything at the end.

1. Create an RDS PostgreSQL instance on `db.t4g.micro` with backup retention set to 1 day.
2. Connect with `psql`, create a table and insert 100 rows. Note the time in UTC.
3. Wait 10 minutes, delete 50 rows, and check that `LatestRestorableTime` has moved past your delete.
4. Restore to a time between the insert and the delete, confirm the copy has 100 rows, and note how long it took.
5. Delete both instances, with `--skip-final-snapshot` for the restored copy.

---

## 12. Key Takeaways

- RPO is how much data you can lose and RTO is how long you can be down. Design backups from those two numbers.
- RDS automated backups combine a daily snapshot with transaction logs, so you can restore to any second in a 1 to 35 day window.
- Every RDS restore creates a new instance. Copy back only what was lost instead of switching the whole app.
- Manual snapshots stay until deleted. Take one before risky migrations and copy important ones to another region.
- AWS Backup with Vault Lock and cross region copies protects backups from deletion, not just from mistakes.
- Next up is **Read Replicas**, which shows how to copy a database asynchronously so reports and heavy reads stop slowing down your primary.
