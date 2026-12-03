# What is Indexing?

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/what-is-indexing

On a small table a database can read every row and keep the ones that match. That stops working when a table holds crores of rows and hundreds of people want a few of them at once. An index is a separate structure that keeps chosen columns in sorted order with a pointer back to each row. The database uses it to jump straight to the matches.

![No index means 1 lakh checks to find 80 rows. An index jumps to worker 417 and reads only those 80](../images/what-is-indexing/overview.png)

*Same answer with very different work.*

This lesson covers what an index stores and why lookups are fast. It weighs the costs and shows which columns deserve one and which commands manage them. An incense stick maker in Betul shows a missing index and a useless one. The demo counts the rows SQLite checks and a map of this module closes the lesson.

---

## 1. Understanding the Words

These words come up in every indexing discussion.

| Term | Meaning |
|---|---|
| Index | A separate sorted structure of key values with a pointer for every row |
| Row pointer | What an index entry holds to reach the full row |
| Full table scan | Reading and testing every row. PostgreSQL prints Seq Scan and SQLite prints SCAN |
| Index lookup | Finding keys in the index and fetching only those rows. SQLite prints SEARCH |
| Selectivity | How small a share of rows one value matches |
| Index maintenance | The work each write does to keep every index correct |

> 💡 **Think of It Like This**
> 
> Think about a sub registrar office. Every property deed is copied into a bound volume in the order it arrives.
> 
> A buyer wants every deed for survey number 112 of one village. Reading every volume would take the clerk weeks. So the office keeps index registers sorted by village and survey number with a volume and page on each line. The Registration Act of 1908 asks for them and in Maharashtra buyers still ask for an Index II extract by name.
> 
> Each new deed is copied into a volume and written again into every register. A register sorted by deed type would be useless because sale deeds fill almost every page. A register nobody opens still gets a line for each deed.
> 
> **The volumes are the table and reading all of them is a full table scan. A register is an index and the volume and page form the row pointer. Writing each deed into every register is index maintenance. The deed type register is an index on a low selectivity column and the register nobody opens is an unused index.**

---

## 2. What an Index Actually Stores

An index is not a copy of the table. It holds only the key columns and a row pointer for each entry.

![Row ids 1 to 5 hold worker ids in arrival order while the index lists the same worker ids sorted with a row id each](../images/what-is-indexing/structure.png)

*Sorted keys that point back at the rows.*

Two deliveries by worker 417 sit side by side in the index even when they are far apart in the table. You never name an index in a query because the planner picks it from the WHERE clause.

```sql
CREATE INDEX idx_deliveries_worker_id ON deliveries (worker_id);

SELECT SUM(kg) FROM deliveries WHERE worker_id = 417;
```

SQLite points with the rowid and PostgreSQL with a page and slot number. MySQL InnoDB points with the primary key and the next two lessons explain why.

---

## 3. Full Table Scan Versus Index Lookup

The demo table holds 1 lakh deliveries from 1,250 workers with exactly 80 each.

| Plan | What SQLite Prints | Rows Checked | Rows Returned |
|---|---|---|---|
| Full table scan | SCAN deliveries | 100000 | 80 |
| Index lookup | SEARCH deliveries USING INDEX | 80 | 80 |

The scan tests 1,250 rows for every one it keeps. The lookup is fast because of sorted order. Finding one key among 1 lakh sorted keys takes about 17 halvings since each guess discards half of what is left. Real indexes are B trees whose pages hold hundreds of keys each so three or four page reads reach any key among millions. The B Tree Index lesson opens that structure up.

A scan still wins on tiny tables and when a query wants a large share of the rows.

---

## 4. What Every Index Costs

Reads get faster and every write pays.

![One INSERT stores the row in the deliveries table and adds an entry to the worker_id and status and point indexes](../images/what-is-indexing/write-cost.png)

*One write for the table and one more for each index.*

- **INSERT and DELETE** add or remove an entry in every index on the table.
- **UPDATE** of an indexed column moves its entry to another sorted place.
- **Storage.** In the demo one integer index takes 260 pages beside a 939 page table. Five indexes take 1,692 pages.
- **Memory.** Index pages compete with table pages for the buffer pool.

