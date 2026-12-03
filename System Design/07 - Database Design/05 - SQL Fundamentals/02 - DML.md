# DML

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/dml

Data Manipulation Language is the part of SQL that writes rows. Every sign up is an INSERT and every plan change is an UPDATE. Every closed account ends in a DELETE. One WHERE clause decides whether a statement touches one row or the whole table and the database never asks if you meant it.

![INSERT adds rows while UPDATE and DELETE change or remove rows that match WHERE. Upsert and MERGE do both. Each reports the rows it touched](../images/dml/overview.png)

*Four kinds of write and one number that tells you what happened.*

This lesson goes deep on INSERT and UPDATE and DELETE and on upserts and MERGE. It covers computed updates and the missing WHERE and row counts in code and batching and parameters. A broadband company in Tinsukia shows one unselected line billing 8,400 homes the wrong price.

---

## 1. Understanding the Words

These terms come up whenever code writes to a database.

| Term | Meaning |
|---|---|
| DML | Data Manipulation Language. INSERT and UPDATE and DELETE and MERGE |
| Affected rows | How many rows a statement inserted or changed or removed |
| RETURNING | A clause that sends back columns of the rows just written |
| Upsert | Insert a row or change the existing one when its key is taken |
| Lost update | A write that silently wipes out another write |
| Bind parameter | A placeholder like $1 whose value is sent apart from the SQL |

> 💡 **Think of It Like This**
> 
> Think about the mess register at a college hostel. The clerk keeps one line per student with the room and the monthly charge. A new student gets a fresh line and a student who leaves is struck out. When one student moves to the veg menu only that line changes. For a name he is unsure about he changes the line or writes a fresh one.
> 
> One day the warden says make the charge ₹3,200 and forgets to say second floor only. The clerk changes all 240 lines. A careful clerk reads back how many lines he changed. Two coupon helpers each read 10 left and each write 9. Old years are cleared a page at a time. Students fill a printed slip and the clerk copies only what sits in its boxes.
> 
> **A fresh line is INSERT and changing one line is UPDATE. Striking out is DELETE and change or write is an upsert. The forgotten floor is a missing WHERE and the read back is the affected row count. The two helpers are a lost update in action. Page by page is batching and the slip is a bind parameter.**

---

## 2. INSERT in All Its Forms

INSERT adds rows. Always name the columns so a column added later can never shift your values.

```sql
INSERT INTO subscribers (name, plan_code, price_paise)
VALUES ('Juthika Neog', 'FIBER200', 99900)
RETURNING id, status;

INSERT INTO subscribers (name, plan_code, price_paise) VALUES
  ('Manab Dowerah',  'FIBER200', 99900),
  ('Tapan Moran',    'FIBER200', 99900),
  ('Pallab Sonowal', 'FIBER200', 99900);

INSERT INTO subscribers (name, plan_code, price_paise, status)
VALUES ('Mridul Konwar', 'FIBER40', 39900, DEFAULT);

INSERT INTO subscribers_archive (id, name, plan_code)
SELECT id, name, plan_code
FROM subscribers
WHERE status = 'disconnected';
```

- **One row.** Columns you leave out get their DEFAULT or NULL. PostgreSQL and MySQL also accept the DEFAULT keyword.
- **Many rows.** One statement means one round trip and one commit. Keep each to a few thousand rows to stay under packet and parameter limits.
- **INSERT from SELECT.** Copies rows inside the server so nothing travels through the app.
- **RETURNING.** Sends back the new id and filled defaults in the same round trip. PostgreSQL and SQLite 3.35 and MariaDB have it. MySQL uses `LAST_INSERT_ID()` which gives the first id of a multi row insert.
- **No values at all.** `INSERT INTO t DEFAULT VALUES` uses every column default and MySQL writes `VALUES ()`.

---

## 3. UPDATE With a WHERE Clause

UPDATE changes columns in rows that already exist. WHERE picks the rows and SET says what changes.

```sql
UPDATE subscribers
SET plan_code = 'FIBER200', price_paise = 99900
WHERE id = 8397
RETURNING id, plan_code, price_paise;
```

