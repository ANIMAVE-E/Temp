# Data Redundancy

*Database Design › Database Normalization*

Source: https://algorithmxlr8.io/database-design/data-redundancy

Data redundancy means the same fact is stored in more than one place. A boutique's phone sits on every one of its orders. A design's price is typed into every row that sells it. The trouble starts when that fact changes or a row goes away. Then the copies disagree and the database gives two answers to one question. Normalization exists to fix this so Module 4 starts here.

![One fact stored on many rows causes an update anomaly and an insert anomaly and a delete anomaly. Normalization keeps each fact in one place linked by key](../images/data-redundancy/overview.png)

*One repeated fact and the three ways it breaks.*

This lesson covers the three anomalies with a small table for each. It shows how redundancy creeps in and what it costs. You will learn to tell harmful copies from deliberate ones. A saree house in Chanderi shows a festive season lost to one stale address. Then you will run every anomaly and its fix in SQLite.

---

## 1. Understanding the Words

These terms come up in every normalization lesson and interview.

| Term | Meaning |
|---|---|
| Redundancy | One fact kept in two or more rows or tables |
| Harmful redundancy | Copies that should agree while nothing keeps them in step |
| Controlled redundancy | A copy kept on purpose with a named process that keeps it right |
| Snapshot | A copy frozen at one moment such as the price on an invoice |
| Update anomaly | Changing a fact in one place leaves other copies with the old value |
| Insert anomaly | A fact cannot be saved until some unrelated fact exists |
| Delete anomaly | Removing one fact also removes another fact you wanted |
| Normalization | Splitting tables until no fact repeats and linking them by keys |

> 💡 **Think of It Like This**
> 
> Think about the tailor in your market. He writes your measurements and phone number on every order slip you bring.
> 
> You lose some weight and tell him while dropping off one shirt. He fixes that slip only. Next month he picks up an older slip and the kurta comes out loose. A neighbour who only wants to be measured has nowhere to go because a slip needs an order. When old slips are thrown away after Diwali a customer who came once is forgotten.
> 
> A careful tailor keeps one measurement book with a page per customer. Each slip carries only the page number and the size he actually cut.
> 
> **Measurements copied onto each slip are redundancy. A loose kurta is an update anomaly. A neighbour with no slip is an insert anomaly and a forgotten customer is a delete anomaly. The measurement book is a normalized table and its page number is a foreign key. The size cut on a finished slip is a snapshot that must never change.**

---

## 2. What Redundancy Looks Like

Redundancy is easiest to see in a table that was born as a spreadsheet. Here is the order sheet a saree house might keep.

```sql
CREATE TABLE orders_sheet (
  order_no TEXT    NOT NULL PRIMARY KEY,
  boutique TEXT    NOT NULL,
  phone    TEXT    NOT NULL,
  address  TEXT    NOT NULL,
  design   TEXT    NOT NULL,
  price    INTEGER NOT NULL,
  qty      INTEGER NOT NULL,
  status   TEXT    NOT NULL
);
```

Each row is one order. Yet it also carries facts about a boutique and a design.

```plaintext
order_no  boutique        phone        address                     design         price  qty
CH1001    Kesar Boutique  70000 10001  Shop 4 New Market Bhopal    Mor Pankh      4800   3
CH1002    Kesar Boutique  70000 10001  Shop 4 New Market Bhopal    Chatai Weave   3200   4
CH1003    Kesar Boutique  70000 10001  Shop 4 New Market Bhopal    Asharfi Butti  6500   5
CH1010    Neelam Sarees   70000 10002  18 Patankar Bazaar Gwalior  Mor Pankh      4800   4
```

In the demo sheet Kesar Boutique's phone is stored 9 times. To spot such columns ask what each value depends on. The phone depends on the boutique and not on the order so it repeats.

---

## 3. The Three Anomalies

Redundancy shows itself through three kinds of failure. Each comes from mixing facts about two different things in one row.

**Update anomaly.** Kesar Boutique moves to a new shop. The edit screen changes only the newest order.

```sql
UPDATE orders_sheet
SET phone = '70000 20001', address = 'Shop 12 MP Nagar Bhopal'
WHERE order_no = 'CH1009';
```

![Rows CH1001 and CH1002 still show the old phone and New Market while CH1009 shows the new phone and MP Nagar](../images/data-redundancy/sheet.png)

*The same boutique now has two phones and two addresses.*

