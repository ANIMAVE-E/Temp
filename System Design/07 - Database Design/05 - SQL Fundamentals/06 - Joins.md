# Joins

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/joins

A join puts rows from two tables side by side when they match on a rule. Normalization split your data into customers and orders and items. Joins put it back together for every screen. Most join bugs throw no error. A row goes missing or a total comes out double and the query still runs.

![Four customers and four orders give 3 rows with INNER and 5 with LEFT and 4 with RIGHT. FULL OUTER gives 6 and CROSS gives 16](../images/joins/overview.png)

*One pair of tables and six different row counts.*

This lesson uses tiny tables so you can check every row by hand. It covers each join type and the WHERE filter that quietly breaks a LEFT JOIN. Then come composite keys and anti and semi joins and the row explosion that inflates sums. It ends with long chains and aliases and how a database runs a join. A furniture workshop in Nagina shows what one inflated sum cost.

---

## 1. Understanding the Words

These words come up in every SQL round.

| Term | Meaning |
|---|---|
| Inner join | Keeps only pairs that matched |
| Outer join | Also keeps unmatched rows with NULL on the missing side |
| Cross join | Pairs every row of one table with every row of the other |
| Self join | Joins a table to itself under two aliases |
| Semi join | Returns each left row with a match once |
| Anti join | Returns left rows with no match |
| Fan out | One row becoming many after a join to a child table |

> 💡 **Think of It Like This**
> 
> Think about the secretary of a housing society collecting monthly maintenance. She matches the flat list against the bank sheet where each payment names a flat. At the meeting she reads every flat with its amount and a blank for unpaid ones. The blanks go up on the notice board.
> 
> One payment names flat 1104 in a building of ten floors. For the yearly chart she writes every flat against every month. Wing representatives are residents too. Flat 101 exists in wings A and B so she matches wing and number together.
> 
> **The flat number is the join column. Flats with receipts are an INNER JOIN and the list with blanks is a LEFT JOIN. The notice board is an anti join. Flat 1104 is the row only a RIGHT or FULL OUTER JOIN keeps. The yearly chart is a CROSS JOIN and the representative is a SELF JOIN. Wing plus number is a composite key.**

---

## 2. The Sample Tables

Most examples run on these rows from a furniture workshop.

```plaintext
customers (id | name)
  1 | Doon Interiors
  2 | Terai Furnishers
  3 | Pinegrove Resort
  4 | Hill Crest Hotel

orders (id | customer_id | status)
  101 | 1    | delivered
  102 | 1    | pending
  103 | 2    | delivered
  104 | NULL | delivered
```

Two customers have no orders. Order 104 is a walk in counter sale so its customer_id is NULL. Later sections add order_items and payments as children of orders plus rates and carvers.

---

## 3. INNER JOIN

An inner join keeps a pair of rows only when the ON condition holds.

```sql
SELECT c.name, o.id, o.status
FROM customers c
JOIN orders o ON o.customer_id = c.id;
```

```plaintext
Doon Interiors   | 101 | delivered
Doon Interiors   | 102 | pending
Terai Furnishers | 103 | delivered
```

- **JOIN means INNER JOIN.** The word INNER is optional.
- **Unmatched rows vanish from both sides.** Customers 3 and 4 drop out and so does order 104.
- **NULL never matches.** As the DQL lesson showed `NULL = 4` is UNKNOWN.

Old code writes `FROM customers c, orders o WHERE ...` instead. Lose that WHERE and it becomes a cross join so prefer JOIN with ON.

---

## 4. LEFT JOIN and the WHERE Trap

A left join keeps every row of the left table. Where nothing matches the right side columns come back as NULL.

```sql
SELECT c.name, o.id, o.status
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id;
```

```plaintext
Doon Interiors   | 101  | delivered
Doon Interiors   | 102  | pending
Terai Furnishers | 103  | delivered
Pinegrove Resort | NULL | NULL
Hill Crest Hotel | NULL | NULL
```

Now ask for every customer with only their delivered orders. The first try usually tests status in WHERE.