Often the new values live in another table such as a price list from finance. PostgreSQL and SQLite 3.33 or newer read it with FROM. MySQL joins it in.

```sql
UPDATE subscribers AS s
SET price_paise = n.price_paise
FROM new_prices AS n
WHERE n.plan_code = s.plan_code
  AND s.price_paise <> n.price_paise;

UPDATE subscribers s
JOIN new_prices n ON n.plan_code = s.plan_code
SET s.price_paise = n.price_paise;
```

- **One match per target row.** If a row joins two price rows PostgreSQL uses one of them and you cannot predict which.
- **Skip rows that already match.** The last line of the first WHERE skips rows whose price would not change. That means less log and a row count you can trust.
- **See the old value.** PostgreSQL 18 accepts `RETURNING old.price_paise, new.price_paise` for audit lines.

---

## 4. Computed Updates That Stop Lost Writes

Many changes depend on the current value. This common code reads stock in the app and writes back the result.

```js
const { rows } = await db.query("SELECT stock FROM routers WHERE model = $1", [model]);
await db.query("UPDATE routers SET stock = $1 WHERE model = $2", [rows[0].stock - 1, model]);
```

![Both installers read 1 and write 0 so one router is booked twice. With the math inside the UPDATE the second call changes 0 rows](../images/dml/lost-update.png)

*Reading in the app loses a write. Math inside the statement does not.*

Both installers read 1 and both write 0. The CHECK on stock passes because 0 is valid. Move the math into the statement.

```sql
UPDATE routers
SET stock = stock - 1
WHERE model = 'AX3000' AND stock >= 1;
```

The row is read and written in one step under a row lock. The second request waits and then checks its WHERE again against the new value. So it changes zero rows and zero is your out of stock signal. Wallet balances work the same way.

> **Golden Rule**
> 
> Let the database do the math. Write `stock = stock - 1` with a guard in the WHERE and read how many rows changed. Never read a value into the app and write back the result.

When the new value needs logic SQL cannot express use a version column or lock the row. Module 9 covers both.

---

## 5. DELETE and the Missing WHERE

DELETE removes every row that matches its WHERE. Without a WHERE it empties the table and reports success.

```sql
DELETE FROM daily_usage WHERE day < '2026-08-01';

DELETE FROM daily_usage
WHERE subscriber_id IN (
  SELECT id FROM subscribers WHERE status = 'disconnected'
);

DELETE FROM daily_usage AS u
USING subscribers AS s
WHERE s.id = u.subscriber_id AND s.status = 'disconnected';

DELETE u FROM daily_usage AS u
JOIN subscribers AS s ON s.id = u.subscriber_id
WHERE s.status = 'disconnected';
```

The subquery form works everywhere. USING is PostgreSQL and the last form is MySQL.

UPDATE has the same trap. These habits catch the mistake before it is saved.

![Run a SELECT count with the WHERE. Then BEGIN and run the change with the same WHERE. COMMIT if the affected rows equal the count and ROLLBACK if not](../images/dml/safe-habit.png)

*Preview first and commit only when the numbers agree.*

1. **SELECT first.** Run `SELECT count(*)` with the exact WHERE and swap the first line only when the number looks right.
2. **Use a transaction.** COMMIT only when the affected rows match the preview.
3. **Turn off autocommit.** In psql run `\set AUTOCOMMIT off`. GUI clients have a manual commit mode.
4. **Safe updates in MySQL.** `SET sql_safe_updates = 1` refuses an UPDATE or DELETE with no key column in its WHERE and no LIMIT.
5. **Script it.** Production changes go in a reviewed script with parameters.

> **Golden Rule**
> 
> Every UPDATE or DELETE on production runs inside BEGIN and commits only after its row count matches a SELECT you ran first.

---

## 6. Upserts and MERGE

The Unique Constraints lesson used ON CONFLICT to skip duplicates. Here the existing row changes. Each usage reading adds to the total for that home and day.

```sql
INSERT INTO daily_usage (subscriber_id, day, mb_used)
VALUES ($1, $2, $3)
ON CONFLICT (subscriber_id, day)
DO UPDATE SET mb_used = daily_usage.mb_used + EXCLUDED.mb_used
RETURNING mb_used;

INSERT INTO daily_usage (subscriber_id, day, mb_used)
VALUES (?, ?, ?) AS incoming
ON DUPLICATE KEY UPDATE mb_used = daily_usage.mb_used + incoming.mb_used;
```

