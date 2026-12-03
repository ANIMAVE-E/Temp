# CTE

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/cte

A common table expression or CTE gives each step of a query a name at the top of the statement after the word WITH. Later steps and the final SELECT read those names like tables. So a long query reads from the top down instead of from the innermost bracket out. Add RECURSIVE and a step can read its own rows to walk trees and parts lists to any depth.

![Named steps under WITH feed the final SELECT. WITH RECURSIVE walks trees and parts lists and day series and needs a guard against loops](../images/cte/overview.png)

*Named steps read top down and a recursive step reads its own rows.*

This lesson covers chained CTEs and how they differ from subqueries and temporary tables and views. It explains when a database stores a CTE and when it folds it in. Then it goes deep on recursion and loop guards. A farm machinery maker in Faridabad shows what one backwards row did to a nightly job.

---

## 1. Understanding the Words

These words come up in query plans and in interviews.

| Term | Meaning |
|---|---|
| CTE | A named result in a WITH clause that one statement reads like a table |
| Anchor part | The first SELECT of a recursive CTE. It runs once and gives the first rows |
| Recursive part | The SELECT after UNION ALL that reads the newest rows |
| Working table | Rows from the latest round that feed the next one |
| Materialize | Run the CTE once and keep its rows until the statement ends |
| Inline | Fold the CTE into the outer query as if it had been typed there |

> 💡 **Think of It Like This**
> 
> Think about an aunt planning a wedding in a joint family. At the top of a notebook page she writes a list called guests. Below it a list called outstation picks names from guests. The last line says book rooms for outstation and send sweets to all guests.
> 
> For the invitation cards she starts with her own brothers and sisters. Each round she adds the families of the people added in the last round until a round adds nobody. One cousin married into a family already listed. So she ticks each name and skips ticked ones and never goes past four generations.
> 
> **Each list is a CTE and the last line is the final query. Guests feeding two jobs is a CTE read twice. Her brothers and sisters are the anchor part and each round is the recursive part. The ticks are the visited path and four generations is the depth limit.**

---

## 2. Naming Steps in a WITH Clause

A CTE is defined before the main query and is gone when that statement ends. The examples use a rotavator maker that ships to dealers.

```sql
WITH week_units AS (
  SELECT dealer_id, SUM(units) AS units
  FROM dispatches
  WHERE dispatched_on BETWEEN '2026-11-02' AND '2026-11-08'
  GROUP BY dealer_id
)
SELECT d.name, w.units
FROM week_units w
JOIN dealers d ON d.id = w.dealer_id
ORDER BY w.units DESC;
```

- **The name comes first.** A reader learns what a step means before how it is computed.
- **Columns can be named.** `WITH week_units(dealer_id, units) AS (...)` sets the output names. Recursive CTEs often need such a list.
- **Scope is one statement.** The next statement in the session cannot see week_units.

---

## 3. Chaining Steps and Reading One Twice

Several CTEs sit in one WITH clause with commas between them. Each may read any CTE above it.

```sql
WITH week_units AS (
  SELECT dealer_id, SUM(units) AS units
  FROM dispatches
  WHERE dispatched_on BETWEEN '2026-11-02' AND '2026-11-08'
  GROUP BY dealer_id
),
average AS (
  SELECT AVG(units) AS avg_units FROM week_units
)
SELECT d.name, w.units, a.avg_units
FROM week_units w
JOIN dealers d ON d.id = w.dealer_id
CROSS JOIN average a
WHERE w.units > a.avg_units
ORDER BY w.units DESC;
```

average reads week_units and the final SELECT reads both. Shiv Agro Works shipped 15 units and Kisan Seva Store 13 against an average of 10.

- **Nested Subqueries**: Read from the innermost bracket outwards. A step needed twice is typed twice. Testing a step means cutting it out of the middle.
- **Chained CTEs**: Read from the top in the order the data flows. A step needed twice is named once. Testing a step means pointing the last line at it.

Ranking dealers inside each state needs window functions which come next.

---

## 4. CTE or Subquery or Temporary Table or View

All four name an in between result. They differ in how long it lasts and who can see it.

