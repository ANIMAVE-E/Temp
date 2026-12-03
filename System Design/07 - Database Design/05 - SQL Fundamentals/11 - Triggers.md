# Triggers

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/triggers

The last lesson saved routines that callers run by name. A trigger is a routine nobody calls. The database runs it whenever rows are inserted or updated or deleted. That suits jobs every write must do such as cleaning a value or writing an audit row. It also makes triggers easy to forget because no app code shows them running.

![Four events and three timings of a trigger with a warning that app code never shows it](../images/triggers/overview.png)

*What fires a trigger and when it runs.*

This lesson covers events and timings and row versus statement triggers. You will write triggers that clean data and audit changes and keep updated_at. Then come WHEN guards and order and recursion and bulk cost and hidden logic. A lorry company in Sankagiri shows a backfill that woke every trigger.

---

## 1. Understanding the Words

These words come up whenever a database does work on its own.

| Term | Meaning |
|---|---|
| Trigger | Runs a function when a chosen event hits a table or view |
| Event | INSERT or UPDATE or DELETE and in PostgreSQL also TRUNCATE |
| Timing | BEFORE or AFTER the write or INSTEAD OF it on a view |
| Row level | FOR EACH ROW runs once per affected row |
| Statement level | FOR EACH STATEMENT runs once even if no row matched |
| NEW and OLD | The row after the change and the row before it |

> 💡 **Think of It Like This**
> 
> Think about your bank's alerts. Every debit from an ATM or UPI or a cheque brings an SMS that no channel can skip. Before money leaves the bank checks your daily limit.
> 
> On salary day each employee gets an SMS and HR gets one summary mail. Money sent to a mobile number lands in the linked account. One night a clerk reverses 3,000 wrong credits and 3,000 customers wake up to debit alerts.
> 
> **The SMS is an AFTER trigger and the limit check is BEFORE. Old and new balance are OLD and NEW. Your SMS is row level and the HR mail is statement level. The mobile number is a view and its routing is INSTEAD OF. The midnight alerts are hidden work on a bulk write.**

---

## 2. Events and Timing

A trigger names an event and a timing. PostgreSQL runs them in a fixed sequence.

![Statement triggers wrap the rows. Each row passes its BEFORE trigger and constraints and AFTER row triggers run once all rows are written](../images/triggers/firing.png)

*The order for one statement in PostgreSQL.*

| Timing | Runs | Can Change the Row | Typical Job |
|---|---|---|---|
| BEFORE | Before constraints and the write | Yes or skip it by returning NULL | Clean and check values |
| AFTER | After the row is stored | No | Audit and summary tables |
| INSTEAD OF | In place of a view write | It does the real write | Writable computed views |

A simple view on one table is already writable in PostgreSQL. A computed column needs INSTEAD OF.

```sql
CREATE VIEW branch_board AS
SELECT lr_no, vehicle_no, status, freight_paise / 100.0 AS freight_rupees
FROM consignments;

CREATE FUNCTION branch_board_write() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  UPDATE consignments
  SET status = NEW.status,
      freight_paise = round(NEW.freight_rupees * 100)
  WHERE lr_no = OLD.lr_no;
  RETURN NEW;
END;
$$;

CREATE TRIGGER branch_board_write
INSTEAD OF UPDATE ON branch_board
FOR EACH ROW EXECUTE FUNCTION branch_board_write();
```

- INSTEAD OF works only on views and per row in PostgreSQL. SQL Server allows it on tables and MySQL lacks it.
- TRUNCATE fires no DELETE trigger. PostgreSQL offers an ON TRUNCATE statement trigger instead.
- MySQL has no INSERT OR UPDATE form so it needs one trigger per event.

---

## 3. Row Level and Statement Level

The same UPDATE can run a trigger many times or once.

- **Row Level**: Runs once per affected row and sees NEW and OLD. MySQL and SQLite offer only this kind. Simple but one call for every row.
- **Statement Level**: Runs once per statement. PostgreSQL hands it every changed row through transition tables. SQL Server triggers work this way with inserted and deleted tables.

