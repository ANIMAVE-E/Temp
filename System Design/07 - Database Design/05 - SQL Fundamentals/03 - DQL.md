# DQL

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/dql

Data Query Language is the part of SQL that reads data and it comes down to one statement. SELECT feeds every report and dashboard and API list in your app. The traps hide in the order the database runs each clause and in how NULL behaves. A query can run without any error and still return the wrong number.

![Eight steps in order. FROM and WHERE and GROUP BY and HAVING come first. Then SELECT and DISTINCT and ORDER BY and LIMIT. Aliases and aggregates do not exist during the first two](../images/dql/overview.png)

*You write SELECT first but the database runs it fifth.*

This lesson stays on one table. It covers the logical order of clauses and then WHERE and NULL and aggregates and GROUP BY with HAVING. It ends with DISTINCT and ORDER BY and LIMIT and CASE and grouping by day. A two wheeler showroom in Siddipet shows one BETWEEN that skipped the busiest day of the year.

---

## 1. Understanding the Words

These terms come up whenever you read data back.

| Term | Meaning |
|---|---|
| DQL | The SELECT statement. Some books file it under DML |
| Aggregate | A function that folds many rows into one value such as COUNT |
| Alias | A name given to an output column with AS |
| Three valued logic | A test can be TRUE or FALSE or UNKNOWN |
| Half open range | Includes its start and stops just before its end |

> 💡 **Think of It Like This**
> 
> Think about the sports day trophy at a school with four houses. The PT teacher has a register with one line per student and event. First she strikes out absent students. Then she sorts the rest into a pile per house and sets aside any house with fewer than 20 entries.
> 
> Next she writes each house and its total under the heading House Points. She sorts that chart and only the top house gets the trophy. While striking out absentees she cannot judge a house total because no piles exist yet. Nor can she use the heading since it is written last.
> 
> **The register is FROM and striking out absentees is WHERE. Piles are GROUP BY and setting aside small houses is HAVING. The chart with its heading is SELECT with an alias. Sorting it is ORDER BY and the single trophy is LIMIT 1.**

---

## 2. Written Order Versus Logical Order

The table below is the logical order and it decides what each clause can see. The optimizer may reorder the physical work but the answer must match.

| Clause | Runs As | What It Can Use |
|---|---|---|
| FROM | Step 1 | Table columns |
| WHERE | Step 2 | Table columns only |
| GROUP BY | Step 3 | Table columns |
| HAVING | Step 4 | Grouped columns and aggregates |
| SELECT | Step 5 | Grouped columns and aggregates |
| DISTINCT | Step 6 | Output columns |
| ORDER BY | Step 7 | Output columns and aliases |
| LIMIT | Step 8 | The sorted rows |

Two common bugs come from this order. The first uses an alias in WHERE.

```sql
SELECT id, price - COALESCE(exchange_value, 0) AS cash_due
FROM deliveries
WHERE cash_due > 120000;
```

```plaintext
ERROR:  column "cash_due" does not exist
```

WHERE runs at step 2 and the alias is born at step 5. PostgreSQL and MySQL refuse the query. SQLite accepts it as an extension so code tested only on SQLite can break in production. Repeat the expression in WHERE instead. ORDER BY runs after SELECT so it may use the alias.

The second bug tests an aggregate in WHERE.

```sql
SELECT executive, COUNT(*) AS deliveries
FROM deliveries
WHERE COUNT(*) >= 40
GROUP BY executive;

SELECT executive, COUNT(*) AS deliveries
FROM deliveries
GROUP BY executive
HAVING COUNT(*) >= 40;
```

The first query fails with `aggregate functions are not allowed in WHERE`. WHERE tests one row at a time before any group exists. HAVING runs after grouping so it can test the count.

> **Golden Rule**
> 
> Read a query in the order FROM then WHERE then GROUP BY then HAVING then SELECT then ORDER BY. A clause can use only what the steps before it made.

---

## 3. Ask Only for the Columns You Need

`SELECT *` is fine while you explore in psql. In application code it costs you in four ways.

- **More bytes.** A JSON column or a photo travels to the app even when the screen shows two fields.
- **No index only scans.** An index on the two columns you need could answer alone. A star forces the table read.
- **Fragile code.** A column added later changes the shape your code receives.
- **Leaks.** A new aadhaar_no column flows into every API response that maps rows to JSON.

