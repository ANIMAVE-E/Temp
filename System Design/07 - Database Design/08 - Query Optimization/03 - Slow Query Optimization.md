# Slow Query Optimization

*Database Design › Query Optimization*

Source: https://algorithmxlr8.io/database-design/slow-query-optimization

Every production database has a few queries that eat most of its time. They are rarely the scary reports. More often they are small queries called thousands of times or one innocent filter that reads the whole table. This lesson turns plan reading into a routine you can repeat every week.

![Find with pg_stat_statements sorted by total time then reproduce with EXPLAIN ANALYZE BUFFERS then diagnose then fix the cheapest way and verify before the next query](../images/slow-query-optimization/overview.png)

*Five steps repeated one query at a time.*

This lesson covers finding and reproducing slow queries and their common causes. It sets the order in which to try fixes including index selection and timeouts. A tea leaf factory in Jalpaiguri and a SQLite demo follow. Every PostgreSQL output came from PostgreSQL 17.11 on 6,000 growers and 4,31,302 weighments.

---

## 1. Understanding the Words

These words come up in every tuning session.

| Term | Meaning |
|---|---|
| pg_stat_statements | A PostgreSQL extension that totals calls and time per query shape |
| Normalised query | Query text with literals replaced by $1 and $2 so similar calls group together |
| total_exec_time and mean_exec_time | Milliseconds for all calls of one shape and the average per call |
| Sargable | A condition the engine can answer through an index range |
| N+1 queries | One query for a list and then one more query per item in it |
| Keyset pagination | Paging with WHERE id greater than the last seen id instead of OFFSET |

> 💡 **Think of It Like This**
> 
> Think about a family that keeps a monthly expense notebook. At month end they wonder where the salary went.
> 
> The biggest single line is ₹1,800 for school shoes bought once. Then they group every canteen coffee under one heading no matter which canteen. It comes to ₹25 three times a day for 30 days. That is ₹2,250 and beats the shoes.
> 
> They cut cheap waste first with a monthly coupon book that covers every coffee in one purchase. Asking for a raise comes last.
> 
> **The notebook is pg_stat_statements. Coffee from any canteen under one heading is the normalised query. The number of cups is calls and ₹25 a cup is mean time while ₹2,250 is total time. The shoes are the big report with the highest mean. The coupon book is a batched query. Asking for a raise is tuning server settings.**

---

## 2. Step 1: Find the Slow Queries

Do not guess. Let the database tell you where its time goes. Add the library to postgresql.conf and restart once.

```sql
shared_preload_libraries = 'pg_stat_statements'

CREATE EXTENSION pg_stat_statements;
SELECT pg_stat_statements_reset();

SELECT calls,
       round(total_exec_time) AS total_ms,
       round(mean_exec_time::numeric, 2) AS mean_ms,
       rows,
       left(query, 58) AS query
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 5;

 calls | total_ms | mean_ms |  rows  |                           query
-------+----------+---------+--------+------------------------------------------------------------
    87 |      869 |    9.99 | 431302 | SELECT id, grower_id, weighed_at, kg FROM weighments ORDER
  6000 |      110 |    0.02 |   6000 | SELECT sum(kg) FROM weighments WHERE grower_id = $1 AND we
    12 |       82 |    6.81 |     12 | SELECT count(*), sum(kg) FROM weighments WHERE weighed_at:
     1 |       14 |   13.99 |      2 | SELECT grade, sum(kg) FROM weighments WHERE weighed_at >=
  6000 |       10 |    0.00 |   6000 | SELECT * FROM growers WHERE id = $1
```

This is one morning of app traffic replayed on a laptop with everything in memory. Column names were checked on PostgreSQL 17 where `rows` totals the rows returned by all calls.

![The passbook query runs 6,000 times at 0.02 ms each while the season report runs once at 14 ms and the deep OFFSET export tops the list](../images/slow-query-optimization/total.png)

*A tiny query called often can beat a big one.*

- **Sort by total time**: Shows where the server spends its day. A 5 ms query called ten lakh times beats one 10 second report.
- **Sort by mean time**: Shows the scariest single queries but hides the small ones that add up.

