# Unique Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/unique-index

A unique index is a B tree that refuses a second live entry with the same key. Every primary key and UNIQUE constraint sits on one. The Unique Constraints lesson in Module 3 covered the rule itself. This lesson looks at the index under it and what it changes for writes and plans.

![A leaf check and one row for the planner and ON CONFLICT and hashed long keys with shifts and failed builds as traps](../images/unique-index/overview.png)

*Four jobs of one index and two traps.*

It covers the leaf check and plans and upserts and shifting numbers. Live builds and oversized keys follow before a story from Ambikapur and a SQLite demo.

---

## 1. Understanding the Words

These words come up around the index behind a UNIQUE rule.

| Term | Meaning |
|---|---|
| Unique index | A B tree that refuses two live entries with the same key |
| Leaf page | The bottom level of the tree where each key and its row pointer sit |
| Conflict target | The columns after ON CONFLICT that pick a unique index |
| Deferrable constraint | A UNIQUE constraint whose test can wait for the end of the statement or transaction |
| INVALID index | A half built index left by a failed concurrent build |

> 💡 **Think of It Like This**
> 
> Think about a paid reading room where exam aspirants rent desks by the month. The attendant keeps a register with one line per desk in desk order.
> 
> To give out desk 42 she opens at that line and looks. If a colleague has pencilled in a student yet to pay she waits until the name is inked or rubbed out.
> 
> A returning student gets his old line changed. When new desks push every number from 20 up by one a strict attendant checks after each line and stops when desk 21 shows two names. A relaxed one checks once at the end.
> 
> **The register is the unique index and the desk number is its key. Opening at one line is the check at the leaf. Waiting on a pencilled name is waiting for an open transaction. Changing the old line is an upsert. The strict attendant is a non deferrable constraint and the relaxed one is DEFERRABLE.**

---

## 2. How the B Tree Checks a New Key

A unique index runs no separate search before an insert. It checks on the leaf the insert must reach anyway.

![The insert walks to one leaf where a dead AMB4212 version sits beside the slot for the new AMB4212](../images/unique-index/leaf-check.png)

*The check reads only the leaf the insert reached.*

1. **Walk down.** From the root to the leaf where the new key belongs. A plain index makes the same walk.
2. **Look beside the slot.** Equal entries sort right next to it. Usually there are none.
3. **Test each one.** PostgreSQL keeps old row versions until vacuum. A dead one is skipped and a live one raises 23505.
4. **Insert.** With nothing live in the way the entry goes into that slot.

So a unique index costs about the same to write as a plain one.

An equal entry can also belong to a transaction still running. PostgreSQL cannot know yet if that row will survive so the second insert waits. Two psql windows on PostgreSQL 17 showed it.

| Step | Window A | Window B |
|---|---|---|
| 1 | `BEGIN` and insert mobile +919425011111 | Idle |
| 2 | Still open | Inserts the same mobile and hangs |
| 3 | Still open | pg_stat_activity shows wait event transactionid |
| 4 | `COMMIT` | Fails at once with 23505 |
| 4 instead | `ROLLBACK` | Its own insert succeeds |

> **Golden Rule**
> 
> Keep transactions that write unique keys short. Every other insert of the same key waits for them to end.

---

## 3. What the Planner Learns

Equality on all columns of a unique index finds one row or none. Each planner uses that promise differently.

![A plain index keeps a sort and a DISTINCT step and a join that a unique index removes](../images/unique-index/planner.png)

*Part 1 of the demo.*

SQLite prints the same SEARCH line for both kinds. The gain is in the steps that vanish.

- **No sort.** `WHERE code = ? ORDER BY name` lost its temp B tree because a single row is already in order.
- **No DISTINCT step.** With code UNIQUE and NOT NULL every row is already distinct. A nullable code brought the temp B tree back.
- **No unused LEFT JOIN.** A join that matches one customer at most and reads none of its columns cannot change the result.

