# DDL

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/ddl

Every table and index and view in a database was made by a statement. SQL splits its statements into five groups by what they touch. Data Definition Language builds and changes and removes the objects that hold data. A DDL statement is short to type yet it can lock a busy table for minutes or erase a year of rows in a second.

![DDL changes the shape with CREATE and ALTER and DROP and TRUNCATE and RENAME. DML changes rows. DQL reads rows. DCL decides who may act. TCL groups work into transactions](../images/ddl/overview.png)

*Five groups of SQL statements with DDL building the shape.*

This lesson opens Module 5 by placing DDL among the five sublanguages and walking through each DDL statement. It covers repeatable scripts and rollback and locks and migration files and the catalog. A food delivery startup in Durg shows one hand typed ALTER freezing checkout on a match night.

---

## 1. Understanding the Words

These terms come up whenever a team talks about changing a schema.

| Term | Meaning |
|---|---|
| DDL | Data Definition Language. Statements that create and change and remove database objects |
| Catalog | System tables where the database stores its own schema |
| Implicit commit | A commit the database runs by itself around a statement |
| Exclusive lock | A table lock that blocks every other read and write |
| Migration | A numbered file of DDL that moves the schema from one version to the next |
| Repeatable script | A script that gives the same result when it runs a second time |

> 💡 **Think of It Like This**
> 
> Think about a stationery shop near a college. A carpenter builds racks and a painter writes labels like Registers and Pens. Stock comes and goes all day. A student asks if A4 sheets are left. Only the owner holds the cash drawer key. A sale counts once the bill is paid and a half written bill is torn up.
> 
> One evening the owner widens a rack during the exam rush. The carpenter blocks the only aisle and every customer waits behind him. The owner notes every rack change in a numbered work book so his second shop matches.
> 
> **Building racks and labels is DDL. Moving stock is DML and the student's question is DQL. The drawer key is DCL and the paid bill is TCL. The carpenter in the aisle is an exclusive lock and the work book holds migration files.**

---

## 2. The Five Sublanguages at a Glance

Each group answers a different question about the database. The next four lessons take one group each.

| Group | Main Statements | What It Touches |
|---|---|---|
| DDL | CREATE and ALTER and DROP and TRUNCATE and RENAME | The shape of tables and other objects |
| DML | INSERT and UPDATE and DELETE and MERGE | Rows inside tables |
| DQL | SELECT | Reads rows and changes nothing |
| DCL | GRANT and REVOKE | Who may run which statement |
| TCL | BEGIN and COMMIT and ROLLBACK and SAVEPOINT | Which changes stand together |

Some books fold SELECT into DML and count four groups. TRUNCATE sits in DDL because it resets storage instead of removing rows one by one.

---

## 3. CREATE and Its Objects

CREATE makes a new object. Earlier lessons covered column types and constraints so here the focus is the statements.

```sql
CREATE SCHEMA IF NOT EXISTS delivery;

CREATE TABLE delivery.restaurants (
  id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name TEXT   NOT NULL UNIQUE
);

CREATE TABLE delivery.orders (
  id            BIGINT      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT      NOT NULL REFERENCES delivery.restaurants (id),
  bill_paise    BIGINT      NOT NULL CHECK (bill_paise > 0),
  status        TEXT        NOT NULL DEFAULT 'placed',
  placed_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX orders_placed_at_idx ON delivery.orders (placed_at);

CREATE VIEW delivery.live_orders AS
SELECT o.id, r.name AS restaurant, o.bill_paise
FROM delivery.orders o
JOIN delivery.restaurants r ON r.id = o.restaurant_id
WHERE o.status <> 'delivered';
```

- **CREATE TABLE** names each column with a type and its rules. Rules that span columns go at the end.
- **CREATE INDEX** builds a sorted copy of some columns so lookups skip a full scan.
- **CREATE VIEW** saves a query under a name and runs it on every read.
- **CREATE SCHEMA** makes a namespace inside one PostgreSQL database. In MySQL it means CREATE DATABASE and SQLite uses ATTACH.

Sequences and functions and triggers also come from CREATE.

---

## 4. ALTER TABLE to Add and Rename and Drop and Change

ALTER changes an object that already holds data. The syntax differs more across databases than any other DDL.

