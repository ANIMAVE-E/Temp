# Composite Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/composite-index

Real queries rarely filter on one column. A dispatch screen wants open tickets in one town from the last month with the newest first. A composite index keeps several columns in one B tree in a fixed order. When that order fits the query the database reads only the entries it needs in sorted order. When it does not the index barely helps.

![Entries sorted by city then status then created_on. Only two Jaunpur open entries from October form the run a seek reads](../images/composite-index/overview.png)

*One seek lands on one short run.*

This lesson covers the sort order and which WHERE shapes can seek and why equality goes before range. Selectivity and ORDER BY and redundant indexes and skip scan and width follow before a story from Jaunpur and a SQLite demo.

---

## 1. Understanding the Words

These words come up whenever one index spans several columns.

| Term | Meaning |
|---|---|
| Composite index | One index on two or more columns in a fixed order |
| Leading column | The first column of the index |
| Leftmost prefix | The first one or more columns in order with no gap |
| Seek | A walk down the tree to the first match. SQLite prints SEARCH |
| Filter | A check on each entry after the seek. It never shortens the walk |
| Selectivity | How few rows a value matches |
| Skip scan | One seek per leading value when a query leaves that column out |

> 💡 **Think of It Like This**
> 
> Think about a school uniform shop in the week before schools reopen in June. Packets line one long wall grouped by school then by item and then by size from 22 to 40.
> 
> A Holy Cross shirt in size 30 takes one walk. Holy Cross shirts in sizes 28 to 32 sit side by side. Anything from Holy Cross in size 30 means checking every stack of that school. Every size 30 in the shop means walking the whole wall though with four schools the owner could check four short spots. Sizes already run small to large so nothing needs rearranging. A second wall sorted only by school would be wasted space.
> 
> **The wall is a composite index on school and item and size. One walk is a seek on the leftmost prefix and sizes 28 to 32 are a range on the last column. Checking every stack of one school is a filter on the third column. The four short spots are a skip scan and the ready size order is ORDER BY from the index. The second wall is a redundant index.**

---

## 2. How the Entries Are Sorted

A composite index sorts entries by the first column. Entries that share it are sorted by the second and ties there by the third like a phone book sorted by surname and then first name.

```sql
CREATE INDEX ix_city_status_day ON tickets (city, status, created_on);
```

In the demo Jaunpur fills four runs with 818 assigned and 5,891 closed and 830 fixed and 799 open entries. Dates restart at the head of each run because created_on is sorted only inside one city and status pair.

The Composite Keys lesson met this ordering in a multi column primary key that names a row. Here the index exists only for queries.

---

## 3. The Leftmost Prefix Rule

A seek can start only at a stretch that begins at the left of the sort order. Here is an index on `(a, b, c)` which is `(city, status, created_on)` in the demo.

| WHERE Shape | Seek Uses | What Happens |
|---|---|---|
| `a = ?` | a | One run per city |
| `a = ? AND b = ?` | a and b | A shorter run inside that city |
| `a = ? AND b = ? AND c >= ?` | a and b and c | The shortest run. Equality on c works too |
| `a = ? AND c >= ?` | a only | Every entry of that city is read and c is checked on each one |
| `b = ?` | Nothing | A full scan unless skip scan applies |
| `b = ? AND c >= ?` | Nothing | Same as b alone |

In part 2 of the demo all three columns checked 62 entries for 62 rows. City with created_on checked all 8,338 Jaunpur entries to keep 720 because status sits between them. Status alone read every row.

The order of conditions inside WHERE does not matter. Only the order inside the index does.

---

## 4. Equality First and Range Last

A range covers many values of its column. Later columns are sorted inside each of those values and not across them so they cannot narrow the walk.

![One query checks 62 entries with equality first and 720 with the range in the middle and 8,493 with the range first](../images/composite-index/range-position.png)

*Part 3 of the demo with three column orders.*

Take `(city, created_on, status)`. Jaunpur entries since 1 October form one stretch but statuses are mixed day by day inside it. So status becomes a filter on all 720 entries.

- **Equality columns first.** Their order among themselves can follow other queries.
- **One range column last.** A seek can use only one range.
- **Short IN lists are fine.** SQLite turns them into several equality seeks so `status IN ('open', 'assigned')` still sought on created_on.

