# Query Execution Plan

*Database Design › Query Optimization*

Source: https://algorithmxlr8.io/database-design/query-execution-plan

SQL says what you want and never how to get it. PostgreSQL first builds a plan which is a tree of scans and joins and sorts. The planner keeps the cheapest tree by its estimate. EXPLAIN prints that tree and EXPLAIN ANALYZE runs it and adds what really happened. Module 7 kept pointing here for proof that an index helps.

![SQL goes through the parser to the planner which uses statistics and cost settings to pick a tree for the executor](../images/query-execution-plan/overview.png)

*The planner turns SQL into a tree using statistics and costs.*

This lesson covers cost estimates and reading plans and EXPLAIN ANALYZE with BUFFERS. It shows when each scan wins and why an index gets ignored. MySQL plans and a soybean buyer in Hingoli and a SQLite demo follow. Every PostgreSQL plan came from PostgreSQL 17.11 on 5,00,000 test arrivals.

---

## 1. Understanding the Words

These words appear in every plan you will read.

| Term | Meaning |
|---|---|
| Planner or optimizer | The part of the server that picks how a query runs |
| Plan node | One operator in the tree such as Seq Scan or Sort |
| Cost | An estimate in units where reading one page in order costs 1 |
| rows and width | Estimated rows returned and their average bytes |
| Selectivity | The fraction of rows a condition keeps |

> 💡 **Think of It Like This**
> 
> Think about a town postman who plans his round each morning from a register of houses per lane.
> 
> One speed post envelope sends him straight to that house. Three hundred letters for a colony get sorted in house order first. Leaflets for all mean walking every lane. Which houses got mail today comes from his signed slips without a walk.
> 
> He writes the plan on a sheet and the real times in the evening. A colony of 400 flats came up but the register still says 40 houses.
> 
> **The postman is the planner and the register is the statistics. One house is an Index Scan and sorted letters a bitmap scan. Every lane is a Seq Scan. The slips give an Index Only Scan and their signatures are the visibility map. The sheet is EXPLAIN and the evening notes EXPLAIN ANALYZE. Fixing the register is ANALYZE.**

---

## 2. How the Planner Prices a Plan

The planner never runs a query to compare plans. It estimates rows from statistics and turns rows and pages into cost.

```sql
SELECT relname, reltuples, relpages FROM pg_class WHERE relname = 'arrivals';
 relname  | reltuples | relpages
----------+-----------+----------
 arrivals |    500000 |     5118

SELECT attname, n_distinct, most_common_vals, most_common_freqs
FROM pg_stats WHERE tablename = 'arrivals' AND attname = 'status';
 attname | n_distinct |        most_common_vals        |           most_common_freqs
---------+------------+--------------------------------+---------------------------------------
 status  |          4 | {paid,graded,waiting,rejected} | {0.8505,0.09983333,0.040066667,0.0096}
```

pg_class holds the size of each table. pg_stats holds distinct counts and common values with their share plus a histogram for ranges. ANALYZE samples 300 rows per unit of `default_statistics_target` which starts at 100.

| Setting | Default | Meaning |
|---|---|---|
| seq_page_cost | 1 | Reading the next page in order |
| random_page_cost | 4 | Jumping to a page elsewhere. SSD servers often use 1.1 |
| cpu_tuple_cost | 0.01 | Handling one row |
| cpu_operator_cost | 0.0025 | Checking one condition on one row |

A filtered full scan of arrivals costs 5,118 pages times 1 plus 5,00,000 rows times 0.01 plus 5,00,000 checks times 0.0025. That gives 11,368 which is exactly what EXPLAIN printed. Leave these settings alone unless you can name why a plan is wrong.

---

## 3. Reading a Plan Tree

This query totals one week of soybean per centre and keeps the top five.

```sql
EXPLAIN
SELECT c.name, sum(a.quintals) AS total
FROM arrivals a JOIN centres c ON c.id = a.centre_id
WHERE a.arrived_on BETWEEN '2025-11-01' AND '2025-11-07'
GROUP BY c.name ORDER BY total DESC LIMIT 5;
```