MySQL docs list `const` for a whole primary or unique key compared with constants and `eq_ref` for a join on all of a unique NOT NULL index. Both read a single row while a plain index shows `ref`.

PostgreSQL 17 removed the same LEFT JOIN and marked the inner join as unique.

```sql
EXPLAIN (COSTS OFF)
SELECT d.id, d.jars FROM deliveries d
LEFT JOIN customers c ON c.code = d.customer_code;

 Seq Scan on deliveries d

EXPLAIN (COSTS OFF, VERBOSE)
SELECT d.id, c.name FROM deliveries d
JOIN customers c ON c.code = d.customer_code;

 Hash Join
   Output: d.id, c.name
   Inner Unique: true
   Hash Cond: (d.customer_code = c.code)
```

Inner Unique lets the join stop after the first match per delivery. A plain index gave neither shortcut. Columns added with INCLUDE are stored but never checked and the Covering Index lesson shows when that pays.

---

## 4. Upserts Need a Matching Unique Index

An upsert inserts a row or changes the existing one. It finds that row through a unique index so the index must match.

```sql
INSERT INTO route_stops (route_id, stop_no, customer, jars)
VALUES (12, 38, 'AMB4901', 2)
ON CONFLICT (route_id, stop_no) DO UPDATE SET jars = EXCLUDED.jars;
```

| Conflict Target | Result in PostgreSQL 17 and SQLite |
|---|---|
| No unique index on those columns | Error |
| The same columns in another order | Works |
| route_id alone with a two column index | Error |
| A hash expression such as `(digest(url, 'sha256'))` or `(sha256(url))` | Works |
| A deferrable constraint | Error in PostgreSQL. SQLite cannot defer UNIQUE |

```plaintext
PostgreSQL: there is no unique or exclusion constraint matching the ON CONFLICT specification
PostgreSQL: ON CONFLICT does not support deferrable unique constraints/exclusion constraints as arbiters
SQLite:     ON CONFLICT clause does not match any PRIMARY KEY or UNIQUE constraint
```

A partial unique index can be a target only when the upsert repeats its WHERE and the next lesson covers that.

MySQL has no target. `ON DUPLICATE KEY UPDATE` fires on a clash with any unique key including the primary key.

```sql
CREATE TABLE customers (
  id     BIGINT AUTO_INCREMENT PRIMARY KEY,
  code   VARCHAR(12) NOT NULL UNIQUE,
  mobile VARCHAR(13) NOT NULL UNIQUE,
  name   VARCHAR(80) NOT NULL
);

INSERT INTO customers (code, mobile, name)
VALUES ('AMB4902', '+919425033333', 'Hostel block B') AS new
ON DUPLICATE KEY UPDATE name = new.name;
```

If AMB4901 already holds that mobile the MySQL docs say the statement acts like `UPDATE ... WHERE code = 'AMB4902' OR mobile = '+919425033333' LIMIT 1`. AMB4901 is renamed and no AMB4902 row appears. The docs advise against this clause on tables with several unique indexes.

- **PostgreSQL and SQLite**: You name the target. A clash on another unique index still raises an error.
- **MySQL**: Any unique key triggers it. An affected rows count of 2 means an existing row changed.

---

## 5. Shifting Numbers Inside One UPDATE

Ordered lists keep a position column under a unique index. A new stop at 38 means every stop from 38 up moves by one.

```sql
UPDATE route_stops SET stop_no = stop_no + 1
WHERE route_id = 12 AND stop_no >= 38;
```

PostgreSQL tests a non deferrable unique index as each row is written. The SQL standard asks for the end of the statement instead.

![An immediate check fails if stop 38 moves first and passes by luck if stop 150 does. A deferrable check runs once at the end](../images/unique-index/shift.png)

*The visit order decides the result unless the check waits.*

On PostgreSQL 17 a Bitmap Heap Scan visited rows in disk order. Route 12 typed from stop 1 up failed with `Key (route_id, stop_no)=(12, 39) already exists`. Route 4 typed from stop 150 down passed.

