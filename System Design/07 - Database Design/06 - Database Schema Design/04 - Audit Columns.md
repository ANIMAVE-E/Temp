# Audit Columns

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/audit-columns

Sooner or later someone points at a row and asks when it changed and who did it. Audit columns answer from the row itself. The tables and columns lesson listed them briefly. This lesson shows how they go wrong in real systems and how to keep them honest.

![A prescriptions row with five audit columns for when and who and how many saves. Earlier edits are not kept](../images/audit-columns/overview.png)

*Five small columns answer when and who for the latest change.*

This lesson covers UTC storage with IST on screen and defaults and keeping updated_at right. It shows how the acting user reaches the database and what audit columns cannot tell you. Time windows and bulk imports follow and an optical chain in Bhadrak ties it together.

---

## 1. Understanding the Words

These terms come up whenever a team asks who touched a row.

| Term | Meaning |
|---|---|
| Audit columns | Columns on the row that record its creation and last change |
| created_at and created_by | When and by whom the row was inserted. They never change after that |
| updated_at and updated_by | When and by whom the row last changed. Each edit overwrites them |
| version | A counter that rises by one on every real change |
| UTC | The world clock for stored times. IST is UTC plus 5:30 |
| Session variable | A value set per connection or transaction that triggers can read |
| Backfill | A bulk job that fixes a column in existing rows |
| Audit log | A separate table that keeps every change with before and after values |

> 💡 **Think of It Like This**
> 
> Look at the red fire extinguisher near any shop counter. The maker painted the month of manufacture and the factory name on its body. A card hangs from its neck with the last refill date and the agency stamp and a refill number.
> 
> The card shows only the latest refill. If the agency boy forgets a new card it still shows last year. Every older refill lives in the agency register.
> 
> **The painted date is created_at and the factory name is created_by. Card date and stamp are updated_at and updated_by. The card number is version. A refill with no new card is an UPDATE that skips updated_at. The agency register is an audit log.**

---

## 2. Store UTC and Show IST

The data types lesson showed what TIMESTAMPTZ writes to disk. For audit columns store UTC and convert to IST only at the screen.

| Type | What It Stores | Fit for Audit Columns |
|---|---|---|
| PostgreSQL TIMESTAMPTZ | A UTC instant | Yes |
| PostgreSQL TIMESTAMP | Clock digits with no zone | No |
| MySQL TIMESTAMP | UTC converted to and from the session time_zone | Yes until January 2038 |
| MySQL DATETIME | The digits as written | Yes if every session runs in UTC |
| SQLite TEXT | Whatever string you insert | ISO 8601 text in UTC |

MySQL is the trap. `CURRENT_TIMESTAMP` returns the clock in the session time zone. So a DATETIME default on a server set to IST stores IST digits. Move to a UTC cloud server and new rows sit five and a half hours from old ones.

```sql
SET time_zone = '+00:00';

SELECT id,
       updated_at,
       CONVERT_TZ(updated_at, '+00:00', '+05:30') AS updated_ist
FROM prescriptions
WHERE id = 90412;
```

![An optometrist saves at 9:40 AM IST. The database stores 04:10 UTC and the API sends it in ISO form ending in Z. The screen shows 9:40 AM IST. A report for 14 September IST starts at 18:30 UTC on 13 September](../images/audit-columns/utc-flow.png)

*UTC in the middle and IST only at the two ends.*

The API sends ISO 8601 text that ends in Z and the screen turns it into IST.

```js
const updatedAt = new Date("2026-09-15T09:05:00Z");

const shown = new Intl.DateTimeFormat("en-IN", {
  timeZone: "Asia/Kolkata",
  dateStyle: "medium",
  timeStyle: "short",
}).format(updatedAt);
```

Here `shown` holds 2:35 PM IST on 15 September. Teams that store IST directly break the day a server or customer sits in another zone.

---

## 3. Defaults Fill the Insert

Defaults make the database stamp the row so no caller can forget.

```sql
CREATE TABLE prescriptions (
  id          bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id bigint       NOT NULL REFERENCES customers (id),
  left_cyl    numeric(4,2) NOT NULL,
  right_cyl   numeric(4,2) NOT NULL,
  created_at  timestamptz  NOT NULL DEFAULT now(),
  created_by  bigint       NOT NULL
              DEFAULT nullif(current_setting('app.user_id', true), '')::bigint
              REFERENCES staff (id),
  updated_at  timestamptz  NOT NULL DEFAULT now(),
  updated_by  bigint       NOT NULL
              DEFAULT nullif(current_setting('app.user_id', true), '')::bigint
              REFERENCES staff (id),
  version     integer      NOT NULL DEFAULT 1,
  CONSTRAINT prescriptions_updated_after_created CHECK (updated_at >= created_at)
);
```