```sql
SELECT c.name, o.id
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.status = 'delivered';

SELECT c.name, o.id
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id AND o.status = 'delivered';
```

![In WHERE the status test meets NULL for two customers and drops them so 2 rows remain. In ON the join matches only delivered orders and all 4 customers stay](../images/joins/where-on.png)

*Where the filter sits decides who survives.*

The first query returns 2 rows and the second returns 4. WHERE runs after the join and the padded rows fail its test. The LEFT JOIN now acts like an inner join and nothing warns you.

> **Golden Rule**
> 
> In a LEFT JOIN put tests on the right table in ON and tests on the left table in WHERE. The exception is a right side IS NULL test that looks for unmatched rows.

The opposite slip also happens. `ON o.customer_id = c.id AND c.id = 1` still returns all four customers because a left table test in ON filters nothing.

---

## 5. RIGHT JOIN and FULL OUTER JOIN

A right join keeps all right rows. A full outer join keeps every row from both sides.

```sql
SELECT c.name, o.id
FROM customers c
FULL JOIN orders o ON o.customer_id = c.id;
```

```plaintext
Doon Interiors   | 101
Doon Interiors   | 102
Terai Furnishers | 103
Pinegrove Resort | NULL
Hill Crest Hotel | NULL
NULL             | 104
```

RIGHT JOIN here gives the three matched rows plus order 104. It is a left join with the tables swapped so most teams write only LEFT JOIN.

| Database | RIGHT JOIN | FULL OUTER JOIN |
|---|---|---|
| PostgreSQL and Oracle and SQL Server | Yes | Yes |
| MySQL and MariaDB | Yes | No |
| SQLite | Since 3.39 | Since 3.39 |

Where FULL is missing add the unmatched right rows to a left join.

```sql
SELECT c.name, o.id
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
UNION ALL
SELECT c.name, o.id
FROM orders o
LEFT JOIN customers c ON c.id = o.customer_id
WHERE c.id IS NULL;
```

Use UNION ALL because plain UNION would merge real rows that look alike. Full joins suit reconciliation such as your payments against the bank statement.

---

## 6. CROSS JOIN and SELF JOIN

Both look odd at first and both have everyday uses.

```sql
SELECT w.name AS wood, p.name AS polish
FROM woods w
CROSS JOIN polishes p;
```

A cross join has no ON. Two woods and three polishes give six catalogue options. 10,000 rows crossed with 10,000 give ten crore rows so keep it for small lists.

A self join reads one table twice under two aliases. Here supervisor_id points at another carver.

```sql
SELECT w.name AS carver, s.name AS supervisor
FROM carvers w
LEFT JOIN carvers s ON s.id = w.supervisor_id;
```

```plaintext
Haneef | NULL
Kamran | Haneef
Wasim  | Haneef
Jameel | Kamran
```

Haneef runs the workshop and has no supervisor so the query uses LEFT JOIN to keep him. Chains of any depth need the recursive CTE coming two lessons later.

---

## 7. Joining on Composite Keys

When the parent key has two columns the join must match both.

Rates are priced per design and wood so the key of rates is `(code, wood)`. Design K12 has a rosewood rate and a teak rate.

```sql
SELECT i.id, i.wood AS ordered, r.wood AS priced, r.rate
FROM order_items i
JOIN rates r ON r.code = i.design_code
WHERE i.order_id = 101;

SELECT i.id, i.wood AS ordered, r.wood AS priced, r.rate
FROM order_items i
JOIN rates r ON r.code = i.design_code AND r.wood = i.wood
WHERE i.order_id = 101;
```

```plaintext
code only: 4 rows
  1 | teak     | rosewood | ₹48,000
  1 | teak     | teak     | ₹72,000
  2 | rosewood | rosewood | ₹30,000
  3 | rosewood | rosewood | ₹6,000

code and wood: 3 rows
```

Line 1 ordered teak but the partial join also matched rosewood. Any SUM now counts that bed twice. Match every key column and declare the composite foreign key. The Composite Keys lesson covers the design side.

