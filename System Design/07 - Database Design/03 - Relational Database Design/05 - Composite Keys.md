# Composite Keys

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/composite-keys

Some rows have no single column that names them. Line 3 exists in every order and 05:30 comes every night for every chamber. Only the order with its line number or the chamber with its minute picks out one row. That pair is a composite key. Module 1 listed it among the key types and the candidate keys lesson showed how to find one. This lesson is about designing with it.

![A composite key of several columns fits junction tables and line items and time series and multi tenant tables. Its column order decides which searches the index serves](../images/composite-keys/overview.png)

*Four natural homes for a composite key.*

It covers where composite keys fit and how column order shapes their index. Then come composite foreign keys and the choice between a composite primary key and an id with a UNIQUE pair. ORM limits and NULL and partitioning follow. A story from a banana ripening firm in Raver shows a key that lost a column.

---

## 1. Understanding the Words

These words come up whenever a key spans more than one column.

| Term | Meaning |
|---|---|
| Composite key | A key made of several columns whose combination is unique |
| Composite UNIQUE | A UNIQUE constraint on several columns |
| Composite foreign key | A foreign key whose columns together match a composite key in the parent |
| Leftmost prefix | The first one or more columns of an index taken in order |
| Partition key | The column that decides which partition holds a row |

> 💡 **Think of It Like This**
> 
> Think about a single screen cinema in a small town. Each show has a seat chart with rows A to M. Seat 12 exists in every row and row F exists in every show. Only the show with the row and seat names one chair for one evening.
> 
> The booking clerk keeps one chart per show that runs row by row. He finds F12 for the 6 PM show at a glance. Ask for every seat 12 and he runs his finger down all 13 rows. A ticket saying only F12 is useless at the door.
> 
> **Show and row and seat form a composite key. The chart sorted by show then row then seat is its index. Finding F12 in one show uses the leftmost prefix and finding every seat 12 cannot. A ticket naming all three is a composite foreign key. The serial number on each ticket is a surrogate id and F12 is still never sold twice for one show.**

---

## 2. Where a Composite Key Fits Naturally

A composite key fits when a row is defined by its parts. Each part repeats on its own and only the combination is unique.

| Table | Composite Key | Why Each Part Repeats |
|---|---|---|
| Junction | `(student_id, batch_id)` | A student joins many batches and a batch has many students |
| Line items | `(order_id, line_no)` | Every order has a line 1 |
| Time series | `(chamber_id, recorded_at)` | Every chamber reports every minute |
| Multi tenant | `(tenant_id, id)` | Every lookup names the tenant |

```sql
CREATE TABLE order_lines (
  order_id   BIGINT  NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
  line_no    INTEGER NOT NULL,
  product_id BIGINT  NOT NULL REFERENCES products (id),
  qty        INTEGER NOT NULL,
  PRIMARY KEY (order_id, line_no)
);

CREATE TABLE readings (
  chamber_id  BIGINT       NOT NULL REFERENCES chambers (id),
  recorded_at TIMESTAMPTZ  NOT NULL,
  temp_c      NUMERIC(4,1) NOT NULL,
  PRIMARY KEY (chamber_id, recorded_at)
);
```

A line has no life outside its order and nothing else points at it. A reading is defined by its chamber and its minute. In both the key is the identity of the row so no id is needed.

Every column must earn its place because adding product_id to the line key only makes a super key. A timestamp in a key also needs a fixed precision or two readings in one second clash.

---

## 3. Column Order and the Leftmost Prefix Rule

A composite key builds one index sorted by the first column and then by the second within it. The order inside PRIMARY KEY decides which searches are fast.

![With chamber_id first chamber 7 sits in one short run. With recorded_at first its entries sit between other chambers in every minute](../images/composite-keys/key-order.png)

*The same rows sorted two ways.*

| Filter | Index on chamber_id Then recorded_at |
|---|---|
| `chamber_id = 7` | Seeks to one run of entries |
| `chamber_id = 7 AND recorded_at >= '05:30'` | Seeks and then reads a short range |
| `chamber_id = 7 ORDER BY recorded_at` | Already sorted so no sort step |
| `recorded_at = '05:59'` | Cannot seek and reads the whole index |

That is the leftmost prefix rule. The index serves a filter that fixes its first columns in order. A range on one column stops later columns from narrowing the search. So pick the order from your queries.

