# Isolation Levels

*Database Design › Transactions & Concurrency*

Source: https://algorithmxlr8.io/database-design/isolation-levels

Two transactions often touch the same rows at the same moment. Isolation decides how much each one sees of the other. Perfect isolation costs speed and aborted work. So SQL lets you pick a degree called the isolation level. Each level allows some known anomalies and blocks others. Interviews ask about this often and production bugs hide in the gaps.

![A grid of the four SQL standard isolation levels against dirty reads and non repeatable reads and phantom reads showing which can happen at each level](../images/isolation-levels/overview.png)

*The classic table from the SQL standard.*

The ACID lesson named isolation as a promise. This lesson takes it apart. You will see each anomaly as a timeline of two transactions T1 and T2. Then come the four standard levels and how PostgreSQL and MySQL and SQLite really behave. Every PostgreSQL claim was tested on PostgreSQL 17. A nursing home in Baripada shows a write skew that left casualty without a doctor.

---

## 1. Understanding the Words

These terms come up in every talk about isolation.

| Term | Meaning |
|---|---|
| Anomaly | A result no one at a time run could produce |
| Isolation level | Which anomalies a transaction is protected from |
| Snapshot | A frozen picture of committed data |
| Serializable | The result matches some serial order |
| Serialization failure | An abort that keeps the result serializable |
| SQLSTATE 40001 | The error code for that abort which the app should retry |
| Invariant | A rule across rows that must always hold such as one doctor on call |

> 💡 **Think of It Like This**
> 
> Picture an airport terminal. A gate agent types a gate change for a flight but has not confirmed it yet. A passenger who overhears and runs to the new gate may find the change was cancelled.
> 
> The departure board shows only confirmed changes but two glances may differ. A photo of the board taken at the entrance never changes. The duty manager checks that two requests together break no rule and sends one passenger back to ask again when they clash.
> 
> **Overhearing the unconfirmed change is a dirty read at Read Uncommitted. The live board is Read Committed and the photo is a snapshot as in Repeatable Read. The duty manager is Serializable and asking again is the retry after error 40001.**

---

## 2. The Three Read Anomalies

Each timeline runs from top to bottom with one step per row. The tables are `beds(ward, free)` and `duty(night, doctor, on_call)`.

**Dirty read:** T1 reads a change T2 has not committed. T2 rolls back and T1 acted on data that never existed.

| T1 at the ward desk | T2 in casualty |
|---|---|
| `BEGIN` |  |
|  | `UPDATE beds SET free = 0` for a bus accident group |
| Reads 0 and sends a patient to another hospital |  |
|  | The group goes elsewhere and T2 runs `ROLLBACK` |
| Commits while the ICU still had 4 free beds |  |

**Non repeatable read:** T1 reads one row twice and gets two values because T2 committed in between.

| T1 building the night report | T2 admitting a patient |
|---|---|
| `SELECT free` gives 4 |  |
|  | `UPDATE beds SET free = 3; COMMIT;` |
| `SELECT free` now gives 3 |  |
| The report header says 4 and the table says 3 |  |

**Phantom read:** T1 repeats a range query and new rows appear. No row changed but the set of matching rows did.

| T1 counting tonight's roster | T2 adding a resident |
|---|---|
| Counts tonight's duty rows and gets 2 |  |
|  | Inserts a resident for tonight and commits |
| The same count gives 3 |  |

---

## 3. Two Write Anomalies

The standard table lists only read anomalies. These two cause more real bugs.

**Lost update:** both read a value and write back a result computed from it. The later write erases the earlier one.

| T1 admitting patient A | T2 admitting patient B |
|---|---|
| Reads free as 4 |  |
|  | Reads free as 4 |
| `SET free = 3` and commits |  |
|  | `SET free = 3` and commits |
| Two admissions but the count fell by one |  |

On PostgreSQL in Read Committed this ended at 3. Written as `SET free = free - 1` it ended at 2 because the second UPDATE waits and then reads the newly committed row.