---

## 4. Filtering Rows With WHERE

WHERE keeps a row only when its condition is TRUE. These operators cover most single table filters.

| Operator | Example | Watch Out For |
|---|---|---|
| `=` and `<>` and `>=` | `price >= 100000` | Compare values of the same type |
| IN | `model IN ('bike 125', 'e scooter')` | One NULL inside NOT IN makes every row fail |
| BETWEEN | `price BETWEEN 90000 AND 100000` | Both ends are included |
| LIKE | `model LIKE '%scooter%'` | A leading % skips a normal index. PostgreSQL LIKE is case sensitive |
| IS NULL | `financier IS NULL` | `= NULL` never matches |
| AND with OR | `a OR b AND c` | AND binds first so add brackets |

BETWEEN on a timestamp is the classic trap. The value `'2026-03-31'` means midnight as 31 March begins. So the first query below drops almost the whole last day.

```sql
SELECT COUNT(*) FROM deliveries
WHERE delivered_at BETWEEN '2026-03-01' AND '2026-03-31';

SELECT COUNT(*) FROM deliveries
WHERE delivered_at >= '2026-03-01 00:00+05:30'
  AND delivered_at <  '2026-04-01 00:00+05:30';
```

The second form includes the start and stops just before the next month begins. It needs no 23:59:59 and works at any precision.

---

## 5. NULL and Three Valued Logic

The Relational Database Concepts lesson showed that `= NULL` matches nothing. The full rule is that any comparison with NULL gives UNKNOWN and WHERE drops UNKNOWN rows like FALSE ones.

![Financier not equal to Bank A is TRUE for Bank B and FALSE for Bank A. For a cash sale with NULL it is UNKNOWN and the row is dropped too](../images/dql/three-valued.png)

*A cash sale is neither Bank A nor anything else so it vanishes.*

| Expression | Result |
|---|---|
| TRUE AND UNKNOWN | UNKNOWN |
| FALSE AND UNKNOWN | FALSE |
| TRUE OR UNKNOWN | TRUE |
| FALSE OR UNKNOWN | UNKNOWN |
| NOT UNKNOWN | UNKNOWN |
| NULL = NULL | UNKNOWN |

So `financier <> 'Bank A'` silently loses every cash sale. Ask for the NULL rows on purpose.

```sql
WHERE financier <> 'Bank A' OR financier IS NULL

WHERE financier IS DISTINCT FROM 'Bank A'

WHERE NOT (financier <=> 'Bank A')
```

The middle line is standard SQL for PostgreSQL and SQLite. MySQL uses its null safe `` operator. NOT IN has the worst trap. If its list holds a NULL then no row passes because any row might equal the unknown value.

---

## 6. Aggregates and How They Treat NULL

Aggregates fold many rows into one value. Every aggregate except `COUNT(*)` skips NULL.

![Exchange values of 20,000 and NULL and 30,000 and NULL and 10,000 rupees. COUNT star is 5 and COUNT of the column is 3. AVG is 20,000 or 12,000 with NULL as 0](../images/dql/aggregates.png)

*Two NULL values change the count and the average but not the sum.*

| Function | NULL Values | On Zero Rows |
|---|---|---|
| COUNT(*) | Counted | 0 |
| COUNT(col) | Skipped | 0 |
| COUNT(DISTINCT col) | Skipped | 0 |
| SUM(col) | Skipped | NULL |
| AVG(col) | Skipped so it divides by fewer rows | NULL |
| MIN(col) and MAX(col) | Skipped | NULL |

Wrap totals in `COALESCE(SUM(price), 0)` so a quiet day shows 0 and not a blank. Then decide what an average means. `AVG(exchange_value)` is the average trade in while `AVG(COALESCE(exchange_value, 0))` spreads it over all deliveries.

---

## 7. GROUP BY and HAVING

GROUP BY folds rows that share values into one output row. HAVING then filters those rows.

![WHERE keeps 412 of 415 rows and GROUP BY makes 9 groups. HAVING keeps the 8 with 40 or more and SELECT writes one line each](../images/dql/where-having.png)

*WHERE cuts rows early and HAVING cuts groups late.*

