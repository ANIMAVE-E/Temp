# Second Normal Form (2NF)

*Database Design › Database Normalization*

Source: https://algorithmxlr8.io/database-design/second-normal-form-2nf

First normal form gave every cell one value. Second normal form asks whether each column outside the candidate keys needs the whole key or only part of it. An order line keyed by order and product often carries the product name and the delivery van. The name needs only the product and the van needs only the order. Such copies repeat on many rows and drift apart at the first careless edit.

![Shop and van move to orders. Name and MRP move to products. Quantity and rate need the whole line key and stay in order_lines](../images/second-normal-form-2nf/overview.png)

*Sort every column by the part of the key it needs.*

This lesson covers the rule and why only composite keys can break it. You will find partial dependencies and their anomalies and split a table step by step. Then you will prove the split lossless and see how a surrogate id hides a key. A til patti maker in Beawar shows what one wide table cost.

---

## 1. Understanding the Words

These words build on the candidate keys and functional dependencies lessons.

| Term | Meaning |
|---|---|
| Second normal form | 1NF and no non prime attribute depends on part of a candidate key |
| Prime attribute | A column inside any candidate key |
| Non prime attribute | A column inside no candidate key |
| Partial dependency | A non prime column decided by a proper part of a candidate key |
| Lossless join | Joining the pieces gives back exactly the original rows |
| Dependency preservation | Every rule can still be checked inside one table |

> 💡 **Think of It Like This**
> 
> Think about the gift register a family keeps at a wedding. Each line notes what one guest family gave at one function such as the reception.
> 
> The writer also copies the guest's phone and the function's hall onto every line. An uncle who gives at three functions has his phone written three times. If the reception moves to another hall every reception line needs fixing.
> 
> A tidy family keeps a guest page with phones and a function page with halls. The gift page holds only guest and function and amount.
> 
> **Each line is a row and guest plus function is the composite key. The amount needs both and is a full dependency. Phone and hall each need one part so they are partial. Those three pages are the 2NF split and matching them rebuilds the register with no line lost or invented. That is a lossless join.**

---

## 2. The 2NF Rule

A table is in second normal form when it meets two conditions.

1. It is in first normal form.
2. No non prime column depends on a proper subset of any candidate key.

Three details decide most interview answers.

- **Every candidate key counts.** A key the business rules imply counts even if nobody declared it.
- **Only non prime columns are checked.** A key column that depends on part of another key is a BCNF matter.
- **A proper part is smaller than the key.** For a two column key that is either column alone.

So 2NF only matters for composite keys. A key of one column has no smaller part that could decide anything. A 1NF table whose candidate keys are all single columns is already in 2NF. So is a table where every column is prime such as a pure junction table `enrolments(student_id, course_id)`.

- **Automatically in 2NF**: All candidate keys are single columns or every column is prime.
- **Needs a Check**: Some candidate key has two or more columns and some column sits outside every key.

---

## 3. Spotting Partial Dependencies

Take the order lines a sweets maker keeps. One row is one product on one order.

```plaintext
order_lines_wide  (key: order_id, product_id)
order_id  product_id  shop_id  van  product_name            mrp  qty  rate
BW5001    P07         S031     V2   Til Patti 500 g         180  20   150
BW5001    P11         S031     V2   Jaggery Gajak 400 g     160  12   132
BW5001    P12         S031     V2   Peanut Chikki 250 g     90   30   74
BW5002    P07         S047     V2   Til Patti 500 g         180  10   152
BW5003    P07         S031     V4   Til Patti 500 g         180  16   150
BW5004    P14         S052     V4   Sugar Free Gajak 250 g  220  8    180
```

Business rules decide the key. An order goes to one shop on one van. A product has one name and one MRP. Each product appears once per order. So `order_id` with `product_id` is the only candidate key and we call it the line key.

Ask two questions about each non prime column. Does the order alone decide it? Does the product alone decide it? A yes to either is a partial dependency.

![The line key decides qty and rate. order_id alone decides shop and van and product_id alone decides name and MRP](../images/second-normal-form-2nf/map.png)

*Each half of the key pulls its own columns.*

| Column | Needs | Kind |
|---|---|---|
| `shop_id` and `van` | The order alone | Partial |
| `product_name` and `mrp` | The product alone | Partial |
| `qty` | Both columns | Full |
| `rate` | Both columns | Full |