The database now holds two truths. A label printed from the oldest row goes to the closed shop. To change one fact safely you must touch 9 rows and know that all 9 exist.

**Insert anomaly.** A new boutique signs up at a trade fair but has not ordered yet. The order_no column is NOT NULL so the boutique cannot be saved alone. The only way in is a fake order.

| order_no | boutique | phone | design | qty |
|---|---|---|---|---|
| DUMMY1 | Sutr Studio | 70000 10007 | none | 0 |

Every report that counts orders must now remember to skip DUMMY1. Most reports forget.

**Delete anomaly.** The team clears out cancelled orders at the end of the season.

| order_no | boutique | phone | design | price | status |
|---|---|---|---|---|---|
| CH1036 | Tana Bana | 70000 10006 | Nalferma Border | 8900 | cancelled |

That row was the only place the database knew the phone of Tana Bana. It was also the only place it knew that Nalferma Border costs ₹8,900. One delete removed an order and a customer and a price.

> **Golden Rule**
> 
> Store each fact in exactly one table that owns it. Every other table should hold its key or a copy with a clear reason to exist.

---

## 4. How Redundancy Creeps In

Nobody designs redundancy on purpose. It arrives through habits that feel quick at the time.

- **Spreadsheet style wide tables.** A sheet that worked for one clerk is imported as one table with 20 columns.
- **Copying customer details onto every order.** The order screen needs no join. Six months later one customer has 40 copies of an old phone.
- **Denormalising for one report.** Someone adds a city column to orders so a regional sales report skips a join.
- **Two systems that both own a fact.** A billing tool and a CRM each keep the address and a sync job copies one way only.

Here is the report shortcut in PostgreSQL.

```sql
ALTER TABLE orders ADD COLUMN boutique_city TEXT;

UPDATE orders o
SET boutique_city = b.city
FROM boutiques b
WHERE b.id = o.boutique_id;
```

The report gets faster. Yet the column is now a second copy of the city with no rule that keeps it right.

---

## 5. What Redundancy Costs

The bill comes in two parts. One is paid in disk and the other in wrong answers.

| Cost | What Happens | Example |
|---|---|---|
| Storage | Each copy takes space in the table and its indexes and backups | 1,606 characters of boutique details in the demo sheet against 258 when stored once |
| Write work | One change becomes many row writes with locks and log entries | A phone change touches 9 rows instead of 1 |
| Disagreement | Different screens read different copies | Labels use the oldest row while SMS uses the newest |
| Hidden facts | A fact lives only inside rows about something else | A design price that exists only on orders |

Storage still adds up. Two crore order rows that each carry 120 bytes of customer details hold about 2.4 GB of copies. Wrong answers cost more and one query measures them.

```sql
SELECT boutique,
       count(DISTINCT phone)   AS phones,
       count(DISTINCT address) AS addresses
FROM orders_sheet
GROUP BY boutique
HAVING count(DISTINCT phone) > 1 OR count(DISTINCT address) > 1;
```

Each row it returns is a fact the database cannot answer with confidence.

---

## 6. Harmful Redundancy Versus Deliberate Copies

Not every copy is a bug. The question is whether the copy is supposed to follow the original.

![A copy that should not follow the original is a snapshot. A copy that should follow with a named process behind it is a synced copy. Anything else is harmful redundancy](../images/data-redundancy/copy-test.png)

*Two questions sort every copy.*

- **Snapshots**: An order keeps the price and shipping address at the time of purchase. These are facts about the order and must not change when the catalogue or customer does.
- **Synced Copies**: Caches and read models and summary tables copy data for speed. They are fine when a named process keeps them in step.

| Copy | What Keeps It Right |
|---|---|
| unit_price and ship_to on an order | Nothing because they are frozen by design |
| Redis cache of a product page | A short expiry plus a cache delete on every product change |
| Read model in a search index | Change events from the owning service and a replay job |
| boutique_totals summary table | A trigger or the same transaction plus a nightly recount |

A summary table is the easiest synced copy to build. Here it is with a SQLite trigger.

```sql
CREATE TRIGGER totals_after_insert AFTER INSERT ON orders
WHEN NEW.status = 'dispatched'
BEGIN
  INSERT INTO boutique_totals
  VALUES (NEW.boutique_id, 1, NEW.qty, NEW.qty * NEW.unit_price)
  ON CONFLICT (boutique_id) DO UPDATE SET
    orders = orders + 1,
    sarees = sarees + excluded.sarees,
    value  = value + excluded.value;
END;
```