- **Equality first.** Columns matched with = go before the one matched with a range.
- **Range or sort last.** Time goes last so one device reads a single slice.
- **Tenant first.** Every query in a multi tenant app names the tenant.
- **Selectivity is not the rule.** A column with many values helps nobody in front if queries never fix it with =.

PostgreSQL 18 and MySQL 8 and SQLite can sometimes skip scan when the first column has few distinct values. Treat that as a bonus. A filter on the second column alone needs its own index.

> **Golden Rule**
> 
> Put columns matched with equals first and the range or sort column last. Then confirm with EXPLAIN that the plan uses the key.

---

## 4. Composite Foreign Keys

A child of a composite keyed table stores every key column. The foreign keys lesson used one to keep tenants apart and showed how one NULL turns the check off. Here is what happens when tables nest.

```sql
CREATE TABLE line_returns (
  order_id  BIGINT  NOT NULL,
  line_no   INTEGER NOT NULL,
  return_no INTEGER NOT NULL,
  qty       INTEGER NOT NULL,
  PRIMARY KEY (order_id, line_no, return_no),
  FOREIGN KEY (order_id, line_no) REFERENCES order_lines (order_id, line_no)
);
```

- **All columns or nothing.** A key on line_no alone fails because line_no repeats. PostgreSQL refuses to create it and SQLite reports a mismatch on the first insert.
- **Matched by position.** The first child column pairs with the first parent column listed.
- **Keys grow downward.** Each level adds a column and grandchildren join on three.
- **A free shortcut.** line_returns holds order_id so one order's returns need no join.

![orders has the key order_id. order_lines adds line_no and line_returns adds return_no so joins at that level match three columns](../images/composite-keys/creep.png)

*Every level carries the whole key above it.*

Two levels are fine. At three or four most teams give the middle table an id.

---

## 5. Composite Primary Key or an Id Plus UNIQUE

Any composite key can instead be a UNIQUE pair next to a surrogate id. Both stop duplicates but they cost the schema differently.

| Question | Composite Primary Key | Id Plus UNIQUE Pair |
|---|---|---|
| What a child stores | Every key column | One id |
| Joins | On every key column | On one column |
| Duplicate pairs stopped | By the key itself | Only while the UNIQUE stays |
| ORM and URL support | Uneven | Works everywhere |
| Fixing a wrong part | Touches every child | One row |

InnoDB copies the primary key into every secondary index so a wide composite key bloats them all. A key that leads with chamber_id also stores each chamber's readings side by side.

- **Composite Primary Key**: For rows nothing points at such as junctions and line items and readings.
- **Id Plus UNIQUE Pair**: For rows that other tables and URLs name such as chambers and orders.

> **Golden Rule**
> 
> Use a composite primary key when nothing points at the row. Once tables or links must name it add an id and keep the pair UNIQUE.

---

## 6. Why ORMs and APIs Struggle

Most frameworks grew up around one id column and some corners still assume it.

- **Django** gained CompositePrimaryKey only in version 5.2 and a ForeignKey still cannot point at such a model.
- **Rails** added composite primary keys in 7.1 but older gems and admin tools expect one id.
- **JPA and Hibernate** need an extra key class through @IdClass or @EmbeddedId with equals and hashCode written correctly.
- **APIs** need both parts in every URL as in `/orders/88/lines/3`. Caches and events and logs need a combined string.

Nested URLs suit line items but rows shared across services are simpler with one id.

---

## 7. NULL in Part of a Composite UNIQUE

Primary key columns can never be NULL. A composite UNIQUE has no such guard.

A rate card keeps a charge per crop per yard and a NULL yard means the rate for all yards. PostgreSQL and MySQL and SQLite treat every NULL as distinct so two such banana rates both pass `UNIQUE (crop, yard_no)`. SQL Server allows only one.

![Banana in yard 1 is saved and its repeat refused. Two banana rows with a NULL yard are both saved](../images/composite-keys/null-unique.png)

*One NULL column lets the pair repeat.*

```sql
CREATE UNIQUE INDEX rates_one_default ON rates (crop) WHERE yard_no IS NULL;

ALTER TABLE rates ADD CONSTRAINT rates_crop_yard_key
  UNIQUE NULLS NOT DISTINCT (crop, yard_no);
```