```sql
ALTER TABLE route_stops DROP CONSTRAINT route_stops_route_stop_key;
ALTER TABLE route_stops ADD CONSTRAINT route_stops_route_stop_key
  UNIQUE (route_id, stop_no) DEFERRABLE INITIALLY IMMEDIATE;
```

- **INITIALLY IMMEDIATE.** Tests once at the end of each statement so the shift works.
- **Deferred.** `SET CONSTRAINTS ... DEFERRED` waits for COMMIT so a swap can take two statements.
- **Constraints only.** `CREATE UNIQUE INDEX ... DEFERRABLE` is a syntax error and ALTER CONSTRAINT accepts only foreign keys. Drop and add the constraint or attach a concurrent build with `UNIQUE USING INDEX ... DEFERRABLE`.

MySQL and SQLite test each row as well. MySQL documents `ORDER BY stop_no DESC` on the UPDATE as the fix. SQLite in Node has no ORDER BY on UPDATE so the demo parks rows on negatives first.

```sql
BEGIN;
UPDATE route_stops SET stop_no = -(stop_no + 1) WHERE route_id = 12 AND stop_no >= 38;
UPDATE route_stops SET stop_no = -stop_no WHERE route_id = 12 AND stop_no < 0;
INSERT INTO route_stops (route_id, stop_no, customer, jars) VALUES (12, 38, 'AMB4901', 2);
COMMIT;
```

- **Deferrable Constraint**: One plain UPDATE works in any order. PostgreSQL 17 then refused the key as an ON CONFLICT arbiter or foreign key target and dropped its join shortcuts.
- **Two Step Shift**: Works on every engine and keeps the check immediate. A CHECK for positive numbers needs a large offset instead.

> **Golden Rule**
> 
> Never let a key change across many rows depend on the order rows are visited. Make the check deferrable or shift in two steps.

---

## 6. Building One on a Live Table

A plain CREATE UNIQUE INDEX blocks writes until it finishes. A busy table needs CONCURRENTLY and that build can fail on a duplicate.

```sql
CREATE UNIQUE INDEX CONCURRENTLY customers_mobile_key ON customers (mobile);
ERROR:  could not create unique index "customers_mobile_key"
DETAIL:  Key (mobile)=(+919425000321) is duplicated.

\d customers
    "customers_mobile_key" UNIQUE, btree (mobile) INVALID
```

- **No transaction block.** Inside BEGIN it errors with `cannot run inside a transaction block`. Run that migration step on its own.
- **The name stays taken.** A rerun failed with `relation already exists` while plans ignored the INVALID index.
- **Which pass failed matters.** This duplicate predated the build so the first pass stopped with indisready false and a fresh duplicate got in. The docs warn that a clash in the second pass leaves an INVALID index that still enforces uniqueness.

```sql
SELECT indexrelid::regclass AS index_name, indrelid::regclass AS table_name
FROM pg_index WHERE NOT indisvalid;

DROP INDEX CONCURRENTLY customers_mobile_key;
```

Merge the duplicates as the Unique Constraints lesson shows and build again.

---

## 7. Keys Too Big for a B Tree

PostgreSQL caps a B tree entry at about a third of an 8 KB page.

```sql
ERROR:  index row size 2920 exceeds btree version 4 maximum 2704 for index "links_url_key"
DETAIL:  Index row references tuple (0,2) in relation "links".
HINT:  Values larger than 1/3 of a buffer page cannot be indexed.
Consider a function index of an MD5 hash of the value, or use full text indexing.
```

The cap applies after compression. A link of 2,905 random hex characters failed while 9,025 repeated letters shrank to 141 bytes and passed. So only some values fail and often first in production.

InnoDB caps an index key at 3072 bytes for the DYNAMIC and COMPRESSED row formats and 767 for REDUNDANT and COMPACT. A utf8mb4 VARCHAR(255) needs 1020 bytes which caused the old `max key length is 767 bytes` error and frameworks that cut strings to 191 characters. A prefix key such as `UNIQUE (url(191))` makes only those 191 characters unique.