PostgreSQL makes a HOT update that touches no index when no indexed column changes and the page has room. Change an indexed column and every index on the table gets an entry for the fresh row version.

> **Golden Rule**
> 
> Add an index only for a query you can name. Each one adds work to every INSERT and DELETE on its table.

---

## 5. Which Columns Deserve an Index

Index the columns that frequent queries search by. Three parts of a query point to them.

```sql
SELECT kg FROM deliveries WHERE worker_id = 417;

SELECT w.mobile, d.kg
FROM deliveries d
JOIN workers w ON w.id = d.worker_id
WHERE d.point_code = 'P33';

SELECT id, kg FROM deliveries
WHERE worker_id = 417
ORDER BY delivered_on DESC
LIMIT 5;
```

- **WHERE.** Equality and range filters come first.
- **JOIN.** The Joins lesson showed a nested loop probing the inner table once per outer row. Without an index each probe scans that table.
- **ORDER BY.** An index in the right order lets the database stop at the LIMIT. Without one SQLite prints `USE TEMP B-TREE FOR ORDER BY` and sorts every match. The Composite Index lesson serves filter and sort with one index.

Foreign keys need a decision of their own. PostgreSQL and SQLite never index the child column while MySQL InnoDB does. The Foreign Keys lesson showed a missing one turning parent deletes into scans and the story below shows it slowing reads.

A primary key and a UNIQUE constraint must reject duplicates fast so the database builds an index for each.

```sql
CREATE TABLE workers (
  id     bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mobile text   NOT NULL UNIQUE
);

SELECT indexname FROM pg_indexes WHERE tablename = 'workers';

 workers_pkey
 workers_mobile_key
```

- **Primary Key**: Indexed automatically as workers_pkey.
- **UNIQUE Constraint**: Indexed automatically as workers_mobile_key.
- **Foreign Key**: Not indexed in PostgreSQL or SQLite. You decide.
- **Filter and Sort Columns**: Bare until you run CREATE INDEX.

A second index on a column that a key already covers doubles the write cost and helps no query.

---

## 6. Selectivity Decides Whether an Index Helps

The Cardinality lesson defined selectivity. Here is why it decides whether an index gets used.

![worker_id has 1,250 values with 80 rows each. point_code has 48 values with about 2,084 rows each. status has 2 values with 50,000 rows each](../images/what-is-indexing/selectivity.png)

*Rows per value is the number to watch.*

Each index match costs a jump to some random table page while a scan reads pages in order. A value matching a few rows keeps the jumps cheap. A value matching half the table makes the scan cheaper and the planner skips the index. Status and gender and yes or no flags are the usual traps.

```plaintext
EXPLAIN SELECT SUM(kg) FROM deliveries WHERE status = 'paid';

 Aggregate
   ->  Seq Scan on deliveries
         Filter: (status = 'paid'::text)
```

PostgreSQL keeps the most common values of each column with their share. It knows paid covers 96 percent and scans even with an index on status. SQLite only knew the average and used the index in the demo yet still checked 96000 rows against 100000. Module 8 reads such plans properly.

The rare weighed value at 4 percent suits an index well and the Partial Index lesson indexes just those rows.

---

## 7. Over Indexing and Unused Indexes

A missing index shows up as a slow screen. An extra one raises no error and taxes every write.

- **Just in case indexes** on every column of a new table.
- **Duplicates** such as worker_id beside another index that starts with worker_id.
- **Leftovers** from removed screens and reports.

PostgreSQL counts scans per index. This query lists indexes never scanned since the last statistics reset.

```sql
SELECT s.relname      AS table_name,
       s.indexrelname AS index_name,
       pg_size_pretty(pg_relation_size(s.indexrelid)) AS size
FROM pg_stat_user_indexes s
JOIN pg_index i ON i.indexrelid = s.indexrelid
WHERE s.idx_scan = 0
  AND NOT i.indisunique
ORDER BY pg_relation_size(s.indexrelid) DESC;
```

Unique indexes are skipped because they guard data even with zero scans. Check every replica and wait a full business cycle before you trust a zero. MySQL shows a similar list in `sys.schema_unused_indexes`.

---

## 8. CREATE INDEX and DROP INDEX

