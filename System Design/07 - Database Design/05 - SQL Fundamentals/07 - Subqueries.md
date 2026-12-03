# Subqueries

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/subqueries

A subquery is a SELECT written inside another SQL statement. It answers a small question so the outer statement can answer the big one. Subqueries filter rows and build temporary tables and fill in single values. They are easy to write and easy to get quietly wrong. One finds two rows where you expected one. Another runs once for every row of a big table.

![Subqueries in WHERE and FROM and SELECT and HAVING with one value per row in SELECT](../images/subqueries/overview.png)

*Four places to put a query inside a query.*

This lesson covers those four places and the one row rule. Then come IN and ANY and ALL and EXISTS for business rules. You will see correlated subqueries and how to rewrite them. Derived tables and LATERAL and subqueries inside UPDATE and DELETE follow. A labour contractor in Pithampur shows what one LIMIT 1 cost.

---

## 1. Understanding the Words

You will meet these terms in plans and interviews.

| Term | Meaning |
|---|---|
| Subquery | A SELECT inside another statement. Also called an inner query |
| Scalar subquery | Used as one value so it returns one column and one row or none |
| Derived table | A subquery in FROM that the outer query reads like a table |
| Uncorrelated | Uses only its own tables so it can run once |
| Correlated | Reads a column of the outer row so its answer changes per row |
| LATERAL | A derived table allowed to read tables listed before it |

> 💡 **Think of It Like This**
> 
> Think about a state selection committee picking a squad. The chairman wants batters whose average beats the team average. A clerk writes the team average on the board once and checks each name against it.
> 
> Next he wants bowlers who beat their own zone average. Each player now needs a different figure. A sharp clerk prepares one sheet of zone averages in advance.
> 
> For the keeper slot he asks whether a player kept wicket in any match. So the clerk flips the scorebook and stops at the first one.
> 
> **The chairman's question is the outer query and each small calculation is a subquery. The number on the board is an uncorrelated scalar subquery. Looking up a zone per player is a correlated subquery. That sheet prepared in advance is a derived table. Stopping at the first match is EXISTS.**

---

## 2. Four Places a Subquery Can Sit

The examples use a contractor's payroll tables. Attendance has one row per worker per day.

```sql
SELECT name FROM workers
WHERE id IN (SELECT worker_id FROM disputes WHERE status = 'open');

SELECT w.name, t.days, t.ot
FROM workers w
JOIN (SELECT worker_id, COUNT(*) AS days, SUM(ot_hours) AS ot
      FROM attendance GROUP BY worker_id) t ON t.worker_id = w.id;

SELECT w.name,
       (SELECT COUNT(*) FROM advances v WHERE v.worker_id = w.id) AS advances
FROM workers w;

SELECT w.name, COUNT(*) AS days
FROM attendance a JOIN workers w ON w.id = a.worker_id
GROUP BY w.id
HAVING COUNT(*) < (SELECT COUNT(*) * 1.0 / COUNT(DISTINCT worker_id)
                   FROM attendance);
```

- **WHERE.** The subquery gives a list for IN or a yes or no for EXISTS or one value to compare.
- **FROM.** The result is a derived table. MySQL and PostgreSQL before version 16 insist on an alias such as t.
- **SELECT.** One value per outer row. Mangilal took no advance and shows 0 because COUNT over nothing is 0.
- **HAVING.** Each group meets a figure from the whole table. Only Sushila worked fewer than the average of 25 days.

---

## 3. Scalar Subqueries and the One Row Rule

A scalar subquery stands in for one value. The database cannot know in advance how many rows it will find.

![Zero rows give NULL and one row gives its value. Two rows stop PostgreSQL and MySQL while SQLite uses the first](../images/subqueries/scalar-rule.png)

*Only the middle column is safe by design.*

Wage rates now keep history so each grade has an April row and an October row. A lookup on grade alone finds two.

```sql
SELECT a.work_date,
       (SELECT r.daily_rate FROM wage_rates r WHERE r.grade = w.grade) AS rate
FROM attendance a JOIN workers w ON w.id = a.worker_id;
```

```plaintext
PostgreSQL  ERROR: more than one row returned by a subquery used as an expression
MySQL       ERROR 1242 (21000): Subquery returns more than 1 row
SQLite      no error and the April rate of ₹432 on every row
```

The tempting fix is LIMIT 1. Without ORDER BY it returns whichever row the engine reads first. The real fix names the row you mean.