pg_stat_statements counts server time only. The passbook query looks cheap at 110 ms but 6,000 round trips sit on top of it. In PostgreSQL 17 an IN list of three constants and one of four became two separate entries while `= ANY($1)` with an array stayed one.

Two more tools catch single slow statements. `log_min_duration_statement = '250ms'` writes every statement slower than that to the server log. `auto_explain` loaded through `session_preload_libraries` with `auto_explain.log_min_duration` also logs the plan it used.

MySQL has the slow query log and digest tables. These lines follow the MySQL 8.4 manual.

```sql
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 0.5;
SET GLOBAL log_queries_not_using_indexes = 'ON';

SELECT DIGEST_TEXT, COUNT_STAR,
       ROUND(SUM_TIMER_WAIT / 1e12, 1) AS total_s,
       ROUND(AVG_TIMER_WAIT / 1e9, 2)  AS mean_ms,
       SUM_ROWS_EXAMINED, SUM_ROWS_SENT
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 5;
```

long_query_time is in seconds and defaults to 10. Timer columns are in picoseconds. The slow log records Rows_examined per statement and `mysqldumpslow` groups it by shape.

---

## 3. Step 2: Reproduce With Real Parameters

pg_stat_statements shows $1 where the value was. Plans depend on the value so take real ones from the slow log or the app log.

A grower with 69 rows and a centre with 18,000 rows can get different plans from one query text. Run EXPLAIN (ANALYZE, BUFFERS) with those values on production sized data. Query Execution Plan taught how to read it. Judge a fix by buffers because time changes with the cache.

---

## 4. Step 3: Diagnose Estimates and Predicates

Most slow plans come from a short list of causes.

![A gap between estimated and actual rows means statistics and many removed rows mean a missing index or a function on the column. Thousands of tiny calls mean N+1 and a skipping Index Scan means deep OFFSET while an OR Seq Scan means one side lacks an index](../images/slow-query-optimization/diagnose.png)

*Match what you see to the likely cause.*

**A non sargable date filter.** The dashboard cast a timestamp to a date so the index on weighed_at could not help.

```plaintext
SET max_parallel_workers_per_gather = 0;

WHERE weighed_at::date = '2025-06-29'
   ->  Seq Scan on weighments  (cost=0.00..10916.53 rows=2157 width=5) (actual time=19.067..19.414 rows=4837 loops=1)
         Filter: ((weighed_at)::date = '2025-06-29'::date)
         Rows Removed by Filter: 426465
         Buffers: shared hit=4447
 Execution Time: 19.613 ms

WHERE weighed_at >= '2025-06-29' AND weighed_at < '2025-06-30'
   ->  Index Scan using weighments_day_idx on weighments  (cost=0.42..156.47 rows=4432 width=5) (actual time=0.009..0.228 rows=4837 loops=1)
         Buffers: shared hit=309 read=5
 Execution Time: 0.419 ms
```

The range touched 314 pages instead of 4,447. The function also broke the estimate into a flat guess of 2,157 rows. Rewrite to a bare column or build an expression index.

**Bad estimates.** Run ANALYZE first. When two columns move together the planner still multiplies their selectivities. Every village sits in one centre so `centre_id = 8 AND village_id = 32` fooled it.

```sql
EXPLAIN ANALYZE SELECT * FROM weighments WHERE centre_id = 8 AND village_id = 32;
 Seq Scan on weighments  (cost=0.00..10916.53 rows=77 width=47) (actual time=0.005..13.309 rows=1797 loops=1)

CREATE STATISTICS weighments_centre_village (dependencies) ON centre_id, village_id FROM weighments;
ANALYZE weighments;

 Seq Scan on weighments  (cost=0.00..10916.53 rows=1794 width=47) (actual time=0.003..8.588 rows=1797 loops=1)

SELECT dependencies FROM pg_stats_ext WHERE statistics_name = 'weighments_centre_village';
     dependencies
----------------------
 {"4 => 3": 1.000000}
```

