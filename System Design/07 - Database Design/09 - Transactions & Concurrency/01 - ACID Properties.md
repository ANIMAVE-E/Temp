# ACID Properties

*Database Design › Transactions & Concurrency*

Source: https://algorithmxlr8.io/database-design/acid-properties

ACID is the name for four promises a transaction makes. Atomicity says all of it happens or none of it does. Consistency says every rule still holds at COMMIT. Isolation says transactions running at the same moment do not trip over each other. Durability says that once COMMIT returns the change survives a crash. Almost every backend interview asks about ACID and how an engine keeps each promise.

![Atomicity and Consistency and Isolation and Durability with the promise of each and the mechanism behind it](../images/acid-properties/overview.png)

*Four promises and the machinery behind each one.*

The TCL lesson taught BEGIN and COMMIT and ROLLBACK with a short ACID preview. This lesson goes under the hood into the write ahead log and crash recovery and the settings that trade safety for speed. A sandstone yard in Bundi shows a commit that was promised and then lost.

---

## 1. Understanding the Words

These words show up whenever engines talk about safe commits.

| Term | Meaning |
|---|---|
| Write ahead log or WAL | A file where every change is recorded before the data pages change |
| Redo | Replaying logged changes that never reached the data files |
| Undo | Using saved old values to take back an unfinished change |
| fsync | A system call that waits until written bytes are really on the disk |
| Checkpoint | A moment when dirty pages are written so recovery can start from there |
| Group commit | Making many transactions durable with one flush of the log |

> 💡 **Think of It Like This**
> 
> Think about a small song recording studio. The sound engineer keeps a take only when the whole song is sung through. A take with a cracked note is thrown away whole and the master track stays as it was.
> 
> The music director says every take must be in the right key and fit four minutes. Two singers record at once in soundproof booths and neither hears the other's half finished take. When the engineer says saved the take is already on two drives.
> 
> **A take is a transaction and keeping it whole or not at all is atomicity. The music director's rules are consistency and the booths are isolation. Saving to two drives before saying saved is durability. While the singer sings the take is active. Between the last line and the save it is partially committed. A cracked note is the failed state and throwing the take away is the aborted state.**

---

## 2. Atomicity: All or Nothing

A dispatch that inserts a row and lowers the stock must do both or neither. Every serious engine builds this on a log where changes are recorded before the data pages are touched. They differ in how they take back unfinished work.

| Engine | How It Takes Back Unfinished Work |
|---|---|
| PostgreSQL | No undo log. Old row versions stay in the table and an aborted transaction's new versions are ignored. The MVCC lesson explains how. |
| MySQL InnoDB | Each change saves the old values in an undo log that ROLLBACK and recovery use. |
| SQLite rollback journal | Original pages are copied to a journal file. A crash leaves a hot journal that is copied back on the next open. |
| SQLite WAL mode | New pages go to a separate WAL file. Pages without a commit record are ignored. |

These steps run when the server dies mid transaction.

1. On restart the engine reads the log from the last checkpoint and replays every change. This is redo.
2. It finds transactions with no commit record.
3. InnoDB rolls them back with undo while PostgreSQL marks them aborted. SQLite plays back its journal or skips the uncommitted WAL pages.
4. The database opens with every committed transaction and no trace of the rest.

The MySQL manual says InnoDB crash recovery works regardless of the flush setting and transactions are either applied entirely or erased entirely.

---

## 3. Consistency: The Rules Hold at COMMIT

Consistency means a transaction moves the database from one valid state to another. The work is split between the database and your code.

- **The Database's Part**: Types and NOT NULL and CHECK and UNIQUE and foreign keys and triggers from Modules 2 and 3. A COMMIT that breaks any of them is refused.
- **The App's Part**: Invariants the schema cannot see. Dispatches must not exceed the ordered quantity. A lot held for export must not go to a local buyer. Check these inside the same transaction.

This is not the C in CAP. There it means every node returns the latest write and Module 12 covers it.

> **Golden Rule**
> 
> Push every rule you can into the schema. A rule that lives only in app code is skipped by the next script or admin tool that writes to the table.

---

## 4. Isolation: A Teaser

Isolation says concurrent transactions should behave as if each ran alone. Full isolation is slow so databases let you choose a degree called the isolation level.

Weaker levels allow known anomalies. A dirty read sees uncommitted data. With a non repeatable read the same row returns a new value. Phantoms are new rows appearing in a repeated range query. In a lost update one write silently overwrites another.

---

## 5. Durability: Committed Means It Survives