- **The database clock wins.** App servers drift and a laptop script runs in IST.
- **Callers can still override.** A DEFAULT applies only when the column is left out.
- **updated_at starts equal to created_at.** NOT NULL keeps queries simple and sync jobs see fresh rows too.
- **version counts saves** but not what changed. Module 9 uses it for optimistic locking.

MySQL needs the fractional precision to match everywhere. DATETIME(3) takes CURRENT_TIMESTAMP(3) in both clauses or the statement is refused.

```sql
CREATE TABLE prescriptions (
  id         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  left_cyl   DECIMAL(4,2)    NOT NULL,
  right_cyl  DECIMAL(4,2)    NOT NULL,
  created_at DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  created_by BIGINT UNSIGNED NOT NULL,
  updated_at DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
                             ON UPDATE CURRENT_TIMESTAMP(3),
  updated_by BIGINT UNSIGNED NOT NULL,
  version    INT UNSIGNED    NOT NULL DEFAULT 1
);
```

---

## 4. Keeping updated_at Correct

A DEFAULT fires on insert only. Every later change needs something to move updated_at.

- **Set in App Code**: The ORM stamps each save and knows the user. Raw SQL skips it. Django auto_now ignores queryset updates and Rails update_all skips timestamps.
- **Set in the Database**: MySQL ON UPDATE or a PostgreSQL trigger stamps every write from every client. Bulk jobs pay one trigger call per row.

| Engine | Keeps updated_at | Fills updated_by |
|---|---|---|
| MySQL | The ON UPDATE clause on the column | A BEFORE trigger reading a user variable |
| PostgreSQL | A BEFORE trigger because no ON UPDATE clause exists | The same trigger reading current_setting |
| SQLite | An AFTER trigger that writes the row again | The app in every UPDATE |

The triggers lesson built a touch trigger. This fuller one also fills updated_by and version and freezes the created columns.

```sql
CREATE FUNCTION stamp_audit_columns() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.created_at := OLD.created_at;
  NEW.created_by := OLD.created_by;
  NEW.updated_at := now();
  NEW.updated_by := nullif(current_setting('app.user_id', true), '')::bigint;
  NEW.version    := OLD.version + 1;
  RETURN NEW;
END;
$$;

CREATE TRIGGER prescriptions_stamp
BEFORE UPDATE ON prescriptions
FOR EACH ROW
WHEN (OLD.* IS DISTINCT FROM NEW.*)
EXECUTE FUNCTION stamp_audit_columns();
```

- Copying OLD into the created columns makes them read only.
- The WHEN guard skips saves that change nothing.
- A generated column cannot do this because `now()` is not immutable.

MySQL keeps the time itself but needs a trigger for the person.

```sql
SET @app_user_id = 31;

CREATE TRIGGER prescriptions_stamp_user
BEFORE UPDATE ON prescriptions
FOR EACH ROW
SET NEW.updated_by = @app_user_id;
```

- ON UPDATE moves the time only when another column gets a different value. A SET list that names updated_at wins over it.
- MySQL has no SET LOCAL. A user variable lasts for the whole connection so set it on every request.

> **Golden Rule**
> 
> Let the database fill audit columns from its own clock and a per transaction user. App code can forget but a default and a trigger cannot.

---

## 5. Who Made the Change

Every request shares one database login so `current_user` names the app and never the person.

![Lab desk user 31 clicks Save and the API opens a transaction with the user setting. The trigger copies 31 into updated_by and COMMIT clears the setting](../images/audit-columns/who-flow.png)

*The person rides along with the transaction.*

```sql
BEGIN;
SET LOCAL app.user_id = '31';
UPDATE prescriptions SET left_cyl = -1.25 WHERE id = 90412;
COMMIT;

SELECT current_setting('app.user_id', true);
```

SET cannot take a bind parameter so drivers call set_config with true as the last argument. That means local to the transaction.

```js
await client.query("BEGIN");
await client.query("SELECT set_config('app.user_id', $1, true)", [String(user.id)]);
await client.query("UPDATE prescriptions SET left_cyl = $1 WHERE id = $2", [-1.75, 90412]);
await client.query("COMMIT");
```