```sql
SELECT a.work_date,
       (SELECT r.daily_rate
        FROM wage_rates r
        WHERE r.grade = w.grade
          AND r.from_date <= a.work_date
        ORDER BY r.from_date DESC
        LIMIT 1) AS rate
FROM attendance a JOIN workers w ON w.id = a.worker_id;
```

This picks the newest rate in force on each work date. A UNIQUE key on grade and from_date stops two rates starting on one day.

> **Golden Rule**
> 
> Make a scalar subquery return one row by design through a key or an ORDER BY that names the row. Never add LIMIT 1 just to silence the error.

---

## 4. IN and ANY and ALL

These compare one value with a whole column from a subquery.

```sql
SELECT worker_id FROM payslips
WHERE gross > ALL (SELECT gross FROM payslips WHERE plant = 'Axle');
```

| Form | TRUE When | Empty List |
|---|---|---|
| IN or = ANY | Equal to some value | FALSE |
| NOT IN or <> ALL | Different from every value | TRUE |
| > ANY | Above the smallest value | FALSE |
| > ALL | Above every value | TRUE |

- **IN acts as a semi join.** A worker with three open disputes still appears once.
- **NOT IN breaks on a NULL in the list.** The Joins lesson showed this and <> ALL shares the trap.
- **SQLite has no ANY or ALL.** The other big databases support both.

People often swap > ALL for a comparison with MAX. The two disagree on an empty list.

![With no Paint workers ALL passes all 6 slips while MAX gives NULL and passes none](../images/subqueries/all-empty.png)

*Same question and opposite answers on an empty plant.*

MAX also skips NULL while ALL can turn UNKNOWN on one. Decide what an empty list should mean. In SQLite a NOT EXISTS that looks for a value you fail to beat matches ALL on an empty list.

---

## 5. EXISTS and NOT EXISTS for Business Rules

EXISTS asks whether at least one matching row is there. It reads like a rule a manager says out loud.

```sql
SELECT name FROM workers w
WHERE EXISTS (SELECT 1 FROM disputes d
              WHERE d.worker_id = w.id AND d.status = 'open');

SELECT name FROM workers w
WHERE NOT EXISTS (SELECT 1 FROM attendance a
                  WHERE a.worker_id = w.id AND a.work_date >= '2026-10-15');

SELECT name FROM workers w
WHERE NOT EXISTS (
  SELECT 1 FROM modules m
  WHERE NOT EXISTS (SELECT 1 FROM trainings t
                    WHERE t.worker_id = w.id AND t.module = m.code));
```

- **Hold a payslip.** Dilip has an open dispute so his slip waits.
- **Spot people who stopped coming.** Sushila left after 14 October and Mangilal never punched in.
- **Allow the press line.** No module exists that this worker has not finished. That is relational division and Kanta and Gopal pass.

EXISTS never reads its select list so SELECT 1 and SELECT * cost the same. `HAVING COUNT(*) = (SELECT COUNT(*) FROM modules)` matches the division only while trainings cannot hold duplicates.

A guard like INSERT ... SELECT ... WHERE NOT EXISTS can still let duplicates in. At the default isolation of PostgreSQL two sessions can both see no row and both insert. Only a UNIQUE key stops the second.

---

## 6. Correlated and Uncorrelated Subqueries

The difference is whether the inner query reads a column of the outer row.

![The uncorrelated kind runs once while the correlated kind can run for each of 31,200 attendance rows](../images/subqueries/correlated.png)

*One inner run against one run per row.*

SQLite labels both kinds in its plan. These lines come from the demo.

```plaintext
ot_hours > (SELECT AVG(ot_hours) FROM attendance)
  SCAN attendance
  SCALAR SUBQUERY 1
    SCAN attendance

rate in force on each work date with no index
  SCAN a
  CORRELATED SCALAR SUBQUERY 1
    SCAN r
    USE TEMP B-TREE FOR ORDER BY

after CREATE UNIQUE INDEX wage_rates_grade_from ON wage_rates (grade, from_date)
  CORRELATED SCALAR SUBQUERY 1
    SEARCH r USING INDEX wage_rates_grade_from (grade=? AND from_date<?)
```

The average is worked out once. Each attendance row reruns the rate lookup and at first scans and sorts the rate table. An index makes each run one quick search and its order removes the sort.

So a correlated subquery is a loop and not a crime. 31,200 index searches are fine while 31,200 table scans are not.

---

## 7. Rewriting a Correlated Subquery

Many correlated subqueries become a join to a grouped result. This one counts days on which a worker beat his own average overtime.