This trigger covers inserts only. The demo shows the summary drifting once someone edits a quantity. A synced copy needs a path for every kind of write and a recount for what slips through.

> **Golden Rule**
> 
> Every copy needs a reason and an owner. It is either a snapshot that never changes or a synced copy with a named process. Anything else is harmful redundancy.

---

## 7. How Normalization Removes It

Normalization splits a table step by step until every fact has one home. The next lessons cover each step. Here is the idea on the sheet you have seen.

Phone and address depend on the boutique. Price depends on the design. Only qty and status belong to the order. The dependency that breaks the rule is **boutique decides phone and address**. That fact is about the boutique yet it sits in a table keyed by order_no.

![Before the split CH1001 and CH1002 both repeat the Kesar Boutique phone and address. After it boutiques holds one row and both orders hold boutique_id 1](../images/data-redundancy/before-after.png)

*The same two orders before and after the split.*

```sql
CREATE TABLE boutiques (
  id      INTEGER PRIMARY KEY,
  name    TEXT    NOT NULL UNIQUE,
  phone   TEXT    NOT NULL,
  address TEXT    NOT NULL
);

CREATE TABLE designs (
  id    INTEGER PRIMARY KEY,
  name  TEXT    NOT NULL UNIQUE,
  price INTEGER NOT NULL
);

CREATE TABLE orders (
  order_no    TEXT    NOT NULL PRIMARY KEY,
  boutique_id INTEGER NOT NULL REFERENCES boutiques (id),
  design_id   INTEGER NOT NULL REFERENCES designs (id),
  qty         INTEGER NOT NULL CHECK (qty > 0),
  unit_price  INTEGER NOT NULL,
  ship_to     TEXT    NOT NULL,
  status      TEXT    NOT NULL
);
```

A move is now one UPDATE on boutiques. A new boutique is one INSERT with no order. Deleting cancelled orders leaves boutiques and designs alone. Old orders keep the price and address they shipped with because unit_price and ship_to are snapshots.

The rest of Module 4 turns this instinct into rules.

| Next Lesson | What It Adds |
|---|---|
| Functional Dependencies | A precise way to say which column decides which |
| First Normal Form | One value per cell and no repeating groups |
| Second Normal Form | No non key column depends on part of a composite key |
| Third Normal Form | No non key column depends on another non key column |
| BCNF | Every column that decides others is a key |
| Denormalization | Adding copies back on purpose and keeping them right |

---

## 8. A Real Story: The Parcels That Went to a Locked Shop

Chanderi in Ashoknagar district of Madhya Pradesh has woven fine silk and cotton sarees for centuries.

A handloom saree house in Chanderi supplies about 310 boutiques. Owner Juned Mansuri ran orders on a shared spreadsheet until 2024. Then a freelancer moved it into PostgreSQL as one table with 22 columns. Every order row carried the boutique phone and GSTIN and address next to the design and its price. By 2026 it held 14,200 rows.

In August a Bhopal boutique moved to a bigger shop. The clerk changed the phone and address on its newest order. The dispatch screen built labels from the oldest row. Three parcels with 64 sarees worth ₹3.1 lakh went to the old shop which was locked. They came back after 19 days and the boutique missed Navratri.

![The clerk edited only the newest order and eight older rows kept the old address. Labels printed from the oldest row sent three parcels to a locked shop](../images/data-redundancy/story.png)

*One edit on one row and a lost festive season.*

Developer Ishita Lodhi was asked to find out why. Her first query found 41 boutiques with more than one phone or address. She also found 23 dummy orders with zero quantity made for new boutiques. An April cleanup of cancelled orders had removed 12 boutiques the team still sold to.

> 💡 **Step by Step**
> 
> - She ran the conflict report and Juned called each of the 41 boutiques to confirm its details.
> - She created boutiques and designs tables with one confirmed row each.
> - Orders now hold boutique_id and design_id plus the price and address as snapshots.
> - The label and SMS screens both read the boutique row.
> - Dummy orders became plain boutique rows and the 12 lost boutiques came back from old invoices.
> - A summary table for the monthly report is kept by triggers and checked every night.
> - A view named orders_sheet kept the old export working for the accounts team.

Next festive season 7 boutiques changed address and each needed one edit. No parcel went to an old shop.

---

## 9. Watch Every Anomaly in SQLite

