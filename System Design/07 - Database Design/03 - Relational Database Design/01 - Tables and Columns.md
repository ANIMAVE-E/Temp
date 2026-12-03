# Tables and Columns

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/tables-and-columns

A table definition outlives every screen built on it. Its names appear in thousands of queries and its types decide which values can exist at all. Every change after launch is a migration on live data. Module 2 drew the logical model and this lesson builds the physical table.

![Six decisions with good answers. Snake_case names and paise or NUMERIC for money. UTC moments and NOT NULL flags. Audit columns and changes made in steps. Never FLOAT for money](../images/tables-and-columns/overview.png)

*Six choices behind a well designed table.*

This lesson covers naming and data types and when NULL beats a default value. It explains row width and audit columns and how to change a busy column safely. A story from Hathras shows money stored as DOUBLE asking customers for zero rupees.

---

## 1. Understanding the Words

These terms come up whenever a team reviews a CREATE TABLE statement.

| Term | Meaning |
|---|---|
| Precision and scale | Total digits and digits after the point as in NUMERIC(12,2) |
| Audit columns | Columns that record when and by whom a row was made and last changed |
| Optimistic locking | Refusing a save when the row changed after it was read |
| Expand and contract | Adding the new shape and filling it before removing the old one |

> 💡 **Think of It Like This**
> 
> Think about a savings account passbook. Every page has the same printed headings like Date and Deposits.
> 
> Amounts show the exact paisa. A UPI credit leaves the cheque number blank instead of zero. Your address sits once on the first page. Each line names the channel that made it.
> 
> **Headings are column names in one style and exact paisa is an exact money type. A blank cheque number is NULL and the first page is a narrow side table. Each channel is an audit column.**

---

## 2. Naming Tables and Columns

Names are the part of a schema people read most. One style removes a small doubt from every query.

- **Lower case snake_case.** PostgreSQL turns unquoted names into lower case letters. A column created as "InvoiceDate" in quotes needs quotes forever.
- **Plural or singular decided once.** Both work. A schema with orders next to customer is the only wrong answer.
- **No reserved words or spaces.** `order` and `group` and `user` belong to SQL and spaces force quotes.
- **Units and suffixes in the name.** amount_paise and weight_g leave nothing to guess. Use is_ for flags and _at for moments and _on for days and _id for keys.

| Avoid | Prefer | Why |
|---|---|---|
| "Order Details" | order_lines | A space and a reserved word |
| amt | amount_paise | The unit is in the name |
| active | is_active | Reads as a yes or no question |
| user | app_users | Reserved in PostgreSQL |

---

## 3. Integer Sizes and Exact Money

Every number column needs two answers. How big can it grow and must it be exact?

| Type | Bytes | Largest Value | Good For |
|---|---|---|---|
| SMALLINT | 2 | 32,767 | Small closed ranges |
| INTEGER | 4 | 2,147,483,647 | Counts under about 214 crore |
| BIGINT | 8 | 9,223,372,036,854,775,807 | Ids and paise and event counters |

A table taking 25 lakh rows a day passes the INTEGER limit in under two and a half years. Moving that key to BIGINT then rewrites the table and every foreign key that points at it. Use BIGINT for ids from day one.

Module 2 showed why FLOAT cannot hold money. Two exact types can.

- **NUMERIC(12,2)**: Exact decimal with 12 digits and 2 after the point. Holds up to about ₹1,000 crore and reads naturally. MySQL calls it DECIMAL.
- **BIGINT Paise**: Store ₹12,082.20 as 1208220 in amount_paise. Exact and fast in every database including SQLite. The app formats rupees for display.

Pick one style for the whole schema. Round each invoice line the way the printed bill does and store the rounded figure.

> **Golden Rule**
> 
> Money is NUMERIC or whole paise in a BIGINT. Never FLOAT or REAL or DOUBLE.

---

## 4. Text and Flags and Time

These types look simple and hide most of the quiet bugs.