---

## 8. Anti Joins and Semi Joins

Which customers have no orders and which have at least one?

```sql
SELECT c.name FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;

SELECT c.name FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);

SELECT c.name FROM customers c
WHERE c.id NOT IN (SELECT customer_id FROM orders);
```

The first two return Pinegrove and Hill Crest. NOT IN returns nothing because order 104 put a NULL in the list. `3 NOT IN (1, 1, 2, NULL)` is UNKNOWN so your quietest customers vanish.

- **LEFT JOIN With IS NULL**: Works everywhere. Test a column that is never NULL on a real match such as the primary key.
- **NOT EXISTS**: Safe with NULL and states the question directly. Most planners run it as a true anti join.

For a semi join a plain JOIN lists Doon Interiors twice. EXISTS returns each customer once and stops at the first match.

```sql
SELECT c.name FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
```

JOIN with DISTINCT gets the same names by building every pair first. The next lesson covers EXISTS in full.

---

## 9. The Row Explosion With Two Children

One child table per join is safe. Two children of the same parent in one join multiply rows.

```sql
SELECT o.id, SUM(i.amount) AS billed, SUM(p.amount) AS paid
FROM orders o
LEFT JOIN order_items i ON i.order_id = o.id
LEFT JOIN payments p ON p.order_id = o.id
GROUP BY o.id;
```

![Order 101 has 3 items and 2 payments so 6 rows appear. Items sum to 2,52,000 rupees and payments to 3,78,000 against 1,26,000 each](../images/joins/fan-out.png)

*Each item shows up twice and each payment three times.*

Items and payments have nothing to do with each other yet the join pairs them. Order 103 has four items and one ₹54,000 advance so paid shows ₹2,16,000. Reporting tools call this a chasm trap.

Shrink each child to one row per order before joining.

```sql
SELECT o.id, COALESCE(i.billed, 0) AS billed, COALESCE(p.paid, 0) AS paid
FROM orders o
LEFT JOIN (SELECT order_id, SUM(amount) AS billed
           FROM order_items GROUP BY order_id) i ON i.order_id = o.id
LEFT JOIN (SELECT order_id, SUM(amount) AS paid
           FROM payments GROUP BY order_id) p ON p.order_id = o.id;
```

- **SUM(DISTINCT) is no fix.** Two payments of ₹50,000 would count once.
- **Check the total.** It must equal a plain SUM over that child table alone.
- **A preview.** The inner SELECT blocks are subqueries in FROM. A CTE writes them more readably.

---

## 10. Long Join Chains and Aliases

A long join is a chain where each new table joins to one already in the query.

```sql
SELECT c.name AS customer, o.id AS order_id, d.name AS design, i.qty
FROM customers c
LEFT JOIN orders o      ON o.customer_id = c.id
LEFT JOIN order_items i ON i.order_id    = o.id
LEFT JOIN designs d     ON d.code        = i.design_code;
```

- **Start from the rows you want back.** The question is about customers so customers comes first.
- **Follow the foreign keys.** Each ON links the new table to one above it.
- **Stay LEFT once you go LEFT.** An inner JOIN lower down needs a match for the NULL rows and drops them. In the demo that version keeps only two customers.
- **Qualify every column.** Both tables have id so `SELECT id` fails as ambiguous. A column added later can break an unqualified query.
- **Use the alias once declared.** PostgreSQL and MySQL reject `customers.name` after `FROM customers c`.
- **Avoid NATURAL JOIN.** It matches every column with the same name. customers and orders share only id so the demo gets 0 rows. `USING (order_id)` is the safe short form.

The optimizer reorders inner joins freely so their written order is for readers. Outer joins limit how far it can reorder.

---

## 11. How a Database Runs a Join

You write what to match and the optimizer picks how. Three algorithms cover almost every plan.

![Nested loop searches once per outer row and wants an index. Hash join builds a table on the smaller input. Merge join walks two sorted inputs](../images/joins/algorithms.png)