![A 2,905 byte link overflows the 2,704 byte cap while its sha256 entry stays at 32 bytes](../images/unique-index/long-key.png)

*Index the hash and the length stops mattering.*

```sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE UNIQUE INDEX links_url_hash_key ON links (digest(url, 'sha256'));

SELECT id FROM links
WHERE digest(url, 'sha256') = digest($1, 'sha256') AND url = $1;

ALTER TABLE links
  ADD COLUMN url_hash BINARY(32) AS (UNHEX(SHA2(url, 256))) STORED,
  ADD UNIQUE KEY links_url_hash_key (url_hash);
```

- **Use an immutable function.** Built in `md5(url)` works. Built in sha256 takes bytea and convert_to and textsend are only stable so pgcrypto's digest is the way.
- **Query through the hash.** `WHERE url = $1` alone read the whole table. Keep `AND url = $1` as a full value check.

The ALTER does the same in MySQL with a stored generated column. The Expression Index lesson goes deeper into computed keys and the Hash Index lesson showed an EXCLUDE constraint for long values.

---

## 8. A Real Story: The New Stops That Went Last

Ambikapur is the main town of the Surguja region in north Chhattisgarh. Many homes and shops there buy drinking water in 20 litre jars.

Mithlesh Rajwade runs a packaged water plant in the town. His vans deliver about 5,200 jars a day on 26 routes of about 150 stops each. Developer Jyotsna Ekka built the route app on PostgreSQL 17 with `UNIQUE (route_id, stop_no)` so each driver's phone lists stops in order.

A coordinator taps Insert stop for each new customer. The app shifts later stops up by one and adds the row. Through winter it never failed.

In April 2026 the summer rush brought 610 new customers in three weeks. Insert stop failed on 19 of the 26 routes with a duplicate key error. Coordinators put new homes at the end of each route instead. Those homes got jars after 1 PM rather than before 9 AM and 74 of them cancelled within a week.

![Insert stop failed on 19 of 26 routes in April so new homes went last and got jars after 1 PM](../images/unique-index/story.png)

*A shift that worked only on some routes.*

Mithlesh wanted the paper register back. Jyotsna asked for two days and copied the table to her laptop.

> 💡 **Step by Step**
> 
> - Route 12 failed with `Key (route_id, stop_no)=(12, 39) already exists` because stop 38 had become 39 first.
> - EXPLAIN showed a Bitmap Heap Scan in disk order. The seven routes that worked had been typed from the last stop back to the plant.
> - A DEFERRABLE constraint on the copy fixed every shift but broke the monthly order import that used `ON CONFLICT (route_id, stop_no)`.
> - She kept the constraint immediate and rewrote Insert stop as the two step shift inside one transaction.
> - Insert stop now locks the route row first so two coordinators cannot shift one route together.
> - A night script moved the 610 late customers into place one route at a time.

Insert stop has worked on every route since and new homes get jars on the morning round.

---

## 9. Watch the Index Work in SQLite

This demo compares plans and upsert targets. Then it shifts 113 stops on two routes and puts a unique index on a hash of a long map link.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";
import { createHash } from "node:crypto";

const db = new DatabaseSync(":memory:");
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
const attempt = (label, sql) => {
  try {
    db.exec(sql);
    console.log(`  ${label}: ok`);
  } catch (err) {
    console.log(`  ${label}: ${err.message}`);
  }
};

db.exec(`CREATE TABLE customers (
  id   INTEGER PRIMARY KEY,
  code TEXT NOT NULL,
  name TEXT NOT NULL,
  area TEXT NOT NULL
) STRICT`);
db.exec(`CREATE TABLE deliveries (
  id            INTEGER PRIMARY KEY,
  customer_code TEXT    NOT NULL,
  jars          INTEGER NOT NULL
) STRICT`);
const addCustomer = db.prepare("INSERT INTO customers (code, name, area) VALUES (?, ?, ?)");
for (let i = 1; i <= 3900; i++) addCustomer.run(`AMB${1000 + i}`, `customer ${i}`, `ward ${1 + (i % 48)}`);