```plaintext
 Limit  (cost=5653.36..5653.37 rows=5 width=41)
   ->  Sort  (cost=5653.36..5653.42 rows=25 width=41)
         Sort Key: (sum(a.quintals)) DESC
         ->  HashAggregate  (cost=5652.63..5652.95 rows=25 width=41)
               Group Key: c.name
               ->  Hash Join  (cost=106.13..5615.49 rows=7429 width=15)
                     Hash Cond: (a.centre_id = c.id)
                     ->  Bitmap Heap Scan on arrivals a  (cost=104.57..5591.12 rows=7429 width=10)
                           Recheck Cond: ((arrived_on >= '2025-11-01'::date) AND (arrived_on <= '2025-11-07'::date))
                           ->  Bitmap Index Scan on arrivals_date_idx  (cost=0.00..102.71 rows=7429 width=0)
                                 Index Cond: ((arrived_on >= '2025-11-01'::date) AND (arrived_on <= '2025-11-07'::date))
                     ->  Hash  (cost=1.25..1.25 rows=25 width=13)
                           ->  Seq Scan on centres c  (cost=0.00..1.25 rows=25 width=13)
```

Read it bottom up and inside out. The deepest lines run first and each arrow feeds rows to the node above it.

![Bitmap scans on arrivals and a Seq Scan on centres feed a Hash Join then HashAggregate then Sort then Limit](../images/query-execution-plan/tree.png)

*Rows flow upward from the leaves to the root.*

- **cost=5653.36..5653.37.** Startup then total. Sort starts late because it must read all its input first.
- **Costs add up.** A parent includes its children.
- **rows=7429 width=10.** The heap scan should return 7,429 rows of 10 bytes.
- **Detail lines.** Index Cond searches the index. Filter drops rows already read. Recheck Cond is checked on heap pages.

| Node | What It Does |
|---|---|
| Seq Scan | Reads every table page in order |
| Index Scan | Walks the index and fetches each match from the table |
| Index Only Scan | Answers from the index and skips pages marked all visible |
| Bitmap Index Scan with Bitmap Heap Scan | Collects row locations in a bitmap and reads pages in disk order |
| Sort | Orders rows in memory or on disk |
| Hash | Builds a hash table from its child for a Hash Join |
| Aggregate | Computes sum or count. HashAggregate uses a hash table and GroupAggregate needs sorted input |
| Limit | Stops pulling rows once it has enough |

Joins get one line each here. Nested Loop runs the inner side once per outer row. Hash Join hashes the smaller input and probes it with the other. Merge Join walks two sorted inputs side by side.

---

## 4. EXPLAIN Against EXPLAIN ANALYZE

Plain EXPLAIN only plans. EXPLAIN ANALYZE also runs the query and adds what happened.

```plaintext
EXPLAIN (ANALYZE, BUFFERS)
SELECT f.name, a.arrived_on, a.quintals
FROM farmers f JOIN arrivals a ON a.farmer_id = f.id
WHERE f.village = 'Village 42';

 Nested Loop  (cost=0.42..7333.59 rows=1662 width=22) (actual time=0.010..14.996 rows=1678 loops=1)
   ->  Seq Scan on farmers f  (cost=0.00..834.00 rows=133 width=16) (actual time=0.006..1.476 rows=134 loops=1)
         Filter: (village = 'Village 42'::text)
         Rows Removed by Filter: 39866
   ->  Index Scan using arrivals_farmer_idx on arrivals a  (cost=0.42..48.74 rows=13 width=14) (actual time=0.092..0.100 rows=13 loops=134)
         Index Cond: (farmer_id = f.id)
 Planning Time: 0.748 ms
 Execution Time: 15.047 ms
```

- **actual time=0.092..0.100.** Milliseconds to the first and last row for one run of the node.
- **rows=13 loops=134.** Actual rows and time are per loop averages. Multiply by loops so 13 times 134 gives about 1,742 rows.
- **Rows Removed by Filter.** Rows read and thrown away. Many beside a small result hint at a missing index.

EXPLAIN ANALYZE truly executes an UPDATE or DELETE. Wrap writes in a transaction you throw away.

```plaintext
BEGIN;
EXPLAIN (ANALYZE, BUFFERS) UPDATE arrivals SET status = 'graded' WHERE lot_code = 'HNG0004410';
 Update on arrivals  (cost=0.42..8.44 rows=0 width=0) (actual time=0.344..0.344 rows=0 loops=1)
   Buffers: shared hit=42 read=1 dirtied=1
   ->  Index Scan using arrivals_lot_idx on arrivals  (cost=0.42..8.44 rows=1 width=38) (actual time=0.013..0.013 rows=1 loops=1)
ROLLBACK;
```

