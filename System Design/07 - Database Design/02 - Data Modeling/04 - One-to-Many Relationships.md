# One-to-Many Relationships

*Database Design › Data Modeling*

Source: https://algorithmxlr8.io/database-design/one-to-many-relationships

A one to many relationship links one parent row to any number of child rows. A shop places many orders and an order has many lines. It is the most common line on any ERD. The design rule fits in one sentence. Get it upside down or skip one index and the app slows down or money goes to the wrong place.

![shops link to orders and orders link to order_lines with one parent and many children on each link](../images/one-to-many-relationships/overview.png)

*Every child row carries the id of one parent.*

This lesson covers where the foreign key goes and why a list of ids on the parent fails. You will see mandatory and optional parents and tables that point at themselves. Then come delete rules and the index every foreign key needs and N plus 1 queries. A story from a coconut wholesaler in Pollachi shows what one text column cost.

---

## 1. Understanding the Words

These words come up whenever one row owns many others.

| Term | Meaning |
|---|---|
| Parent table | The one side such as shops |
| Child table | The many side whose rows point at a parent |
| Foreign key | The child column holding the parent's primary key |
| Mandatory parent | A NOT NULL foreign key |
| Optional parent | A nullable foreign key |
| Self referencing | A foreign key that points at its own table |
| N plus 1 problem | One extra query per parent to load its children |

> 💡 **Think of It Like This**
> 
> Think about the washerman who serves a housing colony. Each week he collects clothes from sixty flats and washes them in one big lot. Before a piece leaves a flat he inks the flat number inside the collar.
> 
> At the washing place any shirt tells him its home. Suppose each flat had pinned a list of its clothes to its door instead. He would walk to every door to learn whose shirt he holds and the list would go wrong with the first torn shirt. So he refuses any piece without a mark. After washing he sorts the clothes into one pile per flat and carries one bundle to each door.
> 
> **Each flat is a parent row and its number is the primary key. Every piece is a child row and the ink mark is the foreign key on the many side. The list on the door is a list of ids on the parent. Refusing an unmarked piece is NOT NULL. The sorted piles are the index and one bundle per door is the cure for N plus 1.**

---

## 2. One Parent and Many Children

Read the line both ways. Each order belongs to exactly one shop while one shop has many orders. One way says one and the other says many.

| Pair | One Side | Many Side | Foreign Key |
|---|---|---|---|
| Shop and orders | shops | orders | orders.shop_id |
| Order and lines | orders | order_lines | order_lines.order_id |
| Category and products | categories | products | products.category_id |
| Post and comments | posts | comments | comments.post_id |

If both ways say many you need a third table and that is the next lesson. Notice that order_lines points at both orders and products. That is exactly how such a third table works.

---

## 3. The Foreign Key Goes on the Many Side

A child has exactly one parent so one column can hold its id. A parent can have any number of children so no fixed set of parent columns could ever hold them.

```sql
CREATE TABLE shops (
  id   INTEGER PRIMARY KEY,
  name TEXT NOT NULL
);

CREATE TABLE orders (
  id           INTEGER PRIMARY KEY,
  shop_id      INTEGER NOT NULL REFERENCES shops(id),
  delivery_fee INTEGER NOT NULL
);

CREATE TABLE order_lines (
  id         INTEGER PRIMARY KEY,
  order_id   INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id INTEGER NOT NULL REFERENCES products(id),
  qty        INTEGER NOT NULL CHECK (qty > 0)
);
```

![Wrong: order 501 keeps product_ids 12,47,112 in one cell. Right: three order_lines rows each hold order_id 501 and one product with its own qty](../images/one-to-many-relationships/key-side.png)

*One crowded cell becomes one row per child.*

A fourth line for order 501 is just one more INSERT. Each line carries its own quantity and price because it is a real row.

> **Golden Rule**
> 
> The foreign key always lives in the child table. If you want to store a list of ids on the parent then the design is upside down.

---

## 4. Why a List of Ids on the Parent Fails

Many first designs keep the children inside the parent as text because one row then holds the whole order.

```sql
CREATE TABLE orders_old (
  id          INTEGER PRIMARY KEY,
  shop_id     INTEGER NOT NULL,
  product_ids TEXT NOT NULL,
  qty_list    TEXT NOT NULL
);

INSERT INTO orders_old VALUES (11, 38, '47,112', '3,8');

SELECT id FROM orders_old WHERE product_ids LIKE '%12%';
```