const shapes = [
  ["lookup", "SELECT * FROM customers WHERE code = 'AMB1042'"],
  ["lookup with ORDER BY", "SELECT * FROM customers WHERE code = 'AMB1042' ORDER BY name"],
  ["DISTINCT code and name", "SELECT DISTINCT code, name FROM customers"],
  ["LEFT JOIN with no customers column used", "SELECT d.id, d.jars FROM deliveries d LEFT JOIN customers c ON c.code = d.customer_code"],
];
console.log("1. The same queries on a plain index and on a unique index");
db.exec("CREATE INDEX customers_code_plain ON customers (code)");
const before = shapes.map(([, sql]) => plan(sql));
db.exec("DROP INDEX customers_code_plain");
db.exec("CREATE UNIQUE INDEX customers_code_key ON customers (code)");
shapes.forEach(([label, sql], i) => {
  console.log(`  ${label}`);
  console.log(`    plain:  ${before[i]}`);
  console.log(`    unique: ${plan(sql)}`);
});

db.exec(`CREATE TABLE route_stops (
  id       INTEGER PRIMARY KEY,
  route_id INTEGER NOT NULL,
  stop_no  INTEGER NOT NULL,
  customer TEXT    NOT NULL,
  jars     INTEGER NOT NULL
) STRICT`);
const upsert = "INSERT INTO route_stops (route_id, stop_no, customer, jars) VALUES (12, 1, 'AMB1001', 2) ON CONFLICT (route_id, stop_no) DO UPDATE SET jars = excluded.jars";
console.log("\n2. Upsert and its conflict target");
attempt("ON CONFLICT (route_id, stop_no) with no unique index", upsert);
db.exec("CREATE UNIQUE INDEX route_stops_route_stop_key ON route_stops (route_id, stop_no)");
attempt("same upsert after the unique index", upsert);
attempt("same upsert again with 3 jars", upsert.replace("'AMB1001', 2", "'AMB1001', 3"));
attempt("ON CONFLICT (route_id) only", upsert.replace("(route_id, stop_no) DO", "(route_id) DO"));
const one = db.prepare("SELECT route_id, stop_no, customer, jars FROM route_stops").get();
console.log(`  row now: route ${one.route_id} stop ${one.stop_no} ${one.customer} jars ${one.jars}`);
db.exec("DELETE FROM route_stops");

const addStop = db.prepare("INSERT INTO route_stops (route_id, stop_no, customer, jars) VALUES (?, ?, ?, ?)");
for (let s = 1; s <= 150; s++) addStop.run(12, s, `AMB${1000 + s}`, 1 + (s % 3));
for (let s = 150; s >= 1; s--) addStop.run(4, s, `AMB${2000 + s}`, 1 + (s % 3));
const shift = (route) => `UPDATE route_stops SET stop_no = stop_no + 1 WHERE route_id = ${route} AND stop_no >= 38`;
const count = (route) => db.prepare("SELECT count(*) AS n FROM route_stops WHERE route_id = ?").get(route).n;
console.log("\n3. Make room for a new stop 38 by shifting stops 38 to 150");
console.log(`  plan: ${plan(shift(12))}`);
attempt("route 12 typed from stop 1 up", shift(12));
attempt("route 4 typed from stop 150 down", shift(4));
db.exec("BEGIN");
attempt("route 12 with UPDATE OR REPLACE", shift(12).replace("UPDATE", "UPDATE OR REPLACE"));
console.log(`  route 12 stops left: ${count(12)} of 150`);
db.exec("ROLLBACK");
db.exec("BEGIN");
attempt("step 1 park stops 38 to 150 as negatives", "UPDATE route_stops SET stop_no = -(stop_no + 1) WHERE route_id = 12 AND stop_no >= 38");
attempt("step 2 flip them back", "UPDATE route_stops SET stop_no = -stop_no WHERE route_id = 12 AND stop_no < 0");
attempt("step 3 insert the new stop 38", "INSERT INTO route_stops (route_id, stop_no, customer, jars) VALUES (12, 38, 'AMB4901', 2)");
db.exec("COMMIT");
const around = db.prepare("SELECT stop_no, customer FROM route_stops WHERE route_id = 12 AND stop_no BETWEEN 36 AND 40 ORDER BY stop_no").all();
console.log(`  route 12 now: ${around.map((r) => `${r.stop_no} ${r.customer}`).join(" | ")}`);
console.log(`  route 12 stops: ${count(12)}`);