```sql
ALTER TABLE orders ADD COLUMN tip_paise BIGINT NOT NULL DEFAULT 0;
ALTER TABLE orders RENAME COLUMN bill_paise TO amount_paise;
ALTER TABLE orders DROP COLUMN rider_note;
ALTER TABLE orders ALTER COLUMN status SET DEFAULT 'accepted';
ALTER TABLE orders ALTER COLUMN amount_paise TYPE NUMERIC(14,0);
ALTER TABLE orders ADD CONSTRAINT tip_not_negative CHECK (tip_paise >= 0);
```

| Change | PostgreSQL | MySQL 8 | SQLite |
|---|---|---|---|
| Add a column | Instant with a constant default | INSTANT algorithm in most cases | Instant |
| Rename a column | Instant and views follow | RENAME COLUMN and instant | Instant and views are rewritten |
| Drop a column | Instant and refused if a view uses it | INSTANT from 8.0.29 | Refused if an index or view uses it |
| Change a type | Rewrites the table and refused if a view reads the column | MODIFY COLUMN copies the table | Not supported so you rebuild the table |

MySQL hides one trap. `MODIFY COLUMN amount_paise BIGINT` replaces the whole column definition. A NOT NULL or DEFAULT you forgot to repeat is silently removed.

Use the expand and contract steps from Tables and Columns whenever a rename or type change would break running app servers.

---

## 5. DROP and TRUNCATE and RENAME

These statements remove or rename whole objects. They are the fastest way to lose data.

```sql
DROP TABLE IF EXISTS order_imports;
DROP TABLE offers;
```

```plaintext
ERROR:  cannot drop table offers because other objects depend on it
DETAIL:  view active_offers depends on table offers
HINT:  Use DROP ... CASCADE to drop the dependent objects too.
```

PostgreSQL refuses to drop a table that a view or foreign key depends on. CASCADE drops those views and constraints too so read its NOTICE lines first.

```sql
DROP TABLE offers CASCADE;
TRUNCATE TABLE order_imports RESTART IDENTITY;
ALTER TABLE order_imports RENAME TO order_imports_old;
RENAME TABLE orders TO orders_old, orders_new TO orders;
```

The last line is MySQL and swaps two tables in one atomic step.

- **DELETE**: DML that removes rows one at a time with a WHERE clause and row triggers. Rolls back and keeps the identity counter.
- **TRUNCATE**: DDL that empties the whole table by resetting its storage. Rolls back in PostgreSQL but commits at once in MySQL.
- **DROP**: Removes the table with its rows and indexes and rules. Views that read it break or go with CASCADE.
- **RENAME**: Keeps every row and changes only the name. Every query that uses the old name fails at once.

TRUNCATE also refuses a table that other tables point to with a foreign key. PostgreSQL accepts it when you truncate both together or add CASCADE.

---

## 6. Repeatable Scripts With IF NOT EXISTS

A setup script that fails on its second run cannot be retried safely after a half run.

```sql
CREATE TABLE IF NOT EXISTS riders (id BIGINT PRIMARY KEY, name TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS orders_status_idx ON orders (status);
ALTER TABLE orders ADD COLUMN IF NOT EXISTS tip_paise BIGINT NOT NULL DEFAULT 0;
DROP VIEW IF EXISTS old_daily_totals;
```

MySQL has no IF NOT EXISTS for ADD COLUMN or CREATE INDEX. These guards check the name alone. An old riders table with different columns is kept as it is and the script reports success.

---

## 7. Can DDL Be Rolled Back

This one difference decides how you write a migration for each database.

![A migration fails at step 3. PostgreSQL and SQLite undo steps 1 and 2 while MySQL and Oracle keep them so the rerun fails](../images/ddl/transactional.png)

*The same failed migration ends in two very different states.*

```sql
BEGIN;
ALTER TABLE orders ADD COLUMN tip_paise BIGINT NOT NULL DEFAULT 0;
CREATE TABLE rider_payouts (rider_id BIGINT NOT NULL, paid_on DATE NOT NULL);
ALTER TABLE orders ADD CONSTRAINT tip_not_negative CHECK (tip_paise >= 0);
COMMIT;
```