*Each method has a sweet spot and a weak spot.*

| Database | Join Algorithms |
|---|---|
| PostgreSQL and Oracle and SQL Server | All three |
| MySQL 8.0.18 and newer | Nested loop and hash |
| SQLite | Nested loop only |

The nested loop depends on an index. It probes the inner table once per outer row. An index on that column makes each probe a quick B tree lookup and without one each probe reads the whole table. Here is the SQLite plan for orders joined to payments.

```plaintext
no index
  SCAN o
  SCAN p LEFT-JOIN

after CREATE INDEX payments_order_id_idx ON payments (order_id)
  SCAN o
  SEARCH p USING INDEX payments_order_id_idx (order_id=?) LEFT-JOIN
```

Primary keys are indexed already. As the One to Many lesson showed most databases leave the foreign key column unindexed. A hash join needs no index but must hold its hash table in memory. PostgreSQL sets that limit with work_mem and spills to disk in batches beyond it.

> **Golden Rule**
> 
> Index every foreign key you join on. Then check that EXPLAIN shows a search on the inner side and not a scan.

---

## 12. A Real Story: The Advance Counted Four Times

Nagina in Bijnor district of west Uttar Pradesh is known for carved rosewood and ebony.

One workshop there sells carved beds and tables to hotels in Uttarakhand. Owner Tanvir Farooqui takes a 30 percent advance and collects the balance before a truck leaves. Developer Mehwish Hashmi built the dispatch screen in summer when most orders had one or two lines. Billed and paid and balance came from one query joining orders to both children.

From October to December resorts ordered whole rooms. An order with four lines and one advance became four rows. The advance counted four times and the balance fell below zero. The screen marked those orders paid and they were loaded.

In January the accountant matched the bank statement with the screen. Collections were ₹15,96,000 short across 14 orders with four or more lines each.

![One join over items and payments turned a 54,000 rupee advance into 2,16,000. The balance went below zero and 14 trucks left unpaid](../images/joins/story.png)

*One query over two children released unpaid trucks.*

> 💡 **Step by Step**
> 
> - Mehwish ran order 103 without GROUP BY and saw ₹54,000 on four rows.
> - She summed items and payments per order first and joined the two totals to orders.
> - A new test compares the report total with plain sums over each child table.
> - Both child tables got an index on order_id since the sums run on every screen load.
> - A truck now leaves only at zero balance and Tanvir signs off orders above ₹1,00,000.
> - The team called all 14 buyers with item lists and payment receipts.

Eleven buyers paid within a month. Three resorts still owed ₹3,42,000 when the next season began.

---

## 13. Run Every Join in SQLite

This demo builds the workshop tables and runs every query in this lesson with its exact rows and plans.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
PRAGMA foreign_keys = ON;
CREATE TABLE customers (
  id   INTEGER PRIMARY KEY,
  name TEXT NOT NULL
);
CREATE TABLE orders (
  id          INTEGER PRIMARY KEY,
  customer_id INTEGER REFERENCES customers(id),
  status      TEXT NOT NULL
);
CREATE TABLE designs (
  code TEXT PRIMARY KEY,
  name TEXT NOT NULL
);
CREATE TABLE rates (
  code TEXT NOT NULL REFERENCES designs(code),
  wood TEXT NOT NULL,
  rate INTEGER NOT NULL,
  PRIMARY KEY (code, wood)
);
CREATE TABLE order_items (
  id          INTEGER PRIMARY KEY,
  order_id    INTEGER NOT NULL REFERENCES orders(id),
  design_code TEXT NOT NULL,
  wood        TEXT NOT NULL,
  qty         INTEGER NOT NULL,
  amount      INTEGER NOT NULL,
  FOREIGN KEY (design_code, wood) REFERENCES rates(code, wood)
);
CREATE TABLE payments (
  id       INTEGER PRIMARY KEY,
  order_id INTEGER NOT NULL REFERENCES orders(id),
  amount   INTEGER NOT NULL
);
CREATE TABLE carvers (
  id            INTEGER PRIMARY KEY,
  name          TEXT NOT NULL,
  supervisor_id INTEGER REFERENCES carvers(id)
);
CREATE TABLE woods (name TEXT PRIMARY KEY);
CREATE TABLE polishes (name TEXT PRIMARY KEY);