Durability is the promise behind every COMMIT. The engine must not answer success until the change can survive a crash.

![The WAL gets the change records and a COMMIT record and fsync pushes it to disk before COMMIT returns while data pages wait for a checkpoint](../images/acid-properties/wal-commit.png)

*COMMIT waits for the log and not for the data pages.*

Only the log must be flushed at COMMIT. Log writes go to the end of one file and are fast. Scattered data pages are written later and redo rebuilds them after a crash.

An fsync costs a few milliseconds on a hard disk. Busy servers share it through group commit.

![Three clerks send COMMIT together and one fsync makes all three durable](../images/acid-properties/group-commit.png)

*One flush can carry many commits.*

PostgreSQL and InnoDB group commits on their own. PostgreSQL also has `commit_delay` to wait briefly so more commits join one flush. It is zero unless you set it.

---

## 6. Settings That Trade Durability for Speed

Each engine lets you skip the flush at COMMIT. You gain speed and accept that the last moment of commits can vanish in a crash.

| Setting | COMMIT Returns | A Crash Can Lose |
|---|---|---|
| PostgreSQL `synchronous_commit = on` | After the WAL flush | Nothing committed |
| PostgreSQL `synchronous_commit = off` | Before the flush | Up to three times `wal_writer_delay` which is 600 ms at the usual 200 ms |
| MySQL `innodb_flush_log_at_trx_commit = 1` | After write and flush | Nothing and full ACID needs this value |
| MySQL value 2 | After writing to the OS | About a second on a power cut or OS crash |
| MySQL value 0 | Before the log is written | About a second even if only mysqld crashes |
| SQLite WAL with `synchronous = FULL` | After the WAL sync | Nothing committed |
| SQLite WAL with `synchronous = NORMAL` | Before the WAL sync | Recent commits on a power cut or OS crash |

None of these corrupt the database. PostgreSQL docs say the state is just as if those transactions had been aborted cleanly. SQLite docs say WAL with NORMAL stays consistent but loses durability.

```sql
BEGIN;
SET LOCAL synchronous_commit = off;
INSERT INTO page_views (page, viewed_at) VALUES ('/lots/L7', now());
COMMIT;

SET GLOBAL innodb_flush_log_at_trx_commit = 1;
SET GLOBAL sync_binlog = 1;
```

`SET LOCAL` lets one PostgreSQL transaction skip the wait while orders keep full durability. For InnoDB with the binary log on the manual asks for both values at 1.

- **Safe to Relax**: Page view counters and logs and caches you can rebuild.
- **Never Relax**: Orders and stock and anything printed or sent to a customer.

PostgreSQL `fsync = off` is different and can cause unrecoverable corruption. The MySQL manual also warns that some disks report a flush that never happened.

One machine is durable only while its disk lives. Copying each commit to a replica before answering is covered in Module 10.

---

## 7. The Transaction Lifecycle

DBMS textbooks describe five states that every transaction passes through. Interviews ask for this diagram often.

![Active leads to partially committed and then committed. An error leads to failed and then aborted](../images/acid-properties/lifecycle.png)

*The five states from the textbook.*

| State | Textbook Meaning | In PostgreSQL |
|---|---|---|
| Active | Statements are running | After BEGIN while statements succeed |
| Partially committed | Last statement done and nothing final yet | COMMIT sent and the WAL is being flushed |
| Committed | Changes are permanent | COMMIT has returned |
| Failed | Normal work cannot go on | The session shows `idle in transaction (aborted)` |
| Aborted | Changes undone and the database as before | ROLLBACK has run and the app may retry |

The failed state is easy to see in PostgreSQL. After any error every later statement is refused until you roll back.

```sql
BEGIN;
UPDATE stock SET sqft = sqft - 1850 WHERE lot = 'L1';
ERROR:  new row for relation "stock" violates check constraint "stock_sqft_check"
SELECT 1;
ERROR:  current transaction is aborted, commands ignored until end of transaction block
ROLLBACK;
```

The TCL lesson showed that a COMMIT here is answered with ROLLBACK and that MySQL and SQLite undo only the failing statement.

---

## 8. Long Transactions Hurt

The TCL lesson said to keep transactions short. Here is the deeper reason.

- **Locks stay held.** Changed rows stay locked until COMMIT and other writers queue.
- **Cleanup stops.** PostgreSQL cannot remove dead row versions an open transaction might need. InnoDB cannot purge undo and its history list length grows.
- **Replicas fall behind.** MySQL writes a transaction to the binary log at COMMIT so a huge one reaches replicas late and they lag while replaying it.