That query looks for product 12 and also returns order 11 because the text 112 contains 12. Here is how that pattern and a version with commas around 12 behave.

| product_ids | LIKE '%12%' | Commas Around 12 | Really Has 12 |
|---|---|---|---|
| 12,47 | Yes | No | Yes |
| 47,112 | Yes | No | No |
| 33,120 | Yes | No | No |
| 33,12,9 | Yes | Yes | Yes |

Wrapping the column itself in commas fixes the match. The design still fails.

- **No foreign key.** Nothing stops a code for a product removed last year.
- **No index.** A pattern that starts with % reads every row.
- **No joins or sums.** Totals per product need app code that splits strings.
- **Drifting lists.** Drop one code but not its quantity and every later quantity shifts.
- **Lost edits.** Two people rewrite the whole text and the last save wins.

A JSON or PostgreSQL array reads better and can be indexed. It still has no foreign key and no quantity per item. It also breaks first normal form from Module 4. The book SQL Antipatterns calls this mistake jaywalking.

---

## 5. Mandatory or Optional Parent

Ask whether a child can exist with no parent at all. The answer decides one keyword.

- **Mandatory Parent**: An order line without an order means nothing. Mark order_id NOT NULL and the database refuses orphans.
- **Optional Parent**: A new product may wait a week for its category. Leave category_id nullable and fill it later.

```sql
CREATE TABLE products (
  id          INTEGER PRIMARY KEY,
  name        TEXT NOT NULL,
  category_id INTEGER REFERENCES categories(id)
);

SELECT p.name, c.name AS category
FROM products p
LEFT JOIN categories c ON c.id = p.category_id;
```

With a nullable key list children with LEFT JOIN because an inner JOIN drops products that have no category. A parent with zero children is always allowed. No foreign key can force a shop to have an order.

---

## 6. Self Referencing One to Many

Sometimes parent and child are the same kind of thing. An employee reports to a manager who is also an employee. A category sits under another category and a comment replies to another comment. The foreign key then points at its own table.

```sql
CREATE TABLE categories (
  id        INTEGER PRIMARY KEY,
  name      TEXT NOT NULL,
  parent_id INTEGER REFERENCES categories(id),
  CHECK (parent_id IS NULL OR parent_id <> id)
);

SELECT child.name, parent.name AS under
FROM categories child
LEFT JOIN categories parent ON parent.id = child.parent_id;
```

![Coconut oil with id 1 has no parent. Tins and Pouches and bottles hold parent_id 1. Gift packs naming itself as parent is blocked by a CHECK](../images/one-to-many-relationships/self-tree.png)

*One table and one column hold the whole tree.*

Top rows have no parent so the column must allow NULL. The CHECK stops a row from naming itself. A self join reads one level and a tree of any depth needs the recursive CTE from Module 5.

---

## 7. What Happens When the Parent Is Deleted

The ON DELETE clause says what happens to children when their parent goes away.

| Choice | What Happens | Fits |
|---|---|---|
| RESTRICT or NO ACTION | Refuse the delete while children exist | A shop with orders |
| CASCADE | Delete the children too | Lines of a draft order |
| SET NULL | Keep the children with no parent | Products of a removed category |
| SET DEFAULT | Move the children to a default parent | An Uncategorised row |

Real businesses rarely remove orders or shops and mark them closed instead. The Referential Integrity lesson in Module 3 covers each choice in depth.

---

## 8. Index the Foreign Key

A foreign key adds a rule. In most databases it does not add an index.

PostgreSQL and SQL Server and SQLite leave the child column unindexed. MySQL with InnoDB builds one for you. Without it two everyday jobs scan the whole child table.

1. **Child lookups.** Showing the lines of one order reads every line ever written.
2. **Parent deletes.** Removing one order makes the database look for its children in order_lines.

```sql
EXPLAIN QUERY PLAN DELETE FROM orders WHERE id = 7;

SCAN order_lines

CREATE INDEX idx_order_lines_order ON order_lines(order_id);

SEARCH order_lines USING COVERING INDEX idx_order_lines_order (order_id=?)
```

The plan moves from SCAN to SEARCH once the index exists. Module 7 covers composite and covering indexes.

