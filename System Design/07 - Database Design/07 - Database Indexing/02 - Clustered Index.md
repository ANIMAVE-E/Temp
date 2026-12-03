# Clustered Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/clustered-index

The last lesson pictured an index as a sorted list beside the table with a pointer back to each row. A clustered index removes that gap. The table rows themselves are stored inside the index in key order. Reaching the right leaf means you already hold the row and nearby keys sit on nearby pages.

![A query for shop 17 in March passes branch pages and reads one leaf page holding the full rows while leaves of other shops stay unread](../images/clustered-index/overview.png)

*In a clustered table the leaf is the row.*

This lesson covers what clustering means and why a table gets only one. It goes engine by engine and then covers range scans and choosing the cluster key and what random keys and key changes cost. A GST billing app in Shegaon changes its cluster key and a SQLite demo counts leaf pages.

---

## 1. Understanding the Words

These words describe how a table sits on disk.

| Term | Meaning |
|---|---|
| Clustered index | An index whose leaf level holds the full table rows in key order |
| Cluster key | The column or columns that decide that order |
| Page | The unit an engine reads and writes. 16 KB in InnoDB and 8 KB in SQL Server and PostgreSQL and 4 KB in SQLite |
| Leaf page | A page at the bottom of the tree |
| Heap | Table storage with no key order |
| Page split | Moving part of a full page to a fresh page so a new row fits |

> 💡 **Think of It Like This**
> 
> Think about the storage fridge of a district hospital blood bank. Each blood group has its own section and inside it the bags stand in order of expiry date. A shelf holds about forty bags.
> 
> For an O positive request the technician takes the earliest bags from one or two shelves. Fresh bags from a donation camp expire last so they go to the back of their section. Bags cannot also stand in donor name order so a register lists names with bag numbers.
> 
> Arranged by bag serial every fresh bag would land inside some full shelf and half that shelf would move to an empty one. A bag whose group changes after a retest must leave for another section.
> 
> **The fridge is a clustered table and group plus expiry is the cluster key. A bag is a row and a shelf is a page. Taking bags from neighbouring shelves is a range scan and fresh bags at the back are inserts at the end. Moving half a shelf is a page split and the retested bag is a changed cluster key. The register is a separate index.**

---

## 2. The Leaf Level Is the Table

Every B tree index has branch pages near the top that only steer the search. The two kinds of index differ in the leaf pages at the bottom.

![An index beside a table keeps a key and row pointer per leaf entry while a clustered index keeps whole rows](../images/clustered-index/leaf.png)

*The difference is what a leaf entry holds.*

So a lookup by the cluster key walks from the root to one leaf and finds the row there. The B Tree Index lesson opens up the branch pages.

---

## 3. Only One per Table

Rows have one physical order. A table sorted by shop and date cannot also be sorted by customer mobile without a second copy of every row.

- **Clustered Index**: One per table. Its leaf level is the rows so it costs no extra copy.
- **Every Other Index**: As many as you need. Each is a separate structure that writes must keep in step.

A composite key gives an order inside an order. With shop_id then sale_date each shop's days sit together in date order.

---

## 4. Engine by Engine

The Primary Keys lesson put InnoDB beside PostgreSQL. Here is how four engines decide where rows live.

| Engine | Rows Stored By | Your Choice | With No Primary Key |
|---|---|---|---|
| MySQL InnoDB | Always the primary key | Only by picking the primary key | First UNIQUE index whose columns are all NOT NULL and otherwise a hidden 6 byte row id |
| SQL Server | The clustered index if there is one | Any columns you pick | A heap |
| SQLite rowid table | A B tree keyed by rowid | INTEGER PRIMARY KEY becomes the rowid | The hidden rowid |
| SQLite WITHOUT ROWID | A B tree keyed by the primary key | The PRIMARY KEY you declare | Not allowed |
| PostgreSQL | An unordered heap | None | A heap |

SQL Server makes the primary key clustered unless you write NONCLUSTERED or a clustered index already exists. So a GUID can stay the key while the table clusters on what reports read.

