# Window Functions

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/window-functions

GROUP BY answers questions about groups but throws away the rows inside them. Real reports often need both. Rank each wholesaler inside its state. Put a running total on each day. Compare each order with the one before it. A window function computes a value across a set of related rows called the window and still returns every row.

![The OVER clause has PARTITION BY and ORDER BY and a frame. Ranking and aggregate and offset functions use it and run after WHERE and GROUP BY](../images/window-functions/overview.png)

*One OVER clause and three families of functions.*

This lesson covers the OVER clause and ranking with ties and the top rows of each group. It explains frames and the default frame that quietly changes running totals. Then come LAG and LEAD and the value functions and removing duplicates and indexes. A mustard oil mill in Sri Ganganagar shows what that default did to a loading list.

---

## 1. Understanding the Words

These words appear in every window query.

| Term | Meaning |
|---|---|
| Window function | Computes over related rows and returns a value on every row |
| Partition | A group made by PARTITION BY. A window never crosses into another one |
| Frame | The slice of the partition an aggregate sees from the current row |
| Peers | Rows with equal values in the ORDER BY inside OVER |

> 💡 **Think of It Like This**
> 
> Think about the result sheet a school pins up after the term exam. Every student keeps a line with marks. The teacher adds a rank inside each section. Two students on 87 share rank 2 and the next student is 4th. A last column shows how far each student trails the one above.
> 
> **A sheet that keeps every line is a window function. Each section is a partition and sorting by marks is the ORDER BY inside OVER. The rank column is RANK and the gap to the student above is LAG. The principal's single page of section averages is GROUP BY because it folds each section into one line.**

---

## 2. Folding Rows Versus Keeping Rows

The examples use a mustard oil mill. Its sales table holds the tins each wholesaler bought from 2 to 10 November.

```sql
SELECT state, SUM(tins) AS state_tins
FROM sales
GROUP BY state;

SELECT state, wholesaler, tins,
       SUM(tins) OVER (PARTITION BY state) AS state_tins,
       ROUND(100.0 * tins / SUM(tins) OVER (PARTITION BY state), 1) AS pct_of_state,
       ROUND(100.0 * tins / SUM(tins) OVER (), 1) AS pct_of_all
FROM sales;
```

The first query returns 2 rows. The second keeps all 8 and puts 1,800 on every Haryana row. Sethi Brothers holds 28.3 percent of its state and 15 percent of all sales. An empty `OVER ()` makes the whole result one window.

- **GROUP BY**: Folds each group into one row. Other columns need an aggregate. Use it for summaries.
- **Window Function**: Keeps every row and adds a computed column. Use it for ranks and running totals and comparisons.

---

## 3. Inside the OVER Clause

OVER is what turns SUM or RANK into a window function. All three parts inside it are optional.

```sql
SUM(amount) OVER (
  PARTITION BY wholesaler
  ORDER BY entry_on, id
  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS balance
```

- **PARTITION BY** splits rows into groups and the function restarts in each one. Without it the whole result is one partition.
- **ORDER BY** sorts rows inside each partition. Ranking and LAG need it. It is separate from the ORDER BY that sorts the final output.
- **The frame** picks which rows of the partition an aggregate sees. Section 6 covers it.

---

## 4. Ranking Functions and Ties

Four functions give each row a position. They differ only on ties.

```sql
SELECT state, wholesaler, tins,
       ROW_NUMBER() OVER w AS row_num,
       RANK()       OVER w AS rnk,
       DENSE_RANK() OVER w AS dense,
       NTILE(2)     OVER w AS half
FROM sales
WINDOW w AS (PARTITION BY state ORDER BY tins DESC);
```

![Two Haryana wholesalers tie on 450 tins. ROW_NUMBER gives them 2 and 3 while RANK and DENSE_RANK give both of them 2](../images/window-functions/ranking.png)

*The tied rows are where the functions part ways.*

| Function | Tied Rows Get | After a Tie | Use It For |
|---|---|---|---|
| ROW_NUMBER | Different numbers in no promised order | The next number | Exactly N rows or removing duplicates |
| RANK | The same number | A gap so 1 and 2 and 2 and 4 | Competition places |
| DENSE_RANK | The same number | No gap so 1 and 2 and 2 and 3 | The Nth highest distinct value |
| NTILE(n) | Maybe different buckets | Bucket sizes differ by one at most | Quartiles and deciles |