```sql
SELECT pid, state, now() - xact_start AS open_for, age(backend_xmin) AS xmin_age
FROM pg_stat_activity
WHERE backend_xmin IS NOT NULL
ORDER BY age(backend_xmin) DESC
LIMIT 5;

ALTER ROLE yard_app SET transaction_timeout = '60s';
```

The query lists sessions holding back cleanup. `transaction_timeout` is new in PostgreSQL 17 and ends any transaction open past the limit.

> **Golden Rule**
> 
> Never call an external API or wait for a person inside a transaction. Do the slow work before BEGIN or after COMMIT.

---

## 9. Where ACID Ends

ACID covers one database and stops at its edge.

- **Two databases or a payment gateway.** A COMMIT in one cannot take back a call to another. Such flows need the saga pattern from Module 12.
- **NoSQL stores.** Most make one document or key atomic. MongoDB has multi document transactions since version 4.0.
- **Printers and SMS.** They act only once so call them after COMMIT returns.

---

## 10. A Real Story: The Truck the Database Forgot

Budhpura near Bundi in Rajasthan is a big sandstone market.

Mahaveer Suwalka runs a yard sending about 140 trucks a day. Each dispatch inserts a row and lowers a lot's stock in MySQL on a server in the office. The gate pass prints only after COMMIT returns. In 2023 a vendor had set `innodb_flush_log_at_trx_commit` to 2 because saves felt slow on an old hard disk.

In June 2026 a storm cut the grid at 7:41 in the evening. The server's backup battery was dead. The clerk's laptop and printer ran on battery and had just printed the pass for truck 4471 with 1,850 sq ft worth ₹1,25,800.

![Truck 4471 commits and its pass prints while the log sits in the OS cache and then a storm cuts the power](../images/acid-properties/story.png)

*A commit the server promised and then lost.*

Next morning truck 4471 had no row and lot L7 still showed its slabs. A bay 2 dispatch saved at the same instant was also missing but its stock was right. Mahaveer asked developer Devyani Chhabra how the database could forget a confirmed truck.

> 💡 **Step by Step**
> 
> - She matched numbered carbon copies of gate passes against dispatch rows. Only pass 4471 had no row.
> - The bay 2 save had never committed and recovery undid its insert and stock change together. That was atomicity working.
> - Pass 4471 had committed but its log sat in the OS cache when the power died. That was durability given away.
> - She entered 4471 again from the carbon copy after Mahaveer confirmed it with the driver.
> - She set the flush value and `sync_binlog` to 1 and moved to an SSD. A save went from 3 ms to 5 ms.
> - The battery was replaced and a nightly check now compares printed passes with rows.

July brought nine power cuts. Every printed pass had its row the next morning.

---

## 11. Watch ACID Work in SQLite