```sql
CREATE FUNCTION audit_status_changes() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO consignment_audit (consignment_id, action, old_row, new_row)
  SELECT o.id, 'update', to_jsonb(o), to_jsonb(n)
  FROM old_rows o JOIN new_rows n ON n.id = o.id
  WHERE o.status IS DISTINCT FROM n.status;
  RETURN NULL;
END;
$$;

CREATE TRIGGER consignments_status_bulk
AFTER UPDATE ON consignments
REFERENCING OLD TABLE AS old_rows NEW TABLE AS new_rows
FOR EACH STATEMENT EXECUTE FUNCTION audit_status_changes();
```

![For 50,000 changed rows a row trigger makes 50,000 calls and inserts while a statement trigger makes one call and one INSERT SELECT](../images/triggers/bulk.png)

*Same audit rows with far less work.*

Transition tables need an AFTER trigger with one event and no column list.

---

## 4. The NEW and OLD Rows

A row level trigger sees the row through two records.

| Event | NEW | OLD |
|---|---|---|
| INSERT | The row being added | Not available |
| UPDATE | The row after | The row before |
| DELETE | Not available | The row being removed |

- A BEFORE row trigger returns NEW to go ahead or NULL to skip the row silently.
- PostgreSQL ignores what an AFTER trigger returns.
- TG_OP and TG_TABLE_NAME let one function serve many tables.
- MySQL edits NEW with `SET NEW.col = ...` while SQLite cannot edit it at all.

---

## 5. A BEFORE Trigger That Cleans and Checks

BEFORE is the place to fix a value or refuse a row because nothing is stored yet.

```sql
CREATE FUNCTION consignments_before_write() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.vehicle_no := upper(regexp_replace(NEW.vehicle_no, '[^A-Za-z0-9]', '', 'g'));

  IF TG_OP = 'UPDATE' AND OLD.status = 'delivered'
     AND (NEW.freight_paise IS DISTINCT FROM OLD.freight_paise
          OR NEW.status <> 'delivered') THEN
    RAISE EXCEPTION 'consignment % is delivered and locked', OLD.lr_no
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER consignments_before_write
BEFORE INSERT OR UPDATE ON consignments
FOR EACH ROW EXECUTE FUNCTION consignments_before_write();
```

- **Cleaning costs no second write.** The plate is fixed before the row reaches the table.
- **The lock compares OLD with NEW.** A CHECK sees only the new row so it cannot say a delivered load stays delivered.
- **Freight above zero is a CHECK.** The Check Constraints lesson covered rules that need one row only.

MySQL writes the same idea with SET and SIGNAL.

```sql
CREATE TRIGGER consignments_before_update
BEFORE UPDATE ON consignments
FOR EACH ROW
BEGIN
  SET NEW.vehicle_no = UPPER(REPLACE(REPLACE(NEW.vehicle_no, ' ', ''), '-', ''));
  IF OLD.status = 'delivered' AND NEW.freight_paise <> OLD.freight_paise THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'delivered consignment is locked';
  END IF;
END;
```

---

## 6. An AFTER Trigger That Writes an Audit Row

An audit row should describe a change that really happened. AFTER runs once the row is stored.

```sql
CREATE TABLE consignment_audit (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  consignment_id bigint      NOT NULL,
  action         text        NOT NULL,
  old_row        jsonb,
  new_row        jsonb,
  changed_by     text        NOT NULL
                 DEFAULT coalesce(current_setting('app.user', true), current_user),
  changed_at     timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE FUNCTION consignments_audit() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO consignment_audit (consignment_id, action, old_row, new_row)
  VALUES (
    CASE WHEN TG_OP = 'DELETE' THEN OLD.id ELSE NEW.id END,
    lower(TG_OP),
    CASE WHEN TG_OP <> 'INSERT' THEN to_jsonb(OLD) END,
    CASE WHEN TG_OP <> 'DELETE' THEN to_jsonb(NEW) END
  );
  RETURN NULL;
END;
$$;

CREATE TRIGGER consignments_audit
AFTER INSERT OR UPDATE OR DELETE ON consignments
FOR EACH ROW EXECUTE FUNCTION consignments_audit();
```

- It shares the transaction so a rollback removes the change and its audit row together.
- Pooled apps share one login. So each transaction runs `set_config('app.user', $1, true)` to name the person.
- No foreign key here so audit rows outlive a deleted consignment.
- Module 6 has a full lesson on audit columns.