PostgreSQL lists every indexed condition under Index Cond even when only the leading part narrows the walk. On PostgreSQL 17 with 14 lakh rows the range first order still read 58 index pages against 3 for equality first. Compare the Buffers line of `EXPLAIN (ANALYZE, BUFFERS)` instead.

> **Golden Rule**
> 
> Put the columns you compare with equals first and the one range or sort column last.

---

## 5. Choosing the Column Order

A popular rule says the most selective column must lead because a rare first value narrows things fast.

With equals on all of its columns though the seek lands on the same final run whatever the order. Part 4 of the demo checked 62 entries with city first and 62 with status first. Three things decide the order instead.

1. Equality columns go before the range column.
2. Lead with the equality column that other queries use alone. Only city first let city alone seek and only status first let status alone seek.
3. Break any remaining tie with selectivity. A query that stops at the first column gets a short run when that column is selective.

- **Most Selective First**: Helps only queries that stop at the first column. Full equality queries read the same entries in any order.
- **Query Patterns First**: Equality before range. Then lead with the column other queries filter on by itself.

---

## 6. ORDER BY Straight From the Index

Entries inside one run are already sorted by the columns after the fixed ones. If ORDER BY asks for that order the sort disappears.

![Orders that follow the index after the fixed columns read it directly. A skipped column or a mixed direction needs a temp B tree](../images/composite-index/order-by.png)

*Part 5 of the demo in one picture.*

```sql
SELECT id, battery_no FROM tickets
WHERE city = 'Jaunpur' AND status = 'open'
ORDER BY created_on DESC
LIMIT 20;

SEARCH tickets USING INDEX ix_city_status_day (city=? AND status=?)
```

- **Follow the index.** ORDER BY must name the columns right after those fixed by equals.
- **Backwards is free.** created_on DESC reads an ascending index in reverse.
- **No gaps.** With only city fixed `ORDER BY created_on DESC` got a temp B tree because status sits in between.
- **Mixed directions need a match.** `ORDER BY status, created_on DESC` sorted its last term until `(city, status, created_on DESC)` existed. That index also serves `status DESC, created_on`.

SQLite and PostgreSQL and SQL Server honour DESC in an index and MySQL does from 8.0. PostgreSQL 17 handles a partly matching order with an Incremental Sort inside each status group.

---

## 7. One Composite Index Instead of Several

One index on `(city, status, created_on)` serves city alone and city with status and all three. That makes an index on `(city)` redundant.

![Keep the composite. Drop the city index and drop the status index unless a query needs it. Keep created_on for reports](../images/composite-index/redundant.png)

*Which single column indexes survive next to the composite.*

In part 6 dropping `(city)` moved the city query onto the composite with the same 8,338 entries checked. Its 402 pages saved little reading while every insert paid to maintain it. Keep a prefix index only if it is UNIQUE because then it enforces a rule. `(status)` and `(status, city)` are not redundant since neither is a prefix. MySQL lists such pairs in `sys.schema_redundant_indexes`.

Two single column indexes can sometimes team up. PostgreSQL turns each into a bitmap of row locations and ANDs them while MySQL calls it an index merge intersection. Each index still reads all its own matches which here means every Jaunpur ticket and every open ticket. The bitmap also loses index order so ORDER BY adds a sort. SQLite never combines indexes this way and in part 6 it checked 9,874 entries through the status index to keep 799. One composite reads only the final run in order.

```sql
EXPLAIN (COSTS OFF)
SELECT id, battery_no FROM tickets WHERE city = 'Jaunpur' AND status = 'open';

 Bitmap Heap Scan on tickets
   Recheck Cond: ((city = 'Jaunpur'::text) AND (status = 'open'::text))
   ->  BitmapAnd
         ->  Bitmap Index Scan on idx_tickets_city
               Index Cond: (city = 'Jaunpur'::text)
         ->  Bitmap Index Scan on idx_tickets_status
               Index Cond: (status = 'open'::text)
```

> **Golden Rule**
> 
> Before adding an index check whether an existing one already starts with the same columns.

---

## 8. Skip Scan in Brief

Skip scan lets a query without the leading column still seek. The engine jumps to each distinct leading value and seeks inside it.

