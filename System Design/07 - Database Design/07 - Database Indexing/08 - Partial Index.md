# Partial Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/partial-index

Most queries on a busy table ask about a small slice of it. The packing screen wants pending orders and the bell icon wants unread notifications. A partial index stores entries only for rows that match a WHERE clause written into CREATE INDEX. So it stays tiny and writes to other rows skip it. The planner may use it only when it can prove the query asks for rows inside that clause.

![An index on created_at for pending orders takes 8 pages against 551 for a full one. Queries need a WHERE that implies the predicate and a generic plan cannot use it](../images/partial-index/overview.png)

*One WHERE clause on the index and three rules that follow from it.*

This lesson measures one on PostgreSQL 17 and SQLite. It covers implication and bound parameters and writes that move rows in and out. Partial unique rules and engine support follow before a story from Nagapattinam and a demo.

---

## 1. Understanding the Words

These terms come up whenever an index covers only part of a table.

| Term | Meaning |
|---|---|
| Partial index | An index with a WHERE clause so only matching rows get entries |
| Predicate | That WHERE clause on the index |
| Filtered index | The SQL Server name for a partial index |
| Hot subset | The few rows that most queries ask about |
| Implication | Proof that every row the query wants satisfies the predicate |
| Custom plan | A plan made with the actual parameter values |
| Generic plan | One plan reused for any parameter value |
| Immutable function | Returns the same result for the same input forever |

> 💡 **Think of It Like This**
> 
> Think about a cobbler outside a bus stand. His carbon slip book holds every repair from six years. Behind him a small shelf holds token cards only for pairs still waiting in order of the promised day.
> 
> A quick polish done on the spot never gets a card. When a pair is collected he pulls its card out. Asked which pairs are due today he reads the shelf. Asked how many pairs he stitched last Pongal he opens the slip book.
> 
> On Sundays his nephew minds the stall. The nephew picks where to look before he hears the question. Since it might be about any pair he always opens the slip book.
> 
> **The slip book is the table and the shelf is the partial index. Still waiting is the predicate and the promised day is the key. The polish is a write outside the predicate and pulling a card moves a row out. The nephew is a generic plan that must suit any value so he never trusts the shelf.**

---

## 2. Index Only the Rows You Ask For

A partial index is a normal B tree with a WHERE clause attached. Each one below serves a hot subset.

```sql
CREATE INDEX orders_pending_created
  ON orders (created_at)
  WHERE status = 'pending';

CREATE INDEX notifications_unread
  ON notifications (user_id, created_at)
  WHERE read_at IS NULL;

CREATE INDEX sellers_active_city
  ON sellers (city_id)
  WHERE is_active;
```

Sizes below come from 2 lakh orders with 2,000 pending. PostgreSQL pages are 8 KB and SQLite pages are 4 KB.

| Object | PostgreSQL 17 Pages | SQLite Pages |
|---|---|---|
| The orders table | 1,679 | 1,780 |
| Full index on created_at | 551 | 975 |
| Full index on status | 175 | Not built |
| Partial index on created_at for pending | 8 | 11 |

Eight pages stay cached when the big indexes do not. Delivered rows never write to it. Reads walk a few entries in order with no sort.

The key and the predicate use different columns. The key is created_at because the screen sorts by it and the predicate is on status because the screen filters by it. An index on status `WHERE status = 'pending'` would hold 2,000 copies of one word and give no order.

```plaintext
EXPLAIN (COSTS OFF)
SELECT id, shop_id FROM orders
WHERE status = 'pending' ORDER BY created_at LIMIT 50;

 Limit
   ->  Index Scan using orders_pending_created on orders

EXPLAIN (COSTS OFF)
SELECT count(*) FROM orders WHERE status = 'pending';

 Aggregate
   ->  Index Only Scan using orders_pending_created on orders
```

There is no Filter line and no Sort node. PostgreSQL knows every entry is pending so it drops the status test and even counts from the index alone.

---

## 3. The Query Must Imply the Predicate

The planner uses a partial index only if it proves while planning that every wanted row is inside the predicate. It reads the query text and never the data.

![Both engines use the partial index for an extra condition and an IS NOT NULL index and refuse a wider IN list. Only PostgreSQL proves a range and only SQLite uses a bound value](../images/partial-index/implies.png)

*PostgreSQL 17 checks next to parts 2 and 3 of the demo.*