- **EXCLUDED** is the row you tried to insert. A WHERE after `DO UPDATE SET` can skip stale readings.
- **One key once.** A PostgreSQL upsert that names the same key twice fails with `ON CONFLICT DO UPDATE command cannot affect row a second time`. Add up rows before sending.
- **MySQL.** The `AS incoming` alias came in 8.0.19 and replaces `VALUES(mb_used)`. Any unique key fires it so a clash on a second key can change the wrong row.

MERGE is the SQL standard way to sync a table from a source in one pass. PostgreSQL 15 and Oracle and SQL Server have it while MySQL and SQLite do not.

```sql
MERGE INTO offers AS o
USING offer_feed AS f ON f.code = o.code
WHEN MATCHED AND f.expired THEN DELETE
WHEN MATCHED THEN UPDATE SET discount_paise = f.discount_paise
WHEN NOT MATCHED THEN
  INSERT (code, discount_paise) VALUES (f.code, f.discount_paise);
```

Two concurrent MERGE statements can both decide a row is missing and one then fails on the unique key. Use ON CONFLICT for live traffic and MERGE for batch syncs.

- **ON CONFLICT**: PostgreSQL and SQLite. One named target and safe under many concurrent inserts.
- **ON DUPLICATE KEY**: MySQL. Fires on any unique key and reports 1 affected row for an insert and 2 for a change.
- **MERGE**: Inserts and changes and deletes from a source table in one pass.
- **SELECT then INSERT**: Two round trips with a gap. Two requests both see nothing and the slower one fails.

---

## 7. Checking Affected Rows in Code

Every DML statement reports how many rows it touched. Code that ignores the number treats zero rows and 8,400 rows as the same success.

```js
const result = await db.query(
  "UPDATE subscribers SET plan_code = $1, price_paise = $2 WHERE id = $3 AND status = 'active'",
  [plan.code, plan.pricePaise, subscriberId],
);
if (result.rowCount === 0) {
  return res.status(404).json({ error: "No active subscriber with that id" });
}
```

| Driver | Where the Count Lives | Watch Out For |
|---|---|---|
| pg for Node | result.rowCount | Counts matched rows even when nothing changed |
| mysql2 for Node | affectedRows and changedRows | affectedRows depends on the FOUND_ROWS flag |
| node:sqlite | changes from run() | Also gives lastInsertRowid |
| JDBC | executeUpdate() returns an int | executeBatch() gives one count per statement |

Zero on a change by id means a 404 or 409. More rows than expected on a bulk change means roll back.

---

## 8. Batching Large Updates and Deletes

One statement over millions of rows is one huge transaction. That hurts in three ways.

- Its row locks last until commit so other writers queue.
- The WAL or binlog grows by gigabytes and replicas fall behind.
- A failure near the end rolls back for about as long as the work took.

```sql
DELETE FROM session_log
WHERE id IN (
  SELECT id FROM session_log
  WHERE day < '2026-08-01'
  ORDER BY id
  LIMIT 10000
);

DELETE FROM session_log
WHERE day < '2026-08-01'
ORDER BY id
LIMIT 10000;
```

The first form runs in PostgreSQL and SQLite and MySQL takes the second. Loop and commit each chunk until zero rows change.

![One delete of 36 lakh rows holds locks for minutes while replicas lag. Chunks of 10,000 commit quickly and repeat until a chunk changes no rows](../images/dml/batching.png)

*Many small commits keep the table usable.*

- Index the column in the inner WHERE or every chunk scans the table.
- Sleep briefly between chunks so replicas catch up.
- Dropping a partition removes a month in milliseconds. Module 10 covers partitioning.

---

## 9. Parameters Instead of String Building

DML often carries values typed by users. Gluing them into the SQL text lets a user rewrite the statement.

```js
await db.query(`UPDATE subscribers SET status = 'suspended' WHERE id = ${req.body.id}`);

await db.query("UPDATE subscribers SET status = 'suspended' WHERE id = $1", [req.body.id]);
```

