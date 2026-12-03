# Covering Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/covering-index

A secondary index finds rows quickly but usually holds only part of what a query wants. For every match the engine then jumps to the table for the missing columns. When one index already holds every column the query mentions in WHERE and SELECT and ORDER BY and JOIN the engine answers from the index and never reads the table. That index covers the query.

![A narrow index jumps to the table 20 times while a covering index answers the same list page alone](../images/covering-index/overview.png)

*One list page with and without a covering index.*

This lesson covers the two ways to build one with key columns or an INCLUDE payload and what InnoDB adds for free. It explains why PostgreSQL still visits the table until VACUUM runs and what a wider index costs on every write. A story from an auto rickshaw app in Thane and a SQLite demo close it.

---

## 1. Understanding the Words

These words come up in plans and docs.

| Term | Meaning |
|---|---|
| Covering index | An index that holds every column one query needs |
| Key column | A column the index sorts and searches by |
| INCLUDE column | A payload column kept only in leaf entries. Also called a non key column |
| Index Only Scan | The PostgreSQL plan node that skips the table where it can |
| Heap Fetch | A table page visit made inside that node to check that a row version is visible |
| Visibility map | Bits per table page in PostgreSQL. One says every row on the page is visible to all |

> 💡 **Think of It Like This**
> 
> Think about a wholesale cloth merchant in an old market. His bales sit in a godown two lanes away. At the counter he keeps a swatch book with one card per design in design number order. Each card holds a cut piece and the number. The rate per metre is pencilled at the bottom.
> 
> Most retailers want to see design 4417 and hear its rate so nobody walks to the godown. Ask how many bales are left in each colour and the boy still runs. Ask for every design under ₹180 and he turns every card because the book follows design numbers only. Stock and mill and width on each card would triple the book and every sale would mean fixing a card.
> 
> The accountant ticks a godown rack on a chart after each stock check. A sale or a new bale on that rack wipes its tick. For a design on an unticked rack the boy runs to confirm before the merchant quotes.
> 
> **The godown is the table and the swatch book is a covering index. The design number is the key and the pencilled rate is an INCLUDE column. A run to the godown is a heap fetch and a thicker book is a wider index with slower writes. The tick chart is the visibility map and the stock check is VACUUM.**

---

## 2. When the Table Is Never Read

A query is covered only when every column it mentions anywhere sits in one index. Filters and joins and the SELECT list and ORDER BY and GROUP BY all count. Functions of indexed columns are fine.

```sql
CREATE INDEX rides_rider ON rides (rider_id, ended_at);

SELECT count(*), sum(fare_paise) FROM rides
WHERE rider_id = 417 AND ended_at >= '2026-08-16';

SEARCH rides USING INDEX rides_rider (rider_id=? AND ended_at>?)

CREATE INDEX rides_rider_fare ON rides (rider_id, ended_at, fare_paise);

SEARCH rides USING COVERING INDEX rides_rider_fare (rider_id=? AND ended_at>?)
```

One added column changed the plan and both gave 13 rides for ₹1,573.00. SQLite keeps the rowid in every entry so `SELECT id, ended_at` was covered by the narrow index. The Non Clustered Index lesson priced each lookup a covered plan skips and the Partial Index lesson counted pending orders from the index alone.

---

## 3. Two Ways to Build One

You can append the extra columns to the key or carry them as payload.

```sql
CREATE INDEX rides_rider_list
  ON rides (rider_id, ended_at DESC, pickup_area, drop_area, fare_paise);

CREATE INDEX rides_rider_list
  ON rides (rider_id, ended_at DESC)
  INCLUDE (pickup_area, drop_area, fare_paise);
```

- **Extra Key Columns**: Works in every engine. The columns are sorted and searchable so a later filter or sort on them can use the index.
- **INCLUDE Payload**: PostgreSQL 11 and later and SQL Server. The columns ride along in leaf entries and change nothing about search or uniqueness.

![Upper pages hold only the key while leaf entries add payload that is never sorted or checked](../images/covering-index/leaf.png)

*Where INCLUDE columns live inside the B tree.*

These rows were checked on PostgreSQL 17.

| Point | Key Column | INCLUDE Column |
|---|---|---|
| Sorted | Yes | No. Sorting `(email) INCLUDE (name)` by email then name added an Incremental Sort |
| Searchable | Becomes an Index Cond | Only a Filter after reading entries |
| Counts for UNIQUE | Yes | No |
| Upper pages | When needed to separate keys | Never |
| Types with no B tree operator class such as point | Refused | Allowed |
| Expressions | Allowed | Refused |
| Deduplication | Yes | Turned off. An index on driver_id took 92 pages and 388 with INCLUDE (fare_paise) |

