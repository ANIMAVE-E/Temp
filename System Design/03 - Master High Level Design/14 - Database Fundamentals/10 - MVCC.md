# MVCC

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/mvcc

A payments company in Madurai runs an end of day report at 10 PM. It reads every wallet balance and every transaction of the day and takes about 20 minutes. On their old database the report took read locks on the tables it scanned. Payments that tried to update a locked wallet had to wait. For 20 minutes every night customers saw payments spinning and timing out.

After moving to PostgreSQL the report and the payments run side by side. The report sees a perfectly consistent picture of 10 PM while payments keep updating balances. Nobody waits for anybody.

The new database keeps more than one version of a row. Each reader looks at the version that matches the moment it started.

![A report begins at 10:00 while a payment changes wallet 42 from 500 to 300 and commits at once and the report still reads 500 from its snapshot because both versions are kept](../images/mvcc/overview.png)

*Readers see a snapshot while writers keep working*

This topic explains **multi version concurrency control** or **MVCC**. You will learn how row versions and snapshots work and how PostgreSQL and MySQL store old versions differently. You will also learn the anomalies MVCC allows and why long transactions quietly bloat your database.

---

## 1. What Is MVCC?

MVCC is a way for a database to let many transactions read and write at the same time. Instead of overwriting a row in place it keeps the old version alongside the new one for some time. Each transaction reads from a **snapshot** that shows the data as it was at a particular moment.

The famous result is that **readers never wait for writers and writers never wait for readers**. Two writers changing the same row still have to take turns.

> 💡 **Think of a Notice Board With Dated Copies**
> 
> A college notice board shows the exam timetable. When the office changes it they pin the new copy on top but leave the older copies underneath with their dates.
> 
> A student who started copying the timetable at 9 AM keeps reading the 9 AM copy even if a new one is pinned at 9:05. The student's notes stay consistent. A student arriving at 9:10 reads the newest copy.
> 
> **MVCC is that board. Every reader sees the copy that was current when they started and the office never has to wait for readers to finish.**

---

## 2. The Problem MVCC Solves

Before MVCC most databases used locks for everything. A reader took a shared lock and a writer needed an exclusive lock. The two could not be held at once.

| Who Is Working | Lock Based Database | MVCC Database |
|---|---|---|
| Reader then writer on the same row | Writer waits for the reader | Both proceed |
| Writer then reader on the same row | Reader waits for the writer | Reader sees the old version |
| Two writers on the same row | Second writer waits | Second writer still waits |
| Long report during busy hours | Blocks updates for its whole run | Runs on a snapshot with no blocking |

Most modern databases use MVCC including PostgreSQL and MySQL's InnoDB engine and Oracle and SQL Server with snapshot isolation turned on and MongoDB's WiredTiger engine.

---

## 3. How It Works

PostgreSQL shows the idea most directly so the steps below follow it. Other databases use the same principles with different storage.

1. Every transaction gets an increasing transaction ID such as T205.
2. Every row version records who created it in a hidden field called xmin and who deleted or replaced it in a field called xmax.
3. An update does not change the row in place. It marks the old version as ended by this transaction and writes a brand new version created by this transaction.
4. When a transaction takes a snapshot it records which transactions had committed at that moment.
5. When it reads a row it walks the versions and picks the one whose creator had committed before the snapshot and whose ender had not.

![Three versions of one wallet row with balances 500 and 300 and 450 created and ended by different transactions where snapshots at T150 and T250 and T400 each see a different version](../images/mvcc/versions.png)

*Each snapshot sees the version that was current at its moment*

Walk through the picture. A transaction whose snapshot was taken at T150 knows that T100 had committed and T205 had not even started. Version 1 was created by T100 and its ender T205 is invisible to this snapshot so version 1 is the one it reads. A snapshot at T250 sees T205 as committed so version 1 has ended and version 2 is the answer. A snapshot at T400 sees both T205 and T310 as committed and reads version 3.

A delete works the same way. It simply sets xmax on the current version and adds no fresh version. The row disappears for snapshots taken after the delete commits and stays visible for older snapshots.

---

## 4. Where Old Versions Live

Databases keep old versions in one of two places. The choice shapes their behaviour.

| Approach | Used By | How It Works | Side Effect |
|---|---|---|---|
| New versions in the table | PostgreSQL | Every update writes a new row version in the table and the old one stays until cleanup | Tables and indexes grow with dead versions until VACUUM removes them |
| Old versions in an undo log | MySQL InnoDB and Oracle | The row is updated in place and the previous value is copied to an undo log that readers can follow | Long transactions make the undo log grow and old reads get slower |

InnoDB stores two hidden fields in each row. One records the last transaction that changed it and one points to the previous version in the undo log. A reader whose snapshot is older follows that pointer chain back until it finds a version it may see. Oracle works similarly and reports the error snapshot too old when the needed undo has already been overwritten.