> **Golden Rule**
> 
> Run EXPLAIN ANALYZE on a write only between BEGIN and ROLLBACK because it really changes the rows.

---

## 5. BUFFERS: Shared Hit and Read

BUFFERS counts the 8 kB pages each node touched. This query ran right after a restart and then again.

```plaintext
 Bitmap Heap Scan on arrivals  (actual time=1.565..2.142 rows=292 loops=1)
   Recheck Cond: ((arrived_on >= '2025-11-01'::date) AND (arrived_on <= '2025-11-07'::date) AND (centre_id = 7))
   Buffers: shared read=313
   ->  BitmapAnd  (actual time=1.538..1.539 rows=0 loops=1)
         ->  Bitmap Index Scan on arrivals_date_idx  (actual rows=7312 loops=1)
         ->  Bitmap Index Scan on arrivals_centre_idx  (actual rows=19997 loops=1)

 Second run:  Buffers: shared hit=313   Execution Time: 0.948 ms
```

A **shared hit** found the page in shared buffers. A **read** asked the operating system which may serve it from its file cache. Page counts stay steady while time jumps so judge a fix by buffers. BitmapAnd shows `rows=0` because it passes a bitmap.

---

## 6. Estimated Against Actual Rows

Every plan choice rests on row estimates. A gap of ten times or more between estimated and actual rows means stale or missing statistics. Here gate_import got 2,00,000 rows a moment before.

```plaintext
SELECT reltuples FROM pg_class WHERE relname = 'gate_import';     -1

 GroupAggregate  (cost=4409.28..4416.72 rows=300 width=19) (actual time=55.378..63.936 rows=300 loops=1)
   Buffers: shared hit=1670 read=334, temp read=345 written=346
   ->  Sort  (cost=4409.28..4410.76 rows=592 width=11) (actual time=55.346..59.827 rows=179936 loops=1)
         Sort Method: external merge  Disk: 2760kB
         ->  Hash Join  (cost=1234.00..4382.02 rows=592 width=11) (actual time=3.803..22.197 rows=179936 loops=1)
               ->  Seq Scan on gate_import g  (cost=0.00..3146.46 rows=592 width=4) (actual time=0.004..7.622 rows=179936 loops=1)
                     Filter: (status = 'waiting'::text)
 Execution Time: 64.420 ms

ANALYZE gate_import;

 HashAggregate  (cost=6773.96..6776.96 rows=300 width=19) (actual time=37.968..37.979 rows=300 loops=1)
   ->  Hash Join  (cost=1234.00..5873.69 rows=180053 width=11) (actual time=4.461..26.645 rows=179936 loops=1)
         ->  Seq Scan on gate_import g  (cost=0.00..4167.00 rows=180053 width=4) (actual time=0.009..8.843 rows=179936 loops=1)
 Execution Time: 38.037 ms
```

A reltuples of minus 1 means never analyzed. The planner assumed half a percent of rows match and expected 592 against a real 1,79,936. Its sort spilled 2.7 MB to disk. After ANALYZE the estimate was 1,80,053 and a HashAggregate took over. Parallel workers were off to keep it short.

Autovacuum analyzes only after enough rows change and wakes once a minute. It never touches temporary tables. Run ANALYZE yourself after a bulk load.

> **Golden Rule**
> 
> When estimated and actual rows differ by ten times fix the statistics before you rewrite the query.

---

## 7. The Four Scan Types

One index can give different scans by the share of rows expected.

![A handful of rows means an Index Scan and thousands a bitmap scan while a large share means a Seq Scan](../images/query-execution-plan/scans.png)

*The expected share of rows decides the scan.*

```plaintext
WHERE lot_code = 'HNG0004410'
 Index Scan using arrivals_lot_idx on arrivals  (cost=0.42..8.44 rows=1 width=48)

WHERE farmer_id = 1207 OR lot_code = 'HNG0004410'
 Bitmap Heap Scan on arrivals  (cost=8.96..62.97 rows=14 width=48)
   ->  BitmapOr  (cost=8.96..8.96 rows=14 width=0)
         ->  Bitmap Index Scan on arrivals_farmer_idx  (cost=0.00..4.52 rows=13 width=0)
         ->  Bitmap Index Scan on arrivals_lot_idx  (cost=0.00..4.43 rows=1 width=0)

WHERE status = 'paid'
 Seq Scan on arrivals  (cost=0.00..11368.00 rows=425250 width=48)

SELECT arrived_on, quintals FROM arrivals WHERE farmer_id = 1207 ORDER BY arrived_on DESC LIMIT 5
 Index Only Scan Backward using arrivals_farmer_date_idx on arrivals  (actual rows=5 loops=1)
   Heap Fetches: 0
```