const sha256 = (text) => createHash("sha256").update(text).digest();
db.function("sha256_loose", (text) => sha256(text));
db.function("sha256", { deterministic: true }, (text) => sha256(text));
db.exec(`CREATE TABLE route_maps (
  id       INTEGER PRIMARY KEY,
  route_id INTEGER NOT NULL,
  url      TEXT    NOT NULL
) STRICT`);
const points = Array.from({ length: 150 }, (_, i) => `23.${11000 + i * 37},83.${19000 + i * 53}`);
const url = `https://maps.example.in/dir/${points.join("/")}`;
console.log("\n4. A unique index on a hash of a long map link");
console.log(`  link length: ${Buffer.byteLength(url)} bytes`);
attempt("index on sha256_loose(url)", "CREATE UNIQUE INDEX route_maps_loose ON route_maps (sha256_loose(url))");
attempt("index on sha256(url)", "CREATE UNIQUE INDEX route_maps_url_hash_key ON route_maps (sha256(url))");
const save = db.prepare("INSERT INTO route_maps (route_id, url) VALUES (12, ?) ON CONFLICT (sha256(url)) DO NOTHING RETURNING id");
console.log(`  first save returns ${save.all(url).length} row and second save returns ${save.all(url).length} rows`);
try {
  db.prepare("INSERT INTO route_maps (route_id, url) VALUES (12, ?)").run(url);
} catch (err) {
  console.log(`  plain insert of the same link: ${err.message}`);
}
const key = db.prepare("SELECT length(sha256(url)) AS n, substr(hex(sha256(url)), 1, 16) AS head FROM route_maps").get();
console.log(`  index key: ${key.n} bytes starting ${key.head}`);
console.log(`  find by url only: ${plan("SELECT id FROM route_maps WHERE url = ?")}`);
console.log(`  find by hash and url: ${plan("SELECT id FROM route_maps WHERE sha256(url) = sha256(?) AND url = ?")}`);
```

Save the file as unique_index.mjs and run `node unique_index.mjs` in a terminal.

```plaintext
1. The same queries on a plain index and on a unique index
  lookup
    plain:  SEARCH customers USING INDEX customers_code_plain (code=?)
    unique: SEARCH customers USING INDEX customers_code_key (code=?)
  lookup with ORDER BY
    plain:  SEARCH customers USING INDEX customers_code_plain (code=?) then USE TEMP B-TREE FOR ORDER BY
    unique: SEARCH customers USING INDEX customers_code_key (code=?)
  DISTINCT code and name
    plain:  SCAN customers USING INDEX customers_code_plain then USE TEMP B-TREE FOR DISTINCT
    unique: SCAN customers
  LEFT JOIN with no customers column used
    plain:  SCAN d then SEARCH c USING COVERING INDEX customers_code_plain (code=?) LEFT-JOIN
    unique: SCAN d

2. Upsert and its conflict target
  ON CONFLICT (route_id, stop_no) with no unique index: ON CONFLICT clause does not match any PRIMARY KEY or UNIQUE constraint
  same upsert after the unique index: ok
  same upsert again with 3 jars: ok
  ON CONFLICT (route_id) only: ON CONFLICT clause does not match any PRIMARY KEY or UNIQUE constraint
  row now: route 12 stop 1 AMB1001 jars 3