---

## 9. Querying Parents and Children

Most screens read a parent with its children or a count of them.

```sql
SELECT o.id, l.product_id, l.qty
FROM orders o
JOIN order_lines l ON l.order_id = o.id
WHERE o.shop_id = 8;

SELECT s.name, COUNT(o.id) AS orders_placed
FROM shops s
LEFT JOIN orders o ON o.shop_id = s.id
GROUP BY s.id;
```

Watch for three traps here.

- **Count a child column.** A LEFT JOIN keeps a shop with no orders as one row of NULLs. `COUNT(*)` says 1 there while `COUNT(o.id)` says 0.
- **Parent columns repeat.** After the join each order appears once per line. Summing delivery_fee then adds one fee per line.
- **Childless parents.** Find them with LEFT JOIN and o.id IS NULL or with NOT EXISTS.

---

## 10. The N Plus 1 Query Problem

This is the most common speed bug in apps built on one to many data. The app loads N parents with one query and then runs one more query per parent.

```js
const orders = await db.query("SELECT id, shop_id FROM orders WHERE van_id = ?", [vanId]);
for (const order of orders) {
  order.lines = await db.query("SELECT product_id, qty FROM order_lines WHERE order_id = ?", [order.id]);
}
```

![One order at a time takes 301 round trips for 300 orders. Loading all lines at once with IN takes 2](../images/one-to-many-relationships/n-plus-one.png)

*The same lines with far fewer trips.*

Each query is quick. The waiting is in the round trip. At 5 ms a trip 301 queries spend 1.5 seconds on the network alone. ORMs hide it because `order.lines` looks like a property but fires a query.

- **One JOIN.** One round trip but parent columns repeat on every child row.
- **Two queries with IN.** Load the parents and then all their children at once. Group them in code.
- **Eager loading.** Django has select_related and prefetch_related. Rails has includes and Prisma has include.

> **Golden Rule**
> 
> Never run a query inside a loop over parent rows. Load the children for the whole page in one query and group them in code.

---

## 11. A Real Story: The Rebate That Reached the Wrong Shops

Pollachi near Coimbatore is one of the biggest coconut markets in south India. Its copra and oil reach shops across Tamil Nadu and Kerala.

A coconut products wholesaler there supplies about 420 shops and bakeries. Owner Shanmugavel Kandasamy sells 140 products from 500 ml bottles to 15 kg oil tins. Developer Pavithra Nallasamy built his order app in six weeks. She kept the product codes of each order in one text column such as 12,47,112.

Before Onam Shanmugavel offered ₹1,800 to every shop that had bought 15 kg tins that quarter. The tin was code 12 and the list came from LIKE '%12%'. Code 112 for the 1 litre pouch and code 120 for desiccated coconut matched too. The list held 203 shops when only 74 had bought tins.

Credits went out a week before the festival. Then a bakery that only buys desiccated coconut phoned to ask about its tin rebate. By then 129 shops had received ₹2,32,200 they never earned. Shanmugavel let it stand rather than chase loyal customers before Onam.

![Codes saved as 12,47,112 on each order. A rebate list built with LIKE %12% also matched 112 and 120 and ₹2,32,200 went to 129 shops with no tins](../images/one-to-many-relationships/story.png)

*One text pattern turned into real money.*

Pavithra first wrapped 12 in commas and got only 31 shops because lists that started or ended with 12 were missed. She stopped patching the pattern and fixed the design.

> 💡 **Step by Step**
> 
> - She created order_lines with NOT NULL keys to orders and products.
> - A one time script split every old list into rows and found 37 codes for products deleted long ago.
> - She indexed order_lines on order_id and on product_id.
> - The rebate list became a JOIN grouped by shop with a SUM of quantity for code 12.
> - The van dispatch screen loaded all lines through one IN query and not one query per order.

The Diwali scheme list matched the warehouse dispatch register to the last tin. The busiest van screen went from 261 queries down to 2.

---

## 12. Build a Wholesale Order Book in SQLite