- **Index Scan.** Best for very few rows since each costs a random read.
- **Bitmap scan.** Best for a medium share since each heap page is read once in disk order. BitmapAnd and BitmapOr combine two indexes. Farmer 1207 has 13 rows on scattered pages so even that used one.
- **Seq Scan.** Best for a large share. Reading 5,118 pages in order beats 4,25,250 random jumps.
- **Index Only Scan.** Every used column sits in the index. Pages not all visible still get visited.

The index was `(farmer_id, arrived_on) INCLUDE (quintals)`. After an UPDATE on every tenth row it showed Heap Fetches: 6 until VACUUM ran. Covering Index explained that map in depth.

---

## 8. Why the Planner Ignores Your Index

A skipped index usually means the query or the data does not fit it. Each case was checked on PostgreSQL 17.

![Low selectivity and a function and a numeric value against bigint and a leading wildcard and a tiny table all gave a Seq Scan](../images/query-execution-plan/ignored.png)

*Five queries that skipped a usable index.*

- **Low selectivity.** Paid is 85 percent of rows so a Seq Scan is right. Partial Index showed how to index only rare values.
- **A function on the column.** `lower(lot_code)` is not lot_code. Expression Index solved that.
- **Leading wildcard.** A B tree is sorted from the first character. Trigram Index solved that.
- **A small table.** centres fits in one page so reading it whole beats an index lookup.
- **A type mismatch.** Below mobile is text and id is bigint while farmer_id is an integer.

```plaintext
WHERE mobile = 9009561203
ERROR:  operator does not exist: text = bigint

WHERE id = 4410.0
 Seq Scan on arrivals  (cost=0.00..13127.00 rows=2500 width=48)
   Filter: ((id)::numeric = 4410.0)

WHERE farmer_id = 1207::bigint
 Bitmap Index Scan on arrivals_farmer_date_idx
   Index Cond: (farmer_id = '1207'::bigint)

WHERE id = '4410'
 Index Scan using arrivals_pkey on arrivals
   Index Cond: (id = '4410'::bigint)
```

PostgreSQL refuses text against a number outright. A numeric value against bigint casts every id to numeric so the index is useless. Integer sizes mix freely and a quoted literal takes the column type. Watch for a driver or ORM that sends a decimal for an id.

---

## 9. Plans in MySQL and SQLite

MySQL prints one row per table. These came from MySQL 8.4.11 on a copy of the schema with some columns trimmed.

```plaintext
EXPLAIN SELECT a.lot_code, c.name FROM arrivals a JOIN centres c ON c.id = a.centre_id WHERE a.farmer_id = 1207;
+-------+--------+---------------------+---------+-------------------+------+----------+-------+
| table | type   | key                 | key_len | ref               | rows | filtered | Extra |
+-------+--------+---------------------+---------+-------------------+------+----------+-------+
| a     | ref    | arrivals_farmer_idx | 4       | const             |    5 |   100.00 | NULL  |
| c     | eq_ref | PRIMARY             | 4       | mandi.a.centre_id |    1 |   100.00 | NULL  |
+-------+--------+---------------------+---------+-------------------+------+----------+-------+

EXPLAIN ANALYZE SELECT ...same query...
-> Nested loop inner join  (cost=3.5 rows=5) (actual time=0.0301..0.0317 rows=5 loops=1)
    -> Index lookup on a using arrivals_farmer_idx (farmer_id=1207)  (cost=1.75 rows=5) (actual time=0.0276..0.0284 rows=5 loops=1)
    -> Single-row index lookup on c using PRIMARY (id=a.centre_id)  (cost=0.27 rows=1) (actual time=433e-6..442e-6 rows=1 loops=5)
```

| type or Extra | Meaning in MySQL 8.4 |
|---|---|
| ALL | Full table scan |
| index | Reads the whole index |
| range | Index range such as BETWEEN two dates |
| ref | Index lookup that may match many rows |
| eq_ref | One row through a unique key per earlier row in a join |
| const | One row through a unique key read once at the start |
| Using index | Answered from the index alone |
| Using filesort | An extra sort for ORDER BY |
| Using temporary | A temporary table for GROUP BY with no index |