```sql
SELECT COUNT(*) FROM attendance a
WHERE a.ot_hours > (SELECT AVG(b.ot_hours) FROM attendance b
                    WHERE b.worker_id = a.worker_id);

SELECT COUNT(*) FROM attendance a
JOIN (SELECT worker_id, AVG(ot_hours) AS avg_ot
      FROM attendance GROUP BY worker_id) t ON t.worker_id = a.worker_id
WHERE a.ot_hours > t.avg_ot;
```

Both return 60. The first computes an average for each of 150 rows while the second groups once. Optimizers already rewrite some forms.

| Database | What the Optimizer Rewrites |
|---|---|
| PostgreSQL | IN and EXISTS become semi joins and NOT EXISTS an anti join. NOT IN and scalar ones stay a SubPlan |
| MySQL 8 | Semi joins and anti joins likewise. Scalar ones only with subquery_to_derived which is off by default |
| SQL Server and Oracle | Most correlated forms into joins |
| SQLite | Recent versions turn EXISTS into a join. Scalar ones stay loops |

Read EXPLAIN before rewriting by hand. If it already shows a join then keep the version that reads better.

---

## 8. Derived Tables and LATERAL

A derived table is the clean fix for the double counting from the Joins lesson. Joining attendance and advances at once gave Bherulal 52 days and ₹65,000 of advances. He worked 26 days and took ₹2,500.

```sql
SELECT w.name, t.days, v.advance
FROM workers w
JOIN (SELECT worker_id, COUNT(*) AS days
      FROM attendance GROUP BY worker_id) t ON t.worker_id = w.id
JOIN (SELECT worker_id, SUM(amount) AS advance
      FROM advances GROUP BY worker_id) v ON v.worker_id = w.id;
```

- **Derived Table per Child**: Each child is grouped once by the join key and then joined. One pass per table.
- **Scalar Subquery per Column**: Also avoids the fan out but runs per worker for each column. Index the child key.

A plain derived table cannot see tables listed before it. LATERAL lifts that limit so the subquery runs per outer row and may return many rows and columns.

```sql
SELECT w.name, v.amount
FROM workers w
LEFT JOIN LATERAL (
  SELECT amount FROM advances
  WHERE worker_id = w.id
  ORDER BY id DESC
  LIMIT 2
) v ON true;
```

This lists the last two advances of each worker. PostgreSQL and MySQL 8.0.14 or newer support LATERAL. SQL Server uses CROSS APPLY and OUTER APPLY. SQLite has neither.

---

## 9. Subqueries in UPDATE and DELETE

A subquery can supply the new value or pick the rows to change.

```sql
UPDATE payslips
SET advance = (SELECT SUM(amount) FROM advances v
               WHERE v.worker_id = payslips.worker_id);
```

Gopal and Rukmani and Sushila took no advance. SUM over no rows is NULL so their net pay became NULL. Wrap the subquery in COALESCE with 0 or add WHERE EXISTS so only matching rows change.

A device that sent one punch twice left a duplicate. This keeps the first punch per worker and day.

```sql
DELETE FROM attendance
WHERE id NOT IN (SELECT MIN(id) FROM attendance
                 GROUP BY worker_id, work_date);
```

SQLite and PostgreSQL run it as written. MySQL refuses because the subquery reads the table being changed.

```plaintext
ERROR 1093 (HY000): You can't specify target table 'attendance' for update in FROM clause
```

```sql
DELETE FROM attendance
WHERE id NOT IN (
  SELECT keep_id FROM (
    SELECT MIN(id) AS keep_id FROM attendance
    GROUP BY worker_id, work_date
  ) AS k
);
```

The GROUP BY forces MySQL to build k first. A simple derived table could be merged back and fail the same way. A UNIQUE key on worker_id and work_date then keeps duplicates out.

---

## 10. When Nesting Gets Hard to Read

One level of nesting reads well. By the third a reader starts at the innermost line and works outwards.

```sql
SELECT w.name FROM workers w
WHERE w.id IN (
  SELECT t.worker_id FROM (
    SELECT worker_id, SUM(ot_hours) AS ot FROM attendance GROUP BY worker_id
  ) t
  WHERE t.ot > (SELECT AVG(x.ot) FROM (
    SELECT SUM(ot_hours) AS ot FROM attendance GROUP BY worker_id
  ) x)
);
```

- The per worker total appears twice and both copies must change together.
- It runs from the inside out while people read from the top down.
- Debugging means copying out each inner block to run it alone.

A CTE names each step at the top so the same query reads in order. Questions like the top two earners per plant go further with window functions. Both get their own lessons next.

