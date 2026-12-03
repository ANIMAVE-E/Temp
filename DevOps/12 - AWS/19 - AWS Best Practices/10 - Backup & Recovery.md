# Backup & Recovery

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-backup-recovery

Advik was the DevOps engineer at a logistics SaaS company in Ahmedabad whose software helped about 300 transport companies track trucks and print delivery documents. On 9 October 2026 at 4:40 PM, a developer ran a cleanup script on production to remove test shipments. The `WHERE` clause had a typo, and 2.3 million real shipment rows disappeared from the PostgreSQL database on Amazon RDS in a few seconds.

The company did have backups. RDS automated backups had been on with 7 days of retention since day one. But nobody had ever restored one. Advik first looked for a button to restore the existing database in place, which does not exist. The first restored instance landed in the wrong subnet group, then had the default security group, then the wrong parameter group. Drivers waited at warehouses across Gujarat and Maharashtra. Full recovery took 6 hours and 20 minutes and cost about ₹14 lakh in service credits.

The post mortem had one honest line: *we had backups, we did not have recovery*. This lesson follows how Advik turned a checkbox into a recovery process the team could trust, and the commands behind each step.

![Map of this topic. A black header node, Backup and Recovery, points to a dashed box with six parts in two columns. RPO and RTO, the loss window and downtime. Built in options, snapshots, PITR and versions. AWS Backup plans, with tags, vaults and locks. Point in time restore, RDS back to 4:39 PM. Restore drills, test it monthly. Interview questions, what they really ask.](../images/aws-backup-recovery/1796033907034-59464494.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Backup and Recovery Means

> 💡 **In one line**
> 
> Backup and recovery is keeping separate, protected copies of your data and configuration on a schedule, and having a tested way to restore them within an agreed time and with an agreed amount of data loss when something is deleted, corrupted or destroyed.

Two numbers drive every decision:

- **RPO, recovery point objective:** how much data you can afford to lose, measured in time. An RPO of 5 minutes means you must be able to restore to within 5 minutes of the incident.
- **RTO, recovery time objective:** how long the service can be down while you restore. An RTO of 1 hour means users are back within an hour.

Advik's team had an RPO of about 5 minutes without knowing it, because RDS point in time recovery was on. Their real RTO was over 6 hours, because nobody had practised. A backup only counts once a restore has worked.

> Nobody cares about backups. Everybody cares about restores.

---

## 2. What AWS Gives You Out of the Box

Most AWS data services have a native backup feature. Know what each one restores to, because the answer is almost never "the same resource, in place".

| Service | Native protection | Point in time? | A restore creates |
|---|---|---|---|
| Amazon RDS | Automated backups, 1 to 35 days, plus manual snapshots | Yes, usually to within the last 5 minutes | A new DB instance |
| Amazon Aurora | Continuous backups, 1 to 35 days | Yes; Backtrack rewinds in place for Aurora MySQL | A new cluster, or in place with Backtrack |
| Amazon EBS | Incremental snapshots stored by AWS | No, snapshot times only | A new volume |
| Amazon DynamoDB | On demand backups and PITR, up to 35 days | Yes, to any second in the window | A new table |
| Amazon S3 | Versioning, replication, AWS Backup | With AWS Backup continuous backup | Older versions in the same bucket |
| Amazon EFS | AWS Backup, on by default when created in the console | No, backup times only | A new file system or a folder in it |

#### Undo an S3 delete with versioning

With versioning on, deleting an object only adds a *delete marker*. Remove the marker and the file is back.

```bash
aws s3api put-bucket-versioning \
  --bucket shipwise-invoices \
  --versioning-configuration Status=Enabled

aws s3api list-object-versions \
  --bucket shipwise-invoices \
  --prefix invoices/2026/INV-88412.pdf \
  --query 'DeleteMarkers[?IsLatest].VersionId' \
  --output text
```

*Turn on versioning, then find the delete marker that is hiding a deleted invoice.*

```plaintext
Zq3vT8kLm2xP0aYbR7cN1dEfG5hJ4uWs
```

```bash
aws s3api delete-object \
  --bucket shipwise-invoices \
  --key invoices/2026/INV-88412.pdf \
  --version-id Zq3vT8kLm2xP0aYbR7cN1dEfG5hJ4uWs
```

*Deleting the delete marker by its version ID brings the previous version back as the current object.*

---

## 3. One Policy for Everything: AWS Backup

Native features are configured service by service, which is how gaps appear. **AWS Backup** manages backups for RDS, Aurora, EBS, EC2, DynamoDB, EFS, S3 and more from one plan. Resources join the plan through a tag, so a new database is protected the moment someone tags it.

![AWS Backup flow in two rows. First row: Tagged resources with backup equals daily. Then the Backup plan, 2 AM, keep 35 days, in yellow. Then the Locked vault in compliance mode, in yellow. Second row: a Copy job to the Hyderabad Region. Then Safe recovery points that survive deletes and Region loss, in black.](../images/aws-backup-recovery/1796033912458-471108935.png)

*Tag a resource and it is backed up, locked and copied to a second Region without anyone remembering to do it.*

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "dr"
  region = "ap-south-2"
}