| Feature | CTE | Derived Table | Temporary Table | View |
|---|---|---|---|---|
| Lasts for | One statement | One statement | The session | Until dropped |
| Read twice by name | Yes | No | Yes | Yes |
| Seen by other statements | No | No | Same session only | Everyone with rights |
| Own index | No | No | Yes | Only if materialized |
| Recursive | Yes | No | No | If its query is |

---

## 5. Materialized or Inlined

A database can run a CTE once and store its rows or fold it into the outer query. That choice decides whether your filters reach the indexes.

![PostgreSQL 11 stored every CTE and missed the index. Version 12 folds a CTE used in one place inline. AS MATERIALIZED stores it on purpose](../images/cte/materialize.png)

*One keyword decides whether the outer WHERE reaches the index.*

Up to version 11 PostgreSQL always materialized a CTE. That made it an optimisation fence because an outer WHERE could not be pushed inside. Teams even used it to force an order of work. Version 12 inlines a CTE that is not recursive and has no side effects and is referenced once.

```plaintext
WITH week AS (SELECT * FROM dispatches)
SELECT SUM(units) FROM week WHERE dealer_id = 3;

PostgreSQL 11
Aggregate
  CTE week
    ->  Seq Scan on dispatches
  ->  CTE Scan on week
        Filter: (dealer_id = 3)

PostgreSQL 12 and newer
Aggregate
  ->  Index Scan using dispatches_dealer on dispatches
        Index Cond: (dealer_id = 3)
```

PostgreSQL 12 onward and SQLite 3.35 onward let you choose.

```sql
WITH week AS MATERIALIZED (SELECT * FROM dispatches)
SELECT SUM(units) FROM week WHERE dealer_id = 3;

WITH week AS NOT MATERIALIZED (SELECT * FROM dispatches)
SELECT (SELECT SUM(units) FROM week WHERE dealer_id = 3) AS shiv,
       (SELECT SUM(units) FROM week WHERE dealer_id = 1) AS kisan;
```

- **MATERIALIZED.** Run once and store. Good for a costly step that several reads share.
- **NOT MATERIALIZED.** Fold in even when read twice so each read can use indexes.
- **MySQL 8.** Merges a CTE like a derived table or stores it once. MERGE and NO_MERGE hints steer it.
- **SQL Server.** Treats a CTE like an inline view so two reads normally mean two runs.

> **Golden Rule**
> 
> Write CTEs for clarity and then read EXPLAIN. If an outer filter misses an index check whether the CTE was stored first.

---

## 6. How a Recursive CTE Runs

A recursive CTE has two SELECT statements joined by UNION ALL. The first is the anchor and the second reads the CTE itself.

![The anchor fills the working table and the recursive part joins it to the source. New rows go back in until a round finds nothing](../images/cte/recursive-run.png)

*Recursion in SQL is a loop over rounds.*

A simple first use is a run of dates so a daily report shows days with no dispatches.

```sql
WITH RECURSIVE days(day) AS (
  SELECT '2026-11-02'
  UNION ALL
  SELECT date(day, '+1 day') FROM days WHERE day < '2026-11-08'
)
SELECT d.day, COALESCE(SUM(x.units), 0) AS units
FROM days d
LEFT JOIN dispatches x ON x.dispatched_on = d.day
GROUP BY d.day
ORDER BY d.day;
```

1. The anchor puts 2 November in the working table.
2. The recursive part reads only that table and makes 3 November.
3. Each round swaps in the rows it just made and adds them to the result.
4. On 8 November the WHERE fails and the loop ends.

The LEFT JOIN keeps 4 and 8 November with 0 units. PostgreSQL has generate_series for this but MySQL and SQLite need the recursive form.

- PostgreSQL and MySQL need the word RECURSIVE. SQLite makes it optional and SQL Server and Oracle reject it.
- The recursive part cannot use GROUP BY or aggregates. Total things in the outer query.

---

## 7. Walking a Tree Down and a Chain Up

A table that points to itself through parent_id or manager_id stores a tree. The join decides which way you walk.