SQLite does this once ANALYZE has stored statistics. In part 7 status with created_on read every row before ANALYZE and afterwards the plan said `ANY(city)` and checked 873 entries for 873 rows. MySQL 8.0.13 and later can skip scan under narrower conditions and EXPLAIN shows Using index for skip scan. With thousands of leading values it needs thousands of seeks so treat it as a bonus and not a design.

---

## 9. How Many Columns Is Too Many

Each extra column widens every entry so fewer fit on a page and more writes touch the index.

- Two to four columns serve most real queries.
- A column after the range never narrows the seek.
- A column no query filters or sorts on is dead weight.
- Five or more usually means one index is trying to serve every screen.
- PostgreSQL allows 32 columns per index and MySQL InnoDB allows 16.

Adding columns so a query never visits the table is a separate idea for the Covering Index lesson.

---

## 10. A Real Story: The Van Screens That Froze in May

Jaunpur sits on the Gomti river in eastern Uttar Pradesh and is famous for its imarti.

Sumit Upadhyay runs a battery swap business there for about 6,000 battery rickshaw drivers in 32 towns. When a battery drains early the driver raises a ticket and the mechanic van of that town picks it up. Developer Akanksha Rajbhar built the system on PostgreSQL 17 with one index on each filtered column. Every van tablet and call centre desk ran this query every 15 seconds.

```sql
SELECT id, battery_no, created_on
FROM tickets
WHERE city = $1 AND status = 'open' AND created_on >= $2
ORDER BY created_on DESC
LIMIT 50;
```

In May 2026 a heat wave pushed tickets from about 900 a day to 2,600 because hot batteries drain faster. The table passed 14 lakh rows and van screens took close to 2 seconds. Database CPU stayed above 90 percent while drivers queued at stations.

![One index per column made the plan drop 28,043 rows to return 50 until one composite index read 50 entries in order](../images/composite-index/story.png)

*Three single indexes could not answer one van screen.*

Akanksha read the plans on a copy of the table.

> 💡 **Step by Step**
> 
> - EXPLAIN ANALYZE showed an Index Scan Backward on the created_on index. Its filter removed 28,043 rows to return 50 for Jaunpur.
> - Sumit had read that selective columns should lead and asked for status first. Both orders read 3 index pages so Akanksha kept city first for the town history screen.
> - She ran `CREATE INDEX CONCURRENTLY idx_tickets_city_status_day ON tickets (city, status, created_on)` so writes went on during the build.
> - The new plan walked that index backwards with all three conditions in Index Cond and no Sort.
> - She dropped the city index as redundant. `pg_stat_user_indexes` showed no scans on the status index for a month so it went too. The created_on index stayed for the nightly report across all towns.

Van screens now answer in about 3 ms and CPU sits near 25 percent. Each new ticket updates three indexes instead of four.

---

## 11. Run Every Shape in SQLite

This demo loads 1,00,000 tickets from 12 towns. A JavaScript function named seen counts every entry or row a query checks while the parts follow the sections above.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const TOWNS = ["Azamgarh", "Ballia", "Bhadohi", "Chandauli", "Ghazipur", "Gorakhpur", "Jaunpur", "Mau", "Mirzapur", "Pratapgarh", "Sultanpur", "Varanasi"];
const STATUSES = ["closed", "closed", "closed", "closed", "closed", "closed", "closed", "fixed", "assigned", "open"];
const TICKETS = 100000;
const FIRST_DAY = Date.UTC(2025, 10, 1);

let seed = 7;
const pick = (n) => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return (seed >>> 8) % n;
};
const dayText = (d) => new Date(FIRST_DAY + d * 86400000).toISOString().slice(0, 10);
const num = (n) => new Intl.NumberFormat("en-IN").format(n);

const db = new DatabaseSync(":memory:");
db.exec(`CREATE TABLE tickets (
  id         INTEGER PRIMARY KEY,
  city       TEXT    NOT NULL,
  status     TEXT    NOT NULL,
  created_on TEXT    NOT NULL,
  battery_no INTEGER NOT NULL
) STRICT`);
const addTicket = db.prepare("INSERT INTO tickets (city, status, created_on, battery_no) VALUES (?, ?, ?, ?)");
db.exec("BEGIN");
for (let i = 0; i < TICKETS; i++) {
  addTicket.run(TOWNS[pick(TOWNS.length)], STATUSES[pick(STATUSES.length)], dayText(Math.floor((i * 365) / TICKETS)), 1000 + pick(9000));
}
db.exec("COMMIT");
db.exec("CREATE INDEX ix_city_status_day ON tickets (city, status, created_on)");

