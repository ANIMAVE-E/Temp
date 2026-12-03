# Schema Migration

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/schema-migration

A schema is never finished. Every release adds a column or a table or loosens a rule. The DDL lesson showed why such changes live in numbered files and never in a production console. This lesson follows those files. A runner applies each one once on every database. A history table records what ran and a checksum proves the file has not changed since.

![Files go to a runner that reads schema_migrations. An edited applied file stops the run. Each pending file runs in a transaction and is recorded or rolled back](../images/schema-migration/overview.png)

*One run of a migration tool.*

It covers naming and the history table and forward fixes. Then come backfills and failures and running migrations at deploy. Tools and state based diffs follow. A school app in Nalgonda and a small SQLite runner close it.

---

## 1. Understanding the Words

These words appear in every migration tool.

| Term | Meaning |
|---|---|
| Migration | A script that moves the schema from one version to the next |
| Runner | The tool that finds pending migrations and applies them in order |
| History table | A table in the database listing every migration that ran |
| Checksum | A short fingerprint of the file text saved when it ran |
| Down script | A script that undoes a migration |
| Forward fix | A new migration that corrects an earlier one |
| Backfill | Filling existing rows for a new column |

> 💡 **Think of It Like This**
> 
> Think about a child's vaccination card from the health centre. The schedule lists doses in a fixed order and each dose given goes on the card with its batch number.
> 
> At each visit the nurse reads the card and gives only the doses that are due. She never repeats one and cannot take one back. A weak dose is followed by an extra dose later.
> 
> An overwritten batch number makes the nurse stop and check. Two nurses never vaccinate one child at once because only one holds the card.
> 
> **The schedule is the ordered list of migration files. The card is the history table and each batch number is a checksum. The nurse is the runner and the extra dose is a forward fix. Holding the card is the migration lock.**

---

## 2. What a Migration Is

A migration is a small script with one job. It moves the schema from version N to N plus 1 and leaves a record that it did.

```plaintext
db/migrations/
  V1__create_students.sql
  V2__create_attendance.sql
  V3__index_attendance_day.sql
  V4__add_sections.sql
  V5__allow_period_9.sql
```

Here is V4 in PostgreSQL. Its three statements form one change that ships with the code that reads `section_id`.

```sql
CREATE TABLE sections (
  id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text   NOT NULL UNIQUE
);
ALTER TABLE students ADD COLUMN section_id bigint REFERENCES sections (id);
CREATE INDEX students_section_id_idx ON students (section_id);
```

Two naming styles set the order.

- **Sequential Numbers**: Flyway runs files like V41__add_holidays.sql by number. The order is easy to read but two branches can both pick V41.
- **Timestamps**: Rails and Knex and Prisma Migrate name files like 20261103101500_add_holidays. Names rarely clash but a late merge can bring an older file.

Rails runs any version it has not seen. Flyway stops at such a file unless its outOfOrder setting is on.

---

## 3. The History Table Remembers What Ran

Every runner keeps a table inside the database it manages and compares it with the files.

```sql
CREATE TABLE schema_migrations (
  version      bigint      PRIMARY KEY,
  name         text        NOT NULL,
  checksum     text        NOT NULL,
  applied_at   timestamptz NOT NULL DEFAULT now(),
  applied_by   text        NOT NULL,
  execution_ms integer     NOT NULL
);
```

1. Hash every file.
2. Stop if an applied file hashes differently.
3. Skip files already listed.
4. Run each pending file in order and insert its row in the same transaction.

Committing the row with the change means a crash never leaves one without the other.

---

## 4. Never Edit a Migration That Already Ran

A file that ran in production has done its work there. Editing it changes nothing in that database.

Fresh laptops and CI databases run the edited text while production keeps the old result. That silent gap is drift and a checksum turns it into a loud error.

- **The logic changed.** Restore the original from git and put the change in a new migration.
- **Only spacing changed.** Undo it or accept the new hash once with Flyway repair or Liquibase clear checksums.
- **It never left your laptop.** Then you may edit it and rebuild your local database.

> **Golden Rule**
> 
> Once a migration has run on any shared database it is frozen. Every fix goes in a new file with the next version.

---

## 5. Up Scripts and Down Scripts

Many tools pair each change with an undo. `golang-migrate` uses 000007_add_remarks.up.sql and 000007_add_remarks.down.sql.