- **Narrower is fine.** `status = 'pending' AND kg > 20` still qualifies because extra conditions only remove rows.
- **Wider fails.** `status IN ('pending', 'packed')` also wants packed rows the index never stored.
- **IS NOT NULL comes free.** An equality is never true for NULL so `tracking_no = ?` qualifies even unbound. The Foreign Keys lesson used this shape for a nullable key.
- **PostgreSQL does some algebra.** It proved `kg >= 43` implies `kg >= 40` and that pending implies `status IN ('pending', 'packed')`. SQLite matched neither.

> **Golden Rule**
> 
> Write the predicate of the index into the query exactly as the index states it. Then every engine can match it without clever proof.

---

## 4. Bound Parameters and Generic Plans

Apps rarely send literals. Drivers and ORMs send `status = $1` and pass the value separately. Whether the planner sees that value depends on the engine.

PostgreSQL plans the first five runs of a prepared statement with the real value. From the sixth it may keep one generic plan if its estimate is not much above the custom plans plus their planning effort. A generic plan must suit any $1 so it cannot prove the predicate.

![Runs 1 to 5 use the partial index and read 154 pages. Run 6 keeps a generic plan that cannot prove status = $1 and walks orders_created past 1,98,000 rows](../images/partial-index/generic.png)

*One prepared statement before and after run 6.*

```sql
PREPARE queue(text) AS
SELECT o.id, s.name FROM orders o JOIN shops s ON s.id = o.shop_id
WHERE o.status = $1 ORDER BY o.created_at LIMIT 50;

EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, SUMMARY OFF, BUFFERS)
EXECUTE queue('pending');
```

```plaintext
Custom plan on runs 1 to 5
   Buffers: shared hit=154
   ->  Index Scan using orders_pending_created on orders o (actual rows=50 loops=1)

Generic plan on run 6
   Buffers: shared hit=1815 read=544
   ->  Index Scan using orders_created on orders o (actual rows=50 loops=1)
         Filter: (status = $1)
         Rows Removed by Filter: 198000
```

pg_prepared_statements showed 1 generic plan and 5 custom ones. The generic plan guessed 66,667 rows for any status so walking orders_created looked cheap for 50 of them. Pending orders were the newest so it passed every older row first. A single table query under `plan_cache_mode = force_generic_plan` lost the index too.

- **Write a fixed value in the SQL.** A screen that only lists pending orders should send `status = 'pending'` as text. That statement used the partial index on every run.
- **Force custom plans.** `SET plan_cache_mode = force_custom_plan` for one role or transaction replans each run and pays planning time on every call.
- **Test the way the app runs.** Run the prepared query six times and read the last plan.

SQLite behaved differently. With nothing bound EXPLAIN QUERY PLAN picked the full index. With pending bound it picked the partial one because SQLite replans when a bound value could change the plan. SQL Server docs warn that parameterised queries can miss a filtered index.

---

## 5. Writes When Rows Move In and Out

Every insert and update checks the predicate. Only rows inside it pay for the partial index.

![Delivered inserts touch only the full index while pending inserts touch both. Dispatching 1,000 orders removes 1,000 partial entries](../images/partial-index/writes.png)

*Part 4 of the demo counted entries around each write.*

In SQLite the 1,000 dispatched orders left at once and the index shrank from 13 pages to 9. Changing kg on 500 pending orders moved neither count.

PostgreSQL writes a new row version on update and the old entry waits for vacuum. In a test table the index still held 800 entries after 200 orders left pending and 600 after VACUUM. A column in any index predicate also counts as indexed for HOT. A status change gave 92 HOT updates out of 200 without the partial index and none with it so every other index got new entries too.

Pick a predicate that rows leave once and rarely enter again. A flag that flips every few minutes keeps the index churning.

---

## 6. Partial Unique Indexes

A UNIQUE partial index enforces the rule only inside the predicate. The Unique Constraints lesson used one for active credit lines and the Soft Delete lesson for live emails. Two more common rules follow.

```sql
CREATE UNIQUE INDEX seat_one_active
  ON seat_bookings (seat_id) WHERE status = 'active';

CREATE UNIQUE INDEX addresses_one_primary
  ON addresses (user_id) WHERE is_primary;

INSERT INTO addresses (user_id, line, is_primary)
VALUES (7, 'Market Road', true)
ON CONFLICT (user_id) WHERE is_primary
DO UPDATE SET line = EXCLUDED.line;
```

