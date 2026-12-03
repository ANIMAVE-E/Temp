# Database Architecture

*Database Design › Database Fundamentals*

Source: https://algorithmxlr8.io/database-design/database-architecture

So far you have used a database from the outside. You send a query and an answer comes back. This lesson opens the box. A database server is a carefully layered program. One part reads your SQL. Another decides the fastest way to answer it. Another manages memory and disk and a log that survives crashes. Around the server there is also an architecture of tiers that decides who is allowed to talk to it. Knowing these layers explains why indexes help and why views protect data. It also explains why apps should never talk to the database directly.

![A SQL query from the app goes to the parser which checks the grammar. The optimizer picks the cheapest plan and the executor runs it. The storage engine handles the buffer pool and indexes and reads the data files and log on disk](../images/database-architecture/overview.png)

*Every query passes through these layers inside the database server.*

This lesson walks through how a query is processed inside the server. It covers the external and conceptual and internal levels that give data independence. It also covers where the database sits relative to its users. A real story from a pharmacy chain in Hubballi shows a 2 tier setup breaking under growth. Then you will watch the SQLite optimizer change its plan when you add an index.

---

## 1. Understanding the Words

These terms describe the parts of a database system.

- **Query processor:** The part that turns SQL into steps. It contains the parser and the optimizer and the executor.
- **Optimizer:** Chooses the cheapest way to run a query such as using an index instead of reading every row.
- **Query plan:** The list of steps the optimizer picked. You can see it with EXPLAIN.
- **Storage engine:** The part that reads and writes data on disk. InnoDB is the usual storage engine of MySQL.
- **Buffer pool:** Memory where recently used disk pages are kept so most reads skip the disk.
- **Write ahead log:** A log where every change is written before the data files. After a crash the database replays it.
- **View:** A saved query that looks like a table. It can hide columns or rows from some users.
- **Data independence:** Changing one level of the database without breaking the levels above it.

> 💡 **Think of It Like This**
> 
> Think about the kitchen of a big hotel restaurant. Guests only see the menu card for their section. The breakfast buffet guests see one menu and room service guests see another. The head chef owns a master recipe book that defines every dish. The store room has its own layout of shelves and freezers that only the store keeper knows.
> 
> When an order arrives the captain reads it. The head chef decides the order of work so the dal and the rotis finish together. Cooks follow that plan. The store keeper brings ingredients and keeps the most used ones near the stove. Every dish sent out is noted in the kitchen register.
> 
> **The menu cards are views at the external level. The recipe book is the conceptual schema. The store room layout is the internal level. The captain is the parser and the head chef is the optimizer. The cooks are the executor and the store keeper is the storage engine. The register is the write ahead log.**

---

## 2. How a Query Runs Inside the Server

Every SQL statement passes through the same steps.

1. **Parse.** The parser checks the grammar and turns the text into a tree. A typo in a keyword fails here.
2. **Check names.** The server confirms that the tables and columns exist and that you may use them.
3. **Optimize.** The optimizer looks at indexes and table sizes and picks the cheapest plan.
4. **Execute.** The executor runs the plan step by step and asks the storage engine for rows.
5. **Fetch pages.** The storage engine looks in the buffer pool first and reads from disk only when the page is missing.
6. **Log changes.** For writes the change goes to the write ahead log before the data pages are updated.

You can ask most databases to show the plan without running the query.

```sql
EXPLAIN QUERY PLAN
SELECT SUM(qty) FROM sales
WHERE store = 'S17' AND sold_on = '2026-11-02';

SCAN sales
SEARCH sales USING INDEX idx_sales_store_day (store=? AND sold_on=?)
```

The first plan line is what SQLite does with no index. It reads every row. The second is the plan once a matching index exists. It jumps straight to the right rows. PostgreSQL and MySQL show the same idea through EXPLAIN.

---

## 3. The Three Schema Levels

A classic model called the ANSI SPARC architecture splits a database into three levels. Each level hides the details of the one below it.

![At the top are external views for the cashier and the store manager and the head office. Below them is the conceptual level with tables and keys and rules. At the bottom is the internal level with files and pages and indexes on disk](../images/database-architecture/three-schema.png)