B tree and GiST and SP-GiST accept INCLUDE while hash and GIN and BRIN refuse it. MySQL and SQLite have no INCLUDE and cover through key columns.

---

## 4. INCLUDE With UNIQUE

Payload columns take no part in uniqueness. So one index can enforce a rule and cover a query too.

```sql
CREATE UNIQUE INDEX riders_email_key ON riders (email) INCLUDE (name);

INSERT INTO riders VALUES (1, 'asha@mail.in', 'Asha');
INSERT INTO riders VALUES (2, 'asha@mail.in', 'Bela');
ERROR:  duplicate key value violates unique constraint "riders_email_key"
DETAIL:  Key (email)=(asha@mail.in) already exists.
INSERT INTO riders VALUES (3, 'bela@mail.in', 'Asha');
INSERT 0 1

EXPLAIN (COSTS OFF) SELECT name FROM riders WHERE email = 'r417@mail.in';
 Index Only Scan using riders_email_key on riders
   Index Cond: (email = 'r417@mail.in'::text)
```

A key of `(email, name)` would have let both Asha rows in because the pairs differ. The constraint form `UNIQUE (email) INCLUDE (name)` works too. This is the case the Unique Index lesson promised.

---

## 5. InnoDB Carries the Primary Key

The MySQL docs say every InnoDB secondary index record holds the primary key columns beside its own. So the key comes free.

| Query With an Index on rider_id and ended_at | Covered in InnoDB |
|---|---|
| `SELECT id, ended_at WHERE rider_id = ?` | Yes because id rides along |
| `SELECT count(*) WHERE rider_id = ?` | Yes |
| `SELECT fare_paise WHERE rider_id = ?` | No. Each row needs a search of the clustered index |

- **Using index** in the Extra column means column data came from the index tree alone.
- **Using index condition** is index condition pushdown and does not mean covered.
- **Versions matter.** The docs say InnoDB skips the shortcut when a secondary record is delete marked or a newer transaction changed its page.

PostgreSQL entries hold a ctid instead. `SELECT id` by rider got a Bitmap Heap Scan there.

---

## 6. PostgreSQL Checks the Visibility Map

A PostgreSQL index entry says nothing about which transactions can see its row. The table is skipped only for pages the visibility map marks all visible.

![A set bit lets the index answer alone and a cleared bit sends the scan to the heap page until VACUUM](../images/covering-index/visibility.png)

*Where Heap Fetches come from.*

This ran on a local PostgreSQL 17 with autovacuum off and 1,00,000 rides on 5,264 pages.

```plaintext
VACUUM rides;
  all visible pages: 5264 of 5264
  Index Only Scan using rides_rider_list on rides (actual rows=20 loops=1)
    Index Cond: (rider_id = 417)
    Heap Fetches: 0
    Buffers: shared hit=4

UPDATE rides SET rating = 5 WHERE id % 10 = 0;
  all visible pages: 0 of 5264
    Heap Fetches: 20
    Buffers: shared hit=24

VACUUM rides;
  all visible pages: 5264 of 5264
    Heap Fetches: 0
    Buffers: shared hit=4
```

Rating sits in no index yet one row in ten cleared every page because each page held about 19 rows. Ten fresh rides for rider 417 gave 10 Heap Fetches until VACUUM ran. The narrow index alone touched 23 buffers.

- **Autovacuum sets the bits.** It starts after 50 dead rows plus 0.2 of the table so a 9 crore row table waits for 1.8 crore. Since PostgreSQL 13 inserts trigger it at 0.2 too.
- **Watch the share.** `relallvisible` against `relpages` in pg_class shows how much of the table can be skipped.

```sql
ALTER TABLE rides SET (
  autovacuum_vacuum_scale_factor = 0.002,
  autovacuum_vacuum_insert_scale_factor = 0.002
);
```

Module 8 reads these plans in depth. For design it is enough that a covering index on a busy table needs a vacuum plan beside it.

---

## 7. What a Wider Index Costs

Every column you add is copied into every entry for the life of the table.

![The table took 8,207 pages and the list index 1,392 while an index on all eight columns took 8,327](../images/covering-index/pages.png)

*Page counts from part 3 of the demo.*