- **TEXT or VARCHAR(n).** PostgreSQL stores both alike and VARCHAR(n) only adds a length check. Use TEXT plus a CHECK for real rules like a 15 character GSTIN. MySQL index keys stop at 3072 bytes so n matters there.
- **BOOLEAN NOT NULL.** Never Y and N in a text column. MySQL BOOLEAN is TINYINT(1) and accepts 7 so add a CHECK. A flag that may grow a third state belongs in a status column.
- **DATE or a timestamp.** DATE is a calendar day like a due date and a timestamp is a moment like a payment.

| Type | What It Stores |
|---|---|
| PostgreSQL TIMESTAMP | Clock digits with no zone |
| PostgreSQL TIMESTAMPTZ | An instant in UTC shown in the session zone |
| MySQL DATETIME | Clock digits with no zone |
| MySQL TIMESTAMP | An instant in UTC that ends in January 2038 |

Store every moment in UTC and convert at the edges. A payment at 1:00 AM IST on 1 April is 19:30 UTC on 31 March. Grouped by the UTC date it lands in the old financial year.

![A payment at 1:00 AM IST on 1 April is kept as 31 March 19:30 UTC. The UTC date files it in the old financial year and the IST date in the new one](../images/tables-and-columns/timezone.png)

*The zone you read in decides the day.*

```sql
SELECT (paid_at AT TIME ZONE 'Asia/Kolkata')::date AS paid_on,
       SUM(amount_paise) AS total_paise
FROM payments
GROUP BY 1
ORDER BY 1;
```

Future events fixed to local time such as a 9 AM shop opening keep local time plus the zone name.

---

## 5. Id Columns and JSON Columns

Primary keys get the next lesson. Here is only what the id type costs as a column.

- **BIGINT Identity**: 8 bytes and ids arrive in order so index pages fill neatly. Easy to guess in a URL.
- **UUID**: 16 bytes and can be made by an offline phone. Random version 4 values scatter index inserts while version 7 starts with the time.

Keep a UUID in a UUID column and never as 36 characters of text.

PostgreSQL JSONB and MySQL JSON hold a whole document in one column. That fits raw webhook bodies and settings that differ per row. No type guards a key inside it. One app writes 50 and another writes "50" and a search finds only one. A key you filter on every week has earned a real column.

---

## 6. NULL or a Default

NULL means unknown or not yet. A default is a known value used when the insert leaves the column out.

| Column | Choice | Why |
|---|---|---|
| is_blocked | NOT NULL DEFAULT false | A flag is always known |
| credit_limit_paise | NOT NULL DEFAULT 0 | New distributors start with no credit |
| delivered_at | NULL until delivery | Any date would lie |
| created_at | NOT NULL DEFAULT now() | The time is always known |

Fake values are worse than NULL. An empty phone or 1 January 1900 for a missing date passes NOT NULL and then lies in every report. Also `WHERE gstin != 'X'` skips rows where gstin is NULL. PostgreSQL offers `IS DISTINCT FROM` for that.

---

## 7. Column Order and Row Width

Column order almost never changes what a query returns.

- **Code that relies on position.** SELECT * and INSERT with no column list break when a column is added. Always name the columns.
- **Padding in PostgreSQL.** An 8 byte value starts on an 8 byte boundary so a BOOLEAN before a BIGINT wastes 7 bytes per row. That only matters on huge tables.

Width matters more. The One to One Relationships lesson split a table for privacy and here the reason is speed. PostgreSQL reads 8 KB pages so a 2,000 byte row fits four to a page and a 200 byte row about 36. Each UPDATE also writes a new row version so a busy counter copies the whole wide row.

![A 2,000 byte products row split by use. Columns read every minute stay in a 200 byte products row while monthly ones go to product_details and the stock counter goes to product_stock](../images/tables-and-columns/wide.png)

*Split by how often columns are read and written.*

A NULL costs one bit so empty columns are cheap. Each split adds a join so move only columns that are rarely read or large or written far more than the rest.

---

## 8. Audit Columns

Business tables must answer when a row was made and who changed it last.