**Write skew:** both check a rule that spans several rows and each changes a different row. Nothing conflicts yet together they break the rule.

| T1 for the physician | T2 for the surgeon |
|---|---|
| Counts doctors on call and gets 2 |  |
|  | Counts doctors on call and gets 2 |
| Sets the physician off call |  |
|  | Sets the surgeon off call |
| `COMMIT` |  |
|  | `COMMIT` and nobody is on call |

![Both snapshots show two doctors on call. T1 sets the physician off and T2 sets the surgeon off. The rows differ so nothing conflicts and both commit](../images/isolation-levels/write-skew.png)

*Two safe looking changes that break one rule together.*

Two bookings that both pass a capacity check for the last seat have the same shape.

---

## 4. The Four Standard Levels

The SQL standard defines levels by which read anomalies they must prevent.

| Level | Dirty Read | Non Repeatable Read | Phantom Read |
|---|---|---|---|
| Read Uncommitted | Possible | Possible | Possible |
| Read Committed | Prevented | Possible | Possible |
| Repeatable Read | Prevented | Prevented | Possible |
| Serializable | Prevented | Prevented | Prevented |

The standard sets a minimum and engines may give more. Serializable must also stop lost updates and write skew because neither can happen in a serial run.

---

## 5. What PostgreSQL Really Does

PostgreSQL implements three levels and maps the fourth onto one of them.

![In PostgreSQL Read Uncommitted runs as Read Committed. Read Committed takes a fresh snapshot for every statement. Repeatable Read keeps one snapshot and raises 40001 when two writers clash. Serializable uses SSI and aborts with 40001](../images/isolation-levels/postgres-levels.png)

*What each level name turns into inside PostgreSQL.*

| Level | Behaviour | Seen on PostgreSQL 17 |
|---|---|---|
| Read Uncommitted | Treated as Read Committed so dirty reads never happen | T1 read 4 while T2 held an uncommitted 0 |
| Read Committed | Each statement sees what was committed before it began. It is the starting level | Read 4 then 3 and a count went from 2 to 3 |
| Repeatable Read | Snapshot isolation that blocks phantoms too | Read 4 and 4 and the count stayed 2 but write skew committed |
| Serializable | Serializable Snapshot Isolation or SSI | Write skew failed on the second COMMIT |

The Repeatable Read snapshot starts at the first query inside the transaction and not at BEGIN. When T2 tried to change a row that T1 had changed and committed after T2's snapshot it waited for T1 and then failed.

```plaintext
roster=*# UPDATE beds SET free = free - 1 WHERE ward = 'icu';
ERROR:  could not serialize access due to concurrent update
```

The write skew under Serializable got this at COMMIT. With verbose errors psql showed the code 40001 for both failures.

```plaintext
roster=*# COMMIT;
ERROR:  could not serialize access due to read/write dependencies among transactions
DETAIL:  Reason code: Canceled on identification as a pivot, during commit attempt.
HINT:  The transaction might succeed if retried.
```

SSI does not block readers. It tracks what each transaction read and aborts one when no serial order could explain the result. It sometimes aborts a safe transaction and the docs ask apps to retry.

---

## 6. MySQL and SQLite and Oracle

The same level names mean different things in other engines.

| Engine | Usual Level | How It Behaves |
|---|---|---|
| MySQL InnoDB | Repeatable Read | Plain SELECTs read a snapshot set by the first read. Locking reads and UPDATE and DELETE read the latest row and take next key and gap locks |
| MySQL InnoDB Read Uncommitted | Chosen by you | Dirty reads really happen because a SELECT may see an uncommitted version |
| MySQL InnoDB Serializable | Chosen by you | With autocommit off every plain SELECT becomes SELECT FOR SHARE |
| SQLite | Serializable | One writer at a time. A second writer gets SQLITE_BUSY with the message database is locked |
| Oracle | Read Committed | No Read Uncommitted level is offered |