- **More pages and memory.** The list index is nearly twice the narrow one and stays fast only while cached.
- **Slower writes.** In part 6 `SET fare_paise` rewrote two indexes and `SET rating` none.
- **Fewer HOT updates.** PostgreSQL applied 1,000 rating changes as HOT updates while rating sat outside every index. With rating in the INCLUDE list none were.
- **No SELECT star.** Only a full copy of the table could cover it. The everything index outgrew the table and any column added later breaks even that.

> **Golden Rule**
> 
> Cover a hot query you can name and only the short columns it reads. Leave out long text and JSON and any column that changes on most writes.

---

## 8. Covering a List Page

Paged lists fit best. They run on every app open and read a few short columns for one screen.

```sql
CREATE INDEX rides_rider_list
  ON rides (rider_id, ended_at DESC)
  INCLUDE (pickup_area, drop_area, fare_paise);

SELECT ended_at, pickup_area, drop_area, fare_paise
FROM rides
WHERE rider_id = $1
ORDER BY ended_at DESC
LIMIT 20;

SELECT ended_at, pickup_area, drop_area, fare_paise
FROM rides
WHERE rider_id = $1 AND ended_at < $2
ORDER BY ended_at DESC
LIMIT 20;
```

- **No sort.** The key already orders each rider's entries by time so LIMIT stops after 20.
- **Keyset second page.** Passing the last ended_at keeps page two a short covered seek.
- **Ties.** Rides ending in the same second need id in the key and in ORDER BY.

---

## 9. Finding the Queries Worth Covering

Start from the workload and not from the table.

1. Sort `pg_stat_statements` by calls and total time.
2. Keep queries that run thousands of times an hour and read two to five short columns.
3. EXPLAIN each one. An Index Scan or a SQL Server Key Lookup over many rows marks a candidate.
4. After the build confirm the plan and Heap Fetches near zero. Drop any index whose key is now a prefix of the new one.

- **Good Candidate**: A list page or badge count or lookup that reads a few narrow columns many times a minute.
- **Poor Candidate**: A daily report or SELECT star or a query needing long text or JSON or columns rewritten on every write.

---

## 10. A Real Story: The Home Screen in the Ganesh Festival

Thane sits between Mumbai and the Yeoor hills and its auto rickshaws run on every road from Kopri to Ghodbunder.

Ninad Gharat grew up in Naupada where his father drove an auto for thirty years. His startup runs an auto booking app for about 14,000 drivers with about 1.8 lakh rides a day. Developer Manasi Ranade runs the backend on PostgreSQL 17 on a server with 32 GB of memory.

By August 2026 the rides table held about 9 crore rows in 96 GB because each row kept route points and a fare breakdown. Each ride row changed about four times from booking to rating. Every home screen open ran the My rides query with LIMIT 20 on `(rider_id, ended_at)`.

During the Ganesh festival in September evening opens climbed to about 70 a second. A rider's last 20 rides sat on months of table pages that were not in memory. EXPLAIN with BUFFERS showed 19 table pages read from disk per call. Home screen p95 reached 2.4 seconds and riders waved at passing autos instead.

![Cold table pages at the festival peak and the Heap Fetches that remained until autovacuum was tuned](../images/covering-index/story.png)

*Two fixes were needed and the second was not an index.*

Ninad wanted to double the server before immersion day. Manasi asked for one night first.

> 💡 **Step by Step**
> 
> - pg_stat_statements put the My rides query first by total time.
> - She built `rides_rider_list` CONCURRENTLY with `INCLUDE (pickup_area, drop_area, fare_paise)`. It took 6 GB beside 2.9 GB for the old index.
> - The plan switched to Index Only Scan but a rider who travelled twice a week still showed Heap Fetches: 7.
> - pg_stat_user_tables showed the last autovacuum 22 days earlier with about 1.6 crore dead rows. At 0.2 this table waited for 1.8 crore.
> - She set both scale factors on rides to 0.002 so a vacuum starts after about 1.8 lakh changes or roughly every six hours. That night she ran VACUUM (VERBOSE) rides.
> - She kept rating out of the index so ratings that arrive after the ride can stay HOT updates.
> - She dropped the old index because the new key starts with the same columns.

Heap Fetches fell to 0 for most riders and 1 or 2 for those who had travelled that day. Home screen p95 fell to 45 ms and peak disk reads fell from about 2,600 a second to about 400. Ninad kept the same server through immersion day.