```sql
WITH RECURSIVE tree(id, name, depth, path) AS (
  SELECT id, name, 0, name FROM categories WHERE parent_id IS NULL
  UNION ALL
  SELECT c.id, c.name, t.depth + 1, t.path || ' > ' || c.name
  FROM categories c JOIN tree t ON c.parent_id = t.id
)
SELECT depth, path FROM tree ORDER BY path;

WITH RECURSIVE chain(id, name, role, manager_id, level) AS (
  SELECT id, name, role, manager_id, 0 FROM staff WHERE name = 'Dharambir'
  UNION ALL
  SELECT s.id, s.name, s.role, s.manager_id, c.level + 1
  FROM staff s JOIN chain c ON s.id = c.manager_id
)
SELECT level, name, role FROM chain ORDER BY level;
```

`c.parent_id = t.id` finds children so the first walk goes down. Sorting by path keeps branches together. `s.id = c.manager_id` finds the boss so the second walk goes up from a welder to the owner in four steps. Flip it to `s.manager_id = c.id` to list everyone below a manager.

Each round joins on parent_id or manager_id. Index those columns or every round scans the table.

---

## 8. Exploding a Bill of Materials

A bill of materials lists the parts of each assembly and how many. A leaf part's count is the product of the quantities along its path.

![The gearbox side cover holds 6 bolts. Each of 7 rotor flanges holds 6 blades and 12 bolts giving 42 blades and 84 more bolts](../images/cte/bom.png)

*Quantities multiply down a branch and add up across branches.*

```sql
WITH RECURSIVE explode(part, qty, depth, path) AS (
  SELECT 'rotavator', 1, 0, '/rotavator/'
  UNION ALL
  SELECT b.child, e.qty * b.qty, e.depth + 1, e.path || b.child || '/'
  FROM explode e JOIN bom b ON b.parent = e.part
)
SELECT part, SUM(qty) AS per_unit, SUM(qty) * 120 AS for_order
FROM explode e
WHERE NOT EXISTS (SELECT 1 FROM bom b WHERE b.parent = e.part)
GROUP BY part;
```

Seven flanges with six blades each give 42 blades. Bolts sit on two branches and the outer SUM adds 6 and 84 into 90. An order of 120 rotavators needs 5,040 blades and 10,800 bolts. Start from bolt and join on `b.child = e.part` for a where used list of assemblies a late bolt delivery holds up.

---

## 9. Stopping a Loop

A real parts list has no loops. Data entry can still add one and then the recursion never ends.

![Rounds 1 and 2 reach the gearbox and side cover for the first time. Round 3 finds the gearbox already on the path and marks the row looped](../images/cte/cycle.png)

*The path guard stops at the first repeat on a branch.*

- **A depth limit.** `WHERE e.depth < 12` always stops but returns junk rows down to the limit.
- **A visited path.** Refuse a child already on this branch. Bolt may still appear under two assemblies.
- **UNION over UNION ALL.** Drops repeated rows so a loop ends unless a column like depth changes each round.

In PostgreSQL an array holds the path. Version 14 added a CYCLE clause that keeps it for you and marks the row that closes a loop.

```sql
WITH RECURSIVE explode(part, qty, path) AS (
  SELECT 'rotavator'::text, 1, ARRAY['rotavator'::text]
  UNION ALL
  SELECT b.child, e.qty * b.qty, e.path || b.child
  FROM explode e JOIN bom b ON b.parent = e.part
  WHERE NOT b.child = ANY (e.path)
    AND cardinality(e.path) < 15
)
SELECT * FROM explode;

WITH RECURSIVE explode(part, qty) AS (
  SELECT 'rotavator'::text, 1
  UNION ALL
  SELECT b.child, e.qty * b.qty
  FROM explode e JOIN bom b ON b.parent = e.part
) CYCLE part SET looped USING visited
SELECT * FROM explode WHERE NOT looped;
```

| Database | Built In Guard | Error When It Trips |
|---|---|---|
| SQL Server | MAXRECURSION 100 | Msg 530 maximum recursion 100 has been exhausted |
| MySQL 8 | cte_max_recursion_depth 1000 | Error 3636 Recursive query aborted after 1001 iterations |
| PostgreSQL and SQLite | None | Runs until a disk or timeout stops it |

---

## 10. Data Modifying CTEs in PostgreSQL

PostgreSQL lets INSERT and UPDATE and DELETE sit inside WITH and pass rows on through RETURNING.