If the id arrives as `8397 OR 1 = 1` the first line suspends every home. The second sends the SQL and the value apart. The value is never parsed as SQL so it matches no row.

- Placeholders are $1 in PostgreSQL and a question mark in MySQL and SQLite.
- Table and column names cannot be parameters. Pick them from a fixed list in code.

---

## 10. A Real Story: The Line That Was Not Selected

Tinsukia is a tea and oil town in upper Assam. A local fibre company there serves 8,400 homes. Owner Debajit Phukan charges ₹399 for 40 Mbps and ₹599 for 100 Mbps and ₹999 for 200 Mbps. Its renewal job bills the price stored on each subscriber row.

On 31 October Debajit raised the 100 Mbps plan to ₹649. At 11:40 PM developer Barnali Chetia typed the change on two lines in her SQL client on production.

```sql
UPDATE subscribers SET price_paise = 64900
WHERE plan_code = 'FIBER100';
```

Her mouse selection stopped at the end of the first line and the client ran only the selected text. Autocommit saved it at once. The status bar said 8400 rows and nobody read it.

At 6 AM the renewal job billed all 8,400 homes ₹649 and sent payment links by SMS. By 9 AM about 1,300 homes on the 40 Mbps plan had paid ₹250 extra.

![An UPDATE typed on two lines runs with only its first line selected. Autocommit saves 8,400 rows and at 6 AM every home is billed ₹649](../images/dml/story.png)

*One unselected line reached every row.*

Debajit asked Barnali to make this mistake impossible.

> 💡 **Step by Step**
> 
> - She loaded the 10 PM backup into a side table. One UPDATE with FROM put back 4,000 old prices.
> - The 4,000 wrong bills were cancelled and sent again with the right amount. The 1,300 homes that overpaid got ₹250 off the next bill.
> - Price changes moved into a script that takes the plan code and price as parameters.
> - The script prints a SELECT count with the same WHERE and asks for it to be typed back.
> - It runs the UPDATE in a transaction and commits only when the affected rows match.
> - Her client connection to production became read only.

In March the 40 Mbps plan went to ₹429 and the script committed 3,100 rows. Once it rolled itself back because 14 homes joined between preview and run.

---

## 11. Run Every DML Statement in SQLite

This demo builds the broadband tables with 8,400 homes. It replays the story and then tries each idea from this lesson.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
db.exec(`
CREATE TABLE plans (
  code        TEXT    PRIMARY KEY,
  speed_mbps  INTEGER NOT NULL,
  price_paise INTEGER NOT NULL
);
CREATE TABLE subscribers (
  id          INTEGER PRIMARY KEY,
  name        TEXT    NOT NULL,
  plan_code   TEXT    NOT NULL REFERENCES plans (code),
  price_paise INTEGER NOT NULL,
  status      TEXT    NOT NULL DEFAULT 'active',
  area        TEXT    NOT NULL DEFAULT 'Tinsukia town'
);
CREATE TABLE subscribers_archive (
  id        INTEGER PRIMARY KEY,
  name      TEXT    NOT NULL,
  plan_code TEXT    NOT NULL
);
CREATE TABLE routers (
  model TEXT    PRIMARY KEY,
  stock INTEGER NOT NULL CHECK (stock >= 0)
);
CREATE TABLE daily_usage (
  subscriber_id INTEGER NOT NULL REFERENCES subscribers (id),
  day           TEXT    NOT NULL,
  mb_used       INTEGER NOT NULL,
  PRIMARY KEY (subscriber_id, day)
);
CREATE TABLE session_log (
  id            INTEGER PRIMARY KEY,
  subscriber_id INTEGER NOT NULL,
  day           TEXT    NOT NULL,
  mb            INTEGER NOT NULL
);
CREATE INDEX session_log_day_idx ON session_log (day);
`);