- **Every selected column is grouped or aggregated.** `SELECT executive, model, COUNT(*) FROM deliveries GROUP BY executive` has many models per executive and no rule to pick one.
- **PostgreSQL** stops with `column "deliveries.model" must appear in the GROUP BY clause or be used in an aggregate function`. It allows other columns of a table whose primary key is grouped.
- **MySQL** refuses too because ONLY_FULL_GROUP_BY has been on by default since 5.7.
- **SQLite** quietly returns the value from one row of the group.
- **NULL forms one group.** All cash sales share the group whose financier is NULL.

- **WHERE**: Filters rows before grouping and cannot see aggregates. Row conditions go here so fewer rows get grouped.
- **HAVING**: Filters groups after grouping and can test COUNT and SUM.

---

## 8. DISTINCT and ORDER BY and LIMIT

These three run last and each has one rule to remember.

- **DISTINCT** applies to the whole output row. It must sort or hash every row so it costs real time on big results. Never add it to hide repeats you cannot explain.
- **COUNT(DISTINCT financier)** skips NULL while `SELECT DISTINCT financier` keeps NULL as one value.
- **ORDER BY** returns ties in any order unless a unique column comes last.
- **LIMIT and OFFSET** run after sorting. OFFSET 10000 still reads and throws away 10,000 rows.

| Database | NULL in Ascending Order | NULLS FIRST and NULLS LAST |
|---|---|---|
| PostgreSQL and Oracle | Last | Supported |
| MySQL | First | Not supported. Sort by `col IS NULL` first |
| SQLite | First | Supported since 3.30 |
| SQL Server | First | Not supported |

```sql
SELECT id, executive, exchange_value
FROM deliveries
ORDER BY exchange_value DESC NULLS LAST, id
LIMIT 20 OFFSET 40;
```

---

## 9. CASE Expressions

CASE picks a value from a list of conditions. It works in SELECT and WHERE and ORDER BY and inside aggregates.

```sql
SELECT
  CASE WHEN price >= 110000 THEN 'premium' ELSE 'regular' END AS band,
  COUNT(*) AS deliveries,
  COUNT(CASE WHEN financier IS NULL THEN 1 END) AS cash,
  SUM(CASE WHEN exchange_value IS NOT NULL THEN 1 ELSE 0 END) AS trade_ins
FROM deliveries
GROUP BY band;

SELECT COUNT(*) FILTER (WHERE financier IS NULL) AS cash
FROM deliveries;
```

- The first WHEN that matches wins so put the narrowest branch first.
- With no ELSE an unmatched row gets NULL. COUNT skips it which is why the cash column works.
- FILTER is the shorter PostgreSQL and SQLite way to write a conditional count.
- GROUP BY band uses an alias. PostgreSQL and MySQL and SQLite allow that but SQL Server needs the full CASE again.

---

## 10. Grouping by Day and Month

The Tables and Columns lesson stored moments in UTC. Reports still want Indian days and months so convert before you group.

```sql
SELECT date_trunc('day', delivered_at AT TIME ZONE 'Asia/Kolkata') AS day,
       COUNT(*) AS deliveries
FROM deliveries
WHERE delivered_at >= '2026-03-01 00:00+05:30'
  AND delivered_at <  '2026-04-01 00:00+05:30'
GROUP BY day
ORDER BY day;

SELECT DATE_FORMAT(CONVERT_TZ(delivered_at, '+00:00', '+05:30'), '%Y-%m') AS month,
       COUNT(*) AS deliveries
FROM deliveries GROUP BY month;

SELECT strftime('%Y-%m', delivered_at, '+330 minutes') AS month,
       COUNT(*) AS deliveries
FROM deliveries GROUP BY month;
```

The three queries are PostgreSQL and MySQL and SQLite.

- **Group with a function and filter with a range.** A function wrapped around the column in WHERE stops a normal index. The demo shows SEARCH turn into SCAN.
- **Pass the bounds in.** Compute IST midnights in the app and send them as parameters.
- **Empty days do not appear.** GROUP BY returns only days that have rows. A calendar table fills the gaps.
- **Name the zone.** PostgreSQL truncates a TIMESTAMPTZ in the session time zone unless you say otherwise.

---

## 11. Where One Table Stops

The next lessons in this module cover what one table cannot answer.