The estimate went from 77 to 1,794 against 1,797 real rows. A 23 times low estimate is what turns a join into a slow Nested Loop.

**OR across columns.** `grower_id = 415 OR vehicle_no = 'WB735512'` gave a Seq Scan while vehicle_no had no index. Once both columns had one the plan became a BitmapOr. Index every branch or split the query into a UNION.

**Implicit casts.** A decimal sent for a bigint key skips the index as Query Execution Plan showed.

---

## 5. Step 3: Diagnose App Patterns

Some queries are fine alone and slow only because of how the app calls them.

**N+1 queries.** The centre screen loaded 250 growers and then asked for each June total in a loop. One batched query replaces 251 round trips.

```sql
SELECT grower_id, sum(kg)
FROM weighments
WHERE grower_id = ANY ($1::int[]) AND weighed_at >= '2025-06-01'
GROUP BY grower_id;
```

ORMs create N+1 quietly when a template touches `grower.weighments`. Ask for eager loading with `prefetch_related` in Django or `JOIN FETCH` in Hibernate or `include` in Prisma and Sequelize. Log the SQL in development and count queries per request.

| ORM | Log the SQL it sends |
|---|---|
| Django | The django.db.backends logger at DEBUG level |
| Hibernate with Spring | logging.level.org.hibernate.SQL=DEBUG |
| Prisma | log: ['query'] when creating the client |
| Sequelize | The logging option on the connection |

**SELECT * on wide rows.** The profile card needed four columns but fetched a 3 kB photo on every call. No covering index can serve `*` either. Name the columns.

**Deep OFFSET.** An export job paged with OFFSET so the database read and threw away every skipped row.

```plaintext
ORDER BY id LIMIT 5000 OFFSET 425000
   ->  Index Scan using weighments_pkey on weighments  (actual time=0.005..21.945 rows=430000 loops=1)
 Execution Time: 28.026 ms

WHERE id > 425000 ORDER BY id LIMIT 5000
   ->  Index Scan using weighments_pkey on weighments  (actual time=0.007..0.225 rows=5000 loops=1)
         Index Cond: (id > 425000)
 Execution Time: 0.431 ms
```

Keyset jumps straight past the last seen id. Keyset Pagination in the API Design course covers the cursor design.

---

## 6. Step 4: Fix in Order of Cost

Start with the fix that changes the least and climb only when it is not enough.

![Rewrite the query first then add or reshape an index then change the schema then cache and tune server settings last](../images/slow-query-optimization/ladder.png)

*Climb the ladder only as far as you must.*

**Rewrite the query.** Batch the loop and use a range and keyset and named columns.

**Add or reshape an index.** This is index selection. Collect the columns from WHERE and JOIN and ORDER BY of the top queries. Put equality columns first and the range or sort column last. Check existing indexes for overlap before you create one.

```plaintext
With weighments (grower_id) only
   ->  Bitmap Heap Scan on weighments  (actual time=0.034..0.039 rows=23 loops=1)
         Recheck Cond: (grower_id = 415)
         Filter: (weighed_at >= '2025-06-01 00:00:00'::timestamp without time zone)
         Rows Removed by Filter: 46
         Buffers: shared hit=72

CREATE INDEX weighments_grower_day_idx ON weighments (grower_id, weighed_at);
DROP INDEX weighments_grower_idx;

   ->  Bitmap Index Scan on weighments_grower_day_idx  (actual time=0.008..0.008 rows=23 loops=1)
         Index Cond: ((grower_id = 415) AND (weighed_at >= '2025-06-01 00:00:00'::timestamp without time zone))
         Buffers: shared read=3
```

Buffers fell from 72 to 26. A query on grower_id alone now gets an Index Only Scan on the composite so the old index was pure overlap. Prefer one composite over two singles. Composite Index and Covering Index and Partial Index covered the details.

**Change the schema.** When every screen sums lakhs of rows keep a daily total per grower as Denormalization showed.

**Cache.** A result that may be a minute old can live in Redis. You then own the staleness.