db.exec("INSERT INTO plans VALUES ('FIBER40', 40, 39900), ('FIBER100', 100, 59900), ('FIBER200', 200, 99900)");
const price = { FIBER40: 39900, FIBER100: 59900, FIBER200: 99900 };
const seed = db.prepare("INSERT INTO subscribers (id, name, plan_code, price_paise, status) VALUES (?, ?, ?, ?, ?)");
db.exec("BEGIN");
for (let i = 1; i <= 8396; i++) {
  const plan = i <= 3100 ? "FIBER40" : i <= 7500 ? "FIBER100" : "FIBER200";
  seed.run(i, `Home ${i}`, plan, price[plan], i % 70 === 0 ? "disconnected" : "active");
}
db.exec("COMMIT");

const n = (sql, ...args) => db.prepare(sql).get(...args).n;
const prices = () => db.prepare(`
  SELECT s.plan_code, s.price_paise, count(*) AS n
  FROM subscribers s JOIN plans p ON p.code = s.plan_code
  GROUP BY s.plan_code, s.price_paise
  ORDER BY p.speed_mbps`).all().map((r) => `${r.plan_code} ₹${r.price_paise / 100} x ${r.n}`).join("   ");

console.log("INSERT");
const one = db.prepare("INSERT INTO subscribers (name, plan_code, price_paise) VALUES (?, ?, ?) RETURNING id, status, area").get("Juthika Neog", "FIBER200", 99900);
console.log(`  one row with RETURNING: id ${one.id} with status ${one.status} and area ${one.area} from the defaults`);
const many = db.prepare("INSERT INTO subscribers (name, plan_code, price_paise) VALUES (?, ?, ?), (?, ?, ?), (?, ?, ?)")
  .run("Manab Dowerah", "FIBER200", 99900, "Tapan Moran", "FIBER200", 99900, "Pallab Sonowal", "FIBER200", 99900);
console.log(`  three rows in one statement: ${many.changes} rows and the last id is ${many.lastInsertRowid}`);
const archived = db.prepare("INSERT INTO subscribers_archive (id, name, plan_code) SELECT id, name, plan_code FROM subscribers WHERE status = 'disconnected'").run();
console.log(`  INSERT from SELECT into the archive: ${archived.changes} rows`);
console.log(`  subscribers now: ${n("SELECT count(*) AS n FROM subscribers")}`);
console.log("");

console.log("The price change from the story");
db.exec("CREATE TABLE nightly_copy AS SELECT id, price_paise FROM subscribers");
const firstLine = db.prepare("UPDATE subscribers SET price_paise = ?").run(64900);
console.log(`  only the first line ran: ${firstLine.changes} rows changed`);
console.log(`  ${prices()}`);
const repaired = db.prepare(`UPDATE subscribers SET price_paise = c.price_paise
  FROM nightly_copy AS c
  WHERE c.id = subscribers.id AND subscribers.plan_code <> ?`).run("FIBER100");
console.log(`  UPDATE from the nightly copy: ${repaired.changes} rows changed`);
console.log(`  ${prices()}`);
console.log("");

console.log("Guarded price script for FIBER40 at ₹429");
const guarded = (sql, params, typed) => {
  db.exec("BEGIN");
  const { changes } = db.prepare(sql).run(...params);
  if (changes !== typed) {
    db.exec("ROLLBACK");
    return `${changes} rows changed but ${typed} typed so ROLLBACK`;
  }
  db.exec("COMMIT");
  return `${changes} rows changed and ${typed} typed so COMMIT`;
};
const preview = n("SELECT count(*) AS n FROM subscribers WHERE plan_code = ?", "FIBER40");
console.log(`  SELECT preview with the WHERE: ${preview} rows`);
console.log(`  run without the WHERE: ${guarded("UPDATE subscribers SET price_paise = ?", [42900], preview)}`);
console.log(`  run with the WHERE: ${guarded("UPDATE subscribers SET price_paise = ? WHERE plan_code = ?", [42900, "FIBER40"], preview)}`);
console.log(`  ${prices()}`);
console.log("");