This demo loads 300 orders for 40 shops into both designs. It compares rebate lists and tests every rule from this lesson including the index and N plus 1.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    parent_id INTEGER REFERENCES categories(id),
    CHECK (parent_id IS NULL OR parent_id <> id)
  );
  CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL
  );
  CREATE TABLE shops (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL
  );
  CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    shop_id INTEGER NOT NULL REFERENCES shops(id) ON DELETE RESTRICT,
    delivery_fee INTEGER NOT NULL
  );
  CREATE TABLE order_lines (
    id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id),
    qty INTEGER NOT NULL CHECK (qty > 0)
  );
  CREATE TABLE orders_old (
    id INTEGER PRIMARY KEY,
    shop_id INTEGER NOT NULL,
    product_ids TEXT NOT NULL,
    qty_list TEXT NOT NULL
  );

  INSERT INTO categories VALUES
    (1, 'Coconut oil', NULL), (2, 'Tins', 1), (3, 'Pouches and bottles', 1),
    (4, 'Copra', NULL), (5, 'Desiccated coconut', NULL);
  INSERT INTO products VALUES
    (9, 'Oil 500 ml bottle', 3), (12, 'Oil 15 kg tin', 2), (33, 'Copra 50 kg bag', 4),
    (47, 'Desiccated 1 kg', 5), (112, 'Oil 1 litre pouch', 3), (120, 'Desiccated 500 g', 5);