---

## 11. A Real Story: The LIMIT 1 That Paid the Old Rate

Pithampur in Dhar district of Madhya Pradesh is a large auto parts cluster near Indore. Many of its plants hire through labour contractors.

One contractor there supplies about 1,200 workers to 9 plants and pays for a cycle from the 21st to the 20th. Owner Jitendra Mukati ran payroll on a MySQL app built by developer Pallavi Sitole. Its wage_rates table held one row per grade that staff edited at each minimum wage revision.

The auditor wanted old rates kept for back pay claims. So in September Pallavi saved each revision as a new row with a from_date. On 1 October every grade rose by ₹15 a day. The payroll query still fetched the rate on grade alone.

On the night of 21 October the run stopped with error 1242 and wages were due next morning. Pallavi added LIMIT 1 and the run finished. MySQL happened to read the April row first.

![Two rows per grade led to error 1242 and a LIMIT 1 with no ORDER BY. 1,200 workers got the April rate and a notice followed](../images/subqueries/story.png)

*A quick fix that paid every October day at the April rate.*

A union member compared his slip with the revised rate list. The shortfall came to ₹3,06,000 and the labour office sent a notice.

> 💡 **Step by Step**
> 
> - Pallavi ran the inner query alone for each grade and found two rows everywhere.
> - She replaced LIMIT 1 with the rate in force on each work date.
> - A UNIQUE key on grade and from_date now stops two rates starting on one day.
> - EXPLAIN showed a scan of wage_rates per attendance row so that key doubles as the index.
> - Before each run a NOT EXISTS check lists attendance rows with no rate in force.
> - Jitendra paid the difference as arrears and sent the workings to the labour office.

The arrears went out on 5 November. Payroll tests now cover a cycle that crosses a revision date.

---

## 12. Run Every Subquery in SQLite

This demo builds the payroll tables and runs each query above.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
PRAGMA foreign_keys = ON;
CREATE TABLE workers (
  id    INTEGER PRIMARY KEY,
  name  TEXT NOT NULL,
  grade TEXT NOT NULL,
  plant TEXT NOT NULL
);
CREATE TABLE wage_rates (
  id         INTEGER PRIMARY KEY,
  grade      TEXT NOT NULL,
  from_date  TEXT NOT NULL,
  daily_rate INTEGER NOT NULL
);
CREATE TABLE attendance (
  id        INTEGER PRIMARY KEY,
  worker_id INTEGER NOT NULL REFERENCES workers(id),
  work_date TEXT NOT NULL,
  ot_hours  INTEGER NOT NULL
);
CREATE TABLE advances (
  id        INTEGER PRIMARY KEY,
  worker_id INTEGER NOT NULL REFERENCES workers(id),
  amount    INTEGER NOT NULL
);
CREATE TABLE disputes (
  id        INTEGER PRIMARY KEY,
  worker_id INTEGER NOT NULL REFERENCES workers(id),
  status    TEXT NOT NULL
);
CREATE TABLE modules (code TEXT PRIMARY KEY);
CREATE TABLE trainings (
  worker_id INTEGER NOT NULL REFERENCES workers(id),
  module    TEXT NOT NULL REFERENCES modules(code),
  PRIMARY KEY (worker_id, module)
);
CREATE TABLE payslips (
  worker_id INTEGER PRIMARY KEY REFERENCES workers(id),
  plant     TEXT NOT NULL,
  days      INTEGER NOT NULL,
  gross     INTEGER NOT NULL,
  advance   INTEGER DEFAULT 0
);

INSERT INTO workers VALUES
  (1, 'Bherulal', 'unskilled', 'Axle'), (2, 'Kanta', 'semiskilled', 'Axle'), (3, 'Gopal', 'skilled', 'Axle'),
  (4, 'Rukmani', 'unskilled', 'Brake'), (5, 'Dilip', 'skilled', 'Brake'), (6, 'Sushila', 'semiskilled', 'Brake'),
  (7, 'Mangilal', 'unskilled', 'Brake');
INSERT INTO wage_rates VALUES
  (1, 'unskilled', '2026-04-01', 432), (2, 'semiskilled', '2026-04-01', 470), (3, 'skilled', '2026-04-01', 520),
  (4, 'unskilled', '2026-10-01', 447), (5, 'semiskilled', '2026-10-01', 485), (6, 'skilled', '2026-10-01', 535);