ROW_NUMBER gave Gupta Oil Depot and Kisan Traders 2 and 3 but nothing in the query decides which comes first. Another plan may swap them. End the ORDER BY with a unique column such as wholesaler when that matters. That also removes the tie for RANK because no two rows are peers any more. NTILE split the pair too because it counts rows and ignores values.

---

## 5. Top N per Group and Where to Filter

Finding the top 2 wholesalers in each state is the window question interviews ask most. Number the rows in a CTE and filter outside it.

```sql
WITH ranked AS (
  SELECT state, wholesaler, tins,
         ROW_NUMBER() OVER (PARTITION BY state
                            ORDER BY tins DESC, wholesaler) AS rn
  FROM sales
)
SELECT state, wholesaler, tins
FROM ranked
WHERE rn <= 2;
```

This returns exactly 2 rows per state. With RANK Haryana returns 3 because two wholesalers share second place. Ask the business which answer it wants.

Why not filter in the same SELECT? Window functions run after WHERE and GROUP BY and HAVING so rn does not exist yet when WHERE runs.

![WHERE runs before window functions add rn so a filter on rn there fails. The outer query keeps rn of 2 or less](../images/window-functions/order.png)

*Only a query wrapped around a window can filter it.*

```plaintext
SELECT wholesaler FROM sales
WHERE ROW_NUMBER() OVER (PARTITION BY state ORDER BY tins DESC) <= 2;

SQLite      misuse of window function ROW_NUMBER()
PostgreSQL  ERROR: window functions are not allowed in WHERE
```

Snowflake and BigQuery and DuckDB and Teradata offer QUALIFY. It filters window results the way HAVING filters groups. PostgreSQL and MySQL and SQL Server and SQLite need the CTE.

```sql
SELECT state, wholesaler, tins
FROM sales
QUALIFY ROW_NUMBER() OVER (PARTITION BY state
                           ORDER BY tins DESC, wholesaler) <= 2;

SELECT wholesaler, SUM(tins) AS tins,
       RANK() OVER (ORDER BY SUM(tins) DESC) AS rnk
FROM orders
GROUP BY wholesaler;
```

Running after GROUP BY lets the second query rank the totals directly.

> **Golden Rule**
> 
> Compute a window value in a CTE and filter it outside. A window function may appear only in the SELECT list and the final ORDER BY.

---

## 6. Frames for Running Totals and Moving Averages

SUM and AVG over a window look at a frame that slides with the current row. The daily table holds tins sent out each day and the mill shuts on Sunday 8 November.

```sql
SELECT day, tins,
       SUM(tins) OVER (ORDER BY day
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running,
       AVG(tins) OVER (ORDER BY day
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS avg_3_rows,
       AVG(tins) OVER (ORDER BY day
         RANGE BETWEEN INTERVAL '2 days' PRECEDING AND CURRENT ROW) AS avg_3_days
FROM daily;
```

```plaintext
day         tins  running  avg_3_rows  avg_3_days
2026-11-06   390     1800       380.0       380.0
2026-11-07   510     2310       440.0       440.0
2026-11-09   530     2840       476.7       520.0
2026-11-10   560     3400       533.3       545.0
```

The averages agree until Monday. ROWS counts rows so Monday reaches back to Friday. RANGE counts calendar days so Monday averages only Saturday and Monday.

| Frame Unit | Counts | Example |
|---|---|---|
| ROWS | Physical rows | 2 PRECEDING is the last 3 rows |
| RANGE | ORDER BY values with peers together | INTERVAL '2 days' PRECEDING is the last 3 calendar days |
| GROUPS | Sets of peers | 1 PRECEDING is this value and the one before it |

RANGE with an offset needs PostgreSQL 11 or SQLite 3.28 or MySQL 8. SQL Server allows RANGE only with UNBOUNDED and CURRENT ROW. SQLite has no date type so the demo orders by `julianday(day)`.

Now the trap. With an ORDER BY and no frame the database fills in RANGE from the first row to the current row. RANGE takes in every peer. So rows that tie on the ORDER BY all get the total of the last one among them.

![No ORDER BY means the whole partition. An ORDER BY means RANGE up to the current row and its peers so tied rows share one total](../images/window-functions/frame-default.png)

*The frame you did not write still exists.*

> **Golden Rule**
> 
> When a running total feeds a decision write the frame as ROWS and end the ORDER BY with a unique column.

---

## 7. LAG and LEAD