Seat 14 kept two cancelled bookings and one active one while a second active booking failed. Without `WHERE is_primary` in the conflict target both PostgreSQL 17 and SQLite raised an error. To move the primary flag clear the old row first and then set the new one inside one transaction.

---

## 7. Engine Support and Predicate Rules

Support differs more here than for most index types.

| Engine | Support | Limits Worth Knowing |
|---|---|---|
| PostgreSQL | Yes | Predicate functions must be IMMUTABLE. The planner proves ranges and IN lists |
| SQLite | Yes since 3.8.0 | No parameters or subqueries or non deterministic functions. Matching is mostly term by term |
| SQL Server | Called a filtered index | Only column comparisons with constants joined by AND plus IN lists. No OR and no computed columns |
| MySQL | No | An expression index that returns NULL for other rows or a separate table |

A predicate must give the same answer for a row forever or the stored entries would go stale.

```sql
CREATE INDEX orders_recent ON orders (created_at)
  WHERE created_at > now() - interval '7 days';
ERROR:  functions in index predicate must be marked IMMUTABLE

CREATE INDEX orders_since_nov ON orders (created_at)
  WHERE created_at > timestamptz '2026-11-01 00:00+05:30';
CREATE INDEX
```

current_date failed in the same way. A fixed cut off works and can be rebuilt monthly with CREATE INDEX CONCURRENTLY. Part 6 of the demo shows SQLite refusing three predicates.

- **MySQL Expression Index With CASE**: Index `(CASE WHEN status = 'pending' THEN created_at END)` and repeat it in queries. InnoDB still stores a NULL entry for every other row so it suits unique rules more than size.
- **MySQL Separate Table**: A pending_orders table holds only hot rows and is written in the same transaction as orders. It stays small but the app or a trigger must keep both in step.

The Expression Index lesson covers indexes on computed values in depth.

---

## 8. A Real Story: The Screen That Slowed After Six Refreshes

Nagapattinam is a fishing harbour town on the Tamil Nadu coast. Dried fish from its yards goes by lorry to grocery shops across the south.

Mariappan Sekar runs a dried fish wholesale business there that ships about 1,800 orders a day to 6,000 shops. Developer Anbarasi Durairaj built the order system on PostgreSQL 17 with a Spring Boot service. After four years the orders table held 26 lakh rows.

Six tablets in the packing shed show pending orders oldest first and refresh every 20 seconds. In March the queue began to lag so Anbarasi added a partial index on created_at for pending rows. Her psql test read about 150 pages. In the shed the screen was quick for a minute after the deploy and then slow again.

Shops stock up before the fishing ban that starts on 15 April. On 9 April pending orders reached 2,000 and refreshes took seconds or timed out. Packers worked from paper lists and 212 orders missed the evening lorry to Kochi. Mariappan asked about a bigger database server.

![A partial index fast in psql met a bound parameter. The sixth run switched to a generic plan and 212 orders missed the lorry](../images/partial-index/story.png)

*Fast in testing and slow in the shed.*

Anbarasi asked for one evening before any new hardware.

> 💡 **Step by Step**
> 
> - pg_stat_statements put the queue query on top. In the service code pending went in as a bind value.
> - She prepared that query in psql and ran it six times. The sixth EXPLAIN walked orders_created past about 26 lakh older rows.
> - pg_prepared_statements showed 1 generic plan and 5 custom ones. The driver kept a server side prepared statement on each pooled connection.
> - The queue only ever lists pending orders. So she wrote `'pending'` into the SQL text and dropped the parameter.
> - She added a release check that runs the queue query seven times through the driver and fails if the last plan skips the partial index.

The tablets went back to about 150 pages per refresh and the same server handled the April rush.

---

## 9. Measure a Partial Index in SQLite

This demo loads 2 lakh orders with 2,000 pending. It compares sizes and plans and binds a parameter. Then it counts entries through five writes and tests a partial unique index.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
const plan = (sql, ...args) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all(...args).map((r) => r.detail).join(" then ");
const size = (name) => db.prepare("SELECT count(*) AS pages, coalesce(sum(ncell), 0) AS entries FROM dbstat WHERE name = ?").get(name);
const attempt = (label, sql) => {
  try {
    db.exec(sql);
    console.log(`  ${label}: ok`);
  } catch (err) {
    console.log(`  ${label}: ${err.message}`);
  }
};