```sql
WITH moved AS (
  DELETE FROM dispatches
  WHERE dispatched_on < DATE '2025-04-01'
  RETURNING *
)
INSERT INTO dispatches_archive
SELECT * FROM moved;
```

- One statement means one transaction so rows cannot be deleted and never archived.
- All parts share one snapshot. The main query sees the deleted rows only through RETURNING.
- Never change one row in two parts. Which change wins is not defined.

MySQL and SQLite allow only SELECT steps inside WITH.

---

## 11. CTE Support Across Databases

Every major relational database supports CTEs today. Older servers still differ.

| Database | Since | Recursive Form and Notes |
|---|---|---|
| PostgreSQL | 8.4 | WITH RECURSIVE. MATERIALIZED from 12 and CYCLE from 14 |
| MySQL | 8.0 | WITH RECURSIVE. Version 5.7 has no CTEs |
| MariaDB | 10.2 | WITH RECURSIVE |
| SQLite | 3.8.3 | RECURSIVE is optional |
| SQL Server | 2005 | No RECURSIVE word. End the previous statement with a semicolon |
| Oracle | 9i Release 2 | Recursive from 11g Release 2 with no RECURSIVE word |

MySQL takes column types from the anchor alone. An 11 character path column then fails in strict mode once the path grows. Cast it wide in the anchor.

```sql
WITH RECURSIVE explode(part, path) AS (
  SELECT 'rotavator', CAST('/rotavator/' AS CHAR(500))
  UNION ALL
  SELECT b.child, CONCAT(e.path, b.child, '/')
  FROM explode e JOIN bom b ON b.parent = e.part
)
SELECT * FROM explode;
```

```plaintext
Without the CAST
ERROR 1406 (22001): Data too long for column 'path' at row 1
```

---

## 12. A Real Story: The Gearbox That Held Itself

Faridabad in Haryana has hundreds of small units that make tractor parts and farm machines.

One firm there builds rotavators for about 300 dealers. Owner Pardeep Sangwan ran planning on PostgreSQL 15. Developer Suman Narwal wrote a nightly job that exploded the bill of materials into a cutting list for the blade shop. Her recursive CTE carried a path column and sorted by it. It had no depth limit because a rotavator is only four levels deep.

In September a planner keyed in a new 48 blade model by hand and typed one row backwards. It said the side cover contained the gearbox while another row said the reverse.

![One row typed backwards made the side cover hold the gearbox. The nightly explosion looped until sort files filled the temp disk and 70 workers waited](../images/cte/story.png)

*One backwards row turned a four level tree into an endless loop.*

The job started at 1 AM and went round the loop all night. The path grew each lap so even UNION would not have caught a repeat. To sort by path PostgreSQL kept every row in sort files. At 4:50 AM the 300 GB temp disk was full and the job failed. The 70 workers of the morning shift waited until 11 AM while planners counted blades from drawings.

> 💡 **Step by Step**
> 
> - Suman reran the explosion with a depth limit of 10 and saw gearbox rows at every level.
> - She deleted the backwards row.
> - She added `CYCLE part SET looped USING visited` and a depth limit of 15.
> - The job now stops before printing if any row comes back looped.
> - The planning app refuses a bom row whose child already sits above its parent.
> - She set temp_file_limit and a 15 minute statement_timeout on the job's role.

The job now finishes in about 40 seconds. In October the app refused two more backwards rows as they were typed.

---

## 13. Run Every CTE in SQLite

This demo runs each query above and then breaks the bom on purpose.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
PRAGMA foreign_keys = ON;
CREATE TABLE dealers (
  id   INTEGER PRIMARY KEY,
  name TEXT NOT NULL
);
CREATE TABLE dispatches (
  id            INTEGER PRIMARY KEY,
  dealer_id     INTEGER NOT NULL REFERENCES dealers(id),
  dispatched_on TEXT NOT NULL,
  units         INTEGER NOT NULL
);
CREATE INDEX dispatches_dealer ON dispatches (dealer_id);
CREATE TABLE categories (
  id        INTEGER PRIMARY KEY,
  name      TEXT NOT NULL,
  parent_id INTEGER REFERENCES categories(id)
);
CREATE TABLE staff (
  id         INTEGER PRIMARY KEY,
  name       TEXT NOT NULL,
  role       TEXT NOT NULL,
  manager_id INTEGER REFERENCES staff(id)
);
CREATE TABLE bom (
  parent TEXT NOT NULL,
  child  TEXT NOT NULL,
  qty    INTEGER NOT NULL CHECK (qty > 0),
  PRIMARY KEY (parent, child)
);