LAG reads a column from an earlier row of the partition and LEAD reads a later one. They replace a self join on the previous row.

```sql
SELECT day, tins,
       LAG(tins) OVER (ORDER BY day) AS prev,
       tins - LAG(tins) OVER (ORDER BY day) AS change,
       ROUND(100.0 * (tins - LAG(tins) OVER (ORDER BY day))
             / NULLIF(LAG(tins) OVER (ORDER BY day), 0), 1) AS growth_pct
FROM daily;

SELECT wholesaler, ordered_on,
       julianday(ordered_on) - julianday(LAG(ordered_on) OVER w) AS gap_days
FROM orders
WINDOW w AS (PARTITION BY wholesaler ORDER BY ordered_on);
```

- The first row has no previous row so LAG gives NULL. `LAG(tins, 1, 0)` returns 0 there instead.
- LAG reads the previous row and not yesterday. Monday compares with Saturday because Sunday has no row.
- Multiply by 100.0 because integer division turns 20 percent into 0. NULLIF stops a zero day from raising a division error.

Bansal Stores shows gaps of 3 then 1 then 4 days. A gap far above the usual one hints that a wholesaler is buying elsewhere.

---

## 8. FIRST_VALUE and LAST_VALUE and NTH_VALUE

These return a value from a fixed place in the frame. So the frame decides the answer.

```sql
SELECT wholesaler, ordered_on, tins,
       FIRST_VALUE(tins) OVER w AS first_tins,
       LAST_VALUE(tins)  OVER w AS last_default,
       LAST_VALUE(tins)  OVER (w ROWS BETWEEN UNBOUNDED PRECEDING
                                  AND UNBOUNDED FOLLOWING) AS last_full,
       NTH_VALUE(tins, 2) OVER w AS second_default
FROM orders
WINDOW w AS (PARTITION BY wholesaler ORDER BY ordered_on);
```

```plaintext
wholesaler     ordered_on  tins  first_tins  last_default  last_full  second_default
Bansal Stores  2026-11-02   120         120           120        180            NULL
Bansal Stores  2026-11-05    80         120            80        180              80
Bansal Stores  2026-11-06   100         120           100        180              80
Bansal Stores  2026-11-10   180         120           180        180              80
```

FIRST_VALUE works with the default frame because that frame always starts at the first row. LAST_VALUE fails because the frame ends at the current row. Extend it to UNBOUNDED FOLLOWING to get the real last order of 180 tins or use FIRST_VALUE with `ORDER BY ordered_on DESC`. NTH_VALUE is NULL on the first row because a one row frame has no second row.

---

## 9. Removing Duplicates by Keeping Row Number 1

The 5 November file from the old billing software was loaded twice. Number the copies of each order and delete all but the first.

```sql
DELETE FROM orders
WHERE id IN (
  SELECT id FROM (
    SELECT id,
           ROW_NUMBER() OVER (PARTITION BY wholesaler, ordered_on, tins
                              ORDER BY id) AS rn
    FROM orders
  ) AS numbered
  WHERE rn > 1
);
```

- PARTITION BY lists the columns that make two rows the same order. Agree on them with the business because two real orders can match.
- ORDER BY picks the survivor. `ORDER BY id` keeps the oldest copy and `updated_at DESC` keeps the newest.
- Count the rows the inner SELECT finds before deleting. Then add a UNIQUE constraint so the copies stay away.

---

## 10. Named Windows and Performance

Several functions over one window can share it through a WINDOW clause.

```sql
SELECT state, wholesaler, tins,
       ROW_NUMBER() OVER (s ORDER BY tins DESC, wholesaler) AS row_num,
       RANK()       OVER w AS rnk,
       DENSE_RANK() OVER w AS dense
FROM sales
WINDOW s AS (PARTITION BY state),
       w AS (s ORDER BY tins DESC);
```

A window can extend a named one with an ORDER BY or a frame. Here ROW_NUMBER gets a tie breaker while RANK keeps its ties. SQL Server added WINDOW in 2022.

A window needs rows sorted by the PARTITION BY columns and then the ORDER BY columns. An index in that order hands them over already sorted.

```plaintext
CREATE INDEX ledger_wholesaler_day ON ledger (wholesaler, entry_on, id, amount);

Before the index
  SCAN ledger
  USE TEMP B-TREE FOR ORDER BY
After the index
  SCAN ledger USING COVERING INDEX ledger_wholesaler_day
```