- **LOCAL matters.** The value ends at COMMIT or ROLLBACK. A plain SET stays on the pooled connection and blames the wrong person later.
- **The empty string trap.** After COMMIT the last SELECT above returns an empty string and a cast to bigint would fail. `nullif` turns it into NULL.
- **Fail loudly.** With updated_by NOT NULL a write that forgot to name a user is refused.

---

## 6. What Audit Columns Cannot Tell You

Audit columns describe the latest state of the row and nothing before it.

![A row created on 14 September is edited by lab desk 31 on the 15th and by optometrist 15 on the 16th. Only the first and last events stay on the row](../images/audit-columns/last-only.png)

*The middle edit leaves no trace.*

- Earlier edits and the people who made them are overwritten.
- Old values are gone and nothing says which column changed.
- A DELETE takes the row and its stamps away together.
- Reads leave no mark.

An audit log or history table is a different tool. The triggers lesson wrote one.

- **Audit Columns**: Five columns on the row itself. Cheap and quick to read. They cover the latest change only.
- **Audit Log or History Table**: One row per change with old and new values. It answers what happened last Tuesday but grows fast.

---

## 7. Querying a Time Window

Which prescriptions changed yesterday? The window must be an IST day written as UTC instants.

```sql
SELECT id, updated_by,
       updated_at AT TIME ZONE 'Asia/Kolkata' AS updated_ist
FROM prescriptions
WHERE updated_at >= '2026-09-15 00:00+05:30'
  AND updated_at <  '2026-09-16 00:00+05:30'
  AND version > 1
ORDER BY updated_at;

CREATE INDEX prescriptions_created_at_idx ON prescriptions (created_at);
```

- An IST day runs from 18:30 UTC the evening before. Grouping by the UTC date puts late night rows on the wrong day.
- The range includes its start and stops before its end. The DQL lesson showed what BETWEEN does to the last day.
- `version > 1` keeps edits and drops rows that were only inserted.
- Reports filter created_at by time range so it usually earns an index. Module 7 covers indexing.

---

## 8. Bulk Imports and Backfills

Bulk jobs write thousands of rows at once and break audit columns in their own ways.

```sql
BEGIN;
SET LOCAL app.user_id = '7';

INSERT INTO prescriptions (customer_id, left_cyl, right_cyl, created_at, updated_at)
SELECT customer_id, left_cyl, right_cyl,
       made_on    AT TIME ZONE 'Asia/Kolkata',
       changed_on AT TIME ZONE 'Asia/Kolkata'
FROM staging.old_prescriptions;

COMMIT;
```

- **Left out columns take the import time.** Skip created_at and ten years of history land on one night.
- **Old clock digits need a zone.** `AT TIME ZONE` reads IST digits and returns a UTC instant.
- **Backfills fire the stamp trigger.** Run fixes as a job user such as 7 so reports can skip them.
- **A freeze trigger blocks fixes to created_at.** Run those fixes before the trigger exists or with it disabled. In MySQL `updated_at = updated_at` in the SET list keeps the old stamp.
- **The CHECK catches swapped columns** in a badly mapped file.

> **Golden Rule**
> 
> Every bulk job names its own user and carries the source times. Otherwise its rows look like a person's work on the night it ran.

---

## 9. A Real Story: The Cylinder That Changed

Bhadrak in north Odisha is a district town serving the villages around it.

An optical chain there runs 11 stores and one lens lab. Owner Bibhuti Satapathy has an optometrist in each store who types eye power into a shared app. The lab grinds about 180 pairs a day from those rows. In March 2025 the chain moved 1,42,000 prescriptions from MySQL to managed PostgreSQL.

In September 2026 a schoolteacher came back dizzy in new glasses. The store 3 optometrist had typed minus 1.75 for the left cylinder but the row said minus 1.25. Bibhuti asked developer Smruti Biswal who changed it and when.

Smruti found three gaps. The row's updated_at matched created_at because the migration tool had dropped `ON UPDATE CURRENT_TIMESTAMP`. There was no updated_by and every write used one login called optics_app. Every older prescription showed 16 March 2025 as its created_at because the copy script left that column out. So the yearly eye test reminder stayed silent for a year and then messaged 48,000 customers in one morning.

Nobody could say who changed her row. The lab ground her lens again and Smruti fixed the table.