let checked = 0;
db.function("seen", { deterministic: false, varargs: true }, () => {
  checked += 1;
  return 1;
});

const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
const probe = (where, index = "") => {
  const sql = `SELECT id, battery_no FROM tickets ${index ? `INDEXED BY ${index} ` : ""}WHERE seen(id) AND ${where}`;
  checked = 0;
  const kept = db.prepare(sql).all().length;
  return { plan: plan(sql), checked, kept };
};
const report = (label, r) => {
  console.log(`  ${label}`);
  console.log(`    ${r.plan}`);
  console.log(`    checked ${num(r.checked)} and kept ${num(r.kept)}`);
};
const pages = (name) => db.prepare("SELECT count(*) AS n FROM dbstat WHERE name = ?").get(name).n;

const J = "city = 'Jaunpur'";
const OPEN = "status = 'open'";
const OCT = "created_on >= '2026-10-01'";

console.log("1. Jaunpur inside ix_city_status_day");
const runs = db.prepare(`SELECT status, count(*) AS n, min(created_on) AS first, max(created_on) AS last
  FROM tickets WHERE ${J} GROUP BY status ORDER BY status`).all();
for (const r of runs) console.log(`  ${r.status.padEnd(9)}${num(r.n).padStart(6)} entries from ${r.first} to ${r.last}`);
const edge = db.prepare(`SELECT city, status, created_on FROM tickets WHERE ${J} AND status IN ('assigned', 'closed')
  ORDER BY status, created_on LIMIT 2 OFFSET ?`).all(runs[0].n - 1);
console.log(`  where one run ends: ${edge.map((e) => `(${e.city}, ${e.status}, ${e.created_on})`).join(" then ")}`);

console.log("\n2. Six WHERE shapes against ix_city_status_day");
report("city", probe(J));
report("city and status", probe(`${J} AND ${OPEN}`));
report("city and status and created_on", probe(`${J} AND ${OPEN} AND ${OCT}`));
report("city and created_on", probe(`${J} AND ${OCT}`));
report("status", probe(OPEN));
report("status and created_on", probe(`${OPEN} AND ${OCT}`));

console.log("\n3. Where the range sits for city and status and created_on");
db.exec("CREATE INDEX ix_city_day_status ON tickets (city, created_on, status)");
db.exec("CREATE INDEX ix_day_city_status ON tickets (created_on, city, status)");
report("equality first (city, status, created_on)", probe(`${J} AND ${OPEN} AND ${OCT}`, "ix_city_status_day"));
report("range in the middle (city, created_on, status)", probe(`${J} AND ${OPEN} AND ${OCT}`, "ix_city_day_status"));
report("range first (created_on, city, status)", probe(`${J} AND ${OPEN} AND ${OCT}`, "ix_day_city_status"));
report("status IN two values on equality first", probe(`${J} AND status IN ('open', 'assigned') AND ${OCT}`, "ix_city_status_day"));
db.exec("DROP INDEX ix_city_day_status");
db.exec("DROP INDEX ix_day_city_status");

console.log("\n4. City first or status first");
db.exec("CREATE INDEX ix_status_city_day ON tickets (status, city, created_on)");
report("ix_city_status_day", probe(`${J} AND ${OPEN} AND ${OCT}`, "ix_city_status_day"));
report("ix_status_city_day", probe(`${J} AND ${OPEN} AND ${OCT}`, "ix_status_city_day"));
console.log(`  city alone picks: ${plan(`SELECT id, battery_no FROM tickets WHERE ${J}`)}`);
console.log(`  status alone picks: ${plan(`SELECT id, battery_no FROM tickets WHERE ${OPEN}`)}`);
db.exec("DROP INDEX ix_status_city_day");