- Put WHERE equality columns first in the index and then the PARTITION BY and ORDER BY columns.
- In SQL Server an explicit ROWS frame stays in memory while the default RANGE frame uses a worktable on disk.

| Database | Window Functions Since |
|---|---|
| PostgreSQL | 8.4 |
| MySQL | 8.0 and version 5.7 has none |
| SQLite | 3.25 |
| SQL Server | 2005 with frames and LAG from 2012 |

---

## 11. A Real Story: The Orders Held Back by One Date

Sri Ganganagar sits at the top of Rajasthan near the Punjab border. Canal water turned its sandy fields into wheat and mustard farms.

An oil mill there sells mustard oil in 15 kg tins to about 260 wholesalers on credit. Owner Rajveer Beniwal wanted a nightly loading list that holds any invoice which takes a wholesaler past its limit.

Developer Navneet Kaur kept invoices and payments in one ledger. Her balance was `SUM(amount) OVER (PARTITION BY wholesaler ORDER BY entry_on)`. Every test passed because the test data had one entry per wholesaler per day.

Then the wedding season doubled orders. On 5 November Sethi Brothers stood at ₹4,10,000 against a limit of ₹5,00,000 and sent orders of ₹38,000 and ₹27,000 and ₹55,000. Only the third crossed the limit but the list held all three.

![Ordered by date alone all three invoices of 5 November show ₹5,30,000 and are held. With the id added and ROWS only the ₹55,000 invoice is held](../images/window-functions/story.png)

*Same day invoices shared one balance until the order became unique.*

That week the job held 74 invoices when only 22 had crossed a limit. The other 52 were worth about ₹31 lakh and waited in the warehouse for two days. Then the owner of Sethi Brothers phoned Rajveer to ask why an order well inside his limit was held.

> 💡 **Step by Step**
> 
> - Navneet ran the query for Sethi Brothers alone and saw one balance on three rows.
> - The docs showed that ORDER BY with no frame means RANGE and that same day rows are peers.
> - She added the ledger id after entry_on as a tie breaker.
> - Every balance query now spells out a ROWS frame.
> - A new test puts three invoices and a payment on one day.
> - An index on wholesaler and entry_on and id removed the nightly sort.

The next night the list held 4 invoices and each had truly crossed its limit. The 52 held invoices left on the morning trucks.

---

## 12. Run Every Window Function in SQLite

This demo runs the lesson queries on the mill data and ends with the story query before and after the fix.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
CREATE TABLE sales (
  wholesaler TEXT PRIMARY KEY,
  state      TEXT    NOT NULL,
  tins       INTEGER NOT NULL
);
CREATE TABLE daily (
  day  TEXT PRIMARY KEY,
  tins INTEGER NOT NULL
);
CREATE TABLE orders (
  id         INTEGER PRIMARY KEY,
  wholesaler TEXT    NOT NULL,
  ordered_on TEXT    NOT NULL,
  tins       INTEGER NOT NULL
);
CREATE TABLE ledger (
  id         INTEGER PRIMARY KEY,
  wholesaler TEXT    NOT NULL,
  entry_on   TEXT    NOT NULL,
  amount     INTEGER NOT NULL
);
CREATE TABLE limits (
  wholesaler   TEXT PRIMARY KEY,
  credit_limit INTEGER NOT NULL
);

INSERT INTO sales VALUES
  ('Sethi Brothers', 'Haryana', 510), ('Gupta Oil Depot', 'Haryana', 450),
  ('Kisan Traders', 'Haryana', 450), ('Mehta Agencies', 'Haryana', 390),
  ('Balaji Traders', 'Rajasthan', 620), ('Bansal Stores', 'Rajasthan', 480),
  ('Jain Provision', 'Rajasthan', 300), ('Om Sai Agencies', 'Rajasthan', 200);
INSERT INTO daily VALUES
  ('2026-11-02', 300), ('2026-11-03', 360), ('2026-11-04', 330), ('2026-11-05', 420),
  ('2026-11-06', 390), ('2026-11-07', 510), ('2026-11-09', 530), ('2026-11-10', 560);
INSERT INTO orders VALUES
  (1, 'Bansal Stores', '2026-11-02', 120), (2, 'Jain Provision', '2026-11-03', 60),
  (3, 'Bansal Stores', '2026-11-05', 80), (4, 'Bansal Stores', '2026-11-05', 80),
  (5, 'Jain Provision', '2026-11-05', 90), (6, 'Jain Provision', '2026-11-05', 90),
  (7, 'Bansal Stores', '2026-11-06', 100), (8, 'Jain Provision', '2026-11-09', 150),
  (9, 'Bansal Stores', '2026-11-10', 180);