This demo uses a database file in a temporary folder so it can reopen the file and kill a process mid transaction.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";
import { spawnSync } from "node:child_process";
import { existsSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const dir = mkdtempSync(join(tmpdir(), "acid-"));
const file = join(dir, "yard.db");

const open = () => {
  const db = new DatabaseSync(file);
  db.exec("PRAGMA foreign_keys = ON");
  return db;
};

const crashMidway = (sql) =>
  spawnSync(process.execPath, ["--no-warnings", "--input-type=module", "-e", `
    import { DatabaseSync } from "node:sqlite";
    const db = new DatabaseSync(${JSON.stringify(file)});
    ${sql}
    process.kill(process.pid, "SIGKILL");
  `]);

let db = open();
db.exec(`
CREATE TABLE buyers (
  id   INTEGER PRIMARY KEY,
  name TEXT NOT NULL
);
CREATE TABLE lots (
  id   TEXT PRIMARY KEY,
  sqft INTEGER NOT NULL CHECK (sqft >= 0)
);
CREATE TABLE dispatches (
  id       TEXT PRIMARY KEY,
  buyer_id INTEGER NOT NULL REFERENCES buyers (id),
  lot_id   TEXT    NOT NULL REFERENCES lots (id),
  sqft     INTEGER NOT NULL CHECK (sqft > 0)
);
INSERT INTO buyers (id, name) VALUES (1, 'Jaipur builder'), (2, 'Delhi tile shop');
INSERT INTO lots (id, sqft) VALUES ('L7', 6000), ('L8', 6000);
`);

const state = (conn = db) => {
  const lots = conn.prepare("SELECT id, sqft FROM lots ORDER BY id").all().map((r) => `${r.id}=${r.sqft}`).join(" ");
  const sent = conn.prepare("SELECT coalesce(sum(sqft), 0) AS s, count(*) AS n FROM dispatches").get();
  return `${lots} dispatched=${sent.s} trucks=${sent.n}`;
};

const dispatch = (id, buyer, lot, sqft, printGatePass) => {
  db.exec("BEGIN");
  try {
    db.prepare("INSERT INTO dispatches (id, buyer_id, lot_id, sqft) VALUES (?, ?, ?, ?)").run(id, buyer, lot, sqft);
    db.prepare("UPDATE lots SET sqft = sqft - ? WHERE id = ?").run(sqft, lot);
    printGatePass(id);
    db.exec("COMMIT");
    return "COMMIT";
  } catch (err) {
    db.exec("ROLLBACK");
    return `ROLLBACK because ${err.message}`;
  }
};
const printerOk = () => {};
const printerJammed = () => {
  throw new Error("gate pass printer jammed");
};

console.log("1. Atomicity: a dispatch that fails halfway");
console.log(`   before  ${state()}`);
console.log(`   D1 1850 sqft from L7: ${dispatch("D1", 1, "L7", 1850, printerJammed)}`);
console.log(`   after   ${state()}`);
console.log(`   D1 again with a working printer: ${dispatch("D1", 1, "L7", 1850, printerOk)}`);
console.log(`   after   ${state()}`);

console.log("\n2. Consistency: the rules refuse a bad commit");
console.log(`   D2 7000 sqft from L8: ${dispatch("D2", 2, "L8", 7000, printerOk)}`);
console.log(`   D2 to buyer 99: ${dispatch("D2", 99, "L8", 900, printerOk)}`);
console.log(`   after   ${state()}`);

console.log("\n3. Durability: close the file and open it again");
console.log(`   D3 1200 sqft from L8: ${dispatch("D3", 2, "L8", 1200, printerOk)}`);
db.exec("BEGIN");
db.prepare("INSERT INTO dispatches (id, buyer_id, lot_id, sqft) VALUES ('D4', 1, 'L8', 500)").run();
console.log(`   D4 inserted but not committed: ${state()}`);
db.close();
db = open();
console.log(`   reopened ${state()}`);

console.log("\n4. A process killed in the middle of a transaction");
crashMidway(`
    db.exec("BEGIN");
    db.exec("INSERT INTO dispatches (id, buyer_id, lot_id, sqft) VALUES ('D5', 1, 'L7', 800)");
    db.exec("UPDATE lots SET sqft = sqft - 800 WHERE id = 'L7'");
`);
console.log("   killed after the INSERT and UPDATE of D5 and before COMMIT");
db.close();
db = open();
console.log(`   reopened ${state()}`);

console.log("\n5. WAL mode");
console.log(`   journal_mode default: ${db.prepare("PRAGMA journal_mode").get().journal_mode}`);
console.log(`   PRAGMA journal_mode = WAL returns: ${db.prepare("PRAGMA journal_mode = WAL").get().journal_mode}`);
db.exec("PRAGMA synchronous = FULL");
console.log(`   synchronous: ${db.prepare("PRAGMA synchronous").get().synchronous} which means FULL`);
db.close();
crashMidway(`
    db.exec("INSERT INTO dispatches (id, buyer_id, lot_id, sqft) VALUES ('D6', 2, 'L7', 650)");
    db.exec("UPDATE lots SET sqft = sqft - 650 WHERE id = 'L7'");
    db.exec("BEGIN");
    db.exec("INSERT INTO dispatches (id, buyer_id, lot_id, sqft) VALUES ('D7', 2, 'L7', 400)");
`);
console.log("   killed after D6 autocommits and while D7 is still open");
db = open();
console.log(`   reopened ${state()}`);
console.log(`   rows saved: ${db.prepare("SELECT group_concat(id, ' ') AS ids FROM (SELECT id FROM dispatches ORDER BY id)").get().ids}`);

console.log("\n6. Isolation teaser: two connections to one file");
const clerk = open();
const office = open();
clerk.exec("BEGIN");
clerk.prepare("INSERT INTO dispatches (id, buyer_id, lot_id, sqft) VALUES ('D8', 1, 'L8', 300)").run();
const seen = (conn) => conn.prepare("SELECT count(*) AS n FROM dispatches WHERE id = 'D8'").get().n;
console.log(`   clerk sees D8 before COMMIT: ${seen(clerk)}`);
console.log(`   office sees D8 before COMMIT: ${seen(office)}`);
clerk.exec("COMMIT");
console.log(`   office sees D8 after COMMIT: ${seen(office)}`);

clerk.close();
office.close();
db.close();
rmSync(dir, { recursive: true, force: true });
console.log(`\ntemp folder removed: ${existsSync(dir) ? "no" : "yes"}`);
```

Save the file as acid.mjs and run `node acid.mjs` in a terminal.

```plaintext
1. Atomicity: a dispatch that fails halfway
   before  L7=6000 L8=6000 dispatched=0 trucks=0
   D1 1850 sqft from L7: ROLLBACK because gate pass printer jammed
   after   L7=6000 L8=6000 dispatched=0 trucks=0
   D1 again with a working printer: COMMIT
   after   L7=4150 L8=6000 dispatched=1850 trucks=1

2. Consistency: the rules refuse a bad commit
   D2 7000 sqft from L8: ROLLBACK because CHECK constraint failed: sqft >= 0
   D2 to buyer 99: ROLLBACK because FOREIGN KEY constraint failed
   after   L7=4150 L8=6000 dispatched=1850 trucks=1

3. Durability: close the file and open it again
   D3 1200 sqft from L8: COMMIT
   D4 inserted but not committed: L7=4150 L8=4800 dispatched=3550 trucks=3
   reopened L7=4150 L8=4800 dispatched=3050 trucks=2

4. A process killed in the middle of a transaction
   killed after the INSERT and UPDATE of D5 and before COMMIT
   reopened L7=4150 L8=4800 dispatched=3050 trucks=2

5. WAL mode
   journal_mode default: delete
   PRAGMA journal_mode = WAL returns: wal
   synchronous: 2 which means FULL
   killed after D6 autocommits and while D7 is still open
   reopened L7=3500 L8=4800 dispatched=3700 trucks=3
   rows saved: D1 D3 D6

6. Isolation teaser: two connections to one file
   clerk sees D8 before COMMIT: 1
   office sees D8 before COMMIT: 0
   office sees D8 after COMMIT: 1

temp folder removed: yes
```

Here is what each part of the code does.

1. **dispatch.** Inserts a row and lowers the lot between BEGIN and COMMIT. Any error rolls back both.
2. **Parts 1 and 2.** A jammed printer and a CHECK and a foreign key each stop a dispatch.
3. **Part 3.** D3 commits and D4 does not. Closing the connection discards D4.
4. **crashMidway.** A second Node process writes to the file and kills itself with SIGKILL.
5. **Part 5.** WAL mode with synchronous FULL and a kill between one commit and one open transaction.
6. **Part 6.** The office connection cannot see the clerk's D8 until COMMIT.

Stock plus dispatched always equals 12,000 sq ft. The failed D2 had inserted its row before the CHECK fired and that row vanished too. D6 survived the kill while D7 left no trace.

Try these changes yourself.

1. Set `PRAGMA synchronous = NORMAL` in Part 5 and confirm a process kill still keeps D6.
2. Move the printer call after COMMIT and make it throw to see the dispatch stay saved.
3. Let the office connection start its own BEGIN and read twice around the clerk's COMMIT.

---

## 12. Common Mistakes

These show up in outage reports and interviews.

- Treating ACID consistency and CAP consistency as one idea.
- Relaxing the flush at COMMIT on tables that hold orders or stock.
- Mixing up synchronous_commit off with fsync off.
- Printing or sending anything before COMMIT returns.
- Expecting one transaction to cover a second database or a gateway.

---

## 13. Interview Questions

These come up in DBMS rounds and system design rounds.

| Question | Short Answer |
|---|---|
| What does each letter of ACID promise? | All or nothing and rules hold and concurrent work stays separate and commits survive crashes. |
| How does an engine give atomicity? | A log plus undo data or old row versions and crash recovery. |
| Why can COMMIT return before data pages are written? | The log is flushed first and redo rebuilds pages after a crash. |
| What does synchronous_commit off risk? | Losing the last few hundred milliseconds of commits but never corruption. |
| What do innodb_flush_log_at_trx_commit values 0 and 1 and 2 mean? | 1 flushes every commit. 2 writes to the OS and flushes each second. 0 does both each second. |
| Name the five transaction states. | Active and partially committed and committed and failed and aborted. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Atomicity comes from the log plus undo data and crash recovery.
- Consistency is constraints in the schema plus invariants in your code.
- Durability means the WAL is flushed before COMMIT returns and group commit keeps it cheap.
- Relaxed flush settings lose recent commits but never corrupt.
- Transactions go from active to committed or from failed to aborted.
- ACID stops at the edge of one database so cross system flows need sagas.

The next lesson **Isolation Levels** takes the I in ACID apart and shows which anomalies each level allows.