```sql
ALTER TABLE attendance ADD COLUMN remarks text;

ALTER TABLE attendance DROP COLUMN remarks;
```

Down scripts help on a laptop. In production many teams write forward fixes instead.

- **Data does not come back.** The down for DROP COLUMN only adds an empty column.
- **New rows use the new shape.** Rolling back an hour later loses that hour of writes.
- **Nobody tests them.** They first run on the worst day of the year.

What you usually roll back is the app. That works when the new schema still suits the old code.

- **Down Migrations**: Quick undo while developing. Liquibase and Rails and Knex support it. On real data it can lose writes.
- **Forward Fixes**: A broken V7 is followed by V8. Every database moves the same way and the history shows both steps.

---

## 6. One Change per File and Backfills on Their Own

A migration should do one thing you can name in a few words. `add_sections` is one change while `add_sections_and_fix_fees` is two. Small files fail in a clear place and hold locks briefly.

Backfills need the most care. This file froze the school app in the story.

```sql
BEGIN;
ALTER TABLE attendance ADD COLUMN section_id bigint;
UPDATE attendance a
SET section_id = s.section_id
FROM students s
WHERE s.id = a.student_id;
COMMIT;
```

ADD COLUMN takes an ACCESS EXCLUSIVE lock in PostgreSQL and keeps it until COMMIT. The UPDATE then rewrites 4 crore rows while nobody can read or write the table.

![V90 fills section_id inside its transaction and locks 4 crore rows. V93 adds the column alone and a job fills 5,000 rows per batch](../images/schema-migration/backfill.png)

*Fast DDL in the file and slow data work in a job.*

So the migration keeps only the fast DDL and a job fills rows in batches it can resume.

```sql
UPDATE attendance a
SET section_id = s.section_id
FROM students s
WHERE s.id = a.student_id
  AND a.id > $1 AND a.id <= $1 + 5000;
```

The job moves $1 forward by 5,000 each round and saves it. Widening a key online from the Data Types lesson needs more steps and the next lesson covers them.

---

## 7. What a Failed Migration Leaves Behind

The DDL lesson showed which databases roll DDL back. That decides what a half finished file leaves behind.

| Database | File Fails on Statement 3 | Runner Rule |
|---|---|---|
| PostgreSQL and SQLite | Statements 1 and 2 roll back too | Wrap each file in a transaction |
| MySQL | Statements 1 and 2 stay committed | Keep one DDL statement per file |

After any failure `golang-migrate` marks the version dirty and waits for a manual fix. CREATE INDEX CONCURRENTLY cannot run in a transaction at all. Rails `disable_ddl_transaction!` and Django `atomic = False` run such a file outside one.

---

## 8. Running Migrations in CI and at Deploy

CI proves the files work and the deploy applies them.

- **CI from empty.** Build a database from V1 and run the tests on it.
- **CI from production.** Apply the new files to a production copy to catch drift.
- **Migrate before code.** Then roll out the app that needs the change.

![A pull request adds V92. CI builds from V1 and tries the new files on a production copy. One job takes the lock and applies V92 before servers roll out. Migrating at boot runs one file twice](../images/schema-migration/release.png)

*Migrations run once per release from one place.*

Migrating at app boot breaks once several servers start together. Two fixes keep it to one runner.

- **One job.** A Kubernetes Job or a Heroku release phase runs once and servers start after it succeeds.
- **Database lock.** Each runner locks before reading history so the others wait and find nothing pending.

```sql
SELECT pg_advisory_lock(727001);
SELECT pg_advisory_unlock(727001);

SELECT GET_LOCK('schema_migrations', 600);
SELECT RELEASE_LOCK('schema_migrations');
```

PostgreSQL uses the first pair and MySQL the second. Both end when the connection closes while the lock rows of Liquibase and Knex can outlive a crash.

> **Golden Rule**
> 
> Run migrations once per release from one place under a lock. Never let every app server migrate at boot.

---

## 9. Test on Production Sized Data

A file that takes 40 ms on 6,000 laptop rows can take 13 minutes on 4 crore.

- Restore last night's backup with names and phone numbers masked.
- Apply pending files and time each one.
- Look for full table work such as ALTER COLUMN TYPE which rewrites every row.
- Send any file slower than 2 seconds for a second review.