**Tune settings last.** Raise `work_mem` per session for reports since it applies to each sort or hash node. Set `shared_buffers` near a quarter of RAM and restart. `effective_cache_size` allocates nothing and only tells the planner how much the OS may cache. Change one at a time with a plan that proves the need.

> **Golden Rule**
> 
> Fix the query before the server. A rewrite helps one query forever while a bigger setting only hides the cost until traffic grows.

---

## 7. Step 5: Verify and Clean Up

A fix is done only when the numbers say so.

- **Compare plans.** Run the same EXPLAIN (ANALYZE, BUFFERS) with the same values and compare buffers and rows removed.
- **Compare pg_stat_statements.** Reset after the deploy and compare a similar day.
- **Watch write cost.** Each index adds work to every INSERT and to UPDATEs of its columns. Check write statements and wal_bytes too.

Indexes that nobody reads still cost on every write as What Is Indexing explained. This query finds them.

```sql
SELECT s.relname, s.indexrelname, s.idx_scan, s.last_idx_scan,
       pg_size_pretty(pg_relation_size(s.indexrelid)) AS size
FROM pg_stat_user_indexes s
JOIN pg_index i ON i.indexrelid = s.indexrelid
WHERE s.idx_scan = 0 AND NOT i.indisunique
ORDER BY pg_relation_size(s.indexrelid) DESC;

  relname   |     indexrelname      | idx_scan | last_idx_scan |  size
------------+-----------------------+----------+---------------+---------
 weighments | weighments_centre_idx |        0 |               | 2952 kB
 weighments | weighments_grade_idx  |        0 |               | 2944 kB
```

Unique indexes stay because they enforce a rule. Counters are per server so check replicas and wait through a month end first.

---

## 8. A Safety Net: Query Timeouts

A timeout makes nothing faster. It stops one bad query from holding a connection for an hour.

```sql
ALTER ROLE report_user SET statement_timeout = '30s';

BEGIN;
SET LOCAL statement_timeout = '2s';
SELECT pg_sleep(3);
ERROR:  canceling statement due to statement timeout
ROLLBACK;
```

A role setting applies to each new session of that role while `SET LOCAL` ends with the transaction. Give the app role a few seconds and reports longer. MySQL offers `max_execution_time` in milliseconds for SELECT statements.

> **Golden Rule**
> 
> Every role that serves users needs a statement_timeout. One runaway query should fail alone instead of taking the whole pool with it.

---

## 9. A Real Story: The Morning Rush in Jalpaiguri

Jalpaiguri in north Bengal sits among tea gardens. Small growers sell green leaf to bought leaf factories that process it within hours.

Sudipta Basak runs one such factory buying from 6,000 growers through 24 collection centres. Developer Rituparna Mitra built its app on PostgreSQL 17. Clerks weigh leaf on tablets and growers check their totals on phones.

In the first flush of 2025 the database CPU hit 90 percent every morning. Centre tablets timed out and leaf trucks waited in the sun while the leaf wilted.

![Six thousand growers opening the app pushed CPU to 90 percent until pg_stat_statements named five queries and rewrites with one composite index brought it to 25 percent](../images/slow-query-optimization/story.png)

*One morning of numbers named every culprit.*

Sudipta wanted a bigger server. Rituparna asked for one week.

> 💡 **Step by Step**
> 
> - She reset pg_stat_statements at 6 AM and sorted by total time at 10 AM.
> - The top line was an accounts export paging with OFFSET right through the morning. She moved it to keyset pages and to 2 AM.
> - The passbook sum ran 6,000 times. She replaced the loop with one ANY query per centre screen.
> - The dashboard cast weighed_at to a date. A range rewrite cut its pages from 4,447 to 314.
> - She replaced the grower_id index with one on grower_id and weighed_at and named the profile columns.
> - She gave the app role a 5 second statement_timeout and dropped two indexes with zero scans after a month.

CPU stayed under 25 percent through the second flush on the same server.

---

## 10. Build a Tiny pg_stat_statements in SQLite