---

## 11. Test Covering Indexes in SQLite

This demo loads 1,00,000 rides with a long route column. It compares plans and reads the bytecode to see which B trees each query opens.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");

db.exec(`CREATE TABLE rides (
  id          INTEGER PRIMARY KEY,
  rider_id    INTEGER NOT NULL,
  driver_id   INTEGER NOT NULL,
  ended_at    TEXT    NOT NULL,
  pickup_area TEXT    NOT NULL,
  drop_area   TEXT    NOT NULL,
  fare_paise  INTEGER NOT NULL,
  rating      INTEGER,
  route       TEXT    NOT NULL
) STRICT`);

const PICKUPS = ["Naupada", "Wagle Estate", "Kopri", "Majiwada", "Manpada", "Vartak Nagar", "Panchpakhadi"];
const DROPS = ["Thane Station", "Viviana Mall", "Hiranandani Estate", "Teen Hath Naka", "Kolshet", "Balkum"];
const START = Date.UTC(2026, 7, 1, 6, 0, 0);
const stamp = (i) => new Date(START + i * 26000).toISOString().slice(0, 19).replace("T", " ");
const routeOf = (i) => JSON.stringify({ meter: 1000 + (i % 900), points: Array.from({ length: 12 }, (_, k) => [19.18 + ((i + k) % 90) / 1000, 72.95 + ((i * 3 + k) % 90) / 1000]) });