- **Joins**: Bring in the executive name from another table inside FROM.
- **Subqueries**: Use one SELECT inside another such as prices above the average.
- **CTE**: Name each step of a long report so it reads from top to bottom.
- **Window Functions**: Rank executives or show a running total and keep every row.

---

## 12. A Real Story: The Last Day That Never Counted

Siddipet is a district town in Telangana about 100 km north of Hyderabad.

A two wheeler dealer there has 9 sales executives and delivers about 300 vehicles a month. Owner Srikanth Gaddam pays ₹600 per delivery plus a ₹15,000 bonus at 40 in a month. A freelancer wrote the statement query in 2025.

```sql
SELECT executive, COUNT(*) AS deliveries
FROM deliveries
WHERE delivered_at BETWEEN '2026-03-01' AND '2026-03-31'
GROUP BY executive;
```

Prices were going up on 1 April 2026 so buyers rushed in on 31 March. The showroom stayed open until midnight and handed over 118 of the month's 412 vehicles that day. The statement showed 294 deliveries and nobody near 40. One executive brought 46 signed delivery notes against the 33 it listed.

Srikanth asked developer Rajitha Bollam to find the gap before salaries went out.

![BETWEEN 1 March and 31 March ends at midnight as the last day begins. 118 deliveries drop out and nobody reaches the bonus](../images/dql/story.png)

*One plain date as the end of a range hid the biggest day of the year.*

> 💡 **Step by Step**
> 
> - She counted 31 March alone with the old range and got 0 rows.
> - She replaced BETWEEN with a range from 1 March up to but not including 1 April in IST.
> - The app now sends both IST midnights as UTC parameters so the index on delivered_at still works.
> - The bonus rule moved into the query with CASE so the statement and the payout file share it.
> - A check now compares each monthly count with the sum of its daily counts.
> - Rerunning the past year found 131 more deliveries from month ends.

Eight executives got their March bonus and ₹1,90,800 went out that week. The earlier months added ₹78,600. Three deliveries finished just after midnight now count in April where they belong.

---

## 13. Run Every Clause in SQLite