INSERT INTO advances (worker_id, amount) VALUES (1, 1000), (1, 1500), (2, 2000), (5, 3000);
INSERT INTO disputes (worker_id, status) VALUES (2, 'closed'), (5, 'open');
INSERT INTO modules VALUES ('fire'), ('ppe'), ('press');
INSERT INTO trainings VALUES (1, 'fire'), (1, 'ppe'), (2, 'fire'), (2, 'ppe'), (2, 'press'),
  (3, 'fire'), (3, 'ppe'), (3, 'press'), (5, 'press');
`);

const cycle = [];
for (let d = 21; d <= 30; d++) cycle.push(`2026-09-${d}`);
for (let d = 1; d <= 20; d++) cycle.push(`2026-10-${String(d).padStart(2, "0")}`);
const punch = db.prepare("INSERT INTO attendance (worker_id, work_date, ot_hours) VALUES (?, ?, ?)");
db.exec("BEGIN");
cycle.forEach((day, i) => {
  for (let w = 1; w <= 6; w++) {
    if ((i + w) % 7 === 0) continue;
    if (w === 6 && day >= "2026-10-15") continue;
    punch.run(w, day, (i * w) % 4);
  }
});
db.exec("COMMIT");

const all = (sql) => db.prepare(sql).all();
const MONEY = new Set(["gross", "advance", "net", "first_row", "latest", "correct", "short"]);
const cell = ([k, v]) => (v === null ? "NULL" : MONEY.has(k) ? `₹${v.toLocaleString("en-IN")}` : String(v));
const show = (title, sql) => {
  const rows = all(sql);
  console.log(`${title} (${rows.length} rows)`);
  if (rows.length) console.log(`  ${Object.keys(rows[0]).join(" | ")}`);
  for (const r of rows) console.log(`  ${Object.entries(r).map(cell).join(" | ")}`);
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

show("WHERE: workers with an open dispute", `
  SELECT name FROM workers
  WHERE id IN (SELECT worker_id FROM disputes WHERE status = 'open')`);
show("FROM: days and overtime per worker", `
  SELECT w.name, t.days, t.ot FROM workers w
  JOIN (SELECT worker_id, COUNT(*) AS days, SUM(ot_hours) AS ot
        FROM attendance GROUP BY worker_id) t ON t.worker_id = w.id
  ORDER BY w.id`);
show("SELECT: advances taken by each worker", `
  SELECT w.name, (SELECT COUNT(*) FROM advances v WHERE v.worker_id = w.id) AS advances
  FROM workers w ORDER BY w.id`);
show("HAVING: workers below the average days", `
  SELECT w.name, COUNT(*) AS days FROM attendance a JOIN workers w ON w.id = a.worker_id
  GROUP BY w.id
  HAVING COUNT(*) < (SELECT COUNT(*) * 1.0 / COUNT(DISTINCT worker_id) FROM attendance)`);

const scalar = (grade) => db.prepare(`SELECT (SELECT daily_rate FROM wage_rates WHERE grade = '${grade}') AS r`).get().r ?? "NULL";
console.log(`Scalar subquery that finds 2 rates: ${scalar("unskilled")}`);
console.log(`Scalar subquery that finds 0 rates: ${scalar("trainee")}`);
console.log("");

show("Pay for the wage cycle three ways", `
  SELECT w.name, COUNT(*) AS days,
    SUM((SELECT r.daily_rate FROM wage_rates r WHERE r.grade = w.grade)) AS first_row,
    SUM((SELECT r.daily_rate FROM wage_rates r WHERE r.grade = w.grade
         ORDER BY r.from_date DESC LIMIT 1)) AS latest,
    SUM((SELECT r.daily_rate FROM wage_rates r WHERE r.grade = w.grade
         AND r.from_date <= a.work_date ORDER BY r.from_date DESC LIMIT 1)) AS correct
  FROM attendance a JOIN workers w ON w.id = a.worker_id
  GROUP BY w.id ORDER BY w.id`);

db.exec(`
  INSERT INTO payslips (worker_id, plant, days, gross)
  SELECT w.id, w.plant, COUNT(*),
         SUM((SELECT r.daily_rate FROM wage_rates r WHERE r.grade = w.grade
              AND r.from_date <= a.work_date ORDER BY r.from_date DESC LIMIT 1))
  FROM attendance a JOIN workers w ON w.id = a.worker_id
  GROUP BY w.id`);
try {
  all("SELECT worker_id FROM payslips WHERE gross > ALL (SELECT gross FROM payslips WHERE plant = 'Axle')");
} catch (err) {
  console.log(`> ALL in SQLite: ${err.message}`);
}
console.log("");
for (const plant of ["Axle", "Paint"]) {
  show(`Above every ${plant} slip with MAX`, `
    SELECT worker_id, gross FROM payslips
    WHERE gross > (SELECT MAX(gross) FROM payslips WHERE plant = '${plant}')`);
  show(`Above every ${plant} slip with NOT EXISTS`, `
    SELECT worker_id, gross FROM payslips s
    WHERE NOT EXISTS (SELECT 1 FROM payslips p WHERE p.plant = '${plant}' AND p.gross >= s.gross)`);
}

show("EXISTS: hold the slip while a dispute is open", `
  SELECT name FROM workers w
  WHERE EXISTS (SELECT 1 FROM disputes d WHERE d.worker_id = w.id AND d.status = 'open')`);
show("NOT EXISTS: no punch in the last six days", `
  SELECT name FROM workers w
  WHERE NOT EXISTS (SELECT 1 FROM attendance a
                    WHERE a.worker_id = w.id AND a.work_date >= '2026-10-15')`);
show("Press line: every module done with double NOT EXISTS", `
  SELECT name FROM workers w
  WHERE NOT EXISTS (SELECT 1 FROM modules m
                    WHERE NOT EXISTS (SELECT 1 FROM trainings t
                                      WHERE t.worker_id = w.id AND t.module = m.code))`);
show("Press line: every module done with GROUP BY", `
  SELECT w.name FROM workers w JOIN trainings t ON t.worker_id = w.id
  GROUP BY w.id HAVING COUNT(*) = (SELECT COUNT(*) FROM modules)`);

const ABOVE_OWN_AVG = `
  SELECT COUNT(*) AS days FROM attendance a
  WHERE a.ot_hours > (SELECT AVG(b.ot_hours) FROM attendance b WHERE b.worker_id = a.worker_id)`;
const ABOVE_OWN_AVG_JOIN = `
  SELECT COUNT(*) AS days FROM attendance a
  JOIN (SELECT worker_id, AVG(ot_hours) AS avg_ot FROM attendance GROUP BY worker_id) t
    ON t.worker_id = a.worker_id
  WHERE a.ot_hours > t.avg_ot`;
show("Days above the worker's own average overtime (correlated)", ABOVE_OWN_AVG);
show("Days above the worker's own average overtime (derived table)", ABOVE_OWN_AVG_JOIN);

plan("Plan: uncorrelated scalar subquery", "SELECT id FROM attendance WHERE ot_hours > (SELECT AVG(ot_hours) FROM attendance)");
plan("Plan: correlated average", ABOVE_OWN_AVG);
plan("Plan: derived table of averages", ABOVE_OWN_AVG_JOIN);
plan("Plan: EXISTS turned into a join", "SELECT name FROM workers w WHERE EXISTS (SELECT 1 FROM disputes d WHERE d.worker_id = w.id)");
const RATE_SQL = `
  SELECT a.id, (SELECT r.daily_rate FROM wage_rates r WHERE r.grade = w.grade
                AND r.from_date <= a.work_date ORDER BY r.from_date DESC LIMIT 1) AS rate
  FROM attendance a JOIN workers w ON w.id = a.worker_id`;
plan("Plan: rate lookup with no index", RATE_SQL);
db.exec("CREATE UNIQUE INDEX wage_rates_grade_from ON wage_rates (grade, from_date)");
plan("Plan: rate lookup after the unique index", RATE_SQL);

show("Days and advances joined at once", `
  SELECT w.name, COUNT(a.id) AS days, SUM(v.amount) AS advance
  FROM workers w
  JOIN attendance a ON a.worker_id = w.id
  JOIN advances v ON v.worker_id = w.id
  GROUP BY w.id ORDER BY w.id`);
show("Days and advances summed first", `
  SELECT w.name, t.days, v.advance
  FROM workers w
  JOIN (SELECT worker_id, COUNT(*) AS days FROM attendance GROUP BY worker_id) t ON t.worker_id = w.id
  JOIN (SELECT worker_id, SUM(amount) AS advance FROM advances GROUP BY worker_id) v ON v.worker_id = w.id
  ORDER BY w.id`);

db.exec("UPDATE payslips SET advance = (SELECT SUM(amount) FROM advances v WHERE v.worker_id = payslips.worker_id)");
show("UPDATE with a bare subquery", "SELECT worker_id, gross, advance, gross - advance AS net FROM payslips ORDER BY worker_id");
db.exec("UPDATE payslips SET advance = COALESCE((SELECT SUM(amount) FROM advances v WHERE v.worker_id = payslips.worker_id), 0)");
show("UPDATE with COALESCE", "SELECT worker_id, gross, advance, gross - advance AS net FROM payslips ORDER BY worker_id");
const held = db.prepare("DELETE FROM payslips WHERE worker_id IN (SELECT worker_id FROM disputes WHERE status = 'open')").run();
console.log(`Slips held for open disputes: ${held.changes}`);

const count = () => db.prepare("SELECT COUNT(*) AS n FROM attendance").get().n;
console.log(`Attendance rows: ${count()}`);
db.exec("INSERT INTO attendance (worker_id, work_date, ot_hours) VALUES (3, '2026-10-20', 2)");
console.log(`After the device sent one punch twice: ${count()}`);
const dup = db.prepare(`
  DELETE FROM attendance
  WHERE id NOT IN (SELECT MIN(id) FROM attendance GROUP BY worker_id, work_date)`).run();
console.log(`Duplicates deleted: ${dup.changes} and rows left: ${count()}`);
```