`);

const base = [9, 33, 47];
const addShop = db.prepare("INSERT INTO shops VALUES (?, ?)");
const addOrder = db.prepare("INSERT INTO orders VALUES (?, ?, ?)");
const addLine = db.prepare("INSERT INTO order_lines (order_id, product_id, qty) VALUES (?, ?, ?)");
const addOld = db.prepare("INSERT INTO orders_old VALUES (?, ?, ?, ?)");
db.exec("BEGIN");
for (let s = 1; s <= 40; s++) addShop.run(s, `Shop ${String(s).padStart(2, "0")}`);
for (let i = 1; i <= 300; i++) {
  const items = [...new Set([base[i % 3], base[(i * 2 + 1) % 3]])];
  if (i % 11 === 0) items.push(112);
  if (i % 16 === 0) items.push(120);
  const spot = Math.floor(i / 19) % 3;
  if (i % 19 === 0) items.splice(spot === 0 ? 0 : spot === 1 ? 1 : items.length, 0, 12);
  const qtys = items.map((_, k) => 1 + ((i + k * 5) % 9));
  const shop = ((i * 7) % 40) + 1;
  addOrder.run(i, shop, 40 + (i % 3) * 20);
  items.forEach((p, k) => addLine.run(i, p, qtys[k]));
  addOld.run(i, shop, items.join(","), qtys.join(","));
}
db.exec("COMMIT");

const one = (sql, ...params) => db.prepare(sql).get(...params);
const shopsWhere = (where) => one(`SELECT COUNT(DISTINCT shop_id) AS n FROM orders_old WHERE ${where}`).n;
const run = (label, sql) => {
  try {
    db.prepare(sql).run();
    console.log(`  ${label}: saved`);
  } catch (err) {
    console.log(`  ${label}: refused (${err.message})`);
  }
};

console.log("rebate list for shops that bought product 12");
console.log(`  comma list with LIKE '%12%': ${shopsWhere("product_ids LIKE '%12%'")} shops`);
console.log(`  comma list with LIKE '%,12,%': ${shopsWhere("product_ids LIKE '%,12,%'")} shops`);
console.log(`  comma list wrapped in commas: ${shopsWhere("',' || product_ids || ',' LIKE '%,12,%'")} shops`);
const real = one(`SELECT COUNT(DISTINCT o.shop_id) AS n, SUM(l.qty) AS tins
  FROM orders o JOIN order_lines l ON l.order_id = o.id WHERE l.product_id = 12`);
console.log(`  order_lines join: ${real.n} shops and ${real.tins} tins`);
const sample = one("SELECT id, product_ids FROM orders_old WHERE product_ids LIKE '%12%' AND id % 19 <> 0 ORDER BY id");
console.log(`  first false match: order ${sample.id} with product_ids ${sample.product_ids}`);
console.log("");

console.log("the foreign key on the many side");
run("line with no order", "INSERT INTO order_lines (order_id, product_id, qty) VALUES (NULL, 12, 2)");
run("line for order 9999", "INSERT INTO order_lines (order_id, product_id, qty) VALUES (9999, 12, 2)");
run("line for product 999", "INSERT INTO order_lines (order_id, product_id, qty) VALUES (5, 999, 2)");
run("product with no category yet", "INSERT INTO products VALUES (130, 'Coconut chips 100 g', NULL)");
console.log("");

console.log("self referencing categories");
for (const r of db.prepare(`SELECT c.name AS child, p.name AS parent FROM categories c
  LEFT JOIN categories p ON p.id = c.parent_id ORDER BY c.id`).all()) {
  console.log(`  ${r.child}: ${r.parent ? `under ${r.parent}` : "top level"}`);
}
run("Gift packs as its own parent", "INSERT INTO categories VALUES (6, 'Gift packs', 6)");
console.log("");

console.log("counting children");
db.exec("INSERT INTO shops VALUES (41, 'Shop 41')");
for (const r of db.prepare(`SELECT s.name, COUNT(*) AS star, COUNT(o.id) AS real FROM shops s
  LEFT JOIN orders o ON o.shop_id = s.id WHERE s.id IN (8, 41) GROUP BY s.id ORDER BY s.id`).all()) {
  console.log(`  ${r.name}: COUNT(*) says ${r.star} and COUNT(o.id) says ${r.real}`);
}
const fees = one("SELECT SUM(delivery_fee) AS t FROM orders").t;
const joined = one("SELECT SUM(o.delivery_fee) AS t FROM orders o JOIN order_lines l ON l.order_id = o.id").t;
console.log(`  delivery fees from orders: ${fees}`);
console.log(`  delivery fees after joining lines: ${joined}`);
console.log("");

console.log("index on order_lines.order_id");
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).filter((d) => d.includes("order_lines")).join(" / ");
console.log(`  lines of one order before: ${plan("SELECT product_id, qty FROM order_lines WHERE order_id = 7")}`);
console.log(`  delete one order before: ${plan("DELETE FROM orders WHERE id = 7")}`);
db.exec("CREATE INDEX idx_order_lines_order ON order_lines(order_id)");
console.log(`  lines of one order after: ${plan("SELECT product_id, qty FROM order_lines WHERE order_id = 7")}`);
console.log(`  delete one order after: ${plan("DELETE FROM orders WHERE id = 7")}`);
console.log("");

console.log("loading 300 orders with their lines");
let queries = 0;
const all = (sql, ...params) => {
  queries++;
  return db.prepare(sql).all(...params);
};
const orders = all("SELECT id, shop_id FROM orders ORDER BY id");
let loaded = 0;
for (const o of orders) loaded += all("SELECT product_id, qty FROM order_lines WHERE order_id = ?", o.id).length;
console.log(`  one order at a time: ${queries} queries for ${loaded} lines`);
queries = 0;
const ids = all("SELECT id FROM orders ORDER BY id").map((r) => r.id);
loaded = all(`SELECT order_id, product_id, qty FROM order_lines WHERE order_id IN (${ids.map(() => "?").join(", ")})`, ...ids).length;
console.log(`  orders then lines with IN: ${queries} queries for ${loaded} lines`);
queries = 0;
loaded = all("SELECT o.id, o.shop_id, l.product_id, l.qty FROM orders o JOIN order_lines l ON l.order_id = o.id").length;
console.log(`  one JOIN: ${queries} query for ${loaded} lines`);
console.log("");

console.log("deleting parents");
const linesOf19 = one("SELECT COUNT(*) AS n FROM order_lines WHERE order_id = 19").n;
db.exec("DELETE FROM orders WHERE id = 19");
console.log(`  order 19 deleted: lines ${linesOf19} before and ${one("SELECT COUNT(*) AS n FROM order_lines WHERE order_id = 19").n} after`);
run("delete Shop 08 with orders", "DELETE FROM shops WHERE id = 8");
run("delete Coconut oil with two subcategories", "DELETE FROM categories WHERE id = 1");
db.exec("DELETE FROM categories WHERE id = 5");
const orphans = db.prepare("SELECT name FROM products WHERE id IN (47, 120) AND category_id IS NULL ORDER BY id").all().map((r) => r.name).join(" and ");
console.log(`  Desiccated coconut deleted: no category now for ${orphans}`);
```

Save the file as one_to_many.mjs and run `node one_to_many.mjs` in a terminal.

