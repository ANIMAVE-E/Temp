# Database Backup

*Database Design › Database Reliability & Security*

Source: https://algorithmxlr8.io/database-design/database-backup

Disks fail and people run the wrong query. A backup is a copy you can restore when the live data is gone or wrong.

![Nightly base backup and log archive go to encrypted storage in another region](../images/database-backup/overview.png)

*Base backup plus log archive plus restore tests.*

You will compare logical and physical backups and learn point in time recovery (PITR) along with RPO and RTO.

---

## 1. Understanding the Words

Five terms carry this lesson.

- **Logical backup:** SQL or rows exported by a tool like pg_dump or mysqldump.
- **Physical backup:** A copy of the data files made by pg_basebackup or a disk snapshot.
- **PITR:** Restoring a base backup and replaying the log up to a chosen moment.
- **RPO:** Recovery point objective. How much recent data you can afford to lose.
- **RTO:** Recovery time objective. How long you can stay down while restoring.

> 💡 **Think of It Like This**
> 
> In a video game you load your last save point and replay your moves. You stop one move before the fall that ended the run.
> 
> **The save point is the base backup. The recorded moves are the WAL or binlog. Stopping one move early is PITR.**

---

## 2. Logical Against Physical

Both are useful and big systems keep both.

| Point | Logical | Physical |
|---|---|---|
| Tools | pg_dump and mysqldump | pg_basebackup and snapshots |
| Size | Small and compresses well | Full data files with indexes |
| Speed on large data | Slow to take | Fast to take |
| Restore time | Slow because indexes rebuild | Fast because files are copied back |
| Best for | One table or a version upgrade | Whole server recovery and PITR |

```bash
pg_dump -Fc -d shopdb -f shopdb.dump
pg_restore -d shopdb_restore shopdb.dump
mysqldump --single-transaction shopdb > shopdb.sql
pg_basebackup -D /backups/base -Ft -z -X stream
echo "restore_command = 'cp /archive/%f %p'" >> postgresql.conf
echo "recovery_target_time = '2026-03-14 11:41:59'" >> postgresql.conf
touch recovery.signal
mysqlbinlog --stop-datetime="2026-03-14 11:41:59" binlog.000042 | mysql shopdb
```

On managed services like Amazon RDS the automated backups and manual snapshots do this work and still need restore tests.

---

## 3. Point in Time Recovery

A nightly backup alone loses everything since last night.

Archive every WAL segment or binlog file as it fills. To recover restore the base backup and replay the log up to a target time just before the mistake.

![Log replay from the 02:00 copy stops at 11:41:59 before the bad DELETE](../images/database-backup/pitr.png)

*Replay stops one second before the damage.*

Say RPO is 5 minutes and RTO is 1 hour. Log archiving every minute meets the RPO. A restore drill that finishes in 40 minutes proves the RTO.

---

## 4. Rules That Make Backups Real

A backup you never restored is only a hope.

- **3 2 1 rule:** three copies on two kinds of storage with one copy offsite.
- Encrypt backups and keep one copy in another region or another cloud account.
- Schedule restore tests and time them against your RTO.

- **Replica**: Copies every change in seconds so a DROP TABLE replicates too. See Database Replication.
- **Backup**: A frozen copy from the past that survives those mistakes.

![A dropped table vanishes on the replica but an older backup restores it](../images/database-backup/replica.png)

*Replicas copy mistakes and backups undo them.*

> **Golden Rule**
> 
> Golden Rule: replicas and HA failover keep you online and only backups bring back lost data.

---

## 5. A Real Story: The Dairy Ledger

A dairy cooperative in Rewari logs milk from 3,000 farmers.

> 💡 **Step by Step**
> 
> - At 11:42 developer Dhruvan Chahar ran a DELETE without a WHERE on milk entries.
> - Owner Malvika Kadyan approved a restore of the 02:00 base backup with WAL replay to 11:41:59.
> - Payments ran 50 minutes late and no entry was lost.

---

## 6. PITR in SQLite

The demo takes a base backup and logs later statements. After a bad DELETE it restores and replays.

The code needs Node.js 22.16 or newer because it uses the backup function of the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync, backup } from "node:sqlite";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { rmSync } from "node:fs";

const file = join(tmpdir(), `dbd-base-${process.pid}.db`);
const db = new DatabaseSync(":memory:");
const log = [];
const run = (sql) => {
  db.exec(sql);
  log.push(sql);
};
const count = (conn, label) => {
  const { n } = conn.prepare("SELECT COUNT(*) AS n FROM milk_entries").get();
  console.log(label.padEnd(28), n, "rows");
};

db.exec("CREATE TABLE milk_entries (id INTEGER PRIMARY KEY, farmer TEXT, litres REAL)");
db.exec("INSERT INTO milk_entries (farmer, litres) VALUES ('F1', 8), ('F2', 11), ('F3', 6)");
count(db, "before base backup");

await backup(db, file);
console.log("base backup taken");

run("INSERT INTO milk_entries (farmer, litres) VALUES ('F4', 9)");
run("INSERT INTO milk_entries (farmer, litres) VALUES ('F5', 12)");
run("UPDATE milk_entries SET litres = 7 WHERE farmer = 'F3'");
count(db, "after 3 logged changes");

const badAt = log.length;
run("DELETE FROM milk_entries");
count(db, "after bad DELETE");

const restored = new DatabaseSync(file);
count(restored, "restored base only");
for (const sql of log.slice(0, badAt)) restored.exec(sql);
count(restored, `replayed ${badAt} of ${log.length} changes`);
console.log("F3 litres", restored.prepare("SELECT litres FROM milk_entries WHERE farmer = 'F3'").get().litres);

restored.close();
db.close();
rmSync(file, { force: true });
```

Save the file as database-backup.mjs and run `node database-backup.mjs` in a terminal.

```plaintext
before base backup           3 rows
base backup taken
after 3 logged changes       5 rows
after bad DELETE             0 rows
restored base only           3 rows
replayed 3 of 4 changes      5 rows
F3 litres 7
```

Here is what each part of the code does.

1. **backup** from node:sqlite copies the live database to a temp file as the base.
2. **run** executes each statement and appends it to the log like a WAL.
3. The position of the bad statement is saved as the recovery target.
4. The base is opened and only the log entries before the target are replayed.

Notice that the update to F3 survives because replay keeps every good change.

Try these changes yourself.

1. Replay the whole log and watch the table end empty.
2. Take a second base backup after F5 and replay only one change.
3. Store a time with each log entry and stop by time instead of position.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Why is a replica not a backup? | Every mistake reaches the replica within seconds. |
| How do you undo a bad DELETE from 10 minutes ago? | Restore the last base copy and replay WAL to just before it. |
| What is the difference between RPO and RTO? | RPO is data you can lose and RTO is downtime you can accept. |

---

## 8. Quick Revision

The lesson in five lines.

- Logical dumps are small and slow to restore while physical copies are fast.
- Base backup plus archived WAL or binlog gives PITR.
- RPO is lost data and RTO is downtime.
- Follow the 3 2 1 rule and encrypt and keep a copy in another region.
- Test restores and never treat replicas or failover as backups.

The next lesson **Connection Pooling** shows how to share a few database connections across many requests.