Save the file as subqueries.mjs and run `node subqueries.mjs` in a terminal.

```plaintext
WHERE: workers with an open dispute (1 rows)
  name
  Dilip

FROM: days and overtime per worker (6 rows)
  name | days | ot
  Bherulal | 26 | 37
  Kanta | 26 | 26
  Gopal | 26 | 39
  Rukmani | 26 | 0
  Dilip | 26 | 37
  Sushila | 20 | 20

SELECT: advances taken by each worker (7 rows)
  name | advances
  Bherulal | 2
  Kanta | 1
  Gopal | 0
  Rukmani | 0
  Dilip | 1
  Sushila | 0
  Mangilal | 0

HAVING: workers below the average days (1 rows)
  name | days
  Sushila | 20

Scalar subquery that finds 2 rates: 432
Scalar subquery that finds 0 rates: NULL

Pay for the wage cycle three ways (6 rows)
  name | days | first_row | latest | correct
  Bherulal | 26 | ₹11,232 | ₹11,622 | ₹11,487
  Kanta | 26 | ₹12,220 | ₹12,610 | ₹12,475
  Gopal | 26 | ₹13,520 | ₹13,910 | ₹13,775
  Rukmani | 26 | ₹11,232 | ₹11,622 | ₹11,487
  Dilip | 26 | ₹13,520 | ₹13,910 | ₹13,790
  Sushila | 20 | ₹9,400 | ₹9,700 | ₹9,580

> ALL in SQLite: near "ALL": syntax error

Above every Axle slip with MAX (1 rows)
  worker_id | gross
  5 | ₹13,790

Above every Axle slip with NOT EXISTS (1 rows)
  worker_id | gross
  5 | ₹13,790

Above every Paint slip with MAX (0 rows)

Above every Paint slip with NOT EXISTS (6 rows)
  worker_id | gross
  1 | ₹11,487
  2 | ₹12,475
  3 | ₹13,775
  4 | ₹11,487
  5 | ₹13,790
  6 | ₹9,580

EXISTS: hold the slip while a dispute is open (1 rows)
  name
  Dilip

NOT EXISTS: no punch in the last six days (2 rows)
  name
  Sushila
  Mangilal

Press line: every module done with double NOT EXISTS (2 rows)
  name
  Kanta
  Gopal

Press line: every module done with GROUP BY (2 rows)
  name
  Kanta
  Gopal

Days above the worker's own average overtime (correlated) (1 rows)
  days
  60

Days above the worker's own average overtime (derived table) (1 rows)
  days
  60

Plan: uncorrelated scalar subquery
  SCAN attendance
  SCALAR SUBQUERY 1
    SCAN attendance

Plan: correlated average
  SCAN a
  CORRELATED SCALAR SUBQUERY 1
    SCAN b

Plan: derived table of averages
  CO-ROUTINE t
    SCAN attendance
    USE TEMP B-TREE FOR GROUP BY
  SCAN a
  BLOOM FILTER ON t (worker_id=?)
  SEARCH t USING AUTOMATIC COVERING INDEX (worker_id=?)

Plan: EXISTS turned into a join
  SCAN w
  BLOOM FILTER ON d (worker_id=?)
  SEARCH d EXISTS USING AUTOMATIC PARTIAL COVERING INDEX (worker_id=?)

Plan: rate lookup with no index
  SCAN a
  SEARCH w USING INTEGER PRIMARY KEY (rowid=?)
  CORRELATED SCALAR SUBQUERY 1
    SCAN r
    USE TEMP B-TREE FOR ORDER BY

Plan: rate lookup after the unique index
  SCAN a
  SEARCH w USING INTEGER PRIMARY KEY (rowid=?)
  CORRELATED SCALAR SUBQUERY 1
    SEARCH r USING INDEX wage_rates_grade_from (grade=? AND from_date<?)

Days and advances joined at once (3 rows)
  name | days | advance
  Bherulal | 52 | ₹65,000
  Kanta | 26 | ₹52,000
  Dilip | 26 | ₹78,000

Days and advances summed first (3 rows)
  name | days | advance
  Bherulal | 26 | ₹2,500
  Kanta | 26 | ₹2,000
  Dilip | 26 | ₹3,000

UPDATE with a bare subquery (6 rows)
  worker_id | gross | advance | net
  1 | ₹11,487 | ₹2,500 | ₹8,987
  2 | ₹12,475 | ₹2,000 | ₹10,475
  3 | ₹13,775 | NULL | NULL
  4 | ₹11,487 | NULL | NULL
  5 | ₹13,790 | ₹3,000 | ₹10,790
  6 | ₹9,580 | NULL | NULL

UPDATE with COALESCE (6 rows)
  worker_id | gross | advance | net
  1 | ₹11,487 | ₹2,500 | ₹8,987
  2 | ₹12,475 | ₹2,000 | ₹10,475
  3 | ₹13,775 | ₹0 | ₹13,775
  4 | ₹11,487 | ₹0 | ₹11,487
  5 | ₹13,790 | ₹3,000 | ₹10,790
  6 | ₹9,580 | ₹0 | ₹9,580

Slips held for open disputes: 1
Attendance rows: 150
After the device sent one punch twice: 151
Duplicates deleted: 1 and rows left: 150
```