Name each index with the idx_ pattern from the Naming Conventions lesson.

```sql
CREATE INDEX idx_deliveries_worker_id ON deliveries (worker_id);
CREATE INDEX IF NOT EXISTS idx_deliveries_delivered_on ON deliveries (delivered_on);

DROP INDEX idx_deliveries_status;
DROP INDEX IF EXISTS idx_deliveries_kg;

DROP INDEX idx_deliveries_status ON deliveries;

CREATE INDEX CONCURRENTLY idx_deliveries_worker_id ON deliveries (worker_id);
DROP INDEX CONCURRENTLY idx_deliveries_status;
```

- MySQL names the table when it drops an index as in the fifth statement.
- A plain CREATE INDEX in PostgreSQL blocks writes until the build ends.
- `CREATE INDEX CONCURRENTLY` keeps writes flowing but runs longer and cannot sit in a transaction. The DDL lesson listed the locks.

---

## 9. A Map of This Module

Module 7 takes one kind of index per lesson and Module 8 reads query plans in depth.

| Lesson | In One Line |
|---|---|
| Clustered Index | The table itself is stored in key order |
| Non Clustered Index | A structure beside the table pointing at rows |
| B Tree Index | The balanced tree behind most indexes |
| Hash Index | Fast equality lookups with no ordering |
| Composite Index | Several columns in one index where order matters |
| Unique Index | An index that also refuses duplicate keys |
| Partial Index | Only the rows a WHERE clause picks |
| Expression Index | A computed value such as lower(email) |
| Covering Index | Every column a query needs so the table is skipped |
| GIN Index | Arrays and JSONB and full text search |
| GiST Index | Ranges and shapes and nearest neighbours |
| BRIN Index | Tiny block range summaries for huge ordered tables |
| Trigram Index | Three letter pieces for LIKE and fuzzy matching |

---

## 10. A Real Story: The Saturday Evening Spinner

Betul sits in the Satpura hills of Madhya Pradesh and its forests grow plenty of bamboo.

An incense stick maker there supplies unscented sticks to fragrance companies. About 7,200 women in nearby villages roll sticks at home and bring them to 48 collection points where a tablet records each weight. Owner Sarita Raghuwanshi pays every Saturday at 5 PM. Developer Prakhar Uikey built the app on Node.js and PostgreSQL where each woman sees her kilos and pay.

The deliveries table grew by 28,800 rows a week. By the fourth year it held 60 lakh rows with about 830 per woman. The weekly screen ran this query three times with different dates.

```sql
SELECT COALESCE(SUM(kg), 0) AS kg, COUNT(*) AS deliveries
FROM deliveries
WHERE worker_id = $1
  AND status = 'paid'
  AND delivered_on >= $2;
```

worker_id was a foreign key nobody had indexed so every call read the full table. One call took 0.9 seconds on a quiet database.

One Saturday in October about 5,000 women opened the app within half an hour of pay. Four CPUs could not keep up with three scans per screen. Screens spun for 30 seconds and refresh taps added more scans. Supervisors took 600 calls that evening.

![5,000 women open the app at pay time and three scans per screen leave it spinning until a new index brings queries to 3 ms](../images/what-is-indexing/story.png)

*Pay day turned a missing index into an outage.*

Prakhar spent Sunday on the fix.

> 💡 **Step by Step**
> 
> - He first indexed status because the query filtered on it. Nothing changed since 96 percent of rows were paid and PostgreSQL kept its Seq Scan.
> - EXPLAIN ANALYZE showed the filter discarding 59,99,996 rows to keep 4.
> - He built the worker_id index with CREATE INDEX CONCURRENTLY while tablets kept saving.
> - The query now read about 830 rows through it and took 3 ms.
> - To feel safe he also indexed point_id and delivered_on and kg.
> - A month later pg_stat_user_indexes showed zero scans for status and kg and point_id.
> - He dropped those three so the weekly pay run that marks 28,800 rows paid stopped feeding indexes nobody read.

The next Saturday every screen loaded in under a second. Sarita added one rule that each new index must name the query it serves.

---

## 11. Count the Rows SQLite Reads