db.exec(`CREATE TABLE orders (
  id          INTEGER PRIMARY KEY,
  shop_id     INTEGER NOT NULL,
  status      TEXT    NOT NULL,
  kg          INTEGER NOT NULL,
  tracking_no TEXT,
  created_at  TEXT    NOT NULL
) STRICT`);

const stamp = (n) => {
  const minutes = n * 3;
  const day = 1 + Math.floor(minutes / 1440);
  const hh = String(Math.floor((minutes % 1440) / 60)).padStart(2, "0");
  const mm = String(minutes % 60).padStart(2, "0");
  return `D${String(day).padStart(4, "0")} ${hh}:${mm}`;
};
const statusOf = (n) => (n > 198000 ? "pending" : n % 50 === 0 ? "cancelled" : "delivered");
const addOrder = db.prepare("INSERT INTO orders (shop_id, status, kg, tracking_no, created_at) VALUES (?, ?, ?, ?, ?)");
const load = (from, to, status) => {
  db.exec("BEGIN");
  for (let n = from; n <= to; n++) {
    addOrder.run(1 + (n % 2900), status ?? statusOf(n), 5 + (n % 40), n % 40 === 0 ? `NGP${n}` : null, stamp(n));
  }
  db.exec("COMMIT");
};
load(1, 200000);

db.exec("CREATE INDEX orders_created ON orders (created_at)");
db.exec("CREATE INDEX orders_pending_created ON orders (created_at) WHERE status = 'pending'");
db.exec("CREATE INDEX orders_tracking ON orders (tracking_no) WHERE tracking_no IS NOT NULL");

const counts = db.prepare("SELECT status, count(*) AS n FROM orders GROUP BY status ORDER BY n DESC").all();
console.log("1. Size of a full index and a partial index");
console.log(`  rows: ${counts.map((r) => `${r.status} ${r.n}`).join(" | ")}`);
console.log(`  table orders: ${size("orders").pages} pages`);
for (const name of ["orders_created", "orders_pending_created", "orders_tracking"]) {
  const s = size(name);
  console.log(`  ${name}: ${s.pages} pages and ${s.entries} entries`);
}

const queue = (where) => `SELECT id, shop_id FROM orders WHERE ${where} ORDER BY created_at LIMIT 50`;
console.log("\n2. Which queries can use the partial index");
const shapes = [
  ["status = 'pending'", queue("status = 'pending'")],
  ["status = 'pending' AND kg > 20", queue("status = 'pending' AND kg > 20")],
  ["status = 'cancelled'", queue("status = 'cancelled'")],
  ["status IN ('pending', 'packed')", queue("status IN ('pending', 'packed')")],
  ["tracking_no = 'NGP120'", "SELECT id FROM orders WHERE tracking_no = 'NGP120'"],
  ["tracking_no = ? with nothing bound", "SELECT id FROM orders WHERE tracking_no = ?"],
];
for (const [label, sql] of shapes) console.log(`  ${label}\n    ${plan(sql)}`);

let seen = 0;
db.function("seen", () => {
  seen++;
  return 1;
});
const rowsRead = (stmt, ...args) => {
  seen = 0;
  stmt.all(...args);
  return seen;
};
const bound = queue("status = ?");
console.log("\n3. A bound parameter in place of the literal");
console.log(`  plan before binding: ${plan(bound)}`);
console.log(`  plan with 'pending' bound: ${plan(bound, "pending")}`);
console.log(`  plan with 'cancelled' bound: ${plan(bound, "cancelled")}`);
const literal = db.prepare(queue("seen() AND status = 'pending'"));
const param = db.prepare(queue("seen() AND status = ?"));
console.log(`  rows read with the literal 'pending': ${rowsRead(literal)}`);
console.log(`  rows read with ? = 'pending': ${rowsRead(param, "pending")}`);
console.log(`  rows read with ? = 'cancelled': ${rowsRead(param, "cancelled")}`);
console.log(`  rows read with ? = 'pending' again: ${rowsRead(param, "pending")}`);