This demo loads 415 showroom deliveries into one table. It tries each idea above and replays the March statement.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
CREATE TABLE deliveries (
  id             INTEGER PRIMARY KEY,
  executive      TEXT    NOT NULL,
  model          TEXT    NOT NULL,
  price          INTEGER NOT NULL,
  financier      TEXT,
  exchange_value INTEGER,
  delivered_at   TEXT    NOT NULL
);
CREATE INDEX deliveries_delivered_at_idx ON deliveries (delivered_at);
`);

const utc = (day, istMinutes) => new Date(Date.UTC(2026, 2, day, 0, istMinutes - 330)).toISOString().slice(0, 19).replace("T", " ");
const models = [["scooter 110", 82000], ["bike 125", 94000], ["e scooter", 118000], ["bike 160", 132000]];
const lenders = ["Bank A", "Bank B", "Finance C"];
const plan = [["E01", 30, 10], ["E02", 28, 9], ["E03", 35, 14], ["E04", 33, 13], ["E05", 31, 12], ["E06", 36, 15], ["E07", 34, 16], ["E08", 34, 15], ["E09", 33, 14]];

const add = db.prepare("INSERT INTO deliveries (executive, model, price, financier, exchange_value, delivered_at) VALUES (?, ?, ?, ?, ?, ?)");
let i = 0;
const deliver = (executive, day, minutes) => {
  i += 1;
  const [model, price] = models[(i * 3 + (i >> 2)) % 4];
  const financier = i % 4 === 0 ? null : lenders[(i >> 1) % 3];
  const exchange = i % 5 === 0 ? 12000 + (i % 7) * 3000 : null;
  add.run(executive, model, price, financier, exchange, utc(day, minutes));
};
db.exec("BEGIN");
plan.forEach(([executive, before, last], k) => {
  for (let j = 0; j < before; j++) deliver(executive, 1 + ((j * 7 + k * 3) % 30), 600 + ((j * 37 + k * 11) % 600));
  for (let j = 0; j < last; j++) deliver(executive, 31, 540 + ((j * 53 + k * 17) % 885));
});
[["E06", 5], ["E07", 12], ["E08", 20]].forEach(([executive, minutes]) => deliver(executive, 32, minutes));
db.exec("COMMIT");

const one = (sql, ...args) => db.prepare(sql).get(...args);
const all = (sql, ...args) => db.prepare(sql).all(...args);
const count = (where) => one(`SELECT COUNT(*) AS n FROM deliveries WHERE ${where}`).n;
const rupees = (n) => (n === null ? "NULL" : `₹${Math.round(n).toLocaleString("en-IN")}`);
const MARCH = ["2026-02-28 18:30:00", "2026-03-31 18:30:00"];

console.log(`Logical order on ${one("SELECT COUNT(*) AS n FROM deliveries").n} rows`);
try {
  all("SELECT executive, COUNT(*) FROM deliveries WHERE COUNT(*) >= 40 GROUP BY executive");
} catch (err) {
  console.log(`  COUNT(*) in WHERE: ${err.message}`);
}
const having = all("SELECT executive FROM deliveries WHERE delivered_at >= ? AND delivered_at < ? GROUP BY executive HAVING COUNT(*) >= 40", ...MARCH);
console.log(`  the same test in HAVING: ${having.length} executives with 40 or more in March`);
const alias = all("SELECT price - COALESCE(exchange_value, 0) AS cash_due FROM deliveries WHERE cash_due > 120000");
console.log(`  alias cash_due in WHERE: SQLite allows it and finds ${alias.length} rows`);
console.log("");

console.log("WHERE");
console.log(`  model IN ('bike 125', 'bike 160', 'e scooter'): ${count("model IN ('bike 125', 'bike 160', 'e scooter')")}`);
console.log(`  price BETWEEN 90000 AND 100000: ${count("price BETWEEN 90000 AND 100000")}`);
console.log(`  model LIKE '%scooter%': ${count("model LIKE '%scooter%'")}`);
console.log(`  financier IS NULL: ${count("financier IS NULL")}`);
console.log(`  financier = NULL: ${count("financier = NULL")}`);
console.log(`  financier <> 'Bank A': ${count("financier <> 'Bank A'")}`);
console.log(`  financier IS DISTINCT FROM 'Bank A': ${count("financier IS DISTINCT FROM 'Bank A'")}`);
console.log(`  financier NOT IN ('Bank A', NULL): ${count("financier NOT IN ('Bank A', NULL)")}`);
console.log("");

console.log("Aggregates and NULL");
const agg = one(`SELECT COUNT(*) AS rows_, COUNT(exchange_value) AS trade_ins, COUNT(DISTINCT financier) AS lenders,
  SUM(exchange_value) AS total, AVG(exchange_value) AS avg_trade_in, AVG(COALESCE(exchange_value, 0)) AS avg_all,
  MIN(exchange_value) AS low, MAX(exchange_value) AS high FROM deliveries`);
console.log(`  COUNT(*) ${agg.rows_}   COUNT(exchange_value) ${agg.trade_ins}   COUNT(DISTINCT financier) ${agg.lenders}`);
console.log(`  SUM ${rupees(agg.total)}   MIN ${rupees(agg.low)}   MAX ${rupees(agg.high)}`);
console.log(`  AVG skips NULL ${rupees(agg.avg_trade_in)}   AVG with NULL as 0 ${rupees(agg.avg_all)}`);
const none = one("SELECT SUM(price) AS s, COALESCE(SUM(price), 0) AS z, COUNT(*) AS c FROM deliveries WHERE executive = 'E10'");
console.log(`  no rows: SUM gives ${none.s ?? "NULL"} and COALESCE gives ${none.z} and COUNT gives ${none.c}`);
console.log(`  SELECT DISTINCT financier: ${all("SELECT DISTINCT financier FROM deliveries ORDER BY financier").map((r) => r.financier ?? "NULL").join(", ")}`);
console.log("");

console.log("GROUP BY and ORDER BY");
const bare = one("SELECT executive, model, COUNT(*) AS n FROM deliveries GROUP BY executive ORDER BY executive");
console.log(`  bare column: ${bare.executive} has ${bare.n} rows and SQLite shows only "${bare.model}"`);
console.log(`  ORDER BY exchange_value LIMIT 3: ${all("SELECT exchange_value AS v FROM deliveries ORDER BY exchange_value LIMIT 3").map((r) => r.v ?? "NULL").join(", ")}`);
console.log(`  NULLS LAST with id as tiebreaker: ${all("SELECT id, exchange_value AS v FROM deliveries ORDER BY exchange_value NULLS LAST, id LIMIT 3").map((r) => `${r.v} (id ${r.id})`).join(", ")}`);
console.log("");

console.log("CASE for conditional counts in March");
all(`SELECT CASE WHEN price >= 110000 THEN 'premium' ELSE 'regular' END AS band,
  COUNT(*) AS n,
  COUNT(CASE WHEN financier IS NULL THEN 1 END) AS cash,
  SUM(CASE WHEN exchange_value IS NOT NULL THEN 1 ELSE 0 END) AS trade_ins
  FROM deliveries WHERE delivered_at >= ? AND delivered_at < ?
  GROUP BY band ORDER BY band`, ...MARCH).forEach((r) => console.log(`  ${r.band.padEnd(8)} ${r.n} deliveries   ${r.cash} cash   ${r.trade_ins} trade ins`));
console.log("");

console.log("March incentive statement");
const statement = (where, ...args) => new Map(all(`SELECT executive, COUNT(*) AS n,
  COUNT(*) * 600 + CASE WHEN COUNT(*) >= 40 THEN 15000 ELSE 0 END AS pay
  FROM deliveries WHERE ${where} GROUP BY executive`, ...args).map((r) => [r.executive, r]));
const before = statement("delivered_at BETWEEN '2026-03-01' AND '2026-03-31'");
const after = statement("delivered_at >= ? AND delivered_at < ?", ...MARCH);
console.log("  exec  BETWEEN  half open  pay before  pay after");
let sum = [0, 0, 0, 0];
for (const [executive] of plan) {
  const b = before.get(executive);
  const a = after.get(executive);
  sum = [sum[0] + b.n, sum[1] + a.n, sum[2] + b.pay, sum[3] + a.pay];
  console.log(`  ${executive}   ${String(b.n).padEnd(8)} ${String(a.n).padEnd(10)} ${rupees(b.pay).padEnd(11)} ${rupees(a.pay)}`);
}
console.log(`  all   ${String(sum[0]).padEnd(8)} ${String(sum[1]).padEnd(10)} ${rupees(sum[2]).padEnd(11)} ${rupees(sum[3])}`);
console.log("");

console.log("Days and months");
const byMonth = (expr) => all(`SELECT strftime('%Y-%m', ${expr}) AS m, COUNT(*) AS n FROM deliveries GROUP BY m ORDER BY m`).map((r) => `${r.m} ${r.n}`).join("   ");
console.log(`  UTC month: ${byMonth("delivered_at")}`);
console.log(`  IST month: ${byMonth("delivered_at, '+330 minutes'")}`);
console.log(`  31 March by UTC day ${count("date(delivered_at) = '2026-03-31'")} and by IST day ${count("date(delivered_at, '+330 minutes') = '2026-03-31'")}`);
const planOf = (where) => all(`EXPLAIN QUERY PLAN SELECT SUM(price) FROM deliveries WHERE ${where}`).map((r) => r.detail).join(" ");
console.log(`  function on the column: ${planOf("date(delivered_at, '+330 minutes') = '2026-03-31'")}`);
console.log(`  range on the column: ${planOf("delivered_at >= '2026-03-30 18:30:00' AND delivered_at < '2026-03-31 18:30:00'")}`);
```