key names the chosen index and rows is the estimate. EXPLAIN ANALYZE arrived in MySQL 8.0.18. A VARCHAR mobile compared with a number gave type ALL and key NULL since MySQL turns each stored string into a number. SQLite prints EXPLAIN QUERY PLAN as SCAN and SEARCH lines.

Three tools help in production.

- **auto_explain.** Logs the plan of any statement slower than a threshold.
- **pg_stat_statements.** Totals time per query shape. Slow Query Optimization uses it.
- **Visual sites.** explain.depesz.com and explain.dalibo.com colour the slowest nodes.

---

## 10. A Real Story: The Night Job in Hingoli

Hingoli in the Marathwada region of Maharashtra grows soybean on most of its farms. October and November fill every buying centre with tractors.

Yashwant Kalyankar heads a farmer producer company with 40,000 members and 25 buying centres from Vasmat to Sengaon. Developer Sharvari Ghuge built its system on PostgreSQL 17. A nightly job loads all season weighbridge tickets into a fresh gate_import table and matches them to farmers. It then prints the next day grading list for each centre.

In peak week of 2025 the import reached 2 lakh tickets and the job ran past 6 AM instead of 1 AM. Managers opened gates with no grading list and farmers queued on the road.

![Two lakh tickets were queried with no statistics so the planner guessed 592 rows until ANALYZE and a covering index fixed the job](../images/query-execution-plan/story.png)

*One missing ANALYZE delayed 25 centres.*

Yashwant wanted the list ready by 5 AM.

> 💡 **Step by Step**
> 
> - Sharvari enabled auto_explain at 5 seconds for the job user and read the logged plans next morning.
> - The matching query estimated 592 rows and got 1,79,936. Its sort spilled to disk.
> - reltuples was minus 1 because the table was recreated nightly and queried within seconds.
> - She added `ANALYZE gate_import` after the load. Estimate and actual then agreed within 1 percent.
> - Farmer lot history used a bitmap scan and a Sort. A covering index on farmer_id and arrived_on with quintals made it index only.
> - The centre desk searched by `lower(lot_code)` and read every page. Codes are now saved in capitals.

The job now ends by 1:20 AM in peak week and lot history loads in under 2 ms.

---

## 11. Read SQLite Plans as a Tree

This demo loads 1,00,000 arrivals and prints EXPLAIN QUERY PLAN shapes as trees built from the id and parent columns. Then sqlite_stat1 keeps a stale plan alive.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");

let seed = 2207;
const rand = () => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return seed / 4294967296;
};
const fmt = (n) => n.toLocaleString("en-IN");

const CENTRES = ["Vasmat", "Kalamnuri", "Sengaon", "Aundha"];
const STATUS = ["paid", "graded", "waiting", "rejected"];
const ARRIVALS = 100000;
const FARMERS = 4000;

db.exec(`
  CREATE TABLE centres (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
  CREATE TABLE farmers (id INTEGER PRIMARY KEY, name TEXT NOT NULL, village TEXT NOT NULL, mobile TEXT NOT NULL);
  CREATE TABLE arrivals (
    id INTEGER PRIMARY KEY,
    farmer_id INTEGER NOT NULL REFERENCES farmers(id),
    centre_id INTEGER NOT NULL REFERENCES centres(id),
    arrived_on TEXT NOT NULL,
    status TEXT NOT NULL,
    quintals REAL NOT NULL,
    lot_code TEXT NOT NULL
  );
  CREATE TABLE gate_import (token TEXT NOT NULL, mobile TEXT NOT NULL, quintals REAL NOT NULL);
  CREATE INDEX arrivals_farmer ON arrivals (farmer_id);
  CREATE INDEX arrivals_lot ON arrivals (lot_code);
  CREATE INDEX farmers_mobile ON farmers (mobile);
`);