The rate looks like a product fact but P07 sold at ₹150 on one order and ₹152 on another because reps give scheme rates. Ask the business before you move any column.

---

## 4. The Anomalies Partial Dependencies Cause

The data redundancy lesson named three anomalies. Here each comes from a column that needs half the key.

**Update anomaly.** Shop S031 wants BW5001 on a later van and the dispatch screen edits one line.

```sql
UPDATE order_lines_wide
SET van = 'V5'
WHERE order_id = 'BW5001' AND product_id = 'P07';
```

BW5001 now sits on V5 and V2 at once. An MRP change is just as fragile because it must touch every line that ever sold the product.

![BW5001 shows V5 on one line and V2 on two while P14 lives only in BW5004 and a new gift box has no row](../images/second-normal-form-2nf/anomalies.png)

*Partial dependencies behind all three anomalies.*

**Insert anomaly.** A new Dry Fruit Gift Box has a name and an MRP but no orders. It cannot be saved because `order_id` is part of the key and may not be NULL.

**Delete anomaly.** Shop S052 cancels BW5004. Its only line goes and the database forgets product P14 and its ₹220 MRP.

---

## 5. Decomposing Into 2NF Step by Step

Move each group of partial columns into a table keyed by the part of the key it depends on.

1. **List the candidate keys.** Here it is the line key.
2. **Group partial columns by determinant.** Shop and van go with `order_id`. Name and MRP go with `product_id`.
3. **Create one table per group.** The determinant becomes its primary key.
4. **Leave full columns with the whole key.** Quantity and rate stay in order_lines with foreign keys to both new tables.
5. **Copy with SELECT DISTINCT.** A key error here means old rows disagree and must be fixed first.

Here is the same data after the split.

```plaintext
orders                   products
order_id  shop_id  van   product_id  product_name            mrp
BW5001    S031     V2    P07         Til Patti 500 g         180
BW5002    S047     V2    P11         Jaggery Gajak 400 g     160
BW5003    S031     V4    P12         Peanut Chikki 250 g     90
BW5004    S052     V4    P14         Sugar Free Gajak 250 g  220

order_lines
order_id  product_id  qty  rate
BW5001    P07         20   150
BW5001    P11         12   132
BW5001    P12         30   74
BW5002    P07         10   152
BW5003    P07         16   150
BW5004    P14         8    180
```

![Two BW5001 lines repeat van V2 before the split. After it each fact sits once in orders or products](../images/second-normal-form-2nf/before-after.png)

*The same order before and after the split.*

```sql
CREATE TABLE orders (
  order_id TEXT PRIMARY KEY,
  shop_id  TEXT NOT NULL,
  van      TEXT NOT NULL
);

CREATE TABLE products (
  product_id   TEXT    PRIMARY KEY,
  product_name TEXT    NOT NULL,
  mrp          INTEGER NOT NULL CHECK (mrp > 0)
);

CREATE TABLE order_lines (
  order_id   TEXT    NOT NULL REFERENCES orders (order_id),
  product_id TEXT    NOT NULL REFERENCES products (product_id),
  qty        INTEGER NOT NULL CHECK (qty > 0),
  rate       INTEGER NOT NULL,
  PRIMARY KEY (order_id, product_id)
);
```

A van change is now one UPDATE on orders. A new product is one INSERT into products. Cancelling an order leaves the product alone.

orders and products pass 2NF at once because each is keyed by one column. A shop phone stored in orders would still hang off `shop_id` and not the order. Third normal form removes that kind of transitive dependency.

---

## 6. Lossless Join and Dependency Preservation

A split is only safe if nothing changes on the way. Two checks prove it.

**Lossless join.** Joining the pieces must give back exactly the original rows. That holds when the shared columns are a key of at least one piece. order_lines shares `order_id` with orders and `product_id` with products and each is the key there.

Now split on the wrong column and join order facts to line facts on van.

![A split on the keys joins back to 8 real rows while a split on van gives 16 with 8 fake](../images/second-normal-form-2nf/lossless.png)

*Split on a key and the join gives back what you had.*

Every line on van V2 attaches to every order on V2 and 8 rows become 16. The word lossy misleads because no row is dropped. Fake rows appear and nobody can tell which rows were real.

Prove it with EXCEPT.