PostgreSQL has an optimisation called HOT updates. When an update changes no indexed column and the page has free space the new version goes on the same page and the indexes do not need new entries. This makes frequent updates much cheaper.

---

## 5. Snapshots and Isolation Levels

When a transaction takes its snapshot depends on the isolation level.

| Isolation Level | Snapshot Taken | What You See |
|---|---|---|
| Read Committed | At the start of every statement | Each query sees all data committed before it began |
| Repeatable Read or Snapshot Isolation | Once at the first query of the transaction | Every query in the transaction sees the same frozen picture |
| Serializable | Like Repeatable Read plus extra checks | Results as if transactions ran one at a time |

PostgreSQL defaults to Read Committed. MySQL InnoDB defaults to Repeatable Read. The Madurai report runs in Repeatable Read so all its queries agree with each other even though they run over 20 minutes. Under Read Committed the totals query and the details query could see different moments and fail to add up.

The **ACID Transactions** topic covers isolation levels and their anomalies from the transaction point of view.

---

## 6. When Two Writers Collide

MVCC does not let two transactions change the same row at the same time. The second writer waits for a row lock until the first commits or rolls back. What happens next depends on the database and isolation level.

- **PostgreSQL Read Committed:** the second writer re-reads the newest version and applies its update on top.
- **PostgreSQL Repeatable Read:** the second writer gets an error that says it could not serialize access because of a concurrent change. The application must retry the whole transaction.
- **MySQL Repeatable Read:** reads use the snapshot but updates apply to the latest committed version. Code that computed a new value from an old read can overwrite a newer change.

This is why updates such as add 100 to the balance should be written as one statement that reads and writes together. Reading the balance into code and writing back a computed value invites lost updates. The **Optimistic vs Pessimistic Locking** topic covers the patterns for avoiding lost updates.

---

## 7. Write Skew

Snapshot isolation prevents many anomalies but not all. The best known gap is **write skew**. Two transactions read the same data and then update different rows based on what they read. Neither sees the other's change.

![Asha's and Vikram's requests both see 2 doctors on call then each takes one doctor off call and both commit under snapshot isolation so nobody is on call](../images/mvcc/write-skew.png)

*Write skew lets two valid looking changes break a rule together*

The hospital rule says at least one doctor must be on call. Asha and Vikram are both on call and both ask to leave at the same moment. Each request checks that two doctors are on call so leaving looks safe. They update different rows so no row lock conflict happens. Both commit and the ward has nobody.

There are three common fixes. Lock the rows you read with SELECT FOR UPDATE. Write the rule as a constraint the database can enforce. Or use the Serializable level. PostgreSQL has used Serializable Snapshot Isolation since version 9.1. It tracks what each transaction read and aborts one of them when a dangerous pattern appears.

---

## 8. Cleaning Up Old Versions

Old versions cannot stay forever. Once no running transaction could ever need a version it is dead and its space can be reused.

### 8.1 VACUUM in PostgreSQL

PostgreSQL's VACUUM scans tables and marks dead versions as free space. A background process called autovacuum runs it automatically when enough rows have changed. VACUUM normally does not shrink the file on disk. It makes space reusable for future rows.

Autovacuum starts on a table once dead rows pass a share of its size which defaults to 20%. On a table with 100 million rows that means waiting for 20 million dead versions. Large busy tables usually get a much smaller per table setting such as 1% so cleanup runs early and in small batches.

### 8.2 Purge in InnoDB

InnoDB runs purge threads that discard undo records nobody needs any more. The metric called history list length shows how many are waiting. A rising number means something is holding old snapshots open.

### 8.3 Long Transactions Block Cleanup

A version is dead only when it is older than every open snapshot. One transaction left open for six hours forces the database to keep every version created in those six hours across every table. Tables bloat and queries slow down. A common culprit is a session that started a transaction and then went idle without committing.

### 8.4 Transaction ID Wraparound

PostgreSQL transaction IDs are 32 bit numbers so they wrap around after about two billion transactions. To stay safe VACUUM freezes old rows so they count as visible to everyone. If freezing falls too far behind PostgreSQL stops accepting writes to protect data. Healthy autovacuum prevents this but very busy databases need it tuned.

---

## 9. Snapshots at Work

Snapshots are useful well beyond avoiding locks.

- **Consistent backups:** pg_dump reads the whole database from one snapshot so the backup is consistent while the app keeps writing. mysqldump does the same for InnoDB with its single transaction option.
- **Long reports:** as in the Madurai story a report in Repeatable Read gives totals that match its details.
- **Read replicas:** replicas apply changes from the primary while serving reads from their own snapshots.

Indexes interact with versions too. In PostgreSQL an index entry can point to versions that are no longer visible. A query that wants to answer from the index alone must check a visibility map that VACUUM maintains. Tables that are vacuumed often get faster index only scans.

---