This demo wraps every query in a recorder that counts calls and rows examined per normalised shape. It runs one morning before and after the fixes.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

let seed = 6421;
const rand = () => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return seed / 4294967296;
};
const fmt = (n) => Math.round(n).toLocaleString("en-IN");

const db = new DatabaseSync(":memory:");
let examined = 0;
db.function("tick", { deterministic: false }, () => {
  examined++;
  return 1;
});

db.exec(`
  CREATE TABLE growers (id INTEGER PRIMARY KEY, centre_id INTEGER, name TEXT, village TEXT, phone TEXT, photo TEXT);
  CREATE TABLE weighments (id INTEGER PRIMARY KEY, grower_id INTEGER, weighed_on TEXT, kg REAL, grade TEXT);
  CREATE INDEX growers_centre ON growers (centre_id);
  CREATE INDEX weighments_grower ON weighments (grower_id);
  CREATE INDEX weighments_day ON weighments (weighed_on);
`);

const GROWERS = 600;
const CENTRES = 24;
const days = [];
for (let d = new Date(Date.UTC(2025, 3, 1)); days.length < 90; d.setUTCDate(d.getUTCDate() + 1)) days.push(d.toISOString().slice(0, 10));
const TODAY = days[89];

db.exec("BEGIN");
const addGrower = db.prepare("INSERT INTO growers VALUES (?, ?, ?, ?, ?, ?)");
for (let id = 1; id <= GROWERS; id++) addGrower.run(id, 1 + (id % CENTRES), `Grower ${id}`, `Village ${1 + (id % 80)}`, `98320${String(id).padStart(5, "0")}`, "P".repeat(3000));
const addWeighment = db.prepare("INSERT INTO weighments (grower_id, weighed_on, kg, grade) VALUES (?, ?, ?, ?)");
for (const day of days) {
  for (let g = 1; g <= GROWERS; g++) {
    if (rand() < 0.8) addWeighment.run(g, `${day} ${String(6 + Math.floor(rand() * 5)).padStart(2, "0")}:00`, 20 + Math.floor(rand() * 60), rand() < 0.7 ? "fine" : "coarse");
  }
}
db.exec("COMMIT");

const stats = new Map();
const normalise = (sql) =>
  sql
    .replace(/'[^']*'/g, "?")
    .replace(/\b\d+(\.\d+)?\b/g, "?")
    .replace(/IN \(\?(, \?)*\)/g, "IN (...)")
    .replace(/\s+/g, " ")
    .trim();
const withTick = (sql) => (/ WHERE /.test(sql) ? sql.replace(" WHERE ", " WHERE tick() AND ") : sql.replace(/ (GROUP BY|ORDER BY|LIMIT) /, " WHERE tick() $1 "));
const bytes = (row) => Object.values(row).reduce((s, v) => s + (typeof v === "string" ? Buffer.byteLength(v) : 8), 0);

const query = (sql) => {
  examined = 0;
  const rows = db.prepare(withTick(sql)).all();
  const key = normalise(sql);
  const s = stats.get(key) ?? { calls: 0, examined: 0, rows: 0, bytes: 0 };
  s.calls++;
  s.examined += examined;
  s.rows += rows.length;
  s.bytes += rows.reduce((t, r) => t + bytes(r), 0);
  stats.set(key, s);
  return rows;
};

const top = (title) => {
  const list = [...stats.entries()].sort((a, b) => b[1].examined - a[1].examined);
  const total = list.reduce((t, [, s]) => t + s.examined, 0);
  const calls = list.reduce((t, [, s]) => t + s.calls, 0);
  console.log(`${title}: ${fmt(calls)} calls and ${fmt(total)} rows examined`);
  console.log(` #  calls  examined      mean    rows       kB`);
  list.slice(0, 5).forEach(([sql, s], i) => {
    const line = [String(i + 1).padStart(2), fmt(s.calls).padStart(6), fmt(s.examined).padStart(9), fmt(s.examined / s.calls).padStart(9), fmt(s.rows).padStart(7), fmt(s.bytes / 1024).padStart(8)].join(" ");
    console.log(line);
    console.log(`    ${sql}`);
  });
  console.log("");
  stats.clear();
};