INSERT INTO dealers VALUES
  (1, 'Kisan Seva Store'), (2, 'Ganga Tractors'), (3, 'Shiv Agro Works'), (4, 'Bharat Krishi Kendra');
INSERT INTO dispatches (dealer_id, dispatched_on, units) VALUES
  (1, '2026-11-02', 6), (2, '2026-11-02', 4), (3, '2026-11-03', 8), (1, '2026-11-03', 3),
  (4, '2026-11-05', 5), (2, '2026-11-05', 2), (3, '2026-11-06', 7), (1, '2026-11-07', 4),
  (4, '2026-11-07', 1);
INSERT INTO categories VALUES
  (1, 'Tillage', NULL), (2, 'Rotavators', 1), (3, 'Regular duty', 2), (4, 'Heavy duty', 2),
  (5, 'Cultivators', 1), (6, 'Sowing', NULL), (7, 'Seed drills', 6);
INSERT INTO staff VALUES
  (1, 'Pardeep', 'Owner', NULL), (2, 'Jitender', 'Plant head', 1),
  (3, 'Bhupender', 'Production manager', 2), (4, 'Balwan', 'Welding supervisor', 3),
  (5, 'Dharambir', 'Welder', 4), (6, 'Ankush', 'Store keeper', 3), (7, 'Suman', 'Developer', 1);
INSERT INTO bom VALUES
  ('rotavator', 'gearbox', 1), ('rotavator', 'rotor', 1), ('rotavator', 'frame', 1),
  ('gearbox', 'gear_set', 1), ('gearbox', 'side_cover', 1), ('side_cover', 'bolt', 6),
  ('rotor', 'shaft', 1), ('rotor', 'flange', 7), ('flange', 'blade', 6), ('flange', 'bolt', 12);