- **PostgreSQL and SQLite** treat DDL like any other statement. If the CHECK fails all three steps vanish. CREATE INDEX CONCURRENTLY and CREATE DATABASE are the PostgreSQL exceptions.
- **MySQL** commits the open transaction before each DDL statement and again after it. From MySQL 8.0 a single DDL statement is atomic but a group of them is not.
- **Oracle** also commits around every DDL statement and silently commits your pending DML with it.

In MySQL keep one DDL statement per migration so a failure leaves a clear version number.

---

## 8. Locks and Why One ALTER Can Freeze Production

DDL changes what every running query relies on. So it waits until nobody else is using the table.

| PostgreSQL Statement | Lock Taken | What It Blocks |
|---|---|---|
| ADD COLUMN or DROP COLUMN or RENAME | ACCESS EXCLUSIVE | Reads and writes for a few milliseconds |
| ALTER COLUMN TYPE | ACCESS EXCLUSIVE with a rewrite | Reads and writes for the whole rewrite |
| CREATE INDEX | SHARE | Writes for the whole build |
| CREATE INDEX CONCURRENTLY | SHARE UPDATE EXCLUSIVE | Neither reads nor writes |
| DROP TABLE or TRUNCATE | ACCESS EXCLUSIVE | Reads and writes |

A fast ALTER still has to wait for its lock. Locks are granted in arrival order. So every query that arrives after the waiting ALTER queues behind it even when that query only reads.

![An export holds a share lock while the ALTER waits. New queries queue behind it until lock_timeout makes the ALTER give up](../images/ddl/lock-queue.png)

*The waiting ALTER blocks traffic more than the ALTER itself.*

```sql
SET lock_timeout = '2s';
ALTER TABLE orders ADD COLUMN tip_paise BIGINT NOT NULL DEFAULT 0;
```

If the lock is not free in two seconds the ALTER fails and the runner retries later. Without it PostgreSQL waits forever. MySQL shows the same queue as Waiting for table metadata lock and its lock_wait_timeout starts at one year. Add `ALGORITHM=INSTANT` or `LOCK=NONE` there so a slow change fails instead of blocking.

> **Golden Rule**
> 
> Never run DDL on a busy table without a lock timeout of a few seconds and a retry. The wait for the lock hurts more than the change.

---

## 9. DDL Belongs in Migration Files

DDL typed into a console changes one database and leaves no record. Every other copy of the schema drifts away.

![Numbered SQL files are reviewed and tested in CI and then applied to staging and production. Hand typed DDL skips every check](../images/ddl/migrations.png)

*Every schema change travels the same path.*

```plaintext
db/migrations/
  0145_create_riders.sql
  0146_add_orders_rider_id.sql
  0147_add_orders_tip_paise.sql

schema_migrations
version
0145_create_riders
0146_add_orders_rider_id
```

- Each file runs once per database and its version goes into a schema_migrations table.
- Laptops and CI and staging and production all run the same files in the same order.
- A file that already ran is never edited. A fix is a new file.
- Only the release pipeline's database role may run DDL in production.

Flyway and Liquibase and Alembic and Prisma Migrate do this bookkeeping. Module 6 covers them.

> **Golden Rule**
> 
> Every schema change is a numbered file in the repo and runs through the release pipeline. Nobody types DDL into production.

---

## 10. Reading the Schema Back From the Catalog

The database describes itself in system tables. Query them to check what really exists.

```sql
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'orders'
ORDER BY ordinal_position;

SELECT type, name, sql FROM sqlite_schema WHERE tbl_name = 'orders';
SELECT name, type, "notnull", dflt_value, pk FROM pragma_table_info('orders');
```

information_schema is the SQL standard in PostgreSQL and MySQL and SQL Server. PostgreSQL keeps more detail in pg_catalog and MySQL prints the full DDL with `SHOW CREATE TABLE orders`. Comparing these results across staging and production catches drift early.

---

## 11. A Real Story: The Tip Button on Match Night

Durg is a district town on the Shivnath river in central Chhattisgarh.

A food delivery startup there serves about 230 restaurants and 9,000 orders a day. Founder Neelesh Tamrakar runs it and developer Yogita Sonwani built its order service on PostgreSQL. The orders table held 41 lakh rows.

One Sunday in October India played at 7:30 PM. Neelesh wanted a tip button for riders before the dinner rush. At 7:42 Yogita opened psql on production and typed an ALTER to add tip_paise.