This demo rebuilds the story tables in memory with 1 lakh deliveries. It counts the rows each query checks and lists what each write changes.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
db.exec(`
CREATE TABLE points (
  code   TEXT PRIMARY KEY,
  area   TEXT NOT NULL
);
CREATE TABLE workers (
  id     INTEGER PRIMARY KEY,
  mobile TEXT NOT NULL UNIQUE
);
CREATE TABLE deliveries (
  id           INTEGER PRIMARY KEY,
  worker_id    INTEGER NOT NULL REFERENCES workers (id),
  point_code   TEXT    NOT NULL REFERENCES points (code),
  kg           REAL    NOT NULL,
  status       TEXT    NOT NULL,
  delivered_on TEXT    NOT NULL
)`);

const AREAS = ["Betul", "Multai", "Amla", "Sarni", "Bhainsdehi", "Athner", "Chicholi", "Shahpur"];
const WORKERS = 1250;
const ROWS = 100000;
const pointOf = (w) => `P${String(((w - 1) % 48) + 1).padStart(2, "0")}`;
const dayOf = (i) => new Date(Date.UTC(2022, 10, 14) + Math.floor(i / 69) * 86400000).toISOString().slice(0, 10);

db.exec("BEGIN");
const addPoint = db.prepare("INSERT INTO points VALUES (?, ?)");
for (let p = 1; p <= 48; p++) addPoint.run(pointOf(p), AREAS[(p - 1) % AREAS.length]);
const addWorker = db.prepare("INSERT INTO workers VALUES (?, ?)");
for (let w = 1; w <= WORKERS; w++) addWorker.run(w, `98${26000000 + w * 37}`);
const addDelivery = db.prepare(
  "INSERT INTO deliveries (worker_id, point_code, kg, status, delivered_on) VALUES (?, ?, ?, ?, ?)",
);
for (let i = 0; i < ROWS; i++) {
  const w = ((i * 389) % WORKERS) + 1;
  addDelivery.run(w, pointOf(w), 1.5 + ((i * 7) % 8) * 0.25, i < 96000 ? "paid" : "weighed", dayOf(i));
}
db.exec("COMMIT");

let checked = 0;
db.function("seen", (id) => {
  checked += 1;
  return id;
});

const measure = (where) => {
  const sql = `SELECT COUNT(*) AS n, ROUND(SUM(kg), 2) AS kg FROM deliveries WHERE seen(id) AND ${where}`;
  const plan = db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
  checked = 0;
  const row = db.prepare(sql).get();
  return { plan, checked, answer: `${row.n} deliveries and ${row.kg} kg` };
};

const show = (where) => {
  const m = measure(where);
  console.log(`  plan: ${m.plan}`);
  console.log(`  rows checked: ${m.checked}`);
  console.log(`  answer: ${m.answer}`);
};

const pages = (name) => db.prepare("SELECT COUNT(*) AS n FROM dbstat WHERE name = ?").get(name).n;

const indexNames = () =>
  db.prepare("SELECT name FROM sqlite_schema WHERE type = 'index' AND tbl_name = 'deliveries' ORDER BY name").all().map((r) => r.name);

const written = (sql) => {
  const roots = new Map(db.prepare("SELECT rootpage, name FROM sqlite_schema WHERE rootpage > 0").all().map((r) => [r.rootpage, r.name]));
  const ops = db.prepare(`EXPLAIN ${sql}`).all();
  const cursors = new Map(ops.filter((o) => o.opcode === "OpenWrite").map((o) => [o.p1, roots.get(o.p2)]));
  const names = ops.filter((o) => /^(Idx)?(Insert|Delete)$/.test(o.opcode)).map((o) => cursors.get(o.p1));
  return [...new Set(names)].sort();
};

const NEW_ROW = "INSERT INTO deliveries (worker_id, point_code, kg, status, delivered_on) VALUES (417, 'P33', 2.5, 'weighed', '2026-11-03')";

console.log("1. Indexes the database built on its own");
for (const table of ["points", "workers", "deliveries"]) {
  const list = db.prepare(`PRAGMA index_list('${table}')`).all();
  const keys = db.prepare(`PRAGMA foreign_key_list('${table}')`).all().length;
  const text = list.map((r) => `${r.name} from ${r.origin === "pk" ? "PRIMARY KEY" : "UNIQUE"}`).join(", ");
  console.log(`  ${table}: ${text || `none even with ${keys} foreign keys`}`);
}