3. Make room for a new stop 38 by shifting stops 38 to 150
  plan: SEARCH route_stops USING INDEX route_stops_route_stop_key (route_id=? AND stop_no>?)
  route 12 typed from stop 1 up: UNIQUE constraint failed: route_stops.route_id, route_stops.stop_no
  route 4 typed from stop 150 down: ok
  route 12 with UPDATE OR REPLACE: ok
  route 12 stops left: 94 of 150
  step 1 park stops 38 to 150 as negatives: ok
  step 2 flip them back: ok
  step 3 insert the new stop 38: ok
  route 12 now: 36 AMB1036 | 37 AMB1037 | 38 AMB4901 | 39 AMB1038 | 40 AMB1039
  route 12 stops: 151

4. A unique index on a hash of a long map link
  link length: 2727 bytes
  index on sha256_loose(url): non-deterministic functions prohibited in index expressions
  index on sha256(url): ok
  first save returns 1 row and second save returns 0 rows
  plain insert of the same link: UNIQUE constraint failed: index 'route_maps_url_hash_key'
  index key: 32 bytes starting DADF95D40103954A
  find by url only: SCAN route_maps
  find by hash and url: SEARCH route_maps USING INDEX route_maps_url_hash_key (<expr>=?)
```

Here is what each part of the code does.

1. **customers and deliveries.** 3,900 codes get a plain index and then a unique one.
2. **route_stops.** Route 12 is typed from stop 1 up and route 4 from stop 150 down.
3. **sha256 and sha256_loose.** One JavaScript hash registered with and without the deterministic flag.

Notice that the unique index removed a sort and a DISTINCT step and a whole join. Route 4 shifted because its rows came up highest stop first. UPDATE OR REPLACE said ok while it deleted 56 stops of route 12.

Try these changes yourself.

1. Make code nullable and see which of the four plans change.
2. Add `CHECK (stop_no > 0)` to route_stops and park the stops at `stop_no + 10000` instead.
3. Index the raw url too and compare the page counts of both indexes in dbstat.

---

## 10. Common Mistakes

These show up in code reviews and late night incidents.

- Writing an ON CONFLICT target that matches only part of a unique index.
- Using ON DUPLICATE KEY UPDATE on a MySQL table with two unique keys.
- Shifting positions in one UPDATE against an immediate unique index.
- Reaching for UPDATE OR REPLACE in SQLite which deletes every row it clashes with.
- Putting a unique index straight on long text or on a MySQL prefix.

---

## 11. Interview Questions

Expect these in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| How does a unique index find a duplicate? | The insert walks to its leaf and tests equal entries beside the slot. |
| Two sessions insert one key in PostgreSQL. What happens? | The second waits. A commit fails it with 23505 and a rollback lets it in. |
| What does a unique index tell the planner? | Equality on all its columns finds one row or none. Sorts and DISTINCT and unused LEFT JOINs can go. |
| Why can `SET pos = pos + 1` fail? | Each row is tested as it moves and an early row lands on a value not yet moved. |
| Why not make every UNIQUE deferrable? | It cannot back ON CONFLICT or a foreign key and the planner stops trusting it. |
| How do you keep a 5 KB value unique? | A unique index on its hash plus a full value check in queries. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- The uniqueness test runs on the leaf the insert reaches anyway.
- A unique index lets planners drop sorts and DISTINCT and unused joins.
- ON CONFLICT needs a unique index on exactly its columns while MySQL fires on any unique key.
- Row by row tests break position shifts so use DEFERRABLE or shift in two steps.
- A failed CONCURRENTLY build leaves an INVALID index to drop.
- Index a hash when a key is too big for a B tree entry.

The next lesson **Partial Index** builds an index over only the rows that match a WHERE clause.