console.log("One AX3000 router left and two installers");
db.prepare("INSERT INTO routers (model, stock) VALUES (?, ?)").run("AX3000", 1);
const readStock = db.prepare("SELECT stock FROM routers WHERE model = ?");
const writeStock = db.prepare("UPDATE routers SET stock = ? WHERE model = ?");
const seenByA = readStock.get("AX3000").stock;
const seenByB = readStock.get("AX3000").stock;
writeStock.run(seenByA - 1, "AX3000");
writeStock.run(seenByB - 1, "AX3000");
console.log(`  read then write: A saw ${seenByA} and B saw ${seenByB} so both booked and stock is ${readStock.get("AX3000").stock}`);
writeStock.run(1, "AX3000");
const take = db.prepare("UPDATE routers SET stock = stock - 1 WHERE model = ? AND stock >= 1");
for (const who of ["A", "B"]) {
  const { changes } = take.run("AX3000");
  console.log(`  stock = stock - 1 for ${who}: ${changes} ${changes === 1 ? "row" : "rows"} changed so ${changes === 1 ? "booked" : "out of stock"}`);
}
console.log("");

console.log("DELETE");
const addUsage = db.prepare("INSERT INTO daily_usage (subscriber_id, day, mb_used) VALUES (?, ?, ?)");
db.exec("BEGIN");
for (let id = 10; id <= 8400; id += 10) addUsage.run(id, "2026-10-31", 1500 + (id % 7) * 100);
db.exec("COMMIT");
console.log(`  usage rows: ${n("SELECT count(*) AS n FROM daily_usage")}`);
const usageGone = db.prepare("DELETE FROM daily_usage WHERE subscriber_id IN (SELECT id FROM subscribers WHERE status = 'disconnected')").run();
console.log(`  usage of disconnected homes through a subquery: ${usageGone.changes} rows`);
const homesGone = db.prepare("DELETE FROM subscribers WHERE status = 'disconnected'").run();
console.log(`  disconnected homes after the archive copy: ${homesGone.changes} rows`);
console.log("");

console.log("Upsert of usage for home 8397");
const record = db.prepare(`INSERT INTO daily_usage (subscriber_id, day, mb_used) VALUES (?, ?, ?)
  ON CONFLICT (subscriber_id, day) DO UPDATE SET mb_used = daily_usage.mb_used + excluded.mb_used
  RETURNING mb_used`);
for (const mb of [1200, 800, 450]) console.log(`  reading of ${mb} MB: total ${record.get(8397, "2026-11-01", mb).mb_used} MB`);
console.log("");

console.log("Old session logs removed in chunks of 10000");
const addLog = db.prepare("INSERT INTO session_log (subscriber_id, day, mb) VALUES (?, ?, ?)");
db.exec("BEGIN");
for (let i = 1; i <= 40000; i++) addLog.run((i % 8390) + 1, i <= 36000 ? "2026-07-15" : "2026-10-15", 50 + (i % 40));
db.exec("COMMIT");
const chunk = db.prepare("DELETE FROM session_log WHERE id IN (SELECT id FROM session_log WHERE day < ? ORDER BY id LIMIT ?)");
let round = 0;
let removed = -1;
while (removed !== 0) {
  db.exec("BEGIN");
  removed = chunk.run("2026-08-01", 10000).changes;
  db.exec("COMMIT");
  round += 1;
  console.log(`  chunk ${round}: ${removed} rows`);
}
console.log(`  rows left: ${n("SELECT count(*) AS n FROM session_log")}`);
console.log("");

console.log("Suspend one home by id with the input 8397 OR 1 = 1");
const input = "8397 OR 1 = 1";
db.exec("BEGIN");
const glued = db.prepare(`UPDATE subscribers SET status = 'suspended' WHERE id = ${input}`).run();
db.exec("ROLLBACK");
console.log(`  glued into the SQL text: ${glued.changes} rows changed before ROLLBACK`);
const bound = db.prepare("UPDATE subscribers SET status = 'suspended' WHERE id = ?").run(input);
console.log(`  sent as a parameter: ${bound.changes} rows changed`);
```

Save the file as dml.mjs and run `node dml.mjs` in a terminal.

```plaintext
INSERT
  one row with RETURNING: id 8397 with status active and area Tinsukia town from the defaults
  three rows in one statement: 3 rows and the last id is 8400
  INSERT from SELECT into the archive: 119 rows
  subscribers now: 8400