for (let id = 1; id <= 25; id++) db.prepare("INSERT INTO centres VALUES (?, ?)").run(id, id <= 4 ? CENTRES[id - 1] : `Centre ${id}`);
const putFarmer = db.prepare("INSERT INTO farmers VALUES (?, ?, ?, ?)");
const putArrival = db.prepare("INSERT INTO arrivals VALUES (?, ?, ?, ?, ?, ?, ?)");
const putGate = db.prepare("INSERT INTO gate_import VALUES (?, ?, ?)");
const mobileOf = (id) => String(9000000000 + id * 7919);
db.exec("BEGIN");
for (let id = 1; id <= FARMERS; id++) putFarmer.run(id, `Farmer ${id}`, `Village ${id % 120}`, mobileOf(id));
for (let id = 1; id <= ARRIVALS; id++) {
  const day = 1 + Math.floor(rand() * 30);
  const r = rand();
  const status = r < 0.85 ? "paid" : r < 0.95 ? "graded" : r < 0.99 ? "waiting" : "rejected";
  putArrival.run(id, 1 + Math.floor(rand() * FARMERS), 1 + Math.floor(rand() * 25), `2025-11-${String(day).padStart(2, "0")}`, status, Math.round((2 + rand() * 60) * 100) / 100, `HNG${String(id).padStart(7, "0")}`);
}
for (let i = 1; i <= 2000; i++) putGate.run(`T${i}`, mobileOf(1 + Math.floor(rand() * FARMERS)), 20);
db.exec("COMMIT");