```sql
CREATE TABLE invoices (
  id           uniqueidentifier NOT NULL,
  shop_id      int              NOT NULL,
  invoice_date date             NOT NULL,
  invoice_no   int              NOT NULL,
  amount_paise bigint           NOT NULL,
  CONSTRAINT pk_invoices PRIMARY KEY NONCLUSTERED (id)
);

CREATE UNIQUE CLUSTERED INDEX cx_invoices_shop_date
  ON invoices (shop_id, invoice_date, invoice_no);
```

PostgreSQL never keeps rows in key order. CLUSTER rewrites the table once in the order of one index under an ACCESS EXCLUSIVE lock. New rows go wherever there is free space so the order fades. The pg_repack extension reorders with only short locks.

```sql
CLUSTER invoices USING idx_invoices_shop_date;

CLUSTER invoices;
```

The second command reuses the index named the first time. A SQLite rowid table with a composite PRIMARY KEY stays clustered on the rowid and gets a separate autoindex for the key. Adding WITHOUT ROWID makes the declared key the cluster key.

---

## 5. Range Scans Read Neighbouring Pages

A clustered table is at its best when a query asks for a range of its key.

```sql
SELECT sale_date, amount_paise
FROM sales_by_shop
WHERE shop_id = 17
  AND sale_date BETWEEN '2026-03-01' AND '2026-03-31'
ORDER BY sale_date;
```

1. The engine walks down the tree to the first key for shop 17 on 1 March.
2. It reads rows along the leaf and steps to the next leaf while keys stay in range.
3. It stops past 31 March. ORDER BY needs no sort because rows come out in key order.

![Shop 17 March spreads over 31 leaf pages in arrival order and fits on 1 leaf page when clustered on shop and date](../images/clustered-index/range-read.png)

*Same rows and same query with very different reads.*

A table clustered on something else depends on arrival order. In the demo sales_by_arrival holds that March on 1 leaf after a shop by shop load and on 31 after night by night arrivals. That is also why PostgreSQL CLUSTER fades.

---

## 6. Choosing the Cluster Key

Four properties make a good cluster key. Each has a physical reason.

| Property | Physical Reason | Breaks It |
|---|---|---|
| Narrow | Branch pages hold more keys so the tree stays shallow | An email or a long text code |
| Unique | Repeated keys need a hidden tiebreaker such as the 4 byte uniquifier in SQL Server | created_at on its own |
| Ever increasing | New rows go to the last page which stays in memory | A random UUID v4 |
| Rarely changing | Each change sends the row to another page | status or a shop code that gets renamed |

InnoDB stores the primary key inside every secondary index entry so a wide cluster key widens them all.

Increasing can also hold inside each group. A key that starts with shop_id and then a date grows at the end of each shop's run. Each shop's last page stays in memory while a random key gives every row a fresh insert point.

> **Golden Rule**
> 
> Pick the cluster key from the range your busiest queries read. Then check that it is narrow and unique and growing and stable. A BIGINT identity is the safe choice when no range query stands out.

---

## 7. Random Keys and Page Splits

The Primary Keys lesson counted pages touched by random inserts. Here is what a split does to the order of pages in the file.

![Random id 25 lands inside a full leaf of 10 20 30 40. The old page keeps 10 20 25 and a fresh page elsewhere in the file takes 30 40](../images/clustered-index/page-split.png)

*One split leaves two part empty pages far apart.*

The fresh page comes from the end of the file or a free slot so a range scan now jumps around the file. An ever increasing key instead starts a fresh last page and leaves the full one alone. In the demo shuffled ids needed 568 leaves at 90 percent full against 516 at 99 percent and a scan in key order jumped back in the file 182 times.

UUID v7 and ULID both begin with a millisecond timestamp so new ids land on the last few pages even when two servers make them in the same millisecond. SQL Server compares uniqueidentifier values from their last six bytes first so a UUID v7 in that type arrives scattered. Use NEWSEQUENTIALID there or BINARY(16).

A rebuild restores key order through ALTER INDEX REBUILD or OPTIMIZE TABLE or VACUUM.

---

## 8. Changing a Cluster Key Value

The cluster key decides where a row lives. Change it and the row must travel.

- The engine deletes the row from its old page and inserts it at the new key position. Either page may split or shrink.
- InnoDB and SQL Server also rewrite the matching entry in every secondary index because each entry stores the cluster key.
- A heap or a rowid table leaves the row in place.
- In the demo renumbering one shop sent 365 rows from leaves 54 to 57 over to leaves 399 to 402.