> 💡 **Step by Step**
> 
> - She rewrote created_at for old rows from the MySQL dump with `AT TIME ZONE 'Asia/Kolkata'` since DATETIME held IST digits.
> - Only then did she add the stamp trigger that freezes the created columns. Adding it first would have blocked her fix.
> - The API now opens every transaction with `set_config('app.user_id', $1, true)` and updated_by became NOT NULL.
> - Lab desks and the import job got their own staff rows.
> - She added the CHECK and an index on created_at for the reminder job.
> - Bibhuti wanted every version kept so a history table filled by a trigger went in beside the audit columns.

![The API names the user in each transaction and a trigger stamps the prescriptions row. Another trigger copies every version into a history table](../images/audit-columns/after.png)

*The row answers who and when while history keeps the rest.*

In October the history table showed lab desk 2 changing two prescriptions to the nearest lens blank in stock. Bibhuti removed power editing from every lab screen that week.

---

## 10. Watch Audit Columns Work in SQLite

This demo replays the story on four prescriptions. One edit lands before the trigger exists and later edits carry the user from the app. A window query and an import close it out.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
let clock = "";
let actingUser = null;
db.function("app_now", () => clock);
db.function("app_user", () => actingUser);
db.exec("PRAGMA foreign_keys = ON");

db.exec(`
  CREATE TABLE staff (
    id   INTEGER PRIMARY KEY,
    role TEXT    NOT NULL
  );
  INSERT INTO staff VALUES
    (7, 'import job'), (14, 'optometrist store 3'), (15, 'optometrist store 5'),
    (22, 'manager store 3'), (31, 'lab desk 2');

  CREATE TABLE prescriptions (
    id         INTEGER PRIMARY KEY,
    customer   TEXT    NOT NULL,
    left_cyl   REAL    NOT NULL,
    right_cyl  REAL    NOT NULL,
    created_at TEXT    NOT NULL DEFAULT (app_now()),
    created_by INTEGER NOT NULL DEFAULT (app_user()) REFERENCES staff (id),
    updated_at TEXT    NOT NULL DEFAULT (app_now()),
    updated_by INTEGER NOT NULL DEFAULT (app_user()) REFERENCES staff (id),
    version    INTEGER NOT NULL DEFAULT 1,
    CHECK (updated_at >= created_at)
  );
`);

const act = (user, utc, sql, ...params) => {
  actingUser = user;
  clock = utc;
  return db.prepare(sql).run(...params);
};

const ADD = "INSERT INTO prescriptions (customer, left_cyl, right_cyl) VALUES (?, ?, ?)";
const pad = (v, n) => String(v).padEnd(n);

const show = (title, where = "1 = 1") => {
  console.log(title);
  console.log(`  ${pad("id", 4)}${pad("left", 7)}${pad("right", 7)}${pad("created_at", 21)}${pad("by", 4)}${pad("updated_at", 21)}${pad("by", 4)}v`);
  const rows = db.prepare(`
    SELECT id, printf('%.2f', left_cyl) AS l, printf('%.2f', right_cyl) AS r,
           created_at, created_by, updated_at, updated_by, version
    FROM prescriptions WHERE ${where} ORDER BY id`).all();
  for (const r of rows) {
    console.log(`  ${pad(r.id, 4)}${pad(r.l, 7)}${pad(r.r, 7)}${pad(r.created_at, 21)}${pad(r.created_by, 4)}${pad(r.updated_at, 21)}${pad(r.updated_by, 4)}${r.version}`);
  }
  console.log("");
};

act(14, "2026-09-14 04:10:00", ADD, "C1041", -1.75, -0.5);
act(14, "2026-09-14 06:25:00", ADD, "C1042", -0.75, -1.0);
act(15, "2026-09-14 12:40:00", ADD, "C1043", -2.0, -2.25);
act(15, "2026-09-14 19:05:00", ADD, "C1044", -0.5, -0.5);
show("1. Defaults filled every audit column (times in UTC)");

act(31, "2026-09-15 06:22:00", "UPDATE prescriptions SET left_cyl = -1.25 WHERE id = 1");
show("2. Lab desk 31 edits row 1 with no trigger in place", "id = 1");