Save the file as dql.mjs and run `node dql.mjs` in a terminal.

```plaintext
Logical order on 415 rows
  COUNT(*) in WHERE: misuse of aggregate: COUNT()
  the same test in HAVING: 8 executives with 40 or more in March
  alias cash_due in WHERE: SQLite allows it and finds 84 rows

WHERE
  model IN ('bike 125', 'bike 160', 'e scooter'): 312
  price BETWEEN 90000 AND 100000: 104
  model LIKE '%scooter%': 207
  financier IS NULL: 103
  financier = NULL: 0
  financier <> 'Bank A': 207
  financier IS DISTINCT FROM 'Bank A': 310
  financier NOT IN ('Bank A', NULL): 0

Aggregates and NULL
  COUNT(*) 415   COUNT(exchange_value) 83   COUNT(DISTINCT financier) 3
  SUM ₹17,52,000   MIN ₹12,000   MAX ₹30,000
  AVG skips NULL ₹21,108   AVG with NULL as 0 ₹4,222
  no rows: SUM gives NULL and COALESCE gives 0 and COUNT gives 0
  SELECT DISTINCT financier: NULL, Bank A, Bank B, Finance C

GROUP BY and ORDER BY
  bare column: E01 has 40 rows and SQLite shows only "bike 160"
  ORDER BY exchange_value LIMIT 3: NULL, NULL, NULL
  NULLS LAST with id as tiebreaker: 12000 (id 35), 12000 (id 70), 12000 (id 105)

CASE for conditional counts in March
  premium  207 deliveries   52 cash   40 trade ins
  regular  205 deliveries   51 cash   42 trade ins

March incentive statement
  exec  BETWEEN  half open  pay before  pay after
  E01   30       40         ₹18,000     ₹39,000
  E02   28       37         ₹16,800     ₹22,200
  E03   35       49         ₹21,000     ₹44,400
  E04   33       46         ₹19,800     ₹42,600
  E05   31       43         ₹18,600     ₹40,800
  E06   36       51         ₹21,600     ₹45,600
  E07   34       50         ₹20,400     ₹45,000
  E08   34       49         ₹20,400     ₹44,400
  E09   33       47         ₹19,800     ₹43,200
  all   294      412        ₹1,76,400   ₹3,67,200

Days and months
  UTC month: 2026-03 415
  IST month: 2026-03 412   2026-04 3
  31 March by UTC day 121 and by IST day 118
  function on the column: SCAN deliveries
  range on the column: SEARCH deliveries USING INDEX deliveries_delivered_at_idx (delivered_at>? AND delivered_at<?)
```