```sql
SELECT * FROM order_lines_wide
EXCEPT
SELECT l.order_id, l.product_id, o.shop_id, o.van,
       p.product_name, p.mrp, l.qty, l.rate
FROM order_lines l
JOIN orders o ON o.order_id = l.order_id
JOIN products p ON p.product_id = l.product_id;
```

Run it both ways round before you drop the old table. Two empty results mean the split is lossless.

**Dependency preservation.** Every business rule should stay checkable inside one table. Our three rules sit whole in orders and products and order_lines. So a second van for an order is refused with no join or trigger. A split on the left side of a partial dependency is always lossless but preservation needs a check rule by rule. BCNF sometimes has to give it up.

---

## 7. The Surrogate Id Trap

Many teams give every table an auto increment id and then call it 2NF because the key is one column. That is often wrong.

```sql
CREATE TABLE order_lines (
  id           INTEGER PRIMARY KEY,
  order_id     TEXT    NOT NULL,
  product_id   TEXT    NOT NULL,
  van          TEXT    NOT NULL,
  product_name TEXT    NOT NULL,
  qty          INTEGER NOT NULL
);
```

The id is one candidate key. The business still allows one line per product per order. So the pair `(order_id, product_id)` is a candidate key too although nothing declares it. 2NF is judged against every candidate key and the van needs only half of this one.

The id makes things worse. A double tap can add the same product twice and a van edit on one id splits the order again.

Declare the hidden key with `UNIQUE (order_id, product_id)` and split exactly as before. The id may stay if your ORM wants one. If duplicates were truly allowed the van would count as transitive through `order_id` instead but the fix is the same.

> **Golden Rule**
> 
> Judge 2NF against every candidate key the business rules give you. A surrogate id adds a key but it removes no dependency.

---

## 8. An Interview Exercise

Try it before reading the answer.

**Question.** `enrolments(student_id, course_id, student_name, course_title, instructor_id, grade)` has the rules `student_id → student_name` and `course_id → course_title, instructor_id` and `student_id, course_id → grade`. Is it in 2NF? If not then decompose it.

**Answer.**

1. No rule produces `student_id` or `course_id` so both sit in every key. Together they reach all six columns so the pair is the only candidate key.
2. `student_name` needs only `student_id`. `course_title` and `instructor_id` need only `course_id`. Both are partial so the table is not in 2NF.
3. `grade` needs both and stays where it is.
4. Split into `students(student_id, student_name)` and `courses(course_id, course_title, instructor_id)` and `enrolments(student_id, course_id, grade)`.
5. Each join shares the key of students or courses so the split is lossless. Every rule sits in one table so dependencies are kept.

**Follow up.** Add `instructor_id → instructor_name` with the name kept in courses. courses still passes 2NF because its only key is `course_id`. The name hangs off a non key column and that is a 3NF problem.

---

## 9. A Real Story: The Gift Boxes Nobody Could Order

Beawar in Rajasthan is known for til patti which is a crisp sesame and jaggery sweet eaten most in winter.

A sweets maker there sells 34 products to about 800 shops through 12 sales reps and 6 vans. In 2023 owner Ghanshyam Lakhotia had a freelancer build an order app on MySQL. Its order_lines table had an auto increment id as the primary key plus the shop and van and the product name and MRP. A consultant's checklist passed it as 2NF because the key had one column.

On 1 December 2025 the company launched four Sankranti gift boxes. The rep app listed only products found in order_lines so the new boxes never showed and no shop ordered them. For 18 days 2,600 boxes worth ₹7.8 lakh sat in the godown. That week a dispatcher also moved 31 orders to another van by editing only the first line of each.

![A surrogate id table passed a checklist while 4 gift boxes stayed hidden for 18 days and 31 orders split across two vans](../images/second-normal-form-2nf/story.png)

*A key of one column hid two partial dependencies.*

Ghanshyam asked developer Payal Sankhla to find out why.

> 💡 **Step by Step**
> 
> - She wrote the rules with Ghanshyam. An order has one shop and one van and a product has one name and one MRP.
> - Those rules made order and product together a candidate key beside the id.
> - She merged 46 duplicate lines from double taps and declared the pair UNIQUE.
> - SELECT DISTINCT into orders and products hit key errors on 31 orders with two vans and 3 products with two MRPs.
> - The joined tables matched the old one with 0 rows missing and 0 invented.
> - Now the rep app reads products and a van change is one UPDATE on orders.