INSERT INTO customers VALUES (1, 'Doon Interiors'), (2, 'Terai Furnishers'), (3, 'Pinegrove Resort'), (4, 'Hill Crest Hotel');
INSERT INTO orders VALUES (101, 1, 'delivered'), (102, 1, 'pending'), (103, 2, 'delivered'), (104, NULL, 'delivered');
INSERT INTO designs VALUES ('K12', 'King bed'), ('T07', 'Dining table'), ('C03', 'Carved chair'), ('M05', 'Mirror frame');
INSERT INTO rates VALUES ('K12', 'rosewood', 48000), ('K12', 'teak', 72000), ('T07', 'rosewood', 30000), ('C03', 'rosewood', 6000), ('M05', 'rosewood', 9000);
INSERT INTO order_items VALUES
  (1, 101, 'K12', 'teak', 1, 72000), (2, 101, 'T07', 'rosewood', 1, 30000), (3, 101, 'C03', 'rosewood', 4, 24000),
  (4, 102, 'T07', 'rosewood', 1, 30000),
  (5, 103, 'K12', 'rosewood', 2, 96000), (6, 103, 'T07', 'rosewood', 1, 30000), (7, 103, 'C03', 'rosewood', 6, 36000), (8, 103, 'M05', 'rosewood', 2, 18000),
  (9, 104, 'C03', 'rosewood', 2, 12000);