Keep values that change out of the cluster key.

---

## 9. A Real Story: Frozen Screens in GST Week

Shegaon in Buldhana district of Maharashtra is a temple town that draws lakhs of pilgrims every year.

A small software company there sells a GST billing app to about 3,600 grocery and hardware shops nearby. Founder Mandar Bhise runs the backend on Node.js and one MySQL 8 server. The invoices table had `id BIGINT AUTO_INCREMENT` as its primary key and a secondary index on shop and date. Shops wrote about 1.6 lakh invoices a day and after two years the table held close to 12 crore rows.

Early every month shops export the previous month's invoices for their GST filing. In those days an export took 40 seconds and billing screens froze around noon.

![Shops billing side by side scatter each month over 1,300 pages until a new key puts a month on 23 pages](../images/clustered-index/story.png)

*Arrival order scattered every shop's month.*

Developer Chaitali Rahate traced the slow export.

> 💡 **Step by Step**
> 
> - EXPLAIN showed the secondary index finding one shop's 1,350 October invoices in a few milliseconds.
> - Each of those rows then came from its own 16 KB page because 3,600 shops wrote side by side. One export read about 1,300 pages and most were not in memory.
> - She made the primary key `(shop_id, invoice_date, id)` so each shop's invoices would sit together in date order.
> - id stayed AUTO_INCREMENT with a UNIQUE index of its own because InnoDB needs an index that starts with that column.
> - Shop and date never change on an issued invoice and the key is 15 bytes. Mandar asked to add payment status for the unpaid list. She refused because every payment would then shift the row.
> - An online schema change tool copied the rows in the background and swapped the tables at the end.
> - She dropped the old secondary index because the primary key now served those queries.

An export now read about 23 neighbouring pages and finished in under a second. The next GST week passed without a frozen screen.

---

## 10. Measure the Cluster in SQLite

This demo shrinks the story to 120 shops with one row of day totals per shop for 2026. It stores the same 43,800 rows in a rowid table and in a table clustered on shop_id and sale_date. Then it counts leaf pages through dbstat.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const SHOPS = 120;
const DAYS = 365;
const dayOf = (d) => new Date(Date.UTC(2026, 0, 1) + d * 86400000).toISOString().slice(0, 10);

const nightByNight = [];
for (let d = 0; d < DAYS; d++) {
  for (let s = 1; s <= SHOPS; s++) {
    nightByNight.push([s, dayOf(d), 40 + ((s * 7 + d * 3) % 60), 900000 + ((s * 7919 + d * 104729) % 600000), `counter ${(s % 3) + 1}`]);
  }
}
const shopByShop = nightByNight.slice().sort((a, b) => a[0] - b[0] || a[1].localeCompare(b[1]));