Changes that need zero downtime get a lesson of their own in Module 15.

---

## 10. The Tools in One Line Each

Every stack has a runner. Only some of them store a checksum.

| Tool | Files | History Table |
|---|---|---|
| Flyway | SQL files like `V1__create_students.sql` | `flyway_schema_history` with a checksum |
| Liquibase | Changesets in XML or YAML or JSON or SQL | `DATABASECHANGELOG` with an MD5 checksum plus a lock table |
| Rails migrations | Ruby classes with a timestamp version | `schema_migrations` with versions only |
| Django migrations | Numbered Python files per app from makemigrations | `django_migrations` with app and name |
| Prisma Migrate | SQL in timestamped folders from `schema.prisma` | `_prisma_migrations` with a checksum |
| Knex | JavaScript files with up and down functions | `knex_migrations` plus `knex_migrations_lock` |
| `golang-migrate` | Paired up and down SQL files | `schema_migrations` with a dirty flag |
| Alembic | Python revisions linked by `down_revision` | `alembic_version` with the current revision |

---

## 11. State Based or Versioned

Everything so far is versioned. The other style starts from the end result.

![Versioned means writing each step for a runner. State based means writing the target schema for a tool that diffs it with the live database. Each has one strength and one risk](../images/schema-migration/styles.png)

*Two ways to reach the schema you want.*

A state based tool keeps one file with the whole desired schema and diffs it against the live database to write the DDL. Atlas and Skeema and SQL Server Data Tools work this way.

| Question | Versioned | State Based |
|---|---|---|
| Who writes the DDL? | You write every statement | The tool writes it from a diff |
| Renames | Exact because you write RENAME | Can look like a drop plus a new column |
| Data backfills | Fit as their own steps | Live outside the tool |
| Drift | Found only if you check | The next apply pulls it back to the file |

Many teams mix both. Django `makemigrations` and `prisma migrate dev` and `atlas migrate diff` turn the desired schema into a versioned file that you review and commit.

---

## 12. A Real Story: The Ninth Period

Nalgonda is a district headquarters in southern Telangana about 100 km from Hyderabad.

A small company there sells a school app to 140 private schools. Founder Kalyani Enugula runs it and developer Tirupathi Ravula built it on Node.js and PostgreSQL. Teachers mark attendance from 9:00 to 9:30 each morning into a table of 4 crore rows.

Three autoscaled servers each ran pending SQL files at boot and the history kept only names.

- In October a developer changed `BETWEEN 1 AND 8` to 9 inside V83 for an evening period. Fresh CI and staging databases passed. Production had run V83 months earlier and kept 8 so ninth period marks failed only there.
- In November V90 added `section_id` and filled it in one transaction. A laptop took under a second. Shipped at 8:55 AM it locked attendance for 13 minutes.
- Slow health checks made the autoscaler add four servers. Each queued on that lock and then crashed on a duplicate column.

![An 8:55 AM release runs V90 with an ALTER plus an UPDATE. Attendance stays locked for 13 minutes while four extra servers queue and crash](../images/schema-migration/story.png)

*One backfill stopped 140 schools.*

Kalyani wanted releases that never touch the morning rush.

> 💡 **Step by Step**
> 
> - Tirupathi traced the period errors to the edit and restored V83. V92 then allowed period 9 everywhere.
> - He moved to Flyway. Its baseline command marked production at version 91 and later files got checksums.
> - One release job took the lock and migrated before servers rolled out.
> - V93 added section_id alone and a batch job filled it after 4 PM.
> - Each release ran first on a masked copy of production and files over 2 seconds got a second review.
> - Down scripts stayed on laptops and production got forward fixes.

In the next two months 21 migrations shipped and the slowest took 1.4 seconds. A checksum stopped one release when V95 was edited after shipping.

---

## 13. Build a Tiny Migration Runner in SQLite

This demo builds the runner from section 3 and replays the story in memory.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";
import { createHash } from "node:crypto";

const sum = (sql) => createHash("sha256").update(sql).digest("hex");