```plaintext
rebate list for shops that bought product 12
  comma list with LIKE '%12%': 32 shops
  comma list with LIKE '%,12,%': 5 shops
  comma list wrapped in commas: 15 shops
  order_lines join: 15 shops and 64 tins
  first false match: order 11 with product_ids 47,112

the foreign key on the many side
  line with no order: refused (NOT NULL constraint failed: order_lines.order_id)
  line for order 9999: refused (FOREIGN KEY constraint failed)
  line for product 999: refused (FOREIGN KEY constraint failed)
  product with no category yet: saved

self referencing categories
  Coconut oil: top level
  Tins: under Coconut oil
  Pouches and bottles: under Coconut oil
  Copra: top level
  Desiccated coconut: top level
  Gift packs as its own parent: refused (CHECK constraint failed: parent_id IS NULL OR parent_id <> id)

counting children
  Shop 08: COUNT(*) says 8 and COUNT(o.id) says 8
  Shop 41: COUNT(*) says 1 and COUNT(o.id) says 0
  delivery fees from orders: 18000
  delivery fees after joining lines: 31600

index on order_lines.order_id
  lines of one order before: SCAN order_lines
  delete one order before: SCAN order_lines
  lines of one order after: SEARCH order_lines USING INDEX idx_order_lines_order (order_id=?)
  delete one order after: SEARCH order_lines USING COVERING INDEX idx_order_lines_order (order_id=?)

loading 300 orders with their lines
  one order at a time: 301 queries for 560 lines
  orders then lines with IN: 2 queries for 560 lines
  one JOIN: 1 query for 560 lines

deleting parents
  order 19 deleted: lines 3 before and 0 after
  delete Shop 08 with orders: refused (FOREIGN KEY constraint failed)
  delete Coconut oil with two subcategories: refused (FOREIGN KEY constraint failed)
  Desiccated coconut deleted: no category now for Desiccated 1 kg and Desiccated 500 g
```

Here is what each part of the code does.

1. **orders_old.** The first design with codes and quantities as text.
2. **order_lines.** The fixed design with a NOT NULL order_id that cascades.
3. **categories.** A self referencing table with a CHECK so no row is its own parent.
4. **The insert loop.** Writes the same 300 orders into both designs.
5. **plan.** Shows how SQLite reads order_lines for a lookup and for a parent removal.
6. **all.** Runs a query and counts it.

LIKE '%12%' finds 32 shops and the comma version only 5 while the join finds the true 15. Both plans turn from SCAN to SEARCH after the index. The same 560 lines arrive through 301 queries or 2 or 1.

Try these changes yourself.

1. Drop the index and read the plan for removing order 7 again.
2. Change ON DELETE CASCADE on order_lines to RESTRICT and remove order 19 once more.
3. Add an employees table with a manager_id column and list each person next to their manager.

---

## 13. Common Mistakes

These mistakes show up in first schemas and old production code alike.

- Storing child ids as a comma separated list or an array on the parent.
- Putting the foreign key on the one side.
- Leaving the foreign key column without an index.
- Using an inner JOIN to list children whose parent is optional.
- Counting children with `COUNT(*)` after a LEFT JOIN.
- Running one query per parent inside a loop.

---

## 14. Interview Questions

These come up in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| Where does the foreign key go in a one to many link? | In the child table on the many side. |
| Why not keep a list of child ids in the parent? | No key check and no plain index and nowhere to keep a quantity per item. |
| How do you make the parent mandatory? | Declare the foreign key NOT NULL. |
| What is a self referencing relationship? | A foreign key to its own table such as manager_id in employees. |
| Should you index a foreign key column? | Yes. Child lookups and parent deletes scan the child table without it. |
| What is the N plus 1 problem and its fix? | One query per parent for its children. Fix it with one JOIN or one IN query. |
| Why can COUNT(*) mislead after a LEFT JOIN? | A parent with no children still forms one row. Count a child column instead. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- One parent row links to many child rows and each child has one parent.
- The foreign key always sits on the many side.
- A list of ids in a parent column loses keys and indexes and per item data.
- NOT NULL makes the parent mandatory and a nullable key makes it optional.
- A self referencing key builds trees and reporting chains.
- Index every foreign key and load children in bulk rather than one parent at a time.

The next lesson **Many to Many Relationships** joins two one to many links through a third table so both sides can have many.
