# Backup and Point-in-Time Recovery

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/backup-and-point-in-time-recovery

A school management software company in Jabalpur stores fees and marks and attendance for 600 schools. One Wednesday at 2:15 PM it deploys a release with a bug. A migration script marks every fee payment for the current term as unpaid. Parents start receiving reminder messages for fees they already paid. The team notices at 4 PM.

The database has replicas but they copied the bug instantly. The only backup is a nightly dump taken at 1 AM. Restoring it would throw away 15 hours of real payments and attendance and would take 6 hours. What the team really wants is the database exactly as it was at 2:14 PM. With a nightly dump that moment simply does not exist.

Backups protect against loss. PITR lets you choose which moment to go back to.

![Last night's base backup is restored and archived logs are replayed in order until the restore stops at 14:14:59 just before the bad release and the data is verified before the app is pointed at it](../images/backup-and-point-in-time-recovery/pitr.png)

*PITR rebuilds the database at any chosen second*

This topic explains **backups** and **PITR**. You will learn full and incremental and differential backups and the difference between logical dumps and physical copies and snapshots. You will also learn how log replay reaches any second and how to store and retain and test backups so they work when needed.

---

## 1. What Are Backups and Point in Time Recovery?

A **backup** is a copy of data stored separately so it can be restored after loss or damage. **Point in time recovery** or PITR restores a database to any chosen moment within a window such as any second in the last 14 days.

Backups answer the question can we get our data back. PITR answers the sharper question can we get our data back as it was at exactly 2:14 PM. That second question matters most for human errors and buggy releases where the damage happens at a known moment.

> 💡 **Think of a Bank Passbook**
> 
> A bank does not store just your current balance. It keeps every transaction in order. If a clerk's mistake changes your balance the bank can take last month's statement and replay each entry up to the moment before the mistake.
> 
> The statement is the base and the list of entries is the log. Together they rebuild the balance at any moment.
> 
> **PITR works the same way. A base backup plus a complete log of changes can rebuild the database at any second.**

---

## 2. Full and Incremental and Differential

Backups can copy everything or only what changed.

| Type | What It Copies | Backup Size and Time | Restore Needs |
|---|---|---|---|
| Full | All data | Largest and slowest | Just this one backup |
| Incremental | Changes since the last backup of any type | Smallest and fastest | The last full plus every incremental since |
| Differential | Changes since the last full backup | Grows each day until the next full | The last full plus the latest differential |

![A week where Sunday has a full backup of 800 GB and Monday to Saturday each have an incremental of 30 GB while transaction logs are archived continuously all week](../images/backup-and-point-in-time-recovery/week.png)

*A weekly full backup with daily incrementals and continuous logs*

A common schedule takes a full backup weekly and incrementals daily. Restores need several pieces in order which is slower and riskier. Differential backups trade larger daily backups for simpler restores.

Many modern tools use incremental forever. They take one full backup and then only incrementals. In the background they merge the pieces into a synthetic full backup so a restore never has to chain dozens of incrementals. Snapshot systems in the cloud work like this automatically.

![Restoring Thursday with incrementals needs the Sunday full backup plus Monday and Tuesday and Wednesday and Thursday incrementals while with differentials it needs only the Sunday full and Thursday's differential](../images/backup-and-point-in-time-recovery/restore-sets.png)

*What each scheme needs for a restore*

---

## 3. Logical and Physical Backups and Snapshots

How the data is copied matters as much as how often.

| Kind | How It Works | Strength | Weakness |
|---|---|---|---|
| Logical | Exports data as SQL or records such as pg_dump or mysqldump | Portable across versions and good for single tables | Slow to take and very slow to restore for large databases |
| Physical | Copies database files such as pg_basebackup or Percona XtraBackup | Fast restore and supports PITR | Tied to the database version and platform |
| Volume snapshot | The cloud copies the whole disk at a moment such as an EBS snapshot | Very fast to take and incremental by design | Must be consistent and restores a whole volume |

Logical dumps are fine for small databases and for moving data between systems. For anything large and important physical backups or snapshots combined with log archiving are the standard. The Jabalpur team's nightly logical dump of 800 GB took 3 hours to make and 6 hours to restore.

---

## 4. How PITR Works

Databases already write every change to a log before applying it. PostgreSQL calls it the write ahead log and MySQL calls it the binary log. The **Write-Ahead Logging** topic explains why. PITR reuses that log.

1. Take a physical base backup on a schedule such as every Sunday.
2. Archive every log segment to safe storage as soon as it fills. Segments are often a few MB and fill every few seconds on a busy database.
3. To recover restore the base backup into a new server.
4. Replay the archived logs in order to roll the data forward.
5. Stop at the chosen target such as 14:14:59 and open the database.

PostgreSQL takes the target through a recovery target time setting. MySQL users replay binary logs with a stop datetime option. Managed databases hide all of this behind a restore to point in time button.

The RPO for PITR is how far behind log archiving runs. If segments are shipped within a few seconds the RPO is a few seconds. The restore time depends on the size of the base backup plus how many logs must be replayed. That is why teams take base backups often enough that replay stays short.

---

## 5. Consistent Backups

A backup is only useful if the database can start from it.

- **Crash consistent:** the copy looks like the disk after a sudden power cut. Databases with a write ahead log can usually recover from that state.
- **Application consistent:** the database flushes and pauses writes briefly so the copy is clean. This is safer for systems without a good log.
- **Multi volume snapshots:** if data and logs live on different disks they must be snapshotted at the same instant or the copy may be unusable.

Database backup tools handle consistency for you. Raw disk snapshots need care such as using the cloud's multi volume snapshot feature or the database's own backup mode.

---

## 6. Where to Keep Backups

A backup stored next to the data it protects dies with it.

- **The 3 2 1 rule:** keep three copies on two kinds of storage with one copy in another location.
- **Another region:** copy backups automatically across regions.
- **Another account:** keep backups where production admins and attackers with production credentials cannot delete them.
- **Immutable retention:** lock backups so they cannot be deleted early as the **Immutable Storage** topic explains.
- **Encryption:** encrypt backups and protect the keys carefully. A backup whose key is lost is as good as no backup.

---

## 7. Retention

How long to keep backups balances cost against the chance of needing old data.

| Backup Set | Kept For | Purpose |
|---|---|---|
| Daily | 14 days | Recover from recent mistakes |
| Weekly | 8 weeks | Catch problems noticed late |
| Monthly | 12 months | Audits and year on year comparisons |
| Yearly | 7 years | Legal and financial record keeping |

This pattern is often called grandfather father son. PITR usually covers only the recent window such as 7 to 35 days because keeping every log forever is expensive. Older restores land on a daily or weekly backup instead of an exact second. Retention rules must also respect deletion laws as the **Data Retention and Lifecycle Policies** topic explains.

---

## 8. Restore Speed and Testing

A backup that nobody has restored is a hope and not a backup.

- **Estimate restore time:** data size divided by restore throughput. 800 GB at 400 MB per second is 2,000 seconds or about 33 minutes before log replay.
- **Restore in parallel:** physical copies and snapshots restore much faster than logical dumps.
- **Test monthly:** restore into an isolated server and run checks such as row counts and recent records and application smoke tests.
- **Automate verification:** a scheduled job can restore the latest backup and report success or failure every week.
- **Alert on missing pieces:** a gap in archived logs breaks PITR from that point on.

### 8.1 Watching Backups

Backups fail quietly unless someone watches them.

- **Age of the last good backup:** alert if it is older than expected.
- **Backup size trend:** a backup that suddenly shrinks by half often means data is missing from it.
- **Log archive lag:** alert if archived logs fall more than a minute behind.
- **Restore test results:** show the date and duration of the last successful restore on a dashboard.

---

## 9. Backups at Scale

Very large databases need extra care.

- **Take backups from a replica** so the primary is not slowed down.
- **Use incremental block level backups** that copy only changed blocks.
- **Throttle backup traffic** so it does not compete with user requests.
- **Split by table or tenant** so smaller pieces can be restored independently.

### 9.1 More Than Databases

Databases are not the only data worth protecting.

| Data | How to Protect It |
|---|---|
| Uploaded files | Object versioning plus replication to another region and account |
| Configuration and infrastructure | Stored in version control so any past state can be rebuilt |
| Secrets and keys | Exported securely to a protected vault with its own backups |
| Search indexes and caches | Rebuilt from the source of truth so they need no backup |

### 9.2 Cost

Backups and logs cost storage. Incremental backups keep daily cost low. Lifecycle rules can move monthly and yearly sets to cold storage classes as the **Storage Tiering** topic explains. Budget for the full retention period because old backups pile up quietly.

---

## 10. Managed Database Backups

Cloud databases make PITR easy to use.

| Service | What It Offers |
|---|---|
| Amazon RDS | Automated backups with point in time restore to any second in a window of up to 35 days into a new instance |
| Amazon Aurora MySQL | Backtrack rewinds the same cluster to an earlier moment within up to 72 hours |
| Google Cloud SQL and Azure databases | Automated backups and restore to any moment in a window |
| MongoDB Atlas | Continuous cloud backups restorable to a chosen moment |

Most managed restores create a new database rather than changing the existing one. The application must then be pointed at the new endpoint or the needed rows copied back. Manual snapshots are kept until you delete them so they suit long term retention.

---

## 11. Partial Restores

Restoring the whole database to 2:14 PM would also erase every good change made after it. Often only some data was damaged.

1. Restore to the target moment into a separate database.
2. Find the damaged rows such as fee payments changed by the bad migration.
3. Copy the correct values back into production.
4. Check whether any later legitimate changes touched those rows and reconcile them.

This keeps the rest of the system running and loses no good data. The **Disaster Recovery** topic discusses partial recovery further.

---

## 12. A Worked Example

The Jabalpur database is 800 GB and writes about 40 GB of transaction log per day.

> 💡 **Dry Run**
> 
> - **Old setup:** one logical dump at 1 AM. Recovering to 2:14 PM was impossible and a full restore took about 6 hours.
> - **New base backups:** a physical base backup every night taken from a replica.
> - **Log archiving:** log segments are shipped to object storage within seconds. About 40 GB a day is kept for 14 days which is about 560 GB.
> - **Restoring to 14:14:59:** restore last night's 800 GB base backup at about 400 MB per second in about 33 minutes. Replay about 22 GB of logs from 1 AM to 2:15 PM in about 15 minutes.
> - **Partial recovery:** from the restored copy the team copies the correct fee status for 210,000 payment rows back into production in a few minutes.
> - **Total time to fix:** about an hour with no loss of the real payments and attendance recorded after 2:15 PM.
> - **Safety:** backups and logs are copied to a second region and a separate account with 30 days of immutable retention.

| Measure | Nightly Logical Dump | Base Backups With Log Archiving |
|---|---|---|
| Restore to an exact second | Not possible | Any second in 14 days |
| Full restore time | About 6 hours | About 50 minutes |
| Good data lost in the incident | 15 hours | None with partial recovery |
| Backup load on production | Heavy at 1 AM | Taken from a replica |

---

## 13. Common Mistakes

Backup failures are discovered at the worst possible moment.

- **Treating replicas as backups:** they copy deletes and corruption instantly.
- **Never testing restores:** backups turn out to be broken or far too slow.
- **Gaps in archived logs:** PITR stops working from the first gap.
- **Backups in the same account and region:** one compromise or outage takes everything.
- **Lost encryption keys:** the backups exist but cannot be read.
- **Restoring the whole database for a small mistake:** good recent data is thrown away.

---

## 14. Questions Interviewers Ask

Backup questions appear in every storage and disaster recovery discussion. These answers cover the usual follow ups.

- **What is PITR?** Restoring a database to any chosen moment using a base backup plus archived transaction logs.
- **Full or incremental or differential?** Full is simplest to restore. Incremental is smallest. Differential sits in between.
- **Logical or physical backups?** Logical for portability and small data. Physical with logs for large databases and PITR.
- **Why are replicas not backups?** They copy every change including mistakes immediately.
- **Where should backups live?** In another region and another account with immutable retention and encryption.
- **How do you know backups work?** Automated restore tests with data checks on a regular schedule.

> **Golden Rule**
> 
> Keep a base backup and every log since so you can rebuild any second. Store them far from production and restore them often enough that you trust the result.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Backup | A separate copy for restoring after loss |
| PITR | Base backup plus log replay to any second |
| Full | Everything and simplest to restore |
| Incremental | Only what changed after the previous backup |
| Differential | Everything changed after the last full |
| Logical | Portable and slow for big data |
| Physical | Fast restore and enables PITR |
| Storage | 3 2 1 rule plus another account and immutability |
| Retention | Daily and weekly and monthly and yearly sets |
| Testing | Automated restores with checks |
| Partial restore | Fix only damaged rows from a restored copy |