const addRide = db.prepare("INSERT INTO rides VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
db.exec("BEGIN");
for (let i = 1; i <= 100000; i++) {
  addRide.run(i, 1 + ((i * 7919) % 4000), 1 + (i % 900), stamp(i), PICKUPS[i % 7], DROPS[Math.floor(i / 7) % 6], (26 + ((i * i) % 151)) * 100, i % 3 === 0 ? null : 1 + (i % 5), routeOf(i));
}
db.exec("COMMIT");

const plan = (sql, ...args) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all(...args).map((r) => r.detail).join(" then ");
const names = () => new Map(db.prepare("SELECT rootpage, name FROM sqlite_schema WHERE rootpage > 0").all().map((r) => [r.rootpage, r.name]));
const opens = (sql, ...args) => {
  const byRoot = names();
  const program = db.prepare(`EXPLAIN ${sql}`).all(...args);
  const trees = program.filter((r) => r.opcode === "OpenRead" || r.opcode === "OpenWrite").map((r) => byRoot.get(r.p2));
  const jumps = program.filter((r) => r.opcode === "DeferredSeek" || r.opcode === "SeekRowid").length;
  return { trees: trees.join(" and "), jumps: jumps ? "DeferredSeek on every row" : "no jump to the table" };
};
const size = (name) => {
  const s = db.prepare("SELECT count(*) AS pages, sum(CASE WHEN pagetype = 'leaf' THEN payload END) AS bytes, sum(CASE WHEN pagetype = 'leaf' THEN ncell END) AS entries FROM dbstat WHERE name = ?").get(name);
  return `${String(s.pages).padStart(5)} pages and ${Math.round(s.bytes / s.entries)} bytes per entry`;
};
const rupees = (paise) => `₹${new Intl.NumberFormat("en-IN", { minimumFractionDigits: 2 }).format(paise / 100)}`;
let reads = 0;
db.function("from_table", (x) => {
  reads++;
  return x;
});

const total = db.prepare("SELECT count(*) AS n, count(DISTINCT rider_id) AS riders FROM rides").get();
console.log(`${total.n} rides from ${total.riders} riders and rider 417 has ${db.prepare("SELECT count(*) AS n FROM rides WHERE rider_id = 417").get().n} of them`);

const month = "SELECT count(*) AS rides, sum(fare_paise) AS paise FROM rides WHERE rider_id = 417 AND ended_at >= '2026-08-16'";
console.log("\n1. The same query with a narrow index and then a wider one");
db.exec("CREATE INDEX rides_rider ON rides (rider_id, ended_at)");
console.log(`  (rider_id, ended_at)             ${plan(month)}`);
db.exec("CREATE INDEX rides_rider_fare ON rides (rider_id, ended_at, fare_paise)");
console.log(`  (rider_id, ended_at, fare_paise) ${plan(month)}`);
const answer = db.prepare(month).get();
console.log(`  answer from both: ${answer.rides} rides for ${rupees(answer.paise)}`);
db.exec("DROP INDEX rides_rider_fare");
console.log(`  id and ended_at with the narrow index: ${plan("SELECT id, ended_at FROM rides WHERE rider_id = 417")}`);

console.log("\n2. What each plan opens and how often it reaches the table");
let o = opens(month);
reads = 0;
db.prepare(month.replace("sum(fare_paise)", "sum(from_table(fare_paise))")).get();
console.log(`  narrow index opens ${o.trees} with ${o.jumps}`);
console.log(`    fare_paise lives only in the table so from_table ran ${reads} times for ${answer.rides} rows`);
db.exec("CREATE INDEX rides_rider_fare ON rides (rider_id, ended_at, fare_paise)");
db.exec("DROP INDEX rides_rider");
o = opens(month);
console.log(`  covering index opens ${o.trees} with ${o.jumps}`);
console.log("    the program never opens rides so no row of the table is read");

const list = "SELECT ended_at, pickup_area, drop_area, fare_paise FROM rides WHERE rider_id = ? ORDER BY ended_at DESC LIMIT 20";
db.exec("CREATE INDEX rides_rider ON rides (rider_id, ended_at)");
db.exec("CREATE INDEX rides_rider_list ON rides (rider_id, ended_at, pickup_area, drop_area, fare_paise)");
db.exec("CREATE INDEX rides_everything ON rides (rider_id, ended_at, driver_id, pickup_area, drop_area, fare_paise, rating, route)");
console.log("\n3. Pages from dbstat with 4 KB pages");
for (const name of ["rides", "rides_rider", "rides_rider_fare", "rides_rider_list", "rides_everything"]) console.log(`  ${name.padEnd(17)}${size(name)}`);
db.exec("DROP INDEX rides_everything");

console.log("\n4. The My rides list page");
console.log(`  first page: ${plan(list, 417)}`);
const first = db.prepare(list).all(417);
for (const r of first.slice(0, 3)) console.log(`    ${r.ended_at}  ${r.pickup_area.padEnd(13)} to ${r.drop_area.padEnd(19)} ${rupees(r.fare_paise)}`);
console.log(`    ... ${first.length} rows`);
const next = "SELECT ended_at, pickup_area, drop_area, fare_paise FROM rides WHERE rider_id = ? AND ended_at < ? ORDER BY ended_at DESC LIMIT 20";
console.log(`  second page: ${plan(next, 417, first.at(-1).ended_at)}`);
console.log(`    ${db.prepare(next).all(417, first.at(-1).ended_at).length} rows older than ${first.at(-1).ended_at}`);
const rated = "SELECT ended_at, pickup_area, drop_area, fare_paise, from_table(rating) FROM rides WHERE rider_id = 417 ORDER BY ended_at DESC LIMIT 20";
console.log(`  add rating: ${plan(rated)}`);
reads = 0;
db.prepare(rated).all();
console.log(`    from_table(rating) ran ${reads} times so the table was read for every row`);
console.log(`  SELECT *: ${plan("SELECT * FROM rides WHERE rider_id = 417 ORDER BY ended_at DESC LIMIT 20")}`);
db.exec("DROP INDEX rides_rider");
console.log(`  after DROP INDEX rides_rider the list still uses: ${plan(list, 417)}`);

console.log("\n5. SQLite has no INCLUDE");
try {
  db.exec("CREATE INDEX rides_rider_inc ON rides (rider_id, ended_at) INCLUDE (fare_paise)");
} catch (err) {
  console.log(`  CREATE INDEX ... INCLUDE (fare_paise): ${err.message}`);
}

console.log("\n6. B trees an UPDATE must rewrite");
for (const col of ["rating", "pickup_area", "fare_paise"]) console.log(`  SET ${col.padEnd(11)} opens ${opens(`UPDATE rides SET ${col} = ${col} WHERE id = 7`).trees}`);
```

Save the file as covering_index.mjs and run `node covering_index.mjs` in a terminal.

```plaintext
100000 rides from 4000 riders and rider 417 has 25 of them

1. The same query with a narrow index and then a wider one
  (rider_id, ended_at)             SEARCH rides USING INDEX rides_rider (rider_id=? AND ended_at>?)
  (rider_id, ended_at, fare_paise) SEARCH rides USING COVERING INDEX rides_rider_fare (rider_id=? AND ended_at>?)
  answer from both: 13 rides for ₹1,573.00
  id and ended_at with the narrow index: SEARCH rides USING COVERING INDEX rides_rider (rider_id=?)

2. What each plan opens and how often it reaches the table
  narrow index opens rides and rides_rider with DeferredSeek on every row
    fare_paise lives only in the table so from_table ran 13 times for 13 rows
  covering index opens rides_rider_fare with no jump to the table
    the program never opens rides so no row of the table is read

3. Pages from dbstat with 4 KB pages
  rides             8207 pages and 315 bytes per entry
  rides_rider        754 pages and 28 bytes per entry
  rides_rider_fare   828 pages and 31 bytes per entry
  rides_rider_list  1392 pages and 53 bytes per entry
  rides_everything  8327 pages and 318 bytes per entry

4. The My rides list page
  first page: SEARCH rides USING COVERING INDEX rides_rider_list (rider_id=?)
    2026-08-30 21:07:44  Kopri         to Hiranandani Estate  ₹170.00
    2026-08-29 16:14:24  Panchpakhadi  to Thane Station       ₹95.00
    2026-08-28 11:21:04  Majiwada      to Balkum              ₹100.00
    ... 20 rows
  second page: SEARCH rides USING COVERING INDEX rides_rider_list (rider_id=? AND ended_at<?)
    5 rows older than 2026-08-08 00:14:24
  add rating: SEARCH rides USING INDEX rides_rider (rider_id=?)
    from_table(rating) ran 20 times so the table was read for every row
  SELECT *: SEARCH rides USING INDEX rides_rider (rider_id=?)
  after DROP INDEX rides_rider the list still uses: SEARCH rides USING COVERING INDEX rides_rider_list (rider_id=?)

5. SQLite has no INCLUDE
  CREATE INDEX ... INCLUDE (fare_paise): near "INCLUDE": syntax error

6. B trees an UPDATE must rewrite
  SET rating      opens rides
  SET pickup_area opens rides and rides_rider_list
  SET fare_paise  opens rides and rides_rider_list and rides_rider_fare
```

Here is what each part of the code does.

1. **The insert loop.** Gives each of 4,000 riders 25 rides spread across the table.
2. **opens.** Reads EXPLAIN bytecode. OpenRead names each B tree opened and DeferredSeek is the jump from an index entry to its row.
3. **from_table.** Counts its own calls. Wrapped around a column that only the table holds it counts table reads.
4. **size.** Asks dbstat for pages and divides leaf payload by entries.
5. **Parts 4 and 6.** Run the list page and its keyset second page and then list what each UPDATE opens.

Notice that one added column turned USING INDEX into USING COVERING INDEX with the same answer. The everything index is larger than the table. Asking for rating sent all 20 rows back to the table.

Try these changes yourself.

1. Add `id DESC` to the ORDER BY of the list page and see whether SQLite needs a temp B tree.
2. Drop pickup_area from rides_rider_list and check which plan the list page gets.
3. Change fare_paise on 10,000 rides with and without rides_rider_list and compare the time taken.

---

## 12. Common Mistakes

These turn up in reviews of slow list pages.

- Writing SELECT star on a hot screen and expecting an index to cover it.
- Putting a column that changes on most writes into INCLUDE.
- Reading a covered plan and ignoring Heap Fetches.
- Keeping default autovacuum factors on a huge table with covered queries.
- Reading Using index condition in MySQL as a covered query.

---

## 13. Interview Questions

Expect these in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is a covering index? | An index holding every column a query uses so the table is not read. |
| Key column or INCLUDE column? | Key columns are sorted and searchable and count for UNIQUE. INCLUDE columns sit only in leaf entries. |
| Is `UNIQUE (email) INCLUDE (name)` unique on the pair? | No. Only email is checked. |
| Why can an InnoDB index on one column cover `SELECT id`? | Every secondary entry carries the primary key. |
| What do Heap Fetches mean in a PostgreSQL plan? | Table visits for pages not marked all visible. VACUUM brings them down. |
| Why not cover every query? | Wide indexes need more pages and memory and slow every write to their columns. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A covered query finds every column in one index and never reads the table.
- Build it with extra key columns anywhere or with INCLUDE in PostgreSQL and SQL Server.
- INCLUDE columns live only in leaves and are never sorted or searched or checked for UNIQUE.
- InnoDB entries carry the primary key and EXPLAIN says Using index.
- PostgreSQL skips the table only on all visible pages so tune autovacuum on big tables.
- Cover hot list pages with short columns and never SELECT star.

The next lesson **GIN Index** indexes every key and element inside JSON documents and arrays.