The partial index works in PostgreSQL and SQLite and PostgreSQL 15 added NULLS NOT DISTINCT. Better still make every key column NOT NULL.

---

## 8. Partitioning and Tenant Isolation

Leading key columns decide where rows live in big tables and in apps that serve many businesses.

```sql
CREATE TABLE readings (
  chamber_id  BIGINT       NOT NULL,
  recorded_at TIMESTAMPTZ  NOT NULL,
  temp_c      NUMERIC(4,1) NOT NULL,
  PRIMARY KEY (chamber_id, recorded_at)
) PARTITION BY RANGE (recorded_at);

CREATE TABLE readings_2026_11 PARTITION OF readings
  FOR VALUES FROM ('2026-11-01') TO ('2026-12-01');
```

- **Partitions.** PostgreSQL and MySQL check uniqueness inside each partition only. So every primary key and UNIQUE must include the partition key.
- **Tenant grouping.** With `(tenant_id, id)` each index keeps a tenant's rows together and Citus can keep each tenant on one node.
- **No cross tenant links.** A foreign key on both columns refuses a child naming another tenant's parent.

---

## 9. A Real Story: The Chamber That Read Another Yard

Raver in Jalgaon district sits in the banana belt of Maharashtra. Green bunches leave its farms by truck every day for markets in the north.

A ripening firm there ripens bananas for traders in sealed chambers of 16 tonnes kept near 15 °C. Owner Vasant Nemade started with one yard of 12 chambers. Developer Bhagyashree Kolhe built the monitoring app. A gateway sends one reading per chamber every minute and the app alarms above 20 °C.

The readings key was `(chamber_no, recorded_at)`. Gateways resend batches after a network drop so the insert was an upsert that overwrote on a clash.

In March a second yard opened with its eight doors painted 1 to 8 as well. Bhagyashree changed the chambers key to `(yard_no, chamber_no)`. The foreign key from readings broke because chamber_no alone was no longer unique. She dropped it to meet the opening date and readings never got a yard column.

Both gateways now sent chambers 1 to 8 for the same minutes. Yard 2 uploaded a few seconds later so its rows overwrote yard 1. Both yards ran near 15 °C so for three weeks nobody noticed.

Then the compressor of yard 1 chamber 7 failed one night. Its sensor reached 26 °C by morning while the screen showed a steady 15. Sixteen tonnes of yellow fruit meant for a Delhi trader went at a distress price for a loss of about ₹2.6 lakh.

![The pilot key was chamber_no and time. Yard 2 opened with numbers restarting at 1 and its upserted rows overwrote yard 1 so chamber 7 reached 26 °C while the screen showed 15](../images/composite-keys/story.png)

*A key without its yard column hid a failing chamber.*

Bhagyashree counted rows and found the cause in minutes. A day should hold 28,800 readings and the table held 17,280.

> 💡 **Step by Step**
> 
> - Chambers got an id with UNIQUE on yard_no and chamber_no because batches and alarms and the app all name a chamber.
> - Readings got the key chamber_id and recorded_at with a foreign key to chambers.
> - The upsert became ON CONFLICT DO NOTHING so a resent batch is skipped.
> - Gateways kept seven days on their memory cards and she reloaded that week.
> - A new job alarms when a chamber sends fewer than 55 readings in an hour.

That alarm fired twice the next month for loose sensor cables. No chamber has shown another yard's numbers since.

---

## 10. Build the Ripening Tables in SQLite