InnoDB Repeatable Read raises no error when two transactions change one row. The second UPDATE waits and then applies to the latest version. A computed `free = free - 1` stays correct but a value read earlier and written back is silently lost. PostgreSQL would abort it instead.

InnoDB reports deadlocks as error 1213 with SQLSTATE 40001 so one retry loop can handle both engines.

---

## 7. Setting the Level

You can set the level for one transaction or a session or the whole database.

```sql
BEGIN ISOLATION LEVEL SERIALIZABLE;

BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL SERIALIZABLE;

ALTER DATABASE roster SET default_transaction_isolation = 'read committed';

SHOW transaction_isolation;
```

The first two forms change one PostgreSQL transaction. A late SET TRANSACTION fails with `SET TRANSACTION ISOLATION LEVEL must be called before any query`. The database setting applies to new connections and postgresql.conf sets it for the server.

```sql
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;

SET SESSION transaction_isolation = 'READ-COMMITTED';
SET GLOBAL transaction_isolation = 'READ-COMMITTED';
SELECT @@transaction_isolation;
```

MySQL has no level option on START TRANSACTION. SET TRANSACTION without SESSION or GLOBAL covers only the next transaction.

---

## 8. Choosing a Level

Most OLTP apps run Read Committed and protect each risky spot on purpose.

![A rule on one row needs a conditional UPDATE in Read Committed. Rows you can lock need SELECT FOR UPDATE. Rules over many rows or rows not yet inserted need Serializable plus a retry loop which costs more aborts](../images/isolation-levels/choose.png)

*Pick the cheapest tool that keeps the rule safe.*

```sql
UPDATE beds SET free = free - 1 WHERE ward = 'icu' AND free > 0;

BEGIN;
SELECT doctor FROM duty WHERE night = '2026-10-20' AND on_call FOR UPDATE;
UPDATE duty SET on_call = false WHERE night = '2026-10-20' AND doctor = 'physician';
COMMIT;
```

The conditional UPDATE checks and changes in one statement and zero rows touched means the ward is full. In the locked version T2 waited on PostgreSQL until T1 committed and then saw only the surgeon so the app refused. FOR UPDATE locks only rows that exist so two inserts into an empty slot need a parent row to lock or Serializable.

- **Read Committed Plus Locks**: Fast and few aborts. Every risky read needs a FOR UPDATE or a conditional write and a missed spot is a silent bug.
- **Serializable Plus Retry**: The engine catches every pattern including ones you did not think of. You pay with more aborts under load and every transaction must be safe to run again.

Row locks are covered in the optimistic and pessimistic locking lessons later in this module.

---

## 9. A Retry Loop for 40001

A serialization failure is not a bug. It is the engine asking you to run the whole transaction again from BEGIN.

```js
const RETRYABLE = new Set(["40001", "40P01"]);

export async function inSerializable(pool, work, tries = 5) {
  for (let attempt = 1; ; attempt++) {
    const client = await pool.connect();
    try {
      await client.query("BEGIN ISOLATION LEVEL SERIALIZABLE");
      const result = await work(client);
      await client.query("COMMIT");
      return result;
    } catch (err) {
      await client.query("ROLLBACK").catch(() => {});
      if (!RETRYABLE.has(err.code) || attempt >= tries) throw err;
      await new Promise((r) => setTimeout(r, 2 ** attempt * 10 + Math.random() * 10));
    } finally {
      client.release();
    }
  }
}

await inSerializable(pool, async (db) => {
  const { rows } = await db.query(
    "SELECT count(*)::int AS n FROM duty WHERE night = $1 AND on_call",
    [night],
  );
  if (rows[0].n < 2) throw new Error("one doctor must stay on call");
  await db.query(
    "UPDATE duty SET on_call = false WHERE night = $1 AND doctor = $2",
    [night, doctor],
  );
});
```