const migrate = (db, files) => {
  db.exec(`CREATE TABLE IF NOT EXISTS schema_migrations (
    version  INTEGER PRIMARY KEY,
    name     TEXT NOT NULL,
    checksum TEXT NOT NULL
  )`);
  const ran = new Map(db.prepare("SELECT version, checksum FROM schema_migrations").all().map((r) => [r.version, r.checksum]));
  for (const f of files) {
    if (ran.has(f.version) && ran.get(f.version) !== sum(f.sql)) {
      return console.log(`  refused: V${f.version} ${f.name} changed after it ran (history ${ran.get(f.version).slice(0, 8)} file ${sum(f.sql).slice(0, 8)})`);
    }
  }
  const pending = files.filter((f) => !ran.has(f.version)).sort((a, b) => a.version - b.version);
  if (!pending.length) console.log(`  nothing to apply and ${ran.size} applied files skipped`);
  for (const f of pending) {
    db.exec("BEGIN");
    try {
      db.exec(f.sql);
      db.prepare("INSERT INTO schema_migrations (version, name, checksum) VALUES (?, ?, ?)").run(f.version, f.name, sum(f.sql));
      db.exec("COMMIT");
      console.log(`  applied V${f.version} ${f.name} checksum ${sum(f.sql).slice(0, 8)}`);
    } catch (e) {
      db.exec("ROLLBACK");
      return console.log(`  V${f.version} ${f.name} failed and rolled back (${e.message})`);
    }
  }
};

const attendanceTable = (name, maxPeriod) => `CREATE TABLE ${name} (
  student_id INTEGER NOT NULL REFERENCES students (id),
  day        TEXT    NOT NULL,
  period     INTEGER NOT NULL CHECK (period BETWEEN 1 AND ${maxPeriod}),
  present    INTEGER NOT NULL CHECK (present IN (0, 1)),
  PRIMARY KEY (student_id, day, period)
);`;

const V1 = { version: 1, name: "create_students", sql: "CREATE TABLE students (id INTEGER PRIMARY KEY, roll_no TEXT NOT NULL UNIQUE, section TEXT NOT NULL);" };
const V2 = { version: 2, name: "create_attendance", sql: attendanceTable("attendance", 8) };
const V3 = { version: 3, name: "index_attendance_day", sql: "CREATE INDEX attendance_day_idx ON attendance (day);" };
const V2edited = { ...V2, sql: attendanceTable("attendance", 9) };
const V4typo = { version: 4, name: "add_sections", sql: `CREATE TABLE sections (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
ALTER TABLE students ADD COLUMN section_id INTEGER REFERENCES sections (id);
CREATE INDEX students_section_id_idx ON students (section_idd);` };
const V4 = { ...V4typo, sql: V4typo.sql.replace("section_idd", "section_id") };
const V5 = { version: 5, name: "allow_period_9", sql: `${attendanceTable("attendance_new", 9)}
INSERT INTO attendance_new SELECT * FROM attendance;
DROP TABLE attendance;
ALTER TABLE attendance_new RENAME TO attendance;
CREATE INDEX attendance_day_idx ON attendance (day);` };

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
const one = (sql, ...args) => Object.values(db.prepare(sql).get(...args))[0];
const history = () => one("SELECT group_concat('V' || version, ' ') FROM schema_migrations");
const mark = (period) => {
  try {
    db.prepare("INSERT INTO attendance VALUES (2, '2026-11-09', ?, 1)").run(period);
    return "saved";
  } catch (e) {
    return `refused (${e.message})`;
  }
};

console.log("Run 1 on an empty database");
migrate(db, [V1, V2, V3]);
db.exec("INSERT INTO students (id, roll_no, section) VALUES (1, 'NLG-6A-01', '6A'), (2, 'NLG-6A-02', '6A'), (3, 'NLG-7B-01', '7B')");
db.exec("INSERT INTO attendance VALUES (1, '2026-11-09', 1, 1), (2, '2026-11-09', 1, 0), (3, '2026-11-09', 1, 1)");
console.log(`  period 9 for roll 2: ${mark(9)}`);

console.log("\nRun 2 with the same files");
migrate(db, [V1, V2, V3]);

console.log("\nRun 3 after someone edits V2 to allow period 9 and adds V4");
migrate(db, [V1, V2edited, V3, V4]);
console.log(`  history still ${history()}`);

console.log("\nRun 4 with V2 restored and a typo in the last line of V4");
migrate(db, [V1, V2, V3, V4typo]);
console.log(`  sections table: ${one("SELECT count(*) FROM sqlite_schema WHERE name = 'sections'") ? "present" : "gone"}`);
console.log(`  students columns: ${one("SELECT group_concat(name, ', ') FROM pragma_table_info('students')")}`);
console.log(`  history still ${history()}`);