This demo replays six hours of readings from 20 chambers in two yards. It compares the pilot key with the fixed one and prints plans for both key orders. Then it tests composite foreign keys and NULL.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
const run = (sql, ...params) => {
  try {
    return db.prepare(sql).run(...params).changes ? "saved" : "skipped";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const one = (sql, ...params) => Object.values(db.prepare(sql).get(...params))[0];
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");

const YARDS = [[1, 12], [2, 8]];
const MINUTES = 360;
const clock = (m) => `${String(Math.floor(m / 60)).padStart(2, "0")}:${String(m % 60).padStart(2, "0")}`;
const tempOf = (yard, chamber, m) => Math.round((yard === 1 && chamber === 7 ? 15 + (11 * m) / (MINUTES - 1) : 14.5 + ((yard + chamber) % 4) * 0.5) * 10) / 10;
const feed = [];
for (let m = 0; m < MINUTES; m++) {
  for (const [yard, count] of YARDS) {
    for (let chamber = 1; chamber <= count; chamber++) feed.push([yard, chamber, clock(m), tempOf(yard, chamber, m)]);
  }
}
const last = clock(MINUTES - 1);

db.exec(`
  CREATE TABLE readings_old (
    chamber_no  INTEGER NOT NULL,
    recorded_at TEXT    NOT NULL,
    temp_c      REAL    NOT NULL,
    PRIMARY KEY (chamber_no, recorded_at)
  ) STRICT, WITHOUT ROWID;
`);
const upsert = db.prepare("INSERT INTO readings_old VALUES (?, ?, ?) ON CONFLICT (chamber_no, recorded_at) DO UPDATE SET temp_c = excluded.temp_c");
for (const [, chamber, at, temp] of feed) upsert.run(chamber, at, temp);
const kept = one("SELECT COUNT(*) FROM readings_old");
console.log("Pilot key (chamber_no, recorded_at) with an upsert");
console.log(`  readings sent by two yards: ${feed.length}`);
console.log(`  rows kept: ${kept} so ${feed.length - kept} were overwritten`);
console.log(`  yard 1 chamber 7 at ${last} by its sensor: ${tempOf(1, 7, MINUTES - 1).toFixed(1)} C`);
console.log(`  chamber 7 at ${last} in the table: ${one("SELECT temp_c FROM readings_old WHERE chamber_no = 7 AND recorded_at = ?", last).toFixed(1)} C`);
console.log("");

db.exec(`
  CREATE TABLE chambers (
    id         INTEGER PRIMARY KEY,
    yard_no    INTEGER NOT NULL,
    chamber_no INTEGER NOT NULL,
    UNIQUE (yard_no, chamber_no)
  ) STRICT;
  CREATE TABLE readings (
    chamber_id  INTEGER NOT NULL REFERENCES chambers (id),
    recorded_at TEXT    NOT NULL,
    temp_c      REAL    NOT NULL,
    PRIMARY KEY (chamber_id, recorded_at)
  ) STRICT, WITHOUT ROWID;
`);
const addChamber = db.prepare("INSERT INTO chambers (yard_no, chamber_no) VALUES (?, ?)");
for (const [yard, count] of YARDS) for (let c = 1; c <= count; c++) addChamber.run(yard, c);
const idOf = (yard, chamber) => one("SELECT id FROM chambers WHERE yard_no = ? AND chamber_no = ?", yard, chamber);
const save = db.prepare("INSERT INTO readings VALUES (?, ?, ?) ON CONFLICT DO NOTHING");
for (const [yard, chamber, at, temp] of feed) save.run(idOf(yard, chamber), at, temp);
let resent = 0;
for (const [yard, chamber, at, temp] of feed.slice(-20)) resent += save.run(idOf(yard, chamber), at, temp).changes;
const c7 = idOf(1, 7);
console.log("Fixed key: chamber id plus recorded_at");
console.log(`  rows kept: ${one("SELECT COUNT(*) FROM readings")}`);
console.log(`  last minute sent again: ${resent} rows changed`);
console.log(`  yard 1 chamber 7 at ${last} in the table: ${one("SELECT temp_c FROM readings WHERE chamber_id = ? AND recorded_at = ?", c7, last).toFixed(1)} C`);
console.log(`  yard 1 chamber 7 added twice: ${run("INSERT INTO chambers (yard_no, chamber_no) VALUES (1, 7)")}`);
console.log(`  a reading for chamber id 99: ${run("INSERT INTO readings VALUES (99, '06:00', 15.0)")}`);
console.log(`  same chamber and minute with a new value: ${run("INSERT INTO readings VALUES (?, ?, 14.0)", c7, last)}`);
console.log("");

db.exec(`
  CREATE TABLE readings_time_first (
    chamber_id  INTEGER NOT NULL,
    recorded_at TEXT    NOT NULL,
    temp_c      REAL    NOT NULL,
    PRIMARY KEY (recorded_at, chamber_id)
  ) STRICT, WITHOUT ROWID;
  INSERT INTO readings_time_first SELECT * FROM readings;
`);
const QUERIES = [
  ["one chamber for 30 minutes", "WHERE chamber_id = 7 AND recorded_at >= '05:30'"],
  ["one chamber all night", "WHERE chamber_id = 7"],
  ["every chamber at one minute", "WHERE recorded_at = '05:59'"],
];
for (const table of ["readings", "readings_time_first"]) {
  console.log(table === "readings" ? "Key order (chamber_id, recorded_at)" : "Key order (recorded_at, chamber_id)");
  for (const [label, where] of QUERIES) console.log(`  ${label}: ${plan(`SELECT temp_c FROM ${table} ${where}`)}`);
}
console.log(`Entries read for one chamber over 30 minutes`);
console.log(`  chamber first: ${one("SELECT COUNT(*) FROM readings WHERE chamber_id = 7 AND recorded_at >= '05:30'")}`);
console.log(`  time first: ${one("SELECT COUNT(*) FROM readings_time_first WHERE recorded_at >= '05:30'")}`);
console.log("");

db.exec(`
  CREATE TABLE chambers_natural (
    yard_no    INTEGER NOT NULL,
    chamber_no INTEGER NOT NULL,
    tonnes     INTEGER NOT NULL,
    PRIMARY KEY (yard_no, chamber_no)
  ) STRICT;
  INSERT INTO chambers_natural SELECT yard_no, chamber_no, 16 FROM chambers;
  CREATE TABLE batches (
    id         INTEGER PRIMARY KEY,
    yard_no    INTEGER NOT NULL,
    chamber_no INTEGER NOT NULL,
    tonnes     INTEGER NOT NULL,
    FOREIGN KEY (yard_no, chamber_no) REFERENCES chambers_natural (yard_no, chamber_no)
  ) STRICT;
  CREATE TABLE batches_half_key (
    id         INTEGER PRIMARY KEY,
    chamber_no INTEGER NOT NULL REFERENCES chambers_natural (chamber_no),
    tonnes     INTEGER NOT NULL
  ) STRICT;
`);
console.log("Composite foreign key on yard_no and chamber_no");
console.log(`  batch for yard 1 chamber 11: ${run("INSERT INTO batches (yard_no, chamber_no, tonnes) VALUES (1, 11, 16)")}`);
console.log(`  batch for yard 2 chamber 11: ${run("INSERT INTO batches (yard_no, chamber_no, tonnes) VALUES (2, 11, 16)")}`);
console.log(`  key on chamber_no alone: ${run("INSERT INTO batches_half_key (chamber_no, tonnes) VALUES (7, 16)")}`);
console.log("");

db.exec(`
  CREATE TABLE rates (
    crop         TEXT    NOT NULL,
    yard_no      INTEGER,
    paise_per_kg INTEGER NOT NULL,
    UNIQUE (crop, yard_no)
  ) STRICT;
`);
console.log("UNIQUE (crop, yard_no) where NULL yard means every yard");
console.log(`  banana in yard 1 at 120 paise: ${run("INSERT INTO rates VALUES ('banana', 1, 120)")}`);
console.log(`  banana in yard 1 at 125 paise: ${run("INSERT INTO rates VALUES ('banana', 1, 125)")}`);
console.log(`  banana default at 110 paise: ${run("INSERT INTO rates VALUES ('banana', NULL, 110)")}`);
console.log(`  banana default at 100 paise: ${run("INSERT INTO rates VALUES ('banana', NULL, 100)")}`);
console.log(`  default banana rates now: ${one("SELECT COUNT(*) FROM rates WHERE crop = 'banana' AND yard_no IS NULL")}`);
db.exec("DELETE FROM rates WHERE yard_no IS NULL AND paise_per_kg = 100; CREATE UNIQUE INDEX rates_one_default ON rates (crop) WHERE yard_no IS NULL;");
console.log(`  with a partial unique index the 100 paise default again: ${run("INSERT INTO rates VALUES ('banana', NULL, 100)")}`);
```

Save the file as composite_keys.mjs and run `node composite_keys.mjs` in a terminal.

```plaintext
Pilot key (chamber_no, recorded_at) with an upsert
  readings sent by two yards: 7200
  rows kept: 4320 so 2880 were overwritten
  yard 1 chamber 7 at 05:59 by its sensor: 26.0 C
  chamber 7 at 05:59 in the table: 15.0 C

Fixed key: chamber id plus recorded_at
  rows kept: 7200
  last minute sent again: 0 rows changed
  yard 1 chamber 7 at 05:59 in the table: 26.0 C
  yard 1 chamber 7 added twice: refused (UNIQUE constraint failed: chambers.yard_no, chambers.chamber_no)
  a reading for chamber id 99: refused (FOREIGN KEY constraint failed)
  same chamber and minute with a new value: refused (UNIQUE constraint failed: readings.chamber_id, readings.recorded_at)

Key order (chamber_id, recorded_at)
  one chamber for 30 minutes: SEARCH readings USING PRIMARY KEY (chamber_id=? AND recorded_at>?)
  one chamber all night: SEARCH readings USING PRIMARY KEY (chamber_id=?)
  every chamber at one minute: SCAN readings
Key order (recorded_at, chamber_id)
  one chamber for 30 minutes: SEARCH readings_time_first USING PRIMARY KEY (recorded_at>?)
  one chamber all night: SCAN readings_time_first
  every chamber at one minute: SEARCH readings_time_first USING PRIMARY KEY (recorded_at=?)
Entries read for one chamber over 30 minutes
  chamber first: 30
  time first: 600

Composite foreign key on yard_no and chamber_no
  batch for yard 1 chamber 11: saved
  batch for yard 2 chamber 11: refused (FOREIGN KEY constraint failed)
  key on chamber_no alone: refused (foreign key mismatch - "batches_half_key" referencing "chambers_natural")

UNIQUE (crop, yard_no) where NULL yard means every yard
  banana in yard 1 at 120 paise: saved
  banana in yard 1 at 125 paise: refused (UNIQUE constraint failed: rates.crop, rates.yard_no)
  banana default at 110 paise: saved
  banana default at 100 paise: saved
  default banana rates now: 2
  with a partial unique index the 100 paise default again: refused (UNIQUE constraint failed: rates.crop)
```

Here is what each part of the code does.

1. **feed.** 7,200 readings where only chamber 7 of yard 1 heats up.
2. **readings_old.** The pilot key with an upsert that overwrites.
3. **chambers and readings.** An id with a UNIQUE pair and a key that leads with the chamber.
4. **readings_time_first.** The same rows with the key columns swapped.
5. **batches and batches_half_key.** Foreign keys on both columns and on half the key.
6. **rates.** A nullable yard in a composite UNIQUE and then a partial unique index.

The pilot table lost 2,880 rows without one error and showed 15.0 for a chamber at 26.0. Chamber first reads 30 entries where time first reads 600. Its price is a scan for every chamber at one minute.

Try these changes yourself.

1. Swap the upsert in readings_old for a plain INSERT and see where the first clash stops the load.
2. Add an index on recorded_at to readings and check the plan for every chamber at one minute.
3. Add a third yard of 30 chambers and compare the entries read again.

---

## 11. Common Mistakes

These turn up in schema reviews.

- Putting the timestamp first in a time series key.
- Copying only part of a parent's key into a child and dropping the foreign key.
- Hiding key clashes behind an upsert that overwrites.
- Leaving one column of a composite UNIQUE nullable.
- Indexing the first key column alone when the key already covers it.
- Keying rows by a timestamp whose precision lets two events share a value.

---

## 12. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| What is a composite key? | A key of two or more columns that is unique only as a combination. |
| Explain the leftmost prefix. | An index on `(a, b, c)` serves filters on a or a with b or all three. It cannot seek on b alone. |
| How do you order the columns? | Equality columns first and then the range column. Tenant leads. |
| Can a foreign key point at part of a composite key? | No. It must name every column of a primary key or UNIQUE. |
| Composite primary key or a surrogate id? | Composite for rows nobody points at. An id plus UNIQUE for rows others reference. |
| Can a composite UNIQUE hold duplicates? | Yes when one column is NULL in most databases. |
| Why must a partitioned table's key include the partition key? | Each partition checks uniqueness only within itself. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A composite key is unique only as a combination and fits junctions and line items and time series and tenant tables.
- Its index sorts by the first column so a filter must fix a leftmost prefix.
- Equality columns lead and time or range columns come last.
- Child tables carry every parent key column.
- Use composite primary keys for rows nobody points at and give the rest an id.
- NULL in one column lets a composite UNIQUE repeat.

The next lesson **Unique Constraints** looks at every rule that stops a value or a group of values from repeating.