INSERT INTO payments VALUES (1, 101, 40000), (2, 101, 86000), (3, 103, 54000), (4, 104, 12000);
INSERT INTO carvers VALUES (1, 'Haneef', NULL), (2, 'Kamran', 1), (3, 'Wasim', 1), (4, 'Jameel', 2);
INSERT INTO woods VALUES ('rosewood'), ('teak');
INSERT INTO polishes VALUES ('matte'), ('gloss'), ('natural');
`);

const all = (sql) => db.prepare(sql).all();
const MONEY = new Set(["rate", "billed", "paid", "due"]);
const cell = ([k, v]) => (v === null ? "NULL" : MONEY.has(k) ? `${v < 0 ? "-" : ""}₹${Math.abs(v).toLocaleString("en-IN")}` : String(v));
const show = (title, sql) => {
  const rows = all(sql);
  console.log(`${title} (${rows.length} rows)`);
  for (const r of rows) console.log(`  ${Object.entries(r).map(cell).join(" | ")}`);
  console.log("");
};
const fail = (title, sql) => {
  try {
    all(sql);
  } catch (err) {
    console.log(`${title}: ${err.message}`);
  }
};

show("INNER JOIN", `
  SELECT c.name, o.id, o.status FROM customers c
  JOIN orders o ON o.customer_id = c.id ORDER BY o.id`);
show("LEFT JOIN", `
  SELECT c.name, o.id, o.status FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id ORDER BY c.id, o.id`);
show("LEFT JOIN with status in WHERE", `
  SELECT c.name, o.id FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id
  WHERE o.status = 'delivered' ORDER BY c.id`);
show("LEFT JOIN with status in ON", `
  SELECT c.name, o.id FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id AND o.status = 'delivered' ORDER BY c.id`);
show("LEFT JOIN with a customer filter in ON", `
  SELECT c.name, o.id FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id AND c.id = 1 ORDER BY c.id, o.id`);
show("RIGHT JOIN", `
  SELECT c.name, o.id FROM customers c
  RIGHT JOIN orders o ON o.customer_id = c.id ORDER BY o.id`);
show("FULL OUTER JOIN", `
  SELECT c.name, o.id FROM customers c
  FULL JOIN orders o ON o.customer_id = c.id ORDER BY c.id NULLS LAST, o.id`);
show("FULL OUTER JOIN built from LEFT JOIN and UNION ALL", `
  SELECT c.name, o.id FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id
  UNION ALL
  SELECT c.name, o.id FROM orders o
  LEFT JOIN customers c ON c.id = o.customer_id
  WHERE c.id IS NULL`);
show("CROSS JOIN", `
  SELECT w.name AS wood, p.name AS polish FROM woods w CROSS JOIN polishes p ORDER BY w.name, p.name`);
show("SELF JOIN with LEFT JOIN", `
  SELECT w.name AS carver, s.name AS supervisor FROM carvers w
  LEFT JOIN carvers s ON s.id = w.supervisor_id ORDER BY w.id`);
show("Composite key joined on code only", `
  SELECT i.id, i.wood AS ordered, r.wood AS priced, r.rate FROM order_items i
  JOIN rates r ON r.code = i.design_code
  WHERE i.order_id = 101 ORDER BY i.id, r.wood`);
show("Composite key joined on code and wood", `
  SELECT i.id, i.wood AS ordered, r.wood AS priced, r.rate FROM order_items i
  JOIN rates r ON r.code = i.design_code AND r.wood = i.wood
  WHERE i.order_id = 101 ORDER BY i.id`);
show("Anti join with LEFT JOIN and IS NULL", `
  SELECT c.name FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id
  WHERE o.id IS NULL ORDER BY c.id`);
show("Anti join with NOT EXISTS", `
  SELECT c.name FROM customers c
  WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id) ORDER BY c.id`);
show("Anti join with NOT IN", `
  SELECT c.name FROM customers c
  WHERE c.id NOT IN (SELECT customer_id FROM orders) ORDER BY c.id`);
show("Customers with an order through JOIN", `
  SELECT c.name FROM customers c
  JOIN orders o ON o.customer_id = c.id ORDER BY c.id`);
show("Semi join with EXISTS", `
  SELECT c.name FROM customers c
  WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id) ORDER BY c.id`);
show("Both children joined at once", `
  SELECT o.id, SUM(i.amount) AS billed, COALESCE(SUM(p.amount), 0) AS paid,
         SUM(i.amount) - COALESCE(SUM(p.amount), 0) AS due
  FROM orders o
  LEFT JOIN order_items i ON i.order_id = o.id
  LEFT JOIN payments p ON p.order_id = o.id
  GROUP BY o.id ORDER BY o.id`);
show("Each child summed before the join", `
  SELECT o.id, COALESCE(i.billed, 0) AS billed, COALESCE(p.paid, 0) AS paid,
         COALESCE(i.billed, 0) - COALESCE(p.paid, 0) AS due
  FROM orders o
  LEFT JOIN (SELECT order_id, SUM(amount) AS billed FROM order_items GROUP BY order_id) i ON i.order_id = o.id
  LEFT JOIN (SELECT order_id, SUM(amount) AS paid FROM payments GROUP BY order_id) p ON p.order_id = o.id
  ORDER BY o.id`);
show("Four tables with LEFT JOIN then JOIN", `
  SELECT c.name, COUNT(i.id) AS lines FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id
  JOIN order_items i ON i.order_id = o.id
  JOIN designs d ON d.code = i.design_code
  GROUP BY c.id ORDER BY c.id`);
show("Four tables with LEFT JOIN all the way", `
  SELECT c.name, COUNT(i.id) AS lines FROM customers c
  LEFT JOIN orders o ON o.customer_id = c.id
  LEFT JOIN order_items i ON i.order_id = o.id
  LEFT JOIN designs d ON d.code = i.design_code
  GROUP BY c.id ORDER BY c.id`);

fail("Unqualified id in a join", `SELECT id FROM customers c JOIN orders o ON o.customer_id = c.id`);
console.log(`NATURAL JOIN of customers and orders: ${all("SELECT * FROM customers NATURAL JOIN orders").length} rows`);
console.log("");

const plan = (title, sql) => {
  console.log(title);
  const rows = db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all();
  const depth = new Map([[0, 0]]);
  for (const r of rows) {
    const d = (depth.get(r.parent) ?? 0) + 1;
    depth.set(r.id, d);
    console.log(`${"  ".repeat(d)}${r.detail}`);
  }
};
const JOIN_SQL = "SELECT o.id, p.amount FROM orders o LEFT JOIN payments p ON p.order_id = o.id";
db.exec("PRAGMA automatic_index = OFF");
plan("Plan with no index on payments.order_id", JOIN_SQL);
db.exec("PRAGMA automatic_index = ON");
plan("Plan with automatic indexes on", JOIN_SQL);
db.exec("CREATE INDEX payments_order_id_idx ON payments (order_id)");
plan("Plan after CREATE INDEX on payments.order_id", JOIN_SQL);
```