const step = (label, work) => {
  const before = [size("orders_created"), size("orders_pending_created")];
  work();
  const after = [size("orders_created"), size("orders_pending_created")];
  const diff = (i) => after[i].entries - before[i].entries;
  console.log(`  ${label}`);
  console.log(`    full index ${diff(0) >= 0 ? "+" : ""}${diff(0)} entries | partial index ${diff(1) >= 0 ? "+" : ""}${diff(1)} entries and ${before[1].pages} to ${after[1].pages} pages`);
};
console.log("\n4. What each write does to both indexes");
step("insert 10000 delivered orders", () => load(200001, 210000, "delivered"));
step("insert 300 pending orders", () => load(210001, 210300, "pending"));
step("dispatch the 1000 oldest pending orders", () => {
  db.exec("UPDATE orders SET status = 'delivered' WHERE id IN (SELECT id FROM orders WHERE status = 'pending' ORDER BY created_at LIMIT 1000)");
});
step("put 40 delivered orders back on hold as pending", () => {
  db.exec("UPDATE orders SET status = 'pending' WHERE id BETWEEN 1001 AND 1040");
});
step("change kg on 500 pending orders", () => {
  db.exec("UPDATE orders SET kg = kg + 1 WHERE id IN (SELECT id FROM orders WHERE status = 'pending' LIMIT 500)");
});

db.exec(`CREATE TABLE shop_addresses (
  id         INTEGER PRIMARY KEY,
  shop_id    INTEGER NOT NULL,
  line       TEXT    NOT NULL,
  is_primary INTEGER NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1))
) STRICT`);
db.exec("CREATE UNIQUE INDEX shop_one_primary ON shop_addresses (shop_id) WHERE is_primary = 1");
console.log("\n5. A partial unique index for one primary address per shop");
attempt("shop 41 primary address", "INSERT INTO shop_addresses (shop_id, line, is_primary) VALUES (41, 'Main Road shop', 1)");
attempt("shop 41 godown address", "INSERT INTO shop_addresses (shop_id, line) VALUES (41, 'Fish market godown')");
attempt("shop 41 second godown", "INSERT INTO shop_addresses (shop_id, line) VALUES (41, 'Harbour shed')");
attempt("shop 41 second primary", "INSERT INTO shop_addresses (shop_id, line, is_primary) VALUES (41, 'New shop', 1)");
const upsert = "INSERT INTO shop_addresses (shop_id, line, is_primary) VALUES (41, 'New shop', 1) ON CONFLICT (shop_id)";
attempt("upsert ON CONFLICT (shop_id)", `${upsert} DO UPDATE SET line = excluded.line`);
attempt("upsert ON CONFLICT (shop_id) WHERE is_primary = 1", `${upsert} WHERE is_primary = 1 DO UPDATE SET line = excluded.line`);
const rows = db.prepare("SELECT line, is_primary FROM shop_addresses ORDER BY id").all();
console.log(`  shop 41 now: ${rows.map((r) => `${r.line}${r.is_primary ? " (primary)" : ""}`).join(" | ")}`);

console.log("\n6. Predicates that SQLite refuses");
attempt("WHERE created_at > datetime('now')", "CREATE INDEX orders_recent ON orders (created_at) WHERE created_at > datetime('now')");
attempt("WHERE kg > abs(random() % 40)", "CREATE INDEX orders_random ON orders (created_at) WHERE kg > abs(random() % 40)");
attempt("WHERE shop_id IN (SELECT 41)", "CREATE INDEX orders_sub ON orders (created_at) WHERE shop_id IN (SELECT 41)");
```

Save the file as partial_index.mjs and run `node partial_index.mjs` in a terminal.

```plaintext
1. Size of a full index and a partial index
  rows: delivered 194040 | cancelled 3960 | pending 2000
  table orders: 1780 pages
  orders_created: 975 pages and 200000 entries
  orders_pending_created: 11 pages and 2000 entries
  orders_tracking: 23 pages and 5000 entries

2. Which queries can use the partial index
  status = 'pending'
    SCAN orders USING INDEX orders_pending_created
  status = 'pending' AND kg > 20
    SCAN orders USING INDEX orders_pending_created
  status = 'cancelled'
    SCAN orders USING INDEX orders_created
  status IN ('pending', 'packed')
    SCAN orders USING INDEX orders_created
  tracking_no = 'NGP120'
    SEARCH orders USING COVERING INDEX orders_tracking (tracking_no=?)
  tracking_no = ? with nothing bound
    SEARCH orders USING COVERING INDEX orders_tracking (tracking_no=?)