The reads and the decision live inside `work` so a retry sees fresh data. COMMIT sits inside the try because SSI often fails there. Code 40P01 is a PostgreSQL deadlock and is safe to retry. A short random wait keeps two retries from clashing again.

> **Golden Rule**
> 
> Retry the whole transaction and never just the failed statement. Keep SMS and emails and HTTP calls out of the retried function so a retry cannot send them twice.

---

## 10. A Real Story: The Night Nobody Was On Call

Baripada is the main town of Mayurbhanj district in Odisha.

Dr Rashmita Tripathy runs a 48 bed nursing home there. Two doctors are on call for casualty every night. A duty app lets one go off call if the count shows two on call. In 2025 developer Prasanjit Parida had set the database default to Repeatable Read because the night report showed two bed totals on one page.

One night in October 2026 the physician and the surgeon both tapped go off call at 10:14 PM. The two requests reached PostgreSQL 40 milliseconds apart.

![The database default was Repeatable Read. Both doctors tapped go off call at 10:14 PM and each snapshot counted two on call. Both commits passed on different rows and casualty had no doctor for 35 minutes](../images/isolation-levels/story.png)

*A check that passed twice because each saw its own snapshot.*

A boy with a fractured wrist arrived at 10:49 PM and the board showed no doctor. The physician came back in 20 minutes and the boy was treated well. Dr Rashmita asked how the app had allowed both.

> 💡 **Step by Step**
> 
> - Prasanjit found both UPDATEs in the audit table 40 ms apart and each came after a count of 2.
> - He replayed it in two psql sessions under Repeatable Read. Both committed because they changed different rows.
> - He moved that transaction to Serializable with the retry loop. The second COMMIT now failed with 40001 and its retry counted 1 and refused.
> - He set the database default back to Read Committed and ran the night report in its own Repeatable Read transaction.
> - Bed admissions moved to the conditional UPDATE with `free > 0`.
> - A test fired 500 paired requests. Every pair left exactly one doctor on call.

The logs now show about four retried serialization failures a week and casualty has not been empty since.

---

## 11. Watch Every Anomaly in a Tiny Simulator