*Users see views. Designers see tables. The engine sees files.*

| Level | Who Sees It | What It Holds |
|---|---|---|
| External | Each group of users | Views that show only the columns and rows a role needs |
| Conceptual | Database designers | All tables and keys and relationships and rules |
| Internal | The storage engine | Files and pages and indexes and how data sits on disk |

This split gives two kinds of data independence.

- **Physical Data Independence**: You can add an index or move files to a faster disk and no query changes. The internal level changes and the conceptual level stays the same.
- **Logical Data Independence**: You can add a column or split a table and old views keep working. The conceptual level changes and the external views stay the same.

---

## 4. 1 Tier and 2 Tier and 3 Tier Setups

Architecture also describes where the database sits relative to its users.

![In 1 tier the app and database are on one machine such as SQLite inside a phone app. In 2 tier a desktop app talks straight to the database as in old billing software. In 3 tier the app calls an API and only the API talks to the database as in almost every web and mobile app](../images/database-architecture/tiers.png)

*Three ways to place the database relative to its users.*

The two tier style is quick to build because the desktop app sends SQL straight to the server. It falls apart as the number of clients grows. Every client holds a database password. Every schema change needs every client updated. Nobody sits in the middle to check requests.

In a 3 tier setup the middle tier is an application server or API. It holds the only password and checks every request. It can change how it talks to the database without touching any client.

> **Golden Rule**
> 
> Put an application tier between users and the database. Only that tier should hold the database password.

---

## 5. A Real Story: Forty Stores and One Password

Hubballi is a trading hub of north Karnataka. Many medical shops there grew from one counter into small chains.

A pharmacy chain in Hubballi had grown to forty stores across the region. Owner Vinay Patil ran billing on a desktop app installed in every store. Each copy connected straight to one central MySQL server over the internet. It was a classic 2 tier setup.

Three problems arrived together. The database password sat in a settings file on forty shop computers. Adding a batch number column meant visiting every store to update the app. Worst of all the head office ran a monthly stock report on the same server. It scanned the full sales table and slowed billing in every store for twenty minutes on the first of each month.

Customers stood in line while the counter screen froze. One store manager also found that the cashier screen showed the purchase cost of every medicine.

Developer Sneha Hegde moved the chain to a 3 tier design and used each layer of the database properly.

> 💡 **Step by Step**
> 
> - She built an API server and changed the store app to call it. Only the API held the database password.
> - She created a cashier view with no cost column so store staff never saw margins.
> - She added an index on store and sale date after EXPLAIN showed a full table scan.
> - She set up a read replica and pointed the head office reports at it.
> - Schema changes now happened behind the API without touching store computers.

![The billing app in 40 stores calls an API server that checks every call. The API writes to the primary database. The primary copies changes to a read replica. Head office reports read from the replica](../images/database-architecture/after.png)

*Stores and reports no longer fight over one server.*

Billing stayed fast on report day. The password was changed once and never left the server again. Adding columns became a normal weekday task.

---

## 6. Watch the Optimizer in SQLite

This demo loads 24000 sales rows from forty stores. It shows the query plan before and after an index and checks that the answer stays the same. Then it creates a cashier view that hides the cost column.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`CREATE TABLE sales (
  id INTEGER PRIMARY KEY,
  store TEXT NOT NULL,
  medicine TEXT NOT NULL,
  qty INTEGER NOT NULL,
  mrp REAL NOT NULL,
  cost REAL NOT NULL,
  sold_on TEXT NOT NULL
)`);

const medicines = [["Paracetamol 650", 32, 21], ["Cetirizine 10", 18, 9], ["ORS Sachet", 22, 14], ["Vitamin D3", 120, 70]];
const insert = db.prepare("INSERT INTO sales (store, medicine, qty, mrp, cost, sold_on) VALUES (?, ?, ?, ?, ?, ?)");
db.exec("BEGIN");
for (let i = 0; i < 24000; i++) {
  const [name, mrp, cost] = medicines[i % medicines.length];
  const store = `S${String((i % 40) + 1).padStart(2, "0")}`;
  const day = `2026-11-${String((Math.floor(i / 40) % 30) + 1).padStart(2, "0")}`;
  insert.run(store, name, (i % 5) + 1, mrp, cost, day);
}
db.exec("COMMIT");