A finance export had been reading three months of orders since 7:35. The ALTER waited for its exclusive lock and every order query queued behind it. The 60 app connections filled in seconds and checkout failed for six minutes. About 170 orders were lost.

At 7:48 she cancelled the ALTER from a second session and orders flowed again. At midnight she reran it in 4 ms. On Tuesday a teammate's migration 0147 added the same column. It passed on staging and failed on production.

![A hand typed ALTER waits behind an export and checkout queues. A midnight rerun later breaks the Tuesday release](../images/ddl/story.png)

*One hand typed statement caused two separate failures.*

Neelesh asked Yogita to make schema changes boring.

> 💡 **Step by Step**
> 
> - She rewrote 0147 with ADD COLUMN IF NOT EXISTS so production and staging ended in the same shape.
> - Developer logins on production became read only and only the release role could run DDL.
> - Every migration began with a 2 second lock_timeout and the runner retried five times.
> - Index builds moved to their own files with CREATE INDEX CONCURRENTLY.
> - The finance export moved to a read replica.
> - A nightly job compared information_schema across staging and production.

In the next three months 38 migrations shipped and none froze checkout. Two hit the lock timeout and passed on a retry.

---

## 12. Run Every DDL Statement in SQLite

This demo runs a tiny migration runner and one statement from each sublanguage. Then it tries each DDL statement and rolls DDL back. A long read blocks an ALTER and the story's duplicate column breaks a release.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";
import { rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const try_ = (db, sql) => {
  try {
    db.exec(sql);
    return "done";
  } catch (err) {
    return `refused (${err.message})`;
  }
};

const migrations = [
  ["001_create_restaurants", `CREATE TABLE restaurants (
    id   INTEGER PRIMARY KEY,
    name TEXT    NOT NULL UNIQUE,
    area TEXT    NOT NULL
  )`],
  ["002_create_orders", `CREATE TABLE orders (
    id            INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants (id),
    amount_paise  INTEGER NOT NULL CHECK (amount_paise > 0),
    status        TEXT    NOT NULL DEFAULT 'placed',
    placed_on     TEXT    NOT NULL
  );
  CREATE INDEX orders_placed_on_idx ON orders (placed_on)`],
  ["003_create_live_orders_view", `CREATE VIEW live_orders AS
    SELECT o.id, r.name AS restaurant, o.amount_paise
    FROM orders o JOIN restaurants r ON r.id = o.restaurant_id
    WHERE o.status <> 'delivered'`],
  ["004_add_tip_paise", "ALTER TABLE orders ADD COLUMN tip_paise INTEGER NOT NULL DEFAULT 0"],
];

const migrate = (db, upTo) => {
  db.exec("CREATE TABLE IF NOT EXISTS schema_migrations (version TEXT PRIMARY KEY)");
  const done = new Set(db.prepare("SELECT version FROM schema_migrations").all().map((r) => r.version));
  const applied = [];
  for (const [version, sql] of migrations.slice(0, upTo)) {
    if (done.has(version)) continue;
    db.exec("BEGIN");
    try {
      db.exec(sql);
      db.prepare("INSERT INTO schema_migrations (version) VALUES (?)").run(version);
      db.exec("COMMIT");
      applied.push(version);
    } catch (err) {
      db.exec("ROLLBACK");
      return `${applied.length ? applied.join(" and ") + " then " : ""}${version} failed (${err.message})`;
    }
  }
  return applied.length ? applied.join(" and ") : "nothing to apply";
};

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

console.log("Versioned migrations");
console.log(`  first run: ${migrate(db, 3)}`);
console.log(`  second run: ${migrate(db, 3)}`);
console.log("");

const restaurants = ["Bhatt Bhojanalaya", "Indira Market Rolls", "Station Road Dosa"];
restaurants.forEach((name, i) => db.prepare("INSERT INTO restaurants (id, name, area) VALUES (?, ?, ?)").run(i + 1, name, "Durg"));
const addOrder = db.prepare("INSERT INTO orders (restaurant_id, amount_paise, status, placed_on) VALUES (?, ?, ?, ?)");
db.exec("BEGIN");
for (let i = 1; i <= 1200; i++) addOrder.run((i % 3) + 1, 9000 + ((i * 3797) % 40000), i % 25 === 0 ? "placed" : "delivered", `2026-10-${String((i % 28) + 1).padStart(2, "0")}`);
db.exec("COMMIT");
const count = (sql) => db.prepare(sql).get().n;

console.log("Five sublanguages in one session");
console.log(`  DDL  CREATE TABLE riders: ${try_(db, "CREATE TABLE riders (id INTEGER PRIMARY KEY, name TEXT NOT NULL)")}`);
console.log(`  DML  INSERT two riders: ${try_(db, "INSERT INTO riders (name) VALUES ('Tikesh'), ('Khilendra')")}`);
console.log(`  DQL  SELECT orders still open: ${count("SELECT count(*) AS n FROM live_orders")}`);
db.exec("BEGIN; INSERT INTO riders (name) VALUES ('Bhupesh'); ROLLBACK;");
console.log(`  TCL  BEGIN and ROLLBACK of a third rider: riders now ${count("SELECT count(*) AS n FROM riders")}`);
console.log(`  DCL  GRANT SELECT ON orders TO support: ${try_(db, "GRANT SELECT ON orders TO support")}`);
console.log("");

console.log("A setup script run a second time");
console.log(`  CREATE TABLE coupons: ${try_(db, "CREATE TABLE coupons (code TEXT PRIMARY KEY)")}`);
console.log(`  CREATE TABLE coupons again: ${try_(db, "CREATE TABLE coupons (code TEXT PRIMARY KEY)")}`);
console.log(`  CREATE TABLE IF NOT EXISTS coupons: ${try_(db, "CREATE TABLE IF NOT EXISTS coupons (code TEXT PRIMARY KEY)")}`);
console.log(`  CREATE INDEX IF NOT EXISTS on orders status: ${try_(db, "CREATE INDEX IF NOT EXISTS orders_status_idx ON orders (status)")}`);
console.log("");

console.log("ALTER TABLE on 1,200 orders");
console.log(`  add rider_phone NOT NULL with no default: ${try_(db, "ALTER TABLE orders ADD COLUMN rider_phone TEXT NOT NULL")}`);
console.log(`  add rider_phone with NULL allowed: ${try_(db, "ALTER TABLE orders ADD COLUMN rider_phone TEXT")}`);
console.log(`  rename amount_paise to bill_paise: ${try_(db, "ALTER TABLE orders RENAME COLUMN amount_paise TO bill_paise")}`);
console.log(`  live_orders view now reads: ${db.prepare("SELECT sql FROM sqlite_schema WHERE name = 'live_orders'").get().sql.match(/o\.\w+_paise/)[0]}`);
console.log(`  change the type of bill_paise: ${try_(db, "ALTER TABLE orders ALTER COLUMN bill_paise TYPE BIGINT")}`);
console.log(`  drop placed_on while an index uses it: ${try_(db, "ALTER TABLE orders DROP COLUMN placed_on")}`);
console.log(`  drop rider_phone: ${try_(db, "ALTER TABLE orders DROP COLUMN rider_phone")}`);
console.log(`  rename coupons to promo_codes: ${try_(db, "ALTER TABLE coupons RENAME TO promo_codes")}`);
console.log("");

console.log("DDL inside a transaction");
db.exec("BEGIN; CREATE TABLE refunds (order_id INTEGER, paise INTEGER); ALTER TABLE orders ADD COLUMN cancelled_at TEXT; ROLLBACK;");
console.log(`  refunds table after ROLLBACK: ${count("SELECT count(*) AS n FROM sqlite_schema WHERE name = 'refunds'") ? "exists" : "gone"}`);
console.log(`  cancelled_at column after ROLLBACK: ${count("SELECT count(*) AS n FROM pragma_table_info('orders') WHERE name = 'cancelled_at'") ? "exists" : "gone"}`);
console.log("");

console.log("Removing rows or whole tables");
db.exec("BEGIN; DELETE FROM riders; ROLLBACK;");
console.log(`  DELETE every rider then ROLLBACK: riders now ${count("SELECT count(*) AS n FROM riders")}`);
console.log(`  TRUNCATE TABLE riders: ${try_(db, "TRUNCATE TABLE riders")}`);
console.log(`  DROP TABLE promo_codes: ${try_(db, "DROP TABLE promo_codes")}`);
console.log(`  DROP TABLE promo_codes again: ${try_(db, "DROP TABLE promo_codes")}`);
console.log(`  DROP TABLE IF EXISTS promo_codes: ${try_(db, "DROP TABLE IF EXISTS promo_codes")}`);
db.exec("CREATE TABLE offers (id INTEGER PRIMARY KEY, active INTEGER); CREATE VIEW active_offers AS SELECT id FROM offers WHERE active = 1;");
console.log(`  DROP TABLE offers that a view reads: ${try_(db, "DROP TABLE offers")}`);
console.log(`  SELECT from active_offers: ${try_(db, "SELECT * FROM active_offers")}`);
db.exec("DROP VIEW active_offers");
console.log("");

console.log("Reading the schema back from the catalog");
for (const r of db.prepare("SELECT type, name FROM sqlite_schema WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name").all()) console.log(`  ${r.type.padEnd(6)} ${r.name}`);
const cols = db.prepare("SELECT name, type, \"notnull\" AS nn, pk FROM pragma_table_info('orders')").all();
console.log(`  orders columns: ${cols.map((c) => `${c.name} ${c.type}${c.pk ? " key" : c.nn ? " not null" : ""}`).join(" | ")}`);
console.log("");

const file = join(tmpdir(), "ddl-lesson-lock.db");
rmSync(file, { force: true });
const app = new DatabaseSync(file);
app.exec("CREATE TABLE orders (id INTEGER PRIMARY KEY, bill_paise INTEGER NOT NULL); INSERT INTO orders (bill_paise) VALUES (18000), (24500);");
const admin = new DatabaseSync(file);
admin.exec("PRAGMA busy_timeout = 0");
console.log("A long read and an ALTER on a file database");
app.exec("BEGIN");
console.log(`  report opens a transaction and reads ${app.prepare("SELECT count(*) AS n FROM orders").get().n} orders`);
console.log(`  ALTER with busy_timeout 0: ${try_(admin, "ALTER TABLE orders ADD COLUMN tip_paise INTEGER NOT NULL DEFAULT 0")}`);
app.exec("COMMIT");
console.log(`  report ends and the same ALTER runs again: ${try_(admin, "ALTER TABLE orders ADD COLUMN tip_paise INTEGER NOT NULL DEFAULT 0")}`);
app.close();
admin.close();
rmSync(file, { force: true });
console.log("");

console.log("A column added by hand and then the migration");
const prod = new DatabaseSync(":memory:");
migrate(prod, 3);
console.log(`  hand run ALTER on production: ${try_(prod, "ALTER TABLE orders ADD COLUMN tip_paise INTEGER NOT NULL DEFAULT 0")}`);
console.log(`  release runs the migrations: ${migrate(prod, 4)}`);
console.log(`  versions recorded: ${prod.prepare("SELECT count(*) AS n FROM schema_migrations").get().n}`);
const staging = new DatabaseSync(":memory:");
console.log(`  a fresh staging database: ${migrate(staging, 4)}`);
```

Save the file as ddl.mjs and run `node ddl.mjs` in a terminal.

```plaintext
Versioned migrations
  first run: 001_create_restaurants and 002_create_orders and 003_create_live_orders_view
  second run: nothing to apply

Five sublanguages in one session
  DDL  CREATE TABLE riders: done
  DML  INSERT two riders: done
  DQL  SELECT orders still open: 48
  TCL  BEGIN and ROLLBACK of a third rider: riders now 2
  DCL  GRANT SELECT ON orders TO support: refused (near "GRANT": syntax error)

A setup script run a second time
  CREATE TABLE coupons: done
  CREATE TABLE coupons again: refused (table coupons already exists)
  CREATE TABLE IF NOT EXISTS coupons: done
  CREATE INDEX IF NOT EXISTS on orders status: done

ALTER TABLE on 1,200 orders
  add rider_phone NOT NULL with no default: refused (Cannot add a NOT NULL column with default value NULL)
  add rider_phone with NULL allowed: done
  rename amount_paise to bill_paise: done
  live_orders view now reads: o.bill_paise
  change the type of bill_paise: refused (near "TYPE": syntax error)
  drop placed_on while an index uses it: refused (error in index orders_placed_on_idx after drop column: no such column: placed_on)
  drop rider_phone: done
  rename coupons to promo_codes: done

DDL inside a transaction
  refunds table after ROLLBACK: gone
  cancelled_at column after ROLLBACK: gone

Removing rows or whole tables
  DELETE every rider then ROLLBACK: riders now 2
  TRUNCATE TABLE riders: refused (near "TRUNCATE": syntax error)
  DROP TABLE promo_codes: done
  DROP TABLE promo_codes again: refused (no such table: promo_codes)
  DROP TABLE IF EXISTS promo_codes: done
  DROP TABLE offers that a view reads: done
  SELECT from active_offers: refused (no such table: main.offers)

Reading the schema back from the catalog
  index  orders_placed_on_idx
  index  orders_status_idx
  table  orders
  table  restaurants
  table  riders
  table  schema_migrations
  view   live_orders
  orders columns: id INTEGER key | restaurant_id INTEGER not null | bill_paise INTEGER not null | status TEXT not null | placed_on TEXT not null

A long read and an ALTER on a file database
  report opens a transaction and reads 2 orders
  ALTER with busy_timeout 0: refused (database is locked)
  report ends and the same ALTER runs again: done

A column added by hand and then the migration
  hand run ALTER on production: done
  release runs the migrations: 004_add_tip_paise failed (duplicate column name: tip_paise)
  versions recorded: 3
  a fresh staging database: 001_create_restaurants and 002_create_orders and 003_create_live_orders_view and 004_add_tip_paise
```

Here is what each part of the code does.

1. **migrations and migrate.** Four versioned changes. Each runs in its own transaction and is recorded in schema_migrations.
2. **The five sublanguages.** SQLite has no users so GRANT is a syntax error.
3. **The setup script.** A plain CREATE fails on its second run while IF NOT EXISTS passes.
4. **The ALTER block.** Changes columns on 1,200 orders and shows what SQLite refuses.
5. **The rollback block.** A new table and column inside a transaction that is rolled back.
6. **The file database.** Two connections where busy_timeout 0 acts like lock_timeout.
7. **prod and staging.** A column added by hand breaks the next release while a fresh database takes all four files.

The rename rewrote the live_orders view to read bill_paise. Dropping offers broke its view where PostgreSQL would have refused. The failed migration left schema_migrations at 3 with nothing half applied.

Try these changes yourself.

1. Change the type of bill_paise by creating orders_new and copying the rows and renaming it.
2. Run migration 004 with a check against pragma_table_info so a hand added column is skipped.
3. Set busy_timeout to 2000 and commit the report from a timer after one second.

---

## 13. Common Mistakes

These turn up in incident reports often.

- Typing DDL into a production console.
- Running ALTER on a busy table with no lock timeout.
- Expecting ROLLBACK to undo DDL in MySQL or Oracle.
- Using DROP CASCADE without reading what else it drops.
- Trusting IF NOT EXISTS to fix a table whose columns differ.
- Running TRUNCATE in MySQL and hoping to roll it back.
- Editing a migration file that already ran somewhere.

---

## 14. Interview Questions

These come up in DBMS rounds and backend rounds.

| Question | Short Answer |
|---|---|
| Name the five SQL sublanguages. | DDL and DML and DQL and DCL and TCL. |
| Is TRUNCATE DDL or DML? | DDL because it resets storage and fires no row triggers. |
| TRUNCATE or DELETE or DROP? | DELETE removes chosen rows. TRUNCATE empties the table. DROP removes it. |
| Can DDL be rolled back? | Yes in PostgreSQL and SQLite. MySQL and Oracle commit around every DDL statement. |
| Why can a quick ALTER freeze a busy table? | It waits for an exclusive lock and every later query queues behind it. |
| How do you add an index to a busy PostgreSQL table? | CREATE INDEX CONCURRENTLY outside a transaction. |
| How do you list a table's columns? | Query information_schema.columns or pragma_table_info in SQLite. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- DDL builds the shape while DML and DQL and DCL and TCL work inside it.
- CREATE makes tables and indexes and views and schemas. ALTER changes them.
- DROP removes objects and TRUNCATE empties a table. CASCADE reaches further than you expect.
- IF NOT EXISTS makes scripts repeatable but checks only the name.
- PostgreSQL and SQLite roll DDL back while MySQL and Oracle commit it.
- Set lock_timeout and keep every change in a numbered migration file.

The next lesson **DML** moves from the shape of tables to the rows inside them.