Save the file as joins.mjs and run `node joins.mjs` in a terminal.

```plaintext
INNER JOIN (3 rows)
  Doon Interiors | 101 | delivered
  Doon Interiors | 102 | pending
  Terai Furnishers | 103 | delivered

LEFT JOIN (5 rows)
  Doon Interiors | 101 | delivered
  Doon Interiors | 102 | pending
  Terai Furnishers | 103 | delivered
  Pinegrove Resort | NULL | NULL
  Hill Crest Hotel | NULL | NULL

LEFT JOIN with status in WHERE (2 rows)
  Doon Interiors | 101
  Terai Furnishers | 103

LEFT JOIN with status in ON (4 rows)
  Doon Interiors | 101
  Terai Furnishers | 103
  Pinegrove Resort | NULL
  Hill Crest Hotel | NULL

LEFT JOIN with a customer filter in ON (5 rows)
  Doon Interiors | 101
  Doon Interiors | 102
  Terai Furnishers | NULL
  Pinegrove Resort | NULL
  Hill Crest Hotel | NULL

RIGHT JOIN (4 rows)
  Doon Interiors | 101
  Doon Interiors | 102
  Terai Furnishers | 103
  NULL | 104

FULL OUTER JOIN (6 rows)
  Doon Interiors | 101
  Doon Interiors | 102
  Terai Furnishers | 103
  Pinegrove Resort | NULL
  Hill Crest Hotel | NULL
  NULL | 104

FULL OUTER JOIN built from LEFT JOIN and UNION ALL (6 rows)
  Doon Interiors | 101
  Doon Interiors | 102
  Terai Furnishers | 103
  Pinegrove Resort | NULL
  Hill Crest Hotel | NULL
  NULL | 104

CROSS JOIN (6 rows)
  rosewood | gloss
  rosewood | matte
  rosewood | natural
  teak | gloss
  teak | matte
  teak | natural

SELF JOIN with LEFT JOIN (4 rows)
  Haneef | NULL
  Kamran | Haneef
  Wasim | Haneef
  Jameel | Kamran

Composite key joined on code only (4 rows)
  1 | teak | rosewood | ₹48,000
  1 | teak | teak | ₹72,000
  2 | rosewood | rosewood | ₹30,000
  3 | rosewood | rosewood | ₹6,000

Composite key joined on code and wood (3 rows)
  1 | teak | teak | ₹72,000
  2 | rosewood | rosewood | ₹30,000
  3 | rosewood | rosewood | ₹6,000

Anti join with LEFT JOIN and IS NULL (2 rows)
  Pinegrove Resort
  Hill Crest Hotel

Anti join with NOT EXISTS (2 rows)
  Pinegrove Resort
  Hill Crest Hotel

Anti join with NOT IN (0 rows)

Customers with an order through JOIN (3 rows)
  Doon Interiors
  Doon Interiors
  Terai Furnishers

Semi join with EXISTS (2 rows)
  Doon Interiors
  Terai Furnishers

Both children joined at once (4 rows)
  101 | ₹2,52,000 | ₹3,78,000 | -₹1,26,000
  102 | ₹30,000 | ₹0 | ₹30,000
  103 | ₹1,80,000 | ₹2,16,000 | -₹36,000
  104 | ₹12,000 | ₹12,000 | ₹0

Each child summed before the join (4 rows)
  101 | ₹1,26,000 | ₹1,26,000 | ₹0
  102 | ₹30,000 | ₹0 | ₹30,000
  103 | ₹1,80,000 | ₹54,000 | ₹1,26,000
  104 | ₹12,000 | ₹12,000 | ₹0

Four tables with LEFT JOIN then JOIN (2 rows)
  Doon Interiors | 4
  Terai Furnishers | 4

Four tables with LEFT JOIN all the way (4 rows)
  Doon Interiors | 4
  Terai Furnishers | 4
  Pinegrove Resort | 0
  Hill Crest Hotel | 0

Unqualified id in a join: ambiguous column name: id
NATURAL JOIN of customers and orders: 0 rows

Plan with no index on payments.order_id
  SCAN o
  SCAN p LEFT-JOIN
Plan with automatic indexes on
  SCAN o
  BLOOM FILTER ON p (order_id=?)
  SEARCH p USING AUTOMATIC COVERING INDEX (order_id=?) LEFT-JOIN
Plan after CREATE INDEX on payments.order_id
  SCAN o
  SEARCH p USING INDEX payments_order_id_idx (order_id=?) LEFT-JOIN
```