const centreScreenSlow = (c) => {
  const growers = query(`SELECT id, name FROM growers WHERE centre_id = ${c}`);
  return growers.map((g) => query(`SELECT SUM(kg) AS kg FROM weighments WHERE grower_id = ${g.id} AND weighed_on >= '2025-06-01'`)[0].kg);
};
const centreScreenFast = (c) => {
  const growers = query(`SELECT id, name FROM growers WHERE centre_id = ${c}`);
  const sums = query(`SELECT grower_id, SUM(kg) AS kg FROM weighments WHERE grower_id IN (${growers.map((g) => g.id).join(", ")}) AND weighed_on >= '2025-06-01' GROUP BY grower_id`);
  const byId = new Map(sums.map((r) => [r.grower_id, r.kg]));
  return growers.map((g) => byId.get(g.id));
};

const workload = (fixed) => {
  const answers = [];
  for (let round = 0; round < 3; round++) {
    for (let c = 1; c <= CENTRES; c++) answers.push(...(fixed ? centreScreenFast(c) : centreScreenSlow(c)));
  }
  for (let i = 0; i < 12; i++) {
    const sql = fixed
      ? `SELECT SUM(kg) AS kg FROM weighments WHERE weighed_on >= '${TODAY}' AND weighed_on < '2025-06-30'`
      : `SELECT SUM(kg) AS kg FROM weighments WHERE date(weighed_on) = '${TODAY}'`;
    answers.push(query(sql)[0].kg);
  }
  let exported = 0;
  let last = 0;
  for (let page = 0; ; page++) {
    const rows = fixed
      ? query(`SELECT id, grower_id, weighed_on, kg FROM weighments WHERE id > ${last} ORDER BY id LIMIT 1000`)
      : query(`SELECT id, grower_id, weighed_on, kg FROM weighments ORDER BY id LIMIT 1000 OFFSET ${page * 1000}`);
    if (rows.length === 0) break;
    exported += rows.length;
    last = rows.at(-1).id;
  }
  answers.push(exported);
  for (let open = 0; open < 4; open++) {
    for (let g = 1; g <= GROWERS; g++) {
      const sql = fixed ? `SELECT id, name, village, phone FROM growers WHERE id = ${g}` : `SELECT * FROM growers WHERE id = ${g}`;
      answers.push(query(sql)[0].name);
    }
  }
  answers.push(...query(`SELECT grade, SUM(kg) AS kg FROM weighments WHERE weighed_on >= '2025-04-01' GROUP BY grade`).map((r) => r.kg));
  return answers;
};

const weighmentCount = db.prepare("SELECT COUNT(*) AS n FROM weighments").get().n;
console.log(`Loaded ${fmt(GROWERS)} growers and ${fmt(weighmentCount)} weighments. Today is ${TODAY}.`);
console.log("");

const before = workload(false);
top("Before");

db.exec("DROP INDEX weighments_grower; CREATE INDEX weighments_grower_day ON weighments (grower_id, weighed_on);");
console.log("Fixes: batched IN query, date range, keyset pages, named columns");
console.log("Index: weighments (grower_id) replaced by weighments (grower_id, weighed_on)");
console.log("");

const after = workload(true);
top("After");

console.log(`Same answers before and after: ${JSON.stringify(before) === JSON.stringify(after)}`);
```

Save the file as slow_queries.mjs and run `node slow_queries.mjs` in a terminal.

```plaintext
Loaded 600 growers and 43,117 weighments. Today is 2025-06-29.

Before: 4,330 calls and 17,26,306 rows examined
 #  calls  examined      mean    rows       kB
 1     45 10,32,234    22,939  43,117    1,684
    SELECT id, grower_id, weighed_on, kg FROM weighments ORDER BY id LIMIT ? OFFSET ?
 2     12  5,17,404    43,117      12        0
    SELECT SUM(kg) AS kg FROM weighments WHERE date(weighed_on) = ?
 3  1,800  1,29,351        72   1,800       14
    SELECT SUM(kg) AS kg FROM weighments WHERE grower_id = ? AND weighed_on >= ?
 4      1    43,117    43,117       2        0
    SELECT grade, SUM(kg) AS kg FROM weighments WHERE weighed_on >= ? GROUP BY grade
 5  2,400     2,400         1   2,400    7,138
    SELECT * FROM growers WHERE id = ?