const query = "SELECT SUM(qty) AS units FROM sales WHERE store = 'S17' AND sold_on = '2026-11-02'";
const plan = () => db.prepare(`EXPLAIN QUERY PLAN ${query}`).all().map((r) => r.detail).join(" then ");

console.log(`rows in sales: ${db.prepare("SELECT COUNT(*) AS n FROM sales").get().n}`);
console.log("");
console.log(`plan before the index: ${plan()}`);
console.log(`units sold: ${db.prepare(query).get().units}`);

db.exec("CREATE INDEX idx_sales_store_day ON sales (store, sold_on)");
console.log("");
console.log(`plan after the index: ${plan()}`);
console.log(`units sold: ${db.prepare(query).get().units}`);

db.exec("CREATE VIEW cashier_sales AS SELECT id, store, medicine, qty, mrp, sold_on FROM sales");
const columnsOf = (name) => db.prepare(`SELECT name FROM pragma_table_info('${name}')`).all().map((c) => c.name).join(", ");
console.log("");
console.log(`table columns: ${columnsOf("sales")}`);
console.log(`cashier view columns: ${columnsOf("cashier_sales")}`);
```

Save the file as db_architecture.mjs and run `node db_architecture.mjs` in a terminal.

```plaintext
rows in sales: 24000

plan before the index: SCAN sales
units sold: 40

plan after the index: SEARCH sales USING INDEX idx_sales_store_day (store=? AND sold_on=?)
units sold: 40

table columns: id, store, medicine, qty, mrp, cost, sold_on
cashier view columns: id, store, medicine, qty, mrp, sold_on
```

Here is what each part of the code does.

1. **The sales table.** Holds every bill line with both the selling price and the purchase cost.
2. **The insert loop.** Adds 24000 rows inside one transaction so the load is quick.
3. **plan.** Asks SQLite for the query plan without running the query.
4. **The index.** Covers store and sale date so the optimizer can jump to matching rows.
5. **The view.** Picks every column except cost. Cashiers would query the view instead of the table.

The plan changes from SCAN to SEARCH once the index exists. The answer stays at 40 units. That is physical data independence in action. The view shows the external level at work because it has every column except cost.

Try these changes yourself.

1. Swap the index columns to sold_on first and see if the plan still uses it.
2. Query only by medicine and see which plan the optimizer chooses.
3. Add a column to the sales table and confirm the cashier view still works.

---

## 7. Common Mistakes

These mistakes come from ignoring the layers of a database.

- Letting desktop or mobile apps hold the database password.
- Running heavy reports on the same server that handles live writes.
- Adding indexes by guesswork instead of reading the query plan.
- Giving every user the full table when a view would hide sensitive columns.
- Thinking the database reads from disk for every query and ignoring the buffer pool.
- Turning off crash logging for speed and losing data when the power fails.

---

## 8. Interview Questions

These questions are common in DBMS rounds and design rounds.

| Question | Short Answer |
|---|---|
| What are the main parts of a DBMS? | A query processor with parser and optimizer and executor. A storage engine with buffer pool and indexes and logs. |
| What does the query optimizer do? | It chooses the cheapest plan to run a query such as an index search instead of a full scan. |
| Name the levels of the ANSI SPARC model. | External views and the conceptual schema and the internal storage level. |
| What is physical data independence? | Changing storage details like indexes without changing queries or the logical schema. |
| What is logical data independence? | Changing the logical schema without breaking external views and apps. |
| How does a 2 tier setup differ from a 3 tier one? | In 2 tier clients talk to the database directly. In 3 tier an application server sits in between. |
| Why does a database use a write ahead log? | So committed changes can be replayed after a crash even if data pages were not yet written. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- A query is parsed and optimized and executed and then served by the storage engine.
- The optimizer picks the plan and EXPLAIN shows it.
- The buffer pool keeps hot pages in memory and the WAL protects against crashes.
- External views and the conceptual schema and internal storage form the three levels.
- The levels give physical and logical data independence.
- Use a 3 tier setup so only the application server talks to the database.

This completes Module 1. The next lesson **Entity and Attributes** starts Module 2 on data modelling.