console.log("\nRun 5 with V4 fixed and the period change as a new V5");
migrate(db, [V1, V2, V3, V4, V5]);
console.log(`  period 9 for roll 2: ${mark(9)}`);
console.log(`  attendance rows kept by the rebuild: ${one("SELECT count(*) FROM attendance")}`);

console.log("\nFinal history");
for (const r of db.prepare("SELECT version, name, substr(checksum, 1, 8) AS sum FROM schema_migrations ORDER BY version").all()) {
  console.log(`  V${r.version}  ${r.name.padEnd(21)} ${r.sum}`);
}
```

Save the file as migrate.mjs and run `node migrate.mjs` in a terminal.

```plaintext
Run 1 on an empty database
  applied V1 create_students checksum e904a04c
  applied V2 create_attendance checksum 33a3cf63
  applied V3 index_attendance_day checksum 60c7ea44
  period 9 for roll 2: refused (CHECK constraint failed: period BETWEEN 1 AND 8)

Run 2 with the same files
  nothing to apply and 3 applied files skipped

Run 3 after someone edits V2 to allow period 9 and adds V4
  refused: V2 create_attendance changed after it ran (history 33a3cf63 file f0ccb872)
  history still V1 V2 V3

Run 4 with V2 restored and a typo in the last line of V4
  V4 add_sections failed and rolled back (no such column: section_idd)
  sections table: gone
  students columns: id, roll_no, section
  history still V1 V2 V3

Run 5 with V4 fixed and the period change as a new V5
  applied V4 add_sections checksum 90220b7c
  applied V5 allow_period_9 checksum a7ede3ab
  period 9 for roll 2: saved
  attendance rows kept by the rebuild: 4

Final history
  V1  create_students       e904a04c
  V2  create_attendance     33a3cf63
  V3  index_attendance_day  60c7ea44
  V4  add_sections          90220b7c
  V5  allow_period_9        a7ede3ab
```

Here is what each part of the code does.

1. **sum.** Hashes the SQL with sha256 and prints 8 characters.
2. **migrate.** Checks every applied checksum before running anything.
3. **The pending loop.** Runs each file with its history row inside one transaction.
4. **The error branch.** Rolls back and stops so later files never run.
5. **V5.** SQLite cannot alter a CHECK so it rebuilds attendance and copies the rows.

Run 3 refused to start even the brand new V4. Run 4 left no sections table and no `section_id` column. V4 could be fixed in place because no database had recorded it.

Try these changes yourself.

1. Add an applied_by column and fill it with the release job's name.
2. Drop the BEGIN and COMMIT and ROLLBACK calls and rerun the V4 typo to see a half applied file.
3. Refuse a pending file whose version is below the newest applied one.

---

## 14. Common Mistakes

These cause most release incidents.

- Editing a migration after it ran on a shared database.
- Letting every app server migrate at boot.
- Backfilling millions of rows inside an ALTER's transaction.
- Timing migrations only on laptop data.
- Trusting a down script nobody has run.

---

## 15. Interview Questions

These come up in backend and database design rounds.

| Question | Short Answer |
|---|---|
| What is a schema migration? | A versioned script that moves the schema one step and is recorded when it runs. |
| What does a checksum mismatch mean? | A file changed after it ran. Restore it and add a new migration. |
| Why avoid down migrations in production? | Dropped data cannot return and new rows already use the new shape. |
| How do you stop two servers running one migration? | A single release job or an advisory lock. |
| Why keep backfills out of DDL migrations? | The DDL lock lasts until commit so a long UPDATE blocks the table. |
| Versioned or state based? | Versioned replays exact steps. State based diffs a desired schema against the live one. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- A migration moves the schema one version forward and is recorded when it runs.
- The history table stores each version with a checksum.
- A file that ran is frozen and every fix is a new file.
- Many teams roll forward instead of running down scripts.
- Keep one change per file and run backfills as jobs.
- Migrate once per release under a lock and time it on real sized data.
- State based tools diff a target schema while versioned tools replay steps.

The next lesson **Schema Evolution** shows how to change a schema in stages while old and new app versions keep running side by side.