This demo loads a small order sheet and triggers each anomaly. Then it moves the data into three tables and repeats every step before testing a summary table.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

const run = (sql, ...params) => {
  try {
    const r = db.prepare(sql).run(...params);
    return `saved (${r.changes} row${r.changes === 1 ? "" : "s"})`;
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const value = (sql, ...params) => {
  const row = db.prepare(sql).get(...params);
  return row ? Object.values(row)[0] : "nothing";
};
const list = (sql) => db.prepare(sql).all().map((r) => Object.values(r).join(" ")).join(" and ");
const n = (x) => x.toLocaleString("en-IN");
const rupees = (x) => `₹${n(x)}`;

const shops = [
  ["Kesar Boutique", "70000 10001", "Shop 4 New Market Bhopal", 9],
  ["Neelam Sarees", "70000 10002", "18 Patankar Bazaar Gwalior", 8],
  ["Saaj Studio", "70000 10003", "7 Sitabuldi Nagpur", 7],
  ["Resham House", "70000 10004", "31 Napier Town Jabalpur", 6],
  ["Mor Kala", "70000 10005", "5 Pandri Raipur", 5],
];
const designs = [["Asharfi Butti", 6500], ["Mor Pankh", 4800], ["Chatai Weave", 3200]];

db.exec(`
  CREATE TABLE orders_sheet (
    order_no TEXT    NOT NULL PRIMARY KEY,
    boutique TEXT    NOT NULL,
    phone    TEXT    NOT NULL,
    address  TEXT    NOT NULL,
    design   TEXT    NOT NULL,
    price    INTEGER NOT NULL,
    qty      INTEGER NOT NULL,
    status   TEXT    NOT NULL
  )
`);

const addRow = db.prepare("INSERT INTO orders_sheet VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
let k = 0;
for (const [name, phone, address, count] of shops) {
  for (let i = 0; i < count; i++) {
    k++;
    const [design, price] = designs[k % 3];
    addRow.run(`CH${1000 + k}`, name, phone, address, design, price, (k % 4) + 2, k % 12 === 0 ? "cancelled" : "dispatched");
  }
}
addRow.run("CH1036", "Tana Bana", "70000 10006", "14 Aminabad Lucknow", "Nalferma Border", 8900, 3, "cancelled");
db.exec("CREATE TABLE sheet_copy AS SELECT * FROM orders_sheet");

const detailChars = (from) => value(`SELECT sum(length(boutique) + length(phone) + length(address)) FROM ${from}`);

console.log("1. One wide sheet");
console.log(`  rows: ${value("SELECT count(*) FROM orders_sheet")} for ${value("SELECT count(DISTINCT boutique) FROM orders_sheet")} boutiques and ${value("SELECT count(DISTINCT design) FROM orders_sheet")} designs`);
console.log(`  copies of each boutique phone and address: ${list("SELECT boutique, count(*) FROM orders_sheet GROUP BY boutique ORDER BY count(*) DESC, boutique")}`);
console.log(`  copies of each design price: ${list("SELECT design, count(*) FROM orders_sheet GROUP BY design ORDER BY count(*) DESC, design")}`);
console.log(`  characters of boutique details: ${n(detailChars("orders_sheet"))} in the sheet and ${detailChars("(SELECT DISTINCT boutique, phone, address FROM orders_sheet)")} when each is stored once`);

console.log("\n2. Update anomaly: Kesar Boutique moves to a new shop");
console.log(`  edit screen changes only the newest order CH1009: ${run("UPDATE orders_sheet SET phone = '70000 20001', address = 'Shop 12 MP Nagar Bhopal' WHERE order_no = 'CH1009'")}`);
console.log(`  phones on record for Kesar Boutique: ${value("SELECT count(DISTINCT phone) FROM orders_sheet WHERE boutique = 'Kesar Boutique'")}`);
console.log(`  dispatch label reads the oldest row: ${value("SELECT address FROM orders_sheet WHERE boutique = 'Kesar Boutique' ORDER BY order_no LIMIT 1")}`);
console.log(`  SMS screen reads the newest row: ${value("SELECT phone FROM orders_sheet WHERE boutique = 'Kesar Boutique' ORDER BY order_no DESC LIMIT 1")}`);
console.log(`  conflict report: ${list("SELECT boutique || ' has ' || count(DISTINCT phone) || ' phones and ' || count(DISTINCT address) || ' addresses' FROM orders_sheet GROUP BY boutique HAVING count(DISTINCT phone) > 1 OR count(DISTINCT address) > 1")}`);
console.log(`  the full fix: ${run("UPDATE orders_sheet SET phone = '70000 20001', address = 'Shop 12 MP Nagar Bhopal' WHERE boutique = 'Kesar Boutique'")}`);

console.log("\n3. Insert anomaly: a new boutique with no order yet");
console.log(`  save Sutr Studio on its own: ${run("INSERT INTO orders_sheet (boutique, phone, address) VALUES ('Sutr Studio', '70000 10007', '3 Sadar Bazaar Jhansi')")}`);
console.log(`  save it with a dummy order: ${run("INSERT INTO orders_sheet VALUES ('DUMMY1', 'Sutr Studio', '70000 10007', '3 Sadar Bazaar Jhansi', 'none', 0, 0, 'dispatched')")}`);
console.log(`  orders in the monthly report: ${value("SELECT count(*) FROM orders_sheet WHERE status = 'dispatched'")} where ${value("SELECT count(*) FROM orders_sheet WHERE status = 'dispatched' AND qty > 0")} are real`);

console.log("\n4. Delete anomaly: clear out cancelled orders");
console.log(`  boutiques known before: ${value("SELECT count(DISTINCT boutique) FROM orders_sheet")}`);
console.log(`  delete the cancelled rows: ${run("DELETE FROM orders_sheet WHERE status = 'cancelled'")}`);
console.log(`  boutiques known after: ${value("SELECT count(DISTINCT boutique) FROM orders_sheet")}`);
console.log(`  phone of Tana Bana: ${value("SELECT phone FROM orders_sheet WHERE boutique = 'Tana Bana'")}`);
console.log(`  price of Nalferma Border: ${value("SELECT price FROM orders_sheet WHERE design = 'Nalferma Border'")}`);

db.exec(`
  CREATE TABLE boutiques (
    id      INTEGER PRIMARY KEY,
    name    TEXT    NOT NULL UNIQUE,
    phone   TEXT    NOT NULL,
    address TEXT    NOT NULL
  );
  CREATE TABLE designs (
    id    INTEGER PRIMARY KEY,
    name  TEXT    NOT NULL UNIQUE,
    price INTEGER NOT NULL
  );
  CREATE TABLE orders (
    order_no    TEXT    NOT NULL PRIMARY KEY,
    boutique_id INTEGER NOT NULL REFERENCES boutiques (id),
    design_id   INTEGER NOT NULL REFERENCES designs (id),
    qty         INTEGER NOT NULL,
    unit_price  INTEGER NOT NULL,
    ship_to     TEXT    NOT NULL,
    status      TEXT    NOT NULL
  );
  INSERT INTO boutiques (name, phone, address)
    SELECT DISTINCT boutique, phone, address FROM sheet_copy ORDER BY boutique;
  INSERT INTO designs (name, price)
    SELECT DISTINCT design, price FROM sheet_copy ORDER BY design;
  INSERT INTO orders
    SELECT s.order_no, b.id, d.id, s.qty, s.price, s.address, s.status
    FROM sheet_copy s
    JOIN boutiques b ON b.name = s.boutique
    JOIN designs d ON d.name = s.design;
`);

console.log("\n5. The same data stored once");
console.log(`  boutiques: ${value("SELECT count(*) FROM boutiques")} rows and designs: ${value("SELECT count(*) FROM designs")} rows and orders: ${value("SELECT count(*) FROM orders")} rows`);
console.log(`  characters of boutique details now: ${value("SELECT sum(length(name) + length(phone) + length(address)) FROM boutiques")}`);
console.log(`  Kesar Boutique moves: ${run("UPDATE boutiques SET phone = '70000 20001', address = 'Shop 12 MP Nagar Bhopal' WHERE name = 'Kesar Boutique'")}`);
console.log(`  phones on record for Kesar Boutique: ${value("SELECT count(DISTINCT phone) FROM boutiques WHERE name = 'Kesar Boutique'")}`);
console.log(`  new order CH1037: ${run("INSERT INTO orders SELECT 'CH1037', b.id, d.id, 4, d.price, b.address, 'dispatched' FROM boutiques b, designs d WHERE b.name = 'Kesar Boutique' AND d.name = 'Mor Pankh'")}`);
console.log(`  old order CH1001 was shipped to: ${value("SELECT ship_to FROM orders WHERE order_no = 'CH1001'")}`);
console.log(`  new order CH1037 ships to: ${value("SELECT ship_to FROM orders WHERE order_no = 'CH1037'")}`);
console.log(`  save Sutr Studio with no order: ${run("INSERT INTO boutiques (name, phone, address) VALUES ('Sutr Studio', '70000 10007', '3 Sadar Bazaar Jhansi')")}`);
console.log(`  clear out cancelled orders: ${run("DELETE FROM orders WHERE status = 'cancelled'")}`);
console.log(`  boutiques still known: ${value("SELECT count(*) FROM boutiques")} and Nalferma Border still costs ${rupees(value("SELECT price FROM designs WHERE name = 'Nalferma Border'"))}`);
console.log(`  Asharfi Butti price rises to ₹7,200: ${run("UPDATE designs SET price = 7200 WHERE name = 'Asharfi Butti'")}`);
console.log(`  old Asharfi Butti orders still billed at: ${rupees(value("SELECT DISTINCT unit_price FROM orders o JOIN designs d ON d.id = o.design_id WHERE d.name = 'Asharfi Butti'"))}`);

db.exec(`
  CREATE TABLE boutique_totals (
    boutique_id INTEGER PRIMARY KEY REFERENCES boutiques (id),
    orders      INTEGER NOT NULL,
    sarees      INTEGER NOT NULL,
    value       INTEGER NOT NULL
  );
  INSERT INTO boutique_totals
    SELECT boutique_id, count(*), sum(qty), sum(qty * unit_price)
    FROM orders WHERE status = 'dispatched' GROUP BY boutique_id;
  CREATE TRIGGER totals_after_insert AFTER INSERT ON orders WHEN NEW.status = 'dispatched'
  BEGIN
    INSERT INTO boutique_totals VALUES (NEW.boutique_id, 1, NEW.qty, NEW.qty * NEW.unit_price)
    ON CONFLICT (boutique_id) DO UPDATE SET
      orders = orders + 1, sarees = sarees + excluded.sarees, value = value + excluded.value;
  END;
`);

const saaj = "(SELECT id FROM boutiques WHERE name = 'Saaj Studio')";
const compare = () => {
  const copy = db.prepare(`SELECT orders, value FROM boutique_totals WHERE boutique_id = ${saaj}`).get();
  const fresh = db.prepare(`SELECT count(*) AS orders, sum(qty * unit_price) AS value FROM orders WHERE status = 'dispatched' AND boutique_id = ${saaj}`).get();
  const same = copy.orders === fresh.orders && copy.value === fresh.value;
  return `summary ${copy.orders} orders and ${rupees(copy.value)} and a fresh count ${fresh.orders} orders and ${rupees(fresh.value)} so they ${same ? "match" : "drift"}`;
};

console.log("\n6. A summary copy kept in sync");
console.log(`  new order CH1038 for Saaj Studio: ${run(`INSERT INTO orders SELECT 'CH1038', ${saaj}, id, 5, price, (SELECT address FROM boutiques WHERE id = ${saaj}), 'dispatched' FROM designs WHERE name = 'Chatai Weave'`)}`);
console.log(`  Saaj Studio: ${compare()}`);
console.log(`  qty fix on CH1038 with no update trigger: ${run("UPDATE orders SET qty = 8 WHERE order_no = 'CH1038'")}`);
console.log(`  Saaj Studio: ${compare()}`);
console.log(`  nightly recount: ${run("INSERT OR REPLACE INTO boutique_totals SELECT boutique_id, count(*), sum(qty), sum(qty * unit_price) FROM orders WHERE status = 'dispatched' GROUP BY boutique_id")}`);
console.log(`  Saaj Studio: ${compare()}`);
```

Save the file as data_redundancy.mjs and run `node data_redundancy.mjs` in a terminal.

```plaintext
1. One wide sheet
  rows: 36 for 6 boutiques and 4 designs
  copies of each boutique phone and address: Kesar Boutique 9 and Neelam Sarees 8 and Saaj Studio 7 and Resham House 6 and Mor Kala 5 and Tana Bana 1
  copies of each design price: Chatai Weave 12 and Mor Pankh 12 and Asharfi Butti 11 and Nalferma Border 1
  characters of boutique details: 1,606 in the sheet and 258 when each is stored once

2. Update anomaly: Kesar Boutique moves to a new shop
  edit screen changes only the newest order CH1009: saved (1 row)
  phones on record for Kesar Boutique: 2
  dispatch label reads the oldest row: Shop 4 New Market Bhopal
  SMS screen reads the newest row: 70000 20001
  conflict report: Kesar Boutique has 2 phones and 2 addresses
  the full fix: saved (9 rows)

3. Insert anomaly: a new boutique with no order yet
  save Sutr Studio on its own: refused (NOT NULL constraint failed: orders_sheet.order_no)
  save it with a dummy order: saved (1 row)
  orders in the monthly report: 34 where 33 are real

4. Delete anomaly: clear out cancelled orders
  boutiques known before: 7
  delete the cancelled rows: saved (3 rows)
  boutiques known after: 6
  phone of Tana Bana: nothing
  price of Nalferma Border: nothing

5. The same data stored once
  boutiques: 6 rows and designs: 4 rows and orders: 36 rows
  characters of boutique details now: 258
  Kesar Boutique moves: saved (1 row)
  phones on record for Kesar Boutique: 1
  new order CH1037: saved (1 row)
  old order CH1001 was shipped to: Shop 4 New Market Bhopal
  new order CH1037 ships to: Shop 12 MP Nagar Bhopal
  save Sutr Studio with no order: saved (1 row)
  clear out cancelled orders: saved (3 rows)
  boutiques still known: 7 and Nalferma Border still costs ₹8,900
  Asharfi Butti price rises to ₹7,200: saved (1 row)
  old Asharfi Butti orders still billed at: ₹6,500

6. A summary copy kept in sync
  new order CH1038 for Saaj Studio: saved (1 row)
  Saaj Studio: summary 7 orders and ₹1,27,100 and a fresh count 7 orders and ₹1,27,100 so they match
  qty fix on CH1038 with no update trigger: saved (1 row)
  Saaj Studio: summary 7 orders and ₹1,27,100 and a fresh count 7 orders and ₹1,36,700 so they drift
  nightly recount: saved (5 rows)
  Saaj Studio: summary 7 orders and ₹1,36,700 and a fresh count 7 orders and ₹1,36,700 so they match
```

Here is what each part of the code does.

1. **orders_sheet.** The wide table with boutique and design details on every row.
2. **sheet_copy.** An untouched copy used later for the move to three tables.
3. **Sections 2 to 4.** One row edit and a dummy order and a cleanup that show each anomaly.
4. **boutiques and designs and orders.** The decomposed schema filled with SELECT DISTINCT.
5. **boutique_totals.** A summary kept by an insert trigger and repaired by a recount.

The sheet needed 9 row changes for one move while boutiques needed 1. In the new schema the same cleanup lost nothing. A quantity fix made the summary drift because no trigger covered updates.

Try these changes yourself.

1. Add an AFTER UPDATE trigger on orders so the quantity fix keeps boutique_totals right.
2. Change one Kesar Boutique row in sheet_copy before the move and see what SELECT DISTINCT tries to load.
3. Drop ship_to from orders and read the address of CH1001 through a join.

---

## 10. Common Mistakes

These turn up in schema reviews and in interviews.

- Importing a spreadsheet as one table because it already works.
- Copying customer details onto every order so screens skip a join.
- Adding a report column with no rule that keeps it right.
- Replacing the price on an invoice line with a join to today's price.
- Building a cache or summary table with no recount to catch drift.

---

## 11. Interview Questions

These open almost every normalization round.

| Question | Short Answer |
|---|---|
| What is data redundancy? | The same fact kept in two or more places. |
| What is an update anomaly? | A phone changed on one order row while other rows keep the old one. |
| What is an insert anomaly? | A customer cannot be saved until it places an order. |
| What is a delete anomaly? | Removing the last order also removes the customer. |
| Is the price on an order line redundant? | No. It records what was charged and must not follow later price changes. |
| When is redundancy acceptable? | When it is a snapshot or a synced copy with a process that keeps it right. |
| How does normalization remove redundancy? | It splits tables by dependency and links them with keys. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- Redundancy is one fact stored in many places.
- It causes update and insert and delete anomalies.
- Wide sheets and copied customer details and report columns bring it in.
- It costs storage and write work but mostly correctness.
- Snapshots and synced copies are deliberate and each needs an owner.
- Normalization splits tables until each fact is stored once.

The next lesson **Functional Dependencies** gives you a precise way to say which column decides which. Every normal form is built on that idea.