db.exec(`
  CREATE TRIGGER prescriptions_stamp
  AFTER UPDATE OF left_cyl, right_cyl ON prescriptions
  FOR EACH ROW
  WHEN OLD.left_cyl IS NOT NEW.left_cyl OR OLD.right_cyl IS NOT NEW.right_cyl
  BEGIN
    UPDATE prescriptions
    SET updated_at = app_now(), updated_by = app_user(), version = OLD.version + 1
    WHERE id = NEW.id;
  END;
`);

act(22, "2026-09-15 09:05:00", "UPDATE prescriptions SET left_cyl = -1.75 WHERE id = 1");
act(31, "2026-09-15 11:40:00", "UPDATE prescriptions SET right_cyl = -1.25 WHERE id = 2");
act(15, "2026-09-16 04:50:00", "UPDATE prescriptions SET right_cyl = -1.0 WHERE id = 2");
act(31, "2026-09-16 05:00:00", "UPDATE prescriptions SET left_cyl = -2.0 WHERE id = 3");
show("3. With the trigger and the acting user passed from the app");

const IST_DAY_15 = ["2026-09-14 18:30:00", "2026-09-15 18:30:00"];
console.log(`4. Rows changed on 15 Sep IST (UTC ${IST_DAY_15[0]} up to ${IST_DAY_15[1]})`);
const changed = db.prepare(`
  SELECT id, datetime(updated_at, '+330 minutes') AS ist, updated_by, version
  FROM prescriptions
  WHERE updated_at >= ? AND updated_at < ?
  ORDER BY updated_at`).all(...IST_DAY_15);
for (const r of changed) console.log(`  row ${r.id} at ${r.ist} IST by ${r.updated_by} version ${r.version}`);
const edits = changed.filter((r) => r.version > 1).map((r) => r.id);
console.log(`  only edits with version above 1: row ${edits.join(", ")}`);
const byUtcDate = db.prepare("SELECT count(*) AS n FROM prescriptions WHERE date(created_at) = '2026-09-14'").get().n;
const byIstDay = db.prepare("SELECT count(*) AS n FROM prescriptions WHERE created_at >= ? AND created_at < ?").get("2026-09-13 18:30:00", "2026-09-14 18:30:00").n;
console.log(`  created on 14 Sep by UTC date: ${byUtcDate} rows`);
console.log(`  created on 14 Sep by IST day: ${byIstDay} rows`);
console.log("");

const ledger = [
  { code: "L501", made: "2024-11-03 10:15:00", changed: "2024-11-03 10:15:00" },
  { code: "L502", made: "2025-01-18 14:50:00", changed: "2025-02-02 11:05:00" },
  { code: "L503", made: "2025-02-10 17:30:00", changed: "2025-02-09 12:00:00" },
];
for (const row of ledger) act(7, "2026-09-20 21:00:00", ADD, row.code, -1.0, -1.0);
console.log("5. Import that left created_at out");
for (const r of db.prepare("SELECT customer, created_at, created_by FROM prescriptions WHERE customer LIKE 'L%' ORDER BY id").all()) {
  console.log(`  ${r.customer} created ${r.created_at} by ${r.created_by}`);
}
console.log("");

console.log("6. Backfill from the ledger's IST clock times");
const fix = db.prepare(`
  UPDATE prescriptions
  SET created_at = datetime(?, '-330 minutes'), updated_at = datetime(?, '-330 minutes')
  WHERE customer = ?`);
for (const row of ledger) {
  try {
    fix.run(row.made, row.changed, row.code);
    const r = db.prepare("SELECT created_at, updated_at FROM prescriptions WHERE customer = ?").get(row.code);
    console.log(`  ${row.code} created ${r.created_at} updated ${r.updated_at}`);
  } catch (e) {
    console.log(`  ${row.code} refused: ${e.message}`);
  }
}
```

Save the file as audit_columns.mjs and run `node audit_columns.mjs` in a terminal.

```plaintext
1. Defaults filled every audit column (times in UTC)
  id  left   right  created_at           by  updated_at           by  v
  1   -1.75  -0.50  2026-09-14 04:10:00  14  2026-09-14 04:10:00  14  1
  2   -0.75  -1.00  2026-09-14 06:25:00  14  2026-09-14 06:25:00  14  1
  3   -2.00  -2.25  2026-09-14 12:40:00  15  2026-09-14 12:40:00  15  1
  4   -0.50  -0.50  2026-09-14 19:05:00  15  2026-09-14 19:05:00  15  1