const planRows = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all();
const tree = (rows) => {
  const kids = new Map();
  for (const r of rows) kids.set(r.parent, [...(kids.get(r.parent) ?? []), r]);
  const lines = ["QUERY PLAN"];
  const walk = (parent, pad) => {
    const list = kids.get(parent) ?? [];
    list.forEach((r, i) => {
      const last = i === list.length - 1;
      lines.push(`${pad}${last ? "`--" : "|--"}${r.detail}`);
      walk(r.id, pad + (last ? "   " : "|  "));
    });
  };
  walk(0, "");
  return lines.join("\n");
};
const show = (label, sql) => {
  console.log(`\n${label}`);
  console.log(`  ${sql.replace(/\s+/g, " ")}`);
  console.log(tree(planRows(sql)).replace(/^/gm, "  "));
};

console.log(`1. Loaded ${fmt(ARRIVALS)} arrivals and ${fmt(FARMERS)} farmers and 25 centres and 2,000 gate tokens`);

console.log("\n2. Five plan shapes");
show("a. Full scan", "SELECT count(*) FROM arrivals WHERE quintals > 50");
show("b. Index search", "SELECT * FROM arrivals WHERE farmer_id = 1207");
show("c. Temp B tree for ORDER BY", "SELECT arrived_on, quintals FROM arrivals WHERE farmer_id = 1207 ORDER BY arrived_on DESC");
db.exec("CREATE INDEX arrivals_farmer_day ON arrivals (farmer_id, arrived_on, quintals)");
show("d. Covering index after CREATE INDEX arrivals_farmer_day (farmer_id, arrived_on, quintals)", "SELECT arrived_on, quintals FROM arrivals WHERE farmer_id = 1207 ORDER BY arrived_on DESC");
db.exec("DROP INDEX farmers_mobile");
show("e. Automatic index after DROP INDEX farmers_mobile", "SELECT g.token, f.name FROM gate_import g JOIN farmers f ON f.mobile = g.mobile");

console.log("\n3. Where the index is lost and where SQLite keeps it");
const ignored = [
  ["Function on the column", "SELECT * FROM arrivals WHERE lower(lot_code) = 'hng0004410'"],
  ["Leading wildcard", "SELECT * FROM arrivals WHERE lot_code LIKE '%4410'"],
  ["Plain equality", "SELECT * FROM arrivals WHERE lot_code = 'HNG0004410'"],
  ["Text column against a number", "SELECT * FROM arrivals WHERE lot_code = 4410"],
  ["Integer column against text", "SELECT * FROM arrivals WHERE farmer_id = '1207'"],
];
for (const [label, sql] of ignored) {
  const detail = planRows(sql).map((r) => r.detail).join(" | ");
  console.log(`  ${label.padEnd(30)} ${detail}`);
}

console.log("\n4. Raw rows of EXPLAIN QUERY PLAN and the same rows as a tree");
const big = `SELECT f.village, SUM(a.quintals) AS total FROM arrivals a JOIN farmers f ON f.id = a.farmer_id
  WHERE a.centre_id IN (SELECT id FROM centres WHERE name LIKE 'Vasmat%') GROUP BY f.village ORDER BY total DESC LIMIT 5`;
const bigRows = planRows(big);
console.log("  id  parent  detail");
for (const r of bigRows) console.log(`  ${String(r.id).padStart(2)}  ${String(r.parent).padStart(6)}  ${r.detail}`);
console.log(tree(bigRows).replace(/^/gm, "  "));

console.log("\n5. sqlite_stat1 and a stale plan");
db.exec(`
  CREATE TABLE tokens (id INTEGER PRIMARY KEY, centre_id INTEGER NOT NULL, status TEXT NOT NULL);
  CREATE INDEX tokens_status ON tokens (status);
  CREATE INDEX tokens_centre ON tokens (centre_id);
`);
const putToken = db.prepare("INSERT INTO tokens VALUES (?, ?, ?)");
const load = (from, to, centreOf) => {
  db.exec("BEGIN");
  for (let id = from; id <= to; id++) putToken.run(id, centreOf(id), STATUS[id % 4]);
  db.exec("COMMIT");
};
const Q = "SELECT id FROM tokens WHERE status = 'waiting' AND centre_id = 7";
const hasStat = () => db.prepare("SELECT count(*) AS n FROM sqlite_schema WHERE name = 'sqlite_stat1'").get().n > 0;
const stat = () => !hasStat() ? "" : db.prepare("SELECT idx, stat FROM sqlite_stat1 WHERE tbl = 'tokens' ORDER BY idx").all().map((r) => `${r.idx} '${r.stat}'`).join("  ");
const step = (label) => {
  const detail = planRows(Q).map((r) => r.detail).join(" | ");
  console.log(`  ${label}`);
  console.log(`    plan  ${detail}`);
  console.log(`    stat  ${stat() || "no sqlite_stat1 table yet"}`);
};
const count = (where) => db.prepare(`SELECT count(*) AS n FROM tokens WHERE ${where}`).get().n;
console.log(`  query ${Q}`);
load(1, 2000, () => 7);
step("2,000 pilot tokens all at centre 7 and no ANALYZE yet");
db.exec("ANALYZE tokens");
step("After ANALYZE tokens on the pilot data");
load(2001, 100000, (id) => 1 + (id % 25));
step("98,000 more tokens across 25 centres and the old stats");
console.log(`    rows behind status = 'waiting' ${fmt(count("status = 'waiting'"))} and behind centre_id = 7 ${fmt(count("centre_id = 7"))}`);
db.exec("ANALYZE tokens");
step("After ANALYZE tokens again");
console.log(`    matching rows ${fmt(count("status = 'waiting' AND centre_id = 7"))}`);
```

Save the file as query_plan.mjs and run `node query_plan.mjs` in a terminal.

```plaintext
1. Loaded 1,00,000 arrivals and 4,000 farmers and 25 centres and 2,000 gate tokens

2. Five plan shapes

a. Full scan
  SELECT count(*) FROM arrivals WHERE quintals > 50
  QUERY PLAN
  `--SCAN arrivals

b. Index search
  SELECT * FROM arrivals WHERE farmer_id = 1207
  QUERY PLAN
  `--SEARCH arrivals USING INDEX arrivals_farmer (farmer_id=?)

c. Temp B tree for ORDER BY
  SELECT arrived_on, quintals FROM arrivals WHERE farmer_id = 1207 ORDER BY arrived_on DESC
  QUERY PLAN
  |--SEARCH arrivals USING INDEX arrivals_farmer (farmer_id=?)
  `--USE TEMP B-TREE FOR ORDER BY

d. Covering index after CREATE INDEX arrivals_farmer_day (farmer_id, arrived_on, quintals)
  SELECT arrived_on, quintals FROM arrivals WHERE farmer_id = 1207 ORDER BY arrived_on DESC
  QUERY PLAN
  `--SEARCH arrivals USING COVERING INDEX arrivals_farmer_day (farmer_id=?)

e. Automatic index after DROP INDEX farmers_mobile
  SELECT g.token, f.name FROM gate_import g JOIN farmers f ON f.mobile = g.mobile
  QUERY PLAN
  |--SCAN g
  `--SEARCH f USING AUTOMATIC COVERING INDEX (mobile=?)

3. Where the index is lost and where SQLite keeps it
  Function on the column         SCAN arrivals
  Leading wildcard               SCAN arrivals
  Plain equality                 SEARCH arrivals USING INDEX arrivals_lot (lot_code=?)
  Text column against a number   SEARCH arrivals USING INDEX arrivals_lot (lot_code=?)
  Integer column against text    SEARCH arrivals USING INDEX arrivals_farmer (farmer_id=?)

4. Raw rows of EXPLAIN QUERY PLAN and the same rows as a tree
  id  parent  detail
   9       0  SCAN a
  14       0  LIST SUBQUERY 1
  17      14  SCAN centres
  26      14  CREATE BLOOM FILTER
  34       0  SEARCH f USING INTEGER PRIMARY KEY (rowid=?)
  37       0  USE TEMP B-TREE FOR GROUP BY
  81       0  USE TEMP B-TREE FOR ORDER BY
  QUERY PLAN
  |--SCAN a
  |--LIST SUBQUERY 1
  |  |--SCAN centres
  |  `--CREATE BLOOM FILTER
  |--SEARCH f USING INTEGER PRIMARY KEY (rowid=?)
  |--USE TEMP B-TREE FOR GROUP BY
  `--USE TEMP B-TREE FOR ORDER BY

5. sqlite_stat1 and a stale plan
  query SELECT id FROM tokens WHERE status = 'waiting' AND centre_id = 7
  2,000 pilot tokens all at centre 7 and no ANALYZE yet
    plan  SEARCH tokens USING INDEX tokens_centre (centre_id=?)
    stat  no sqlite_stat1 table yet
  After ANALYZE tokens on the pilot data
    plan  SEARCH tokens USING INDEX tokens_status (status=?)
    stat  tokens_centre '2000 2000'  tokens_status '2000 500'
  98,000 more tokens across 25 centres and the old stats
    plan  SEARCH tokens USING INDEX tokens_status (status=?)
    stat  tokens_centre '2000 2000'  tokens_status '2000 500'
    rows behind status = 'waiting' 25,000 and behind centre_id = 7 5,920
  After ANALYZE tokens again
    plan  SEARCH tokens USING INDEX tokens_centre (centre_id=?)
    stat  tokens_centre '100000 4000'  tokens_status '100000 25000'
    matching rows 1,480
```

Here is what each part of the code does.

1. **The load.** Fills four tables from a fixed seed.
2. **tree.** Prints each plan row under the row its parent column names.
3. **The five shapes.** A temp B tree sorts until a covering index returns rows in order. Dropping farmers_mobile brings an automatic index.
4. **ignored.** A function and a leading wildcard and two type mixes.
5. **tokens.** ANALYZE on pilot data then 98,000 more rows and ANALYZE again.

SQLite builds a throwaway index when a join column has none. It converts the constant to the column type so text against a number kept the index. In section 5 stale stats said 2,000 rows per centre so SQLite read 25,000 rows instead of 5,920. Only ANALYZE or `PRAGMA optimize` refreshes them.

Try these changes yourself.

1. Add `status` to the covering index query and see the COVERING word vanish.
2. Print the tree for a UNION ALL of two queries and look at the nesting.
3. Replace the second ANALYZE with `PRAGMA optimize` and compare sqlite_stat1.

---

## 12. Common Mistakes

These show up often.

- Reading a plan from the top and blaming the root node.
- Forgetting to multiply actual rows and time by loops.
- Running EXPLAIN ANALYZE on a DELETE outside a transaction.
- Loading a table and querying it before ANALYZE.
- Forcing plans with `enable_seqscan = off` in production.
- Sending a decimal parameter for a bigint key.

---

## 13. Interview Questions

These come up in backend and database rounds.

| Question | Short Answer |
|---|---|
| How is EXPLAIN ANALYZE different from EXPLAIN? | It runs the query and adds actual time and rows and loops. |
| Why can a query skip a good index? | Low selectivity or a function or cast on the column or a leading wildcard or a tiny table. |
| When does PostgreSQL pick a bitmap scan? | For a medium share of rows or to combine indexes with BitmapAnd and BitmapOr. |
| Estimated 100 rows but actual 1 lakh. What do you check first? | Statistics. Run ANALYZE and compare again. |
| What does Using filesort mean in MySQL? | An extra sort step because no index gives the requested order. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A plan is a tree of operators read bottom up and inside out.
- cost shows startup then total while rows and width are estimates.
- ANALYZE in EXPLAIN runs the query so wrap writes in BEGIN and ROLLBACK.
- Multiply actuals by loops and a big estimate gap means stale statistics.
- Few rows use an Index Scan and a medium share a bitmap scan while most rows mean a Seq Scan.
- MySQL shows type and key and rows and Extra while SQLite shows SCAN and SEARCH.

The next lesson **Join Algorithms** opens the Nested Loop and Hash Join and Merge Join nodes you met here.