Here is what each part of the code does.

1. **The tables.** Two rates per grade and a payslips table for the run.
2. **The punch loop.** A weekly off for everyone and no punches for Sushila after 14 October.
3. **show.** Prints the row count and column names and every row.
4. **The pay report.** first_row uses grade alone and latest ignores the date. correct uses the date.
5. **plan.** Prints the EXPLAIN QUERY PLAN tree.
6. **The end.** Both UPDATE versions and the two DELETE statements.

SQLite returned ₹432 for a grade with two rates. first_row underpays each October day by ₹15 and latest overpays each September day. The plans show EXISTS turned into a join and the rate lookup moving from SCAN to SEARCH.

Try these changes yourself.

1. Add an unskilled rate of ₹455 from 15 October and rerun the pay report.
2. Drop the primary key of trainings and give Bherulal a second fire row. Compare both press line answers.
3. Swap COALESCE for WHERE EXISTS in the second UPDATE and check net pay.

---

## 13. Common Mistakes

These pass review because the numbers look close.

- Adding LIMIT 1 without ORDER BY to silence a too many rows error.
- Using NOT IN or <> ALL on a column that can hold NULL.
- Forgetting that > ALL over an empty list is TRUE.
- An UPDATE whose subquery writes NULL into rows with no match.
- No index on the inner column of a correlated subquery.
- Nesting three levels deep when a CTE would read in order.