---

## 7. Keeping updated_at With a Trigger

A DEFAULT fills updated_at on insert. A trigger keeps it right for every later write from any app or console.

```sql
CREATE FUNCTION touch_updated_at() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER consignments_touch
BEFORE UPDATE ON consignments
FOR EACH ROW
WHEN (OLD.* IS DISTINCT FROM NEW.*)
EXECUTE FUNCTION touch_updated_at();
```

- One function serves every table with an updated_at column.
- `now()` is the transaction start time while `clock_timestamp()` gives the real moment.
- The WHEN guard keeps the old time when a write changes nothing.
- MySQL uses `ON UPDATE CURRENT_TIMESTAMP` instead. It moves only when another value really changes.

---

## 8. Firing Only When Needed

UPDATE OF picks the columns that matter. WHEN checks whether their values moved.

```sql
DROP TRIGGER consignments_audit ON consignments;

CREATE TRIGGER consignments_audit_write
AFTER INSERT OR DELETE ON consignments
FOR EACH ROW EXECUTE FUNCTION consignments_audit();

CREATE TRIGGER consignments_audit_change
AFTER UPDATE OF freight_paise, status, vehicle_no ON consignments
FOR EACH ROW
WHEN (OLD.freight_paise IS DISTINCT FROM NEW.freight_paise
   OR OLD.status IS DISTINCT FROM NEW.status
   OR OLD.vehicle_no IS DISTINCT FROM NEW.vehicle_no)
EXECUTE FUNCTION consignments_audit();
```

- **UPDATE OF reads the SET list.** It fires even when the value stays the same. ORMs that save every column fire it on each save.
- **It misses BEFORE trigger edits.** A column changed inside a BEFORE trigger does not wake it.
- **WHEN compares values.** A false WHEN on an AFTER trigger queues no event which beats an IF in the body.
- **IS DISTINCT FROM handles NULL** where plain equals gives unknown.
- **MySQL has neither** so it needs that IF.

> **Golden Rule**
> 
> Give every UPDATE trigger a column list and a WHEN guard so it runs only when data it cares about really changed.

---

## 9. Trigger Order and Chains

Tables often collect several triggers for one event.

| Database | Order for the Same Event and Timing |
|---|---|
| PostgreSQL | Alphabetical by trigger name |
| MySQL 5.7 and later | Creation order unless FOLLOWS or PRECEDES is given |
| SQL Server | Undefined except sp_settriggerorder sets first and last |
| SQLite | Not promised and the newest runs first today |

PostgreSQL ships `suppress_redundant_updates_trigger()` to drop an UPDATE that changes nothing. It must run after other BEFORE triggers so its name starts with z.

```sql
CREATE TRIGGER z_skip_noop_updates
BEFORE UPDATE ON consignments
FOR EACH ROW EXECUTE FUNCTION suppress_redundant_updates_trigger();
```

A write inside a trigger fires the triggers of the table it writes. That chain can loop back.