2. Lab desk 31 edits row 1 with no trigger in place
  id  left   right  created_at           by  updated_at           by  v
  1   -1.25  -0.50  2026-09-14 04:10:00  14  2026-09-14 04:10:00  14  1

3. With the trigger and the acting user passed from the app
  id  left   right  created_at           by  updated_at           by  v
  1   -1.75  -0.50  2026-09-14 04:10:00  14  2026-09-15 09:05:00  22  2
  2   -0.75  -1.00  2026-09-14 06:25:00  14  2026-09-16 04:50:00  15  3
  3   -2.00  -2.25  2026-09-14 12:40:00  15  2026-09-14 12:40:00  15  1
  4   -0.50  -0.50  2026-09-14 19:05:00  15  2026-09-14 19:05:00  15  1

4. Rows changed on 15 Sep IST (UTC 2026-09-14 18:30:00 up to 2026-09-15 18:30:00)
  row 4 at 2026-09-15 00:35:00 IST by 15 version 1
  row 1 at 2026-09-15 14:35:00 IST by 22 version 2
  only edits with version above 1: row 1
  created on 14 Sep by UTC date: 4 rows
  created on 14 Sep by IST day: 3 rows

5. Import that left created_at out
  L501 created 2026-09-20 21:00:00 by 7
  L502 created 2026-09-20 21:00:00 by 7
  L503 created 2026-09-20 21:00:00 by 7

6. Backfill from the ledger's IST clock times
  L501 created 2024-11-03 04:45:00 updated 2024-11-03 04:45:00
  L502 created 2025-01-18 09:20:00 updated 2025-02-02 05:35:00
  L503 refused: CHECK constraint failed: updated_at >= created_at
```

Here is what each part of the code does.

1. **app_now and app_user.** Stand in for the clock and the session user. Fixed times keep the output stable where real tables use CURRENT_TIMESTAMP.
2. **prescriptions.** Defaults fill all four audit columns and a CHECK guards their order.
3. **act.** Sets the acting user and the clock and runs one statement.
4. **prescriptions_stamp.** Fires only when a power column really changes. SQLite cannot assign to NEW so it writes the row again.
5. **The last two parts.** Turn the IST day into a UTC range and then load and fix the ledger rows.

Row 1 shows version 2 though it was edited twice because the first edit left nothing behind. Row 2 was edited on 15 September by lab desk 31 but a later edit moved its stamp out of the window. The UTC date puts row 4 on 14 September though in IST it was made after midnight.

Try these changes yourself.

1. Remove the WHEN guard and save row 3 unchanged. Watch version climb anyway.
2. Set actingUser to null before an edit and see the NOT NULL rule refuse it.
3. Add a history table filled by a trigger and list every change to row 2.

---

## 11. Common Mistakes

These show up in schemas that grew without a plan.

- Storing IST clock digits in DATETIME or a zoneless TIMESTAMP.
- Taking timestamps from app servers instead of the database clock.
- Expecting PostgreSQL to refresh updated_at the way MySQL does.
- Filling updated_by from current_user when every request shares one login.
- A plain SET for the acting user on a pooled connection.
- Treating audit columns as a history of changes.
- Imports that leave created_at out so every row gets the import night.

---

## 12. Interview Questions

These come up in schema design rounds.

| Question | Short Answer |
|---|---|
| What are audit columns? | Columns that record when and by whom a row was made and last changed. |
| Why store audit times in UTC? | One clock for every server and region. Convert to IST only on screen. |
| TIMESTAMP or DATETIME in MySQL? | TIMESTAMP converts through the session zone and ends in 2038. DATETIME keeps digits so write UTC. |
| Does PostgreSQL refresh updated_at on its own? | No. There is no ON UPDATE clause so a trigger must do it. |
| Why not a generated column for updated_at? | Generation expressions must be immutable and now() is not. |
| How does the database learn the app user? | The app sets a transaction local variable and a default or trigger reads it. |
| What breaks in a bulk import? | Left out columns take the import time. Carry source times in UTC. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Audit columns record when and by whom a row was made and last changed.
- Store UTC and show IST only at the screen.
- Defaults stamp inserts from the database clock.
- MySQL has ON UPDATE while PostgreSQL needs a trigger.
- The acting user travels in a transaction local setting.
- Audit columns keep the last change only and history needs an audit log.
- Query IST days as UTC ranges and make bulk jobs carry source times.

The next lesson **Soft Delete** looks at rows that are marked as removed instead of being deleted.