---

## 14. Interview Questions

Expect these in SQL rounds for backend roles.

| Question | Short Answer |
|---|---|
| What is a correlated subquery? | One that reads the outer row so it can run once per outer row. |
| What if a scalar subquery returns two rows? | PostgreSQL and MySQL raise an error. SQLite uses the first row. |
| EXISTS or IN? | Both are semi joins. NOT EXISTS stays safe with NULL while NOT IN does not. |
| What does > ALL give for an empty subquery? | TRUE for every row while > ANY gives FALSE. |
| How do you find employees paid above their department average? | A correlated subquery or a join to grouped averages. |
| Why does MySQL reject a DELETE whose subquery reads the same table? | Error 1093. Wrap the subquery in a derived table that is built first. |
| What is relational division? | Rows linked to every row of another set. Write it with a double NOT EXISTS. |
| What is a LATERAL join? | A derived table that reads earlier tables in FROM. Good for top N per group. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Subqueries sit in WHERE and FROM and SELECT and HAVING.
- A scalar subquery must find one row or none and none gives NULL.
- LIMIT 1 needs an ORDER BY that names the row you want.
- = ANY is IN and > ALL over nothing is TRUE.
- NOT EXISTS expresses rules and relational division.
- Correlated subqueries loop so index the inner column or rewrite as a join.
- Derived tables pre aggregate children before a join.

The next lesson **CTE** gives each inner query a name so long queries read from top to bottom.