The four boxes reached 540 shops before Makar Sankranti. This November new boxes showed in the rep app on day one.

---

## 10. Split a Table Into 2NF in SQLite

This demo finds which part of the key decides each column and shows every anomaly. It splits the table and joins it back two ways and ends with an id keyed copy of the table.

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
const ddl = (sql) => {
  try {
    db.exec(sql);
    return "done";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const value = (sql, ...params) => {
  const row = db.prepare(sql).get(...params);
  return row ? Object.values(row)[0] : "nothing";
};
const list = (sql, ...params) => db.prepare(sql).all(...params).map((r) => Object.values(r).join(" ")).join(" and ") || "none";

const PRODUCTS = {
  P07: ["Til Patti 500 g", 180],
  P11: ["Jaggery Gajak 400 g", 160],
  P12: ["Peanut Chikki 250 g", 90],
  P14: ["Sugar Free Gajak 250 g", 220],
};
const ORDERS = { BW5001: ["S031", "V2"], BW5002: ["S047", "V2"], BW5003: ["S031", "V4"], BW5004: ["S052", "V4"] };
const LINES = [
  ["BW5001", "P07", 20, 150],
  ["BW5001", "P11", 12, 132],
  ["BW5001", "P12", 30, 74],
  ["BW5002", "P07", 10, 152],
  ["BW5002", "P11", 6, 134],
  ["BW5003", "P07", 16, 150],
  ["BW5003", "P12", 24, 72],
  ["BW5004", "P14", 8, 180],
];

db.exec(`
  CREATE TABLE order_lines_wide (
    order_id     TEXT    NOT NULL,
    product_id   TEXT    NOT NULL,
    shop_id      TEXT    NOT NULL,
    van          TEXT    NOT NULL,
    product_name TEXT    NOT NULL,
    mrp          INTEGER NOT NULL,
    qty          INTEGER NOT NULL,
    rate         INTEGER NOT NULL,
    PRIMARY KEY (order_id, product_id)
  ) STRICT;

  CREATE TABLE products (
    product_id   TEXT    PRIMARY KEY,
    product_name TEXT    NOT NULL,
    mrp          INTEGER NOT NULL CHECK (mrp > 0)
  ) STRICT;

  CREATE TABLE orders (
    order_id TEXT PRIMARY KEY,
    shop_id  TEXT NOT NULL,
    van      TEXT NOT NULL
  ) STRICT;

  CREATE TABLE order_lines (
    order_id   TEXT    NOT NULL REFERENCES orders (order_id),
    product_id TEXT    NOT NULL REFERENCES products (product_id),
    qty        INTEGER NOT NULL CHECK (qty > 0),
    rate       INTEGER NOT NULL,
    PRIMARY KEY (order_id, product_id)
  ) STRICT;
`);

const addWide = db.prepare("INSERT INTO order_lines_wide VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
for (const [order, product, qty, rate] of LINES) addWide.run(order, product, ...ORDERS[order], ...PRODUCTS[product], qty, rate);

const decides = (part, col) =>
  value(`SELECT count(*) FROM (SELECT ${part} FROM order_lines_wide GROUP BY ${part} HAVING count(DISTINCT ${col}) > 1)`) === 0;

console.log("1. Which part of the key decides each column");
console.log(`  order_lines_wide holds ${value("SELECT count(*) FROM order_lines_wide")} rows keyed by order_id + product_id`);
for (const col of ["shop_id", "van", "product_name", "mrp", "qty", "rate"]) {
  const byOrder = decides("order_id", col);
  const byProduct = decides("product_id", col);
  const verdict = byOrder ? "partial on order_id" : byProduct ? "partial on product_id" : "needs the whole key";
  console.log(`  ${col.padEnd(13)} order_id alone: ${byOrder ? "yes" : "no "}  product_id alone: ${byProduct ? "yes" : "no "}  ${verdict}`);
}
console.log(`  rates seen for P07: ${list("SELECT DISTINCT rate FROM order_lines_wide WHERE product_id = 'P07' ORDER BY rate")}`);

db.exec("SAVEPOINT anomalies");
console.log("\n2. Anomalies in the wide table");
console.log(`  P07 MRP goes to 190: ${run("UPDATE order_lines_wide SET mrp = 190 WHERE product_id = 'P07'")}`);
console.log(`  move BW5001 to van V5 by editing its first line: ${run("UPDATE order_lines_wide SET van = 'V5' WHERE order_id = 'BW5001' AND product_id = 'P07'")}`);
console.log(`  vans for BW5001 now: ${list("SELECT DISTINCT van FROM order_lines_wide WHERE order_id = 'BW5001' ORDER BY van")}`);
console.log(`  new product P15 with no order yet: ${run("INSERT INTO order_lines_wide (order_id, product_id, shop_id, van, product_name, mrp, qty, rate) VALUES (NULL, 'P15', '', '', 'Dry Fruit Gift Box', 450, 0, 0)")}`);
console.log(`  products known before cancelling BW5004: ${value("SELECT count(DISTINCT product_id) FROM order_lines_wide")}`);
console.log(`  cancel BW5004: ${run("DELETE FROM order_lines_wide WHERE order_id = 'BW5004'")}`);
console.log(`  products known after: ${value("SELECT count(DISTINCT product_id) FROM order_lines_wide")} and the MRP of P14 is ${value("SELECT mrp FROM order_lines_wide WHERE product_id = 'P14'")}`);
console.log(`  orders copied out while BW5001 shows two vans: ${run("INSERT INTO orders SELECT DISTINCT order_id, shop_id, van FROM order_lines_wide")}`);
db.exec("ROLLBACK TO anomalies; RELEASE anomalies");

console.log("\n3. Splitting into 2NF");
console.log(`  products: ${run("INSERT INTO products SELECT DISTINCT product_id, product_name, mrp FROM order_lines_wide")}`);
console.log(`  orders: ${run("INSERT INTO orders SELECT DISTINCT order_id, shop_id, van FROM order_lines_wide")}`);
console.log(`  order_lines: ${run("INSERT INTO order_lines SELECT order_id, product_id, qty, rate FROM order_lines_wide")}`);

db.exec(`
  CREATE VIEW rejoined AS
  SELECT l.order_id, l.product_id, o.shop_id, o.van, p.product_name, p.mrp, l.qty, l.rate
  FROM order_lines l
  JOIN orders o ON o.order_id = l.order_id
  JOIN products p ON p.product_id = l.product_id;

  CREATE TABLE bad_orders AS SELECT DISTINCT order_id, shop_id, van FROM order_lines_wide;
  CREATE TABLE bad_lines AS SELECT DISTINCT van, product_id, product_name, mrp, qty, rate FROM order_lines_wide;
  CREATE VIEW bad_join AS
  SELECT o.order_id, b.product_id, o.shop_id, o.van, b.product_name, b.mrp, b.qty, b.rate
  FROM bad_orders o JOIN bad_lines b ON b.van = o.van;
`);

console.log("\n4. Joining the pieces back");
console.log(`  split on order_id and product_id: ${value("SELECT count(*) FROM rejoined")} rows with ${value("SELECT count(*) FROM (SELECT * FROM order_lines_wide EXCEPT SELECT * FROM rejoined)")} missing and ${value("SELECT count(*) FROM (SELECT * FROM rejoined EXCEPT SELECT * FROM order_lines_wide)")} invented`);
console.log(`  split on van instead: ${value("SELECT count(*) FROM bad_join")} rows with ${value("SELECT count(*) FROM (SELECT * FROM order_lines_wide EXCEPT SELECT * FROM bad_join)")} missing and ${value("SELECT count(*) FROM (SELECT * FROM bad_join EXCEPT SELECT * FROM order_lines_wide)")} invented`);
console.log(`  one invented row: ${list("SELECT order_id, product_id, qty, rate FROM (SELECT * FROM bad_join EXCEPT SELECT * FROM order_lines_wide) ORDER BY order_id, product_id LIMIT 1")}`);
console.log(`  lines for BW5001 + P07 after the van join: ${value("SELECT count(*) FROM bad_join WHERE order_id = 'BW5001' AND product_id = 'P07'")}`);

console.log("\n5. Each rule now lives in one table");
console.log(`  orders takes a second van for BW5001: ${run("INSERT INTO orders VALUES ('BW5001', 'S031', 'V5')")}`);
console.log(`  products takes a second MRP for P07: ${run("INSERT INTO products VALUES ('P07', 'Til Patti 500 g', 190)")}`);
console.log(`  order_lines takes BW5001 + P07 twice: ${run("INSERT INTO order_lines VALUES ('BW5001', 'P07', 5, 150)")}`);
console.log(`  order_lines takes an order that does not exist: ${run("INSERT INTO order_lines VALUES ('BW5009', 'P07', 5, 150)")}`);

console.log("\n6. The same jobs after 2NF");
console.log(`  P07 MRP goes to 190: ${run("UPDATE products SET mrp = 190 WHERE product_id = 'P07'")}`);
console.log(`  move BW5001 to van V5: ${run("UPDATE orders SET van = 'V5' WHERE order_id = 'BW5001'")}`);
console.log(`  vans for BW5001 now: ${list("SELECT DISTINCT van FROM rejoined WHERE order_id = 'BW5001'")}`);
console.log(`  new product P15 with no order yet: ${run("INSERT INTO products VALUES ('P15', 'Dry Fruit Gift Box', 450)")}`);
console.log(`  cancel BW5004 lines: ${run("DELETE FROM order_lines WHERE order_id = 'BW5004'")}`);
console.log(`  cancel BW5004 order: ${run("DELETE FROM orders WHERE order_id = 'BW5004'")}`);
console.log(`  products known after: ${value("SELECT count(*) FROM products")} and the MRP of P14 is ${value("SELECT mrp FROM products WHERE product_id = 'P14'")}`);

db.exec(`
  CREATE TABLE order_lines_id (
    id           INTEGER PRIMARY KEY,
    order_id     TEXT    NOT NULL,
    product_id   TEXT    NOT NULL,
    van          TEXT    NOT NULL,
    product_name TEXT    NOT NULL,
    qty          INTEGER NOT NULL
  ) STRICT;
`);
const addWithId = db.prepare("INSERT INTO order_lines_id (order_id, product_id, van, product_name, qty) VALUES (?, ?, ?, ?, ?)");
for (const [order, product, qty] of LINES) addWithId.run(order, product, ORDERS[order][1], PRODUCTS[product][0], qty);

console.log("\n7. The surrogate id trap");
console.log(`  order_lines_id holds ${value("SELECT count(*) FROM order_lines_id")} rows keyed by id alone`);
console.log(`  a double tap adds BW5001 + P07 again: ${run("INSERT INTO order_lines_id (order_id, product_id, van, product_name, qty) VALUES ('BW5001', 'P07', 'V2', 'Til Patti 500 g', 20)")}`);
console.log(`  move BW5001 to van V5 on id 1 only: ${run("UPDATE order_lines_id SET van = 'V5' WHERE id = 1")}`);
console.log(`  vans for BW5001 now: ${list("SELECT DISTINCT van FROM order_lines_id WHERE order_id = 'BW5001' ORDER BY van")}`);
console.log(`  declare order_id + product_id unique: ${ddl("CREATE UNIQUE INDEX order_lines_id_pair ON order_lines_id (order_id, product_id)")}`);
console.log(`  remove the double tap: ${run("DELETE FROM order_lines_id WHERE id = 9")}`);
console.log(`  declare order_id + product_id unique again: ${ddl("CREATE UNIQUE INDEX order_lines_id_pair ON order_lines_id (order_id, product_id)")}`);
console.log(`  the van still repeats on ${value("SELECT count(*) FROM order_lines_id WHERE order_id = 'BW5001'")} lines of BW5001`);
```

Save the file as second_normal_form.mjs and run `node second_normal_form.mjs` in a terminal.

```plaintext
1. Which part of the key decides each column
  order_lines_wide holds 8 rows keyed by order_id + product_id
  shop_id       order_id alone: yes  product_id alone: no   partial on order_id
  van           order_id alone: yes  product_id alone: no   partial on order_id
  product_name  order_id alone: no   product_id alone: yes  partial on product_id
  mrp           order_id alone: no   product_id alone: yes  partial on product_id
  qty           order_id alone: no   product_id alone: no   needs the whole key
  rate          order_id alone: no   product_id alone: no   needs the whole key
  rates seen for P07: 150 and 152

2. Anomalies in the wide table
  P07 MRP goes to 190: saved (3 rows)
  move BW5001 to van V5 by editing its first line: saved (1 row)
  vans for BW5001 now: V2 and V5
  new product P15 with no order yet: refused (NOT NULL constraint failed: order_lines_wide.order_id)
  products known before cancelling BW5004: 4
  cancel BW5004: saved (1 row)
  products known after: 3 and the MRP of P14 is nothing
  orders copied out while BW5001 shows two vans: refused (UNIQUE constraint failed: orders.order_id)

3. Splitting into 2NF
  products: saved (4 rows)
  orders: saved (4 rows)
  order_lines: saved (8 rows)

4. Joining the pieces back
  split on order_id and product_id: 8 rows with 0 missing and 0 invented
  split on van instead: 16 rows with 0 missing and 8 invented
  one invented row: BW5001 P07 10 152
  lines for BW5001 + P07 after the van join: 2

5. Each rule now lives in one table
  orders takes a second van for BW5001: refused (UNIQUE constraint failed: orders.order_id)
  products takes a second MRP for P07: refused (UNIQUE constraint failed: products.product_id)
  order_lines takes BW5001 + P07 twice: refused (UNIQUE constraint failed: order_lines.order_id, order_lines.product_id)
  order_lines takes an order that does not exist: refused (FOREIGN KEY constraint failed)

6. The same jobs after 2NF
  P07 MRP goes to 190: saved (1 row)
  move BW5001 to van V5: saved (1 row)
  vans for BW5001 now: V5
  new product P15 with no order yet: saved (1 row)
  cancel BW5004 lines: saved (1 row)
  cancel BW5004 order: saved (1 row)
  products known after: 5 and the MRP of P14 is 220

7. The surrogate id trap
  order_lines_id holds 8 rows keyed by id alone
  a double tap adds BW5001 + P07 again: saved (1 row)
  move BW5001 to van V5 on id 1 only: saved (1 row)
  vans for BW5001 now: V2 and V5
  declare order_id + product_id unique: refused (UNIQUE constraint failed: order_lines_id.order_id, order_lines_id.product_id)
  remove the double tap: saved (1 row)
  declare order_id + product_id unique again: done
  the van still repeats on 3 lines of BW5001
```

Here is what each part of the code does.

1. **order_lines_wide.** Eight lines with order and product facts on every row.
2. **decides.** Looks for an order or product with two values in one column.
3. **The savepoint.** Runs each anomaly and then rolls it back.
4. **The 2NF tables.** Filled with SELECT DISTINCT and linked by foreign keys.
5. **rejoined and bad_join.** Join on the keys and then on van and compare with EXCEPT.
6. **order_lines_id.** The same data behind a surrogate id.

Copying orders from the edited table fails because BW5001 has two vans. The key split rebuilds all 8 rows while the van split invents 8. The id table takes a duplicate until the pair is declared unique.

Try these changes yourself.

1. Add a pack_size column and decide which table it belongs in.
2. Split on shop_id instead of van and count the invented rows.
3. Store the shop phone in orders and name the dependency 3NF would target.

---

## 11. Common Mistakes

These show up in schema reviews and DBMS rounds.

- Calling a table 2NF because its primary key is one column.
- Checking only the primary key and forgetting other candidate keys.
- Moving a line level column like the agreed rate into products.
- Splitting on a column that is a key of neither piece.
- Dropping the old table before the join back check.

---

## 12. Interview Questions

Expect these whenever normal forms come up.

| Question | Short Answer |
|---|---|
| What is second normal form? | 1NF with no non prime column depending on part of a candidate key. |
| Is a 1NF table with a single column key always in 2NF? | Yes when every candidate key has one column. A hidden composite key can break it. |
| Does 2NF check key columns? | No. Only non prime columns. BCNF covers the rest. |
| When is a decomposition lossless? | When the shared columns are a key of one piece. |
| What does a lossy join do? | It adds rows that never existed. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- 2NF means 1NF and every non prime column needs the whole of each candidate key.
- Only composite candidate keys can break it.
- Move each partial group into a table keyed by its determinant.
- Prove the split is lossless with EXCEPT both ways.
- Keep each rule inside one table to preserve dependencies.
- A surrogate id hides a composite key and fixes nothing.

The next lesson **Third Normal Form (3NF)** removes columns that depend on other non key columns such as a shop phone stored on every order.