## 10. MVCC Beyond Classic Databases

The same idea appears across modern systems.

| System | How It Uses Versions |
|---|---|
| CockroachDB and Spanner | Each version carries a timestamp and reads can ask for data as of a past time |
| MongoDB WiredTiger | Readers use snapshots while writers create new versions in memory |
| etcd | Every change creates a new revision and old revisions stay until compaction |
| Git | Every commit is a new version and nothing is overwritten |

Timestamp based versions also enable time travel queries. CockroachDB can answer a query as of five minutes ago which is handy for consistent backups and for recovering from mistakes.

---

## 11. A Worked Example

The Madurai database handles about 2,000 payment updates per second. The wallets table holds 5 million rows of about 100 bytes each so it starts near 500 MB.

> 💡 **Dry Run**
> 
> - **The report:** runs for 20 minutes in Repeatable Read. Payments continue at full speed because the report reads from its snapshot.
> - **Versions created during the report:** 2,000 updates per second × 1,200 seconds = 2.4 million old versions that must stay while the report runs.
> - **Extra space:** 2.4 million × about 100 bytes = about 240 MB. Autovacuum frees it soon after the report ends.
> - **The incident:** a support tool opened a transaction at 2 PM and an engineer left it idle. Old versions piled up until midnight.
> - **Ten hours of versions:** 2,000 × 36,000 seconds = 72 million dead versions or about 7 GB that VACUUM was not allowed to clean.
> - **Impact:** the wallets table and its indexes grew many times over and lookups slowed as queries stepped over dead versions.
> - **The fix:** set idle_in_transaction_session_timeout to 5 minutes and alert on any transaction older than 30 minutes.

| Situation | Old Versions Held | Extra Space |
|---|---|---|
| No long transactions | A few seconds of updates | Tiny |
| 20 minute report | About 2.4 million | About 240 MB for a short time |
| Idle transaction for 10 hours | About 72 million | About 7 GB plus index bloat |

---

## 12. Monitoring MVCC Health

A few numbers reveal most MVCC problems early.

- **Oldest open transaction:** pg_stat_activity in PostgreSQL shows when each session's transaction began.
- **Idle in transaction sessions:** sessions in this state hold snapshots and block cleanup.
- **Dead rows per table:** PostgreSQL tracks them in pg_stat_user_tables as n_dead_tup.
- **Autovacuum activity:** how often it runs on the busiest tables and whether it keeps up.
- **History list length:** the InnoDB measure of undo waiting for purge.
- **Transaction ID age:** how close PostgreSQL is to needing an aggressive freeze.

---

## 13. Common Mistakes

MVCC works quietly until a few habits break it.

- **Leaving transactions open:** a forgotten session blocks cleanup for every table.
- **Wrapping a whole HTTP request in a transaction:** slow external calls keep snapshots open far longer than needed.
- **Turning off autovacuum:** dead versions pile up and wraparound risk grows.
- **Read modify write in code:** lost updates slip through at the default isolation level.
- **Assuming snapshot isolation is serializable:** write skew still breaks rules that span rows.
- **Updating rows that did not change:** each update still creates a new version and more cleanup work.

---

## 14. Questions Interviewers Ask

MVCC comes up in database internals rounds and whenever a design mixes long reads with busy writes. These answers cover the usual follow ups.

- **What does MVCC give you?** Readers and writers do not block each other because readers use a snapshot of older versions.
- **How does a reader know which version to see?** Each version records which transaction created and ended it. The reader picks the one visible to its snapshot.
- **How do PostgreSQL and MySQL differ?** PostgreSQL writes new versions into the table and cleans up with VACUUM. InnoDB updates in place and keeps old versions in an undo log.
- **Does MVCC stop two writers from conflicting?** No. Writers to the same row still wait on a row lock.
- **What is write skew?** Two transactions read shared data and update different rows so a rule across rows breaks. Serializable isolation or explicit locks prevent it.
- **Why are long transactions dangerous?** They hold old snapshots so cleanup cannot remove dead versions and tables bloat.

> **Golden Rule**
> 
> MVCC lets every reader see a stable snapshot while writers keep working. Keep transactions short so old versions can be cleaned up and use stronger isolation when a rule spans several rows.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| MVCC | Keep several row versions and read from a snapshot |
| Main benefit | Reads never wait for writes and writes never wait for reads |
| Version fields | Created by xmin and ended by xmax in PostgreSQL |
| PostgreSQL storage | New versions in the table cleaned by VACUUM |
| InnoDB storage | Update in place with old versions in the undo log |
| Read Committed | New snapshot for each statement |
| Repeatable Read | One snapshot for the whole transaction |
| Writer conflict | Row lock and sometimes a serialization error |
| Write skew | Snapshot isolation gap fixed by Serializable or locks |
| Long transactions | Block cleanup and cause bloat |
| Wraparound | 32 bit IDs need regular freezing |