INSERT INTO ledger VALUES
  (1, 'Sethi Brothers', '2026-11-03', 240000), (2, 'Sethi Brothers', '2026-11-04', 170000),
  (3, 'Sethi Brothers', '2026-11-05', 38000), (4, 'Sethi Brothers', '2026-11-05', 27000),
  (5, 'Sethi Brothers', '2026-11-05', 55000), (6, 'Sethi Brothers', '2026-11-06', -200000),
  (7, 'Sethi Brothers', '2026-11-06', 64000), (8, 'Kisan Traders', '2026-11-04', 120000),
  (9, 'Kisan Traders', '2026-11-06', 90000);
INSERT INTO limits VALUES ('Sethi Brothers', 500000), ('Kisan Traders', 300000);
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
  for (const r of db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all()) console.log(`  ${r.detail}`);
  console.log("");
};

show("GROUP BY folds each state into one row", `
  SELECT state, SUM(tins) AS state_tins FROM sales GROUP BY state`);

show("SUM OVER PARTITION BY keeps every row", `
  SELECT state, wholesaler, tins,
         SUM(tins) OVER (PARTITION BY state) AS state_tins,
         ROUND(100.0 * tins / SUM(tins) OVER (PARTITION BY state), 1) AS pct_of_state,
         ROUND(100.0 * tins / SUM(tins) OVER (), 1) AS pct_of_all
  FROM sales ORDER BY state, tins DESC, wholesaler`);

show("Four ranking functions on the same window", `
  SELECT state, wholesaler, tins,
         ROW_NUMBER() OVER (s ORDER BY tins DESC, wholesaler) AS row_num,
         RANK()       OVER w AS rnk,
         DENSE_RANK() OVER w AS dense,
         NTILE(2)     OVER w AS half
  FROM sales
  WINDOW s AS (PARTITION BY state),
         w AS (s ORDER BY tins DESC)
  ORDER BY state, tins DESC, wholesaler`);

try {
  db.prepare(`SELECT wholesaler FROM sales
    WHERE ROW_NUMBER() OVER (PARTITION BY state ORDER BY tins DESC) <= 2`).all();
} catch (err) {
  console.log(`Window function in WHERE: ${err.message}`);
  console.log("");
}

show("Top 2 per state with ROW_NUMBER in a CTE", `
  WITH ranked AS (
    SELECT state, wholesaler, tins,
           ROW_NUMBER() OVER (PARTITION BY state ORDER BY tins DESC, wholesaler) AS rn
    FROM sales
  )
  SELECT state, wholesaler, tins, rn FROM ranked WHERE rn <= 2 ORDER BY state, rn`);

show("Top 2 per state with RANK keeps the tie", `
  WITH ranked AS (
    SELECT state, wholesaler, tins,
           RANK() OVER (PARTITION BY state ORDER BY tins DESC) AS rnk
    FROM sales
  )
  SELECT state, wholesaler, tins, rnk FROM ranked WHERE rnk <= 2 ORDER BY state, rnk, wholesaler`);

show("Running total and moving averages over daily dispatch", `
  SELECT day, tins,
         SUM(tins) OVER (ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running,
         ROUND(AVG(tins) OVER (ORDER BY day ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS avg_3_rows,
         ROUND(AVG(tins) OVER (ORDER BY julianday(day) RANGE BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS avg_3_days
  FROM daily ORDER BY day`);

show("LAG and LEAD for day over day change", `
  SELECT day, tins,
         LAG(tins) OVER (ORDER BY day) AS prev,
         tins - LAG(tins) OVER (ORDER BY day) AS change,
         ROUND(100.0 * (tins - LAG(tins) OVER (ORDER BY day)) / LAG(tins) OVER (ORDER BY day), 1) AS growth_pct,
         LEAD(day) OVER (ORDER BY day) AS next_day
  FROM daily ORDER BY day`);

show("Duplicate rows found with ROW_NUMBER", `
  SELECT id, wholesaler, ordered_on, tins, rn FROM (
    SELECT id, wholesaler, ordered_on, tins,
           ROW_NUMBER() OVER (PARTITION BY wholesaler, ordered_on, tins ORDER BY id) AS rn
    FROM orders
  ) WHERE rn > 1`);