console.log("\n5. ORDER BY against the index order");
const sorted = (tail) => console.log(`  ${tail}\n    ${plan(`SELECT id, battery_no FROM tickets ${tail} LIMIT 20`)}`);
sorted(`WHERE ${J} AND ${OPEN} ORDER BY created_on DESC`);
sorted(`WHERE ${J} ORDER BY created_on DESC`);
sorted(`WHERE ${J} ORDER BY status, created_on DESC`);
db.exec("CREATE INDEX ix_city_status_newest ON tickets (city, status, created_on DESC)");
console.log("  after adding ix_city_status_newest on (city, status, created_on DESC)");
sorted(`WHERE ${J} ORDER BY status, created_on DESC`);
sorted(`WHERE ${J} ORDER BY status DESC, created_on`);
db.exec("DROP INDEX ix_city_status_newest");

console.log("\n6. A single column index next to the composite");
db.exec("CREATE INDEX ix_city ON tickets (city)");
console.log(`  pages: ix_city ${pages("ix_city")} and ix_city_status_day ${pages("ix_city_status_day")}`);
report("city with ix_city present", probe(J));
db.exec("DROP INDEX ix_city");
report("city after DROP INDEX ix_city", probe(J));
db.exec("CREATE INDEX ix_city ON tickets (city)");
db.exec("CREATE INDEX ix_status ON tickets (status)");
db.exec("DROP INDEX ix_city_status_day");
report("city and status with only two single indexes", probe(`${J} AND ${OPEN}`));
db.exec("DROP INDEX ix_city");
db.exec("DROP INDEX ix_status");
db.exec("CREATE INDEX ix_city_status_day ON tickets (city, status, created_on)");

console.log("\n7. Status and created_on before and after ANALYZE");
report("before ANALYZE", probe(`${OPEN} AND ${OCT}`));
db.exec("ANALYZE");
report("after ANALYZE", probe(`${OPEN} AND ${OCT}`));
console.log(`  sqlite_stat1 for the index: ${db.prepare("SELECT stat FROM sqlite_stat1 WHERE idx = 'ix_city_status_day'").get().stat}`);
```

Save the file as composite_index.mjs and run `node composite_index.mjs` in a terminal.

```plaintext
1. Jaunpur inside ix_city_status_day
  assigned    818 entries from 2025-11-01 to 2026-10-31
  closed    5,891 entries from 2025-11-01 to 2026-10-31
  fixed       830 entries from 2025-11-03 to 2026-10-31
  open        799 entries from 2025-11-01 to 2026-10-31
  where one run ends: (Jaunpur, assigned, 2026-10-31) then (Jaunpur, closed, 2025-11-01)

2. Six WHERE shapes against ix_city_status_day
  city
    SEARCH tickets USING INDEX ix_city_status_day (city=?)
    checked 8,338 and kept 8,338
  city and status
    SEARCH tickets USING INDEX ix_city_status_day (city=? AND status=?)
    checked 799 and kept 799
  city and status and created_on
    SEARCH tickets USING INDEX ix_city_status_day (city=? AND status=? AND created_on>?)
    checked 62 and kept 62
  city and created_on
    SEARCH tickets USING INDEX ix_city_status_day (city=?)
    checked 8,338 and kept 720
  status
    SCAN tickets
    checked 1,00,000 and kept 9,874
  status and created_on
    SCAN tickets
    checked 1,00,000 and kept 873

3. Where the range sits for city and status and created_on
  equality first (city, status, created_on)
    SEARCH tickets USING INDEX ix_city_status_day (city=? AND status=? AND created_on>?)
    checked 62 and kept 62
  range in the middle (city, created_on, status)
    SEARCH tickets USING INDEX ix_city_day_status (city=? AND created_on>?)
    checked 720 and kept 62
  range first (created_on, city, status)
    SEARCH tickets USING INDEX ix_day_city_status (created_on>?)
    checked 8,493 and kept 62
  status IN two values on equality first
    SEARCH tickets USING INDEX ix_city_status_day (city=? AND status=? AND created_on>?)
    checked 135 and kept 135

4. City first or status first
  ix_city_status_day
    SEARCH tickets USING INDEX ix_city_status_day (city=? AND status=? AND created_on>?)
    checked 62 and kept 62
  ix_status_city_day
    SEARCH tickets USING INDEX ix_status_city_day (status=? AND city=? AND created_on>?)
    checked 62 and kept 62
  city alone picks: SEARCH tickets USING INDEX ix_city_status_day (city=?)
  status alone picks: SEARCH tickets USING INDEX ix_status_city_day (status=?)