console.log("");
console.log("2. Total for worker 417 with no index on worker_id");
show("worker_id = 417");

db.exec("CREATE INDEX idx_deliveries_worker_id ON deliveries (worker_id)");
console.log("");
console.log("3. The same query after CREATE INDEX idx_deliveries_worker_id");
show("worker_id = 417");

console.log("");
console.log("4. Space taken in pages of 4 KB");
console.log(`  deliveries table: ${pages("deliveries")} pages`);
console.log(`  idx_deliveries_worker_id: ${pages("idx_deliveries_worker_id")} pages`);

console.log("");
console.log("5. Structures each write must change");
console.log(`  INSERT one delivery: ${written(NEW_ROW).join(", ")}`);
console.log(`  UPDATE kg of one row: ${written("UPDATE deliveries SET kg = 3 WHERE id = 5").join(", ")}`);
console.log(`  DELETE one row: ${written("DELETE FROM deliveries WHERE id = 5").join(", ")}`);

console.log("");
console.log("6. status = 'paid' before and after CREATE INDEX idx_deliveries_status");
const before = measure("status = 'paid'");
db.exec("CREATE INDEX idx_deliveries_status ON deliveries (status)");
const after = measure("status = 'paid'");
console.log(`  before: ${before.plan} and ${before.checked} rows checked`);
console.log(`  after: ${after.plan} and ${after.checked} rows checked`);
console.log(`  answer both times: ${after.answer}`);

db.exec("ANALYZE");
console.log("");
console.log("7. What ANALYZE wrote down as total rows and rows per value");
for (const r of db.prepare("SELECT idx, stat FROM sqlite_stat1 WHERE tbl = 'deliveries' ORDER BY idx DESC").all()) {
  console.log(`  ${r.idx}: ${r.stat}`);
}

for (const col of ["point_code", "kg", "delivered_on"]) db.exec(`CREATE INDEX idx_deliveries_${col} ON deliveries (${col})`);
db.exec("ANALYZE");
console.log("");
console.log("8. Three more indexes added just in case");
console.log(`  INSERT one delivery now changes ${written(NEW_ROW).length} structures`);
const indexPages = indexNames().reduce((sum, name) => sum + pages(name), 0);
console.log(`  ${indexNames().length} indexes take ${indexPages} pages next to a table of ${pages("deliveries")} pages`);

const APP_QUERIES = [
  ["worker week total", "SELECT SUM(kg) FROM deliveries WHERE worker_id = 417 AND delivered_on >= '2026-10-27'"],
  ["point day sheet", "SELECT SUM(kg) FROM deliveries WHERE point_code = 'P33' AND delivered_on = '2026-11-02'"],
  ["weekly pay run", "UPDATE deliveries SET status = 'paid' WHERE delivered_on BETWEEN '2026-10-27' AND '2026-11-02'"],
];
const used = new Set();
for (const [label, sql] of APP_QUERIES) {
  const detail = db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
  const name = detail.match(/USING (?:COVERING )?INDEX (\w+)/)?.[1] ?? "no index";
  used.add(name);
  console.log(`  ${label} uses ${name}`);
}
const unused = indexNames().filter((name) => !used.has(name));
console.log(`  never used: ${unused.join(", ")}`);

for (const name of unused) db.exec(`DROP INDEX ${name}`);
console.log("");
console.log("9. After DROP INDEX on the unused ones");
console.log(`  INSERT one delivery: ${written(NEW_ROW).join(", ")}`);
console.log(`  worker 417 still checks ${measure("worker_id = 417").checked} rows`);
```

Save the file as what_is_indexing.mjs and run `node what_is_indexing.mjs` in a terminal.

```plaintext
1. Indexes the database built on its own
  points: sqlite_autoindex_points_1 from PRIMARY KEY
  workers: sqlite_autoindex_workers_1 from UNIQUE
  deliveries: none even with 2 foreign keys

2. Total for worker 417 with no index on worker_id
  plan: SCAN deliveries
  rows checked: 100000
  answer: 80 deliveries and 180 kg