`);

const show = (title, sql) => {
  const rows = db.prepare(sql).all();
  console.log(`${title} (${rows.length} rows)`);
  if (rows.length) console.log(`  ${Object.keys(rows[0]).join(" | ")}`);
  for (const r of rows) console.log(`  ${Object.values(r).map((v) => (v === null ? "NULL" : String(v))).join(" | ")}`);
  console.log("");
};
const plan = (title, sql) => {
  console.log(title);
  const depth = new Map([[0, 0]]);
  for (const r of db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all()) {
    const d = (depth.get(r.parent) ?? 0) + 1;
    depth.set(r.id, d);
    console.log(`${"  ".repeat(d)}${r.detail}`);
  }
  console.log("");
};

const REPORT = `
  WITH week_units AS (
    SELECT dealer_id, SUM(units) AS units
    FROM dispatches
    WHERE dispatched_on BETWEEN '2026-11-02' AND '2026-11-08'
    GROUP BY dealer_id
  ),
  average AS (
    SELECT AVG(units) AS avg_units FROM week_units
  )
  SELECT d.name, w.units, a.avg_units
  FROM week_units w
  JOIN dealers d ON d.id = w.dealer_id
  CROSS JOIN average a
  WHERE w.units > a.avg_units
  ORDER BY w.units DESC`;
show("Chained CTEs: dealers above the weekly average", REPORT);

show("Date series: units shipped each day with gaps filled", `
  WITH RECURSIVE days(day) AS (
    SELECT '2026-11-02'
    UNION ALL
    SELECT date(day, '+1 day') FROM days WHERE day < '2026-11-08'
  )
  SELECT d.day, COALESCE(SUM(x.units), 0) AS units
  FROM days d
  LEFT JOIN dispatches x ON x.dispatched_on = d.day
  GROUP BY d.day
  ORDER BY d.day`);

show("Category tree walked down from every root", `
  WITH RECURSIVE tree(id, name, depth, path) AS (
    SELECT id, name, 0, name FROM categories WHERE parent_id IS NULL
    UNION ALL
    SELECT c.id, c.name, t.depth + 1, t.path || ' > ' || c.name
    FROM categories c JOIN tree t ON c.parent_id = t.id
  )
  SELECT depth, path FROM tree ORDER BY path`);

show("Manager chain walked up from Dharambir", `
  WITH RECURSIVE chain(id, name, role, manager_id, level) AS (
    SELECT id, name, role, manager_id, 0 FROM staff WHERE name = 'Dharambir'
    UNION ALL
    SELECT s.id, s.name, s.role, s.manager_id, c.level + 1
    FROM staff s JOIN chain c ON s.id = c.manager_id
  )
  SELECT level, name, role FROM chain ORDER BY level`);

const EXPLODE = (guard) => `
  WITH RECURSIVE explode(part, qty, depth, path, looped) AS (
    SELECT 'rotavator', 1, 0, '/rotavator/', 0
    UNION ALL
    SELECT b.child, e.qty * b.qty, e.depth + 1,
           e.path || b.child || '/',
           instr(e.path, '/' || b.child || '/') > 0
    FROM explode e JOIN bom b ON b.parent = e.part
    WHERE ${guard}
  )`;
show("Bill of materials for one rotavator", `
  ${EXPLODE("e.looped = 0")}
  SELECT depth, path, qty FROM explode ORDER BY path`);
show("Leaf parts to issue for an order of 120 rotavators", `
  ${EXPLODE("e.looped = 0")}
  SELECT part, SUM(qty) AS per_unit, SUM(qty) * 120 AS for_order
  FROM explode e
  WHERE NOT EXISTS (SELECT 1 FROM bom b WHERE b.parent = e.part)
  GROUP BY part
  ORDER BY for_order DESC, part`);

db.exec("INSERT INTO bom VALUES ('side_cover', 'gearbox', 1)");
console.log("Saved the swapped row: side_cover contains gearbox");
console.log("");
show("Guarded only by a depth limit of 12", `
  ${EXPLODE("e.depth < 12")}
  SELECT COUNT(*) AS rows_made, MAX(depth) AS deepest FROM explode`);
show("Guarded by the visited path", `
  ${EXPLODE("e.looped = 0")}
  SELECT COUNT(*) AS rows_made, MAX(depth) AS deepest FROM explode`);
show("Rows the path guard marked as a loop", `
  ${EXPLODE("e.looped = 0")}
  SELECT path FROM explode WHERE looped = 1`);
db.exec("DELETE FROM bom WHERE parent = 'side_cover' AND child = 'gearbox'");

const ONE_DEALER = "SELECT SUM(units) AS units FROM week WHERE dealer_id = 3";
show("Units for Shiv Agro Works through a CTE", `WITH week AS (SELECT * FROM dispatches) ${ONE_DEALER}`);
plan("Plan: CTE read once is folded into the query", `WITH week AS (SELECT * FROM dispatches) ${ONE_DEALER}`);
plan("Plan: the same CTE written AS MATERIALIZED", `WITH week AS MATERIALIZED (SELECT * FROM dispatches) ${ONE_DEALER}`);
plan("Plan: dealer report that reads week_units twice", REPORT);
```

Save the file as cte.mjs and run `node cte.mjs` in a terminal.