db.exec(`
  DELETE FROM orders WHERE id IN (
    SELECT id FROM (
      SELECT id, ROW_NUMBER() OVER (PARTITION BY wholesaler, ordered_on, tins ORDER BY id) AS rn
      FROM orders
    ) WHERE rn > 1
  )`);
console.log(`Orders left after keeping rn = 1: ${db.prepare("SELECT COUNT(*) AS n FROM orders").get().n}`);
console.log("");

show("Days since the previous order", `
  SELECT wholesaler, ordered_on, tins,
         julianday(ordered_on) - julianday(LAG(ordered_on) OVER w) AS gap_days
  FROM orders
  WINDOW w AS (PARTITION BY wholesaler ORDER BY ordered_on)
  ORDER BY wholesaler, ordered_on`);

show("FIRST_VALUE and LAST_VALUE and NTH_VALUE", `
  SELECT wholesaler, ordered_on, tins,
         FIRST_VALUE(tins) OVER w AS first_tins,
         LAST_VALUE(tins)  OVER w AS last_default,
         LAST_VALUE(tins)  OVER (w ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_full,
         NTH_VALUE(tins, 2) OVER w AS second_default
  FROM orders
  WINDOW w AS (PARTITION BY wholesaler ORDER BY ordered_on)
  ORDER BY wholesaler, ordered_on`);

const BALANCE = (frame, order) => `
  WITH running AS (
    SELECT l.id, l.wholesaler, l.entry_on, l.amount,
           SUM(l.amount) OVER (PARTITION BY l.wholesaler ORDER BY ${order} ${frame}) AS balance,
           c.credit_limit
    FROM ledger l JOIN limits c ON c.wholesaler = l.wholesaler
  )
  SELECT id, wholesaler, entry_on, amount, balance,
         CASE WHEN amount > 0 AND balance > credit_limit THEN 'HOLD' ELSE 'load' END AS action
  FROM running ORDER BY wholesaler DESC, entry_on, id`;
show("Story query: ORDER BY entry_on with the default frame", BALANCE("", "l.entry_on"));
show("Fixed query: ORDER BY entry_on, id with ROWS", BALANCE("ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW", "l.entry_on, l.id"));

const LEDGER_SQL = `SELECT id, SUM(amount) OVER (PARTITION BY wholesaler ORDER BY entry_on, id
  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS balance FROM ledger`;
plan("Plan without an index", LEDGER_SQL);
db.exec("CREATE INDEX ledger_wholesaler_day ON ledger (wholesaler, entry_on, id, amount)");
plan("Plan with an index on wholesaler, entry_on, id", LEDGER_SQL);
```

Save the file as window_functions.mjs and run `node window_functions.mjs` in a terminal.

```plaintext
GROUP BY folds each state into one row (2 rows)
  state | state_tins
  Haryana | 1800
  Rajasthan | 1600

SUM OVER PARTITION BY keeps every row (8 rows)
  state | wholesaler | tins | state_tins | pct_of_state | pct_of_all
  Haryana | Sethi Brothers | 510 | 1800 | 28.3 | 15
  Haryana | Gupta Oil Depot | 450 | 1800 | 25 | 13.2
  Haryana | Kisan Traders | 450 | 1800 | 25 | 13.2
  Haryana | Mehta Agencies | 390 | 1800 | 21.7 | 11.5
  Rajasthan | Balaji Traders | 620 | 1600 | 38.8 | 18.2
  Rajasthan | Bansal Stores | 480 | 1600 | 30 | 14.1
  Rajasthan | Jain Provision | 300 | 1600 | 18.8 | 8.8
  Rajasthan | Om Sai Agencies | 200 | 1600 | 12.5 | 5.9

Four ranking functions on the same window (8 rows)
  state | wholesaler | tins | row_num | rnk | dense | half
  Haryana | Sethi Brothers | 510 | 1 | 1 | 1 | 1
  Haryana | Gupta Oil Depot | 450 | 2 | 2 | 2 | 1
  Haryana | Kisan Traders | 450 | 3 | 2 | 2 | 2
  Haryana | Mehta Agencies | 390 | 4 | 4 | 3 | 2
  Rajasthan | Balaji Traders | 620 | 1 | 1 | 1 | 1
  Rajasthan | Bansal Stores | 480 | 2 | 2 | 2 | 1
  Rajasthan | Jain Provision | 300 | 3 | 3 | 3 | 2
  Rajasthan | Om Sai Agencies | 200 | 4 | 4 | 4 | 2