The price change from the story
  only the first line ran: 8400 rows changed
  FIBER40 ₹649 x 3100   FIBER100 ₹649 x 4400   FIBER200 ₹649 x 900
  UPDATE from the nightly copy: 4000 rows changed
  FIBER40 ₹399 x 3100   FIBER100 ₹649 x 4400   FIBER200 ₹999 x 900

Guarded price script for FIBER40 at ₹429
  SELECT preview with the WHERE: 3100 rows
  run without the WHERE: 8400 rows changed but 3100 typed so ROLLBACK
  run with the WHERE: 3100 rows changed and 3100 typed so COMMIT
  FIBER40 ₹429 x 3100   FIBER100 ₹649 x 4400   FIBER200 ₹999 x 900

One AX3000 router left and two installers
  read then write: A saw 1 and B saw 1 so both booked and stock is 0
  stock = stock - 1 for A: 1 row changed so booked
  stock = stock - 1 for B: 0 rows changed so out of stock

DELETE
  usage rows: 840
  usage of disconnected homes through a subquery: 119 rows
  disconnected homes after the archive copy: 119 rows

Upsert of usage for home 8397
  reading of 1200 MB: total 1200 MB
  reading of 800 MB: total 2000 MB
  reading of 450 MB: total 2450 MB

Old session logs removed in chunks of 10000
  chunk 1: 10000 rows
  chunk 2: 10000 rows
  chunk 3: 10000 rows
  chunk 4: 6000 rows
  chunk 5: 0 rows
  rows left: 4000

Suspend one home by id with the input 8397 OR 1 = 1
  glued into the SQL text: 8281 rows changed before ROLLBACK
  sent as a parameter: 0 rows changed
```

Here is what each part of the code does.

1. **INSERT.** RETURNING and three rows at once and a copy into the archive.
2. **The story.** No WHERE changes 8,400 rows and an UPDATE with FROM repairs 4,000.
3. **guarded.** Commits only when changed rows equal the typed preview.
4. **Routers.** Read then write books one router twice. The computed UPDATE does not.
5. **DELETE.** Usage rows go through a subquery and then the archived homes.
6. **record.** An upsert that adds each reading and returns the total.
7. **chunk.** Deletes 10,000 log rows per commit until nothing is left.
8. **The last block.** One input changes 8,281 rows when glued and zero when bound.

The guard caught the missing WHERE from the story. The stock CHECK passed both racing writes because 0 was valid.

Try these changes yourself.

1. Delete the disconnected homes before their usage rows and read the foreign key error.
2. Add `RETURNING id, price_paise` to the guarded UPDATE and print three rows.
3. Change the chunk size to 7,000 and count the rounds.

---

## 12. Common Mistakes

These show up in incident reports often.

- Running an UPDATE or DELETE without counting the rows it will touch.
- Running selected text in a SQL client with autocommit on.
- Ignoring how many rows a write changed.
- Changing millions of rows in one statement.
- Gluing user input into SQL text.
- Using MySQL upserts on a table with several unique keys.

---

## 13. Interview Questions

These come up in DBMS rounds and backend rounds.

| Question | Short Answer |
|---|---|
| How do you get the id of a new row? | RETURNING in PostgreSQL and SQLite. LAST_INSERT_ID() in MySQL. |
| What is a lost update? | Two writers read one value and the second write erases the first. |
| Why is a computed UPDATE safe? | The row is read and written under one row lock. |
| How do you upsert? | ON CONFLICT in PostgreSQL and SQLite. ON DUPLICATE KEY UPDATE in MySQL. |
| How do you delete 50 million old rows? | In chunks by key with a commit per chunk. Or drop a partition. |
| How do you guard against a missing WHERE? | Preview with SELECT and run in a transaction and compare counts. |
| Why use bind parameters? | They stop SQL injection and let the server reuse the plan. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Name the columns in every INSERT and use RETURNING for new ids.
- UPDATE and DELETE touch every matching row and every row when WHERE is missing.
- Compute inside the statement with a guard to stop lost writes.
- Upsert with ON CONFLICT or ON DUPLICATE KEY and sync with MERGE.
- Check row counts in code and batch big changes and bind every value.

The next lesson **DQL** turns to SELECT and reads those rows back in every shape you need.
