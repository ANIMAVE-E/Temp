# RPO

*AWS › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rpo

Anaya ran infrastructure for a digital lending startup in Chennai that approved small business loans in under ten minutes. The core database was PostgreSQL on a single EC2 instance, and a cron job ran `pg_dump` at 1:00 AM every night and pushed the file to S3. The team called this "our backup" and moved on to building features.

One Thursday at 4:40 PM, a developer ran a migration that was meant for staging. It rewrote the status column of the `loan_applications` table, and thousands of rows were wrong in a second. Anaya restored the 1:00 AM dump. The database came back, but 15 hours and 40 minutes of work was gone: about 3,800 applications, many with uploaded bank statements and KYC checks. The operations team spent three days calling customers to collect everything again. Nobody had ever asked how much data the company could afford to lose. The answer, it turned out, was "almost none".

![Map of this topic. At the top is RPO, in black. Below it, in a dashed box, are six parts. What RPO means, data loss measured in time. Measure it on RDS, using LatestRestorableTime. Setting the target, based on the cost of lost data. Backup plans and alarms, Anaya's fix. AWS options per RPO, for hours, minutes and seconds. And interview questions, what they really ask.](../images/aws-rpo/1796023703807-940709305.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RPO Means

> 💡 **In one line**
> 
> RPO, the recovery point objective, is the maximum amount of data a business agrees it can lose in a disaster, measured as time: an RPO of 15 minutes means that after recovery, at most the last 15 minutes of changes may be missing.

RPO looks *backwards* from the moment things break. If your last usable copy of the data is from 1:00 AM and the disaster hits at 4:40 PM, you lose everything written in between, no matter how quickly you restore. Speed of recovery is a different number, RTO, and it is the next lesson.

Two terms help keep this clear:

- **RPO target:** what the business says it can tolerate, for example 5 minutes for loan applications.
- **Actual RPO:** what your setup really delivers, set by how often recovery points are created plus any copy or replication lag.

Anaya's actual RPO was up to 24 hours, because a dump ran once a day. The target, once someone asked, was 5 minutes.

---

## 2. How Data Loss Happens on a Timeline

![Timeline of Anaya's data loss, from top to bottom. First row: the last recovery point was the 1:00 AM nightly dump, then writes keep coming with 3,800 loan applications. Second row: the disaster, in black, a bad migration at 4:40 PM, then a restore back to 1:00 AM. At the bottom, in yellow: data lost, 15 hours 40 minutes.](../images/aws-rpo/1796023704565-829633352.png)

*Everything written after the last recovery point is at risk. That gap is your real RPO.*

Worst case data loss is roughly the gap between recovery points plus any delay in getting the copy somewhere safe. A backup every hour that takes 20 minutes to copy to another Region gives about 80 minutes of exposure for a Region level event, not 60.

> RPO is not how often you back up. It is how old your newest usable copy is at the worst possible moment.

---

## 3. Setting the Right RPO

RPO is a business decision with a price tag. The question to ask product and finance is simple: if we lose the last N minutes of this data, what does it cost us, and who has to fix it by hand?

| Data | Cost of losing an hour | Sensible RPO |
|---|---|---|
| Loan applications and payments | Customers redo KYC, money may be wrong | Seconds to 5 minutes |
| User sessions and carts | Users log in again, some carts lost | Minutes |
| Uploaded documents in S3 | Customers upload again | 15 minutes |
| Analytics events | Small gap in dashboards | Hours |
| Nightly reports | Rerun the job | 24 hours |

A shorter RPO almost always means more replication, more storage or a more expensive database setup. Setting a 1 second RPO for analytics wastes money. Setting 24 hours for payments, as Anaya's company had done without realising, is far more expensive in the end.

---

## 4. AWS Options for Each RPO

Each AWS data service has its own ways to create recovery points. These are the common ones and the RPO they usually give.

| Mechanism | What it does | Typical RPO |
|---|---|---|
| AWS Backup scheduled backups | Snapshots of EBS, RDS, DynamoDB, EFS and more; hourly is the most frequent schedule | 1 hour or more |
| RDS automated backups | Daily snapshot plus transaction logs, restore to any second in the retention window | Usually within the last 5 minutes |
| RDS cross Region backup replication | Copies snapshots and logs to another Region for point in time restore there | Minutes, Region level |
| Aurora Global Database | Storage level replication to other Regions | Typically under 1 second |
| DynamoDB point in time recovery | Restore a table to any second, up to 35 days back | Seconds, within the Region |
| DynamoDB global tables | Multi Region replicas of a table | Typically about a second |
| S3 versioning and Cross-Region Replication | Old versions kept, objects copied; Replication Time Control is built to copy 99.99% within 15 minutes | Minutes |

![Decision diagram for RPO. At the top, in black, the question: how much data can we lose? It splits three ways. Hours leads to AWS Backup schedules and cross Region copies. Minutes, in yellow, leads to RDS point in time restore and backup replication. Seconds leads to Aurora Global Database and DynamoDB global tables. The minutes branch leads to a final black box: always add PITR, because replicas copy mistakes too.](../images/aws-rpo/1796023705414-771266565.png)

*Pick the branch from the target, then make sure you can also go back in time.*

---

## 5. Replication Is Not a Backup

Anaya's first idea was a read replica in another Availability Zone. It would have had near zero lag, and it would have been useless. The bad migration would have reached the replica within a second, because a replica faithfully copies every write, including the wrong ones.

> 💡 **Two kinds of disaster**
> 
> Infrastructure loss (a server, a zone or a Region goes away) is solved by replicas and copies in another place. Logical corruption (a bad migration, a wrong DELETE, ransomware) is solved only by going back in time to a point before the damage. A real RPO plan covers both.

So every important data store needs two things: replication for location failures and point in time recovery (PITR) for mistakes. On RDS, automated backups give you PITR; on DynamoDB you turn on PITR per table; on S3 you turn on versioning.

---

## 6. Measuring RPO on RDS

Anaya moved the database to Amazon RDS for PostgreSQL with a 14 day backup retention period. RDS tells you exactly how far back the newest recovery point is.

```bash
aws rds describe-db-instances \
  --db-instance-identifier loans-prod \
  --query "DBInstances[0].[BackupRetentionPeriod,LatestRestorableTime]" \
  --output text
```

*`LatestRestorableTime` is the newest moment you can restore to. The gap between it and now is your current in Region RPO.*

```plaintext
14	2026-11-20T11:37:42+00:00
```

This was run at 11:41 UTC, so the newest restorable point was about four minutes old. That matches what RDS normally gives, since transaction logs are uploaded every few minutes. To recover from a bad migration, you restore to a time just before it, into a *new* instance:

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier loans-prod \
  --target-db-instance-identifier loans-restore-1639 \
  --restore-time 2026-11-20T11:09:00Z \
  --db-instance-class db.r6g.large \
  --query "DBInstance.[DBInstanceIdentifier,DBInstanceStatus]" \
  --output text
```

```plaintext
loans-restore-1639	creating
```

The original database stays untouched. You compare the two, copy back the rows you need, or switch the app to the restored instance. The restore time is in UTC, so 11:09 UTC is 4:39 PM in India.

---

## 7. An AWS Backup Plan for the Region Level RPO

RDS automated backups live in the same Region as the database. For a Region level event, Anaya added an AWS Backup plan that snapshots every hour and copies each snapshot to a vault in Hyderabad (`ap-south-2`).

```json
{
  "BackupPlanName": "loans-db-hourly",
  "Rules": [
    {
      "RuleName": "hourly-with-dr-copy",
      "TargetBackupVaultName": "loans-vault",
      "ScheduleExpression": "cron(0 * * * ? *)",
      "ScheduleExpressionTimezone": "Asia/Kolkata",
      "StartWindowMinutes": 60,
      "CompletionWindowMinutes": 120,
      "Lifecycle": {
        "DeleteAfterDays": 7
      },
      "CopyActions": [
        {
          "DestinationBackupVaultArn": "arn:aws:backup:ap-south-2:111122223333:backup-vault:loans-dr-vault",
          "Lifecycle": {
            "DeleteAfterDays": 7
          }
        }
      ]
    }
  ]
}
```

*plan.json: an hourly rule in Indian time, kept 7 days, with every snapshot also copied to the DR vault.*

- **ScheduleExpression:** AWS cron has six fields: minutes, hours, day of month, month, day of week, year. `cron(0 * * * ? *)` means minute 0 of every hour.
- **StartWindowMinutes:** how long AWS Backup may wait before starting the job. Sixty is the minimum, which is part of why hourly backups give roughly an hour or more of RPO.
- **CopyActions:** copies each recovery point to another vault. Put that vault in another Region, and ideally another account.

```bash
aws backup create-backup-plan --backup-plan file://plan.json
```

```plaintext
{
    "BackupPlanId": "8f2c1e4a-63b7-4d0e-9a51-2c7f0b6d9e13",
    "BackupPlanArn": "arn:aws:backup:ap-south-1:111122223333:backup-plan:8f2c1e4a-63b7-4d0e-9a51-2c7f0b6d9e13",
    "CreationDate": "2026-11-20T17:12:05.418000+05:30",
    "VersionId": "ZTdhMzI0ZGQtNWFiYy00NjQ4LWE5ZjctMGI3ZWQ1YjRmMTI4"
}
```

A plan does nothing until resources are assigned, so the next step is `aws backup create-backup-selection` with the database ARN or a tag such as `backup=hourly`. For an even tighter Region level RPO, RDS can also replicate automated backups to another Region with `aws rds start-db-instance-automated-backups-replication`, which allows point in time restore in Hyderabad too.

---

## 8. Alarm When the RPO Slips

An RPO target is only met if someone notices when replication falls behind. Each replicating service publishes a lag metric in CloudWatch:

- **RDS read replicas:** `ReplicaLag` in seconds.
- **Aurora Global Database:** `AuroraGlobalDBReplicationLag` in milliseconds.
- **S3 replication:** `ReplicationLatency`, once replication metrics are enabled on the rule.
- **DynamoDB global tables:** `ReplicationLatency` per Region pair.

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name loans-dr-replica-lag \
  --namespace AWS/RDS \
  --metric-name ReplicaLag \
  --dimensions Name=DBInstanceIdentifier,Value=loans-dr-replica \
  --statistic Maximum \
  --period 60 \
  --evaluation-periods 3 \
  --threshold 300 \
  --comparison-operator GreaterThanThreshold \
  --alarm-actions arn:aws:sns:ap-south-2:111122223333:oncall \
  --region ap-south-2
```

*Alert if the replica is more than 300 seconds (the 5 minute RPO) behind for 3 minutes in a row.*

> **Note**
> 
> Also alarm on failed backup jobs. AWS Backup sends job state changes to EventBridge, and a failed hourly job quietly doubles your RPO until someone looks.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: RPO is set by the age of your newest usable copy, including copy lag.
- Reality: replicas copy bad writes instantly, so you also need point in time recovery.
- Reality: each data store gets its own RPO based on what losing it costs.
- Reality: an untested restore may not work at all, which makes the real RPO unknown.

**❌ Cons**

- Myth: we back up daily, so our RPO is fine.
- Myth: a read replica means we can never lose data.
- Myth: one RPO number covers the whole company.
- Myth: if backup jobs succeed, restores will too.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only nightly dumps | Up to 24 hours of data lost | Use RDS PITR or continuous backup for important data |
| Trusting replicas for corruption | The bad write is copied everywhere | Keep PITR and versioning alongside replication |
| Restoring over the live database | Good recent rows are destroyed too | Restore into a new instance and copy data back |
| Mixing up UTC and IST | Restore lands 5.5 hours off | Convert the incident time to UTC before restoring |
| No alarm on lag or failed jobs | RPO drifts silently for days | Alarm on ReplicaLag and failed backup jobs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RPO? | Maximum acceptable data loss measured in time, looking back from the disaster |
| How is it different from RTO? | RPO is data lost, RTO is time down; they are set and met separately |
| How do you get RPO under 5 minutes on RDS? | Automated backups with PITR, cross Region backup replication or a replica, lag alarms |
| Is a replica a backup? | No, it copies mistakes; you need point in time recovery too |
| How do you prove your RPO? | Regular restore tests, LatestRestorableTime checks, lag metrics |

#### A weak answer and a strong one

> RPO is how often we take backups. Ours is daily.

> RPO is the most data we can lose, measured in time from the failure. For our loans database it is 5 minutes. RDS automated backups give point in time restore, and I check LatestRestorableTime. Hourly AWS Backup copies go to Hyderabad for Region level events, and an alarm fires if replica lag passes 300 seconds. We test a restore every month.

The strong answer gives a number, the mechanisms behind it, how it is monitored and how it is proven.

---

## 11. Anaya's Second Incident

Three months later, a support script ran a `DELETE` with the wrong filter at 3:12 PM and removed about 1,200 rows. This time the steps were written down:

1. Note the incident time in IST and convert it to UTC: 3:12 PM is 09:42 UTC.
2. Check `LatestRestorableTime` to confirm the window is covered.
3. Restore to 09:41 UTC into a new instance with `restore-db-instance-to-point-in-time`.
4. Export the 1,200 missing rows from the restored instance and insert them into production.
5. Verify counts, then delete the temporary instance.

The whole thing took 35 minutes and not a single loan application was lost. The extra cost of the new setup was about ₹9,000 a month, a fraction of what three days of calling customers had cost.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Free tier lab:** create a free tier eligible RDS PostgreSQL instance with automated backups on, insert a few rows, wait ten minutes, delete one row, then restore to a time before the delete into a new instance and find the row again.
- **Measure:** run `describe-db-instances` and compare `LatestRestorableTime` with the current UTC time.
- **Clean up:** delete both instances when done so you stay within the free tier.

#### Key Takeaways

- RPO is the maximum acceptable data loss, measured as time back from the disaster.
- Actual RPO is the age of your newest usable copy plus any copy or replication lag.
- Set RPO per data store, based on what losing that data really costs.
- Replication covers lost infrastructure; point in time recovery covers mistakes and corruption.
- Watch lag metrics and failed backup jobs, and test restores, or the RPO is only a hope.
- Next up is **RTO**, which looks at the other half: how long it takes to get users back, and how to shrink every step of that time.