let seed = 2026;
const shuffle = (list) => {
  const out = list.slice();
  for (let i = out.length - 1; i > 0; i--) {
    seed = (seed * 48271) % 2147483647;
    const j = seed % (i + 1);
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
};

const build = (rows) => {
  const db = new DatabaseSync(":memory:");
  db.exec(`
    CREATE TABLE sales_by_arrival (
      id           INTEGER PRIMARY KEY,
      shop_id      INTEGER NOT NULL,
      sale_date    TEXT    NOT NULL,
      bills        INTEGER NOT NULL,
      amount_paise INTEGER NOT NULL,
      closed_by    TEXT    NOT NULL
    ) STRICT;
    CREATE TABLE sales_by_shop (
      shop_id      INTEGER NOT NULL,
      sale_date    TEXT    NOT NULL,
      bills        INTEGER NOT NULL,
      amount_paise INTEGER NOT NULL,
      closed_by    TEXT    NOT NULL,
      PRIMARY KEY (shop_id, sale_date)
    ) STRICT, WITHOUT ROWID;
  `);
  const addArrival = db.prepare("INSERT INTO sales_by_arrival (shop_id, sale_date, bills, amount_paise, closed_by) VALUES (?, ?, ?, ?, ?)");
  const addShop = db.prepare("INSERT INTO sales_by_shop VALUES (?, ?, ?, ?, ?)");
  db.exec("BEGIN");
  for (const row of rows) addArrival.run(...row);
  for (const row of rows) addShop.run(...row);
  db.exec("COMMIT");
  return db;
};

const leafOfEachRow = (db, table) => {
  const pages = new Map(db.prepare("SELECT path, pagetype, ncell, payload FROM dbstat WHERE name = ?").all(table).map((r) => [r.path, r]));
  const where = [];
  let leaf = 0;
  const visit = (path) => {
    const page = pages.get(path);
    if (page.pagetype === "leaf") {
      leaf += 1;
      for (let i = 0; i < page.ncell; i++) where.push(leaf);
      return;
    }
    for (let i = 0; i <= page.ncell; i++) {
      visit(`${path}${i.toString(16).padStart(3, "0")}/`);
      if (i < page.ncell && page.payload > 0) where.push(0);
    }
  };
  visit("/");
  return where;
};

const leavesOf = (db, shop, from, to) => {
  const arrival = leafOfEachRow(db, "sales_by_arrival");
  const ids = db.prepare("SELECT id FROM sales_by_arrival WHERE shop_id = ? AND sale_date BETWEEN ? AND ?").all(shop, from, to);
  const clustered = leafOfEachRow(db, "sales_by_shop");
  const start = db.prepare("SELECT COUNT(*) AS n FROM sales_by_shop WHERE (shop_id, sale_date) < (?, ?)").get(shop, from).n;
  const count = db.prepare("SELECT COUNT(*) AS n FROM sales_by_shop WHERE shop_id = ? AND sale_date BETWEEN ? AND ?").get(shop, from, to).n;
  return {
    rows: count,
    arrival: [...new Set(ids.map((r) => arrival[r.id - 1]))],
    shop: [...new Set(clustered.slice(start, start + count).filter((p) => p > 0))],
    shopLeaves: Math.max(...clustered),
  };
};

const plan = (db, sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
const pages = (db, name) => db.prepare("SELECT COUNT(*) AS n FROM dbstat WHERE name = ?").get(name).n;
const leafCount = (n) => `${n} leaf ${n === 1 ? "page" : "pages"}`;
const rupees = (paise) => `₹${new Intl.NumberFormat("en-IN", { minimumFractionDigits: 2 }).format(paise / 100)}`;

const db = build(nightByNight);
const MARCH = "WHERE shop_id = 17 AND sale_date BETWEEN '2026-03-01' AND '2026-03-31'";

console.log("1. Shop 17 for March 2026");
console.log(`  sales_by_arrival: ${plan(db, `SELECT SUM(amount_paise) FROM sales_by_arrival ${MARCH}`)}`);
console.log(`  sales_by_shop: ${plan(db, `SELECT SUM(amount_paise) FROM sales_by_shop ${MARCH}`)}`);
db.exec("CREATE INDEX idx_arrival_shop_date ON sales_by_arrival (shop_id, sale_date)");
console.log(`  sales_by_arrival after CREATE INDEX: ${plan(db, `SELECT SUM(amount_paise) FROM sales_by_arrival ${MARCH}`)}`);
for (const table of ["sales_by_arrival", "sales_by_shop"]) {
  const parts = db.prepare("SELECT name FROM sqlite_schema WHERE tbl_name = ? ORDER BY type DESC, name").all(table).map((r) => `${r.name} ${pages(db, r.name)}`);
  console.log(`  pages for ${table}: ${parts.join(" plus ")}`);
}
for (const table of ["sales_by_arrival", "sales_by_shop"]) {
  const r = db.prepare(`SELECT COUNT(*) AS n, SUM(amount_paise) AS paise FROM ${table} ${MARCH}`).get();
  console.log(`  ${table} answer: ${r.n} days and ${rupees(r.paise)}`);
}

console.log("");
console.log("2. Leaf pages that hold shop 17's 31 rows for March");
console.log(`  ${"rows arrived".padEnd(16)} ${"sales_by_arrival".padStart(16)} ${"sales_by_shop".padStart(14)}`);
for (const [label, rows] of [["shop by shop", shopByShop], ["night by night", nightByNight], ["shuffled", shuffle(nightByNight)]]) {
  const r = leavesOf(build(rows), 17, "2026-03-01", "2026-03-31");
  console.log(`  ${label.padEnd(16)} ${String(r.arrival.length).padStart(16)} ${String(r.shop.length).padStart(14)}`);
}

console.log("");
console.log("3. January to March written in key order once and then April arrives night by night");
const sortedOnce = build([...shopByShop.filter((r) => r[1] < "2026-04-01"), ...nightByNight.filter((r) => r[1] >= "2026-04-01" && r[1] < "2026-05-01")]);
for (const [label, from, to] of [["March", "2026-03-01", "2026-03-31"], ["April", "2026-04-01", "2026-04-30"]]) {
  const r = leavesOf(sortedOnce, 17, from, to);
  console.log(`  shop 17 ${label} has ${r.rows} rows on ${leafCount(r.arrival.length)} of sales_by_arrival and ${leafCount(r.shop.length)} of sales_by_shop`);
}

console.log("");
console.log("4. 40,000 invoices in a table clustered on id");
console.log(`  ${"ids arrive".padEnd(10)} ${"leaf pages".padStart(10)} ${"space used".padStart(10)} ${"steps back in the file".padStart(23)}`);
const ids = Array.from({ length: 40000 }, (_, i) => i + 1);
for (const [label, order] of [["in order", ids], ["shuffled", shuffle(ids)]]) {
  const t = new DatabaseSync(":memory:");
  t.exec(`
    CREATE TABLE invoices (
      id              INTEGER PRIMARY KEY,
      shop_id         INTEGER NOT NULL,
      invoice_no      TEXT    NOT NULL,
      invoice_date    TEXT    NOT NULL,
      amount_paise    INTEGER NOT NULL,
      gst_paise       INTEGER NOT NULL,
      mode            TEXT    NOT NULL,
      customer_mobile TEXT    NOT NULL
    ) STRICT;
  `);
  const add = t.prepare("INSERT INTO invoices VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
  t.exec("BEGIN");
  for (const id of order) {
    add.run(id, (id % SHOPS) + 1, `B${String(id).padStart(8, "0")}`, dayOf(id % DAYS), 10000 + (id % 5000) * 37, 1800 + (id % 900), "UPI", String(9000000000 + id * 7));
  }
  t.exec("COMMIT");
  const leaves = t.prepare("SELECT pageno, unused, pgsize FROM dbstat WHERE name = 'invoices' AND pagetype = 'leaf' ORDER BY path").all();
  const used = leaves.reduce((s, p) => s + p.pgsize - p.unused, 0) / leaves.reduce((s, p) => s + p.pgsize, 0);
  const back = leaves.filter((p, i) => i > 0 && p.pageno < leaves[i - 1].pageno).length;
  console.log(`  ${label.padEnd(10)} ${String(leaves.length).padStart(10)} ${`${(used * 100).toFixed(1)}%`.padStart(10)} ${String(back).padStart(23)}`);
}

console.log("");
console.log("5. Shop 17 is renumbered as shop 121");
const year = ["2026-01-01", "2026-12-31"];
const before = leavesOf(db, 17, ...year);
const changedShop = db.prepare("UPDATE sales_by_shop SET shop_id = 121 WHERE shop_id = 17").run().changes;
const changedArrival = db.prepare("UPDATE sales_by_arrival SET shop_id = 121 WHERE shop_id = 17").run().changes;
const after = leavesOf(db, 121, ...year);
const span = (r) => `leaves ${Math.min(...r.shop)} to ${Math.max(...r.shop)} of ${r.shopLeaves}`;
const same = before.arrival.filter((p) => after.arrival.includes(p)).length;
console.log(`  rows changed: ${changedShop} in sales_by_shop and ${changedArrival} in sales_by_arrival`);
console.log(`  sales_by_shop: the rows moved from ${span(before)} to ${span(after)}`);
console.log(`  sales_by_arrival: ${same} of the ${before.arrival.length} leaf pages holding the rows stayed the same`);
```

Save the file as clustered_index.mjs and run `node clustered_index.mjs` in a terminal.

```plaintext
1. Shop 17 for March 2026
  sales_by_arrival: SCAN sales_by_arrival
  sales_by_shop: SEARCH sales_by_shop USING PRIMARY KEY (shop_id=? AND sale_date>? AND sale_date<?)
  sales_by_arrival after CREATE INDEX: SEARCH sales_by_arrival USING INDEX idx_arrival_shop_date (shop_id=? AND sale_date>? AND sale_date<?)
  pages for sales_by_arrival: sales_by_arrival 396 plus idx_arrival_shop_date 220
  pages for sales_by_shop: sales_by_shop 406
  sales_by_arrival answer: 31 days and ₹3,71,216.39
  sales_by_shop answer: 31 days and ₹3,71,216.39

2. Leaf pages that hold shop 17's 31 rows for March
  rows arrived     sales_by_arrival  sales_by_shop
  shop by shop                    1              1
  night by night                 31              1
  shuffled                       30              2

3. January to March written in key order once and then April arrives night by night
  shop 17 March has 31 rows on 1 leaf page of sales_by_arrival and 2 leaf pages of sales_by_shop
  shop 17 April has 30 rows on 30 leaf pages of sales_by_arrival and 1 leaf page of sales_by_shop

4. 40,000 invoices in a table clustered on id
  ids arrive leaf pages space used  steps back in the file
  in order          516      99.5%                       0
  shuffled          568      90.4%                     182

5. Shop 17 is renumbered as shop 121
  rows changed: 365 in sales_by_shop and 365 in sales_by_arrival
  sales_by_shop: the rows moved from leaves 54 to 57 of 401 to leaves 399 to 402 of 402
  sales_by_arrival: 365 of the 365 leaf pages holding the rows stayed the same
```

Here is what each part of the code does.

1. **nightByNight and shopByShop and shuffle.** One year of rows in three arrival orders with a fixed seed.
2. **build.** Creates sales_by_arrival clustered on its rowid and sales_by_shop clustered on its primary key.
3. **leafOfEachRow.** Walks the tree that dbstat describes and lists the leaf of every row in key order. Rows kept on branch pages count as 0.
4. **leavesOf.** Finds the leaves holding one shop's rows for a date range.
5. **The invoices loop.** Loads 40,000 ids in order and then shuffled.
6. **The UPDATE.** Renumbers shop 17 and checks where its rows now live.

The rowid table needed 220 more pages of index to match the clustered one. Part 3 is PostgreSQL CLUSTER in miniature. SQLite rebalances neighbouring leaves on a split so the gap in part 4 is smaller than in engines that split a page in half.

Try these changes yourself.

1. Add WITHOUT ROWID to invoices and compare the space used for ordered and shuffled ids.
2. Cluster sales_by_shop on sale_date then shop_id and count the leaves for shop 17 in March.
3. Run VACUUM on the shuffled invoices table and count its leaves and steps back again.

---

## 11. Common Mistakes

These show up in schema reviews.

- Leaving a random GUID as the clustered primary key in SQL Server.
- Putting status or another value that changes often in the cluster key.
- Expecting PostgreSQL CLUSTER to keep new rows in order.
- Using a long text column as the InnoDB primary key.
- Declaring a composite PRIMARY KEY on a SQLite rowid table and expecting rows to follow it.

---

## 12. Interview Questions

Expect these in DBMS and backend rounds.

| Question | Short Answer |
|---|---|
| What is a clustered index? | The table rows stored inside the index in key order so the leaf level is the data. |
| Why can a table have only one? | Rows have a single physical order. |
| What does InnoDB cluster on without a primary key? | The first UNIQUE index with all columns NOT NULL and otherwise a hidden 6 byte row id. |
| Is a SQL Server primary key always clustered? | Only when you do not write NONCLUSTERED and no clustered index exists yet. |
| Does PostgreSQL have a clustered index? | No. Tables are heaps and CLUSTER reorders one once. |
| Why do random UUID v4 keys hurt a clustered table? | Inserts split full pages so pages end up part empty and out of file order. |
| What happens when a cluster key value changes? | The row is moved to its new key position and secondary index entries holding the key change too. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A clustered index stores the rows in its leaf pages in key order.
- A table gets one because rows have one physical order.
- InnoDB clusters on the primary key and SQL Server lets you choose. SQLite clusters on the rowid or a WITHOUT ROWID key and PostgreSQL keeps a heap.
- Range scans on the cluster key read a few neighbouring pages.
- Choose a key that is narrow and unique and increasing and stable.
- Random keys split pages and a new key value relocates the row.

The next lesson **Non Clustered Index** covers the indexes that sit beside the table and how they reach the rows.