```sql
CREATE TABLE distributors (
  id                 BIGINT      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  firm_name          TEXT        NOT NULL,
  gstin              TEXT        CHECK (char_length(gstin) = 15),
  credit_limit_paise BIGINT      NOT NULL DEFAULT 0,
  is_blocked         BOOLEAN     NOT NULL DEFAULT false,
  created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_by         BIGINT      NOT NULL REFERENCES app_users (id),
  updated_by         BIGINT      NOT NULL REFERENCES app_users (id),
  version            INTEGER     NOT NULL DEFAULT 1
);
```

- **created_at and updated_at.** PostgreSQL never refreshes updated_at by itself so set it in a trigger or in one shared write helper. MySQL has ON UPDATE CURRENT_TIMESTAMP.
- **created_by and updated_by.** The app user id because the database login is usually one shared account.
- **version.** Rises by one on every save for optimistic locking.

```sql
UPDATE distributors
SET credit_limit_paise = 50000000,
    updated_by = 11,
    updated_at = now(),
    version = version + 1
WHERE id = 412 AND version = 7;
```

Zero changed rows means someone saved first so the app reloads instead of overwriting. Keep a history table when you need every change.

---

## 9. Changing Columns Safely

A careless ALTER on a busy table can stop every write.

- Changing a column type in PostgreSQL usually rewrites the table under a lock that blocks reads and writes.
- Adding a NOT NULL column with no default fails when rows exist.
- Renaming is instant but running app servers still ask for the old name.

The safe pattern is expand and contract where both shapes live side by side until the new one is proven.

![Add amount_paise with NULL allowed and write both columns. Backfill in batches and move reads. Tighten it and drop the old column later](../images/tables-and-columns/steps.png)

*Expand first and contract last.*

```sql
SET lock_timeout = '3s';
ALTER TABLE payments ADD COLUMN amount_paise BIGINT;

UPDATE payments SET amount_paise = round(amount * 100)
WHERE id BETWEEN 1 AND 5000 AND amount_paise IS NULL;

ALTER TABLE payments ADD CONSTRAINT amount_paise_filled
  CHECK (amount_paise IS NOT NULL) NOT VALID;
ALTER TABLE payments VALIDATE CONSTRAINT amount_paise_filled;
ALTER TABLE payments ALTER COLUMN amount_paise SET NOT NULL;
ALTER TABLE payments DROP CONSTRAINT amount_paise_filled;
```

lock_timeout makes the ALTER give up instead of queueing every query behind it. Small batches let replicas keep up. From PostgreSQL 12 SET NOT NULL trusts a validated CHECK and skips its own scan. Adding a column with a constant default is instant from PostgreSQL 11.

> **Golden Rule**
> 
> Change a live column in steps. Add it with NULL allowed and fill old rows in batches. Make it NOT NULL only when every row is filled.

---

## 10. A Real Story: Reminders for Zero Rupees

Hathras in western Uttar Pradesh processes much of the asafoetida used in Indian kitchens.

One unit there sells to about 900 distributors on 30 day credit. Owner Girdhar Kansal runs it and developer Bhawna Pachauri built its billing app on PostgreSQL. An ORM had mapped every decimal field to DOUBLE PRECISION.

Until September every invoice was paid in one transfer. Then the firm began issuing credit notes for packs damaged in transit and distributors paid the rest by UPI. A night job marked an invoice paid once `paid` reached `amount`. Any invoice open after 30 days put the distributor on hold.

Three weeks before Diwali a distributor in Gorakhpur called in anger. His invoice was fully settled yet an SMS asked him to pay ₹0.00 and his new order was held.

![An invoice of ₹12,082.20 settled by a ₹366.73 credit note and ₹11,715.47 over UPI sums to 12082.199999999999 in DOUBLE. The job sees it short so an SMS asks for zero and orders are held](../images/tables-and-columns/story.png)

*Less than a paisa of error held real orders.*

Bhawna found 488 such invoices among 2,140 settled in two parts. Each was short by under a paisa and holds had stopped 63 distributors.