Window function in WHERE: misuse of window function ROW_NUMBER()

Top 2 per state with ROW_NUMBER in a CTE (4 rows)
  state | wholesaler | tins | rn
  Haryana | Sethi Brothers | 510 | 1
  Haryana | Gupta Oil Depot | 450 | 2
  Rajasthan | Balaji Traders | 620 | 1
  Rajasthan | Bansal Stores | 480 | 2

Top 2 per state with RANK keeps the tie (5 rows)
  state | wholesaler | tins | rnk
  Haryana | Sethi Brothers | 510 | 1
  Haryana | Gupta Oil Depot | 450 | 2
  Haryana | Kisan Traders | 450 | 2
  Rajasthan | Balaji Traders | 620 | 1
  Rajasthan | Bansal Stores | 480 | 2

Running total and moving averages over daily dispatch (8 rows)
  day | tins | running | avg_3_rows | avg_3_days
  2026-11-02 | 300 | 300 | 300 | 300
  2026-11-03 | 360 | 660 | 330 | 330
  2026-11-04 | 330 | 990 | 330 | 330
  2026-11-05 | 420 | 1410 | 370 | 370
  2026-11-06 | 390 | 1800 | 380 | 380
  2026-11-07 | 510 | 2310 | 440 | 440
  2026-11-09 | 530 | 2840 | 476.7 | 520
  2026-11-10 | 560 | 3400 | 533.3 | 545

LAG and LEAD for day over day change (8 rows)
  day | tins | prev | change | growth_pct | next_day
  2026-11-02 | 300 | NULL | NULL | NULL | 2026-11-03
  2026-11-03 | 360 | 300 | 60 | 20 | 2026-11-04
  2026-11-04 | 330 | 360 | -30 | -8.3 | 2026-11-05
  2026-11-05 | 420 | 330 | 90 | 27.3 | 2026-11-06
  2026-11-06 | 390 | 420 | -30 | -7.1 | 2026-11-07
  2026-11-07 | 510 | 390 | 120 | 30.8 | 2026-11-09
  2026-11-09 | 530 | 510 | 20 | 3.9 | 2026-11-10
  2026-11-10 | 560 | 530 | 30 | 5.7 | NULL

Duplicate rows found with ROW_NUMBER (2 rows)
  id | wholesaler | ordered_on | tins | rn
  4 | Bansal Stores | 2026-11-05 | 80 | 2
  6 | Jain Provision | 2026-11-05 | 90 | 2

Orders left after keeping rn = 1: 7

Days since the previous order (7 rows)
  wholesaler | ordered_on | tins | gap_days
  Bansal Stores | 2026-11-02 | 120 | NULL
  Bansal Stores | 2026-11-05 | 80 | 3
  Bansal Stores | 2026-11-06 | 100 | 1
  Bansal Stores | 2026-11-10 | 180 | 4
  Jain Provision | 2026-11-03 | 60 | NULL
  Jain Provision | 2026-11-05 | 90 | 2
  Jain Provision | 2026-11-09 | 150 | 4

FIRST_VALUE and LAST_VALUE and NTH_VALUE (7 rows)
  wholesaler | ordered_on | tins | first_tins | last_default | last_full | second_default
  Bansal Stores | 2026-11-02 | 120 | 120 | 120 | 180 | NULL
  Bansal Stores | 2026-11-05 | 80 | 120 | 80 | 180 | 80
  Bansal Stores | 2026-11-06 | 100 | 120 | 100 | 180 | 80
  Bansal Stores | 2026-11-10 | 180 | 120 | 180 | 180 | 80
  Jain Provision | 2026-11-03 | 60 | 60 | 60 | 150 | NULL
  Jain Provision | 2026-11-05 | 90 | 60 | 90 | 150 | 90
  Jain Provision | 2026-11-09 | 150 | 60 | 150 | 150 | 90

Story query: ORDER BY entry_on with the default frame (9 rows)
  id | wholesaler | entry_on | amount | balance | action
  1 | Sethi Brothers | 2026-11-03 | 240000 | 240000 | load
  2 | Sethi Brothers | 2026-11-04 | 170000 | 410000 | load
  3 | Sethi Brothers | 2026-11-05 | 38000 | 530000 | HOLD
  4 | Sethi Brothers | 2026-11-05 | 27000 | 530000 | HOLD
  5 | Sethi Brothers | 2026-11-05 | 55000 | 530000 | HOLD
  6 | Sethi Brothers | 2026-11-06 | -200000 | 394000 | load
  7 | Sethi Brothers | 2026-11-06 | 64000 | 394000 | load
  8 | Kisan Traders | 2026-11-04 | 120000 | 120000 | load
  9 | Kisan Traders | 2026-11-06 | 90000 | 210000 | load