3. The same query after CREATE INDEX idx_deliveries_worker_id
  plan: SEARCH deliveries USING INDEX idx_deliveries_worker_id (worker_id=?)
  rows checked: 80
  answer: 80 deliveries and 180 kg

4. Space taken in pages of 4 KB
  deliveries table: 939 pages
  idx_deliveries_worker_id: 260 pages

5. Structures each write must change
  INSERT one delivery: deliveries, idx_deliveries_worker_id
  UPDATE kg of one row: deliveries
  DELETE one row: deliveries, idx_deliveries_worker_id

6. status = 'paid' before and after CREATE INDEX idx_deliveries_status
  before: SCAN deliveries and 100000 rows checked
  after: SEARCH deliveries USING INDEX idx_deliveries_status (status=?) and 96000 rows checked
  answer both times: 96000 deliveries and 228000 kg

7. What ANALYZE wrote down as total rows and rows per value
  idx_deliveries_worker_id: 100000 80
  idx_deliveries_status: 100000 50000

8. Three more indexes added just in case
  INSERT one delivery now changes 6 structures
  5 indexes take 1692 pages next to a table of 939 pages
  worker week total uses idx_deliveries_worker_id
  point day sheet uses idx_deliveries_delivered_on
  weekly pay run uses idx_deliveries_delivered_on
  never used: idx_deliveries_kg, idx_deliveries_point_code, idx_deliveries_status

9. After DROP INDEX on the unused ones
  INSERT one delivery: deliveries, idx_deliveries_delivered_on, idx_deliveries_worker_id
  worker 417 still checks 80 rows
```

Here is what each part of the code does.

1. **The tables.** points has a text primary key and workers a UNIQUE mobile. deliveries starts with two foreign keys and no index.
2. **The loop.** Arithmetic gives each worker exactly 80 rows and leaves the last 4,000 weighed.
3. **seen.** A JavaScript function SQLite calls for every row the WHERE clause tests. It returns the id unchanged and bumps a counter.
4. **measure.** Reads the plan with EXPLAIN QUERY PLAN and then runs the query.
5. **pages.** Counts 4 KB pages per table or index through the dbstat virtual table.
6. **written.** Runs EXPLAIN on a write without running it and lists every table and index the bytecode would change.
7. **APP_QUERIES.** The three real app queries. Indexes none of them use get dropped.

Part 3 checks 80 rows where part 2 checked 100000 for the same 180 kg. Part 6 saves only 4000 checks and in part 8 five indexes outgrow the table.

Try these changes yourself.

1. Query status = 'weighed' instead of paid and compare the rows checked.
2. Index worker_id and delivered_on together and read the plan for the week query.
3. Raise the row count to 5 lakh and compare 5 lakh scan checks with 400 lookup checks.

---

## 12. Common Mistakes

These show up in reviews and slow query logs.

- Assuming PostgreSQL indexes foreign key columns.
- Indexing every column of a new table up front.
- Indexing status or gender and expecting speed.
- Running a plain CREATE INDEX on a busy PostgreSQL table at peak hours.
- Wrapping an indexed column in a function such as lower(mobile) in WHERE so the index cannot serve it.

---

## 13. Interview Questions

Expect these in any backend or DBMS round.

| Question | Short Answer |
|---|---|
| What is an index? | A separate sorted structure of key values that points at rows. |
| What does an index cost? | Disk and memory plus extra work on every INSERT and DELETE and on updates to indexed columns. |
| Does PostgreSQL index foreign keys automatically? | No. Only the referenced side is indexed because it must be unique. |
| Why might the planner ignore an index on status? | A value matching a large share of rows is cheaper to read with one scan than with many random jumps. |
| How do you find unused indexes in PostgreSQL? | Look for idx_scan = 0 in pg_stat_user_indexes over a full business cycle and on every replica. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- An index keeps key values sorted with a pointer back to the rows.
- A scan tests every row while a lookup jumps to the matches.
- Every index costs disk and memory and work on each write.
- Index WHERE and JOIN and ORDER BY columns that real queries use. Keys and UNIQUE get one free but foreign keys do not.
- Low selectivity and unused indexes cost writes and save nothing.

The next lesson **Clustered Index** shows what changes when the table itself is stored in key order.