![A touch trigger's second UPDATE fires the audit trigger again and can loop unless a WHEN guard stops it](../images/triggers/chain.png)

*A trigger writing its own table starts a chain.*

| Database | Trigger Writes Its Own Table | Depth Limit |
|---|---|---|
| PostgreSQL | Allowed and loops until stopped | None so a loop ends in stack depth limit exceeded |
| MySQL | Refused with error 1442 | Chains through other tables work |
| SQLite | Skipped unless recursive_triggers is on | 1000 levels |
| SQL Server | Skipped unless RECURSIVE_TRIGGERS is on | 32 levels of nesting |

`pg_trigger_depth()` tells a PostgreSQL function how deep it is. Oracle raises ORA-04091 when a row trigger reads the table it is changing.

---

## 10. The Cost on Bulk Writes

A row trigger is cheap once and expensive ten lakh times.

- COPY and LOAD DATA fire triggers on every row.
- An audit trigger doubles the rows and log volume of a load.
- A backfill without a WHERE wakes triggers on rows that needed no change.

Fix the statement first with a WHERE and batches. When a planned load must skip a trigger keep it inside one transaction.

```sql
BEGIN;
ALTER TABLE consignments DISABLE TRIGGER consignments_audit_change;
UPDATE consignments SET vehicle_no = upper(vehicle_no)
WHERE vehicle_no <> upper(vehicle_no);
ALTER TABLE consignments ENABLE TRIGGER consignments_audit_change;
COMMIT;
```

Other writers wait on the lock until COMMIT so none sees the trigger off. `session_replication_role = replica` also skips triggers but needs superuser and drops foreign key checks.

---

## 11. The Hidden Logic Problem

Most trigger bugs come from people who never knew the trigger was there.

- Code review shows an UPDATE but never the tables a trigger also writes.
- An ORM object keeps the old value of a column a BEFORE trigger changed until it reads the row back.
- Bulk ORM methods that skip callbacks still fire every database trigger.
- MySQL foreign key cascades fire no triggers so child rows vanish with no audit row.
- Logical replication subscribers and pg_restore with `--disable-triggers` skip ordinary triggers.

List them so nobody is surprised. This works in PostgreSQL and MySQL.

```sql
SELECT event_object_table AS table_name, trigger_name,
       action_timing, event_manipulation
FROM information_schema.triggers
ORDER BY table_name, trigger_name;
```

Then pick the right tool for each rule.

![Use a constraint when one fits and app code for outside calls. Otherwise use a small guarded trigger](../images/triggers/decide.png)

*Constraints first and triggers last.*

| Need | Better Tool |
|---|---|
| A range or a fixed list | CHECK |
| A value derived from the same row | GENERATED column |
| Send an SMS or call an API | App code or an outbox table |
| Audit or updated_at on every write path | Trigger |
| A rule comparing OLD with NEW | Trigger |

> **Golden Rule**
> 
> Use a constraint when one can do the job. Keep triggers for small work every writer must do and write them down where the team looks.

---

## 12. A Real Story: The Backfill That Woke Every Trigger

Sankagiri in western Tamil Nadu is a lorry town where many families own a few trucks.

A transport company there runs 160 lorries and books about 1,400 consignments a day on PostgreSQL. Owner Palanivel Ponnusamy gives traders a tracking app fed by a sync job that copies rows whose updated_at moved. In 2023 a developer who later left added two triggers. One stamped updated_at on every UPDATE and one copied old and new rows into an audit table.

In August 2026 Palanivel wanted FASTag toll statements matched to trips. Plates had been typed as TN 52 and tn52 for years. Developer Sowmiya Kaliappan wrote a backfill of 50,000 rows per transaction and started it at 11 PM over 30 lakh consignments. Only 2.1 lakh plates were messy.

![One backfill woke the touch and audit triggers on 30 lakh rows. The sync queue jammed and the audit table filled the disk](../images/triggers/story.png)

*Two forgotten triggers turned a cleanup into an outage.*

By 5 AM the audit table had grown by 14 GB and the disk alarm rang at 93 percent. Every consignment since 2020 carried that night's updated_at. Live status waited behind 30 lakh old rows until 3 PM while traders phoned branches. Sowmiya had checked the ORM models but the triggers lived only in the database.

> 💡 **Step by Step**
> 
> - She listed triggers from information_schema and found nine the team never knew. Each now has a line in the schema README.
> - The touch trigger got `WHEN (OLD.* IS DISTINCT FROM NEW.*)` so a write that changes nothing keeps its time.
> - The audit trigger now fires on UPDATE OF freight and status and plate with a WHEN guard.
> - A BEFORE trigger now cleans plates on every write.
> - The backfill reran with a WHERE in batches of 5,000 and touched 2.1 lakh rows.
> - The 27.9 lakh audit rows with no real change were deleted after the accounts head checked a sample.

Her rerun took 40 minutes with no lag in tracking. Toll statements now match 99 percent of trips.

---

## 13. Watch Triggers Fire in SQLite

This demo replays the backfill on 2,000 consignments with 125 messy plates. A clock table keeps the output fixed. SQLite has row triggers with UPDATE OF and WHEN but cannot edit NEW so cleaning needs a second UPDATE.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const STATUS = ["booked", "in transit", "delivered"];
const CLEAN = (col) => `upper(replace(replace(${col}, ' ', ''), '-', ''))`;
const CHANGED = "OLD.vehicle_no IS NOT NEW.vehicle_no OR OLD.freight_paise IS NOT NEW.freight_paise OR OLD.status IS NOT NEW.status";
const ROW = (r) => `json_object('vehicle_no', ${r}.vehicle_no, 'freight_paise', ${r}.freight_paise, 'status', ${r}.status, 'updated_at', ${r}.updated_at)`;

const open = () => {
  const db = new DatabaseSync(":memory:");
  db.exec("PRAGMA foreign_keys = ON");
  db.exec(`
    CREATE TABLE clock (now TEXT NOT NULL);
    INSERT INTO clock VALUES ('09:00');
    CREATE TABLE consignments (
      id            INTEGER PRIMARY KEY,
      lr_no         TEXT    NOT NULL UNIQUE,
      vehicle_no    TEXT    NOT NULL,
      freight_paise INTEGER NOT NULL CHECK (freight_paise > 0),
      status        TEXT    NOT NULL CHECK (status IN ('booked', 'in transit', 'delivered')),
      updated_at    TEXT    NOT NULL
    );
    CREATE TABLE stops (
      id             INTEGER PRIMARY KEY,
      consignment_id INTEGER NOT NULL REFERENCES consignments (id) ON DELETE CASCADE,
      place          TEXT    NOT NULL
    );
    CREATE TABLE consignment_audit (
      id             INTEGER PRIMARY KEY,
      consignment_id INTEGER NOT NULL,
      action         TEXT    NOT NULL,
      old_row        TEXT,
      new_row        TEXT,
      changed_at     TEXT    NOT NULL
    );
  `);
  const add = db.prepare("INSERT INTO consignments VALUES (?, ?, ?, ?, ?, '09:00')");
  db.exec("BEGIN");
  for (let i = 1; i <= 2000; i++) {
    const series = String.fromCharCode(65 + (i % 26), 65 + ((i * 7) % 26));
    const num = String(1000 + ((i * 37) % 9000));
    let plate = `TN52${series}${num}`;
    if (i % 32 === 0) plate = `tn 52 ${series.toLowerCase()} ${num}`;
    else if (i % 16 === 0) plate = `TN-52-${series}-${num}`;
    add.run(i, `SKG${40000 + i}`, plate, 1500000 + (i % 9) * 25000, STATUS[(i - 1) % 3]);
  }
  db.exec("COMMIT");
  return db;
};

const unguarded = `
  CREATE TRIGGER consignments_touch AFTER UPDATE ON consignments
  BEGIN
    UPDATE consignments SET updated_at = (SELECT now FROM clock) WHERE id = NEW.id;
  END;
  CREATE TRIGGER consignments_audit AFTER UPDATE ON consignments
  BEGIN
    INSERT INTO consignment_audit (consignment_id, action, old_row, new_row, changed_at)
    VALUES (OLD.id, 'update', ${ROW("OLD")}, ${ROW("NEW")}, (SELECT now FROM clock));
  END;
`;

const guarded = `
  CREATE TRIGGER consignments_touch AFTER UPDATE OF vehicle_no, freight_paise, status ON consignments
  WHEN ${CHANGED}
  BEGIN
    UPDATE consignments SET updated_at = (SELECT now FROM clock) WHERE id = NEW.id;
  END;
  CREATE TRIGGER consignments_audit AFTER UPDATE OF vehicle_no, freight_paise, status ON consignments
  WHEN ${CHANGED}
  BEGIN
    INSERT INTO consignment_audit (consignment_id, action, old_row, new_row, changed_at)
    VALUES (OLD.id, 'update', ${ROW("OLD")}, ${ROW("NEW")}, (SELECT now FROM clock));
  END;
`;

const run = (db, sql) => {
  const total = () => db.prepare("SELECT total_changes() AS n").get().n;
  const before = total();
  try {
    const { changes } = db.prepare(sql).run();
    return `statement changed ${changes} and triggers wrote ${total() - before - changes} more rows`;
  } catch (err) {
    return `ERROR ${err.message}`;
  }
};
const count = (db, sql) => db.prepare(sql).get().n;
const report = (db) =>
  `audit rows ${count(db, "SELECT count(*) AS n FROM consignment_audit")} | stamped 23:00 ${count(db, "SELECT count(*) AS n FROM consignments WHERE updated_at = '23:00'")} | messy plates left ${count(db, `SELECT count(*) AS n FROM consignments WHERE vehicle_no <> ${CLEAN("vehicle_no")}`)}`;
const backfill = `UPDATE consignments SET vehicle_no = ${CLEAN("vehicle_no")}`;

console.log("1. Night backfill of 2000 consignments with unguarded triggers");
let db = open();
db.exec(unguarded);
console.log(`  messy plates before ${count(db, `SELECT count(*) AS n FROM consignments WHERE vehicle_no <> ${CLEAN("vehicle_no")}`)}`);
db.exec("UPDATE clock SET now = '23:00'");
console.log(`  backfill: ${run(db, backfill)}`);
console.log(`  ${report(db)}`);

console.log("\n2. Guarded triggers with UPDATE OF and WHEN");
db = open();
db.exec(guarded);
db.exec("UPDATE clock SET now = '23:00'");
console.log(`  same backfill: ${run(db, backfill)}`);
console.log(`  ${report(db)}`);
db = open();
db.exec(guarded);
db.exec("UPDATE clock SET now = '23:00'");
console.log(`  backfill with WHERE: ${run(db, `${backfill} WHERE vehicle_no <> ${CLEAN("vehicle_no")}`)}`);
console.log(`  ${report(db)}`);

console.log("\n3. A BEFORE trigger that checks and an AFTER INSERT trigger that cleans");
db.exec(`
  CREATE TRIGGER consignments_lock BEFORE UPDATE OF freight_paise, status ON consignments
  WHEN OLD.status = 'delivered' AND (${"NEW.freight_paise IS NOT OLD.freight_paise OR NEW.status IS NOT 'delivered'"})
  BEGIN
    SELECT RAISE(ABORT, 'a delivered consignment is locked');
  END;
  CREATE TRIGGER consignments_clean AFTER INSERT ON consignments
  WHEN NEW.vehicle_no IS NOT ${CLEAN("NEW.vehicle_no")}
  BEGIN
    UPDATE consignments SET vehicle_no = ${CLEAN("vehicle_no")} WHERE id = NEW.id;
  END;
`);
db.exec("UPDATE clock SET now = '23:30'");
console.log(`  book SKG42001 on ' tn 52 kp 4417': ${run(db, "INSERT INTO consignments VALUES (2001, 'SKG42001', ' tn 52 kp 4417', 1625000, 'booked', '23:30')")}`);
const booked = db.prepare("SELECT vehicle_no, updated_at FROM consignments WHERE id = 2001").get();
const cleanRow = db.prepare("SELECT old_row, new_row FROM consignment_audit WHERE consignment_id = 2001").get();
console.log(`  stored ${booked.vehicle_no} and the audit says ${JSON.parse(cleanRow.old_row).vehicle_no.trim()} became ${JSON.parse(cleanRow.new_row).vehicle_no}`);
console.log(`  SKG40002 marked delivered: ${run(db, "UPDATE consignments SET status = 'delivered' WHERE id = 2")}`);
console.log(`  ₹2,000 off SKG40003 after delivery: ${run(db, "UPDATE consignments SET freight_paise = freight_paise - 200000 WHERE id = 3")}`);
console.log(`  SKG40003 moved back to booked: ${run(db, "UPDATE consignments SET status = 'booked' WHERE id = 3")}`);

console.log("\n4. INSTEAD OF makes a view writable");
db.exec("CREATE VIEW branch_board AS SELECT lr_no, vehicle_no, status, freight_paise / 100.0 AS freight_rupees FROM consignments");
const boardUpdate = "UPDATE branch_board SET status = 'in transit', freight_rupees = 16250 WHERE lr_no = 'SKG40001'";
console.log(`  before the trigger: ${run(db, boardUpdate)}`);
db.exec(`
  CREATE TRIGGER branch_board_update INSTEAD OF UPDATE ON branch_board
  BEGIN
    UPDATE consignments
    SET status = NEW.status, freight_paise = CAST(round(NEW.freight_rupees * 100) AS INTEGER)
    WHERE lr_no = OLD.lr_no;
  END;
`);
console.log(`  after the trigger: ${run(db, boardUpdate)}`);
const one = db.prepare("SELECT status, freight_paise FROM consignments WHERE id = 1").get();
console.log(`  SKG40001 in the table is ${one.status} with freight_paise ${one.freight_paise}`);

console.log("\n5. Three triggers on the same event");
db.exec(`
  CREATE TABLE fired (n INTEGER PRIMARY KEY, name TEXT NOT NULL);
  CREATE TRIGGER stops_ledger AFTER INSERT ON stops BEGIN INSERT INTO fired (name) VALUES ('stops_ledger'); END;
  CREATE TRIGGER stops_sms AFTER INSERT ON stops BEGIN INSERT INTO fired (name) VALUES ('stops_sms'); END;
  CREATE TRIGGER stops_tracking AFTER INSERT ON stops BEGIN INSERT INTO fired (name) VALUES ('stops_tracking'); END;
`);
db.exec("INSERT INTO stops (consignment_id, place) VALUES (3, 'Bhavani')");
console.log(`  created ledger then sms then tracking and SQLite fired ${db.prepare("SELECT name FROM fired ORDER BY n").all().map((r) => r.name).join(" then ")}`);

console.log("\n6. A cascade delete fires the child table's trigger in SQLite");
db.exec(`
  INSERT INTO stops (consignment_id, place) VALUES (3, 'Kumarapalayam');
  CREATE TRIGGER stops_audit AFTER DELETE ON stops
  BEGIN
    INSERT INTO consignment_audit (consignment_id, action, old_row, changed_at)
    VALUES (OLD.consignment_id, 'stop removed', json_object('place', OLD.place), (SELECT now FROM clock));
  END;
  CREATE TRIGGER consignments_delete_audit AFTER DELETE ON consignments
  BEGIN
    INSERT INTO consignment_audit (consignment_id, action, old_row, changed_at)
    VALUES (OLD.id, 'deleted', ${ROW("OLD")}, (SELECT now FROM clock));
  END;
`);
console.log(`  delete SKG40003: ${run(db, "DELETE FROM consignments WHERE id = 3")}`);
for (const r of db.prepare("SELECT action, old_row FROM consignment_audit WHERE consignment_id = 3 ORDER BY id").all()) {
  console.log(`  audit ${r.action}${r.action === "stop removed" ? ` ${JSON.parse(r.old_row).place}` : ""}`);
}

console.log("\n7. A trigger that fires itself");
db = new DatabaseSync(":memory:");
db.exec(`
  CREATE TABLE clock (now TEXT NOT NULL);
  INSERT INTO clock VALUES ('10:00');
  CREATE TABLE consignments (id INTEGER PRIMARY KEY, status TEXT NOT NULL, updated_at TEXT NOT NULL);
  INSERT INTO consignments VALUES (1, 'booked', '09:00');
  CREATE TRIGGER consignments_touch AFTER UPDATE ON consignments
  BEGIN
    UPDATE consignments SET updated_at = (SELECT now FROM clock) WHERE id = NEW.id;
  END;
`);
const move = "UPDATE consignments SET status = 'in transit' WHERE id = 1";
console.log(`  recursive_triggers off: ${run(db, move)}`);
db.exec("PRAGMA recursive_triggers = ON");
console.log(`  recursive_triggers on: ${run(db, move)}`);
db.exec(`
  DROP TRIGGER consignments_touch;
  CREATE TRIGGER consignments_touch AFTER UPDATE ON consignments
  WHEN NEW.updated_at IS OLD.updated_at
  BEGIN
    UPDATE consignments SET updated_at = (SELECT now FROM clock) WHERE id = NEW.id;
  END;
`);
db.exec("UPDATE clock SET now = '11:00'");
console.log(`  on with a WHEN guard: ${run(db, "UPDATE consignments SET status = 'delivered' WHERE id = 1")}`);
const last = db.prepare("SELECT status, updated_at FROM consignments WHERE id = 1").get();
console.log(`  row is ${last.status} with updated_at ${last.updated_at}`);
```

Save the file as triggers.mjs and run `node triggers.mjs` in a terminal.

```plaintext
1. Night backfill of 2000 consignments with unguarded triggers
  messy plates before 125
  backfill: statement changed 2000 and triggers wrote 6000 more rows
  audit rows 4000 | stamped 23:00 2000 | messy plates left 0

2. Guarded triggers with UPDATE OF and WHEN
  same backfill: statement changed 2000 and triggers wrote 250 more rows
  audit rows 125 | stamped 23:00 125 | messy plates left 0
  backfill with WHERE: statement changed 125 and triggers wrote 250 more rows
  audit rows 125 | stamped 23:00 125 | messy plates left 0

3. A BEFORE trigger that checks and an AFTER INSERT trigger that cleans
  book SKG42001 on ' tn 52 kp 4417': statement changed 1 and triggers wrote 3 more rows
  stored TN52KP4417 and the audit says tn 52 kp 4417 became TN52KP4417
  SKG40002 marked delivered: statement changed 1 and triggers wrote 2 more rows
  ₹2,000 off SKG40003 after delivery: ERROR a delivered consignment is locked
  SKG40003 moved back to booked: ERROR a delivered consignment is locked

4. INSTEAD OF makes a view writable
  before the trigger: ERROR cannot modify branch_board because it is a view
  after the trigger: statement changed 0 and triggers wrote 3 more rows
  SKG40001 in the table is in transit with freight_paise 1625000

5. Three triggers on the same event
  created ledger then sms then tracking and SQLite fired stops_tracking then stops_sms then stops_ledger

6. A cascade delete fires the child table's trigger in SQLite
  delete SKG40003: statement changed 1 and triggers wrote 5 more rows
  audit stop removed Bhavani
  audit stop removed Kumarapalayam
  audit deleted

7. A trigger that fires itself
  recursive_triggers off: statement changed 1 and triggers wrote 1 more rows
  recursive_triggers on: ERROR too many levels of trigger recursion
  on with a WHEN guard: statement changed 1 and triggers wrote 1 more rows
  row is delivered with updated_at 11:00
```

Here is what each part of the code does.

1. **open.** Builds a fresh database with a clock.
2. **unguarded.** Fires on any UPDATE and the touch trigger's own UPDATE fires the audit again.
3. **guarded.** Adds UPDATE OF and WHEN so only real changes pass.
4. **run.** Compares the row count with `total_changes()` to expose hidden work.
5. **consignments_lock and consignments_clean.** A BEFORE check with RAISE and an AFTER INSERT fix.
6. **branch_board_update.** Turns a view write into paise on the table.
7. **Parts 5 to 7.** Order and a cascade and self recursion.

Fixing 125 plates made 6,000 hidden writes until guards cut it to 250. The view update reports 0 rows so an ORM checking that count would think it failed. MySQL would write no cascade audit rows.

Try these changes yourself.

1. Turn on `PRAGMA recursive_triggers` before part 1.
2. Add a BEFORE DELETE trigger that protects delivered consignments and rerun part 6.
3. Give branch_board an INSTEAD OF INSERT trigger that books a load.

---

## 14. Common Mistakes

These show up in incident reviews.

- A trigger for a rule a CHECK or UNIQUE or foreign key could hold.
- Backfills over every row when only a few need a change.
- Audit and touch triggers with no WHEN guard.
- Calling outside services from a trigger.
- Relying on the firing order of several triggers.
- Expecting MySQL cascades or TRUNCATE to run DELETE triggers.
- Triggers that live in nobody's notes.

---

## 15. Interview Questions

These come up in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is a trigger? | A function the database runs on its own when rows change. |
| BEFORE or AFTER? | BEFORE can change or reject the row. AFTER suits audit and summaries. |
| What is INSTEAD OF for? | Making a view writable by writing its base tables. |
| Row level or statement level? | Once per row with NEW and OLD or once per statement. |
| What are NEW and OLD? | The row after and before. INSERT has no OLD and DELETE has no NEW. |
| Do MySQL cascades fire triggers? | No. Rows removed by a foreign key action skip them. |
| When should you avoid a trigger? | When a constraint fits or the logic calls outside systems. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- BEFORE cleans and checks while AFTER audits and INSTEAD OF writes through views.
- Row level sees NEW and OLD and statement level runs once.
- UPDATE OF and WHEN keep triggers quiet when nothing changed.
- Never depend on order or recursion rules because they differ by database.
- Bulk writes multiply trigger work and hidden triggers surprise people.
- Constraints first and outside calls in the app.

This completes Module 5. The next lesson **Naming Conventions** starts Module 6 with clear names for tables and columns and keys and triggers.