Fixed query: ORDER BY entry_on, id with ROWS (9 rows)
  id | wholesaler | entry_on | amount | balance | action
  1 | Sethi Brothers | 2026-11-03 | 240000 | 240000 | load
  2 | Sethi Brothers | 2026-11-04 | 170000 | 410000 | load
  3 | Sethi Brothers | 2026-11-05 | 38000 | 448000 | load
  4 | Sethi Brothers | 2026-11-05 | 27000 | 475000 | load
  5 | Sethi Brothers | 2026-11-05 | 55000 | 530000 | HOLD
  6 | Sethi Brothers | 2026-11-06 | -200000 | 330000 | load
  7 | Sethi Brothers | 2026-11-06 | 64000 | 394000 | load
  8 | Kisan Traders | 2026-11-04 | 120000 | 120000 | load
  9 | Kisan Traders | 2026-11-06 | 90000 | 210000 | load

Plan without an index
  CO-ROUTINE (subquery-2)
  SCAN ledger
  USE TEMP B-TREE FOR ORDER BY
  SCAN (subquery-2)

Plan with an index on wholesaler, entry_on, id
  CO-ROUTINE (subquery-2)
  SCAN ledger USING COVERING INDEX ledger_wholesaler_day
  SCAN (subquery-2)
```

Here is what each part of the code does.

1. **The tables.** sales and daily feed ranks and totals. orders has two copied rows and ledger holds the story entries.
2. **The ranking query.** Extends a named window with a tie breaker for ROW_NUMBER.
3. **The try block.** Puts ROW_NUMBER in WHERE and prints the error.
4. **BALANCE.** Builds the story query with any frame and order so both versions run.
5. **plan.** Prints the query plan before and after the index.

Only the frame and one extra column changed. Invoices 3 and 4 went from HOLD to load. Before the fix the payment on 6 November also showed ₹3,94,000 which counted the invoice keyed after it.

Try these changes yourself.

1. Swap RANK for DENSE_RANK in the top 2 query and count the Haryana rows.
2. Change the balance frame to GROUPS and compare it with the story query.
3. Get the last order with FIRST_VALUE ordered by ordered_on descending.

---

## 13. Common Mistakes

Most of these pass any test that has one row per day.

- Running totals ordered by a column with ties and no frame written.
- LAST_VALUE with the default frame.
- ROW_NUMBER for top N when the business wanted ties kept.
- No unique tie breaker so ROW_NUMBER picks another row next time.
- Treating LAG as yesterday when some days have no row.

---

## 14. Interview Questions

These come up in SQL rounds for backend and data roles.

| Question | Short Answer |
|---|---|
| What is a window function? | A function over related rows that returns a value on every row. |
| ROW_NUMBER or RANK or DENSE_RANK? | On a tie ROW_NUMBER still counts up. RANK repeats and leaves a gap. DENSE_RANK repeats with no gap. |
| How do you find the top 3 per department? | Number rows partitioned by department in a CTE and filter outside. |
| How do you find the second highest salary? | DENSE_RANK over salary descending and keep rank 2. |
| Why not use a window function in WHERE? | WHERE runs before windows exist. Filter outside or use QUALIFY. |
| What is the default frame? | With ORDER BY it is RANGE up to the current row and its peers. Otherwise the whole partition. |
| Why does LAST_VALUE return the current row? | The default frame ends there. Extend it to UNBOUNDED FOLLOWING. |
| How do you delete duplicate rows? | Number them with ROW_NUMBER over the duplicate columns and delete those above 1. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Window functions keep every row while GROUP BY folds them.
- OVER holds PARTITION BY and ORDER BY and a frame.
- On ties RANK skips and DENSE_RANK does not and ROW_NUMBER counts on.
- Filter window results in an outer query.
- ORDER BY with no frame means RANGE which lumps peers together.
- LAST_VALUE needs a frame that reaches the end.
- Index the PARTITION BY then ORDER BY columns to skip the sort.

The next lesson **Stored Procedures** moves logic like this nightly credit check into named programs that live inside the database.