Here is what each part of the code does.

1. **deliveries.** Financier and exchange_value may be NULL and an index covers delivered_at.
2. **deliver.** Stores each IST delivery time in UTC.
3. **Logical order.** COUNT fails in WHERE and passes in HAVING.
4. **WHERE and aggregates.** Each operator and the ways NULL hides rows or shifts an average.
5. **statement.** The story query next to the fixed range.
6. **Days and months.** UTC against IST grouping and two query plans.

The averages differ five times over because 332 deliveries had no trade in. Three deliveries moved to April once the month was read in IST. A function on delivered_at turned an index search into a full scan.

Try these changes yourself.

1. End the BETWEEN at `'2026-03-31 23:59:59'` and count how many April deliveries sneak in.
2. List the executives with fewer than 40 March deliveries using HAVING.
3. Label each delivery morning or evening with CASE on its IST hour.

---

## 14. Common Mistakes

These turn up in code reviews and reports again and again.

- Using a SELECT alias or an aggregate inside WHERE.
- Ending a BETWEEN on a timestamp with a plain date.
- Writing `<> 'value'` and forgetting the NULL rows.
- Taking AVG before deciding what NULL means.
- Adding DISTINCT to hide repeats.
- Grouping UTC timestamps by date without converting to IST.

---

## 15. Interview Questions

These come up in SQL rounds for backend roles.

| Question | Short Answer |
|---|---|
| In what order is a SELECT processed? | FROM then WHERE then GROUP BY then HAVING then SELECT then DISTINCT then ORDER BY then LIMIT. |
| Why can WHERE not use a column alias? | WHERE runs before SELECT creates the alias. |
| What is the difference between WHERE and HAVING? | WHERE filters rows before grouping. HAVING filters groups after it. |
| COUNT(*) or COUNT(col)? | COUNT(*) counts rows. COUNT(col) skips NULL values. |
| Why does NOT IN fail when its list has a NULL? | Every comparison with NULL is UNKNOWN so no row is TRUE. |
| Is BETWEEN inclusive? | Yes at both ends. Timestamps need a range that stops before the next day. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- The database runs FROM and WHERE and GROUP BY and HAVING before SELECT.
- WHERE filters rows and HAVING filters groups.
- Any comparison with NULL is UNKNOWN and WHERE drops it.
- COUNT(*) counts rows and every other aggregate skips NULL.
- Sort with a unique tiebreaker and filter time with half open ranges.
- Convert to IST before grouping by day and filter on the raw column.

The next lesson **DCL** decides who may run these queries at all with GRANT and REVOKE.