3. A bound parameter in place of the literal
  plan before binding: SCAN orders USING INDEX orders_created
  plan with 'pending' bound: SCAN orders USING INDEX orders_pending_created
  plan with 'cancelled' bound: SCAN orders USING INDEX orders_created
  rows read with the literal 'pending': 50
  rows read with ? = 'pending': 50
  rows read with ? = 'cancelled': 2500
  rows read with ? = 'pending' again: 50

4. What each write does to both indexes
  insert 10000 delivered orders
    full index +10000 entries | partial index +0 entries and 11 to 11 pages
  insert 300 pending orders
    full index +300 entries | partial index +300 entries and 11 to 13 pages
  dispatch the 1000 oldest pending orders
    full index +0 entries | partial index -1000 entries and 13 to 9 pages
  put 40 delivered orders back on hold as pending
    full index +0 entries | partial index +40 entries and 9 to 9 pages
  change kg on 500 pending orders
    full index +0 entries | partial index +0 entries and 9 to 9 pages

5. A partial unique index for one primary address per shop
  shop 41 primary address: ok
  shop 41 godown address: ok
  shop 41 second godown: ok
  shop 41 second primary: UNIQUE constraint failed: shop_addresses.shop_id
  upsert ON CONFLICT (shop_id): ON CONFLICT clause does not match any PRIMARY KEY or UNIQUE constraint
  upsert ON CONFLICT (shop_id) WHERE is_primary = 1: ok
  shop 41 now: New shop (primary) | Fish market godown | Harbour shed

6. Predicates that SQLite refuses
  WHERE created_at > datetime('now'): non-deterministic use of datetime() in an index
  WHERE kg > abs(random() % 40): non-deterministic functions prohibited in partial index WHERE clauses
  WHERE shop_id IN (SELECT 41): subqueries prohibited in partial index WHERE clauses
```

Here is what each part of the code does.

1. **orders and load.** Every 50th order is cancelled and the newest 2,000 are pending.
2. **size.** Reads pages and cells from dbstat. For an index the cells are its entries.
3. **seen.** A JavaScript function placed first in WHERE that counts every row SQLite reads.
4. **step.** Prints how many entries each index gained or lost during one write.
5. **shop_addresses.** One primary address per shop through a partial unique index and an upsert.

Notice that the partial index is 11 pages against 975. The cancelled query read 2,500 rows while pending read 50. Ten thousand delivered rows left the partial index untouched.

Try these changes yourself.

1. Change the predicate to `status IN ('pending', 'packed')` and see which queries in part 2 still use it.
2. Add a second partial index for cancelled orders and compare its pages and rows read with the pending one.
3. Bind delivered to the parameter query in part 3 and count the rows it reads.

---

## 10. Common Mistakes

These show up in reviews and in slow query logs.

- Testing with a literal in psql while the app sends a bound parameter.
- Querying several statuses against an index built for one.
- Adding a new status in the app while the index predicate stays the same.
- Creating a partial index for every status and screen. Each adds planning work and upkeep.
- Putting the filter column in the key when another column gives the order.
- Expecting a CASE expression index in MySQL to be small.

---

## 11. Interview Questions

Expect these in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is a partial index? | An index with a WHERE clause so only matching rows get entries. |
| When can the planner use it? | When the query WHERE implies the index predicate. |
| Why can `status = $1` miss it in PostgreSQL? | From the sixth run a generic plan may be kept and it must work for any value. |
| Can the predicate use now()? | No. PostgreSQL requires IMMUTABLE functions and SQLite refuses non deterministic ones. |
| How do you allow one active booking per seat? | A unique index on seat_id WHERE status is active. |
| What does MySQL offer instead? | An expression index that is NULL for other rows or a separate table. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- A partial index stores entries only for rows matching its WHERE clause.
- It stays small and rows outside the predicate never write to it.
- A query can use it only when its WHERE implies the predicate. PostgreSQL proves more than SQLite.
- A PostgreSQL generic plan with a bound parameter cannot use it.
- Rows leave it at once in SQLite and after vacuum in PostgreSQL.
- Partial unique indexes need the WHERE repeated in ON CONFLICT.
- MySQL has none and no predicate may depend on the clock.

The next lesson **Expression Index** indexes the result of a function or calculation instead of a plain column.