> 💡 **Step by Step**
> 
> - That night the job compared rounded amounts and lifted all 63 holds.
> - ALTER COLUMN TYPE on a copy of the 48 lakh row payments table locked it for 11 minutes so she ruled it out.
> - She added amount_paise BIGINT with NULL allowed to every money table.
> - The app wrote both columns while a script filled old rows 5,000 at a time.
> - Totals matched for every distributor so reads moved and the paise columns became NOT NULL.
> - The DOUBLE columns were dropped a month later.

No zero rupee reminder has gone out since. Every new money column there now ends in _paise.

---

## 11. Build the Ledger Tables in SQLite

This demo tries bad names and settles 2,000 invoices in REAL and in paise. It files a UTC payment by financial year and searches JSON. Then two clerks race on a version and payments move to paise in batches.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
const one = (sql, ...params) => db.prepare(sql).get(...params);
const run = (sql, ...params) => {
  try {
    db.prepare(sql).run(...params);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const inr = (paise) => new Intl.NumberFormat("en-IN", { minimumFractionDigits: 2 }).format(paise / 100);

console.log("Names");
console.log(`  table named order: ${run("CREATE TABLE order (id INTEGER PRIMARY KEY)")}`);
console.log(`  table named orders: ${run("CREATE TABLE orders (id INTEGER PRIMARY KEY)")}`);
console.log(`  table named "Invoice Lines" in quotes: ${run('CREATE TABLE "Invoice Lines" (id INTEGER PRIMARY KEY)')}`);
console.log(`  the same name read without quotes: ${run("SELECT * FROM Invoice Lines")}`);
console.log("");

db.exec(`
  CREATE TABLE invoices_real (
    id     INTEGER PRIMARY KEY,
    amount REAL    NOT NULL,
    paid   REAL    NOT NULL DEFAULT 0
  ) STRICT;
  CREATE TABLE invoices_paise (
    id           INTEGER PRIMARY KEY,
    amount_paise INTEGER NOT NULL,
    paid_paise   INTEGER NOT NULL DEFAULT 0
  ) STRICT;
`);

const addReal = db.prepare("INSERT INTO invoices_real (id, amount) VALUES (?, ?)");
const addPaise = db.prepare("INSERT INTO invoices_paise (id, amount_paise) VALUES (?, ?)");
const payReal = db.prepare("UPDATE invoices_real SET paid = paid + ? WHERE id = ?");
const payPaise = db.prepare("UPDATE invoices_paise SET paid_paise = paid_paise + ? WHERE id = ?");

const settle = (id, amountPaise, creditNotePaise) => {
  const restPaise = amountPaise - creditNotePaise;
  addReal.run(id, amountPaise / 100);
  addPaise.run(id, amountPaise);
  for (const part of [creditNotePaise, restPaise]) {
    payReal.run(part / 100, id);
    payPaise.run(part, id);
  }
};

db.exec("BEGIN");
settle(1, 1208220, 36673);
for (let i = 2; i <= 2000; i++) settle(i, 500000 + ((i * 7919) % 4000000), 10000 + ((i * 3331) % 90000));
db.exec("COMMIT");

const real = one("SELECT paid, printf('%.2f', amount - paid) AS shown, paid < amount AS due FROM invoices_real WHERE id = 1");
const paise = one("SELECT amount_paise - paid_paise AS balance FROM invoices_paise WHERE id = 1");
console.log(`Invoice 1 of ₹${inr(1208220)} settled by a credit note of ₹${inr(36673)} and UPI of ₹${inr(1171547)}`);
console.log(`  REAL paid column holds: ${real.paid}`);
console.log(`  REAL balance shown with two decimals: ${real.shown}`);
console.log(`  REAL night job says: ${real.due ? "due" : "paid"}`);
console.log(`  INTEGER paise balance: ${paise.balance}`);
console.log(`  INTEGER night job says: ${paise.balance > 0 ? "due" : "paid"}`);
console.log("Across 2,000 invoices settled in two parts");
console.log(`  still due with REAL columns: ${one("SELECT COUNT(*) AS n FROM invoices_real WHERE paid < amount").n}`);
console.log(`  still due with paise columns: ${one("SELECT COUNT(*) AS n FROM invoices_paise WHERE paid_paise < amount_paise").n}`);
console.log("");

db.exec("CREATE TABLE payments_tz (id INTEGER PRIMARY KEY, paid_at TEXT NOT NULL) STRICT");
db.prepare("INSERT INTO payments_tz (paid_at) VALUES (?)").run("2026-03-31T19:30:00Z");
const tz = one("SELECT paid_at, date(paid_at) AS utc_day, date(paid_at, '+330 minutes') AS ist_day, time(paid_at, '+330 minutes') AS ist_time FROM payments_tz");
const fy = (day) => {
  const [y, m] = day.split("-").map(Number);
  const start = m >= 4 ? y : y - 1;
  return `${start}-${String(start + 1).slice(2)}`;
};
console.log("A payment stored in UTC");
console.log(`  stored value: ${tz.paid_at}`);
console.log(`  day in UTC: ${tz.utc_day} so financial year ${fy(tz.utc_day)}`);
console.log(`  day in IST: ${tz.ist_day} at ${tz.ist_time} so financial year ${fy(tz.ist_day)}`);
console.log("");

db.exec(`
  CREATE TABLE products_json (id INTEGER PRIMARY KEY, name TEXT NOT NULL, attrs TEXT NOT NULL CHECK (json_valid(attrs))) STRICT;
  CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT NOT NULL, pack_g INTEGER NOT NULL CHECK (pack_g > 0)) STRICT;
`);
const items = [["Lumps jar", 50], ["Powder tin", "50"], ["Powder box", 100]];
for (const [name, grams] of items) {
  db.prepare("INSERT INTO products_json (name, attrs) VALUES (?, ?)").run(name, JSON.stringify({ pack_g: grams }));
  db.prepare("INSERT INTO products (name, pack_g) VALUES (?, ?)").run(name, String(grams));
}
console.log("Finding 50 g packs");
console.log(`  from the JSON column: ${one("SELECT COUNT(*) AS n FROM products_json WHERE json_extract(attrs, '$.pack_g') = 50").n} of 2`);
console.log(`  from a typed column: ${one("SELECT COUNT(*) AS n FROM products WHERE pack_g = 50").n} of 2`);
console.log(`  typed column given 'fifty': ${run("INSERT INTO products (name, pack_g) VALUES ('Loose lumps', 'fifty')")}`);
console.log("");

db.exec(`
  CREATE TABLE distributors (
    id                 INTEGER PRIMARY KEY,
    firm_name          TEXT    NOT NULL,
    credit_limit_paise INTEGER NOT NULL DEFAULT 0,
    is_blocked         INTEGER NOT NULL DEFAULT 0 CHECK (is_blocked IN (0, 1)),
    created_at         TEXT    NOT NULL,
    updated_at         TEXT    NOT NULL,
    created_by         INTEGER NOT NULL,
    updated_by         INTEGER NOT NULL,
    version            INTEGER NOT NULL DEFAULT 1
  ) STRICT;
  INSERT INTO distributors (firm_name, created_at, updated_at, created_by, updated_by)
  VALUES ('Shree Traders Gorakhpur', '2026-09-01T04:30:00Z', '2026-09-01T04:30:00Z', 7, 7);
`);
const saveLimit = db.prepare("UPDATE distributors SET credit_limit_paise = ?, updated_by = ?, updated_at = ?, version = version + 1 WHERE id = 1 AND version = ?");
const seenByA = one("SELECT version FROM distributors WHERE id = 1").version;
const seenByB = one("SELECT version FROM distributors WHERE id = 1").version;
console.log("Two clerks edit one distributor");
console.log(`  defaults filled in: limit ${one("SELECT credit_limit_paise AS v FROM distributors").v} and is_blocked ${one("SELECT is_blocked AS v FROM distributors").v}`);
console.log(`  clerk 11 saves ₹5,00,000 having read version ${seenByA}: rows changed ${saveLimit.run(50000000, 11, "2026-10-14T05:00:00Z", seenByA).changes}`);
console.log(`  clerk 12 saves ₹3,00,000 having read version ${seenByB}: rows changed ${saveLimit.run(30000000, 12, "2026-10-14T05:01:00Z", seenByB).changes}`);
const row = one("SELECT credit_limit_paise, updated_by, version FROM distributors WHERE id = 1");
console.log(`  row now: limit ₹${inr(row.credit_limit_paise)} by user ${row.updated_by} at version ${row.version}`);
console.log(`  is_blocked set to 2: ${run("UPDATE distributors SET is_blocked = 2 WHERE id = 1")}`);
console.log("");

db.exec("CREATE TABLE payments (id INTEGER PRIMARY KEY, invoice_id INTEGER NOT NULL, amount REAL NOT NULL)");
const addPayment = db.prepare("INSERT INTO payments (invoice_id, amount) VALUES (?, ?)");
db.exec("BEGIN");
for (let i = 1; i <= 12000; i++) addPayment.run(1 + (i % 2000), (10000 + ((i * 7919) % 2000000)) / 100);
db.exec("COMMIT");

console.log("Changing payments.amount to whole paise");
console.log(`  add amount_paise INTEGER NOT NULL: ${run("ALTER TABLE payments ADD COLUMN amount_paise INTEGER NOT NULL")}`);
console.log(`  add amount_paise INTEGER with NULL allowed: ${run("ALTER TABLE payments ADD COLUMN amount_paise INTEGER")}`);
const batch = db.prepare("UPDATE payments SET amount_paise = CAST(ROUND(amount * 100) AS INTEGER) WHERE id IN (SELECT id FROM payments WHERE amount_paise IS NULL ORDER BY id LIMIT 5000)");
for (let n = 1, changed = 1; changed > 0; n++) {
  changed = batch.run().changes;
  if (changed > 0) console.log(`  backfill batch ${n}: ${changed} rows`);
}
console.log(`  rows still NULL: ${one("SELECT COUNT(*) AS n FROM payments WHERE amount_paise IS NULL").n}`);
console.log(`  rows where paise and rupees disagree: ${one("SELECT COUNT(*) AS n FROM payments WHERE ABS(amount * 100 - amount_paise) > 0.001").n}`);
db.exec(`
  BEGIN;
  CREATE TABLE payments_new (
    id           INTEGER PRIMARY KEY,
    invoice_id   INTEGER NOT NULL,
    amount_paise INTEGER NOT NULL CHECK (amount_paise > 0)
  ) STRICT;
  INSERT INTO payments_new (id, invoice_id, amount_paise) SELECT id, invoice_id, amount_paise FROM payments;
  DROP TABLE payments;
  ALTER TABLE payments_new RENAME TO payments;
  COMMIT;
`);
console.log(`  rows after the rebuild: ${one("SELECT COUNT(*) AS n FROM payments").n}`);
console.log(`  columns now: ${db.prepare("PRAGMA table_info(payments)").all().map((c) => c.name).join(" and ")}`);
console.log(`  new payment with no amount: ${run("INSERT INTO payments (invoice_id) VALUES (1)")}`);
console.log(`  new payment of 0 paise: ${run("INSERT INTO payments (invoice_id, amount_paise) VALUES (1, 0)")}`);
```

Save the file as tables_and_columns.mjs and run `node tables_and_columns.mjs` in a terminal.

```plaintext
Names
  table named order: refused (near "order": syntax error)
  table named orders: saved
  table named "Invoice Lines" in quotes: saved
  the same name read without quotes: refused (no such table: Invoice)

Invoice 1 of ₹12,082.20 settled by a credit note of ₹366.73 and UPI of ₹11,715.47
  REAL paid column holds: 12082.199999999999
  REAL balance shown with two decimals: 0.00
  REAL night job says: due
  INTEGER paise balance: 0
  INTEGER night job says: paid
Across 2,000 invoices settled in two parts
  still due with REAL columns: 457
  still due with paise columns: 0

A payment stored in UTC
  stored value: 2026-03-31T19:30:00Z
  day in UTC: 2026-03-31 so financial year 2025-26
  day in IST: 2026-04-01 at 01:00:00 so financial year 2026-27

Finding 50 g packs
  from the JSON column: 1 of 2
  from a typed column: 2 of 2
  typed column given 'fifty': refused (cannot store TEXT value in INTEGER column products.pack_g)

Two clerks edit one distributor
  defaults filled in: limit 0 and is_blocked 0
  clerk 11 saves ₹5,00,000 having read version 1: rows changed 1
  clerk 12 saves ₹3,00,000 having read version 1: rows changed 0
  row now: limit ₹5,00,000.00 by user 11 at version 2
  is_blocked set to 2: refused (CHECK constraint failed: is_blocked IN (0, 1))

Changing payments.amount to whole paise
  add amount_paise INTEGER NOT NULL: refused (Cannot add a NOT NULL column with default value NULL)
  add amount_paise INTEGER with NULL allowed: saved
  backfill batch 1: 5000 rows
  backfill batch 2: 5000 rows
  backfill batch 3: 2000 rows
  rows still NULL: 0
  rows where paise and rupees disagree: 0
  rows after the rebuild: 12000
  columns now: id and invoice_id and amount_paise
  new payment with no amount: refused (NOT NULL constraint failed: payments.amount_paise)
  new payment of 0 paise: refused (CHECK constraint failed: amount_paise > 0)
```

Here is what each part of the code does.

1. **Names.** order is refused and a name with a space reads a table called Invoice.
2. **invoices_real and invoices_paise.** The same settlements in REAL rupees and INTEGER paise.
3. **payments_tz.** One UTC moment read as a day in two zones.
4. **products_json and products.** One pack size in JSON and in a typed column.
5. **distributors.** Defaults and audit columns and a version check.
6. **payments.** A nullable column filled in batches and tightened by a rebuild.

The REAL column leaves 457 of 2,000 invoices due while paise leaves none. Clerk 12 changed zero rows instead of overwriting clerk 11. SQLite cannot make an existing column NOT NULL so the last step rebuilds the table and drops the REAL column too.

Try these changes yourself.

1. Settle every invoice in three parts and count how many stay due.
2. Store the payment as IST text with no zone and group by day again.
3. Let clerk 12 reload the row and retry with the newer version.

---

## 12. Common Mistakes

These turn up in first schemas again and again.

- Storing money in FLOAT or REAL or DOUBLE.
- Using INTEGER ids on a fast growing table.
- Saving moments as TIMESTAMP without a zone.
- Hiding fields you filter on inside a JSON column.
- Writing 0 or a made up date where NULL belongs.
- Changing a column type on a busy table in one ALTER.

---

## 13. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| Why should money never be stored as FLOAT? | Binary floats cannot hold most decimals exactly so sums drift. |
| TEXT or VARCHAR(n) in PostgreSQL? | Same storage. VARCHAR(n) only adds a length check. |
| TIMESTAMP or TIMESTAMPTZ? | TIMESTAMPTZ for moments because it stores an instant in UTC. |
| UUID or BIGINT ids? | UUID when ids are made outside the database or must be hard to guess. |
| What is optimistic locking? | A version column checked in the UPDATE so a stale save changes zero rows. |
| How do you add a NOT NULL column to a live table? | Add it nullable and backfill in batches and then tighten it. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Use lower case snake_case and no reserved words.
- Use BIGINT for ids and NUMERIC or BIGINT paise for money.
- Store moments as TIMESTAMPTZ in UTC and convert at the edges.
- Prefer NOT NULL with a real default and keep NULL for unknown.
- Keep hot rows narrow and add audit columns.
- Change live columns by expand and contract.

The next lesson **Primary Keys** takes the id column further and shows how to choose the key for every row.