```plaintext
Chained CTEs: dealers above the weekly average (2 rows)
  name | units | avg_units
  Shiv Agro Works | 15 | 10
  Kisan Seva Store | 13 | 10

Date series: units shipped each day with gaps filled (7 rows)
  day | units
  2026-11-02 | 10
  2026-11-03 | 11
  2026-11-04 | 0
  2026-11-05 | 7
  2026-11-06 | 7
  2026-11-07 | 5
  2026-11-08 | 0

Category tree walked down from every root (7 rows)
  depth | path
  0 | Sowing
  1 | Sowing > Seed drills
  0 | Tillage
  1 | Tillage > Cultivators
  1 | Tillage > Rotavators
  2 | Tillage > Rotavators > Heavy duty
  2 | Tillage > Rotavators > Regular duty

Manager chain walked up from Dharambir (5 rows)
  level | name | role
  0 | Dharambir | Welder
  1 | Balwan | Welding supervisor
  2 | Bhupender | Production manager
  3 | Jitender | Plant head
  4 | Pardeep | Owner

Bill of materials for one rotavator (11 rows)
  depth | path | qty
  0 | /rotavator/ | 1
  1 | /rotavator/frame/ | 1
  1 | /rotavator/gearbox/ | 1
  2 | /rotavator/gearbox/gear_set/ | 1
  2 | /rotavator/gearbox/side_cover/ | 1
  3 | /rotavator/gearbox/side_cover/bolt/ | 6
  1 | /rotavator/rotor/ | 1
  2 | /rotavator/rotor/flange/ | 7
  3 | /rotavator/rotor/flange/blade/ | 42
  3 | /rotavator/rotor/flange/bolt/ | 84
  2 | /rotavator/rotor/shaft/ | 1

Leaf parts to issue for an order of 120 rotavators (5 rows)
  part | per_unit | for_order
  bolt | 90 | 10800
  blade | 42 | 5040
  frame | 1 | 120
  gear_set | 1 | 120
  shaft | 1 | 120

Saved the swapped row: side_cover contains gearbox

Guarded only by a depth limit of 12 (1 rows)
  rows_made | deepest
  30 | 12

Guarded by the visited path (1 rows)
  rows_made | deepest
  12 | 3

Rows the path guard marked as a loop (1 rows)
  path
  /rotavator/gearbox/side_cover/gearbox/

Units for Shiv Agro Works through a CTE (1 rows)
  units
  15

Plan: CTE read once is folded into the query
  SEARCH dispatches USING INDEX dispatches_dealer (dealer_id=?)

Plan: the same CTE written AS MATERIALIZED
  MATERIALIZE week
    SCAN dispatches
  SCAN week

Plan: dealer report that reads week_units twice
  MATERIALIZE week_units
    SCAN dispatches USING INDEX dispatches_dealer
  MATERIALIZE average
    SCAN week_units
  SCAN w
  SEARCH d USING INTEGER PRIMARY KEY (rowid=?)
  SCAN a
  USE TEMP B-TREE FOR ORDER BY
```

Here is what each part of the code does.

1. **The tables.** A week of dispatches plus categories and staff that point to themselves and a bom with quantities.
2. **EXPLODE.** Builds the bill of materials with a path and a looped flag. The guard passed in decides how recursion stops.
3. **The backwards row.** Makes a loop for the three guarded runs and is then deleted.

The depth limit returned 30 rows with junk down to level 12. The path guard gave the 11 real rows plus one row that names the loop. AS MATERIALIZED turned an index search into a full scan. The report stored week_units once because two steps read it.

Try these changes yourself.

1. Flip the join in the chain query to list everyone below Bhupender.
2. Write a where used query that starts from bolt.
3. Add AS NOT MATERIALIZED to week_units in the report and compare the plan.

---

## 14. Common Mistakes

These slip through because test data is clean.

- No depth limit or path check on a tree people edit by hand.
- Aggregates in the recursive part instead of the outer query.
- Assuming every database stores CTEs or every database inlines them.
- A MySQL path column with no wide CAST in the anchor.
- Relying on UNION to stop a loop while carrying a depth column.

---

## 15. Interview Questions

These come up in SQL rounds for backend roles.

| Question | Short Answer |
|---|---|
| What is a CTE? | A named result in a WITH clause that lasts for one statement. |
| CTE or subquery? | Same power. A CTE reads top down and can be read twice or be recursive. |
| CTE or temporary table? | A temporary table outlives the statement and can be indexed. |
| What changed in PostgreSQL 12? | CTEs referenced once with no side effects are inlined unless marked MATERIALIZED. |
| What are the parts of a recursive CTE? | An anchor that runs once and a recursive part after UNION ALL. |
| How do you stop a recursive loop? | Track the visited path or cap the depth. PostgreSQL 14 has CYCLE. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- WITH names each step so a statement reads from the top.
- A later CTE can read earlier ones and one CTE can be read twice.
- PostgreSQL 12 inlines single use CTEs and MATERIALIZED forces storage.
- A recursive CTE is an anchor plus a recursive part joined by UNION ALL.
- Multiply quantities down the path and sum them outside.
- Guard every recursion with a visited path or a depth limit.

The next lesson **Window Functions** ranks and compares rows inside groups while keeping every row in the result.