Fixes: batched IN query, date range, keyset pages, named columns
Index: weighments (grower_id) replaced by weighments (grower_id, weighed_on)

After: 2,602 calls and 1,37,861 rows examined
 #  calls  examined      mean    rows       kB
 1     45    43,117       958  43,117    1,684
    SELECT id, grower_id, weighed_on, kg FROM weighments WHERE id > ? ORDER BY id LIMIT ?
 2      1    43,117    43,117       2        0
    SELECT grade, SUM(kg) AS kg FROM weighments WHERE weighed_on >= ? GROUP BY grade
 3     72    41,523       577   1,800       28
    SELECT grower_id, SUM(kg) AS kg FROM weighments WHERE grower_id IN (...) AND weighed_on >= ? GROUP BY grower_id
 4     12     5,904       492      12        0
    SELECT SUM(kg) AS kg FROM weighments WHERE weighed_on >= ? AND weighed_on < ?
 5  2,400     2,400         1   2,400       88
    SELECT id, name, village, phone FROM growers WHERE id = ?

Same answers before and after: true
```

Here is what each part of the code does.

1. **tick.** A JavaScript function placed first in each WHERE clause. SQLite calls it once per visited row so the count stands in for time.
2. **normalise.** Turns literals into question marks and squashes IN lists so calls group by shape.
3. **query.** Adds tick and records calls and rows examined and rows returned and bytes sent.
4. **workload.** An N+1 loop and a date() filter and an OFFSET export and SELECT * plus one season report.
5. **The fixes.** A batched IN query and a range and keyset pages and named columns. One composite index replaces the grower_id index.

Rows examined fell from 17,26,306 to 1,37,861 with the same answers. The season report examines 43,117 rows per call yet ranked fourth. SELECT * barely moved rows examined but sent 7,138 kB against 88 kB.

Try these changes yourself.

1. Keep the old grower_id index beside the composite and see which one SQLite uses for the batched query.
2. Change the export page size to 200 and watch the OFFSET total grow.
3. Remove the IN squashing in normalise and count how many entries the batched query creates.

---

## 11. Common Mistakes

These show up often.

- Ranking by mean time and missing the tiny query called lakhs of times.
- Adding one single column index per filter instead of one composite.
- Raising work_mem for the whole server to hide a bad plan.
- Dropping an index after a week without checking replicas and month end jobs.
- Running app roles with no statement_timeout.

---

## 12. Interview Questions

These come up in backend and database rounds.

| Question | Short Answer |
|---|---|
| How do you find the slowest queries in PostgreSQL? | pg_stat_statements ordered by total_exec_time. |
| Why sort by total time and not mean? | A fast query called very often can use more server time than one slow report. |
| What is a non sargable predicate? | A condition like a function on the column that the engine cannot answer from an index range. |
| How do you fix an N+1 problem? | Batch with IN or ANY or a join. In an ORM use eager loading. |
| Why is deep OFFSET slow? | The database reads and discards every skipped row. Keyset pagination seeks to the last id. |
| How do you find unused indexes? | pg_stat_user_indexes where idx_scan is 0 and the index is not unique. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Find with pg_stat_statements or the MySQL slow log and digests ranked by total time.
- Reproduce with real values and diagnose estimates and predicates and app patterns.
- Fix in order. Rewrite then index then schema then cache then settings.
- Choose index columns from WHERE and JOIN and ORDER BY in one composite.
- Verify with plans and numbers and drop indexes nobody scans.
- Set statement_timeout per role as a safety net.

This completes Module 8. The next lesson **ACID Properties** opens Module 9 on transactions and what a database promises when many writes happen at once.
