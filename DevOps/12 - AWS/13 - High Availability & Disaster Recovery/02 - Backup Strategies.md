# Backup Strategies

*AWS › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-backup-strategies

Samar ran DevOps for a logistics SaaS company in Ahmedabad that tracked about 60,000 shipments a day for courier partners. Backups existed, or so everyone believed. RDS kept automated backups for 7 days, a nightly script took EBS snapshots of three EC2 servers, and a few manual database snapshots sat in the console from older releases.

One Monday at 4:20 AM, the support team found the dashboard empty. An access key belonging to an old contractor had leaked in a public repository. Someone used it to delete the database, the snapshots and the EC2 volumes, and left a ransom note in an S3 bucket. Every backup lived in the same account, so the same key could delete all of them. The only thing left was a 6 day old export that a developer had copied to a laptop. Recovery took 31 hours, and courier partners had to re-enter 6 days of scans by hand. In the review, Samar wrote one line on the whiteboard: "We had copies. We did not have a strategy."

![Map of this topic. A black header node reads Backup Strategies and points to six parts. What a strategy is, copies you can restore, in yellow. Locked vaults, copies nobody can delete, in yellow. The 3-2-1 idea, RPO, retention and accounts. Restore testing, prove it before you need it. AWS Backup plans, rules, vaults and tags. And interview questions, what they really ask, in grey.](../images/aws-backup-strategies/1796034006162-192700816.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Backup Strategy Actually Is

> 💡 **In one line**
> 
> A backup strategy is a written, automated plan for which data gets copied, how often, how long each copy is kept, where the copies live so one failure cannot destroy them all, and how you regularly prove they restore.

A single snapshot is a backup. A strategy answers the harder questions. How much data can we afford to lose? Who can delete the copies? What if the account itself is compromised? When did we last restore one and time it?

It also helps to separate three ideas that people mix up. **Replication** keeps a live second copy, and it faithfully copies your mistakes too. A **snapshot** is a point in time copy of one resource. A **backup strategy** combines point in time copies, retention, isolation and testing, so you can go back to a moment before things went wrong.

---

## 2. The 3-2-1 Idea, Translated for AWS

The classic 3-2-1 rule says keep three copies of data, on two different kinds of storage, with one copy offsite. On AWS the wording changes but the idea holds.

| Classic rule | On AWS it means | Samar's setup after the incident |
|---|---|---|
| 3 copies | Live data plus at least two backups | RDS, daily backup, monthly backup |
| 2 kinds of storage | Different services or vaults, not one bucket | Prod vault plus a vault in another account |
| 1 offsite | Another account and usually another region | Backup account in ap-south-2, Hyderabad |
| Plus 1 immutable | Copies that cannot be deleted early | Vault Lock in compliance mode |
| Plus 0 errors | Restores tested on a schedule | Monthly restore test with timing |

Two numbers decide the schedule. **RPO** (recovery point objective) is how much data you can afford to lose, which sets backup frequency. **Retention** is how far back you might need to go, which is often set by audits or by how long a silent corruption can go unnoticed. Samar's team chose an RPO of 5 minutes for the database using point in time recovery, daily copies for 35 days and monthly copies for a year.

---

## 3. What to Back Up, and the Native Tool for Each

| Data | Native backup feature | Things to know |
|---|---|---|
| EBS volumes | Snapshots, incremental | First snapshot is full, later ones store only changed blocks |
| RDS and Aurora | Automated backups with point in time restore | Retention 1 to 35 days; restore creates a new instance |
| DynamoDB | Point in time recovery and on demand backups | PITR keeps up to 35 days of restore points |
| S3 | Versioning, Object Lock, AWS Backup for S3 | Versioning undoes deletes; Object Lock blocks them |
| EFS and FSx | AWS Backup | Restore whole file system or single files |
| Infrastructure | Terraform or CloudFormation in Git | Rebuild servers from code, back up only data |

Each service on its own is fine, but managing ten different schedules is how gaps appear. **AWS Backup** puts most of them under one policy, one set of vaults and one report.

---

## 4. AWS Backup Plans, Vaults and Selections

AWS Backup has three main pieces. A **backup vault** is a container that stores recovery points, encrypted with a KMS key. A **backup plan** holds rules: when to run, how long to keep, and where to copy. A **resource selection** says which resources the plan covers, usually by tag.

![Flow of an AWS Backup plan in two rows. First row: tagged resources with backup equals daily, then the backup plan with daily and monthly rules in yellow, then the prod vault in Mumbai keeping copies for 35 days. Second row: a copy action to the backup account in yellow, then a black locked vault in Hyderabad keeping copies for 90 days.](../images/aws-backup-strategies/1796034007670-25681178.png)

*Tag a resource and it is protected. Every daily copy also lands in a locked vault in a different account and region.*

```json
{
  "BackupPlanName": "prod-daily-monthly",
  "Rules": [
    {
      "RuleName": "daily",
      "TargetBackupVaultName": "prod-vault",
      "ScheduleExpression": "cron(0 20 * * ? *)",
      "StartWindowMinutes": 60,
      "CompletionWindowMinutes": 240,
      "Lifecycle": { "DeleteAfterDays": 35 },
      "CopyActions": [
        {
          "DestinationBackupVaultArn": "arn:aws:backup:ap-south-2:444455556666:backup-vault:locked-copies",
          "Lifecycle": { "DeleteAfterDays": 90 }
        }
      ]
    },
    {
      "RuleName": "monthly",
      "TargetBackupVaultName": "prod-vault",
      "ScheduleExpression": "cron(0 21 1 * ? *)",
      "StartWindowMinutes": 60,
      "CompletionWindowMinutes": 480,
      "Lifecycle": { "DeleteAfterDays": 365 }
    }
  ]
}
```

*plan.json: AWS Backup schedules use UTC, so 20:00 UTC runs at 1:30 AM IST. The daily rule copies every recovery point to the backup account.*

```json
{
  "SelectionName": "tag-backup-daily",
  "IamRoleArn": "arn:aws:iam::111122223333:role/service-role/AWSBackupDefaultServiceRole",
  "ListOfTags": [
    {
      "ConditionType": "STRINGEQUALS",
      "ConditionKey": "backup",
      "ConditionValue": "daily"
    }
  ]
}
```

*selection.json: any resource tagged backup = daily is included.*

```bash
aws backup create-backup-vault --backup-vault-name prod-vault \
  --encryption-key-arn arn:aws:kms:ap-south-1:111122223333:key/7f3a9c2e-1b4d-4e8f-a6c1-2d9e0b5f7a31

aws backup create-backup-plan --backup-plan file://plan.json

aws backup create-backup-selection \
  --backup-plan-id 8c2d6e4a-3f1b-4a7c-9e5d-0b6f2a8c4d17 \
  --backup-selection file://selection.json

aws ec2 create-tags --resources vol-0a1b2c3d4e5f67890 --tags Key=backup,Value=daily
```

*Create the vault, the plan and the selection, then tag a volume so the plan picks it up.*

The next morning, listing the vault shows what ran. This output is from Samar's account; your dates will differ.

```bash
aws backup list-recovery-points-by-backup-vault --backup-vault-name prod-vault \
  --query 'RecoveryPoints[].[ResourceType,CreationDate,Status]' --output text
```

```plaintext
EBS	2026-11-30T01:34:12.418000+05:30	COMPLETED
EBS	2026-11-30T01:35:47.902000+05:30	COMPLETED
RDS	2026-11-30T01:41:03.118000+05:30	COMPLETED
DynamoDB	2026-11-30T01:31:55.276000+05:30	COMPLETED
```

> **Note**
> 
> Cross account copies of encrypted RDS and EBS backups need a customer managed KMS key that the backup account is allowed to use. Backups encrypted with the default AWS managed key cannot be shared, so the copy job fails.

---

## 5. Locked Vaults: Copies Nobody Can Delete

Samar's original backups died because the attacker had the same permissions as the backup owner. The fix is a copy that no key, not even the root user, can delete before its time.

```bash
aws backup put-backup-vault-lock-configuration \
  --backup-vault-name locked-copies \
  --min-retention-days 7 \
  --max-retention-days 120 \
  --changeable-for-days 3

aws backup describe-backup-vault --backup-vault-name locked-copies
```

*Run in the backup account, in ap-south-2. After the 3 day grace period the lock becomes compliance mode and cannot be removed.*

```plaintext
{
    "BackupVaultName": "locked-copies",
    "BackupVaultArn": "arn:aws:backup:ap-south-2:444455556666:backup-vault:locked-copies",
    "Locked": true,
    "MinRetentionDays": 7,
    "MaxRetentionDays": 120,
    "LockDate": "2026-12-03T10:12:40.551000+05:30",
    "NumberOfRecoveryPoints": 4
}
```

- **Governance mode:** set the lock without `--changeable-for-days`. Users with the right IAM permission can still remove it. Good for trying things out.
- **Compliance mode:** set `--changeable-for-days` (at least 3). After that date nobody can change or delete the lock or delete recovery points early.
- **Separate account:** keep the locked vault in a dedicated backup account inside AWS Organizations, with almost nobody given access.

AWS Backup also offers a logically air gapped vault type, which is locked by default and can be shared to another account for recovery. For S3 data, **S3 Object Lock** gives the same write once, read many protection at the object level.

![Decision diagram. A black node asks what can destroy data, and branches to three causes. A mistake, a bad script or wrong delete, is answered by versioning and PITR, which roll back minutes. An attacker with a stolen admin key is answered by a locked vault in a separate account. A region event, a whole region down, is answered by a cross region copy so you can restore elsewhere. The three answers are yellow.](../images/aws-backup-strategies/1796034009091-536581008.png)

*Each threat needs a different kind of copy. A good strategy covers all three.*

---

## 6. Restore, Then Test the Restore

A backup you have never restored is a hope, not a backup. Most AWS restores create a new resource next to the original, so testing is safe for production.

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier shipments-db \
  --target-db-instance-identifier shipments-db-restore-test \
  --restore-time 2026-11-28T09:40:00Z \
  --db-instance-class db.t4g.medium

aws ec2 create-volume --snapshot-id snap-0f1e2d3c4b5a69788 \
  --availability-zone ap-south-1a --volume-type gp3
```

*Restore the database to an exact minute, and create a fresh volume from a snapshot. Neither touches the original.*

AWS Backup also has **restore testing**, where you define a restore testing plan that picks recent recovery points on a schedule, restores them, records how long each took and deletes the test resources afterwards. Samar added a small Lambda that runs a row count query against the restored database, so the test checks data, not just that an instance started.

| Test | How often | What you record |
|---|---|---|
| Automatic restore of each resource type | Weekly | Restore duration, success or failure |
| Data check on a restored database | Monthly | Row counts, latest timestamp |
| Full game day from the backup account | Twice a year | End to end time against your RTO |

---

## 7. Samar's Incident, Replayed Properly

Six months later, the security team ran a red team exercise. They gave a tester a copy of an admin key for the production account and one instruction: destroy the data. This is how it went.

1. **The attack:** the tester deleted the RDS instance, all EBS snapshots and the prod vault recovery points they could reach.
2. **The alarm:** EventBridge rules on AWS Backup and CloudTrail delete events paged the on call engineer within 4 minutes.
3. **The locked copies:** the vault in the backup account still held 30 daily copies. The stolen key had no access to that account, and the lock stops even its owners from deleting copies early.
4. **The restore:** the team copied last night's RDS recovery point back to a clean recovery account and restored it there.
5. **The gap:** to cut data loss below one night, they replayed the last few hours from the shipment event stream kept in S3 with Object Lock.
6. **The result:** shipment tracking was back in 2 hours and 10 minutes, compared with 31 hours the first time.

> 💡 **What changed**
> 
> Samar did not buy a new backup tool. The same AWS services were used, but the copies now lived in another account and region, were locked against deletion and were restored every week, so an attacker with full production access could not reach them.

---

## 8. Common Myths

**✅ Pros**

- Reality: replication copies deletes and corruption within seconds; you still need point in time copies.
- Reality: if the same key can delete production and backups, one leak destroys both.
- Reality: a backup only counts once you have restored it and timed the restore.
- Reality: EBS snapshots are incremental, so daily copies cost much less than full size every day.

**❌ Cons**

- Myth: Multi-AZ or cross region replication is already a backup.
- Myth: backups in the same account are safe because only admins can see them.
- Myth: if the backup job says COMPLETED, the data is recoverable.
- Myth: daily backups are too expensive because each one is a full copy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backups in the production account only | A leaked key deletes data and backups together | Copy to a separate backup account |
| No Vault Lock or Object Lock | Copies can be deleted early by anyone with access | Lock the backup vault in compliance mode |
| Default AWS managed KMS key | Cross account copy jobs fail | Use a customer managed key shared with the backup account |
| Forgetting the UTC schedule | Backups run at peak hours in India | Convert cron times from UTC to IST |
| Backing up servers instead of data | Huge, slow restores of whole machines | Rebuild servers from code, back up data |
| Never testing restores | Corrupt or missing backups found during the incident | Schedule restore tests and check the data |

---

## 10. Interview Questions on This Topic

Backup questions often come up as a scenario: "Your account is compromised. What survives?"

| Question | What a strong answer includes |
|---|---|
| Backup versus replication? | Replication copies mistakes; backups give point in time recovery |
| How do you protect backups from ransomware? | Separate account, Vault Lock compliance mode, Object Lock |
| How do you decide frequency and retention? | RPO sets frequency; audits and detection time set retention |
| How does AWS Backup work? | Vaults, plans with rules and copy actions, selections by tag |
| How do you know a backup works? | Scheduled restore tests, data checks, measured restore time |

#### A weak answer and a strong one

> We take daily snapshots of all our servers and RDS has automated backups turned on.

> We use AWS Backup with tag based selection. Daily copies stay 35 days in the prod vault and are copied to a locked vault in a separate backup account in Hyderabad for 90 days, with Vault Lock in compliance mode. RDS also has point in time recovery for a 5 minute RPO. Restore testing runs weekly, and our last full drill restored everything in about two hours.

The strong answer covers frequency, retention, isolation, immutability and testing, and ends with a measured number.

---

## 11. Try This Today

This fits in the free tier or costs a few rupees if you clean up the same day.

- **Create a vault:** in the AWS Backup console, make a vault called `lab-vault` using the default key.
- **Create a small EBS volume:** 1 GiB gp3, and tag it `backup=daily`.
- **Run an on demand backup:** from the console, then list recovery points with the CLI command above.
- **Restore it:** create a new volume from the recovery point and note how long it took.
- **Try a lock safely:** add a Vault Lock in governance mode (no `--changeable-for-days`), then remove it with `aws backup delete-backup-vault-lock-configuration`.
- **Clean up:** delete the restored volume, the recovery point, the original volume and the vault.

> **Note**
> 
> Never test compliance mode on a lab vault you want to delete soon. After the grace period, the lock and its retention cannot be undone.

---

## 12. Key Takeaways

- A backup strategy covers frequency, retention, isolation, immutability and restore testing, not just snapshots.
- Replication protects against outages; point in time backups protect against mistakes and attacks.
- AWS Backup ties it together with vaults, plans, copy actions and tag based selections.
- Keep a locked copy in a separate account and region so one stolen key cannot destroy everything.
- Test restores on a schedule and measure the time.
- Next up is **Disaster Recovery Strategies**, which uses these backups to plan how fast a whole system comes back, from backup and restore to active active.