resource "aws_backup_vault" "prod" {
  name = "prod-vault"
}

resource "aws_backup_vault" "dr" {
  provider = aws.dr
  name     = "prod-vault-dr"
}

resource "aws_backup_plan" "daily" {
  name = "daily-35"

  rule {
    rule_name                    = "daily-2am-ist"
    target_vault_name            = aws_backup_vault.prod.name
    schedule                     = "cron(0 2 * * ? *)"
    schedule_expression_timezone = "Asia/Kolkata"
    start_window                 = 60
    completion_window            = 360
    enable_continuous_backup     = true

    lifecycle {
      delete_after = 35
    }

    copy_action {
      destination_vault_arn = aws_backup_vault.dr.arn

      lifecycle {
        delete_after = 35
      }
    }
  }
}

resource "aws_backup_selection" "tagged" {
  name         = "backup-daily-tag"
  plan_id      = aws_backup_plan.daily.id
  iam_role_arn = aws_iam_role.backup.arn

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "backup"
    value = "daily"
  }
}

resource "aws_iam_role" "backup" {
  name = "aws-backup-service-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "backup.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_iam_role_policy_attachment" "restore" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}
```

*A daily plan at 2 AM India time with continuous backup, 35 day retention, a copy to the Hyderabad Region and a tag based selection.*

- **schedule and schedule_expression_timezone:** the cron expression runs at 2 AM in Asia/Kolkata, so nobody has to convert to UTC.
- **enable_continuous_backup:** for RDS, Aurora and S3 this gives point in time recovery inside AWS Backup, up to 35 days.
- **copy_action:** every recovery point is copied to a vault in ap-south-2, so a Region issue or a deleted primary vault does not take your backups with it.
- **selection_tag:** any resource tagged `backup = daily` joins the plan automatically.

---

## 4. Protect the Backups Themselves

Ransomware groups and angry insiders know that deleting backups is the first step. If one admin key can delete the database and its backups, you have one copy, not two.

```bash
aws backup put-backup-vault-lock-configuration \
  --backup-vault-name prod-vault \
  --min-retention-days 7 \
  --max-retention-days 400 \
  --changeable-for-days 3
```

*Lock the vault: recovery points must be kept at least 7 days and at most 400 days. After a 3 day grace period the lock becomes immutable.*

- **Governance mode:** set when you leave out `--changeable-for-days`. Users with special IAM permissions can still remove the lock. Good for testing your settings.
- **Compliance mode:** set with `--changeable-for-days` of at least 3. After that window, nobody, including the root user and AWS, can delete recovery points early or remove the lock.
- **Cross account copies:** copy recovery points to a vault in a separate backup account in AWS Organizations, so stolen production credentials cannot reach them.

> **Note**
> 
> Test retention numbers in governance mode first. A compliance mode lock with a wrong minimum cannot be undone, and you will pay to store those recovery points for the full period.

---

## 5. Point in Time Restore, Done Calmly

This is the restore Advik should have run on 9 October. First check how far back and how recently you can restore.

```bash
aws rds describe-db-instances \
  --db-instance-identifier shipments-db \
  --query 'DBInstances[0].[BackupRetentionPeriod,LatestRestorableTime]' \
  --output text
```

*Retention in days and the latest time you can restore to.*

Run a few minutes after the incident, it looked like this; your times will differ.

```plaintext
7	2026-10-09T11:41:13+00:00
```

The delete happened at 4:40 PM IST, which is 11:10 UTC. So the restore target is 11:09 UTC, one minute before. Always pass the subnet group, security groups and parameter group explicitly, because a restore does not copy them from the source.

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier shipments-db \
  --target-db-instance-identifier shipments-db-restore \
  --restore-time 2026-10-09T11:09:00Z \
  --db-subnet-group-name prod-db-subnets \
  --vpc-security-group-ids sg-0d41a7c9e2b583f16 \
  --db-parameter-group-name shipments-pg16 \
  --no-publicly-accessible

aws rds wait db-instance-available \
  --db-instance-identifier shipments-db-restore
```

*Restore to a new instance one minute before the bad delete, in the right network, then wait until it is available.*

![Recovery runbook in two rows. First row: Bad change found, note the exact time. Stop the damage, pause the job or writes. Restore to a new instance, one minute before, in yellow. Second row: Verify the data, with row counts and spot checks. Copy data back or switch the endpoint, in yellow. Service recovered, then fix the root cause, in black.](../images/aws-backup-recovery/1796033914546-30365400.png)

*Never restore over production. Restore beside it, check, then move data or traffic.*

Now there are two choices. If the whole database is bad, point the app at the restored instance or rename it. If only one table is damaged, like Advik's, copy the lost rows back so that orders created after 4:40 PM are not lost.

```bash
pg_dump -h shipments-db-restore.c8x2k1q9z7ab.ap-south-1.rds.amazonaws.com \
  -U app -d shipments -t public.shipments --data-only -Fc -f shipments.dump

pg_restore -h shipments-db.c8x2k1q9z7ab.ap-south-1.rds.amazonaws.com \
  -U app -d shipments --data-only -t shipments shipments.dump
```

*Dump only the shipments table data from the restored copy and load it into production. New rows have higher IDs, so nothing clashes.*

---

## 6. Restore Drills: Test Before You Need It

A restore you have never run has an unknown RTO. Advik scheduled a monthly drill that restores the latest automated snapshot, checks the data and deletes the copy, all in one script that runs from a CI job with a read only database user.

```bash
#!/usr/bin/env bash
set -euo pipefail

SRC="shipments-db"
DRILL="shipments-drill-$(date +%Y%m%d)"
START=$(date +%s)

SNAP=$(aws rds describe-db-snapshots \
  --db-instance-identifier "$SRC" --snapshot-type automated \
  --query 'sort_by(DBSnapshots,&SnapshotCreateTime)[-1].DBSnapshotIdentifier' \
  --output text)

aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier "$DRILL" \
  --db-snapshot-identifier "$SNAP" \
  --db-instance-class db.t4g.medium \
  --db-subnet-group-name prod-db-subnets \
  --vpc-security-group-ids sg-0d41a7c9e2b583f16 \
  --no-publicly-accessible >/dev/null

aws rds wait db-instance-available --db-instance-identifier "$DRILL"
echo "Restored $SNAP to $DRILL in $(( ($(date +%s) - START) / 60 )) minutes"

ENDPOINT=$(aws rds describe-db-instances --db-instance-identifier "$DRILL" \
  --query 'DBInstances[0].Endpoint.Address' --output text)
ROWS=$(psql "host=$ENDPOINT dbname=shipments user=drill_reader" -tAc \
  "select count(*) from shipments where created_at > now() - interval '2 days'")
echo "Shipments from the last 2 days in the copy: $ROWS"

aws rds delete-db-instance --db-instance-identifier "$DRILL" \
  --skip-final-snapshot --delete-automated-backups >/dev/null
echo "Drill instance deleted"
```

*Monthly restore drill: restore the newest automated snapshot, time it, count recent rows, then clean up.*

The first drill, on 10 November, printed this:

```plaintext
Restored rds:shipments-db-2026-11-09-20-34 to shipments-drill-20261110 in 23 minutes
Shipments from the last 2 days in the copy: 184213
Drill instance deleted
```

23 minutes is now a measured RTO for a full restore, not a guess. AWS Backup also has **restore testing**, which restores recovery points on a schedule and records the result, if you prefer a managed option.

---

## 7. Advik's Recovery Process, Step by Step

1. **Agree the targets:** RPO 5 minutes and RTO 1 hour for the shipments database, RPO 24 hours for internal tools.
2. **Tag everything:** every database, volume, table and bucket gets `backup = daily` or a documented reason why not.
3. **Central plan:** AWS Backup with continuous backup, 35 days retention and copies to ap-south-2.
4. **Lock it:** compliance mode vault lock and a copy into a separate backup account.
5. **Turn on the cheap safety nets:** S3 versioning on document buckets, deletion protection on RDS.
6. **Write the runbook:** the exact restore commands with the right subnet group, security groups and parameter group.
7. **Drill monthly:** run the restore script and record the time.

Two weeks after that drill, a junior engineer's script deleted about 4,000 invoice PDFs from S3. Advik listed the delete markers, removed them with a short loop and every invoice was back in 9 minutes. Nobody outside the team noticed.

> 💡 **What changed**
> 
> The backups were mostly the same. What changed was everything around them: clear targets, one policy, locked copies in another Region and a restore the team had already done many times.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a backup is only proven when a restore has worked and been timed.
- Reality: Multi-AZ copies a bad DELETE to the standby instantly; backups are what save you.
- Reality: backups in the same account and Region as production share its risks.
- Reality: RDS restores create a new instance that you must place and verify.

**❌ Cons**

- Myth: backups are on, so we are safe.
- Myth: a Multi-AZ database or a replica is a backup.
- Myth: snapshots in the same account are good enough.
- Myth: restoring is one click that puts the old database back in place.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never testing restores | RTO is unknown and the first restore is during an outage | Run a monthly drill and record the time |
| Retention of 1 day, the CLI default | A problem found on Monday cannot be undone | Match retention to how late problems are found, often 14 to 35 days |
| Restoring without network settings | New instance lands in the wrong subnet or security group | Pass subnet group, security groups and parameter group explicitly |
| Backups only in the source account | One stolen admin key deletes everything | Vault Lock plus copies to a separate account and Region |
| Forgetting non database data | S3 files and EBS volumes are lost | Use tag based AWS Backup plans for every resource type |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are RPO and RTO? | Data loss window versus downtime window, with a real example |
| Someone ran DELETE without WHERE in production RDS. What now? | Stop writes, PITR to a new instance before the time, verify, copy back |
| Is Multi-AZ a backup? | No, it replicates mistakes instantly; it protects availability, not data |
| How do you protect backups from ransomware? | Vault Lock compliance mode, cross account and cross Region copies, least privilege |
| How do you know backups work? | Scheduled restore drills or AWS Backup restore testing, with measured time |

#### A weak answer and a strong one

> We take daily snapshots of the database, so if something goes wrong we can restore it.

> I start from RPO and RTO. For our main PostgreSQL on RDS that was 5 minutes and 1 hour, so we used AWS Backup with continuous backup, 35 days retention, a compliance mode vault lock and copies to another Region and account. For a bad delete I restore to a new instance one minute before the event, verify it and copy the lost rows back. We drill that monthly, and our last full restore took 23 minutes.

The strong answer starts from targets, names the protection against deleted backups and gives a measured restore time.

---

## 10. Try This Today

These exercises stay inside the free tier if you clean up afterwards.

- **S3:** create a bucket, turn on versioning, upload a file, delete it, then bring it back by deleting its delete marker.
- **EBS:** create a snapshot of a free tier instance's root volume, then create a new volume from it in another AZ.
- **AWS Backup:** create an on demand backup of that volume from the AWS Backup console and run a restore job.
- **Write it down:** note how long each restore took. That is your first measured RTO.

---

## 11. Key Takeaways

- RPO is how much data you can lose; RTO is how long you can be down. Decide both first.
- RDS, DynamoDB and AWS Backup continuous backups give point in time recovery up to 35 days.
- Restores create new resources; pass network and parameter settings explicitly.
- Lock vaults and copy recovery points to another Region and account.
- Multi-AZ and replicas are not backups, and a backup is only proven by a timed restore.
- Next up is **Performance Optimization**, which shows how to find and fix slow parts of an AWS workload with metrics, caching and the right instance and storage choices.