5. ORDER BY against the index order
  WHERE city = 'Jaunpur' AND status = 'open' ORDER BY created_on DESC
    SEARCH tickets USING INDEX ix_city_status_day (city=? AND status=?)
  WHERE city = 'Jaunpur' ORDER BY created_on DESC
    SEARCH tickets USING INDEX ix_city_status_day (city=?) then USE TEMP B-TREE FOR ORDER BY
  WHERE city = 'Jaunpur' ORDER BY status, created_on DESC
    SEARCH tickets USING INDEX ix_city_status_day (city=?) then USE TEMP B-TREE FOR LAST TERM OF ORDER BY
  after adding ix_city_status_newest on (city, status, created_on DESC)
  WHERE city = 'Jaunpur' ORDER BY status, created_on DESC
    SEARCH tickets USING INDEX ix_city_status_newest (city=?)
  WHERE city = 'Jaunpur' ORDER BY status DESC, created_on
    SEARCH tickets USING INDEX ix_city_status_newest (city=?)

6. A single column index next to the composite
  pages: ix_city 402 and ix_city_status_day 844
  city with ix_city present
    SEARCH tickets USING INDEX ix_city (city=?)
    checked 8,338 and kept 8,338
  city after DROP INDEX ix_city
    SEARCH tickets USING INDEX ix_city_status_day (city=?)
    checked 8,338 and kept 8,338
  city and status with only two single indexes
    SEARCH tickets USING INDEX ix_status (status=?)
    checked 9,874 and kept 799

7. Status and created_on before and after ANALYZE
  before ANALYZE
    SCAN tickets
    checked 1,00,000 and kept 873
  after ANALYZE
    SEARCH tickets USING INDEX ix_city_status_day (ANY(city) AND status=? AND created_on>?)
    checked 873 and kept 873
  sqlite_stat1 for the index: 100000 8334 2084 7
```

Here is what each part of the code does.

1. **pick and dayText.** A fixed number generator and a day counter so every run loads the same tickets.
2. **seen.** Sits first in WHERE so SQLite calls it for each entry the index hands over or each row a scan reads.
3. **probe.** Prints the plan with entries checked and rows kept. A second argument forces that index with INDEXED BY.
4. **sorted and pages.** Print an ORDER BY plan and count the pages of one index from dbstat.

Notice that part 3 returns the same 62 rows for 62 or 720 or 8,493 checks. Part 4 checks 62 for both orders yet each serves a different single column query.

Try these changes yourself.

1. Change the window to `created_on BETWEEN '2026-10-01' AND '2026-10-07'` and compare the three orders in part 3.
2. Grow TOWNS to 300 made up names and see whether part 7 still picks skip scan.
3. Add `ORDER BY created_on DESC` to the city and created_on shape and read its plan.

---

## 12. Common Mistakes

These show up in almost every slow query review.

- Creating one index per column and hoping the database combines them.
- Putting the range column first such as `(created_on, city)`.
- Expecting `(city, status)` to help a query on status alone.
- Leading with a selective column without checking which queries use the prefix.
- Keeping `(city)` next to `(city, status, created_on)`.
- Adding every filter column until the index holds six or seven.

---

## 13. Interview Questions

Expect these in DBMS and backend rounds.

| Question | Short Answer |
|---|---|
| What is the leftmost prefix rule? | An index can seek only on its first columns taken in order with no gap. |
| Does `(a, b, c)` help `WHERE a = 1 AND c = 3`? | Yes for a. Then c is checked on each entry of that run. |
| Why put equality columns before a range? | After a range the next column is sorted only inside each value so it cannot narrow the seek. |
| Should the most selective column always lead? | No. Full equality queries read the same entries in any order. Follow query patterns first. |
| When is an index redundant? | When it is a leftmost prefix of another index and is not UNIQUE. |
| Composite or two single indexes? | Composite when queries filter on both. A bitmap AND reads every match of each index and loses order. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Entries sort by the first column and then by each next column within it.
- A seek can use only a leftmost prefix of the columns.
- Equality columns go first and the one range column goes last.
- Most selective first is a tie breaker and not a rule.
- ORDER BY skips the sort when it follows the index order or its exact reverse.
- An index on a prefix of another index is redundant unless it is UNIQUE.

The next lesson **Unique Index** uses an index to refuse duplicate values.