SQLite cannot show most anomalies because it allows one writer at a time. So this demo builds a tiny transaction simulator in plain JavaScript with three read modes and ends with a real SQLite lock.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";
import { existsSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const MODES = ["read uncommitted", "read committed", "snapshot"];

let committed;
let version;
let clock;
let active;

const reset = (rows) => {
  committed = new Map(Object.entries(rows));
  version = new Map();
  clock = 0;
  active = new Set();
};

const begin = (name, mode) => {
  const tx = { name, mode, start: clock, snap: new Map(committed), writes: new Map() };
  active.add(tx);
  return tx;
};

const view = (tx) => {
  const v = new Map(tx.mode === "snapshot" ? tx.snap : committed);
  if (tx.mode === "read uncommitted") {
    for (const other of active) if (other !== tx) for (const [k, val] of other.writes) v.set(k, val);
  }
  for (const [k, val] of tx.writes) v.set(k, val);
  return v;
};

const read = (tx, key) => view(tx).get(key);
const count = (tx, prefix, value) => [...view(tx)].filter(([k, v]) => k.startsWith(prefix) && (value === undefined || v === value)).length;
const write = (tx, key, value) => tx.writes.set(key, value);

const commit = (tx) => {
  active.delete(tx);
  if (tx.mode === "snapshot") {
    for (const key of tx.writes.keys()) {
      if ((version.get(key) ?? 0) > tx.start) {
        const err = new Error("could not serialize access due to concurrent update");
        err.code = "40001";
        throw err;
      }
    }
  }
  clock++;
  for (const [k, v] of tx.writes) {
    committed.set(k, v);
    version.set(k, clock);
  }
};

const rollback = (tx) => active.delete(tx);

const tryCommit = (tx) => {
  try {
    commit(tx);
    return null;
  } catch (err) {
    return `${tx.name} aborted with ${err.code} ${err.message}`;
  }
};

const scenarios = {
  "dirty read": (mode) => {
    reset({ icu_free: 4 });
    const t1 = begin("T1", mode);
    const t2 = begin("T2", mode);
    write(t2, "icu_free", 0);
    const seen = read(t1, "icu_free");
    rollback(t2);
    commit(t1);
    return { hit: seen === 0, note: `T1 saw ${seen} free beds and T2 rolled back` };
  },
  "non repeatable read": (mode) => {
    reset({ icu_free: 4 });
    const t1 = begin("T1", mode);
    const first = read(t1, "icu_free");
    const t2 = begin("T2", mode);
    write(t2, "icu_free", 3);
    commit(t2);
    const second = read(t1, "icu_free");
    commit(t1);
    return { hit: first !== second, note: `T1 read ${first} and then ${second}` };
  },
  "phantom read": (mode) => {
    reset({ "duty:physician": "on", "duty:surgeon": "on" });
    const t1 = begin("T1", mode);
    const first = count(t1, "duty:");
    const t2 = begin("T2", mode);
    write(t2, "duty:resident", "on");
    commit(t2);
    const second = count(t1, "duty:");
    commit(t1);
    return { hit: first !== second, note: `T1 counted ${first} rows and then ${second}` };
  },
  "lost update": (mode) => {
    reset({ icu_free: 4 });
    const t1 = begin("T1", mode);
    const t2 = begin("T2", mode);
    const a = read(t1, "icu_free");
    const b = read(t2, "icu_free");
    write(t1, "icu_free", a - 1);
    write(t2, "icu_free", b - 1);
    const e1 = tryCommit(t1);
    const e2 = tryCommit(t2);
    const final = committed.get("icu_free");
    const err = e1 ?? e2;
    return { hit: !err && final !== 2, note: err ?? `two admissions and icu_free ended at ${final}` };
  },
  "write skew": (mode) => {
    reset({ "duty:physician": "on", "duty:surgeon": "on" });
    const t1 = begin("T1", mode);
    const t2 = begin("T2", mode);
    const okay1 = count(t1, "duty:", "on") >= 2;
    const okay2 = count(t2, "duty:", "on") >= 2;
    if (okay1) write(t1, "duty:physician", "off");
    if (okay2) write(t2, "duty:surgeon", "off");
    const err = tryCommit(t1) ?? tryCommit(t2);
    const left = [...committed].filter(([k, v]) => k.startsWith("duty:") && v === "on").length;
    return { hit: left === 0, note: err ?? `both checks passed and ${left} doctors stayed on call` };
  },
};

console.log("1. Every anomaly under every mode");
const grid = {};
for (const [name, run] of Object.entries(scenarios)) {
  console.log(`\n${name}`);
  grid[name] = [];
  for (const mode of MODES) {
    const { hit, note } = run(mode);
    grid[name].push(hit ? "yes" : "no");
    console.log(`  ${mode.padEnd(17)} ${(hit ? "APPEARS" : "prevented").padEnd(10)} ${note}`);
  }
}

console.log("\n2. Summary");
console.log(`  ${"anomaly".padEnd(20)}${MODES.map((m) => m.padEnd(18)).join("")}`.trimEnd());
for (const [name, cells] of Object.entries(grid)) console.log(`  ${name.padEnd(20)}${cells.map((c) => c.padEnd(18)).join("")}`.trimEnd());

console.log("\n3. Write skew under snapshot step by step");
reset({ "duty:physician": "on", "duty:surgeon": "on" });
const p = begin("T1", "snapshot");
const s = begin("T2", "snapshot");
console.log(`  T1 begins and T2 begins from the same snapshot`);
console.log(`  T1 counts doctors on call: ${count(p, "duty:", "on")}`);
console.log(`  T2 counts doctors on call: ${count(s, "duty:", "on")}`);
write(p, "duty:physician", "off");
console.log("  T1 sets the physician off call");
write(s, "duty:surgeon", "off");
console.log("  T2 sets the surgeon off call");
console.log(`  T1 commits: ${tryCommit(p) ?? "ok"}`);
console.log(`  T2 commits: ${tryCommit(s) ?? "ok"} because it wrote a different row`);
console.log(`  on call now: ${[...committed].filter(([, v]) => v === "on").length}`);

console.log("\n4. Lost update under snapshot with a retry loop");
const withRetry = (label, work, tries = 3) => {
  for (let attempt = 1; attempt <= tries; attempt++) {
    const tx = begin(label, "snapshot");
    try {
      work(tx, attempt);
      commit(tx);
      console.log(`  ${label} attempt ${attempt} committed`);
      return;
    } catch (err) {
      rollback(tx);
      if (err.code !== "40001" || attempt === tries) throw err;
      console.log(`  ${label} attempt ${attempt} got ${err.code} and retries`);
    }
  }
};
reset({ icu_free: 4 });
const admit = (tx) => write(tx, "icu_free", read(tx, "icu_free") - 1);
const t1 = begin("T1", "snapshot");
admit(t1);
withRetry("T2", (tx, attempt) => {
  admit(tx);
  console.log(`  T2 attempt ${attempt} read and wrote icu_free = ${tx.writes.get("icu_free")}`);
  if (attempt === 1) {
    commit(t1);
    console.log("  T1 commits icu_free = 3 while T2 is still open");
  }
});
console.log(`  icu_free is now ${committed.get("icu_free")} after two admissions from 4`);

console.log("\n5. SQLite allows one writer at a time");
const dir = mkdtempSync(join(tmpdir(), "iso-"));
const file = join(dir, "ward.db");
const desk = new DatabaseSync(file);
desk.exec("CREATE TABLE admissions (id INTEGER PRIMARY KEY, patient TEXT NOT NULL)");
const lab = new DatabaseSync(file);
const rows = (conn) => conn.prepare("SELECT count(*) AS n FROM admissions").get().n;
desk.exec("BEGIN IMMEDIATE");
desk.exec("INSERT INTO admissions (patient) VALUES ('P1')");
console.log(`  desk holds the write lock and has ${rows(desk)} row`);
console.log(`  lab can still read and sees ${rows(lab)} rows`);
try {
  lab.exec("INSERT INTO admissions (patient) VALUES ('P2')");
} catch (err) {
  console.log(`  lab write refused: ${err.message} (error code ${err.errcode} SQLITE_BUSY)`);
}
desk.exec("COMMIT");
lab.exec("INSERT INTO admissions (patient) VALUES ('P2')");
console.log(`  after the desk commits the lab write works and there are ${rows(lab)} rows`);
desk.close();
lab.close();
rmSync(dir, { recursive: true, force: true });
console.log(`  temp folder removed: ${existsSync(dir) ? "no" : "yes"}`);
```

Save the file as isolation.mjs and run `node isolation.mjs` in a terminal.

```plaintext
1. Every anomaly under every mode

dirty read
  read uncommitted  APPEARS    T1 saw 0 free beds and T2 rolled back
  read committed    prevented  T1 saw 4 free beds and T2 rolled back
  snapshot          prevented  T1 saw 4 free beds and T2 rolled back

non repeatable read
  read uncommitted  APPEARS    T1 read 4 and then 3
  read committed    APPEARS    T1 read 4 and then 3
  snapshot          prevented  T1 read 4 and then 4

phantom read
  read uncommitted  APPEARS    T1 counted 2 rows and then 3
  read committed    APPEARS    T1 counted 2 rows and then 3
  snapshot          prevented  T1 counted 2 rows and then 2

lost update
  read uncommitted  APPEARS    two admissions and icu_free ended at 3
  read committed    APPEARS    two admissions and icu_free ended at 3
  snapshot          prevented  T2 aborted with 40001 could not serialize access due to concurrent update

write skew
  read uncommitted  APPEARS    both checks passed and 0 doctors stayed on call
  read committed    APPEARS    both checks passed and 0 doctors stayed on call
  snapshot          APPEARS    both checks passed and 0 doctors stayed on call

2. Summary
  anomaly             read uncommitted  read committed    snapshot
  dirty read          yes               no                no
  non repeatable read yes               yes               no
  phantom read        yes               yes               no
  lost update         yes               yes               no
  write skew          yes               yes               yes

3. Write skew under snapshot step by step
  T1 begins and T2 begins from the same snapshot
  T1 counts doctors on call: 2
  T2 counts doctors on call: 2
  T1 sets the physician off call
  T2 sets the surgeon off call
  T1 commits: ok
  T2 commits: ok because it wrote a different row
  on call now: 0

4. Lost update under snapshot with a retry loop
  T2 attempt 1 read and wrote icu_free = 3
  T1 commits icu_free = 3 while T2 is still open
  T2 attempt 1 got 40001 and retries
  T2 attempt 2 read and wrote icu_free = 2
  T2 attempt 2 committed
  icu_free is now 2 after two admissions from 4

5. SQLite allows one writer at a time
  desk holds the write lock and has 1 row
  lab can still read and sees 0 rows
  lab write refused: database is locked (error code 5 SQLITE_BUSY)
  after the desk commits the lab write works and there are 2 rows
  temp folder removed: yes
```

Here is what each part of the code does.

1. **view.** Read uncommitted adds other open writes. Read committed reads the latest commits and snapshot reads the copy taken at begin.
2. **commit.** In snapshot mode it aborts with 40001 when someone else committed a row this one wrote.
3. **scenarios.** Each anomaly as a fixed interleaving of T1 and T2.
4. **Part 3.** Walks through write skew under snapshot one step at a time.
5. **withRetry.** The same retry shape as section 9 running against the simulator.
6. **Part 5.** Two node:sqlite connections to one file. The desk holds the write lock and the lab gets SQLITE_BUSY.

Snapshot blocks four anomalies and lets write skew through just like PostgreSQL Repeatable Read. The retry reads 3 and writes 2 so nothing is lost.

Try these changes yourself.

1. Add a serializable mode that records what each transaction counted and aborts T2 when T1 changed those rows.
2. Make T2 roll back in the non repeatable read timeline and see that no mode reports it.
3. Switch the SQLite file to WAL mode and check that the lab can read but still cannot write.

---

## 12. Common Mistakes

These come from trusting level names.

- Assuming Repeatable Read is the same in PostgreSQL and MySQL.
- Expecting Read Uncommitted to show dirty reads in PostgreSQL.
- Checking a rule with SELECT and writing later without a lock.
- Using Serializable without a retry loop.
- Retrying only the failed statement instead of the whole transaction.

---

## 13. Interview Questions

These are asked in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is a dirty read? | Reading another transaction's change before it commits. |
| How does a phantom differ from a non repeatable read? | A phantom is a new row in a repeated range query. A non repeatable read is a changed value in the same row. |
| What is write skew? | Two transactions check a shared rule and change different rows so the rule breaks. |
| Which level does PostgreSQL use unless told otherwise? | Read Committed. MySQL InnoDB uses Repeatable Read. |
| Does PostgreSQL Repeatable Read stop phantoms? | Yes because it is snapshot isolation. It still allows write skew. |
| What should an app do on SQLSTATE 40001? | Roll back and run the whole transaction again with a small backoff. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Dirty and non repeatable and phantom reads are the anomalies in the standard table.
- Lost update and write skew are write anomalies that only Serializable fully stops.
- PostgreSQL maps Read Uncommitted to Read Committed and Repeatable Read is snapshot isolation.
- InnoDB Repeatable Read uses snapshots for plain reads and next key locks for writes.
- SQLite is serializable with one writer at a time.
- Use Read Committed with conditional updates or row locks and Serializable with retries for hard rules.

The next lesson **MVCC** shows how engines keep many row versions so these snapshots work without blocking readers.