Here is what each part of the code does.

1. **The tables.** orders allows a NULL customer and has two children.
2. **rates.** A two column primary key that order_items references as a pair.
3. **carvers.** A supervisor_id pointing back into the same table.
4. **show.** Prints the row count and every row of one query.
5. **fail.** Prints the ambiguous column error.
6. **plan.** Prints one LEFT JOIN plan as indexing changes.

Two customers vanish once the status test moves to WHERE. NOT IN finds nobody while the other anti joins find two. Order 103 shows ₹36,000 below zero until each child is summed first. With automatic indexes SQLite builds a temporary index and a real one replaces it.

Try these changes yourself.

1. Add two payments for order 102 and watch billed turn into ₹60,000 in the first report.
2. Add `WHERE customer_id IS NOT NULL` inside the NOT IN subquery.
3. Change the self join to an inner JOIN and see who goes missing.

---

## 14. Common Mistakes

These turn up in reviews and in reports that look fine.

- Testing a right table column in WHERE after a LEFT JOIN.
- Using NOT IN on a column that can hold NULL.
- Summing two children of the same parent in one join.
- Matching only part of a composite key.
- Putting an inner JOIN below a LEFT JOIN in a chain.
- Adding DISTINCT to hide repeat rows.

---

## 15. Interview Questions

These come up in SQL rounds for backend roles.

| Question | Short Answer |
|---|---|
| INNER JOIN or LEFT JOIN? | Inner keeps matched pairs. Left keeps every left row with NULL where nothing matched. |
| How can WHERE break a LEFT JOIN? | A right table test is UNKNOWN on NULL rows so WHERE drops them. Put it in ON. |
| How do you emulate FULL OUTER JOIN in MySQL? | LEFT JOIN plus UNION ALL of the unmatched rows from the reverse LEFT JOIN. |
| How do you find rows with no match? | NOT EXISTS or LEFT JOIN with IS NULL. Avoid NOT IN when NULL is possible. |
| What is a semi join? | Left rows with at least one match returned once as with EXISTS. |
| Why do sums grow when you join orders to items and payments? | Every item pairs with every payment. Sum each child first. |
| Name the join algorithms. | Nested loop and hash join and merge join. Nested loops need an index on the inner side. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Inner joins keep matches and outer joins add unmatched rows with NULL.
- Right table tests in a LEFT JOIN go in ON.
- FULL OUTER JOIN is a LEFT JOIN plus the unmatched right rows.
- NOT EXISTS is the safe anti join and EXISTS the semi join.
- Joining both children of a parent at once multiplies rows.
- Match every column of a composite key.
- Index foreign keys so nested loops can search.

The next lesson **Subqueries** explains the SELECT inside a SELECT that powered EXISTS and the summed children here.
